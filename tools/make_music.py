"""Composes the quiet background loop into assets/sounds/music.wav. Run from the project folder."""
import random, struct, wave

RATE = 22050
LENGTH = 64  # seconds; tails wrap round to the start so it loops cleanly
random.seed(11)
out = [0.0] * (LENGTH * RATE)
SCALE = [146.8, 164.8, 185.0, 220.0, 246.9, 293.7, 329.6, 370.0, 440.0, 493.9, 587.3]  # D major pentatonic


def pluck(start, freq, loud, seconds=3.5, damping=0.996):
    """Karplus-Strong string, with two soft echoes."""
    size = int(RATE / freq)
    string = [random.uniform(-1, 1) for _ in range(size)]
    for _ in range(3):  # soften the attack
        string = [(string[i] + string[i - 1]) / 2 for i in range(size)]
    at, total = int(start * RATE), int(seconds * RATE)
    for i in range(total):
        j = i % size
        s = string[j]
        string[j] = (s + string[(j + 1) % size]) / 2 * damping
        s *= loud * min(1, i / 40) * min(1, (total - i) / 2000)
        for delay, level in ((0, 1.0), (0.31, 0.3), (0.67, 0.15)):
            out[(at + i + int(delay * RATE)) % len(out)] += s * level


note = 5
for bar in range(16):
    t = bar * 4.0
    pluck(t, [73.4, 110.0, 98.0 * 1.122, 73.4][bar % 4], 0.8, 4.5, 0.999)
    for beat in random.choice([(0, 1, 2, 3), (0, 1.5, 2, 3), (0, 1, 2.5), (0.5, 1, 2), (0, 2, 2.5, 3)]):
        note = max(2, min(len(SCALE) - 1, note + random.choice([-2, -1, -1, 1, 1, 2])))
        pluck(t + beat + random.uniform(0, 0.03), SCALE[note], random.uniform(0.45, 0.8))

top = max(abs(s) for s in out)
with wave.open("assets/sounds/music.wav", "wb") as f:
    f.setnchannels(1); f.setsampwidth(2); f.setframerate(RATE)
    f.writeframes(b"".join(struct.pack("<h", int(s / top * 0.7 * 32767)) for s in out))
print("music:", LENGTH, "s")
