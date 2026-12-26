"""Sculpts what stands along the ways between the new cities into godot/showcase/wayside.glb: a giant's sword, a chain whose links are as long as a street, a golden needle, a koi 100 m long, and the leaves of the tree of seasons.

Usage: python tools/sculpt/wayside.py [name ...]
"""
import sys
import numpy as np
from sculpt import write_scenery
from railtown import OUT, read
from facets import Facets, A, unit
TAU = 2 * np.pi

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

def leaves():                                         # a heap of leaves in a tree's crown, 1 m in radius; each leaf is folded along its middle
    m = Facets(); g = np.random.default_rng(12); m.turned("", [(.02, -.62), (.62, -.52), (.86, -.12), (.84, .30), (.52, .68), (.02, .84)], 12, False, lambda t, i: 1 + .10 * np.sin(3 * t + i)); n = 150
    for k in range(n):
        y = 1 - 2 * (k + .5) / n; a = k * 2.39996; d = A(np.sqrt(1 - y * y) * np.sin(a), y, np.sqrt(1 - y * y) * np.cos(a)); c = d * A(.88, .72, .88) * g.uniform(.94, 1.12); u = unit(np.cross(d, A(0, 1, .01))); v = np.cross(u, d); q = g.uniform(-.7, .7) + np.pi; tip = unit(np.cos(q) * v + np.sin(q) * u + d * .55); w = unit(np.cross(tip, d)); up = np.cross(w, tip); up = up if up @ d > 0 else -up; L = g.uniform(.26, .40)
        r = c - tip * L * .4; e = c + tip * L * .75; b = c + tip * L * .05; pts = A(r, b + w * L * .36 + up * .05, e, b - w * L * .36 + up * .05); f = [(0, 1, 2), (0, 2, 3)] if np.cross(pts[1] - pts[0], pts[2] - pts[0]) @ up > 0 else [(0, 2, 1), (0, 3, 2)]; m.add("", pts, np.tile(unit(d + up * .3), (4, 1)), f)
    return m

BUILT = {"leaves": leaves, "bigkoi": bigkoi, "needle": needle, "sword": blade, "link": link}
if __name__ == "__main__":
    path = OUT / "wayside.glb"; jobs = [n for n in BUILT if not sys.argv[1:] or n in sys.argv[1:]]; made = {}
    for j in jobs: d = BUILT[j]().done(j); made.update(d); print(j, sum(len(v[2]) for v in d.values()))
    old = {k: v for k, v in (read(path) if sys.argv[1:] and path.exists() else {}).items() if not any(k == j or k.startswith(j + "_") for j in jobs)}; write_scenery(path, {**old, **made})
