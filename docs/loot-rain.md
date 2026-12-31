# Loot rain remaster (1.8.0)

Mockups only until a piece is locked. No addon code has changed. Page: `docs/mockups/rain-remaster-r1.html`
(one file: rain physics ported from RainCore.lua and Rain.lua, every piece its own class).

## Round 1 (2026-12-31): two starts, two endings, awaiting a verdict

Picked from pitches in words. Whirlwind is scrapped. Starts and endings combine freely, today's included.

| Piece | What happens | Time (big mailbox haul) |
|---|---|---|
| Pressure (start) | loot under the ground line; three knocks stretch it and it never drops back; one piece slips out, lands, and the haul comes out in three shoves | bursts at 1.6 s (today 0.4 s) |
| Slingshot (start) | a band of light catches the loot, each piece pulls it back, the best one lets it go across the screen | releases at 1.9 s |
| Mail Sort (ending) | a pigeonhole rack flips up and tosses the pile; each kind goes to its hole, the best last; a stamp presses the totals; it folds into a crate | 4.8 s, small haul 4.3 s (one by one today 3.5 / 1.9 s) |
| Magnet (ending) | the pull drags loot along the ground, neighbours stick into short chains and fly in, nearest first; the farthest holds out | 2.5 s, small haul 2.0 s (vacuum today 0.9 s) |

Notes for the build:
- Mail Sort skips today's coin merge (coins go into their own hole). At most 5 kinds plus "Other items", money and the best:
  Rare and better first, then the largest counts.
- Rare and better still turn into popups, as today.
- "Every item on its own" (213 items, about 240 pieces) is a test of unstacked stacks, not a design for that setting.
- The rack needs textures (planks, tag, stamp, crate); the band and hump are lines redrawn per frame.

What the first pass got wrong (critic on film strips): Magnet as one smooth ribbon read as beads on a wire; dust at one angle
read as rain; the hump emptied between knocks; Mail Sort's loot jumped with nothing pushing it (the rack now tosses it).

Not decided: unstacking stacks, how much is shown, and warnings at the extremes.
