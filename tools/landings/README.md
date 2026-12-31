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
5. `shrink.py` (with `squeeze.cpp`) makes the files zip smaller. It runs once, on files fresh from `pack.py`: a second run would move the
   colors a little further. Soft glows are stored small and drawn large, so their sprites stay exactly as they are: a small change there
   showed as streaks. `ab.js` draws two versions of a landing beside each other, with the difference x 8.
6. `sim.lua` runs the real player on a stand-in for the game, `cmp.js` draws the result beside the mockup.
   `smoke.lua` plays the whole popup (`LootShow.lua`) on a stand-in, to catch errors.

```
bash tools/landings/one.sh crew WK4 auto    # set, id, moments for the comparison: everything below for one landing
```
`one.sh` runs `bake.js`, `pack.py` (with `dec`: also writes what the game will see), `shrink.py`, `sim.lua` and `cmp.js`; the result is
`out/<id>.jpg`. Three at a time is what a 16 GB machine takes. `bad` and `other` in its output must be 0: they count
drawings that weren't the same the second time the landing ran. Then `lua5.1 tools/landings/smoke.lua` from the repo root.

- Small pictures are kept whole beside each other; only big ones are cut into cells.
- A mockup leaves out its item, world and text by patches in `load.js`, one per function name. A set that defines a function
  twice needs every copy patched (the sky set's `tintModel`: its placeholder sword got into the pictures).
- A streak with a round end is only reused for one with the same share of end to length (`fit.js`): stretched, the end becomes
  a spike.
- Light (added) pictures are stored brightened and dimmed again by the player, or their dark colors would turn gray.
- More is recorded than the mockup's screen shows (`VX` in `comp.js`), and art fades out towards every side of that. Some mockups
  only paint what is on their screen; `load.js` lifts that where it is known (fire, `aglow`). Fire that runs into the side of
  its own box is softened there (`fire` in `comp.js`).
- A beam from above the screen (`beam` in `comp.js`) is always one stretched sprite, 1800 px up from the spot. Painted in some frames,
  it was cut there and jumped between long and short (Sunbreak). The glow where it enters (`SKY`) is hung at the top of the real
  screen by the player (kind 3), or at the top of a preview's box.
- Every painted picture is made anew for each of the 60 frames a second. Only big soft lights stay for two.
- The long lists and the drawing travel zlib-compressed in the Lua file (`C_EncodingUtil.DecompressString`).
- Georgia in the mockups is drawn with Gelasio (`gelasio-*.woff2`, SIL Open Font License), which has the same shapes.

`sounds.sh` makes the OGG files from the final WAVs, all with the same lift.

Needs Playwright with Chromium, Python with numpy, pillow, etcpak and zopfli, and g++. `lines.py` makes `Media/Lines.tga`.
