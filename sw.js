// Spend Control service worker: keeps the app itself available offline.
// Your data is never cached here; it lives in the app's own storage and your cloud database.
const VERSION = 'sc-v11';
const SHELL = ['./', 'index.html', 'config.js', 'manifest.webmanifest', 'supabase.js',
  'icon-192.png?v=9', 'icon-512.png?v=9', 'apple-touch-icon.png?v=9',
  'inter-latin-400-normal.woff2', 'inter-latin-500-normal.woff2', 'inter-latin-600-normal.woff2', 'inter-latin-700-normal.woff2',
  'inter-tight-latin-300-normal.woff2', 'inter-tight-latin-400-normal.woff2', 'inter-tight-latin-600-normal.woff2', 'inter-tight-latin-700-normal.woff2'];
self.addEventListener('install', e => { e.waitUntil(caches.open(VERSION).then(c => c.addAll(SHELL))); });
self.addEventListener('activate', e => {
  e.waitUntil(caches.keys().then(keys => Promise.all(keys.filter(k => k !== VERSION).map(k => caches.delete(k)))).then(() => self.clients.claim()));
});
self.addEventListener('message', e => { if (e.data === 'skip') self.skipWaiting(); });
const withTimeout = (p, ms) => Promise.race([p, new Promise((_, rej) => setTimeout(() => rej(new Error('timeout')), ms))]);
self.addEventListener('fetch', e => {
  const req = e.request;
  if (req.method !== 'GET') return;
  const url = new URL(req.url);
  if (url.origin !== self.location.origin) return;
  const fresh = req.mode === 'navigate' || /\/(index\.html|config\.js)?$/.test(url.pathname) || /\/(config\.js|manifest\.webmanifest)$/.test(url.pathname);
  if (fresh) {
    e.respondWith(withTimeout(fetch(req), 4000).then(res => {
      if (res.ok) { const copy = res.clone(); caches.open(VERSION).then(c => c.put(req, copy)); }
      return res;
    }).catch(() => caches.match(req).then(m => m || caches.match('index.html'))));
    return;
  }
  e.respondWith(caches.match(req).then(m => m || fetch(req).then(res => {
    if (res.ok) { const copy = res.clone(); caches.open(VERSION).then(c => c.put(req, copy)); }
    return res;
  })));
});
