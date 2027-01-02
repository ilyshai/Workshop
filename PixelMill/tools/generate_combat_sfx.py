"""Generate original, deterministic mono combat effects for Dead Workshop."""
import math
import random
import struct
import wave
from pathlib import Path

RATE = 22050
OUT = Path(__file__).resolve().parents[1] / 'audio'

def synth(name, duration, sample):
    rng = random.Random(name)
    samples = []
    count = int(RATE * duration)
    for i in range(count):
        t = i / RATE
        value = sample(t, t / duration, rng)
        fade = min(1.0, t / 0.006, (duration - t) / 0.025)
        samples.append(int(max(-1.0, min(1.0, value * max(0.0, fade))) * 25000))
    with wave.open(str(OUT / (name + '.wav')), 'wb') as out:
        out.setparams((1, 2, RATE, 0, 'NONE', 'not compressed'))
        out.writeframes(struct.pack('<%dh' % len(samples), *samples))

def noise(r): return r.uniform(-1, 1)
def chirp(t, f, sweep): return math.sin(2 * math.pi * (f * t + sweep * t * t / 2))

# Air movement and a short rattle from the tool's metal head.
synth('weapon_wrench', .21, lambda t, u, r: (0.42 * noise(r) * math.sin(math.pi*u)**2 + 0.20 * chirp(t, 1350, -2900) * math.exp(-14*t)))
# A light, fast blade stroke.
synth('weapon_blade', .19, lambda t, u, r: (0.35 * noise(r) * math.sin(math.pi*u)**3 + 0.17 * chirp(t, 2100, -5800) * math.exp(-16*t)))
# Low, slower swing with a heavy mechanical resonance.
synth('weapon_hammer', .34, lambda t, u, r: (0.25 * noise(r) * math.sin(math.pi*u)**2 + 0.32 * chirp(t, 195, -270) * math.exp(-4*t) + 0.12 * chirp(t, 620, -700) * math.exp(-9*t)))
# Quick piston hiss and servo.
synth('weapon_fists', .16, lambda t, u, r: (0.30 * noise(r) * math.sin(math.pi*u)**2 + 0.22 * chirp(t, 460, -1500) * math.exp(-14*t)))
# Magnetic launch sweep.
synth('weapon_disc', .29, lambda t, u, r: (0.27 * chirp(t, 420, 3800) * math.sin(math.pi*u)**2 + 0.16 * chirp(t, 850, 1800) * math.exp(-6*t) + 0.08 * noise(r) * math.exp(-12*t)))
# Impact transient and decaying metallic partials, independent of the swing.
synth('robot_impact', .24, lambda t, u, r: (0.45 * noise(r) * math.exp(-42*t) + 0.22 * chirp(t, 830, -500) * math.exp(-12*t) + 0.17 * chirp(t, 1420, -300) * math.exp(-18*t) + 0.12 * chirp(t, 235, -50) * math.exp(-9*t)))
