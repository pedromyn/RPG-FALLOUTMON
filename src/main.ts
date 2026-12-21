import Phaser from 'phaser';
import { STRONG, TYPES, active, attack, createBattle, dist, endTurn, moveTo, pathTo, preview, reachable, targets, tileAt, unitAt } from './battle';
import type { Battle, Ev, Move, Pos, Terrain, Type, Unit } from './battle';
import { aiStep } from './ai';
import { MAP, PLACED } from './data';
import { ART, PORTRAITS, TILE } from './sprites';
import type { Edges } from './sprites';

const $ = <T extends HTMLElement>(id: string) => document.getElementById(id) as T;
const ZOOM = 3; // the map is drawn at 3x, then the browser scales it smoothly to fit
const W = MAP[0].length * TILE, H = MAP.length * TILE;
const calm = matchMedia('(prefers-reduced-motion: reduce)').matches;
const COLOUR: Record<Type, number> = { Ember: 0xf4722b, Tide: 0x3f9be0, Bloom: 0x62b944, Volt: 0xffd84f, Stone: 0xa9a298, Scrap: 0x8fa0b0 };
const portrait = Object.fromEntries(Object.entries(PORTRAITS).map(([k, draw]) => [k, draw()]));
const face = Object.fromEntries(Object.entries(portrait).map(([k, c]) => [k, c.toDataURL()]));

interface View { img: Phaser.GameObjects.Image; hp: number }

class BattleScene extends Phaser.Scene {
  b!: Battle;
  views: View[] = [];
  aiming: Move | null = null;
  cursor: Pos | null = null;
  busy = true;
  under!: Phaser.GameObjects.Graphics;
  over!: Phaser.GameObjects.Graphics;
  tallBack = new Map<number, Phaser.GameObjects.Image[]>();
  fires = new Map<number, Phaser.GameObjects.Image>();

  constructor() { super('battle'); }

  create() {
    this.b = createBattle(MAP, PLACED);
    this.views = []; this.tallBack.clear(); this.fires.clear();
    this.aiming = null; this.cursor = null; this.busy = true;
    this.cameras.main.setZoom(ZOOM).centerOn(W / 2, H / 2);
    this.drawGround();
    this.under = this.add.graphics().setDepth(1);
    this.over = this.add.graphics().setDepth(9000);
    for (const u of this.b.units) {
      this.tex(u.key, () => portrait[u.key]);
      const img = this.add.image(u.x * TILE + 12, u.y * TILE + 22, u.key).setOrigin(0.5, 30 / 32).setFlipX(u.side === 'player');
      this.views.push({ img, hp: u.hp });
    }
    this.input.on('pointermove', (p: Phaser.Input.Pointer) => this.point(p));
    this.input.on('pointerdown', (p: Phaser.Input.Pointer) => { this.point(p); this.act(); });
    this.input.on('gameout', () => { this.cursor = null; this.hud(); });
    $('banner').hidden = true;
    void this.next();
  }

  tex(key: string, draw: () => HTMLCanvasElement) {
    if (!this.textures.exists(key)) this.textures.addCanvas(key, draw());
    return key;
  }

  drawGround() {
    const { w, h, tiles } = this.b;
    const differs = (x: number, y: number, t: Terrain) => x >= 0 && y >= 0 && x < w && y < h && tileAt(this.b, x, y).terrain !== t;
    const waters: [Phaser.GameObjects.Image, string][] = [];
    tiles.forEach(({ terrain }, i) => {
      const x = i % w, y = Math.floor(i / w), px = x * TILE, py = y * TILE;
      const put = (key: string, draw: () => HTMLCanvasElement, depth = 0) => this.add.image(px, py + TILE, this.tex(key, draw)).setOrigin(0, 1).setDepth(depth);
      const edges: Edges = [differs(x, y - 1, terrain), differs(x + 1, y, terrain), differs(x, y + 1, terrain), differs(x - 1, y, terrain)];
      if (terrain === 'path') put(`path${i}`, () => ART.path(i, edges));
      else if (terrain === 'water') {
        this.tex(`water${i}b`, () => ART.water(i, 1, edges));
        waters.push([put(`water${i}a`, () => ART.water(i, 0, edges)), `water${i}`]);
      } else put(`grass${i}`, () => ART.grass(i + 1));
      if (terrain === 'tree') put('tree', ART.tree, y * TILE + 20);
      if (terrain === 'ruin') put('ruin', ART.ruin, y * TILE + 20);
      if (terrain === 'tall') this.tallBack.set(i, [put('tallB', () => ART.tall(false), 0.5), put('tallF', () => ART.tall(true), y * TILE + 23)]);
    });
    this.tex('ash', ART.ash); this.tex('fire0', () => ART.fire(0)); this.tex('fire1', () => ART.fire(1));
    if (calm) return;
    let n = 0;
    this.time.addEvent({ delay: 180, loop: true, callback: () => {
      n++;
      for (const f of this.fires.values()) f.setTexture(`fire${n % 2}`);
      if (n % 4 === 0) for (const [img, key] of waters) img.setTexture(key + (n % 8 ? 'b' : 'a'));
    } });
  }

  refreshTile(x: number, y: number) {
    const i = y * this.b.w + x, tile = this.b.tiles[i];
    this.fires.get(i)?.destroy();
    this.fires.delete(i);
    if (tile.fire) this.fires.set(i, this.add.image(x * TILE, (y + 1) * TILE, 'fire0').setOrigin(0, 1).setDepth(y * TILE + 23.5));
    if (tile.terrain === 'ash' && this.tallBack.has(i)) {
      const [back, front] = this.tallBack.get(i)!;
      back.setTexture('ash'); front.destroy();
      this.tallBack.delete(i);
    }
  }

  // ---------------------------------------------------------------- input

  get mine() { return !this.busy && !this.b.winner && active(this.b).side === 'player'; }

  point(p: Phaser.Input.Pointer) {
    const x = Math.floor(p.x / ZOOM / TILE), y = Math.floor(p.y / ZOOM / TILE);
    const next = x >= 0 && y >= 0 && x < this.b.w && y < this.b.h ? { x, y } : null;
    if (next?.x === this.cursor?.x && next?.y === this.cursor?.y) return;
    this.cursor = next;
    this.hud();
  }

  key(e: KeyboardEvent) {
    if ($<HTMLDialogElement>('rules').open || this.b.winner || e.ctrlKey || e.metaKey || e.altKey) return;
    const arrow = ({ ArrowUp: [0, -1], ArrowDown: [0, 1], ArrowLeft: [-1, 0], ArrowRight: [1, 0] } as Record<string, number[]>)[e.key];
    if (arrow) {
      const c = this.cursor ?? active(this.b);
      this.cursor = { x: Phaser.Math.Clamp(c.x + arrow[0], 0, this.b.w - 1), y: Phaser.Math.Clamp(c.y + arrow[1], 0, this.b.h - 1) };
      this.hud();
    } else if (e.key === 'Enter' && !(e.target instanceof HTMLButtonElement)) this.act();
    else if (e.key === 'Escape') this.aim(null);
    else if (e.key.toLowerCase() === 'e') this.finish();
    else if (/^[1-9]$/.test(e.key) && this.mine) { const m = active(this.b).moves[+e.key - 1]; if (m) this.aim(m); else return; }
    else return;
    e.preventDefault();
    if (arrow) (document.activeElement as HTMLElement | null)?.blur();
  }

  aim(m: Move | null) {
    if (!this.mine || (m && active(this.b).ap < m.ap)) return;
    this.aiming = m === this.aiming ? null : m;
    this.hud();
  }

  act() {
    const c = this.cursor;
    if (!this.mine || !c) return;
    const u = active(this.b);
    if (this.aiming) {
      if (targets(this.b, u, this.aiming).some(p => p.x === c.x && p.y === c.y)) void this.run(attack(this.b, this.aiming, c.x, c.y));
    } else if (reachable(this.b, u).get(c.y * this.b.w + c.x)?.cost) void this.run(moveTo(this.b, c.x, c.y));
  }

  finish() { if (this.mine) void this.run(endTurn(this.b)); }

  // ---------------------------------------------------------------- playback

  async run(evs: Ev[]) {
    this.busy = true;
    this.hud();
    await this.play(evs);
    await this.next();
  }

  /** Lets enemies act until it is the player's turn or the fight is over. */
  async next() {
    this.busy = true;
    while (!this.b.winner) {
      const u = active(this.b);
      if (u.side === 'player' && u.ap > 0) break;
      this.hud();
      if (u.side === 'foe') await this.wait(320);
      await this.play((u.side === 'foe' && aiStep(this.b)) || endTurn(this.b));
    }
    this.busy = false;
    if (this.aiming && (!active(this.b).moves.includes(this.aiming) || active(this.b).ap < this.aiming.ap)) this.aiming = null;
    this.hud();
    if (this.b.winner) {
      const won = this.b.winner === 'player';
      $('banner').querySelector('h1')!.textContent = won ? 'You won!' : 'You were beaten';
      $('banner').querySelector('p')!.textContent = won ? `The poacher's crew is down after ${this.b.round} rounds.` : 'Keep yourself behind your creatures, or out of sight.';
      $('banner').hidden = false;
      $('again').focus();
    }
  }

  wait(ms: number) { return new Promise<void>(r => this.time.delayedCall(ms, r)); }
  tween(targets: object, props: object, duration: number, extra: object = {}) {
    return new Promise<void>(r => this.tweens.add({ targets, ...props, duration, ...extra, onComplete: () => r() }));
  }

  float(p: Pos, text: string, cls = '') {
    const el = document.createElement('b');
    el.textContent = text; el.className = cls;
    el.style.left = `${((p.x + 0.5) / this.b.w) * 100}%`;
    el.style.top = `${((p.y + 0.1) / this.b.h) * 100}%`;
    $('floats').append(el);
    setTimeout(() => el.remove(), 1000);
  }

  async play(evs: Ev[]) {
    for (const e of evs) {
      const v = 'id' in e ? this.views[e.id] : null;
      // Where the sprite is now; the battle state may already be further ahead.
      const here = v && { x: (v.img.x - 12) / TILE, y: (v.img.y - 22) / TILE };
      switch (e.t) {
        case 'step': {
          const x = e.x * TILE + 12;
          if (x !== v!.img.x) v!.img.setFlipX(x > v!.img.x);
          await this.tween(v!.img, { x, y: e.y * TILE + 22 }, 110);
          break;
        }
        case 'attack': await this.strike(v!.img, e); break;
        case 'hit':
          v!.hp = e.hp;
          this.float(here!, `${e.dmg}${e.mult > 1 ? ' strong!' : e.mult < 1 ? ' weak' : ''}`, e.mult > 1 ? 'strong' : e.mult < 1 ? 'weak' : '');
          if (calm) await this.wait(300);
          else await this.tween(v!.img, { alpha: 0.25 }, 70, { yoyo: true, repeat: 1 });
          break;
        case 'heal': v!.hp = e.hp; this.float(here!, `+${e.amount}`, 'heal'); await this.wait(300); break;
        case 'miss': this.float(here!, 'Miss', 'weak'); await this.wait(300); break;
        case 'faint': await this.tween(v!.img, { alpha: 0, scaleY: 0.2 }, 350); v!.img.setVisible(false); break;
        case 'tile': this.refreshTile(e.x, e.y); await this.wait(60); break;
        case 'end': await this.wait(500); break;
      }
    }
  }

  async strike(img: Phaser.GameObjects.Image, { move, x, y }: Extract<Ev, { t: 'attack' }>) {
    const to = { x: x * TILE + 12, y: y * TILE + 12 }, dx = to.x - img.x, dy = to.y + 10 - img.y;
    if (dx) img.setFlipX(dx > 0);
    if (move.heal) return;
    if (Math.abs(dx) + Math.abs(dy) <= TILE + 1) return this.tween(img, { x: img.x + dx * 0.45, y: img.y + dy * 0.45 }, 90, { yoyo: true });
    const shot = this.add.circle(img.x, img.y - 12, 3.5, move.type ? COLOUR[move.type] : 0xf1ede0).setStrokeStyle(1, 0x2b2438).setDepth(8000);
    await this.tween(shot, to, 60 + Math.hypot(dx, dy) * 1.8);
    shot.destroy();
  }

  // ---------------------------------------------------------------- drawing

  update(time: number) {
    const { b, under: g, over: o } = this;
    g.clear(); o.clear();
    const box = (p: Pos, colour: number, alpha: number) => g.fillStyle(colour, alpha).fillRect(p.x * TILE + 1, p.y * TILE + 1, TILE - 2, TILE - 2);
    const u = b.winner ? null : active(b);
    if (this.mine && u) {
      if (this.aiming) {
        const at = targets(b, u, this.aiming);
        for (let y = 0; y < b.h; y++) for (let x = 0; x < b.w; x++) if (dist(u, { x, y }) <= this.aiming.range) box({ x, y }, 0xffffff, 0.16);
        for (const p of at) box(p, this.aiming.heal ? 0x58c74b : 0xe14f45, unitAt(b, p.x, p.y) ? 0.75 : 0.35);
      } else {
        const reach = reachable(b, u);
        for (const s of reach.values()) if (s.cost) box(s, 0x8fd0ff, 0.5);
        const goal = this.cursor && reach.get(this.cursor.y * b.w + this.cursor.x);
        if (goal) for (const s of pathTo(goal)) box(s, 0xffffff, 0.55);
      }
    }
    for (const [i, v] of this.views.entries()) {
      if (!v.img.visible) continue;
      const { x, y } = v.img, unit = b.units[i];
      v.img.setDepth(y);
      if (v.hp > 0 && !calm) v.img.setScale(1, 1 + 0.025 * Math.sin(time / 260 + i * 1.7));
      g.fillStyle(0x2b2438, 0.3).fillEllipse(x, y, 20, 7);
      if (unit === u) g.lineStyle(1.5, 0xffffff, 1).strokeEllipse(x, y, 25, 11);
      const frac = v.hp / unit.maxHp;
      o.fillStyle(0x2b2438).fillRect(x - 11, y + 1, 22, 4);
      o.fillStyle(unit.side === 'foe' ? 0xf0574b : 0x6fe05f).fillRect(x - 10, y + 2, 20 * frac, 2);
    }
    if (this.cursor && !b.winner) o.lineStyle(1.5, 0xffffff, 1).strokeRect(this.cursor.x * TILE + 1, this.cursor.y * TILE + 1, TILE - 2, TILE - 2);
  }

  /** What acting on the tile under the cursor would do. */
  describe(): { text: string; cost: number } {
    const b = this.b, u = active(b), c = this.cursor;
    if (b.winner) return { text: 'The fight is over.', cost: 0 };
    if (u.side === 'foe') return { text: `${u.name} is acting.`, cost: 0 };
    if (this.aiming) {
      const m = this.aiming;
      const legal = targets(b, u, m);
      if (c && legal.some(p => p.x === c.x && p.y === c.y)) {
        const hits = preview(b, u, m, c.x, c.y).map(h => m.heal
          ? `${h.unit.name}: heals ${-h.dmg} HP.`
          : `${h.unit.name}${h.unit.side === 'player' ? ' (your side!)' : ''}: ${h.chance}% to hit, about ${h.dmg} damage${h.mult > 1 ? ', strong' : h.mult < 1 ? ', weak' : ''}.`);
        const tile = tileAt(b, c.x, c.y);
        if (m.type === 'Ember' && tile.terrain === 'tall' && !tile.fire) hits.push('Sets the grass on fire.');
        if (m.type === 'Tide' && tile.fire) hits.push('Puts the fire out.');
        return { text: hits.join(' '), cost: m.ap };
      }
      return { text: legal.length ? `${m.name}: choose a ${m.heal ? 'green' : 'red'} tile.` : `${m.name}: nothing in range. Move closer or pick another move.`, cost: m.ap };
    }
    const there = c && unitAt(b, c.x, c.y);
    if (there && there !== u) {
      const weak = there.type ? ` ${there.type} type, weak to ${TYPES.filter(t => STRONG[t].includes(there.type!)).join(' and ')}.` : '';
      return { text: `${there.name}: ${there.hp}/${there.maxHp} HP.${weak}`, cost: 0 };
    }
    const step = c && reachable(b, u).get(c.y * b.w + c.x);
    if (step?.cost) {
      const tile = tileAt(b, step.x, step.y);
      const note = tile.fire && u.type !== 'Ember' ? ' This tile is burning!' : tile.terrain === 'tall' ? ' Cover from ranged attacks.' : tile.terrain === 'water' ? ' Volt moves conduct here.' : '';
      return { text: `Walk here for ${step.cost} AP.${note}`, cost: step.cost };
    }
    return { text: `${u.leader ? 'Your' : `${u.name}'s`} turn. Click a blue tile to walk, or pick a move.`, cost: 0 };
  }

  hud() {
    const b = this.b, u: Unit = active(b), { text, cost } = this.describe();
    const queue = b.order.slice(b.turn).concat(b.order.slice(0, b.turn)).filter(id => b.units[id].hp > 0);
    $('order').innerHTML = queue.map((id, i) => { const q = b.units[id];
      return `<li class="${q.side}${i ? '' : ' now'}" title="${q.name}"><img src="${face[q.key]}" alt="${q.name}"></li>`; }).join('');
    $('who').innerHTML = `<img src="${face[u.key]}" alt=""><div><h2>${u.name}<span>Round ${b.round}</span></h2>
      <div class="stat">HP <span class="bar"><i style="width:${(u.hp / u.maxHp) * 100}%"></i></span> ${u.hp}/${u.maxHp}</div>
      <div class="stat">AP <span class="pips">${Array.from({ length: u.maxAp }, (_, i) => `<i class="${i >= u.ap ? '' : i >= u.ap - cost ? 'on use' : 'on'}"></i>`).join('')}</span> ${u.ap}/${u.maxAp}</div></div>`;
    if (u.side === 'player') {
      const focused = document.activeElement?.getAttribute('data-move');
      $('moves').innerHTML = u.moves.map((m, i) => `<button data-move="${i}" aria-pressed="${m === this.aiming}" ${!this.mine || u.ap < m.ap ? 'disabled' : ''}>
        <b>${i + 1}. ${m.name}</b><small>${m.ap} AP, ${m.heal ? 'heals' : `range ${m.range}`}${m.type ? `, ${m.type}` : ''}</small></button>`).join('');
      if (focused) $('moves').querySelector<HTMLElement>(`[data-move="${focused}"]`)?.focus();
    } else for (const el of $('moves').querySelectorAll('button')) el.disabled = true;
    if ($('info').textContent !== text) $('info').textContent = text;
    $<HTMLButtonElement>('end').disabled = !this.mine;
  }
}

const scene = new BattleScene();
if (import.meta.env.DEV) Object.assign(globalThis, { scene }); // for poking at from the browser console
new Phaser.Game({
  type: Phaser.AUTO, parent: 'map', width: W * ZOOM, height: H * ZOOM,
  backgroundColor: '#80c860', pixelArt: true, banner: false, audio: { noAudio: true },
  scale: { mode: Phaser.Scale.FIT }, scene,
});

$('chart').innerHTML = TYPES.map(t => `<li><b>${t}</b> is strong against ${STRONG[t].join(' and ')}</li>`).join('');
$('moves').addEventListener('click', e => {
  const btn = (e.target as HTMLElement).closest<HTMLElement>('[data-move]');
  if (btn) scene.aim(active(scene.b).moves[+btn.dataset.move!]);
});
$('end').addEventListener('click', () => scene.finish());
$('again').addEventListener('click', () => scene.scene.restart());
$('help').addEventListener('click', () => $<HTMLDialogElement>('rules').showModal());
addEventListener('keydown', e => scene.b && scene.key(e));
