// Offline support for the Bebras Pandai PWA.
//
// - App files: network first, so a new deploy is picked up while online; the
//   cached copy is used offline. `precache.json` (written by `make build_web`)
//   lists them so the app opens offline after the first visit.
// - Task images under data/: cache first, cached as they are viewed.
// - Firebase SDK and Google Fonts from Google's CDNs: cached at runtime.
// Sign-in, weekly quizzes, and Firestore data still need a connection.
const scope = new URL(self.registration.scope);
const cachePrefix = `bebras-pandai:${scope.href}:`;
const shellCache = `${cachePrefix}shell-v2`;
const dataCache = `${cachePrefix}data-v1`;
const cdnCache = `${cachePrefix}cdn-v1`;
const currentCaches = [shellCache, dataCache, cdnCache];
const offlinePage = new URL('offline.html', scope).href;
const indexPage = new URL('index.html', scope).href;
const dataPath = new URL('data/', scope).pathname;
const cdnHosts = new Set(['www.gstatic.com', 'fonts.gstatic.com', 'fonts.googleapis.com']);

self.addEventListener('install', (event) => {
  event.waitUntil((async () => {
    const cache = await caches.open(shellCache);
    await cache.addAll([offlinePage, indexPage, scope.href].map(
      (url) => new Request(url, { cache: 'reload' })));
    try {
      const response = await fetch(new URL('precache.json', scope), { cache: 'no-cache' });
      const files = await response.json();
      await cache.addAll(files.map(
        (file) => new Request(new URL(file, scope), { cache: 'reload' })));
    } catch (error) {
      // Local `flutter run` builds have no precache list.
      console.warn('Bebras Pandai: app files were not precached.', error);
    }
    await self.skipWaiting();
  })());
});

self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    const names = await caches.keys();
    await Promise.all(names
      .filter((name) => name.startsWith(cachePrefix) && !currentCaches.includes(name))
      .map((name) => caches.delete(name)));
    await self.clients.claim();
  })());
});

async function networkFirst(request, cacheName, fallbackUrl) {
  const cache = await caches.open(cacheName);
  try {
    const response = await fetch(request);
    if (response.ok) await cache.put(request, response.clone());
    return response;
  } catch (error) {
    const cached = await cache.match(request, { ignoreSearch: request.mode === 'navigate' });
    if (cached) return cached;
    if (fallbackUrl) {
      return (await cache.match(fallbackUrl)) ??
        (await cache.match(offlinePage)) ?? Response.error();
    }
    throw error;
  }
}

async function cacheFirst(request, cacheName) {
  const cache = await caches.open(cacheName);
  const cached = await cache.match(request);
  if (cached) return cached;
  const response = await fetch(request);
  if (response.ok || response.type === 'opaque') await cache.put(request, response.clone());
  return response;
}

self.addEventListener('fetch', (event) => {
  const { request } = event;
  if (request.method !== 'GET') return;
  const url = new URL(request.url);

  if (url.origin === scope.origin) {
    if (!url.href.startsWith(scope.href) || url.pathname.startsWith('/__/')) return;
    if (url.pathname.startsWith(dataPath)) {
      event.respondWith(cacheFirst(request, dataCache));
    } else {
      event.respondWith(networkFirst(
        request, shellCache, request.mode === 'navigate' ? indexPage : null));
    }
  } else if (cdnHosts.has(url.hostname)) {
    event.respondWith(cacheFirst(request, cdnCache));
  }
});
