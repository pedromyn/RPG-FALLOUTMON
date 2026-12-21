import { expect, test } from 'vitest';
import { active, createBattle, endTurn, reachable, tileAt } from './battle';
import { aiStep } from './ai';
import { MAP, PLACED } from './data';

test('everyone starts on open ground and can reach each other', () => {
  expect(new Set(MAP.map(r => r.length)).size).toBe(1);
  const b = createBattle(MAP, PLACED);
  for (const u of b.units) {
    expect(['tree', 'ruin']).not.toContain(tileAt(b, u.x, u.y).terrain);
    expect(reachable(b, u, Infinity).size).toBeGreaterThan(80);
  }
});

test('fights always finish, and neither side wins automatically', () => {
  let wins = 0, rounds = 0;
  for (let i = 0; i < 200; i++) {
    let seed = i + 1;
    const rng = () => (seed = (seed * 16807) % 2147483647) / 2147483647;
    for (let k = 0; k < 5; k++) rng();
    const b = createBattle(MAP, PLACED);
    while (!b.winner && b.round < 60) if (!aiStep(b, rng)) endTurn(b);
    expect(b.winner).not.toBeNull();
    wins += +(b.winner === 'player');
    rounds += b.round;
  }
  if (process.env.SIM) process.stderr.write(`AI playing your side wins ${wins / 2}%, ${rounds / 200} rounds on average` + '\n');
  expect(wins).toBeGreaterThan(20);
  expect(wins).toBeLessThan(180);
});
