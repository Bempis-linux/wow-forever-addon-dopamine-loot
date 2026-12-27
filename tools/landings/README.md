# Landings: from the locked mockup to the game

The 42 locked loot animations are canvas drawings (JavaScript). These tools play one, write down everything it draws,
and turn that into files the addon's player (`DopamineLoot/Landing.lua`) can show. Nothing is redrawn by hand.

1. `rec.js` records the canvas calls; `load.js` opens a set's page source with the world, the text and the sample item
   left out (the game draws those). `SETS` in it points at the sources, which are not in this repo
   (`1.7.0/popups/all-together/sets/` in the project's files).
2. `fit.js` finds shapes that come back moved, turned, sized or tinted: they become one sprite. `comp.js` plans each
   frame (sprites, lines, white squares, and pictures for everything drawn once) and paints the art into pages.
   Pictures are held for two frames (30 a second), sprites move at 60. They are cut into 30 px cells; a cell that is
   empty or repeats is not stored, and soft ones are stored at half or quarter size.
3. `export.js` puts every frame in the player's form, with a "slot" (draw layer) per item: things in one slot never
   cover each other, or all add light, so their order there doesn't matter.
4. `pack.py` writes the BLP pages (BC3 with alpha, BC1 for light and solid art) and the Lua data file.
5. `sim.lua` runs the real player on a stand-in for the game, `cmp.js` draws the result beside the mockup.
   `smoke.lua` plays the whole popup (`LootShow.lua`) on a stand-in, to catch errors.

```
cd tools/landings
node bake.js crew WQ5 4 '{uses:20,many:150,resOver:0.8,cell:30}' out/WQ5   # set, id, seconds after the item shows, plan
python3 pack.py out/WQ5 ../../DopamineLoot/Landings dec                     # dec: also what the game will see, for cmp.js
lua5.1 sim.lua ../../DopamineLoot WQ5 0.5 1 2 3.5 4 > out/WQ5/sim.json
node cmp.js crew WQ5 out/cmp.jpg
cd ../.. && lua5.1 tools/landings/smoke.lua
```

`sounds.sh` makes the OGG files from the final WAVs, all with the same lift.

Needs Playwright with Chromium, Python with numpy, pillow and etcpak. `lines.py` makes `Media/Lines.tga`.
