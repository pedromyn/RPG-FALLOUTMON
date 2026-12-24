"""Sculpts what stands along the ways between the new cities into godot/showcase/wayside.glb: suits of armour 60 m high in mid stride, their swords, and a chain whose links are as long as a street.

The armours face +Z and stand on y = 0. Usage: python tools/sculpt/wayside.py [name ...]
"""
import sys
import numpy as np
from sculpt import write_scenery
from railtown import OUT, read
from facets import Facets, A, unit
TAU = 2 * np.pi

def limb(m, p, q, r0, r1, part="", rings=3):          # a plated limb: cones that overlap like tiles
    p, q = A(*p), A(*q); d = q - p; L = np.linalg.norm(d); d = d / L; u = unit(np.cross(d, A(0, 0, 1) if abs(d[2]) < .9 else A(1, 0, 0))); w = np.cross(d, u); t = np.arange(10) * TAU / 10
    for k in range(rings):
        a, b = k / rings, (k + 1.12) / rings; ra, rb = r0 + (r1 - r0) * a, r0 + (r1 - r0) * b
        ring = lambda s, r: np.stack([p + d * L * s + r * (np.cos(x) * u + np.sin(x) * w) for x in t]); m.grid(part, [ring(a, ra * .90), ring(a + .02, ra * 1.0), ring(b, rb * 1.12), ring(b, rb * .8)], True, True)
def ball(m, c, r, part="gold", n=10):
    with m.at(*c): m.turned(part, [(r * np.sin(a), -r * np.cos(a)) for a in np.linspace(.02, np.pi - .02, 7)], n)
def sword(m, long, wide, thick):                      # lies along +Z, flat, its point at z = long; the grip lies behind z = 0
    for s in (-1, 1):
        for y in (-1, 1):
            q = [(0, y * thick, 0), (s * wide, 0, 0), (s * wide * .86, 0, long * .88), (0, y * thick * .8, long * .88)]; m.face("blade", *q, out=(0, y, 0)); m.face("blade", q[3], q[2], (0, 0, long), out=(0, y, 0))
    for y in (-1, 1): m.box("groove", -wide * .10, wide * .10, *sorted((y * thick * .98, y * thick * 1.06)), long * .02, long * .72)
    m.box("gold", -wide * 2.3, wide * 2.3, -thick * 1.5, thick * 1.5, -wide * .5, wide * .1)
    for s in (-1, 1): ball(m, (s * wide * 2.3, 0, -wide * .2), wide * .42)
    with m.at(0, 0, -wide * .5, lean=-np.pi / 2): m.turned("grip", [(wide * .22 * (1 + .12 * (i % 2)), i * wide * .24) for i in range(12)], 8)
    ball(m, (0, 0, -wide * 3.6), wide * .5)
def knight(stride, arm, seed):
    m = Facets(); g = np.random.default_rng(seed); hip = 29.0
    for s in (-1, 1):                                 # one leg before, one behind
        f = s * stride; h = (s * 4.4, hip, 0); k = (s * 5.0, 16.0 + 1.2 * abs(f), 7.0 * f + 2.4); a = (s * 5.0, 3.4 + (3.6 if f < -.3 else 0), 9.5 * f - (3.0 if f < 0 else 0)); limb(m, h, k, 4.0, 3.0); limb(m, k, a, 3.1, 2.3); ball(m, k, 3.1)
        with m.at(*a, lean=.5 if f < -.3 else 0): m.box("dark", -2.5, 2.5, -3.4, -2.6, -3.2, 6.6); [m.box("", -2.4 + .16 * i, 2.4 - .16 * i, -2.6, .6 - .55 * i, -2.8 + 2.1 * i, -.5 + 2.1 * i) for i in range(4)]
    w = lambda a, i: 1 - .22 * np.abs(np.cos(a))      # flatter from front to back
    m.turned("dark", [(5.0, hip - 3), (7.4, hip + 2), (6.6, hip + 5)], 14, True, w)
    for i in range(3): m.turned("", [(9.4 - i * .9, hip - 5.5 + i * 2.6), (9.6 - i * .9, hip - 5.2 + i * 2.6), (7.4 - i * .5, hip - 1.4 + i * 2.6), (5, hip - 1.4 + i * 2.6)], 14, True, w)
    m.turned("gold", [(7.0, hip + 3.4), (7.6, hip + 3.8), (7.6, hip + 5.0), (7.0, hip + 5.4)], 14, True, w); m.turned("", [(6.6, hip + 5), (9.2, hip + 11), (10.2, hip + 16), (8.8, hip + 20), (4.6, hip + 21.6), (0.1, hip + 21.8)], 14, True, w)
    m.slab("gold", [(-2.6, hip + 12), (0, hip + 8), (2.6, hip + 12)], [(-2.6, hip + 12), (0, hip + 16), (2.6, hip + 12)], 6.4, 8.6, False); [m.box("gold", *sorted((k * 3.6, k * 6.0)), hip + 11.6, hip + 12.4, 4.6, 7.4) for k in (-1, 1)]
    for s in (-1, 1):
        c = A(s * 11.0, hip + 17.6, 0)
        for i in range(3):
            with m.at(*(c + A(s * i * .9, -i * 1.9, 0)), roll=-s * .35): m.turned("" if i else "gold", [(6.0 - i * .4, -1.4), (6.2 - i * .4, -1.0), (4.8 - i * .3, 2.2), (2.2, 3.9), (.05, 4.3)], 12, True)
    y = hip + 21; m.turned("dark", [(3.0, y - 1), (3.4, y + 2)], 10); m.turned("", [(3.6, y + .6), (4.5, y + 2.4), (4.4, y + 6.0), (3.8, y + 8.6), (2.2, y + 10.4), (.05, y + 11.0)], 12, True, lambda a, i: 1 + .16 * np.maximum(np.cos(a), 0) ** 3)
    m.box("eye", -3.0, 3.0, y + 5.0, y + 5.9, 3.6, 4.95); m.box("gold", -.35, .35, y + 1, y + 10.6, 3.4, 5.4); [m.box("dark", s * 1.5 - .22, s * 1.5 + .22, y + 1.6, y + 4.0, 3.8, 5.0) for s in (-1, -.4, .4, 1)]
    for i in range(7):                                # the plume
        t = i / 6; m.tube("cloth", [(0, y + 10.4 - t * 1.4, 1.6 - t * 3.2), (np.sin(i) * .7, y + 15.5 - t * 1.5, -1.5 - t * 4.5), (np.sin(i * 2) * 1.6, y + 14.5 - t * 4.5, -6.5 - t * 6.0), (np.sin(i * 2) * 2.4, y + 10 - t * 6.0, -9.5 - t * 6.5)], [.9, 1.5, 1.2, .1], 6)
    rows = []
    for i in range(9):                                # the cape, blown back
        t = i / 8; W = 8.5 + 7.5 * t; rows.append([(u * W + 1.5 * t * np.sin(seed + t * 4), hip + 19 - t * 41, -6.5 - 13 * t ** 1.4 - 2.2 * t * np.sin(u * 7 + seed + t * 3) + 3 * abs(u) ** 2 * (1 - t)) for u in np.linspace(-1, 1, 17)])
    m.grid("cloth", rows[::-1], flat=True)
    for s in (-1, 1):
        sh = A(s * 12.2, hip + 15.6, 0)
        if s > 0 and arm == "raise": el = sh + A(5.0, 5.0, 6.0); ha = el + A(-1.0, 12.0, 3.0)
        elif s > 0: el = sh + A(2.5, -9.5, -1.0); ha = el + A(-1.0, -5.0, 9.0)
        else: el = sh + A(-2.0, -10.5, -4.0 * stride - 1); ha = el + A(1.0, -7.0, 7.5)
        limb(m, sh, el, 3.2, 2.5); ball(m, el, 2.6); limb(m, el, ha, 2.7, 2.1); ball(m, ha, 2.2, "dark")
        if s > 0 and arm == "raise":
            with m.at(*ha, lean=-1.25): sword(m, 42, 2.3, .7)
        elif s > 0 and arm == "banner":
            m.tube("wood", [ha + A(0, -26, -1), ha + A(0, 44, 2)], .75, 7); rows = [[(u * 15 + 1, ha[1] + 41 - v * 20 - 1.5 * u, ha[2] + 2 - u * 6 + 1.6 * np.sin(u * 6 + v)) for u in np.linspace(0, 1, 9)] for v in np.linspace(1, 0, 4)]; m.grid("cloth2", rows, flat=True); ball(m, ha + A(0, 45, 2), 1.5)
        elif s < 0:                                   # a shield
            with m.at(ha[0] - 2.6, ha[1] + 1, ha[2], turn=-np.pi / 2 + .5): P = [[(np.sin(a) * r * 7.2, np.cos(a) * r * (9.0 if np.cos(a) > 0 else 13.0) + 0, 1.6 * (1 - r * r)) for a in np.arange(12) * TAU / 12] for r in (1, .82, .8, .02)]; m.grid("gold", P[:2], True, True); m.grid("cloth2", P[2:], True, True)
    return m
def link():                                           # one link of a chain, 26 m long, lying flat along Z
    m = Facets(); n = 28; c = []
    for i in range(n): a = i * TAU / n; c.append(A(6.4 * np.sign(np.sin(a)) * abs(np.sin(a)) ** .75, 0, 13 * np.sign(np.cos(a)) * abs(np.cos(a)) ** .8))
    rows = []
    for i, p in enumerate(c):
        t = unit(c[(i + 1) % n] - c[i - 1]); u = np.cross(A(0, 1, 0), t); rows.append([p + u * x + A(0, y, 0) for x, y in ((-2.1, -1.5), (2.1, -1.5), (2.7, -.6), (2.7, .8), (2.1, 1.5), (-2.1, 1.5), (-2.7, .8), (-2.7, -.6))])
    m.grid("", rows + rows[:1], True, True); return m
def blade():                                          # a sword on its own, 90 m, its point down when it stands
    m = Facets(); sword(m, 90, 6.5, 1.5); return m

def needle():                                         # 170 m, point down at y = 0; its eye is 21 m wide and 44 m high, round y = 122
    m = Facets(); m.turned("", [(.05, 0), (1.6, 10), (3.6, 34), (5.0, 66), (5.6, 92), (5.2, 97)], 14); mid = 122.0
    P = [(12.4 * np.sin(a) * (1 - .10 * np.cos(a)), mid - 27.0 * np.cos(a), 0) for a in np.arange(33) * TAU / 32]; m.tube("", P, [3.0 + .9 * abs(np.cos(k * TAU / 32)) for k in range(33)], 10)
    m.turned("", [(4.6, 148), (4.4, 154), (2.6, 162), (.05, 170)], 14)
    for y in (90, 95, 151): m.turned("band", [(5.2, y - 1.0), (6.3, y - .6), (6.3, y + .6), (5.2, y + 1.0)], 14)
    return m

def bigkoi():                                         # 104 m from mouth to tail, swims towards -Z; its back is flat at y = 0, 11 m to each side of its middle
    m = Facets(); rows = []; Z = np.linspace(-48, 34, 24)
    for z in Z:
        t = (z + 48) / 82; w = 19.5 * np.sin(np.pi * min(1, t ** .62 * .52 + .02)) ** .7 if t < .5 else 19.3 - 15.8 * ((t - .5) / .5) ** 1.5; h = w * .92; a = np.arange(20) * TAU / 20 + TAU / 40; y = np.minimum(np.cos(a) * h - h * .62, 0 - .25 * np.abs(np.sin(a)))
        rows.append(np.stack([np.sin(a) * w, y - 2.4 * max(0, .16 - t) / .16 * 2 - 3.0 * max(0, t - .6), a * 0 + z], 1))
    m.grid("", rows[::-1], True); m.face("", *rows[0], out=(0, 0, -1))
    def fan(root, tips, part="fin"):                  # a fin: from one place to a scalloped edge
        n = len(tips); r0 = [root + (tips[i] - root) * .06 for i in range(n)]; m.grid(part, [r0, [root + (t - root) * .55 + A(0, 1.0, 0) for t in tips], [root + (t - root) * (1 if i % 2 else .90) for i, t in enumerate(tips)]], flat=True)
    for s in (-1, 1):
        fan(A(s * 15, -11, -20), [A(s * (15 + 27 * np.cos(q)), -14 - 4 * np.cos(q), -20 + 26 * np.sin(q)) for q in np.linspace(-.35, 1.35, 9)]); fan(A(s * 12, -14, 14), [A(s * (12 + 15 * np.cos(q)), -17, 14 + 15 * np.sin(q)) for q in np.linspace(-.1, 1.4, 7)])
        fan(A(0, -8, 31), [A(s * 21 * np.sin(q), -8 + 13 * np.sin(q * 1.4), 33 + 27 * np.cos(q)) for q in np.linspace(.05, 1.25, 9)])
        with m.at(s * 13.6, -5.4, -37, turn=s * -1.15): m.turned("eye", [(.05, 0), (2.6, .02)], 14); m.box("eye", -.1, .1, -.1, .1, -.1, .1)
        for a, b in ((-1.9, 1.9), ): m.tube("fin", [(s * 5, -9, -46), (s * 11, -10, -50), (s * 15, -13, -52), (s * 17, -11, -56)], [1.0, .8, .5, .1], 6)
        c = A(s * 14.3, -5.2, -37.6); m.tube("white", [c + A(s * -.6, 0, 0), c + A(s * 1.0, 0, -.2)], [3.0, 2.2], 14); m.tube("eye", [c + A(s * .6, 0, -.1), c + A(s * 1.6, .2, -.5)], [1.9, 1.2], 12); m.face("eye", *[c + A(s * 1.6, .2 + 1.2 * np.cos(q), -.5 + 1.2 * np.sin(q)) for q in np.arange(12) * TAU / 12], out=(s, 0, 0))
    for i in range(7): z = 2 + i * 4.2; m.face("fin", (12.5, -2, z), (12.5 + 1.0, -2, z + 4.6), (14.5, 6.5 - i * .7 + (i % 2), z + 6.5), (13.4, 7.5 - i * .7, z + 2.6), out=(1, .2, 0)); m.face("fin", (-12.5, -2, z), (-13.5, -2, z + 4.6), (-14.5, 6.5 - i * .7 + (i % 2), z + 6.5), (-13.4, 7.5 - i * .7, z + 2.6), out=(-1, .2, 0))
    return m

BUILT = {"bigkoi": bigkoi, "needle": needle, "march_a": lambda: knight(1.0, "raise", 1), "march_b": lambda: knight(-1.0, "banner", 2), "march_c": lambda: knight(.75, "down", 3), "sword": blade, "link": link}
if __name__ == "__main__":
    path = OUT / "wayside.glb"; jobs = [n for n in BUILT if not sys.argv[1:] or n in sys.argv[1:]]; made = {}
    for j in jobs: d = BUILT[j]().done(j); made.update(d); print(j, sum(len(v[2]) for v in d.values()))
    old = {k: v for k, v in (read(path) if sys.argv[1:] and path.exists() else {}).items() if not any(k == j or k.startswith(j + "_") for j in jobs)}; write_scenery(path, {**old, **made})
