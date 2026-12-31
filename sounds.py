"""Makes Screentone's sounds, all from one soft mallet: python3 sounds.py quickshell/tay/sounds (needs numpy)."""
import sys, wave, pathlib
import numpy as np
R = 48000
out = pathlib.Path(sys.argv[1])
rng = np.random.default_rng(7)

def hz(n): return 440 * 2 ** ((n - 69) / 12)   # MIDI note number

def mallet(n, length=0.9, bright=1.0):
    t = np.arange(int(R * length)) / R
    f = hz(n)
    body = np.sin(2 * np.pi * f * t) * np.exp(-t * 6 / length)
    ring = 0.32 * bright * np.sin(2 * np.pi * f * 3.93 * t) * np.exp(-t * 26)   # what makes it wood, not a beep
    warm = 0.22 * np.sin(2 * np.pi * f * 2 * t) * np.exp(-t * 9 / length)
    s = (body + ring + warm) * np.minimum(1, t / 0.003)
    return s * np.minimum(1, (length - t) / 0.03)

def pad(notes, length, rise):
    t = np.arange(int(R * length)) / R
    s = sum(np.sin(2 * np.pi * hz(n) * d * t + p) for n in notes for d, p in ((0.9985, 0), (1.0015, 1.7)))
    return s / len(notes) / 2 * np.minimum(1, t / rise) ** 2 * np.minimum(1, (length - t) / (length - rise)) ** 2

def tick(length=0.02, dull=0.5):
    n = rng.normal(size=int(R * length)); s = np.zeros_like(n); y = 0.0
    for i, x in enumerate(n): y += (x - y) * dull; s[i] = y
    return s * np.exp(-np.arange(len(n)) / R * 5 / length * 1.4)

def mix(parts, room=0.0, tail=0.0):
    """parts: (start in seconds, loudness, left-right from -1 to 1, sound)"""
    size = max(int(R * a) + len(s) for a, _, _, s in parts) + int(R * tail)
    m = np.zeros((size, 2))
    for at, loud, side, s in parts:
        i = int(R * at)
        m[i:i + len(s), 0] += s * loud * np.sqrt((1 - side) / 2); m[i:i + len(s), 1] += s * loud * np.sqrt((1 + side) / 2)
    if room:   # a few soft echoes
        dry = m.copy()
        for k, d in enumerate((0.031, 0.047, 0.083, 0.127, 0.193, 0.281)):
            j = int(R * d); e = np.zeros_like(m); e[j:] = dry[:-j, ::-1 if k % 2 else 1]; m += e * room * 0.72 ** k
    return m

def save(name, m, peak):
    m = m / np.abs(m).max() * peak
    end = min(len(m), int(R * 0.02)); m[-end:] *= np.linspace(1, 0, end)[:, None]
    with wave.open(str(out / (name + '.wav')), 'wb') as w:
        w.setnchannels(2); w.setsampwidth(2); w.setframerate(R); w.writeframes((m * 32767).astype('<i2').tobytes())

def run(notes, step, length=0.9, bright=1.0, start=0.0):
    k = max(1, len(notes) - 1)
    return [(start + i * step, 0.7 + 0.3 * i / k, -0.5 + i / k, mallet(n, length, bright)) for i, n in enumerate(notes)]

# E, B, C sharp, F sharp, G sharp: open and a little hopeful. Up means on, down means off.
save('startup', mix(run([52, 59, 64, 66, 71, 76], 0.13, 1.7) + [(0.8, 0.5, 0.5, mallet(80, 1.6)), (0.1, 0.55, 0, pad([40, 52, 59, 68], 3.0, 1.0))], 0.3, 0.4), 0.55)
save('goodbye', mix(run([76, 71, 66, 59, 52], 0.12, 1.1, 0.6) + [(0, 0.4, 0, pad([40, 52, 59], 1.5, 0.3))], 0.25, 0.2), 0.45)
save('notify', mix(run([71, 76], 0.09, 0.7), 0.22, 0.2), 0.42)
save('urgent', mix(run([76, 71, 76], 0.13, 0.6, 1.4) + run([76, 71, 76], 0.13, 0.6, 1.4, 0.55), 0.2, 0.2), 0.6)
save('timer', mix([p for k in range(3) for p in run([64, 71, 76, 80], 0.1, 0.8, 1.2, k * 0.75)], 0.22, 0.3), 0.6)
save('shutter', mix([(0, 1, -0.2, tick(0.018, 0.55)), (0.055, 0.8, 0.2, tick(0.03, 0.35)), (0.055, 0.35, 0, mallet(83, 0.25))], 0.12, 0.05), 0.4)
save('volume', mix([(0, 1, 0, mallet(76, 0.12, 0.6))]), 0.3)
save('record', mix(run([64, 71], 0.1, 0.35), 0.12, 0.1), 0.4)
save('recorded', mix(run([71, 64], 0.1, 0.45), 0.12, 0.1), 0.4)
save('plug', mix(run([59, 66], 0.07, 0.4, 0.8), 0.15, 0.1), 0.4)
save('unplug', mix(run([66, 59], 0.07, 0.4, 0.8), 0.15, 0.1), 0.4)
save('lock', mix([(0, 0.9, 0, tick(0.02, 0.3)), (0.02, 0.8, 0, mallet(52, 0.4, 0.7))], 0.15, 0.1), 0.4)
save('game', mix(run([52, 64, 71, 76], 0.055, 0.6, 1.5), 0.2, 0.15), 0.5)
save('error', mix(run([57, 56], 0.12, 0.4, 0.8), 0.12, 0.1), 0.45)
