"""The final music: pieces written out note by note and played with recorded instruments (the FluidR3 sound font, MIT licence).
Run from the repository root: python tools/sound/score.py <folder> [name ...]   (needs numpy, ffmpeg, fluidsynth and FluidR3_GM.sf2; FONT says where it lies)
Every piece grows from one theme, a leap of a fifth up out of the well and steps back down like water (THEME).
A piece is rendered three times in a row and the middle one is kept, so what rings on at the end is there at the start and the loop has no seam."""
import os, pathlib, random, struct, subprocess, sys, tempfile, wave
import numpy as np

FONT = os.environ.get("FONT", "/usr/share/sounds/sf2/FluidR3_GM.sf2")
SR = 44100
TICKS = 480
NAMES = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}

# instrument: program, bank, volume, place from left (0) to right (127), room
BAND = {
    "harp": (46, 0, 120, 44, 70), "box": (10, 0, 118, 84, 85), "flute": (73, 0, 96, 58, 75), "oboe": (68, 0, 104, 72, 70),
    "horn": (60, 0, 92, 46, 80), "violins": (48, 0, 88, 40, 75), "low": (48, 0, 108, 84, 70), "pluck": (45, 0, 96, 78, 60),
    "choir": (52, 0, 74, 64, 95), "bass": (43, 0, 108, 72, 45), "brass": (61, 0, 84, 70, 60), "trombone": (57, 0, 80, 88, 60),
    "dulcimer": (15, 0, 112, 30, 60), "fingers": (33, 0, 96, 64, 15), "timpani": (47, 0, 100, 60, 70), "drums": (0, 128, 100, 64, 40),
}
SLOW = {"violins", "low", "choir", "horn", "flute", "oboe", "trombone", "brass"}      # they swell within a long note

def pitch(name):
    n = NAMES[name[0]] + name.count("#") - name[1:].count("b")
    return n + 12 * (int(name[-1]) + 1)

def line(text):
    """'D5:1 A5:2 -:1' as (start, length, pitch), with - for a rest; | is only for the eye."""
    out, at = [], 0.0
    for w in text.replace("|", " ").split():
        n, long = w.split(":")
        if n != "-": out.append((at, float(long), pitch(n)))
        at += float(long)
    return out

THEME = line("""D5:1 A5:2 G5:.5 F5:.5 | E5:3 C5:1 | C5:1 G5:2 F5:.5 E5:.5 | D5:3 B4:1 |
                D5:1 F5:1.5 E5:.5 D5:1 | C5:2 A4:1 C5:1 | Bb4:1.5 C5:.5 D5:1 F5:1 | E5:4""")
HOME = line("""D5:1 A5:2 G5:.5 F5:.5 | E5:3 C5:1 | C5:1 G5:2 F5:.5 E5:.5 | D5:3 B4:1 |
               D5:1 F5:1.5 G5:.5 A5:1 | G5:2 E5:1 C5:1 | D5:4 | -:4""")
OPEN = line("""A5:1.5 G5:.5 F5:1 C5:1 | G5:2 E5:1 C5:1 | F5:1.5 E5:.5 D5:1 A4:1 | D5:3 C5:.5 D5:.5 |
               F5:1.5 G5:.5 A5:1 C6:1 | G5:3 E5:1 | Bb5:1.5 A5:.5 G5:1 D5:1 | A5:2 C#5:2""")
# chords as written: bass, then the notes above it
C_THEME = ["D3 F4 A4 E5", "A2 E4 G4 C5", "C3 E4 G4 D5", "B2 D4 G4 B4", "Bb2 D4 F4 A4", "A2 C4 F4 A4", "G2 D4 F4 Bb4", "A2 D4 E4 A4"]
C_HOME = C_THEME[:4] + ["Bb2 D4 F4 A4", "C3 E4 G4 C5", "D3 E4 A4 D5", "D3 F#4 A4 E5"]
C_OPEN = ["F2 C4 F4 A4", "E2 C4 E4 G4", "D3 A3 D4 F4", "Bb2 D4 F4 Bb4", "F2 C4 F4 A4", "C3 E4 G4 C5", "G2 D4 G4 Bb4", "A2 C#4 E4 A4"]

class Score:
    def __init__(self, name, bpm):
        self.name, self.bpm, self.parts, self.beats = name, bpm, {}, 0.0
        self.rng = random.Random(name)
    def note(self, who, at, long, p, v, loose=0.012):
        at += self.rng.gauss(0, loose) if loose else 0.0
        self.parts.setdefault(who, []).append((at, max(long, 0.05), int(p), int(min(max(v + self.rng.gauss(0, 3), 1), 127))))
    def tune(self, who, at, notes, v, up=0, short=0.96):
        for a, long, p in notes: self.note(who, at + a, long * short, p + up, v + (6 if a % 4 == 0 else 0) + (4 if long >= 2 else 0))
    def hold(self, who, at, chords, v, bar=4.0, up=0, voices=slice(1, None)):
        for i, c in enumerate(chords):
            for p in map(pitch, c.split()[voices]): self.note(who, at + i * bar, bar * 1.02, p + up, v)
    def bass(self, who, at, chords, v, rhythm=((0, 3.8),), up=0):
        for i, c in enumerate(chords):
            for a, long in rhythm: self.note(who, at + i * 4 + a, long, pitch(c.split()[0]) + up, v - (8 if a else 0))
    def ripple(self, who, at, chords, v, order, step=0.5, up=0, long=1.6):
        for i, c in enumerate(chords):
            tones = [pitch(x) for x in c.split()]; tones += [tones[1] + 12, tones[2] + 12]
            for k, o in enumerate(order):
                if o is not None: self.note(who, at + i * 4 + k * step, long, tones[o] + up, v - (0 if k == 0 else 10 if k % 2 == 0 else 18))
    def beat(self, at, bars, rows):
        """rows: drum key -> sixteenths, 0 to 9 for how loud."""
        for b in range(bars):
            for key, row in rows.items():
                for s, c in enumerate(row):
                    if c not in ". ": self.note("drums", at + b * 4 + s / 4, 0.2, key, 28 + 11 * int(c), 0.006)

def title():
    s = Score("title", 76); s.beats = 36 * 4
    up_down = [0, 1, 2, 3, 4, 3, 2, 1]; still = [0, None, 2, None, 3, None, 4, None]
    # the well before anyone wakes: harp, and the first leap of the theme from far away
    s.ripple("harp", 0, ["D3 F4 A4 E5", "D3 E4 A4 D5"] * 2, 84, still, long=3)
    s.hold("choir", 0, ["D3 A3 E4", "D3 A3 D4"] * 2, 66, voices=slice(0, None))
    s.tune("box", 8, line("D5:1 A5:3 | -:1 G5:.5 F5:.5 E5:2"), 82, 12)
    # one flute
    s.ripple("harp", 16, C_THEME, 72, up_down); s.tune("flute", 16, THEME, 80)
    s.hold("low", 16, C_THEME, 40, up=-12); s.bass("bass", 32, C_THEME[4:], 52)
    # the strings take it over and a horn answers
    s.ripple("harp", 48, C_HOME, 74, up_down); s.tune("violins", 48, HOME, 82); s.tune("oboe", 48, HOME[:12], 60)
    s.hold("low", 48, C_HOME, 54, up=-12); s.bass("bass", 48, C_HOME, 66, ((0, 2.9), (3, 0.9)))
    s.tune("horn", 48, line("-:4 | -:1 A4:1 G4:1 E4:1 | -:4 | -:1 G4:1 A4:1 B4:1 | F4:4 | E4:2 G4:2 | A4:2 F4:1 E4:1 | F#4:4"), 66, short=1.0)
    s.beat(76, 1, {49: "............3..."}); s.tune("timpani", 76, line("D3:1 -:1 D3:.5 D3:.5 D3:1"), 58)
    # out of the well, into the light
    s.ripple("harp", 80, C_OPEN, 84, up_down); s.tune("violins", 80, OPEN, 96); s.tune("violins", 80, OPEN, 74, 12); s.tune("horn", 80, OPEN, 88, -12)
    s.hold("choir", 80, C_OPEN, 72); s.hold("low", 80, C_OPEN, 72, up=-12); s.bass("bass", 80, C_OPEN, 82, ((0, 1.9), (2, 0.9), (3, 0.9)))
    s.ripple("pluck", 80, C_OPEN, 66, [None, 1, None, 2, None, 3, None, 2], long=0.4)
    s.bass("timpani", 80, C_OPEN[:1] + C_OPEN[4:5], 78, ((0, 1),), 12); s.beat(80, 1, {49: "5..............."}); s.beat(96, 1, {49: "4..............."})
    # evening: the music box remembers
    s.ripple("harp", 112, C_HOME, 82, still, long=3); s.tune("box", 112, HOME, 92, 12); s.tune("flute", 128, HOME[12:], 64)
    s.hold("violins", 112, C_HOME, 56); s.bass("bass", 112, C_HOME, 60)
    return s

def battle():
    s = Score("battle", 152); s.beats = 40 * 4
    low = ["D3 D4 F4 A4", "D3 D4 F4 A4", "Bb2 D4 F4 Bb4", "C3 E4 G4 C5"]
    one = low + ["D3 D4 F4 A4", "F2 C4 F4 A4", "G2 D4 G4 Bb4", "A2 C#4 E4 A4"]
    two = ["Bb2 D4 F4 Bb4", "C3 E4 G4 C5", "A2 C4 E4 A4", "D3 D4 F4 A4", "Bb2 D4 F4 Bb4", "C3 E4 G4 C5", "A2 C#4 E4 G4", "A2 C#4 E4 A4"]
    def drive(at, chords, v):                                             # low strings that never stop: 3 + 3 + 2
        for i, c in enumerate(chords):
            root = pitch(c.split()[0]); third = pitch(c.split()[2]) - 12
            while third - root > 12: third -= 12
            for k, p in enumerate([root + 12, root, root, third, root, root, root + 12, root]):
                s.note("pluck", at + i * 4 + k / 2, 0.4, p, v - (0 if k in (0, 3, 6) else 16), 0.006)
                s.note("low", at + i * 4 + k / 2, 0.38, p, v - (4 if k in (0, 3, 6) else 24), 0.006)
                if k in (0, 3, 6): s.note("fingers", at + i * 4 + k / 2, 1.3 if k < 6 else 0.9, root - 12 if root >= 45 else root, v + 4, 0.006)
    def stabs(at, chords, v, who="brass"):
        for i, c in enumerate(chords):
            for a in (0, 1.5, 3):
                for p in map(pitch, c.split()[1:]): s.note(who, at + i * 4 + a, 0.4, p, v - (0 if a == 0 else 8), 0.006)
    kit = {36: "8.....7...8.....", 38: "....8.......8..3", 42: "5.3.5.3.5.3.5.3."}
    big = {36: "9..5..8..5..8...", 38: "....9..3....9.33", 42: "6.4.6.4.6.4.6.4.", 41: "7.....6.....6..."}
    fill = {36: "8...8...8...8...", 38: "5.5.6.6.7.778899", 45: "........7.7.....", 41: "............8.8."}
    # the theme's leap as an alarm
    drive(0, low, 92); s.tune("trombone", 0, line("D4:1 A4:3 | -:4 | D4:1 A4:2 G4:.5 F4:.5 | E4:4"), 96); s.tune("horn", 0, line("D4:1 A4:3 | -:4 | D4:1 A4:2 G4:.5 F4:.5 | E4:4"), 98)
    s.beat(0, 3, {41: "9.....7.....7...", 36: "8.....7.....7..."}); s.beat(12, 1, fill); s.beat(0, 1, {49: "7..............."})
    first = line("""D5:1 A5:1.5 G5:.5 F5:.5 E5:.5 | F5:1.5 D5:1.5 A4:1 | D5:1 F5:1.5 E5:.5 D5:1 | E5:1.5 G5:1.5 C5:1 |
                    D5:1 A5:1.5 G5:.5 F5:.5 G5:.5 | A5:1.5 C6:1.5 A5:1 | Bb5:1 A5:.5 G5:.5 F5:1 G5:1 | A5:3 -:1""")
    second = line("""F5:1.5 D5:1.5 F5:1 | G5:1.5 E5:1.5 G5:1 | A5:2 G5:.5 E5:.5 C5:1 | F5:1 E5:.5 D5:2.5 |
                     F5:1.5 D5:1.5 F5:1 | G5:1.5 A5:1.5 Bb5:1 | A5:1 G5:1 E5:1 C#5:1 | A5:4""")
    # A: the horn, then all of them
    drive(16, one, 92); s.tune("horn", 16, first, 108, -12); s.tune("oboe", 16, first, 74); s.beat(16, 7, kit); s.beat(44, 1, fill); s.beat(16, 1, {49: "7..............."})
    s.ripple("dulcimer", 16, one, 76, [1, 2, 3, 1, 2, 3, 4, 3], long=0.5)
    drive(48, one, 98); s.tune("violins", 48, first, 108); s.tune("violins", 48, first, 84, 12); s.tune("horn", 48, first, 96, -12); stabs(48, one, 84); s.beat(48, 7, big); s.beat(76, 1, fill); s.beat(48, 1, {49: "8..............."})
    # B: wider
    drive(80, two, 94); s.tune("brass", 80, second, 104, -12); s.tune("violins", 80, second, 96); s.hold("choir", 80, two, 88); s.beat(80, 7, big); s.beat(80, 1, {49: "8..............."}); s.beat(96, 1, {49: "7..............."})
    s.beat(108, 1, fill); s.ripple("dulcimer", 80, two, 72, [1, 2, 3, 4, 3, 2, 1, 2], long=0.5)
    # a breath: only the pulse, the dulcimer and the leap in the flute
    drive(112, low, 74); s.ripple("dulcimer", 112, low, 90, [1, 3, 2, 4, 3, 5, 4, 2], long=0.6); s.tune("flute", 112, line("D5:1 A5:3 | -:4 | D5:1 A5:2 G5:.5 F5:.5 | E5:4"), 98)
    s.beat(112, 3, {41: "7.....5.....5...", 42: "4.2.4.2.4.2.4.2."}); s.beat(124, 1, fill)
    # and once more with everything
    drive(128, one, 100); s.tune("violins", 128, first, 112); s.tune("violins", 128, first, 90, 12); s.tune("brass", 128, first, 100, -12); s.hold("choir", 128, one, 84); stabs(128, one, 82, "trombone")
    s.beat(128, 7, big); s.beat(156, 1, fill); s.beat(128, 1, {49: "9..............."}); s.beat(144, 1, {49: "7..............."})
    return s

PIECES = {"title": title, "battle": battle}

def midi(s, path, only=None, times=3):
    def size(n):
        out = [n & 127]
        while n := n >> 7: out.append(n & 127 | 128)
        return bytes(reversed(out))
    def track(events):
        data, last = b"", 0
        for at, _, e in sorted(events, key=lambda x: x[:2]): data += size(at - last) + e; last = at
        data += b"\0\xff\x2f\0"
        return b"MTrk" + struct.pack(">I", len(data)) + data
    tempo = round(60e6 / s.bpm)
    tracks = [track([(0, 0, b"\xff\x51\x03" + tempo.to_bytes(3, "big"))])]
    free = [c for c in range(16) if c != 9]
    for who, notes in s.parts.items():
        ch = 9 if who == "drums" else free.pop(0)
        if only and who not in only: continue
        prog, _, vol, pan, room = BAND[who]
        ev = [(0, 0, bytes([0xC0 | ch, prog]))] + [(0, 1, bytes([0xB0 | ch, a, b])) for a, b in ((7, vol), (10, pan), (91, room), (93, 0), (11, 110))]
        for lap in range(times):
            for at, long, p, v in notes:
                a = max(0, round((at + lap * s.beats) * TICKS)); b = max(a + 10, round((at + long + lap * s.beats) * TICKS))
                ev += [(a, 3, bytes([0x90 | ch, p, v])), (b, 2, bytes([0x80 | ch, p, 0]))]
                if who in SLOW and long >= 1.8:
                    for k in range(9): ev.append((a + (b - a) * k // 9, 1, bytes([0xB0 | ch, 11, int(88 + 34 * np.sin(np.pi * (k + 1) / 10))])))
                elif who in SLOW: ev.append((a, 1, bytes([0xB0 | ch, 11, 110])))
        tracks.append(track(ev))
    path.write_bytes(b"MThd" + struct.pack(">IHHH", 6, 1, len(tracks), TICKS) + b"".join(tracks))

def render(s, only=None):
    """One round of the piece, n x 2, before its loudness is set."""
    with tempfile.TemporaryDirectory() as d:
        d = pathlib.Path(d); midi(s, d / "a.mid", only)
        subprocess.run(["fluidsynth", "-ni", "-q", "-g", "0.35", "-r", str(SR), "-o", "synth.reverb.room-size=0.72", "-o", "synth.reverb.damp=0.35", "-o", "synth.reverb.level=0.55",
                        "-o", "synth.polyphony=512", "-O", "float", "-T", "wav", "-F", str(d / "a.wav"), FONT, str(d / "a.mid")], check=True)
        raw = subprocess.run(["ffmpeg", "-loglevel", "error", "-i", str(d / "a.wav"), "-f", "f32le", "-ac", "2", "-"], check=True, capture_output=True).stdout
    x = np.frombuffer(raw, "<f4").reshape(-1, 2).astype(float)
    n = round(s.beats * 60 / s.bpm * SR)
    y = x[n:2 * n].copy(); k = int(0.03 * SR); go = np.linspace(0, 1, k)[:, None]
    y[-k:] = y[-k:] * (1 - go) + x[n - k:n] * go                          # the rounds differ by a hair: end exactly as the kept one began
    return y

def finish(x, peak=0.85):
    """Rounds the highest peaks off, so that the quiet parts need not be so quiet."""
    x = x / np.percentile(np.abs(x), 99.9) * 0.8
    return np.tanh(x) / np.abs(np.tanh(x)).max() * peak

def save(path, x):
    w = path.with_suffix(".wav")
    with wave.open(str(w), "wb") as f:
        f.setnchannels(2); f.setsampwidth(2); f.setframerate(SR); f.writeframes((x * 32767).astype("<i2").tobytes())
    subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", str(w), "-c:a", "libvorbis", "-q:a", "4", str(path)], check=True)
    w.unlink()

if __name__ == "__main__":
    out = pathlib.Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True)
    for name in sys.argv[2:] or PIECES:
        x = finish(render(PIECES[name]())); save(out / f"{name}.ogg", x)
        print(f"{name}: {len(x) / SR:.1f} s, seam {np.abs(x[0] - x[-1]).max():.3f} (largest step inside {np.abs(np.diff(x, axis=0)).max():.3f})", flush=True)
