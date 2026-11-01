// Service worker: makes the game work offline once it has been opened once,
// and lets Chrome on Android offer "Install app".
//
// Strategy: the page and the media manifests are network-first (so a new
// deploy, or newly generated voices, music and pictures, show up on the next
// launch); everything else (hashed JS, icons, audio and art files) is
// cache-first, so the game keeps working offline.
//
// Installing fetches only the small app shell. The game offers the complete
// painted-art and recorded-audio catalogues later (see src/core/offline.ts),
// after the first screen has settled and only on a connection that is not
// Data Saver or mobile data, and they are fetched two at a time so they never
// crowd out what the child is playing right now. Anything the child does use
// is cached as it is fetched, so places already visited always work offline.
// Bump VERSION if you ever need to force-clear old caches.
const VERSION = 'pm-v8-accessory-workshop';

const ART_FILE = /^[\w./-]+\.(?:webp|png)$/;
const AUDIO_FILE = /^(voice|music|sfx)\/[\w-]+\.mp3$/;

/** Fetch `files` (relative to `base`) into the cache, `lanes` at a time. Failures retry at the next launch. */
async function precache(files, base, accept, lanes = 2) {
  const list = [...new Set(files)].filter((file) => typeof file === 'string' && !file.includes('..') && accept.test(file));
  const cache = await caches.open(VERSION);
  let next = 0;
  let cached = 0;
  await Promise.all(Array.from({ length: lanes }, async () => {
    while (next < list.length) {
      const file = list[next++];
      const url = new URL(`${base}${file}`, self.registration.scope).href;
      try {
        if (!await cache.match(url)) {
          const response = await fetch(url);
          if (!response.ok) continue;
          await cache.put(url, response);
        }
        cached++;
      } catch { /* a temporary failure is retried at the next launch */ }
    }
  }));
  return { cached, total: list.length };
}

self.addEventListener('message', (event) => {
  const { type, files } = event.data || {};
  if (!Array.isArray(files)) return;
  if (type === 'CACHE_ART') {
    event.waitUntil(precache(files, './art/', ART_FILE).then((result) => event.ports[0]?.postMessage({ type: 'ART_CACHE_COMPLETE', ...result })));
  } else if (type === 'CACHE_AUDIO') {
    event.waitUntil(precache(files, './audio/', AUDIO_FILE).then((result) => event.ports[0]?.postMessage({ type: 'AUDIO_CACHE_COMPLETE', ...result })));
  }
});

// Initial scripts load before a new worker controls the page. Precache the
// hashed build from the saved HTML so a first visit also works offline.
async function cacheBuild(cache) {
  const page = await cache.match('./');
  if (!page) throw new Error('Missing offline game shell');
  const html = await page.text();
  const files = [...html.matchAll(/\b(?:src|href)=["']([^"']+\.(?:js|css)(?:\?[^"']*)?)["']/gi)]
    .map(match => new URL(match[1], self.registration.scope))
    .filter(url => url.origin === self.location.origin)
    .map(url => url.href);
  await cache.addAll([...new Set(files)]);
}

self.addEventListener('install', (event) => {
  event.waitUntil(
    caches
      .open(VERSION)
      .then(async (c) => {
        await c.addAll(['./', './manifest.webmanifest', './icons/icon-192.png', './icons/icon-512.png']);
        await cacheBuild(c);
        // Audio and art may be absent in a source-only build; the game has fallbacks for both. Only
        // their small catalogues are fetched now; the files themselves come later (see above).
        await c.add('./audio/manifest.json').catch(() => {});
        await c.add('./art/manifest.json').catch(() => {});
      })
      .then(() => self.skipWaiting()),
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches
      .keys()
      .then((keys) => Promise.all(keys.filter((k) => k !== VERSION).map((k) => caches.delete(k))))
      .then(() => self.clients.claim()),
  );
});

self.addEventListener('fetch', (event) => {
  const req = event.request;
  if (req.method !== 'GET' || new URL(req.url).origin !== self.location.origin) return;

  if (req.mode === 'navigate') {
    event.respondWith(
      fetch(req)
        .then((res) => {
          const copy = res.clone();
          caches.open(VERSION).then((c) => c.put('./', copy));
          return res;
        })
        .catch(() => caches.match('./')),
    );
    return;
  }

  if (new URL(req.url).pathname.endsWith('manifest.json')) {
    event.respondWith(
      fetch(req)
        .then((res) => {
          if (res.ok) {
            const copy = res.clone();
            caches.open(VERSION).then((c) => c.put(req, copy));
          }
          return res;
        })
        .catch(() => caches.match(req)),
    );
    return;
  }

  event.respondWith(
    // Vite serves module scripts with Vary: Origin. Precache requests have no
    // Origin header, while browser module requests do. These are the same
    // same-origin static build files, so ignore that variation for JS/CSS only.
    caches.match(req, { ignoreVary: /\.(?:js|css)$/.test(new URL(req.url).pathname) }).then(
      (hit) =>
        hit ||
        fetch(req).then((res) => {
          if (res.ok) {
            const copy = res.clone();
            caches.open(VERSION).then((c) => c.put(req, copy));
          }
          return res;
        }),
    ),
  );
});
