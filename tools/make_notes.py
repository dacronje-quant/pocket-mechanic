"""Tuned instruments for the musical puzzles, each one recorded at middle A (440 Hz)."""
import subprocess
import wave
import numpy as np

R = 44100


def save(name, x, q=5):
    x = x / np.abs(x).max() * 0.8
    f = max(1, int(R * 0.03))
    x[-f:] *= np.linspace(1, 0, f)
    with wave.open("/tmp/n.wav", "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(R)
        w.writeframes((x * 32767).astype("<i2").tobytes())
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", "/tmp/n.wav", "-c:a", "libvorbis", "-q:a", str(q), f"audio/sfx/{name}.ogg"], check=True)


def t(s):
    return np.arange(int(R * s)) / R


def partials(s, ps):
    x = t(s)
    return sum(a * np.sin(2 * np.pi * 440 * m * x) * np.exp(-x * d) for m, a, d in ps)


rng = np.random.default_rng(3)
x = t(2.2)
# a steel comb tooth: bright pluck, long soft ring
box = partials(2.2, [(1, 1, 2.6), (2.0, 0.35, 4), (3.01, 0.12, 7), (6.27, 0.22, 16), (9.4, 0.08, 30)])
box[:200] += rng.standard_normal(200) * np.linspace(0.25, 0, 200)
save("note_box", box)
save("note_bell", partials(2.6, [(1, 1, 1.9), (2.0, 0.6, 2.6), (2.4, 0.3, 3.4), (3.0, 0.35, 4), (4.5, 0.2, 6), (6.8, 0.1, 10)]))
# a steam whistle: breath and a wavering tone
x = t(1.1)
env = np.minimum(1, x / 0.05) * np.minimum(1, (1.1 - x) / 0.25)
vib = 2 * np.pi * 440 * x + 0.22 * np.sin(2 * np.pi * 5.6 * x)
noise = np.convolve(rng.standard_normal(x.size), np.ones(12) / 12, "same")
save("note_whistle", env * (np.sin(vib) + 0.35 * np.sin(2 * vib) + 0.12 * np.sin(3 * vib) + 0.25 * noise))
# a hum-bug: a warm little buzz
x = t(0.9)
env = np.minimum(1, x / 0.04) * np.minimum(1, (0.9 - x) / 0.3)
ph = 2 * np.pi * 440 * x + 0.12 * np.sin(2 * np.pi * 7 * x)
save("note_bug", env * (1 + 0.25 * np.sin(2 * np.pi * 27 * x)) * sum(np.sin(k * ph) / k ** 1.7 for k in range(1, 7)))
