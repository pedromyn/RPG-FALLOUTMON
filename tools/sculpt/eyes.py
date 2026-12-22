"""Draws an eye with a shape, a pupil and lashes of its own: thick pointed ink, an iris in two flat tones, a big light above and a small one below.

Only the monsters in STYLES use it; everyone else keeps the plain eyes of face.py.
`styled(name, look)` puts the style into the face description that face.py paints.
"""
import numpy as np
from PIL import Image, ImageDraw

# The outline of an eye: points as (u, v), with u from the nose (-1) to the temple (1) and v up. A third value marks a sharp corner.
SHAPES = {
    "round": [(0, 1), (.71, .71), (1, 0), (.71, -.71), (0, -1), (-.71, -.71), (-1, 0), (-.71, .71)],
    "fierce": [(-1.05, -.42, 1), (-.40, .22), (.36, .62), (1.12, .86, 1), (1.0, .06), (.56, -.62), (-.10, -.84), (-.70, -.72)],
}
# eye: centre and half size in the head's own units, only where it differs from the sculpting script. iris: upper tone, lower tone.
# lash: (where it starts u, v; how far it reaches du, dv; width). lights: "round", "drop" or "slab".
# swirl: no iris, only a line that winds to the middle. sides: the size of the eye at the viewer's left and right.
STYLES = {
    "bellopus": dict(eye=(.098, .748, .062, .066), shape="round", swirl=(150, 34, 84), sides=(1.22, .92), lash=[]),
    "beakerbill": dict(eye=(.108, 1.062, .050, .050), shape="round", iris=((36, 120, 60), (190, 255, 90)), small=.62, sides=(.98, 1.22), pupil="round", lash=[], lights="round"),
    "boilpup": dict(eye=(.104, .890, .045, .054), shape="fierce", iris=((206, 66, 24), (255, 196, 66)), pupil="gauge", lash=[(1.04, .80, .28, .26, .24)], lights="slab", size=1.06),
}

def styled(name, look):
    s = STYLES.get(name)
    if not s: return look
    new = {**look, "style": s, "lid": None, "lash": None}
    if "eye" in s: new["eye"] = s["eye"]
    if "brow" in s: new["brow"] = s["brow"]
    return new

def outline(points, n=14):
    """A closed curve through the points that stays sharp at the marked corners."""
    P = [np.array(p[:2], float) for p in points]; sharp = [len(p) > 2 for p in points]; N = len(P); out = []
    for i in range(N):
        a, b, c, d = P[i - 1], P[i], P[(i + 1) % N], P[(i + 2) % N]
        if sharp[i]: a = 2 * b - c
        if sharp[(i + 1) % N]: d = 2 * c - b
        for t in np.arange(n) / n: out.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - 3 * c + d - a) * t ** 3))
    return np.array(out)
def oval(cx, cy, rx, ry, n=48): t = np.linspace(0, 2 * np.pi, n, endpoint=False); return np.column_stack([cx + rx * np.cos(t), cy + ry * np.sin(t)])

def pupil(kind):
    """Dark shapes in the iris's own units, and shapes cut out of them again."""
    t = np.linspace(0, 2 * np.pi, 96, endpoint=False); R = lambda r: np.column_stack([r * np.cos(t), r * np.sin(t)])
    if kind == "gauge": return [R(.52)], [np.array([(-.07, -.06), (.05, -.10), (.26, .34)])]
    return [R(.50)], []

def draw(im, P, u, m, kind, s):
    """One eye onto the picture. P turns head units into pixels, m is -1 or 1 for the side, u is pixels for one unit."""
    st = s["style"]; cx0, cy, rx, ry = s["eye"]; z = st.get("size", 1.); rx, ry = rx * z, ry * z; cx = m * cx0; k_ = st.get("sides", (1, 1))[m > 0]; rx, ry = rx * k_, ry * k_; ink = (*s["ink"], 255)
    px = lambda q: [P(cx + m * a * rx, cy + b * ry) for a, b in q]          # turned with the side
    d = ImageDraw.Draw(im); shape = outline(SHAPES[st["shape"]])
    def lash(a, b, da, db, w):                                              # a thorn, bent a little upwards
        o, t = np.array((a, b), float), np.array((da, db), float) * 1.35; n = np.array((-t[1] * ry / rx, t[0] * rx / ry)); n *= w * .62 / max(np.linalg.norm(n), 1e-6); k = np.linspace(0, 1, 9)[:, None]
        c = o + t * (k * 1.25 - .25) + np.array((0, .10)) * k * k; d.polygon(px(np.concatenate([c + n * (1 - k), (c - n * (1 - k))[::-1]])), fill=ink)
    if kind != "open":                                                      # shut: one tapering stroke with the same lashes
        k = np.linspace(-1, 1, 33); up = kind == "happy"; mid = (.46 if up else -.34) * (1 - k * k) - (.10 if up else -.06); w = (.115 + .06 * k) * (1 - np.abs(k) ** 6 * .8) * (1.1 if up else 1.)
        d.polygon(px(np.concatenate([np.column_stack([k, mid + w]), np.column_stack([k, mid - w])[::-1]])), fill=ink)
        for i in range(min(2, sum(l[0] > .4 for l in st["lash"]))): lash(.86 - .22 * i, float(np.interp(.86 - .22 * i, k, mid)), .34 - .10 * i, (.16 + .16 * i) * (1 if up else -1), .22)
        return
    for l in st["lash"]: lash(*l)
    if st.get("drip"): 
        for a, l in ((-.34, .62), (.22, .86)): d.polygon(px(outline([(a - .07, -.6), (a + .07, -.6), (a + .09, -.8 - l), (a, -.95 - l), (a - .09, -.8 - l)], 6)), fill=(*st["drip"], 255))
    T = .17; thick = shape * (1 + T * .75) + np.column_stack([np.zeros(len(shape)), T * np.clip(shape[:, 1], 0, 1)]); d.polygon(px(thick), fill=ink)
    inside = Image.new("L", im.size); ImageDraw.Draw(inside).polygon(px(shape * .97), fill=255)
    eye = Image.new("RGBA", im.size, (*st.get("white", (255, 252, 246)), 255)); g = ImageDraw.Draw(eye)
    if st.get("swirl"):
        a = np.linspace(0, 2 * np.pi * 2.6, 200); r = .06 + .80 * a / a[-1]; c = np.column_stack([r * np.cos(a + 1), r * np.sin(a + 1)]); n = np.column_stack([np.cos(a + 1), np.sin(a + 1)]) * (.055 + .045 * a / a[-1])[:, None]; g.polygon(px(np.concatenate([c + n, (c - n)[::-1]])), fill=st["swirl"]); im.paste(eye, (0, 0), inside); return
    # the iris leans a little towards the nose, so that both eyes look at the same thing
    lo, hi = shape[:, 1].min(), shape[:, 1].max(); ax = .78; ay = min(.92, .54 * (hi - lo) + .06); ax, ay = ax * st.get('small', 1), ay * st.get('small', 1); ox, oy = -.10, (lo + hi) / 2 - .02; asp = ax * rx / (ay * ry)
    if asp > 1.15: ax = 1.15 * ay * ry / rx
    I = lambda q: px(np.asarray(q) * (ax, ay) + (ox, oy)); W = lambda q: [P(cx + (m * ox + a * ax) * rx, cy + (oy + b * ay) * ry) for a, b in q]      # W does not turn: the light comes from one side
    top, low = st["iris"]; edge = tuple(int(c * .42) for c in top)
    g.polygon(I(oval(0, 0, 1.0, 1.0)), fill=edge); g.polygon(I(oval(0, 0, .91, .91)), fill=low)
    ring = Image.new("L", im.size); r = ImageDraw.Draw(ring); r.polygon(I(oval(0, 0, .91, .91)), fill=255); r.polygon(I(oval(.10, -.98, 1.16, 1.06)), fill=0); eye.paste((*top, 255), (0, 0), ring)
    if st.get("rim"): r = Image.new("L", im.size); q = ImageDraw.Draw(r); q.polygon(I(oval(0, 0, .91, .91)), fill=255); q.polygon(I(oval(0, 0, .74, .74)), fill=0); eye.paste((*st["rim"], 255), (0, 0), r)
    g = ImageDraw.Draw(eye); dark = tuple(int(c * .16) for c in top) if st.get("white") is None else tuple(int(c * .22) for c in top); solid, holes = pupil(st.get("pupil", "round")); hole = low
    g.polygon(I(solid[0]), fill=dark)
    for h in holes: g.polygon(I(h), fill=hole)
    for q in solid[1:]: g.polygon(I(q), fill=dark)
    # shadow of the upper lid
    if st.get("white") is None: sh = Image.new("RGBA", im.size); ImageDraw.Draw(sh).polygon(px(shape * .97), fill=(70, 50, 110, 80)); ImageDraw.Draw(sh).polygon(px(shape * (1.02, .97) - (0, .20)), fill=(0, 0, 0, 0)); eye.alpha_composite(sh); g = ImageDraw.Draw(eye)
    white = (255, 255, 255); L_ = st["lights"]
    if L_ == "round": g.polygon(W(oval(-.34, .46, .34, .38)), fill=white); g.polygon(W(oval(.36, -.52, .19, .21)), fill=white)
    elif L_ == "slab": g.polygon(W(outline([(-.52, .40, 1), (.02, .50, 1), (-.04, -.02, 1), (-.38, -.08, 1)])), fill=white); g.polygon(W(oval(.36, -.48, .17, .18)), fill=white)
    im.paste(eye, (0, 0), inside)
