"""Composes the background tracks into assets/sounds. Run from the project folder.
Tails wrap round to the start of each track, so every one loops cleanly.
    python tools/make_music.py [garden|rain|lantern]"""
import math, random, struct, sys, wave

RATE = 22050


class Track:
    def __init__(self, seconds, seed):
        random.seed(seed)
        self.out = [0.0] * int(seconds * RATE)

    def add(self, start, samples, echoes):
        at, n = int(start * RATE), len(self.out)
        for delay, level in echoes:
            begin = at + int(delay * RATE)
            for i, s in enumerate(samples):
                self.out[(begin + i) % n] += s * level

    def pluck(self, start, freq, loud, seconds=3.5, damping=0.996, softness=3, echoes=((0, 1.0), (0.31, 0.3), (0.67, 0.15))):
        """Karplus-Strong string."""
        size = int(RATE / freq)
        string = [random.uniform(-1, 1) for _ in range(size)]
        for _ in range(softness):
            string = [(string[i] + string[i - 1]) / 2 for i in range(size)]
        total, sound = int(seconds * RATE), []
        for i in range(total):
            j = i % size
            s = string[j]
            string[j] = (s + string[(j + 1) % size]) / 2 * damping
            sound.append(s * loud * min(1, i / 40) * min(1, (total - i) / 2000))
        self.add(start, sound, echoes)

    def bell(self, start, freq, loud, seconds=5.0):
        """Soft bowl-like chime."""
        total = int(seconds * RATE)
        w = 2 * math.pi * freq / RATE
        self.add(start, [loud * min(1, i / 300) * math.exp(-i / RATE * 1.1) * min(1, (total - i) / 2000)
                         * (math.sin(w * i) + 0.3 * math.sin(w * 2.76 * i) * math.exp(-i / RATE * 3)) for i in range(total)],
                 ((0, 1.0), (0.5, 0.25)))

    def pad(self, start, freqs, loud, seconds):
        """Slow swelling chord."""
        total = int(seconds * RATE)
        ws = [2 * math.pi * f * d / RATE for f in freqs for d in (0.998, 1.002)]
        self.add(start, [loud * math.sin(math.pi * i / total) ** 2 * sum(math.sin(w * i) for w in ws) / len(ws) for i in range(total)], ((0, 1.0),))

    def flute(self, start, freq, loud, seconds):
        total, phase, sound = int(seconds * RATE), 0.0, []
        for i in range(total):
            t = i / RATE
            phase += 2 * math.pi * freq * (1 + 0.005 * math.sin(2 * math.pi * 4.8 * t) * min(1, t / 0.6)) / RATE
            shape = min(1, t / 0.12) * min(1, (total - i) / (0.18 * RATE))
            sound.append(loud * shape * (math.sin(phase) + 0.22 * math.sin(2 * phase) + 0.08 * math.sin(3 * phase) + random.uniform(-0.03, 0.03)))
        self.add(start, sound, ((0, 1.0), (0.36, 0.28), (0.72, 0.12)))

    def save(self, name):
        top = max(abs(s) for s in self.out)
        with wave.open(f"assets/sounds/music_{name}.wav", "wb") as f:
            f.setnchannels(1); f.setsampwidth(2); f.setframerate(RATE)
            f.writeframes(b"".join(struct.pack("<h", int(s / top * 0.7 * 32767)) for s in self.out))
        print(f"{name}: {len(self.out) / RATE:.0f}s")


def step(note, scale, moves):
    return max(0, min(len(scale) - 1, note + random.choice(moves)))


def garden():
    """Gentle plucked strings in D major pentatonic."""
    t = Track(64, 11)
    scale = [146.8, 164.8, 185.0, 220.0, 246.9, 293.7, 329.6, 370.0, 440.0, 493.9, 587.3]
    note = 5
    for bar in range(16):
        at = bar * 4.0
        t.pluck(at, [73.4, 110.0, 98.0 * 1.122, 73.4][bar % 4], 0.8, 4.5, 0.999)
        for beat in random.choice([(0, 1, 2, 3), (0, 1.5, 2, 3), (0, 1, 2.5), (0.5, 1, 2), (0, 2, 2.5, 3)]):
            note = max(2, min(len(scale) - 1, note + random.choice([-2, -1, -1, 1, 1, 2])))
            t.pluck(at + beat + random.uniform(0, 0.03), scale[note], random.uniform(0.45, 0.8))
    t.save("garden")


def rain():
    """Slow and spacious: swelling chords, soft bells and a few low strings, A minor pentatonic."""
    t = Track(90, 23)
    chords = [(110.0, 164.8, 220.0), (98.0, 146.8, 196.0), (130.8, 196.0, 261.6), (82.4, 164.8, 246.9), (110.0, 164.8, 261.6)]
    scale = [220.0, 261.6, 293.7, 329.6, 392.0, 440.0, 523.3, 587.3, 659.3]
    note = 4
    for bar in range(15):
        at = bar * 6.0
        t.pad(at - 1.5, chords[bar % 5], 0.55, 9.0)
        t.pluck(at, chords[bar % 5][0], 0.4, 5.0, 0.999, 6)
        for beat in random.choice([(0.5, 3.0), (1.5, 3.0, 4.5), (0, 2.25), (1.5, 3.75), (0.75, 2.25, 4.5)]):
            note = step(note, scale, [-2, -1, -1, 1, 1, 2])
            t.bell(at + beat, scale[note], random.uniform(0.2, 0.34))
    t.save("rain")


def lantern():
    """Brighter and a little quicker: a flute tune over rolling strings, G major pentatonic."""
    beat = 60 / 84
    t = Track(beat * 128, 5)
    scale = [293.7, 329.6, 392.0, 440.0, 493.9, 587.3, 659.3, 784.0]
    roots = [98.0, 98.0, 82.4, 146.8 / 2, 98.0, 82.4, 110.0, 146.8 / 2]
    ratios = {98.0: (1, 1.5, 2, 2.5), 82.4: (1, 1.5, 2, 2.4), 73.4: (1, 1.5, 2, 3), 110.0: (1, 1.5, 2, 2.4)}
    phrases = [((0, 1.5), (1.5, 0.5), (2, 2)), ((0, 1), (1, 1), (2, 1.8)), ((0, 3),), ((0.5, 0.5), (1, 1), (2, 2)), ((0, 2), (2, 0.5), (2.5, 1.4))]
    note = 4
    for bar in range(32):
        at = bar * 4 * beat
        root = roots[bar % 8]
        for i, r in enumerate((0, 1, 2, 3, 2, 1, 2, 1)):
            t.pluck(at + i * beat / 2, root * 2 * ratios[round(root, 1)][r], 0.34 if i else 0.5, 1.8, 0.994, 5, ((0, 1.0), (0.36, 0.2)))
        if bar % 8 in (3, 7):  # let the strings breathe
            continue
        for when, long in random.choice(phrases):
            note = step(note, scale, [-2, -1, -1, 1, 1, 2])
            t.flute(at + when * beat, scale[note], 0.3, long * beat * 0.95)
    t.save("lantern")


for name in sys.argv[1:] or ["garden", "rain", "lantern"]:
    {"garden": garden, "rain": rain, "lantern": lantern}[name]()
