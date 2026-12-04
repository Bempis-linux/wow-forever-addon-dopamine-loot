# The Create All pile: Phase 2 (1.4.0 item 3)

Log of the pile's design rounds (rounds continue the project's numbering from 413). Page: `docs/mockups/pile.html`
(bottom-dock layout, three tabs: Deciding now / Final / Sound & view). Today's pile: `DopamineLoot/CraftTray.lua`.

## Brief (wow-design-ideas)

1. **Element and space:** a strip under the profession window (~540 x 130 px), only during Create All (2+ items),
   for the whole batch (2 to 100+ items). Nothing may cover the window's buttons above it.
2. **Fantasy:** a production run: watching your output pile up, then a payoff when the batch is done.
3. **What carries the progress:** items made out of the total; each made item lands at the end of its cast.
4. **Neighbors not to echo:** the craft Ring with its outer batch ring (cast bar), each profession's skill-up bar
   (First Aid's crates on a wagon, Alchemy's cabinet, Tailoring's knitting...), the loot window's backpack (pocket
   catch), the bulging bag. No crates, no pockets/sacks catching items, no rings.
5. **The bar to clear:** the gathering moments (Pluck, Sky burst, Juggle, Flip toss) and the skill-up redesigns.

Handoff (plan.md item 3): the only link to the Ring is the made item flying from the cast bar into the pile.

## Already tried (don't re-pitch)

- Round batch.html (1.3): **Slot shelf** (a bag row of slots, shine sweep), **Workbench** (work beats on the tray, items
  slide onto a stack), **Satisfying heap** (picked), **Big counter** (a big punching number, progress line, end stamp).
- polish-r1.html: heap **H1 Pile up**, **H2 Neat rows** (×30 packs), **H3 Tumble** (LOCKED for 1.3: lands on the heap,
  bounces, rolls a step down the slope; full = the heap sinks a row per item; finale shake + sparkle; the tray slides back).

What the user liked in H3: real physics (bounce, roll, turn), a heap that visibly grows, endless batches that stay
moving (the sink), a shake + sparkle at the end.

## Rounds

### Round 413 (pitch, 2026-12-01)
Pitched: A. H3 Tumble (today), B. Weighed out (a balance scale), C. The tower (a swaying column, ×10 blocks,
domino topple), D. The stringer (items clipped on a sagging cord). **The user: B-D not liked.** Old ideas may come back
("we have much better skills and process now"; the workbench especially). One **general** pile for 1.4.0 (no
profession themes: noted in plan.md for after 1.4.0). The user's ideas: **a dragon hoard**, **a workbench/workshop**.

### Round 414 (pitch, 2026-12-01)
The user's two + two new: 1. Dragon hoard, 2. Workshop bench, 3. Rolling clump, 4. Golem of goods (one-liners in
chat; waiting on the go).
**The user: 3 and 4 not liked.** The golem was fun, but characters made for the addon need too much work to look good
(like the parked murloc): no characters (memory `no-characters`). Two replacements pitched: 5. Cargo net + hoist,
6. Grocer's pyramid.
**The user: keep 5 (Cargo net) as an idea; replace 6 (pyramid).** Pitched 7. Materials to goods.
**Built (2026-12-01)** on `docs/mockups/pile.html` (new page, bottom dock, three tabs): 1. Dragon hoard, 2. Workshop
bench, 3. Cargo net + hoist (hooks on side brackets, clear of the header), 4. Materials to goods; today's H3 Tumble
ported from CraftTray.lua under Final. Batches ×5 / ×20 / ×100, cast 1.6 / 0.6 / 0.2 s, Stop (cancel), five
professions, landing sounds stepping down after the 3rd and 8th. Waiting on the user's verdict per option.
**Verdict (round 414):** the user likes **2. Workshop bench** and **the idea of 4** (materials becoming goods); 1 and 3
dropped. Two rules: **no items flying across the screen** (not from the Ring into the pile, not to the bags at the
end; plan.md only said "the made item lands in the pile at the end of the cast", so the item is made in the pile
itself), and the pile must feel like **a natural extension of the profession window** while staying whimsical. The
user sent a screenshot of Forever's Blacksmithing window (the retail-style frame: dark brown panels, gold section
headers, a details pane with a faint profession watermark under the reagents, Create All [n] + a stepper at the bottom).

### Round 415 (pitch, 2026-12-01)
Bench + materials-to-goods, four placements/structures (one-liners in chat).
**Built (2026-12-01)** on `docs/mockups/pile.html` (rebuilt: a Forever-style profession window stand-in from the
user's screenshot; no flights; the cast plays out on the bench: three hammer taps at 30/55/80 % of the cast, the
materials pop into the item at its end). Options: 1. Drawer under the window, 2. In the details pane (fades in over the
watermark; the reagent icons slide down), 3. Side workshop (annex by the tabs; goods tumble onto an H3 heap), 4. Bench
seen from above (leather mat, mallet from above; the end: the mat rolls up). Today's H3 Tumble under Final.
**Verdict (round 415):** 2. In the details pane: a fun idea but it would look tacked on, and recipes with four
reagents (the user's screenshot: Gemmed Copper Boots) leave no room: **the pile stays under the window**. Liked in 3:
the finished item **falling off the shelf** (fun interactions with the window). The user asked for **brand-new ideas**,
not variations of the workbench or materials-to-goods, judged on: fun, cool interactions, feels like it belongs with
the crafting window, not noisy (it must not take away from the craft animations or skill-ups).

### Round 416 (pitch, 2026-12-01)
Fresh ideas under the window, each item coming out of a slot under the Create All button: 1. Marble rail,
2. Seesaw launcher, 3. Hanging charms, 4. Turntable (one-liners in chat).
**The user (round 416):** show 3. Hanging charms, plus three new options; themes to consider: a market/bazaar, a shop
(cabinets, window shopping, displays, stands), a traveling merchant/caravan (liked as an idea from the loot window
rounds, but a wagon would echo First Aid's skill-up).

### Round 417 (built, 2026-12-01)
1. **Hanging charms** (items hang on chains from a brass rod under the window, swing and bump neighbours; end: a swing
wave, then reeled up). 2. **Market stall** (a striped awning under the window: items land on it, bounce, slide off its
scalloped edge onto a two-tier counter; a chalkboard count; end: the awning ripples and furls). 3. **Shop cabinet** (a
glass display case with a stepped velvet stand: items drop through a hatch and hop down the steps to their spot; end: a
shine across the glass, the Open sign flips to Closed, the shutter rolls down). 4. **Trade barge** (a merchant's barge on
a strip of water: items drop onto its deck, it dips and rocks; end: the sail fills and it sails off). The round-415
page (workbench placements) was not committed; a copy is in the session scratchpad.
**Verdict (round 417):** the user likes **2. Market stall** (kept as an option); 1, 3 and 4 dropped. Next: variations of
the market stall/bazaar idea before improving it.

### Round 418 (built, 2026-12-01)
A. Market stall (417). B. **Bazaar rug + lanterns** (goods land on a rug that ripples like cloth; a string of paper
lanterns under the window lights one per item; end: the lanterns flare in a wave). C. **Produce baskets** (woven
baskets on a sloped stand fill one after another, items clip the rim and drop in, the basket wobbles; a full basket
gets a chalk tag; end: the baskets hop in a wave). D. **Curtain tent** (a bazaar tent's curtains part wider with each
item, revealing the display table; the curtains twitch as items land; end: they swing fully open, ta-da, then close).
**Verdict (round 418): the MARKET STALL is the idea (LOCKED as the base, 2026-12-01).** The user likes C's baskets and
B's rug too, but commits to A; next rounds iterate on the stall (structure first, then the look, the end, sound).

### Round 419 (pitch, 2026-12-01)
Stall structures (one-liners in chat): A. today's stall; B. stall + baskets on the counter; C. stall + rug in front;
D. stall with a rolling counter (items roll along a lipped counter and click into a queue).
**The user (round 419 go):** stall fixes: the top-right goods hang off the counter's edge; the counter disappears once
the goods fill it; and **the ×N stacks need a more fun idea** (after this round).
Built: A. the stall, fixed (13 spots a row inside the counter, a taller back tier so both tiers show, the chalkboard on
the counter's front), B. + baskets, C. + rug, D. rolling counter (goods roll along a lipped counter into a line; when
the line is full the end one hops into a basket at the end).
**Verdict (round 419): A. the stall with its two-tier counter, LOCKED as the structure** (2026-12-01); B-D dropped.
Next: a more fun stack than ×N when a spot gets a second item.

### Round 420 (pitch, 2026-12-01)
Stacks on a full counter (one-liners in chat): 1. Leaning stacks, 2. Tied bundles, 3. Spinning price tags,
4. Fanned goods.
**Built (round 420):** A. the stall with ×N, 1. Leaning stacks (up to 3 high, a carved count in the counter after),
2. Tied bundles (every 3 tied with twine + a bow, a paper tag with the count), 3. Spinning price tags (a tag per spot
on a nail; spins to the new count), 4. Fanned goods (up to 5 fanned like cards, a count after). A "Stocked counter"
button runs ×80 fast (spots double up only after 26). The chalkboard moved beside the back tier (the front-row tags
needed the counter's front). Known: the back row's spinning tags are half hidden behind the front row.
**Verdict (round 420):** none liked. The user's idea: **a parcel/package with a little stamp of the item on it**; wants
other, more unique ideas.

### Round 421 (built, 2026-12-01)
A. the stall (×N). 1. **Parcel** (the user's: brown paper folds over the spot's goods, twine, an ink stamp of the item,
the count pencilled; flagged: First Aid's skill-up packs and stamps crates). 2. **Glass jar** (a jar grows around the
spot, the goods become minis inside, it fills up; a label count past 8). 3. **Showcase** (2: a napkin, 3: a velvet
cushion with a brass count plaque, 5: a glass dome lowers over it). 4. **Pedestal blocks** (each extra shoves a block
in under the item, which hops up; 3 blocks, then a carved count).
**Verdict (round 421): the GLASS JAR is LOCKED for full spots** (2026-12-01; plain, as built: a corked jar grows
around the spot on its second item, the goods become minis inside, each further item pops the cork and plinks in; a
label count past 8). The user was between it and the parcel; the jar keeps the goods visible, fills as you watch and
doesn't echo First Aid's stamped crates. Locked so far: the market stall (base), the two-tier counter (structure), the
jar (full spots). Open: the look, the end, sound.

### Round 422 (pitch, 2026-12-01): the look
Whole looks of the stall (counter + jars unchanged), one-liners in chat: A. today's; B. Window-matched (the window's dark
wood and gold trim, the awning in the profession's color); C. Night bazaar (indigo canvas, a lantern string, warm glow
pools); D. Desert bazaar (sand canvas with a patterned band, a rug over the counter front, a brass lamp, clay pots).
**Built (round 422):** A. today's look, B. Window-matched (dark wood, gold trim, gold header plate count, awning in the
profession's colour + dark stripe), C. Night bazaar (indigo awning, six paper lanterns hung between the jar columns,
warm light pools on the counter), D. Desert bazaar (sand canvas, a terracotta diamond band, a rug over the counter
front with fringe, a brass oil lamp, two clay pots). Motion, counter and jars unchanged; the stall's backdrop, awning
colours/extras and counter are now per look (`backdrop`, `awnCols`, `awnExtra`, `counterLook`).
**Verdict (round 422):** the user: "maybe a mix of A and B, or between". C and D dropped.

### Round 423 (built, 2026-12-01): between A and B
A. today's look, B. window-matched, E. A's market + B's frame (red/cream awning, lantern, warm wood; gold trim on the
awning, post caps and counter edge; the gold header count plate), F. profession colour + cream (A's stall, the awning
striped in the profession's colour and cream, a thin gold edge).
**Verdict (round 423):** the user likes **F. profession colour + cream** "as an idea" (the look's direction: A's stall
with the awning striped in the profession's colour and cream, a thin gold edge). Not yet a final lock: it may get a
refinement pass.

### Round 424 (built, 2026-12-01): refining F
F. as liked; F1. brighter stripes (the profession colour near full); F2. two-tone (deep + light profession shades, no
cream); F3. accents (a profession-coloured cloth runner on the counter front, the lantern tinted); F4. gold plate (the
count on the gold header plate, gold post caps).
**Verdict (round 424): look F LOCKED as liked** (2026-12-01: A's stall, awning striped in the profession's colour (muted)
and cream, a thin gold edge; the chalkboard count). F1-F4 dropped. Next: add-ons.

### Round 425 (pitch, 2026-12-01): add-ons
Each adds one visible thing at one moment, to mix and match: 1. awning unrolls on open (open), 2. a hanging shop sign
with the recipe's name (open), 3. Open/Closed sign flips at the end (end), 4. a little shop bell (first + last item),
5. pennants on the posts flutter (each item), 6. the lantern lights on open and is snuffed at the end (open/close).
**Built (round 425):** the six add-ons as switches on the locked stall (dock row "Round 425: add-ons", plus "All on").
The bell hangs beside the lantern on the left (it collided with the chalkboard on the right); the Open/Closed sign hangs
under the chalkboard; the shop sign is a painted banner on the awning's middle. The bell rings a low warm ding (587 Hz).
**Verdict (round 425): add-ons 1 (awning unrolls), 4 (shop bell) and 6 (lantern on/off) LOCKED** (2026-12-01); 2, 3, 5
dropped. Changes: the bell hangs at the **top right** (from the awning's edge); the count moves from the chalkboard to
**a little signpost standing on the bottom shelf at its right end**.

### Round 426 (pitch, 2026-12-01): the end
Four end stories (one-liners in chat), each with a build, a held beat, a payoff and a clean finish into the locked close
(the bell on the last item, the lantern snuffed, the awning furls): 1. Goods wave, 2. Awning snap, 3. Lantern sweep,
4. Signpost tally. A = today's ripple + glints + furl.
**Built (round 426, the user's picks 1, 2, 4):** an End switch in the dock (each click plays a 6-item batch straight to
it). A. today (ripple + glints, close at 0.8 s). 1. Goods wave (jiggle 0.5 s, hold, a hop wave left to right with soft
knocks, close at 1.6 s). 2. Awning snap (the awning bellies and trembles 0.6 s, hold, snaps taut with a puff and a shower
of glints, the goods jump, close at 1.4 s). 4. Signpost tally (the signpost wobbles, hold, it grows and shows the total
in big chalk, underlined and ticked, spins once, the goods hop, close at 1.8 s). The close (lantern snuffed, awning
furls) follows each story.
**Verdict (round 426):** the user: "let's do A, 1 and 2" (4 dropped). Asked: one combined ending (build: the awning bellies
+ the goods jiggle; hold; payoff: the snap sends the ripple along the edge and the hop wave across the goods) or a
different one per batch.
**The END LOCKED (round 426): the combined ending** (2026-12-01): build 0-0.6 s (the awning bellies and trembles, the
goods jiggle), hold to 0.75 s, the snap (a low thump, a puff and a shower of glints) sends A's ripple along the
awning's edge and the hop wave across the goods (left to right, soft knocks), a two-note marimba at ~1.4 s; at 1.6 s the
close (the lantern snuffed, the awning furls).
**The user: the bell is taken out** (add-ons now: the awning unrolls, the lantern on/off).

### Round 427 (pitch, 2026-12-01): sound
The pile sits under the craft Ring's sounds and the skill-ups, and repeats a lot (long-session rules; no air/swoosh, no
high dings). Moments: open (awning unrolls, lantern on), each item (awning bounce, counter landing, jar forms / jar
plink), the end (belly, snap, wave, close). Sets (one-liners in chat): A. today's placeholders, B. quiet foley, C. foley
+ one marimba note, D. wooden market.
**Built (round 427):** a sound-set switch (A-D) and Hear buttons (opening, awning bounce, counter landing, jar forms, into
a jar, the end, five in a row); every pile sound routes through the set. B. quiet foley (canvas thup, wood tap, low
glass clink for jars, roller ticks on open/close, a cloth crack + knock patter at the end; no notes). C. B + one marimba
note per landing from a non-climbing cycle (392/330/440/330), a 3-note resolve at the end. D. wooden market (low wood
blocks from the scale, a cork thup for jars, a wood clack + knock run + a low wooden chime at the end).
**Sound LOCKED (round 427): D. Wooden market** (2026-12-01).

## FINAL: the Create All pile (DONE 2026-12-01, rounds 413-427)
- **Base:** a market stall in a strip that slides out from under the profession window (only for Create All, 2+ items).
  A striped awning hangs from the window's bottom edge; each item made drops out of the window's edge onto the awning
  the moment its cast ends, the canvas gives like a trampoline, it tumbles down, hops off the scalloped edge and lands
  in its spot on the counter. Nothing flies across the screen.
- **Counter:** two tiers, 13 spots a row, the front row first, from the middle out.
- **Full spots:** a spot's second item grows a corked glass jar around it, the goods become minis inside; each further
  item pops the cork and plinks in (a label count past 8).
- **Look:** F: A's stall (warm wood, a lantern on the left post) with the awning striped in the profession's colour
  (muted toward brown) and cream, a thin gold edge.
- **Count:** a little chalk signpost standing on the bottom shelf at its right end.
- **Add-ons:** the awning unrolls out of the window's edge on open; the lantern flickers on at open and is snuffed with a
  wisp at the end. (Bell, banner, Open/Closed sign and pennants dropped.)
- **End:** build 0-0.6 s (the awning bellies and trembles, the goods jiggle), hold to 0.75 s, the snap (a puff and a
  shower of glints) sends a ripple along the awning's edge and a hop wave across the goods; at 1.6 s the close (the
  lantern snuffed, the awning furls, the strip slides back under the window).
- **Sound:** D. Wooden market: low wood-block taps tuned from a scale for each landing, a soft low block for the awning
  bounce, a cork thup when a jar forms and for items into a jar, roller ticks when the awning unrolls/furls, the end a
  wood clack, a run of six knocks and one low wooden chime. Repeats step down after the 3rd and 8th item.
- All on `docs/mockups/pile.html` (opens on the final stall); sizes and timings in its code (STALL, stJar, lookF,
  ADD, ENDS.combo, SNDS.D). Build with `wow-mockup-to-addon` (replaces CraftTray.lua's H3 Tumble).

## Build (1.4.0 step 6, 2026-12-01): `DopamineLoot/CraftTray.lua`
Ported 1:1 from `pile.html` (lookF + stJar + ADD unroll/lantern + ENDS.combo + SNDS.D): the strip (150 px, 12 px in
from the window's sides, 4 px up under its edge, slides out/back in 0.3 s), the awning (32 px stripes in 8 px slices
that follow the edge ripple, Circle.tga scallops, the shade, the gold edge, the roll on unroll/furl), the posts, the
lantern (flicker on 0.2-0.5 s, snuffed at E0+0.1, a wisp of Mote dots), the two-tier counter, 26 spots, the jar
(RoundRect fill + RoundRim, 0.3 s grow, minis, cork pop, label past 8), the item path (0.18 drop, bounce to 0.4, slide
to 0.62, hop off to 0.86), the end (belly/hold/snap, 12-dent ripple, 20 falling glints + 14 dust puffs, hop wave, close at
E0 = 1.6, strip back at 2.7 s). Sounds rendered from SNDS.D with `tools/render-media.html` (`renderAll('Pile')`):
PileOpen, PileEnd, PileAwn1-3, PileLand<note 0-4><step 1-3>, PileCork1-3 (steps = stepV 1/.6/.38).
Deliberate differences: the strip's corners are square (the mockup rounds them 6 px) and the roll is a plain bar; the
count is in Friz Quadrata (no chalk font in the game); a jar's forming cork plays at the "into a jar" level (.018, the
mockup .02); the end starts once the last item is on the counter (1 s after it was made, as in the mockup) rather than
when the game's batch-end arrives; the Crafted rows now wait for the stall to close (`ns.CRAFT_TRAY_END`).
- Loudness (the user, 2026-12-01: "pretty quiet"): every Pile sound +9 dB (`PILE_POST` 2.8 in render-media.html); the end peaks at -4 dB, landings about -10 dB.

## Revisit (the user, 2026-12-03, after seeing it in game)
- The pile-up feels a little too high-key in game. Revisit it later: still fun, but smaller and less distracting
  (it sits under the profession window while you craft; it should support the crafting, not compete with it).

### Round 432 (2026-12-03): a calmer pile
- Pitched B. Little stall, C. Hanging basket, D. Rug runner. The user picked **B** and asked for "a little stall on one
  side": a small scene that doesn't take much space, like the workbench / workspace shelf ideas, and the scene need not
  be a market stall any more. (Round numbers: the loot window used 411-412 and 428-431 on 2026-12-03.)
- Built in `pile.html` (dock row "Round 432: calmer pile", `CALM` base + `little`, `corner`, `bench`). Shared by B-D:
  items drop straight out of the window's bottom edge onto their spot (0.32 s, a small settle; no awning bounce), a
  repeat grows the round-421 jar, sounds = D. Wooden market without the awning thump, a short end (`calmEnd`: a hop
  wave, the lamp out, the awning rolls up; 1.4 s instead of 2.7). Phone boost added (x2 into the compressor).
  **A** today's stall (150 px strip). **B. Little stall**: full width, 84 px: a 12 px valance, one counter row of 13,
  signpost count, small lantern. **C. Corner stall**: 224 x 112 px at the window's bottom right (under Create All): a
  small awning, a two-tier counter of 5 + 5, signpost, lantern. **D. Workbench corner**: same box, not a market: plank
  wall, a shelf on two brackets over a bench with a profession-coloured cloth front, a lamp in the corner, the count on
  a pinned paper note; the bench fills first (6), then the shelf (6).
- Verdict: **the workbench corner (D)**: "keep it small and give it a nice border or build in the idea a little bit. I
  like the look now but curious about new ideas". Pitched framed / growing / cubby (all picked), then the user asked for
  four new ideas not related to the bench: Window sill, Ledger book, Hearth mantel, Pegboard; picked **Ledger, Hearth,
  Pegboard**.

### Rounds 433-434 (2026-12-03): the workbench developed + new small scenes
- Same 224 x 112 box at the window's bottom right, the shared calm rules of 432 (`CALM`). Dock rows "Round 433" and
  "Round 434" (today's stall stays as the last button of 434).
- 433: **A** the bench as is (`bench`). **B. Framed** (`framed`): the window's own frame around it, a little heavier,
  with a round profession medallion at the bottom (`o.frame` in `drawOpt`). **C. Growing workshop** (`grow`): just the
  bench (58 px) until 6 are made, then the corner grows and a shelf comes into view; a second at 13 (18 spots, up to
  142 px; a wood knock on growing). **D. Cubby wall** (`cubby`): six pigeonholes over the bench, items go round them,
  then stack four high; ×N chalked past that; no jars.
- 434: **Ledger book** (`ledger`): the first item is the left page's picture with its name written in; every item drops
  onto the right page and becomes a tally mark (groups of five); "N made"; the book claps shut at the end. **Hearth
  mantel** (`hearth`): goods on a mantelpiece, the fire below grows with each item (full at 10) and settles to embers.
  **Pegboard** (`peg`): ten hooks, each item swings to rest on its own; repeats hang in front with ×N; one shared sway.
- Verdict: **mix C. Growing workshop with B. Framed**, and "ensure the growing doesn't grow more than it does in the
  mockup".

### Round 435 (2026-12-03): the framed growing workshop (the user's mix)
- `growF` in `pile.html` (dock row "Round 435: the mix", the page opens on it): C's growing corner inside B's frame
  (the window's dark edge, a little heavier, the thin warm inner line, the profession medallion at the bottom; the frame
  grows with it). The bench legs are 4 px shorter than C (bench top at bottom - 20) so the top shelf's jars clear the frame.
- **Height cap (build it exactly)**: 224 px wide; 58 px tall with just the bench, 100 px with one shelf (from the 7th
  item), 142 px with two (from the 13th); never taller. 18 spots (6 a row: the bench first, middle out; then shelf 1,
  shelf 2); past 18 the spots grow jars. Growth eases (rate 7/s) with a wood knock. Checked: the stocked ×80 batch peaks
  at 142.0 px.
- **LOCKED (the user, 2026-12-03: "Yeah lock it")**: the framed growing workshop replaces the market stall for 1.4.0.
  Build it in `DopamineLoot/CraftTray.lua` from `growF` (round 435 above: sizes, heights, spot order, the shared calm
  rules of round 432: drop out of the window's bottom edge in 0.32 s with a small settle, jars past 18, sounds = D.
  Wooden market without the awning thump plus a wood knock on growing, the 1.4 s end: hop wave, lamp out).
- **BUILT (2026-12-03, not yet tested in game)**: `CraftTray.lua` rewritten from `growF`; art `PileFrame` (9-sliced),
  `PileMedal`, `PileShade`, `PileBracket`; sounds `PileGrow`, `PileCalm` (the old `PileAwn*`/`PileEnd` are unused now).
  Deliberate differences: the pinned note is not tilted (.06 rad in the page); the medallion shows the profession's
  icon (a 13 px square inside the circle) instead of the page's emoji; anchored 12 px in from the window's right edge.
