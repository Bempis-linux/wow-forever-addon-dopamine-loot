#!/bin/bash
# buildrev.sh: levelup-2b-rev.html = the locked page (A unchanged) + src/rev.js options B-E
set -e; cd /c/dev/wow-addons/dopamine-loot/docs/mockups
perl -0pe '
  BEGIN { local $/; open my $f, "<", "src/rev.js"; $inc = <$f>; }
  s/(  B: makeT\(\x27B\x27, \x27B\. Same, a class without mana\x27[^\n]*\n)/  B: OPT_B, C: OPT_C, D: OPT_D, E: OPT_E,\n/;
  s/^const OPTS = \{/$inc\nconst OPTS = {/m;
  s/Object\.assign\(SOUNDS, R12S, R15S, R17S, R18S, R19S\);/Object.assign(SOUNDS, R12S, R15S, R17S, R18S, R19S, REVS);/;
  s/<title>[^<]*<\/title>/<title>Level-up 2b: revisit round<\/title>/;
  s/<h1>[^<]*<\/h1>/<h1>Level-up 2b revisit: four whole scenes vs the lock<\/h1>/;
' levelup-2b-stats-final.html > levelup-2b-rev.html
