"""Draws the characters' eyes. Every character has a shape, a pupil and lashes of its own; STYLES lists them.
What they share: a thick ink line with pointed corners, an iris in two flat tones, a big light above and a small one below.

`styled(name, look)` puts a character's eyes into the face description that face.py paints.
Usage: python tools/sculpt/eyes.py [name ...]      paints the face sheets and people's eyes again without sculpting anything
"""
import pathlib, sys
import numpy as np
from PIL import Image, ImageDraw

OUT = pathlib.Path(__file__).resolve().parents[2] / "godot/showcase"

# The outline of an eye: points as (u, v), with u from the nose (-1) to the temple (1) and v up. A third value marks a sharp corner.
SHAPES = {
    "round": [(0, 1), (.71, .72), (1, 0), (.71, -.72), (0, -1), (-.71, -.72), (-1, 0), (-.71, .72)],
    "tall": [(-.05, 1), (.66, .74), (.96, .08), (.80, -.62, 1), (.05, -1, 1), (-.80, -.55, 1), (-.92, .10), (-.64, .74)],
    "leaf": [(-1, -.62, 1), (-.86, .10), (-.36, .80), (.30, .96), (1, .62, 1), (.94, -.10), (.46, -.82), (-.26, -.94)],
    "almond": [(-1, -.30, 1), (-.62, .52), (.06, .90), (.68, .74), (1.05, .20, 1), (.74, -.50), (.10, -.88), (-.60, -.74)],
    "fierce": [(-1.05, -.42, 1), (-.40, .22), (.36, .62), (1.12, .86, 1), (1.0, .06), (.56, -.62), (-.10, -.84), (-.70, -.72)],
    "blade": [(-1.1, -.50, 1), (-.30, .12), (.50, .46), (1.25, .78, 1), (1.0, .02), (.50, -.52), (-.15, -.70), (-.75, -.66)],
    "sleepy": [(-1, .08, 1), (-.40, .36), (.30, .38), (1.06, .16, 1), (.82, -.50), (.20, -.88), (-.44, -.84), (-.88, -.40)],
    "gentle": [(-.96, .18), (-.50, .82), (.12, .96), (.72, .66), (1.08, -.12, 1), (.62, -.76), (0, -.92), (-.68, -.70)],
    "boxy": [(-1, .22, 1), (-.46, .84), (.20, 1), (.82, .70), (.96, -.10), (.86, -.84, 1), (.10, -.80), (-.60, -.78, 1)],
    "drop": [(0, 1.12, 1), (.58, .62), (.96, -.10), (.70, -.78), (0, -1), (-.70, -.78), (-.96, -.10), (-.58, .62)],
}
# eye: centre and half size in the head's own units, only where it differs from the sculpting script. iris: upper tone, lower tone.
# lash: (where it starts u, v; how far it reaches du, dv; width). lights: "round", "drop" or "slab".
STYLES = {
    "kilnip": dict(eye=(.138, .690, .068, .086), shape="tall", iris=((196, 48, 28), (255, 178, 44)), pupil="flame", lash=[(.84, .52, .42, .30, .34), (.95, .10, .40, .06, .28)], lights="round"),
    "filamoth": dict(eye=(.118, .912, .066, .080), shape="round", iris=((34, 74, 190), (80, 220, 246)), pupil="bolt", lash=[(.45, .88, .20, .52, .24), (.92, .40, .44, .22, .26), (.92, -.38, .34, -.20, .22), (.25, -.98, .06, -.34, .20)], lights="round"),
    "bottlenewt": dict(eye=(.176, .642, .064, .072), shape="gentle", iris=((18, 104, 150), (96, 232, 206)), pupil="drop", lash=[(1.0, -.10, .30, -.22, .24)], lights="round"),
    "sodger": dict(eye=(.128, .708, .062, .060), shape="sleepy", iris=((96, 128, 28), (206, 226, 74)), pupil="round", lash=[(.98, .16, .34, .06, .28)], lights="slab", size=1.16),
    "tinhorn": dict(eye=(.122, .792, .066, .072), shape="fierce", iris=((196, 34, 48), (255, 150, 50)), pupil="cog", lash=[(1.04, .78, .30, .20, .26)], lights="slab", size=1.10),
    "brollibat": dict(eye=(.112, .815, .066, .080), shape="leaf", iris=((16, 128, 144), (92, 226, 226)), pupil="moon", lash=[(.96, .60, .36, .26, .26), (.98, .20, .34, .06, .24)], lights="round"),
    "cobblekit": dict(eye=(.132, .680, .062, .070), shape="almond", iris=((52, 142, 74), (190, 236, 96)), pupil="slit", lash=[(1.0, .24, .32, .20, .26), (-.96, -.30, -.22, -.16, .20)], lights="round"),
    "lamperon": dict(eye=(.072, 1.925, .037, .044), shape="almond", iris=((226, 126, 20), (255, 224, 92)), pupil="star", lash=[(.62, .78, .24, .56, .24), (.98, .24, .52, .24, .26)], lights="round"),
    "basinback": dict(eye=(.110, .532, .050, .050), shape="sleepy", iris=((44, 122, 138), (150, 228, 204)), pupil="ripple", lash=[(.98, .14, .28, -.08, .24)], lights="round", size=1.16),
    "letterbill": dict(eye=(.108, 1.052, .050, .060), shape="round", iris=((28, 92, 178), (100, 202, 252)), pupil="round", lash=[(.90, .44, .42, .30, .28)], lights="round", rim=(255, 206, 92)),
    "bellopus": dict(eye=(.094, .742, .064, .074), shape="gentle", iris=((206, 104, 22), (255, 214, 96)), pupil="wave", lash=[(-.84, .52, -.20, .22, .20), (.98, -.12, .30, -.18, .22)], lights="round"),
    "boilpup": dict(eye=(.104, .890, .045, .054), shape="fierce", iris=((206, 66, 24), (255, 196, 66)), pupil="gauge", lash=[(1.04, .80, .28, .26, .24)], lights="slab", size=1.06),
    "terracoil": dict(eye=(.086, .582, .050, .060), shape="drop", iris=((44, 136, 60), (196, 236, 92)), pupil="spiral", lash=[(.80, .34, .40, .26, .24), (.92, .02, .38, .04, .22)], lights="round"),
    "flukejaw": dict(eye=(.196, .858, .058, .054), shape="blade", iris=((176, 26, 30), (255, 146, 40)), pupil="slit", lash=[(-.98, -.48, -.26, -.18, .22)], lights="slab", size=.92, brow=None),
    "tinhorn_ruined": dict(eye=(.122, .792, .068, .070), shape="blade", white=(44, 10, 14), iris=((255, 70, 10), (255, 220, 70)), pupil="cog", lash=[(1.10, .76, .32, .26, .26), (.55, -.60, .10, -.34, .20)], lights=None, size=1.05),
    "sodger_ruined": dict(eye=(.128, .708, .064, .060), shape="fierce", white=(6, 22, 34), iris=((20, 150, 176), (120, 255, 236)), pupil="ring", lash=[(1.04, .76, .28, .10, .24), (-.30, -.80, -.05, -.50, .18), (.25, -.78, .02, -.70, .18)], lights=None, size=1.05, drip=(88, 240, 224)),
    "cobblekit_ruined": dict(eye=(.132, .680, .062, .070), shape="fierce", white=(28, 16, 48), iris=((146, 60, 255), (255, 236, 90)), pupil="bolt", lash=[(1.06, .80, .30, .26, .24), (.98, .10, .34, -.04, .22)], lights=None, size=1.12),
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
    if kind == "slit": k = np.linspace(-1, 1, 24); w = .27 * (1 - np.abs(k) ** 2.2); return [np.concatenate([np.column_stack([w, k * .88]), np.column_stack([-w, k * .88])[::-1]])], []
    if kind == "bolt": return [np.array([(.20, .80), (-.50, -.10), (-.08, -.10), (-.24, -.80), (.50, .16), (.08, .16)])], []
    if kind == "flame": return [outline([(.06, .86, 1), (.20, .30), (.48, -.14), (.32, -.60), (0, -.70), (-.32, -.60), (-.48, -.16), (-.26, .16)])], [outline([(.02, .06, 1), (.18, -.26), (0, -.52), (-.18, -.26)])]
    if kind == "drop": return [outline([(0, .84, 1), (.30, .22), (.46, -.22), (0, -.68), (-.46, -.22), (-.30, .22)])], []
    if kind == "star": return [R(.20 + .62 * np.abs(np.cos(2 * t)) ** 5)], [R(.13)]
    if kind == "cog": return [R(.46 + .13 * np.clip(np.cos(8 * t) * 3, -1, 1))], [R(.17)]
    if kind == "moon": return [R(.58)], [oval(.26, .16, .44, .44)]
    if kind == "wave": k = np.linspace(-1, 1, 40); y = -.16 * np.cos(k * np.pi) - .02; w = .26 * (1 - .45 * np.abs(k)); return [np.concatenate([np.column_stack([k * .66, y + w]), np.column_stack([k * .66, y - w])[::-1]])], []
    if kind == "ripple": return [R(.66), R(.30)], [R(.52)]      # drawn in turn: ring, hole, dot
    if kind == "ring": return [R(.62)], [R(.36)]
    if kind == "gauge": return [R(.52)], [np.array([(-.07, -.06), (.05, -.10), (.26, .34)])]
    if kind == "gem": return [np.array([(0, .52), (.36, .0), (0, -.52), (-.36, .0)])], []
    if kind == "flower": return [R(.42 + .14 * np.cos(5 * t - np.pi / 2))], [R(.12)]
    if kind == "spiral":
        a = np.linspace(0, 2 * np.pi * 2.1, 120); r = .06 + .60 * a / a[-1]; w = .085; c = np.column_stack([r * np.cos(a), r * np.sin(a)]); n = np.column_stack([np.cos(a), np.sin(a)]) * w; return [np.concatenate([c + n, (c - n)[::-1]])], []
    return [R(.50)], []

def draw(im, P, u, m, kind, s):
    """One eye onto the picture. P turns head units into pixels, m is -1 or 1 for the side, u is pixels for one unit."""
    st = s["style"]; cx0, cy, rx, ry = s["eye"]; z = st.get("size", 1.); rx, ry = rx * z, ry * z; cx = m * cx0; ink = (*s["ink"], 255)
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
    # the iris leans a little towards the nose, so that both eyes look at the same thing
    lo, hi = shape[:, 1].min(), shape[:, 1].max(); ax = .78; ay = min(.92, .54 * (hi - lo) + .06); ox, oy = -.10, (lo + hi) / 2 - .02; asp = ax * rx / (ay * ry)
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

# People: the head and its eye openings come from the VRoid sample; the iris, the lights and both lash strips are drawn here.
# thorns: (place from the nose 0 to the temple 1, length, lean outwards). line: thickness of the upper lid at the nose and at the temple.
PEOPLE = {
    "hero": dict(iris=((14, 112, 74), (120, 240, 130)), pupil="gem", ink=(36, 22, 44), line=(.10, .26), thorns=[(.93, .34, .10), (.80, .26, .07)], lights="round", mark=(34, 150, 96)),
    "rook": dict(iris=((168, 62, 14), (255, 206, 70)), pupil="slit", ink=(30, 24, 30), line=(.15, .30), thorns=[(.95, .24, .12)], lights="slab", mark=None),
    "olla": dict(iris=((150, 66, 22), (255, 190, 92)), pupil="flower", ink=(74, 34, 24), line=(.10, .24), thorns=[(.95, .34, .08), (.82, .30, .05), (.68, .20, .03)], lights="round", mark=None),
    "tamsin": dict(iris=((24, 124, 58), (196, 248, 92)), pupil="star", ink=(58, 28, 20), line=(.10, .28), thorns=[(.96, .40, .10), (.82, .30, .06), (.20, .16, -.02)], lights="round", mark=(255, 214, 90)),
    "wenna": dict(iris=((40, 74, 188), (132, 232, 255)), pupil="ripple", ink=(40, 36, 78), line=(.09, .22), thorns=[(.95, .38, .09), (.83, .34, .07), (.71, .28, .05), (.59, .20, .03)], lights="round", mark=(178, 150, 255)),
}
def person(who):
    """Three pictures: <who>_iris.png with the lights in it, <who>_line.png around the eye and <who>_lash.png with the thorns."""
    st = PEOPLE[who]; k = 2; W, H = 1024 * k, 512 * k; im = Image.new("RGBA", (W, H), (*st["iris"][0], 0)); d = ImageDraw.Draw(im); top, low = st["iris"]
    for cx in (.2475, .7525):
        m = 1 if cx < .5 else -1; I = lambda q, m=m: [((cx + a * .1335) * W, (.497 - b * .292) * H) for a, b in np.asarray(q)]      # the same way round in both eyes
        d.polygon(I(oval(0, 0, 1, 1)), fill=tuple(int(c * .36) for c in top)); d.polygon(I(oval(0, 0, .89, .91)), fill=low)
        half = Image.new("L", im.size); g = ImageDraw.Draw(half); g.polygon(I(oval(0, 0, .89, .91)), fill=255); g.polygon(I(oval(.06, -.98, 1.2, 1.08)), fill=0); im.paste((*top, 255), (0, 0), half); d = ImageDraw.Draw(im)
        solid, holes = pupil(st["pupil"]); dark = tuple(int(c * .16) for c in top); d.polygon(I(solid[0]), fill=dark)
        for h in holes: d.polygon(I(h), fill=low)
        for q in solid[1:]: d.polygon(I(q), fill=dark)
        if st["mark"]: d.polygon(I(outline([(-.52, -.40, 1), (0, -.66), (.52, -.40, 1), (0, -.80)])), fill=st["mark"])
        if st["lights"] == "round": d.polygon(I(oval(-.38, .30, .25, .25)), fill="white"); d.polygon(I(oval(.38, -.42, .15, .15)), fill="white")
        else: d.polygon(I([(-.60, .44), (-.10, .52), (-.18, .10), (-.50, .06)]), fill="white"); d.polygon(I(oval(.36, -.40, .13, .13)), fill="white")
    im.resize((1024, 512), Image.LANCZOS).save(OUT / f"{who}_iris.png")
    # the strips: u runs from the temple (0) to the nose (.5) and back, the rim of the lid lies at v = .47
    W, H = 1024 * k, 256 * k; ink = (*st["ink"], 255); u = lambda t, side: (.5 - .435 * t - .045 if not side else .5 + .435 * t + .045) * W
    line, lash = (Image.new("RGBA", (W, H), (*st["ink"], 0)) for _ in "ab"); a, b = st["line"]; t = np.linspace(0, 1, 60); g, l = ImageDraw.Draw(line), ImageDraw.Draw(lash)
    for side in (0, 1):
        th = (a + (b - a) * (t / .8) ** 1.5) * np.clip(t * 9, .25, 1) * np.clip((.94 - t) / .20, 0, 1) ** .9; foot = np.where(t > .76, .50 - (t - .76) * 1.0, .50)      # past the corner of the eye it runs out in a point
        g.polygon([(u(x, side), (f - y) * H) for x, y, f in zip(t, th, foot)] + [(u(x, side), f * H) for x, f in zip(t[::-1], foot[::-1])], fill=ink)
        q = np.linspace(.30, .74, 30); low_ = .075 * np.sin((q - .30) / .44 * np.pi) ** .6; g.polygon([(u(x, side), .485 * H) for x in q] + [(u(x, side), (.495 + y) * H) for x, y in zip(q[::-1], low_[::-1])], fill=ink)
        for x, long, lean in st["thorns"]:
            x *= .92; y = float(np.interp(x, t, th)); w = .052; l.polygon([(u(x - w, side), .46 * H), (u(x - w * .7, side), (.49 - y * .9) * H), (u(x + lean * .4, side), max(.03, .44 - y - long) * H), (u(x + w * .9, side), (.47 - y * .7) * H), (u(x + w, side), .44 * H)], fill=ink)
    for n, i in (("line", line), ("lash", lash)): i.resize((1024, 256), Image.LANCZOS).save(OUT / f"{who}_{n}.png")

def looks():
    """Every monster's face description and where its picture goes, taken from the sculpting scripts without sculpting."""
    import monsters, newcomers, seaside, ruined; found = {}
    def grab(name, bones, parts, *rest, **_): f = [r for r in rest if isinstance(r, tuple)][-1]; found[name] = (f[1], f[2], f[3])
    keep = monsters.build, newcomers.build, seaside.make, ruined.finish
    def none(name, m): found[name] = (m["face"][1], m["face"][2], m["face"][3])
    ruined.finish = none
    try:
        for n in ("tinhorn", "sodger", "cobblekit"): getattr(ruined, n)()
        monsters.build = newcomers.build = seaside.make = grab
        for m, names in ((monsters, ("filamoth", "bottlenewt", "sodger", "tinhorn")), (newcomers, ("brollibat", "cobblekit", "lamperon", "basinback")), (seaside, seaside.ALL)):
            for n in names: getattr(m, n)()
    finally: monsters.build, newcomers.build, seaside.make, ruined.finish = keep
    return found

if __name__ == "__main__":
    from face import sheet
    for name, (x, y, look) in looks().items():
        if (not sys.argv[1:] or name in sys.argv[1:]) and name in STYLES: sheet(x, y, styled(name, look)).save(OUT / f"{name}_face.png"); print(name)
    if not sys.argv[1:] or "kilnip" in sys.argv[1:]: import kilnip; kilnip.faces(); print("kilnip")
    for who in PEOPLE:
        if not sys.argv[1:] or who in sys.argv[1:]: person(who); print(who)
