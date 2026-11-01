#!/usr/bin/env node
/**
 * First-run weight and politeness of a production build. A child on a phone should reach the painted
 * title quickly, and nothing the game does for offline play may compete with that.
 *  - bytes downloaded before the game reports ready stay within BOOT_BUDGET_MB;
 *  - the whole first minute stays within TOTAL_BUDGET_MB (catches a large new asset in the boot path);
 *  - the service worker has not cached any art or audio during the first seconds after ready, and
 *    does not download the offline copy at all on Data Saver or mobile data.
 *
 *   npm run build && npm run preview -- --port 4173
 *   node scripts/check-boot.mjs [--url http://127.0.0.1:4173/]
 *
 * Needs Playwright (set PLAYWRIGHT_MODULE to an installed copy).
 */
import assert from 'node:assert/strict';

const argv = process.argv.slice(2);
const flag = (name, fallback) => {
  const i = argv.indexOf(`--${name}`);
  return i >= 0 && argv[i + 1] ? argv[i + 1] : fallback;
};
const BASE = flag('url', 'http://127.0.0.1:4173/');
const BOOT_BUDGET_MB = 2.5;
const TOTAL_BUDGET_MB = 11;
const { chromium } = await import(process.env.PLAYWRIGHT_MODULE ?? 'playwright');
const browser = await chromium.launch({ executablePath: process.env.CHROMIUM_PATH || undefined, args: ['--use-gl=swiftshader', '--enable-unsafe-swiftshader', '--autoplay-policy=no-user-gesture-required'] });

/** Open the game, returning bytes at the moment it was ready and the cache contents over time. */
async function boot(label, init, watchMs) {
  const ctx = await browser.newContext({ viewport: { width: 1280, height: 720 } });
  if (init) await ctx.addInitScript(init);
  const page = await ctx.newPage();
  const cdp = await ctx.newCDPSession(page);
  await cdp.send('Network.enable');
  let bytes = 0;
  cdp.on('Network.loadingFinished', (e) => {
    bytes += e.encodedDataLength;
  });
  const errors = [];
  page.on('pageerror', (e) => errors.push(e.message));
  await page.goto(`${BASE}?renderer=canvas`);
  await page.waitForFunction(() => window.pm?.ready, null, { timeout: 90000 });
  const atReady = bytes;
  const t0 = Date.now();
  const cached = async () =>
    page.evaluate(async () => {
      const name = (await caches.keys()).find((k) => k.startsWith('pm-'));
      if (!name) return { art: 0, audio: 0 };
      const keys = (await (await caches.open(name)).keys()).map((r) => r.url);
      return { art: keys.filter((u) => u.includes('/art/') && !u.endsWith('manifest.json')).length, audio: keys.filter((u) => u.includes('/audio/') && !u.endsWith('manifest.json')).length };
    });
  const early = [];
  while (Date.now() - t0 < Math.min(8000, watchMs)) {
    await page.waitForTimeout(1000);
    early.push(await cached());
  }
  await page.waitForTimeout(Math.max(0, watchMs - (Date.now() - t0)));
  const late = await cached();
  const total = bytes;
  assert.deepEqual(errors, [], `${label}: page errors ${errors.join('; ')}`);
  await ctx.close();
  return { atReady, total, early, late };
}

const open = await boot('open connection', null, 45000);
const mb = (n) => (n / 1048576).toFixed(2);
console.log(`open connection: ${mb(open.atReady)} MB before ready, ${mb(open.total)} MB in the first 45 s; cached after 45 s: ${JSON.stringify(open.late)}`);
assert.ok(open.atReady / 1048576 <= BOOT_BUDGET_MB, `boot path is ${mb(open.atReady)} MB; budget ${BOOT_BUDGET_MB} MB`);
assert.ok(open.total / 1048576 <= TOTAL_BUDGET_MB, `first minute is ${mb(open.total)} MB; budget ${TOTAL_BUDGET_MB} MB`);
assert.ok(open.early.every((c) => c.art === 0 && c.audio === 0), `the worker cached art/audio too early: ${JSON.stringify(open.early)}`);
assert.ok(open.late.art > 0 && open.late.audio > 0, `the offline copy never arrived on an open connection: ${JSON.stringify(open.late)}`);

for (const [label, connection] of [
  ['Data Saver', { saveData: true, effectiveType: '4g' }],
  ['mobile data', { type: 'cellular', effectiveType: '4g' }],
]) {
  const r = await boot(label, `Object.defineProperty(navigator,'connection',{value:${JSON.stringify(connection)},configurable:true})`, 30000);
  console.log(`${label}: ${mb(r.total)} MB in the first 30 s; cached art/audio: ${JSON.stringify(r.late)}`);
  assert.equal(r.late.audio, 0, `${label}: the worker downloaded audio in the background`);
  assert.equal(r.late.art, 0, `${label}: the worker downloaded art in the background`);
}
console.log('boot checks passed');
await browser.close();
