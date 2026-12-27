"""What the final bosses share: feathers and wings, hands, heads of beasts alive or dead, and galaxies."""
from aspect import *

def frame(d, up=(0, 1, 0)):
    """The side, the top and the front of a thing that looks along d, as columns."""
    d = unit(*d); u = V(*up); u = unit(*(u - d * (u @ d))); return np.stack([np.cross(u, d), u, d], 1)
def blade(m, part, c, d, n, l, w, bend=.1, seg=6, rib=None, tip=None, blunt=.75):
    """A leaf, a petal or a feather of flat faces from c towards d, with its upper side towards n. Its last third may have a colour of its own."""
    d = unit(*d); n = V(*n); n = unit(*(n - d * (n @ d))); s = np.cross(n, d); c = V(*c); rows = []
    for i in range(seg + 1): t = i / seg; b = c + d * l * t + n * bend * l * (np.sin(t * np.pi * .85) - .9 * t * t); h = w * np.sin(np.pi * min(1, t * .95 + .05)) ** blunt * (1 - .2 * t); rows.append((b - s * h + n * .16 * h, b, b + s * h + n * .16 * h))
    for i, (r0, r1) in enumerate(zip(rows, rows[1:])):
        for j in (0, 1):
            for f in (1, -1): m.face(tip if tip and i >= seg * .62 else part, *[q + n * .010 * f for q in (r0[j], r0[j + 1], r1[j + 1], r1[j])], out=n * f)
    if rib: m.tube(rib, [r[1] + n * .02 for r in rows[:-1]], np.linspace(w * .10, w * .03, seg), 3)
def along(P, t):
    """The point and the direction at t (0 to 1) of a smooth line through P."""
    P = [V(*p) for p in P]; u = np.clip(t, 0, 1) * (len(P) - 1); i = min(int(u), len(P) - 2); f = u - i; g = lambda j: P[j] if 0 <= j < len(P) else (2 * P[0] - P[1] if j < 0 else 2 * P[-1] - P[-2]); a, b, c, d = g(i - 1), g(i), g(i + 1), g(i + 2)
    p = .5 * (2 * b + (c - a) * f + (2 * a - 5 * b + 4 * c - d) * f * f + (3 * b - a - 3 * c + d) * f ** 3); v = .5 * ((c - a) + 2 * (2 * a - 5 * b + 4 * c - d) * f + 3 * (3 * b - a - 3 * c + d) * f * f); return p, unit(*v)
def wing(a, names, up, P, feather, tip, rib, count, lengths, face_n, spread, w, both_sides=False, rows=((1., 1., 0.), (.62, .9, .10), (.34, .85, .19)), bare=lambda k, i: False):
    """Rows of long feathers on a bent arm. Where bare(row, feather) says so, only the quill is left."""
    fw = a.limb(names, up, [P[0], P[len(P) // 2], P[-1]]); n = V(*face_n); m = a.faces(fw); m.tube(feather, [along(P, t)[0] for t in np.linspace(0, 1, 14)], np.linspace(.26, .07, 14), 8)
    for k, (rl, rw, lift) in enumerate(rows):
        N = max(4, int(count * (1 - .15 * k)))
        for i in range(N):
            t = (i + .5) / N; p, d = along(P, t); l = np.interp(t, np.linspace(0, 1, len(lengths)), lengths) * rl * (1 + .05 * np.sin(i * 2.7)); g = np.interp(t, [0, 1], spread)
            if bare(k, i): m.tube(rib, [p, p + unit(*(unit(*np.cross(d, n)) * np.cos(g) + d * np.sin(g))) * l * .8], [.035, .006], 4); continue
            for sg in ((1, -1) if both_sides else (1,)): x = unit(*np.cross(d, n)) * sg; nn = unit(*np.cross(x, d)) * sg; e = unit(*(x * np.cos(g) + d * np.sin(g))); blade(m, feather if k < 2 else rib, p + nn * lift - e * .1, e, nn, l, w * rw * (.75 + .1 * l), .10, 6, "gold" if k == 0 and i % 2 == 0 else None, tip if k < 2 else None)
def hand_of(W, d, up, k, curl, thin=1.):
    """A hand at the wrist W whose fingers point along d. Returns its distances and its box."""
    W = V(*W); M = frame(d, up); o = lambda x, y, z: W + M @ V(x, y, z) * k; into = lambda p: (p - W) @ M / k
    F = [([o(x, .02, .80), o(x * 1.25, .06 - .1 * curl, 1.20), o(x * 1.45, -.42 * curl, 1.58), o(x * 1.5, -.05 - .95 * curl, 1.82)], .105 * thin) for x in (-.32, -.11, .12, .33)] + [([o(-.30, -.02, .25), o(-.66, -.06, .52), o(-.78, -.12 - .2 * curl, .92)], .11 * thin)]
    def f(p): q = into(p); a = smin(ell(q, (0, 0, .48), (.40 * (.6 + .4 * thin), .17 * thin, .46)), cap(q, (0, .02, -.55), (0, .02, .25), .20 * thin, .24 * thin), .15) * k; return smin(a, least(*[rope(p, [at(c) for c in P], list(np.linspace(r, r * .5, len(P)) * k), .03, 6) for P, r in F]), .06 * k)
    return f, around([o(x, y, z) for x in (-.9, .9) for y in (-1.1, .4) for z in (-.8, 1.9)], .08)

KIND = dict(                                          # skull, muzzle from and to with its radii, eye with its radius
 stag=((.36, .37, .44), (0, -.05, .25), (0, -.24, 1.08), .27, .145, (.27, .08, .26), .095),
 bird=((.40, .40, .46), (0, -.04, .30), (0, -.10, .55), .26, .20, (.31, .07, .20), .125),
 hare=((.40, .40, .46), (0, -.10, .25), (0, -.18, .58), .27, .19, (.30, .06, .22), .125),
 fish=((.44, .52, .70), (0, -.08, .30), (0, -.12, .90), .40, .26, (.38, .12, .36), .13))
def beast(a, name, up, kind, c, d, k, dead, parts, h=.026):
    """A head at c that looks along d. `parts` names skin, eye, dark and light; a dead one is only its skull."""
    skin, eye, dark, light = parts; M = frame(d); C = V(*c); o = lambda x, y, z: C + M @ V(x, y, z) * k; into = lambda p: (p - C) @ M / k; R, m0, m1, r0, r1, E, er = KIND[kind]; a.bone(name, up, C); m = a.faces(name)
    base = lambda q: smin(ell(q, (0, 0, 0), R), cap(q, m0, m1, r0, r1), .10)
    if dead: g = lambda q: smax(smax(smin(base(q) + .035, ell(sx(q), (E[0] * .86, E[1] - .16, E[2] + .10), (.12, .07, .20)), .05), -(L(sx(q) - V(E[0] + .06, E[1], E[2] + .05)) - er * 1.75), .03), -ell(sx(q), (.05, m1[1] + r1 * .75, m1[2] - .02), (.05, .10, .16)), .02)
    else: g = lambda q: base(q) - fur(turn_(q[..., [0, 2, 1]], 0, 0, .5), -q[..., 2], .16, .26, .035) * ss(.35, -.05, q[..., 2])
    box = around([o(x, y, z) for x in (-.6, .6) for y in (-.7, .7) for z in (-.8, 1.35)], .1); a.shape(skin, lambda p: g(into(p)) * k, *box, h * k, name, .45)
    for s in (-1, 1):
        e = (s * (E[0] + (-.05 if dead else 0)), E[1], E[2] + .03); orb(m, eye if not dead else dark, o(*e), er * k * (1. if not dead else 1.45), 12)
        if dead: orb(m, eye, o(e[0] * 1.10, e[1], e[2] + .04), er * k * .42, 8)
        else: q = o(s * (E[0] + er * .72), E[1], E[2] + .03 + er * .45); orb(m, dark, q, er * k * .55, 8)
        if kind == "hare":
            for i in range(1): b = o(s * .17, .34, -.10); t = M @ V(s * .22, 1., -.35); blade(m, skin, b, t, M @ V(s * .3, 0, 1), 1.25 * k, .17 * k, .06, 6, light) if not dead else m.tube(skin, [b - t * .1 * k, b + t * .25 * k], [.09 * k, .02 * k], 5)
        if kind == "stag" and not dead: blade(m, skin, o(s * .28, .18, -.12), M @ V(s * 1., .25, -.25), M @ V(0, .3, 1), .55 * k, .15 * k, .05, 5)
    if kind == "bird":
        for s, y0, l in ((1, .06, 1.25), (-1, -.14, 1.0)): crystal(m, (light, light), [o(0, y0, .40), o(0, y0 + .06 * s, .40 + l * .5), o(0, y0 - .16 * (s > 0), .40 + l)], [.20 * k if s > 0 else .14 * k, .13 * k if s > 0 else .09 * k, 0], 6)
    if dead and kind != "bird":
        for i in range(7):
            for s in (-1, 1): z = m0[2] + .25 + (m1[2] - m0[2] - .15) * i / 6; r = np.interp(i / 6, [0, 1], [r0, r1]); y = np.interp(i / 6, [0, 1], [m0[1], m1[1]]); crystal(m, (light, light), [o(s * r * .62, y - r * .70, z), o(s * r * .62, y - r * .70 - .13, z)], [.035 * k, 0], 4)
    return o, M
def galaxy(m, c, n, r, arms, core, star, rng, turn=1., many=3):
    """A spiral of flat ribbons with a bright heart, and dust along its arms."""
    c = V(*c); M = frame(n, (0, 1, 0) if abs(unit(*n)[1]) < .9 else (0, 0, 1)); at_ = lambda t, q, z=0.: c + M @ V(q * np.cos(t), q * np.sin(t), z) * r; orb(m, core, c, r * .13, 12)
    for a_ in range(many):
        for j, (part, w, dz) in enumerate(((arms[0], 1., 0), (arms[1], .52, .008))):
            T = np.linspace(0, 1, 26); t0 = a_ * 2 * np.pi / many; q = .10 + .90 * T ** 1.15; an = t0 + turn * 4.4 * T ** .75; wd = w * .115 * np.sin(np.pi * np.clip(T * .93 + .07, 0, 1)) ** .7
            for i in range(25):
                f0 = [at_(an[i], q[i] - wd[i], dz), at_(an[i], q[i] + wd[i], dz), at_(an[i + 1], q[i + 1] + wd[i + 1], dz), at_(an[i + 1], q[i + 1] - wd[i + 1], dz)]
                for s in (1, -1): m.face(part, *[p + M[:, 2] * .006 * r * s * (1 + 2 * j) for p in f0], out=M[:, 2] * s)
        for i in range(16): t = rng.random(); orb(m, star, at_(t0 + turn * 4.4 * t ** .75 + rng.normal(0, .16), .10 + .9 * t ** 1.15, rng.normal(0, .02)), r * rng.uniform(.006, .017), 5)
