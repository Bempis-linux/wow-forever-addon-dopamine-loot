# Loot rain: weight and reactions (1.8.0)

Page: `docs/mockups/rain-weight-r3.html` (earlier: `rain-weight-r1.html`, `-r2.html`), also https://claude.ai/artifact/RTu6fCg4R7Hnzxu75KPQB9. Sources and checks: project folder `1.8.0/loot-weight/` (`src/weight.js` the physics, `src/fx.js` the effects;
`build.py`, `tools/check.js <time step>`, `tools/strip.js`).

## Round 3 (2027-01-01): waiting for a verdict
Round 2's verdict: most switches show no visible difference, so make them noticeable or replace them. Also asked for: a retro take beside the
current one (the feel of a PS1 platformer: bright, bouncy, toy-like, snappy; not pixelated art), as a comparison, not for everything.

- **Six effects instead of ten** (`src/fx.js`): Trails (every item but gray, and coins), Hit stars (was Material hits + Rarity burst), Line wave (every
  landing, the loot rides it), Coin show (was Coin flicker + Coin spin, all coins), Row hop (was Traveling shine + Last glint), Good loot floats
  (replaces Breathing glow). Speed stretch is part of the weight now. Balanced = Trails, Line wave, Coin show, Row hop.
- **Measured** with `tools/vis.js` (one effect off against on, purple Fountain): the changed part of the picture went from 0 to 0.7 item areas on
  average for eight of the ten to 0.9 to 4.4 for all six; each is clearly visible for about one second or more of four.
- **One strength:** the stronger one of round 2, for New and Retro.
- **Retro** (`class Retro`, `S.look`): hard-edged stars, a flat hoop for the shockwave, copies of the item as the trail, a stepped beam, more bounce in
  every material, and a chime that climbs as the loot goes into the bag.
- **Compare** on each effect plays it alone, off above on. With Row hop or Good loot floats on, the loot lies about half a second longer.

For the build: the copies are extra textures (up to 8 per good item, 4 per white, 3 per coin), so count them at 40 pieces.

## Round 2 (2027-01-01): replaced by round 3
Round 1's verdict: the weight makes sense, but it is hard to tell from today; clearly better and still recognizable, no insane bump; pieces bump
into each other awkwardly while settling; all ten effects as switches, with presets. The user picks a strength and which effects stay.

- **Two strengths** beside today (`S.amt` .5 and 1, `PUSH` per rarity, nearly nothing for gray and white): a harder drop, a squash (armor, ore and
  weapons stay stiffer), a freeze of .05 to .11 s on landing, a small hop out of it, and higher hops next to it (at most 2.3 and 3.7 items high).
- **No more pushing:** `claim()` gives every piece its own free place while it is in the air; it lands there or bounces the last bit toward it. The
  middle is kept for the best item. Neighbors hop because of the hit (`shock`, `hop`), up and back to the same place. Pieces never collide.
  Counted in the full purple Fountain at 1366 px: changes of direction on the line went from about 1600 to about 35.
- **Ten effects** (`src/fx.js`, `FXS`), each `S.fx[key]`; presets `PRESETS`: Classic (none), Balanced (Line ripple, Ribbon trails, Coin spin,
  Traveling shine; the default), Everything. Rarity burst replaces the round shockwaves; Ribbon trails replace the ghost squares and the falling
  streak; Traveling shine replaces the random sparkles.

For the build: squash and ribbons need textures placed by their corners, as `Landing.lua` does. At 960 px a full haul still overlaps by up to 14 px.

## Round 1 (2027-01-01): replaced by round 2
Asked for: today's loot next to loot with real weight that reacts to other loot. Not in this round (later steps): density, effects, sound.

- **Today** (`class Today`) is `RainCore.Slot` + `Rain.lua` Update ported as they are: one flat row, pieces pass through each other, then slide to
  the nearest free place. The older rain mockups (`core.js` `slot()`) stack rows and put items on coins; the game does neither.
- **New** (`class Phys`): every piece is a box (a coin a disc) with a weight, on one flat line.
  - `MAT`: weight, bounce, fall speed, air, grip, softness per material. Weapons (not the best item) stand on a corner .34 s, then tip over.
  - `HEFT`: weight by rarity, .85 (gray) to 2.7 (orange). Hop speed by rarity is capped in `hop()`, so the steps stay apart.
  - A heavy landing sends a wave along the line; what lies there hops when it passes, light pieces higher (`shock`, `hop`).
  - Light on heavy glances off once, far enough to clear it; heavy on light drives in and shoves it aside (`meetUp`).
  - The best item keeps the middle and about 22 px free on each side. A second good name near another steps up a line.
  - Pieces are steered in the air so they come down nearly upright; one that ends on its side rolls once onto its feet.
- Measured at 1366 px wide: all on the line after 4.5 to 5.4 s in the Fountain (today 4.3 to 5.0, plus the sliding after it).
- At 960 px a full haul doesn't fit side by side; pieces then overlap by up to 14 px.
- Also runs under First Drop (on the page) and Zero Gravity (checked, not shown) without changes to them.

For the build: textures in the game can't be squashed along a turned axis, so the squash only works near upright. Pairs are compared only with close
neighbours (sorted by x); 40 pieces at most, as today. Not measured in the game yet.

## Sixteen retro loot ideas (2027-01-02)

The user found round 3's retro look not quite there and picked from pitches inspired by PS1, N64, GameCube, Spyro and Crash pickups. All sixteen go on
one compare page (any two on the same haul, today's loot as a third, keep / maybe / drop). Pickups: Loot Buddy, Combo Counter, Loot Vacuum, Little
Helpers, Lazy Pull, Fly to the Counter, Spin Out. The other nine: Float & Spin, Gem Shells, Coin Lines, Blink Out,
Line Dance, Gem Ladder, Gem Scatter, Juicy Bounce, Bounce Crate. Built page: `docs/mockups/loot-ideas.html`.
Every idea opens with Quick burst and uses the round 3 weight, so only the idea differs. Critic points fixed: Blink Out popped good loot (a field name
shared with the physics), gems grow with rarity and open only once at rest, Line Dance and Juicy Bounce now build up to one big finish for the best item.
Sounds are synthesized and not listened to.

### Round two (2027-01-02)

Kept: Float & Spin, Gem Ladder, Juicy Bounce. The user loves the smooth Gem Ladder gems: they stay exactly as they are. Page: `docs/mockups/loot-ideas-r2.html`, new versions
beside the first ones, plus switches that work over any idea.
- **Bounce to Float** (21): the last bounce of green and better goes exactly to its float height and stays there; coins pour in as arches and drop in order.
- **Fruit Ladder** (22): Gem Ladder's timing with our own 3D fruit, one shape per rarity. Coin fruit is a star fruit, a plum and a cherry, because a round
  orange-red fruit with two leaves looked too much like Crash's.
- **PS1 look** (23, switch): 240 lines, 15-bit color with its dither, corners snapped to whole pixels, 30 pictures a second, only on art we draw; icons stay sharp.
- **Blink Out** (24), **Combo Counter** (27), **Fruit Coins** (29) are switches. **Loot Vacuum** (25) and **Little Helpers** (26) are redone to about 2 seconds,
  **Crate Fruit** (28) turns coins into fruit that pops out of the crate.
Open: PS1 look as an option, or in place of the smooth look.

### Round three (2027-01-02)

Kept from round two and frozen in the project's files (`loot-ideas/locked/round2/`): Bounce to Float, Gem Ladder, Loot Vacuum, Crate Fruit, PS1 look (a switch),
Fruit Coins, Blink Out. Combo Counter is dropped. Page: `docs/mockups/loot-ideas-r3.html`.
- **Fruit Ladder, redrawn** (31): always in the PS1 look. Each color runs from its own shadow to its own light, never to white, because mixing in white washed the
  old fruit out at this size. Only green and better have green leaves, so the many whites don't read as greens.
- **Gem Coins** (30): gold, silver and copper each have their own cut. In the PS1 look they use three hard tones, since smooth shading loses the facets at 10 pixels.
- **Blink Out, PS1 puffs** (34): bigger puffs, always in the PS1 look. **Fruit Coins, redrawn** (33): an offer beside the kept one.
- **Little Helpers** (32): slower (about 3.5 s, 4.3 s on a big haul) and drawn for the PS1 look.

### Kept pieces and PS1 mode (2027-01-02)

All of round three was kept. Page: `docs/mockups/loot-ideas-r4.html`; frozen copies and the full table in the project's files (`loot-ideas/locked/README.md`).
- **PS1 mode** is one setting. Only in it: Fruit Ladder (31), Gem Coins (30) or Fruit Coins (33), Blink Out (34), Crate Fruit (28, unless the user objects).
  In both: Gem Ladder with its smooth gems (14), Loot Vacuum (25). Little Helpers plays its 2D version (37) with it off and the PS1 version (32) with it on.
- **Bounce to Float** is an option over any entrance, on by default in PS1 mode and off otherwise; with it off, loot takes the weighted landings. Its coin arches are
  gone (35): each coin gets its own height and bounce, because coins that bounce alike still draw an arch. What will hover picks its place on the line first.

## Three starts about how the loot moves (2027-01-02)

Skipping Stones, Fake-Out and Ricochet, picked by the user from the pitches without objects or characters. Mockup:
`docs/mockups/loot-rain-starts-motion.html`, one start at a time with normal and PS1 mode side by side.
- **Skipping Stones**: skips show the rarity (gray 1 to orange 6, coins 1 to 3). The long throws go first, over an empty line, or the skips can't
  be counted in a big haul. The best one digs in dead center, goes straight up and comes down hard.
- **Fake-Out**: about a second of silence after the gray item tips over. The gray lands again about half a second after everything else lies still,
  because its second plink is the punchline.
- **Ricochet**: a wall only shows where something hits it. The loot drops at its next wall after 1.7 s, so the best one bounces on alone.
- No star shapes, floor rings or cracks; the gold line keeps its normal strength and only bends. Placeholder sounds, never listened to.
- Critic: the best item hopped instead of skimming, the gray one didn't clearly land last, the best one had no solo in Ricochet. All three fixed.

### Second takes of Fake-Out and Ricochet (2027-01-02)

The user dropped Skipping Stones and kept Fake-Out and Ricochet as they are (`docs/mockups/loot-rain-starts-motion-kept.html`), with room to improve.
`docs/mockups/loot-rain-starts-motion.html` plays each kept one beside a second take:
- **Fake-Out**: the gold line goes out in the silence; the crash throws up the whole line; the gray item bonks off the best item's head and lands
  last, and the best item's name waits for that knock.
- **Ricochet**: the walls warm up with every hit, then fly off outward and the loot drops. The best item stays in a box that closes in with every
  bounce until it is stuck, gets squeezed, pops out and slams down. Loot squashes against the walls.
- Critic: the gray item landed in another item on a full phone line, the walls faded instead of giving way, the stuck item jittered. All fixed.
