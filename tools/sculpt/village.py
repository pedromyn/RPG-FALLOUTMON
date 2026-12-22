"""Sculpts the village under the arches: the ruined hall, its patched houses and everything that stands between them.

Every shape faces +Z and stands on y = 0. A name like "inn_roof" is one part of the inn, so each part can have its own colour.
Usage: python tools/sculpt/village.py [hall] [houses] [things]   (all of them by default; each writes its own file)
"""
import pathlib, sys
import numpy as np
from sculpt import *
import sculpt
from props import box, noise, blobs, lumps
OUT = pathlib.Path(__file__).resolve().parents[2] / "godot/showcase"
mesh = lambda f, lo, hi, h: thin(f, sculpt.mesh(f, lo, hi, h))
far = lambda p: np.full(p.shape[:-1], 9., np.float32)
def bar(p, a, b, h):
    """A square beam from a to b; h is half its thickness in x or y, and half its depth in z."""
    a, b = V(*a), V(*b); m = (a + b) / 2; u = (b - a) / L(b - a); q = p - m; s = np.abs(q @ u) - L(b - a) / 2
    side = V(-u[1], u[0], 0) if abs(u[2]) < .9 else V(1, 0, 0); up = np.cross(u, side)
    return np.maximum(s, np.maximum(np.abs(q @ side) - h[0], np.abs(q @ up) - h[1]))
def arched(x, y, w, h):
    """An opening w to each side, straight up to h, with a round top."""
    return np.where(y < h, np.abs(x) - w, np.hypot(x, y - h) - w)
def pointed(x, y, w, h, k=1.35):
    """The same with a pointed top. k is how far the point rises."""
    return np.where(y < h, np.abs(x) - w, np.hypot(np.abs(x) + w * (k - 1), y - h) - w * k)

# ---- the hall ----------------------------------------------------------
def courses(p, h=.62, w=1.25):
    """Grooves between big blocks of stone."""
    row = np.floor(p[..., 1] / h); a = np.abs(p[..., 1] / h % 1 - .5) * h; b = np.abs((p[..., 0] / w + row * .5) % 1 - .5) * w
    return np.clip((np.maximum(a - h / 2, b - w / 2) + .035) / .035, 0, 1) * .030
def broken_top(x, y, top):
    """Cuts a wall off block by block. `top` gives the height for a place along it."""
    c = np.floor(x / .625); n = np.sin(c * 12.99 + 4) * 43758.5; return (y - np.floor((top((c + .5) * .625) + (n - np.floor(n)) * 1.5) / .62) * .62) * .8
def pier(p, x, top):
    q = p - V(x, 0, 0); r = np.hypot(q[..., 0], np.abs(q[..., 2]) - .72)
    d = np.maximum(r - .36, q[..., 1] - top); d = np.minimum(d, box(q, (0, .35, 0), (.72, .38, 1.22), .06)); d = np.minimum(d, box(q, (0, .85, 0), (.60, .16, 1.08), .05))
    return np.minimum(d, np.minimum(box(q, (0, top - .1, 0), (.62, .20, 1.10), .06), box(q, (0, top + .22, 0), (.76, .14, 1.24), .05)))
def bay(broken):
    """9 m of the long wall: one great arch between two piers and a pair of windows above."""
    def f(p):
        x, y, z = p[..., 0], p[..., 1], p[..., 2]; n = noise(p * .8); a = pointed(x, y, 3.35, 5.0)
        d = smax(np.maximum(np.abs(x) - 4.5, np.abs(z) - .62), -a, .12)
        d = np.minimum(d, np.maximum(np.abs(a - .22) - .20, np.maximum(np.abs(z) - .80, 4.6 - y)))
        d = np.minimum(d, np.maximum(np.abs(a - .62) - .10, np.maximum(np.abs(z) - .72, 4.6 - y)))
        for s in (-1, 1): d = np.minimum(d, pier(p, s * 4.5, 5.2))
        d = np.minimum(d, box(p, (0, 10.35, 0), (4.5, .16, .82), .05))
        for c in (-1.7, 1.7):
            w = np.maximum(pointed(x - c, y - 11.0, .85, 1.5), 10.85 - y); d = smax(d, -w, .08); d = np.minimum(d, np.maximum(np.abs(w - .10) - .10, np.maximum(np.abs(z) - .74, 10.8 - y)))
            d = np.minimum(d, np.maximum(np.maximum(np.abs(x - c) - .07, np.abs(z) - .10), np.maximum(w, 10.9 - y)))
        cut = broken_top(x, y, (lambda x: np.where(x < 1.2, 5.6, 10.2 + x * .9)) if broken else (lambda x: 13.6 + .9 * np.sin(x * .9 + 1)))
        return np.maximum(np.maximum(d, cut), -y - .3) + courses(p) + n * .03
    return f
def rib(broken):
    """An arch right across the hall, 26 m wide."""
    def f(p):
        x, y, z = p[..., 0], p[..., 1], p[..., 2]; n = noise(p); a = np.where(y < 5.4, np.abs(x) - 13, np.hypot(np.abs(x) + 2.4, y - 5.4) - 15.4)
        d = np.maximum(np.abs(a + .02) - .42, np.abs(z) - .40); d = np.minimum(d, np.maximum(np.abs(a + .50) - .14, np.abs(z) - .20))
        d = np.maximum(d, 5.3 - y); th = np.arctan2(y - 5.4, np.abs(x) + 2.4); block = np.abs(th * 15.4 / 1.1 % 1 - .5) * 1.1; d = d + np.clip((block - .51) / .04, 0, 1) * .04
        if broken: d = np.maximum(d, np.minimum(x + 6.2 + n * 2 + .4 * z, 9.4 - x + n * 2))      # the middle has fallen
        return d + n * .04
    return f
def gate(p):
    """The way in: a tall front with a stepped arch, 15 m wide."""
    x, y, z = p[..., 0], p[..., 1], p[..., 2]; n = noise(p * .8); d = np.maximum(np.abs(x) - 7.6, np.abs(z) - .7); a = pointed(x, y, 2.3, 3.6, 1.5)
    for i in range(3): d = smax(d, -np.maximum(a - i * .34, .26 * i - .15 - z if i else -9.), .06); d = np.minimum(d, np.maximum(np.hypot(a - .34 * (i + 1) + .05, z - .26 * (i + 1) + .22) - .11, -y))
    for s in (-1, 1):
        d = np.minimum(d, np.maximum(np.maximum(np.abs(x - s * 5.2) - .70, np.abs(z) - 1.25 + np.clip(y - 4, 0, 9) * .10), y - 10.5)); d = np.minimum(d, box(p, (s * 5.2, .4, 0), (.95, .5, 1.5), .06))
        w = np.maximum(pointed(x - s * 3.75, y - 7.3, .38, 1.1), 7.3 - y); d = smax(d, -w, .06)
    r = np.hypot(x, y - 9.0); d = np.maximum(d, -(r - 1.45)); d = np.minimum(d, np.maximum(np.abs(r - 1.50) - .16, np.abs(z) - .86)); d = np.minimum(d, box(p, (0, 6.9, 0), (4.4, .14, .86), .05))
    th = np.arctan2(x, y - 9.0); sp = np.abs((th / (np.pi / 3)) % 1 - .5) * np.pi / 3 * r; d = np.minimum(d, np.maximum(np.maximum(np.pi / 6 * r - sp - .07, np.abs(z) - .12), np.maximum(r - 1.45, np.where((x > .2) & (y > 8.6), 1., -1.))))
    cut = broken_top(x, y, lambda x: np.where(np.abs(np.abs(x) - 5.2) < .72, 10., 11.0 - np.abs(x) * .55 - 1.6 * (x > 2.5)))
    return np.maximum(np.maximum(d, cut), -y - .3) + courses(p) + n * .03
def rose(p):
    """The far end: a round window as wide as a house, half of it gone, over a triple door to the spring."""
    x, y, z = p[..., 0], p[..., 1], p[..., 2]; n = noise(p * .8); d = np.maximum(np.abs(x) - 14.6, np.abs(z) - .75); r = np.hypot(x, y - 10.8)
    for c, w, h in ((0, 2.6, 3.0), (-6.6, 1.7, 2.6), (6.6, 1.7, 2.6)): a = pointed(x - c, y, w, h, 1.3); d = smax(d, -a, .12); d = np.minimum(d, np.maximum(np.abs(a - .22) - .20, np.maximum(np.abs(z) - 1.0, -y)))
    d = np.maximum(d, -(r - 4.3)); d = np.minimum(d, np.maximum(np.abs(r - 4.45) - .30, np.abs(z) - 1.05)); d = np.minimum(d, np.maximum(np.abs(r - 5.05) - .13, np.abs(z) - .92))
    th = np.arctan2(x, y - 10.8); k = np.pi / 6; near_spoke = (np.abs(th / k - np.round(th / k))) * k * r; w = np.maximum(near_spoke - .13, 1.1 - r); w = np.minimum(w, np.abs(r - 1.15) - .16)
    q = np.stack([(np.abs((th / k) % 1 - .5) * k * 3.35), r - 3.35], -1); w = np.minimum(w, np.abs(L(q) - .78) - .10); gone = (x * .8 + (y - 10.8) * .6 - 1.4 + n * 1.6)
    d = np.minimum(d, np.maximum(np.maximum(w, np.abs(z) - .18), np.maximum(r - 4.35, gone)))
    for s in (-1, 1): d = np.minimum(d, np.maximum(np.maximum(np.abs(x - s * 10.4) - .8, np.abs(z) - 1.4 + np.clip(y - 5, 0, 9) * .09), y - 14))
    d = np.minimum(d, box(p, (0, 5.75, 0), (9.6, .15, .95), .05)); cut = broken_top(x, y, lambda x: 16.6 - np.abs(x) * .42 - np.clip(x - 2.0, 0, 3) * 1.4)
    return np.maximum(np.maximum(d, cut), -y - .3) + courses(p) + n * .03
def roots(p):
    """Ivy and hanging roots for the tops of the arches."""
    d = far(p); g = np.random.default_rng(5)
    for i in range(15):
        x = -2.1 + i * .3; ln = g.uniform(.5, 2.3); d = np.minimum(d, cap(p, (x, .05, 0), (x + g.uniform(-.1, .1), -ln, g.uniform(-.05, .15)), .055, .02))
        for k in np.arange(.1, ln, .17): d = np.minimum(d, ell(p, (x + .10 * np.sin(k * 37 + i), -k, .07 + .05 * np.cos(k * 23 + i)), (.11, .085, .045)))
    return np.minimum(d, blobs(p, [(-1.8, .05, 0, .28), (-1.0, .10, 0, .34), (-.1, .06, 0, .32), (.8, .12, 0, .36), (1.6, .05, 0, .30), (2.1, .0, 0, .24)], .1) + lumps(p, .07, 9.))

# ---- houses ------------------------------------------------------------
class House:
    """A small gabled house. w, d and h are half its width, half its depth and the height of its walls."""
    def __init__(s, w, d, h, pitch, door, windows, floor=None, lean=.0, seed=1):
        s.w, s.d, s.h, s.pitch, s.door, s.windows, s.floor, s.lean, s.seed = w, d, h, pitch, door, windows, floor, lean, seed
    def at(s, p):
        """Old houses lean and bulge a little."""
        y = p[..., 1]; return np.stack([p[..., 0] - s.lean * y - .03 * np.sin(y * 1.7), y, p[..., 2] - .02 * np.sin(p[..., 0] * 2 + y)], -1)
    def out(s, p):       # the upper floor sticks out in front
        return np.where(p[..., 1] > s.floor, .28, 0.) if s.floor else 0.
    def shell(s, p):
        z = np.abs(p[..., 2] - s.out(p) / 2) - s.out(p) / 2
        return np.maximum(np.maximum(np.abs(p[..., 0]) - s.w, z - s.d), (p[..., 1] + .11 - s.h - (s.d + .14 * bool(s.floor) - np.abs(p[..., 2] - .14 * bool(s.floor))) * s.pitch) * .7)
    def holes(s, p):
        x, y, z = p[..., 0], p[..., 1], p[..., 2]; d = np.maximum(arched(x - s.door, y - .12, .42, 1.25), np.abs(z - s.d) - .5)
        for wx, wy, ww, wh in s.windows: d = np.minimum(d, np.maximum(np.maximum(np.abs(x - wx) - ww, np.abs(y - wy) - wh), np.abs(z - s.d) - .7))
        side = np.maximum(np.maximum(np.abs(z) - .34, np.abs(y - 1.45) - .36), .5 - np.abs(np.abs(x) - s.w + .5)); return np.minimum(d, np.maximum(side, s.w - .5 - np.abs(x)))
    def wall(s, p):
        p = s.at(p); d = np.maximum(s.shell(p), -np.maximum(s.holes(p), s.shell(p) * -1 - .13)); return np.maximum(d, .20 - p[..., 1]) + noise(p * 1.3) * .014
    def stone(s, p):
        p = s.at(p); n = noise(p * 2); d = np.maximum(np.maximum(np.abs(p[..., 0]) - s.w - .07, np.abs(p[..., 2]) - s.d - .07), p[..., 1] - .34 - .06 * n); d = np.maximum(d, -np.maximum(np.abs(p[..., 0] - s.door) - .46, s.d - .2 - p[..., 2])); d = d + courses(p + V(.3, 0, 0), .19, .42) * .8
        d = np.minimum(d, box(p, (s.door, .09, s.d + .26), (.62, .10, .34), .04)); cx = -s.w * .62; top = s.h + s.d * s.pitch + .62; q = p - V(cx, 0, -.35)
        ch = np.maximum(np.maximum(np.abs(q[..., 0]) - .30, np.abs(q[..., 2]) - .30), np.maximum(q[..., 1] - top, s.h - q[..., 1])) + courses(q, .2, .34) * .8; ch = np.minimum(ch, box(q, (0, top, 0), (.37, .07, .37), .03))
        return np.maximum(np.minimum(d, ch), -np.maximum(np.maximum(np.abs(q[..., 0]), np.abs(q[..., 2])) - .19, top - .2 - q[..., 1])) + n * .012
    def wood(s, p):
        p = s.at(p); x, y, z = p[..., 0], p[..., 1], p[..., 2]; f = s.d + .02; up = f + (.28 if s.floor else 0); d = far(p); low = s.floor or s.h
        for a in (-1, 1):
            d = np.minimum(d, bar(p, (a * s.w, .25, f), (a * s.w, low, f), (.085, .07))); d = np.minimum(d, bar(p, (a * s.w, .25, -s.d), (a * s.w, s.h, -s.d), (.085, .07)))
            d = np.minimum(d, bar(p, (a * (s.w + .02), s.h, -s.d), (a * (s.w + .02), s.h, up), (.07, .08)))
            for b, e in ((-1, s.d), (1, s.d + (.28 if s.floor else 0))): d = np.minimum(d, bar(p, (a * (s.w + .31), s.h - .22, b * (e + .22)), (a * (s.w + .31), s.h + (s.d + (.14 if s.floor else 0)) * s.pitch + .10, (.14 if s.floor else 0)), (.05, .10)))
            wide = np.maximum(np.abs(np.maximum(np.abs(z), np.abs(y - 1.45)) - .37) - .05, np.abs(np.abs(x) - s.w - .02) - .06); d = np.minimum(d, wide)
        d = np.minimum(d, bar(p, (-s.w - .06, low, f), (s.w + .06, low, f), (.085, .08)))
        if s.floor:
            for a in (-1, 0, 1): d = np.minimum(d, bar(p, (a * s.w, s.floor, up), (a * s.w, s.h, up), (.08, .07)))
            d = np.minimum(d, bar(p, (-s.w - .08, s.floor + .02, up), (s.w + .08, s.floor + .02, up), (.10, .08))); d = np.minimum(d, bar(p, (-s.w, s.h, up), (s.w, s.h, up), (.08, .07)))
            for a in np.linspace(-s.w + .3, s.w - .3, 7): d = np.minimum(d, box(p, (a, s.floor - .10, s.d + .12), (.07, .09, .20), .02))
            for a in (-1, 1): d = np.minimum(d, bar(p, (a * s.w * .55, s.floor + .05, up), (a * (s.w - .05), s.h - .1, up), (.055, .05)))
        else:
            for a in (-1, 1): d = np.minimum(d, bar(p, (a * (s.w - .55), s.h - .05, f), (a * (s.w - .02), s.h - .75, f), (.055, .05)))
        a = arched(x - s.door, y - .12, .42, 1.25); d = np.minimum(d, np.maximum(np.abs(a - .06) - .07, np.maximum(np.abs(z - f) - .10, .1 - y)))
        for wx, wy, ww, wh in s.windows:
            c = f + (.28 if s.floor and wy > s.floor else 0); a = np.maximum(np.abs(x - wx) - ww, np.abs(y - wy) - wh); d = np.minimum(d, np.maximum(np.abs(a - .02) - .05, np.abs(z - c) - .07))
            d = np.minimum(d, np.maximum(np.minimum(np.abs(x - wx), np.abs(y - wy)) - .025, np.maximum(a, np.abs(z - c + .06) - .03))); d = np.minimum(d, box(p, (wx, wy - wh - .17, c + .15), (ww + .10, .10, .13), .02))
        return d
    def door_(s, p):
        """Door and shutters."""
        p = s.at(p); x, y, z = p[..., 0], p[..., 1], p[..., 2]; a = arched(x - s.door, y - .12, .42, 1.25); d = np.maximum(a, np.abs(z - s.d + .06) - .045) + np.clip((np.abs((x - s.door) / .17 % 1 - .5) - .44) / .06, 0, 1) * .02
        for wx, wy, ww, wh in s.windows:
            c = s.d + .06 + (.28 if s.floor and wy > s.floor else 0)
            for k in (-1, 1): d = np.minimum(d, box(p, (wx + k * (ww * 1.5 + .10), wy, c), (ww * .5, wh + .02, .03), .015) + np.clip((np.abs(y / .13 % 1 - .5) - .40) / .1, 0, 1) * .018)
        return d
    def glass(s, p): p = s.at(p); return np.maximum(np.maximum(s.shell(p) + .09, -s.shell(p) - .16), np.maximum(s.holes(p), 1.0 - p[..., 1]))
    def flowers(s, p):
        q = s.at(p); d = far(p); g = np.random.default_rng(s.seed)
        for wx, wy, ww, wh in s.windows:
            c = s.d + .17 + (.28 if s.floor and wy > s.floor else 0); d = np.minimum(d, blobs(q, [(wx + a * ww, wy - wh - .05 + g.uniform(-.02, .03), c, .10) for a in np.linspace(-.95, .95, 5)], .04) + lumps(q, .035, 22.))
        return d
    def petals(s, p):
        q = s.at(p); d = far(p); g = np.random.default_rng(s.seed + 9)
        for wx, wy, ww, wh in s.windows:
            c = s.d + .17 + (.28 if s.floor and wy > s.floor else 0)
            for a in np.linspace(-.9, .9, 6): d = np.minimum(d, L(q - V(wx + a * ww, wy - wh + .02 + g.uniform(-.05, .06), c + g.uniform(.03, .10))) - .042)
        return d
    def slope(s, p):
        o = .14 if s.floor else 0; run = s.d + o; k = np.sqrt(1 + s.pitch ** 2); v = np.abs(p[..., 2] - o); sag = .09 * np.cos(np.clip(p[..., 0] / (s.w + .3), -1, 1) * np.pi / 2)
        return (p[..., 1] + sag - s.h - .02 - (run - v) * s.pitch) / k, v * k, (run + .36) * k
    def roof(s, p):
        p = s.at(p); n, t, end = s.slope(p); size = .36; row = np.floor(t / size); f = t / size - row; u = p[..., 0] / .34 + row * .5; i = np.floor(u); cx = np.abs(u - i - .5) * 2
        rnd = np.sin(row * 12.9 + i * 78.2 + s.seed + (p[..., 2] > 0) * 4) * 43758.5; rnd = rnd - np.floor(rnd); thick = .055 + .055 * f + .022 * (1 - cx ** 2) + .02 * rnd; thick = np.where((f > 1 - .30 * cx ** 2) | (cx > .96), .035, thick)
        d = np.maximum(np.abs(n - thick / 2) - thick / 2, np.maximum(np.abs(p[..., 0]) - s.w - .30, t - end)) * .55
        o = .14 if s.floor else 0; r = np.hypot(p[..., 1] - s.h - (s.d + o) * s.pitch - .05 + .09 * np.cos(np.clip(p[..., 0] / (s.w + .3), -1, 1) * np.pi / 2), p[..., 2] - o); seg = np.abs(p[..., 0] / .42 % 1 - .5)
        return np.minimum(d, np.maximum(r - .12 - .03 * seg, np.abs(p[..., 0]) - s.w - .34))
    def tin(s, p):
        """Sheets of scrap that keep the rain out: a road sign, a car door, corrugated iron."""
        p = s.at(p); n, t, _ = s.slope(p); d = far(p)
        for cx, ct, w, h, a, side in ((s.w * .42, .95, .55, .42, .15, 1), (-s.w * .30, 1.25, .42, .36, -.2, 1), (s.w * .1, 1.0, .6, .5, .1, -1)):
            x, y = p[..., 0] - cx, t - ct; c, e = np.cos(a), np.sin(a); x, y = x * c + y * e, y * c - x * e; wave = .018 * np.sin(x * 34)
            d = np.minimum(d, np.maximum(np.maximum(np.abs(x) - w, np.abs(y) - h), np.maximum(np.abs(n - .165 - wave) - .034, -side * p[..., 2])) * .7)
        return d
    def parts(s, name, h=.05):
        r = s.h + s.d * s.pitch; x, z = s.w + .5, s.d + .85; whole = ((-x, -.05, -z), (x, r + .9, z)); front = ((-x, -.05, s.d - .35), (x, s.h + .3, z)); m = {}
        for k, f, b, g in (("wall", s.wall, whole, h), ("stone", s.stone, whole, h * .9), ("wood", s.wood, whole, h * .62), ("door", s.door_, front, h * .7), ("glass", s.glass, whole, h), ("flowers", s.flowers, front, h * .8), ("petals", s.petals, front, h * .5), ("roof", s.roof, ((-x, s.h - .7, -z), (x, r + .5, z)), h * .9), ("tin", s.tin, ((-x, s.h - .7, -z), (x, r + .5, z)), h * .7)): m[f"{name}_{k}"] = mesh(f, *b, g)
        return m
COTTAGE = House(1.75, 1.35, 2.15, .95, -.55, [(.75, 1.35, .40, .38)], lean=.03, seed=1)
TALLER = House(1.45, 1.35, 2.35, 1.35, .45, [(-.65, 1.45, .32, .42)], lean=-.045, seed=3)
INN = House(2.75, 1.65, 4.30, .80, 0., [(-1.65, 1.35, .48, .42), (1.65, 1.35, .48, .42), (-1.40, 3.42, .42, .42), (1.40, 3.42, .42, .42), (0., 3.42, .36, .42)], floor=2.45, lean=.012, seed=5)
# The keeper lives in an old water tank with small round doors for the monsters.
def tank(p):
    r, y = np.hypot(p[..., 0], p[..., 2]), p[..., 1]; th = np.arctan2(p[..., 0], p[..., 2]); d = np.maximum(r - 1.75, np.abs(y - 1.42) - 1.30)
    d = np.minimum(d, np.maximum(np.abs(r - 1.76) - .045, np.abs(np.abs(y - 1.42) - 1.22) - .06)); d = np.minimum(d, np.maximum(np.abs(r - 1.75) - .035, np.abs(y - 1.42) - .05))
    a, b = (th / (np.pi / 10)) % 1 - .5, (y - .14) / .43 % 1 - .5; d = np.minimum(d, np.maximum(np.sqrt((a * .55) ** 2 + (b * .43) ** 2 + (r - 1.75) ** 2) - .045, y - 2.6))
    return np.maximum(d, -tank_doors(p, 0.)) + noise(p) * .012
DOORS = ((0., .95, .52), (.85, .50, .27), (-.80, .50, .27), (-1.45, .62, .33))       # angle, height, size
def tank_doors(p, g):
    d = far(p)
    for a, y, r in DOORS: s, c = np.sin(a), np.cos(a); u = p[..., 0] * c - p[..., 2] * s; o = p[..., 0] * s + p[..., 2] * c; d = np.minimum(d, np.maximum(np.hypot(u, p[..., 1] - y - .05) - r - g, 1.45 - o))
    return d
def tank_wood(p):
    r = np.hypot(p[..., 0], p[..., 2]); d = np.maximum(np.maximum(tank_doors(p, .08), -tank_doors(p, -.02)), r - 1.90)
    for i in range(6): a = i * np.pi / 3 + .52; d = np.minimum(d, bar(p, (np.sin(a) * 1.3, 0, np.cos(a) * 1.3), (np.sin(a) * 1.3, .3, np.cos(a) * 1.3), (.10, .10)))
    d = np.minimum(d, box(p, (0, .14, 1.98), (.55, .08, .32), .03)); return np.minimum(d, np.maximum(np.abs(r - 1.95) - .06, np.abs(p[..., 1] - 2.68) - .06))
def tank_leaf(p):    # the doors themselves
    r = np.hypot(p[..., 0], p[..., 2]); return np.maximum(tank_doors(p, -.02), np.abs(r - 1.70) - .06) + np.clip((np.abs(p[..., 0] / .17 % 1 - .5) - .44) / .06, 0, 1) * .015
def tank_roof(p):
    r, y, th = np.hypot(p[..., 0], p[..., 2]), p[..., 1], np.arctan2(p[..., 0], p[..., 2]); k = np.sqrt(1 + .78 ** 2); n = (y - 2.62 - (2.0 - r) * .78 - .10 * np.clip(r - 1.5, 0, 1)) / k; t = r * k; row = np.floor(t / .34); f = t / .34 - row
    m = np.maximum(np.round(2 * np.pi * (row + .6) * .34 / k / .36), 5); u = th / (2 * np.pi) * m + row * .5; cx = np.abs(u % 1 - .5) * 2; thick = .06 + .06 * f + .02 * (1 - cx ** 2); thick = np.where((f > 1 - .30 * cx ** 2) | (cx > .95), .035, thick)
    d = np.maximum(np.abs(n - thick / 2) - thick / 2, r - 2.24) * .55; return np.minimum(d, np.minimum(cap(p, (0, 4.0, 0), (.04, 4.55, 0), .13, .06), L(p - V(.05, 4.62, 0)) - .13))

# ---- things between the houses ------------------------------------------
def lantern_frame(p):   # hangs from its own origin
    y = p[..., 1] + .34; r = np.hypot(p[..., 0], p[..., 2]); d = np.maximum(r - .13 - .02 * np.cos(y * 9), np.minimum(np.abs(y - .17) - .025, np.abs(y + .17) - .025)); d = np.minimum(d, np.maximum(r - .13 + (y - .19) * 1.1, np.maximum(.19 - y, y - .29)))
    th = np.arctan2(p[..., 0], p[..., 2]); rail = np.abs((th / (np.pi / 2)) % 1 - .5) * np.pi / 2 * r; d = np.minimum(d, np.maximum(np.maximum(np.pi / 4 * r - rail - .012, np.abs(r - .145) - .014), np.abs(y) - .17)); return np.minimum(d, cap(p, (0, 0, 0), (0, -.1, 0), .014))
def lantern_glow(p): return ell(p, (0, -.34, 0), (.125, .16, .125))
def bed(p):
    d = np.maximum(box(p, (0, .16, 0), (1.15, .20, .62), .03), -box(p, (0, .30, 0), (1.07, .24, .54), .02)); d = d + .006 * np.sin(p[..., 1] * 60)
    for x in (-1.15, 1.15):
        for z in (-.62, .62): d = np.minimum(d, box(p, (x, .2, z), (.06, .28, .06), .02))
    return d
def soil(p): return box(p, (0, .16, 0), (1.09, .12, .56), .04) + .03 * np.sin(p[..., 0] * 9) * np.sin(p[..., 2] * 13)
def cabbages(p):
    d = far(p)
    for i, x in enumerate((-.78, -.26, .26, .78)):
        for z in (-.27, .27):
            q = p - V(x, .37, z); r = L(q); th = np.arctan2(q[..., 0], q[..., 2]); d = np.minimum(d, L(q) - .13 + .012 * np.abs(np.sin(th * 3 + q[..., 1] * 14)))
            d = np.minimum(d, (np.abs(q[..., 1] + .07 - (np.hypot(q[..., 0], q[..., 2]) ** 2) * 2.6 + .02 * np.sin(th * 5)) - .018 + np.clip(np.hypot(q[..., 0], q[..., 2]) - .235 - .02 * np.sin(th * 5), 0, 1)) * .6)
    return d
def pumpkins(p):
    d = far(p)
    for x, z, s in ((-.72, .15, .27), (-.05, -.22, .22), (.42, .20, .29), (.95, -.18, .19)):
        q = (p - V(x, .28 + s * .7, z)) / s; th = np.arctan2(q[..., 0], q[..., 2]); d = np.minimum(d, (ell(q, (0, 0, 0), (1., .78, 1.)) + .075 * (1 - np.abs(np.sin(th * 4)))) * s)
    return d
def vines(p):
    d = far(p)
    for x, z, s in ((-.72, .15, .27), (-.05, -.22, .22), (.42, .20, .29), (.95, -.18, .19)): d = np.minimum(d, cap(p, (x, .28 + s * 1.35, z), (x + .05, .28 + s * 1.85, z + .03), .035, .02))
    for x, z in ((-.35, .35), (.15, .0), (.75, .32), (-1., -.3), (-.45, -.32), (.45, -.35)): d = np.minimum(d, ell(p, (x, .36, z), (.17, .035, .15)) + .02 * np.sin(p[..., 0] * 30) * np.sin(p[..., 2] * 30))
    return d
def bench(p):
    d = box(p, (0, .44, 0), (.85, .045, .22), .02)
    for x in (-.62, .62): d = np.minimum(d, box(p, (x, .21, 0), (.06, .22, .17), .02))
    return d + .005 * np.sin(p[..., 0] * 8 + p[..., 2] * 60)
def table(p):
    r = np.hypot(p[..., 0], p[..., 2]); d = np.maximum(r - .62, np.abs(p[..., 1] - .72) - .045); d = np.minimum(d, np.maximum(np.abs(r - .60) - .03, np.abs(p[..., 1] - .70) - .07)); return np.minimum(d, np.maximum(r - .13 - .75 * np.clip(.16 - p[..., 1], 0, 1), np.maximum(p[..., 1] - .7, -p[..., 1])))
def barrel(p):
    r, y = np.hypot(p[..., 0], p[..., 2]), p[..., 1]; th = np.arctan2(p[..., 0], p[..., 2]); d = np.maximum(r - .33 + .30 * (y - .45) ** 2, np.abs(y - .45) - .44); return np.maximum(d, -np.maximum(r - .25, .80 - y)) + np.clip((np.abs(th / (np.pi / 8) % 1 - .5) - .43) / .07, 0, 1) * .015
def hoops(p): r, y = np.hypot(p[..., 0], p[..., 2]), p[..., 1]; return np.maximum(np.abs(r - .335 + .30 * (y - .45) ** 2) - .018, np.abs(np.abs(y - .45) - .24) - .035)
def fence(p):     # 2 m long
    d = np.minimum(bar(p, (-1.0, .34, 0), (1.0, .36, 0), (.045, .03)), bar(p, (-1.0, .72, 0), (1.0, .69, 0), (.045, .03))); g = np.random.default_rng(8)
    for x in np.linspace(-.88, .88, 7): t = g.uniform(.86, 1.02); w = g.uniform(-.03, .03); d = np.minimum(d, np.maximum(bar(p, (x, 0, .05), (x + w, t, .05), (.075, .022)), (p[..., 1] - t + np.abs(p[..., 0] - x - w) * .9) * .7))
    return d
def pot(p):
    r, y = np.hypot(p[..., 0], p[..., 2]), p[..., 1]; d = np.maximum(r - .17 - .16 * np.sqrt(np.clip(y / .42, 0, 1)), np.maximum(-y, y - .42)); d = np.minimum(d, np.maximum(np.abs(r - .31) - .04, np.abs(y - .42) - .045)); return np.maximum(d, -np.maximum(r - .26, .38 - y))
def shrub(p): return blobs(p, [(0, .58, 0, .27), (.17, .52, .08, .19), (-.16, .54, .07, .20), (.02, .76, -.02, .18), (-.05, .52, -.17, .19)], .07) + lumps(p, .06, 15.)
def blooms(p):
    d = far(p); g = np.random.default_rng(4)
    for _ in range(13):
        a, e = g.uniform(0, 6.3), g.uniform(.1, 1.3); o = V(np.cos(a) * np.cos(e), np.sin(e), np.sin(a) * np.cos(e))
        for r in np.arange(.6, .1, -.015):
            if shrub((V(0, .55, 0) + o * r)[None])[0] < 0: d = np.minimum(d, L(p - V(0, .55, 0) - o * r) - .05); break
    return d
def post(p): return np.minimum(cap(p, (0, -.1, 0), (0, 2.55, 0), .065, .05), cap(p, (0, 2.38, 0), (0, 2.45, .42), .035, .028)) + .006 * np.sin(p[..., 1] * 30)
def sign(p): return box(p, (0, -.42, 0), (.46, .32, .035), .06) + .004 * np.sin(p[..., 0] * 50)
def sign_ink(p):  # a crescent moon and a bed
    q = p[..., :2] - V(-.16, -.32); m = np.maximum(L(q) - .13, -(L(q - V(.06, .03)) - .105)); x, y = p[..., 0], p[..., 1] + .55
    b = np.minimum(np.maximum(np.abs(x - .05) - .27, np.abs(y) - .035), np.maximum(np.abs(x + .22) - .025, np.abs(y - .03) - .11)); b = np.minimum(b, np.maximum(np.abs(x - .32) - .025, np.abs(y) - .07)); b = np.minimum(b, np.maximum(np.abs(x + .11) - .08, np.abs(y - .065) - .035)); return np.maximum(np.minimum(m, b), np.abs(p[..., 2]) - .055)
def paw_ink(p):   # the keeper's sign: a footprint
    x, y = p[..., 0], p[..., 1] + .46; d = ell(np.stack([x, y, 0 * x], -1), (0, 0, 0), (.15, .11, 1.))
    for a, b in ((-.17, .12), (-.06, .19), (.06, .19), (.17, .12)): d = np.minimum(d, np.hypot(x - a, y - b) - .05)
    return np.maximum(d, np.abs(p[..., 2]) - .055)
def stall(p):
    d = box(p, (0, .80, .1), (1.15, .05, .42), .02); d = np.minimum(d, box(p, (0, .40, .42), (1.10, .38, .03), .01) + np.clip((np.abs(p[..., 0] / .22 % 1 - .5) - .44) / .06, 0, 1) * .02)
    for x in (-1.12, 1.12): d = np.minimum(d, np.minimum(bar(p, (x, 0, .45), (x, 1.95, .45), (.05, .05)), bar(p, (x, 0, -.45), (x, 2.35, -.45), (.05, .05))))
    return d
def awning(p):
    y = 2.42 - (p[..., 2] + .55) * .40 - .06 * np.sin(np.clip((p[..., 2] + .5) / 1.3, 0, 1) * np.pi); d = np.maximum(np.abs(p[..., 1] - y) - .025, np.maximum(np.abs(p[..., 0]) - 1.30, np.abs(p[..., 2] - .1) - .68)); lip = np.maximum(np.maximum(np.abs(p[..., 2] - .77) - .02, np.abs(p[..., 0]) - 1.30), np.maximum(p[..., 1] - 1.90, 1.76 - .07 * np.abs(np.sin(p[..., 0] * np.pi / .37)) - p[..., 1])); return np.minimum(d, lip)
def produce(p):
    d = far(p); g = np.random.default_rng(2)
    for x, r in ((-.75, .085), (-.05, .07), (.65, .10)):
        for _ in range(11): d = np.minimum(d, L(p - V(x + g.uniform(-.2, .2), .93 + g.uniform(0, .07), .15 + g.uniform(-.18, .18))) - r)
    return d
def baskets(p):
    d = far(p)
    for x in (-.75, -.05, .65): q = p - V(x, .91, .15); b = np.maximum(np.maximum(np.abs(q[..., 0]), np.abs(q[..., 2])) - .28, np.abs(q[..., 1]) - .07); d = np.minimum(d, np.maximum(b, -np.maximum(np.maximum(np.abs(q[..., 0]), np.abs(q[..., 2])) - .245, -.04 - q[..., 1])))
    return d + .008 * np.sin(p[..., 0] * 60) * np.sin(p[..., 1] * 70)
def spring(p):
    """The village's spring: a round basin under a stone face that should be pouring water."""
    r, y = np.hypot(p[..., 0], p[..., 2]), p[..., 1]; n = noise(p); d = np.maximum(np.abs(r - 2.6) - .26, np.abs(y - .28) - .32); d = np.minimum(d, np.maximum(np.abs(r - 2.6) - .36, np.abs(y - .58) - .09)); d = d + courses(np.stack([np.arctan2(p[..., 0], p[..., 2]) * 2.6, y - .02, r], -1), .56, .9)
    d = np.minimum(d, np.maximum(r - 2.6, np.abs(y - .02) - .05)); q = p - V(0, 0, -2.75); b = box(q, (0, 1.45, 0), (1.5, 1.6, .42), .08); b = np.minimum(b, np.maximum(np.hypot(q[..., 0], q[..., 1] - 3.0) - 1.05, np.abs(q[..., 2]) - .42))
    a = np.hypot(q[..., 0], q[..., 1] - 3.0); b = np.minimum(b, np.maximum(np.abs(a - 1.08) - .10, np.maximum(np.abs(q[..., 2]) - .52, 2.95 - q[..., 1]))); b = b + courses(q, .5, .9)
    f = q - V(0, 2.25, .46); face = ell(f, (0, 0, 0), (.62, .66, .26)); face = smin(face, ell(f, (0, -.02, .24), (.11, .19, .13)), .06)
    for s in (-1, 1): face = smax(face, -ell(f, (s * .24, .13, .24), (.12, .055, .12)), .03); face = smin(face, cap(f, (s * .10, .24, .22), (s * .38, .27, .13), .05, .03), .04); face = smin(face, ell(f, (s * .33, -.10, .13), (.16, .15, .12)), .06)
    face = smax(face, -ell(f, (0, -.33, .22), (.17, .11, .2)), .03); mane = np.abs(np.hypot(f[..., 0], f[..., 1]) - .74 - .06 * np.sin(np.arctan2(f[..., 0], f[..., 1]) * 12)) - .09
    return np.minimum(np.minimum(d, b), np.minimum(face, np.maximum(mane, np.abs(f[..., 2]) - .12))) + n * .015
def hay(p):
    r = np.hypot(p[..., 1] - .42, p[..., 2]); return smax(r - .42 + .02 * np.sin(np.arctan2(p[..., 1] - .42, p[..., 2]) * 22), np.abs(p[..., 0]) - .48, .05) + .02 * np.sin(r * 55) * (np.abs(p[..., 0]) > .42) + noise(p * 3) * .02

def hall():
    w = ((-5.4, -.2, -1.4), (5.4, 15.8, 1.4)); r = ((-14, 5.0, -.6), (14, 21.6, .6))
    write_scenery(OUT / "hall.glb", {"bay": mesh(bay(False), *w, .085), "bay_broken": mesh(bay(True), *w, .085), "rib": mesh(rib(False), *r, .10), "rib_broken": mesh(rib(True), *r, .10),
        "gate": mesh(gate, (-7.9, -.2, -1.7), (7.9, 13.2, 1.7), .080), "rose": mesh(rose, (-15, -.2, -1.8), (15, 19.5, 1.8), .11), "ivy": mesh(roots, (-2.5, -2.5, -.5), (2.5, .6, .5), .045)})
def houses():
    t = ((-2.4, -.05, -2.4), (2.4, 4.9, 2.6))
    write_scenery(OUT / "houses.glb", COTTAGE.parts("cottage", .045) | TALLER.parts("taller", .045) | INN.parts("inn", .055) | {"tank": mesh(tank, *t, .05), "tank_wood": mesh(tank_wood, *t, .04), "tank_leaf": mesh(tank_leaf, *t, .04), "tank_roof": mesh(tank_roof, *t, .045)})
def things():
    l = ((-.2, -.6, -.2), (.2, .03, .2)); b = ((-1.3, -.05, -.75), (1.3, 1.0, .75)); s = ((-.55, -.8, -.08), (.55, .02, .08)); e = ((-1.4, -.03, -.7), (1.4, 2.6, .9)); o = ((-.45, -.03, -.45), (.45, 1.1, .45))
    write_scenery(OUT / "things.glb", {"lantern": mesh(lantern_frame, *l, .012), "lantern_glow": mesh(lantern_glow, *l, .02), "bed": mesh(bed, *b, .03), "soil": mesh(soil, *b, .04), "cabbages": mesh(cabbages, *b, .022), "pumpkins": mesh(pumpkins, *b, .03), "vines": mesh(vines, *b, .025),
        "bench": mesh(bench, (-.95, -.03, -.3), (.95, .55, .3), .025), "table": mesh(table, (-.7, -.03, -.7), (.7, .85, .7), .025), "barrel": mesh(barrel, (-.42, -.03, -.42), (.42, .95, .42), .02), "hoops": mesh(hoops, (-.42, -.03, -.42), (.42, .95, .42), .018), "fence": mesh(fence, (-1.1, -.03, -.12), (1.1, 1.15, .15), .02),
        "pot": mesh(pot, *o, .02), "shrub": mesh(shrub, *o, .025), "blooms": mesh(blooms, *o, .02), "post": mesh(post, (-.15, -.15, -.15), (.15, 2.7, .55), .02), "sign": mesh(sign, *s, .016), "sign_moon": mesh(sign_ink, *s, .010), "sign_paw": mesh(paw_ink, *s, .010),
        "stall": mesh(stall, *e, .028), "awning": mesh(awning, *e, .022), "produce": mesh(produce, (-1.1, .8, -.2), (1.1, 1.2, .5), .02), "baskets": mesh(baskets, (-1.1, .8, -.2), (1.1, 1.05, .5), .018), "spring": mesh(spring, (-3.1, -.1, -3.5), (3.1, 4.4, 3.1), .055), "hay": mesh(hay, (-.6, -.05, -.55), (.6, .95, .55), .03)})
if __name__ == "__main__":
    for k in sys.argv[1:] or ["hall", "houses", "things"]: {"hall": hall, "houses": houses, "things": things}[k]()
