#!/bin/bash
# buildt10n.sh <out.html> "<OPTS entries>" "<h1>"   e.g. buildt10n.sh levelup-tenth-n1.html "R: OPT_R, B: OPT_TB" "Tenth level, page 1"
# base = the locked 2b page (A unchanged, its no-mana B dropped) + rvkit.js + t10n.js
set -e; cd /c/dev/wow-addons/dopamine-loot/docs/mockups; OUT=$1; ENT=$2; H1=$3
cat src/rvkit.js src/t10n.js > src/t10n.inc.js
perl -0pe '
  BEGIN { local $/; open my $f, "<", "src/t10n.inc.js"; $inc = <$f>; }
  s/(  B: makeT\(\x27B\x27, \x27B\. Same, a class without mana\x27[^\n]*\n)/  '"$ENT"',\n/;
  s/^const OPTS = \{/$inc\nconst OPTS = {/m;
  s/Object\.assign\(SOUNDS, R12S, R15S, R17S, R18S, R19S\);/Object.assign(SOUNDS, R12S, R15S, R17S, R18S, R19S, TNS);/;
  s/<title>[^<]*<\/title>/<title>Level-up: tenth level from scratch<\/title>/;
  s/<h1>[^<]*<\/h1>/<h1>'"$H1"'<\/h1>/;
  s/Level up \(23 → 24\)/Play (29 → 30)/;
  s/<small>[^<]*<\/small>/<small>Every tenth level (29 → 30): whole scenes, a power surge and the tally of the last ten levels. A is the every-level moment, for comparison.<\/small>/;
' levelup-2b-stats-final.html > $OUT
grep -c "TNS);" $OUT
