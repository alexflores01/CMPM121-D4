# /// script
# requires-python = "==3.13.*"
# dependencies = []
# ///
"""Sound as code: synthesize turn.wav, eat.wav, and crash.wav into sfx/*.wav.

Standard library only. Run `uv run tools/build_sfx.py` from the project root.
"""

import math
from pathlib import Path
import random
import struct
import wave

SFX = Path(__file__).resolve().parent.parent / "sfx"
RATE = 22050


def sweep(start_hz: float, end_hz: float, seconds: float, shape: str = "square") -> list[float]:
    """A tone gliding from start_hz to end_hz, fading out as it goes."""
    samples, phase, count = [], 0.0, int(RATE * seconds)
    for i in range(count):
        progress = i / count
        phase += (start_hz + (end_hz - start_hz) * progress) / RATE
        if shape == "square":
            value = 1.0 if phase % 1 < 0.5 else -1.0
        elif shape == "noise":
            value = random.uniform(-1, 1)
        else:
            value = math.sin(2 * math.pi * phase)
        samples.append(value * (1 -progress) ** 2)
    return samples


def tap(hz: float = 680.0, seconds: float = 0.03) -> list[float]:
    main = sweep(hz, hz * 0.72, seconds, "sine")
    ring = sweep(hz * 2.1, hz * 1.6, seconds * 0.6, "sine")
    n = max(len(main), len(ring))
    out = [0.0] * n
    for i in range(n):
        a = main[i] if i < len(main) else 0.0
        b = ring[i] if i < len(ring) else 0.0
        out[i] = 0.75 * a + 0.45 * b
    return out


def silence(seconds: float) -> list[float]:
    return [0.0] * int(RATE * seconds)


def save(name: str, samples: list[float], volume: float = 0.35) -> None:
    SFX.mkdir(parents=True, exist_ok=True)
    with wave.open(str(SFX / f"{name}.wav"), "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(RATE)
        out.writeframes(b"".join(struct.pack("<h", int(s * volume * 32767)) for s in samples))


random.seed(121)
save("turn", tap(600, 0.03), volume=0.45)
save("eat", sweep(784, 784, 0.08, "sine") + sweep(1046, 1318, 0.16, "sine"), volume=0.4)
save(
    "crash", 
    tap(760, 0.025) 
    + silence(0.04) 
    + tap(640, 0.025)
    + silence(0.05)
    + tap(540, 0.03)
    + silence(0.035)
    + tap(440, 0.03)
    + silence(0.08)
    + tap(360, 0.035),
    volume=0.55,
    )
print("Built sfx/turn.wav, sfx/eat.wav, sfx/crash.wav")

