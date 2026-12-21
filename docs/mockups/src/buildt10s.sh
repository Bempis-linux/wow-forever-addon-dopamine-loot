#!/bin/bash
# buildt10s.sh <out.html> <keys e.g. A,B,C,D,E> <h1>   (tenth level, super-dopamine round, from src/t10s.js)
set -e; cd /c/dev/wow-addons/dopamine-loot/docs/mockups; SP=/c/dev/wow-addons/dopamine-loot/docs/mockups/src
OUT=$1; KEYS=$2; H1=$3; FIRST=${KEYS%%,*}
{ cat $SP/t10s.js; echo "const TPAGE = '$KEYS'.split(','); for (const k of Object.keys(OPTS)) if (!TPAGE.includes(k)) delete OPTS[k];"; } > $SP/t10s.inc.js
perl -0pe '
  BEGIN { local $/; open my $f, "<", "'$SP'/t10s.inc.js"; $inc = <$f>; }
  s/^const OPTS = PAGE === 1 \?[^\n]*\n/$inc/m;
  s/Object\.assign\(SOUNDS, R12S, R15S, R17S, R18S, R19S, R30S\);/Object.assign(SOUNDS, R12S, R15S, R17S, R18S, R19S, R30S, T3S);/;
  s/function snd\(name, fn\) \{ /function snd(name, fn) { if (typeof OPTS !== "undefined" && OPTS[OPT] && OPTS[OPT].mute && OPTS[OPT].mute[name]) return; /;
  s/J = M\.jolt\(t, P\)/J = o.jolt ? addJ(M.jolt(t, P), o.jolt(t, P)) : M.jolt(t, P)/;
  s/draw\(S\) \{ AVOID = AV; const t = S\.lt, D = this\.length, GAP = \.085,/draw(S) { AVOID = AV; const RL = S.lt; if (o.pre) { ctx.save(); o.pre(RL); ctx.restore(); } if (o.warp) S.lt = o.warp(RL); try { const t = S.lt, D = this.length, GAP = .085,/;
  s/sheet\(t, P, key\); if \(o\.post\) \{ ctx\.save\(\); o\.post\(t, P, key\); ctx\.restore\(\); \} \} \};/if (!o.noSheet) sheet(t, P, key); if (o.post) { ctx.save(); o.post(t, P, key, RL); ctx.restore(); } } finally { S.lt = RL; } } };/;
  s/(return \{ name, length: o\.len \|\| 6\.2, view: o\.view \|\| V6, )/$1mute: o.mute, /;
  s/^begin\(\x27A\x27, true\);/begin(\x27'$FIRST'\x27, true);/m;
  s/<title>[^<]*<\/title>/<title>Level-up: tenth level, super dopamine<\/title>/;
  s/<h1>[^<]*<\/h1>/<h1>'"$H1"'<\/h1>/;
  s/<small>Every tenth level: the locked level-up, changed or added to\. A is the every-level moment\.<\/small>/<small>Every tenth level, super dopamine: each option a whole, loud version built on 2b\x27s hits and real gains. A is the every-level moment.<\/small>/;
' levelup-2b-tenth.html > $OUT
grep -c "T3S\|OPTS\[OPT\].mute\|o.pre(RL)\|finally { S.lt = RL\|noSheet) sheet\|addJ(M.jolt\|mute: o.mute" $OUT
