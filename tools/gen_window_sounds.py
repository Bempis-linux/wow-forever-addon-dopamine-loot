#!/usr/bin/env python3
"""The settings window's own sounds (docs/mockups/settings-window-r8.html), rendered from the page's formulas to OGG.
Soft sines and a bell: nothing here may tire (docs/style-guide.md, "Sound fatigue"). Needs numpy and ffmpeg.
    python3 tools/gen_window_sounds.py        (writes DopamineLoot/Media/Win*.ogg)
"""
import os
import subprocess
import wave
import numpy as np

RATE = 44100
OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "DopamineLoot", "Media")


def tone(f, dur, gain, at=0.0, bend=1.0, atk=0.006):
    """A sine whose pitch glides to f * bend, with a quick attack and an exponential fade."""
    return ("tone", f, dur, gain, at, bend, atk)


def bell(f, dur, gain, at=0.0):
    return [tone(f, dur, gain, at), tone(f * 1.004, dur * .9, gain * .5, at), tone(f * 2, dur * .5, gain * .3, at)]


def render(parts):
    end = max(p[4] + p[2] for p in parts) + .03
    out = np.zeros(int(RATE * end))
    for _, f, dur, gain, at, bend, atk in parts:
        n = int(RATE * dur)
        t = np.arange(n) / RATE
        phase = 2 * np.pi * np.cumsum(f * bend ** (t / dur)) / RATE
        env = np.minimum(1, t / atk) * np.exp(-5.5 * t / dur) * np.minimum(1, (dur - t) / .01)
        i = int(RATE * at)
        out[i:i + n] += gain * env * np.sin(phase)
    return out


# name: (parts, peak in dB). The longer moments sit under the popup sounds, the ticks well under those.
SOUNDS = {
    "WinOpen": ([tone(294, .3, .035, 0, 1, .02), tone(392, .3, .035, .05, 1, .02), tone(494, .3, .035, .1, 1, .02), tone(98, .2, .1)], -9),
    "WinClose": ([tone(196, .2, .06, 0, .7)], -12),
    "WinGrow": ([tone(130, .2, .1, 0, 1.5), *bell(440, .5, .035, .16)], -10),
    "WinBack": ([tone(196, .18, .07, 0, .66)], -12),
    "WinOn": ([tone(147, .1, .11, 0, .8), *bell(587, .45, .03, .03)], -11),
    "WinOff": ([tone(131, .1, .11, 0, .8)], -13),
    "WinTick": ([tone(165, .04, .035)], -18),
    "WinFold": ([tone(196, .24, .08, 0, .62), *bell(587, .4, .028, .22)], -11),
    "WinUnfold": ([tone(123, .24, .09, 0, 1.55), *bell(494, .5, .03, .22)], -11),
    "WinRoll": ([tone(262, .06, .04), tone(220, .06, .04, .04), tone(185, .06, .04, .08)], -15),
}
# stepping from feature to feature: five notes of a scale, so a run of clicks never repeats one
for i, note in enumerate((392, 440, 523.25, 587.33, 659.25)):
    SOUNDS["WinJump%d" % (i + 1)] = ([tone(165, .1, .07, 0, 1.2), *bell(note, .35, .025, .04)], -13)

for name, (parts, peak) in SOUNDS.items():
    x = render(parts)
    x *= 10 ** (peak / 20) / np.abs(x).max()
    wav = os.path.join(OUT, name + ".wav")
    with wave.open(wav, "wb") as w:
        w.setnchannels(1), w.setsampwidth(2), w.setframerate(RATE)
        w.writeframes((x * 32767).astype("<i2").tobytes())
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", wav, "-c:a", "libvorbis", "-q:a", "5",
                    "-map_metadata", "-1", os.path.join(OUT, name + ".ogg")], check=True)
    os.remove(wav)
    print(name, "%.2f s" % (len(x) / RATE), peak, "dB")
