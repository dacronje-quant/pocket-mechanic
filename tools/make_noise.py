"""Makes art/noise.png: four tiling noises in one picture.
r: big soft blotches, g: fine grain, b: worn-paint patches, a: pencil strokes."""
import numpy as np
from PIL import Image

N = 512
rng = np.random.default_rng(7)
fx, fy = np.meshgrid(np.fft.fftfreq(N) * N, np.fft.fftfreq(N) * N)
f = np.hypot(fx, fy)


def noise(band):
    s = np.fft.ifft2(np.fft.fft2(rng.standard_normal((N, N))) * band).real
    r = s.argsort(axis=None).argsort().reshape(N, N) / (N * N)  # an even spread from 0 to 1
    return r


def power(p, low, high):
    return np.where((f >= low) & (f <= high), 1 / np.maximum(f, 1) ** p, 0)


blotch = noise(power(1.9, 1, 40))
grain = noise(power(0.6, 30, 250))
worn = noise(power(1.35, 3, 200))
angle = 0.9
u, v = fx * np.cos(angle) + fy * np.sin(angle), -fx * np.sin(angle) + fy * np.cos(angle)
strokes = noise(np.exp(-(u / 7) ** 2) * np.exp(-((np.abs(v) - 60) / 26) ** 2))
Image.fromarray((np.dstack([blotch, grain, worn, strokes]) * 255).astype(np.uint8), "RGBA").save("art/noise.png")
