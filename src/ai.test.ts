import { expect, test } from 'vitest';
import { active, createBattle, tileAt } from './battle';
import type { Battle, Move, Side, Species, Type } from './battle';
import { aiStep } from './ai';

const bite: Move = { name: 'Bite', ap: 3, power: 10, range: 1, acc: 90 };
const at = (x: number, y: number, side: Side, o: Partial<Species> = {}) => ({
  x, y, side,
  species: { key: 'dummy', name: 'Dummy', type: null, hp: 40, ap: 8, atk: 10, def: 10, spd: side === 'foe' ? 9 : 5, moves: [bite], ...o } as Species,
});
const HIT = () => 0.5;
const takeTurn = (b: Battle) => { let n = 0; while (!b.winner && active(b).side === 'foe' && aiStep(b, HIT)) if (++n > 20) throw new Error('AI never stops'); };

test('walks up to a target and attacks it', () => {
  const b = createBattle(['......'], [at(5, 0, 'foe'), at(1, 0, 'player')]);
  takeTurn(b);
  expect([b.units[0].x, b.units[1].hp]).toEqual([2, 30]); // 3 AP walking leaves one bite
});
test('approaches when nothing is in reach', () => {
  const b = createBattle(['...............'], [at(14, 0, 'foe'), at(0, 0, 'player')]);
  takeTurn(b);
  expect(b.units[0].x).toBe(6);
});
test('stops when no path exists', () => {
  const b = createBattle(['..T..'], [at(4, 0, 'foe'), at(0, 0, 'player')]);
  expect(aiStep(b, HIT)).toBeNull();
});
test('finishes off a weakened target rather than hitting a healthy one', () => {
  const b = createBattle(['...'], [at(1, 0, 'foe', { ap: 3 }), at(0, 0, 'player'), at(2, 0, 'player')]);
  b.units[2].hp = 8;
  takeTurn(b);
  expect(b.units.map(u => u.hp)).toEqual([40, 40, 0]);
});
test('prefers the move its target is weak to', () => {
  const shot = (type: Type): Move => ({ name: type, ap: 3, power: 10, range: 1, acc: 90, type });
  const b = createBattle(['..'], [at(0, 0, 'foe', { ap: 3, moves: [shot('Ember'), shot('Bloom')] }), at(1, 0, 'player', { type: 'Tide' })]);
  takeTurn(b);
  expect(b.units[1].hp).toBe(25);
});
test('does not step into fire to attack when a safe tile works', () => {
  const b = createBattle(['....', '....'], [at(3, 0, 'foe', { ap: 8 }), at(0, 0, 'player')]);
  tileAt(b, 1, 0).fire = 5;
  takeTurn(b);
  expect([b.units[0].hp, b.units[1].hp < 40]).toEqual([40, true]);
});
test('does not end its walk in water when an enemy can electrify it', () => {
  const zap: Move = { name: 'Zap', ap: 3, power: 10, range: 3, acc: 90, type: 'Volt' };
  const b = createBattle(['........~~......'], [at(15, 0, 'foe', { ap: 9 }), at(0, 0, 'player', { moves: [zap] })]);
  takeTurn(b);
  expect(b.units[0].x).toBe(10);
});
