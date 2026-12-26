"""Anime hair as light meshes: pointed locks that run over the skull and then fall. Used by ascendants.py and restorers.py."""
from trainers import *

TAU = 2 * np.pi
SCALP = V(.098, .114, .106)
def look(phi, up): return V(np.sin(np.radians(phi)) * np.cos(np.radians(up)), np.sin(np.radians(up)), -np.cos(np.radians(phi)) * np.cos(np.radians(up)))      # 0 is the face, 180 the back
class Locks:
    """Locks on a head whose bone is at h. Each point's second picture place says how far it hangs, for the wind."""
    def __init__(self, h, seed, scalp=SCALP): self.c, self.R, self.scalp, self.out, self.count = h + V(0, .090, 0), np.random.default_rng(seed), scalp, [[], [], [], []], 0
    def wob(self, a): return (self.R.random() - .5) * 2 * a
    def add(self, v, n, uv, t): self.out[0].append(v); self.out[1].append(n); self.out[2].append(t + self.count); self.out[3].append(uv); self.count += len(v)
    def mesh(self): return tuple(np.concatenate(o).astype(np.float32 if i != 2 else np.int64) for i, o in enumerate(self.out))
    def lock(self, root, phi, over, fall, w, lift, n=26, start=0., flat=.34):
        """root: where it leaves the parting (direction); over: how far above the middle of the head it lets go (degrees); fall: points from there on, from the middle of the head."""
        a, b = root / L(root), look(phi, over); pts = [self.c + (a + (b - a) * k) / L(a + (b - a) * k) * (self.scalp + .004 + (lift - .004) * min(1., k * 1.7)) for k in np.linspace(start, 1, 5)]; m = len(pts); pts += [self.c + V(*q) for q in fall]
        q = curve(pts, 9); s = np.r_[0, np.cumsum(L(np.diff(q, axis=0)))]; free = s[min((m - 1) * 9, len(s) - 1)]; k = np.linspace(0, 1, n) ** .92 * s[-1]; q = np.stack([np.interp(k, s, q[:, i]) for i in range(3)], 1); go = np.gradient(q, axis=0); go /= L(go)[:, None]; e = k / s[-1]
        out_ = (q - self.c) * V(1, .25, 1) + V(0, .05, 0) * (q[:, 1:2] > self.c[1]); out_ -= (out_ * go).sum(1)[:, None] * go; out_ /= L(out_)[:, None]; side = np.cross(go, out_)
        W = w * np.interp(e, (0, .12, .45, .75, .92, 1), (.35, .85, 1, .84, .46, .012)); H = np.maximum(W * flat, .0006); th = np.linspace(0, TAU, 9)[:-1]; C, S = cos(th), sin(th)
        v = q[:, None] + side[:, None] * (C * W[:, None])[..., None] + out_[:, None] * ((S - .55 * C * C) * H[:, None])[..., None]; nn = side[:, None] * (C * .55)[None, :, None] + out_[:, None] * S[None, :, None]; nn = nn + out_[:, None] * .35; nn /= L(nn)[..., None]
        u0 = self.R.random() * 3; hang = np.where(k < free, .10 * k / max(free, 1e-3), .10 + (k - free)); uv = np.stack([u0 + C[None] * W[:, None] * 3.2, np.repeat(hang[:, None], 8, 1)], -1)
        i = np.arange(n - 1)[:, None] * 8; j = np.arange(8)[None]; A, B, D, E = i + j, i + (j + 1) % 8, i + 8 + j, i + 8 + (j + 1) % 8; t = np.stack([A, D, B, B, D, E], -1).reshape(-1, 3)
        if np.einsum("ij,ij->i", np.cross(v.reshape(-1, 3)[t[:, 1]] - v.reshape(-1, 3)[t[:, 0]], v.reshape(-1, 3)[t[:, 2]] - v.reshape(-1, 3)[t[:, 0]]), nn.reshape(-1, 3)[t[:, 0]]).mean() < 0: t = t[:, ::-1]
        self.add(v.reshape(-1, 3), nn.reshape(-1, 3), uv.reshape(-1, 2), t)
    def cap(self, line=(40, 36, 24, -8, -22, -34, -38)):
        """The scalp under the locks. line: how high the hair begins, in degrees, at 0, 40, 62, 78, 95, 130 and 180 degrees from the face."""
        ph = np.linspace(-180, 180, 73); k = np.linspace(0, 1, 15); low_ = np.interp(np.abs(ph), (0, 40, 62, 78, 95, 130, 180), line); g = np.stack([look(ph, 90 + (l - 90) * k_) for k_ in k for l in [low_]], 0).transpose(0, 2, 1); v = self.c + g * (self.scalp + .005); i, j = np.meshgrid(np.arange(14) * 73, np.arange(72), indexing="ij"); a = (i + j).ravel(); t = np.concatenate([np.stack([a, a + 1, a + 73], 1), np.stack([a + 1, a + 74, a + 73], 1)])
        f = v.reshape(-1, 3); t = t if (np.cross(f[t[:, 1]] - f[t[:, 0]], f[t[:, 2]] - f[t[:, 0]]) * g.reshape(-1, 3)[t[:, 0]]).sum(1).mean() > 0 else t[:, ::-1]; self.add(f, g.reshape(-1, 3), np.stack([np.tile(ph / 60, 15), np.repeat(k * .09, 73)], 1), t)
def hair_picture(path):
    """Strands with a ragged band of light, in grey: the game gives them their colour."""
    from PIL import Image
    R = np.random.default_rng(5); W, H = 512, 1024; u = np.arange(W); v = np.arange(H)[:, None] / H; line = lambda n, k: sum(np.cos(TAU * (f * u / W + R.random())) * R.random() for f in R.integers(n, n * 4, k)) / k ** .5
    a, b, jag = line(6, 9), line(24, 12), line(9, 10); g = 168 + 24 * np.round(a * 1.5) / 1.5 + 11 * b
    ring = np.maximum(clip(1 - np.abs(v - .066 - .010 * jag) / (.010 + .006 * np.abs(b)), 0, 1), .8 * clip(1 - np.abs(v - .30 - .035 * jag) / (.035 * np.abs(a) + .008), 0, 1)); g = g + 80 * clip(ring * 3, 0, 1) - 34 * clip(1 - v / .035, 0, 1) - 26 * clip((v - .42) / .2, 0, 1)
    Image.fromarray(np.repeat(clip(g, 0, 255).astype(np.uint8)[..., None], 3, 2)).save(path)
def falls(h): return lambda v: (lambda k: {"C_Head": 1 - k, "C_UpperChest": k})(clip((h[1] - .02 - v[:, 1]) / .20, 0, .85))      # above, it goes with the head; below, mostly with the back
