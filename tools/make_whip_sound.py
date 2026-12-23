"""Generates Resources/whip.wav: a short synthesized whip crack (whoosh + snap)."""
import math, random, struct, wave, os

RATE = 44100
random.seed(7)
samples = []

# Whoosh: rising, quiet filtered noise (~90 ms)
whoosh_len = int(0.09 * RATE)
prev = 0.0
for i in range(whoosh_len):
    t = i / whoosh_len
    prev = prev * 0.85 + random.uniform(-1, 1) * 0.15  # low-pass
    samples.append(prev * 0.35 * t * t)

# Crack: sharp attack, fast decay, high-passed noise (~110 ms)
crack_len = int(0.11 * RATE)
last = 0.0
for i in range(crack_len):
    t = i / RATE
    noise = random.uniform(-1, 1)
    hp = noise - last
    last = noise
    env = math.exp(-t / 0.012)
    body = math.sin(2 * math.pi * 1800 * t) * math.exp(-t / 0.006)
    samples.append((hp * 0.55 + body * 0.45) * env)

peak = max(abs(s) for s in samples) or 1
out = os.path.join(os.path.dirname(__file__), "..", "Resources", "whip.wav")
with wave.open(out, "wb") as w:
    w.setnchannels(1)
    w.setsampwidth(2)
    w.setframerate(RATE)
    w.writeframes(b"".join(struct.pack("<h", int(s / peak * 0.9 * 32767)) for s in samples))
print("wrote", os.path.abspath(out))
