#!/usr/bin/env bash
# The landings' final sounds as OGG: bash tools/landings/sounds.sh <folder with <id>-<take>.wav> <id>...
# The WAVs are balanced against each other but far under the addon's other big moments (the profession finales), and
# Barrage was hard to hear in game even after +11 dB (user, 2026-12-27). So each rarity gets one lift, a little more for
# the rarer ones, which lose more of it to the limiter. The deep bass gets 8 dB less: it holds the peaks, and the
# limiter would pull the part you hear down with it.
set -euo pipefail
src=$1; shift
out="$(cd "$(dirname "$0")/../.." && pwd)/DopamineLoot/Landings"
lift() {
  case $1 in
    XGLf|MG|YG|W6|RS2|UG|PD5|WA|YC) db=16 ;; # green
    XRsLf|MB|NB7|E2|RV|UN4|US5|PC|WJ4|JW|BV) db=17 ;; # blue
    XPLf|MP|YM|LS|RM2|UH5|PR|WZ5|ZS3|SP2) db=18 ;; # purple
    XBif|MC|CB|CW2|FS2|RT|UX|UO|PH2|PJ|WK4|WQ5) db=20 ;; # orange
    *) echo "unknown landing $1" >&2; exit 1 ;;
  esac
  echo "$db"
}
for id in "$@"; do
  db=$(lift "$id")
  for f in "$src/$id"-*.wav; do
    ffmpeg -loglevel error -y -i "$f" -map_metadata -1 -af "areverse,silenceremove=start_periods=1:start_threshold=-70dB,areverse,bass=g=-8:f=110:t=q:w=0.7,volume=${db}dB,alimiter=limit=0.87:attack=5:release=120:level=disabled" \
      -c:a libvorbis -q:a 5 "$out/$(basename "$f" .wav).ogg"
  done
done
