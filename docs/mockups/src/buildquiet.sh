#!/bin/bash
# buildquiet.sh <out.html> <keys e.g. A,B,C,D> <h1 title>   (whole tenth-level moments from src/quiet.js)
set -e; cd /c/dev/wow-addons/dopamine-loot/docs/mockups; SP=/c/dev/wow-addons/dopamine-loot/docs/mockups/src
OUT=$1; KEYS=$2; H1=$3; FIRST=${KEYS%%,*}
{ cat $SP/quiet.js; echo "const TPAGE = '$KEYS'.split(','); for (const k of Object.keys(OPTS)) if (!TPAGE.includes(k)) delete OPTS[k];"; } > $SP/quiet.inc.js
perl -0pe '
  BEGIN { local $/; open my $f, "<", "'$SP'/quiet.inc.js"; $inc = <$f>; }
  s/^const OPTS = \{\n.*?^\};\n/$inc/ms;
  s/Object\.assign\(SOUNDS, R12S, R15S, R17S, R18S, R19S, R30S\);/Object.assign(SOUNDS, R12S, R15S, R17S, R18S, R19S, R30S, QS);/;
  s/^begin\(\x27M\x27, true\);/begin(\x27'$FIRST'\x27, true);/m;
  s/<title>[^<]*<\/title>/<title>Level-up: tenth level, quiet pride<\/title>/;
  s/<h1>Tenth level: heartbeat on the XP bar<\/h1>/<h1>'"$H1"'<\/h1>/;
  s/Every tenth level: a big whole-screen moment that l[^<]*/Every tenth level: an earned milestone with quiet pride. Each option is the whole moment, from a game you named./;
' levelup-tenth-xpheart.html > $OUT
grep -c "makeQ\|, QS);\|quiet pride" $OUT
