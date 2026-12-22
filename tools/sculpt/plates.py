"""Sculpts the hero's second outfit, the road plates, on top of his clothes.

Usage: python tools/sculpt/plates.py <HairSample_Male.vrm>
"""
import hero
from fitted import *

FIT = {}
def fit(body):
    chest = body.only((body.weight("Spine", "Chest", "Hips", "Shoulder") > .5) & (body.p[:, 1] < 1.46)); arm = body.only(body.weight("Arm", "Shoulder", "UpperChest") > .35)
    cape = lambda p: hero.yoke(p + V(0, hero.DROP, 0))
    FIT["chest"] = chest.skin((-.24, 1.03, -.19), (.24, 1.43, .18), fill=.045, soft=2.5); FIT["arm"] = arm.skin((-.36, 1.24, -.16), (.36, 1.54, .16), cape, fill=.045, soft=4.)

def wall(p, more=0.):
    """The cuirass. It has a ridge down the front, and is cut out for the neck and the arms."""
    x, y, z = np.abs(p[..., 0]), p[..., 1], p[..., 2]
    ridge = .016 * np.clip(1 - x / .075, 0, 1) * (z < 0); d = np.abs(FIT["chest"](p) - .0150 - ridge) - .0060 - more
    top = np.where(z < 0, 1.305 + .42 * x, 1.335); hem = np.where(z < 0, 1.085 - .045 * np.clip(1 - x / .10, 0, 1), 1.085)
    arms = np.minimum(x - .150 + .10 * np.clip(y - 1.30, 0, .1), y - 1.235)      # open above the armpit
    return d, np.maximum(np.maximum(y - top, hem - y), smin(arms, arms + .004, .02))
def chest(p): d, cut = wall(p); return smax(d, cut, .006)
def chest_rim(p): d, cut = wall(p, .0030); return np.maximum(np.maximum(d, cut - .001), -cut - .012)
def chest_paint(p):
    """Hazard stripes along the lower edge."""
    d, cut = wall(p, .0018); y = p[..., 1] + np.abs(p[..., 0]) * .8; st = np.abs((y / .072) % 1 - .5) * .072 - .018
    return np.maximum(np.maximum(d, cut + .016), np.maximum(st * .75, np.abs(p[..., 1] - 1.140) - .032))
def lame(p, i, more=0., edge=False):
    """One of three plates over each shoulder; the upper ones lie over the lower ones."""
    x0, x1 = ((.122, .200), (.176, .246), (.224, .292))[i]; x = np.abs(p[..., 0]); a = np.arctan2(np.abs(p[..., 2] - .002), p[..., 1] - 1.375) * .085
    k = np.clip((x - x0) / (x1 - x0), 0, 1); d = np.abs(FIT["arm"](p) - (.026 - .0065 * i) - .010 * k * k) - .0055 - more
    cut = np.maximum(np.abs(x - (x0 + x1) / 2) - (x1 - x0) / 2, a - .138 + .045 * (1 - k))
    return np.maximum(np.maximum(d, cut - .001), -cut - .009) if edge else smax(d, cut, .006)
def pads(p): return np.minimum(np.minimum(lame(p, 0), lame(p, 1)), lame(p, 2))
def pads_rim(p): return np.minimum(np.minimum(lame(p, 0, .0025, True), lame(p, 1, .0025, True)), lame(p, 2, .0025, True))
def tassets(p, more=0., edge=False):
    """Two plates on each hip panel. They hang from the belt and move with the panel under them."""
    s = sx(p); t = np.clip(1.17 - s[..., 1], 0, 1); e, th = ering(s, 0, .192 + t * .17, .172 + t * .15); d = np.full(p.shape[:-1], 9., np.float32)
    for a, w, low in ((.76, .33, .965), (1.48, .36, .925)):
        u = np.abs(th - a); cut = np.maximum((u - w) * .20, np.maximum(s[..., 1] - 1.160, low + .11 * u - s[..., 1]))
        k = np.abs(e - .0165 - .004 * np.clip(1 - u / w, 0, 1)) - .0052 - more
        d = np.minimum(d, np.maximum(np.maximum(k, cut - .001), -cut - .009) if edge else smax(k, cut, .006))
    return d
def bolts(p):
    d = np.full(p.shape[:-1], 9., np.float32); s = sx(p); e = FIT["chest"](p)
    for x, y in ((.118, 1.318), (.135, 1.205)): d = np.minimum(d, np.where(p[..., 2] < 0, L(np.stack([s[..., 0] - x, s[..., 1] - y, e - .022], -1)) - .010, 9))
    return d

BONES = hero.BONES + [("J_Bip_C_Spine", 0, (.001, 1.149, -.011)), ("J_Bip_C_Chest", 0, (.001, 1.228, -.006)), ("J_Bip_R_Shoulder", 1, (.025, 1.426, .003))]
def weights(part, v):
    if part in ("tassets", "tassets_rim"): return hero.weights("skirt", v)
    return four((BODY if part in ("pads", "pads_rim") else TORSO).follow(v, BONES, 90))

def main(src):
    global BODY, TORSO
    BODY = Body(src); TORSO = BODY.only(BODY.weight("Arm", "Hand", "Neck", "Head") < .25); fit(BODY); box = ((-.25, 1.01, -.23), (.25, 1.42, .21)); hips = ((-.31, .90, -.28), (.31, 1.18, .26))
    arms = [((-.33, 1.25, -.17), (-.07, 1.55, .17)), ((.07, 1.25, -.17), (.33, 1.55, .17))]; low = lambda m: (m[0] - V(0, hero.DROP, 0), *m[1:])
    write_glb(OUT / "plates.glb", "Plates", {"chest": mesh(chest, *box, .0045), "chest_rim": mesh(chest_rim, *box, .0038), "chest_paint": mesh(chest_paint, *box, .0042), "pads": split(pads, arms, .0042), "pads_rim": split(pads_rim, arms, .0034),
        "tassets": low(mesh(tassets, *hips, .0045)), "tassets_rim": low(mesh(lambda p: tassets(p, .0025, True), *hips, .0040)), "bolts": mesh(bolts, *box, .0040)}, BONES, weights)
if __name__ == "__main__": main(sys.argv[1])
