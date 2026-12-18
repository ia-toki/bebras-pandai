if (
  window.matchMedia?.("(display-mode: standalone)").matches ||
  window.navigator.standalone === true
) {
  window.location.replace("app/#/onboarding");
}

function detectDevice({ userAgent, userAgentData, maxTouchPoints }) {
  const platform = userAgentData?.platform || "";

  if (/Android/i.test(platform) || /Android/i.test(userAgent)) return "android";
  if (/iPhone|iPad|iPod|iOS/i.test(platform) || /iPhone|iPad|iPod/i.test(userAgent)) {
    return "ios";
  }
  // iPadOS can report a Mac desktop user agent.
  if (/Macintosh/i.test(userAgent) && maxTouchPoints > 1) return "ios";

  return "web";
}

// True when the browser can follow the steps shown for this device.
// Android steps use Chrome, iPhone steps use Safari, and the computer steps
// cover Chrome, Edge, and Safari (Firefox cannot install web apps).
function supportsSteps(device, userAgent) {
  if (device === "android") {
    return /Chrome\//.test(userAgent) &&
      !/SamsungBrowser|EdgA|OPR|Firefox|YaBrowser|UCBrowser|MiuiBrowser|HeyTapBrowser|; wv\)/.test(userAgent);
  }
  if (device === "ios") {
    return /Safari\//.test(userAgent) &&
      !/CriOS|FxiOS|EdgiOS|OPiOS|GSA\/|FBAN|FBAV|Instagram|Line\//.test(userAgent);
  }
  return !/Firefox\//.test(userAgent);
}

const device = detectDevice(navigator);
document.documentElement.dataset.device = device;
if (!supportsSteps(device, navigator.userAgent)) {
  document.documentElement.dataset.browser = "other";
}

// Android: offer a link that reopens this page in Chrome.
document.addEventListener("DOMContentLoaded", () => {
  const link = document.querySelector(".open-in-chrome");
  if (!link) return;
  const { protocol, host, pathname, search } = window.location;
  link.href = `intent://${host}${pathname}${search}#Intent;scheme=${protocol.slice(0, -1)};package=com.android.chrome;end`;
});

// Hide the bottom "offline" bar once the install guide is on screen.
document.addEventListener("DOMContentLoaded", () => {
  const hint = document.querySelector(".offline-hint");
  const guide = document.getElementById("panduan");
  if (!hint || !guide || !("IntersectionObserver" in window)) return;
  new IntersectionObserver(([entry]) => {
    hint.classList.toggle("is-hidden", entry.isIntersecting);
  }, { rootMargin: "0px 0px -40% 0px" }).observe(guide);
});
