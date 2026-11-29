// Meta Pixel base code for MedLadder (Pixel ID 1566830645205626).
// Kept as an external file (not inline) so the site's CSP needs no extra
// sha256 hash: 'self' covers it. Loaded on every page via analytics-loader.js.
// This file only sets up the fbq() stub and queues init + PageView. The
// ~260 KB fbevents.js library is loaded later by analytics-loader.js (first
// tap/scroll/key, 4 s after load, or when the page is hidden), so it no longer
// competes with the page's own content for LCP. The stub queues every event
// until the library arrives, so nothing is lost.
(function () {
  'use strict';
  !function (f, n) {
    if (f.fbq) return;
    n = f.fbq = function () {
      n.callMethod ? n.callMethod.apply(n, arguments) : n.queue.push(arguments);
    };
    if (!f._fbq) f._fbq = n;
    n.push = n;
    n.loaded = !0;
    n.version = '2.0';
    n.queue = [];
  }(window);
  fbq('init', '1566830645205626');
  fbq('track', 'PageView');
}());
