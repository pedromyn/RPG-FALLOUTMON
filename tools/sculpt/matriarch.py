"""Sculpts the General's second form. She lost three children and built a city in which nobody could be taken again; now the city closes round her and stands up.
A white giant with the bearing of a lady: a long coat of plates, her loose silver hair as cables, the two leaves of a city gate on its shoulders. In its breast a door stands open, and she is in it. The only colours are what her children left.
In metres, 14 high, with the ground at 0. Writes godot/showcase/matriarch.glb. Usage: python tools/sculpt/matriarch.py
"""
from finals import *

a = Aspect("matriarch"); a.bone("root", None, (0, 0, 0)); a.bone("hips", "root", (0, 6.7, 0)); a.bone("chest", "hips", (0, 7.7, 0)); a.bone("neck", "chest", (0, 11.0, -.10)); a.bone("head", "neck", (0, 11.5, 0))
X, Y, Z = (lambda p: p[..., 0]), (lambda p: p[..., 1]), (lambda p: p[..., 2])
door = lambda x, y, r: np.where(y > 0, np.hypot(x, y) - r, np.maximum(np.abs(x) - r, -1.9 * r - y))                  # the mark of the Restorers
def lathe(p, ys, rx, rz, sq=2.6):
    """Rounded boxes above each other: half widths at given heights."""
    y = Y(p); a_, b_ = np.interp(y, ys, rx).astype(np.float32), np.interp(y, ys, rz).astype(np.float32); d = (np.abs(X(p) / a_) ** sq + np.abs(Z(p) / b_) ** sq) ** (1 / sq); return smax((d - 1) * np.minimum(a_, b_), np.maximum(ys[0] - y, y - ys[-1]), .10)
def plated(part, f, lo, hi, bone, cuts, h=.040, both=False, line="line", w=.030, keep=.30):
    """A shell with seams cut into it, and the seams filled with another colour."""
    g = lambda p: np.abs(cuts(p)) - w; a.shape(part, lambda p: smax(f(p), -np.maximum(g(p), -(f(p) + .07)), .012), lo, hi, h, bone, keep, both); a.shape(line, lambda p: np.maximum(np.abs(f(p) + .055) - .03, g(p) - .015), lo, hi, h * .8, bone, .3, both)
# ---- its breast, with the open door ------------------------------------------------------------------------------------------------
torso = lambda p: smin(lathe(p, [7.5, 8.2, 9.3, 10.3, 11.0], [.98, 1.30, 1.95, 2.05, .85], [.80, 1.05, 1.42, 1.25, .70]), ell(sx(p), (.78, 9.72, .92), (.86, .82, .72)), .30)
DC = (9.35, .74); dr = lambda p, g=0.: door(X(p), Y(p) - DC[0], DC[1] + g)                                             # its arch begins at 9.35 and it is .74 wide to each side
hole = lambda p: np.maximum(dr(p), .10 - Z(p)); TB = ((-2.5, 7.3, -1.9), (2.5, 11.3, 2.2))
seams = lambda p: least(np.abs(Y(p) - 8.25 - .18 * np.abs(X(p))), np.abs(np.abs(X(p)) - 1.28 - .10 * (Y(p) - 9)) + 9. * (Y(p) < 8.3), np.abs(Y(p) - 10.45 + .25 * np.abs(X(p))) + 9. * (dr(p) < .2))
plated("shell", lambda p: smax(torso(p), -hole(p), .04), *TB, "chest", seams, .042)
a.shape("frame", lambda p: smax(np.maximum(np.abs(dr(p, .10)) - .10, np.abs(torso(p) - .02) - .14), .3 - Z(p), .03), *TB, .034, "chest", .3); a.shape("light", lambda p: np.maximum(np.abs(dr(p, .27)) - .030, np.maximum(np.abs(torso(p)) - .055, .3 - Z(p))), *TB, .030, "chest", .3)
a.shape("glow", lambda p: np.maximum(dr(p, .02), np.abs(Z(p) - .12) - .05), (-1, 7.5, 0), (1, 10.4, .3), .050, "chest", .2)
m = a.faces("chest"); brick(m, "frame", -.95, .95, 7.70, 7.92, .10, 1.95, .04); brick(m, "line", -1.05, 1.05, 7.60, 7.71, .10, 2.05, .02)
for s in (-1, 1):                                    # the two leaves of the door, standing open
    n = f"leaf_{'l' if s > 0 else 'r'}"; a.bone(n, "chest", (s * .86, 8.9, 1.62)); f = lambda p, s=s: (lambda q: np.maximum(np.maximum(door(X(q) * s - .74, Y(q) - 9.35, .74), -X(q) * s), np.abs(Z(q)) - .05))((lambda r: np.stack([r[..., 0] * np.cos(1.15) * 1 + s * r[..., 2] * np.sin(1.15), Y(p), -s * r[..., 0] * np.sin(1.15) + r[..., 2] * np.cos(1.15)], -1))(p - V(s * .88, 0, 1.60)))
    lo, hi = (min(s * .6, s * 1.9), 7.8, 1.2), (max(s * .6, s * 1.9), 10.3, 3.4); a.shape("shell", f, lo, hi, .036, n, .3); a.shape("light", lambda p, f=f: np.maximum(np.abs(f(p) + .0) - .02, np.abs(f(p)) + 9.), lo, hi, .1, n, .3) if False else None
# what the children left: a ribbon with a star, a ribbon with a flower, a little green car, a picture frame
m = a.faces("chest")
for x, c in ((-.52, "star"), (.52, "bloom")):         # tied under the sill, where she can see them
    q = V(x, 7.62, 2.0); m.box("red", q[0] - .13, q[0] + .13, q[1] - .52, q[1] + .10, q[2] - .05, q[2] + .07); r = q + V(0, -.72, .06); pts = [r + V(np.sin(t), np.cos(t), 0) * (.30 if i % 2 == 0 else .14 if c == "star" else .22) for i, t in enumerate(np.linspace(0, 2 * np.pi, 11 if c == "star" else 13)[:-1])]
    for u, w in zip(pts, pts[1:] + pts[:1]): m.face("gold" if c == "star" else "red", u, w, r + V(0, 0, .13), out=(0, 0, 1)); m.face("gold" if c == "star" else "red", u, w, r - V(0, 0, .06), out=(0, 0, -1))
    orb(m, "gold" if c == "star" else "gold", r + V(0, 0, .10), .09, 8)
q = V(.62, 8.03, 1.72); brick(m, "green", q[0] - .32, q[0] + .32, q[1] - .10, q[1] + .10, q[2] - .12, q[2] + .14, .04); brick(m, "green", q[0] - .16, q[0] + .18, q[1] + .08, q[1] + .25, q[2] - .10, q[2] + .12, .04)
for k in (-1, 1):
    with m.at(q[0] + k * .19, q[1] - .11, q[2] + .12, lean=np.pi / 2): m.turned("night", [(0, 0), (.09, 0), (.09, .06), (0, .06)], 10)
# ---- its head: no face, a door with a light, and her hair ------------------------------------------------------------------------------
HC = V(0, 12.25, .10); helm = lambda p: smin(ell(p, HC, (.62, .78, .70)), ell(p, HC + V(0, -.42, .14), (.42, .42, .50)), .16); HB = (HC - V(1.2, 1.2, 1.2), HC + V(1.2, 1.5, 1.3))
fd = lambda p, g=0.: door(X(p), Y(p) - HC[1] - .05, .24 + g); face = lambda p: np.maximum(fd(p), -(Z(p) - HC[2]))
plated("shell", lambda p: smax(helm(p), -np.maximum(face(p), -helm(p) - .16), .02), *HB, "head", lambda p: least(np.abs(np.abs(X(p)) - .40) + 9. * (Z(p) < HC[2]), np.abs(Y(p) - HC[1] - .42 - .3 * np.abs(X(p)))), .024, w=.016)
a.shape("night", lambda p: np.maximum(np.abs(helm(p) + .13) - .03, face(p)), *HB, .024, "head", .3); a.shape("light", lambda p: np.maximum(np.abs(helm(p) - .012) - .024, np.maximum(np.abs(fd(p, .035)) - .026, HC[2] - Z(p))), *HB, .020, "head", .3)
m = a.faces("head"); orb(m, "lamp", HC + V(0, -.05, .58), .115, 12); m.tube("lamp", [HC + V(0, -.12, .60), HC + V(0, -.42, .56)], [.05, .03], 5)
a.shape("frame", lambda p: least(*[(lambda q: smax(np.maximum(np.abs(Z(q)) - .035, door(X(q), Y(q) - .55, .20)), -door(X(q), Y(q) - .55, .10), .01))(tilt(p, at(HC + V(x, .42, -.02)), -.30, -x * .75)) for x in (-.42, 0, .42)]), HC + V(-1.3, .3, -1.2), HC + V(1.3, 1.7, .6), .026, "head", .35)      # a crown of small doors
for i in range(15):                                  # cables of silver for her loose hair
    t = (i - 7) / 7; an = t * 1.75; b = HC + V(np.sin(an) * .58, .30 + .22 * np.cos(an), -np.cos(an) * .55 - .02); l = 4.6 + .9 * np.cos(i * 2.1) - 1.2 * abs(t); k = f"hair{i % 3}"
    if i < 3: a.bone(k, "head", HC + V((i - 1) * .4, .1, -.5))
    P = [b, b + V(np.sin(an) * .55, -.35, -np.cos(an) * .45 - .12), b + V(np.sin(an) * .75 + t * .35, -1.6, -.95 - .35 * np.cos(an)), b + V(t * 1.55, -.62 * l, -1.25), b + V(t * 1.9, -l, -1.05 - .2 * np.cos(i))]; m = a.faces(k); q = smooth(P, 5); m.tube("silver", q, np.interp(np.linspace(0, 1, len(q)), [0, .2, .6, 1], [.13, .20, .15, .02]), 6)
    for u in (.35, .72): p, d = along(P, u); m.tube("light", [p - d * .05, p + d * .05], .20 if u < .5 else .155, 8)
a.shape("metal", lambda p: cap(p, (0, 10.8, -.10), (0, 11.8, .0), .30, .26) - .03 * np.sin(Y(p) * 42), (-.6, 10.7, -.7), (.6, 12.0, .6), .030, "neck", .3)
a.shape("shell", lambda p: smax(np.abs(np.hypot(X(p), Z(p) + .05) - .62 - .35 * (Y(p) - 10.9)) - .05, np.maximum(10.72 - Y(p), Y(p) - 11.42 - .25 * (Z(p) < 0) + .55 * ss(.2, .65, Z(p))), .03), (-1.2, 10.6, -1.3), (1.2, 11.9, 1.2), .032, "chest", .3)     # her high collar
# ---- waist and hips -------------------------------------------------------------------------------------------------------------------------
a.shape("metal", lambda p: lathe(p, [6.5, 7.0, 7.7], [.75, .70, .85], [.62, .58, .68]) - .035 * np.sin(Y(p) * 26), (-1.2, 6.3, -1.1), (1.2, 7.9, 1.1), .036, lambda v: (lambda k: {"hips": 1 - k, "chest": k})(ss(6.6, 7.6, v[:, 1])), .3)
a.shape("night", lambda p: smax(lathe(p, [6.55, 6.95], [1.12, 1.05], [.92, .86]), -9. + 0 * X(p), .01), (-1.4, 6.3, -1.2), (1.4, 7.2, 1.2), .036, "hips", .3); m = a.faces("hips"); m.box("frame", -.28, .28, 6.50, 7.02, .84, 1.02); orb(m, "lamp", (0, 6.78, 1.02), .12, 10)
a.shape("metal", lambda p: ell(p, (0, 6.25, 0), (.95, .55, .75)), (-1.2, 5.5, -1), (1.2, 7, 1), .045, "hips", .3)
# ---- her coat: long plates, open before the legs ------------------------------------------------------------------------------------------------
for i, (an, wd, l) in enumerate(((.48, .52, 4.6), (1.12, .66, 4.9), (1.85, .72, 5.1), (2.62, .74, 5.3))):
    u = V(np.sin(an), 0, np.cos(an)); v = V(np.cos(an), 0, -np.sin(an)); b = V(u[0] * 1.04, 6.72, u[2] * .86); n = f"coat{i}_"
    for s, q in ((1, "l"), (-1, "r")): a.bone(n + q, "hips", b * V(s, 1, 1))
    into = lambda p, b=b, u=u, v=v: (p - b) @ np.stack([v, V(0, -1, 0), u], 1)
    def f(p, into=into, wd=wd, l=l): q = into(p); t = np.clip(q[..., 1] / l, 0, 1); return smax(np.maximum(np.abs(q[..., 0]) - wd * (.72 + .75 * t), np.maximum(-q[..., 1], q[..., 1] - l + .45 * np.abs(q[..., 0]))), np.abs(q[..., 2] - .16 - 1.55 * t ** 1.5 + .16 * q[..., 0] ** 2) - .065, .03)
    pts = [b + v * x * wd * 1.6 + u * z - V(0, y, 0) for x in (-1, 1) for y in (0, l) for z in (0, 1.9)]; bx = around(pts, .12)
    plated("shell", f, *bx, n, lambda p, into=into, l=l: least(np.abs(Y(p) - 6.72 + l * .34), np.abs(Y(p) - 6.72 + l * .66)), .040, True); a.shape("line", lambda p, f=f, into=into, wd=wd, l=l: (lambda q: np.maximum(f(p) - .025, -np.maximum(np.abs(q[..., 0]) - (wd * (.72 + .75 * np.clip(q[..., 1] / l, 0, 1)) - .10), q[..., 1] - l + .45 * np.abs(q[..., 0]) + .12)))(into(p)), *bx, .034, n, .3, True)
    a.shape("light", lambda p, f=f, into=into, l=l: (lambda q: np.maximum(f(p) - .022, np.maximum(np.abs(door(q[..., 0], -(q[..., 1] - l * .80), .17)) - .026, .0 - q[..., 2])))(into(p)), *bx, .028, n, .3, True)
# ---- legs in high boots ------------------------------------------------------------------------------------------------------------------------------
LEG = [(.62, 6.25, 0), (.82, 3.70, .22), (.95, .95, -.10)]; a.limbs(["leg0_", "leg1_"], "hips", LEG); [a.bone(f"foot_{q}", f"leg1_{q}", V(.95 * s, .95, -.10)) for q, s in (("l", 1), ("r", -1))]
thigh = lambda p: rope(p, [LEG[0], (.74, 5.0, .16), LEG[1]], [.46, .44, .32], .05, 6); a.shape("night", thigh, (.0, 3.2, -.8), (1.6, 6.9, .9), .040, "leg0_", .3, True)
plated("shell", lambda p: smax(thigh(p) - .10, np.maximum(4.25 - Y(p) - .5 * (Z(p) - .1), np.maximum(Y(p) - 5.7, .0 - Z(p) - .15)), .03), (.0, 3.7, -.8), (1.6, 6.2, 1.1), "leg0_", lambda p: np.abs(Y(p) - 5.0), .036, True)
shin = lambda p: rope(p, [LEG[1], (.88, 2.75, -.02), LEG[2]], [.42, .56, .27], .05, 6); plated("shell", shin, (.1, .6, -.9), (1.7, 4.3, 1.0), "leg1_", lambda p: least(np.abs(Y(p) - 1.55 - .3 * Z(p)), np.abs(np.abs(X(p) - .88) - .36) + 9. * (Z(p) < 0)), .036, True)
a.shape("frame", lambda p: smax(np.maximum(np.abs(Z(p) - .62) - .06, door(X(p) - .82, Y(p) - 3.75, .30)), -9 + 0 * X(p), .02), (.3, 3.0, .4), (1.3, 4.3, .9), .030, "leg1_", .3, True); a.shape("light", lambda p: np.maximum(np.abs(Z(p) - .69) - .02, np.abs(door(X(p) - .82, Y(p) - 3.75, .20)) - .022), (.3, 3.0, .4), (1.3, 4.3, .9), .024, "leg1_", .3, True)
a.shape("shell", lambda p: smax(least(smin(cap(p, (.95, .80, .0), (1.02, .30, .95), .26, .24), ell(p, (1.02, .24, 1.05), (.33, .24, .60)), .12), cap(p, (.95, .85, -.25), (.95, .04, -.52), .20, .10)), .015 - Y(p), .02), (.4, -.02, -1), (1.7, 1.3, 1.9), .032, "foot_", .3, True); a.shape("line", lambda p: np.maximum(np.maximum(ell(p, (1.02, .20, 1.05), (.37, .28, .64)), np.abs(Y(p) - .07) - .06), .1 - Z(p)), (.4, -.02, -1), (1.7, .5, 1.9), .030, "foot_", .3, True)
# ---- arms, and the leaves of the gate on its shoulders -----------------------------------------------------------------------------------------------
ARM = [(2.10, 10.25, -.05), (2.95, 7.95, -.15), (2.85, 5.75, .75)]; a.limbs(["arm0_", "arm1_"], "chest", ARM); a.bone("hand_l", "arm1_l", ARM[2]); a.bone("hand_r", "arm1_r", flip(ARM[2]))
a.shape("metal", lambda p: L(p - V(*ARM[0])) - .50, (1.4, 9.6, -.8), (2.8, 10.9, .7), .045, "arm0_", .3, True); a.shape("metal", lambda p: L(p - V(*ARM[1])) - .34, (2.4, 7.4, -.8), (3.5, 8.5, .4), .040, "arm1_", .3, True)
upper = lambda p: rope(p, [ARM[0], (2.62, 9.0, -.12), ARM[1]], [.34, .36, .27], .04, 6); a.shape("night", upper, (1.5, 7.5, -.8), (3.5, 10.8, .8), .040, "arm0_", .3, True)
plated("shell", lambda p: smax(upper(p) - .10, np.maximum(8.35 - Y(p), Y(p) - 9.75), .03), (1.5, 8.2, -.9), (3.5, 10., .8), "arm0_", lambda p: np.abs(Y(p) - 9.15), .036, True)
fd_ = unit(*(V(*ARM[2]) - V(*ARM[1]))); fore = lambda p: (lambda t: np.maximum(L(p - V(*ARM[1]) - t[..., None] * fd_) - np.interp(t, [0, .5, 1.6, 2.05, 2.4], [.32, .46, .50, .66, .70]).astype(np.float32), np.maximum(.10 - t, t - 2.28)))((p - V(*ARM[1])) @ fd_)
tf = lambda p: (p - V(*ARM[1])) @ fd_; FB = around([ARM[1], V(*ARM[2]) + fd_ * .3], .85); plated("shell", lambda p: smax(fore(p), -9 + 0 * X(p), .02), *FB, "arm1_", lambda p: np.abs(tf(p) - 1.55), .036, True); a.shape("light", lambda p: np.maximum(np.abs(fore(p)) - .035, np.abs(tf(p) - 1.98) - .05), *FB, .028, "arm1_", .3, True); a.shape("line", lambda p: np.maximum(np.abs(fore(p) - .02) - .05, np.abs(tf(p) - 2.22) - .06), *FB, .032, "arm1_", .3, True)
f, bx = hand_of(V(*ARM[2]) + fd_ * .25, (.05, -.55, .85), (.55, .6, .4), .80, .55, .85); a.shape("glove", f, *bx, .028, "hand_l", .4)
G0 = V(*flip(ARM[2])) + fd_ * V(-1, 1, 1) * .30; f, bx = hand_of(G0, (.05, -.75, .75), (-.65, .55, .5), .80, 1.0, .9); a.shape("glove", f, *bx, .028, "hand_r", .4)
for s, q in ((1, "l"), (-1, "r")):
    b = V(s * 2.35, 10.55, -.25); a.bone("gate_" + q, "chest", b); M = frame((s * .80, .10, .58)); M = M @ np.array([[np.cos(.16 * s), np.sin(.16 * s), 0], [-np.sin(.16 * s), np.cos(.16 * s), 0], [0, 0, 1]]); O = b + V(s * .42, .35, .25); into = lambda p, O=O, M=M, s=s: ((p - O) @ M) * V(s, 1, 1)
    leaf = lambda x, y: np.maximum(np.where(y > -.2, np.hypot(x - 1.05, y + .2) - 2.10, np.abs(x) - 1.05), np.maximum(np.abs(x) - 1.05, -3.6 - y))               # half an arch
    def f(p, into=into): r = into(p); return smax(leaf(r[..., 0], r[..., 1]), np.abs(r[..., 2] - .10 * np.cos(r[..., 0] * 1.2)) - .11, .03)
    pts = [O + M @ (V(x * s, y, z)) for x in (-1.15, 1.15) for y in (-3.7, 2.0) for z in (-.3, .4)]; bx = around(pts, .10); n = "gate_" + q
    plated("shell", f, *bx, n, lambda p, into=into: least(np.abs(into(p)[..., 1] + 1.75)), .040, w=.022); a.shape("frame", lambda p, f=f, into=into: (lambda r: np.maximum(f(p) - .05, -leaf(r[..., 0], r[..., 1]) - .14))(into(p)), *bx, .036, n, .3)
    a.shape("light", lambda p, f=f, into=into: (lambda r: np.maximum(f(p) - .03, least(np.abs(leaf(r[..., 0], r[..., 1]) + .30) - .032, np.abs(door(r[..., 0], r[..., 1] + .45, .32)) - .036)))(into(p)), *bx, .021, n, .3); m = a.faces(n); m.tube("metal", [b, O], .22, 8)
# ---- the sword: as long as a house is high -----------------------------------------------------------------------------------------------------------------
G = G0 + V(.10, -.72, .60); D = unit(.10, -.62, .78); M = frame(D, (0, 1, .2)); a.bone("sword", "hand_r", G); into = lambda p: (p - G) @ M; SB = around([G - D * 1.6, G + D * 8.8], 1.1)
bl = lambda p: (lambda q: (lambda w: np.maximum(np.maximum(np.abs(q[..., 1]) * .8 + np.abs(q[..., 0]) * .20 - .20 * w / .42, np.abs(q[..., 0]) - w), np.maximum(.75 - q[..., 2], q[..., 2] - 8.6)))(np.interp(q[..., 2], [.7, 1.2, 7.4, 8.6], [.34, .42, .40, .01]).astype(np.float32)))(into(p))
a.shape("blade", lambda p: np.maximum(bl(p), -np.maximum(np.abs(into(p)[..., 0]) - .07, np.abs(into(p)[..., 2] - 4.2) - 2.9)), *SB, .036, "sword", .35); a.shape("light", lambda p: (lambda q: np.maximum(np.maximum(np.abs(q[..., 0]) - .075, np.abs(q[..., 1]) - .09), np.abs(q[..., 2] - 4.2) - 2.88))(into(p)), *SB, .032, "sword", .3)
a.shape("frame", lambda p: (lambda q: least(np.maximum(np.maximum(np.abs(door(q[..., 0], q[..., 2] - .30, .42)) - .085, np.abs(q[..., 1]) - .13), -9.), np.maximum(np.hypot(q[..., 0], q[..., 1]) - .13, np.abs(q[..., 2] + .45) - .85), L(q - V(0, 0, -1.38)) - .20, np.maximum(np.hypot(q[..., 1], q[..., 2] - .72) - .12, np.abs(q[..., 0]) - .95)))(into(p)), *SB, .032, "sword", .3)
m = a.faces("sword"); orb(m, "lamp", G + D * .32, .17, 10)
a.write()
