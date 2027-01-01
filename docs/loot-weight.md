# Loot rain: weight and reactions (1.8.0)

Page: `docs/mockups/rain-weight-r1.html`, also https://claude.ai/artifact/RTu6fCg4R7Hnzxu75KPQB9. Sources and checks: project folder `1.8.0/loot-weight/` (`src/weight.js` is the new part;
`build.py`, `tools/check.js <time step>`, `tools/strip.js`).

## Round 1 (2027-01-01): waiting for a verdict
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
