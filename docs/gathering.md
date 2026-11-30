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
