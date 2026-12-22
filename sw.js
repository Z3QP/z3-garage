// Offline-Cache für die App-Hülle. Daten liegen verschlüsselt in IndexedDB, nicht hier.
const C='z3garage-v13';
const SHELL=['./','index.html','manifest.json','icon.svg','icon-180.png','icon-512.png','car-640.webp','car-1280.webp'];
self.addEventListener('install',e=>e.waitUntil(caches.open(C).then(c=>c.addAll(SHELL.map(u=>new Request(u,{cache:'reload'})))).then(()=>self.skipWaiting())));
self.addEventListener('activate',e=>e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(x=>x!==C).map(x=>caches.delete(x)))).then(()=>self.clients.claim())));
self.addEventListener('fetch',e=>{
 const u=new URL(e.request.url);if(e.request.method!=='GET')return;
 if(u.hostname.endsWith('supabase.co'))return; // Abgleich nie cachen
 const lib=/cdn\.jsdelivr\.net|cdnjs\.cloudflare\.com|fonts\.(googleapis|gstatic)\.com/.test(u.hostname);
 if(u.origin===location.origin){ // Netz zuerst, sonst Cache
  e.respondWith(fetch(u.href,{cache:'no-cache'}).then(r=>{const cp=r.clone();caches.open(C).then(c=>c.put(e.request,cp));return r}).catch(()=>caches.match(e.request).then(r=>r||caches.match('index.html'))));
 }else if(lib){ // feste Versionen: Cache zuerst
  e.respondWith(caches.match(e.request).then(r=>r||fetch(e.request).then(n=>{const cp=n.clone();caches.open(C).then(c=>c.put(e.request,cp));return n})));
 }
});
