#!/usr/bin/env python3
"""Generate original FALLOUTMON combat, UI, and ambience WAV assets.

Stdlib only. Safe to re-run; overwrites the files this script owns.
"""
from __future__ import annotations

import math
import os
import random
import struct
import wave

SR = 22050
ROOT = os.path.dirname(os.path.abspath(__file__))


def clamp(x: float, lo: float = -1.0, hi: float = 1.0) -> float:
    return lo if x < lo else hi if x > hi else x


def fade_edges(samples: list[float], fade_ms: float = 6.0) -> list[float]:
    n = len(samples)
    fade = max(1, int(SR * fade_ms / 1000.0))
    fade = min(fade, n // 2)
    out = samples[:]
    for i in range(fade):
        g = i / fade
        out[i] *= g
        out[n - 1 - i] *= g
    return out


def normalize(samples: list[float], peak: float = 0.72) -> list[float]:
    m = max((abs(s) for s in samples), default=0.0)
    if m < 1e-9:
        return samples[:]
    g = peak / m
    return [s * g for s in samples]


def write_wav(path: str, samples: list[float], stereo: bool = False) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with wave.open(path, "w") as wf:
        wf.setnchannels(2 if stereo else 1)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        frames = bytearray()
        if stereo:
            for i in range(0, len(samples), 2):
                l = int(clamp(samples[i]) * 32767)
                r = int(clamp(samples[i + 1]) * 32767)
                frames += struct.pack("<hh", l, r)
        else:
            for s in samples:
                frames += struct.pack("<h", int(clamp(s) * 32767))
        wf.writeframes(frames)


def env_exp(i: int, n: int, attack: float, release: float) -> float:
    t = i / max(1, n - 1)
    a = min(1.0, t / max(1e-4, attack))
    r = 1.0 if t < 1.0 - release else max(0.0, (1.0 - t) / max(1e-4, release))
    return a * r


def one_pole_lp(samples: list[float], cutoff: float) -> list[float]:
    rc = 1.0 / (2.0 * math.pi * cutoff)
    dt = 1.0 / SR
    a = dt / (rc + dt)
    y = 0.0
    out = []
    for x in samples:
        y += a * (x - y)
        out.append(y)
    return out


def one_pole_hp(samples: list[float], cutoff: float) -> list[float]:
    rc = 1.0 / (2.0 * math.pi * cutoff)
    dt = 1.0 / SR
    a = rc / (rc + dt)
    y = 0.0
    prev = 0.0
    out = []
    for x in samples:
        y = a * (y + x - prev)
        prev = x
        out.append(y)
    return out


def noise(n: int, rng: random.Random) -> list[float]:
    return [rng.uniform(-1.0, 1.0) for _ in range(n)]


def tone(n: int, freq: float, amp: float = 1.0, phase: float = 0.0) -> list[float]:
    w = 2.0 * math.pi * freq / SR
    return [amp * math.sin(phase + w * i) for i in range(n)]


def mix(*layers: list[float]) -> list[float]:
    n = max(len(x) for x in layers)
    out = [0.0] * n
    for layer in layers:
        for i, s in enumerate(layer):
            out[i] += s
    return out


def scale(samples: list[float], g: float) -> list[float]:
    return [s * g for s in samples]


def render_step_grass(rng: random.Random) -> list[float]:
    n = int(SR * 0.14)
    body = one_pole_lp(noise(n, rng), 900)
    thump = [0.55 * math.sin(2 * math.pi * 90 * i / SR) * env_exp(i, n, 0.02, 0.7) for i in range(n)]
    rustle = [body[i] * env_exp(i, n, 0.01, 0.55) * 0.7 for i in range(n)]
    return fade_edges(normalize(mix(thump, rustle), 0.62), 4)


def render_step_tall(rng: random.Random) -> list[float]:
    n = int(SR * 0.22)
    rustle = one_pole_hp(one_pole_lp(noise(n, rng), 4200), 700)
    env = [env_exp(i, n, 0.04, 0.45) * (0.6 + 0.4 * math.sin(i * 0.07)) for i in range(n)]
    out = [rustle[i] * env[i] for i in range(n)]
    return fade_edges(normalize(out, 0.58), 5)


def render_step_water(rng: random.Random) -> list[float]:
    n = int(SR * 0.28)
    splash = one_pole_lp(noise(n, rng), 2400)
    bubbles = [0.0] * n
    for _ in range(7):
        start = rng.randint(0, n // 3)
        freq = rng.uniform(420, 980)
        length = rng.randint(int(SR * 0.03), int(SR * 0.08))
        for i in range(length):
            if start + i >= n:
                break
            bubbles[start + i] += 0.35 * math.sin(2 * math.pi * freq * i / SR) * env_exp(i, length, 0.05, 0.6)
    out = [splash[i] * env_exp(i, n, 0.01, 0.5) * 0.8 + bubbles[i] for i in range(n)]
    return fade_edges(normalize(out, 0.66), 5)


def render_step_hard(rng: random.Random, grit: float, tone_hz: float) -> list[float]:
    n = int(SR * 0.12)
    click = one_pole_hp(noise(n, rng), 1200)
    body = [0.5 * math.sin(2 * math.pi * tone_hz * i / SR) * env_exp(i, n, 0.01, 0.75) for i in range(n)]
    out = [click[i] * env_exp(i, n, 0.005, 0.8) * grit + body[i] for i in range(n)]
    return fade_edges(normalize(out, 0.64), 3)


def render_attack_ember(rng: random.Random) -> list[float]:
    n = int(SR * 0.42)
    whoosh = one_pole_lp(noise(n, rng), 1800)
    fire = []
    for i in range(n):
        t = i / SR
        sweep = 180 + 520 * (i / n)
        crack = 0.18 * rng.uniform(-1, 1) if rng.random() < 0.08 else 0.0
        fire.append(
            whoosh[i] * env_exp(i, n, 0.08, 0.35) * 0.7
            + 0.28 * math.sin(2 * math.pi * sweep * t) * env_exp(i, n, 0.05, 0.4)
            + crack
        )
    return fade_edges(normalize(fire, 0.7), 6)


def render_attack_tide(rng: random.Random) -> list[float]:
    n = int(SR * 0.4)
    jet = one_pole_hp(one_pole_lp(noise(n, rng), 2800), 250)
    out = []
    for i in range(n):
        t = i / SR
        surge = 0.22 * math.sin(2 * math.pi * (140 + 40 * math.sin(t * 18)) * t)
        out.append(jet[i] * env_exp(i, n, 0.06, 0.32) * 0.85 + surge * env_exp(i, n, 0.04, 0.4))
    return fade_edges(normalize(out, 0.7), 6)


def render_attack_volt(rng: random.Random) -> list[float]:
    n = int(SR * 0.32)
    out = [0.0] * n
    for i in range(n):
        t = i / SR
        zap = math.copysign(1.0, math.sin(2 * math.pi * (880 + 220 * math.sin(t * 70)) * t))
        spark = rng.uniform(-1, 1) if rng.random() < 0.18 else 0.0
        out[i] = (0.22 * zap + 0.35 * spark) * env_exp(i, n, 0.01, 0.45)
    out = one_pole_hp(out, 400)
    return fade_edges(normalize(out, 0.68), 4)


def render_attack_bloom(rng: random.Random) -> list[float]:
    n = int(SR * 0.38)
    spores = one_pole_lp(noise(n, rng), 1600)
    out = []
    for i in range(n):
        t = i / SR
        leaf = 0.18 * math.sin(2 * math.pi * 310 * t) * math.sin(2 * math.pi * 7 * t)
        out.append(spores[i] * env_exp(i, n, 0.07, 0.4) * 0.7 + leaf * env_exp(i, n, 0.05, 0.45))
    return fade_edges(normalize(out, 0.66), 6)


def render_attack_stone(rng: random.Random) -> list[float]:
    n = int(SR * 0.3)
    chips = one_pole_lp(noise(n, rng), 1400)
    out = []
    for i in range(n):
        t = i / SR
        thud = 0.55 * math.sin(2 * math.pi * 78 * t) * math.exp(-t * 14)
        out.append(thud + chips[i] * env_exp(i, n, 0.01, 0.55) * 0.55)
    return fade_edges(normalize(out, 0.7), 4)


def render_attack_scrap(rng: random.Random) -> list[float]:
    n = int(SR * 0.34)
    clang = [0.0] * n
    for freq, amp in ((420, 0.35), (870, 0.22), (1320, 0.16), (1980, 0.1)):
        for i in range(n):
            t = i / SR
            clang[i] += amp * math.sin(2 * math.pi * freq * t) * math.exp(-t * (8 + freq / 400))
    sparks = one_pole_hp(noise(n, rng), 2500)
    out = [clang[i] + sparks[i] * env_exp(i, n, 0.005, 0.7) * 0.25 for i in range(n)]
    return fade_edges(normalize(out, 0.7), 4)


def render_attack_neutral(rng: random.Random) -> list[float]:
    n = int(SR * 0.22)
    whoosh = one_pole_lp(noise(n, rng), 1500)
    out = []
    for i in range(n):
        t = i / SR
        punch = 0.4 * math.sin(2 * math.pi * 120 * t) * math.exp(-t * 16)
        out.append(punch + whoosh[i] * env_exp(i, n, 0.03, 0.55) * 0.45)
    return fade_edges(normalize(out, 0.66), 4)


def render_hit(rng: random.Random, brightness: float, weight: float) -> list[float]:
    n = int(SR * 0.24)
    body = one_pole_lp(noise(n, rng), 800 + 2200 * brightness)
    out = []
    for i in range(n):
        t = i / SR
        thud = weight * math.sin(2 * math.pi * (70 + 40 * brightness) * t) * math.exp(-t * 18)
        ring = 0.18 * brightness * math.sin(2 * math.pi * (520 + 400 * brightness) * t) * math.exp(-t * 12)
        out.append(thud + ring + body[i] * env_exp(i, n, 0.008, 0.6) * (0.35 + 0.3 * brightness))
    return fade_edges(normalize(out, 0.72), 4)


def render_heal(rng: random.Random) -> list[float]:
    n = int(SR * 0.55)
    out = [0.0] * n
    for freq, delay, amp in ((392, 0.0, 0.28), (494, 0.06, 0.24), (587, 0.12, 0.22), (784, 0.18, 0.16)):
        start = int(delay * SR)
        for i in range(n - start):
            t = i / SR
            out[start + i] += amp * math.sin(2 * math.pi * freq * t) * math.exp(-t * 3.2)
    air = one_pole_lp(noise(n, rng), 900)
    out = [out[i] + air[i] * env_exp(i, n, 0.1, 0.4) * 0.08 for i in range(n)]
    return fade_edges(normalize(out, 0.64), 8)


def render_miss(rng: random.Random) -> list[float]:
    n = int(SR * 0.2)
    whoosh = one_pole_hp(one_pole_lp(noise(n, rng), 3200), 500)
    out = [whoosh[i] * env_exp(i, n, 0.12, 0.4) for i in range(n)]
    return fade_edges(normalize(out, 0.55), 5)


def render_faint(rng: random.Random) -> list[float]:
    n = int(SR * 0.85)
    out = [0.0] * n
    rumble = one_pole_lp(noise(n, rng), 280)
    for i in range(n):
        t = i / SR
        freq = 220 * math.exp(-t * 1.6)
        power = 0.38 * math.sin(2 * math.pi * freq * t) * math.exp(-t * 1.8)
        drop = 0.22 * math.sin(2 * math.pi * 55 * t) * math.exp(-t * 2.4)
        out[i] = power + drop + rumble[i] * env_exp(i, n, 0.02, 0.35) * 0.45
    return fade_edges(normalize(out, 0.7), 10)


def render_tile_ignite(rng: random.Random) -> list[float]:
    n = int(SR * 0.4)
    whoomp = one_pole_lp(noise(n, rng), 1200)
    out = []
    for i in range(n):
        t = i / SR
        burst = 0.4 * math.sin(2 * math.pi * 90 * t) * math.exp(-t * 9)
        out.append(burst + whoomp[i] * env_exp(i, n, 0.03, 0.4) * 0.7)
    return fade_edges(normalize(out, 0.7), 5)


def render_tile_spread(rng: random.Random) -> list[float]:
    n = int(SR * 0.32)
    crackle = []
    src = one_pole_lp(noise(n, rng), 2000)
    for i in range(n):
        pop = 0.3 * rng.uniform(-1, 1) if rng.random() < 0.12 else 0.0
        crackle.append(src[i] * env_exp(i, n, 0.05, 0.4) * 0.6 + pop * env_exp(i, n, 0.02, 0.5))
    return fade_edges(normalize(crackle, 0.64), 5)


def render_tile_steam(rng: random.Random) -> list[float]:
    n = int(SR * 0.5)
    hiss = one_pole_hp(noise(n, rng), 1800)
    out = [hiss[i] * env_exp(i, n, 0.04, 0.35) for i in range(n)]
    return fade_edges(normalize(out, 0.58), 8)


def render_tile_ash(rng: random.Random) -> list[float]:
    n = int(SR * 0.36)
    crumble = one_pole_lp(noise(n, rng), 700)
    out = []
    for i in range(n):
        t = i / SR
        settle = 0.28 * math.sin(2 * math.pi * 60 * t) * math.exp(-t * 7)
        out.append(settle + crumble[i] * env_exp(i, n, 0.04, 0.45) * 0.7)
    return fade_edges(normalize(out, 0.6), 6)


def render_tile_volt(rng: random.Random) -> list[float]:
    n = int(SR * 0.28)
    out = [0.0] * n
    for i in range(n):
        t = i / SR
        buzz = 0.2 * math.copysign(1.0, math.sin(2 * math.pi * 140 * t))
        spark = rng.uniform(-1, 1) if rng.random() < 0.22 else 0.0
        out[i] = (buzz + 0.4 * spark) * env_exp(i, n, 0.01, 0.5)
    return fade_edges(normalize(one_pole_hp(out, 300), 0.64), 4)


def render_stinger(victory: bool) -> list[float]:
    n = int(SR * 1.15)
    out = [0.0] * n
    notes = (196, 247, 294, 392) if victory else (220, 185, 147, 110)
    for k, freq in enumerate(notes):
        start = int(k * 0.16 * SR)
        for i in range(n - start):
            t = i / SR
            tone_s = math.sin(2 * math.pi * freq * t)
            metal = 0.25 * math.sin(2 * math.pi * freq * 2.01 * t)
            out[start + i] += (0.28 * tone_s + metal) * math.exp(-t * (2.2 if victory else 2.8))
    return fade_edges(normalize(out, 0.68), 12)


def render_ui_tick(freq: float, length: float, metal: float, rng: random.Random) -> list[float]:
    n = int(SR * length)
    out = [0.0] * n
    click = one_pole_hp(noise(n, rng), 1800)
    for i in range(n):
        t = i / SR
        body = math.sin(2 * math.pi * freq * t) * math.exp(-t * 28)
        harm = metal * math.sin(2 * math.pi * freq * 2.7 * t) * math.exp(-t * 36)
        out[i] = 0.55 * body + harm + 0.12 * click[i] * math.exp(-t * 40)
    return fade_edges(normalize(out, 0.58), 2)


def render_ui_invalid(rng: random.Random) -> list[float]:
    n = int(SR * 0.18)
    out = [0.0] * n
    for i in range(n):
        t = i / SR
        buzz = math.copysign(0.3, math.sin(2 * math.pi * 110 * t)) * math.exp(-t * 10)
        grit = 0.15 * rng.uniform(-1, 1) * math.exp(-t * 14)
        out[i] = buzz + grit
    return fade_edges(normalize(out, 0.55), 3)


def render_turn(rng: random.Random) -> list[float]:
    return render_ui_tick(640, 0.11, 0.22, rng)


def render_round(rng: random.Random) -> list[float]:
    n = int(SR * 0.28)
    a = render_ui_tick(420, 0.12, 0.28, rng)
    b = render_ui_tick(630, 0.16, 0.24, rng)
    out = [0.0] * n
    for i, s in enumerate(a):
        out[i] += s
    delay = int(0.09 * SR)
    for i, s in enumerate(b):
        if delay + i < n:
            out[delay + i] += s * 0.9
    return fade_edges(normalize(out, 0.6), 3)


def render_aura_beat(rng: random.Random) -> list[float]:
    """Two bars at 130 bpm for aura mode: a kick, a gliding bass, a cowbell tune and hats. It loops without a seam."""
    step = int(SR * 60.0 / 130.0 / 4.0)
    out = [0.0] * (step * 32)

    def put(at: int, sound: list[float], g: float) -> None:
        for i, s in enumerate(sound):
            out[(at * step + i) % len(out)] += s * g

    def bell(f: float) -> list[float]:
        n = int(SR * 0.22)
        return [math.tanh(2.5 * (math.sin(math.tau * f * i / SR) + 0.7 * math.sin(math.tau * f * 1.504 * i / SR))) * math.exp(-i / SR * 16.0) for i in range(n)]

    def drum(f: float, drop: float, length: float, decay: float) -> list[float]:
        phase, sound = 0.0, []
        for i in range(int(SR * length)):
            t = i / SR
            phase += math.tau * (f + drop * math.exp(-t * 34.0)) / SR
            sound.append(math.tanh(2.2 * math.sin(phase)) * math.exp(-t * decay) * min(1.0, i / 60.0))
        return sound

    for at in (0, 6, 10, 16, 22, 26, 29):
        put(at, drum(48.0, 130.0, 0.22, 13.0), 0.9)
    for at, f in ((0, 55.0), (6, 55.0), (10, 65.4), (16, 49.0), (22, 49.0), (26, 58.3)):
        put(at, drum(f, 24.0, 0.42, 5.0), 0.5)
    for at, f in ((0, 880.0), (3, 880.0), (6, 1046.5), (8, 880.0), (11, 784.0), (14, 659.3), (16, 784.0), (19, 784.0), (22, 932.3), (24, 784.0), (27, 659.3), (30, 587.3)):
        put(at, bell(f), 0.30)
    for at in range(0, 32, 2):
        n = int(SR * 0.05)
        hat = one_pole_hp(noise(n, rng), 6000.0)
        put(at, [s * math.exp(-i / SR * 70.0) for i, s in enumerate(hat)], 0.22)
    for at in (4, 12, 20, 28):
        n = int(SR * 0.14)
        clap = one_pole_hp(noise(n, rng), 1200.0)
        put(at, [s * math.exp(-i / SR * 26.0) for i, s in enumerate(clap)], 0.45)
    return normalize(out, 0.7)


def loop_crossfade(samples: list[float], fade: int) -> list[float]:
    """Turn a continuous buffer of length n+fade into a seamless loop of length n.

    The first `fade` output samples blend the continuation past the loop point
    into the true start, so sample n-1 wraps onto sample 0 without a click.
    """
    fade = max(1, fade)
    n = len(samples) - fade
    if n <= fade:
        raise ValueError("loop buffer too short")
    out = samples[:n]
    for i in range(fade):
        g = i / fade
        fade_in = math.sin(g * math.pi * 0.5)
        fade_out = math.cos(g * math.pi * 0.5)
        out[i] = samples[n + i] * fade_out + samples[i] * fade_in
    return out


def render_wind(rng: random.Random, seconds: float = 6.0) -> list[float]:
    n = int(SR * seconds)
    raw = noise(n + SR, rng)
    low = one_pole_lp(raw, 380)
    air = one_pole_hp(one_pole_lp(raw, 1400), 200)
    stereo: list[float] = []
    fade = int(SR * 0.35)
    mono = []
    for i in range(n + fade):
        t = i / SR
        gust = 0.55 + 0.25 * math.sin(2 * math.pi * 0.07 * t) + 0.12 * math.sin(2 * math.pi * 0.19 * t + 1.3)
        mono.append((low[i] * 0.85 + air[i] * 0.25) * gust)
    mono = loop_crossfade(mono, fade)
    for i, s in enumerate(mono):
        pan = 0.15 * math.sin(2 * math.pi * i / max(1, len(mono)))
        stereo.append(s * (0.85 - pan))
        stereo.append(s * (0.85 + pan))
    # normalize stereo peak
    peak = max(abs(x) for x in stereo) or 1.0
    g = 0.42 / peak
    return [x * g for x in stereo]


def render_fire_loop(rng: random.Random, seconds: float = 5.0) -> list[float]:
    n = int(SR * seconds)
    fade = int(SR * 0.3)
    raw = noise(n + fade + SR, rng)
    bed = one_pole_lp(raw, 900)
    hiss = one_pole_hp(raw, 1500)
    mono = []
    for i in range(n + fade):
        crack = rng.uniform(-1, 1) * (0.55 if rng.random() < 0.035 else 0.0)
        mono.append(bed[i] * 0.45 + hiss[i] * 0.12 + crack)
    mono = loop_crossfade(mono, fade)
    stereo = []
    for i, s in enumerate(mono):
        stereo.append(s * 0.92)
        stereo.append(s * 0.88)
    peak = max(abs(x) for x in stereo) or 1.0
    g = 0.4 / peak
    return [x * g for x in stereo]


def render_water_loop(rng: random.Random, seconds: float = 6.0) -> list[float]:
    n = int(SR * seconds)
    fade = int(SR * 0.35)
    raw = noise(n + fade + SR, rng)
    lap = one_pole_lp(raw, 700)
    mono = []
    for i in range(n + fade):
        t = i / SR
        wave_m = 0.55 + 0.3 * math.sin(2 * math.pi * 0.23 * t) + 0.12 * math.sin(2 * math.pi * 0.51 * t + 0.7)
        bubble = 0.0
        if rng.random() < 0.012:
            bubble = 0.25 * math.sin(2 * math.pi * rng.uniform(380, 760) * t)
        mono.append(lap[i] * wave_m + bubble)
    mono = loop_crossfade(mono, fade)
    stereo = []
    for i, s in enumerate(mono):
        pan = 0.12 * math.sin(2 * math.pi * i / max(1, len(mono)))
        stereo.append(s * (0.9 - pan))
        stereo.append(s * (0.9 + pan))
    peak = max(abs(x) for x in stereo) or 1.0
    g = 0.4 / peak
    return [x * g for x in stereo]


def main() -> None:
    rng = random.Random(0xFA11017)
    combat = os.path.join(ROOT, "combat")
    ui = os.path.join(ROOT, "ui")
    ambience = os.path.join(ROOT, "ambience")

    assets = {
        os.path.join(combat, "step_grass.wav"): render_step_grass(rng),
        os.path.join(combat, "step_tall.wav"): render_step_tall(rng),
        os.path.join(combat, "step_water.wav"): render_step_water(rng),
        os.path.join(combat, "step_path.wav"): render_step_hard(rng, 0.55, 160),
        os.path.join(combat, "step_ruin.wav"): render_step_hard(rng, 0.7, 110),
        os.path.join(combat, "step_ash.wav"): render_step_hard(rng, 0.4, 90),
        os.path.join(combat, "attack_ember.wav"): render_attack_ember(rng),
        os.path.join(combat, "attack_tide.wav"): render_attack_tide(rng),
        os.path.join(combat, "attack_volt.wav"): render_attack_volt(rng),
        os.path.join(combat, "attack_bloom.wav"): render_attack_bloom(rng),
        os.path.join(combat, "attack_stone.wav"): render_attack_stone(rng),
        os.path.join(combat, "attack_scrap.wav"): render_attack_scrap(rng),
        os.path.join(combat, "attack_neutral.wav"): render_attack_neutral(rng),
        os.path.join(combat, "hit_super.wav"): render_hit(rng, 0.95, 0.62),
        os.path.join(combat, "hit_normal.wav"): render_hit(rng, 0.55, 0.5),
        os.path.join(combat, "hit_resist.wav"): render_hit(rng, 0.22, 0.38),
        os.path.join(combat, "heal.wav"): render_heal(rng),
        os.path.join(combat, "miss.wav"): render_miss(rng),
        os.path.join(combat, "faint.wav"): render_faint(rng),
        os.path.join(combat, "tile_ignite.wav"): render_tile_ignite(rng),
        os.path.join(combat, "tile_spread.wav"): render_tile_spread(rng),
        os.path.join(combat, "tile_steam.wav"): render_tile_steam(rng),
        os.path.join(combat, "tile_ash.wav"): render_tile_ash(rng),
        os.path.join(combat, "tile_volt.wav"): render_tile_volt(rng),
        os.path.join(combat, "end_victory.wav"): render_stinger(True),
        os.path.join(combat, "end_defeat.wav"): render_stinger(False),
        os.path.join(combat, "aura_beat.wav"): render_aura_beat(random.Random(7)),
        os.path.join(ui, "hover.wav"): render_ui_tick(980, 0.06, 0.18, rng),
        os.path.join(ui, "confirm.wav"): render_ui_tick(520, 0.1, 0.3, rng),
        os.path.join(ui, "cancel.wav"): render_ui_tick(340, 0.1, 0.2, rng),
        os.path.join(ui, "invalid.wav"): render_ui_invalid(rng),
        os.path.join(ui, "turn.wav"): render_turn(rng),
        os.path.join(ui, "round.wav"): render_round(rng),
    }
    for path, samples in assets.items():
        write_wav(path, samples, stereo=False)

    write_wav(os.path.join(ambience, "wind.wav"), render_wind(rng), stereo=True)
    write_wav(os.path.join(ambience, "fire.wav"), render_fire_loop(rng), stereo=True)
    write_wav(os.path.join(ambience, "water.wav"), render_water_loop(rng), stereo=True)

    for folder in (combat, ui, ambience):
        keep = os.path.join(folder, ".gitkeep")
        if os.path.exists(keep):
            os.remove(keep)

    print(f"Wrote {len(assets) + 3} wav files under {ROOT}")


if __name__ == "__main__":
    main()
