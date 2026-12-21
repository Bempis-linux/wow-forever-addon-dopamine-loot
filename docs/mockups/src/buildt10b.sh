#!/bin/bash
# buildt10b.sh <out.html> <keys e.g. A,B,C,D,E> <h1>   (tenth level round 5: built on 2b, from src/t10b.js)
set -e; cd /c/dev/wow-addons/dopamine-loot/docs/mockups; SP=/c/dev/wow-addons/dopamine-loot/docs/mockups/src
OUT=$1; KEYS=$2; H1=$3; FIRST=${KEYS%%,*}
{ cat $SP/t10b.js; echo "const TPAGE = '$KEYS'.split(','); for (const k of Object.keys(OPTS)) if (!TPAGE.includes(k)) delete OPTS[k];"; } > $SP/t10b.inc.js
perl -0pe '
  BEGIN { local $/; open my $f, "<", "'$SP'/t10b.inc.js"; $inc = <$f>; }
  s/^const OPTS = PAGE === 1 \?[^\n]*\n/$inc/m;
  s/Object\.assign\(SOUNDS, R12S, R15S, R17S, R18S, R19S, R30S\);/Object.assign(SOUNDS, R12S, R15S, R17S, R18S, R19S, R30S, T2S);/;
  s/function snd\(name, fn\) \{ /function snd(name, fn) { if (typeof OPTS !== "undefined" && OPTS[OPT] && OPTS[OPT].mute && OPTS[OPT].mute[name]) return; /;
  s/GAP = \.085, R0 = M\.R0 \+ \.15/GAP = o.gap || .085, R0 = M.R0 + .15/;
  s/J = M\.jolt\(t, P\)/J = o.jolt ? addJ(M.jolt(t, P), o.jolt(t, P)) : M.jolt(t, P)/;
  s/^begin\(\x27A\x27, true\);/begin(\x27'$FIRST'\x27, true);/m;
  s/<title>[^<]*<\/title>/<title>Level-up: tenth level, built on 2b<\/title>/;
  s/<h1>[^<]*<\/h1>/<h1>'"$H1"'<\/h1>/;
  s/<small>Every tenth level: the locked level-up, changed or added to\. A is the every-level moment\.<\/small>/<small>Every tenth level: the locked level-up with its hits and gains, scaled up. A is the every-level moment.<\/small>/;
' levelup-2b-tenth.html > $OUT
grep -c "T2S\|OPTS\[OPT\].mute\|o.gap\|addJ(M.jolt" $OUT
