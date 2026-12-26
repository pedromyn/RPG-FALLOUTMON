"""Sculpts what moves on the gate of the soldiers' city into godot/showcase/gate.glb: its three clocks and its two iron doors. gate.gd puts them up.

A clock has a radius of 1, stands around the origin and looks out along +Z. Its hands are parts of their own and both point to twelve, so that they can be turned.
The sign of a guardian is a small part of its own; gate.gd puts it on the face. A door hangs on the origin and reaches 7.3 m along -X.
Usage: python tools/sculpt/gate.py
"""
from city import *
def rim(p): r = np.hypot(X(p), Y(p)); return least(np.hypot((r - 1.03) * 1.0, (Z(p) - .02) * .8) - .085, most(r - 1.06, np.abs(Z(p) + .10) - .12), most(np.abs(((np.arctan2(X(p), Y(p)) / (np.pi / 6) + .5) % 1 - .5) * np.pi / 6 * r) - .055, np.abs(r - 1.12) - .09, np.abs(Z(p) + .02) - .07))
face = lambda p: most(np.hypot(X(p), Y(p)) - .98, np.abs(Z(p) - .02) - .025)
ink = lambda p: ticks(p, 1.0, .050)
def hand(length, width, z):                    # a leaf-shaped hand that points up, with a tail
    def f(p): x, y = np.abs(X(p)), Y(p); w = np.interp(y / length, [-.24, -.16, .0, .55, .72, 1.0], [1.5, 1.5, .8, .65, 1.7, .0]).astype(np.float32) * width; return least(most((x - w) * .9, np.maximum(-.24 * length - y, y - length), np.abs(Z(p) - z) - .014), most(np.hypot(x, y) - .085, np.abs(Z(p) - z) - .018))
    return f
flat = lambda f: lambda p: most(f(X(p), Y(p) + .46), np.abs(Z(p) - .050) - .016)
def drop(x, y): return np.maximum(np.minimum(np.hypot(x, y + .05) - .125, np.maximum((np.abs(x) - .118 * np.clip((.21 - y) / .22, 0, 1)) * .8, np.abs(y - .09) - .12)), -(np.abs(np.hypot(x - .02, y + .05) - .075) - .012 + 9 * ((x > .02) | (y > -.05))))      # the spring
def beam(x, y): a = np.abs(x); return least(np.maximum(a - .035 - .10 * np.clip(.04 - y, 0, 1), np.abs(y + .05) - .13), np.maximum(a - .055, np.abs(y - .118) - .035), np.maximum(a - .05 + .45 * np.clip(y - .16, 0, 1), np.abs(y - .185) - .022), np.maximum(np.abs(y - .118) - .012 - .28 * np.clip(a - .08, 0, 1), np.abs(a - .155) - .070))      # the lighthouse
def fire(x, y): u = x + .035 * np.sin((y + .1) * 13); w = np.interp(y, [-.19, -.15, -.05, .06, .15, .22], [.02, .09, .125, .085, .035, .0]).astype(np.float32); d = np.maximum((np.abs(u) - w) * .8, np.abs(y - .015) - .205); v = np.interp(y, [-.15, -.09, -.02, .06], [.02, .05, .035, .0]).astype(np.float32); return np.maximum(d, -np.maximum(np.abs(u) - v, np.abs(y + .045) - .105))      # the engine's fire
# ---- the doors: iron bars under a rail that follows the arch ---------------------------------------
WIDE = 7.3
def leaf_(p): x = X(p) + WIDE; return x, Y(p), Z(p), 6.0 + np.sqrt(np.clip(WIDE ** 2 - x ** 2, 0, None)) / 1.7      # x is counted from the middle of the gate
def door(p):
    x, y, z, top = leaf_(p); inside = np.maximum(np.maximum(-x + .02, x - WIDE), np.maximum(.12 - y, y - top)); bars = most(np.hypot((x / .73 % 1 - .5) * .73, z) - .055, inside); arch = np.hypot(x, np.maximum(y - 6.0, 0) * 1.7) - WIDE
    rails = most(least(np.abs(y - .35) - .16, np.abs(y - 2.9) - .09, np.abs(y - 5.7) - .09, np.abs(x - .13) - .11, np.abs(x - WIDE + .14) - .13, np.where(y > 5.7, np.abs(arch + .16) - .16, 9.)), np.abs(z) - .10, inside); plate = most(np.abs(y - 1.05) - .60, np.abs(z) - .045, inside); return least(bars, rails, plate)
def door_gold(p):
    x, y, z, top = leaf_(p); r = np.hypot(x, y - 4.3); half = .02 - x; ring = most(np.abs(r - 1.12) - .09, np.abs(z) - .15, half); a = np.arctan2(x, y - 4.3); teeth = most(np.abs((a / (np.pi / 6) % 1 - .5) * np.pi / 6 * r) - .10, np.abs(r - 1.30) - .13, np.abs(z) - .09, half); spokes = most(np.abs(((a / (np.pi / 3) + .5) % 1 - .5) * np.pi / 3 * r) - .055, np.abs(r - .70) - .36, np.abs(z) - .09, half); hub = most(r - .30, np.abs(z) - .15, half)
    q = np.stack([(x / .73 % 1 - .5) * .73, y - 5.7 + 2.8 * (y < 4.3), z], -1); return least(ring, teeth, spokes, hub, np.maximum(L(q) - .13, np.maximum(1.5 - x, x - WIDE + .3)))
C = ((-1.3, -1.3, -.25), (1.3, 1.3, .16)); D = ((-7.45, -.05, -.22), (.12, 10.6, .22)); S = ((-.3, -.75, .02), (.3, -.18, .08))
T = {"gclock": (rim, *C, .030), "gclock_face": (face, *C, .030), "gclock_ink": (ink, (-1, -1, .02), (1, 1, .09), .012), "gclock_long": (hand(.82, .040, .094), (-.12, -.25, .06), (.12, .86, .13), .010), "gclock_short": (hand(.54, .055, .074), (-.12, -.18, .04), (.12, .58, .11), .010),
     "sign_spring": (flat(drop), *S, .0075), "sign_light": (flat(beam), *S, .0075), "sign_fire": (flat(fire), *S, .0075), "gdoor": (door, *D, .036), "gdoor_gold": (door_gold, *D, .036)}
def one(k): return k, thin(T[k][0], sculpt.mesh(*T[k]), .10 if k.startswith("gdoor") else .15)
if __name__ == "__main__":
    import multiprocessing as mp
    with mp.get_context("fork").Pool(4) as pool: made = dict(pool.imap_unordered(one, list(T), 1))
    empty = [k for k in made if not len(made[k][2])]; assert not empty, empty; print({k: len(m[2]) for k, m in made.items()}); write_scenery(OUT / "gate.glb", made)
