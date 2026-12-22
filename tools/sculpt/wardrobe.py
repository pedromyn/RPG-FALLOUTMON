"""Sculpts the weapons (scrap blade, cog maul, sign axe) and the plated outfit.

They bind to the hand and body bones by name, so any VRoid character can wear them.
"""
from people import *

def cog_r(p, z0): return np.hypot(p[..., 1] - 1.512, p[..., 2] - z0), np.arctan2(p[..., 1] - 1.512, p[..., 2] - z0)
def maul_cog(p):
    r, th = cog_r(p, -.82); x = np.abs(p[..., 0] - BX - .01)
    d = np.maximum(r - .118 - .016 * np.clip(np.cos(th * 9) * 3, -1, 1), np.abs(x - .125) - .034)
    return np.maximum(d, -np.maximum(np.abs(r - .070) - .014, .150 - x))
def maul_head(p):
    r, th = cog_r(p, -.82); x = np.abs(p[..., 0] - BX - .01)
    d = smax(r - .078, x - .100, .01); d = np.minimum(d, smax(r - .034, x - .178, .008))
    return np.minimum(d, box(p, (BX, 1.512, -.72), (.030, .030, .040), .008))
def maul_band(p):
    r, _ = cog_r(p, -.82); return np.maximum(np.abs(r - .080) - .006, np.abs(p[..., 0] - BX - .01) - .030)
def maul_grip(p):
    d = cap(p, (BX, 1.512, .24), (BX, 1.512, -.74), .0165) - .002 * np.sin(p[..., 2] * 200 + p[..., 0] * 90)
    return np.minimum(d, L(p - V(BX, 1.512, .25)) - .028)

AX = BX + .085
def sign_shape(p): return (np.abs(p[..., 0] - AX) + np.abs(p[..., 2] + .60)) * .7071 - .155 + .02 * np.clip(1 - np.abs(p[..., 2] + .60) / .05, 0, 1) * (p[..., 0] < AX)
def bend(p): return p[..., 1] - 1.512 - .010 * np.sin((p[..., 2] + .60) * 14)
def axe_sign(p): return np.maximum(sign_shape(p), np.abs(bend(p)) - np.clip(.0085 + sign_shape(p) * .02, .003, .0085))
def axe_ink(p):
    s = sign_shape(p); x, z = p[..., 0] - AX, p[..., 2] + .60
    rim = np.abs(s + .030) - .0065
    mark = np.minimum(cap(np.stack([x, 0 * x, z], -1), (.055, 0, 0), (-.030, 0, 0), .017, .010), np.hypot(x + .066, z) - .013)
    return np.maximum(np.minimum(rim, mark), np.abs(bend(p)) - .0105)
def axe_grip(p):
    d = cap(p, (BX, 1.512, .17), (BX, 1.512, -.80), .0145) - .002 * np.sin(p[..., 2] * 230 + p[..., 0] * 90) * (p[..., 2] > -.2)
    d = np.minimum(d, L(p - V(BX, 1.512, .175)) - .023)
    for z in (-.52, -.68): d = np.minimum(d, box(p, (BX, 1.512, z), (.024, .020, .010), .005))
    return d

def chest(p):
    t = np.clip((1.47 - p[..., 1]) / .25, 0, 1); e, th = ering(p, 0, .204 - .012 * t, .186 - .012 * t)
    d = np.abs(e) - .0065
    d = smax(d, np.abs(p[..., 1] - 1.345) - .125, .012); d = smax(d, (np.abs(th) - 1.75) * .15, .008)
    return smax(d, p[..., 1] - 1.415 - np.abs(p[..., 0]) * .55, .010)      # the neck opening
def chest_paint(p):
    y = p[..., 1] + p[..., 0] * .8; st = np.abs((y / .10) % 1 - .5) * .10 - .025
    return np.maximum(chest(p) - .003, np.maximum(st, np.abs(p[..., 1] - 1.300) - .055))
def pads(p):
    s = sx(p); d = np.full(p.shape[:-1], 9., np.float32); q = s - V(.165, 1.560, -.008)
    for x, y, r in ((0, .010, .094), (.040, -.012, .088), (.078, -.038, .080)):
        o = q - V(x, y, 0); k = np.abs(L(o * V(1, 1.05, .90)) - r) - .0065
        d = np.minimum(d, smax(smax(k, -(o[..., 1] - .004), .006), np.abs(o[..., 0] - .012) - .044, .006))
    return d
def tassets(p):
    d = np.full(p.shape[:-1], 9., np.float32); s = sx(p); t = np.clip((1.15 - p[..., 1]) / .22, 0, 1)
    e, th = ering(s, 0, .196 + .075 * t, .172 + .070 * t)
    for a in (.75, 1.65): d = np.minimum(d, smax(smax(np.abs(e) - .0065, (np.abs(th - a) - .36) * .2, .008), np.abs(p[..., 1] - 1.035 + .03 * (a < 1)) - .105, .012))
    return d
def bolts(p):
    s = sx(p); d = np.full(p.shape[:-1], 9., np.float32)
    for x, y in ((.115, 1.452), (.085, 1.238)):
        z = -.012 - .186 * np.sqrt(1 - (x / .204) ** 2); d = np.minimum(d, L(s - V(x, y, z)) - .012)
    return d

WEAR = [("J_Bip_C_Hips", None, (.001, 1.147, -.013)), ("J_Bip_C_UpperChest", 0, (.001, 1.444, -.005)), ("J_Bip_L_UpperArm", 1, (-.147, 1.543, -.007)),
        ("J_Bip_R_UpperArm", 1, (.149, 1.543, -.007)), ("J_Bip_R_Hand", 3, (.616, 1.533, -.029))]
def wear(part, v):
    W = np.zeros((len(v), 5), np.float32); x = v[:, 0]
    if part[:4] in ("maul", "axe_") or part in ("blade", "paint", "grip"): W[:, 4] = 1
    elif part == "tassets": W[:, 0] = 1
    elif part == "pads": W[:, 1] = .5; W[:, 2] = .5 * (x < 0); W[:, 3] = .5 * (x > 0)
    else: W[:, 1] = 1
    o = np.argsort(-W, 1)[:, :4]; return o.astype(np.uint8), np.take_along_axis(W, o, 1)

if __name__ == "__main__":
    head = ((.50, 1.36, -.98), (.90, 1.66, -.66)); sign = ((.55, 1.48, -.86), (1.02, 1.545, -.36))
    write_glb(OUT / "weapons.glb", "Weapons", {
        "blade": mesh(blade, (.64, 1.49, -1.03), (.78, 1.535, -.12), .004), "paint": mesh(paint, (.65, 1.49, -.84), (.73, 1.535, -.17), .004), "grip": mesh(grip, (.62, 1.48, -.17), (.78, 1.55, .15), .0045),
        "maul_cog": mesh(maul_cog, *head, .006), "maul_head": mesh(maul_head, *head, .006), "maul_band": mesh(maul_band, *head, .005), "maul_grip": mesh(maul_grip, (.65, 1.47, -.78), (.73, 1.555, .29), .0045),
        "axe_sign": mesh(axe_sign, *sign, .0035), "axe_ink": mesh(axe_ink, *sign, .0035), "axe_grip": mesh(axe_grip, (.65, 1.47, -.83), (.73, 1.555, .21), .0045)}, WEAR, wear)
    write_glb(OUT / "plates.glb", "Plates", {
        "chest": mesh(chest, (-.23, 1.20, -.22), (.23, 1.50, .20), .005), "chest_paint": mesh(chest_paint, (-.23, 1.20, -.22), (.23, 1.50, .20), .005),
        "pads": split(pads, [((-.34, 1.50, -.13), (-.06, 1.69, .11)), ((.06, 1.50, -.13), (.34, 1.69, .11))], .005),
        "tassets": mesh(tassets, (-.31, .89, -.28), (.31, 1.17, .26), .006), "bolts": mesh(bolts, (-.20, 1.21, -.23), (.20, 1.69, .02), .005)}, WEAR, wear)
