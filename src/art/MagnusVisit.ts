/**
 * Magnus the magpie around the shop (see `magnusPhase` in core/progress.ts for when). Everything he
 * does is wordless: a flying shadow, a cheeky landing on the hanging cage, a startled flap away, or a
 * preen for a friend. Nothing here needs a recording beyond the existing wing-flap sound.
 */
import Phaser from 'phaser';
import * as sfx from '../audio/sfx';
import type { MagnusPhase } from '../core/progress';
import { Portrait } from './portraits';

interface Point {
  x: number;
  y: number;
}

export interface VisitSpot {
  /** Where he lands (the top of the hanging cage). */
  perch: Point;
  /** Off-screen, where he flies in from and back out to. */
  away: Point;
  depth: number;
}

const SIZE = 0.23;
const lerp = (a: number, b: number, t: number): number => a + (b - a) * t;

export class MagnusVisitor {
  private bird?: Portrait;
  private zone?: Phaser.GameObjects.Zone;
  private sway?: Phaser.Tweens.Tween;
  private alive = true;
  private perched = false;
  private timers: Phaser.Time.TimerEvent[] = [];

  constructor(
    private readonly scene: Phaser.Scene,
    private readonly phase: Exclude<MagnusPhase, 'none'>,
    private readonly spot: VisitSpot,
    /** What a tap on him does (the scene lets him speak, once he is a friend). */
    private readonly onFriendTap: () => void,
  ) {}

  start(): void {
    if (this.phase === 'shadow') this.later(9000, () => this.shadowPass());
    else if (this.phase === 'peek') this.later(8000, () => this.arrive());
    else this.arrive(true);
  }

  destroy(): void {
    this.alive = false;
    this.timers.forEach((t) => t.remove());
    this.timers = [];
    this.sway?.stop();
    this.zone?.destroy();
    this.bird?.destroy();
  }

  private later(ms: number, fn: () => void): void {
    this.timers.push(
      this.scene.time.delayedCall(ms, () => {
        if (this.alive && this.scene.sys.isActive()) fn();
      }),
    );
  }

  private pause(minS: number, maxS: number): number {
    return (minS + Math.random() * (maxS - minS)) * 1000;
  }

  // ───────────── the dark shape across the window (foreshadowing) ─────────────

  private shadowPass(): void {
    const scene = this.scene;
    const from = { x: 1300, y: 62 };
    const to = { x: 860, y: 190 };
    const bird = scene.add.container(from.x, from.y).setDepth(this.spot.depth - 1).setAlpha(0.85);
    const body = scene.add.graphics();
    body.fillStyle(0x1d1a17, 1);
    body.fillEllipse(0, 0, 30, 11); // body, facing left
    body.fillCircle(-14, -2, 5.5);
    body.fillTriangle(-18, -3, -27, -1, -18, 1); // beak
    body.fillTriangle(12, 0, 40, -4, 40, 4); // the long magpie tail
    const wing = scene.add.graphics();
    wing.fillStyle(0x1d1a17, 1);
    wing.fillTriangle(-6, 0, 10, 0, 2, -26);
    wing.fillTriangle(-6, 0, 10, 0, 2, 22);
    bird.add([body, wing]).setScale(1.15);
    scene.tweens.add({ targets: wing, scaleY: { from: 1, to: -0.35 }, duration: 130, yoyo: true, repeat: -1 });
    sfx.flap();
    scene.tweens.addCounter({
      from: 0,
      to: 1,
      duration: 2700,
      onUpdate: (tw) => {
        const t = tw.getValue() ?? 0;
        bird.setPosition(lerp(from.x, to.x, t), lerp(from.y, to.y, t) + Math.sin(t * Math.PI * 5) * 9);
        bird.setAngle(-8 + Math.sin(t * Math.PI * 5) * 5);
      },
      onComplete: () => {
        bird.destroy();
        if (this.alive) this.later(this.pause(40, 75), () => this.shadowPass());
      },
    });
  }

  // ───────────── the real visit ─────────────

  private arrive(instant = false): void {
    if (this.perched) return;
    const scene = this.scene;
    const { perch, away, depth } = this.spot;
    // the painted magpie faces right, so he is mirrored to look into the shop
    const bird = new Portrait(scene, instant ? perch.x : away.x, instant ? perch.y : away.y, 'magnus', SIZE).setDepth(depth);
    bird.setScale(-SIZE, SIZE);
    this.bird = bird;
    const land = () => {
      if (!this.alive || !bird.active) return;
      this.perched = true;
      bird.setPosition(perch.x, perch.y).setAngle(0);
      // a hanging cage swings a little when something lands on it
      this.sway = scene.tweens.add({ targets: bird, angle: { from: -2.5, to: 2.5 }, duration: 1700, yoyo: true, repeat: -1, ease: 'Sine.easeInOut' });
      this.zone = scene.add.zone(perch.x, perch.y + 18, 110, 130).setDepth(depth + 1).setInteractive({ useHandCursor: true });
      this.zone.on('pointerup', () => this.tapped());
      if (this.phase === 'peek') this.later(7500, () => this.leave(false));
      else this.preenSoon();
    };
    if (instant) {
      land();
      return;
    }
    sfx.flap();
    scene.tweens.addCounter({
      from: 0,
      to: 1,
      duration: 1500,
      ease: 'Sine.easeOut',
      onUpdate: (tw) => {
        if (!bird.active) return;
        const t = tw.getValue() ?? 0;
        // an arc that swoops down onto the cage, with wing-beats in the squash and stretch
        bird.setPosition(lerp(away.x, perch.x, t), lerp(away.y, perch.y, t) - Math.sin(t * Math.PI) * 60);
        bird.setScale(-SIZE, SIZE * (1 + Math.sin(t * Math.PI * 12) * 0.08 * (1 - t)));
        bird.setAngle(Math.sin(t * Math.PI * 6) * 5 * (1 - t));
      },
      onComplete: () => {
        if (!bird.active) return;
        bird.setScale(-SIZE, SIZE);
        scene.tweens.add({ targets: bird, scaleY: SIZE * 0.9, duration: 90, yoyo: true });
        land();
      },
    });
  }

  private leave(startled: boolean): void {
    const bird = this.bird;
    if (!bird?.active || !this.perched) return;
    this.perched = false;
    this.sway?.stop();
    this.sway = undefined;
    this.zone?.destroy();
    this.zone = undefined;
    const scene = this.scene;
    const { perch, away } = this.spot;
    sfx.flap();
    if (startled) this.feather(perch.x, perch.y);
    scene.tweens.addCounter({
      from: 0,
      to: 1,
      duration: startled ? 650 : 1100,
      ease: 'Quad.easeIn',
      onUpdate: (tw) => {
        if (!bird.active) return;
        const t = tw.getValue() ?? 0;
        bird.setPosition(lerp(perch.x, away.x, t), lerp(perch.y, away.y, t) - Math.sin(t * Math.PI) * 40);
        bird.setScale(-SIZE, SIZE * (1 + Math.sin(t * Math.PI * 14) * 0.08));
      },
      onComplete: () => {
        bird.destroy();
        if (this.bird === bird) this.bird = undefined;
        if (this.alive && this.phase === 'peek') this.later(this.pause(50, 90), () => this.arrive());
      },
    });
  }

  private tapped(): void {
    if (this.phase === 'peek') {
      this.leave(true);
      return;
    }
    // a friend: he preens, and the scene lets him say one of his own lines
    this.preen();
    this.onFriendTap();
  }

  private preen(): void {
    const bird = this.bird;
    if (!bird?.active) return;
    sfx.flap();
    this.scene.tweens.add({ targets: bird, scaleY: { from: SIZE, to: SIZE * 1.12 }, scaleX: { from: -SIZE, to: -SIZE * 1.12 }, duration: 160, yoyo: true, repeat: 1 });
    this.scene.tweens.add({ targets: bird, y: bird.y - 14, duration: 150, yoyo: true, repeat: 1, ease: 'Quad.easeOut' });
  }

  /** A regular visitor now and then fluffs his feathers on his own, so he feels alive. */
  private preenSoon(): void {
    if (this.phase !== 'regular') return;
    this.later(this.pause(7, 14), () => {
      if (this.perched) this.scene.tweens.add({ targets: this.bird, angle: { from: -2.5, to: 6 }, duration: 240, yoyo: true, repeat: 1 });
      this.preenSoon();
    });
  }

  /** One glossy blue-black feather drifts down where he was startled. */
  private feather(x: number, y: number): void {
    const scene = this.scene;
    const f = scene.add.graphics({ x, y }).setDepth(this.spot.depth + 2);
    f.fillStyle(0x1d1a17, 1);
    f.fillEllipse(0, 0, 8, 26);
    f.fillStyle(0x2a4bd8, 0.55);
    f.fillEllipse(-1, -3, 3.5, 16);
    f.lineStyle(1.4, 0x1d1a17, 1);
    f.lineBetween(0, 12, 1, 22);
    f.setAngle(30);
    scene.tweens.add({ targets: f, y: y + 130, x: x - 34, angle: -40, alpha: 0, duration: 1900, ease: 'Sine.easeIn', onComplete: () => f.destroy() });
  }
}
