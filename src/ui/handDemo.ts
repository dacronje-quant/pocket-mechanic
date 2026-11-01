/**
 * "Show me" hand: a cartoon glove that demonstrates the next move without a word. It taps where a
 * tap is needed, or picks something up and carries it to where it goes. Children who cannot read
 * (Little Tinker, GDD §3) learn every new mechanism from this, so it never depends on text.
 *
 * `planDemo` / `demoPoint` are pure (no Phaser) and unit-tested; `HandDemo` only draws the plan.
 */
import Phaser from 'phaser';
import { CM } from '../art/copperMoss';
import { ensureBasics } from '../art/textures';

export interface Point {
  x: number;
  y: number;
}

/** What to show: the part to lift (optional) and where the finger should end up. */
export interface DemoTarget {
  from?: Point;
  to: Point;
}

export interface DemoPlan {
  kind: 'tap' | 'drag';
  /** First contact: where a part is picked up, or the thing to tap. */
  press: Point;
  /** Where a carried part is put down (equal to `press` for a tap). */
  release: Point;
  /** Where the glove glides in from. */
  approach: Point;
  /** How high the carried part lifts over the middle of the path. */
  arc: number;
  /** Milliseconds for each phase of one loop. */
  ms: { approach: number; press: number; travel: number; release: number; hold: number; gap: number };
}

const SCREEN = { w: 1280, h: 720 };
const MARGIN = 28;
/** Under this distance a "drag" is really a tap in place. */
const MIN_DRAG = 40;

export const clampToScreen = (p: Point, margin = MARGIN): Point => ({
  x: Math.min(SCREEN.w - margin, Math.max(margin, p.x)),
  y: Math.min(SCREEN.h - margin, Math.max(margin, p.y)),
});

export function planDemo(target: DemoTarget): DemoPlan {
  const to = clampToScreen(target.to);
  const from = target.from ? clampToScreen(target.from) : undefined;
  const dist = from ? Math.hypot(to.x - from.x, to.y - from.y) : 0;
  const drag = !!from && dist >= MIN_DRAG;
  const press = drag && from ? from : to;
  // The glove arrives from the lower right, as if from the player's own hand.
  const approach = clampToScreen({ x: press.x + 110, y: press.y + 130 }, 4);
  return {
    kind: drag ? 'drag' : 'tap',
    press,
    release: to,
    approach,
    arc: drag ? Math.min(96, 34 + dist * 0.12) : 0,
    ms: {
      approach: 560,
      // A tap presses twice, so the second press takes the place of the carry.
      press: 200,
      travel: drag ? Math.round(Math.min(2000, Math.max(950, 700 + dist * 1.2))) : 520,
      release: 220,
      hold: 420,
      gap: 320,
    },
  };
}

/** Total length of one loop of the demonstration. */
export const demoLength = (plan: DemoPlan): number => Object.values(plan.ms).reduce((a, b) => a + b, 0);

/** Fingertip position `f` (0..1) of the way along a carry: a gentle lift over the middle. */
export function demoPoint(plan: DemoPlan, f: number): Point {
  const t = Math.min(1, Math.max(0, f));
  const x = plan.press.x + (plan.release.x - plan.press.x) * t;
  const y = plan.press.y + (plan.release.y - plan.press.y) * t - plan.arc * Math.sin(Math.PI * t);
  return { x, y };
}

// ───────────────────────────── drawing ─────────────────────────────

const GLOVE = 'pm-demo-glove';
/** The fingertip inside the glove texture: the texture's origin, so tapping is exact. */
const TIP = { x: 36, y: 6 };
const GLOVE_SIZE = { w: 100, h: 134 };

/** A white-gloved pointing hand with a copper cuff, drawn once and shared by every room. */
function ensureGlove(scene: Phaser.Scene): void {
  if (scene.textures.exists(GLOVE)) return;
  const g = scene.make.graphics({ x: 0, y: 0 }, false);
  const skin = 0xfff4dc;
  const shade = 0xe3cfa4;
  const part = (draw: () => void) => {
    g.fillStyle(skin, 1);
    draw();
  };
  const outline = (draw: () => void) => {
    g.lineStyle(3.2, CM.ink, 1);
    draw();
  };
  // index finger first: the fist overlaps its base
  part(() => g.fillRoundedRect(27, 4, 20, 72, 10));
  g.fillStyle(shade, 1);
  g.fillRoundedRect(27, 8, 7, 62, 4);
  outline(() => g.strokeRoundedRect(27, 4, 20, 72, 10));
  // thumb
  part(() => g.fillEllipse(17, 80, 19, 34));
  outline(() => g.strokeEllipse(17, 80, 19, 34));
  // fist
  part(() => g.fillRoundedRect(14, 52, 62, 52, 20));
  outline(() => g.strokeRoundedRect(14, 52, 62, 52, 20));
  // the three curled fingers
  for (const [x, y] of [[50, 60], [62, 66], [72, 76]] as const) {
    part(() => g.fillCircle(x, y, 11));
    outline(() => g.strokeCircle(x, y, 11));
  }
  g.fillStyle(skin, 1);
  g.fillRoundedRect(28, 54, 18, 14, 4);
  g.lineStyle(2.2, CM.ink, 0.55);
  g.lineBetween(28, 66, 46, 66);
  // highlight on the finger
  g.fillStyle(0xffffff, 0.75);
  g.fillEllipse(38, 22, 5, 20);
  // copper cuff with two rivets
  g.fillStyle(CM.copper, 1);
  g.fillRoundedRect(18, 100, 54, 28, 7);
  g.lineStyle(3.2, CM.ink, 1);
  g.strokeRoundedRect(18, 100, 54, 28, 7);
  g.fillStyle(CM.brass, 1);
  g.fillCircle(27, 114, 3.2);
  g.fillCircle(63, 114, 3.2);
  g.generateTexture(GLOVE, GLOVE_SIZE.w, GLOVE_SIZE.h);
  g.destroy();
}

const GOLD = 0xf1d391;

export class HandDemo {
  private hand?: Phaser.GameObjects.Image;
  private shadow?: Phaser.GameObjects.Image;
  private orb?: Phaser.GameObjects.Image;
  private goal?: Phaser.GameObjects.Image;
  private dots?: Phaser.GameObjects.Graphics;
  private driver?: Phaser.Tweens.Tween;
  private ripples = new Set<Phaser.GameObjects.Image>();
  private generation = 0;

  constructor(
    private readonly scene: Phaser.Scene,
    private readonly depth: number,
    private readonly calm: () => boolean,
  ) {}

  get playing(): boolean {
    return !!this.driver;
  }

  /**
   * Show `loops` repeats of the demonstration. `onDone` runs only when it finishes by itself, never
   * when it is cancelled (the player has touched the board, so the demonstration is over).
   */
  play(target: DemoTarget, opts: { loops?: number; onDone?: () => void } = {}): void {
    this.cancel();
    const scene = this.scene;
    if (!scene.sys.isActive()) return;
    ensureBasics(scene);
    ensureGlove(scene);
    const plan = planDemo(target);
    const loops = Math.max(1, opts.loops ?? 2);
    const length = demoLength(plan);
    const total = length * loops;
    const generation = ++this.generation;
    const calm = this.calm();

    this.dots = scene.add.graphics().setDepth(this.depth - 3).setAlpha(0);
    if (plan.kind === 'drag') {
      // dots along the route show where the carried part will go before the glove moves
      const dots = Math.max(4, Math.floor(Math.hypot(plan.release.x - plan.press.x, plan.release.y - plan.press.y) / 26));
      for (let i = 1; i < dots; i++) {
        const p = demoPoint(plan, i / dots);
        this.dots.fillStyle(CM.ink, 0.35).fillCircle(p.x, p.y + 1.5, 6.5);
        this.dots.fillStyle(GOLD, 0.95).fillCircle(p.x, p.y, 5);
      }
    }
    this.goal = scene.add.image(plan.release.x, plan.release.y, 'ring').setTint(GOLD).setDepth(this.depth - 2).setAlpha(0).setScale(0.9);
    this.orb = scene.add.image(plan.press.x, plan.press.y, 'glow').setDepth(this.depth - 1).setAlpha(0).setScale(0.9);
    if (!calm) this.orb.setBlendMode(Phaser.BlendModes.ADD);
    this.shadow = scene.add.image(0, 0, GLOVE).setOrigin(TIP.x / GLOVE_SIZE.w, TIP.y / GLOVE_SIZE.h).setDepth(this.depth - 0.5).setTint(0x000000).setAlpha(0);
    this.hand = scene.add.image(0, 0, GLOVE).setOrigin(TIP.x / GLOVE_SIZE.w, TIP.y / GLOVE_SIZE.h).setDepth(this.depth).setAlpha(0);

    const { ms } = plan;
    const t1 = ms.approach;
    const t2 = t1 + ms.press;
    const t3 = t2 + ms.travel;
    const t4 = t3 + ms.release;
    const t5 = t4 + ms.hold;
    let last = -1;
    const ease = Phaser.Math.Easing.Sine.InOut;
    const easeOut = Phaser.Math.Easing.Sine.Out;

    const pose = (m: number): void => {
      const hand = this.hand;
      if (!hand?.active) return;
      let pos: Point;
      let scale = 1;
      let alpha = 1;
      let carry = 0;
      if (m < t1) {
        const f = easeOut(m / ms.approach);
        pos = { x: plan.approach.x + (plan.press.x - plan.approach.x) * f, y: plan.approach.y + (plan.press.y - plan.approach.y) * f };
        alpha = Math.min(1, f * 2.2);
      } else if (m < t2) {
        pos = plan.press;
        scale = 1 - 0.13 * Math.sin(((m - t1) / ms.press) * Math.PI * 0.5);
      } else if (m < t3) {
        const f = (m - t2) / ms.travel;
        if (plan.kind === 'drag') {
          pos = demoPoint(plan, ease(f));
          scale = 0.87;
          carry = 1;
        } else {
          // a second tap in the same place
          pos = plan.press;
          const press = f > 0.35 && f < 0.7;
          scale = press ? 0.87 : 1;
        }
      } else if (m < t4) {
        pos = plan.release;
        scale = 0.87 + 0.13 * ((m - t3) / ms.release);
      } else if (m < t5) {
        pos = plan.release;
      } else {
        // slip away and fade
        const f = Math.min(1, (m - t5) / ms.gap);
        pos = { x: plan.release.x + 46 * f, y: plan.release.y + 60 * f };
        alpha = 1 - f;
      }
      hand.setPosition(pos.x, pos.y).setScale(scale).setAlpha(alpha);
      this.shadow?.setPosition(pos.x + 7, pos.y + 11).setScale(scale).setAlpha(alpha * 0.22);
      if (this.orb?.active) {
        this.orb.setPosition(pos.x, pos.y).setAlpha(carry ? 0.7 : 0);
        this.orb.setScale(0.85 + Math.sin(m / 90) * 0.06);
      }
      if (this.goal?.active) {
        const show = m > t1 * 0.6 && m < t4 + ms.hold * 0.8;
        this.goal.setAlpha(show ? 0.55 + Math.sin(m / 160) * 0.3 : 0);
        this.goal.setScale(1.05 + Math.sin(m / 190) * 0.12);
      }
      if (this.dots?.active) this.dots.setAlpha(m < t1 ? 0.9 * (m / t1) : m < t4 ? 0.9 : Math.max(0, 0.9 * (1 - (m - t4) / ms.hold)));
      // one-shot ripples at the moments of contact
      const fire = (at: number, where: Point) => {
        if (last < at && m >= at) this.ripple(where.x, where.y);
      };
      fire(t1, plan.press);
      if (plan.kind === 'drag') fire(t3, plan.release);
      else fire(t2 + ms.travel * 0.35, plan.press);
    };

    this.driver = scene.tweens.addCounter({
      from: 0,
      to: total,
      duration: total,
      ease: 'Linear',
      onUpdate: (tween) => {
        if (generation !== this.generation) return;
        const v = tween.getValue() ?? 0;
        const m = v % length;
        if (m < last) last = -1; // the next loop starts over
        pose(m);
        last = m;
      },
      onComplete: () => {
        if (generation !== this.generation) return;
        this.clear();
        opts.onDone?.();
      },
    });
  }

  /** The finger touched the board: stop at once, with a quick fade so nothing pops. */
  cancel(): void {
    if (!this.driver && !this.hand) return;
    ++this.generation;
    this.driver?.stop();
    this.driver = undefined;
    const fading = [this.hand, this.shadow, this.orb, this.goal, this.dots].filter((o): o is NonNullable<typeof o> => !!o?.active);
    this.hand = this.shadow = this.orb = this.goal = this.dots = undefined;
    if (!fading.length) return;
    this.scene.tweens.add({ targets: fading, alpha: 0, duration: 140, onComplete: () => fading.forEach((o) => o.destroy()) });
  }

  destroy(): void {
    ++this.generation;
    this.driver?.stop();
    this.driver = undefined;
    this.clear();
    for (const r of this.ripples) r.destroy();
    this.ripples.clear();
  }

  private clear(): void {
    this.driver = undefined;
    for (const o of [this.hand, this.shadow, this.orb, this.goal, this.dots]) if (o?.active) o.destroy();
    this.hand = this.shadow = this.orb = this.goal = this.dots = undefined;
  }

  private ripple(x: number, y: number): void {
    const scene = this.scene;
    if (!scene.sys.isActive()) return;
    const ring = scene.add.image(x, y, 'ring').setTint(GOLD).setDepth(this.depth - 1).setScale(0.5).setAlpha(0.9);
    this.ripples.add(ring);
    scene.tweens.add({
      targets: ring,
      scale: this.calm() ? 1.1 : 1.7,
      alpha: 0,
      duration: 480,
      ease: 'Quad.easeOut',
      onComplete: () => {
        this.ripples.delete(ring);
        ring.destroy();
      },
    });
  }
}
