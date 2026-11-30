# Gathering animations, Phase 2 (1.4.0 item 4)

Started 2026-11-29. Page: `docs/mockups/gathering-p2.html` (self-contained; the old Phase 1 page `gathering.html`
holds round 3 of 2026-10 and stays as it is: the user's pick). Rounds are numbered on from skill-up's 314.

**Scope** (plan.md "1.4.0 order" item 4): the node burst (Herbalism, Mining, Fishing, Skinning; normal and rare), merging
+N, climbing notes, the harvest tally. One profession, one piece at a time; pitches first (wow-design-ideas), four
options a round, the current design kept as A.

**What's in game now** (`Gather.lua`, from `gather-themes.html` and `gather-polish.html`): Herbalism H4 Pluck pop
(normal) + G2 Golden seed (rare); Mining three pick strikes + gem star flare; Fishing ripples + a big leap; Skinning N1
Glint and scraps + R4 Flurry. The herb flies to its row in the harvest window; "+N" merges gathers within 1.5 s; a
soft note climbs a step each gather of a run (resets after 8 s); a full stack stamps "×N" with a shine.

**Already tried for Herbalism (don't re-pitch):** petal spiral + pollen drift, leaves and petals, gentle swirl,
dandelion fluff, leaf flutter, gold sparkle fountain, pluck pop (in game); rare: blossom, petal storm, golden bloom,
sunrise, golden seed (in game), wreath.

## Round 315: Herbalism node burst, the normal gather
- Pitched four one-liners; the user picked all four to see:
  - **A. Pluck pop** (current): a green ring, leaves pop out like confetti, a pollen puff.
  - **B. Uproot**: the herb sits in a ring of soil; two tugs, then it pops free (straight cracks run out, root threads
    stretch and snap, clods fall and bounce once), hangs a beat, then arcs to its row.
  - **C. Ground ripple**: a green wave rolls out across the ground in perspective; grass tufts spring up and bow as it
    passes, then sink back; the herb rises from the middle on a soft light and flies to its row.
  - **D. Vine ride**: a vine grows in one smooth arc from the herb into its row (from the left, clear of the header),
    leafing out as the tip passes, the herb riding the tip; then it lets go from the bottom up, its leaves falling.
- Page: option buttons, "Gather one herb" / "Five in a row" (shows the +N merging and the climbing note), sound,
  climbing notes, loop, phone boost, zoom, speed. Each option has one soft sound, auto-leveled to A's loudness.
- Verdict: "I was expecting **upgrades** rather than similar style animations, like we did for the crafting
  animations / skill-ups." Liked **B. Uproot** as an idea and wants it to feel more like **Nintendo's Pikmin** pluck,
  but to explore first before locking.
- Lesson: for gathering, "Phase 2" means a whole upgraded moment (a cause, a journey, a payoff, like the skill-up
  redesigns), not another particle burst in the same style as Phase 1.

## Round 316: Herbalism gather as an upgrade
- Pitched four bigger ideas: A Pluck (Pikmin feel), B Time-lapse bloom, C Herb satchel, D Pressed in the journal. The
  user picked **Pluck** and **Herb satchel** to build.
- Page (`gathering-p2.html`): A Pluck pop (in game), B Uproot (315), and the new:
  - **P. Pluck** (Pikmin's pluck feel, our herb, none of its characters): the sprout pokes out of a mound and wiggles;
    a wind-up (the stem stretches thin like a rubber band, the mound bulges, it shakes harder), then POP (a ring, a
    flash, a dirt spray): it spins high across the screen in one arc and lands in its row with a squash and a hop; a
    small hole is left and fades. Sound: a soil strain x3, a hollow thwop, a spin whoosh, a soft landing.
  - **S. Herb satchel**: a leather drawstring pouch swings out from behind the harvest window to the herb, mouth open;
    the herb hops up and drops in, the pouch dips with the weight, the cord cinches; it swings back, tips, the herb
    slides into its row, and the pouch tucks back behind the window. Sound: whooshes, a soft drop-in thud, two cord
    cinches, a rustle and a knock.
  - (C Ground ripple and D Vine ride left the page; their code stays in the file.)
- Verdict: **P. Pluck** ("definitely P": a satisfying pop, and room for a rare animation). Not locked yet: next the
  rare pluck and how one node's several herbs come out.
- The user asked how "Five in a row" works when you pick one node at a time. In game (`Gather.lua` `ns.Gathered`): one
  loot window = one burst and one note; each item line flies its pieces (up to 3) into its row; "+N" merges lines
  within 1.5 s; the note resets after 8 s idle, so on herb routes (nodes far apart) it nearly always starts over and
  only climbs in fishing or skinning a pack. The page's "Five in a row" (1.1 s apart) can't happen with herbs; it
  should become "one node, several herbs" (e.g. 3 Peacebloom, or Peacebloom + a second herb).

## Round 317: Pluck with several herbs from one node
- The user chose "several herbs first" (before the rare pluck). Pitched four: 1 Clump split, 2 Root chain, 3 Re-sprout,
  4 Fountain; the user picked **1, 2 and 4** to build.
- Page: the option row is now A (in game) and P; a "What the node gives" row: One herb (round 316's single pluck), 1
  Clump split, 2 Root chain, 4 Fountain; the node gives 2 Peacebloom + 1 Silverleaf (a silver-leaved icon; its own row).
  "Five in a row" is gone (it can't happen with herbs). With several herbs the sprout carries three buds and the mound
  bulges more.
  - **1. Clump split**: one POP pulls the clump up, turning as one; at the top it bursts (a ring, a flash, leaves) and
    the herbs fan out into their rows one after another.
  - **2. Root chain**: the first pops out, the others follow on its root (pop, pop, a small ring each), tied root to
    root, then the roots snap in turn (a glint) and each lands in its row.
  - **4. Fountain**: one bigger POP throws all three at once, left, straight up and right, each curving in to its row.
  - Sound: P's pluck (strain, thwop) plus each option's extra (chain: two smaller pops; clump: a burst pop at the top;
    fountain: a bigger thwop); every landing a soft knock with a note of a broken chord (C, E, G), level, not climbing.
- Verdict: "all are pretty satisfying"; between **Root chain** and **Fountain**. Recommended Root chain for the normal
  several-herbs gather (most Pikmin-true, each herb gets its own pop beat so the count reads, and it scales from 2 to 4
  pieces), keeping the Fountain's one big throw for the rare pluck so the two don't echo. The user: "yes, do that".
- **Locked (round 317): normal gather = P. Pluck; several herbs = 2. Root chain.** The Fountain's big throw goes to
  the rare pluck (next).

## Round 318: the rare pluck
- Pitched four build-ups, each ending in the Fountain's big throw; the user picked **all four** to build.
- Page: a "Rare pluck" row; the node gives 2 Peacebloom + a rare **Swiftthistle** (gold-green leaves, the green quality
  border, its own 4th row). The rare herb flies highest with a sparkle trail and lands last with a gold ring and a small
  bell chord. Each rare sound is leveled to 1.25x the normal gather. The several-herbs row now opens on Root chain.
  - **1. The struggle** (pop at 1.6 s): a gold sprout with three buds; two yanks fail and drag back into the ground;
    the third holds and shakes hard as gold light leaks through straight cracks; a still beat with a glint; POP.
  - **2. Ground heave** (1.55 s): the ground rumbles (the view shakes, the window doesn't), a wide mound heaves up,
    roots run out along the ground one by one; a held beat; POP with three crisp shockwave rings across the ground
    and a camera kick. (First build's roots arched up and read as spider legs; flattened onto the ground with a rootlet.)
  - **3. Swelling bulb** (1.6 s): a glowing bulb swells in three pulses (three rising whums), squashing tighter; holds,
    a glint; it bursts into leaves: the rare herb rockets straight up, hangs spinning with turning rays, the other two
    fountain out below, then it slams down into its row.
  - **4. Light shaft** (1.55 s): the world dims a touch, a shaft of light with rising motes falls on the sprout; it
    lifts out of the ground by itself, roots trailing under a root ball; hovers; POP in the air; the light fades.
- Verdict: "maybe we can mix 1 & 2"; doesn't like **the cracks in the ground** (the struggle's gold light cracks; not
  sure if the heave's roots read as cracks too, so round 319 shows the mix with and without roots).

## Round 319: rare pluck, the struggle + the heave
- **1+2 Mix** (pop at 1.75 s), on the finale formula: build-up = the struggle's yanks (two fail and drag back), and with
  each the ground heaves higher (the mound steps up with a bounce) and rumbles harder (view shake 1, 2, then 3.2 on the
  third), a little dirt kicked up per yank; the third holds and shakes hard as roots run out along the ground; held
  beat = still, a glint (the rumble stops); payoff = POP with three crisp shockwave rings, a camera kick and the
  Fountain throw; aftermath = the herbs land, the hole fades. No light cracks. Sound: yanks + drag-back thuds under
  a growing rumble, a rattle on the third (root crunches), silence, the POP + a weighty thump + shockwave whooshes.
- **1+2 Mix, no roots**: the same without the roots.
- Verdict: **Mix, no roots** (locked).

## Herbalism: locked so far (round 319)
- **Normal gather = P. Pluck** (Pikmin's pluck feel, our herb): sprout in a mound, wind-up (stem stretches, mound
  bulges, shake), POP (ring, flash, dirt), a spinning arc into its row, squash + hop, the hole fades.
- **Several herbs from one node = 2. Root chain**: the first pops, the rest follow on its root (pop, pop), snap free in
  turn, each lands in its own row.
- **Rare = 1+2 Mix, no roots** (`mixnr`): two failed yanks drag back while the ground heaves higher and rumbles harder,
  the third holds shaking, a still beat + glint, POP with three shockwave rings + a camera kick, the Fountain throw (the
  rare herb highest, a sparkle trail, lands last with a gold ring and a bell chord). No cracks, no roots.
- Not yet reviewed: the sounds (only placeholders so far, leveled; never heard by the user).

## Round 320: add-ons for the pluck
- The user asked for more improvements. Pitched four add-ons: herb-true sprouts, weight on the POP, row catch, calm
  pluck; the user picked **weight, row catch, calm pluck** (not herb-true sprouts).
- Page: switches under "Add-ons" (weight and row catch on, calm off); they apply to P's normal and several-herbs
  plucks (the rare has its own kick):
  - **Weight on the POP**: a 0.07 s hit-stop holding the POP's first frame (the flash at full), a 1 px jolt through it,
    the herb leaves the ground stretched tall (0.75 x 1.35) before it spins; a low thud under the pop.
  - **Row catch**: when a herb lands, its row's icon dips (a squash) and springs back, the count flips up like a
    counter (the old number slides up and out, the new one in from below), a soft green flash runs along the row.
  - **Calm pluck** (stands for "after many gathers in a long run", the game's calm setting): the wind-up shrinks to one
    strain, the POP comes at 0.3 s instead of 0.62 (the chain's pops follow faster), the sound is quieter; the rare
    keeps its full show.
- Verdict: **keep all three** (locked). Herbalism's motion and add-ons are done; its sounds are next or later.

## Round 321: herb sounds
- The user handed over the sound; led with one design (wow-design-ideas section 6) plus a marimba variant, against the
  placeholders. Page: "Herb sound" row (A / B / C, B selected), "Hear a pluck / a root chain / the rare" buttons (they
  play the sound alone, landings included, with the add-on switches as set). Every set auto-leveled at page load: the
  pluck at the placeholder's loudness, the rare at 1.25x.
  - **A. Placeholder**: round 316-319's sounds.
  - **B. Foley + warm note** (the pick to beat): the sprout pushing through soil; three earthy strains, each firmer;
    the POP = a stem snap + a short hollow blip + a soil burst (+ a low thud with weight); a soft whoosh as it spins;
    each landing a leafy thud + one warm note (sine + soft octave) wandering around G4 on an 8-step pattern, a different
    note per piece, never climbing; the rare herb's landing a small broken chord. Rare: two yanks with drag-back thuds,
    three rumbling whums a step higher each (the loved build), the shaking third, a silent still beat, an impact (snap,
    hollow pop, weighty body), three rolling shockwave whooshes.
  - **C. Foley + marimba**: B's foley with marimba notes (Tailoring's family): the landing note on marimba, the rare
    herb's landing a quick five-note marimba run up (Tailoring's markers reset), a marimba chord on the rare impact.
- The old "Climbing notes" (a note at the start of each gather) is off by default on the page: B and C put their note
  on the landing instead, and on herb routes the climbing note nearly always restarts anyway. Ask whether to drop it
  for herbs.
- Verdict: **C. Foley + marimba** (locked). **Herbalism is DONE** (rounds 315-321): Pluck + Root chain + the rare 1+2
  Mix (no roots) + weight, row catch, calm pluck + sound C. The climbing note for herbs: not yet answered.

## Round 322: the rare's build-up sound
- "Before we finish, I don't like the charging sound for the heave/pluck" = the rare's **three rising rumbles** (the
  whums a step higher each; asked). Lesson: the whums loved in skill-up finales read as "charging" here; a rising
  pitch build is out for gathering.
- Pitched four replacements (just foley, level rumble, stem stretch, marimba tension); the user picked three to hear.
  Page: "Rare build-up sound" row under sound C (clicking one plays the rare's sound alone); the yanks, the shaking
  third, the silent still beat and the impact are unchanged. Auto-leveled.
  - **Level rumble** (selected): one steady low ground rumble (lowpass 140 Hz + a 55 Hz hum), the same pitch
    throughout, only getting louder, cut to silence at the still beat.
  - **Stem stretch**: the stem creaks as it stretches on each yank (fast band-passed friction pulses, 600-860 Hz),
    tighter (faster) each yank, the third the longest; the POP's snap releases it.
  - **Marimba tension**: one soft low marimba note (G3) repeated faster and faster on the same pitch through the
    yanks, then silence, then the POP.
- The user: the page's settings were "pretty hard to navigate"; asked for a better mockup page for now and the future
  (the Alchemy phone layout looked good). The page now has the scene on top and a **tabbed dock along the bottom**:
  Watch (▶ a pluck / a root chain / the rare, the locked design; "in game now"), This round (the open decision,
  marked with a dot, open by default), Add-ons, Compare (older rounds' options with round numbers), Sound & view; a
  header line says what is locked and what is being decided; a description box on the right (below on phone). Saved as
  the layout for future mockup pages (memory `mockup-page-layout`).
- Verdict on the build-up: "not really sold on these options". Asked what should be under the yanks (nothing extra,
  pebble rattle, ground groan, like the placeholder): **ground groan**.

## Round 323: the rare's build-up = a ground groan
- **Ground groan** (`groan()`): a deep, slow creak of the earth under strain on each yank, like an old floorboard: a
  train of soft friction pulses (38, 33, then 28 a second: slower, so deeper-feeling, never a pitch rise) through a
  240 Hz band and a 700 Hz lowpass, swelling in and easing off; louder each yank; no hum. The still beat stays silent.
  Its loudest groan sits about 13 dB under the impact (the first build was 24 dB under, too faint; raised).
- Page: "This round" tab, Ground groan selected (round 322's options still there).
- Verdict: **locked**. **Herbalism is DONE** (rounds 315-323): Pluck, Root chain, rare 1+2 Mix (no roots), add-ons
  weight + row catch + calm pluck, sound C. Foley + marimba with the rare's build-up = the ground groan. Still open:
  the old climbing note for herbs (the page has it off).
