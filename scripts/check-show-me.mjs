#!/usr/bin/env node
/**
 * The "show me" hand (src/ui/handDemo.ts). Checks, with real pointer input in headless Chromium:
 *  - every story room can demonstrate its next move, on screen, in every Play Style (or one room per
 *    kind with --quick);
 *  - the demonstration starts by itself the first time a kind of room is opened (Little Tinker and
 *    Fixer), only once, and is remembered in the profile;
 *  - being stuck for ~8 s shows it again for Little Tinker;
 *  - touching the board cancels it;
 *  - Engineers get nothing unprompted, but the "?" strong-clue tier shows it.
 *
 *   npm run dev                                   # in another terminal (the check imports the game's own modules)
 *   node scripts/check-show-me.mjs [--url http://127.0.0.1:5173/] [--quick]
 *
 * Needs Playwright (set PLAYWRIGHT_MODULE to an installed copy). The Canvas renderer keeps it fast.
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
page.on('console', (m) => {
  if (m.type() === 'error' && !/favicon|Failed to load resource/.test(m.text())) errors.push(`console: ${m.text()}`);
});

await page.goto(`${BASE}?scene=shop&renderer=canvas`);
await page.waitForFunction(() => window.pm?.ready && window.pm.scene === 'shop', null, { timeout: 90000 });

const setStyle = (style) =>
  page.evaluate(async (s) => {
    const save = await import('/src/core/save.ts');
    save.profile().style = s;
    save.profile().flags = [];
  }, style);
const enter = async (kind, id) => {
  await page.evaluate(([k, rid]) => window.pm.dev.go(`room-${k}`, { launch: { roomId: rid, mode: 'story' } }), [kind, id]);
  await page.waitForFunction((rid) => window.pm.room?.roomId === rid, id, { timeout: 60000 });
};
const state = () =>
  page.evaluate(async () => {
    const save = await import('/src/core/save.ts');
    const sc = window.pm.game.scene.getScenes(true)[0];
    return { playing: !!sc.demo?.playing, flags: save.profile().flags.filter((f) => f.startsWith('demo:')), idle: Math.round(sc.idle * 10) / 10 };
  });

// ── 1. every room can demonstrate, on screen, in every style ──
const rooms = await page.evaluate(async () => (await import('/src/content/index.ts')).STORY_ROOMS.map((r) => ({ id: r.id, kind: r.kind })));
const seen = new Set();
const chosen = QUICK ? rooms.filter((r) => !seen.has(r.kind) && seen.add(r.kind)) : rooms;
let checked = 0;
for (const style of ['tinker', 'fixer', 'engineer']) {
  await setStyle(style);
  for (const r of chosen) {
    await enter(r.kind, r.id);
    await page.waitForTimeout(350);
    const info = await page.evaluate(() => {
      const sc = window.pm.game.scene.getScenes(true)[0];
      let hint = null;
      let err = null;
      try {
        hint = sc.hintTarget();
      } catch (e) {
        err = String(e.message ?? e);
      }
      return { hint, err, started: sc.playDemo(1) };
    });
    assert.equal(info.err, null, `${r.id} (${style}): hintTarget threw ${info.err}`);
    assert.ok(info.started, `${r.id} (${style}): no demonstration available at the start`);
    for (const p of [info.hint?.from, info.hint?.to].filter(Boolean)) {
      assert.ok(p.x >= 0 && p.x <= 1280 && p.y >= 0 && p.y <= 720, `${r.id} (${style}): hint ${JSON.stringify(p)} is off screen`);
    }
    checked++;
  }
}
console.log(`ok: ${checked} room × style combinations can demonstrate their next move`);

// ── 2. first visit (Tinker): by itself, once, remembered ──
await setStyle('tinker');
await enter('gear', '1-2');
await page.waitForTimeout(2000);
assert.equal((await state()).playing, false, 'no demonstration in the first two seconds');
await page.waitForTimeout(3600);
let s = await state();
assert.equal(s.playing, true, 'first-visit demonstration plays');
assert.deepEqual(s.flags, ['demo:gear'], 'the kind is remembered in the profile');

// ── 2b. the idle trigger (~8 s) must not restart a glove that is already demonstrating ──
const still = await page.evaluate(
  () =>
    new Promise((resolve) => {
      const sc = window.pm.game.scene.getScenes(true)[0];
      const before = sc.demo.hand;
      setTimeout(() => resolve({ playing: !!sc.demo.playing, same: sc.demo.hand === before, idle: sc.idle }), 2800);
    }),
);
assert.ok(still.idle > 8, `expected to be past the idle trigger, idle=${still.idle}`);
assert.ok(still.playing && still.same, 'an automatic trigger restarted the demonstration that was already playing');

// ── 3. a touch cancels it ──
await page.mouse.click(400, 250);
await page.waitForTimeout(300);
assert.equal((await state()).playing, false, 'touching the board cancels the demonstration');

// ── 4. a known kind does not repeat; being stuck does (Tinker, ~8 s) ──
await enter('gear', '1-5');
await page.waitForTimeout(5800);
assert.equal((await state()).playing, false, 'a known kind does not repeat the first-visit demonstration');
let idleSeen = null;
for (let i = 0; i < 40 && !idleSeen; i++) {
  s = await state();
  if (s.playing) idleSeen = s;
  else await page.waitForTimeout(250);
}
assert.ok(idleSeen, 'Little Tinker: stuck for a while shows the move again');
assert.ok(idleSeen.idle >= 7.5 && idleSeen.idle <= 10.5, `shown at about 8 s of being stuck (saw ${idleSeen.idle})`);

// ── 5. Engineer: nothing by itself; the "?" strong clue shows it ──
await setStyle('engineer');
await enter('gear', '1-2');
await page.waitForTimeout(6500);
s = await state();
assert.equal(s.playing, false, 'Engineers get no unprompted demonstration');
assert.deepEqual(s.flags, []);
const tiers = await page.evaluate(() => {
  const sc = window.pm.game.scene.getScenes(true)[0];
  return [0, 1, 2].map(() => {
    sc.requestHint();
    return !!sc.demo?.playing;
  });
});
assert.deepEqual(tiers, [false, false, true], 'only the strong-clue tier of "?" shows the hand');

// ── 6. Fixer: first visit shows it too ──
await setStyle('fixer');
await enter('cam', '2-6');
await page.waitForTimeout(5600);
s = await state();
assert.equal(s.playing, true);
assert.deepEqual(s.flags, ['demo:cam']);

assert.deepEqual(errors, [], `no page errors, got ${errors.join('; ')}`);
console.log('show-me checks passed');
await browser.close();
