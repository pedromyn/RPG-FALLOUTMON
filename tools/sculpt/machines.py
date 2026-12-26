"""The machines that fight beside the Restorers, into godot/showcase/<name>.glb. The owner asked on 24 December 2026 for mechanical
monsters of shapes that never were: many legs, cores of light, parts that come apart. Names and details are Claude's picks, open to change.

ovigia       an egg whose shell is its legs; the engineer carries it asleep
maoquina     a soldier's coat with a light for a head, that walks on white gloves
vertebrilho  a row of doorways that walk one behind the other, held together only by a beam
pendulume    three legs higher than a house, and the weight that swings between them

Every piece is stiff and hangs on one bone of its own; all bones sit on the root, and godot/showcase/machines.gd sets the legs on the ground.
Usage: python tools/sculpt/machines.py [name ...]      (needs numpy and fast-simplification)
"""
import pathlib, sys
from sculpt import *

OUT = pathlib.Path(__file__).resolve().parents[2] / "godot" / "showcase"; TAU = 2 * np.pi; X, Y, Z = (lambda p: p[..., 0]), (lambda p: p[..., 1]), (lambda p: p[..., 2])
low = lambda *a: np.minimum.reduce(a); both = lambda *a: np.maximum.reduce(np.broadcast_arrays(*a)); at = lambda p, x, y, z: p - V(x, y, z); clip = np.clip; norm = lambda v: v / np.linalg.norm(v)

def soft(y, ys, rs, k=2.5):
    """A profile through the given widths, without corners."""
    g = np.linspace(ys[0], ys[-1], 160); q = np.interp(g, ys, rs); w = np.exp(-.5 * (np.arange(-24, 25) / (3 * k)) ** 2); q = np.convolve(np.pad(q, 24, "edge"), w / w.sum(), "valid"); return np.interp(y, g, q).astype(np.float32)
# ---- pieces --------------------------------------------------------------------------------------------
def solid(f, lo, hi, h, keep=.22): return thin(f, mesh(f, lo, hi, h), keep)
def aim(d, front=(0, 0, 1)):
    """Turns +Y to d, and +Z as near to front as can be."""
    y = norm(V(*d)); f = V(*front); z = f - (f @ y) * y; z = norm(z) if np.linalg.norm(z) > 1e-3 else norm(np.cross(V(1, 0, 0), y)); return np.stack([np.cross(y, z), y, z], 1)
def about(axis, a): k = norm(V(*axis)); K = np.array([[0, -k[2], k[1]], [k[2], 0, -k[0]], [-k[1], k[0], 0]], np.float32); return (np.eye(3) + np.sin(a) * K + (1 - np.cos(a)) * K @ K).astype(np.float32)
def put(m, o=(0, 0, 0), M=np.eye(3), s=1.):
    v, n, t = m; M = np.asarray(M, np.float32); return (v * V(*np.broadcast_to(s, 3)) @ M.T + V(*o)).astype(np.float32), (n / V(*np.broadcast_to(np.abs(s), 3)) * np.sign(np.broadcast_to(s, 3)) @ M.T).astype(np.float32), t if np.linalg.det(M) * np.prod(np.broadcast_to(s, 3)) > 0 else t[:, ::-1]
class Machine:
    def __init__(self, name): self.name, self.bones, self.items = name, [("root", None, (0, 0, 0))], {}
    def bone(self, n, p): self.bones.append((n, 0, tuple(map(float, p)))); return n
    def add(self, look, bone, m): self.items.setdefault(look, []).append((m, [b[0] for b in self.bones].index(bone)))
    def limb(self, i, hip, knee, foot): self.bone(f"hip_{i}", hip); self.bone(f"knee_{i}", knee); self.bone(f"foot_{i}", foot)
    def save(self):
        parts, on = {}, {}
        for k, a in self.items.items():
            n = np.cumsum([0] + [len(m[0]) for m, _ in a]); parts[k] = (np.concatenate([m[0] for m, _ in a]), np.concatenate([m[1] / np.maximum(L(m[1])[:, None], 1e-6) for m, _ in a]), np.concatenate([m[2] + n[i] for i, (m, _) in enumerate(a)])); on[k] = np.repeat([b for _, b in a], np.diff(n))
        w = lambda k, v: (np.stack([on[k]] + [0 * on[k]] * 3, 1).astype(np.uint8), np.tile(np.float32((1, 0, 0, 0)), (len(v), 1))); write_glb(OUT / f"{self.name}.glb", self.name.capitalize(), parts, self.bones, w)
def arch(x, y, r): return np.where(y > 0, np.hypot(x, y) - r, np.maximum(np.abs(x) - r, -1.35 * r - y))      # the mark of the Restorers, a doorway
def spindle(l, r0, r1, r2, slot=.0, h=.006):
    """A long plate from (0, 0, 0) up to (0, l, 0): r0, r1, r2 are its half widths. With a slot that shows the rod in it."""
    r = lambda y: np.interp(y / l, (0, .30, 1), (r0, r1, r2)).astype(np.float32); f = lambda p: smax(np.hypot(X(p), Z(p) * 1.35) - r(Y(p)), both(.03 * l - Y(p), Y(p) - .97 * l), .010); w = lambda p: smax(f(p), -both(np.abs(X(p)) - slot, np.abs(Y(p) - l * .5) - l * .30), .004) if slot else f(p)
    R = max(r0, r1, r2) + .02; b = ((-R, -.02, -R), (R, l + .02, R)); return solid(w, *b, h), solid(lambda p: both(np.abs(f(p)) - .0030, np.abs(np.abs(Y(p) - l * .5) - l * .40) - .0060), *b, min(h, .0050), .4)
def rod(l, r, h=.005): return solid(lambda p: cap(p, (0, 0, 0), (0, l, 0), r), (-r - .02, -r - .02, -r - .02), (r + .02, l + r + .02, r + .02), h, .3)
def ball(r, h=.006): return solid(lambda p: L(p) - r, (-r - .02,) * 3, (r + .02,) * 3, h, .3)
def needle(l, r, h=.006): return solid(lambda p: np.hypot(X(p), Z(p)) - r * clip((l - Y(p)) / l, 0, 1) ** .75 + 9 * (Y(p) < 0), (-r - .02, -.02, -r - .02), (r + .02, l, r + .02), h, .4)
def tile(f, a, b, h): return solid(f, a, b, h, .24)

# ---- Ovigia: the egg that stands up --------------------------------------------------------------------
def ovigia():
    m = Machine("ovigia"); c = .41; R = V(.24, .32, .24); egg = lambda p: ell(p, (0, 0, 0), R); y1, OPEN = .165, np.radians(100); B = ((-.26, -.34, -.26), (.26, .34, .26))
    side = lambda p: np.hypot(X(p), Z(p)) * np.sin(np.abs(np.arctan2(X(p), Z(p))) - TAU / 12) + .0045; e = lambda p: both(side(p), Y(p) - y1 + .006, -.312 - Y(p), -Z(p)); b = ((-.16, -.34, -.01), (.16, .20, .26))
    petal = tile(lambda p: smax(np.abs(egg(p) + .011) - .0105, e(p), .006), *b, .0052); line = tile(lambda p: both(np.abs(egg(p) - .0005) - .0028, np.abs(e(p) + .016) - .0030), *b, .0036); lamp = tile(lambda p: both(np.abs(egg(p)) - .0032, np.hypot(X(p) * 2.6, Y(p) + .02) - .062), *b, .0036); rib = tile(lambda p: both(np.abs(egg(p) + .030) - .012, np.abs(X(p)) - .012, Y(p) - y1 - .01, -.312 - Y(p), -Z(p)), *b, .0050)
    m.bone("body", (0, c, 0)); m.bone("lid", (0, c, 0)); m.bone("eye", (0, c - .01, 0))
    for k in range(6):
        a = (k + .5) * TAU / 6; T_ = about((0, 1, 0), a); r = float(R[0] * np.sqrt(1 - (y1 / R[1]) ** 2)); H = V(0, y1, r - .012); M = about((1, 0, 0), -OPEN); turned = lambda g: put(put(put(g, -H), M=M), (T_ @ H) + V(0, c, 0), T_)
        hip = T_ @ H + V(0, c, 0); knee = T_ @ (M @ (V(0, -.312, .040) - H) + H) + V(0, c, 0); foot = T_ @ V(0, 0, float(np.hypot(knee[0], knee[2])) + .085); m.limb(k, hip, knee, foot)
        for look, g in (("shell", petal), ("line", line), ("light", lamp), ("metal", rib)): m.add(look, f"hip_{k}", turned(g))
        d = foot - knee; l = float(L(d)); A = aim(d, hip - knee); m.add("metal", f"knee_{k}", put(ball(.030), knee)); w, ln = spindle(l * .62, .020, .034, .018, .0); m.add("shell", f"knee_{k}", put(w, knee, A)); m.add("line", f"knee_{k}", put(ln, knee, A)); m.add("metal", f"knee_{k}", put(needle(l * .48, .015, .004), knee + d * .52, A)); m.add("metal", f"hip_{k}", put(ball(.021), hip))
    top = lambda p: both(y1 + .020 - Y(p)); m.add("shell", "lid", put(tile(lambda p: smax(smax(egg(p), top(p), .008), -both(L(p - V(0, .335, 0)) - .030), .004), *B, .0060), (0, c + .012, 0))); m.add("line", "lid", put(tile(lambda p: both(np.abs(egg(p) - .0005) - .0028, np.abs(Y(p) - y1 - .040) - .0034), *B, .0038), (0, c + .012, 0))); m.add("light", "lid", put(ball(.022, .004), (0, c + .331, 0)))
    m.add("light", "body", put(tile(lambda p: both(np.hypot(X(p), Z(p)) - .165, np.abs(Y(p) - y1 - .010) - .012), *B, .0060), (0, c, 0))); m.add("metal", "body", put(tile(lambda p: low(both(np.abs(np.hypot(X(p), Z(p)) - .185) - .016, np.abs(Y(p) - y1 + .012) - .012), cap(p, (0, .05, 0), (0, y1, 0), .045), both(np.abs(np.hypot(X(p), Y(p)) - .178) - .008, np.abs(Z(p)) - .010)), *B, .0056), (0, c, 0)))
    s = .152; m.add("night", "eye", put(ball(s), (0, c - .01, 0))); on = lambda p, q: both(np.abs(L(p) - s) - .0050, q, -Z(p)); face = lambda p: arch(X(p), Y(p) + .004, .078); m.add("shell", "eye", put(tile(lambda p: both(np.abs(L(p) - s - .002) - .010, .100 - np.hypot(X(p), Y(p) + .010), -Z(p) + .01), *B, .0052), (0, c - .01, 0)))
    m.add("light", "eye", put(tile(lambda p: low(on(p, np.abs(face(p)) - .0050), on(p, np.hypot(X(p), Y(p) + .020) - .030)), *B, .0036), (0, c - .01, 0))); m.save()

# ---- Maoquina: a coat that walks on gloves --------------------------------------------------------------
def glove(tips, palm=(.050, .024, .062)):
    """A right hand from the wrist (0, 0, 0), fingers to +Z, its back up. tips: for thumb to little finger the middle joints and the tip."""
    chain = lambda p, q, r: low(*[cap(p, a, b, r * (1 - .10 * i), r * (.9 - .10 * i)) for i, (a, b) in enumerate(zip(q, q[1:]))])
    def f(p):
        d = smin(ell(p, (0, 0, .070), palm), cap(p, (0, 0, -.02), (0, 0, .05), .029, .036), .03)
        return low(*[smin(d, chain(p, q, .0165 if i else .0185), .013) for i, q in enumerate(tips)])
    b = ((-.19, -.19, -.05), (.17, .16, .28)); return tile(f, *b, .0052), tile(lambda p: both(np.abs(f(p)) - .0026, low(*[cap(p, (x, .03, .055), (x * 1.25, .03, .100), .0030) for x in (-.024, 0, .024)]) - .010 + .25 * np.abs(Y(p) - .025)), *b, .0034), tile(lambda p: L(p - V(0, -.028, .070)) - .016, *b, .0050)
def maoquina():
    m = Machine("maoquina"); c = V(0, 1.02, 0); bx = (-.036, -.012, .012, .036)
    floor = glove([[(-.040, -.010, .040), (-.088, .010, .062), (-.128, -.060, .080), (-.140, -.128, .088)]] + [[(x, .0, .105), (x * 2.0, .050, .160 - abs(x) * .4), (x * 2.7, -.030, .212 - abs(x) * .7), (x * 2.9, -.128, .226 - abs(x) * .8)] for x in bx])
    hush = glove([[(-.040, -.010, .040), (-.066, -.030, .072), (-.040, -.052, .100)]] + [[(x, 0, .110), (x, .004, .170), (x, .0, .222), (x, -.004, .262)] if i == 0 else [(x, 0, .110), (x, -.006, .160), (x, -.052, .158), (x, -.056, .112)] for i, x in enumerate(bx)])
    ask = glove([[(-.040, -.004, .040), (-.092, .0, .070), (-.128, -.010, .112)]] + [[(x, 0, .110), (x * 1.5, -.004, .165), (x * 1.9, -.022, .212), (x * 2.1, -.050, .244)] for x in bx])
    # the coat: chest and waist of porcelain, two rows of buttons, tails that open for the arms
    prof = lambda y: soft(y, (-.36, -.24, -.14, .04, .15, .235, .275), (.150, .142, .150, .222, .222, .120, .085)); core = lambda p: smax((np.hypot(X(p), Z(p) * 1.25) - prof(Y(p))) * .85, both(-.34 - Y(p), Y(p) - .265), .02); B = ((-.30, -.42, -.28), (.30, .40, .28)); wide = lambda p: np.interp(Y(p), (-.30, .16), (.060, .120)).astype(np.float32); pn = lambda p: both(np.abs(X(p)) - wide(p), Y(p) - .165, -.29 - Y(p), .01 - Z(p))
    m.bone("body", c); m.bone("head", c + V(0, .455, 0)); A = lambda look, f, h=.0062: m.add(look, "body", put(tile(f, *B, h), c)); A("shell", core); A("shell", lambda p: smax(np.abs(core(p) - .010) - .006, pn(p), .004)); A("line", lambda p: both(np.abs(core(p) - .0165) - .0035, np.abs(pn(p) + .008) - .0036), .0044)
    by = [(s * (np.interp(y, (-.30, .16), (.060, .120)) - .030), y) for s in (-1, 1) for y in np.linspace(-.235, .120, 5)]; A("metal", lambda p: low(*[both(np.hypot(X(p) - x, Y(p) - y) - .0125, np.abs(core(p) - .018) - .010, -Z(p)) for x, y in by]), .0048)
    collar = lambda p: smax(np.abs(np.hypot(X(p), Z(p) * 1.05) - .088 - .20 * clip(Y(p) - .24, 0, .2)) - .0070, both(.225 - Y(p), Y(p) - .335 + .35 * clip(Z(p), 0, 1) , 9 * (np.abs(np.arctan2(X(p), Z(p))) < .30) - 1), .004); A("shell", collar); A("line", lambda p: both(np.abs(np.hypot(X(p), Z(p) * 1.05) - .088 - .20 * clip(Y(p) - .24, 0, .2)) - .0095, np.abs(Y(p) - .326 + .35 * clip(Z(p), 0, 1)) - .0045, 9 * (np.abs(np.arctan2(X(p), Z(p))) < .30) - 1), .0046)
    A("night", lambda p: both(np.hypot(X(p), Z(p)) - .082, np.abs(Y(p) - .272) - .012)); A("night", lambda p: both(np.abs(core(p)) - .012, np.abs(Y(p) + .150) - .016, 9 * (pn(p) < 0) * (Z(p) > 0) - 1)); A("light", lambda p: L(p - V(0, -.355, 0)) - .062)
    # its tails, short in front, long and pointed behind
    th = lambda p: np.abs(np.arctan2(X(p), Z(p))); end = lambda p: -.47 - .11 * (th(p) / np.pi) ** 1.5 - .055 * np.abs(np.sin(th(p) * 3)); K = ((-.42, -.70, -.42), (.42, -.24, .42)); sk = lambda p: (np.hypot(X(p), Z(p)) - .150 - .62 * clip(-.30 - Y(p), 0, 1) - .010 * np.sin(th(p) * 14)) * .8; se = lambda p: both(end(p) - Y(p), Y(p) + .300, (.16 - th(p)) * .22); m.add("shell", "body", put(tile(lambda p: smax(np.abs(sk(p)) - .0075, se(p), .004), *K, .0068), c)); m.add("line", "body", put(tile(lambda p: both(np.abs(sk(p) - .0005) - .0095, np.abs(se(p) + .018) - .0045), *K, .0050), c)); m.add("night", "body", put(tile(lambda p: both(np.abs(sk(p) + .0095) - .0045, se(p) + .010), *K, .0066), c))
    # epaulettes with a fringe, as if it had shoulders
    for x in (-1, 1): m.add("shell", "body", put(tile(lambda p: smax(np.abs(ell(p, (0, 0, 0), (.095, .060, .085)) + .006) - .008, -.004 - Y(p), .004), (-.11, -.03, -.10), (.11, .08, .10), .0050), c + V(x * .185, .185, 0), about((0, 0, 1), -.38 * x))); m.add("line", "body", put(tile(lambda p: both(np.abs(ell(p, (0, 0, 0), (.095, .060, .085))) - .0045, np.abs(Y(p) - .010) - .0050), (-.11, -.03, -.10), (.11, .08, .10), .0040), c + V(x * .185, .185, 0), about((0, 0, 1), -.38 * x))); m.add("metal", "body", put(tile(lambda p: low(*[cap(p, (x * np.cos(a) * .088, 0, np.sin(a) * .078), (x * np.cos(a) * .095, -.046, np.sin(a) * .084), .0078) for a in np.radians(np.arange(-80, 81, 16))]), (-.12, -.07, -.11), (.12, .03, .11), .0050), c + V(x * .185, .185, 0), about((0, 0, 1), -.38 * x)))
    # no head: a doorway with a light in it, over the collar
    HB = ((-.20, -.24, -.06), (.20, .20, .06)); r = .118; f = lambda p: arch(X(p), Y(p), r); D = lambda look, g, h=.0052: m.add(look, "head", put(tile(g, *HB, h), c + V(0, .475, 0))); D("shell", lambda p: smax(np.abs(f(p)) - .0165, np.abs(Z(p)) - .024, .007)); D("line", lambda p: both(np.abs(f(p) - .001) - .0045, np.abs(Z(p)) - .0265), .0040); D("light", lambda p: L(p - V(0, -.015, 0)) - .052)
    # eight arms: six to stand on, one to beckon, one to hush
    cuff = tile(lambda p: smax(np.abs(np.hypot(X(p), Z(p)) - .046 - .16 * clip(.10 - Y(p), 0, .1)) - .0070, np.abs(Y(p) - .055) - .050, .005), (-.09, -.01, -.09), (.09, .12, .09), .0050); cufl = tile(lambda p: both(np.abs(np.hypot(X(p), Z(p)) - .046 - .16 * clip(.10 - Y(p), 0, .1)) - .0092, np.abs(Y(p) - .040) - .0060), (-.09, -.01, -.09), (.09, .12, .09), .0044)
    def arm(i, S, E, H, hand, M, s, flip):
        m.limb(i, S, E, H); d, u = E - S, H - E; l, k = float(L(d)), float(L(u)); a, b = aim(d), aim(u); w, ln = spindle(l, .052, .062, .040, .010); m.add("shell", f"hip_{i}", put(w, S, a)); m.add("line", f"hip_{i}", put(ln, S, a)); m.add("metal", f"hip_{i}", put(rod(l, .017), S, a)); m.add("night", f"hip_{i}", put(ball(.050), S)); m.add("metal", f"knee_{i}", put(ball(.043), E)); m.add("light", f"knee_{i}", put(tile(lambda p: both(np.abs(np.hypot(X(p), Z(p)) - .042) - .006, np.abs(Y(p)) - .008), (-.06, -.02, -.06), (.06, .02, .06), .0044), E, a))
        w, ln = spindle(k * .60, .026, .040, .024, .008, .0052); m.add("shell", f"knee_{i}", put(w, E + u * .06, b)); m.add("line", f"knee_{i}", put(ln, E + u * .06, b)); m.add("metal", f"knee_{i}", put(rod(k - .02, .012, .0044), E, b))
        e = aim(-M[:, 2]); m.add("shell", f"foot_{i}", put(cuff, H, e, s * .82)); m.add("cyan", f"foot_{i}", put(cufl, H, e, s * .82))
        for look, g in zip(("glove", "line", "light"), hand): m.add(look, f"foot_{i}", put(g, H, M, (s * flip, s, s)))
    G = 1.42
    for i, (a, rr, sh, lift) in enumerate(((38, .74, -.20, .10), (88, .80, -.24, .16), (140, .84, -.20, .12)) * 2):
        s = 1 if i < 3 else -1; a = np.radians(a) * s; o = V(np.sin(a), 0, np.cos(a)); S = c + o * V(.165, 0, .125) + V(0, sh, 0); E = c + o * .53 + V(0, sh + .20 + lift, 0); H = o * rr + V(0, .128 * G + .004, 0); arm(i, S, E, H, floor, about((0, 1, 0), a), G, -s)
    arm(6, c + V(.215, .110, .02), c + V(.47, -.07, .20), c + V(.40, .10, .54), ask, about((0, 1, 0), .25) @ about((1, 0, 0), -.25) @ about((0, 0, 1), np.pi * .92), 1.28, 1)
    arm(7, c + V(-.215, .110, .02), c + V(-.50, -.02, .22), c + V(-.150, .165, .335), hush, about((0, 0, 1), -.16) @ about((1, 0, 0), -np.pi / 2 + .05) @ about((0, 0, 1), .3), 1.28, -1); m.save()

# ---- Vertebrilho: seven doorways and one beam ------------------------------------------------------------
def vertebrilho():
    m = Machine("vertebrilho"); r = .36; f = lambda p: arch(X(p), Y(p), r); B = ((-.50, -.60, -.26), (.50, .78, .20)); T = lambda g, h=.0085, b=B: tile(g, *b, h)
    frame = T(lambda p: smax(np.abs(f(p) - .015 * (1 - (Z(p) / .10) ** 2)) - .052, np.abs(Z(p) + .10 * clip(Y(p), 0, 1)) - .085, .022)); inner = T(lambda p: both(np.abs(f(p) + .056) - .0060, np.abs(Z(p) + .10 * clip(Y(p), 0, 1)) - .016), .0070); lining = T(lambda p: both(np.abs(f(p) + .046) - .0085, np.abs(Z(p) + .10 * clip(Y(p), 0, 1)) - .062), .0075); seam = T(lambda p: both(np.abs(f(p) - .064) - .0080, np.abs(np.abs(Z(p) + .10 * clip(Y(p), 0, 1)) - .040) - .0055), .0065)
    fin = T(lambda p: smax(both(np.abs(X(p)) - .030 + .035 * clip(Y(p) - .36, 0, 1), np.hypot(Z(p) - .02, Y(p) - .30) - .36, .30 - np.hypot(Z(p) - .16, Y(p) - .56)), .36 - Y(p) , .012)); plate = T(lambda p: low(*[smax(np.abs(f(p) - .098) - .013, both(np.abs(Z(p) + .10 * clip(Y(p), 0, 1) + .01) - .066, np.abs(np.arctan2(np.abs(X(p)), Y(p)) - 1.12) - .42), .008)]))
    socket = T(lambda p: low(*[L(p - V(x, -.30, 0)) - .060 for x in (-r, r)]), .0080); bead = ball(.070, .0070); ring = tile(lambda p: both(np.abs(np.hypot(X(p), Y(p)) - .098) - .010, np.abs(Z(p)) - .014), (-.12, -.12, -.03), (.12, .12, .03), .0060); spoke = T(lambda p: both(low(*[cap(p, (0, 0, 0), (np.sin(a) * r, np.cos(a) * r, 0), .0085) for a in (0, 2.0, -2.0)]), .098 - L(p)), .0068)
    door = tile(lambda p: smax(smax(f(p) + .066, both(.006 - X(p), np.abs(Z(p) - .02 - .10 * clip(1 - (X(p) / .33) ** 2, 0, 1)) - .014), .006), -both(np.hypot(X(p) / .62, Y(p) + .06) - .080), .004), (-.01, -.50, -.02), (.34, .34, .16), .0066); back = tile(lambda p: smax(both(f(p) + .078, .014 - X(p), np.abs(Z(p) - .004 - .10 * clip(1 - (X(p) / .33) ** 2, 0, 1)) - .006), -both(np.hypot(X(p) / .62, Y(p) + .06) - .080), .004), (-.01, -.50, -.03), (.34, .34, .16), .0068); dline = tile(lambda p: both(np.abs(f(p) + .110) - .0055, .02 - X(p), np.abs(Z(p) - .02 - .10 * clip(1 - (X(p) / .33) ** 2, 0, 1)) - .0170), (-.01, -.50, -.02), (.34, .34, .16), .0060)
    S = (.86, 1., 1.0, .92, .80, .66, .52); z = 1.34; C = []
    for i, s in enumerate(S): C.append(V(.20 * np.sin(i * .95 + .4), 1.35 * r * s + .30 * s + .06, z)); z -= .47 * s + .06
    for i, (s, c) in enumerate(zip(S, C)):
        a, b = C[max(i - 1, 0)], C[min(i + 1, 6)]; d = a - b; M = about((0, 1, 0), float(np.arctan2(d[0], d[2]))); m.bone(f"seg_{i}", c); m.bone(f"bead_{i}", c)
        for look, g in (("shell", frame), ("night", lining), ("cyan", inner), ("line", seam), ("shell", fin), ("shell", plate), ("metal", socket), ("metal", spoke)): m.add(look, f"seg_{i}", put(g, c, M, s))
        m.add("light", f"bead_{i}", put(bead, c, M, s)); m.add("metal", f"seg_{i}", put(ring, c, M, s))
        for j, x in enumerate((1, -1)):
            H = c + M @ V(x * r, -.30, 0) * s; K = c + M @ V(x * (r + .27), -.06, .05) * s; F = c + M @ V(x * (r + .40), 0, .10) * s; F[1] = 0; k = i * 2 + j; m.limb(k, H, K, F); d = K - H; w, ln = spindle(float(L(d)), .030 * s, .046 * s, .030 * s); m.add("shell", f"hip_{k}", put(w, H, aim(d))); m.add("line", f"hip_{k}", put(ln, H, aim(d))); m.add("metal", f"knee_{k}", put(ball(.042), K, s=s)); d = F - K; l = float(L(d)); w, ln = spindle(l * .66, .030 * s, .048 * s, .020 * s); m.add("shell", f"knee_{k}", put(w, K, aim(d))); m.add("line", f"knee_{k}", put(ln, K, aim(d))); m.add("metal", f"knee_{k}", put(needle(l * .48, .021 * s), K + d * .52, aim(d)))
        if i == 0:
            for n, x in (("door_l", 1), ("door_r", -1)): p = c + M @ V(x * (r - .06), 0, .02) * s; m.bone(n, p); m.add("shell", n, put(door, c + M @ V(0, 0, .02) * s, M, (s * x, s, s))); m.add("night", n, put(back, c + M @ V(0, 0, .02) * s, M, (s * x, s, s))); m.add("line", n, put(dline, c + M @ V(0, 0, .02) * s, M, (s * x, s, s)))
        if i < 6: d = C[i + 1] - c; m.bone(f"beam_{i}", c); m.add("light", f"beam_{i}", put(rod(float(L(d)), .017), c, aim(d)))
    m.save()

# ---- Pendulume: the hour that comes down -----------------------------------------------------------------
def pendulume():
    m = Machine("pendulume"); c = V(0, 3.00, 0); m.bone("body", c); m.bone("ring", c + V(0, .30, 0)); m.bone("weight", c)
    B = ((-.40, -.30, -.40), (.40, .66, .40)); T = lambda g, h=.0085, b=B: tile(g, *b, h); az = np.radians((52, -52, 180)); lobes = lambda p: low(*[-np.cos(np.arctan2(X(p), Z(p)) - a) for a in az])
    crown = lambda p: smax(np.hypot(X(p), Z(p)) - soft(Y(p), (-.10, 0, .10, .18, .36, .56), (.15, .24, .27, .17, .055, .006)) * (.86 - .22 * lobes(p)), both(-.09 - Y(p), Y(p) - .55), .012) * .8
    m.add("shell", "body", put(T(crown), c)); m.add("line", "body", put(T(lambda p: both(np.abs(crown(p)) - .0040, low(np.abs(Y(p) - .055), np.abs(Y(p) - .20)) - .0060), .0066), c)); m.add("metal", "body", put(T(lambda p: low(both(np.hypot(X(p), Z(p)) - .13, np.abs(Y(p) + .12) - .045), L(p - V(0, -.17, 0)) - .075)), c)); m.add("light", "body", put(T(lambda p: low(both(np.abs(np.hypot(X(p), Z(p)) - .150) - .012, np.abs(Y(p) + .095) - .010), L(p - V(0, .57, 0)) - .036), .0070), c))
    # a halo of doorways, that turns like a dial
    N = 12; RB = ((-.76, -.12, -.76), (.76, .14, .76)); m.add("shell", "ring", put(tile(lambda p: smax(np.abs(np.hypot(X(p), Z(p)) - .62) - .030, np.abs(Y(p)) - .012, .006), *RB, .0105), c + V(0, .30, 0))); m.add("cyan", "ring", put(tile(lambda p: both(np.abs(np.hypot(X(p), Z(p)) - .588) - .007, np.abs(Y(p)) - .008), *RB, .0090), c + V(0, .30, 0)))
    gate = tile(lambda p: smax(np.abs(arch(X(p), Y(p) - .075, .050)) - .0100, np.abs(Z(p)) - .013, .004), (-.08, -.02, -.03), (.08, .16, .03), .0056); lamp = ball(.017, .0050)
    for k in range(N): a = k * TAU / N; o = V(np.sin(a), 0, np.cos(a)) * .62 + c + V(0, .30, 0); s = 1.5 if k % 3 == 0 else 1.; m.add("shell", "ring", put(gate, o, about((0, 1, 0), a), s)); m.add("light", "ring", put(lamp, o + V(0, .070 * s, 0), s=s))
    # the weight
    W = V(0, -1.62, 0); w = lambda p: smin(ell(p, (0, 0, 0), (.33, .36, .33)), cap(p, (0, .2, 0), (0, .62, 0), .15, .035), .14); cut = lambda p: arch(X(p), Y(p) + .01, .165); WB = ((-.42, -.72, -.42), (.42, .80, .42)); shell = lambda p: smax(smax(w(p), -both(cut(p), .12 - Z(p)), .010), -(np.abs(Y(p) + .185) - .010) - 9 * (w(p) < -.022), .004); U = lambda look, g, h=.0090: m.add(look, "weight", put(tile(g, *WB, h), c + W))
    U("shell", lambda p: both(shell(p), -.31 - Y(p))); U("line", lambda p: both(np.abs(w(p)) - .0050, np.abs(cut(p) - .030) - .0070, -Z(p)), .0070); U("cyan", lambda p: both(np.abs(w(p) + .010) - .008, np.abs(Y(p) + .185) - .008), .0070); U("night", lambda p: both(L(p) - .235), .010); U("light", lambda p: L(p - V(0, -.015, .185)) - .070); U("metal", lambda p: both(np.abs(L(p - V(0, -.015, .185)) - .098) - .012, np.abs(Z(p) - .205) - .016), .0076)
    U("metal", lambda p: low(np.hypot(X(p), Z(p)) - .115 * clip((Y(p) + .70) / .42, 0, 1) ** .8 + 9 * (Y(p) > -.29) + 9 * (Y(p) < -.70))); m.add("metal", "weight", put(rod(1.02, .022, .0070), c + W + V(0, .60, 0))); m.add("light", "weight", put(tile(lambda p: low(*[both(np.abs(np.hypot(X(p), Z(p)) - .034) - .009, np.abs(Y(p) - y) - .016) for y in (.75, .92, 1.09, 1.26)]), (-.06, .70, -.06), (.06, 1.32, .06), .0060), c + W))
    for i, a in enumerate(az):
        o = V(np.sin(a), 0, np.cos(a)); H = c + o * .17 + V(0, .02, 0); K = c + o * .92 + V(0, .62, 0); F = o * 1.34; m.limb(i, H, K, F); d = K - H; l = float(L(d)); M = aim(d, V(0, 1, 0)); g, ln = spindle(l, .050, .086, .046, .016, .0085); m.add("shell", f"hip_{i}", put(g, H, M)); m.add("line", f"hip_{i}", put(ln, H, M)); m.add("metal", f"hip_{i}", put(rod(l, .026, .0075), H, M)); m.add("metal", f"hip_{i}", put(ball(.075, .009), H))
        d = F - K; l = float(L(d)); M = aim(d, o); m.add("metal", f"knee_{i}", put(ball(.080, .009), K)); m.add("metal", f"knee_{i}", put(rod(l * .60, .021, .0075), K, M)); m.add("light", f"knee_{i}", put(rod(l * .20, .0245, .0075), K + d * .20, M)); g, ln = spindle(l * .52, .040, .105, .034, .022, .0095); m.add("shell", f"knee_{i}", put(g, K + d * .02, M)); m.add("line", f"knee_{i}", put(ln, K + d * .02, M)); g, ln = spindle(l * .30, .032, .058, .024, 0, .0085); m.add("shell", f"knee_{i}", put(g, K + d * .56, M)); m.add("line", f"knee_{i}", put(ln, K + d * .56, M)); m.add("metal", f"knee_{i}", put(needle(l * .18, .026, .0070), K + d * .82, M))
        g, ln = spindle(.62, .040, .070, .004, .018, .0085); m.add("shell", f"knee_{i}", put(g, K, aim(-d + o * .6, o))); m.add("line", f"knee_{i}", put(ln, K, aim(-d + o * .6, o)))
    m.save()

ALL = {f.__name__: f for f in (ovigia, maoquina, vertebrilho, pendulume)}
if __name__ == "__main__":
    for n in sys.argv[1:] or ALL: ALL[n]()
