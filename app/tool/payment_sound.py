#!/usr/bin/env python3
"""Regenerates the "Payment received" and "Payment sent" sounds in assets/sounds/.

payment_received.wav, the first payment: two soft notes (E5, then B5 160 ms later), each with a
quiet octave above it; 650 ms, peak about -12 dBFS.
payment_later.wav, every later one: the same two notes together with one quiet octave; 328 ms,
peak about -14 dBFS.
payment_sent.wav, every payment sent: one note that glides up from B4 to E5 in 160 ms, with a
quiet octave above it; 434 ms, peak about -15 dBFS.

Every voice is a sine with a short linear attack, then an exponential decay to -60 dB. Mono,
44.1 kHz, 16 bit. Played by MomentSound.kt and MomentSound.swift.

Python 3 only, no packages. Run from app/: python3 tool/payment_sound.py
"""
import math
import struct
import wave

RATE = 44100
# file: length ms, attack s, voices (start ms, Hz or (from Hz, to Hz), decay ms, gain)
SOUNDS = {
    'payment_received.wav': (650, 0.010, [
        (0, 659.26, 480, 0.2),
        (0, 1318.51, 300, 0.045),
        (160, 987.77, 480, 0.2),
        (160, 1975.53, 300, 0.045),
    ]),
    'payment_later.wav': (328, 0.008, [
        (0, 659.26, 320, 0.11),
        (0, 987.77, 320, 0.11),
        (0, 1975.53, 200, 0.025),
    ]),
    'payment_sent.wav': (434, 0.014, [
        (0, (493.88, 659.26), 420, 0.17),
        (0, (987.77, 1318.51), 260, 0.035),
    ]),
}
GLIDE = 0.160


def turns(hz, s):
    """Cycles of a voice [s] seconds in. A glide is exponential over GLIDE, then holds."""
    if not isinstance(hz, tuple):
        return hz * s
    low, high = hz
    k = math.log(high / low)
    glided = low * GLIDE / k * (math.exp(k * min(s, GLIDE) / GLIDE) - 1)
    return glided + high * max(0, s - GLIDE)


def sample(t, attack, voices):
    total = 0.0
    for start, hz, decay, gain in voices:
        s = t - start / 1000
        if s < 0:
            continue
        level = s / attack if s < attack else 0.001 ** ((s - attack) / (decay / 1000))
        total += gain * level * math.sin(2 * math.pi * turns(hz, s))
    return total


for name, (length, attack, voices) in SOUNDS.items():
    samples = [sample(n / RATE, attack, voices) for n in range(RATE * length // 1000)]
    with wave.open(f'assets/sounds/{name}', 'wb') as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(b''.join(struct.pack('<h', round(s * 32767)) for s in samples))
    print(f'{name}: {len(samples)} samples, peak {20 * math.log10(max(map(abs, samples))):.1f} dBFS')
