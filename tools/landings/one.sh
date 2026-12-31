#!/usr/bin/env bash
# One landing, start to finish: bash one.sh <set> <id> "<moments for the comparison, or auto>" [plan]
set -euo pipefail
cd "$(dirname "$0")"
k=$1 id=$2; plan=${4:-'{uses:20,many:150,resOver:0.8,cell:30}'}
rm -rf "out/$id"; node bake.js "$k" "$id" 4 "$plan" "out/$id" | tail -2
python3 pack.py "out/$id" ../../DopamineLoot/Landings dec
at=$3
[ "$at" = auto ] && at=$(python3 -c "import re,sys;i=int(re.search(rb'itemAt=(\d+)',open(sys.argv[1],'rb').read())[1])/60;print(round(i*.5,2),round(i*.9,2),round(i+.12,2),round(i+3,2))" "../../DopamineLoot/Landings/$id.lua")
lua5.1 sim.lua ../../DopamineLoot "$id" $at > "out/$id/sim.json"
node cmp.js "$k" "$id" "out/$id.jpg"
