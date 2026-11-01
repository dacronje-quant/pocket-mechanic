/** The "show me" hand: what it demonstrates and how long it takes, independent of drawing. */
import { describe, expect, it, vi } from 'vitest';

vi.mock('phaser', () => ({ default: { BlendModes: { ADD: 1 }, Math: { Easing: { Sine: { InOut: (v: number) => v, Out: (v: number) => v } } } } }));
vi.mock('../art/copperMoss', () => ({ CM: { ink: 0, copper: 1, brass: 2 } }));
vi.mock('../art/textures', () => ({ ensureBasics: () => {} }));

import { clampToScreen, demoLength, demoPoint, planDemo } from './handDemo';

describe('planDemo', () => {
  it('a target with no part to lift is a tap on that spot', () => {
    const plan = planDemo({ to: { x: 1180, y: 600 } });
    expect(plan.kind).toBe('tap');
    expect(plan.press).toEqual({ x: 1180, y: 600 });
    expect(plan.release).toEqual(plan.press);
    expect(plan.arc).toBe(0);
  });

  it('a part with somewhere to go is picked up and carried', () => {
    const plan = planDemo({ from: { x: 300, y: 598 }, to: { x: 640, y: 360 } });
    expect(plan.kind).toBe('drag');
    expect(plan.press).toEqual({ x: 300, y: 598 });
    expect(plan.release).toEqual({ x: 640, y: 360 });
    expect(plan.arc).toBeGreaterThan(30);
    expect(plan.arc).toBeLessThanOrEqual(96);
  });

  it('a part already at its target is shown as a tap rather than a zero-length carry', () => {
    const plan = planDemo({ from: { x: 500, y: 300 }, to: { x: 512, y: 310 } });
    expect(plan.kind).toBe('tap');
    expect(plan.press).toEqual({ x: 512, y: 310 });
  });

  it('keeps the whole demonstration on the screen, whatever the hint points at', () => {
    const plan = planDemo({ from: { x: -50, y: 900 }, to: { x: 5000, y: -40 } });
    for (const p of [plan.press, plan.release, plan.approach]) {
      expect(p.x).toBeGreaterThanOrEqual(0);
      expect(p.x).toBeLessThanOrEqual(1280);
      expect(p.y).toBeGreaterThanOrEqual(0);
      expect(p.y).toBeLessThanOrEqual(720);
    }
    expect(clampToScreen({ x: 5000, y: -9 })).toEqual({ x: 1252, y: 28 });
  });

  it('the glove glides in from below and to the right of its first contact', () => {
    const plan = planDemo({ to: { x: 400, y: 300 } });
    expect(plan.approach.x).toBeGreaterThan(plan.press.x);
    expect(plan.approach.y).toBeGreaterThan(plan.press.y);
  });

  it('longer carries take longer, within a calm range a young child can follow', () => {
    const near = planDemo({ from: { x: 600, y: 400 }, to: { x: 700, y: 400 } });
    const far = planDemo({ from: { x: 100, y: 600 }, to: { x: 1200, y: 150 } });
    expect(far.ms.travel).toBeGreaterThan(near.ms.travel);
    expect(near.ms.travel).toBeGreaterThanOrEqual(950);
    expect(far.ms.travel).toBeLessThanOrEqual(2000);
    expect(demoLength(far)).toBeLessThan(5500);
  });

  it('every phase has a positive duration so the loop always advances', () => {
    for (const plan of [planDemo({ to: { x: 10, y: 10 } }), planDemo({ from: { x: 0, y: 0 }, to: { x: 1280, y: 720 } })]) {
      for (const ms of Object.values(plan.ms)) expect(ms).toBeGreaterThan(0);
      expect(demoLength(plan)).toBe(Object.values(plan.ms).reduce((a, b) => a + b, 0));
    }
  });
});

describe('demoPoint', () => {
  const plan = planDemo({ from: { x: 200, y: 598 }, to: { x: 800, y: 340 } });

  it('starts where the part is lifted and ends where it is put down', () => {
    expect(demoPoint(plan, 0)).toEqual({ x: 200, y: 598 });
    const end = demoPoint(plan, 1);
    expect(end.x).toBeCloseTo(800);
    expect(end.y).toBeCloseTo(340);
  });

  it('lifts over the middle of the route, like a carried part', () => {
    const mid = demoPoint(plan, 0.5);
    const straight = (598 + 340) / 2;
    expect(mid.y).toBeCloseTo(straight - plan.arc);
    expect(mid.x).toBeCloseTo(500);
  });

  it('never leaves the route when asked for a fraction outside 0..1', () => {
    expect(demoPoint(plan, -3)).toEqual(demoPoint(plan, 0));
    expect(demoPoint(plan, 7).x).toBeCloseTo(800);
  });
});
