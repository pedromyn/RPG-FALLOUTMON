"""Sculpts three more weapons for the hero: a harpoon, a noodle cook's cleaver and a bell on a pole. They bind to the hand like those in wardrobe.py."""
from wardrobe import *

Y = 1.512
def turned(p, z0): return np.hypot(p[..., 0] - BX, p[..., 1] - Y), p[..., 2] - z0
def harpoon_pole(p): return cap(p, (BX, Y, .46), (BX, Y, -1.02), .0150) - .0015 * np.sin(p[..., 2] * 60)
def harpoon_head(p):
    x, y, z = np.abs(p[..., 0] - BX), np.abs(p[..., 1] - Y), -(p[..., 2] + 1.00)          # z runs towards the tip
    tip = np.maximum(x - np.clip((.36 - z) * .26, 0, .055), np.maximum(.13 - z, z - .36))
    barb = np.maximum(np.abs(x - .030 - (.17 - z) * .42) - .012, np.maximum(.06 - z, z - .20))
    stem = np.maximum(x - .017, np.maximum(-.02 - z, z - .20))
    flat = np.minimum(np.minimum(tip, barb), stem) * .85
    return np.maximum(flat, y - np.clip(.016 - np.maximum(tip + .03, 0) * .3, .005, .016))
def harpoon_rope(p):
    r, z = turned(p, -.90); d = np.abs(z) - .085
    d = np.maximum(d, r - .026 - .004 * np.abs(np.sin(z * 150)))
    r2, z2 = turned(p, .30); return np.minimum(d, np.maximum(np.abs(z2) - .05, r2 - .024 - .004 * np.abs(np.sin(z2 * 150))))

def cleaver_steel(p):
    x, y, z = p[..., 0] - BX, p[..., 1] - Y, -(p[..., 2] + .16)
    long = .47 + .05 * np.clip(x / .15, 0, 1)                                             # the front leans forward
    d = np.maximum(np.maximum(-z, z - long), np.maximum(-.045 - x, x - .150 - .012 * np.sin(np.clip(z, 0, .5) * 6)))
    d = np.maximum(d, .024 - np.hypot(x + .005, z - .42))                                 # a hole to hang it up by
    return np.maximum(d, np.abs(y) - np.clip(.011 - np.clip(x + .02, 0, 1) * .055, .0025, .011))
def cleaver_wave(p):
    x, y, z = p[..., 0] - BX, p[..., 1] - Y, -(p[..., 2] + .16)                            # a noodle painted on the blade
    d = np.maximum(np.abs(x - .035 - .020 * np.sin(z * 34)) * .8 - .0065, np.maximum(.05 - z, z - .36))
    return np.maximum(d, np.abs(y) - .0118)
def cleaver_grip(p):
    d = cap(p, (BX, Y, .13), (BX, Y, -.14), .0175) - .0018 * np.sin(p[..., 2] * 230)
    d = np.minimum(d, L(p - V(BX, Y, .135)) - .025)
    return np.minimum(d, box(p, (BX + .008, Y, -.155), (.050, .017, .014), .006))

def bell_cup(p):
    # it lies across the pole, open at one side
    x, r = p[..., 0] - BX, np.hypot(p[..., 1] - Y, p[..., 2] + .74); t = np.clip((x + .13) / .27, 0, 1)
    wide = .062 + .030 * t + .055 * t ** 5
    d = np.maximum(r - wide, np.maximum(-.135 - x, x - .145)); hole = np.maximum(r - wide + .018, -.095 - x)
    return np.maximum(d, -hole) * .85
def bell_rings(p):
    x, r = p[..., 0] - BX, np.hypot(p[..., 1] - Y, p[..., 2] + .74); d = 9.
    for at, w in ((-.085, .069), (.065, .110)): d = np.minimum(d, np.hypot(x - at, r - w) - .010)
    return np.minimum(d, L(p - V(BX + .125, Y, -.74)) - .040)                             # its clapper
def bell_pole(p):
    d = cap(p, (BX, Y, .22), (BX, Y, -.70), .0160) - .002 * np.sin(p[..., 2] * 210 + p[..., 0] * 90) * (p[..., 2] > -.2)
    d = np.minimum(d, L(p - V(BX, Y, .225)) - .026)
    return np.minimum(d, np.minimum(cap(p, (BX - .05, Y, -.70), (BX + .05, Y, -.70), .020), box(p, (BX, Y, -.80), (.02, .02, .03), .006)))

if __name__ == "__main__":
    pole = lambda z0, z1, w=.045: ((BX - w, Y - w, z0), (BX + w, Y + w, z1))
    write_glb(OUT / "weapons_more.glb", "Weapons", {
        "harpoon_pole": mesh(harpoon_pole, *pole(-1.06, .50), .0045), "harpoon_head": mesh(harpoon_head, (BX - .12, Y - .03, -1.38), (BX + .12, Y + .03, -.96), .0035), "harpoon_rope": mesh(harpoon_rope, *pole(-1.0, .37), .004),
        "cleaver_steel": mesh(cleaver_steel, (BX - .07, Y - .02, -.72), (BX + .19, Y + .02, -.14), .0032), "cleaver_wave": mesh(cleaver_wave, (BX - .02, Y - .02, -.56), (BX + .09, Y + .02, -.18), .003), "cleaver_grip": mesh(cleaver_grip, *pole(-.19, .18, .075), .0045),
        "bell_cup": mesh(bell_cup, (BX - .16, Y - .17, -.91), (BX + .17, Y + .17, -.57), .005), "bell_rings": mesh(bell_rings, (BX - .12, Y - .15, -.89), (BX + .18, Y + .15, -.59), .0045), "bell_pole": mesh(bell_pole, *pole(-.85, .27, .085), .0045)}, WEAR, wear)
