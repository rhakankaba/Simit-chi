"""
Generates a 100% original, royalty-free, cheerful Turkish-inspired instrumental
background music loop for Simit-chi:
  assets/audio/music/simit_chi_theme.mp3

Instruments (physically modeled / synthesized with numpy):
  - Baglama / Saz (double-course Karplus-Strong plucked string)
  - Kanun / Acoustic strum accompaniment
  - Warm acoustic bass
  - Soft Darbuka (Dum / Tek / Ka) + Def shimmer
  - Gentle Kaval / breathy flute counter-melody in the bridge

Mastered with speech-friendly EQ (gentle dip around 2.2 kHz so Turkish voiceovers
remain crystal clear) and exact bar-aligned tail wrap-around for a seamless loop.
"""

from __future__ import annotations

import math
import os
import subprocess
import tempfile
import wave
from pathlib import Path

import imageio_ffmpeg
import numpy as np

SR = 44100
BPM = 116.0
BEAT_SEC = 60.0 / BPM
BAR_BEATS = 4.0
NUM_BARS = 24
TOTAL_BEATS = NUM_BARS * BAR_BEATS
TOTAL_SEC = TOTAL_BEATS * BEAT_SEC
TOTAL_SAMPLES = int(round(TOTAL_SEC * SR))

NOTE_SEMITONES = {
    "C": 0, "C#": 1, "Db": 1, "D": 2, "D#": 3, "Eb": 3,
    "E": 4, "F": 5, "F#": 6, "Gb": 6, "G": 7, "G#": 8,
    "Ab": 8, "A": 9, "A#": 10, "Bb": 10, "B": 11,
}


def note_freq(name: str) -> float:
    octave = int(name[-1])
    pitch = name[:-1]
    midi = (octave + 1) * 12 + NOTE_SEMITONES[pitch]
    return 440.0 * (2.0 ** ((midi - 69) / 12.0))


def karplus_strong(
    freq: float,
    duration: float,
    brightness: float = 0.62,
    decay: float = 0.9965,
    rng: np.random.Generator | None = None,
) -> np.ndarray:
    """Warm plucked string synthesis (Baglama / Kanun)."""
    if rng is None:
        rng = np.random.default_rng(42)
    n_samples = max(1, int(duration * SR))
    period = max(2, int(round(SR / freq)))

    # Initial pluck burst: filtered noise + soft triangle warmth
    noise = rng.uniform(-1.0, 1.0, period)
    # One-pole low-pass on initial burst for wooden plectrum feel
    buf = np.zeros(period, dtype=np.float64)
    prev = 0.0
    a = 0.25 + 0.55 * brightness
    for i in range(period):
        prev = a * noise[i] + (1.0 - a) * prev
        buf[i] = prev
    buf -= np.mean(buf)

    # Pick position comb filter (authentic baglama nasal warmth)
    pick_delay = max(1, int(period * 0.22))
    buf_comb = buf.copy()
    buf_comb[pick_delay:] -= 0.45 * buf[:-pick_delay]
    buf = buf_comb

    out = np.zeros(n_samples, dtype=np.float64)
    # Vectorized block-by-block Karplus-Strong (fast in numpy!)
    idx = 0
    cur = buf.copy()
    lp_mix = 0.48 + 0.22 * (1.0 - brightness)
    while idx < n_samples:
        chunk = min(period, n_samples - idx)
        out[idx : idx + chunk] = cur[:chunk]
        idx += chunk
        # Next period: circular average lowpass + damping
        rolled = np.roll(cur, 1)
        cur = decay * ((1.0 - lp_mix) * cur + lp_mix * rolled)

    # Smooth release fade so notes never click
    fade = min(int(0.025 * SR), n_samples // 3)
    if fade > 1:
        out[-fade:] *= np.linspace(1.0, 0.0, fade)
    # Tiny attack ramp (2ms)
    atk = min(int(0.002 * SR), n_samples // 4)
    if atk > 1:
        out[:atk] *= np.linspace(0.0, 1.0, atk)
    return out


def synth_baglama(freq: float, duration: float, vel: float, rng: np.random.Generator) -> np.ndarray:
    """Double-course Baglama/Saz note (unison + subtle detune + octave shimmer)."""
    s1 = karplus_strong(freq, duration + 0.12, brightness=0.66, decay=0.9958, rng=rng)
    s2 = karplus_strong(freq * 1.0022, duration + 0.12, brightness=0.58, decay=0.9952, rng=rng)
    # Subtle lower-amplitude octave harmonic for saz brilliance
    s3 = karplus_strong(freq * 2.0, min(duration * 0.65, 0.35), brightness=0.45, decay=0.991, rng=rng)
    sig = 0.56 * s1 + 0.44 * s2
    sig[: len(s3)] += 0.14 * s3
    return sig * vel


def synth_kanun(freq: float, duration: float, vel: float, rng: np.random.Generator) -> np.ndarray:
    """Bright, delicate Kanun/harp-like accompaniment pluck."""
    s1 = karplus_strong(freq, duration + 0.18, brightness=0.72, decay=0.9945, rng=rng)
    s2 = karplus_strong(freq * 0.9988, duration + 0.18, brightness=0.60, decay=0.9940, rng=rng)
    return (0.6 * s1 + 0.4 * s2) * vel


def synth_bass(freq: float, duration: float, vel: float) -> np.ndarray:
    """Warm acoustic bass bounce."""
    n = int((duration + 0.08) * SR)
    t = np.arange(n, dtype=np.float64) / SR
    env = np.exp(-t * 4.2) * (1.0 - np.exp(-t * 95.0))
    sig = (
        0.78 * np.sin(2 * np.pi * freq * t)
        + 0.18 * np.sin(2 * np.pi * freq * 2.0 * t) * np.exp(-t * 6.0)
        + 0.04 * np.sin(2 * np.pi * freq * 3.0 * t) * np.exp(-t * 9.0)
    )
    fade = min(int(0.02 * SR), n // 3)
    if fade > 1:
        env[-fade:] *= np.linspace(1.0, 0.0, fade)
    return sig * env * vel


def synth_kaval(freq: float, duration: float, vel: float, rng: np.random.Generator) -> np.ndarray:
    """Warm breathy Turkish kaval/flute voice with gentle vibrato."""
    n = int((duration + 0.10) * SR)
    t = np.arange(n, dtype=np.float64) / SR
    vib = 1.0 + 0.0045 * np.sin(2 * np.pi * 5.1 * t) * np.clip(t / 0.18, 0.0, 1.0)
    phase = 2 * np.pi * np.cumsum(freq * vib) / SR
    tone = (
        0.76 * np.sin(phase)
        + 0.17 * np.sin(2.0 * phase)
        + 0.05 * np.sin(3.0 * phase)
    )
    # Soft breath air
    breath = rng.normal(0.0, 0.035, n)
    # Smooth envelope
    atk = min(int(0.065 * SR), n // 3)
    rel = min(int(0.095 * SR), n // 3)
    env = np.ones(n, dtype=np.float64)
    if atk > 1:
        env[:atk] = np.linspace(0.0, 1.0, atk) ** 1.3
    if rel > 1:
        env[-rel:] = np.linspace(1.0, 0.0, rel) ** 1.4
    return (tone + breath) * env * vel


def synth_dum(vel: float = 1.0) -> np.ndarray:
    """Darbuka Dum: warm pitched membrane thump."""
    n = int(0.24 * SR)
    t = np.arange(n, dtype=np.float64) / SR
    f = 74.0 + 82.0 * np.exp(-t * 34.0)
    phase = 2 * np.pi * np.cumsum(f) / SR
    body = np.sin(phase) * np.exp(-t * 13.5)
    click = np.sin(2 * np.pi * 240.0 * t) * np.exp(-t * 90.0) * 0.28
    return (body + click) * vel


def synth_tek(vel: float, rng: np.random.Generator) -> np.ndarray:
    """Darbuka Tek: crisp rim slap."""
    n = int(0.11 * SR)
    t = np.arange(n, dtype=np.float64) / SR
    ring = (
        0.55 * np.sin(2 * np.pi * 540.0 * t)
        + 0.30 * np.sin(2 * np.pi * 890.0 * t)
    ) * np.exp(-t * 42.0)
    noise = rng.normal(0.0, 0.35, n) * np.exp(-t * 75.0)
    return (ring + noise) * vel


def synth_def_shimmer(vel: float, rng: np.random.Generator) -> np.ndarray:
    """Soft tambourine/def jingle on off-beats."""
    n = int(0.09 * SR)
    t = np.arange(n, dtype=np.float64) / SR
    # High-passed metallic burst via differencing white noise
    raw = rng.normal(0.0, 1.0, n)
    hp = np.diff(raw, prepend=0.0)
    hp = np.diff(hp, prepend=0.0) * 0.25
    jingle = (
        0.22 * np.sin(2 * np.pi * 4350.0 * t)
        + 0.18 * np.sin(2 * np.pi * 5820.0 * t)
    )
    env = np.exp(-t * 38.0) * (1.0 - np.exp(-t * 250.0))
    return (hp * 0.5 + jingle * 0.4) * env * vel


def add_wrapped(stereo: np.ndarray, start_beat: float, sig: np.ndarray, pan: float = 0.0) -> None:
    """Mixes a mono signal into stereo buffer with seamless loop wrap-around."""
    start_idx = int(round(start_beat * BEAT_SEC * SR)) % TOTAL_SAMPLES
    # Constant-power pan (-1 left, 0 center, +1 right)
    angle = (pan + 1.0) * 0.25 * math.pi
    l_gain = math.cos(angle)
    r_gain = math.sin(angle)

    n = len(sig)
    end_idx = start_idx + n
    if end_idx <= TOTAL_SAMPLES:
        stereo[start_idx:end_idx, 0] += sig * l_gain
        stereo[start_idx:end_idx, 1] += sig * r_gain
    else:
        first = TOTAL_SAMPLES - start_idx
        stereo[start_idx:TOTAL_SAMPLES, 0] += sig[:first] * l_gain
        stereo[start_idx:TOTAL_SAMPLES, 1] += sig[:first] * r_gain
        rem = n - first
        # Handle very long tail wrapping safely
        pos = 0
        while rem > 0:
            take = min(rem, TOTAL_SAMPLES)
            stereo[:take, 0] += sig[first + pos : first + pos + take] * l_gain
            stereo[:take, 1] += sig[first + pos : first + pos + take] * r_gain
            pos += take
            rem -= take


def add_room_reverb(stereo: np.ndarray) -> np.ndarray:
    """Adds subtle, warm acoustic room reflections (wrapped seamlessly for looping)."""
    out = stereo.copy()
    taps = [
        (0.023, 0.13, True),
        (0.041, 0.10, False),
        (0.067, 0.075, True),
        (0.097, 0.05, False),
    ]
    for delay_s, gain, swap in taps:
        shift = int(round(delay_s * SR))
        delayed = np.roll(stereo, shift, axis=0)
        if swap:
            delayed = delayed[:, ::-1]
        out += delayed * gain
    return out


def build_song() -> np.ndarray:
    rng = np.random.default_rng(2026)
    mix = np.zeros((TOTAL_SAMPLES, 2), dtype=np.float64)

    # Chord progression across 24 bars (each bar = 4 beats):
    # A1 (1-4): Sunny D major Istanbul morning
    # A2 (5-8): Joyful answer
    # B1 (9-12): Warm Hicaz/Nikriz bazaar spice (D7/Gm -> A7 -> Dm -> A7)
    # B2 (13-16): Playful climb back to D major
    # C  (17-20): Warm nostalgic acoustic/kaval interlude
    # A3 (21-24): Full festive Simit-chi finale hook
    chords = [
        # Bars 0-3 (A1)
        ("D2", ["D3", "F#3", "A3", "D4"]),
        ("A2", ["E3", "A3", "C#4", "E4"]),
        ("G2", ["D3", "G3", "B3", "D4"]),
        ("A2", ["E3", "G3", "A3", "C#4"]),
        # Bars 4-7 (A2)
        ("D2", ["D3", "F#3", "A3", "D4"]),
        ("B2", ["D3", "F#3", "B3", "D4"]),
        ("G2", ["D3", "G3", "B3", "D4"]),
        ("A2", ["E3", "A3", "C#4", "E4"]),
        # Bars 8-11 (B1 — Hicaz / bazaar warmth)
        ("D2", ["D3", "F#3", "A3", "C4"]),
        ("G2", ["D3", "G3", "Bb3", "D4"]),
        ("A2", ["E3", "A3", "C#4", "E4"]),
        ("D2", ["D3", "F3", "A3", "D4"]),
        # Bars 12-15 (B2 — festive return)
        ("G2", ["D3", "G3", "Bb3", "D4"]),
        ("D2", ["D3", "F#3", "A3", "D4"]),
        ("E2", ["E3", "G3", "B3", "E4"]),
        ("A2", ["E3", "G3", "A3", "C#4"]),
        # Bars 16-19 (C — warm nostalgic kaval section)
        ("G2", ["D3", "G3", "B3", "D4"]),
        ("D2", ["D3", "F#3", "A3", "D4"]),
        ("B2", ["D3", "F#3", "B3", "D4"]),
        ("A2", ["E3", "A3", "C#4", "E4"]),
        # Bars 20-23 (A3 — cheerful reprise)
        ("D2", ["D3", "F#3", "A3", "D4"]),
        ("G2", ["D3", "G3", "B3", "D4"]),
        ("A2", ["E3", "G3", "A3", "C#4"]),
        ("D2", ["D3", "F#3", "A3", "D4"]),
    ]

    # 1. Bass + Kanun accompaniment + Darbuka/Def groove
    for bar_idx, (bass_root, chord_notes) in enumerate(chords):
        bar_start = bar_idx * 4.0
        root_f = note_freq(bass_root)
        fifth_f = root_f * 1.4983  # musical fifth

        is_bridge_c = 16 <= bar_idx <= 19
        perc_scale = 0.62 if is_bridge_c else 1.0

        # Warm bass bounce (beats 0, 1.5, 2, 3.5)
        add_wrapped(mix, bar_start + 0.0, synth_bass(root_f, 0.75 * BEAT_SEC, 0.25), pan=-0.05)
        add_wrapped(mix, bar_start + 1.5, synth_bass(fifth_f, 0.45 * BEAT_SEC, 0.16), pan=-0.05)
        add_wrapped(mix, bar_start + 2.0, synth_bass(fifth_f, 0.70 * BEAT_SEC, 0.22), pan=-0.05)
        add_wrapped(mix, bar_start + 3.5, synth_bass(root_f * 1.122, 0.40 * BEAT_SEC, 0.14), pan=-0.05)

        # Kanun gentle off-beat chords & arpeggios
        for beat_off in (0.5, 1.5, 2.5, 3.5):
            for ni, nname in enumerate(chord_notes):
                strum_delay = ni * 0.032
                vel = 0.068 if beat_off in (0.5, 2.5) else 0.052
                add_wrapped(
                    mix,
                    bar_start + beat_off + strum_delay,
                    synth_kanun(note_freq(nname), 0.55 * BEAT_SEC, vel, rng),
                    pan=0.28 - ni * 0.12,
                )

        # Darbuka Turkish 4/4 Oyun Havasi / Ciftetelli-lite groove:
        # Dum (0), Tek (0.75), Ka (1.0), Tek (1.5), Dum (2.0), Tek (2.5), Dum (3.0), Tek (3.5)
        add_wrapped(mix, bar_start + 0.0, synth_dum(0.24 * perc_scale), pan=-0.12)
        add_wrapped(mix, bar_start + 0.75, synth_tek(0.11 * perc_scale, rng), pan=0.14)
        add_wrapped(mix, bar_start + 1.0, synth_tek(0.15 * perc_scale, rng), pan=0.16)
        add_wrapped(mix, bar_start + 1.5, synth_tek(0.10 * perc_scale, rng), pan=0.12)
        add_wrapped(mix, bar_start + 2.0, synth_dum(0.20 * perc_scale), pan=-0.10)
        add_wrapped(mix, bar_start + 2.5, synth_tek(0.13 * perc_scale, rng), pan=0.15)
        add_wrapped(mix, bar_start + 3.0, synth_dum(0.16 * perc_scale), pan=-0.10)
        add_wrapped(mix, bar_start + 3.5, synth_tek(0.16 * perc_scale, rng), pan=0.16)
        if bar_idx % 4 == 3:
            # Playful darbuka turnaround fill at end of each 4-bar phrase
            add_wrapped(mix, bar_start + 3.75, synth_tek(0.13 * perc_scale, rng), pan=0.18)

        # Soft Def / Tef shimmer on upbeats (except gentle C section)
        if not is_bridge_c:
            for sh_off in (0.5, 1.5, 2.5, 3.5):
                add_wrapped(mix, bar_start + sh_off, synth_def_shimmer(0.085, rng), pan=-0.30)

    # 2. Lead Baglama Melody: list of (start_beat, note_name, dur_beats, velocity)
    # Catchy, upbeat Turkish street folk melody!
    melody: list[tuple[float, str, float, float]] = [
        # --- Section A1 (Bars 0-3: beats 0..16) ---
        (0.0, "A4", 0.5, 0.24), (0.5, "B4", 0.5, 0.22), (1.0, "D5", 0.75, 0.28), (1.75, "C#5", 0.25, 0.20),
        (2.0, "B4", 0.5, 0.24), (2.5, "A4", 0.5, 0.23), (3.0, "F#4", 0.75, 0.25), (3.75, "A4", 0.25, 0.19),
        (4.0, "E4", 0.5, 0.23), (4.5, "F#4", 0.5, 0.22), (5.0, "G4", 0.5, 0.25), (5.5, "A4", 0.5, 0.24),
        (6.0, "C#5", 1.0, 0.26), (7.0, "A4", 0.75, 0.22),
        (8.0, "B4", 0.5, 0.25), (8.5, "D5", 0.5, 0.26), (9.0, "C#5", 0.5, 0.24), (9.5, "B4", 0.5, 0.23),
        (10.0, "A4", 0.5, 0.25), (10.5, "G4", 0.5, 0.22), (11.0, "F#4", 0.75, 0.24), (11.75, "G4", 0.25, 0.19),
        (12.0, "A4", 0.5, 0.26), (12.5, "G4", 0.5, 0.22), (13.0, "F#4", 0.5, 0.23), (13.5, "E4", 0.5, 0.22),
        (14.0, "A4", 1.5, 0.25),

        # --- Section A2 (Bars 4-7: beats 16..32) ---
        (16.0, "A4", 0.5, 0.25), (16.5, "B4", 0.5, 0.23), (17.0, "D5", 0.5, 0.28), (17.5, "E5", 0.5, 0.27),
        (18.0, "F#5", 0.75, 0.29), (18.75, "E5", 0.25, 0.22), (19.0, "D5", 0.75, 0.26),
        (20.0, "D5", 0.5, 0.25), (20.5, "C#5", 0.5, 0.23), (21.0, "B4", 0.75, 0.26), (21.75, "A4", 0.25, 0.20),
        (22.0, "F#4", 1.0, 0.24), (23.0, "B4", 0.75, 0.23),
        (24.0, "G4", 0.5, 0.24), (24.5, "A4", 0.5, 0.24), (25.0, "B4", 0.5, 0.26), (25.5, "D5", 0.5, 0.27),
        (26.0, "C#5", 0.5, 0.25), (26.5, "B4", 0.5, 0.23), (27.0, "A4", 0.75, 0.25),
        (28.0, "E5", 0.5, 0.27), (28.5, "D5", 0.5, 0.24), (29.0, "C#5", 0.5, 0.24), (29.5, "B4", 0.5, 0.22),
        (30.0, "A4", 1.5, 0.26),

        # --- Section B1 (Bars 8-11: beats 32..48 — Hicaz / Bazaar Flavor!) ---
        (32.0, "D5", 0.5, 0.26), (32.5, "C#5", 0.5, 0.24), (33.0, "D5", 0.5, 0.27), (33.5, "A4", 0.5, 0.23),
        (34.0, "Bb4", 0.75, 0.26), (34.75, "A4", 0.25, 0.21), (35.0, "G4", 0.75, 0.24),
        (36.0, "G4", 0.5, 0.24), (36.5, "A4", 0.5, 0.25), (37.0, "Bb4", 0.5, 0.27), (37.5, "C#5", 0.5, 0.26),
        (38.0, "D5", 1.0, 0.28), (39.0, "Bb4", 0.75, 0.23),
        (40.0, "C#5", 0.5, 0.26), (40.5, "Bb4", 0.5, 0.24), (41.0, "A4", 0.5, 0.25), (41.5, "G4", 0.5, 0.23),
        (42.0, "A4", 0.75, 0.26), (42.75, "Bb4", 0.25, 0.21), (43.0, "C#5", 0.75, 0.25),
        (44.0, "D5", 0.75, 0.28), (44.75, "C#5", 0.25, 0.21), (45.0, "Bb4", 0.5, 0.24), (45.5, "A4", 0.5, 0.24),
        (46.0, "D4", 1.25, 0.24),

        # --- Section B2 (Bars 12-15: beats 48..64 — Festive Climb) ---
        (48.0, "G4", 0.5, 0.25), (48.5, "Bb4", 0.5, 0.25), (49.0, "D5", 0.75, 0.28), (49.75, "C#5", 0.25, 0.21),
        (50.0, "Bb4", 0.5, 0.24), (50.5, "A4", 0.5, 0.24), (51.0, "G4", 0.75, 0.24),
        (52.0, "F#4", 0.5, 0.25), (52.5, "A4", 0.5, 0.25), (53.0, "D5", 0.75, 0.28), (53.75, "E5", 0.25, 0.22),
        (54.0, "D5", 0.75, 0.26), (55.0, "A4", 0.75, 0.23),
        (56.0, "B4", 0.5, 0.25), (56.5, "C#5", 0.5, 0.25), (57.0, "D5", 0.5, 0.27), (57.5, "E5", 0.5, 0.27),
        (58.0, "G4", 0.5, 0.23), (58.5, "B4", 0.5, 0.25), (59.0, "E5", 0.75, 0.26),
        (60.0, "C#5", 0.5, 0.26), (60.5, "B4", 0.5, 0.24), (61.0, "A4", 0.5, 0.25), (61.5, "G4", 0.5, 0.23),
        (62.0, "A4", 1.5, 0.26),

        # --- Section C (Bars 16-19: beats 64..80 — Gentle Baglama Arpeggio under Kaval) ---
        (64.0, "B4", 1.0, 0.17), (65.0, "D5", 1.0, 0.17), (66.0, "B4", 1.0, 0.16), (67.0, "G4", 1.0, 0.16),
        (68.0, "A4", 1.0, 0.17), (69.0, "D5", 1.0, 0.17), (70.0, "A4", 1.0, 0.16), (71.0, "F#4", 1.0, 0.16),
        (72.0, "F#4", 1.0, 0.17), (73.0, "B4", 1.0, 0.17), (74.0, "D5", 1.0, 0.17), (75.0, "B4", 1.0, 0.16),
        (76.0, "A4", 0.5, 0.20), (76.5, "B4", 0.5, 0.20), (77.0, "C#5", 0.5, 0.22), (77.5, "D5", 0.5, 0.23),
        (78.0, "E5", 1.0, 0.24), (79.0, "C#5", 0.75, 0.22),

        # --- Section A3 (Bars 20-23: beats 80..96 — Joyful Finale Hook) ---
        (80.0, "A4", 0.5, 0.26), (80.5, "B4", 0.5, 0.24), (81.0, "D5", 0.75, 0.29), (81.75, "E5", 0.25, 0.23),
        (82.0, "F#5", 0.5, 0.29), (82.5, "E5", 0.5, 0.25), (83.0, "D5", 0.75, 0.27),
        (84.0, "B4", 0.5, 0.25), (84.5, "D5", 0.5, 0.26), (85.0, "G5", 0.5, 0.28), (85.5, "F#5", 0.5, 0.26),
        (86.0, "E5", 0.5, 0.25), (86.5, "D5", 0.5, 0.24), (87.0, "B4", 0.75, 0.25),
        (88.0, "C#5", 0.5, 0.26), (88.5, "D5", 0.5, 0.26), (89.0, "E5", 0.5, 0.27), (89.5, "C#5", 0.5, 0.24),
        (90.0, "A4", 0.5, 0.25), (90.5, "B4", 0.5, 0.24), (91.0, "C#5", 0.75, 0.25),
        (92.0, "D5", 0.75, 0.30), (92.75, "C#5", 0.25, 0.21), (93.0, "D5", 0.5, 0.26), (93.5, "A4", 0.5, 0.24),
        (94.0, "D5", 1.25, 0.28), (95.5, "A4", 0.45, 0.20),
    ]

    for start_b, nname, dur_b, vel in melody:
        sig = synth_baglama(note_freq(nname), dur_b * BEAT_SEC, vel, rng)
        add_wrapped(mix, start_b, sig, pan=-0.08)

    # 3. Warm Kaval / Flute counter-melody in Section C (bars 16-19) & gentle harmony in A3
    kaval_notes: list[tuple[float, str, float, float]] = [
        (64.0, "G5", 1.5, 0.14), (65.5, "F#5", 0.5, 0.12), (66.0, "E5", 1.0, 0.13), (67.0, "D5", 1.0, 0.12),
        (68.0, "F#5", 1.5, 0.14), (69.5, "E5", 0.5, 0.12), (70.0, "D5", 1.5, 0.13),
        (72.0, "D5", 1.0, 0.13), (73.0, "E5", 1.0, 0.13), (74.0, "F#5", 1.0, 0.14), (75.0, "D5", 1.0, 0.12),
        (76.0, "E5", 2.0, 0.14), (78.0, "A4", 1.5, 0.11),
        # Subtle warm echo on final 2 bars
        (92.0, "F#5", 1.5, 0.10), (94.0, "F#5", 1.5, 0.10),
    ]
    for start_b, nname, dur_b, vel in kaval_notes:
        sig = synth_kaval(note_freq(nname), dur_b * BEAT_SEC, vel, rng)
        add_wrapped(mix, start_b, sig, pan=0.16)

    # 4. Warm room reverb + soft saturation limiter
    mix = add_room_reverb(mix)
    peak = np.max(np.abs(mix))
    if peak > 0:
        mix = mix / peak * 0.86
    mix = np.tanh(mix * 1.12) / math.tanh(1.12) * 0.88
    return mix


def main() -> None:
    root = Path(__file__).resolve().parent.parent
    out_dir = root / "assets" / "audio" / "music"
    out_dir.mkdir(parents=True, exist_ok=True)
    out_mp3 = out_dir / "simit_chi_theme.mp3"

    print(f"Synthesizing Simit-chi Turkish theme ({NUM_BARS} bars, {TOTAL_SEC:.2f}s @ {BPM:.0f} BPM)...")
    stereo = build_song()
    pcm16 = np.clip(stereo * 32767.0, -32768, 32767).astype(np.int16)

    ffmpeg_exe = imageio_ffmpeg.get_ffmpeg_exe()
    with tempfile.TemporaryDirectory() as tmp:
        wav_path = Path(tmp) / "simit_chi_theme.wav"
        with wave.open(str(wav_path), "wb") as wf:
            wf.setnchannels(2)
            wf.setsampwidth(2)
            wf.setframerate(SR)
            wf.writeframes(pcm16.tobytes())

        # Speech-friendly EQ (gentle warmth + slight 2.2 kHz voice pocket dip) + loudnorm
        af = (
            "highpass=f=45,"
            "equalizer=f=2200:t=q:w=1.2:g=-2.5,"
            "lowshelf=f=140:g=1.5,"
            "loudnorm=I=-18:TP=-2.0:LRA=8"
        )
        cmd = [
            ffmpeg_exe,
            "-y",
            "-i", str(wav_path),
            "-af", af,
            "-c:a", "libmp3lame",
            "-b:a", "112k",
            "-ar", "44100",
            str(out_mp3),
        ]
        subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)

    size_kb = out_mp3.stat().st_size / 1024.0
    print(f"Created {out_mp3} ({size_kb:.1f} KB)")


if __name__ == "__main__":
    main()
