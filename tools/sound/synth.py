"""Small synthesizer that voices.py and music.py share. Only numpy; everything it makes is our own."""
import subprocess, wave
import numpy as np

SR = 32000

def t(sec): return np.arange(int(sec * SR)) / SR
def hz(note): return 440.0 * 2 ** ((note - 69) / 12)

def env(n, a, d, s, r):
    """Attack, decay and release in seconds, s the level between."""
    a, d, r = (max(1, int(x * SR)) for x in (a, d, r))
    e = np.full(n, float(s))
    k = min(a, n); e[:k] = np.linspace(0, 1, k)
    k2 = min(a + d, n)
    if k2 > a: e[a:k2] = np.linspace(1, s, d)[:k2 - a]
    k3 = min(r, n); e[-k3:] *= np.linspace(1, 0, k3)
    return e

def spectrum(x, gain):
    """Filters x with gain(frequencies)."""
    n = 1 << int(np.ceil(np.log2(len(x) + 2048)))
    return np.fft.irfft(np.fft.rfft(x, n) * gain(np.fft.rfftfreq(n, 1 / SR)), n)[:len(x)]

def low(x, f, steep=2): return spectrum(x, lambda w: 1 / np.sqrt(1 + (w / f) ** (2 * steep)))
def high(x, f, steep=2): return spectrum(x, lambda w: 1 / np.sqrt(1 + (f / np.maximum(w, 1e-3)) ** (2 * steep)))
def band(x, f, q=4.0): return spectrum(x, lambda w: 1 / np.sqrt(1 + (q * (np.maximum(w, 1e-3) / f - f / np.maximum(w, 1e-3))) ** 2))

def saw(phase, bright=14):
    y = np.zeros_like(phase)
    for k in range(1, bright + 1): y += np.sin(k * phase) / k
    return y * 0.6

def reverb(x, sec, wet, rng, dark=3500, wrap=False):
    """x: n x 2. With wrap the tail comes back in at the start, so that a loop has no seam."""
    n = int(sec * SR)
    decay = np.exp(-6.0 * np.arange(n) / n)
    out = np.zeros((len(x) + n, 2))
    size = 1 << int(np.ceil(np.log2(len(x) + n)))
    for c in range(2):
        ir = low(rng.normal(size=n) * decay, dark)
        ir /= np.sqrt((ir ** 2).sum())
        out[:, c] = np.fft.irfft(np.fft.rfft(x[:, c], size) * np.fft.rfft(ir, size), size)[:len(x) + n]
    dry = np.vstack([x, np.zeros((n, 2))]) + wet * out
    if not wrap: return dry
    y = dry[:len(x)].copy()
    y[:n] += dry[len(x):]
    return y

def save_wav(path, x, peak=0.8):
    x = np.asarray(x, float)
    x = x / max(np.abs(x).max(), 1e-9) * peak
    with wave.open(str(path), "wb") as f:
        f.setnchannels(1 if x.ndim == 1 else x.shape[1]); f.setsampwidth(2); f.setframerate(SR)
        f.writeframes((x * 32767).astype("<i2").tobytes())

def save_ogg(path, x, peak=0.8, quality=3):
    tmp = str(path) + ".wav"
    save_wav(tmp, x, peak)
    subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", tmp, "-c:a", "libvorbis", "-q:a", str(quality), str(path)], check=True)
    subprocess.run(["rm", tmp], check=True)
