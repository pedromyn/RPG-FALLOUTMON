// Everything you'd tune: creatures, moves, the map and who stands where.
// shortcut: the map is typed here as text; move to Tiled files when the first real region is built.
import type { Move, Pos, Side, Species } from './battle';

const mv = (name: string, ap: number, power: number, range: number, acc: number, extra: Partial<Move> = {}): Move =>
  ({ name, ap, power, range, acc, ...extra });

export const SPECIES = {
  you: {
    key: 'you', name: 'You', type: null, hp: 46, ap: 8, atk: 10, def: 10, spd: 7, leader: true,
    moves: [mv('Wrench', 3, 11, 1, 95), mv('Slingshot', 4, 9, 5, 85), mv('Patch up', 4, 13, 1, 100, { heal: true })],
  },
  kilnip: {
    key: 'kilnip', name: 'Kilnip', type: 'Ember', hp: 48, ap: 7, atk: 11, def: 12, spd: 4,
    moves: [mv('Cinder spit', 3, 9, 3, 90, { type: 'Ember' }), mv('Headbutt', 3, 11, 1, 95)],
  },
  filamoth: {
    key: 'filamoth', name: 'Filamoth', type: 'Volt', hp: 36, ap: 9, atk: 11, def: 8, spd: 9,
    moves: [mv('Arc', 4, 10, 4, 90, { type: 'Volt' }), mv('Wing cut', 3, 8, 1, 95)],
  },
  poacher: {
    key: 'poacher', name: 'Poacher', type: null, hp: 34, ap: 8, atk: 9, def: 9, spd: 6,
    moves: [mv('Bolt thrower', 5, 11, 6, 80), mv('Boot', 3, 8, 1, 95)],
  },
  bottlenewt: {
    key: 'bottlenewt', name: 'Bottlenewt', type: 'Tide', hp: 32, ap: 8, atk: 10, def: 9, spd: 8,
    moves: [mv('Water jet', 4, 9, 4, 90, { type: 'Tide' }), mv('Nip', 3, 8, 1, 95)],
  },
  sodger: {
    key: 'sodger', name: 'Sodger', type: 'Bloom', hp: 38, ap: 7, atk: 10, def: 11, spd: 3,
    moves: [mv('Bramble', 4, 10, 2, 90, { type: 'Bloom' }), mv('Claw', 3, 9, 1, 95)],
  },
  tinhorn: {
    key: 'tinhorn', name: 'Tinhorn', type: 'Scrap', hp: 34, ap: 7, atk: 10, def: 13, spd: 5,
    moves: [mv('Tin horn', 3, 10, 1, 90, { type: 'Scrap' }), mv('Lid toss', 4, 7, 3, 85, { type: 'Scrap' })],
  },
} satisfies Record<string, Species>;

// . grass   , path   " tall grass   ~ water   T tree   R ruin
export const MAP = [
  'TTT.T..TT..TTTTT',
  'T...""..RR.""".T',
  '...""""..R."""".',
  '....""..~~..""..',
  '.,,,,..~~~~.....',
  ',,..,,,~~~~,,,,,',
  '......,~~~,,.,..',
  '..R...~~~...""..',
  '.RR.""...R."""".',
  'T..""""..R..""."',
  'TT..""....TT.TTT',
];

export const PLACED: ({ species: Species; side: Side } & Pos)[] = [
  { species: SPECIES.you, side: 'player', x: 1, y: 5 },
  { species: SPECIES.kilnip, side: 'player', x: 3, y: 4 },
  { species: SPECIES.filamoth, side: 'player', x: 3, y: 6 },
  { species: SPECIES.bottlenewt, side: 'foe', x: 12, y: 4 },
  { species: SPECIES.sodger, side: 'foe', x: 12, y: 2 },
  { species: SPECIES.tinhorn, side: 'foe', x: 12, y: 7 },
  { species: SPECIES.poacher, side: 'foe', x: 14, y: 5 },
];
