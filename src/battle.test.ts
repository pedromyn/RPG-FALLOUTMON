import { describe, expect, test } from 'vitest';
import { active, attack, createBattle, endTurn, hasLos, moveTo, preview, reachable, targets, tileAt, typeMult } from './battle';
import type { Move, Pos, Side, Species, Type } from './battle';

const bite: Move = { name: 'Bite', ap: 3, power: 10, range: 1, acc: 90 };
const bolt = (type?: Type): Move => ({ name: 'Bolt', ap: 3, power: 10, range: 6, acc: 90, type });
const at = (x: number, y: number, side: Side, o: Partial<Species> = {}) => ({
  x, y, side,
  species: { key: 'dummy', name: 'Dummy', type: null, hp: 40, ap: 8, atk: 10, def: 10, spd: side === 'player' ? 9 : 5, moves: [bite], ...o } as Species,
});
const HIT = () => 0.5; // lands anything above 50%, with exactly average damage
const MISS = () => 0.99;
const cells = (ps: Pos[]) => ps.map(p => `${p.x},${p.y}`).sort();
const costTo = (b: any, x: number, y: number) => reachable(b, active(b)).get(y * b.w + x)?.cost;

describe('turn order', () => {
  test('the fastest unit acts first', () => {
    const b = createBattle(['....'], [at(0, 0, 'player', { spd: 2 }), at(3, 0, 'foe', { spd: 7 })]);
    expect(active(b).side).toBe('foe');
  });
  test('a new round starts, with full AP, after everyone has acted', () => {
    const b = createBattle(['....'], [at(0, 0, 'player'), at(3, 0, 'foe')]);
    moveTo(b, 1, 0);
    endTurn(b);
    expect(b.round).toBe(1);
    endTurn(b);
    expect([b.round, active(b).side, active(b).ap]).toEqual([2, 'player', 8]);
  });
  test('fainted units are skipped', () => {
    const b = createBattle(['.....'], [at(0, 0, 'player'), at(1, 0, 'foe', { hp: 1 }), at(4, 0, 'foe', { spd: 1 })]);
    attack(b, bite, 1, 0, HIT);
    endTurn(b);
    expect(active(b).x).toBe(4);
  });
});

describe('movement', () => {
  test('costs 1 AP on land and 2 in water', () => {
    const b = createBattle(['.~..'], [at(0, 0, 'player'), at(3, 0, 'foe')]);
    expect([costTo(b, 1, 0), costTo(b, 2, 0)]).toEqual([2, 3]);
  });
  test('Tide creatures swim for 1 AP', () => {
    const b = createBattle(['.~..'], [at(0, 0, 'player', { type: 'Tide' }), at(3, 0, 'foe')]);
    expect(costTo(b, 1, 0)).toBe(1);
  });
  test('walks around trees, ruins and units', () => {
    const b = createBattle(['.T..', '....'], [at(0, 0, 'player'), at(3, 0, 'foe')]);
    expect([costTo(b, 1, 0), costTo(b, 2, 0), costTo(b, 3, 0)]).toEqual([undefined, 4, undefined]);
  });
  test('cannot go further than AP allows', () => {
    const b = createBattle(['......'], [at(0, 0, 'player', { ap: 2 }), at(5, 0, 'foe')]);
    expect([costTo(b, 2, 0), costTo(b, 3, 0)]).toEqual([2, undefined]);
    expect(() => moveTo(b, 3, 0)).toThrow();
  });
  test('spends the AP', () => {
    const b = createBattle(['......'], [at(0, 0, 'player'), at(5, 0, 'foe')]);
    moveTo(b, 3, 0);
    expect([active(b).x, active(b).ap]).toEqual([3, 5]);
  });
});

describe('attacking', () => {
  test('every type is strong against two types and weak against two', () => {
    const all: Type[] = ['Ember', 'Tide', 'Bloom', 'Volt', 'Stone', 'Scrap'];
    for (const t of all) {
      expect(all.filter(o => typeMult(t, o) === 1.5)).toHaveLength(2);
      expect(all.filter(o => typeMult(t, o) === 0.5)).toHaveLength(2);
    }
    expect([typeMult('Tide', 'Ember'), typeMult('Ember', 'Tide'), typeMult('Ember', null)]).toEqual([1.5, 0.5, 1]);
  });
  test('damage scales with power, attack, defence and type', () => {
    const b = createBattle(['..'], [at(0, 0, 'player', { atk: 12, moves: [bolt('Tide')] }), at(1, 0, 'foe', { type: 'Ember', def: 9 })]);
    attack(b, active(b).moves[0], 1, 0, HIT);
    expect(b.units[1].hp).toBe(20); // 10 * 12/9 * 1.5
    expect(active(b).ap).toBe(5);
  });
  test('a miss costs AP but does no damage', () => {
    const b = createBattle(['..'], [at(0, 0, 'player'), at(1, 0, 'foe')]);
    attack(b, bite, 1, 0, MISS);
    expect([b.units[1].hp, active(b).ap]).toEqual([40, 5]);
  });
  test('needs enough AP', () => {
    const b = createBattle(['..'], [at(0, 0, 'player', { ap: 2 }), at(1, 0, 'foe')]);
    expect(() => attack(b, bite, 1, 0, HIT)).toThrow();
  });
  test('trees and ruins block the line of fire, both ways', () => {
    const b = createBattle(['..R..', '.....'], [at(0, 0, 'player', { moves: [bolt()] }), at(4, 0, 'foe')]);
    expect([hasLos(b, { x: 0, y: 0 }, { x: 4, y: 0 }), hasLos(b, { x: 4, y: 0 }, { x: 0, y: 0 })]).toEqual([false, false]);
    expect(hasLos(b, { x: 0, y: 1 }, { x: 4, y: 1 })).toBe(true);
    expect(targets(b, active(b), active(b).moves[0])).toEqual([]);
  });
  test('plain attacks target only foes in range', () => {
    const b = createBattle(['....'], [at(1, 0, 'player'), at(0, 0, 'player', { spd: 1 }), at(2, 0, 'foe'), at(3, 0, 'foe')]);
    expect(cells(targets(b, active(b), bite))).toEqual(['2,0']);
  });
  test('healing targets self and allies and never exceeds max HP', () => {
    const heal: Move = { name: 'Patch', ap: 2, power: 15, range: 1, acc: 100, heal: true };
    const b = createBattle(['...'], [at(0, 0, 'player', { moves: [heal] }), at(1, 0, 'player', { spd: 1 }), at(2, 0, 'foe')]);
    b.units[1].hp = 30;
    expect(cells(targets(b, active(b), heal))).toEqual(['0,0', '1,0']);
    attack(b, heal, 1, 0, HIT);
    expect(b.units[1].hp).toBe(40);
  });
});

describe('terrain', () => {
  test('tall grass makes ranged attacks 25% less accurate, but not adjacent ones', () => {
    const b = createBattle(['...""'], [at(2, 0, 'player', { moves: [bolt()] }), at(3, 0, 'foe'), at(4, 0, 'foe')]);
    const m = active(b).moves[0];
    expect([preview(b, active(b), m, 3, 0)[0].chance, preview(b, active(b), m, 4, 0)[0].chance]).toEqual([90, 65]);
  });
  test('Ember attacks can target empty tall grass and set it alight', () => {
    const b = createBattle(['..".'], [at(0, 0, 'player', { moves: [bolt('Ember')] }), at(3, 0, 'foe')]);
    expect(cells(targets(b, active(b), active(b).moves[0]))).toEqual(['2,0', '3,0']);
    attack(b, active(b).moves[0], 2, 0, HIT);
    expect(tileAt(b, 2, 0).fire).toBeGreaterThan(0);
  });
  test('fire spreads through tall grass each round, then leaves ash', () => {
    const b = createBattle(['..""".'], [at(0, 0, 'player', { moves: [bolt('Ember')] }), at(5, 0, 'foe')]);
    const row = () => [2, 3, 4].map(x => (tileAt(b, x, 0).fire ? 'fire' : tileAt(b, x, 0).terrain));
    const round = () => { endTurn(b); endTurn(b); };
    attack(b, active(b).moves[0], 2, 0, HIT);
    round();
    expect(row()).toEqual(['fire', 'fire', 'tall']);
    round();
    expect(row()).toEqual(['ash', 'fire', 'fire']);
    round(); round();
    expect(row()).toEqual(['ash', 'ash', 'ash']);
  });
  test('fire hurts on entering and at the start of a turn, except Ember creatures', () => {
    const run = (type: Type | null) => {
      const b = createBattle(['."..'], [at(0, 0, 'player', { type }), at(3, 0, 'foe')]);
      tileAt(b, 1, 0).fire = 9;
      moveTo(b, 1, 0);
      const entered = b.units[0].hp;
      endTurn(b); endTurn(b);
      return [entered, b.units[0].hp];
    };
    expect(run(null)).toEqual([34, 28]);
    expect(run('Ember')).toEqual([40, 40]);
  });
  test('a route never leads through fire on its own', () => {
    const b = createBattle(['."..'], [at(0, 0, 'player'), at(3, 0, 'foe')]);
    tileAt(b, 1, 0).fire = 2;
    expect([costTo(b, 1, 0), costTo(b, 2, 0)]).toEqual([1, undefined]);
  });
  test('Tide attacks put fires out', () => {
    const b = createBattle(['..".'], [at(0, 0, 'player', { moves: [bolt('Tide')] }), at(3, 0, 'foe')]);
    tileAt(b, 2, 0).fire = 2;
    attack(b, active(b).moves[0], 2, 0, HIT);
    expect(tileAt(b, 2, 0).fire).toBe(0);
  });
  test('Volt attacks conduct to everyone else in the same water at half damage', () => {
    const b = createBattle(['.~~~.~'], [
      at(0, 0, 'player', { moves: [bolt('Volt')] }), at(1, 0, 'player', { spd: 1 }), at(3, 0, 'foe'), at(5, 0, 'foe'),
    ]);
    attack(b, active(b).moves[0], 3, 0, HIT);
    expect(b.units.map((u: any) => u.hp)).toEqual([40, 35, 30, 40]);
  });
});

describe('winning and losing', () => {
  test('you win when every foe is down', () => {
    const b = createBattle(['..'], [at(0, 0, 'player'), at(1, 0, 'foe', { hp: 5 })]);
    attack(b, bite, 1, 0, HIT);
    expect(b.winner).toBe('player');
  });
  test('you lose when your own character falls, even with creatures standing', () => {
    const b = createBattle(['...'], [at(1, 0, 'player', { leader: true, hp: 5, spd: 1 }), at(0, 0, 'player', { spd: 2 }), at(2, 0, 'foe')]);
    attack(b, bite, 1, 0, HIT);
    expect(b.winner).toBe('foe');
  });
  test('a creature fainting does not end the fight', () => {
    const b = createBattle(['...'], [at(0, 0, 'player', { leader: true, spd: 1 }), at(1, 0, 'player', { hp: 5, spd: 2 }), at(2, 0, 'foe')]);
    attack(b, bite, 1, 0, HIT);
    expect([b.units[1].hp, b.winner]).toEqual([0, null]);
  });
  test('burning to death on your own turn passes the turn on', () => {
    const b = createBattle(['."..'], [at(0, 0, 'player', { hp: 3 }), at(2, 0, 'player', { spd: 2 }), at(3, 0, 'foe')]);
    tileAt(b, 1, 0).fire = 2;
    moveTo(b, 1, 0);
    expect([b.units[0].hp, active(b).side]).toEqual([0, 'foe']);
  });
});
