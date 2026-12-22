"""Sculpts the weapons (scrap blade, cog maul, sign axe).

They bind to the hand bone by name, so any VRoid character can hold them. The plated outfit is in plates.py.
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

WEAR = [("J_Bip_C_Hips", None, (.001, 1.147, -.013)), ("J_Bip_R_Hand", 0, (.616, 1.533, -.029))]
def wear(part, v):
    W = np.zeros((len(v), 4), np.float32); W[:, 0] = 1; return np.tile(np.uint8([1, 0, 0, 0]), (len(v), 1)), W

if __name__ == "__main__":
    head = ((.50, 1.36, -.98), (.90, 1.66, -.66)); sign = ((.55, 1.48, -.86), (1.02, 1.545, -.36))
    write_glb(OUT / "weapons.glb", "Weapons", {
        "blade": mesh(blade, (.64, 1.49, -1.03), (.78, 1.535, -.12), .004), "paint": mesh(paint, (.65, 1.49, -.84), (.73, 1.535, -.17), .004), "grip": mesh(grip, (.62, 1.48, -.17), (.78, 1.55, .15), .0045),
        "maul_cog": mesh(maul_cog, *head, .006), "maul_head": mesh(maul_head, *head, .006), "maul_band": mesh(maul_band, *head, .005), "maul_grip": mesh(maul_grip, (.65, 1.47, -.78), (.73, 1.555, .29), .0045),
        "axe_sign": mesh(axe_sign, *sign, .0035), "axe_ink": mesh(axe_ink, *sign, .0035), "axe_grip": mesh(axe_grip, (.65, 1.47, -.83), (.73, 1.555, .21), .0045)}, WEAR, wear)
