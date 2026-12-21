#!/bin/bash
# buildt10w.sh <out.html> <page js e.g. t10w1.js> <h1>   (tenth level, whole-scene round: t10s.js 1-40 + t10w.js + the page)
set -e; cd /c/dev/wow-addons/dopamine-loot/docs/mockups; SP=/c/dev/wow-addons/dopamine-loot/docs/mockups/src
OUT=$1; PAGE=$2; H1=$3
{ sed -n 1,40p $SP/t10s.js; cat $SP/t10w.js; IFS=+ read -ra PP <<< "$PAGE"; n=${#PP[@]}; for ((j=0; j<n; j++)); do if ((j < n - 1)); then grep -v "^const OPTS = \|^const TPS = " $SP/${PP[j]}; else cat $SP/${PP[j]}; fi; done; } > $SP/t10w.inc.js
perl -0pe '
  BEGIN { local $/; open my $f, "<", "'$SP'/t10w.inc.js"; $inc = <$f>; }
  s/^const OPTS = PAGE === 1 \?[^\n]*\n/$inc/m;
  s/Object\.assign\(SOUNDS, R12S, R15S, R17S, R18S, R19S, R30S\);/Object.assign(SOUNDS, R12S, R15S, R17S, R18S, R19S, R30S, T3S, TPS);/;
  s/function snd\(name, fn\) \{ /function snd(name, fn) { if (typeof OPTS !== "undefined" && OPTS[OPT] && OPTS[OPT].mute && OPTS[OPT].mute[name]) return; /;
  s/<title>[^<]*<\/title>/<title>Level-up: tenth level, whole scenes<\/title>/;
  s/<h1>[^<]*<\/h1>/<h1>'"$H1"'<\/h1>/;
  s/<small>Every tenth level: the locked level-up, changed or added to\. A is the every-level moment\.<\/small>/<small>Every tenth level, whole scenes: each option is its own scene from the first frame (no 2b coins), its level and gains shown in its own material. A is the every-level moment, for comparison.<\/small>/;
' levelup-2b-tenth.html > $OUT
grep -c "TPS\|OPTS\[OPT\].mute\|whole scenes" $OUT
