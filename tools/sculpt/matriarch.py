"""Builds the General's second form: the war machine in which she let herself be shut. She lost three children and built a city in which nobody could be taken again; this is its last door, and she is behind it.
A tall white robot with the bearing of an officer: sharp plates, gold on its shoulders, a coat of armour, her long silver hair as cables. In its right hand a sword of light, on its left arm a leaf of the city gate,
on its back six blades that can fly. The hatch in its breast opens, and there she is, with what her children left: a star, a flower, a little green car.
Everything here is flat faces, so that it looks machined. Her own body is showcase/res_general_*.glb. In metres, before matriarch.gd makes it larger; the ground at 0. Writes godot/showcase/matriarch.glb. Usage: python tools/sculpt/matriarch.py
"""
from finals import *

a = Aspect("matriarch"); a.bone("root", None, (0, 0, 0)); a.bone("hips", "root", (0, 5.05, 0)); a.bone("chest", "hips", (0, 5.75, 0)); a.bone("neck", "chest", (0, 8.05, -.05)); a.bone("head", "neck", (0, 8.35, 0)); a.bone("hatch", "chest", (0, 6.40, 1.10))

# ---- tools: a block that changes its width along a line, and a plate cut to an outline -------------------------------------------------
def axes(A, B, front=(0, 0, 1)):
    """The side (towards +x), the way from A to B, and the front."""
    y = unit(*(V(*B) - V(*A))); z = V(*front); z = unit(*(z - y * (z @ y))); x = np.cross(y, z); return x if x[0] >= -1e-6 else -x, y, z
def block(m, part, A, B, rows, front=(0, 0, 1), ch=.28, caps=True):
    """Armour round the line from A to B. Each row: how far along it (0 to 1), half its width, half its depth, moved aside, moved forward."""
    A, B = V(*A), V(*B); x, y, z = axes(A, B, front); R = []
    for t, w, d, *o in rows:
        ox, oz = (list(o) + [0, 0])[:2]; c = A + (B - A) * t + x * ox + z * oz; k = ch * min(w, d); R.append((c, [c + x * u + z * v for u, v in ((w - k, d), (w, d - k), (w, k - d), (w - k, -d), (k - w, -d), (-w, k - d), (-w, d - k), (k - w, d))]))
    for (c0, r0), (c1, r1) in zip(R, R[1:]):
        for i in range(8): j = (i + 1) % 8; q = [r0[i], r0[j], r1[j], r1[i]]; m.face(part, *q, out=np.mean(q, 0) - (c0 + c1) / 2)
    if caps: m.face(part, *R[0][1], out=-y); m.face(part, *R[-1][1], out=y)
def band(m, part, A, B, t, w, d, h=.03, front=(0, 0, 1), o=(0, 0)): e = h / float(L(V(*B) - V(*A))); block(m, part, A, B, [(t - e, w, d, *o), (t + e, w, d, *o)], front)
def plate(m, part, O, M, pts, z0, z1, bev=.05, rim=None, inset=.0):
    """A plate with the outline pts (convex) in the plane of M's first two columns, from z0 to z1 along its third, with cut edges. rim: a strip of another colour along its edge."""
    O = V(*O); P = np.array(pts, float); c = P.mean(0); sz = np.abs(P - c).max(); k = lambda b: c + (P - c) * (1 - b / sz); w = lambda q, z: O + M @ V(q[0], q[1], z); n = len(P); lo, hi, inner = P, P, k(bev)
    for i in range(n):
        j = (i + 1) % n; e = (P[i] + P[j]) / 2 - c; o_ = M @ V(e[0], e[1], 0)
        m.face(rim or part, w(P[i], z0 + bev * .6), w(P[j], z0 + bev * .6), w(P[j], z1 - bev * .6), w(P[i], z1 - bev * .6), out=o_)
        m.face(rim or part, w(P[i], z1 - bev * .6), w(P[j], z1 - bev * .6), w(inner[j], z1), w(inner[i], z1), out=M[:, 2] + o_ * .2); m.face(rim or part, w(P[i], z0 + bev * .6), w(P[j], z0 + bev * .6), w(inner[j], z0), w(inner[i], z0), out=-M[:, 2] + o_ * .2)
    m.face(part, *[w(q, z1) for q in inner], out=M[:, 2]); m.face(part, *[w(q, z0) for q in inner], out=-M[:, 2])
def slab(m, part, O, M, pts, z, h=.012): O = V(*O); [m.face(part, *[O + M @ V(x, y, z + (h if s > 0 else -h)) for x, y in pts], out=M[:, 2] * s) for s in (1,)]
arch = lambda x, y, r, l=1.9: [(x - r, y - r * l), (x + r, y - r * l)] + [(x + r * np.cos(t), y + r * np.sin(t)) for t in np.linspace(0, np.pi, 9)]
def mark(m, O, M, x, y, r, z, t=.16):
    """The mark of the Restorers, a doorway, as a line of light."""
    q = arch(x, y, r); i_ = arch(x, y, r * (1 - t), 1.9); O = V(*O)
    for j in range(len(q)): k = (j + 1) % len(q); m.face("light", *[O + M @ V(*p, z) for p in (q[j], q[k], i_[k], i_[j])], out=M[:, 2])
I = np.eye(3)
# ---- breast: two halves, a back and a bridge, so that there is room for her ---------------------------------------------------------------
m = a.faces("chest", True)
block(m, "shell", (.98, 6.00, -.05), (.98, 7.95, -.05), [(0, .34, .50, -.16, -.05), (.20, .50, .82, -.04, .02), (.55, .56, .98, .02, .06), (.86, .50, .82, -.04, .0), (1, .34, .55, -.16, -.10)])
M_ = frame((.30, .16, 1)); plate(m, "shell", (1.00, 7.22, .98), M_, [(-.42, -.36), (.30, -.46), (.52, -.10), (.46, .40), (-.36, .46)], -.12, .20, .08); plate(m, "navy", (1.00, 7.20, 1.12), M_, [(-.26, -.20), (.24, -.26), (.36, -.04), (.32, .24), (-.22, .28)], .0, .12, .03)      # breastplates, with vents in them
for i in range(4): slab(m, "light" if i % 2 == 0 else "frame", (1.00, 7.20, 1.12), M_, [(-.20, -.15 + i * .105), (.25, -.17 + i * .105), (.27, -.12 + i * .105), (-.20, -.10 + i * .105)], .13)
plate(m, "navy", (.96, 6.52, .84), frame((.35, -.35, 1)), [(-.32, -.24), (.22, -.30), (.38, .14), (-.34, .24)], -.10, .06, .04); band(m, "gold", (.98, 6.00, -.05), (.98, 7.95, -.05), .70, .50, .985, .022, o=(.10, .04))
block(m, "frame", (1.30, 7.5, 0), (1.78, 7.5, 0), [(0, .32, .34), (1, .30, .32)])
m = a.faces("chest")
block(m, "shell", (0, 7.58, .0), (0, 8.02, -.05), [(0, .62, .90, 0, .05), (.45, .66, .80), (1, .46, .46)]); block(m, "night", (0, 6.0, -.45), (0, 7.65, -.45), [(0, .55, .30), (1, .62, .38)]); block(m, "shell", (0, 5.95, .1), (0, 6.32, .1), [(0, .42, .52), (.5, .60, .86), (1, .56, .92)])
m.box("glow", -.50, .50, 6.30, 7.60, -.16, -.10)
for s in (-1, 1): brick(m, "frame", s * .50 - .05, s * .50 + .05, 6.30, 7.62, -.05, 1.02, .02); brick(m, "light", s * .435 - .012, s * .435 + .012, 6.36, 7.55, .92, .98, .004)
brick(m, "frame", -.50, .50, 6.28, 6.36, .0, 1.12, .02); brick(m, "frame", -.50, .50, 7.56, 7.66, .3, 1.02, .02)
# what the children left, on the sill before her
brick(m, "green", .12, .40, 6.41, 6.49, .92, 1.06, .02); brick(m, "green", .19, .34, 6.48, 6.56, .94, 1.04, .02)
for x in (.18, .34):
    with m.at(x, 6.40, 1.05, lean=np.pi / 2): m.turned("night", [(0, 0), (.042, 0), (.042, .03), (0, .03)], 9)
for x, c in ((-.36, "star"), (.36, "bloom")):
    q = V(x, 7.32, .97); m.tube("red", [q + V(0, .30, 0), q + V(0, .08, 0)], .018, 4); pts = [q + V(np.sin(t), np.cos(t), 0) * (.12 if i % 2 == 0 else .055 if c == "star" else .09) for i, t in enumerate(np.linspace(0, 2 * np.pi, 11 if c == "star" else 13)[:-1])]
    for u, w in zip(pts, pts[1:] + pts[:1]): m.face("gold" if c == "star" else "red", u, w, q + V(0, 0, .05), out=(0, 0, 1)); m.face("gold" if c == "star" else "red", u, w, q - V(0, 0, .03), out=(0, 0, -1))
m = a.faces("hatch"); H_ = frame((0, .10, 1)); hx = [(-.47, -.62), (.47, -.62), (.47, .34), (.30, .58), (-.30, .58), (-.47, .34)]; plate(m, "shell", (0, 6.98, 1.06), H_, hx, .0, .16, .07, "frame"); plate(m, "navy", (0, 6.98, 1.06), H_, [(-.30, -.44), (.30, -.44), (.30, .20), (.18, .38), (-.18, .38), (-.30, .20)], .12, .21, .04); mark(m, (0, 6.98, 1.06), H_, 0, .06, .19, .225); slab(m, "lamp", (0, 6.98, 1.06), H_, [(-.05, -.12), (.05, -.12), (.05, .08), (-.05, .08)], .225)
block(m, "frame", (-.40, 6.38, 1.12), (.40, 6.38, 1.12), [(0, .06, .06), (1, .06, .06)])
# ---- collar, neck and head ------------------------------------------------------------------------------------------------------------------
m = a.faces("chest", True); plate(m, "shell", (.36, 8.10, .30), frame((.55, .25, 1)), [(-.34, -.22), (.30, -.16), (.40, .30), (.06, .20)], -.05, .05, .03, "gold"); plate(m, "shell", (.52, 8.18, -.32), frame((1, .10, -.35), (0, 1, 0)), [(-.40, -.26), (.40, -.26), (.30, .34), (-.44, .28)], -.05, .05, .03, "gold")
m = a.faces("neck"); block(m, "night", (0, 7.9, -.05), (0, 8.5, .0), [(0, .24, .24), (1, .20, .20)])
m = a.faces("head")
block(m, "shell", (0, 8.52, -.06), (0, 9.42, -.06), [(0, .30, .30), (.14, .41, .42), (.55, .45, .50), (.82, .38, .44, 0, -.02), (1, .20, .26, 0, -.05)], ch=.40)
block(m, "night", (0, 8.80, .20), (0, 9.05, .20), [(0, .33, .30), (1, .35, .31)], ch=.35)                         # the dark behind its eyes
block(m, "frame", (0, 8.36, .16), (0, 8.80, .20), [(0, .15, .20, 0, -.02), (.35, .27, .27, 0, -.01), (1, .35, .32, 0, -.01)], ch=.40); plate(m, "shell", (0, 8.60, .44), frame((0, -.10, 1)), [(-.10, -.20), (.10, -.20), (.21, .08), (.10, .20), (-.10, .20), (-.21, .08)], -.05, .055, .025)
block(m, "shell", (0, 9.04, .10), (0, 9.26, .04), [(0, .40, .50, 0, .02), (1, .38, .42)], ch=.42); plate(m, "gold", (0, 9.06, .30), frame((0, 1, -.16), (0, 0, 1)), [(-.42, -.02), (.42, -.02), (.22, .34), (.0, .42), (-.22, .34)], -.02, .035, .015)      # the peak of an officer's cap
for s in (-1, 1):
    [m.face("lamp", *[V(s * x, y, z) for x, y, z in e], out=(0, 0, 1)) for e in (((.045, 8.865, .53), (.225, 8.885, .53), (.225, 8.965, .53), (.075, 8.925, .53)), ((.225, 8.885, .53), (.325, 8.925, .445), (.33, 9.01, .445), (.225, 8.965, .53)))]
    N_ = frame((s, .0, .10), (0, 1, 0)); plate(m, "frame", (s * .45, 8.98, -.08), N_, [(-.20, -.24), (.20, -.24), (.24, .06), (.0, .26), (-.24, .06)], -.02, .10, .04); mark(m, (s * .45, 8.98, -.08), N_, 0, .02, .09, .115)
    F_ = frame((s, .15, .25), (0, 1, -.9)); plate(m, "shell", (s * .55, 9.12, -.16), F_, [(-.10, -.06), (.12, -.06), (.06, .95), (.0, 1.10)], -.025, .035, .02, "frame")                               # fins that sweep back from its ears
plate(m, "shell", (0, 9.24, .30), np.stack([V(0, .35, -.94) / 1.003, V(0, .94, .35) / 1.003, V(1, 0, 0)], 1), [(-.10, -.05), (.44, .0), (.40, .50), (.30, .98), (.02, .34)], -.04, .04, .02, "gold"); orb(m, "lamp", (0, 9.20, .50), .06, 8)      # its crest: one blade
for i in range(13):                                  # her hair: cables of silver
    t = (i - 6) / 6; an = t * 1.5; b = V(np.sin(an) * .36, 9.02 + .12 * np.cos(an), -np.cos(an) * .42 - .10); l = 3.5 + .5 * np.cos(i * 2.1) - .9 * abs(t); k = f"hair{i % 3}"
    if i < 3: a.bone(k, "head", (.3 * (i - 1), 8.9, -.45))
    P = smooth([b, b + V(np.sin(an) * .25, -.30, -np.cos(an) * .30 - .10), b + V(t * .62, -1.3, -.95), b + V(t * 1.05, -.62 * l, -1.40), b + V(t * 1.35, -l, -1.30 - .2 * np.cos(i))], 5); h = a.faces(k); h.tube("silver", P, np.interp(np.linspace(0, 1, len(P)), [0, .2, .65, 1], [.08, .125, .10, .015]), 6)
    for u in (.40, .74): p, d = along(P, u); h.tube("light", [p - d * .035, p + d * .035], .13 if u < .5 else .10, 6)
# ---- waist, belt and the coat of plates ---------------------------------------------------------------------------------------------------------
m = a.faces("hips")
for i, (y, w) in enumerate(((5.36, .56), (5.56, .52), (5.76, .54))): block(m, "night" if i % 2 else "metal", (0, y - .11, 0), (0, y + .11, 0), [(0, w * .92, w * .74), (.5, w, w * .82), (1, w * .92, w * .74)])
m2 = a.faces("chest"); block(m2, "metal", (0, 5.84, 0), (0, 6.04, 0), [(0, .50, .42), (1, .62, .55)])
block(m, "shell", (0, 4.72, 0), (0, 5.28, 0), [(0, .52, .42), (.4, .84, .58), (1, .74, .56)]); band(m, "gold", (0, 4.72, 0), (0, 5.28, 0), .84, .80, .61, .045); block(m, "shell", (0, 4.25, .12), (0, 5.02, .42), [(0, .13, .16), (.6, .24, .24), (1, .22, .22)]); block(m, "metal", (0, 4.45, -.05), (0, 4.85, -.05), [(0, .30, .30), (1, .46, .40)])
plate(m, "navy", (0, 5.16, .60), I, [(-.24, -.17), (.24, -.17), (.30, .04), (.18, .20), (-.18, .20), (-.30, .04)], .0, .12, .04, "gold"); slab(m, "lamp", (0, 5.16, .60), I, [(-.07, -.10), (.07, -.10), (.07, .04), (0, .11), (-.07, .04)], .125)
def skirt(n, c, out, pts, both_name=None):
    a.bone(n + "l", "hips", c); a.bone(n + "r", "hips", flip(c)); h = a.faces(n, True); M = frame(out, (0, 1, 0)); plate(h, "shell", c, M, pts, .0, .11, .05, "frame"); P = np.array(pts); q = P.mean(0); return h, M, q
h, M, q = skirt("front_", (.46, 5.05, .58), (.18, .22, 1), [(-.32, .05), (.34, .05), (.44, -.95), (.10, -1.32), (-.34, -1.05)]); plate(h, "navy", (.46, 5.05, .58), M, [(-.18, -.18), (.20, -.18), (.26, -.84), (.08, -1.04), (-.18, -.88)], .08, .14, .03); mark(h, (.46, 5.05, .58), M, .04, -.42, .12, .155)
h, M, q = skirt("side_", (.88, 5.10, -.02), (1, .30, .06), [(-.44, .08), (.44, .08), (.62, -1.35), (.16, -2.05), (-.50, -1.45)]); plate(h, "navy", (.88, 5.10, -.02), M, [(-.24, -.20), (.26, -.20), (.36, -1.22), (.12, -1.62), (-.28, -1.26)], .08, .14, .03); slab(h, "light", (.88, 5.10, -.02), M, [(-.03, -.35), (.05, -.35), (.09, -1.42), (.05, -1.42)], .15)
h, M, q = skirt("tail_", (.42, 5.08, -.55), (.22, .26, -1), [(-.40, .06), (.40, .06), (.62, -2.3), (.0, -3.10), (-.44, -2.35)]); plate(h, "navy", (.42, 5.08, -.55), M, [(-.20, -.20), (.22, -.20), (.36, -2.15), (.0, -2.60), (-.24, -2.18)], .08, .14, .03); slab(h, "light", (.42, 5.08, -.55), M, [(-.03, -.4), (.04, -.4), (.06, -2.3), (.0, -2.4)], .15)
# ---- legs -------------------------------------------------------------------------------------------------------------------------------------------
HP, KN, AN = (.60, 4.85, .0), (.90, 2.85, .14), (1.12, .72, -.14); a.limbs(["leg0_", "leg1_"], "hips", [HP, KN, AN]); [a.bone(f"foot_{q}", f"leg1_{q}", V(1.12 * s, .72, -.14)) for q, s in (("l", 1), ("r", -1))]
m = a.faces("leg0_", True); block(m, "metal", (.52, 4.75, 0), (.74, 4.75, 0), [(0, .28, .28), (1, .28, .28)]); block(m, "night", HP, KN, [(0, .25, .27), (1, .24, .24)]); block(m, "navy", HP, KN, [(.12, .32, .36), (.30, .43, .47, .03, .02), (.62, .40, .43, .03, .02), (.80, .33, .36)]); band(m, "light", HP, KN, .70, .395, .43, .022, o=(.03, .02))
block(m, "metal", (.58, 2.85, .14), (1.22, 2.85, .14), [(0, .20, .20), (.2, .27, .27), (.8, .27, .27), (1, .20, .20)])
m = a.faces("leg1_", True); block(m, "night", KN, AN, [(0, .22, .24), (1, .20, .20)])
block(m, "shell", KN, AN, [(.10, .32, .33, 0, .02), (.24, .46, .50, .03, -.04), (.52, .50, .60, .05, -.10), (.80, .40, .46, .03, -.03), (.94, .46, .54, .03, 0)]); band(m, "frame", KN, AN, .60, .502, .60, .02, o=(.05, -.09)); band(m, "light", KN, AN, .885, .445, .52, .025, o=(.03, -.01))
plate(m, "shell", (.93, 2.55, .56), frame((.06, .10, 1)), [(-.26, -.75), (.0, -1.10), (.26, -.75), (.32, .20), (.17, .72), (-.17, .72), (-.32, .20)], -.05, .13, .06, "gold"); mark(m, (.93, 2.55, .56), frame((.06, .10, 1)), 0, .14, .13, .145)
for s in (-1, 1): plate(m, "navy", (1.0 + s * .50, 1.85, -.18), frame((s, 0, -.05), (0, 1, 0)), [(-.24, -.55), (.22, -.50), (.28, .30), (-.10, .48)], -.04, .06, .03)
for y in (2.0, 1.72): block(m, "night", (.98, y, -.80), (.98, y + .02, -.96), [(0, .20, .11), (1, .25, .14)], front=(0, 1, 0)); block(m, "glow", (.98, y, -.90), (.98, y + .02, -.965), [(0, .16, .07), (1, .18, .09)], front=(0, 1, 0))
m = a.faces("foot_", True); block(m, "metal", (1.12, .40, -.12), (1.12, .80, -.12), [(0, .24, .26), (1, .22, .22)]); block(m, "shell", (1.14, .02, .20), (1.14, .62, .05), [(0, .44, .92, 0, .08), (.30, .43, .90, 0, .06), (.70, .33, .52, 0, -.06), (1, .24, .32, 0, -.12)]); block(m, "navy", (1.14, .0, .20), (1.14, .10, .20), [(0, .46, .95, 0, .08), (1, .46, .95, 0, .08)]); plate(m, "gold", (1.14, .30, .98), frame((0, .75, 1)), [(-.24, -.20), (.24, -.20), (.16, .22), (-.16, .22)], -.03, .06, .03)
# ---- shoulders with an officer's gold, and arms ----------------------------------------------------------------------------------------------------------
SH, EL, WR = V(1.86, 7.45, -.02), V(2.40, 5.75, -.10), V(2.55, 4.30, .55); a.limbs(["arm0_", "arm1_"], "chest", [SH, EL, WR]); a.bone("hand_l", "arm1_l", WR); a.bone("hand_r", "arm1_r", flip(WR))
m = a.faces("arm0_", True); block(m, "metal", SH - V(.1, 0, 0), SH + V(.3, 0, 0), [(0, .28, .28), (1, .28, .28)])
S0, S1 = V(1.62, 7.66, -.02), V(2.78, 7.44, -.02); block(m, "shell", S0, S1, [(0, .40, .56), (.22, .60, .76), (.70, .66, .72, -.06), (1, .44, .46, -.12)]); block(m, "shell", V(1.95, 7.10, 0), V(2.80, 6.86, 0), [(0, .22, .52), (.4, .34, .62), (1, .26, .42, -.06)]); band(m, "light", S0, S1, .86, .565, .61, .025, o=(-.09, 0))
E_ = frame((.20, 1, 0), (0, 0, 1)); plate(m, "gold", (2.24, 8.22, -.02), E_, [(-.30, -.50), (.30, -.50), (.42, .0), (.30, .50), (-.30, .50), (-.42, .0)], -.03, .07, .04); plate(m, "navy", (2.24, 8.22, -.02), E_, [(-.16, -.32), (.16, -.32), (.24, .0), (.16, .32), (-.16, .32), (-.24, .0)], .05, .10, .02)
for i in range(7): z = (i - 3) * .15; crystal(m, ("gold", "gold"), [(2.72, 7.98, z), (2.92, 7.72, z * 1.05), (2.96, 7.40, z * 1.08)], [.055, .055, .02], 5)      # the fringe of her epaulettes
plate(m, "navy", (2.22, 7.52, .72), frame((.10, .06, 1)), [(-.30, -.30), (.28, -.26), (.32, .22), (-.24, .30)], -.03, .05, .03); mark(m, (2.22, 7.52, .72), frame((.10, .06, 1)), .02, .06, .12, .065)
block(m, "night", SH, EL, [(.2, .22, .22), (1, .20, .20)]); block(m, "shell", SH, EL, [(.42, .24, .27), (.55, .31, .33), (.80, .28, .30), (.86, .22, .24)]); block(m, "metal", EL - V(.30, 0, 0), EL + V(.30, 0, 0), [(0, .16, .16), (.25, .23, .23), (.75, .23, .23), (1, .16, .16)])
m = a.faces("arm1_", True); block(m, "night", EL, WR + (WR - EL) * .08, [(0, .18, .18), (1, .16, .16)]); block(m, "shell", EL, WR, [(.12, .25, .27), (.30, .35, .38, .02), (.62, .36, .38, .02), (.90, .44, .46), (.99, .46, .48)]); band(m, "gold", EL, WR, .93, .465, .485, .03); band(m, "light", EL, WR, .74, .405, .43, .022, o=(.01, 0)); plate(m, "shell", EL + V(.22, .06, -.18), frame((.7, .1, -.7), (0, 1, 0)), [(-.18, -.55), (.18, -.55), (.24, .10), (.0, .62), (-.24, .10)], -.03, .08, .04, "frame")
def fist(n, s, hold):
    """A closed hand round a bar that lies along `hold`."""
    m = a.faces(n); W = V(s * WR[0], WR[1], WR[2]); d = V(s * (WR - EL)[0], *(WR - EL)[1:]); d = unit(*d); h = V(*hold); h = unit(*(h - d * (h @ d))); n_ = np.cross(d, h) * s; C = W + d * .52; block(m, "metal", W, W + d * .2, [(0, .16, .16), (1, .20, .20)], front=n_)
    block(m, "frame", C - h * .30 + n_ * .17, C + h * .30 + n_ * .17, [(0, .27, .10), (1, .27, .10)], front=n_)          # back of the hand
    for i in range(4): q = C + h * (.225 - .15 * i); block(m, "shell", q + d * .27 + n_ * .20, q + d * .27 - n_ * .16, [(0, .065, .09), (1, .065, .08)], front=d); block(m, "shell", q + d * .27 - n_ * .15, q - d * .06 - n_ * .17, [(0, .062, .075), (1, .058, .065)], front=n_)
    block(m, "shell", C + h * .30 - d * .18, C + h * .16 + d * .10 - n_ * .24, [(0, .08, .09), (1, .06, .07)], front=n_); return C, h
# ---- the sword of light --------------------------------------------------------------------------------------------------------------------------------------
G, D = fist("hand_r", -1, (-.42, .62, .66)); a.bone("sword", "hand_r", G); m = a.faces("sword"); block(m, "night", G - D * .62, G + D * .42, [(0, .07, .07), (.1, .10, .10), (.9, .09, .09), (1, .13, .13)], front=(1, 0, 0)); block(m, "gold", G - D * .74, G - D * .60, [(0, .07, .07), (1, .13, .13)], front=(1, 0, 0)); block(m, "shell", G + D * .40, G + D * .64, [(0, .17, .17), (.5, .26, .15), (1, .14, .12)], front=np.cross(D, (1, 0, 0)))
n_ = unit(*np.cross(D, (1, 0, 0))); block(m, "lamp", G + D * .60, G + D * 6.2, [(0, .09, .05), (.05, .14, .06), (.88, .12, .06), (1, .004, .004)], front=n_); a.bone("beam", "sword", G + D * .6)
for q in (0, 1): u = [V(0, 0, 0), D][0]; e = np.cross(n_, D); [a.faces("beam").face("beam", G + D * .66 + e * w0 * s, G + D * 5.7 + e * w0 * .9 * s, G + D * 6.55, G + D * .60, out=n_ * (1 if q else -1)) for s in (1, -1) for w0 in (.32,)]
# ---- the shield: a leaf of the city gate ---------------------------------------------------------------------------------------------------------------------------
W = V(*WR); a.bone("shield", "arm1_l", W + V(.42, .3, 0)); m = a.faces("shield"); M = frame((.60, .04, .80), (0, 1, 0)); O = W + V(.62, .15, .12); X_ = lambda k, lo=0.: [(-.80 * k, -2.0 * k + lo), (0, -2.75 * k + lo), (.80 * k, -2.0 * k + lo), (.92 * k, .9 * k), (.62 * k, 1.75 * k), (0, 2.10 * k), (-.62 * k, 1.75 * k), (-.92 * k, .9 * k)]
plate(m, "shell", O, M, X_(1), .0, .20, .10, "frame"); plate(m, "navy", O, M, X_(.70), .14, .26, .05); mark(m, O, M, 0, .30, .40, .275, .14); mark(m, O, M, 0, .22, .20, .275, .22); slab(m, "gold", O, M, [(-.04, -.70), (.04, -.70), (.0, -1.75)], .275); block(m, "metal", W + V(.2, .25, 0), O, [(0, .12, .12), (1, .16, .16)])
# ---- on its back: thrusters, and six blades that can fly ------------------------------------------------------------------------------------------------------------------
m = a.faces("chest"); block(m, "frame", (0, 6.35, -1.10), (0, 7.75, -1.10), [(0, .50, .30), (.3, .72, .42), (.8, .66, .40), (1, .40, .26)]); block(m, "navy", (0, 6.6, -1.52), (0, 7.5, -1.52), [(0, .22, .10), (1, .30, .12)])
m = a.faces("chest", True); block(m, "night", (.44, 6.55, -1.25), (.56, 5.85, -1.62), [(0, .22, .22), (.45, .20, .20), (1, .36, .36)]); block(m, "glow", (.55, 5.92, -1.60), (.565, 5.83, -1.63), [(0, .26, .26), (1, .30, .30)])
for i, (an, l) in enumerate(((.55, 3.9), (1.05, 3.4), (1.62, 2.8))):
    c = V(.62, 7.35 - .28 * i, -1.35 - .06 * i); u = unit(np.sin(an), np.cos(an), -.42); M = frame((-.30 * np.cos(an), .30 * np.sin(an) + .1, -1), u); a.bone(f"wing{i}_l", "chest", c); a.bone(f"wing{i}_r", "chest", flip(c)); m = a.faces(f"wing{i}_", True); block(m, "metal", c, c + M[:, 1] * .9, [(0, .11, .11), (1, .08, .08)], front=M[:, 2])
    o_ = c + M[:, 1] * .55; plate(m, "shell", o_, M, [(-.20, .0), (.20, .0), (.40, .85), (.24, l * .75), (.0, l), (-.18, l * .72), (-.30, .70)], -.05, .08, .05, "frame"); plate(m, "navy", o_, M, [(-.10, .28), (.10, .28), (.20, .90), (.10, l * .66), (-.08, l * .64), (-.16, .75)], -.08, .11, .03); [slab(m, "light", o_, M * V(1, 1, f), [(-.025, .5), (.035, .5), (.03, l * .60), (.0, l * .62)], .12) for f in (1, -1)]
a.write()
