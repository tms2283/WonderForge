#!/usr/bin/env python3
"""Generate original procedural 16-bit PCM WAV sound cues for WonderForge: Genesis."""
from pathlib import Path
import math
import struct
import wave

SAMPLE_RATE = 22050
OUT_DIR = Path(__file__).resolve().parents[1] / "assets" / "audio"


def write_wav(filename: str, samples: list[float]) -> Path:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    path = OUT_DIR / filename
    with wave.open(str(path), "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SAMPLE_RATE)
        frames = bytearray()
        for s in samples:
            clamped = max(-0.98, min(0.98, s))
            frames.extend(struct.pack("<h", int(clamped * 32767.0)))
        wf.writeframes(bytes(frames))
    return path


def synth_socket_click() -> list[float]:
    dur = 0.11
    n = int(SAMPLE_RATE * dur)
    out = []
    for i in range(n):
        t = i / SAMPLE_RATE
        env = math.exp(-t * 48.0)
        tone = math.sin(2.0 * math.pi * 680.0 * t) * 0.55 + math.sin(2.0 * math.pi * 1420.0 * t) * 0.35
        snap = math.sin(2.0 * math.pi * 240.0 * t) * math.exp(-t * 85.0) * 0.45
        out.append((tone + snap) * env * 0.72)
    return out


def synth_part_reject() -> list[float]:
    dur = 0.22
    n = int(SAMPLE_RATE * dur)
    out = []
    for i in range(n):
        t = i / SAMPLE_RATE
        p1 = math.exp(-t * 28.0) * math.sin(2.0 * math.pi * 175.0 * t)
        p2 = 0.0
        if t > 0.08:
            t2 = t - 0.08
            p2 = math.exp(-t2 * 26.0) * math.sin(2.0 * math.pi * 142.0 * t2)
        out.append((p1 * 0.55 + p2 * 0.65) * 0.7)
    return out


def synth_bridge_creak() -> list[float]:
    dur = 0.42
    n = int(SAMPLE_RATE * dur)
    out = []
    for i in range(n):
        t = i / SAMPLE_RATE
        env = math.sin(math.pi * min(1.0, t / dur)) * math.exp(-t * 2.2)
        freq = 165.0 - 48.0 * (t / dur) + 14.0 * math.sin(2.0 * math.pi * 18.0 * t)
        s = math.sin(2.0 * math.pi * freq * t) * 0.6 + math.sin(2.0 * math.pi * freq * 2.03 * t) * 0.25
        out.append(s * env * 0.65)
    return out


def synth_load_pass() -> list[float]:
    notes = [(392.0, 0.0), (493.88, 0.11), (587.33, 0.22), (783.99, 0.34)]
    dur = 0.72
    n = int(SAMPLE_RATE * dur)
    out = [0.0] * n
    for freq, start in notes:
        s_idx = int(start * SAMPLE_RATE)
        for i in range(s_idx, n):
            t = (i - s_idx) / SAMPLE_RATE
            env = (1.0 - math.exp(-t * 90.0)) * math.exp(-t * 6.5)
            tone = math.sin(2.0 * math.pi * freq * t) * 0.65 + math.sin(2.0 * math.pi * freq * 2.0 * t) * 0.18
            out[i] += tone * env * 0.35
    return out


def synth_quest_chime() -> list[float]:
    notes = [(523.25, 0.0), (659.25, 0.10), (783.99, 0.20)]
    dur = 0.58
    n = int(SAMPLE_RATE * dur)
    out = [0.0] * n
    for freq, start in notes:
        s_idx = int(start * SAMPLE_RATE)
        for i in range(s_idx, n):
            t = (i - s_idx) / SAMPLE_RATE
            env = (1.0 - math.exp(-t * 100.0)) * math.exp(-t * 7.5)
            tone = math.sin(2.0 * math.pi * freq * t) * 0.7 + math.sin(2.0 * math.pi * freq * 2.0 * t) * 0.15
            out[i] += tone * env * 0.36
    return out


def synth_ui_confirm() -> list[float]:
    dur = 0.14
    n = int(SAMPLE_RATE * dur)
    out = []
    for i in range(n):
        t = i / SAMPLE_RATE
        env = (1.0 - math.exp(-t * 120.0)) * math.exp(-t * 24.0)
        tone = math.sin(2.0 * math.pi * 587.33 * t) * 0.6 + math.sin(2.0 * math.pi * 880.0 * t) * 0.25
        out.append(tone * env * 0.52)
    return out


def main() -> None:
    cues = {
        "socket_click.wav": synth_socket_click(),
        "part_reject.wav": synth_part_reject(),
        "bridge_creak.wav": synth_bridge_creak(),
        "load_pass.wav": synth_load_pass(),
        "quest_chime.wav": synth_quest_chime(),
        "ui_confirm.wav": synth_ui_confirm(),
    }
    for name, samples in cues.items():
        p = write_wav(name, samples)
        print(f"Generated {p.name} ({p.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
