// Deixa o jogo abrir sem internet. Com internet, sempre busca a versão nova.
const CACHE = 'lifebound';

const daqui = (url) => url.startsWith(self.registration.scope);

self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', (e) => e.waitUntil(self.clients.claim()));

self.addEventListener('message', (e) => {
  const urls = [...new Set(e.data)].filter(daqui);
  e.waitUntil(
    caches.open(CACHE).then((c) => Promise.allSettled(urls.map((u) => c.add(u)))),
  );
});

self.addEventListener('fetch', (e) => {
  if (e.request.method !== 'GET' || !daqui(e.request.url)) return;
  e.respondWith((async () => {
    const cache = await caches.open(CACHE);
    try {
      const resposta = await fetch(e.request, { cache: 'no-cache' });
      if (resposta.ok) e.waitUntil(cache.put(e.request, resposta.clone()));
      return resposta;
    } catch (erro) {
      const salvo = await cache.match(e.request, { ignoreSearch: true });
      if (salvo) return salvo;
      throw erro;
    }
  })());
});
