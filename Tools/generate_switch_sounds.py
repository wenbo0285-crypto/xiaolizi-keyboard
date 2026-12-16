#!/usr/bin/env python3
"""Synthesize original mechanical-switch key sounds (no recorded samples).

Each switch = noise burst (click) + resonant partials (thock) with an
exponential decay envelope. Profiles differ in click brightness, resonance
frequency, decay length and noise amount so switches feel distinct:
blue = crisp clicky, brown = tactile, red = soft linear, cream = deep thock,
silent = muffled, etc. Writes 3 variants per switch to Resources/Sounds/.
"""
import math
import random
import struct
import wave
from pathlib import Path

SR = 44100
OUT = Path(__file__).resolve().parent.parent / "Resources" / "Sounds"

# name: (click_freq, click_gain, thock_freq, thock_gain, decay_s, noise_lowpass)
PROFILES = {
    "blue":     (3400, 0.90, 1500, 0.35, 0.055, 0.85),
    "brown":    (2100, 0.55,  900, 0.50, 0.070, 0.55),
    "red":      (1300, 0.30,  560, 0.45, 0.080, 0.35),
    "black":    (1100, 0.35,  430, 0.60, 0.090, 0.30),
    "cream":    (1600, 0.45,  680, 0.75, 0.105, 0.45),
    "lavender": (2600, 0.70, 1100, 0.45, 0.065, 0.70),
    "jade":     (3000, 0.80, 1300, 0.40, 0.060, 0.80),
    "magnetic": (1800, 0.40,  800, 0.35, 0.045, 0.50),
    "silent":   ( 700, 0.15,  320, 0.40, 0.060, 0.15),
    "panda":    (2300, 0.65,  760, 0.70, 0.085, 0.55),
    "space":    (2000, 0.50,  980, 0.55, 0.120, 0.50),
}


def synth(profile, variant, rng):
    click_f, click_g, thock_f, thock_g, decay, lp = profile
    jitter = 1.0 + (variant - 2) * 0.045 + rng.uniform(-0.015, 0.015)
    dur = decay * 3.2
    n = int(SR * dur)
    samples = []
    lp_state = 0.0
    hp_state = 0.0
    prev = 0.0
    for i in range(n):
        t = i / SR
        env_click = math.exp(-t / (decay * 0.35))
        env_thock = math.exp(-t / decay)
        # noise burst, one-pole lowpass (lp close to 1 = brighter)
        white = rng.uniform(-1.0, 1.0)
        lp_state += lp * (white - lp_state)
        # crude highpass to keep click crisp
        hp_state = 0.92 * (hp_state + lp_state - prev)
        prev = lp_state
        click = hp_state * click_g * env_click
        # resonant partials: fundamental + octave + a metallic partial for clicky switches
        f = thock_f * jitter
        thock = (math.sin(2 * math.pi * f * t)
                 + 0.45 * math.sin(2 * math.pi * f * 2.01 * t)
                 + 0.20 * math.sin(2 * math.pi * click_f * jitter * t)) * thock_g * env_thock
        # bottom-out tap near the start
        tap = math.sin(2 * math.pi * f * 0.5 * t) * 0.25 * math.exp(-t / (decay * 0.5))
        s = click + thock + tap
        # gentle fade-out to avoid truncation clicks
        fade = min(1.0, (n - i) / (SR * 0.008))
        samples.append(s * fade)
    peak = max(1e-6, max(abs(s) for s in samples))
    gain = 0.82 / peak
    return [max(-1.0, min(1.0, s * gain)) for s in samples]


def write_wav(path, samples):
    with wave.open(str(path), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        frames = b"".join(struct.pack("<h", int(s * 32767)) for s in samples)
        w.writeframes(frames)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    rng = random.Random(20261216)
    count = 0
    for name, profile in PROFILES.items():
        for variant in (1, 2, 3):
            samples = synth(profile, variant, rng)
            write_wav(OUT / f"switch_{name}_{variant}.wav", samples)
            count += 1
    print(f"wrote {count} wav files to {OUT}")


if __name__ == "__main__":
    main()
