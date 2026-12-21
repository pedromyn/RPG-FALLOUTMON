// All art is drawn here from shaded shapes, pixel by pixel, so it stays crisp and needs no image files.
// Creatures and people are 32x32 with their feet near row 29; ground tiles are 24x24.
export const TILE = 24;

type Ramp = [light: string, mid: string, dark: string];
const RIM = '#2b2438';

const R = {
  clay: ['#f2a56b', '#d9773f', '#a84f2c'], clayDark: ['#c96a3b', '#a84f2c', '#7c3522'],
  fire: ['#fff3a0', '#ffc23d', '#f4722b'], bulb: ['#fffbd6', '#ffe777', '#efb93a'],
  fur: ['#fff6e3', '#efdcbc', '#c8a985'], wing: ['#d9c4f5', '#ae8ce0', '#7a5cb8'], wing2: ['#ffd3e4', '#f09abf', '#c0678f'],
  steel: ['#e6edf2', '#a9b7c4', '#6d7b8d'], newt: ['#8fe0ea', '#46b0cf', '#2b7ba6'], belly: ['#fff3dc', '#f6dcb4', '#d9b184'],
  gill: ['#ffb0b8', '#f2707f', '#bf4560'], glass: ['#effdff', '#bdeeee', '#86cdd6'], water: ['#7fd0f5', '#3f9be0', '#2b6fb8'],
  cork: ['#e0b27a', '#b98249', '#8a5a30'], badger: ['#8a8798', '#625f73', '#444155'], white: ['#ffffff', '#eceaf0', '#bdbacb'],
  turf: ['#a5e067', '#62b944', '#3a8a3c'], soil: ['#a6754a', '#7e5435', '#5b3a29'], beetle: ['#a4604a', '#743c37', '#4c2630'],
  label: ['#ff8d74', '#e14f45', '#a8333d'], skin: ['#ffdfbd', '#f3bd90', '#cf8c66'], skin2: ['#e6b48b', '#c58a62', '#955f45'],
  hair: ['#8a5a3c', '#643d2c', '#432821'], teal: ['#5fd3c0', '#2ba396', '#1c7274'], yellow: ['#ffe58a', '#f6bf3f', '#c98a28'],
  denim: ['#7187c9', '#4c5fa3', '#354379'], coat: ['#9b5a78', '#6f3a5a', '#4a2644'], felt: ['#6b5b66', '#4a3d4c', '#322836'],
  leaf: ['#8fd65a', '#4fa845', '#2c7a40'], leaf2: ['#6cc04f', '#3b9142', '#23663a'], rock: ['#d8d2c4', '#a9a298', '#777181'],
} satisfies Record<string, Ramp>;

class Px {
  g: (string | null)[];
  constructor(public w: number, public h: number) { this.g = Array(w * h).fill(null); }
  get(x: number, y: number) { return x < 0 || y < 0 || x >= this.w || y >= this.h ? null : this.g[y * this.w + x]; }
  dot(c: string | null, ...xy: number[]) {
    for (let i = 0; i < xy.length; i += 2) {
      const x = Math.round(xy[i]), y = Math.round(xy[i + 1]);
      if (x >= 0 && y >= 0 && x < this.w && y < this.h) this.g[y * this.w + x] = c;
    }
    return this;
  }
  rect(x: number, y: number, w: number, h: number, c: string) {
    for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) this.dot(c, x + i, y + j);
    return this;
  }
  /** Upright box shaded left to right like a cylinder. */
  tube(x: number, y: number, w: number, h: number, r: Ramp) {
    for (let i = 0; i < w; i++) this.rect(x + i, y, 1, h, r[i < w * 0.35 ? 0 : i < w * 0.75 ? 1 : 2]);
    return this;
  }
  /** Ball lit from the upper left. `rim` draws a dark edge where it overlaps what is already there. */
  ball(cx: number, cy: number, rx: number, ry: number, r: Ramp, rim = false) {
    for (let y = Math.floor(cy - ry - 1); y <= cy + ry + 1; y++) for (let x = Math.floor(cx - rx - 1); x <= cx + rx + 1; x++) {
      const nx = (x - cx) / rx, ny = (y - cy) / ry;
      if (nx * nx + ny * ny <= 1.02) {
        const lit = -(nx * 0.55 + ny * 0.83);
        this.dot(r[lit > 0.42 ? 0 : lit < -0.38 ? 2 : 1], x, y);
      } else if (rim && this.get(x, y) && ((x - cx) / (rx + 1)) ** 2 + ((y - cy) / (ry + 1)) ** 2 <= 1.02) this.dot(RIM, x, y);
    }
    return this;
  }
  line(x0: number, y0: number, x1: number, y1: number, c: string) {
    const n = Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0), 1);
    for (let i = 0; i <= n; i++) this.dot(c, x0 + ((x1 - x0) * i) / n, y0 + ((y1 - y0) * i) / n);
    return this;
  }
  /** Eye with a highlight. */
  eye(x: number, y: number, h = 3) { return this.rect(x, y, 2, h, RIM).dot('#ffffff', x, y); }
  outline() {
    const src = [...this.g];
    const full = (x: number, y: number) => x >= 0 && y >= 0 && x < this.w && y < this.h && src[y * this.w + x];
    for (let y = 0; y < this.h; y++) for (let x = 0; x < this.w; x++) {
      if (!full(x, y) && (full(x - 1, y) || full(x + 1, y) || full(x, y - 1) || full(x, y + 1))) this.dot(RIM, x, y);
    }
    return this;
  }
  canvas() {
    const c = document.createElement('canvas');
    c.width = this.w; c.height = this.h;
    const ctx = c.getContext('2d')!;
    this.g.forEach((col, i) => { if (col) { ctx.fillStyle = col; ctx.fillRect(i % this.w, Math.floor(i / this.w), 1, 1); } });
    return c;
  }
}
const sprite = (f: (p: Px) => void) => { const p = new Px(32, 32); f(p); return p.outline().canvas(); };
const tile = (f: (p: Px) => void, h = TILE) => { const p = new Px(TILE, h); f(p); return p.canvas(); };

/** Repeatable noise, so tiles look the same every time. */
function noise(seed: number) { return () => (seed = (seed * 16807) % 2147483647) / 2147483647; }

// ---------------------------------------------------------------- creatures and people

// A living clay kiln. The grate in its belly glows.
const kilnip = () => sprite(p => {
  p.ball(9, 28, 3, 2, R.clayDark).ball(22, 28, 3, 2, R.clayDark);
  p.ball(4.5, 19, 2, 3, R.clayDark).ball(26.5, 19, 2, 3, R.clayDark);
  p.tube(13, 3, 6, 6, R.clay).rect(12, 3, 8, 2, R.clay[2]).dot(R.clay[0], 12, 3, 13, 3, 14, 3);
  p.dot(R.fire[1], 14, 2, 17, 2, 15, 1).dot(R.fire[2], 15, 2, 16, 2);
  p.ball(15.5, 18, 10.5, 10.5, R.clay);
  p.line(7, 12, 9, 14, R.clay[2]).line(9, 14, 8, 16, R.clay[2]); // crack
  p.eye(10, 13).eye(20, 13).dot(R.gill[0], 8, 17, 9, 17, 22, 17, 23, 17);
  p.ball(15.5, 23, 5.5, 4.5, [RIM, RIM, RIM]).ball(15.5, 23.5, 4, 3, R.fire);
  p.rect(13, 19, 1, 9, RIM).rect(17, 19, 1, 9, RIM);
});

// A moth whose body is a light bulb.
const filamoth = () => sprite(p => {
  for (const s of [-1, 1]) {
    const X = (d: number) => 15.5 + s * d;
    p.ball(X(7.5), 21, 5, 5, R.wing2).ball(X(9), 12.5, 6, 6.5, R.wing, true);
    p.ball(X(9.5), 12, 2.6, 2.6, R.bulb, true).dot(RIM, X(9.5), 12);
    p.line(X(2), 6, X(4), 2, R.steel[1]).line(X(4), 2, X(6), 3, R.steel[1]).dot(R.fire[1], X(6), 4);
  }
  p.ball(15.5, 24, 4, 5, R.bulb, true).line(14, 24, 15, 22, R.fire[2]).line(15, 22, 16, 24, R.fire[2]).line(16, 24, 17, 22, R.fire[2]);
  p.rect(13, 16, 6, 4, R.steel[1]).rect(13, 17, 6, 1, R.steel[2]).rect(13, 19, 6, 1, R.steel[2]).dot(R.steel[0], 13, 16, 14, 16, 13, 18, 14, 18);
  p.ball(15.5, 11, 5, 4.5, R.fur, true).eye(12, 10).eye(18, 10);
  p.ball(15.5, 15, 4, 1.6, R.fur);
});

// A newt that carries its pond around in a corked bottle. Faces left.
const bottlenewt = () => sprite(p => {
  p.ball(25, 26, 4, 2.4, R.newt).ball(29, 23.5, 1.8, 2.5, R.newt);
  p.ball(10, 28, 2.2, 1.6, R.newt).ball(21, 28, 2.2, 1.6, R.newt);
  p.ball(16, 24, 8.5, 4.5, R.newt).ball(14, 27, 6, 1.6, R.belly);
  // bottle
  p.ball(20, 14.5, 6.5, 7, R.glass, true).ball(20, 17, 5.2, 4.2, R.water).rect(15, 13, 11, 2, R.glass[1]).rect(16, 14, 9, 1, '#ffffff');
  p.tube(18, 4, 5, 5, R.glass).rect(18, 2, 5, 3, R.cork[1]).dot(R.cork[0], 18, 2, 19, 2, 18, 3);
  p.line(16, 11, 15, 14, '#ffffff').dot('#d9f6ff', 21, 17, 19, 19, 23, 18);
  // head
  for (const [x, y] of [[13, 13], [14, 16], [14, 19]]) p.ball(x, y, 2, 1.2, R.gill, true);
  p.ball(8, 18, 6.2, 5.5, R.newt, true).ball(6.5, 21, 4, 2, R.belly).eye(5, 16).eye(10, 16).line(5, 21, 8, 21, R.newt[2]);
});

// A badger with a living lawn on its back. Faces left.
const sodger = () => sprite(p => {
  for (const x of [10, 15, 21, 26]) p.ball(x, 28, 2.2, 1.8, R.badger);
  p.ball(18.5, 21, 10.5, 6.5, R.badger);
  p.ball(19, 17, 10.5, 3, R.soil, true).ball(19, 13.5, 10.5, 5, R.turf);
  for (const x of [10, 13, 17, 21, 24, 27]) p.rect(x, 17, 2, 2, R.turf[1]).dot(R.turf[2], x, 19);
  for (const [x, y] of [[13, 7], [18, 6], [24, 7]]) p.line(x, y, x + 1, y + 3, R.turf[0]).line(x + 3, y + 1, x + 1, y + 3, R.turf[2]);
  p.dot('#ffffff', 16, 11, 18, 11, 17, 10, 17, 12, 23, 13, 25, 13, 24, 12, 24, 14).dot(R.fire[1], 17, 11, 24, 13);
  p.ball(5, 14.5, 1.8, 1.8, R.badger).ball(11.5, 14.5, 1.8, 1.8, R.badger, true);
  p.ball(8, 20, 6, 5.5, R.white, true);
  p.line(5, 15, 4, 22, R.badger[1]).line(6, 15, 5, 22, R.badger[1]).line(10, 15, 11, 22, R.badger[1]).line(11, 15, 12, 22, R.badger[1]);
  p.dot('#ffffff', 5, 18, 11, 18).rect(4, 19, 2, 2, RIM).rect(10, 19, 2, 2, RIM);
  p.rect(6, 22, 3, 2, RIM).dot(R.gill[0], 6, 22);
});

// A rhinoceros beetle that has moved into a tin can. Faces left.
const tinhorn = () => sprite(p => {
  for (const x of [10, 16, 23]) p.line(x, 25, x - 2, 29, R.beetle[1]).line(x + 1, 25, x - 1, 29, R.beetle[2]);
  // can lying on its side
  for (let y = 0; y < 15; y++) {
    const t = y / 14, c = (r: Ramp) => r[t < 0.3 ? 0 : t < 0.68 ? 1 : 2];
    p.rect(12, 11 + y, 17, 1, c(R.steel)).rect(16, 11 + y, 9, 1, c(R.label));
  }
  p.rect(14, 11, 1, 15, R.steel[2]).rect(27, 11, 1, 15, R.steel[2]);
  p.ball(20.5, 18, 3, 3.4, R.yellow).dot(R.leaf[1], 20, 14, 21, 14, 22, 13);
  // jagged lid
  p.line(28, 10, 30, 5, R.steel[0]).line(29, 10, 31, 5, R.steel[1]).line(27, 10, 29, 6, R.steel[1]);
  // head and horn
  p.ball(9, 20, 5.5, 5.5, R.beetle, true);
  p.line(6, 15, 3, 10, R.beetle[0]).line(7, 15, 4, 10, R.beetle[1]).line(8, 15, 5, 10, R.beetle[2]).line(3, 9, 5, 5, R.beetle[0]).line(4, 9, 6, 5, R.beetle[1]);
  p.eye(5, 18).eye(10, 18).line(6, 23, 9, 23, R.beetle[2]);
});

const you = () => sprite(p => {
  p.ball(22, 21, 3.5, 4.5, R.cork); // backpack
  p.tube(11, 25, 4, 4, R.denim).tube(17, 25, 4, 4, R.denim).rect(10, 28, 5, 2, R.hair[1]).rect(17, 28, 5, 2, R.hair[1]);
  p.ball(16, 22, 5.5, 4.5, R.yellow, true).ball(9.5, 23, 1.8, 2.5, R.skin, true).ball(22.5, 23, 1.8, 2.5, R.skin, true);
  p.ball(16, 11, 8, 7.5, R.hair).ball(16, 13.5, 6.6, 5, R.skin);
  p.ball(12, 8.5, 5, 3, R.hair).ball(20, 8.5, 4.5, 2.8, R.hair).dot(R.hair[1], 9, 12, 9, 13, 23, 12, 23, 13).line(16, 3, 19, 1, R.hair[1]);
  p.rect(9, 6, 15, 2, R.steel[2]).ball(13, 6.5, 2.4, 2, R.glass, true).ball(19, 6.5, 2.4, 2, R.glass, true); // goggles
  p.eye(12, 12, 4).eye(19, 12, 4).dot(R.gill[0], 11, 16, 21, 16);
  p.rect(11, 18, 11, 3, R.teal[1]).rect(11, 18, 11, 1, R.teal[0]).rect(11, 20, 4, 4, R.teal[2]).rect(11, 20, 3, 3, R.teal[1]); // scarf
});

const poacher = () => sprite(p => {
  p.tube(11, 25, 4, 4, R.felt).tube(17, 25, 4, 4, R.felt).rect(10, 28, 5, 2, RIM).rect(17, 28, 5, 2, RIM);
  p.ball(16, 22, 6.5, 6, R.coat, true).rect(15, 19, 2, 9, R.coat[2]).ball(8.5, 22, 2, 3, R.coat, true).ball(23.5, 22, 2, 3, R.coat, true);
  p.ball(16, 13, 6.8, 6, R.skin2).rect(10, 16, 13, 4, R.label[1]).rect(10, 16, 13, 1, R.label[0]).dot(R.label[2], 14, 18, 18, 18, 16, 19); // bandana
  p.rect(11, 12, 3, 1, RIM).rect(18, 12, 3, 1, RIM).rect(12, 13, 2, 2, RIM).rect(18, 13, 2, 2, RIM);
  p.ball(16, 9.5, 12, 2.6, R.felt, true).ball(16, 5.5, 6.5, 4.5, R.felt).rect(10, 7, 13, 2, R.label[1]);
  // bolt thrower
  p.rect(1, 22, 11, 2, R.cork[1]).rect(1, 22, 11, 1, R.cork[0]).line(4, 18, 4, 27, R.steel[1]).line(5, 18, 5, 27, R.steel[2]);
});

export const PORTRAITS: Record<string, () => HTMLCanvasElement> = { you, kilnip, filamoth, poacher, bottlenewt, sodger, tinhorn };

// ---------------------------------------------------------------- ground

const GRASS = ['#8ed36b', '#80c860', '#6db554'];
function lawn(p: Px, seed: number, colours = GRASS) {
  const r = noise(seed * 7919 + 13);
  p.rect(0, 0, TILE, TILE, colours[1]);
  for (let i = 0; i < 5; i++) {
    const x = 2 + Math.floor(r() * 19), y = 3 + Math.floor(r() * 18);
    p.dot(colours[2], x, y, x + 1, y + 1, x + 2, y).dot(colours[0], x, y - 1, x + 2, y - 1);
  }
}
const grass = (seed: number) => tile(p => {
  lawn(p, seed);
  const r = noise(seed * 31 + 7);
  if (r() < 0.16) { // a flower
    const x = 5 + Math.floor(r() * 13), y = 5 + Math.floor(r() * 13), c = ['#ffffff', '#ffd1e0', '#ffe27a'][Math.floor(r() * 3)];
    p.dot(c, x - 1, y, x + 1, y, x, y - 1, x, y + 1).dot('#f6a63a', x, y).dot(GRASS[2], x, y + 2);
  }
});

/** Edges are drawn where the neighbour differs: [up, right, down, left]. */
export type Edges = [boolean, boolean, boolean, boolean];
const path = (seed: number, [u, r, d, l]: Edges) => tile(p => {
  const n = noise(seed * 101 + 3), C = ['#f3e0ae', '#e6cd93', '#cba76c'];
  p.rect(0, 0, 24, 24, C[1]);
  for (let i = 0; i < 7; i++) p.dot(C[i % 2 ? 0 : 2], n() * 23, n() * 23);
  for (let i = 0; i < 24; i++) {
    const w = i % 6 < 3 ? 2 : 1;
    if (u) p.rect(i, 0, 1, w, GRASS[1]).dot(C[2], i, w);
    if (d) p.rect(i, 24 - w, 1, w, GRASS[1]).dot(GRASS[2], i, 23 - w);
    if (l) p.rect(0, i, w, 1, GRASS[1]).dot(C[2], w, i);
    if (r) p.rect(24 - w, i, w, 1, GRASS[1]).dot(C[2], 23 - w, i);
  }
});
const water = (seed: number, frame: number, [u, r, d, l]: Edges) => tile(p => {
  const n = noise(seed * 53 + 11);
  p.rect(0, 0, 24, 24, '#58b4ea');
  for (let i = 0; i < 3; i++) {
    const x = (Math.floor(n() * 16) + frame * 2), y = 4 + i * 7 + Math.floor(n() * 3);
    p.rect(x, y, 5, 1, '#a8e2fb').rect(x + 1, y + 1, 5, 1, '#3f97d6');
  }
  const bank = '#c9a566', foam = frame ? '#d9f4ff' : '#a8e2fb';
  if (u) p.rect(0, 0, 24, 3, bank).rect(0, 0, 24, 1, GRASS[2]).rect(0, 3, 24, 2, '#3f97d6').rect(0, 5, 24, 1, foam);
  if (d) p.rect(0, 22, 24, 2, '#e6cd93').rect(0, 21, 24, 1, foam);
  if (l) p.rect(0, 0, 2, 24, bank).rect(2, 0, 1, 24, foam);
  if (r) p.rect(22, 0, 2, 24, bank).rect(21, 0, 1, 24, foam);
});
const ash = () => tile(p => {
  lawn(p, 5, ['#a99c8c', '#8d8078', '#6d625f']);
  p.dot('#4a4148', 5, 7, 6, 7, 15, 16, 16, 16, 17, 15, 8, 18).dot('#c4b9a8', 11, 5, 19, 9, 4, 14);
});
/** Tall grass: back blades sit behind a unit, front blades cover its feet. */
const tall = (front: boolean) => tile(p => {
  for (const [row, y] of (front ? [[1, 23]] : [[0, 11], [1, 17]]) as [number, number][]) {
    for (let x = row ? 0 : 3; x < 24; x += 6) {
      p.rect(x + 1, y - 6, 4, 7, R.leaf[1]).rect(x + 1, y - 8, 1, 8, R.leaf[0]).rect(x + 2, y - 10, 1, 10, R.leaf[0]);
      p.rect(x + 3, y - 9, 1, 9, R.leaf[1]).rect(x + 4, y - 7, 1, 8, R.leaf[2]).rect(x, y - 5, 1, 5, R.leaf[1]).rect(x + 5, y - 4, 1, 5, R.leaf[2]);
    }
  }
});
const fire = (frame: number) => tile(p => {
  for (const [i, [x, h]] of [[5, 13], [12, 19], [19, 14]].entries()) {
    const top = h + ((i + frame) % 2 ? 3 : 0);
    for (let y = 0; y < top; y++) {
      const w = Math.max(0, 4.6 * Math.sin(Math.PI * Math.min(1, 0.22 + (1 - y / top) * 0.62)) * (1 - y / top) + 0.6);
      const lean = Math.sin(y / 3 + frame * 2) * 1.2;
      for (let d = -w; d <= w; d++) p.dot(Math.abs(d) < w * 0.35 && y < top * 0.5 ? R.fire[0] : Math.abs(d) < w * 0.7 && y < top * 0.75 ? R.fire[1] : R.fire[2], x + d + lean, 22 - y);
    }
  }
});
const tree = () => { const p = new Px(TILE, 36); p.tube(9, 26, 6, 8, R.soil).ball(11.5, 21, 10.5, 8, R.leaf2).ball(11.5, 12, 9.5, 9, R.leaf2, true).ball(8, 7.5, 4, 3, R.leaf);
  p.dot(R.leaf2[2], 15, 13, 16, 14, 17, 13, 6, 22, 7, 23, 8, 22, 15, 24, 16, 25, 17, 24, 10, 16, 11, 17); return p.outline().canvas(); };
// A chunk of old-world wall with a dead window and ivy.
const ruin = () => { const p = new Px(TILE, 32); p.rect(1, 5, 22, 26, R.rock[1]).rect(1, 5, 22, 5, R.rock[0]).rect(1, 28, 22, 3, R.rock[2]).rect(20, 10, 3, 21, R.rock[2]);
  p.dot(null, 1, 5, 2, 5, 3, 5, 1, 6, 2, 6, 1, 7, 12, 5, 13, 5, 22, 5, 21, 5, 22, 6);
  p.rect(6, 14, 11, 9, RIM).rect(7, 15, 9, 7, '#3c5a78').line(8, 20, 12, 16, '#7fb0c9').line(9, 21, 14, 16, '#7fb0c9').rect(11, 14, 1, 9, RIM);
  p.line(3, 12, 5, 18, R.rock[2]).line(5, 18, 3, 22, R.rock[2]);
  for (const [x, y] of [[19, 6], [21, 9], [18, 10], [20, 13], [21, 17], [19, 19], [21, 22], [3, 27], [6, 28], [9, 27]]) p.ball(x, y, 1.8, 1.6, R.leaf);
  return p.outline().canvas(); };

export const ART = { grass, path, water, ash, tall, fire, tree, ruin };
