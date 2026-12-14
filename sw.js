const C="dh-v3";const F=["./","index.html","manifest.webmanifest","icon-192.png","icon-512.png"];
self.addEventListener("install",e=>{e.waitUntil(caches.open(C).then(c=>c.addAll(F)));self.skipWaiting()});
self.addEventListener("activate",e=>{e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(x=>x!==C).map(x=>caches.delete(x)))));self.clients.claim()});
const put=(rq,r)=>{if(r&&(r.ok||r.type==="opaque")){const cp=r.clone();caches.open(C).then(c=>c.put(rq,cp)).catch(()=>{})}return r};
self.addEventListener("fetch",e=>{const rq=e.request;if(rq.method!=="GET")return;const u=new URL(rq.url);
 if(u.pathname.includes("/api/"))return;
 if(/\/img\/|fonts\.(googleapis|gstatic)\.com/.test(rq.url)){e.respondWith(caches.match(rq).then(h=>h||fetch(rq).then(r=>put(rq,r)).catch(()=>h)));return}
 e.respondWith(fetch(rq).then(r=>u.origin===location.origin?put(rq,r):r).catch(()=>caches.match(rq).then(r=>r||caches.match("index.html"))))});
