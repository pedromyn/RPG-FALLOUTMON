import { FIRE_DAMAGE, active, attack, dist, moveTo, preview, reachable, targets, tileAt } from './battle';
import type { Battle, Ev, Move, Pos, Step, Unit } from './battle';

/** Does one thing (walk or attack) for the active unit. Returns null when it has nothing left to do. */
export function aiStep(b: Battle, rng: () => number = Math.random): Ev[] | null {
  const u = active(b);
  let best: { score: number; step: Step; move: Move; at: Pos } | null = null;
  for (const step of reachable(b, u).values()) {
    for (const move of u.moves) {
      const uses = Math.floor((u.ap - step.cost) / move.ap);
      if (uses < 1) continue;
      for (const at of targets(b, u, move, step)) {
        const worth = value(b, u, move, at, step, uses);
        if (worth <= 0) continue;
        const score = worth + footing(b, u, step);
        if (!best || score > best.score) best = { score, step, move, at };
      }
    }
  }
  if (best) return best.step.cost ? moveTo(b, best.step.x, best.step.y) : attack(b, best.move, best.at.x, best.at.y, rng);
  return approach(b, u);
}

function value(b: Battle, u: Unit, m: Move, at: Pos, from: Pos, uses: number) {
  let total = 0;
  for (const h of preview(b, u, m, at.x, at.y, from)) {
    if (m.heal) { if (h.unit.hp < h.unit.maxHp / 2) total -= h.dmg; continue; }
    const p = h.chance / 100;
    const worth = Math.min(h.unit.hp, h.dmg * p * uses) + (h.dmg >= h.unit.hp ? 15 * p : 0);
    total += h.unit.side === u.side ? -1.5 * worth : worth * (h.unit.leader ? 1.2 : 1);
  }
  return total;
}

function footing(b: Battle, u: Unit, s: Step) {
  const tile = tileAt(b, s.x, s.y);
  return (shockable(b, u, s) ? -8 : 0) + (tile.fire && u.type !== 'Ember' ? -2 * FIRE_DAMAGE : 0) + (tile.terrain === 'tall' ? 1 : 0) - s.cost * 0.1;
}

const shockable = (b: Battle, u: Unit, p: Pos) => tileAt(b, p.x, p.y).terrain === 'water'
  && b.units.some(f => f.hp > 0 && f.side !== u.side && f.moves.some(m => m.type === 'Volt'));

/** Heads for the nearest enemy, unless one is already in range and only AP is missing. */
function approach(b: Battle, u: Unit): Ev[] | null {
  if (u.moves.some(m => !m.heal && targets(b, u, m).length)) return null;
  const foes = b.units.filter(f => f.hp > 0 && f.side !== u.side);
  let goal: Step | null = null;
  for (const s of reachable(b, u, Infinity).values()) {
    if (foes.some(f => dist(f, s) === 1) && (!goal || s.cost < goal.cost)) goal = s;
  }
  while (goal && (goal.cost > u.ap || (goal.cost && shockable(b, u, goal)))) goal = goal.from;
  return goal?.cost ? moveTo(b, goal.x, goal.y) : null;
}
