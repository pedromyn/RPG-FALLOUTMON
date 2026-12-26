"""The music, for the time being: godot/assets/audio/music/<name>.ogg, each a loop without a seam. Run from the repository root: python tools/sound/music.py [name ...]   (needs ffmpeg)
To use other music, put a file of the same name in its place; action/music.gd plays whatever lies there.
A piece is a row of chords, a short tune that comes back changed, and a choice of instruments. Everything is written into a ring, so what rings on at the end comes back in at the start."""
import pathlib, sys, zlib
import numpy as np
from synth import *

OUT = pathlib.Path("godot/assets/audio/music")
MODE = {"major": [0, 2, 4, 5, 7, 9, 11], "minor": [0, 2, 3, 5, 7, 8, 10], "dorian": [0, 2, 3, 5, 7, 9, 10], "phrygian": [0, 1, 3, 5, 7, 8, 10], "lydian": [0, 2, 4, 6, 7, 9, 11], "mixolydian": [0, 2, 4, 5, 7, 9, 10], "harmonic": [0, 2, 3, 5, 7, 8, 11]}

# chords: degrees of the scale, one a bar, for part A and part B. drums: see beat().
PIECES = {
    "title":     dict(bpm=72, root=50, mode="dorian", a=[1, 7, 4, 1, 6, 7, 4, 5], b=[3, 7, 4, 6, 3, 4, 5, 5], lead="flute", pluck="harp", pad=0.9, drums=""),
    "ruins":     dict(bpm=84, root=52, mode="dorian", a=[1, 1, 4, 4, 7, 7, 1, 1], b=[3, 7, 4, 1, 3, 7, 5, 5], lead="flute", pluck="harp", pad=0.7, drums="soft"),
    "village":   dict(bpm=96, root=55, mode="major", a=[1, 5, 6, 4, 1, 4, 2, 5], b=[4, 5, 3, 6, 4, 5, 1, 1], lead="whistle", pluck="guitar", pad=0.5, drums="shuffle"),
    "sea":       dict(bpm=78, root=50, mode="lydian", a=[1, 2, 1, 5, 6, 2, 1, 1], b=[4, 5, 6, 3, 4, 2, 5, 5], lead="bell", pluck="harp", pad=0.9, drums="soft", meter=3),
    "railway":   dict(bpm=104, root=48, mode="dorian", a=[1, 4, 1, 4, 3, 7, 1, 1], b=[6, 7, 1, 4, 6, 7, 5, 5], lead="reed", pluck="guitar", pad=0.5, drums="train"),
    "capital":   dict(bpm=88, root=45, mode="phrygian", a=[1, 2, 1, 7, 1, 2, 3, 2], b=[6, 5, 6, 2, 6, 5, 2, 2], lead="strings", pluck="low", pad=0.8, drums="march"),
    "road":      dict(bpm=92, root=50, mode="mixolydian", a=[1, 7, 4, 1, 1, 7, 4, 5], b=[6, 4, 1, 5, 6, 4, 7, 7], lead="whistle", pluck="guitar", pad=0.7, drums="walk"),
    "salvador":  dict(bpm=100, root=50, mode="mixolydian", a=[1, 7, 1, 7, 4, 1, 7, 1], b=[4, 5, 1, 6, 4, 7, 1, 1], lead="flute", pluck="guitar", pad=0.4, drums="hands"),
    "istanbul":  dict(bpm=86, root=50, mode="harmonic", a=[1, 1, 4, 1, 6, 5, 1, 1], b=[4, 1, 5, 6, 4, 2, 5, 5], lead="reed", pluck="low", pad=0.8, drums="split"),
    "castle":    dict(bpm=80, root=53, mode="lydian", a=[1, 2, 6, 5, 1, 2, 4, 5], b=[3, 6, 2, 5, 3, 6, 4, 4], lead="bell", pluck="harp", pad=0.8, drums="soft", meter=3),
    "svalbard":  dict(bpm=62, root=47, mode="minor", a=[1, 6, 1, 6, 4, 1, 6, 5], b=[3, 7, 6, 4, 3, 7, 5, 5], lead="glass", pluck="ice", pad=1.0, drums=""),
    "kyoto":     dict(bpm=76, root=50, mode="phrygian", a=[1, 2, 1, 2, 4, 2, 1, 1], b=[6, 2, 4, 1, 6, 2, 5, 5], lead="flute", pluck="harp", pad=0.6, drums="taiko"),
    "berlin":    dict(bpm=118, root=45, mode="minor", a=[1, 1, 6, 6, 4, 4, 7, 7], b=[6, 7, 1, 1, 6, 7, 5, 5], lead="glass", pluck="low", pad=0.7, drums="club"),
    "severity":  dict(bpm=70, root=43, mode="harmonic", a=[1, 6, 4, 5, 1, 6, 2, 5], b=[4, 1, 5, 1, 4, 2, 5, 5], lead="choir", pluck="low", pad=1.0, drums="march"),
    "home":      dict(bpm=84, root=53, mode="major", a=[1, 3, 4, 1, 6, 3, 4, 5], b=[2, 6, 4, 1, 2, 4, 5, 5], lead="whistle", pluck="harp", pad=0.6, drums="soft"),
    "greens":    dict(bpm=68, root=52, mode="lydian", a=[1, 2, 1, 2, 6, 5, 2, 2], b=[3, 2, 6, 5, 4, 2, 1, 1], lead="glass", pluck="harp", pad=0.9, drums="", meter=3),
    "home_night": dict(bpm=60, root=50, mode="minor", a=[1, 6, 3, 7, 4, 6, 5, 5], b=[6, 3, 4, 1, 6, 7, 1, 1], lead="strings", pluck="harp", pad=1.0, drums=""),
    "mercy":     dict(bpm=66, root=54, mode="major", a=[1, 4, 1, 5, 6, 4, 2, 5], b=[4, 3, 6, 2, 4, 5, 1, 1], lead="choir", pluck="harp", pad=1.0, drums=""),
    "hongkong":  dict(bpm=108, root=49, mode="dorian", a=[1, 4, 7, 3, 1, 4, 5, 5], b=[6, 7, 3, 4, 6, 7, 1, 1], lead="glass", pluck="ice", pad=0.6, drums="club"),
    "nest":      dict(bpm=72, root=49, mode="dorian", a=[1, 4, 1, 7, 3, 4, 1, 1], b=[6, 3, 4, 1, 6, 7, 5, 5], lead="whistle", pluck="ice", pad=1.0, drums="", meter=3),
    "cairo":     dict(bpm=82, root=47, mode="phrygian", a=[1, 2, 3, 2, 1, 7, 2, 1], b=[4, 3, 2, 1, 6, 7, 2, 2], lead="reed", pluck="guitar", pad=0.8, drums="hands"),
    "temple":    dict(bpm=58, root=48, mode="lydian", a=[1, 2, 7, 6, 1, 2, 3, 3], b=[6, 4, 2, 7, 6, 4, 5, 5], lead="choir", pluck="ice", pad=1.0, drums="", meter=5),
    "battle":    dict(bpm=138, root=50, mode="minor", a=[1, 1, 6, 7, 1, 1, 4, 5], b=[6, 7, 1, 3, 6, 7, 5, 5], lead="strings", pluck="low", pad=0.5, drums="fight"),
    "giant":     dict(bpm=126, root=43, mode="harmonic", a=[1, 1, 2, 1, 6, 4, 5, 5], b=[4, 6, 1, 5, 4, 2, 5, 5], lead="choir", pluck="low", pad=0.9, drums="giant"),
}

def play(kind, f, sec, vel, rng):
    """One note, mono."""
    if kind in ("harp", "guitar", "ice", "low"):                       # a string that is plucked
        long = {"harp": 2.2, "guitar": 1.3, "ice": 2.8, "low": 0.9}[kind]
        n = int(long * SR); w = np.arange(n) / SR; y = np.zeros(n)
        for k in range(1, 13):
            if f * k > SR * 0.45: break
            part = {"harp": 1 / k ** 1.6, "guitar": abs(np.sin(k * 0.6)) / k, "ice": (1.0 if k in (1, 4, 7) else 0.1) / k, "low": 1 / k ** 1.1}[kind]
            y += part * np.sin(2 * np.pi * f * k * (1 + 0.0002 * k * k) * w) * np.exp(-w * (1.6 + 1.1 * k) * (1.6 / long))
        return y * vel * env(n, 0.003, 0.01, 1, 0.1) * (0.8 if kind != "low" else 0.9)
    n = int((sec + 0.25) * SR); w = np.arange(n) / SR
    wob = 1 + 0.004 * np.sin(2 * np.pi * 5.1 * w + rng.random() * 6) * np.clip(w * 3 - 0.4, 0, 1)
    ph = 2 * np.pi * np.cumsum(f * wob) / SR
    if kind == "flute": y = np.sin(ph) + 0.25 * np.sin(2 * ph) + 0.07 * np.sin(3 * ph) + 0.05 * band(rng.normal(size=n), f * 2, 3); e = env(n, 0.07, 0.1, 0.8, 0.22)
    elif kind == "whistle": y = np.sin(ph) + 0.10 * np.sin(2 * ph) + 0.04 * np.sin(3 * ph); e = env(n, 0.04, 0.1, 0.8, 0.2)
    elif kind == "reed": y = low(saw(ph, 12) * (1 + 0.2 * np.sin(ph * 0.5)), 1700); e = env(n, 0.04, 0.1, 0.8, 0.16)
    elif kind == "bell":
        y = sum(a * np.sin(2 * np.pi * f * m * w) * np.exp(-w * d) for a, m, d in ((1, 1, 1.6), (0.5, 2.76, 3), (0.25, 5.4, 5))); e = env(n, 0.003, 0.05, 1, 0.25)
    elif kind == "glass": y = np.sin(ph + 1.6 * np.exp(-w * 3) * np.sin(3.01 * ph)); e = env(n, 0.01, 0.3, 0.55, 0.3)
    elif kind == "strings": y = low(saw(ph, 12) + saw(ph * 1.006 + 1, 12) + saw(ph * 0.994 + 2, 12), 2300) * 0.5; e = env(n, 0.06, 0.1, 0.85, 0.2)
    else:                                                               # choir
        s = saw(ph, 16) + saw(ph * 1.007 + 1, 16) + saw(ph * 0.993 + 2, 16)
        y = band(s, 620, 4) + 0.6 * band(s, 1050, 5) + 0.12 * band(s, 2600, 5); e = env(n, 0.16, 0.1, 0.9, 0.28)
    return y * e * vel

def hit(kind, rng):
    if kind == "kick": w = t(0.32); return np.sin(2 * np.pi * (48 * w + 7 * (1 - np.exp(-w * 28)))) * np.exp(-w * 11)
    if kind == "drum": w = t(0.9); return (np.sin(2 * np.pi * (62 * w + 3.4 * (1 - np.exp(-w * 18)))) + 0.15 * low(rng.normal(size=len(w)), 500)) * np.exp(-w * 5)
    if kind == "tom": w = t(0.4); return np.sin(2 * np.pi * (115 * w + 2.2 * (1 - np.exp(-w * 22)))) * np.exp(-w * 10)
    if kind == "slap": w = t(0.14); return band(rng.normal(size=len(w)), 950, 1.6) * np.exp(-w * 38) * 0.9
    if kind == "snare": w = t(0.22); return (0.55 * high(rng.normal(size=len(w)), 1200) + 0.5 * np.sin(2 * np.pi * 185 * w)) * np.exp(-w * 19)
    if kind == "hat": w = t(0.06); return high(rng.normal(size=len(w)), 6500) * np.exp(-w * 75) * 0.35
    w = t(0.10); return high(rng.normal(size=len(w)), 4000) * np.sin(np.pi * w / 0.10) * 0.22     # shaker

# sixteenths of a bar of four: which drum sounds where, and how loud
BEATS = {
    "soft": {"shaker": "2...1...2...1.1.", "tom": "2.........1....."},
    "shuffle": {"kick": "3.......2.1.....", "slap": "....2.......2..1", "shaker": "2.112.112.112.11"},
    "train": {"kick": "3...1...3...1...", "hat": "2.112.112.112.11", "snare": "....1..1....2..1"},
    "march": {"drum": "3.......2.....1.", "snare": "1..1..1.1..11.11"},
    "walk": {"kick": "3.....1.2.......", "slap": "....2.......2...", "shaker": "1.1.1.1.1.1.1.1."},
    "hands": {"drum": "3.....2...2.....", "slap": "..1.2..1..1.2.11", "tom": "...2....2..1..1.", "shaker": "2.112.112.112.11"},
    "split": {"drum": "3.....2...2.....", "slap": "..2...1...2..1..", "hat": "1.1.1.1.1.1.1.1."},
    "taiko": {"drum": "3.........2.2...", "slap": "......1.......1."},
    "club": {"kick": "3...3...3...3...", "hat": "..2...2...2...21", "snare": "....2.......2..."},
    "fight": {"kick": "3..2..3...3..2..", "drum": "3.......2.......", "snare": "....3..1....3.11", "hat": "2.1.2.1.2.1.2.1."},
    "giant": {"drum": "3..3..3..3..3.33", "kick": "3.......3.......", "snare": "....2.......3..1", "tom": ".1..1.2..1.2.1.1"}}

def piece(name):
    p = PIECES[name]; rng = np.random.default_rng(zlib.crc32(name.encode()) % 99991)
    meter = p.get("meter", 4); beat = 60 / p["bpm"]; bar = beat * meter
    parts = [("a", 0), ("a", 1), ("b", 1), ("a", 2)] if p["bpm"] > 74 else [("a", 0), ("b", 1), ("a", 2)]
    bars = [(d, sec, lap, i) for sec, lap in parts for i, d in enumerate(p[sec])]
    total = int(len(bars) * bar * SR); mix = np.zeros((total, 2)); wet = np.zeros((total, 2))
    scale = MODE[p["mode"]]
    def tone(deg, oct_=0): return p["root"] + 12 * oct_ + scale[(deg - 1) % 7] + 12 * ((deg - 1) // 7)
    def put(y, at, pan=0.0, room=0.4):
        i = (int(at * SR) + np.arange(len(y))) % total
        s = np.stack([y * np.cos((pan + 1) * np.pi / 4), y * np.sin((pan + 1) * np.pi / 4)], 1)
        np.add.at(mix, i, s); np.add.at(wet, i, s * room)
    # the tune: a rhythm of two bars and a shape that is kept for the whole piece
    rhythms = [[1.5, 0.5, 1, 1], [1, 1, 2], [0.5, 0.5, 1, 2], [2, 1, 1], [3, 1], [1, 0.5, 0.5, 2]] if meter == 4 else [[1, 1, 1], [2, 1], [1.5, 0.5, 1], [3]] if meter == 3 else [[2, 1, 2], [3, 2], [1, 1, 3]]
    pick = [rhythms[i] for i in rng.integers(len(rhythms), size=4)]
    steps = [rng.choice([-2, -1, -1, 1, 1, 2, 3], size=6) for _ in range(4)]
    arp = [rng.permutation([0, 2, 4, 7, 9, 7, 4, 2])[: 8] for _ in range(2)]
    note = 5
    for b, (deg, sec, lap, i) in enumerate(bars):
        at = b * bar; chord = [deg, deg + 2, deg + 4]; full = lap > 0
        if p["pad"]:
            for j, d in enumerate(chord + ([deg + 6] if i % 4 == 2 else [])):
                f = hz(tone(d, 1 if j else 0)); n = int((bar + 0.9) * SR); w = np.arange(n) / SR
                y = low(sum(saw(2 * np.pi * f * dt * w + j, 9) for dt in (0.996, 1.0, 1.004)), 700 + 500 * full) * env(n, 0.7, 0.1, 0.9, 0.85)
                put(y * 0.055 * p["pad"], at, (-0.6, 0.6, 0.0, 0.3)[j], 0.7)
        for q, v in ((0, 1.0), (meter / 2 if p["drums"] in ("", "soft") else 1.5, 0.6)) if p["drums"] not in ("fight", "giant", "club") else [(x * 0.5, 1.0 if x % 2 == 0 else 0.7) for x in range(meter * 2)]:
            f = hz(tone(deg, -1)); n = int(beat * (1.4 if p["drums"] not in ("fight", "giant", "club") else 0.5) * SR); w = np.arange(n) / SR
            put((np.sin(2 * np.pi * f * w) + 0.35 * np.sin(4 * np.pi * f * w) + 0.12 * np.sin(6 * np.pi * f * w)) * env(n, 0.01, 0.15, 0.7, 0.1) * 0.26 * v, at + q * beat, 0, 0.1)
        if p["pluck"] and (full or i % 2 == 0 or p["drums"]):
            for s in range(meter * 2):
                if rng.random() < (0.12 if full else 0.35): continue
                d = deg + arp[b % 2][s % 8]
                put(play(p["pluck"], hz(tone(d, 0 if p["pluck"] == "low" else 1)), beat / 2, 0.13 * (1.0 if s % 2 == 0 else 0.7), rng), at + s * beat / 2 + rng.uniform(0, 0.012), 0.45 * np.sin(s * 1.7), 0.5)
        if full or i >= 4:                                               # the tune comes in after four bars
            k = i % 4 if sec == "a" else (i + 1) % 4; x = 0.0
            if not (i % 4 == 3 and lap == 0):
                for j, long in enumerate(pick[k]):
                    if x == 0 or long >= 2: note = min((c + 7 * o for c in chord for o in (0, 1)), key=lambda c: abs(c - note - steps[k][j]))
                    else: note = int(np.clip(note + np.sign(steps[k][j]), 2, 12))
                    put(play(p["lead"], hz(tone(note, 1)), long * beat * 0.92, 0.15 if lap else 0.12, rng), at + x * beat, 0.12, 0.75)
                    if lap == 2 and p["bpm"] > 74: put(play(p["lead"], hz(tone(note - 2, 1)), long * beat * 0.92, 0.07, rng), at + x * beat, -0.4, 0.75)
                    x += long
        for drum, row in BEATS.get(p["drums"], {}).items():
            if lap == 0 and i < 4 and p["drums"] not in ("fight", "giant") and drum not in ("shaker", "drum"): continue
            for s, c in enumerate(row[: meter * 4]):
                if c == ".": continue
                last = i == 7 and s >= 12 and drum in ("snare", "slap", "tom")
                put(hit(drum, rng) * (int(c) / 3) * (0.42 if not last else 0.5) * rng.uniform(0.88, 1.0), at + s * beat / 4, {"hat": 0.35, "shaker": -0.35, "tom": 0.25, "slap": -0.2}.get(drum, 0), 0.12)
    y = mix + reverb(wet, 2.6 if p["bpm"] < 100 else 1.6, 0.32, rng, wrap=True) - wet
    y = np.stack([high(np.tile(y[:, c], 2), 32)[total // 2: total // 2 + total] for c in range(2)], 1)
    y = np.roll(y, total // 2, 0)
    return np.tanh(y / np.abs(y).max() * 1.5)

if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    for name in sys.argv[1:] or PIECES:
        y = piece(name)
        save_ogg(OUT / f"{name}.ogg", y, 0.75)
        jump = np.abs(y[0] - y[-1]).max()
        print(f"{name}: {len(y) / SR:.0f} s, seam {jump:.3f}, loudness {np.sqrt((y ** 2).mean()):.2f}", flush=True)
