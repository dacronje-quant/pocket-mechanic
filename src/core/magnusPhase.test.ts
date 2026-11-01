import { describe, expect, it } from 'vitest';
import { magnusPhase } from './progress';
import { newProfile } from './save';

const profileWith = (repairs: number[], flags: string[] = []) => {
  const p = newProfile('QA', 0, 'fixer');
  p.repairs = repairs;
  p.flags = flags;
  return p;
};

describe("Magnus's visits follow the mystery", () => {
  it('there is no hint of him before the first repair', () => {
    expect(magnusPhase(profileWith([]))).toBe('none');
  });

  it('a dark shape crosses the window after the first repairs', () => {
    expect(magnusPhase(profileWith([1]))).toBe('shadow');
    expect(magnusPhase(profileWith([1, 2]))).toBe('shadow');
  });

  it('he peeks in once the Act I clues have been found (after the third repair)', () => {
    expect(magnusPhase(profileWith([1, 2, 3]))).toBe('peek');
    expect(magnusPhase(profileWith([1, 2, 3, 4, 5, 6, 7, 8]))).toBe('peek');
  });

  it('after the festival he is a regular visitor, whatever else is saved', () => {
    expect(magnusPhase(profileWith([1, 2, 3, 4, 5, 6, 7, 8], ['festival']))).toBe('regular');
    expect(magnusPhase(profileWith([], ['festival']))).toBe('regular');
  });
});
