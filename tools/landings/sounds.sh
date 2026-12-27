#!/usr/bin/env bash
# The landings' final sounds as OGG: bash tools/landings/sounds.sh <folder with <id>-<take>.wav> <id>...
# All get the same lift, so their balance stays as it was set: the WAVs sit about 11 dB under the profession
# finales at their loudest moment, and Barrage could hardly be heard in game (user, 2026-12-27). The deep bass
# gets 4 dB less of the lift: it holds the peaks, and the limiter would pull everything else down with it.
set -euo pipefail
src=$1; shift
out="$(cd "$(dirname "$0")/../.." && pwd)/DopamineLoot/Landings"
for id in "$@"; do
  for f in "$src/$id"-*.wav; do
    ffmpeg -loglevel error -y -i "$f" -map_metadata -1 -af "areverse,silenceremove=start_periods=1:start_threshold=-70dB,areverse,bass=g=-4:f=90:t=q:w=0.7,volume=11dB,alimiter=limit=0.87:attack=5:release=120:level=disabled" \
      -c:a libvorbis -q:a 5 "$out/$(basename "$f" .wav).ogg"
  done
done
