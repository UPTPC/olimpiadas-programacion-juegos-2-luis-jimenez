const CACHE_NAME = 'proyecto-quimera-static-v1';

const PRECACHE_ASSETS = [
	'/',
	'/index.html',
	'/index.js',
	'/index.wasm',
	'/index.pck',
	'/manifest.webmanifest',
	'/icons/pwa_144.png',
	'/icons/pwa_180.png',
	'/icons/pwa_192.png',
	'/icons/pwa_512.png',
];

self.addEventListener('install', (event) => {
	self.skipWaiting();
	event.waitUntil(
		caches.open(CACHE_NAME).then((cache) =>
			Promise.allSettled(
				PRECACHE_ASSETS.map((asset) => cache.add(asset))
			)
		)
	);
});

self.addEventListener('activate', (event) => {
	event.waitUntil(
		caches.keys()
			.then((keys) =>
				Promise.all(
					keys
						.filter((key) => key !== CACHE_NAME)
						.map((key) => caches.delete(key))
				)
			)
			.then(() => self.clients.claim())
	);
});

self.addEventListener('fetch', (event) => {
	const req = event.request;
	if (req.method !== 'GET') {
		return;
	}

	const url = new URL(req.url);

	// Bypass total de /api/* para no interferir con cookies HttpOnly (pq_session)
	// ni con headers Cache-Control: no-store del backend.
	if (url.origin === self.location.origin && url.pathname.startsWith('/api/')) {
		return;
	}

	// No cachear peticiones cross-origin.
	if (url.origin !== self.location.origin) {
		return;
	}

	// No cachear el propio Service Worker ni el manifiesto para evitar versiones obsoletas.
	if (url.pathname === '/sw.js' || url.pathname === '/manifest.webmanifest') {
		return;
	}

	// Network-first con fallback a caché versionada para estáticos del juego.
	event.respondWith(
		fetch(req)
			.then((response) => {
				if (response && response.ok && response.type === 'basic') {
					const clone = response.clone();
					caches.open(CACHE_NAME).then((cache) => cache.put(req, clone));
				}
				return response;
			})
			.catch(() => caches.match(req))
	);
});
