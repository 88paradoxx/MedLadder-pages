(function () {
  'use strict';

  // Meta Pixel: analytics-loader.js runs on every page (including the static
  // pages that never load app.js). meta-pixel-init.js (tiny, self-hosted) is
  // injected now so the fbq() stub exists early and queues events; the heavy
  // fbevents.js library loads later, together with GA4, in load() below.
  // Website only: the Android app bundles these same pages (served from
  // https://localhost inside the app), so the pixel is skipped there and app
  // users never show up as website visitors or website purchases.
  var C = window.Capacitor;
  var inApp = location.hostname === 'localhost' ||
    !!(C && typeof C.isNativePlatform === 'function' && C.isNativePlatform());
  var pixel = null;
  if (!inApp) {
    pixel = document.createElement('script');
    pixel.async = true;
    pixel.src = '/meta-pixel-init.js';
    document.head.appendChild(pixel);
  }

  // GA4 (~190 KB) and Meta's fbevents.js (~260 KB) are not needed for
  // anything on screen, so they load after the
  // page has painted: on the first tap, scroll or key press, or 4 s after the
  // page finishes loading, whichever comes first. The gtag() stub in
  // gtag-init.js (and the fbq() stub) queue every event until then, so nothing is lost.
  var done = false;
  var EVENTS = ['pointerdown', 'keydown', 'scroll', 'touchstart'];
  function load() {
    if (done) return;
    done = true;
    EVENTS.forEach(function (e) { window.removeEventListener(e, load, true); });
    var script = document.createElement('script');
    script.async = true;
    script.src = 'https://www.googletagmanager.com/gtag/js?id=G-P5VJLV9KRH';
    script.referrerPolicy = 'strict-origin-when-cross-origin';
    document.head.appendChild(script);
    // fbevents.js must arrive after the stub, so wait for it if needed.
    if (!inApp) {
      if (window.fbq) loadFbevents();
      else pixel.addEventListener('load', loadFbevents, { once: true });
    }
  }
  function loadFbevents() {
    var fb = document.createElement('script');
    fb.async = true;
    fb.src = 'https://connect.facebook.net/en_US/fbevents.js';
    document.head.appendChild(fb);
  }
  EVENTS.forEach(function (e) { window.addEventListener(e, load, { capture: true, passive: true, once: true }); });
  function later() { setTimeout(load, 4000); }
  if (document.readyState === 'complete') later();
  else window.addEventListener('load', later, { once: true });
  // Leaving before then: still send the queued page view.
  document.addEventListener('visibilitychange', function () { if (document.visibilityState === 'hidden') load(); });
}());
