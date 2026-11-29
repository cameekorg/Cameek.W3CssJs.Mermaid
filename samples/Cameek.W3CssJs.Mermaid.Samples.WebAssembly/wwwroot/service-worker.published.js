self.importScripts('./service-worker-assets.js');

const scope = self.registration.scope;
const cachePrefix = `cameek-mermaid-samples-${scope}-`;
const cacheName = cachePrefix + self.assetsManifest.version;
const assets = self.assetsManifest.assets.filter(asset =>
    /\.(?:wasm|dll|pdb|blat|dat|html|m?js|json|css|woff2?|png|webmanifest|txt)$/.test(asset.url)
    && asset.url !== 'service-worker.js');
const assetUrls = new Set(assets.map(asset => new URL(asset.url, scope).href));

self.addEventListener('install', event => {
    // Cache the application shell and locally bundled assets as one published version.
    const requests = assets.map(asset => new Request(new URL(asset.url, scope), {
        integrity: asset.hash,
        cache: 'reload'
    }));
    event.waitUntil(caches.open(cacheName).then(cache => cache.addAll(requests)));
});

self.addEventListener('activate', event => {
    event.waitUntil((async () => {
        const keys = await caches.keys();
        await Promise.all(keys.filter(key => key.startsWith(cachePrefix) && key !== cacheName)
            .map(key => caches.delete(key)));
        await self.clients.claim();
    })());
});

self.addEventListener('fetch', event => {
    const request = event.request;
    if (request.method !== 'GET' || !request.url.startsWith(scope)) return;

    // Look up versioned static URLs by their manifest paths.
    const url = new URL(request.url);
    url.search = '';
    let cacheKey = url.href;
    if (!assetUrls.has(cacheKey)) {
        const relativePath = cacheKey.slice(scope.length);
        if (request.mode !== 'navigate' || relativePath.startsWith('_framework/')
            || relativePath.startsWith('_content/') || /\.[^/]+$/.test(relativePath)) return;
        // A navigation to a client-side route boots from the cached application shell.
        cacheKey = new URL('index.html', scope).href;
    }
    event.respondWith((async () => {
        const cache = await caches.open(cacheName);
        return await cache.match(cacheKey) || fetch(request);
    })());
});
