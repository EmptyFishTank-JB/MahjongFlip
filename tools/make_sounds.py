"""Synthesises the game's sounds into assets/sounds. Run from the project folder."""
import math, random, struct, wave

RATE = 44100
random.seed(7)


def clack(pitch=1.0, loud=1.0, length=0.09):
    """Two hard tiles touching: a tiny noise burst and a few fast-dying rings."""
    rings = [(1750, 0.55, 90), (2900, 0.45, 130), (4300, 0.3, 190), (620, 0.35, 70)]
    out = []
    for i in range(int(length * RATE)):
        t = i / RATE
        s = sum(a * math.sin(2 * math.pi * f * pitch * t) * math.exp(-t * d) for f, a, d in rings)
        s += random.uniform(-1, 1) * 0.6 * math.exp(-t * 900)
        out.append(s * loud * min(1, i / 20))
    return out


def tone(freq, length, loud=0.5, decay=6.0):
    """A soft wooden bell."""
    out = []
    for i in range(int(length * RATE)):
        t = i / RATE
        s = math.sin(2 * math.pi * freq * t) + 0.35 * math.sin(2 * math.pi * freq * 3.01 * t) * math.exp(-t * 14)
        out.append(s * loud * math.exp(-t * decay) * min(1, i / 120))
    return out


def mix(length, parts):
    out = [0.0] * int(length * RATE)
    for start, sound in parts:
        at = int(start * RATE)
        for i, s in enumerate(sound):
            if at + i < len(out):
                out[at + i] += s
    return out


def save(name, samples, peak):
    top = max(abs(s) for s in samples)
    fade = int(0.01 * RATE)
    n = len(samples)
    data = b"".join(
        struct.pack("<h", int(s / top * peak * 32767 * min(1, (n - i) / fade))) for i, s in enumerate(samples))
    with wave.open(f"assets/sounds/{name}.wav", "wb") as f:
        f.setnchannels(1); f.setsampwidth(2); f.setframerate(RATE); f.writeframes(data)
    print(f"{name}: {n / RATE:.2f}s")


save("pick", clack(1.0), 0.5)
save("flip", mix(0.3, [(0, clack(1.25, 0.35)), (0.2, clack(0.9))]), 0.55)
save("toss", mix(1.25, [(random.triangular(0, 1.1, 0.35), clack(random.uniform(0.75, 1.35), random.uniform(0.15, 0.7))) for _ in range(90)]), 0.6)
save("match", mix(0.8, [(0, clack(1.0, 0.6)), (0.03, tone(659.3, 0.7)), (0.14, tone(987.8, 0.65))]), 0.5)
save("miss", mix(0.4, [(0, tone(220, 0.35, 0.5, 13)), (0.1, tone(174.6, 0.3, 0.5, 13))]), 0.4)
save("win", mix(2.0, [(i * 0.13, tone(f, 1.3, 0.45, 3.5)) for i, f in enumerate([523.3, 659.3, 784.0, 1046.5, 1318.5])]), 0.55)
