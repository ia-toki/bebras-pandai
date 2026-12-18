// Offline support for the Bebras Pandai PWA.
//
// - App files: network first, so a new deploy is picked up while online; the
//   cached copy is used offline. `precache.json` (written by `make build_web`)
//   lists them so the app opens offline after the first visit.
// - Catalog PDFs and PDF.js: installed together, read from the offline cache.
// - Task images and Google Fonts: cached as they are viewed.
// Sign-in, weekly quizzes, and Firestore data still need a connection.
const scope = new URL(self.registration.scope);
const cachePrefix = `bebras-pandai:${scope.href}:`;
const shellCache = `${cachePrefix}shell-v3`;
const pdfRevision = '__PDF_REVISION__';
const pdfCache = `${cachePrefix}pdf-${pdfRevision}`;
const dataCache = `${cachePrefix}data-v1`;
const cdnCache = `${cachePrefix}cdn-v1`;
const currentCaches = [shellCache, pdfCache, dataCache, cdnCache];
const offlinePage = new URL('offline.html', scope).href;
const indexPage = new URL('index.html', scope).href;
const dataPath = new URL('data/', scope).pathname;
const isPdfAsset = (path) => path.startsWith('data/pdfs/') || path.startsWith('pdfjs/');
const cdnHosts = new Set(['www.gstatic.com', 'fonts.gstatic.com', 'fonts.googleapis.com']);

async function precacheBooks(files) {
  const cache = await caches.open(pdfCache);
  // Resume an interrupted install without downloading completed batches again.
  const saved = new Set((await cache.keys()).map((request) => request.url));
  const missing = files.map((file) => new URL(file, scope).href)
    .filter((url) => !saved.has(url));
  for (let i = 0; i < missing.length; i += 16) {
    await cache.addAll(missing.slice(i, i + 16).map(
      (url) => new Request(url, { cache: 'reload' })));
  }
}

self.addEventListener('install', (event) => {
  event.waitUntil((async () => {
    const cache = await caches.open(shellCache);
    await cache.addAll([offlinePage, indexPage, scope.href].map(
      (url) => new Request(url, { cache: 'reload' })));
    // Local flutter run builds have no precache list. In a packaged build,
    // a failed download must leave the previous worker active for a retry.
    if (!pdfRevision.startsWith('__')) {
      const response = await fetch(new URL('precache.json', scope), { cache: 'no-cache' });
      if (!response.ok) throw new Error('Precache manifest unavailable');
      const files = await response.json();
      await cache.addAll(files.filter((file) => !isPdfAsset(file)).map(
        (file) => new Request(new URL(file, scope), { cache: 'reload' })));
      // FlutterFire loads these even in guest mode, before the first page
      // is controlled by this worker. Match firebase_core_web's SDK version.
      const cdn = await caches.open(cdnCache);
      await cdn.addAll(['app', 'auth', 'firestore', 'messaging', 'storage'].map(
        (name) => `https://www.gstatic.com/firebasejs/10.8.1/firebase-${name}.js`));
      await precacheBooks(files.filter(isPdfAsset));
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

async function readPdfAsset(request) {
  const cache = await caches.open(pdfCache);
  // Each book uses the same viewer HTML with a different ?file= parameter.
  const cached = await cache.match(request, { ignoreSearch: true });
  if (!cached) return fetch(request);
  // Serve the complete local file, even on hosts that advertise range support.
  // Recreate the response so .html redirects do not override the viewer URL.
  const headers = new Headers(cached.headers);
  headers.delete('accept-ranges');
  return new Response(cached.body, { headers });
}

self.addEventListener('fetch', (event) => {
  const { request } = event;
  if (request.method !== 'GET') return;
  const url = new URL(request.url);

  if (url.origin === scope.origin) {
    if (!url.href.startsWith(scope.href) || url.pathname.startsWith('/__/')) return;
    if (isPdfAsset(url.pathname.slice(scope.pathname.length))) {
      event.respondWith(readPdfAsset(request));
    } else if (request.headers.has('range')) {
      return;
    } else if (url.pathname.startsWith(dataPath)) {
      event.respondWith(cacheFirst(request, dataCache));
    } else {
      event.respondWith(networkFirst(
        request, shellCache, request.mode === 'navigate' ? indexPage : null));
    }
  } else if (cdnHosts.has(url.hostname)) {
    event.respondWith(cacheFirst(request, cdnCache));
  }
});
