#!/bin/bash
# buildtitle.sh <out.html> <keys e.g. T,H,S,D> <h1 title>
set -e; cd /c/dev/wow-addons/dopamine-loot/docs/mockups; SP=/c/dev/wow-addons/dopamine-loot/docs/mockups/src
OUT=$1; KEYS=$2; H1=$3; JS=${4:-cine.js}; SV=${5:-CNS}; FIRST=${KEYS%%,*}
{ cat $SP/$JS; echo "const TPAGE = '$KEYS'.split(','); for (const k of Object.keys(OPTS)) if (!TPAGE.includes(k)) delete OPTS[k];"; } > $SP/titles.inc.js
perl -0pe '
  BEGIN { local $/; open my $f, "<", "'$SP'/titles.inc.js"; $inc = <$f>; }
  s/^const OPTS = \{\n.*?^\};\n/$inc/ms;
  s/length: 8\.2,/length: o.len || 8.2,/;
  s/t < IT \+ 3\.2 \?/t < IT + (o.hold ?? 3.2) ?/; s/\(t - IT - 3\.2\) \/ \.8/(t - IT - (o.hold ?? 3.2)) \/ .8/;
  s/(function begin\(opt, mute = false\) \{[^\n]*?)\}\n/$1 if (!mute \&\& document.getElementById("jump").checked) { S.mute = true; const d = 1 \/ 60; while (S.lt < IT - .35) { step(d); render(d); } LP.length = 0; S.mute = false; } }\n/;
  s/Object\.assign\(SOUNDS, R12S, R15S, R17S, R18S, R19S, R30S\);/Object.assign(SOUNDS, R12S, R15S, R17S, R18S, R19S, R30S, '"$SV"');/;
  s/^begin\(\x27M\x27, true\);/begin(\x27'$FIRST'\x27, true);/m;
  s/<title>[^<]*<\/title>/<title>Level-up: tenth-level title screen<\/title>/;
  s/<h1>Tenth level: heartbeat on the XP bar<\/h1>/<h1>'"$H1"'<\/h1>/;
  s/Every tenth level: a big whole-screen moment that l[^<]*/Every tenth level: the title screen after the big moment (Level 20 + what you gained)./;
  s/(Tenth level \(19 → 20\)<\/span>)/Tenth-level title (19 → 20)<\/span>/;
  s/(\+ \x27<div class="row"><span>On a phone)/+ \x27<div class="row"><span>Start at<\/span><div class="toggles"><label><input type="checkbox" id="jump" checked> Skip to the title (untick to see the XP bar blast first)<\/label><\/div><\/div>\x27 $1/;
' levelup-tenth-xpheart.html > $OUT
grep -c "titleType\|id=\"jump\"\|$SV);" $OUT
