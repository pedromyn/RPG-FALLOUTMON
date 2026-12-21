// Battle rules only: no graphics, no input. Actions change the Battle and return
// a list of events, which the screen plays back as animation.

export const TYPES = ['Ember', 'Tide', 'Bloom', 'Volt', 'Stone', 'Scrap'] as const;
export type Type = (typeof TYPES)[number];
export type Terrain = 'grass' | 'path' | 'tall' | 'ash' | 'water' | 'tree' | 'ruin';
export type Side = 'player' | 'foe';
export interface Pos { x: number; y: number }
export interface Move { name: string; ap: number; power: number; range: number; acc: number; type?: Type; heal?: boolean }
export interface Species {
  key: string; name: string; type: Type | null;
  hp: number; ap: number; atk: number; def: number; spd: number;
  moves: Move[];
  leader?: boolean; // the fight is lost if a player leader falls
}
export interface Unit extends Species, Pos { id: number; side: Side; maxHp: number; maxAp: number }
export interface Tile { terrain: Terrain; fire: number } // fire = rounds left to burn
export interface Battle {
  w: number; h: number; tiles: Tile[]; units: Unit[];
  order: number[]; turn: number; round: number; winner: Side | null;
}
export interface Hit { unit: Unit; chance: number; dmg: number; mult: number }
export type Ev =
  | { t: 'step'; id: number; x: number; y: number }
  | { t: 'attack'; id: number; move: Move; x: number; y: number }
  | { t: 'hit'; id: number; dmg: number; hp: number; mult: number }
  | { t: 'heal'; id: number; amount: number; hp: number }
  | { t: 'miss'; id: number }
  | { t: 'faint'; id: number }
  | { t: 'tile'; x: number; y: number }
  | { t: 'round'; n: number }
  | { t: 'turn'; id: number }
  | { t: 'end'; winner: Side };

export const FIRE_DAMAGE = 6;
export const FIRE_ROUNDS = 2;
export const GRASS_COVER = 25;

export const STRONG: Record<Type, readonly Type[]> = {
  Ember: ['Bloom', 'Scrap'],
  Tide: ['Ember', 'Stone'],
  Bloom: ['Tide', 'Volt'],
  Volt: ['Tide', 'Scrap'],
  Stone: ['Ember', 'Volt'],
  Scrap: ['Bloom', 'Stone'],
};
export function typeMult(attack: Type | null | undefined, defend: Type | null): number {
  if (!attack || !defend) return 1;
  return STRONG[attack].includes(defend) ? 1.5 : STRONG[defend].includes(attack) ? 0.5 : 1;
}

const LEGEND: Record<string, Terrain> = { '.': 'grass', ',': 'path', '"': 'tall', '~': 'water', T: 'tree', R: 'ruin' };

export function createBattle(rows: string[], placed: ({ species: Species; side: Side } & Pos)[]): Battle {
  const b: Battle = {
    w: rows[0].length, h: rows.length,
    tiles: rows.flatMap(r => [...r].map(c => ({ terrain: LEGEND[c], fire: 0 }))),
    units: placed.map(({ species, side, x, y }, id) => ({ ...species, id, side, x, y, maxHp: species.hp, maxAp: species.ap })),
    order: [], turn: 0, round: 1, winner: null,
  };
  sortOrder(b);
  return b;
}

function sortOrder(b: Battle) {
  b.order = b.units.filter(u => u.hp > 0).sort((p, q) => q.spd - p.spd).map(u => u.id);
}

export const active = (b: Battle): Unit => b.units[b.order[b.turn]];
export const tileAt = (b: Battle, x: number, y: number): Tile => b.tiles[y * b.w + x];
export const unitAt = (b: Battle, x: number, y: number) => b.units.find(u => u.hp > 0 && u.x === x && u.y === y);
export const dist = (p: Pos, q: Pos) => Math.abs(p.x - q.x) + Math.abs(p.y - q.y);
const solid = (t: Tile) => t.terrain === 'tree' || t.terrain === 'ruin';
const same = (p: Pos, q: Pos) => p.x === q.x && p.y === q.y;

function neighbours(b: Battle, { x, y }: Pos): Pos[] {
  return [{ x: x + 1, y }, { x: x - 1, y }, { x, y: y + 1 }, { x, y: y - 1 }]
    .filter(p => p.x >= 0 && p.y >= 0 && p.x < b.w && p.y < b.h);
}

export interface Step extends Pos { cost: number; from: Step | null }

/** Every tile the unit can walk to, keyed by y * w + x. Fire can be a destination but never a shortcut. */
export function reachable(b: Battle, u: Unit, budget = u.ap): Map<number, Step> {
  const start: Step = { x: u.x, y: u.y, cost: 0, from: null };
  const seen = new Map([[u.y * b.w + u.x, start]]);
  const open = [start];
  while (open.length) {
    open.sort((p, q) => p.cost - q.cost);
    const s = open.shift()!;
    if (seen.get(s.y * b.w + s.x) !== s) continue;
    if (s !== start && tileAt(b, s.x, s.y).fire && u.type !== 'Ember') continue;
    for (const n of neighbours(b, s)) {
      const tile = tileAt(b, n.x, n.y);
      if (solid(tile) || unitAt(b, n.x, n.y)) continue;
      const cost = s.cost + (tile.terrain === 'water' && u.type !== 'Tide' ? 2 : 1);
      const key = n.y * b.w + n.x;
      if (cost > budget || cost >= (seen.get(key)?.cost ?? Infinity)) continue;
      const step = { ...n, cost, from: s };
      seen.set(key, step);
      open.push(step);
    }
  }
  return seen;
}

export function pathTo(step: Step): Step[] {
  const path: Step[] = [];
  for (let s: Step | null = step; s?.from; s = s.from) path.unshift(s);
  return path;
}

function clearLine(b: Battle, p: Pos, q: Pos) {
  const n = Math.max(Math.abs(q.x - p.x), Math.abs(q.y - p.y));
  for (let i = 1; i < n; i++) {
    if (solid(tileAt(b, Math.round(p.x + ((q.x - p.x) * i) / n), Math.round(p.y + ((q.y - p.y) * i) / n)))) return false;
  }
  return true;
}
// Rounding can differ by direction, so either way counts: if I can shoot you, you can shoot me.
export const hasLos = (b: Battle, p: Pos, q: Pos) => clearLine(b, p, q) || clearLine(b, q, p);

/** Tiles the unit may aim a move at, optionally as if it stood somewhere else. */
export function targets(b: Battle, u: Unit, m: Move, from: Pos = u): Pos[] {
  const out: Pos[] = [];
  for (let y = 0; y < b.h; y++) for (let x = 0; x < b.w; x++) {
    const p = { x, y };
    if (dist(from, p) > m.range || !hasLos(b, from, p)) continue;
    const tile = tileAt(b, x, y);
    const there = same(from, p) ? u : unitAt(b, x, y);
    const who = there === u && !same(from, p) ? undefined : there;
    const ok = m.heal ? who?.side === u.side
      : who ? who.side !== u.side
      : (m.type === 'Ember' && tile.terrain === 'tall' && !tile.fire)
        || (m.type === 'Tide' && tile.fire > 0)
        || (m.type === 'Volt' && pool(b, p).some(q => { const v = unitAt(b, q.x, q.y); return v && v.side !== u.side; }));
    if (ok) out.push(p);
  }
  return out;
}

/** The connected body of water containing a tile; empty on dry land. */
function pool(b: Battle, p: Pos): Pos[] {
  if (tileAt(b, p.x, p.y).terrain !== 'water') return [];
  const out = [p];
  for (const q of out) for (const n of neighbours(b, q)) {
    if (tileAt(b, n.x, n.y).terrain === 'water' && !out.some(o => same(o, n))) out.push(n);
  }
  return out;
}

/** Who a move would affect, with hit chance and average damage. Used by the screen, the AI and attack(). */
export function preview(b: Battle, u: Unit, m: Move, x: number, y: number, from: Pos = u): Hit[] {
  const p = { x, y };
  if (m.heal) {
    const unit = same(p, from) ? u : unitAt(b, x, y)!;
    return [{ unit, chance: 100, dmg: -Math.min(m.power, unit.maxHp - unit.hp), mult: 1 }];
  }
  const hit = (unit: Unit, share: number, chance: number): Hit => {
    const mult = typeMult(m.type, unit.type);
    return { unit, chance, mult, dmg: Math.max(1, Math.round(((m.power * u.atk) / unit.def) * mult * share)) };
  };
  const direct = unitAt(b, x, y);
  const out: Hit[] = [];
  if (direct && direct !== u) {
    out.push(hit(direct, 1, m.acc - (tileAt(b, x, y).terrain === 'tall' && dist(from, p) > 1 ? GRASS_COVER : 0)));
  }
  if (m.type === 'Volt') {
    for (const q of pool(b, p)) {
      const wet = unitAt(b, q.x, q.y);
      if (wet && wet !== u && wet !== direct) out.push(hit(wet, 0.5, 100));
    }
  }
  return out;
}

export function moveTo(b: Battle, x: number, y: number): Ev[] {
  const u = active(b);
  const goal = reachable(b, u).get(y * b.w + x);
  if (b.winner || !goal) throw new Error(`${u.name} cannot reach ${x},${y}`);
  const evs: Ev[] = [];
  for (const s of pathTo(goal)) {
    u.x = s.x; u.y = s.y;
    evs.push({ t: 'step', id: u.id, x: s.x, y: s.y });
    burn(b, u, evs);
  }
  u.ap -= goal.cost;
  return u.hp > 0 ? evs : [...evs, ...endTurn(b)];
}

export function attack(b: Battle, m: Move, x: number, y: number, rng: () => number = Math.random): Ev[] {
  const u = active(b);
  if (b.winner || u.ap < m.ap || !targets(b, u, m).some(p => same(p, { x, y }))) throw new Error(`${u.name} cannot use ${m.name} on ${x},${y}`);
  u.ap -= m.ap;
  const evs: Ev[] = [{ t: 'attack', id: u.id, move: m, x, y }];
  for (const h of preview(b, u, m, x, y)) {
    if (m.heal) {
      h.unit.hp -= h.dmg;
      evs.push({ t: 'heal', id: h.unit.id, amount: -h.dmg, hp: h.unit.hp });
    } else if (rng() * 100 < h.chance) {
      hurt(b, h.unit, Math.max(1, Math.round(h.dmg * (0.9 + rng() * 0.2))), h.mult, evs);
    } else {
      evs.push({ t: 'miss', id: h.unit.id });
    }
  }
  const tile = tileAt(b, x, y);
  if (m.type === 'Ember' && tile.terrain === 'tall' && !tile.fire) { tile.fire = FIRE_ROUNDS; evs.push({ t: 'tile', x, y }); }
  if (m.type === 'Tide' && tile.fire) { tile.fire = 0; evs.push({ t: 'tile', x, y }); }
  return evs;
}

export function endTurn(b: Battle): Ev[] {
  const evs: Ev[] = [];
  while (!b.winner) {
    if (++b.turn >= b.order.length) {
      b.round++;
      evs.push({ t: 'round', n: b.round });
      spreadFire(b, evs);
      sortOrder(b);
      b.turn = 0;
    }
    const u = active(b);
    if (u.hp <= 0) continue;
    u.ap = u.maxAp;
    evs.push({ t: 'turn', id: u.id });
    burn(b, u, evs);
    if (u.hp > 0) break;
  }
  return evs;
}

function hurt(b: Battle, u: Unit, dmg: number, mult: number, evs: Ev[]) {
  if (b.winner) return;
  u.hp = Math.max(0, u.hp - dmg);
  evs.push({ t: 'hit', id: u.id, dmg, hp: u.hp, mult });
  if (u.hp > 0) return;
  evs.push({ t: 'faint', id: u.id });
  const standing = (side: Side) => b.units.some(o => o.side === side && o.hp > 0);
  if ((u.leader && u.side === 'player') || !standing('player')) b.winner = 'foe';
  else if (!standing('foe')) b.winner = 'player';
  if (b.winner) evs.push({ t: 'end', winner: b.winner });
}

function burn(b: Battle, u: Unit, evs: Ev[]) {
  if (tileAt(b, u.x, u.y).fire && u.type !== 'Ember') hurt(b, u, FIRE_DAMAGE, 1, evs);
}

function spreadFire(b: Battle, evs: Ev[]) {
  const burning = b.tiles.flatMap((t, i) => (t.fire ? [{ x: i % b.w, y: Math.floor(i / b.w) }] : []));
  for (const p of burning) {
    for (const n of neighbours(b, p)) {
      const t = tileAt(b, n.x, n.y);
      if (t.terrain === 'tall' && !t.fire) { t.fire = FIRE_ROUNDS; evs.push({ t: 'tile', ...n }); }
    }
  }
  for (const p of burning) {
    const t = tileAt(b, p.x, p.y);
    if (--t.fire === 0) { t.terrain = 'ash'; evs.push({ t: 'tile', ...p }); }
  }
}
