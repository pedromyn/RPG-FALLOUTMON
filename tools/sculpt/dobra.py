"""Sculpts Dobra, the aspect of Understanding (Binah: structure and limitation): a serpent of cubes that folds itself at right angles, like the puzzle its city became.
Every side of every cube is a small maze. It moves only by turning one joint at a time, a quarter turn each: it knows every shape it can take, and no other. When it opens, each cube parts in two and a smaller one, turned in a way that should not fit, burns inside.
In units of eight metres, with the ground at 0. Writes godot/showcase/dobra.glb. Usage: python tools/sculpt/dobra.py
"""
from aspect import *

a = Aspect("dobra"); a.bone("root", None, (0, 0, 0)); rng = np.random.default_rng(11)
# from the tail to the neck, cube by cube
PATH = [(3, 0, 1), (3, 0, 0), (3, 0, -1), (2, 0, -1), (2, 0, -2), (1, 0, -2), (0, 0, -2), (-1, 0, -2), (-2, 0, -2), (-2, 0, -1), (-2, 0, 0), (-2, 1, 0), (-2, 1, -1), (-1, 1, -1), (0, 1, -1), (1, 1, -1), (1, 2, -1), (1, 3, -1), (0, 3, -1), (0, 4, -1), (0, 5, -1), (0, 5, 0)]
G = 1.06; N = len(PATH); size = lambda i: .60 + .40 * ss(0, 9, i); C = [V(*c) * G + V(0, .55, 0) for c in PATH]
# the chain hangs on the middle of the coil that lies on the ground, so that both ends can move
MID = 7
for i in list(range(MID, N)) + list(range(MID - 1, -1, -1)): a.bone(f"cube{i}", "root" if i == MID else f"cube{i - 1 if i > MID else i + 1}", C[i])
def turn_of(n):                                      # three axes with the third along n
    n = V(*n); u = V(0, 1, 0) if abs(n[1]) < .5 else V(1, 0, 0); return np.cross(u, n), u, n
def maze(put, w, k):                                 # square rings with gaps that never lead straight through; put(part, u0, u1, v0, v1, height)
    t = .032; gaps = [(k * 3 + j * 2) % 4 for j in range(3)]
    for j, r in enumerate((.74, .50, .26)):
        r *= w
        for s in range(4):
            for lo, hi in (((-1, -.32), (.32, 1)) if s == gaps[j] else ((-1, 1),)):
                p = [lo * r - (t if lo == -1 else 0), hi * r + (t if hi == 1 else 0)]; q = [r - t, r + t]; q = q if s in (0, 1) else [-q[1], -q[0]]; put("cream" if j != 1 else "gold", *(p + q if s % 2 == 0 else q + p), .026)
        if j < 2: s = (gaps[j] + 1) % 4; q = sorted([r, r - .24 * w]); q = q if s in (0, 1) else [-q[1], -q[0]]; put("cream", *([-t, t] + q if s % 2 == 0 else q + [-t, t]), .024)
    put("seal", -.10 * w, .10 * w, -.10 * w, .10 * w, .040)
for i, c in enumerate(C):
    h = size(i) / 2; before = C[i] - C[i - 1] if i else C[1] - C[0]; after = C[i + 1] - C[i] if i < N - 1 else V(0, 0, 1); before, after = unit(*before), unit(*after)
    ax = np.argmax(np.abs(after)); sp = (ax + 1) % 3; e = np.eye(3); a.bone(f"part{i}a", f"cube{i}", c); a.bone(f"part{i}b", f"cube{i}", c); a.bone(f"seed{i}", f"cube{i}", c); jade = ("jade", "jade_b", "wine")[i % 3 if i % 6 != 5 else 2] if True else ""
    ms = {1: a.faces(f"part{i}a"), -1: a.faces(f"part{i}b")}
    for s in (1, -1):
        lo, hi = c - h, c + h; lo, hi = lo.copy(), hi.copy()
        if s > 0: lo[sp] = c[sp] + .008
        else: hi[sp] = c[sp] - .008
        brick(ms[s], jade, lo[0], hi[0], lo[1], hi[1], lo[2], hi[2], .07 * h * 2)
        for u in (-1, 1):                             # gold along the edges and at the corners
            for w in (-1, 1):
                q = c + e[sp] * s * (h - .02) + e[(sp + 1) % 3] * u * (h - .02) + e[(sp + 2) % 3] * w * (h - .02); brick(ms[s], "gold", *[x for k in range(3) for x in (q[k] - .105 * h * 2 / 1.0, q[k] + .105 * h * 2 / 1.0)][:6], .03)
                out = unit(*(e[sp] * s + e[(sp + 1) % 3] * u + e[(sp + 2) % 3] * w)); 
                if q[1] > c[1]: crystal(ms[s], ("gold", "gold_b"), [q + V(0, .06, 0), q + V(out[0] * .16, .10, out[2] * .16), q + V(out[0] * .30, .30, out[2] * .30)], [.075 * h * 2, .055 * h * 2, 0], 4, .78)
        for k1, k2 in (((sp + 1) % 3, (sp + 2) % 3), ((sp + 2) % 3, (sp + 1) % 3)):
            for u in (-1, 1): q = c + e[k1] * u * (h + .005); l_, h_ = q.copy(), q.copy(); l_[sp], h_[sp] = sorted((c[sp] + s * .01, c[sp] + s * (h - .08))); l_[k1] -= .035; h_[k1] += .02; [ms[s].box("gold", *[x for k in range(3) for x in (l_[k] if k != k2 else c[k2] + w * (h - .035) - .035, h_[k] if k != k2 else c[k2] + w * (h - .035) + .035)]) for w in (-1, 1)]
    for fi, n in enumerate(np.concatenate([e, -e])):
        if n @ before < -.9 and i or n @ after > .9: continue
        r_, u_, n_ = turn_of(n); f = c + n * h
        def put(part, u0, u1, v0, v1, z, f=f, r_=r_, u_=u_, n_=n_, i=i):
            mid = f + r_ * (u0 + u1) / 2 + u_ * (v0 + v1) / 2; s = 1 if (mid - c)[sp] >= 0 else -1; q = [f + r_ * x + u_ * y + n_ * w for x in (u0, u1) for y in (v0, v1) for w in (-.02, z)]; lo, hi = np.min(q, 0), np.max(q, 0)
            if lo[sp] < c[sp] - .01 and hi[sp] > c[sp] + .01:       # a line across the seam belongs to both halves
                for s in (1, -1): l2, h2 = lo.copy(), hi.copy(); (l2 if s > 0 else h2)[sp] = c[sp] + s * .008; ms[s].box(part, l2[0], h2[0], l2[1], h2[1], l2[2], h2[2])
            else: ms[s].box(part, lo[0], hi[0], lo[1], hi[1], lo[2], hi[2])
        maze(put, h * .92, i + fi)
    if i:                                            # the joint, a disc of gold between two cubes
        d = before; p = (C[i] + C[i - 1]) / 2; r_, u_, _ = turn_of(d); m = a.faces(f"cube{i}"); m.tube("gold", [p - d * .16, p + d * .16], min(h, .5) * .72, 14); m.tube("seal", [p - d * .05, p + d * .05], min(h, .5) * .80, 14)
    m = a.faces(f"seed{i}"); k = h * .62             # what burns inside: a cube in the frame of a cube, turned
    with m.at(*c, turn=.6 + i, lean=.62, roll=.3): m.box("seed", -k * .55, k * .55, -k * .55, k * .55, -k * .55, k * .55); Q = [V(x, y, z) * k * 1.25 for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)]; [m.tube("frame", [p, q], .022, 4) for x, p in enumerate(Q) for q in Q[x + 1:] if abs(np.linalg.norm(p - q) - k * 2.5) < 1e-3]; [m.tube("frame", [p, p * .44], .014, 4) for p in Q]

# ---- the head: a mask of flat planes ----------------------------------------------------------------------------------------------------------
H = C[-1] + V(0, .10, G * .72); a.bone("head", f"cube{N - 1}", C[-1] + V(0, 0, .5)); a.bone("jaw", "head", H + V(0, -.34, .05)); m = a.faces("head")
def wedge(m, part, z0, z1, a0, a1, both=(1,)):       # between two upright frames (half width, low, high) with cut corners
    def ring(z, w, lo, hi, k=.24): d = min(w, (hi - lo) / 2) * k * 1.6; return [H + V(x, y, z) for x, y in ((-w, lo + d), (-w + d, lo), (w - d, lo), (w, lo + d), (w, hi - d), (w - d, hi), (-w + d, hi), (-w, hi - d))]
    A_, B_ = ring(z0, *a0), ring(z1, *a1); mid = (np.mean(A_, 0) + np.mean(B_, 0)) / 2
    for i in range(8): j = (i + 1) % 8; q = np.mean([A_[i], A_[j], B_[i], B_[j]], 0); m.face(part, A_[i], A_[j], B_[j], B_[i], out=q - mid)
    m.face(part, *A_, out=(0, 0, z0 - z1)); m.face(part, *B_, out=(0, 0, z1 - z0))
wedge(m, "jade", -.45, .45, (.62, -.38, .52), (.74, -.30, .66)); wedge(m, "jade", .45, 1.15, (.74, -.30, .66), (.52, -.24, .34)); wedge(m, "jade_b", 1.15, 1.95, (.52, -.24, .34), (.40, -.22, .20)); wedge(m, "gold", 1.95, 2.06, (.36, -.18, .17), (.30, -.14, .12)); wedge(m, "gold", .38, .50, (.77, -.33, .69), (.77, -.33, .69)); wedge(m, "gold", 1.10, 1.20, (.55, -.265, .365), (.545, -.265, .36))
for s in (-1, 1):
    m.face("eye", *[H + V(s * x, y, z) for x, y, z in ((.725, .14, .52), (.545, .10, 1.06), (.60, .27, 1.02), (.765, .36, .55))], out=(s, .1, .4)); m.face("pupil", *[H + V(s * x, y, z) for x, y, z in ((.690, .13, .76), (.655, .13, .86), (.70, .31, .84), (.735, .33, .75))], out=(s, .1, .4))
    with m.at(*(H + V(s * .70, .43, .80)), turn=s * .30, lean=.16, roll=-s * .35): brick(m, "gold", -.20, .20, -.055, .085, -.42, .46, .035)          # a heavy brow
    m.box("void", *(np.sort([H[0] + s * .16, H[0] + s * .26])), H[1] + .12, H[1] + .205, H[2] + 1.80, H[2] + 1.965)
    # horns that climb like stairs
    P = [H + V(s * x, y, z) for x, y, z in ((.40, .55, .10), (.40, 1.00, .10), (.78, 1.00, -.10), (.78, 1.55, -.10), (.78, 1.55, -.62), (.78, 2.10, -.62), (1.18, 2.10, -.62), (1.18, 2.62, -.62))]; R = [.15, .145, .13, .12, .10, .09, .075, .06]
    for (p, q), r in zip(zip(P, P[1:]), R): lo, hi = np.minimum(p, q) - r, np.maximum(p, q) + r; brick(m, "gold" if r > .11 else "gold_b", lo[0], hi[0], lo[1], hi[1], lo[2], hi[2], r * .35)
    crystal(m, ("gold", "gold_b"), [P[-1], P[-1] + V(0, .50, -.05)], [.075, 0], 4, .78); p = P[3]; crystal(m, ("gold", "gold_b"), [p, p + V(s * .1, .55, .08)], [.10, 0], 4, .78)
    for k in range(5): c = H + V(s * (.47 - .022 * k), -.20 + (.012 * k), 1.02 + .20 * k); l = (.40 if k == 4 else .20 + .05 * (k % 2)); crystal(m, ("cream",), [c, c + V(0, -l, .03)], [.066, 0], 4, .78)
m.box("seal", H[0] - .16, H[0] + .16, H[1] + .60, H[1] + .72, H[2] - .02, H[2] + .30); m.box("gold", H[0] - .06, H[0] + .06, H[1] + .55, H[1] + 1.02, H[2] + .05, H[2] + .20)
j = a.faces("jaw"); HH = H; H = H + V(0, -.20, 0); wedge(j, "jade", -.10, .95, (.58, -.42, -.18), (.46, -.36, -.12)); wedge(j, "jade_b", .95, 1.80, (.46, -.36, -.12), (.31, -.26, -.08)); wedge(j, "gold", .90, 1.00, (.49, -.385, -.10), (.48, -.38, -.10)); H = HH
for s in (-1, 1):
    for k in range(5): c = H + V(s * (.40 - .030 * k), -.31, 1.00 + .175 * k); crystal(j, ("cream",), [c, c + V(0, .17 + .10 * (k == 4), .02)], [.055, 0], 4, .78)
j.box("tongue", H[0] - .20, H[0] + .20, H[1] - .33, H[1] - .27, H[2] + .1, H[2] + 1.55)
for i in range(9):                                   # the frill: a folding screen round its neck
    t = np.radians(-108 + 27 * i); n = f"frill{i}"; b = H + V(.48 * np.sin(t), .12 + .42 * np.cos(t), -.42); a.bone(n, "head", b); mm = a.faces(n); l = 1.35 if i % 2 == 0 else 1.10
    with mm.at(*b, roll=-t): brick(mm, ("wine", "jade_b")[i % 2], -.23, .23, .05, l, -.045, .045, .025); [mm.box("gold", -.26, .26, y, y + .06, -.06, .06) for y in (.10, l - .12)]; [mm.box("gold", x - .03, x + .03, .10, l - .06, -.06, .06) for x in (-.23, .23)]; [mm.box("cream", *q, -.055, .055) for q in ((-.13, .13, l * .32, l * .36), (-.13, .13, l * .66, l * .70), (-.13, -.09, l * .32, l * .70), (.09, .13, l * .46, l * .70))]; mm.box("seal", -.035, .035, l * .48, l * .55, -.06, .06); crystal(mm, ("gold", "gold_b"), [(0, l - .02, 0), (0, l + .32, 0)], [.10, 0], 4, .78)
# a tail of lanterns
m = a.faces("cube0"); c = C[0] - unit(*(C[1] - C[0])) * .30
for k in range(4): p = c + V(0, .06 * k, .32 * (k + 1)); r = .17 - .025 * k; m.tube("cable", [p - V(0, 0, .32), p], .02, 4); orb(m, "lantern", p, r, 10); m.tube("gold", [p - V(0, 0, r * 1.02), p - V(0, 0, r * .75)], r * .62, 8); m.tube("gold", [p + V(0, 0, r * .75), p + V(0, 0, r * 1.02)], r * .62, 8)
a.bone("halo", "head", H + V(0, 1.0, -.9)); halo(a.faces("halo"), H + V(0, 1.0, -.9), 2.5, 3)
a.write()
