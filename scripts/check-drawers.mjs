#!/usr/bin/env node
/**
 * The parts drawer is only drawn when something belongs in it (RoomBase.settleTray). For every story
 * room in every Play Style this checks that the drawer is visible exactly when a draggable rests in it,
 * the room laid parts out in it (`traySpots`) or the room keeps it for its own controls (`keepTray`),
 * and that no room ends up with a visible, empty drawer or a hidden one holding something.
 *
 *   npm run dev                                   # in another terminal (the check imports the game's own modules)
 *   node scripts/check-drawers.mjs [--url http://127.0.0.1:5173/] [--quick]
 *
 * `--quick` checks the first room of each kind. Needs Playwright (set PLAYWRIGHT_MODULE).
 */
import assert from 'node:assert/strict';

const argv = process.argv.slice(2);
const flag = (name, fallback) => {
  const i = argv.indexOf(`--${name}`);
  return i >= 0 && argv[i + 1] ? argv[i + 1] : fallback;
};
const BASE = flag('url', 'http://127.0.0.1:5173/');
const QUICK = argv.includes('--quick');
const { chromium } = await import(process.env.PLAYWRIGHT_MODULE ?? 'playwright');
const browser = await chromium.launch({ executablePath: process.env.CHROMIUM_PATH || undefined, args: ['--use-gl=swiftshader', '--enable-unsafe-swiftshader', '--autoplay-policy=no-user-gesture-required'] });
const page = await browser.newPage({ viewport: { width: 1280, height: 720 } });
const errors = [];
page.on('pageerror', (e) => errors.push(`pageerror: ${e.message}`));

await page.goto(`${BASE}?scene=shop&renderer=canvas`);
await page.waitForFunction(() => window.pm?.ready && window.pm.scene === 'shop', null, { timeout: 90000 });
const rooms = await page.evaluate(async () => (await import('/src/content/index.ts')).STORY_ROOMS.map((r) => ({ id: r.id, kind: r.kind })));
const seen = new Set();
const chosen = QUICK ? rooms.filter((r) => !seen.has(r.kind) && seen.add(r.kind)) : rooms;

let shown = 0;
let hidden = 0;
for (const style of ['tinker', 'fixer', 'engineer']) {
  await page.evaluate(async (s) => (await import('/src/core/save.ts')).profile().style = s, style);
  for (const r of chosen) {
    await page.evaluate(([k, id]) => window.pm.dev.go(`room-${k}`, { launch: { roomId: id, mode: 'story' } }), [r.kind, r.id]);
    await page.waitForFunction((id) => window.pm.room?.roomId === id, r.id, { timeout: 60000 });
    await page.waitForTimeout(350);
    const info = await page.evaluate(() => {
      const sc = window.pm.game.scene.getScenes(true)[0];
      const drawer = sc.children.list.find((o) => o.type === 'Graphics' && o.getData?.('tray'));
      const inRect = sc.draggables.some((d) => d.obj.active && Math.abs(d.obj.x - 640) <= sc.trayW / 2 + 40 && Math.abs(d.obj.y - 598) <= 96);
      return { visible: drawer?.visible ?? null, needed: !!(inRect || sc.trayAsked || sc.keepTray) };
    });
    assert.notEqual(info.visible, null, `${r.id} (${style}): no parts drawer found`);
    assert.equal(info.visible, info.needed, `${r.id} (${style}): the drawer is ${info.visible ? 'shown but empty' : 'hidden but needed'}`);
    if (info.visible) shown++;
    else hidden++;
  }
}
assert.deepEqual(errors, [], `no page errors, got ${errors.join('; ')}`);
console.log(`ok: ${shown + hidden} room × style combinations; drawer shown in ${shown}, hidden in ${hidden}`);
await browser.close();
