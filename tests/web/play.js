// Opens the web build in Chromium and plays the beginning with real touches.
// node tests/web/play.js <out folder> [width height]
const { chromium } = require('playwright'); const http = require('http'), fs = require('fs'), path = require('path');
const [out, w = 1280, h = 720] = process.argv.slice(2); const root = path.join(__dirname, '../../docs');
const types = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.png': 'image/png' };
(async () => {
  const srv = http.createServer((q, r) => { let f = path.join(root, decodeURI(q.url.split('?')[0])); if (fs.existsSync(f) && fs.statSync(f).isDirectory()) f += '/index.html'; if (!fs.existsSync(f)) { r.writeHead(404); return r.end(); } r.writeHead(200, { 'content-type': types[path.extname(f)] || 'application/octet-stream' }); fs.createReadStream(f).pipe(r); }).listen(0);
  const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--autoplay-policy=no-user-gesture-required'] });
  const c = await b.newContext({ viewport: { width: +w, height: +h }, hasTouch: true }); const p = await c.newPage(); const bad = [];
  p.on('console', m => { if (m.type() === 'error' || /ERROR|SCRIPT/.test(m.text())) bad.push(m.text().slice(0, 300)); }); p.on('pageerror', e => bad.push('page: ' + e.message));
  const t0 = Date.now(); await p.goto(`http://localhost:${srv.address().port}/`);
  await p.waitForFunction(() => { const s = document.getElementById('status'); return !s || getComputedStyle(s).display === 'none' || s.style.visibility === 'hidden'; }, { timeout: 90000 }); console.log('started in', Date.now() - t0, 'ms');
  let n = 0; const shot = async (s) => { await p.waitForTimeout(s * 1000); await p.screenshot({ path: `${out}/web_${w}_${n++}.png` }); };
  const tap = (x, y) => p.touchscreen.tap(+w * x, +h * y);
  await shot(5); await tap(.5, .5 + 74 / 720); await shot(9); await tap(1 - 66 / 1280 * (1280 / w) , 66 / 720); await shot(9);
  await p.reload(); await p.waitForTimeout(8000); await shot(1);      // the story goes on where it was
  const kept = await p.evaluate(() => localStorage.getItem('pocket-godot') || ''); if (!kept.includes('prologue')) bad.push('progress was not kept');
  await tap(.5, .5 + 74 / 720); await shot(5);
  console.log('errors:', bad.length); bad.slice(0, 6).forEach(x => console.log(x)); await b.close(); srv.close(); process.exit(bad.length ? 1 : 0);
})();
