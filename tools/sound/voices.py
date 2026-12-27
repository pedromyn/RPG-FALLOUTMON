"""The voices of the monsters: godot/assets/audio/voice/<species>_<call|hurt|down>.wav. Run from the repository root: python tools/sound/voices.py [species ...]
A throat (a buzz whose pitch bends, with noise in it) goes through the hollows of a mouth. The type says what kind of voice, the size how deep, and the name does the rest, so each comes out the same every time."""
import pathlib, re, sys, zlib
import numpy as np
from synth import *

OUT = pathlib.Path("godot/assets/audio/voice")
# how rough, how breathy, how much it rings, how fast and how far it trembles, syllables of its call
KIND = {
    "Ember": dict(rough=0.55, breath=0.35, ring=0.0, shake=(26, 0.05), notes=(1, 2), top=1.0),
    "Tide": dict(rough=0.10, breath=0.12, ring=0.25, shake=(6, 0.10), notes=(1, 3), top=1.1),
    "Bloom": dict(rough=0.18, breath=0.16, ring=0.05, shake=(9, 0.05), notes=(2, 3), top=1.15),
    "Volt": dict(rough=0.30, breath=0.10, ring=0.35, shake=(38, 0.09), notes=(2, 4), top=1.35),
    "Stone": dict(rough=0.70, breath=0.25, ring=0.0, shake=(17, 0.04), notes=(1, 2), top=0.7),
    "Scrap": dict(rough=0.40, breath=0.12, ring=0.60, shake=(21, 0.03), notes=(1, 3), top=0.9)}
GIANTS = {"ladeira": ("Stone", 7.0), "vao": ("Scrap", 6.0), "penumbra": ("Ember", 6.0), "perene": ("Tide", 6.5), "primor": ("Volt", 4.5), "sentenca": ("Stone", 6.0),
    "regaco": ("Tide", 5.0), "rascunho": ("Bloom", 5.5), "vigilia": ("Scrap", 8.0), "trovoada": ("Volt", 7.0), "nimbo": ("Tide", 7.5), "alfim": ("Volt", 9.0), "pranto": ("Bloom", 8.5), "ocaso": ("Stone", 11.0),
    "olvido": ("Stone", 7.0), "afa": ("Scrap", 7.5), "yh": ("Tide", 7.5), "alvor": ("Volt", 8.0), "oco": ("Stone", 9.5), "depois": ("Scrap", 10.0), "zenite": ("Ember", 10.0), "sachi": ("Bloom", 7.0)}

def throat(sec, pitch, k, rng, mouth):
    n = int(sec * SR); x = np.linspace(0, 1, n)
    f = np.interp(x, np.linspace(0, 1, len(pitch)), pitch)
    rate, far = k["shake"]
    f = f * (1 + far * np.sin(2 * np.pi * rate * t(sec)[:n] + rng.random() * 6)) * (1 + 0.012 * np.interp(x, np.linspace(0, 1, 24), rng.normal(size=24)))
    ph = 2 * np.pi * np.cumsum(f) / SR
    y = saw(ph, 22) + 0.5 * k["rough"] * saw(ph * 0.5, 22)                          # a growl is an octave below
    if k["rough"] > 0.3: y = np.tanh(y * (1 + 4 * k["rough"])) * (0.75 + 0.25 * np.sign(np.sin(ph * 0.25)))
    y = y * (1 - k["breath"]) + k["breath"] * high(rng.normal(size=n), 500)
    if k["ring"]: y = y * (1 - k["ring"]) + k["ring"] * y * np.sin(2 * np.pi * mouth[1] * 1.37 * t(sec)[:n])
    out = 0.10 * y
    open_ = np.sin(np.pi * np.clip(x * 1.15, 0, 1)) ** 0.5                             # the mouth opens and shuts
    for i, m in enumerate(mouth):
        out += band(y, m, 5.0) * (1 - 0.6 * open_) / (1 + i * 0.5) + band(y, m * 1.45, 5.0) * open_ / (1 + i * 0.5)
    return out * env(n, 0.012 + 0.02 * rng.random(), sec * 0.3, 0.75, sec * 0.45)

def voice(name, type_, size):
    rng = np.random.default_rng(zlib.crc32(name.encode()))
    k = KIND[type_]
    base = 330.0 * k["top"] / size ** 1.25 * 2 ** rng.uniform(-0.25, 0.25)
    mouth = [m / size ** 0.55 * 2 ** rng.uniform(-0.25, 0.25) for m in (640, 1500, 2900)]
    slow = size ** 0.45
    made = {}
    # its call: a few syllables with a tune of its own
    count = rng.integers(k["notes"][0], k["notes"][1] + 1); parts = []
    tune = base * 2 ** (rng.choice([-5, -2, 0, 3, 5, 7], size=count) / 12)
    for i in range(count):
        last = i == count - 1
        sec = (0.34 if last else 0.13) * slow * rng.uniform(0.85, 1.25)
        shape = [[0.8, 1.25, 1.0, 0.7], [1.3, 1.0, 0.95, 0.75], [0.75, 1.0, 1.35, 1.2]][rng.integers(3)]
        parts += [throat(sec, tune[i] * np.array(shape), k, rng, mouth), np.zeros(int(0.03 * slow * SR))]
    made["call"] = np.concatenate(parts)
    made["hurt"] = throat(0.20 * slow, base * np.array([1.2, 1.9, 1.3, 0.9]), k, rng, mouth)
    made["down"] = throat(0.75 * slow, base * np.array([1.3, 1.2, 0.95, 0.7, 0.45]), k, rng, mouth)
    return made

def all_kinds():
    text = pathlib.Path("godot/action/wild.gd").read_text(encoding="utf8")
    for m in re.finditer(r'^\t"(\w+)": \{"name": "[^"]+", "type": "(\w+)".*?"radius": ([\d.]+)(.*)$', text, re.M):
        grow = re.search(r'"size": ([\d.]+)', m[4])
        yield m[1], m[2], max(0.75, float(m[3]) / 0.42 * (float(grow[1]) if grow else 1.0) ** 0.5)
    for g, (kind, size) in GIANTS.items(): yield g, kind, size

if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    n = 0
    for name, kind, size in all_kinds():
        if len(sys.argv) > 1 and name not in sys.argv[1:]: continue
        for what, y in voice(name, kind, size).items():
            y = high(y, 45)
            if name in GIANTS: y = reverb(np.stack([y, y], 1), 1.8, 0.5, np.random.default_rng(1), 1500)[:, 0]
            save_wav(OUT / f"{name}_{what}.wav", y, 0.7); n += 1
    print(n, "sounds")
