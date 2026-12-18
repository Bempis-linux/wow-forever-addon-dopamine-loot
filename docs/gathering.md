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
  the old climbing note for herbs (the page has it off). Committed 39d6879.

## Mining

**In game now** (`Gather.lua` BURST.ore / RARE.ore, never polished): three pick-strike glints in rhythm with sparks
and stone chips, a settling dust puff; a rare gem: a star flare and prismatic glints.

### Round 324: the Mining node gather (upgrades)
- Pitched four (1 Split the rock, 2 Combo strikes, 3 Geode roll, 4 Rock tumble); the user picked **1 and 2** and asked
  for two other options; pitched four more (5 Hot seam, 6 Dig out, 7 Peel away, 8 Ore spring); picked **5, 6, 8**.
- Page: the header now reads "Gathering · Mining"; "This round" holds the Mining row (each button plays it); the herb
  rows moved to Compare; the harvest window switches to an **Ore** section (Copper Ore, Rough Stone, Tigerseye; ore
  icons drawn as rocks with copper flecks). The node gives 2 Copper Ore + a Rough Stone; each piece arcs to its row with
  the herb's squash + hop, row catch (an orange flash) and the marimba landing notes. A boulder with a copper vein
  stands in for the node. Strikes: an impact glint, a ring, sparks and stone chips (no drawn pick).
  - **1. Split the rock**: three strikes jolt the boulder; the third splits it along a straight seam, the halves tip
    apart and settle, a warm light where it opened, the ore pops out. Sound: knocks, a crack, two thumps.
  - **2. Combo strikes**: three escalating strikes, each with a hit-stop (0.04 / 0.05 / 0.07 s), a bigger ring, more
    sparks, a harder camera jolt; the last bursts the boulder in a ring of chunks. Sound: louder knocks, a weighty burst.
  - **5. Hot seam**: each strike heats the copper vein a third further (dull to glowing orange, then pulsing); the
    boulder pops and the ore flies out red-hot, cooling on the way. Sound: a faint sizzle growing, the pop, a hiss.
  - **6. Dig out**: each strike throws up dirt and stone, digging a hole between two growing heaps; the ore pops up out
    of the hole (a sibling to the herb pluck). Sound: dirt thrown up, the pop.
  - **8. Ore spring**: three strikes, then a ring sinks into the ground and the ore springs up on a little column of
    rubble, hangs a beat, flies; the column crumbles. Sound: a thud, rubble clatter, a spring, a crumble.
- Each option's sound auto-leveled to the herb pluck's loudness.
- Fix: "there's nothing on the page": loaded while the pane was hidden, the canvas measured 0x0 and never re-measured.
  Now a ResizeObserver (and a check each frame) re-measures, and the first play waits until the scene has a size.
  (Gotcha for every mockup page with a canvas.)
- Verdict: "can we mix 2 and 5"; "I kind of like the ore we have on the screen but not fully: something else on the
  screen, or another idea with the combo/hot seam".

### Round 325: the 2+5 Mix and the node look
- **2+5 Mix**: Combo strikes' escalation (three hit-stops, longer each, bigger rings, more sparks, harder jolts) with
  each strike heating the ore a third further (dull to glowing, then a pulse); the last bursts it in a ring of chunks
  and a hot flash; the ore flies out red-hot, cooling on the way. Sound: the combo's knocks + a sizzle growing per
  strike + a hiss as it cools.
- **Node look** row (the stand-in the strikes work on; the mix heats whatever ore the look shows):
  - **Boulder**: round 324's rock with a copper band.
  - **Outcrop**: three leaning slabs, a copper band across the tall middle one.
  - **Ore cluster**: chunky copper nuggets on a low stone bed; the strikes light the nuggets one by one.
  - **Copper vein**: a dark mound with teal-green patina and copper nuggets peeking out (closer to the game's vein).
- Round 324's five stay in the Mining row to compare. Page opens on the mix with the boulder.
- Verdict: likes **Outcrop** and **Ore cluster**; asked for more out-of-the-way designs, like Herbalism's Pluck.

### Round 326: bolder Mining
- Pitched four (Stubborn rock, Ore popcorn, Mini volcano, Magnet rip); the user picked **popcorn, volcano, magnet**.
  Each plays on one of the liked looks (the node at rest switches to it).
  - **Ore popcorn** (ore cluster): three strikes heat the nuggets; they jitter like kernels in hot oil, then pop out one
    by one, faster and faster (0, 0.26, 0.44 s; a flash, a ring and a puff of steam each), the last pop the biggest;
    each spins to its row; the ones left behind cool. Sound: sizzle, pop, pop, POP (soft hollow blips).
  - **Mini volcano** (outcrop): strikes, the outcrop rumbles and glows from its top, then erupts: a fountain of molten
    blobs spurts up and falls back cooling; the ore rides out in three high arcs, cooling as it rains into the rows.
    Sound: a rumble, the eruption whoosh, blobs pattering, a hiss.
  - **Magnet rip** (ore cluster): two strikes loosen it; the harvest window pulls like a magnet (streaks run from the
    rock toward it); three nuggets strain and stretch toward it, rip free with a snap one after another and streak in
    a straight line into their row (a streak behind, rock bits trailing then dropping). Sound: a pull hum, snaps, zips.
- Page opens on Ore popcorn; the 2+5 Mix and round 324's five stay in the Mining row.
- Verdict: the user wasn't talking about the animations but **what shows on screen**: the herb is a simple sprout, so
  it's believable that it shows up when you pick a herb; a big ore/rock randomly popping up on screen is not. Lesson:
  the on-screen thing must be small and plausible (sprout-sized); a big stand-in object reads as part of the effect.
- Also (**circle back to Herbalism later**): the sprout should get a slight, quick, simple animation showing up before
  it's plucked, so it doesn't just appear.

### Round 327: what shows on screen for ore
- Asked what small thing should show; the user picked **Ore nub, Glint fleck, Nothing first** and asked "does it have
  to be copper?" No: the loot tells us the ore, so the page has an **Ore** picker (Copper, Tin, Silver, Iron, Gold,
  Mithril, Truesilver, Thorium) that recolors the nub/fleck, the icon flecks and the row name.
  - **Ore nub**: a little mound and a small nugget of the ore grow in where you clicked (a dirt puff); three smaller
    strikes wiggle it loose, a little higher each; it pops out; the loot arcs to the rows. The sprout's sibling.
  - **Glint fleck**: a small streak of the ore on the ground fades in and catches the light; three strikes chip at it;
    a glint, then the nugget pops out of it.
  - **Nothing first**: nothing shows until the first strike lands; sparks and a dirt spray (bigger each strike) mark
    the spot; then the ore pops out.
- No world stand-in for these (the ground is empty until you click). Round 326's bold moments and the node looks moved
  to Compare.
- Verdict: likes the **Ore nub**; "what can we do so it's more satisfying?" Pitched four add-ons (weighty strikes, heat
  it up, cork pop, split in the air); the user picked heat, cork and split, and said they meant **the nub itself too**,
  not only add-ons ("like mining reveals an ore cluster").

### Round 328: the ore nub itself + add-ons
- **The nub itself** (four designs):
  - **Reveal cluster** (selected): a wider mound with one nugget peeking out; each strike knocks dirt off and uncovers
    the next piece of the cluster (2 ore + a stone), which rises into view; the cluster pops out, each piece to its row.
  - **Nub** (round 327): the small nugget wiggled loose a little higher each strike.
  - **Faceted chunk**: an angular chunk with three faces; each strike sweeps a shine across its facets (a glassy glint).
  - **Stone shell**: a small round stone with the ore showing through; each strike flings two shell wedges off, the
    ore growing into view, until it's bare and pops out.
- **Add-ons** (switches, any design): **Heat it up** (each strike heats the ore toward glowing orange; it flies out
  red-hot, cooling; a sizzle), **Cork pop** (it rocks further each strike, sinks a hair before the pop, then shoots out
  stretched and higher with a sparkle at the top; a cork pop), **Split in the air** (one lump flies up and splits into
  the loot with a flash and a marimba note; for the single-nub designs, not Reveal cluster). Heat and cork start on.
- Round 327's three moved to Compare; the dock is a little taller so "This round" fits.
- Verdict: **Stone shell** is a cool idea, but it looked like a ball/popcorn (round pie wedges); make it more stone/ore-y.

### Round 329: the Stone shell, made of stone
- The shell is now an angular, faceted stone (8-point outline, three facets with a lit top edge, facet lines, speckles,
  a grey gradient) half sunk in the mound, the ore showing through a chip before the first strike. Each strike knocks a
  whole flake off (top, then left, then right) that spins away under gravity, and the ore underneath shows where it
  was: faceted (a lit and a shaded face) with metallic streaks, glowing if Heat it up is on. Then it pops out.
- Page opens on the Stone shell (heat and cork on).
- Verdict: "looks good!" but the Ore picker didn't seem to change the revealed ore: Heat it up tinted every ore fully to
  the same orange, and the in-flight heat glow was drawn over the icon. Fixed: the heat tints only 25% toward orange
  (the rest is a glow), and the glow sits behind the icon, so each ore keeps its color (checked by pixels: copper
  orange, gold yellow, mithril blue-grey, thorium green).
- The user: **scrap Heat it up**, continue to the rare. **Locked (round 329): Mining normal = the Stone shell + Cork
  pop** (Split in the air stays off; the ore takes the mined ore's color).

### Round 330: rare Mining (a gem in the node)
- Pitched four build-ups on the Stone shell (Stubborn stone, Geode heart, Light from the gaps, Gem burst); the user
  picked **Stubborn stone, Light from the gaps, Gem burst**. The node gives 2 Copper Ore + a **Tigerseye** (green
  border, its own row); the gem flies highest with a sparkle trail and lands last with a ring and a marimba chord.
  Each rare sound is leveled to 1.25x the herb pluck.
  - **Stubborn stone** (pop at 1.0 s): two strikes glance off with a tink and sparks while the shell rattles; a still
    beat with one glint; a heavy strike (a 0.1 s freeze with a big flash, two shockwave rings) knocks every flake off at
    once. The herb rare's failed-yanks story, in stone.
  - **Light from the gaps** (0.98 s): each strike loosens the flakes and gem-colored light spills out between them
    (rays from the gaps, not cracks; a marimba note each, brighter each strike); a held beat, pulsing; the flakes blow
    outward and the gem rises in the glow, then flies.
  - **Gem burst** (0.78 s): the normal shell; at the pop the gem shoots straight up, bursts into sparkles that stream
    to the window and reform into the gem in its row with a ring (a quick marimba run up).
- Page: "This round" = the rare row; the Watch tab has "▶ Mining (shell)" (the locked normal gather); round 328's rows
  are in Compare (Heat it up marked scrapped).
- Verdict: "light from gaps and gem burst".

### Round 331: rare Mining, Gaps + Burst
- **Gaps + Burst** (`rmix`, pop at 0.98 s): Light from the gaps builds it up (each strike loosens the flakes, gem-colored
  light spills out brighter, a marimba note each; a pulsing held beat; the flakes blow outward and the gem rises in the
  glow), then Gem burst pays it off (the gem shoots up from there, bursts into sparkles that stream to the window and
  reform in its row with a ring; a quick marimba run). Ore pieces as before. Leveled at 1.25x.
- Verdict: "I like it quite a bit but it doesn't feel as dramatic as the herb pluck rare."

### Round 332: Gaps + Burst, dramatic
- Self-check against the herb rare: it lacked shake, a held-beat contrast and a payoff beyond the frame. Added (as
  `rdram`, next to round 331's): **build-up** the ground shakes harder each strike (view shake 0.7 / 1.5 / 2.6, the
  window stays still), a low rumble grows louder at one pitch, dust trickles off the stone; **held beat** still and
  silent while specks of light are pulled into the stone (an inhale, a bright point growing); **payoff** a big flash,
  three crisp shockwave rings (gem-colored inner line), a camera kick, a gem-colored glow at the screen's edges,
  flakes and chunks blasting far, a bigger ring of sparkles where the gem bursts; sound: an impact (snap + weighty
  body) and rolling shockwave whooshes. Leveled at 1.25x.
- Verdict: **locked**.

## Mining: locked so far (round 332)
- **Normal = the Stone shell + Cork pop**: an angular, faceted stone grows in half sunk in a little mound (the ore
  showing through a chip); three strikes each knock a flake off (top, left, right) that spins away, the faceted ore
  showing beneath; it rocks further each strike, sinks a hair, then pops out like a cork (stretched, a sparkle at the
  top); 2 ore + a stone arc to their rows. The ore takes the mined ore's color (Copper, Tin, Silver, Iron, Gold,
  Mithril, Truesilver, Thorium).
- **Rare = Gaps + Burst, dramatic** (`rdram`): light spills from the gaps between loosening flakes, the ground shakes
  harder each strike, a rumble grows (one pitch); a still, silent held beat as light is pulled in; a big flash,
  shockwaves, a camera kick, an edge glow, the flakes blasting off; the gem rises, bursts into sparkles that stream to
  the window and reform in its row.
- Lesson: what shows on screen must be small and believable (sprout-sized); a big stand-in rock reads as the effect.
- Not yet reviewed: the Mining sounds (placeholders, leveled).

### Round 333: Mining sounds (+ the page sorted by profession)
- The user: "why don't the Watch options show single/multiple and then the rare? The herb settings are still mixed
  in." The dock now has a **Herbalism | Mining** switch in its header; every row belongs to one profession and only
  that profession's rows show (playing a herb or ore switches it). Watch lists each profession as **one / several /
  rare** (Mining: one ore, several = 2 ore + a stone, rare = the gem). The Mining add-ons (Cork pop) moved to the
  Add-ons tab.
- Sound sets (led with B, per wow-design-ideas section 6), "Hear alone" buttons for one ore / several / the rare,
  auto-leveled (the gather at the herb pluck's loudness, the rare at 1.25x); landings stay on marimba (like the herbs):
  - **A. Placeholder**: rounds 324-332's sounds.
  - **B. Stone foley + marimba**: each strike a rock knock (a low body, a small crack, a little grit; three slightly
    different knocks), each flake skittering away, the cork's hollow pop. Rare: knocks with a marimba note as the light
    spills, a rumble growing at one pitch, silence for the held beat, an impact and rolling shockwaves, flakes
    skittering off, a quick marimba run as the gem streams to the window.
  - **C. Earthy thunks + marimba accents**: deeper thunks, each with a low marimba note that wanders (never climbing),
    the pop on a soft marimba chord; the rare as B.
- Fix: "I think the page crashed": ten sound-leveling passes ran at load (each round had added its own, some repeated),
  rendering dozens of offline sounds at once and freezing the page; a marimba overtone above the offline render's
  limit flooded the console. Now every sound is leveled once, one pass after another, 1.2 s after the page draws, and
  the out-of-range overtone is skipped. (Gotcha for long-lived mockup pages: one leveling pass, after first paint.)
- Verdict: **B. Stone foley + marimba** (locked). **Mining is DONE** (rounds 324-333): the Stone shell + Cork pop, the
  rare Gaps + Burst (dramatic), sound B. Committed 55ef5e4.

## Fishing

**In game now** (`Gather.lua` BURST.fish / RARE.fish): rings ripple out on the water, droplets fly, the fish flips on
its way to the window; rare: a big shimmering leap with glints. A fishing loot is usually one fish, so the moments are
**one** and **rare**.

### Round 334: the Fishing gather (upgrades)
- Pitched four, small and believable at the bobber; the user picked **all four**. Page: a **Fishing** tab in the
  profession switch; the world gets calm water and a small bobber (the game's, a stand-in) where you click; the harvest
  window's **Fish** section (Brilliant Smallfish, Longjaw Mud Snapper, Oily Blackmouth). The fish arcs to its row with
  the hop, row catch and a marimba landing; each option's water foley auto-leveled to the herb pluck.
  - **Bubble pop**: bubbles rise at the bobber, more and bigger; the fish surfaces inside one big bubble (seen through
    it) that pops with a splash and a ripple; it flips up to its row. Sound: bloops, a wet pop, a splash.
  - **Shadow circle**: a small fish shadow circles under a ripple, faster and tighter, then darts up and leaps out in a
    splash and a twist. Sound: a soft swirl, a splash.
  - **Splash crown dive**: the fish bursts up through a crown of droplets, hangs with a wiggle and a glint, then dives
    nose-first toward the window; its row ripples like water as it lands. Sound: a burst, a silent hang, a whoosh, a
    little splash in the row.
  - **Tug ripples**: the ripples jerk to one side twice with a little wake (something tugging), then the fish is yanked
    out stretched long, flinging a streak of droplets, and spins to its row. Sound: two tugs, a yank, a splash.
- Verdict: "Bubble pop and splash crown together?"

### Round 335: Bubble crown (Bubble pop + Splash crown dive)
- **Bubble crown** (`bcrown`): bubbles rise at the bobber, more and bigger, the fish surfacing inside one big bubble;
  the bubble pops (a flash and a ring) and the fish bursts up through a crown of droplets, hangs with a wiggle and a
  glint, then dives nose-first into its row, which ripples like water (lands at 2.08 s). Sound: bloops, a wet pop and
  splash, a silent hang, a whoosh, a little splash in the row.
- Verdict: **locked** (Fishing normal = Bubble crown). Next: the rare fish.

### Round 336: the rare fish
- Pitched four build-ups as dramatic as the herb and ore rares; the user picked **all four**. The rare fish (Oily
  Blackmouth here, green border, its own row) flies highest with a sparkle trail and lands last with a ring and a
  marimba run. Sounds leveled at 1.25x.
  - **The big one** (pop 1.3 s): the bubbles become a churning boil and a big fish shadow circles (the view trembles);
    the water goes still and glassy; the fish breaches in a tall water column, three shockwave rings, a camera kick,
    droplets raining down. Sound: a boil of bloops, silence, a crack + weighty body + long splash, raindrops.
  - **Whirlpool** (1.25 s): the water turns around the bobber, faster and tighter, darkening at its middle; it freezes
    (the rings shimmer); a geyser spout launches the fish high in a glittering spray. Sound: a swirl growing (one
    pitch), silence, the geyser, a glittering marimba run.
  - **Tug of war** (1.3 s): three tugs, each harder, with a wake and the view shaking; the bobber sinks and it goes
    silent; a huge yank: a big splash, shockwave rings, a camera kick, the fish spinning out stretched.
  - **Golden glimmer** (1.25 s): a golden glow grows under the surface with light rays from below and golden bubbles;
    a pulsing held beat; the fish leaps out glowing in a flash, a ring of sparkles and shockwave rings.
- Watch tab: "Fishing (locked) ▶ One fish"; round 334-335's row moved to Compare.
- Verdict: "The big one looks a little messy but I like the idea."

### Round 337: The big one, cleaned up
- Fewer pieces per beat: the build is one smooth shadow circling under the water and ~10 soft filled bubbles clustered
  at the bobber (was 30 outlined bubbles + a repeating ripple); the payoff is one clean column with a highlight line,
  two shockwave rings (was three + the big splash's two ripples), 8 droplets and a light rain of 10 (was 16 + 24), a
  shorter sparkle trail. The held beat (glassy, still) is unchanged.
- Verdict: still messy. The user likes the other round 336 ideas too but isn't sure enough to lock any, and asked
  for new ideas. The phone page was hard to use: the dock covered the scene and the description got in the way.

### Round 338: new rare fish (pitched: Giant bubble, Ice break, Skipping leaps, Rolling wave)
- Picked: **Rolling wave** and **Giant bubble**. The user also asked for The big one remade without the shadow, with
  the tug of war added: **Tug + breach**.
  - **Tug + breach**: three harder tugs (wake, shake); the bobber sinks with a gulp; glassy silence; one clean column
    breach, two shockwave rings, a camera kick.
  - **Giant bubble**: the normal catch's bubble keeps swelling and wobbling with the fish turning inside (shake
    grows); it holds a beat, stretched tall and trembling; then it bursts: a flash, the film flying apart in arcs,
    shockwave rings, and the fish rockets up. It is the rare version of the normal catch, like the herb and ore rares.
  - **Rolling wave**: a small wave rises at the bobber and rolls forward, curling, with the fish on its crest; it
    hangs at the top dripping; it crashes in a forward spray with foam and rings, flinging the fish.
  - Sounds are placeholders (no rising pitch: the wave's wash only gets louder).
- Phone layout: the dock went from 54% to 40% of the screen, and the description is hidden behind an "ⓘ About"
  button (tap the box to close it). Round 336's options moved to Compare.
- Verdict: none locked. The user feels Fishing lacks the impact of the Herbalism and Mining reworks and goes back to the
  normal catch: "the feeling of a fish getting yanked out of the water". The rare fish is on hold (338's three under
  Compare).

### Round 339: the normal catch again, built on the yank (all four pitched, all four picked)
- **Taut line rip**: a line from above to the bobber, two dips, the line snaps taut and quivers (held beat), the fish
  rips out along the line, flips, the hook comes free with a glint, the line whips away. The fishing version of Pluck.
- **Rod whip**: a rod tip pokes in from below, bends deep and trembles (held beat), springs back and whips the fish
  up to its tip and over; the rod slides away.
- **Water stretch**: the fish is pulled up head first with the water clinging to its tail in a cone; the neck
  thins and snaps with a POP and a ring of droplets; the cone slaps back down in rings.
- **Thrash and tear**: the bobber is dragged under; the fish thrashes half out of the water flinging water left and
  right; it is pulled back down and held; a harder yank tears it free in a splash.
- Each has a small camera kick on the yank. The sounds are foley drafts (no rising pitch).
- Verdict: liked **Thrash and tear** and the rod being pulled (Rod whip); asked for a new idea with both in mind: not
  a big rod or a line from off screen, but a little rod next to the animation, tugged by the fish before it yanks it
  out. The rod must switch off: it may echo the Fishing skill-up too much.

### Round 340: Thrash + little rod
- A little rod (~40 px, a grip and a gold reel) rises out of the water beside the bobber. The bobber is dragged
  under; the fish thrashes half out of the water flinging water, and each thrash tugs the rod tip down along the taut
  line. The fish is pulled back under and held, the rod bent deep and trembling. The rod springs back and yanks it out
  in a splash, still hooked for a moment; the hook comes free with a glint, the fish spins to its row, the rod sinks.
- "Little rod" switch: off = Thrash and tear with the same timing (no rod, no line, no swish).
- Fix in passing: the rod first bent the wrong way (bulging down); it now arcs up and over like a loaded rod.
- Verdict: **locked**, the user likes it a lot, especially the rod. The rod stays a player setting when it is built
  (on by default, a switch on the Professions page), since it may echo the Fishing skill-up's reel. **Fishing's normal
  catch is DONE**: Thrash + little rod. Next: the rare fish again, built on this catch.

### Round 341: the rare fish, built on the locked catch (all four pitched, all four picked)
- The user: the rare must sit at the same impact and rarity level as the herb and ore rares. So every option uses
  the herb rare's shape: three rising stages (shake 1, 2, 3.2), a still beat, the payoff at 1.75 s with a 6 px kick,
  shockwave rings, and the rare row's ring and marimba run on landing (1.25x loudness like the other rares).
  - **Bent double**: three thrash rounds, bigger each time, each bending the little rod further; held bent double
    (an upside-down U, tip at the water), trembling; it whips back: a flash, a big splash, shockwaves, the fish high.
  - **The run**: a fin and a V wake run off with the rod leaning after; dragged back thrashing; still, the line
    quivering; torn out where it stopped.
  - **Tail walk**: two thrash rounds; the fish rises and walks on its tail across the water, spray off its tail;
    frozen upright; yanked into the air.
  - **Pulled under**: a long thrash drags the rod tip under the water (bubbles; only a faint shape below the
    surface); still and silent; the rod and fish burst out in a water column.
- All four work with the Little rod switch off (no rod, no line, no swish).
- Fixes before showing: a dark box over the sunken rod tip (now clipped at the surface), and the tail-walking fish
  drew in its item-icon frame (now the plain fish).
- Verdict: between **Bent double** and **Pulled under**.

### Round 342: Bent double + Pulled under, mixed
- One story on the rare formula: the build is Bent double's first two thrash rounds (the rod bending further each
  time, the shake 1 then 2); on the third the fish drags the rod tip under (bubbles, shake 3.2); the still beat is
  under the water, silent; the payoff is Pulled under's column, the rod whipping back out, a flash and shockwaves.
- Shown beside the two picks. Verdict: **locked** (the mix). Fishing's motion is DONE: catch = Thrash + little rod,
  rare = Bent double + Pulled under (`rbu`). The rod is a player setting when built (on by default). Next: Fishing
  sounds (the drafts: water foley, the marimba landing like the others).

### Round 343: Fishing sound (led: one design against the drafts)
- **A. The drafts**: a slap on every thrash (nine in the catch), a rod swish, a crack over a low sine, a long splash.
- **B. Water foley + marimba** (led): for hours of fishing. The catch: a soft plop, three gentle slaps a step
  brighter each, a silent held beat, the tear (a wet snap, a round body, a short splash), the marimba landing. The
  rare: two rounds of louder slaps, three bloops and a low wash as it goes under, silence, the burst (a snap, a
  weighty body, a held low note, a long splash), droplets raining, the rare marimba run. No rising pitch, no drum.
- Both levelled like the others (the catch at the herb pluck's level, the rare at 1.25x).
- Verdict: neither; they "don't sound satisfying like the others". Diagnosis: both were almost all noise (splashes,
  slaps) with nothing musical before the landing, while the herb has its pitched POP and the ore a marimba note on
  every strike. The user picked "Pop + marimba".

### Round 344: C. Pop + marimba
- The herb and ore recipe for the fish: a marimba note on each thrash (up the scale) over a quiet slap, a silent
  held beat, a round pitched water POP on the tear (the herb POP's shape, wetter), a short splash, the marimba
  landing. The rare: four notes climbing through the two thrash rounds, three bloops going under, silence, a big POP
  with a weighty body and a marimba chord, droplets falling back as tiny high marimba ticks, the rare marimba run.
- Levelled like the others. Verdict: better; the user likes the POP and the rare's marimba after the POP, but not the
  marimba notes while the fish is tugging.

### Round 345: C with new tugs
- The marimba is gone from the tugs (catch and rare). Led: **water slaps** (a wet slap over a soft low body, a step
  brighter each, louder through the rare's rounds); the one alternative: **bloops** (a bubbly blip over a quiet
  slap). The POP, the rare's chord and droplet ticks, and the landings are unchanged. The page relevels on a switch.
- Verdict: **bloops, locked**. **Fishing is DONE** (rounds 334-345):
  - Catch: **Thrash + little rod** (the rod a player setting when built, on by default).
  - Rare: **Bent double + Pulled under** (the herb rare's level: three stages, a still beat, the payoff at 1.75 s).
  - Sound: **C. Pop + marimba with bloop tugs**: a soft plop, a bubbly bloop on each tug, a silent beat, the pitched
    water POP and a short splash, the marimba landing; the rare adds bloops going under, a big POP with a body and a
    marimba chord, droplets as tiny marimba ticks, the rare marimba run.
- Lessons: Fishing needed a yank, not a show at the bobber (rounds 334-338 were "messy" or lacked impact); a small
  believable prop (the little rod) carried the pull. The rare had to match the herb and ore rares' level, so it uses
  the herb rare's shape. Sound: noise-only foley isn't satisfying; each profession needs its pitched POP or marimba
  hit, but no marimba on repeated small beats like tugs.

## Skinning

### Round 346: the gather (all four pitched, all four picked)
- The node stand-in is a small hide lying flat where you skinned (sprout-sized); the harvest window gets a Leather
  section (Light Leather, Light Hide, Ruined Leather Scraps). Each ends with a pitched POP and the marimba landing
  (Fishing's lesson).
  - **Peel**: a corner lifts; the hide peels off the ground in one long pull, catches once (a puff), snaps free and
    rolls up as it flies. Sound: a soft crackling peel with a gap where it catches, the POP.
  - **Knife zip**: a small skinning knife drops in, glints, makes one fast straight cut; the top half swings over
    the cut like a page (standing tall mid-swing), lies pale side up, and it folds to a square. Sound: a glint tick,
    a zip, a flap, the POP.
  - **Rug snap**: lifted by its top edge, it hangs, stretches tall and snaps like a shaken rug (a crack arc, a dust
    puff, a small kick); folded in half. Sound: a crack over a body, dust, the POP.
  - **Roll and tie**: it rolls itself up, the roll growing; a cord wraps it in three straight turns; cinched with a
    snap; tossed. Sound: a rustle, three cord ticks, the cinch POP.
- Fix before showing: the zip's flap floated loose above the hide; it now hinges on the cut.
- Verdict: none; "they don't feel very impactful". The user wants to keep the original's theme (in game now: one
  knife-glint slash, fur tufts drifting down, the hide flopping) and remaster it.

### Round 347: the original knife slash, remastered (all four pitched, all four picked)
- The node is a small fur pelt (tufts along its back); the slash is the game's knife glint (a streak with a bright tip
  running along it, tapering from its tail). Each ends with the leather POPping out and the marimba landing.
  - **Fur split**: one slash; the cut glows; the fur parts along it; the leather pushes up through the gap,
    stretched, and POPs out (the herb mound's idea).
  - **Combo cuts**: three quick slashes with jolts and tuft puffs, the third long and heavy (a bigger kick); the
    leather pops up (the ore's combo strikes).
  - **Carve and flick**: a small knife drops in, glints, cuts along the pelt, slides its tip under the edge and
    flicks the leather up; it spins high and POPs at the top.
  - **Wind-up slash**: a knife draws back while a glint gathers on its edge; held still and silent; one fast heavy
    slash with a freeze on contact (the cut flares, a kick); fur bursts; the leather POPs up.
- Verdict: good starts, no pick yet. The user likes Combo cuts and Wind-up slash (Fur split can go) and wants to leave
  room for the rare. New concern: where the leather comes from (the icon appearing from nowhere), likely the hardest
  for Skinning.

## Open: entrance animations (the user, 2026-11-30)
- None of the professions has a settled entrance for what appears on screen before the gather (the user hadn't
  thought of it for Fishing or Herbalism; Mining's was discussed but never settled). Revisit all four once Skinning is
  locked: the herb sprout's quick grow-in (asked for in round 326), the ore's stone shell, the fishing bobber and
  little rod, the skinning pelt. Small and quick; every object needs a source.

### Round 348 (Skinning): Combo cuts as the normal, the pelt's entrance
- Settled with the user: **Combo cuts = the normal skin**, **Wind-up slash = the rare's build-up** (grown to the herb
  rare's level next). Combo cuts made a little lighter (third cut shorter, smaller kick, fewer tufts) to leave room.
- "Where it comes from" = the user meant the pelt itself appearing on screen: it needs a quick entrance, not a pop or
  fade. The pelt no longer waits on the ground; it enters when you skin (~0.28 s), four to compare (all picked):
  **Flop down** (drops, squashes, flops flat, tufts bounce), **Unroll** (a tiny roll unrolls like a rug), **Bristle
  up** (a shadow spreads, the fur springs up across it), **Skid in** (tossed in, slides to a stop with dust).
- Verdict: **Skid in, locked**. The user doesn't like the pelt's look (the tufted mound).

### Round 349: the pelt's look (three picked of four pitched; the game's icon was not)
- **Hide with fur rim**: the leather icon's flared hide shape inside a soft fur rim, so the piece that flies is
  plainly the same one. **Fur bundle**: a round fluffy ball of fur that tumbles as it skids in. **Rug pelt**: one flat
  bearskin silhouette (four legs flaring to paws, a head end, a tail, a dark stripe down the back); the first draw read
  as a beetle, the second as a dog bone, now wider. The old mound stays as "Old pelt" to compare.
- Verdict: none. The user doesn't like the frills on the leather; they sent two references: a plain leather tarp (the
  classic hide symbol: two-tone, stitched border, a hole) and sideways rolled leather bundles (a spiral end, straps),
  maybe one roll per item about to be looted.

### Round 350: the leather from the user's references
- **Leather tarp**: the classic hide shape (ears at the top, four lobes, a point at the bottom), two-tone with the
  right half in shade, a dashed stitch border, a small hole; lies flat on the ground. Every leather on the page (the
  row icons, the leather that pops up) now uses it: no frilly hide anywhere.
- **Rolled bundles**: rolls lying sideways (a spiral near end, two straps, a light top and a shaded bottom), one per
  item about to be looted (1, 2 or 3, stacked like a woodpile); the top roll lifts and POPs. Several items still
  send one icon to the row: the flights for several items come with merging +N.
- Verdict: the user likes both (the bundles need work) and asked for a recommendation: the tarp (the thing you cut is
  the icon you get; the cuts read on a flat hide; rolls read as logs at real size; the count belongs to merging +N).
  **Leather tarp, locked.** The Skinning normal is DONE: **Skid in + Combo cuts on the leather tarp**.

### Round 351: the Skinning rare, Wind-up slash at the herb rare's level
- The tarp skids in; a knife over it winds up three times, each further back, the glint at its tip bigger, the tarp
  glowing warmer and the view shaking harder (1, 2, 3.2); a still, silent beat with the glint held bright; the payoff
  at 1.75 s with the rare kick. Two payoffs: **one huge slash** across the screen, or a **crossed X** (the original
  rare's shape, a flash where they meet); then a flash, shockwaves, dust, and the rare hide launched high with a golden
  trail to Light Hide (the green frame, the rare ring and marimba run).
- Sound (draft): a faint shimmer and a level low swell per wind-up, louder each time; silence; a heavy swish, a body,
  a big POP, a marimba chord.
- Verdict: the user asked for Omnislash-like cuts (FFVII's Omnislash as the feel).

### Round 352: Omnislash
- The flurry is the build-up, on the rare formula: three bursts of slashes from every angle (3, then 5, then 8, each
  faster; golden-angle steps so no two cuts repeat an angle), the tarp jolting on each cut and the view shaking harder;
  a still beat while the afterimages fade and one bright point waits where the final slash starts; then one final huge
  slash (the same payoff as before). This is the old in-game Flurry rare's idea, rebuilt at the herb rare's level.
- Sound (draft): a short swish per cut stepping through a narrow band, a low swell under each burst, silence, the
- Verdict: **Omnislash** for the rare, but the animation needs improving. Offered four named refinements; all four
  picked.

### Round 353: Omnislash refined (each a switch, all on)
- **Dashing streaks**: each cut is a blur dashing through the tarp (a bright head, two trailing speed lines), not a
  line appearing; the path it cut fades behind it.
- **Cuts that stay**: each cut leaves a glowing scar on the tarp; the web pulses in the still beat; every scar flares
  at once on the final slash.
- **Dim + drop slash**: the screen dims in the still beat (the old Flurry's dim); the waiting point moves high above;
  the final slash drops near-vertically; a white flash over everything and the light snaps back.
- **Hit-stop per cut**: the blur freezes on contact for two frames with a small white flash.
- Verdict: **locked, all four kept**. The Skinning rare is DONE: **Omnislash** with dashing streaks, cuts that stay,
  dim + drop slash and hit-stop per cut.

### Round 354: Skinning sound (led: one design against the drafts)
- **A. The drafts**: airy swishes around 1 kHz, the POP; the rare's sixteen swishes over low swells.
- **B. Cuts that bite** (led): each cut a warm swish with a soft leather thup under it (the third heavier), the
  pitched POP, the marimba landing; a soft slide for the skid. The rare: sixteen quick bites stepping through a narrow
  band, a low swell under each burst, a faint hush as the screen dims, silence, the drop slash (a heavy swish, a deep
  body, the big POP, a marimba chord), the rare marimba run. No marimba on the cuts (Fishing's lesson).
- Both levelled like the others. Verdict: _waiting on the user._

## Entrances (revisit, one profession at a time)

### Round 355: Herbalism (two of four pitched picked: Push up, Boing)
- A quick entrance (~0.25 s) before the locked pluck; the pluck, its sounds and landings shift later by that much.
  - **Push up**: the soil swells into a mound and bulges in the middle, a few crumbs rolling off; then the sprout
    pushes up out of it (the pluck's own poke).
  - **Boing**: the mound pops into place and the sprout springs up like a jack-in-the-box, overshoots and wobbles
    to a stop (the pluck then starts with the sprout already up).
- Normal and several herbs only; the rare keeps its own build-up (to look at after).
- Verdict: too little difference to tell what's going on; the user likes **Boing** but it should pop out more, and
  the dirt mound must expand from nothing, not appear: everything cohesive, nothing randomly popping onto the screen.

### Round 356: Boing, bigger
- The entrance is longer (~0.45 s). The mound grows smoothly from a point (with the bulge forming in it); the sprout
  launches with its leaves folded tight and dirt crumbs thrown out, shoots to ~1.65x its height, snaps its leaves open
  at the top, drops back with the mound squashing, one small bounce, settles. Push up stays to compare.
- Verdict: not "boingy"; the user expects a Pikmin pop-up: it springs out of the ground and wobbles side to side.

### Round 357: Boing as a Pikmin pop
- ~0.6 s: the mound grows from a point; the sprout springs straight up, fast and thin (dirt crumbs thrown out),
  compresses a little with the mound giving under it, then sways side to side like a spring doll (8 px, wide then
  calming), its leaves opening and flopping a beat behind; the locked pluck follows. The vertical bounce is gone.
- Verdict: closer, still a little stiff.

### Round 358: the Pikmin pop, looser
- The stiffness was the stem: a straight stick leaning as a whole. Now the stem is a curve whose middle trails the tip
  (a whip), the head tilts with the bend and squashes and stretches (tall on the way up, wide when it compresses),
  and the leaves flop a beat later still. The sway is wider and looser (11 px, slower, calming over ~0.4 s); the
  spring up overshoots more (1.35x) and squashes deeper. ~0.7 s in all.
- Verdict: better; Boing should be mixed with Push up ("popup"): that is what was missing.

### Round 359: Push up + Boing
- ~0.85 s: the mound grows from a point; then the soil swells into a lighter dome that rises and trembles harder as it
  nears bursting, crumbs rolling down its sides (the build-up and the cause); then the sprout bursts out with round
  358's bendy spring and sway. (The first try's bulge was too close in color to the soil to see; the dome is now
  lighter, taller and catches a highlight.)
- Verdict: much better. The user then asked to revisit the herb sound: during the tugs it sounds like wood creaking.

### Round 360: the herb tug sound
- Diagnosis: the pluck's three strains were short low noise knocks (which read as wood), and the rare's ground groan
  was built as an old floorboard's creak. **Soil crumble** (led): each tug a quick spray of fine soil grains (tiny
  irregular grains, no single knock) with a soft earthy pull under it, a little more each tug; the rare's yanks
  crumble too, its build is the soil crumbling harder each yank over a level low rumble (replacing the groan), a hard
  crumble on the third yank. The POP, the marimba and the landings are unchanged. **Wood creak** = the old, to
  compare.
- Verdict: "much better": **Soil crumble, locked**. Herbalism revisit DONE: entrance **Push up + Boing**, tugs and the
  rare build **Soil crumble**.

### Round 361: Mining entrance (three of four pitched picked)
- "Knocked loose" (the node sheds a stone) was dropped: the user pointed out the game's node can't be animated (the
  rock in the mockup only stands in for it). Each entrance ends in the locked pose (the shell half sunk in its mound),
  then the strikes play as locked.
  - **Rise up** (~0.55 s): the ground swells into a stony mound, trembling, pebbles rolling off; the shell rises out
    of it, overshoots a little, settles with a thunk.
  - **Drop in** (~0.45 s): it falls from above, lands with a heavy thunk and a small jolt; the dirt splashes up into
    its mound around it, dust puffs.
  - **Roll in** (~0.6 s): it tumbles in from the side with small hops, rocks to a stop and settles into the dirt it
    kicked up (Skinning's Skid in, in stone).
- The rare keeps its own start for now. Verdict: between **Rise up** and **Roll in**; more options asked for.

### Round 362: three more Mining entrances (three of four pitched picked)
- **Burrow up** (~0.75 s): a bump travels in under the ground from the side, a ridge of dirt settling behind it; it
  swells on the spot and the stone rises out (Roll in's arrival + Rise up's emergence).
- **Hop out** (~0.6 s): the mound grows; the stone pops up out of the ground, flips once in the air, lands back in its
  mound with a thunk and a little dust (the herb's Boing, in stone).
- **Dust clears** (~0.6 s): a small dust swirl spins on the spot, spreads, settles and thins, revealing the stone.
- Verdict: the user finds all three new ones fun and asked about combining them.

### Round 363: the three combined
- **Burrow + Dust + Hop** (~0.95 s): a bump burrows in from the side and swells on the spot; the spot erupts in a dust
  swirl; the stone hops out through it, flips once, lands in its mound as the dust thins and clears.
- **Burrow + Hop** (~0.8 s): the shorter mix, without the dust.
- Note to weigh: this plays before every ore mined; near a second is long for a repeated moment.
- Verdict: **Burrow + Hop, locked** (the Mining entrance, ~0.8 s).

### Round 364: Fishing entrance (the little rod; three of four pitched picked)
- The bobber is the game's own and stays floating; only the little rod enters (with Little rod off there is nothing
  to enter). Each ends in the rod's resting pose, then the locked catch.
  - **Tips up** (~0.5 s): the rod lies flat on the water; the bobber dips (the bite), the line pulls taut and tips
    the rod upright, overshooting a little, water running off it.
  - **Spring up** (~0.5 s): the rod springs up out of the water like the herb's Boing, its tip whipping side to side,
    flicking droplets.
  - **Drop and float** (~0.55 s): it drops in from above, splashes, bobs under and floats back up upright.
- Verdict: a step backwards. Tips up and Spring up are fun but start with the rod already on screen; only Drop and
  float has the rod come from somewhere. The point of an entrance is where the object comes from.

### Round 365: rod entrances that come from somewhere (all four pitched, all four picked)
- **Tossed in** (~0.65 s): thrown in from off the side, spinning, its line trailing from the bobber; spears into the
  water upright with a splash, its tip wobbling (Skid in for the rod).
- **Drifts in + tips up** (~0.8 s): floats in from the side lying on the water, bobbing on little waves; beside the
  bobber the bite tips it upright (Tips up's second half).
- **Reeled in** (~0.7 s): the bobber's line pulls it in from off screen, skimming with a wake; the line goes taut and
  tips it upright.
- **Drop + spring** (~0.6 s): falls in from above and springs upright with Spring up's whip.
- Lesson: an entrance starts off screen or from nothing visible (a point, under the ground), never with the object
  already in place.
- Verdict: **Drop + spring, locked** (the Fishing rod's entrance).
- **Entrances, normal gathers, all locked:** Herbalism **Push up + Boing**, Mining **Burrow + Hop**, Fishing **Drop +
  spring** (the rod; the bobber is the game's), Skinning **Skid in** (the tarp). Open: the rares' entrances.

### Round 366: the rares enter like their normal gathers
- The rare herb enters with Push up + Boing (its sprout glowing gold), the rare ore with Burrow + Hop, the rare fish's
  rod with Drop + spring (the Skinning rare already skids in). Timing, sounds and landings shift by the entrance.

### Round 367: several items, all four professions
- Herbalism and Mining already handled several: herbs = the Root chain (3), the rare = the rare + 2 herbs (the
  Fountain throw); ore = 2 ore + stone, the rare = the gem + 2 ore. Fishing and Skinning only ever dropped one item.
- New, the herb's root-chain idea: the extra items pop out of the same splash (Fishing) or cut (Skinning) one after
  another, each with a small flash and a smaller pop sound, flying to their own rows (fish: Longjaw, Smallfish;
  leather: Scraps, Light Leather); the rare + 2 extra for both. The landings step through the marimba notes; the rare
  run plays only for the rare item.

### The Final tab (the page cleanup)
- The page opens on **Final**: per profession only the locked design, with ▶ One / ▶ Several / ▶ Rare (▶ Rare +
  several for Fishing and Skinning), and the one player setting (Little rod). Every play resets every choice to the
  locked one. The rounds moved to **Rounds** and **Older**; Watch is kept as "Watch (old)".
- **Gathering Phase 2 animations are DONE for all four professions.** Next: merging +N, the climbing notes, the harvest
  tally.

### Round 368: several ores get their own moment (three of four pitched picked)
- The user: only Herbalism has a unique several-item animation (the root chain). Pitched per profession (Mining:
  Popcorn hole, Split cluster, Ricochet, Shell layers; Fishing: Stringer, School leap, Net haul, Skip relay; Skinning:
  Cut into pieces, Stacked hides, Fold and fling, Flip toss); picked Mining 3, Fishing 3 (Stringer, School leap, Net
  haul), Skinning 3 (Cut into pieces, Stacked hides, Flip toss). One profession at a time: Mining first.
  - **Popcorn hole**: after the cork pop the other nuggets bubble up out of the hole one after another, pop, pop,
    each with a puff and a pitched pop.
  - **Split cluster**: the ore comes out as a cluster that splits with a flash and stone shards; the pieces fan out.
  - **Ricochet**: two pieces tumble out to rest beside the hole; the first ore comes down on the left one (clack),
    which pops onto the right one (clack), which pops off: a billiards chain.
- Verdict: none yet; the user found the page extremely messy (every round's controls and settings on screen though
  everything is locked).

### The page cleaned up (after round 368)
- The dock now shows three tabs only: **Deciding now** (opens first: the several-ore options, one row), **Final** (all
  four professions together, One / Several / Rare (+ several), the Little rod setting; every play resets to the locked
  choices), **Sound & view** (sound, phone boost, zoom, speed). The profession switch and every older round's controls
  are hidden (still in the code). Rule written into the kit (wow-design-rounds, "The mockup page") and memory.
- The user: Deciding now must show every open decision, not only Mining (picks for all three were made).

### Round 369: several fish and several leathers (shown with Mining's in Deciding now)
- Fishing: **Stringer** (the extra fish hooked below the main one on the line, wriggling; each flips off at the top),
  **School leap** (the others leap out of their own splashes beside it, a fan), **Net haul** (the rod hauls up a small
  net with the fish inside; it bursts open at the top and flings each to its row).
- Skinning: **Cut into pieces** (strips, one per item, pop up one after another, the cuts glowing between them),
  **Stacked hides** (a stack skids in; each cut peels the top one off and sends it flying), **Flip toss** (the tarp
  flips up like a pancake and the extra pieces fall out in the air).
- "Pop-out (now)" is round 367's version; a "With the rare" switch plays each on the rare.
- Verdict: Mining **Split cluster, locked**; Skinning **Flip toss, locked** (both now in Final). Fishing: between
  Stringer and School leap; asked for a different version of both.

### Round 370: several fish, two mixes of Stringer + School leap
- **Leap onto the line**: as the fish is yanked out, the others leap out of their own splashes beside it and land
  hooked on the line below it; they rise together and each flips off at the top.
- **Pulled from the water**: the line comes up dragging the fish out one after another, each out of its own splash
  right under the one before; they hang on the line and flip off at the top.
- Verdict: all four (Stringer, School leap and the two mixes) look too similar: the same structure (fish leave the
  water and fly to their rows), only the starting point differs. Lesson: for several items, differ in mechanism
  (rhythm, anticipation, delivery, juggling), not in where the items start.

### Round 371: several fish, four different mechanisms (all four picked)
- **Rapid reel**: each fish gets its own yank: the little rod jerks back once more per fish, faster each time, the
  line snapping taut, a jolt and a splash per fish. The count is a rhythm.
- **Feeding frenzy**: before the catch, fins circle the bobber, tighter and tighter (a school is down there); on the
  yank they all burst up together in a fountain.
- **Stringer delivery**: the fish come up on one line and the whole string swings over to the harvest window like a
  pendulum; the fish drop off into their rows one by one at the window.
- **Juggle**: after the first fish, the next hops out of the water onto the rod tip and is flicked up, then the next.
- Verdict: none really hitting; the user doesn't like the shadows (Feeding frenzy; noted in memory: no underwater
  shadows in Fishing, rejected twice); **Juggle** is the most satisfying. Offered refinements; picked Rod gives, Flip at
  the top, Real juggling (not "Main fish joins").

### Round 372: Juggle + three switches (all on)
- **Rod gives**: the little rod's tip dips under each landing (the fish squashes on it) and springs up on each flick,
  with a jolt and a bigger flash on the final flicks; the rod stays until the last fish is off.
- **Flip at the top**: each fish flips over with a glint at the top of its arc to the row.
- **Real juggling**: each extra fish is tossed up and caught on the tip twice (two in the air at once, alternating
  sides) before the final flicks; a soft tap on each landing.
- Verdict: **Juggle with Rod gives only, locked** (Flip at the top and Real juggling off); the rare fish's rod now stays
  and dips during the juggle too. Then: revisit several ores.

### Round 373: several ores, take two (two of four pitched picked: Ore vein, Tower topple)
- **Ore vein**: when the stone pops, a glowing vein runs out across the ground and the other ores burst up along it one
  after another, each with a puff (the root chain in stone).
- **Tower topple**: the ores come up out of the hole stacked in a little tower (three thunks); it wobbles for a beat,
  tips over, and each piece flies off, the top one first (a clatter, three pops).
- Verdict: Ore vein is ugly; Tower topple is fun. The user wants several ores to change the whole animation like the
  herb's extra buds: a cluster pops in instead of one stone, or breaking it reveals a big core (or cores).

### Round 374: several ores that change the whole gather (all four pitched, all four picked)
- **Cluster hops in**: Burrow + Hop brings up three stones stuck together; each of the first two strikes knocks a side
  stone off (its ore flies to the row); the third strike and the cork pop free the main one.
- **Big stone, big core**: a bigger stone with several ore chips glinting; the strikes show a large glowing core with
  nuggets set in it; on the pop the core bursts and the nuggets fan out.
- **Geode**: the normal stone, but the pop splits it in half; several cores glint inside the open halves and pop out
  one after another.
- **Cluster + topple**: the cluster hops in, the strikes loosen it, and on the pop the stones come up stacked and
  topple (Tower topple's ending).
- Fix before showing: the cluster's side stones merged into one blob; spread apart so you can count three.
- Verdict: not sure on any; they look too similar (the same story, different props: a stone shows up, is struck,
  pieces fly).

### Round 375: several ores, three different stories (three of four pitched picked)
- **Magnet pull**: the main ore pops out and hovers, glowing; a dashed pull reaches down and the other nuggets burst up
  out of the ground one by one and snap onto it (a click each); the clump flies apart into the rows.
- **Sky burst**: on the pop the whole stone launches high, spinning, and bursts like a firework (a flash, a ring,
  shards, a kick); the nuggets rain out of it into their rows.
- **One strike each**: the main ore cork-pops as now, then each extra nugget takes one more quick strike and pops out
  of the hole on it: the count is the rhythm of the strikes.
- Verdict: **Sky burst, locked** (several ores).
- **Several items DONE, all four:** Herbalism the Root chain; Mining **Sky burst**; Fishing **Juggle** (Rod gives);
  Skinning **Flip toss**. All in Final. Next: merging +N, the climbing notes, the harvest tally.

## The loot window remaster (1.4.0 items 4 + 5: Picked up rows + the harvest window, one loot column)
Page: `docs/mockups/loot-window.html` (its own page; three tabs). Order: the window as a whole, then merging +N and the
gold ×N badge for the picked window, then the climbing notes (keep them at all?). Earlier layout rounds (cohesion.html:
Picked up above / below / one window) are not re-pitched; V1 (today) is option A.

### Round 376: the window as a whole (four whole redesigns pitched, all four built)
- **A. Today** (1.3): Picked up rows over the harvest window, dark panel + gold hairline.
- **B. Field ledger**: an open book; the right page is the profession being gathered (ribbon tabs for the others), a
  quill writes each new count, "+N" in the margin, a red wax seal for a full stack, the page turns on a profession
  change; the left page is Picked up in pencil (fades after 4 s); pace and value at the page feet; closes in a fight.
- **C. Tally counters**: a brass-edged plate; per item rolling digit drums (+N rolls on), a gold lamp + ×N for a full
  stack, a coin odometer for the value; Picked up chips slide through a slot at the top; drops away in a fight.
- **D. Haul skyline**: no box; columns on a gold ground line, one per item, grouped by profession; each gather grows its
  column a step; a full stack squashes into a gold brick at the foot; the pace as a 12-minute line; Picked up drops on
  the line and sinks; the columns sink in a fight.
- **E. Slim strip**: one slim line (each profession's icon + total, the value); a gather unfolds it into the full
  window like a blind, it folds back after the last gather; Picked up chips slide out left of the strip.
- Verdict: none is the window. The ledger is cool but far too big: the loot window is informational, compact, not cumbersome. Tally counters "not too bad". New features from the round: **the Slim strip becomes the minimized window** (top N items by count + money + session timer, so it never grows with a long session); **title-bar buttons** top right: minimize/maximize (toggles the strip), X (close, clearly), a chart icon that opens **a session recap = the Haul skyline** with a small animation; when a session expires, a **"View loot session" prompt** opens the recap before it is gone. Wants more window ideas, cohesive with the skill-up and crafting themes.

### Round 377: four compact windows + the user's extras (all four pitched, all four built)
Every option has the extras: title-bar buttons top right (a chart icon for the recap, minimize/maximize, X; a closed
window comes back on the next gather), the slim strip when minimized (top 3 items by count, money, session time), the
recap (Haul skyline: the ground line draws, columns rise one by one with counts ticking, gold for full stacks, then best
haul + money), and "Your loot session ended / View loot session" when a session expires (12 s, then the haul clears).
Long sessions: each profession shows its top 4 rows and "+ N more".
- **1. Material rows**: each row a thin bar of its material (leaves, flecked metal, water + bubbles, stitched leather)
  filling toward a full stack, a glinting front; a full stack flashes gold, ×N, and starts again.
- **2. Counters, slimmed**: round 376's counters in the style-guide panel: rolling digit drums for counts and money.
- **3. Profession rings**: the craft Ring recipe, one small ring per profession (total inside, arc toward the next
  stack of the last gathered item); the open ring lists its items; tap a ring to look.
- **4. Bag grid**: item slots as in the bags (quality border, count in the corner); a full stack seals the slot gold
  (one gold slot per item with ×N), a fresh slot opens; over 18 slots, "+N".
- Verdict: "not terrible" but variations of or add-ons to the original, not remasters. Material rows and rings do not read at a glance (skill progress? collection percentage?): a meter in the window must say what it measures. The recap is a good addition; its design waits until the window is locked, then matches it.
- Next: agree the remaster order (the user's list: look of window + rows, button icons, gain animations, window animations, recap) before more options.
- The user on "remaster" (2026-11-30): polished, fun, themed; today's is too basic (fine for being out of the way), but
  the window needs **a reason to be there** so players don't dismiss or disable it. Order agreed in principle: 0 what it
  shows (+ a reason to keep it), 1 the look of window + rows (Picked up and the strip with it), 2 button icons, 3 gain
  animations (+ climbing notes), 4 window animations, 5 the recap, 6 sound pass, 7 player settings.
- Step 0 picks (all four): **gold per hour** up front, **personal bests** (+ a "new best" moment), **highlights** (rare
  finds pinned), **goals** (a target per item that its row fills toward). Picked up: in the remaster, but after the
  loot window.
- Step 0 LOCKED (the user, 2026-11-30): headline = haul value + gold/hour (+ a small "best" from records); highlights
  (Uncommon+ finds, up to ~5); goals (right-click a row, "Set goal"; the only meter: "23 / 40", payoff on reach, goal
  rows on top of their profession); rows by profession (top 4 + "+N more", ×N); pace + time line; personal bests per
  character (gold/h and gathers/h after 10 min, biggest haul per item; "New best!" once per record per session).
  **Values:** with Auctionator or TSM enabled, show both auction value and vendor value; an item without an auction
  price falls back to its vendor price. Without them, vendor only. (API check on Forever: pending.)
- **Price API check (2026-11-30, wow-api-researcher):** Auctionator 352 is installed on Forever and its API loads:
  `Auctionator.API.v1.GetAuctionPriceByItemID(callerID, itemID)` / `...ByItemLink(callerID, link)` (callerID = any
  non-empty string, e.g. "DopamineLoot"; returns copper or nil; errors on wrong arg types, so pcall; nil until its
  database is set: call after PLAYER_LOGIN). Detect: `Auctionator and Auctionator.API and Auctionator.API.v1`. TSM is
  not installed for Forever, unverified: guard `TSM_API and TSM_API.GetCustomPriceValue("dbmarket", TSM_API.ToItemString(link))`
  in pcall, number > 0 only; check in game when someone has it. Vendor: `select(11, C_Item.GetItemInfo(link))`, may be
  nil until cached (guard, RequestLoadItemDataByID); 0 = can't be sold. Reference: EasyFishing.lua:735-761.
- Round 378 picks: Field scroll, Bounty board, Gatherer's satchel. Gilded frame dropped (the user never picks gilded
  looks); a replacement pitched.

### Round 378: step 1, the look: five themed windows (all built; A = today for comparison)
Each holds the locked content (worth auction + vendor, gold/h + best with "New best!", highlights, goals, rows top 4 +
more, pace). The strip and the recap stay placeholders until a look is locked.
- **1. Field scroll**: parchment between wooden rollers, ink; rare finds as wax seals; dotted leaders; a goal is a
  ruled ink line; unrolls as rows are added (spring), rolls up into the strip (its own roll-up).
- **2. Bounty board**: planked board, brass plaque (title, worth, gold/h engraved); goals pinned as BOUNTY notes with a
  red DONE stamp; rare finds pinned trophies; rows chalked on a slate with a chalk puff on change.
- **3. Gatherer's satchel**: leather with stitching; a flap with a brass buckle (title, buttons); a coin purse that
  plumps with the worth and bounces on gains; rare finds as badges on a strap; a stitched pocket per profession; goals
  as hanging tags.
- **4. Counting tray**: a wooden tray; coin stacks in a felt corner (a coin drops on per gather), the worth beside, gold/h
  chalked on a slate; rare finds on a velvet strip; rows in grooves; a goal chalked on the rim.
- **5. Lantern sign**: an iron bracket with a flickering lantern; a carved sign on chains (title, worth, gold/h); rare
  finds hang as charms; rows on cards clipped to the chains; each gather sets it swinging (more for a rare).
- Verdict: all fun, undecided. Liked most: the Lantern sign; the tray's running coin stacks ("really fun"); the bounty board and satchel as ideas. Recommended locking the lantern + add-ons; the user chose a round 2 of lantern vs tray, each borrowing what was liked.

### Round 379: Lantern vs Tray, round 2 (each borrowing what was liked)
- **Lantern sign v2**: tighter, a bigger lantern at the bracket's end; under the sign the charms (left) and a **brass coin
  pan** (right) on three chains holding coin stacks, a coin dropping in per gain (the pan dips); goals are cards with a
  red **BOUNTY** tag and a DONE stamp; everything swings per gather.
- **Counting tray v2**: the coin stacks are the centerpiece (bigger, across the top, the worth large beside them, gold/h
  on a slate); each coin spins as it falls, clinks with two sparks, and **the tray jolts**; goals are **bounty slips
  tucked under the top rim**; velvet strip, grooves.
- Verdict: before choosing, the user proposed a caravan theme (merchant / night traveler) that carries the lantern. Flagged the echo with First Aid's wagon (crates on a cart): the caravan reads as a covered merchant wagon or stall at night instead.

### Round 380: the caravan (the user's idea; all four pitched takes built, round 379 kept beside them)
- **1. Wagon side**: the painted side of a covered merchant wagon: canvas bonnet with a red title banner, the lantern on
  the bonnet's hoop, deep red boards with gold trim, painted medallions for rare finds, an open strongbox of coin stacks,
  wheels that turn a little per gather.
- **2. Stall awning**: the wagon opened as a night stall: striped awning with straight-cut flaps, title on the valance,
  lantern at its corner; a merchant's coin scale (coins drop in, the beam tips as the worth grows); goals as order slips
  pinned up; rows along the counter, rare finds on a velvet cloth.
- **3. Lantern on a pole**: Lantern v2 hung from the caravan's tall pole with a canvas pennant: lantern, sign, charms,
  coin pan, cards; the sign swings, the pole stays.
- **4. Camp crate**: an open traveler's trunk at the night camp, a lantern standing beside it: rows on paper inside the
  upright lid, coin stacks and velvet rare finds in the tray, worth and gold/h on the front under the lock; the lid bumps.
- Verdict: none sits quite right. The user wants a real wagon (not disproportionately tall) with crates and the lantern on the wagon. Re-flagged the First Aid wagon echo (asked whether First Aid would change if this wins).

### Round 381: the merchant wagon (the user's picture: a low wagon, crates, the lantern on it); two layouts
- Shared: a low flatbed seen from the side (wheels, a shaft), a front post with the lantern on a hook, a back post, the
  title carved on a plank between the posts; one crate per profession (a color stripe, stenciled); an open strongbox of
  coin stacks at the back (a coin drops in per gain); the side board painted with the worth and gold/h; a gather drops
  into its crate (the lid hops) and the wagon settles on its springs; rare finds sit on top of their crate, glinting.
- **1. Wagon + manifest**: crates show the top item and the profession total; the rows hang below on a cargo manifest
  (rows by profession, goals with a BOUNTY tag).
- **2. Stenciled crates**: no list; taller crates with their top 3 items stenciled (+N, ×N), a goal as a paper strip
  at the crate's foot.
- Verdict: set aside unseen; the user asked to start over (round 382).

### Round 382: five new windows from scratch (the user: forget what was liked and not; lean away from the bounty board)
- Pitched: chalk slate, cash register, balance scale, apothecary drawers; the user kept the drawers, asked for a
  backpack, then picked three of four more pitches (strongbox dial not picked).
- **1. Apothecary drawers**: a walnut cabinet; each profession a drawer (paper label with its total, ring pull, top 4
  items as icons + counts, a goal line). A gather slides its drawer out, the item drops in, it shuts with a knock that
  jolts the cabinet. A glass-front top drawer holds the rare finds; a rare leaves it ajar and glowing.
- **2. Backpack**: a bedroll on top, the flap with title and buttons, a leather patch with the worth, a front pocket the
  rare finds peek out of, one stitched pocket per profession (2 across). Sickle, pick, rod and knife hang off the sides;
  a gather swings its tool, the flap lifts, the item drops into the pack, it bulges and settles, its pocket puffs.
- **3. Explorer's map**: a folded map in a leather case; trees, hills, a lake, plains in faint ink. Each gather inks an
  X in its profession's color in its area; a dotted route joins the last few; a rare is a gold star circled in red. The
  key below the fold: worth, finds, rows (each profession with its X).
- **4. Raven courier**: the plain dark panel with a raven on its top edge; it watches gathers land, and itself carries
  rare finds and stack-filling gathers in from the node; caws (puffs up) on a new best, flaps on a goal, hops and preens.
- **5. Bell jar showcase**: the plain dark panel with the session's best find under a glass dome (rarest, then
  priciest) and its price; a better one lifts the dome, the old one slides to the finds row, the dome sets down with a
  glint ("New best find!"). Dock: "A better find (Jade)".
- Verdict: **Backpack** ("I love the design"). Polish every part: no overlaps, better use of space; tools more recognizable.

### Round 383: the backpack, polish pass
- Tools redrawn at a readable size, hung from short straps on the sides in front of the pack: a sickle (wrapped grip,
  crescent blade) and a fishing rod (cork grip, reel, guides, line, red-and-white bobber) on the left; a pickaxe
  (arched two-point head through the eye) and a skinning knife (riveted handle, guard, curved belly) on the right.
- The flap's strap buckles onto the patch's top edge (it used to sit on the headline). The patch is two columns:
  worth + vendor on the left, gold/h + best on the right (long gold sums collided before).
- The finds pocket: the finds sit in its mouth, FINDS and ×N on its lip. Pocket rows: ×N is a small gold mark after
  the count (the boxed badges crossed the header line and the row above). Wider pack (288).
- Checked at PC 2x (sample haul, long session) and at phone width (375).
- Verdict: still too busy on a full session ("very busy and messy"), some overlaps; the tools "took a step backwards": too clean, hanging off oddly.

### Round 384: the backpack, calmer (only "the now") + four ways to carry the tools
- **Content change (the user):** the window shows only the now: items, money, time. Gold/h, best, vendor price, the
  pace and the finds list move to the recap (step 5). Rare finds sit in their profession's pocket (green border,
  first). A goal shows on its item as 23/40 (gold ✓ once reached). ×N stays as a small gold mark after the count.
- **At most 3 pockets** (the user): two gathering professions + fishing. Two side by side, the third full width (4
  across). The sample sessions now use herbs + ore + fish.
- **Tools:** redrawn worn and outlined (flat steel with nicks, wood grain, leather wraps, no gloss); only the tools of
  the professions you have; blades face outward. The long ones (rod, pick) take the upper seats.
- **Four ways to carry them** (dock "Backpack tools"): lashed to the sides under leather straps (the rod stands past
  the top, bobber dangling); in tall side pockets (a gather lifts the tool out and drops it back); hanging behind the
  edges from loops (a gather swings it); crossed behind the pack (only the working ends show at the corners).
- Checked at PC 2x (all four) and phone width (long session).
- Verdict: keep the rod lashed to the side; none of the other placements look right. Showing only the tools in use: keep. Add a lantern under the pack at night, and a water pouch.

### Round 385: the rod stays lashed; new spots for the other tools; a night lantern and a water pouch
- Pitched four spots for the pick, sickle and knife; the user picked three (not "hooked over corners") and asked for
  the tools redesigned and for the professions to be toggleable from now on.
- **Tools redesigned**: chunkier, outlined, game-like: the sickle with a capped, wrapped handle, an iron ferrule and
  a deep crescent blade; the pickaxe with a long haft through a collared eye and a thick double-pointed head; the
  skinning knife with a pommel, a wrapped grip, a wide guard and a broad upswept blade. The rod is unchanged.
- **Three spots** (dock "Pick, sickle, knife"): under the bedroll's straps (heads out past the roll's ends; a gather
  slides it out and back; the pack body moved down 6 px so the roll shows); tool loops on the flap between the title
  and the buttons (heads above the flap; a gather tugs it up); angled behind the right side strap, with the knife in
  its own sheath (a gather jolts it).
- **Water pouch**: a stitched leather skin with a wooden stopper hanging on the left, under the rod.
- **Night lantern**: at night (dock "Time of day") a lantern hangs under the pack, its warm light on the pack (the
  pack dims a little at night); it sways and swings when the pack bulges. In game: the game time (GetGameTime).
- **Your professions** (dock): Herbalism, Mining, Skinning, Fishing; at most two gathering (turning on a third turns
  off the oldest). The sample haul, the gathers and the tools follow it.
- Checked at 1.5x (all three spots, day and night) and at phone width (long session, night).
- Verdict: still not the designs. Next: whole tool sets (all tools + water pouch + lantern lined up), four completely new themes per round.

### Round 386: tool themes, whole sets lined up (rod, pickaxe, sickle, skinning knife, water pouch, lantern)
- The page opens on a **lineup** of all four sets (tap a row, or the dock's "Tool themes", to put a set on the pack;
  "Round 385" shows the previous drawings). Placement stays a separate choice (angled + sheath by default).
- **A. Painted**: chunky like the game's icons: big heads, short handles, thick outlines, hard two-tone shading, warm
  colors; a round leather flask with a red stopper; a round-bellied caged lantern.
- **B. Wild-made**: made by hand: a bone sickle, a knapped-flint pick lashed with rawhide, a cane rod with a wooden
  spool, a flint knife with an antler grip, a gourd, a glass jar of fireflies for the lantern (green-yellow light).
- **C. Dwarven miner**: heavy iron, squared shapes, copper bands: an angular sickle, a pick-hammer, a rod with a
  boxed reel, a cleaver-like skinner, a round metal canteen, a hooded miner's lamp.
- **D. Elven**: slender and curved: pale wood, silver, a teal accent; a slim leather bottle; a teardrop lamp with a
  cool moonlit light. (No gold or filigree in any set.)
- Checked the lineup and Dwarven on the pack at night, at phone width.
- Verdict: none; every set so far is "chibi" (stubby handles, big heads, thick outlines), and no sickle has fit ("too curvy?"). "Theme" was the wrong word: the user wants four different design STYLES (chibi, proportional, ...).

### Round 387: real proportions, four drawing styles; Herbalism gets a bundle, a trowel or shears
- Herbalism has no tool in the game (herbs are gathered by hand), which is likely why every sickle felt out of place.
  The user picked three stand-ins to see: a **herb bundle** drying (hangs like the water pouch), a **hand trowel**, and
  **pruning shears** (dock "Herbalism tool").
- Every piece redrawn at **real proportions**: long thin handles, small heads, sized to each other (rod ~90, pick ~62,
  knife ~34, trowel ~37, shears ~30). The same shapes are drawn in **four styles** (dock "Tool styles", the page opens
  on the lineup): **1. Outlined** (thin crisp outline, flat color, one shade), **2. Painted** (no outline, soft
  painted shading like the game's textures), **3. Etched** (light line art with hatching, like an engraving),
  **4. Silhouette** (dark shapes with a warm rim light; only the lamp glows).
- Rounds 385 and 386 sets stay in Sound & view ("Earlier tools").
- Checked the lineup and Painted on the pack at night (bundle hanging) at phone width.
- Verdict: **Painted** kept as an option; Outlined not it. Etched and Silhouette were my additions (the user picked only real proportions) and "don't make sense". Placement: water pouch bottom-left (spaced from the lantern), the tools on the right hanging head-down, slightly behind the bag.

### Round 388: Painted, tools hanging head-down on the right, pouch bottom-left
- The pack opens in **Painted**. The tools other than the rod hang **head-down from loops on the right side**, tilted a
  little outward, half behind the bag (two at most: the two gathering professions; the herb bundle hangs the same
  way). A gather swings its tool on its loop.
- The **water pouch** hangs under the pack's **bottom-left** corner; the **lantern** (night) hangs under the bottom
  right, about 160 px apart. Both swing when the pack bulges. The rod stays lashed on the left.
- Earlier placements and styles stay in the dock, marked with their round.
- Checked at phone width, night (herbs + ore + fish).
- Verdict: placement LOCKED (tools head-down on the right, half behind; rod lashed left; lantern bottom-right at night). Remove the water pouch. Herbalism = the trowel. Next: lock the tool design itself.

### Round 389: four tool designs (Painted, real proportions)
- Water pouch removed. Herbalism's tool is the trowel (locked). The page opens on a lineup of four designs, each a
  rod, pickaxe, trowel, skinning knife and lantern, shown the way they hang on the pack (tap a row to put it there):
  - **1. Classic**: a curved double pick, a leaf trowel, an upswept skinner, a cork rod with a reel, a square cage lantern.
  - **2. Rugged**: a pick-mattock (a point and an adze blade), a narrow trowel with depth notches, a gut-hook skinner,
    a cane rod with a wooden line winder, a punched-tin lantern.
  - **3. Craftsman**: a straight long-point pick with iron straps on the haft, a broad round trowel, a drop-point knife
    with a long wrapped grip, a slim dark rod with a big reel, a hurricane lantern (glass globe, wire guard).
  - **4. Frontier**: a short prospector's hammer-pick, a flat spade trowel, a half-moon skinner (ulu), a rope-grip rod
    with its red-and-white bobber, a six-sided lantern.
- Checked the lineup at phone width and PC width.
- Verdict: **Classic LOCKED** (the user: "lets stick with classic and continue"). The page opens on the backpack with the Classic tools; the lineup is gone from the dock. Next: the minimized strip in the backpack look.

### Round 390: the minimized pack (three designs, the user's picks from four pitches)
- Pitched: Rolled bedroll, Belt of pouches, Flap only, Little pack + one line; the user picked all but Flap only.
- The page opens minimized on the bedroll; the dock row "Minimized (390)" switches them and "Open the pack" restores it.
  - **1. Rolled bedroll**: the pack rolled into a leather roll (the rolled end shows its layers), two straps with
    buckles; the coins left of the first strap, the top 4 items (rare first, goals as 17/40, ×N) between, the clock
    and time after the second. A gather squashes the roll.
  - **2. Belt of pouches**: a belt with one pouch per pocket (its top item and the pocket's total; the flap in the
    profession's color lifts as an item comes in, the pouch puffs), a coin purse with the worth, a pocket watch
    on a chain with the time.
  - **3. Little pack + one line**: a tiny backpack (bedroll, flap, buckle) that bulges on each gather and grows a
    little as it fills; beside it one dark line: worth · time. Hover it (PC) or tap it (phone) for the counts, one row
    per pocket.
- The strips scale down to fit a narrow screen. Checked at phone and PC width. No tools on the strips.
- The user was between the belt and the little pack; I recommended the pack (same object as the open window, smallest) with the belt's strength added: **3b. Little pack + totals** (each pocket's total in its profession color on the line, popping on a gather, before the worth and time). The page opens on 3b.
- The user liked the belt's accents but the little pack's sense: **3c. Little pack + strap** (the line becomes the pack's stitched shoulder strap; pocket tags with a flap in the profession's color that lifts as an item comes in; the coin purse before the worth; the pocket watch, its hand ticking, before the time). The page opens on 3c, next to 3b.
- Verdict: **3c LOCKED** (the little pack + its shoulder strap: pocket tags, coin purse, pocket watch). The dock keeps only it and "Open the pack". Step 1 (the look) is DONE; next: step 2, the button icons.

### Round 391: step 2, the buttons (recap, minimize/open, close)
- Pitched: stamped leather tabs, brass rivets, the game's own buttons, pack objects; the user picked tabs, rivets and
  pack objects and added **metal pins** (read as badge pins: a silver rim with enamel inside).
- On the flap and on the strap; a close-up (2.6x) bottom left. Dock row "Buttons (391)", plus "Before (plain lines)".
  - **1. Stamped leather tabs**: stitched tan tabs, the symbol pressed in; hover lightens, a press dents.
  - **2. Brass rivets**: round brass, the symbol engraved; hover polishes it bright with a glint, a press sinks it.
  - **3. Metal pins**: a shape per button (round green chart, blue shield, red diamond X), silver rims, enamel.
  - **4. Pack objects**: a tiny red ledger with a gold line (recap), the flap's buckle (open = hanging, fastened when
    minimized), a crossed drawstring cord with a knot (close); hover lifts it.
- Minimize is now a chevron down, open a chevron up (was a line and a square).
- Checked at PC width on the flap and the strap.
- Verdict: **metal pins**, "need a little work". Asked what: clearer symbols, softer colors, pinned into the pack.

### Round 392: the metal pins reworked
- Symbols in raised silver (bigger, bolder, a dark edge under a bright line); muted enamel (forest green, slate blue,
  oxblood); pinned through the leather (it dimples around each pin: a dark pull, a lit lip below; a deeper shadow); a
  wobble on hover and on a press, like a badge on soft leather. The page opens on them.
- Checked at PC width on the flap, the strap and the close-up. The wobble was not watched.
- Verdict: better, but needs more; the user couldn't say how and asked for design ideas.

### Round 393: four pin designs (the user picked all four pitches)
- Each is pinned into the leather (a dimple) and wobbles on hover and on a press. Dock row "Pins (393)"; round 392's
  pins stay beside them.
  - **1. Cut-out symbols**: no badge; the pin is the symbol itself in silver (chart line, arrow, X) with a tiny rivet.
  - **2. Cloisonné set**: three identical round pins: silver rim, an enamel ring (green, blue, oxblood), the symbol in
    silver wire on a dark center.
  - **3. Name plates**: small silver plates on two screws, the symbol engraved; hover runs a shine across.
  - **4. Pewter + gem**: antique pewter, the symbol cast in relief, a small colored gem at the top that glints on hover.
- Checked at PC width on the flap and the close-up. Not checked at phone width; hover effects not watched.
- Verdict: see round 392's shapes in the pewter texture; the symbols don't look part of the button, and the recap icon (a line chart with an arrow) is ugly and reads badly.

### Round 394: 392's pins in pewter, cast symbols
- Round, shield and diamond in dull pewter with a raised rim and a recessed field; the symbol is cast in the same metal
  (a dark edge lower right, a lit edge upper left, the pewter face between), so it reads as part of the pin.
- The recap symbol is now **a bar chart** (three rising bars); minimize and open are chevrons, close an X.
- "Pewter + faded enamel": the same, with a faint tint of the old colors (green, blue, oxblood) in the field.
- Checked at PC width and phone width.
- Verdict: not the pewter + gem texture (shinier). Keep **pewter + gem** with the new bar-chart recap; the icons need work: carve them in.

### Round 395: pewter + gem, icons carved in
- Round 393's pewter + gem pins, the symbols (bar chart, chevrons, X) now carved into the metal: a dark groove with
  a lit lower-right wall. Dock row "Pins (395)"; the page opens on it.
- Checked at PC width.
- Verdict: **LOCKED** ("lock em"). The dock shows it as locked text; step 2 (buttons) DONE. Next: step 3, gain animations.

### Round 396: step 3, gains (how a gather lands in the pack)
- Pitched: pocket catch, tool knock, gulp, peeking pile; the user picked catch, gulp and pile. Dock row "Gains (396)",
  plus "Before (flap + bulge)". The page opens on Pocket catch.
  - **1. Pocket catch**: the item flies to its own pocket; the pocket's top flap flips up as it comes in and snaps
    shut on it with a puff of dust; the pocket total rolls up like a tally counter. The big flap stays shut.
  - **2. Gulp**: the item flies to the mouth; the big flap opens wide and swallows it; a bulge travels down the
    leather (over the patch) into its pocket, which puffs; the count flashes when the bulge arrives.
  - **3. Peeking pile**: each pocket has items sticking out of its top, more as it fills (one per ~5); a new item
    lands in the last spot and jostles its neighbours; a full stack pushes the pile down and stamps a big ×N over
    the pocket, which then settles beside the count.
- The minimized strip keeps its own reactions (not changed this round). Checked at PC width; not at phone width.
- Verdict: **Pocket catch LOCKED** (2026-12-01). Also: the dock was cleaned up (old rounds and the button close-up removed).

### Round 397: step 3, gains: a farm run (many catches into one pocket)
- Pitched: held-open flap, hanging tag +N, straining pocket, chalk tally marks; the user picked the first three. Dock
  row "Farm run (397)", plus "Before (one catch each)". A run = catches into one pocket less than 1 s apart; it ends
  1 s after the last. The flap now snaps shut briefly on every catch (also in Before), so a run reads as catches.
  - **1. Held-open flap**: from the 2nd catch the flap stays up, dipping on each catch; the total stays visible and
    rolls each time; one big dust puff and a jolt when the run ends.
  - **2. Hanging tag**: a leather tag on a cord drops under the pocket (from a grommet) and counts +N, swinging and
    bumping on each catch; the total holds; when the run ends the tag flips up and the total rolls up by N.
  - **3. Straining pocket**: each catch swells the pocket more (up to the 7th), the stitches brighten and creases fan
    in from the side seams, with a quiver; the total holds; when the run ends it springs back and the total rolls up.
- Checked at PC width at 2x zoom and slowed down. Not at phone width. The tag hangs over the pocket below it.
- Verdict: **Held-open flap LOCKED**, reworked (v2): the flap stays open while two or more of that pocket's items are in the air (node, stack, mixed, farm), no open/close spam; the number stays hidden while open and rolls up from the batch start when it snaps shut (dust puff). Tag and strain dropped.

### Round 398: step 3, gains: a full stack (×N) in its pocket
- Pitched: twine bundle, pewter stack pin, embossed stamp, stack pop; the user picked all four. Dock row "Full stack
  (398)", plus "Before" (the small gold ×N that pops in). "▶ Fill a stack (×N)" shows it.
  - **1. Twine bundle**: a cord draws around the item's icon, cinches tight (the icon squeezes) and knots; a leather
    ×N tag on the cord swings in after the count. It stays tied.
  - **2. Pewter stack pin**: a small pewter pill (the buttons' metal) drops in after the count, engraved ×N, and
    wobbles to rest.
  - **3. Embossed stamp**: a brass stamp comes down beside the count, presses (squash, a warm ring), lifts away;
    ×N stays pressed into the leather (dark, with a light lower edge).
  - **4. Stack pop**: the icon pops up, three copies stack above it, they collapse back and ×N lands with a pop.
- Checked in frozen stills at 2x on PC. Not at phone width. The twine's cord passes under the count; the ×N tag/pin
  sits close to the pocket's right edge in the right column; the pop's stack rises over the item above.
- Verdict: none liked; **the stack count is dropped**: no ×N in the pockets at all (2026-12-01).

- 2026-12-01: **goals moved out** of the loot window (the user: better fleshed out as their own system later); the mockup has no goals now. Step 3 continues with the minimized pack's gains.

### Round 399: step 3, gains on the minimized pack (3c, the strap with pocket tags, purse, watch)
- Pitched: tag catch, swinging tag, into the pack, purse clink; the user picked all four. Dock row "Minimized (399)"
  (each option minimizes the pack; "Open the pack" returns), plus "Before" (items into the little pack, the tag flap
  lifts). The page opens minimized. Each tag's count now rolls when it changes.
  - **1. Tag catch**: items fly to their tag; its flap flips open (number hidden), stays open while several of that
    pocket's items are in the air (the big pack's held-open flap), snaps shut with dust and the count rolls up.
  - **2. Swinging tag**: the item hits its tag, which swings on the strap and dips, then settles; the count rolls.
  - **3. Into the pack**: items fly into the little pack (it bulges, its flap lifts); a gold +1 runs along the strap
    to its tag, which then rolls up.
  - **4. Purse clink**: the item lands in its tag (count rolls), then a coin flips from the tag into the purse; the
    purse jingles and the worth flashes.
- Checked in frozen stills at 2x on PC. Not at phone width.
- The user asked to see 1, 2 and 4 mixed: **"1+2+4 Mixed"** (the page opens on it): the tag catch (held open for
  several, number hidden, snaps shut with dust, count rolls) + the snap swings the tag on the strap (a small swing per
  catch while it's held open, a full one at the snap) + after the snap a coin flips into the purse (up to 3 for a
  batch), the purse jingles and the worth flashes.
- Verdict: **1+2+4 Mixed LOCKED** (2026-12-01). **Step 3 (gains) DONE.**

### Round 400: step 4, window motion: minimize and open
- Pitched: pockets to tags, flap and buckle, sling it, roll up; the user picked all four. Dock row "Minimize motion
  (400)" plus "Instant", and "▶ Minimize / open" (the pin on the flap works too). 0.8 s; opening plays it backwards.
  How: both layouts are captured as images at the click, then animated (pieces, clips, transforms).
  - **1. Pockets to tags**: each pocket lifts off (its spot left as empty leather) and flies in an arc to its tag on
    the strap, shrinking into it; the pack shrinks into the little pack; the strap runs out behind.
  - **2. Flap and buckle**: the big flap swings down over the pockets and the patch, the buckle fastens with a
    squash, the pack shrinks into the little pack, the strap unrolls from its side.
  - **3. Sling it**: the pack swings up and over (tilting back, shrinking) onto the strap's end, lands with a bounce;
    the strap whips out (an overshoot).
  - **4. Roll up**: the pack rolls up from the bottom like the bedroll (a leather roll with two straps), the pockets
    tucking in; the roll shrinks into the little pack; the strap pulls out tight.
- Checked in frozen stills at 2x on PC. Not at phone width. At 2x the sling's arc clips the top of the screen a little.
- Verdict: **Flap and buckle LOCKED** (2026-12-01).

### Round 401: step 4, window motion: the pack appearing (closing plays it backwards)
- Pitched: drop in, unbuckle, toss in, pulled in; the user picked all four. Dock row "Appear (401)" plus "Instant";
  "▶ Close, then a gather" closes the pack (backwards) and a gather 1.4 s later brings it back; "Close (X)" alone too.
  A gather while the pack is closed triggers the appear. 0.9 s.
  - **1. Drop in**: the pack drops from above the screen on two strap lines, swings once and settles with a bounce;
    the strap lines fade.
  - **2. Unbuckle**: the little pack pops in, then the locked flap-and-buckle minimize plays backwards (no strap).
  - **3. Toss in**: tossed from the right edge, the pack tumbles one full turn in an arc and lands with a squash and
    a puff of dust at its feet.
  - **4. Pulled in**: a strap slides in from the right edge; the pack is pulled in behind it, skids to a stop and
    rocks back; the strap slides away.
- Checked in frozen stills at 2x on PC. Not at phone width.
- Verdict: the user likes **Unbuckle** but it echoes the minimize (the same motion backwards).

### Round 402: step 4, Unbuckle made its own moment (appear; closing plays it backwards)
- Pitched: keep it, pockets pop out, drop + unbuckle, burst open; the user picked the last three. Dock row
  "Appear (402)" plus "Unbuckle (401)" to compare; 1.3 s each. Drop in, toss in and pulled in are off the page.
  - **1. Pockets pop out**: the little pack pops in and grows shut; the buckle snaps open, the flap flips up over
    empty pocket spots, then the pockets pop out one by one with a bounce (the minimize never does this).
  - **2. Drop + unbuckle**: the little pack drops in from above on its strap and lands with a squash and a wobble;
    the buckle snaps open and the pack springs open to full size (an overshoot) as the flap lifts.
  - **3. Burst open**: the little pack bulges and shakes, harder and harder, as if overstuffed; the buckle pops off
    and the pack bursts open to full size with a ring of dust.
- Checked in frozen stills at 2x on PC. Not at phone width. The little pack starts where it sits when minimized
  (left of where the full pack opens).
- Verdict: the user asked to see the roll as open/close (round 404), then to start over (round 405).

### Round 403: step 4, items wait while the pack opens; the session rule; the minimap button (the user's plan)
- The user: the item flew at a pack that isn't there yet (during the appear), and while leveling a node now and then
  would always miss the pack. The plan (agreed, written into plan.md under 1.4.0 item 5):
  - **Hold**: while any pack motion plays, a gathered item rises from the node (34 px) and hangs with a bob, then flies
    in once the pack is in place.
  - **Session rule**: 5 gathers within 10 min make the session real; before that, gathers go to "Picked up" rows (a
    stand-in in the mockup) and are counted; the 5th opens the pack holding them all. "▶ Leveling: a gather every so
    often" shows it (the hint at the top right counts toward 5).
  - **Minimap button** (dock stand-in): right-click shows/hides the pack (hidden stays hidden for the session, gathers
    go to Picked up rows), shift-right-click ends the session (the pack closes, the session resets). Left click =
    settings (not in the mockup). The X on the pack now hides it the same way.
- Checked on PC at normal speed: the leveling demo (4 rows, then the pack opens with the 5th held in the air),
  hide -> a gather goes to the rows -> show -> end session. Not at phone width.
- Still open: the appear pick (round 402: pockets pop out, drop + unbuckle, burst open).

### Round 404: the roll as appear/close
- The user asked to see round 400's Roll up as the open/close motion. "Roll (404)" in the Appear row (the page opens
  on it): it appears as the rolled bundle (title flap + roll) popping in at the pack's place, then unrolls downward
  into the full pack; closing rolls the pack up from the bottom into the bundle, which pops away. 1.3 s.
- Checked in frozen stills at 2x on PC (pop-in, half unrolled, nearly open). Not at phone width.
- Verdict: none of rounds 400-404's appear ideas; the user asked to start from scratch.

### Round 405: open/close from scratch (closing plays each backwards)
- Pitched: from the minimap button, out of your bags, fold-out, filled up; the user picked minimap, bags and filled
  up. Dock row "Open / close (405)"; rounds 401-404's appear options are off the page. 1.3 s each. Stand-ins on the
  screen: a minimap (left of the pack) with our pewter button on its ring, and the game's backpack button (bottom
  right), shown only for their option.
  - **1. From the minimap button**: the button pulses and the pack squeezes out of it, tiny, flies along an arc to
    its spot, swelling to full size with a small overshoot. Closing sucks it back into the button, which pulses.
  - **2. Out of your bags**: the bag button bumps and a little bag rises out of it, wobbling up toward the pack's
    spot, and grows into the full pack. Closing tucks it back into your bags.
  - **3. Filled up**: an empty, flat sack appears at the pack's spot; your items (top 10) fall in from above and it
    plumps up into the full pack as they land. Closing: it empties and sags flat, then fades.
- Checked in frozen stills on PC. Not at phone width. The minimap stand-in sits left of the pack (in game the pack's
  spot is decided by the loot column).
- Verdict: the user likes the minimized pack's little bag; wants it to come from the minimap button and turn into
  (and back from) the full pack.

### Round 406: from the minimap button as the little pack
- "Minimap + little pack (406)" (the page opens on it): the minimap button pulses, the little pack (the minimized
  3c pack) hops out of it, flies in an arc with a wobble, growing, to the pack's spot, then turns into the full pack
  (the little pack swells and fades as the full pack grows out of it with an overshoot). Closing: the full pack
  shrinks back into the little pack, which flies into the button. 1.3 s. Round 405's three stay for comparison.
- Checked in frozen stills on PC. Not at phone width.
- Verdict: **Minimap + little pack LOCKED** (2026-12-01). **Step 4 (window motion) DONE.**

### Round 407: step 5, the recap (the chart pin)
- Pitched: haul skyline, field ledger, laid out on the bedroll, merchant's tally slip; the user picked all four. Dock
  row "Recap (407)" and "▶ Open / close the recap" (the chart pin toggles it too). Every form holds: gold per hour with
  your best (or "New best!"), worth at auction and vendor (vendor only with an auction addon), the pace, the finds, the
  top items, and **End session** (the plan.md rule: ends the session and closes the pack).
  - **1. Field ledger**: a leather notebook slides out from behind the pack and its cover opens; left page the numbers
    in ink, right page the finds (gold frames) and the most gathered; a red ribbon; End session as a red ink stamp.
  - **2. Laid out on the bedroll**: the bedroll unrolls down into a wool blanket over the pack; the haul laid out in
    rows by profession, a leather tag on a string with the numbers, the finds at the front.
  - **3. Merchant's tally slip**: a paper slip feeds out of the coin patch, lines printing one by one (items with
    prices, total, vendor, gold/h, best, pace); finds get a red FIND stamp; "Tear off: end session" under a perforation.
  - **4. Haul skyline**: the old placeholder finished: the centered panel with columns per item, now with gold/h and
    best at the top right, the finds under the title, vendor beside the worth, and End session.
- Checked in stills on PC (each fully open). Not at phone width. The ledger sits left of the pack (below it on a
  narrow screen); the bedroll covers the pack while open.
- Verdict: **Field ledger LOCKED**, to clean up. The pack and the ledger together took too much screen; the user still
  likes the skyline.

### Round 408: the ledger, cleaned up
- The user's picks: **the pack tucks away** (opening the recap minimizes the pack with the locked flap-and-buckle
  motion; the ledger drops out under the strap and opens; closing it brings the pack back; opened while already
  minimized, the pack stays minimized) and **the skyline inked on the right page**.
- Cleanup from the user's screenshot (a 1-minute session showed 406g/h and 5966 gathers/h, "New best!" ran off the page):
  gold/h, best and pace wait for 10 minutes ("after 10 minutes" in italic ink); "New best!" has its own line; text sits
  on the ruled lines; smaller (344×224); the close mark is ink on the page; the ribbon moved clear of it.
- Right page: Finds (2, then "+N more"), then "Most gathered" as an inked skyline: a column per item (top 7, grouped by
  profession with a profession-color cap), the count above, the icon under the ground line; columns rise as it opens.
- Checked on PC: open (pack minimizes, ledger under the strap), a 1-minute session, close (the pack comes back). Not
  at phone width. **Step 5 (the recap) DONE** unless the user wants more.
- Fix (the user): maximizing the pack (or closing it) while the ledger is open now puts the ledger away; checked both ways (ledger opened from the full pack, and from the minimized pack).

### Round 409: step 6, sound
- Pitched: leather foley, foley + marimba, quiet catches, game sounds (described); the user picked **quiet catches**:
  a catch makes no sound (the gather already played its locked foley + marimba); only the rarer moments sound, as soft
  foley of what you see (Web Audio in the mockup):
  - minimize: a rustle, the flap slaps shut, a soft buckle clink; open: unbuckle, rustle, the flap settles;
  - open/close (minimap + little pack): a pop as it hops out, a rustle as it turns into the pack, a soft landing;
    closing: rustle, then the pop into the button;
  - the ledger: a book thump and a page flip when it opens, a thump when it closes;
  - New best!: three rising marimba notes (C5 E5 G5); End session: the book thump and two falling marimba notes.
- Levels (offline, loudest 50 ms RMS): thumps and the flap ~0.06-0.09, rustle/page/buckle raised to sit just under,
  New best! 0.15 and End session 0.12 (rare milestones in full). No bright pings (the buckle is two low triangle
  clinks). Checked silently (gain 0) through every moment: no errors. Not heard on the phone; not compared side by
  side with the gathering sounds (their page is gathering-p2.html).
- Hear each alone: Sound & view, "Sound (409)"; "Sound on/off" there too.
- Verdict: quiet catches kept; the sounds themselves went through v2 and v3, then round 410 (below).
- The user: gathers that go to "Picked up" rows (before the session counts, or with the pack hidden) are silent too; in 1.3.0 those rows played the rarity click (UI_TRANSMOG_ITEM_CLICK by default) on top of the gather's burst sound. Noted in plan.md (skip ns:PlayTierSound for gather loot in Feed.lua). The mockup's stand-in rows were already silent.
- The user: "not bad but a little too high-key (not pitch); more lowkey and soft". **v2**: everything about half as loud
  (loudest 50 ms RMS now: flap/landing 0.04, book 0.03, New best! 0.06, End session 0.05; ticks and rustles 0.01),
  slower attacks (12-14 ms, no sharp transients), lower filters (lowpass ~300-850 Hz), the buckle's metal tones gone (a
  muted tick), fewer sounds per moment (minimize: flap + tick; open: tick + rustle; appear: pop + landing), the marimba
  rounder (a slower strike, almost no overtone, longer ring) and spaced out more. Checked silently: no errors.
- The user: v2 sounded the same as v1; "different sounds, more out of the way: the real show is the pickup animations
  and the skill-ups". **v3, a new palette**: no thumps, clicks or mallet strikes. Two materials only: **air** (a breath
  of filtered noise that swells in and out, ~0.3 s) and **felt** (a muffled pat). Fewer moments: minimize = a felt pat;
  open = a breath; appear = a breath as it grows + a pat as it lands; close = a breath; the ledger = a faint paper
  breath (closing it is silent); New best! = a soft swelling three-note chord (no strikes); End session = a falling
  breath + a pat. Levels (loudest 50 ms RMS): breaths/pat ~0.015, paper ~0.01, New best! 0.03 (about a third of v1).
  Checked silently through every moment: no errors.
- The user: v3 "a little too out of the way"; wants **nice** sounds without loud high rings or dings, and **no
  swoosh/air** (generated air sounds rarely sound good). Low-key = a supporting role, not quieter copies.

### Round 410: four warm palettes for the rarer moments (catches stay silent)
- Each palette plays the same small motifs in the low-mid register (C3-C5 at most, soft attacks, short tails):
  minimize G3-C3, open C3-G3, the pack appears C3-E3-G3, closes G3-E3-C3, the ledger A3, New best! C4-E4-G4-C5,
  End session G3-E3-C3 with a low C2. Dock row "Sound (410)": **1. Soft marimba** (rubber mallet on wood), **2. Felt
  piano**, **3. Kalimba** (thumb piano), **4. Leather + wood** (tuned foley taps). "Hear each" under Sound & view.
- Levels evened (loudest 50 ms RMS about 0.06-0.08 each). Checked silently in all four, every moment: no errors.
- Verdict: **Leather + wood LOCKED** (2026-12-01). **Step 6 (sound) DONE.**

### Step 7: settings (2026-12-01)
- No mockup (the user: settings make sense to design when building). Decided list written to plan.md (1.4.0 item 5):
  own "Loot window" page; opens by itself (gathers/minutes), start minimized, session ends after, hide in combat; worth
  from, size, tools on the pack, window sounds; minimap button, reset your best; the pack joins Move frames. **Step 7
  DONE** (as notes).

### Round 412: the Picked up rows (stopped)
- Pitched and started: leather rows, luggage tags, pinned slips, ink notepad (all four picked; code kept in the mockup,
  `FEEDK`). The user stopped it: **the Picked up rows are part of the loot popups module**, not the loot window; rework
  them in a later loot popups (maybe loot rain) revisit after 1.4.0, perhaps 1.6.0. The mockup shows today's rows again.
- **The loot window design is done** (steps 0-7; settings as notes in plan.md). Next: the rest of 1.4.0.

### Round 411: the open pack's finish (polish, 2026-12-03)
- Why (the user, 2026-12-02): "I really really like the minimized look but the maximized look doesn't have the same
  polish." Scope (2026-12-03): the look/textures mostly, no new effects, no more information; same layout, same info.
- Dock row "Round 411" in Deciding now (`FIN` in `loot-window.html`, helpers `finPat`, `finLayer`, `leatherPiece`,
  `rivet`, `purseIcon`, `watchIcon`, `totalTag` before `BP`): **A. Today**; **B. Leather finish** (a fine grain tile,
  light from above and shade below; the pockets lighter sewn-on leather panels with a shadow, stitched edges and a
  rolled lip on the flap; the worth/time on a stitched leather label); **C. B + the little pack's touches** (the purse
  beside the worth, the pocket watch on its chain instead of the clock icon, each pocket's total on a small leather tag
  with a pewter pin) — recommended, shown first; **D. Canvas and leather** (khaki oiled canvas with a fine weave tile,
  a leather trim band, leather bottom corners and pockets, brass rivets on the corners, label and pockets).
- Grain and weave are 64 px tiles drawn from a seeded noise (in game: a tiling texture). Checked muted at 2x: all four
  stills and a node catch on C (the flap opens over the dark mouth, the tag fades with the total, rolls up): no errors.
- Verdict: the user "was expecting more of a re-design" (finishes on the same layout missed). Keep the little pack as
  the minimized form, but the open pack need not be tied to it. Round 428 (below). The finishes stay on the page for A.

### Round 428: open pack redesigns (2026-12-03)
- Pitched four structural redesigns; the user picked all four. Dock row "Round 428" (`RD` in `loot-window.html`, `RDS`
  before `BP`; `rdTick` ends a held run, `rdTot`/`rdNum` hold and roll the totals, `rdKick` for the catch reactions):
  **A. Today's backpack** (with round 411's finish); **B. Satchel, flap back** (the flap stands behind as the header;
  one standing leather divider per profession as columns, items down its face; worth + time on the front lip by the
  buckle; a gather drops behind its divider, which bounces); **C. Tool roll laid open** (hangs from its rolled-up end,
  the header; a row per profession: its tool in a loop, then four stitched slots; worth + time on the tongue, tie
  cords trailing; no tools on the sides, no night lantern yet); **D. Pack frame + containers** (plank header, two poles,
  a crossbar with worth + time; an herb bundle, an ore sack, a fish creel with a lid, a hide roll, lashed with rope,
  each with a total tag; the container sags and bounces on a catch); **E. Tackle case, lid up** (the lid's felt lining
  holds the title and a leather band with worth + time; a tray per profession on cantilever arms stepping left and
  right, a name plate with the total, items in compartments; the tray slides out and back on a catch).
- Checked muted at 2x: each still and a node catch on B and E, no errors. Fixed before showing: B's lip covered the
  last item row; C's tools were too small and dark; D's tags sat on the knot/neck and the burnt-in title was unreadable;
  E's icons were cut by the tray fronts.
- Verdict: not what the user meant either. **The textures (411) are out**: the open pack keeps the little pack's flat
  look; the ask was design improvements to the backpack itself, **the bedroll most of all**. Round 429 (below). The
  411/428 code stays in the page (`FIN`, `RDS`), off the dock.

### Round 429: the backpack's design polish, flat look (2026-12-03)
- Pitched three bedrolls and four refinements; the user picked all of them. Dock rows "Round 429: the bedroll" (`BR`:
  A today's, **wool roll** (red wool wider than the pack, spiral ends, cream + blue stripes near the ends, two straps
  with buckles), **tent roll** (khaki canvas, cord wraps, two pegs out of the right end, the pole tip out of the left),
  **fur roll** (tufted edges, darker bands, the pale skin side at the ends, leather ties, the tail down the right side))
  and "pack polish (on/off)" (`PP`: **shape** = rounded shoulders, wider at the bottom, a darker base panel; **flap** =
  the flap's edge curves down to a strap with a buckle and pointed tip, the title on a stitched patch; **studs** = pocket
  flaps curve down to a press stud, darker corner patches; **purse** = the coin purse and pocket watch by the worth and
  time), plus "Compare: today's pack". Opens on the wool roll with all four on.
- Gotcha: a second `leatherStrap` already existed further down (the later function wins in JS); mine is `packStrap`.
- Checked muted at 1.5-2x: the three bedrolls, a node catch with the stud flaps (opens over the mouth): no errors. The
  fur tail and tent pegs sit partly behind the hanging tools on the right.
- Verdict (2026-12-03): **wool roll LOCKED**, **curved flap + buckle strap** and **pocket flaps with studs** picked
  ("better options"); shape and purse off by default (toggles kept). The little pack's roll is now the same red wool
  (`miniPack`, when `BR === 'wool'`). The user: the open pack is "still not really hitting", asked what I suggest.
- My read: the little strap works because each piece is its own object with its own silhouette and value (light tags
  on a dark strap, the purse, the watch). The open pack is one brown panel with brown pockets on it, five nested dashed
  outlines (body, flap, band, pockets, patch), a dark recessed band for the worth, and dead space in the pockets; the
  tools on the sides are its most interesting part. Suggested next (one-liners, not built yet): lighter tan pockets on
  a darker body; fewer stitches; the worth and time moved onto the flap (no band, a shorter pack); pockets that bulge
  and size to their items; the roll's straps wrapping down over the flap.

### Round 430: the five fixes + the purse and watch hung from the bag (2026-12-03)
- The user: "Let's try them out"; the purse and watch "can be attached to the backpack or have an attachment coming
  from the bag itself". New toggles in "Round 430: pack polish" (`PP`), all on by default with 429's picks:
  **contrast** (body `#5e4a32`-`#33261a`, tan pockets `#9a7a52`-`#6c5034`, pocket flaps `#6e4e30`), **fewer** (no body,
  band or title-patch stitches), **onflap** (`flapH` 50: the worth and time under the title, no band, the pack shorter),
  **bulge** (pockets with rounded bulging bottoms, side and bottom shading, each its own height), **wrap** (the roll's
  straps at `strapXs` run down onto the flap and buckle there; the roll's own buckle drops), **purse** now hung:
  `worthTime()` hangs the purse on a cord and the watch on its chain from rings (`ringAt`); they sway, the purse
  jingles on a gather and the worth flashes.
- Checked muted at 1.5-2.2x: the still, a node catch, the band layout (onflap off): no errors.
- Verdict (2026-12-03): **keep contrast, fewer stitches, fuller pockets, roll straps over the flap** (with 429's wool
  roll and pocket studs). The money and time look better **under** the flap, but the **longer flap** (from onflap) is
  liked: "the last piece to figure out". Not liked: "Harvest" on its own little box. Wanted: a rectangular flap (not
  the curved edge) and new ideas for where the money and time fit. Round 431.

### Round 431: the long rectangular flap and where the money + time go (2026-12-03)
- Pitched four, the user picked all. Dock row "Round 431" (`MT`, layout `LG` in `BP.draw`): the flap is 50 tall,
  rectangular, "Harvest" plain text, the buckle strap down the middle. **band**: the band below; the purse and watch
  hang from rings on the flap's bottom edge into it. **label**: a lighter stitched leather strip across the flap's lower
  half with the purse + money and the watch + time (the roll straps end above it). **tags**: two leather tags hang from
  the flap's edge (purse + money, watch + time), sway, swing on a gather. **hem**: a lighter folded hem along the flap's
  bottom with the money and time stamped in (carved ink, the coins kept), stamped purse and watch marks.
- Checked muted at 2.2x: all four stills, a node catch on tags: no errors.
- Verdict (2026-12-03): **label sewn on the flap LOCKED. The open pack's polish is DONE.**

### The locked open pack (rounds 429-431), to build in LootPack.lua
Flat look as the little pack (no grain/canvas textures). The mockup's defaults show it (`BR = 'wool'`, `PP` as locked,
`MT = 'label'`; Final tab "1b. Polish").
- **Bedroll**: red wool (`#a85a40`/`#8a3e2a`/`#4e2014`), 4 px wider than the pack each side, spiral ends, a cream
  (`#e8dcc0`) + blue (`#2a3a52`) stripe near each end. Its two straps (`strapXs`: px+88, px+136) run from the roll down
  onto the flap and buckle there (buckle at top+9, pointed tip with two holes at top+18); no buckle on the roll itself.
- **Flap**: 50 tall, rectangular (radius 12), stitched edge, "Harvest" plain Georgia 14 at top+13, the pins at the
  right; the center buckle strap from the flap's bottom through a buckle just under it, a pointed tip.
- **Label**: at top+23, 20 tall, inset 8, `#8a6a46`-`#664a2e`, stitched; the purse hangs from a ring at its top edge
  (cord, sways, jingles on a gather and the worth flashes) beside the money; the watch on its chain beside the time.
- **Body**: darker (`#5e4a32`-`#33261a`), no inner stitch; no band (the pockets start under the flap).
- **Pockets**: tan (`#9a7a52`-`#6c5034`), stitched, rounded bulging bottoms with side/bottom shading and a drop
  shadow, each only as tall as its items; the flap (`#6e4e30`) curves down to a press stud, the profession color line
  follows the curve; darker corner patches with a stitch.
- **The little pack**: its roll is the same red wool with a cream + blue stripe near each end.
- Art for the game: the roll's spiral ends and the stud/ring can be small textures; the rest is plain shapes.

## Climbing notes DROPPED (the user, 2026-12-01)
Every gather has its own designed sound now; a note climbing across a run would be a second tune on the same moment and
the "keeps going up" pattern the sound rules rule out. Remove them (GatherNote*) in the build.

## Minimap button look: already settled (no round)
Behaviour is locked (plan.md item 5): left click settings, right click show/hide the loot window, shift-right-click end
session; the little pack hops out of it (round 406). Its look was settled earlier (plan.md item 5): the addon's own icon
(`## IconTexture`, INV_Misc_Bag_10_Green), as most addons do. A round 428 was pitched by mistake and withdrawn.

## Build: Herbalism (1.4.0 step 6, 2026-12-01)
`DopamineLoot/GatherHerb.lua` (ns.Herb), wired from `Gather.lua`. The page's Final tab (Herbalism: one, several,
rare) ported 1:1: every frame redraws the moment from its elapsed time with pooled textures and Line widgets, in the
page's own coordinates (y down from the node, 1 page px = 1 UI unit; Z was 1).
- **Inventory, checked against the page**: entrance Push up + Boing (`herbEntry`, M .45 of HE .85: the mound grows
  from a point, swells into a dome and trembles, crumbs roll off; the bendy stem shoots up stretched, squashes, sways
  on SW(d), leaves open and flop a beat behind; 6 crumbs thrown); the pluck (`DRAW.P` with noGrow: strain from
  POP-.34, bulge 4/5.5, the stem stretches thin and shakes, buds 1/3; POP .62, calm .3; hit-stop .07 holding the POP's
  frame, a 1.2 px jolt through it; ring 6->42 x 3->15, star 22->4, 12 dirt crumbs bouncing once; hole fades from 1.7);
  the flight (`flightPos`: dur .75, height 130-12k, spin 4 pi eased out, 3 ghosts at .035 dur, size 22+10 sin, the
  weight stretch in the first 15%; hop .2 with squash; glint .25 at the row icon +12,-10); the Root chain (t0 .13k /
  calm .08k, a small ring per piece out of the hole, root lines tied 10 px under/over the icons, snapping at .36+.07k
  with a star); the rare `mixnr` (yanks at .3/.66, the third from 1.0, heave hv, the gold sprout with 3 buds and its
  glow, the star at 1.55, POP at 1.75, 3 shockwave ellipses r 170, ratio .3, two strokes each, payoff ring 8->60,
  star 31->5 + glow 40, 18 dirt at 1.3, the yanks' dirt; rarePaths: 2 normal pieces on q arcs + the rare highest,
  dur 1.0, spin 6 pi, a star trail, a gold ring on landing, glint .3); camera shake 1/2/3.2 by yank, +6 at the POP over
  .35 (the effects layer only).
- **Sounds**: the page's own code rendered with `renderAll('Herb')` through its output chain (gain 1.6, its compressor
  -6/12/3/.01/.25) and its leveling (`levelHerb`/`levelBuilds`: the pluck as loud as SND.A over 1.2 s, the rare build
  at 1.25x over 3 s). HerbOne (+Calm) at the start (the entrance is in the file, the pluck at .85), HerbRare,
  HerbLand<note+3><piece> per landing (the WANDER note by the gather count, pieces 4-5 reuse piece 3's), HerbLandRare
  with the rare piece. **The Root chain's pops** (2026-12-18, GitHub #6): HerbChain(+Calm) had two pops baked in, so
  2 herbs and 4+ herbs both popped 3 times; now each piece after the first plays its own `HerbPop<0-3>`(+Calm) at the
  page's chain time (POP + t0, before the hit-stop): the page's chain pop at v .7, .6, .5, .4 (calm x.7), rendered
  with `renderAll('HerbPop')`, then **+8 dB with ffmpeg** (`-af volume=8dB`: standalone they came out 8 dB under the
  pops inside the old chain file, -13 vs -5 dB; re-renders need the pass again). HerbChain(+Calm) removed.
- **Pieces from the loot window**: at LOOT_READY the slots give the pieces: one per unit, however many (3 at most before GitHub #6; the arc height 130-12k stops at 40); 2+ = the Root
  chain; any Uncommon+ = the rare (up to 2 normal pieces + the rare). The flying pieces are the real item icons with
  their quality border. The chat lines make the rows; each row counts (and shows its +N) when its piece lands; items
  without a piece count when the moment ends.
- **Deliberate differences**: the shapes are textures (Circle halves for the mound, a new `Leaf.tga` for leaves, the
  game's star4 for stars, Glow), ring strokes are straight segments; the leaves and buds in the Boing head turn with
  it but ignore its squash; the camera shake moves our effects, not the game's or the harvest window; the **row catch
  is left for the loot window build** (its target becomes the pack's pockets); calm keeps the page's calm pluck and
  plays the quieter calm files (the old calm was silent); after the first test every herb file was raised 12 dB
  (HPOST 4: "barely hear it"; the pluck peaks at -2.5 dB), and HerbRare 14 dB more (HRARE 5, "make rare louder":
  it peaks at -3.4 dB like the pluck). Before that the rare played at the page's level, which the leveling makes
  much quieter than the pluck (about 15 dB at the peak: the page measured the pluck on its quiet entrance): **ask the
  user after the in-game test** (answered: louder). The rare popup waits until just after the rare POP (HE + 1.75 + .25 s).
- The climbing notes are removed (GatherNote*, `noGatherNotes`, `ns:PlayGatherNote`).
- Known limit (review): the moment starts at LOOT_READY, so a herb left in the loot window (manual loot closed, bags
  full) still plays; no count is added without its chat line. Calm: the calm pluck file and no landing notes.

## Build: Mining (built and tested in game 2026-12-01) — inventory from gathering-p2.html (Final: lockAll)
Locked: MENT combo2 (Burrow + Hop, E .8: burrow part A .45 of it as `burrow` u*.55, then `hop` .2+.8r), NUBD shell,
cork on, heat off, split off, MSET B, several = MSEV sky (m3On: any non-single nub), one = MSINGLE (nubPaths[0]), rare
= rdram (drawRareM 'rdram' + the _drawM6 drama). All after the entrance use noGrow.
- Normal (drawNub, shell): P0 .78, strikes .24/.42/.6; hits; cork wiggle amp [0,.18,.32,.48][hits], sin((lt-s)*22) *
  exp(-6(lt-s)) over .3 s; sink 2.5 sin in the last .1 before P0; mound 14x4.5, hole .9 from P0, fades P0+.8..1.2; the
  shell at by+1-1.5*hits (by = gy-2+sink), scale 1.25, clipped above gy-.5, flakes off one per strike (top, left,
  right) flying (flyingFlake: dir, v 95, g 520, spin [6,-8,7], fade .35-.6); front lip ellipse 9x2.5 bottom half; after
  P0: ring 5->34 x 2->11 (.3 s) + dirt 9 at .8; strikeFx at (x+8, y+12) k, big .7 (star4, ring, 5+2k sparks, 4
  chips); cork sparkle at the top of P[0]'s flight (.42-.62 of its dur); pieces: stretch launch (ug<.15: 1-.3st,
  1+.45st), size 18+10 sin+4ug, ghosts, hop 9, glint .25. One: path {t0 0, dur .72, sx x-4, sy gy-6, hgt 170, spin 3pi}.
- Sky (several): pieces {t0 .36+.04i, dur .7, from (x+[-4,4,0], gy-150), q (x+[-70,20,90], gy-200+20i), spin +-3pi}; the
  core (all flakes off) launches t<.36 to gy-150 spinning u*8 with a glow; .36-.66 the burst: glow 70, star, ring
  8->68, 6 flakes outward; shake 2.2 at .36-.5.
- Rare rdram: P0 .98, strikes .24/.42/.6, mound 15x4.5, shell at gy-1 x1.25; loose/pulse, 9 rays (gem color), glow,
  the light inside the shell, flakes pushed out by loose; dust trickle .3-.7; the inhale .7-P0 (14 specks, a bright
  point); at P0: flakes blast (x1.2, t*1.6), the gem rises in the glow, flash star 50 + glow 70, 3 shockwaves r 180,
  chunks 10 (1.7), the gem burst (up 150 in .3 s, sparkles stream to the row, ring 26->10 + eBack icon), a bigger
  burst ring at the top, an edge glow .32; 2 ore on q arcs (x-80,gy-170)/(x+120,gy-110); shake .7/1.5/2.6 + 7 at P0.
- Sounds: B (MSB.normal / rare, leveled MS_B_n ref/rms 1.4 s, MS_B_r 1.25x over 2.6 s) after the combo2 entrance
  sounds (VM 1), the sky's whoosh + burst at E+P0 (VM 1); landings = the herb's HSC.land.
- Art from the page's canvas code (render-media.html): 3 flakes (each centered on its centroid), the ore core per ore
  (ORES: Copper Tin Silver Iron Gold Mithril Truesilver Thorium), the chip, the shell fill, the gem, a ray wedge, a chunk.
- **Built** as `GatherOre.lua` (ns.Ore), a kind on the shared runner `GatherDraw.lua` (ns.GDraw: canvases, primitives,
  the time/landing/credit bookkeeping; Fishing and Skinning go on it next; GatherHerb.lua keeps its own tested copy).
  Gather.lua routes ore like herb (`Moment(k)`: LOOT_READY starts it from the loot slots, lines attach to it); the old
  ore burst (BURST/RARE.ore, Strike00..02, RareOre) is gone. The ore's color comes from the first ore in the loot
  (item IDs 2770 Copper .. 10620 Thorium), Copper otherwise.
- Sounds (render-media.html, `renderAll('Ore')`, the herb's compressor chain, OPOST 20, the rare x1.2): OreOne -2.7 dB,
  OreSky -1.4, the calm ones -7.6 (x.6), OreRare -1.4 (not quieter than the normal: memory game-loudness).
- Deliberate differences: the shell is clipped by a clip frame over the node (its bottom at gy-.5), so the front lip
  is drawn on the ground canvas under it (it sits below the clip line, nothing hides); the entrance's sounds are part
  of OreOne/OreSky/OreRare (one file per moment, from the start), not separate files; the landings reuse HerbLand*.

## Build: Fishing (built 2026-12-01, tested in game 2026-12-02) — inventory from gathering-p2.html (Final: lockAll)
Locked: FENT dropspring (E .6), ROD_ON (the finRod switch: on), catch ymix (Thrash + little rod, P0 1.25), rare rbu
(Bent double stages 1-2, then Pulled under; P0 1.75), several FSEV jug2 (Juggle; JX give on, flip off, real off), sound
FSET C with TUGS bloop. The water line wy = node + 2; the bobber is a stand-in (the game's is gone once clicked).
- Entrance (dropspring): u<.4 the rod falls in from 90 above, leaning A1+.3(1-u/.4), straight (bend 3); then 'spring'
  over the rest at s = v*.5 (hf 0->1.3->.9->1, the tip whipping sw 8 exp(-7s) sin 24s), line to the bobber (sag 6),
  ripple 18 + 6 drops at the rod's base. Rod: base (x-40, wy+4), tip (x-28, wy-40); miniRod = a 2 px #7a5a34 quad
  curve, a 3.4 px #3a2a1a grip (to .35), a #c9a24a reel r2.2.
- Catch: <.25 the bobber dragged under (ripple 16) and the rod dips; .25-.95 thrash (sw sin 26tt; the fish clipped at
  the water; white water 18+4|sw| x 4 at .35; 9 flings of 3 drops; ripple .2 period; each thrash pulls the tip);
  .95-P0 the held beat (rod bent 14-20, trembling sin 90, shake .5); P0 the yank (kick 2.4 over .2): the rod springs
  back exp(-6t)cos 26t; ripples 44/28, 16 drops, a 12-dot streak; the line still hooked .12, then slack with the hook's
  glint (star 7); the rod sinks at .45 + hold over .3. Flight {t0 0, dur .8, (x, wy-8), q (x-20, wy-240), 4pi}: 4
  ghosts, size 20+8 sin, drips; hop 9; glint 6 over .25.
- Rare: stages .25 / .65 (thrashAt, amp 0 / 1, shake 1 / 2), from 1.05 the tip dragged under (p .75->1.3, 8 bubbles,
  faint below the surface; shake 3.2 to 1.45), still to 1.75; the burst: a water column (95 sin, x-6), shockwaves r 170,
  14 drops, a flash star 26, the rod springing (x1.2) with the fish on the line for .2; kick 6.5 over .4. Flight {t0 .1,
  dur 1, (x-6, wy-80), q (x+10, wy-360), 4pi}: a sparkle trail of 4, size 24+10 sin, a gold ring 10->30, glint 10.
- Juggle (each extra j): hops from the water onto the tip at P0 + t0 + .22j (.2 s), lands (the tip dips), flicked at
  +.08 (a flash star 11 + glow 16, a jolt 1.2); flight {dur .65, from the tip, q tip + (40 | -20, -170), +-2pi}, a
  pop flash, hop 8; the rod is held for the juggle (hold .28 + .22(n-1) + .15). Sounds: a tap on each landing, a
  small pop on each flick.
- **Built** as `GatherFish.lua` (ns.Fish) on GatherDraw. Sounds (render-media.html `renderAll('Fish')`, the herb's
  compressor chain, FPOST 24; the body leveled like the page's levelFishC): FishOne -3.1 dB, FishOneCalm -7.7 (x.6),
  FishRare -1.0, the extras' FishPop0/1 -7 and FishTap -27.5 (+6 dB over the page). The water column is a new sprite
  (`FishColumn.tga`, drawn by the page's own path at its peak, stretched with its height). The old fish burst
  (BURST/RARE.fish, Splash, RareFish) is gone.
- Deliberate differences: the page's camera shake ran on the burst's start (before the entrance), so its kicks came
  .6 s early; the game times them on the beats after the entrance. The extras' taps and pops are their own files,
  played on time (skipped when calm). The rare test is the rare fish alone (the page's rare had no extras).

## Build: Skinning (built 2026-12-02, not yet tested in game) — inventory from gathering-p2.html (Final: lockAll)
Locked: the leather tarp (two-tone, stitched) skids in (E .28), Combo cuts (P0 .82), rare Omnislash (payoff at R0
1.75 from the start), sound B "Cuts that bite".
- Entrance: the tarp skids in from the side over E, dust at its edge.
- Catch (Combo): three SlashFX cuts (kicks .8 / 1.2 / 1.6), fur tufts, the pelt splits (top and bottom halves), the
  leather rises and POPs at P0 (kick 1). Flight {t0 0, dur .75, from gy-22, q (x+25, gy-210), 2pi}, hop .2.
- Several: the main shifts (t0 +.25, from gy-55, q (x+20, gy-234)); extras {t0 .12+.06j, dur .7, x-+8, gy-45,
  q x-55 | x+60, gy-150, +-2pi}, a small pop sound each (SkinPop0/1, skipped when calm).
- Rare (Omnislash): dashing cuts (3 / 5 / 8 per stage) that stay as scars, a jolt per cut, the screen dims; the waiting
  point (x-14, gy-80); the drop slash at 1.33, the scars flare, a white flash, shockwave rings, dust; payoff kick 6.5
  + 1. Flight {t0 .06, dur 1, from gy-12, q (x-30, gy-344), 4pi}: a gold trail and ring. The pancake flip shows the
  tarp's back (SkinTarpBack).
- **Built** as `GatherSkin.lua` (ns.Skin) on GatherDraw. Sounds (render-media.html `renderAll('Skin')`, the herb's
  compressor chain, SKPOST 20): SkinOne -3.6 dB, SkinOneCalm -8.0, SkinRare -2.2, SkinPop0/1 about -6.7. Art:
  `SkinTarp.tga`, `SkinTarpBack.tga` (the page's tarp path). The old skin burst (Slash, Flurry, Double slash, the
  skinRare setting, Slash/RareSkin/FlurryHit/FlurryFinal.ogg) is gone; with it every profession runs its moment and
  Gather.lua's old burst and flight code (BURST/RARE, Fly, the dim and flash textures) is removed.
- Deliberate differences: the pelt split uses top/bottom texture halves (the page's cut is near level, .12 rad); the
  camera kicks run on the beats after the entrance (as Fishing); the dim and white flash are full-screen textures on
  the moment's under/over canvases. The rare test is the rare alone.

## Build: the loot window, increment 1 (1.4.0 step 6, 2026-12-02)
`DopamineLoot/LootPack.lua` (ns.Pack); it replaces the harvest window (Gather.lua's tally is switched off and
goes once the pack is complete). The leather pieces are the page's own drawing (`BP.draw`, `bpBtn` 'pewter'),
rendered by `tools/render-media.html` PART (`renderAll('Pack')`) to `Media/Pack*.tga` at 2 px per unit and sliced
(fixed corners, stretched middles).
- **In this increment:** the backpack (bedroll + straps, body, flap with "Harvest" and the close pin, the
  strap and buckle, the patch: worth with coins + the clock and time), up to 3 pockets (2 side by side, a third
  full width) with their totals and top 4 items; Pocket catch (flap flips, snaps shut, 7 dust, the total rolls
  up, the pocket swells, the pack bulges) and Held-open flap (2+ pieces in the air: open, number hidden, 12 dust
  and the roll when the last lands); catches silent. The session rule (5 gathers in 10 min, settings), the
  session end (minutes without gathering), Picked up rows quiet for gathers (Feed.lua `d.silent`); a combat
  fade; the minimap button (left settings, right show/hide, shift-right end; drag around the rim) and the
  addon menu entry; the "Loot window" page (opens by itself, gathers/minutes, ends after, hide in combat,
  worth from, size, minimap button) and a main switch on the first page. Dragging the pack moves the loot column.
- **Deliberate for now:** the pack appears and closes with a plain fade (the minimap hop is increment 2); the
  bulge widens the body only (no non-uniform scale in WoW); the pocket swell scales its leather, not its text.
- **Still to build:** increment 2: the minimized little pack + strap (tag catch, swing, purse coin) and the min
  pin, **with its hover (PC) / tap (phone) that shows all your loot, one row per pocket** (the user, 2026-12-02:
  "make sure that's not missed"); the motions (flap and buckle; the hop out of the minimap button, items waiting in
  the air); the tools hung on the back (the user noticed them missing in game, 2026-12-02: expected, not built)
  (Classic) and the night lantern; the sounds (leather + wood) with "Window sounds" and "Start minimized" and
  "Tools on the pack" settings. Increment 3: the field ledger (recap pin, gold/h and best after 10 min, finds,
  the inked skyline, End session, "Reset your best"). Then remove the old tally code from Gather.lua.
- **Polish pass on the maximized look (the user, 2026-12-03):** in 1.4.0, right after increments 2 and 3 (the user, 2026-12-03;
  before the calmer pile and the release). The user still likes the idea and "really really" likes the minimized look, but the maximized
  (open) pack lacks the minimized one's polish: bring the open window up to the same finish (design rounds first).

## Build: the loot window, increment 2a (2026-12-03): the minimized pack, the motions, the sounds
`LootPack.lua` (mini, MotStep), art `PackM*.tga` and sounds `PackSnd*.ogg` from `tools/render-media.html`
(`renderAll('PackM')`; the sounds rendered at gain 1 then +7 dB in the conversion: peaks -4.6..-7.2 dB, a supporting
level under the gathering sounds; Leather + wood: the page's foley voice and motifs).
- **In this increment:** the little pack + shoulder strap (3c): a tag per pocket (its total; widths by digits, the
  page's text + 14), the coin purse + the worth, the pocket watch (its hand turning) + the time, the Max and Close
  pins; the gains (1+2+4 mix): tag catch (flap flips open, held open for several, the count rolls), the swing (a small
  one per catch while held, a full one at the snap), coins flip into the purse (up to 3 for a batch), the purse
  jingles and the worth flashes; hover (or click) the little pack for the peek (one row per pocket: total + items).
  The motions: minimize = flap and buckle (.8 s), opening backwards; appear = the little pack hops out of the minimap
  button (1.3 s), closing backwards; "Start minimized" appears as the little pack and unrolls the strap. Items wait in
  the air (rise 34) while the pack moves (`GatherApi.Held`, GatherDraw/GatherHerb shift their unlanded pieces).
  Sounds: minimize, open, appear, close (setting "Window sounds"). Settings: Start minimized, Window sounds.
- **Deliberate differences:** the page animates pictures of both forms; here the pack itself is scaled and moved
  (uniform scale: the squash at the buckle and the hop's squash are left out); a tag's number stays upright while the
  tag swings; the recap pin is left out until the ledger (two pins on the strap, the page reserves three).
- **Reviewer fixes (2a):** a motion still playing ends first (`Settle`) before Appear / Close / show-hide / a gather
  read the session (a close's Reset no longer wipes a new session); only pieces already in the air are held (the
  landing order kept); the invisible form takes no clicks during a motion; a cut-short motion's sound doesn't play.

## Build: the loot window, increment 2b (2026-12-03): the tools and the night lantern
Art rendered from the page's own drawing code (`tool()`, `RPparts('lamp')`, `strapAt`, the loops, bobber, ring; set
S2 / D1, trowel, 'hangR'): `PackT*.tga`, the tool's hang point at the texture's centre (1.6 px per unit; lamp 2.4).
- The rod (a Line, its texcoord cropped to the length the pack's height asks for) lashed on the left, rocking about the
  lashing on a fish catch, the line and bobber swaying from the tip; up to two of pick / trowel / knife hanging on the
  right from loops (sway, a kick on a catch into that profession); only your professions (GetProfessions skill lines,
  else the skill list, plus anything gathered this session). Night = game time 20:00-6:00: the pack dims (.28), the
  lantern's additive glow (r 200, flicker), the lamp sways and swings on a bulge. Setting "Tools on the pack"; test
  button "Test night" on the Loot window page (30 s).
- **Deliberate differences:** the glow is the addon's soft Glow texture, not the page's linear radial gradient; the
  lamp glass doesn't flicker (only its glow does).
- **Tested in game (the user, 2026-12-03):** the little pack, its peek, the motions, the sounds (after +4..8 dB: peaks
  -1 dB through a limiter) and the tools look good; the lantern not seen yet (daytime; the Test night button exists).

## Build: the loot window, increment 3 (2026-12-03): the field ledger
`LootPack.lua` (the L block), art `PackLCover/PackLPaper/PackLFront.tga` (`renderAll('PackL')`), sounds
`PackSndLedger/Best/End.ogg` (rendered in increment 2a).
- The chart pin on both forms (the strap now holds three pins). From the open pack: it minimizes (the locked motion),
  then 0.85 s later the ledger drops out under the strap (.28 s), the cover folds open (.22-.56), the ink fades in
  (.52-.82) and the skyline's columns rise one after another; the ledger sound 0.3 s after it starts. Closing it (its
  ink X or the chart pin) opens the pack again if the ledger minimized it; opening or closing the pack puts it away.
- Left page: Harvest · time; Gold per hour and Pace from the session's start (the user, 2026-12-03, overriding round 408); the best counts only after 10 minutes ("after 10
  minutes"); Worth (auction or vendor as set) and "vendor" when an auction addon gives the prices; End session (a red
  ink stamp: the End sound, the session ends and the pack closes). Right page: Finds (Uncommon+, two then "+N more",
  gold frames) and Most gathered (top 7 by count, grouped by profession, a profession-colored cap, the count above,
  the icon under the ground line).
- Best: per character (`DopamineLootCharDB.packBest`, gold per hour), checked on each real gather after 10 minutes;
  beating it plays New best! once a session. "Reset your best" on the Loot window page.
- The old harvest window (the tally) is gone from Gather.lua; its row builder stays for the Picked up list.
- **Deliberate differences:** no italic ink (the game has no italic Friz); the cover's "Harvest" fades as the cover
  folds instead of squeezing; the ledger appears instantly on close (as the page) with no closing motion.
- **Still to build:** nothing for the loot window; the old increment-3 note follows for the record: the field ledger (recap pin, ledger sound, New best!, End session sounds rendered already:
  `PackSndLedger/Best/End`). Then remove the old tally code from Gather.lua.

**BUILT (2026-12-03, not yet tested in game)**: `LootPack.lua` uses the new `PackN*` parts (render-media.html; Slice
takes the texture's size in units), FLAP_H 50, pockets at TOP + 66, the purse (PackMPurse at .85) and watch on rings on
the label; the little pack's roll (PackMBag/H) is the red wool. The old PackBody/Roll/Flap/Patch/Pocket/PFlap/Buckle/
Clock art is unused now. Not verified: the minimize motion's cover with the longer flap, the night lantern on it.
