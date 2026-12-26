"""The final music: pieces written out note by note and played with recorded instruments (the FluidR3 sound font, MIT licence).
Run from the repository root: python tools/sound/score.py [name ...]   (without names all of them, into godot/assets/audio/music; needs numpy, ffmpeg, fluidsynth and FluidR3_GM.sf2; FONT says where it lies)
PIECES at the end names them all; which one plays when is in action/music.gd.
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
    "dulcimer": (15, 0, 112, 30, 60), "fingers": (33, 0, 96, 64, 15),     "timpani": (47, 0, 100, 60, 70), "drums": (0, 128, 100, 64, 40), "strings": (48, 0, 116, 44, 75), "machine": (25, 128, 68, 64, 25),
    "nylon": (24, 0, 127, 38, 55), "steel": (25, 0, 123, 36, 45), "banjo": (105, 0, 122, 90, 45), "koto": (107, 0, 127, 44, 70), "marimba": (12, 0, 107, 86, 65),
    "vibes": (11, 0, 127, 82, 80), "celesta": (8, 0, 115, 80, 80), "crystal": (98, 0, 68, 88, 90), "bells": (14, 0, 116, 60, 95), "piano": (0, 0, 127, 60, 70), "keys": (4, 0, 70, 40, 55),
    "accordion": (21, 0, 120, 84, 50), "harmonica": (22, 0, 127, 58, 60), "clarinet": (71, 0, 92, 70, 65), "cor": (69, 0, 110, 58, 75), "shawm": (111, 0, 122, 62, 70), "fiddle": (40, 0, 115, 54, 65),
    "cello": (42, 0, 122, 58, 75), "panpipe": (75, 0, 95, 58, 80), "ocarina": (79, 0, 93, 60, 85), "recorder": (74, 0, 101, 60, 70), "shakuhachi": (77, 0, 99, 58, 85), "muted": (59, 0, 110, 74, 65),
    "organ": (19, 0, 91, 64, 90), "glass": (92, 0, 61, 64, 90), "warm": (89, 0, 102, 64, 80), "square": (80, 0, 60, 60, 55), "deep": (38, 0, 113, 64, 10), "tuba": (58, 0, 91, 74, 45),
}
KITS = {"drums", "machine"}
SLOW = {"violins", "strings", "low", "choir", "horn", "flute", "oboe", "trombone", "brass", "accordion", "harmonica", "clarinet", "cor", "shawm", "fiddle", "cello", "panpipe", "ocarina", "recorder", "shakuhachi", "muted"}      # they swell within a long note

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

KINDS = {"": (0, 4, 7), "m": (0, 3, 7), "5": (0, 7, 12), "sus4": (0, 5, 7), "7": (4, 7, 10), "m7": (3, 7, 10), "maj7": (4, 7, 11)}
def chords(text):
    """'Dm Bb F/A' as written chords: the bass low, three notes above it, each as near as can be to the one before."""
    out, last = [], [60, 64, 67]
    for w in text.split():
        w, _, foot = w.partition("/")
        k = 2 if w[1:2] in ("#", "b") else 1
        root = pitch(w[:k] + "4") % 12; low = pitch((foot or w[:k]) + "2")
        ways = [[]]
        for i in KINDS[w[k:]]: ways = [v + [p] for v in ways for p in range(55, 75) if p % 12 == (root + i) % 12]
        ways = [sorted(v) for v in ways if len(set(v)) == 3 and max(v) - min(v) <= 14]
        last = min(ways, key=lambda v: sum(abs(a - b) for a, b in zip(v, last)) + 0.3 * abs(sum(v) / 3 - 63))
        out.append(" ".join("C C# D D# E F F# G G# A A# B".split()[p % 12] + str(p // 12 - 1) for p in [low + 12 if low < 39 else low] + last))
    return out

class Score:
    def __init__(self, name, bpm, bars=0, bar=4):
        self.name, self.bpm, self.parts, self.bar, self.beats = name, bpm, {}, bar, bars * bar
        self.rng = random.Random(name)
    def note(self, who, at, long, p, v, loose=0.012):
        at += self.rng.gauss(0, loose) if loose else 0.0
        self.parts.setdefault(who, []).append((at, max(long, 0.05), int(p), int(min(max(v + self.rng.gauss(0, 3), 1), 127))))
    def tune(self, who, at, notes, v, up=0, short=0.96):
        for a, long, p in notes: self.note(who, at + a, long * short, p + up, v + (6 if a % self.bar == 0 else 0) + (4 if long >= 2 else 0))
    def hold(self, who, at, chords, v, up=0, voices=slice(1, None)):
        bar = self.bar
        for i, c in enumerate(chords):
            for p in map(pitch, c.split()[voices]): self.note(who, at + i * bar, bar * 1.02, p + up, v)
    def bass(self, who, at, chords, v, rhythm=((0, 3.8),), up=0):
        for i, c in enumerate(chords):
            for a, long in rhythm: self.note(who, at + i * self.bar + a, long, pitch(c.split()[0]) + up, v - (8 if a else 0))
    def ripple(self, who, at, chords, v, order, step=0.5, up=0, long=1.6):
        for i, c in enumerate(chords):
            tones = [pitch(x) for x in c.split()]; tones += [tones[1] + 12, tones[2] + 12]
            for k, o in enumerate(order):
                if o is not None: self.note(who, at + i * self.bar + k * step, long, tones[o] + up, v - (0 if k == 0 else 10 if k % 2 == 0 else 18))
    def drive(self, at, chords, v):                                             # low strings that never stop: 3 + 3 + 2
        for i, c in enumerate(chords):
            root = pitch(c.split()[0]); third = pitch(c.split()[2]) - 12
            while third - root > 12: third -= 12
            for k, p in enumerate([root + 12, root, root, third, root, root, root + 12, root]):
                self.note("pluck", at + i * 4 + k / 2, 0.4, p, v - (0 if k in (0, 3, 6) else 16), 0.006)
                self.note("low", at + i * 4 + k / 2, 0.38, p, v - (4 if k in (0, 3, 6) else 24), 0.006)
                if k in (0, 3, 6): self.note("fingers", at + i * 4 + k / 2, 1.3 if k < 6 else 0.9, root - 12 if root >= 45 else root, v + 4, 0.006)
    def beat(self, at, bars, rows, who="drums"):
        """rows: drum key -> sixteenths, 0 to 9 for how loud."""
        for b in range(bars):
            for key, row in rows.items():
                for s, c in enumerate(row):
                    if c not in ". ": self.note(who, at + b * self.bar + s / 4, 0.2, key, 28 + 11 * int(c), 0.006)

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
    def stabs(at, chords, v, who="brass"):
        for i, c in enumerate(chords):
            for a in (0, 1.5, 3):
                for p in map(pitch, c.split()[1:]): s.note(who, at + i * 4 + a, 0.4, p, v - (0 if a == 0 else 8), 0.006)
    kit = {36: "8.....7...8.....", 38: "....8.......8..3", 42: "5.3.5.3.5.3.5.3."}
    big = {36: "9..5..8..5..8...", 38: "....9..3....9.33", 42: "6.4.6.4.6.4.6.4.", 41: "7.....6.....6..."}
    fill = {36: "8...8...8...8...", 38: "5.5.6.6.7.778899", 45: "........7.7.....", 41: "............8.8."}
    # the theme's leap as an alarm
    s.drive(0, low, 92); s.tune("trombone", 0, line("D4:1 A4:3 | -:4 | D4:1 A4:2 G4:.5 F4:.5 | E4:4"), 96); s.tune("horn", 0, line("D4:1 A4:3 | -:4 | D4:1 A4:2 G4:.5 F4:.5 | E4:4"), 98)
    s.beat(0, 3, {41: "9.....7.....7...", 36: "8.....7.....7..."}); s.beat(12, 1, fill); s.beat(0, 1, {49: "7..............."})
    first = line("""D5:1 A5:1.5 G5:.5 F5:.5 E5:.5 | F5:1.5 D5:1.5 A4:1 | D5:1 F5:1.5 E5:.5 D5:1 | E5:1.5 G5:1.5 C5:1 |
                    D5:1 A5:1.5 G5:.5 F5:.5 G5:.5 | A5:1.5 C6:1.5 A5:1 | Bb5:1 A5:.5 G5:.5 F5:1 G5:1 | A5:3 -:1""")
    second = line("""F5:1.5 D5:1.5 F5:1 | G5:1.5 E5:1.5 G5:1 | A5:2 G5:.5 E5:.5 C5:1 | F5:1 E5:.5 D5:2.5 |
                     F5:1.5 D5:1.5 F5:1 | G5:1.5 A5:1.5 Bb5:1 | A5:1 G5:1 E5:1 C#5:1 | A5:4""")
    # A: the horn, then all of them
    s.drive(16, one, 92); s.tune("horn", 16, first, 108, -12); s.tune("oboe", 16, first, 74); s.beat(16, 7, kit); s.beat(44, 1, fill); s.beat(16, 1, {49: "7..............."})
    s.ripple("dulcimer", 16, one, 76, [1, 2, 3, 1, 2, 3, 4, 3], long=0.5)
    s.drive(48, one, 98); s.tune("violins", 48, first, 108); s.tune("violins", 48, first, 84, 12); s.tune("horn", 48, first, 96, -12); stabs(48, one, 84); s.beat(48, 7, big); s.beat(76, 1, fill); s.beat(48, 1, {49: "8..............."})
    # B: wider
    s.drive(80, two, 94); s.tune("brass", 80, second, 104, -12); s.tune("violins", 80, second, 96); s.hold("choir", 80, two, 88); s.beat(80, 7, big); s.beat(80, 1, {49: "8..............."}); s.beat(96, 1, {49: "7..............."})
    s.beat(108, 1, fill); s.ripple("dulcimer", 80, two, 72, [1, 2, 3, 4, 3, 2, 1, 2], long=0.5)
    # a breath: only the pulse, the dulcimer and the leap in the flute
    s.drive(112, low, 74); s.ripple("dulcimer", 112, low, 90, [1, 3, 2, 4, 3, 5, 4, 2], long=0.6); s.tune("flute", 112, line("D5:1 A5:3 | -:4 | D5:1 A5:2 G5:.5 F5:.5 | E5:4"), 98)
    s.beat(112, 3, {41: "7.....5.....5...", 42: "4.2.4.2.4.2.4.2."}); s.beat(124, 1, fill)
    # and once more with everything
    s.drive(128, one, 100); s.tune("violins", 128, first, 112); s.tune("violins", 128, first, 90, 12); s.tune("brass", 128, first, 100, -12); s.hold("choir", 128, one, 84); stabs(128, one, 82, "trombone")
    s.beat(128, 7, big); s.beat(156, 1, fill); s.beat(128, 1, {49: "9..............."}); s.beat(144, 1, {49: "7..............."})
    return s

# In each piece below, a and b are the chords of the two halves, tune and other their melodies, and the numbers are bars.
UP_DOWN = [0, 1, 2, 3, 4, 3, 2, 1]
STILL = [0, None, 2, None, 3, None, 4, None]

def ruins():
    s = Score("ruins", 84, 36); B = s.bar
    a, b = chords("Em D A Em C G/B Am7 B"), chords("G D/F# Em C G D Am7 Bsus4")
    tune = line("E5:1 B5:2 A5:.5 G5:.5 | F#5:3 D5:1 | C#5:1 E5:2 F#5:1 | E5:3 -:1 | G5:1 E5:1.5 D5:.5 C5:1 | D5:2 B4:1 D5:1 | C5:1.5 D5:.5 E5:1 G5:1 | F#5:4")
    other = line("B5:2 D6:1 B5:1 | A5:3 F#5:1 | G5:1.5 F#5:.5 E5:1 B4:1 | E5:3 D5:1 | B4:1 D5:1 G5:2 | F#5:1.5 G5:.5 A5:2 | C6:1 B5:1 A5:1 G5:1 | F#5:2 E5:2")
    soft = {70: "3.1.2.1.3.1.2.1.", 41: "5.........3....."}
    s.ripple("nylon", 0, a[:4], 74, UP_DOWN); s.hold("warm", 0, a[:4], 48)
    s.ripple("nylon", 4 * B, a, 74, UP_DOWN); s.tune("panpipe", 4 * B, tune, 84); s.hold("warm", 4 * B, a, 46); s.bass("bass", 8 * B, a[4:], 58)
    s.ripple("nylon", 12 * B, a, 76, UP_DOWN); s.tune("clarinet", 12 * B, tune, 84); s.tune("cello", 12 * B, line("E4:4 | F#4:2 A4:2 | A4:3 G4:1 | G4:4 | E4:4 | G4:2 D4:2 | E4:2 G4:2 | F#4:2 D#4:2"), 70); s.bass("bass", 12 * B, a, 64, ((0, 1.9), (2.5, 1.4))); s.beat(12 * B, 8, soft)
    s.ripple("nylon", 20 * B, b, 80, UP_DOWN); s.ripple("harp", 20 * B, b, 70, [None, 3, None, 4, None, 5, None, 4]); s.tune("strings", 20 * B, other, 88); s.tune("panpipe", 20 * B, other, 74); s.hold("low", 20 * B, b, 58, -12); s.bass("bass", 20 * B, b, 72, ((0, 1.9), (2.5, 1.4))); s.beat(20 * B, 8, soft)
    s.ripple("nylon", 28 * B, a, 70, STILL, long=2.5); s.tune("ocarina", 28 * B, tune, 80); s.hold("warm", 28 * B, a, 48); s.bass("bass", 28 * B, a, 54)
    return s

def village():
    s = Score("village", 104, 44); B = s.bar
    a, b = chords("G D/F# Em C G C Am7 D"), chords("C D Bm Em C G/B Am7 D")
    tune = line("G4:1 D5:2 C5:.5 B4:.5 | A4:3 F#4:1 | G4:1 B4:1 E5:1.5 D5:.5 | E5:1 C5:1 G4:2 | B4:1 D5:1.5 C5:.5 B4:1 | C5:1 E5:1 G5:2 | E5:1 D5:.5 C5:.5 A4:1 C5:1 | D5:3 -:1")
    other = line("E5:1.5 D5:.5 C5:1 E5:1 | F#5:1.5 E5:.5 D5:2 | D5:1 F#5:1 B5:1.5 A5:.5 | G5:3 E5:1 | E5:1 G5:1 E5:1 C5:1 | D5:1.5 B4:.5 G4:2 | A4:1 C5:1 E5:1 G5:1 | F#5:2 D5:2")
    strum = [0, None, 2, 3, None, 3, 2, 3]; skip = {36: "5.......4.2.....", 54: "..2.4..2..2.4..2", 70: "2.1.2.1.2.1.2.1."}
    two = ((0, 0.9), (2, 0.9))
    s.ripple("steel", 0, a[:4], 78, strum, long=1); s.beat(0, 4, {54: "..2.4..2..2.4..2"})
    for at, who, v in ((4, "clarinet", 84), (12, "fiddle", 90), (36, "fiddle", 92)):
        s.ripple("steel", at * B, a, 78, strum, long=1); s.bass("bass", at * B, a, 76, two); s.tune(who, at * B, tune, v); s.beat(at * B, 8, skip)
    s.hold("accordion", 12 * B, a, 50); s.ripple("marimba", 12 * B, a, 70, [None, 3, None, 4, None, 3, None, 5], long=0.4)
    for at in (20, 28):
        s.ripple("steel", at * B, b, 80, strum, long=1); s.bass("bass", at * B, b, 78, two); s.beat(at * B, 8, skip); s.hold("accordion", at * B, b, 54)
    s.tune("accordion", 20 * B, other, 88); s.tune("fiddle", 28 * B, other, 92); s.tune("recorder", 28 * B, other, 74, 12); s.ripple("banjo", 28 * B, b, 66, [1, 2, 3, 2, 4, 2, 3, 2], long=0.5)
    s.tune("recorder", 36 * B, tune, 80, 12); s.hold("accordion", 36 * B, a, 52); s.ripple("banjo", 36 * B, a, 66, [1, 2, 3, 2, 4, 2, 3, 2], long=0.5)
    return s

def sea():
    s = Score("sea", 98, 52, 3); B = s.bar
    a, b = chords("D E/D D A/C# Bm E/G# D D"), chords("G A F#m Bm G A D A")
    tune = line("D5:1 A5:2 | G#5:2 E5:1 | F#5:2 D5:1 | C#5:3 | D5:1 F#5:1 B5:1 | B5:2 G#5:1 | A5:3 | A5:2 -:1")
    other = line("B5:2 D6:1 | C#6:2 A5:1 | A5:1 F#5:1 C#5:1 | D5:3 | B4:1 D5:1 G5:1 | E5:1 A5:1 C#6:1 | D6:2 A5:1 | C#6:2 -:1")
    wave_, drops = [0, 1, 2, 3, 4, 3], [None, None, 4, None, 5, None]; swell = {70: "1.2.3.2.1.1.", 41: "4..........."}
    s.ripple("harp", 0, a[:4], 74, wave_); s.hold("warm", 0, a[:4], 48)
    s.ripple("harp", 4 * B, a, 74, wave_); s.tune("clarinet", 4 * B, tune, 82); s.hold("warm", 4 * B, a, 46)
    s.ripple("harp", 12 * B, a, 76, wave_); s.ripple("vibes", 12 * B, a, 62, drops, long=2); s.tune("cor", 12 * B, tune, 84); s.tune("cello", 12 * B, line("F#4:3 | B4:3 | A4:3 | E4:3 | F#4:3 | E4:3 | F#4:2 E4:1 | D4:3"), 68); s.bass("bass", 12 * B, a, 62, ((0, 2.7),))
    for at in (20, 28): s.ripple("harp", at * B, b, 80, wave_); s.bass("bass", at * B, b, 72, ((0, 1.8), (2, 0.9))); s.hold("low", at * B, b, 60, -12); s.beat(at * B, 8, swell)
    s.tune("strings", 20 * B, other, 86); s.tune("strings", 28 * B, other, 92); s.tune("horn", 28 * B, other, 78, -12); s.ripple("vibes", 28 * B, b, 66, drops, long=2); s.beat(20 * B, 1, {49: "3..........."}); s.beat(28 * B, 1, {49: "4..........."})
    s.ripple("harp", 36 * B, a, 74, wave_); s.tune("accordion", 36 * B, tune, 76); s.ripple("vibes", 36 * B, a, 60, drops, long=2); s.bass("bass", 36 * B, a, 62, ((0, 2.7),)); s.beat(36 * B, 8, swell)
    s.ripple("harp", 44 * B, a, 54, [0, None, 2, None, 3, None], long=2.5); s.tune("vibes", 44 * B, tune, 80); s.hold("warm", 44 * B, a, 48)
    return s

def railway():
    s = Score("railway", 112, 44); B = s.bar
    a, b = chords("Cm F Cm F Eb Bb Cm G"), chords("Ab Bb Cm F Ab Bb G G")
    tune = line("C5:1 G5:1.5 F5:.5 Eb5:.5 D5:.5 | C5:1 A4:1 F5:2 | G5:1 Eb5:1 C5:1 Eb5:1 | F5:3 -:1 | G5:1.5 Bb5:.5 G5:1 Eb5:1 | F5:1 D5:1 Bb4:2 | C5:.5 D5:.5 Eb5:1 G5:1 C5:1 | D5:3 B4:1")
    other = line("C5:1.5 Eb5:.5 Ab5:2 | Bb5:1 Ab5:.5 F5:.5 D5:2 | Eb5:1 G5:1 C6:2 | A5:3 F5:1 | Ab5:1 G5:.5 F5:.5 Eb5:1 C5:1 | D5:1 F5:1 Bb5:2 | G5:1 D5:1 B4:1 D5:1 | G5:4")
    wheels = {38: "2.113.112.113.11", 36: "5...3...5...3...", 42: "..2...2...2...2."}; roll = [1, 2, 3, 1, 2, 3, 4, 3]; two = ((0, 0.9), (2, 0.9))
    s.beat(0, 4, {38: "2.113.112.113.11"}); s.ripple("banjo", 0, a[:4], 72, roll, long=0.5); s.bass("bass", 8, a[2:4], 78, two)
    for at, who, v in ((4, "harmonica", 84), (12, "clarinet", 88), (36, "harmonica", 90)):
        s.ripple("banjo", at * B, a, 70, roll, long=0.5); s.bass("bass", at * B, a, 82, two); s.beat(at * B, 8, wheels); s.tune(who, at * B, tune, v)
    s.ripple("accordion", 12 * B, a, 66, [None, 2, None, 3, None, 2, None, 3], long=0.3); s.ripple("accordion", 12 * B, a, 66, [None, 3, None, 1, None, 3, None, 1], long=0.3)
    s.ripple("steel", 20 * B, b, 76, UP_DOWN); s.bass("bass", 20 * B, b, 78, ((0, 1.9), (2.5, 1.2))); s.tune("fiddle", 20 * B, other, 86); s.hold("accordion", 20 * B, b, 50); s.beat(20 * B, 8, {38: "1.112.111.112.11", 36: "5.......4......."})
    s.ripple("banjo", 28 * B, b, 72, roll, long=0.5); s.bass("tuba", 28 * B, b, 84, two); s.bass("bass", 28 * B, b, 82, two); s.tune("fiddle", 28 * B, other, 90); s.tune("horn", 28 * B, other, 88, -12); s.hold("accordion", 28 * B, b, 56); s.beat(28 * B, 8, wheels); s.beat(28 * B, 1, {49: "5..............."})
    s.tune("fiddle", 36 * B, tune, 78); s.bass("tuba", 36 * B, a, 80, two); s.hold("accordion", 36 * B, a, 50)
    return s

def capital():
    s = Score("capital", 88, 36); B = s.bar
    a, b = chords("Am Bb Am G Am Bb F E"), chords("F C/E Dm Am F Bb E E")
    tune = line("A4:1 E5:2 D5:.5 C5:.5 | Bb4:3 D5:1 | C5:1 E5:1 A5:1.5 G5:.5 | G5:1 D5:1 B4:2 | A4:1 E5:2 F5:.5 E5:.5 | D5:1.5 F5:.5 Bb5:2 | A5:1 F5:1 C5:1 A4:1 | B4:2 G#4:2")
    other = line("C5:2 F5:1.5 G5:.5 | G5:2 E5:1 C5:1 | D5:1.5 E5:.5 F5:1 A5:1 | E5:4 | A5:1.5 G5:.5 F5:1 C5:1 | D5:2 Bb4:1 D5:1 | E5:2 B4:1 D5:1 | E5:4")
    tick = {76: "4...2...4...2...", 77: "..2...2...2...2."}; march = {**tick, 38: "4..23.3.4..23.22", 41: "6.......5......."}
    s.beat(0, 4, tick); s.hold("violins", 0, a[:4], 42, 12); s.tune("celesta", 0, line("-:2 E6:1 -:1 | -:4 | -:2 E6:1 -:1 | -:4"), 66)
    s.tune("muted", 4 * B, tune, 86); s.beat(4 * B, 8, tick); s.hold("violins", 4 * B, a, 46); s.bass("bass", 4 * B, a, 62, ((0, 0.9), (2, 0.9))); s.ripple("pluck", 4 * B, a, 66, [None, None, 1, None, None, None, 2, None], long=0.4)
    s.tune("cor", 12 * B, tune, 86); s.tune("horn", 12 * B, tune, 80, -12); s.beat(12 * B, 8, march); s.hold("low", 12 * B, a, 62, -12); s.bass("bass", 12 * B, a, 74, ((0, 0.9), (2, 0.9))); s.ripple("pluck", 12 * B, a, 74, [0, None, 1, 2, 0, None, 3, 2], long=0.4)
    s.tune("strings", 20 * B, other, 94); s.tune("horn", 20 * B, other, 84, -12); s.hold("choir", 20 * B, b, 68); s.hold("low", 20 * B, b, 68, -12); s.bass("tuba", 20 * B, b, 82, ((0, 1.8), (2, 1.8))); s.beat(20 * B, 8, march); s.beat(20 * B, 1, {49: "5..............."})
    s.tune("celesta", 28 * B, tune, 88, 12); s.beat(28 * B, 8, tick); s.hold("violins", 28 * B, a, 46); s.bass("bass", 28 * B, a, 60, ((0, 0.9), (2, 0.9)))
    return s

def road():
    s = Score("road", 98, 44); B = s.bar
    a, b = chords("D C G D D C G A"), chords("Bm G D A Bm G C C")
    tune = line("D5:1 A5:2 G5:.5 F#5:.5 | E5:3 C5:1 | D5:1 G5:1 B5:1.5 A5:.5 | A5:3 F#5:1 | D5:.5 E5:.5 F#5:1 A5:2 | G5:1.5 E5:.5 C5:2 | B4:1 D5:1 G5:1 B5:1 | A5:3 -:1")
    other = line("B5:1.5 A5:.5 F#5:1 D5:1 | B5:1 D6:1 B5:1 G5:1 | A5:1.5 G5:.5 F#5:1 D5:1 | E5:3 C#5:1 | D5:1 F#5:1 B5:2 | D6:1.5 B5:.5 G5:2 | G5:1 E5:1 C5:1 E5:1 | G5:4")
    step = {36: "6.....2.5.......", 39: "....1.......1...", 70: "3.1.2.1.3.1.2.1.", 54: "....3.......3..."}; walk = ((0, 1.4), (1.5, 0.5), (2, 1.4))
    pick = [0, 2, 3, 2, 1, 3, 2, 3]
    s.ripple("steel", 0, a[:4], 80, pick, long=1.4); s.beat(8, 2, {70: "3.1.2.1.3.1.2.1."})
    for at, c in ((4, a), (12, a), (20, b), (28, b), (36, a)): s.ripple("steel", at * B, c, 80, pick, long=1.4); s.bass("bass", at * B, c, 78, walk); s.beat(at * B, 8, step)
    s.tune("recorder", 4 * B, tune, 84)
    s.tune("fiddle", 12 * B, tune, 88); s.ripple("dulcimer", 12 * B, a, 68, [None, 4, None, 3, None, 5, None, 4], long=0.7); s.hold("warm", 12 * B, a, 50)
    s.tune("horn", 20 * B, other, 90, -12); s.hold("low", 20 * B, b, 62, -12); s.ripple("dulcimer", 20 * B, b, 66, [None, 4, None, 3, None, 5, None, 4], long=0.7)
    s.tune("strings", 28 * B, other, 96); s.tune("recorder", 28 * B, other, 76); s.tune("horn", 28 * B, other, 88, -12); s.hold("low", 28 * B, b, 70, -12); s.beat(28 * B, 1, {49: "5..............."})
    s.tune("recorder", 36 * B, tune, 88); s.tune("cello", 36 * B, line("F#4:4 | G4:3 E4:1 | D4:2 G4:2 | F#4:3 A4:1 | A4:4 | G4:2 E4:2 | G4:2 D4:2 | E4:3 -:1"), 72); s.hold("warm", 36 * B, a, 50)
    return s

def salvador():
    s = Score("salvador", 104, 44); B = s.bar
    a, b = chords("D C D C G D/F# C D"), chords("G A D Bm G C D D")
    tune = line("F#5:.5 A5:.5 -:.5 A5:.5 B5:.5 A5:.5 F#5:1 | G5:1.5 E5:.5 C5:2 | D5:1 A5:1.5 G5:.5 F#5:.5 E5:.5 | E5:2 -:2 | B5:1.5 A5:.5 G5:.5 B4:.5 D5:1 | F#5:1 A5:1 D5:2 | E5:.5 G5:.5 -:.5 G5:.5 E5:1 C5:1 | D5:3 -:1")
    other = line("B5:1 D6:1.5 B5:.5 G5:1 | C#6:1.5 B5:.5 A5:2 | A5:1 F#5:.5 A5:1.5 D5:1 | F#5:3 -:1 | G5:1 B5:1 D6:1 B5:1 | C6:1.5 G5:.5 E5:2 | F#5:.5 G5:.5 A5:1 F#5:1 E5:1 | D5:3 -:1")
    # the bell pattern of ijexa on two agogos, congas and a low drum on the second beat
    hands = {67: "4.4.......4.4...", 68: ".....4.4......4.", 63: "3..3..2.3..3..2.", 64: "..4...5...4..55.", 41: "3.......6.......", 70: "2.112.112.112.11"}
    strum = [0, 2, None, 3, 1, None, 3, 2]; low = ((0, 1.3), (1.5, 0.5), (2, 1.3), (3.5, 0.5))
    s.beat(0, 4, {67: "4.4.......4.4...", 68: ".....4.4......4.", 70: "2.112.112.112.11"}); s.ripple("nylon", 0, a[:4], 80, strum, long=0.8)
    for at, c in ((4, a), (12, a), (20, b), (28, b), (36, a)): s.beat(at * B, 8, hands); s.ripple("nylon", at * B, c, 80, strum, long=0.8); s.bass("fingers", at * B, c, 80, low)
    s.tune("flute", 4 * B, tune, 88); s.tune("marimba", 12 * B, tune, 92); s.tune("flute", 12 * B, tune, 78); s.hold("warm", 12 * B, a, 48)
    s.tune("clarinet", 20 * B, other, 88); s.hold("warm", 20 * B, b, 50); s.ripple("marimba", 20 * B, b, 72, [None, 3, 4, None, 3, None, 5, 4], long=0.4)
    s.tune("strings", 28 * B, other, 90); s.tune("flute", 28 * B, other, 84); s.tune("brass", 28 * B, other, 78, -12); s.ripple("marimba", 28 * B, b, 76, [None, 3, 4, None, 3, None, 5, 4], long=0.4); s.beat(28 * B, 1, {49: "5..............."})
    s.tune("flute", 36 * B, tune, 90); s.ripple("marimba", 36 * B, a, 74, [None, 3, 4, None, 3, None, 5, 4], long=0.4); s.hold("warm", 36 * B, a, 48)
    return s

def istanbul():
    s = Score("istanbul", 116, 52, 3.5); B = s.bar                          # seven eighths, 2 + 2 + 3
    a, b = chords("D D Eb D Gm Cm Eb D"), chords("Gm D Cm Gm Eb Cm D D")
    tune = line("D5:1 A5:1.5 G5:.5 F#5:.5 | F#5:1 Eb5:1 D5:1.5 | G5:1 Bb5:1 G5:.5 Eb5:1 | D5:3.5 | Bb5:1 A5:1 G5:.5 D5:1 | C5:1 Eb5:1 G5:1.5 | G5:.5 F#5:.5 Eb5:1 Bb4:1.5 | D5:3.5")
    other = line("D6:1.5 C6:.5 Bb5:1.5 | A5:1.5 F#5:.5 A5:1.5 | G5:1 Eb5:1 C5:1.5 | D5:3.5 | Bb5:1 G5:1 Eb5:1.5 | C5:1 Eb5:1 G5:1.5 | F#5:1 A5:1 C6:1.5 | A5:3.5")
    limp = {41: "7...3...6.....", 64: "....5.......4.", 63: "..2.....2.2..2", 54: "3.1.3.1.3.1.1."}; run = [0, 2, 1, 3, 2, 4, 3]; foot = ((0, 0.9), (1, 0.9), (2, 1.3))
    s.beat(0, 4, {54: "3.1.3.1.3.1.1.", 41: "6......."}); s.ripple("dulcimer", 0, a[:4], 80, run, long=0.8); s.hold("low", 0, ["D3 A3 D4"] * 4, 50, -12, slice(0, None))
    for at, c in ((4, a), (12, a), (20, b), (28, a), (36, b), (44, a)): s.beat(at * B, 8, limp); s.ripple("dulcimer", at * B, c, 76, run, long=0.8); s.bass("bass", at * B, c, 80, foot)
    s.tune("clarinet", 4 * B, tune, 88); s.tune("cor", 12 * B, tune, 88); s.tune("fiddle", 12 * B, tune, 74); s.hold("low", 12 * B, a, 54, -12)
    s.tune("fiddle", 20 * B, other, 92); s.hold("low", 20 * B, b, 58, -12)
    s.tune("shawm", 28 * B, tune, 80); s.hold("low", 28 * B, a, 58, -12)
    s.tune("strings", 36 * B, other, 96); s.tune("cello", 36 * B, other, 84, -12); s.hold("low", 36 * B, b, 66, -12); s.beat(36 * B, 1, {49: "5............."})
    s.tune("clarinet", 44 * B, tune, 88); s.hold("warm", 44 * B, a, 48)
    return s

def castle():
    s = Score("castle", 110, 52, 3); B = s.bar
    a, b = chords("F G/F F C/E Dm Bb C C"), chords("Bb C Am Dm Bb F/A Gm C")
    tune = line("F5:1 C6:2 | B5:2 G5:1 | A5:2 F5:1 | G5:3 | F5:1 A5:1 D6:1 | D6:2 Bb5:1 | C6:1 G5:1 E5:1 | G5:3")
    other = line("D6:2 F5:1 | E5:1 G5:1 C6:1 | C6:2 A5:1 | F5:3 | D5:1 F5:1 Bb5:1 | A5:2 C6:1 | Bb5:1 A5:1 G5:1 | C6:3")
    waltz = ((0, 0.9),)
    def pah(who, at, c, v):
        for k in (1, 2, 3): s.ripple(who, at, c, v, [None, None, k, None, k, None], long=0.5)
    s.tune("celesta", 0, line("F5:1 C6:2 | B5:2 G5:1 | A5:2 F5:1 | G5:3"), 78, 12); s.hold("warm", 0, a[:4], 46)
    s.tune("oboe", 4 * B, tune, 84); pah("pluck", 4 * B, a, 66); s.bass("bass", 4 * B, a, 68, waltz)
    s.tune("strings", 12 * B, tune, 86); s.ripple("harp", 12 * B, a, 72, [0, 1, 2, 3, 4, 3]); pah("pluck", 12 * B, a, 68); s.bass("bass", 12 * B, a, 72, waltz); s.ripple("celesta", 12 * B, a, 60, [None, None, None, None, 4, 5], long=1)
    s.tune("clarinet", 20 * B, other, 86); s.ripple("harp", 20 * B, b, 72, [0, 1, 2, 3, 4, 3]); s.bass("bass", 20 * B, b, 68, waltz); s.hold("low", 20 * B, b, 54, -12)
    s.tune("strings", 28 * B, other, 98); s.tune("horn", 28 * B, other, 86, -12); s.ripple("harp", 28 * B, b, 82, [0, 1, 2, 3, 4, 3]); pah("pluck", 28 * B, b, 74); s.hold("choir", 28 * B, b, 62); s.bass("bass", 28 * B, b, 80, waltz); s.beat(28 * B, 8, {81: "3...1...1...", 41: "5..........."}); s.beat(28 * B, 1, {49: "5..........."})
    s.tune("strings", 36 * B, tune, 92); s.tune("flute", 36 * B, tune, 80, 12); s.ripple("harp", 36 * B, a, 76, [0, 1, 2, 3, 4, 3]); pah("pluck", 36 * B, a, 70); s.hold("low", 36 * B, a, 60, -12); s.bass("bass", 36 * B, a, 76, waltz)
    s.tune("box", 44 * B, tune, 86, 12); s.ripple("harp", 44 * B, a, 66, [0, None, 2, None, 3, None], long=2); s.hold("warm", 44 * B, a, 44)
    return s

def svalbard():
    s = Score("svalbard", 66, 28); B = s.bar
    a, b = chords("Bm G Bm G Em Bm G F#"), chords("D A/C# Em G D A F# F#")
    tune = line("B4:1 F#5:3 | E5:.5 D5:.5 B4:3 | B4:1 F#5:2 G5:.5 F#5:.5 | D5:4 | G5:1 B5:2 A5:.5 G5:.5 | F#5:3 D5:1 | B4:2 D5:1 E5:1 | C#5:4")
    other = line("F#5:2 A5:2 | E5:3 C#5:1 | G5:2 E5:1 B4:1 | D5:4 | A5:2 F#5:1 D5:1 | E5:2 A5:2 | A#5:2 F#5:2 | F#5:4")
    flakes = [None, 5, None, None, 4, None, 3, None]
    s.hold("glass", 0, a[:4], 60); s.ripple("crystal", 0, a[:4], 66, flakes, long=2.5)
    s.hold("glass", 4 * B, a, 56); s.ripple("crystal", 4 * B, a, 58, flakes, long=2.5); s.tune("ocarina", 4 * B, tune, 82)
    s.tune("cello", 12 * B, other, 90, -12); s.hold("violins", 12 * B, b, 52); s.ripple("harp", 12 * B, b, 74, UP_DOWN); s.bass("bass", 12 * B, b, 62); s.hold("choir", 16 * B, b[4:], 58)
    s.tune("strings", 20 * B, tune, 78, 12); s.tune("cello", 20 * B, tune, 80, -12); s.hold("choir", 20 * B, a, 52); s.ripple("crystal", 20 * B, a, 62, flakes, long=2.5); s.ripple("harp", 20 * B, a, 66, STILL, long=2.5); s.bass("bass", 20 * B, a, 60)
    return s

def kyoto():
    s = Score("kyoto", 74, 32); B = s.bar
    a, b = chords("D5 Ebmaj7 D5 Ebmaj7 Gm Ebmaj7 Asus4 D5"), chords("Bbmaj7 Ebmaj7 Gm D5 Bbmaj7 Cm Ebmaj7 D5")
    tune = line("D5:1 A5:2 G5:1 | Eb5:3 D5:1 | D5:1 G5:1 A5:2 | Bb5:1 A5:.5 G5:.5 Eb5:2 | G5:1.5 A5:.5 Bb5:1 D6:1 | D6:1 Bb5:1 G5:2 | A5:2 G5:1 D5:1 | D5:4")
    other = line("D6:2 A5:1 Bb5:1 | G5:3 Eb5:1 | D5:1 G5:1 Bb5:2 | A5:4 | Bb5:1.5 A5:.5 F5:1 D5:1 | Eb5:1 G5:1 C6:2 | Bb5:1 G5:1 Eb5:1 G5:1 | A5:4")
    fall = [5, 4, 3, None, 2, None, 1, None]; wood = {41: "6...........3...", 76: "........2.....1."}; big = {41: "7.....4.6...4.4.", 45: "......3.......3.", 76: "....2.......2..."}
    s.ripple("koto", 0, a[:4], 82, [0, None, 1, 2, 3, None, None, None], long=2.5); s.beat(0, 4, {41: "5..............."})
    s.tune("shakuhachi", 4 * B, tune, 84); s.ripple("koto", 4 * B, a, 72, [0, None, 2, None, 3, None, 4, None], long=2); s.beat(4 * B, 8, {41: "4..............."})
    s.tune("koto", 12 * B, tune, 94); s.ripple("harp", 12 * B, a, 66, STILL, long=2); s.tune("cello", 12 * B, line("A4:4 | G4:4 | A4:3 F4:1 | G4:4 | Bb4:4 | G4:2 Eb4:2 | E4:4 | A4:4"), 66, -12); s.beat(12 * B, 8, wood)
    s.tune("strings", 20 * B, other, 90); s.tune("shakuhachi", 20 * B, other, 78); s.ripple("koto", 20 * B, b, 78, fall, long=1.5); s.hold("low", 20 * B, b, 62, -12); s.bass("bass", 20 * B, b, 72, ((0, 2.8), (3, 0.9))); s.beat(20 * B, 8, big)
    s.tune("shakuhachi", 28 * B, tune[:12], 76); s.ripple("koto", 28 * B, a[:3] + ["D3 A3 D4 A4"], 72, [0, None, 1, 2, 3, None, None, None], long=2.5)
    return s

def berlin():
    s = Score("berlin", 118, 48); B = s.bar
    a, b = chords("Am Am F F Dm Dm G E"), chords("F G Am C F G E E")
    tune = line("A4:1 E5:2 D5:.5 C5:.5 | C5:1 B4:1 E5:2 | C5:1 F5:2 E5:.5 C5:.5 | A4:4 | D5:1 A5:2 G5:.5 F5:.5 | E5:1 F5:1 D5:2 | G5:1 B5:1.5 A5:.5 G5:1 | G#5:2 E5:2")
    other = line("A5:1.5 G5:.5 F5:2 | B5:1.5 A5:.5 G5:2 | C6:2 B5:1 A5:1 | G5:3 E5:1 | F5:1 A5:1 C6:2 | D6:1 B5:1 G5:2 | B5:1 G#5:1 E5:1 D5:1 | E5:4")
    club = {36: "8...8...8...8...", 42: "2.4.2.4.2.4.2.42", 39: "....4.......4..."}; thin = {36: "6...6...6...6...", 42: "..3...3...3...3."}
    pulse = ((0, 0.4), (0.5, 0.4), (1, 0.4), (1.5, 0.4), (2, 0.4), (2.5, 0.4), (3, 0.4), (3.5, 0.4)); arp = [1, 2, 3, 4, 3, 2, 1, 3, 2, 4, 3, 5, 4, 3, 2, 3]
    s.beat(0, 8, thin, "machine"); s.bass("deep", 0, a, 74, pulse); s.ripple("keys", 16, a[4:], 62, arp, 0.25, long=0.3)
    for at, c in ((8, a), (16, a), (24, b), (32, b), (40, a)): s.beat(at * B, 8, club, "machine"); s.bass("deep", at * B, c, 82, pulse); s.ripple("keys", at * B, c, 66, arp, 0.25, long=0.3)
    s.tune("muted", 8 * B, tune, 88); s.tune("strings", 16 * B, tune, 88); s.tune("square", 16 * B, tune, 72); s.hold("warm", 16 * B, a, 56)
    s.tune("square", 24 * B, other, 80); s.hold("warm", 24 * B, b, 58); s.tune("strings", 32 * B, other, 96); s.tune("square", 32 * B, other, 74); s.hold("low", 32 * B, b, 64, -12); s.beat(32 * B, 1, {49: "6..............."}, "machine")
    s.tune("muted", 40 * B, tune, 88); s.hold("violins", 40 * B, a, 52)
    return s

def severity():
    s = Score("severity", 72, 28); B = s.bar
    a, b = chords("Gm Eb Cm D Gm Eb Cm D"), chords("Cm Gm D Gm Cm F Bb D")
    tune = line("G4:1 D5:2 C5:.5 Bb4:.5 | Bb4:2 G4:1 Eb5:1 | C5:1 Eb5:1 C5:1 G4:1 | A4:3 F#4:1 | G4:1 D5:2 Eb5:.5 D5:.5 | G5:2 Eb5:1 Bb4:1 | C5:1 Eb5:1 G5:1 Eb5:1 | D5:4")
    other = line("Eb5:2 G5:1 Eb5:1 | D5:3 Bb4:1 | A4:1 C5:1 F#5:1 A5:1 | G5:4 | C5:1 Eb5:1 G5:2 | A5:1.5 G5:.5 F5:2 | F5:1 D5:1 Bb4:1 D5:1 | F#5:2 D5:2")
    law = {41: "8.......5.....4.", 38: "....2..12...2222"}
    s.hold("organ", 0, a[:4], 58); s.tune("bells", 0, line("G4:4 | -:4 | G4:4 | D4:4"), 78); s.beat(0, 4, {41: "7..............."})
    s.hold("organ", 4 * B, a, 52); s.tune("horn", 4 * B, tune, 92); s.bass("bass", 4 * B, a, 68); s.beat(4 * B, 8, {41: "7.......4......."})
    s.hold("choir", 12 * B, b, 84); s.tune("choir", 12 * B, other, 92); s.tune("strings", 12 * B, other, 84); s.hold("low", 12 * B, b, 70, -12); s.bass("bass", 12 * B, b, 78, ((0, 1.9), (2, 1.9))); s.beat(12 * B, 8, law)
    s.hold("organ", 20 * B, a, 64); s.tune("trombone", 20 * B, tune, 92); s.tune("strings", 20 * B, tune, 94, 12); s.hold("choir", 20 * B, a, 76); s.hold("low", 20 * B, a, 70, -12); s.bass("tuba", 20 * B, a, 84, ((0, 1.9), (2, 1.9))); s.beat(20 * B, 8, law); s.tune("bells", 20 * B, line("G4:4 | -:4 | -:4 | -:4 | G4:4"), 84); s.beat(20 * B, 1, {49: "6..............."})
    return s

def home():
    s = Score("home", 88, 36); B = s.bar
    a, b = chords("F Am Bb F/A Dm Am Bb C"), chords("Gm7 Dm Bb F Gm7 Bb C C")
    tune = line("F5:1 C6:2 Bb5:.5 A5:.5 | G5:3 E5:1 | F5:1 D5:1 Bb5:1.5 A5:.5 | A5:3 C5:1 | D5:1 F5:1.5 G5:.5 A5:1 | E5:2 C5:2 | D5:1 F5:1 Bb5:1 D5:1 | E5:1 G5:3")
    other = line("Bb5:1.5 A5:.5 G5:1 D5:1 | F5:2 A5:2 | D6:1.5 C6:.5 Bb5:1 F5:1 | A5:3 -:1 | G5:1 Bb5:1 D6:1 Bb5:1 | F5:1 D5:1 Bb4:2 | C5:1 E5:1 G5:1 Bb5:1 | C6:4")
    drip = [None, None, None, 5, None, None, 4, None]; kind = {70: "2.1.3.1.2.1.3.1.", 41: "4.......2......."}
    s.ripple("nylon", 0, a[:4], 74, UP_DOWN); s.ripple("marimba", 0, a[:4], 58, drip, long=0.5)
    s.ripple("nylon", 4 * B, a, 74, UP_DOWN); s.tune("recorder", 4 * B, tune, 80); s.bass("bass", 4 * B, a, 58)
    s.ripple("nylon", 12 * B, a, 76, UP_DOWN); s.tune("fiddle", 12 * B, tune, 80); s.hold("warm", 12 * B, a, 50); s.ripple("marimba", 12 * B, a, 60, drip, long=0.5); s.bass("bass", 12 * B, a, 68, ((0, 1.9), (2, 1.9))); s.beat(12 * B, 8, kind)
    s.ripple("nylon", 20 * B, b, 78, UP_DOWN); s.tune("clarinet", 20 * B, other, 86); s.tune("strings", 20 * B, other, 72); s.hold("low", 20 * B, b, 56, -12); s.bass("bass", 20 * B, b, 72, ((0, 1.9), (2, 1.9))); s.beat(20 * B, 8, kind)
    s.ripple("nylon", 28 * B, a, 72, UP_DOWN); s.tune("recorder", 28 * B, tune, 82); s.tune("clarinet", 28 * B, line("A4:4 | C5:3 A4:1 | Bb4:4 | A4:4 | F4:4 | A4:4 | Bb4:2 F4:2 | G4:4"), 66); s.ripple("marimba", 28 * B, a, 58, drip, long=0.5); s.bass("bass", 28 * B, a, 60)
    return s

def greens():
    s = Score("greens", 76, 36, 3); B = s.bar
    a, b = chords("E F#/E E F#/E C#m B F#/A# F#"), chords("G#m F#/A# C#m B A B E E")
    tune = line("E5:1 B5:2 | A#5:3 | G#5:2 E5:1 | F#5:3 | E5:1 G#5:1 C#6:1 | B5:2 F#5:1 | A#5:3 | F#5:3")
    other = line("B5:2 G#5:1 | F#5:2 A#5:1 | C#6:2 E5:1 | D#5:3 | C#5:1 E5:1 A5:1 | F#5:1 B5:1 D#6:1 | E6:3 | B5:3")
    rain = [None, 5, None, 4, 3, None]
    s.hold("glass", 0, a[:4], 58); s.ripple("celesta", 0, a[:4], 66, rain, long=2)
    s.hold("glass", 4 * B, a, 54); s.ripple("celesta", 4 * B, a, 60, rain, long=2); s.tune("vibes", 4 * B, tune, 86)
    s.ripple("harp", 12 * B, a, 74, [0, 1, 2, 3, 4, 3]); s.tune("flute", 12 * B, tune, 82); s.hold("glass", 12 * B, a, 52); s.bass("bass", 12 * B, a, 56, ((0, 2.8),))
    s.ripple("harp", 20 * B, b, 78, [0, 1, 2, 3, 4, 3]); s.tune("strings", 20 * B, other, 80); s.hold("choir", 20 * B, b, 58); s.ripple("celesta", 20 * B, b, 62, rain, long=2); s.bass("bass", 20 * B, b, 64, ((0, 2.8),))
    s.ripple("harp", 28 * B, a, 66, [0, None, 2, None, 3, None], long=2.5); s.tune("box", 28 * B, tune, 84, 12); s.hold("glass", 28 * B, a, 56)
    return s

def home_night():
    s = Score("home_night", 63, 28); B = s.bar
    a, b = chords("Dm Bb F C Gm Bb Asus4 A"), chords("Bb F Gm Dm Bb C Dm Dm")
    tune = line("D4:1 A4:2 G4:.5 F4:.5 | F4:3 D4:1 | C4:1 A4:2 G4:1 | G4:3 E4:1 | D4:1 Bb4:2 A4:.5 G4:.5 | F4:2 D4:1 Bb3:1 | D4:2 E4:2 | E4:2 C#4:2")
    other = line("F4:1 Bb4:2 C5:.5 D5:.5 | C5:3 A4:1 | Bb4:1.5 A4:.5 G4:1 D4:1 | F4:4 | D4:1 F4:1 Bb4:1 D5:1 | E5:2 C5:1 G4:1 | A4:4 | -:4")
    s.ripple("harp", 0, a[:4], 80, STILL, long=3); s.hold("violins", 0, a[:4], 54); s.bass("timpani", 0, ["D3"] * 4, 44, ((0, 1), (3, 1)))
    s.ripple("harp", 4 * B, a, 72, STILL, long=3); s.tune("cello", 4 * B, tune, 88); s.hold("violins", 4 * B, a, 42)
    s.ripple("harp", 12 * B, b, 78, UP_DOWN); s.tune("strings", 12 * B, other, 88, 12); s.tune("cello", 12 * B, other, 78); s.hold("low", 12 * B, b, 60, -12); s.bass("bass", 12 * B, b, 66); s.hold("choir", 16 * B, b[4:], 58)
    s.ripple("harp", 20 * B, a, 70, STILL, long=3); s.tune("cor", 20 * B, tune, 80, 12); s.tune("cello", 20 * B, line("D4:4 | D4:4 | C4:4 | E4:4 | D4:4 | F4:4 | D4:4 | C#4:4"), 62); s.hold("violins", 20 * B, a, 44); s.bass("bass", 20 * B, a, 54)
    return s

def mercy():
    s = Score("mercy", 68, 28); B = s.bar
    a, b = chords("G C G D Em C Am7 D"), chords("C Bm Em Am C D G G")
    tune = line("G4:1 D5:2 C5:.5 B4:.5 | C5:2 E5:1 G5:1 | D5:3 B4:1 | A4:4 | G4:1 B4:1 E5:1.5 F#5:.5 | G5:2 E5:1 C5:1 | C5:1 E5:1 G5:1 E5:1 | F#5:4")
    other = line("G5:2 E5:1 C5:1 | D5:2 F#5:1 B5:1 | B5:2 G5:1 E5:1 | C5:1 E5:1 A5:2 | G5:1 E5:1 C5:1 E5:1 | F#5:1 A5:1 D6:2 | B5:2 G5:1 D5:1 | G5:4")
    s.hold("choir", 0, a[:4], 62); s.ripple("harp", 0, a[:4], 72, STILL, long=3)
    s.ripple("harp", 4 * B, a, 74, UP_DOWN); s.tune("flute", 4 * B, tune, 80); s.hold("choir", 4 * B, a, 50)
    s.ripple("harp", 12 * B, b, 80, UP_DOWN); s.tune("strings", 12 * B, other, 90); s.tune("horn", 12 * B, other, 78, -12); s.hold("choir", 12 * B, b, 70); s.hold("low", 12 * B, b, 62, -12); s.bass("bass", 12 * B, b, 72, ((0, 2.9), (3, 0.9))); s.beat(12 * B, 1, {49: "3..............."})
    s.ripple("piano", 20 * B, a, 66, UP_DOWN); s.tune("oboe", 20 * B, tune, 82); s.tune("cello", 20 * B, line("B4:4 | G4:4 | B4:3 G4:1 | F#4:4 | G4:4 | G4:4 | A4:4 | A4:4"), 66, -12); s.hold("violins", 20 * B, a, 46); s.bass("bass", 20 * B, a, 58)
    return s

def hongkong():
    s = Score("hongkong", 108, 44); B = s.bar
    a, b = chords("F#m B E A F#m D C#m C#m"), chords("D E C#m F#m D E F#m F#m")
    tune = line("F#5:1 C#6:2 B5:.5 A5:.5 | F#5:2 D#5:1 B4:1 | E5:1 G#5:1 B5:1.5 G#5:.5 | A5:3 E5:1 | F#5:.5 A5:.5 C#6:2 B5:.5 A5:.5 | A5:1.5 F#5:.5 D5:2 | E5:1 G#5:1 C#6:2 | C#6:3 -:1")
    other = line("A5:1.5 F#5:.5 D5:2 | B5:1.5 G#5:.5 E5:2 | C#6:1 B5:1 G#5:1 E5:1 | F#5:4 | D5:1 F#5:1 A5:2 | E5:1 G#5:1 B5:2 | C#6:1 A5:1 F#5:1 A5:1 | F#5:3 -:1")
    neon = {36: "7.....4...6.....", 39: "....5.......5...", 42: "3.2.3.2.3.2.3.22"}; low = ((0, 1.3), (1.5, 0.9), (2.5, 0.4), (3, 0.9)); lamp = [1, None, 3, 2, None, 4, 3, None]
    s.ripple("keys", 0, a[:4], 72, lamp, long=1.2); s.beat(8, 2, {42: "3.2.3.2.3.2.3.22"}, "machine")
    for at, c in ((4, a), (12, a), (20, b), (28, b), (36, a)): s.ripple("keys", at * B, c, 70, lamp, long=1.2); s.bass("deep", at * B, c, 80, low); s.beat(at * B, 8, neon, "machine")
    s.tune("koto", 4 * B, tune, 94); s.tune("fiddle", 12 * B, tune, 88); s.hold("warm", 12 * B, a, 54); s.ripple("koto", 12 * B, a, 66, [None, 3, None, 4, 5, None, 4, None], long=0.8)
    s.tune("square", 20 * B, other, 78); s.hold("warm", 20 * B, b, 56); s.tune("strings", 28 * B, other, 92); s.tune("fiddle", 28 * B, other, 82); s.hold("low", 28 * B, b, 62, -12); s.ripple("koto", 28 * B, b, 72, [None, 3, None, 4, 5, None, 4, None], long=0.8); s.beat(28 * B, 1, {49: "5..............."}, "machine")
    s.tune("koto", 36 * B, tune, 94); s.tune("fiddle", 36 * B, tune, 70); s.hold("warm", 36 * B, a, 52)
    return s

def nest():
    s = Score("nest", 84, 36, 3); B = s.bar
    a, b = chords("Gm C Gm F Bb C Gm Gm"), chords("Eb Bb C Gm Eb F D D")
    tune = line("G5:1 D6:2 | C6:2 E5:1 | D5:1 G5:1 Bb5:1 | A5:3 | Bb5:1 F5:1 D5:1 | E5:1 G5:1 C6:1 | Bb5:2 A5:1 | G5:3")
    other = line("G5:2 Bb5:1 | F5:2 D5:1 | E5:1 G5:1 C6:1 | Bb5:3 | G5:1 Eb5:1 Bb5:1 | A5:1 C6:1 F5:1 | F#5:2 A5:1 | D6:3")
    kite = [0, 2, 3, 4, 3, 2]
    s.hold("warm", 0, a[:4], 54); s.ripple("vibes", 0, a[:4], 66, [None, 3, None, 4, None, 5], long=2)
    s.ripple("harp", 4 * B, a, 72, kite); s.tune("ocarina", 4 * B, tune, 80); s.hold("warm", 4 * B, a, 50)
    s.ripple("harp", 12 * B, a, 74, kite); s.tune("fiddle", 12 * B, tune, 76); s.ripple("vibes", 12 * B, a, 58, [None, None, None, 4, None, 5], long=2); s.bass("bass", 12 * B, a, 58, ((0, 2.8),)); s.hold("warm", 12 * B, a, 50)
    s.ripple("harp", 20 * B, b, 80, kite); s.tune("strings", 20 * B, other, 88); s.tune("ocarina", 20 * B, other, 74); s.hold("low", 20 * B, b, 58, -12); s.hold("choir", 20 * B, b, 54); s.bass("bass", 20 * B, b, 66, ((0, 2.8),))
    s.ripple("vibes", 28 * B, a, 68, [0, None, 2, None, 3, None], long=2.5); s.tune("ocarina", 28 * B, tune, 76); s.hold("warm", 28 * B, a, 48)
    return s

def cairo():
    s = Score("cairo", 94, 44); B = s.bar
    a, b = chords("E F E Dm E Am F E"), chords("Am F Dm E Am Dm F E")
    tune = line("E5:1 B5:2 A5:.5 G#5:.5 | A5:1 F5:1 C5:2 | B4:1 E5:1 G#5:1.5 F5:.5 | F5:1 D5:1 A4:2 | E5:1 B5:1.5 C6:.5 B5:.5 A5:.5 | C6:2 A5:1 E5:1 | F5:.5 G#5:.5 A5:1 C6:1 A5:1 | G#5:1 F5:1 E5:2")
    other = line("C6:1.5 B5:.5 A5:1 E5:1 | F5:1 A5:1 C6:2 | D6:1.5 C6:.5 A5:1 F5:1 | E5:3 G#5:1 | A5:1 C6:1 E6:2 | D6:1 A5:1 F5:2 | A5:1 C6:1 A5:1 F5:1 | E5:4")
    dum = {41: "7.......7.......", 64: "..5...5.....5...", 63: "....2..2..2...22", 54: "3.1.2.1.3.1.2.1."}; oud = [0, 1, 2, 1, 3, 2, 1, 2]; low = ((0, 1.4), (1.5, 0.4), (2, 1.4))
    s.ripple("nylon", 0, a[:4], 84, oud, long=0.9); s.hold("low", 0, ["E3 B3 E4"] * 4, 48, -12, slice(0, None)); s.beat(8, 2, {54: "3.1.2.1.3.1.2.1."})
    for at, c in ((4, a), (12, a), (20, b), (28, b), (36, a)): s.ripple("nylon", at * B, c, 80, oud, long=0.9); s.bass("bass", at * B, c, 78, low); s.beat(at * B, 8, dum)
    s.tune("cor", 4 * B, tune, 88); s.tune("strings", 12 * B, tune, 90); s.tune("cello", 12 * B, tune, 78, -12); s.ripple("dulcimer", 12 * B, a, 64, [None, 4, None, 3, None, 4, 5, 4], long=0.6)
    s.tune("clarinet", 20 * B, other, 88); s.hold("low", 20 * B, b, 58, -12); s.tune("strings", 28 * B, other, 96); s.tune("cello", 28 * B, other, 84, -12); s.hold("choir", 28 * B, b, 62); s.ripple("dulcimer", 28 * B, b, 68, [None, 4, None, 3, None, 4, 5, 4], long=0.6); s.beat(28 * B, 1, {49: "5..............."})
    s.tune("shawm", 36 * B, tune, 80); s.hold("low", 36 * B, a, 56, -12)
    return s

def temple():
    s = Score("temple", 76, 28, 5); B = s.bar
    a, b = chords("C D/C Am G F C/E Dm7 G"), chords("Am Em F C Dm Am Bb G")
    tune = line("C5:1 G5:2.5 F#5:.5 E5:1 | F#5:3 D5:2 | C5:1 E5:1 A5:2 B5:1 | G5:5 | A5:1 C6:2.5 B5:.5 A5:1 | G5:3 E5:2 | F5:2 D5:1 A5:2 | G5:5")
    other = line("E5:2 A5:2 C6:1 | B5:3 G5:2 | A5:2 F5:1 C5:2 | E5:5 | F5:2 A5:1 D6:2 | C6:3 E5:2 | D5:1 F5:1 Bb5:3 | B5:3 D5:2")
    five = [0, 1, 2, 3, 4, 5, 4, 3, 2, 1]
    s.hold("glass", 0, a[:4], 56); s.tune("bells", 0, line("C5:5 | -:5 | A4:5 | G4:5"), 72); s.tune("piano", 0, line("-:2 G5:1 C6:2 | -:2 F#5:1 D6:2 | -:2 E5:1 C6:2 | -:2 D5:1 B5:2"), 62)
    s.ripple("piano", 4 * B, a, 68, five); s.tune("cor", 4 * B, tune, 84); s.hold("glass", 4 * B, a, 50); s.bass("bass", 8 * B, a[4:], 58, ((0, 4.8),))
    s.ripple("harp", 12 * B, b, 80, five); s.tune("strings", 12 * B, other, 90); s.tune("horn", 12 * B, other, 80, -12); s.hold("choir", 12 * B, b, 70); s.hold("low", 12 * B, b, 62, -12); s.bass("bass", 12 * B, b, 72, ((0, 2.9), (3, 1.9))); s.beat(12 * B, 8, {41: "6...........4......."}); s.beat(12 * B, 1, {49: "4..................."})
    s.ripple("harp", 20 * B, a, 74, five); s.tune("choir", 20 * B, tune, 88); s.tune("celesta", 20 * B, tune, 82, 12); s.hold("organ", 20 * B, a, 48); s.bass("bass", 20 * B, a, 64, ((0, 4.8),)); s.tune("bells", 20 * B, line("C5:5 | -:5 | -:5 | G4:5"), 70)
    return s

def giant():
    s = Score("giant", 132, 40); B = s.bar
    a, b = chords("Gm Gm Ab Gm Eb Cm D D"), chords("Cm Eb Gm D Cm Ab D D")
    tune = line("G4:1 D5:2 C5:.5 Bb4:.5 | D5:1 Bb4:1 G4:2 | Ab4:1 C5:1 Eb5:2 | D5:4 | Eb5:1 Bb5:2 G5:.5 Eb5:.5 | C5:1 Eb5:1 G5:2 | F#5:1.5 Eb5:.5 D5:1 C5:1 | D5:4")
    other = line("G5:2 Eb5:1 C5:1 | Bb5:2 G5:1 Eb5:1 | D5:1 G5:1 Bb5:2 | A5:3 F#5:1 | G5:1 Eb5:1 C5:1 Eb5:1 | Ab5:2 Eb5:1 C5:1 | D5:1 F#5:1 A5:1 C6:1 | D6:4")
    tread = {41: "9..6..6...9.6...", 36: "9.........8.....", 38: "........6......3"}; quake = {41: "9..6..6.9..6.6.6", 36: "9.......9.......", 38: "....7.......7.44", 45: "..4..4....4..4.."}; fall = {41: "9...9...9.9.9999", 38: "....5...5.5.6789", 36: "9...9...9...9..."}
    s.beat(0, 3, tread); s.beat(12, 1, fall); s.beat(0, 1, {49: "8..............."}); s.tune("trombone", 0, line("G3:1 D4:3 | -:4 | G3:1 D4:2 C4:.5 Bb3:.5 | D4:4"), 104); s.tune("tuba", 0, line("G2:4 | -:4 | G2:4 | D3:4"), 100); s.drive(0, a[:2] + a[:1] + a[6:7], 84)
    for at, c, v, how in ((4, a, 90, tread), (12, a, 96, quake), (20, b, 96, quake), (32, a, 100, quake)): s.drive(at * B, c, v); s.beat(at * B, 7, how); s.beat((at + 7) * B, 1, fall); s.beat(at * B, 1, {49: "8..............."})
    s.tune("horn", 4 * B, tune, 104); s.tune("trombone", 4 * B, tune, 94, -12)
    s.tune("choir", 12 * B, tune, 108); s.tune("strings", 12 * B, tune, 100, 12); s.hold("choir", 12 * B, a, 80); s.tune("trombone", 12 * B, tune, 96, -12)
    s.tune("strings", 20 * B, other, 108); s.tune("brass", 20 * B, other, 100, -12); s.hold("choir", 20 * B, b, 92)
    # it gathers itself: only the ground and the voices
    low = chords("Gm Ab Eb D"); s.hold("choir", 28 * B, low, 88); s.beat(28 * B, 3, {41: "9.......6......."}); s.beat(31 * B, 1, fall); s.bass("tuba", 28 * B, low, 98); s.tune("cello", 28 * B, line("G4:1 D5:3 | C5:2 Ab4:2 | Bb4:1 G4:3 | F#4:4"), 92)
    s.tune("strings", 32 * B, tune, 112, 12); s.tune("brass", 32 * B, tune, 104); s.tune("trombone", 32 * B, tune, 100, -12); s.hold("choir", 32 * B, a, 94)
    return s

PIECES = {f.__name__: f for f in (title, ruins, village, sea, railway, capital, road, salvador, istanbul, castle, svalbard, kyoto, berlin, severity, home, greens, home_night, mercy, hongkong, nest, cairo, temple, battle, giant)}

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
        ch = 9 if who in KITS else free.pop(0)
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
    out = pathlib.Path(os.environ.get("OUT", "godot/assets/audio/music")); out.mkdir(parents=True, exist_ok=True)
    for name in sys.argv[1:] or PIECES:
        x = finish(render(PIECES[name]()), 0.85 if name in ("title", "battle", "giant") else 0.65)      # a fight may be louder than a walk
        save(out / f"{name}.ogg", x)
        print(f"{name}: {len(x) / SR:.1f} s, seam {np.abs(x[0] - x[-1]).max():.3f} (largest step inside {np.abs(np.diff(x, axis=0)).max():.3f})", flush=True)
