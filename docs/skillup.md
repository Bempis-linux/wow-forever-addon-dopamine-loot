# Skill-ups: the workstream (1.4.0, item 2)

The current focus. Read this file (not plan.md) when working on skill-ups. Page: `docs/mockups/skillup-p2.html` (the
only page; its `<h1>` says the round). Every round is in `docs/skillup-rounds.md` (read only for an old round's detail).
Design rules that apply everywhere are in CLAUDE.md and memory.

## Next: revisit Alchemy (start here), then Tailoring

**First Aid DONE (2026-11-20, rounds 239-264, `docs/mockups/firstaid.html`; its entries and lessons are at the end of this file). Next: revisit Alchemy (its locked design: the bench of bottles, round 117) with `wow-design-ideas` and the First Aid lessons, then Tailoring; maybe a crate-themed First Aid craft ring (ask).**
Done: Herbalism, Fishing, Skinning, Mining, Blacksmithing, Leatherworking, Alchemy, Tailoring, Engineering, **Cooking**
(2026-11-19), **Enchanting** (2026-11-20, rounds 184-238, page `docs/mockups/enchant.html`; its entries are at the end of this file). Left: **First Aid**; then revisit **Alchemy and Tailoring** with `wow-design-ideas`
(user, 2026-11-19). Optional revisits: the Mining and Leatherworking notes below.

- **Before any pitch: use the kit skill `wow-design-ideas`** (updated after Cooking: section 3b on satisfying motion, section
  8 on what made Cooking fast, the sound notes on "tinky" and "a lot going on").
- Enchanting's craft ring to avoid: **Motes + moon sparkle** (craft-compare `finalPick.Enchanting = 'F'`: motes draw a
  triangle and a star, then a moon-phase sparkle). So no motes drawing shapes, no moon.
- **How Cooking ran (17 rounds, 167-183; the user called it the most successful session):** pitch whole ideas and build only
  the picks (several pitches in a row when the user wants more); critique my own build against the gates before redesigning;
  when the user couldn't decide I recommended one with reasons; then look, motion (menus of named refinements), add-ons (each
  its own option), finale (the user's idea arranged on the formula), a cleanup pass on stills, sound (lead with one set).
- **Round 184 (2026-11-19, in progress):** Cooking's code moved to the old-rounds file (page 476 KB, then 513 KB with
  r184). Pitched A Blade glow, B Runed rod, C Dust to arcane glass, D Crystal spine, E Arcane tether, F Vellum scroll,
  G Runestone frame, H Ley line; the user picked B, C, F, G, built as `r184(K)` (`EN184`, profile `enb184`, page keys
  1-4) with sketched finales and placeholder sounds. The user liked C's dust idea (not its build) and F, wanted more ideas.
- **Round 185:** B and G moved to the old-rounds file. Pitched I Essence rolls the dust, J Dust through a stencil, K Dust
  runs the tablet, L Dust brush stroke; picked I, J, L, built as `EN184.I/J/L` beside C and F (keys 1-5: C, F, I, J, L).
  Page 514 KB. The user disliked all three (moved out). What they want: **dust as a material worked by something each
  skill-up, like Engineering's cogs and Cooking's slices, not a fill sliding right**; from F they liked the unrolling.
- **Round 186:** pitched M Rune seal on the scroll, N Essence merge, O Wand carving, P Shard grindstone; picked N and O,
  built as `EN184.N/O` (keys 3-4; C and F kept as 1-2). Page 515 KB. The user wanted a complete pivot (no dust).
- **Round 187:** C, F, N, O moved out. Pitched Q Sword in the stone, R Riffling tome, S Levitating bridge, T Animated broom,
  then U Animated armor, V Sword vs. dummy, W Golem and boulder; picked R, T, U, V, W, built as `EN184.R/T/U/V/W`
  (keys 1-5; helpers `pos187`, `floor187`). Page 512 KB. The user: "not really hitting", back to the vellum or dust.
- **Round 188:** round 187 moved out; C and F restored (keys 1-2). Built M Seal stamp (F's unrolling + a brass seal dipped
  in dust that slams onto the fresh vellum), C2 Dust to glass v2 (bigger pouch and rod, glass in chunks), F2 Vellum scroll
  v2 (bigger scroll, weighty roll, bold sigils) as `EN184.M/C2/F2` (keys 3-5; helpers `scroll188`, `roll188`,
  `front188`, `sigilsOn188`, `liftOff188`). Page 519 KB (near the cap: move unpicked options out first next round).
- **Round 189 (the user's idea):** runes written across a broadsword; at the finale the sword powers up with the complete
  enchantment. Built as `EN184.SW` (key 1; `blade189`, `hilt189`, `rod189`): the blade is the bar (hilt at the start, point
  at the recipe), an enchanting rod traces each rune; finale: runes ignite, edges glow, held glint at the point, power-up
  flash + shockwave + edge sparks + beam into the recipe, the enchant glow and a sheen stay on the blade. M kept as key 2;
  C, F, C2, F2 moved out. Page 505 KB. The user: go this direction, with structurally different builds.
- **Round 190:** M moved out. Built four more sword builds on shared helpers (`sword190` local sword, `fin190`,
  `runeB190`, `drawRune190`, `power190`): SB runes fly from a tome by the hilt, SC drawn from a scabbard (hilt pulled
  toward the recipe, the mouth's rune ring inscribes; finale: scabbard drops, the sword flips to point at the recipe),
  SD reforged from shards (ghost outline, a heap under the hilt, shards snap in with seam runes), SE a rune ring slides
  along the blade printing runes. Keys 1-5: SW, SB, SC, SD, SE. Page 515 KB.
- **Round 191: picked SE (the rune ring scan).** The user: like Cooking's ingredients, each finished sword gets its own
  element with its own finale: arcane (violet), fire (red-orange), lightning (light blue). Rounds 189-190 moved out; SE
  rebuilt as `se191(el)` with palettes `EL191` (`sword191`, `rune191`, `bolt191` smooth lightning arcs, `flames191`):
  arcane = beam; fire = edge flames build, the blade bursts into flame, a fireball arcs into the recipe, embers, it
  keeps burning; lightning = arcs crackle between runes, a flash, three arcs from along the blade into the recipe, arcs
  keep crawling. Keys 1-4: Arcane, Fire, Lightning, rotating (`elCur191`, a new element after each finale, never the
  same twice). Page 501 KB. The user: "pretty cool start"; next general improvements (look, cohesion, the skill-up's impact).
- **Round 192: SE v2** (`se192`, `sword192`, `band192`): a beveled sword (two-tone bevels, fuller, flared gold guard with an
  element gem, wrapped grip, pommel, a shadow); the enchanted stretch carries the element tint + a charged fuller line; the
  ring is a solid band with rune ticks. Each skill-up: charge (tightens, spins up, sparks drawn in), a hair of pull-back,
  a snap with a smear, an overshoot and clamp; the hit: freeze, squash, the rune burns in white, a shockwave ellipse, a
  spark spray, a jolt, a pulse back to the guard gem. Keys 1-4 v2 (Arcane, Fire, Lightning, rotating), 5 v1 rotating.
  Page 517 KB (near the cap). The user: impact good, but the design looked unchanged.
- **Round 193:** v1 moved out; `se192(el, style)` takes a look (`SWD193`, `BND193`): Dark runeblade (`swordDark193`:
  blackened steel, element lines along the edges behind the ring, angular iron guard, big gem) and Icon style
  (`swordIcon193`: thick dark outline, flat two-tone shading, bold highlight, chunky gold hilt; `stones193` rune stones
  orbit instead of a band). Keys 1-3 Dark, 4-6 Icon (Arcane, Fire, Lightning), 7 v2 Arcane. Page 514 KB.
- **Round 194: Dark runeblade picked; "heavily clean up the design"; work on Fire only for now (other elements later).**
  Style `clean` (`swordClean194`, `bandClean194`, knobs in `se192` keyed on `style === 'clean'`): slimmer crisp blade with a
  faceted point and one bevel line, no shadow blob, no tinted wash (thin element edge lines + crisp bright runes, no dark
  grooves or halos), a readable iron hilt (straight guard, socketed gem, banded grip, round pommel), a crisp ring with
  little bloom, calmer steady flames after the finale. Keys: 1 Clean Fire, 2 Dark Fire.
- **Round 195** (the user: "definitely going the right way"; wants ideas for the ring, animations and rune placement, and
  liked the Icon look's spinning stones). Cleanup moved sigils, vellum, dish, v2/Dark/Icon swords out (se192 now falls back
  to the clean sword and band). `se195(kind)` on the clean Fire sword (`fireFin195` shared fire payoff, `heat195`):
  A current band (`EN184.A` = Clf); B orbiting rune stones (`stones193`): the front stone breaks orbit and slams in as an
  inlaid rune in a square socket, an ember from the gem becomes a new stone; C revolver collar: indexes a rune face, slides,
  deposits it in an ember-gold cartouche; D branding clamp: jaws heat iron to white, clamp, brand a big rune (steam),
  it cools to ember. Keys 1-4. Page 517 KB.
- **Round 196:** the user kept A (the clean band) and asked for variations of it. B, C, D moved out. se192 gained hooks:
  `cln` (any style starting with "clean"), `PL195[style]` (rune y offset, scale, a `pre` draw), `LEAN195` (the snap's
  smear) and `CARRY195` (the next rune). A2 `bandTilt196` + an engraved script line with diamond stops; A3 `bandDouble196`
  + two staggered rune rows on the bevels; A4 `bandCarry196` (the next rune glows inside the band, handed over on the
  hit). `wrap196` sets names/descs. Keys 1-4: A, A2, A3, A4. Page 509 KB.
- **Round 197: A locked as the base** ("we can easily do add-ons"); add-ons per element, Fire first. Hook: se192 calls
  `window.ADD197(state)` at the end of its draw; `wrapAdd197(name, desc, fn)` on `BASE197 = se192('fire', 'clean')`.
  `ADDF197`: embers (trail + burst + sizzles, each skill-up), heat (white-hot bloom on the steel round the new rune +
  a warm afterglow, each skill-up), runeflame (a flame jets from the new rune and dances there until the next, each
  skill-up), wave (a wall of flame sweeps the blade as it fires, finale). Keys 1-4 add-ons, 5 plain A. Page 515 KB.
- **Round 198:** the user kept **Heat bloom**; finales wait until every element's add-ons are done (Fire first). Heat bloom
  fixed: the afterglow is a rounded glow wrapping the ring (it was a square that ended before it), and every hit in
  `S.hits` blooms and fades out fully over 1.6 s (se192's `hitT` stops at .6 and `o` moves on, which cut it short).
  New, each on Heat bloom (`both198`): `ringfire` (flame tongues round the band, flare on charge, burst on the hit),
  `trail` (flames along both edges behind the snap, burning down), `scorch` (a lasting soot halo + cooling rim per rune).
  Keys: 1 Heat bloom, 2 + Ring of fire, 3 + Fire trail, 4 + Scorch halo. Page 519 KB (near the cap).
- **Round 199:** the user's idea: the ring ripples slightly like a living flame (`bandFlame199`, amplitude `FLAMEAMP199`:
  a wavering outline, the top licking up in a flicker, red edge / orange body / pale core, the odd ember; style `cleanF`,
  `BASE199`, `flame199(name, desc, amp)` with Heat bloom). The user also saw a square edge while the ring moves: it was
  the clean sword's glowing edge lines ending flat at the ring (hidden by the ring's glow at rest); they now fade out over
  their last 18 px. Unpicked round-197 add-ons moved out. Keys: 1 subtle (.7), 2 stronger (1.4), 3 current ring, 4-6
  Heat bloom + Ring of fire / Fire trail / Scorch halo. Page 519 KB.
- **Round 200: Fire locked so far = the subtle living-flame ring (amp .7) + Heat bloom** (Ring of fire, Fire trail,
  Scorch halo not picked). The user wants add-ons for the skill-up hit: `hits200` (per hit in `S.hits`), `ADDF197`
  fireWave (a flaming shockwave ellipse), flare (a fan of flame tongues round a white core), fountain (a dense spray of
  molten sparks), flash (a white-hot flash, the blade catches the light, warm firelight flares round the sword);
  `hit200` wraps them on the locked base. Keys 1-4, 5 the base alone.
- **Round 201: Fire LOCKED** = the subtle living-flame ring (`bandFlame199`, amp .7) + Heat bloom + Fire shockwave (K1) +
  Flame flare (K2): `EN184.FIRE`. Unpicked code moved out (PL195 kept as `{}`, `LEAN195`/`CARRY195` still declared).
  **Lightning, the same way:** base = storm ring (`bandStorm201`: fast shimmer, flicker, little arcs jumping off; style
  `cleanS`) + Charge glow (`ADDF197.charge`, blue-white bloom + crackle, the Heat bloom counterpart); hit add-ons arcBurst
  (arcs to bare steel and the last runes), chain (rune to rune back to the gem), staticWave (a ring of short arcs); each
  skill-up crawl (arcs along the edges for a second). `storm201` wraps them. Keys 1 base, 2-5 add-ons, 6 Fire locked.
  Page 521 KB. Then Arcane the same way; finales after all three elements' add-ons.
- **Round 202: Lightning kept** = storm ring + Charge glow + Arc burst (S1) + Chain to the gem (S2) + Spark crawl (S4).
  The user: improve the electricity on the ring and the arc burst. `bolt202` (irregular bends on a smooth path, tapered,
  forks, strikes in ~40 ms via `grow`, flickers and re-strikes, glow/body/white core); `bandStorm202` (shimmering band,
  arcs hugging its surface, flaring hot spots, branching discharges kept below the header); arcBurst re-strikes three
  times with target flashes; chain and crawl use bolt202. `BASE202`, `zap202(name, desc, ZAP202)`; old sparks kept as
  `EN184.Z0` (`OLD202`). Keys 1 normal, 2 intense, 3 old, 4 Fire locked. Leatherworking r96/r97 + home184 moved to the
  old-rounds file for room. Page 522 KB.
- **Round 203: Lightning LOCKED** = Z1 (`EN184.STORM` = `zap202(..., 1)`): storm ring (`bandStorm202`) + Charge glow +
  Arc burst + Chain to the gem + Spark crawl, `bolt202` at normal strength. Replaced Lightning code and the old
  Leatherworking helpers (tok90..FIN96; ts95 kept) moved out. **Arcane, the same way:** base = mana-weave ring
  (`bandWeave203`: two violet strands twisting round each other, breathing, star glints running round; style `cleanA`)
  + Arcane surge (`ADDF197.surge`: violet-white bloom + a twinkling star glint on the new rune). Hit add-ons ripple
  (three rings out), glints (a burst of spinning star glints), echo (a ghost of the rune lifts and grows), stream (mana
  flows down the fuller into the gem); each skill-up runeWave (a shimmer runs back along the runes). `arc203` wraps them.
  Keys 1 base, 2-6 add-ons. Page 519 KB. After Arcane: finales for all three elements.
- **Round 204: Arcane kept** = mana-weave ring + Arcane surge + Rune echo (R3) + Mana stream (R4) (`kept204`). The user
  asked for another round, not counterparts of the other elements: blink (the band vanishes mid-snap, an afterimage, it
  reappears in a flash; `BLINK204` scales the band via style `cleanA2`), missiles (three arcane missiles fly from the
  gem into the band while it charges), prism (the new rune splits into rose/ice/violet copies and recombines), trail
  (star glints along the snap's path). `arc204(name, desc, fn, blink)`, `BASE204`. Keys 1 kept, 2-5 add-ons.
  **Page 523 KB: at the cap; move unpicked code out before the next round.**
- **Round 205: Arcane LOCKED** = mana-weave ring + Arcane surge + Rune echo + Mana stream + Arcane missiles (Q2) +
  Prismatic split (Q3). `LOCK205[el]` holds each element's locked add-ons (Fire: heat, fireWave, flare; Lightning:
  charge, arcBurst, chain, crawl; Arcane: surge, echo, stream, missiles, prism); `BASES205` the locked bases. **Finales**
  (`FIN205`, `fin205(el, name, desc, fn)`; se192 switches `NOPAY205` (no old payoff) and `NOFL205` (no old build-up
  flames)): Fire molten (heat crawls out, runes melt into a molten line, white held beat, a ring of flame + fireball,
  cools) and engulf (the user's "bursts into flame": flames creep along, sink to embers, the whole sword bursts, a stream
  of fire into the recipe, settles); Lightning sky (arcs build, dark held beat, a big branching bolt from above onto the
  point, discharge into the recipe) and ball (laps guard to point faster, the band collapses into a ball, it shoots into
  the recipe and bursts); Arcane barrage (missiles stream faster, rune ghosts lift in rose/ice/violet, collapse into the
  point, beam + ripples) and well (mana streams into the gem, an orb swells, a wave down the blade, a beam). Keys 1-6.
  To fit, the page's full-line comments were stripped (archived in the old-rounds file) and unpicked add-ons moved out.
  **Page 524,052 bytes, 236 under the cap: anything new needs code moved out first.**
- **Round 206:** the user: the finales aren't dramatic enough; Fire first. Keep Molten core's heating; a new payoff from
  the user's reference image (a sword thrust like a spear, fire tearing backward off the blade in a big billowing plume,
  white core to yellow, orange, red, smoke, embers streaking back). `FIN205.spear(big)`: Molten core's build-up and held
  beat, then the whole scene lunges 24 px (`THX205`, a new offset in se192) so the point pierces the recipe, a solid
  widening fire cone + billowing flame clouds + ember streaks behind the hilt (`plume206`), then it eases back, the plume
  breaks up, the steel cools. Lightning and Arcane finales (sky, ball, barrage, well) moved to the old-rounds file for
  room; redo them after Fire. Keys 1 spear, 2 bigger plume, 3 Molten core. Page 520 KB.
- **Round 207: Fire finale LOCKED = Spear thrust, bigger plume (`EN184.SPB`).** se192's old payoff block, stones193, SP
  and FM moved out. Lightning finales (`FIN205.storm`, `FIN205.over`; `dark207` a soft elliptical darkening/flash):
  Storm call (the module darkens, distant bolts behind, arcs race between runes; held dark beat with one spark at the
  point; three branching bolts strike the guard, blade and point with a flash; arcs discharge into the recipe) and
  Overcharge (the blade glows, arcs lash out in all directions; held beat as they're pulled into the point; one massive
  branching discharge plus three arcs from along the blade into the recipe, two shockwave rings, arcs burst round the
  recipe). Keys 1 Storm call, 2 Overcharge, 3 Fire locked. Page 521 KB.
- **Round 208:** the user asked for more Lightning finale ideas; built all four picks: rail (runes charge like capacitors,
  a white sphere swells at the point, a straight beam through the recipe with two arcs along it), tspear (arcs coil round
  the blade, it lunges via `THX205` with a forked bolt leading and a shredded wake of arcs), chainR (an arc hops rune to
  rune, growing; the last hop arcs up and over into the recipe and branches down to the ground), tesla (Jacob's-ladder
  rungs climb the blade; a big arc whips up and over into the recipe). Keys 1-6: Storm call, Overcharge, Railgun,
  Thunder spear, Chain reaction, Tesla coil. For room, the locked Fire finale code (molten, plume206, spear206, SPB) and
  the unused FIRE/STORM option lines moved to the old-rounds file (rebuild Fire's finale from there). Page 522 KB.
  Lesson: the point sits ~14 px from the recipe, so any payoff "from the point" must arc up and over or start along the
  blade, or it doesn't read.
- **Round 209:** the user: none of the six read as dramatic; "2 new big and bold ideas, much more dramatic". The strip-sized
  finales moved out. Both new ones break far out of the bar (se192 gained `THY205` for a vertical shake; `shake209`,
  `veil209` soft elliptical darkening/flash, `eblade209` an energy blade, `big209` wrapper): lblade (the area darkens, a
  150 px crackling energy blade grows from the point and rises steeply, hums, then slashes down through the recipe in a
  giant arc with afterimages, a white flash, a hard shake, sparks; it retracts) and thunder (a wide dark storm with
  distant bolts flashing in it; a dark held beat; a massive branching bolt slams the point from far above, the whole
  module flashes white, a 230 px shockwave dome of arcs, hard shake, sparks rain). Keys 1-2. Page 516 KB.
  Lesson: the phone/pane screen is narrow (~500 px): big effects must go up or around, not far to the right.
- **Round 210: Thunderstrike picked.** The user: a circular explosion instead of the arc, and a godzilla-ray power-up
  ("whum.... whum..... whumwhumwhum"). `FB184`/`FP184` are now `let` and r184's draw sets them per option (`Z.fb`, `Z.fp`,
  default 1.3/1.65); Thunderstrike v2 (`FIN205.thunder2`, `EN184.LX3`) uses fb 2.4, fp 2.75, finAt 3.0. Pulses `PUL210`
  (13 whums, 0.65 s apart slowing to 0.03 s), each a wave of light down the blade, a pulse ring at the point, the blade
  and point brighter, a small shake; a held beat (FP-.2) with arcs sucked into the point; then the bolt from above, a
  white core, three full expanding rings, 14 radial arcs, sparks in every direction, a hard shake. Sound `whum210` (a low
  sine whum rising in pitch, louder each time; a deep boom + crack). Keys 1 v2, 2 v1. Page 521 KB.
- **Round 211:** the user likes v2; fixes: the power-up waves looked "square-y" (a gradient rectangle with a hard
  front) and are now soft oval glows; the blade wash is a gradient guard→point; the explosion was laggy at the end:
  radial arcs 14 → 9 without branches, sparks 70 → 34, ring blur only on the first ring, the second sky bolt without
  branches (worst explosion frame ~6 ms in the pane).
- **Round 212:** the user: improve the final explosion. Replaced the white dot, thin rings and straight radial arcs with:
  a plasma fireball (white → ice blue, swells in .16 s and fades), two thick soft shockwave bands (radial gradients,
  230 and 170 px), arcs crawling along the first band's edge as it grows, 14 light streaks fading toward their tips, and
  22 twinkling static stars that linger. Gradients only, no shadow blur (worst frame ~5 ms). Old explosion in the
  old-rounds file.
- **Round 213:** the user: the sparks around and before the explosion need work. Power-up: energy streaks spiral into
  the point (4 → 18 as the charge builds, gradient-tailed). Held beat: six steady tendrils reach in from round the point
  (rate 12, no per-frame reroll). Explosion: the gravity-falling dots became 30 bright streaks that burst outward and slow
  to a stop (drag, gradient tails). Lightning blade (LX1) and Thunderstrike v1 (LX2) moved out for room (page was over the
  cap); the page shows only `LX3`. Worst frame ~5 ms (warm). Page 520 KB.
- **Round 214:** the user meant the bolt flash right before the shockwave and the arcs during/after it (re-rolled
  scribbles). Rebuilt like real lightning: `strike214` a fixed channel (`chan214`, smoothed, never re-rolled) with three
  fixed branches: a thin leader crawls down in the last .1 s of the held beat, then the return stroke flashes and
  re-strikes on the same path (`FLK214` flicker) and fades by .5 s; `ringArcs214` arcs that follow the shockwave curve,
  holding shape and flickering. The user likes Zinogre-style sparks (a style cue only): `pops214`, 26 bright points that
  flash and snap into a tiny crackling burst around the blast over 1.2 s (replacing the twinkling stars). Whirl-ins
  slowed (speed .9 + .7c, at most 13). Worst frame ~4.5 ms. Page 523 KB.
- **Round 215:** the user: the lightning arcs still look "too rectangular" (and likes the end sparks). Guess: every arc's
  glow was one wide, flat, hard-edged translucent stroke round the core, which reads as a rectangular band. `bolt202` and
  `drawChan214` now draw a soft falloff (three wide strokes at low alpha, then the body and a thin core), no shadow blur.
  Added a **speed control** (Normal, ¼, very slow, Pause; `window.SLOWMO` scales `frame`'s dt) under the moment buttons
  so the user can freeze the fast moments and point at them.
- **Round 216:** with the speed control the user caught it: (1) the arcs round the point in the held beat (short
  squiggles starting/stopping abruptly) and (2) the distant storm bolts, which start and end mid-air ("clipped within an
  invisible square window"). (1) `curl215`: six tendrils curl inward along a spiral into the point, each fading from
  nothing at its outer end to bright at the point, slight jitter, flicker. (2) the storm bolts are gone; the storm shows
  as sheet lightning (soft flashes lighting patches of the dark, flicker pattern). The strike from above stays. LX3's
  desc shortened to fit: page 524,246 bytes, 42 under the cap (move code out before adding anything).
  Lesson: an effect that ends mid-air with a hard tip reads as clipped; fade ends or start them off-screen.
- **Round 217:** the user also meant the arcs riding the shockwave round the final sparks; wants "wispy remainder sparks".
  `ringArcs214` removed; `wisps216`: 14 wisps drift out and up after the blast, each a bright head with a softly curving
  tail fading to nothing, over ~1.1 s. Spark pops kept. Unused option lines (L1, K1, K2, Z1, R0) moved out for room.
  Page 523 KB.
- **Round 218:** the user's screenshot showed the culprit after the explosion: the spark pops' crackle lines (5 curved
  lines up to ~20 px, spider-leg-like). `pops214` redesigned: a bright point blooming into a soft glow, with 4 tiny flecks
  (≤12 px, gradient tails) flicking outward, over .35 s; no long lines. Old version in the old-rounds file.
- **Lightning finale LOCKED (2026-11-19) = Thunderstrike v2, `EN184.LX3`** (`FIN205.thunder2`, fb 2.4 / fp 2.75 / finAt 3.0):
  sheet-lightning storm; whum power-up (`PUL210`, soft oval waves down the blade, point pulses, energy streaks spiralling
  in); held beat with `curl215` tendrils curling into the point and the leader descending; `strike214` fixed-path strike
  with re-strikes; plasma fireball, two soft shockwave bands, light streaks, outward spark streaks, `pops214` soft pops,
  `wisps216` drifting wisps; `whum210` sound. **Next: the Arcane finale**, big and bold from the start (the lessons
  below), then the rotating whole (Fire / Lightning / Arcane, a new element after each finale) and the sound pass.
  Lessons from Fire and Lightning finales: strip-sized effects never read as dramatic; go far out of the bar (up and
  around, the screen is narrow); nothing may end mid-air with a hard tip; arcs re-rolled every frame look like scribbles,
  hold a shape and flicker instead; glow must fade softly, never a flat hard-edged band; give the user the Speed row to
  point at fast moments.
- **Round 219: Arcane finales**, big from the start (the Lightning finale code is parked in the old-rounds file like
  Fire's; `smooth214`, `chan214`, `drawChan214`, `veil209`, `shake209` stay). `bigA219(name, desc, fn, fb, fp, snd)`.
  `rift` (Reality rift: darkness, a violet tear above the point opening with six pulses, flecks; held: it gapes with
  rays; a torrent of light down onto the point, a nova of soft bands + a glyph ring; the rift snaps shut), `nova` (runes
  lift off and orbit the sword faster with afterimages; held: frozen, tinted violet; they slam back, a nova of two glyph
  rings + bands + a pink-white flash), `shatter` (Shattered time: the page really slows, `window.WARP` scales frame's dt,
  r184 resets it each frame; colour drains to violet via a source-atop tint; held: cracks race out; then a snapshot of
  the frozen frame shatters into 12 panes flying out, time snaps back). Sounds `sndA219`. Keys 1-3. Page 522 KB.
- **Round 220:** the user: Arcane nova "pretty cool", wants more drama; Reality rift "not put together" (dropped; rift and
  shatter moved out). Built the user's picks: `nova2` Nova, amplified (`EN184.AN2`, fb 2.2/fp 2.55: the runes spread into a
  huge spinning glyph circle with two soft rings and afterimages, the sword rising into it via `THY205`; held: it locks
  and blazes; three cascading novas with glyph rings, bands, a violet-white flash, hard shakes) and `starfall`
  (`EN184.AST`: 26 falling stars, accelerating, each lighting its rune; held: a huge star gathers above the point with
  turning rays; it crashes down: flash, bands, a crater ring, a spray of star particles). `softRing220`, sounds `snd220`
  (gentle pentatonic tinks per star). Glyph rings and orbit runes draw without shadow blur (perf). Keys 1 Nova amplified,
  2 Starfall, 3 Arcane nova. Page 523 KB.
- **Arcane finale LOCKED (2026-11-19) = Starfall (`EN184.AST`, `FIN205.starfall`, fb 2 / fp 2.4).** All three elements are
  now locked (ring, add-ons, finale). **Next: the rotating whole** (one option: Fire / Lightning / Arcane, a new element
  after each finale, never the same twice) **and the sound pass.** The page can't hold all three finales at once (cap
  524,288; Fire's and Lightning's finale code are parked in the old-rounds file): make a dedicated Enchanting page
  (`docs/mockups/enchant.html`: a copy of skillup-p2.html with the other professions' old rounds cut, keeping
  barModule and its helpers) and assemble Fire SPB + Lightning LX3 + Arcane AST there.
- **Round 221: the whole, on its own page `docs/mockups/enchant.html`** (353 KB). Built from skillup-p2.html by a pruning
  script (scratchpad `prune.ps1`: lines 250 to `PROF.Enchanting` are split into top-level statements by bracket depth,
  and only definitions reachable from the rest are kept; the other professions' FAM/setTimeout lines are dropped), then
  the parked Fire finale (molten, plume206, spear206, SPB) and Lightning finale (PUL210 … LX3) pasted back from the
  old-rounds file. `ROTFAM221`: Rotating (a new element after each finale, never the same twice, `rotI221`), plus Fire,
  Lightning, Arcane alone. Opens on "Reaching the next unlock" with Loop on. Checked: all moments/gaps, six finales in a
  row rotated Fire, Lightning, Arcane, Fire, Arcane, Fire; warm frames under 4 ms. skillup-p2.html stays as the round
  history (other professions' done looks). **Next: the sound pass** for the whole (each skill-up's sounds per element,
  the finales; the sound-fatigue rules).
- **Round 222: sound pass v1** (enchant.html): `HIT222[el](v, n)` two sounds a skill-up: a warm low thump (104-118 Hz) +
  the element's texture (Fire a soft lowpass crackle, Lightning a short muffled bandpass zap, Arcane nothing extra), then
  a scale note (`PENT42`, folded into one octave) as the rune settles (Fire triangle at 196, Lightning two detuned sines
  at 220, Arcane a sine at 262 + a faint fifth), stepping down via `fat45`. `snd222(el)` on SPB/LX3/AST. Finales: Fire
  three rising roars, held silent, boom + whoosh (`FINSND222.fire`); Lightning keeps `whum210`; Arcane soft low triangle
  chimes on every other star, held silent, boom + a low chord (`FINSND222.arcane`). "Hear a skill-up" row (Fire,
  Lightning, Arcane). Checked silently (no errors, no negative offsets); not listened to.
- **Round 223:** the user: the Lightning and Arcane finales sounded better before. Lightning's finale sound (`whum210`)
  never changed; only its skill-up hit did, so `EN184.LX3.snd = BASE202.snd` again (se192's: a soft hum while charging, a
  wooden knock, a second hum a step up). Arcane's finale back to `snd220('star')` (a chime on every star climbing the
  pentatonic scale, boom + the higher closing chord); Arcane's skill-up keeps `snd222('arcane')`. Fire keeps the new set.
  The Lightning Hear button plays the restored sound.
- **Round 224:** the user: the page shows the three locked element families; 2-3 sound design families for skill-ups and
  finales (finales dramatic; skill-ups impactful but lowkey, in line with the crafting animation). Options 1 Fire, 2
  Lightning, 3 Arcane, 4 Rotating. `SFAM224` with a Sound family row (`SF224`): A Deep impact (low punchy thump + a
  whisper of the element + a settling note; finale: low tones rising per beat, silent held beat, sub boom + low chord),
  B Resonant (one struck ringing low note per skill-up coloured per element; finale: a drone building a tone per beat,
  silence, a ringing chord bloom over a boom), C Elemental (Fire whoomph + faint crackles, Lightning low zap, Arcane
  shimmer-in + low glass ping; finales Fire roars / Lightning whums / Arcane star chimes). Build beats per element
  (`BEATS224`: Fire 0/.45/.9, Lightning the whum times, Arcane every other star). `sfSnd224`/`sfFin224` on SPB/LX3/AST;
  Hear buttons play the current family. Checked silently (no errors, no negative offsets).
- **Round 225:** the user: A/B/C not liked; Elemental is the way; Resonant suits Arcane's charging finale (Starfall);
  "a little too safe", but skill-ups must stay in line with the crafting animation; and since the step-down (`fat45`:
  1, 1, .85, .7, .55, .5) quiets repeats, there's room for some drama. `SFAM224.D` Elemental, bolder (default): Fire
  80 Hz body + a big lowpass whoomph + 6 scattered crackles (`crackle225`) + a settle note; Lightning 98 Hz body + a zap
  + a snap + a short detuned buzz + a settle pair; Arcane a shimmer-in, a low whoom, a ringing glass note (`ring224`).
  An accent layer only on loud hits (`acc(v)`: full at v=1, gone at v≤.6): Fire a short rising whoosh into the hit,
  Lightning a rolling rumble, Arcane a high shimmer tail. Finales: Fire heavier roars with a low tone stepping up +
  crackles, silent held, sub boom + long whoosh + crackling + rumble tail; Lightning louder whums into a thunderclap
  (crack + snap + sub + a long rolling rumble); Arcane the Resonant beat drone per star + the Resonant bloom + a sub +
  a shimmer tail. A, B, C stay to compare. Checked silently.
- **Round 228:** the user: D was "just louder"; wanted new sounds with Elemental as the reference. New synth helpers
  (`nz228` noise with a moving filter cutoff, `osc228` oscillator through a moving lowpass, `fm228` FM with a decaying
  index, `grains228` crackle grains; pitch never sweeps). Families: **E Material** (Fire a torch breath bright→dark +
  wood crackle; Lightning an arc-welder sputter of grains over a thump; Arcane rubbed glass swelling into an FM glass
  ping; finales: breaths into a torch roar / FM hum pulses into a thunder crack + long rumble / a glass tone ringing per
  star into a glass-bell bloom), **F Spellcraft** (Fire an FM growl flare; Lightning a ring-mod zap; Arcane a bell
  swelling in from a filtered rush; finales: growls stacking a step per beat / FM hum pulses into a zap cluster /
  FM bells per star into a bell-chord bloom), **G Cinematic** (every hit a whoosh-in + sub/punch impact + the
  element; finales: sawtooth braams whose filter opens per beat, silent held, a massive impact + braam chord + the
  element's tail; Arcane uses the Resonant beats/bloom). Arcane's finale charge rings per star in every family (the
  user liked Resonant there). A, B, D removed; row shows C (reference), E, F, G; default E. Long sessions (user,
  2026-11-20): the step-down is the fatigue protection; in the addon step to a ~40% floor by ~10 and reset after a
  ~10 s pause. Checked silently.
- **Round 229: Lightning sound first.** The user: likes a crackling electricity sound with some depth on the skill-up;
  no super-loud finales (Fire's and the "snap" explosion: "a stick being snapped, not an explosion"). `crk229` a real
  crackle (sparse random pops of varying size in one buffer, bandpassed ~1.1-1.3 kHz, lowpassed 3.2 kHz; shapes decay /
  swell / even), `hum229` a low electric hum (detuned pair + 2nd/3rd harmonics). `LV229` variants with a row and
  Hear skill-up / Hear finale end buttons (`LSEL229`): 1 Live wire (crackle burst over a 60 Hz hum + thump; pay: soft
  45 Hz boom, rolling rumble, fading crackle), 2 Arc (crackle swelling in as the band charges, an FM buzz hum on the
  hit; pay: a crackle surge over a deep FM hum and a low boom), 3 Static discharge (a tight crackle + a sparse sizzle
  tail over a sub thump; pay: boom + rumble + lingering crackle pops). Finale build for all: the whums with crackle
  thickening from the 3rd whum; no sharp crack anywhere. Measured offline (peak / loudest 50 ms): hits ~.03 / .01 vs
  the old hit .018 / .009; pays .05-.07 / .02-.03 vs the old explosion .065 / .033. The page opens on Lightning.
- **Round 230:** the user: not into round 229; clean the page up (easy settings, reads well on mobile and PC); start
  Lightning sound from scratch via `wow-design-ideas`; no sound families; only Lightning on the page (my phone-speaker
  theory was wrong: it's taste). enchant.html panel rebuilt: "Enchanting · Lightning", Moment (segmented), Sound &
  playback (Sound, Loop, the Lightning sound row, Hear buttons, Speed, Phone boost), the description; at ≤760 px the
  panel becomes a bottom sheet under the scene with bigger buttons. Only Lightning in FAM; old family rows hidden.
  Pitched four directions, the user picked all: `LV230` (`hit(t, v, n)`, optional `pre`, `build(t, i, c)` per whum,
  `pay(t)`): 1 Tesla coil (detuned sawtooth buzz through a closing filter + dense crackle; finale buzz opening per whum
  into a roaring arc), 2 Pocket storm (a tiny thunder roll + crackle edge; finale rolling thunder closer per whum into a
  deep crash, no sharp transient), 3 Plasma charge (an FM charging hum into an FM thrum + crackle; finale FM charge
  stepping up per whum into a deep plasma blast), 4 Electric sizzle (a hot sizzle + crackle + a low inharmonic FM
  metal ring; finale sizzle swelling into a burst with a ringing metal chord). Hear "Skill-up" / "Whole finale".
  Measured: hits at the old hit's level, payoffs under the old explosion.
- **Round 231:** the user: crackle should be an accent, not the front; Pocket storm sounded like a drum (a low sine thump
  + a short low noise roll reads as a drum). Remade `LV230` (Pocket storm and Electric sizzle replaced): a tone leads,
  crackle faint and late (~.01, after .15-.3 s), no low thumps. 1 Tesla coil (detuned saw buzz with an octave layer
  through a closing filter), 2 Plasma charge (FM charge swell into an FM thrum), 3 Power-up (new: a two-step filtered
  saw "vmm–VMM"; finale a power-up step per whum into an opening saw chord), 4 Charged metal (a low inharmonic FM ring
  + a breath of air; finale rings stacking per whum into a ringing chord + whoosh). Measured loudest 50 ms: hits
  .007-.009 (old hit .009), payoffs .020-.025 (old explosion .032).
- **Round 232:** the user likes the **Power-up skill-up** and wants a slight crackle behind it matching the arcs on the
  hit; no finale landed; the finale should sound like a storm. Lesson (user): **don't match the finale to the
  skill-up's timbre**; design the finale as its own sound. `SKILL232`: Power-up + three soft crackles at 0/.12/.24 s
  (the arc burst's strikes). Storm finales `LFIN232` (events per beat on the build, a silent hush, a payoff):
  G Gathering storm (wind `gust232` rising, distant rolls `roll232` closer each time, hush, `thunder232`: five ripping
  lowpassed bursts over .2 s + a long rolling rumble + a slow-attack sub, no fast thump), W Storm with the whums (early
  whums low rolling swells, the fast late ones soft crackle), D Downpour (`rain232` building + wind + rolls; thunder,
  rain lingering). New row (the old sound row hidden): Hear skill-up, finale picker, Hear the finale. Measured: skill-up
  .007, builds .006-.007, thunder .022-.023 (old explosion .032).
- **Round 233:** the user picked **Storm with the whums** (likes the whums and the explosion); didn't like the wind
  bed ("gathering cloud/rain" hiss); the whole finale was a little too loud next to the skill-ups. W now has no wind;
  rolls and late crackle x.7, `thunder232(t, .68)`; default LF232 = 'W'. Measured loudest 50 ms: skill-up .0068,
  build .0046, thunder .0163 (was .023).
- **Lightning sound LOCKED (2026-11-20):** skill-up `SKILL232` (Power-up: a two-step filtered saw "vmm–VMM" + three soft
  crackles on the arc strikes); finale **Storm with the whums** (`LFIN232.W`: early whums low rolling swells, late ones
  soft crackle, no wind, a silent hush, `thunder232(t, .68)` ripping crack + rolling rumble + slow-attack sub).
  **Sound lessons (Lightning, apply to Fire and Arcane):** a tone leads the skill-up; crackle/texture is a faint accent,
  never the front; no fast low thumps (low sine + short low noise = a drum); **design the finale as its own sound, not a
  bigger skill-up**; the user loves the whums; keep the finale only ~2.4x a skill-up's loudest 50 ms; measure offline
  against the old sounds. **Next: Fire sound** (same method), then Arcane.
- **(done)** `skillup-p2.html` was at 523.5 KB of the 524,288-byte cap. Before Enchanting's first round move Cooking's
  code to `skillup-p2-old-rounds.js` (everything from the `PROF.Cooking` line to the end of round 183, keeping only shared
  helpers the new round reuses), check the page still loads (`typeof FAM`), and switch the page to Enchanting in the round's
  code (see how `r167` sets `profName`). Cooking's locked whole stays recoverable from the old-rounds file and git.

## How to run a profession (written before Engineering)

1. **Brainstorm first, whole stories, the bar is an object** (barModule mode `X`). Pitch 6-8 one-liners via
   AskUserQuestion (multi-select), build only the picks. Alchemy took 20 rounds of tweaks before the bar became an
   object; Tailoring went brainstorm → base (5) → finales for the two favorites → add-ons → sound in 6 rounds (118-123).
   Do it that way: when the user can't decide between bases, show a finale for each.
2. Steps, one at a time: **base → (finale) → add-ons → sound**, each locked before the next. Keep the current pick as A
   when iterating; options must differ in the whole scene (bar, action, payoff), not one element (memory "Clearly
   different options"). When the user says start clean, bring new ideas. Keep it simple: one bar, one action, one payoff.
3. **Engineering's craft ring to avoid:** *Wrench, 3 turns* (the wrench's ring end round a hex bolt, the handle swings,
   ratchet ticks; boing + puff). So no wrench, no ratchet, no boing. Gears, bolts as parts, sparks, steam are fine.
4. **Bar scale:** the bar runs from the last unlock to the next recipe (step 1/gap; the gap switch shows 5/15/50 points:
   `GAP104`); an object bar is N objects, N = gap capped at 15, each filling over gap/N points (`g111`). Make a profile
   like `tlb118(g)` (span, recipe unlocks + icons) and rebuild `S` in the draw (see `r122`). The finale plays when it
   fills (`finAt` + `ts95()`); a rank-up celebration is a later item (plan.md 1.4.0 order, 2b).
5. **Lessons** (Leatherworking, Alchemy, Tailoring): use the bar as a frame or stage; it must feel like the profession;
   simple shapes and real icons (emoji via `emo98`) over drawn objects; the effect follows the material; no zig-zags;
   name options by their page letter and confirm a letter that names another option; sounds soft from the start; no
   plucked timbre for Tailoring-like threads.
6. **Page** (as of round 158): ~521 KB of the 524,288-byte cap; old code goes to `docs/mockups/skillup-p2-old-rounds.js` (check each moved block is balanced, and that the page still loads). Before Engineering’s first round move Tailoring’s unused code out (keep
   `r122('A')` and what it uses: `SET122.A`, `clothes121`, `line121`, `FN120.A1`, `posts120`, `line120`, `tlb118`,
   `WEAR118`, `CLR118`, `emo98`) and Alchemy's done `r117('C')` with its helpers. Checking: freeze + step time
   (`shG`), close the tab after a freeze (navigating does not reload).

**Quality bar (user, 2026-11-18):** uniqueness and fidelity dropped after the first four (Herbalism, Fishing,
Mining, Blacksmithing); too many "items on a shelf" (a row of N objects). Every base must **work with the bar**: name
what the fill is made of, what happens at its front on a skill-up, and how the scene reacts beyond the frame; pitch
the finale with it (the whole story). Fewer options built richer beats eight thin ones. Compare each round against the
first four and the craft rings, not against the last profession.

**Mining revisit note (user, 2026-11-18):** round 128 D Sapper’s rail cart also reads as Mining and the user likes it: consider a rail line + ore cart lurching forward for Mining later. Round 127 E Demolition front is close to Mining's animation; add its elements to the Mining skill-up later (scorched char fill with embers near the front, a red dynamite bundle that blows with flash/fireball/shockwave/debris, then a fresh bundle drops in). The user may also revisit Leatherworking, Alchemy and Tailoring later (quality bar above). **Decided (the user, 2026-12-02): 1.4.0 ships the locked blasting scene; the cart revisit is a 1.4.1 item** (docs/plan.md roadmap).

Next: First Aid; then revisit Alchemy and Tailoring (one at a time).

## Done

- **Header and bar (all):** the 1.3-style header (no backing, the game's text shadow) and bar (dark track, thin gold
  border, notches, the next unlock's icon at the end, "N to X" under it). Each profession uses the bar as a frame:
  parts may reach outside it. Finales per profession. Option buttons show letters only.
- **Herbalism:** the Vine breaking out of a slim 6 px bar. Finale: Sickle sweep. Sound: Thumb piano.
- **Fishing:** a water bar, the reel at the start, the bobber at the front; add-on the swell. Finale: a big fish surfs
  a swell into the icon. Sound: Water drops (Fishing's built-in strike muted).
- **Skinning:** the cut + a stroke, + Fur flies. Finale: the reticle locks on the icon, fast chops drop the hide away
  notch by notch, the reticle tightens and turns 90° in steps. Sound: its original sounds + the step-down.
- **Mining:** the Blast (a dug channel, a charge at the front each skill-up). Finale: every blast throws ore into the
  icon. Sound: thump + pebbles, clinks.
- **Blacksmithing (2026-11-16):** an open-top magma bar (gradient depth bands) with a small anvil left of it; swamp
  bubbles at the head; each skill-up the anvil flings sparks into the magma (clank). Finale: molten beads rise and are
  struck to iron, a crate, a peon runs off with it. Finale sound: Scurry. No booms, chimes or dings.
- **Leatherworking (2026-11-17):**
  - Bar: **Pegged out** exactly as on Skinning (`VAR21.Skinning.B`), counted to the next recipe (`LWB92`).
  - Each skill-up: the hide pulls taut to the new front; then a bright swing streak + white impact ring sets the top
    peg, then the bottom one (pegs appear on the hit; `window.PEGAT94` = .42); then the loose excess drops away as
    tumbling scraps (`LW94.C` + `ADD93.D`).
  - Finale **One sweep**: .8 s after the bar fills the hide rolls up from the start while a strike knocks out each peg
    pair just ahead of the roll; the roll hops into the recipe icon as one big streak lands on it (`FIN96.B`).
  - Sound **Wooden mallet + creak** (`SET97.C`): a gentle leather creak as the hide pulls; a soft mallet knock per peg
    (varied notes, the bottom a step lower); a faint rustle for the scraps; finale knocks climb the scale, a low knock
    on the icon, a soft two-note mallet close (replaces the default chime). Through the `window.SND97` hooks.
  - The locked whole: `r97('C')`.
- **Alchemy (2026-11-17, rounds 98-117):**
  - Bar: **a bench of bottles** (mode `X`, no track): a workbench with faint bottle outlines; each point the next bottle
    (a herb's color, a gold seal) drops onto the bench with a little bounce and dust; a long gap fills each bottle over a
    few points (`bench113`, `g111`).
  - Each skill-up add-on: **neighbor clink**: the landing bottle bumps its neighbor, which wobbles (`AO115.B`).
  - Finale **Fizz, pop, spray** (the user's idea): every bottle fizzes and shakes harder, the seals pop left to right in
    one rising "trrrink", each sprays up like a shaken soda can, the levels drop; then the potion **rains back down** onto
    the bench in splashing drops (`chain114('B')` + `AO115.B.fin`). Seals, not corks (the ring owns the cork pop).
  - Sound **Bubbly** (`SET117.C`): a soft thunk + a rising bubble blip per bottle, a tiny plink for the clink; finale:
    slow bubble blips (fizz), soft rising "bloop" pops up the scale, a gentle spray, a few plips of rain, a bubbly
    three-note close (via `window.SND97.pay`).
  - The locked whole: `r117('C')`.
- **Tailoring (2026-11-18, rounds 118-123):**
  - Bar: **a clothesline** (mode `X`): two wooden posts and a gently sagging line; each point the next garment (real
    icons: shirt, socks, scarf, gloves…) flies up, two pegs clip it, it swings and settles and sways with the others;
    empty spots show faint pegs (`clothes121`, `WEAR118`).
  - Add-on **line dips**: the line dips under the new garment in two straight segments and springs back, the neighbors
    bob (`line121`).
  - Finale **gust and fold**: wind streaks, every garment flaps hard; then they fold into squares onto a stack by the
    post, and the stack hops into the recipe icon (`FN120.A1`).
  - Sound **Wooden pegs** (`SET122.A`): a soft air swish, two light wooden clicks, a soft low hum for the dip; finale: a
    gentle wind, cloth pats, wooden taps climbing for the folds, a two-note wooden close (via `window.SND97.pay`).
  - The locked whole: `r122('A')`.
- **Engineering (2026-11-19, rounds 124-166):**
  - Bar: **the Revolver drum gear train** in one blueprint housing (`A142`): a brass frame, rounded left with the
    revolver drum sitting in the curve, square right next to the recipe icon; blueprint drawings of the cogs in the
    empty slots; a trolley on a rail inside the frame with a jointed arm.
  - Each skill-up: the arm fetches a cog from the drum (the drum turns one chamber only when a cog leaves it), carries
    it over (it bobs and lines its teeth up while held), winds up and presses it into its drawing; the row turns two
    teeth. Gaps over 15: each point inks a wedge of the next drawing into metal; the arm waits by the drum and sets the
    cog on the last wedge.
  - Finale **Overheat and blow-out** (`FX145`): the drum overheats to white-hot, heat creeps along the frame, the row
    blurs, steam jets, cogs rattle; a held beat; BANG (radial flash, three shockwaves, hard shake), every cog thrown
    up and the recipe launched; the cogs rain back into their slots, the recipe lands, the drum cools. No leftover
    smoke, no end hatch.
  - Add-ons (finale): **Warning beacon** (`WB149`: a red rotating beacon sweeping two beams, two-tone buzzer) and
    **Victory fountain** (`VF149`: the rebuilt row spins up, golden sparks from the recipe). Base theme `BASE150`.
  - Sound **Electric, refined** (`SS150.E2` on `SS150.EL`, `snd150`, quiet defaults `NO164`): each skill-up three soft
    events: a gentle beating hum (two close sines) stepping through a 5-note scale with a tiny low spark as the cog
    seats, two soft hum blips as the row turns, a hum blip + soft spark as the drum turns (no pickup sound); long gaps a
    soft high blip. Finale: the hum climbs in three steps with soft crackles; silence in the held beat; the blast
    powers down (a hum falling into a deep thump, a fading crackle); every returning cog a soft climbing hum blip; the
    beacon, fountain and ping silent; the unlock is a soft beating chord ending on a spark, no louder than a skill-up
    (`window.ENGPAY` replaces the default chime; the reveal ding is skipped for Engineering).
  - Lessons (sound): woody vs metal (short bandpassed noise reads as wood); dropped the ka-thunk; the whole set was
    over-stimulating next to the crafting animation until cut to 3 soft events per skill-up; the unlock must sit at the
    skill-up's level; no pitch sweeps (siren); the phone boost must stay gentle (x2, light compressor).
  - The locked whole: `r126('A')` with `ENG126.A = E150('E2')`.
- **Cooking (2026-11-19, rounds 167-183):**
  - Base: **the angled board cleaver**: a board seen from ~30 degrees, the ingredient lying along it (Carrot, Cucumber or
    Sausage links; it changes at random only after a finale, never inside a bar); at most 15 pieces to the next recipe
    (`slots169`), a long gap scores the notch deeper each point.
  - Each skill-up (chop v3, `chopV174` + `drawArc174`): the cleaver glides to the cut, rises on an elbow arc and hangs with a
    glint, swings down with a smear and bites into the food (its near half drawn over the blade); hit-stop, shake, cut line,
    board nick; the slice pops out in front-left of the blade, flips, lands with a squash and a second small bounce.
  - Add-ons: slice ripple (a hop wave back through the stack; the still salt shaker at the back-left hops last), apex shing,
    impact = board shockwave + chunk spray.
  - Finale v2 (`fin179`): slam, the coins jump, one slash halves them in the air, the halves rain into a heap, mince finer chop
    by chop; the cleaver flips and hangs; it sticks edge-first (shockwave), the mince clouds up and rains into a wooden bowl
    that slid on, the shaker's quick sprinkle, the bowl hops into the recipe; the next ingredient slides on. No white board
    flash (`V.noFlash`).
  - Sound **v3 warm** (`SX183`): two sounds a skill-up (a weighted thock + a warm crunch, a squish for sausage; a low wooden
    tock on landing); the finale six, one per beat (slam, air shhk, climbing mince chops, THUNK, a soft pour, three low woody
    toks over a warm tone), the held beat silent.
  - The locked whole: `r167('B', K183)` (`K183.B`) with its helpers.

## Crafting rings, as locked (don't echo them)

The skill-up plays while the craft ring is on screen, so it must not copy a ring's **tool** or signature shape
(materials, colors, heat, sparks are fine). Locked 2026-11-14 (`docs/mockups/craft-compare.html`; 3 beats + a finale):
| Profession | Ring | Avoid in the skill-up |
|---|---|---|
| Blacksmithing | Hammer + heat: three hammer blows, spark fans, bellows flare; CLANG = spark burst, shockwave, cooling steam | the hammer |
| Leatherworking | Burnished: 3 punches knock crumbs off, a thread whips round leaving a stitched line, a warm gloss runs round | the punch, the thread whip, the gloss sweep |
| Alchemy | Boil over + bubbles: bubbles livelier each beat, foam rises over the tube and spills; made = cork pops, steam | the tube boiling over, the cork |
| Tailoring | Plucked + runs down: a spool feeds thread, plucked on the beats, runs down to the core, loose end whips | the spool, plucked thread |
| Engineering | Wrench, 3 turns: the wrench's ring end round a hex bolt, the handle swings, ratchet ticks; boing + puff | the wrench, the ratchet, boing |
| Cooking | Toss the pan + burner + sizzle: a frying pan tossed three times, the food hops and flips | the pan toss |
| Enchanting | Motes + moon sparkle: motes draw a triangle and a star, the moon-phase finale sparkle | motes drawing shapes, the moon |
| First Aid | Splint + heft + relief: splint sticks tied with dust and a jolt, a double-tug knot, a warm glow | the splint, the knot |
| Smelting | Smooth turn: one long pour into a turning mould, pumps surge the stream | the pour into a mould |
| Disenchanting | Burn away + embers + storm into implosion | burning away, implosion |
Skinning's skill-up (a knife cut through a hide) is taken too.

## How the skill-up page works

- Options are the `FAM` slots `PA`-`PH` (keys 1-8; unset slots hide), set by `Object.assign(FAM, {PA: rNN('A'), ...})`;
  the last assignment wins (`delete FAM.PC` hides leftovers). Each `rNN(K)` returns `{name, desc, note, draw(top)}`;
  draw routes other professions to their done looks (`r82('A')` covers the gatherers and Blacksmithing).
- The page opens on a profession and moment via `setTimeout` clicks near the end of the newest round; a later one
  wins, so use a small delay (60 ms) to override.
- **Size cap:** the pane loads the page as one `data:` snapshot (a separate .js beside it does NOT load) and refuses
  pages over **524,288 bytes**. Check `wc -c`; move rejected code to `docs/mockups/skillup-p2-old-rounds.js` (not
  loaded) as you go. **A cut that drops a closing `};` stops the whole page silently** (it happened in round 95):
  after cutting, check `typeof FAM` in the pane.
- `barModule(top, mode, V)`: modes `X` no track at all (the scene draws the whole bar; use it when the bar is an object), `A` inside the bar (clipped), `B` breaks out (6 px), `F` Fishing water, `M`
  open-top. Hooks on V: `grow` (clipped in mode A), `over` (unclipped, after the border), `after` (over the icon),
  `tip`, `unlockX`, `unlockY`, `iconPulse`, `shake(info) -> [dx, dy]`, `finAt` (seconds from the fill to the payoff,
  so the finale plays first). `info`: `x0, x1, ly, X(v), Xi(x), tipX, lo, v, N, hitAge, done, f`.
- A per-profession profile (like `LWB92`) is swapped in by rebuilding `S` in the draw:
  `PROF[name] = P; S = build(); restore` (see `r96`).
- Timing helpers: `S.hits` (strike start times), `HIT` = .15 (the landing), `pegs93(I)`/`hits83(I)` (this run's
  skill-ups with `t` since landing, `a`/`b` the front before/after), `ts95()` (seconds since the bar filled),
  `once(key, fn)`, `landed(key, at, fn)`, `spawn({...})` particles (`dot`, `sq`, `star`, `ring`, `leaf`).
- Sound: `tone(f, t, vol, dec, type, f2, att)`, `noise(t, dur, vol, f, q, type, hit)`; instruments `kal`, `mallet`,
  `bell45`, `pluck`, `drum46`; `fat45(i)` the step-down, `pick45(i, span)` varied scale notes, `PENT42` the scale.
  **Start offsets must be >= 0** (a negative one throws and freezes the page with sound on). The default unlock
  chime is in `payoff()`; a profession's own goes through a hook (Blacksmithing `FINSND78`, Leatherworking `SND97`).
- Blacksmithing plumbing: `V69(F)`, `mag62`, `MAGLIFT`, `FILL70`, `INGOTS72`, `r77('C')`, `r80('D')`; hooks
  `FINSND78`, `PS81`, `LDSND72`, `NOSWARM72`. Fishing globals: `FSW`, `FTEX`, `FSND`, `FREEL`.
- Checking: run each option with the sound off (`document.getElementById('snd').checked = false`), read console
  errors, zoom a still on the bar (about [400, 90, 700, 190] in the pane). One scene; no bulk runs (memory). Close the
  tab and reopen fresh afterwards.
- No node or python on this machine: insert code with `sed "<line>r file"` from the scratchpad; check the line
  number first (an empty one inserts after every line).
- **Checking without the user (Cooking):** freeze the page (`frame = () => {}`), step a scene with a `goTo(fam, moment, age)`
  helper (`S.age += 1/120`, draw, `stepP`), and paint crops of `cv` at 3x into an overlay canvas to read stills; the first
  paint after a fresh load can come back blank, paint twice. Check sound code silently: `ac(); OUT.gain.value = 0`, sound on,
  run every moment, then close the tab and reopen it fresh for the user.

- **Round 234 (Fire sound, from scratch):** enchant.html now shows Fire only (Lightning's rows hidden). Four skill-ups, each a
  different mechanism with a tone in front and embers as a faint accent: A Kindle (a rising glide), B Forge ring (struck hot
  metal, FM), C Flame breath (a pitched resonant whoosh), D Catch (a two-note chord whose filter opens, slow attack). Four
  finales on the Molten core beats (0 / .45 / .9, hush, thrust at FP): Forge heart (three heat whums, blowtorch roar), Furnace
  door (a growing roar cut to silence, then a dragon breath panning right to left with the plume), Heat chord (a note per
  beat, the chord opens and bends down as it cools), Ignition (a pilot whistle climbing, a round WHUMPH, a jet roar panning
  off). Trimmed offline (trim234) to the Lightning levels: skill-ups .0068, finales about .0165.
- **Round 235:** Fire skill-up **Kindle (A) LOCKED**. The round-234 finales: none liked, "way too loud in comparison" (they
  measured equal to Lightning's finale, but broad noise roars sound far louder than they measure: lesson, for fire keep
  roar out and set finales lower, about 1.5x a skill-up, .0105). New finales, tone- or air-led: Bellows (three breaths
  brightening a glow tone, a soft fwoom, a rising warm tone), Rising glow (one tone climbing through the heating, a chord
  blooming), Phoenix (soft storm-style whums, a soaring cry, two wingbeats), Flame flutter (a flutter growing per beat,
  sweeping right to left over a sinking tone).
- **Round 236:** the round-235 finales don't hit: "I want something more like an impact". Four impacts on the thrust over
  one shared build (three soft storm-style whums, held beat silent): Fireball (crack, bloom, a sinking boom, embers), Anvil
  slam (a heavy ringing clang, low weight, a spark whoosh off behind), Inhale and slam (the held beat a rising inhale cut by
  a hard slam), Blaze crack (a warm ripping crack, layered like the thunderclap, into a crackling blaze). Impacts trimmed to
  .013 loudest 50 ms (about 1.9x a skill-up; short, so it reads quieter than the long roars of round 234).
- **Fire sound LOCKED (2026-11-20):** skill-up **Kindle** (FSK234.A: a warm triangle+filtered-saw glide up a fifth, a
  soft air breath, faint embers; trim .78). Finale **Blaze crack** (FFIN236.B): three soft storm-style heat whums
  (whum236, trim 1.38) on the Molten core beats, a silent held beat, then a warm layered ripping crack into a crackling
  blaze (trim 1.43, .013 loudest 50 ms). Lessons: the user wants the finale to land as an **impact** (a transient, a body,
  a tail), not a swell or a tune; long wide-band roars sound far louder than they measure, so keep them out; the
  thunderclap-style layered rip worked for both Lightning and Fire; the whums carry across elements. Next: Arcane sound.
- **Round 237 (Arcane sound, from scratch):** enchant.html now shows Arcane only (Fire rows hidden, Fire's locked sounds
  stay wired on SPB). Skill-ups (tone-led, a faint high glint the only accent, all .0068): A Singing bowl (inharmonic ring),
  B Rune chime (two FM bells a fifth apart), C Mana swell (detuned sines swelling in), D Arcane voice (a formant "ahh",
  vox237). Starfall finales (stars land at FB*.95*sqrt(j/26)+.32; the crash at FP+.12), each ending in an impact at .013,
  builds about .006-.008: Falling chimes (a chime per star climbing a scale, a rising tone on the held beat, glassy crack +
  boom + bowl), Arcane whums (five violet whums speeding up, a hush, a crystal ripping crack + bowl), Glass rain (glass
  grains per star, a high bowl note held, a big bowl struck hard), Star choir (a voice added per half second, one high
  voice held, the full choir opening over a boom).
- **Arcane sound LOCKED (2026-11-20):** skill-up **Mana swell** (ASK237.C: two detuned sines swelling in, a fifth and a
  soft octave, a faint glint; trim .93); finale **Glass rain** (AFIN237.G: glass grains per landing star, a high 784 Hz
  bowl note held while the big star gathers, then a big bowl struck hard with a low weight under it; build trim 2.2,
  impact .53 = .013). **All Enchanting sound LOCKED.** Round 238: enchant.html is the rotating whole again (FAM PA =
  ROTFAM221) with every locked sound wired (checked silently: each element fires its own skill-up and finale through the
  rotation), plus a row hearing each element's skill-up and finale on its own. Levels: skill-ups .0068, builds .006-.01,
  impacts .013 (Lightning's thunder .0163). The user approved the whole: **Enchanting DONE (2026-11-20).** Next: First Aid.

## First Aid (started 2026-11-20)

- **Round 239:** a page of its own, `docs/mockups/firstaid.html` (pruned from enchant.html: the shared harness up to the gap
  switch + round 239 + the speed row and the shared tail; 303 KB). Pitched A Wrapped limb, B Unit-frame heal, C Heartbeat vein,
  D Salve seal, E Field cot, F Bandage roller; the user picked A, B, D, E, built as `FA239.A/B/D/E` through `r239(K)`
  (profile `fab239`, unlock Mageweave Bandage at 150; front helper `fr239`; finale beats FB239 1.2 / FP239 1.6, shared whums
  `whum239`; page keys 1-4). Each one has a base and a sketched finale. The sounds are placeholders.
- **Round 240:** none of round 239 liked: "too much bandage", "not fun enough"; start fresh. Pitched G Draw the venom, H Knit the
  bone, I Wash the wound, J Back on your feet; the user picked **I**. Round 239's code was replaced (it's still in git, commit 7857d82).
  There are four ways to wash, each a different mechanism, built as `FA239.A-D` on `skin240` (grimy skin, washed clean from the front,
  wet beads, a finale shine): A Waterskin gush (squeezed bag, a gush along the bar; finale: a wave crashes into the recipe), B Bucket
  throw (dip in a tub, swing, a slug of water smacks the front; finale: a sheet lands left to right), C Scrub and suds (a brush
  scrubs, the suds pop; finale: a foam heap pops in a chain), D Sponge slam (squash, two squirting fans; finale: it swells, then a
  huge slam). Per-hit jolts go through `Z.jolt`. Sounds are placeholders.
- **Round 241:** the user liked **C Scrub and suds** (to reuse maybe) and wanted new animations. Pitched K Pluck the arrows,
  L Pop it back in, M Knead the knots, N Ice the swelling, O Stitch it shut, P Cool the burn, Q Suck the venom, R Shake it off;
  the user picked L, N, O, P and R. Round 240's A, B and D code was removed (it's in git, commit 55ae031). Built as `FA239.L/N/O/P/R`
  (keys 1-5, C Scrub as 6). Helpers: `seg241` (the bar's pieces via g111, each fixed by the animated front), `damp241`, `hand241`,
  `steam241`. Each one has a sketched finale. The sounds are placeholders.
- **Round 242:** the user went back to round 239's **A Wrapped limb** and wants the look and the animation heavily reworked.
  Rounds 240 and 241 were removed from the page (they're in git, commit 731dbe0; the user liked C Scrub and suds, which may be reused).
  The page now has A (round 239) for reference plus four redesigns on one shared look: `arm242` (a rounder shaded forearm, wounds
  that can turn, `fist242`), `wrap242` (shaded helical gauze bands with a slanted leading edge; options loose, phase, glow,
  wave, blur), `roll242` (a 3D roll with an end spiral), `strand242`, `lint242`, `seeps242`. W1 Close-up 3D wrap (the roll orbits
  in depth, a tug snugs the wrap in), W2 Medic's hands (one hand passes the roll over and under, the other pins and pats; the
  finale ends in a thumbs-up), W3 The arm spins (it turns on its axis while the bands scroll like a screw; the roll rides on top
  and shrinks), W4 The flick (the roll flies in a loose spiral and the loops cinch with a snap; the finale is a lasso, then a whip
  crack). Keys 1-5.
- **Round 243:** **W1 is the base.** The user: the wrap "awkwardly grows" while it wraps (the cause: W1 drew the whole wrap loose,
  1.6 px fatter, during a skill-up). Using `wow-design-ideas`, I critiqued W1 (the roll bobs on a line instead of orbiting, the bands
  come from a sliding edge, the arm doesn't react) and pitched changes plus new takes. The user picked all four changes (Laid by the
  roll, True orbit, Arm reacts, Cinch snap) and two new takes (Kit-fed bandage, Pad then wrap). W2-W4 were removed (they're in git,
  commit 74161ea). Shared state `wst243` (the old region tight, the new turns loose until the cinch, the band being laid cut
  at `ycut` under the roll, the roll on a true orbit with `behind`), `react243` (a flinch on covering a cut, a clench on the tug,
  the hand relaxing: `fist243`), `wrapAll243`; `wrap242` gained `left`, `ycut` and `noEdge`, and its bands sit at fixed
  positions. Keys: 1 W1 (as it was), 2 V2 W1 refined, 3 K Kit-fed (an open kit by the elbow feeds the gauze, its roll empties;
  finale: the lid slams, the gauze snaps free, the clip pins the end), 4 PW Pad then wrap (a hand presses a pad, then the roll
  wraps over it; finale: the pads glow through like lanterns).
- **Round 244:** the user: V2, K and PW "were add-ons, not redesigns"; they rejected structural pitches (Tabletop, Roll the bandage,
  Rip the linen, Wrapped hand) and asked for new designs of the linen, the arm, the hand and the animation on the same base. Built
  four whole looks, each with its own motion (`ST244`, `r244(K)`, `FA239.A-D`; `geom244`: a shaped forearm with a muscle swell and
  a slim wrist; `hand244`: a real hand with fingers that open as more is covered). A Painted (warm, woven linen; smooth), B Bold (thick
  outlines, flat cel shading, chunky fist; snappy squash and stretch, a comic burst), C Battle-worn (scarred dirty arm, a leather
  bracer, a fingerless glove, rough stained linen with frayed fibers; hurried, two jerky tugs, dust), D Mageweave (violet cloth with
  gold-trimmed bands and a sheen, an open hand that glows; floating roll, a light pulse, no jolt). V2 is key 5. K and PW are
  in git (commit 63d41e9).
- **Round 245 (a new theme, the user's concept):** the user doesn't like the First Aid theme (wraps, wounds) or the locked First Aid
  ring much. I suggested supply crates; the user ruled out one long crate and gave the concept: **crates across the bar**. Up to
  15 points it's one crate per point, each getting a bandage roll, then shut and stamped with a green plus; above 15, each crate
  takes several items before it's packed. Built as `FA239.A-D` on `draw245` (`plan245`: crates via g111, items per crate, an event
  per hit with land, lid and stamp times; `crate245` is a 3/4-view wooden crate whose lid stands open on its back edge and swings
  shut, or a cardboard box with flaps and tape; `parcel245` is paper that folds up; `station245` is the supplies basket plus the green ink
  pad and stamp at the start; `carry245` tosses or rolls along the lids; `stampPose245`). A Toss and lid (as described), B Roll along
  the lids, C Flap box, D Paper parcel. Finale (shared sketch): the crates hop in a wave three times, the stamp hangs over the
  last crate, slams, every plus flashes in a chain, and the last crate hops into the recipe. The wrap rounds (239-244) are in git
  (commit 5b27d1c). A ring redesign for the crate theme was mentioned, but nothing is decided.
- **Round 246: A (Toss and lid) picked.** The user: the bandages clip through; the stamp belongs on the front, not the top; make the
  crates look good and crate-like, with bigger bandages; better, more satisfying animation. `FA239.A2` = `draw246`: `crate246`
  (front planks with gaps and grain, corner posts, rails, a diagonal brace, nails, straw, a floor shadow; the open lid stands behind
  the opening (`lid246`, drawn first) and is drawn over the top once past halfway; items are clipped above the front boards and hidden
  as the lid shuts), `stampFace246` (the stamp face-on: it turns to face the crate, holds, presses the front, and the plus pops on
  the front), `plan246` (lid slam at +.45, stamp at +1.0). Motion: a basket puff on launch, a low arc (it must stay under the header)
  with spin, a bounce in the straw, an accelerating lid slam with a rebound and jiggling neighbours, a stamp wind-up, a thump with
  ink flecks. Keys: 1 A2, 2 A (round 245).
- **Round 247:** the user: "much better direction"; the stamp "clips all of a sudden" (it switched from side-on to a big face-on
  block in one frame). `stampMorph247`: one shape that turns (th 0 = side-on: the rubber strip below and the handle up; th 1 = face-on
  from behind: a rubber frame and the knob in the middle). Path: pad, then an arc to above the crate, then it turns and comes forward
  (scale 1.6), presses in, thumps, lifts, turns back and goes home; the finale's stamp does the same, held big. I checked the frames
  in a 12-still strip.
- **Round 248:** the user: make it more cohesive; the stamp, basket and crates "are all just sitting there". Pitched Packing bench,
  Supply wagon, Medic's tent stall and Shared look only; the user picked **Supply wagon** and **Medic's tent stall**. `draw246` takes hooks
  through `window.H248` (`dy` for the station, `back` and `front` draws); one wood (`WOOD248`, `plank248`) and one green.
  WG: a flatbed deck with stakes, the basket and pad on the tailboard, two spoked wheels (`wheel248`) off the springs; the
  load bounces (`thump248`: lands, lid slams, stamps); finale: it rocks with the hop waves, then lurches a wheel-turn forward. TS
  (`tent248`): a canvas awning with a green trim and tabs over the whole module (the title is the stall's sign), poles, a plank floor,
  a supplies table at the start; finale: a green-cross banner unfurls by the left pole and the tabs flutter. Also: the crates are lower
  (base ly+13, hh <= 18) and the open lids lean back (.38π) so they stay out of the header. Keys: 1 WG, 2 TS, 3 A2.
- **Round 249: Supply wagon picked**, but "awkwardly long". A compact wagon (`FA239.WG`; the round-248 wagon is `WGold`): the crate area is
  136 px (`WGA249`, `wlay249`), and the whole wagon is about 190 px with the tailboard, from cx-94 to cx+94, plus a short tongue toward
  the recipe; it sits higher (base ly+9) with a front rail (a wagon bed), wheels of r 7. Up to 6 crates stand in one row; more load in two
  staggered rows (`wsize249`, `wpos249`: the back row first, raised 7 px, then the front row, whose crates build from a dashed outline
  with a pop). `draw246` hooks: `by` (base), `dx`/`dy` (station), `size`, `lay`, `exists`, `back`, `front`. Known: the "N to X" line
  overlaps the wagon's deck (it's drawn over it).
- **Round 250:** the user: "much better"; the crates should fit the wagon better; at the 50-point gap a "random green bit" (the anti-venom
  vial) went in instead of a bandage. Now: bandage rolls only (`itemType245`); a real wagon bed (the deck floor drawn in depth, 9 px, with
  plank lines and a back rail; the back row sits on the back half at base-6, x+5, the front row on the front half, centred between them;
  one row at base-3); the crates fill the bed's width (cell = 136 / per-row count).
- **Round 251:** the user: the wagon is messy (crates clipping its sides, not cohesive) and needs a heavy clean-up; the stamp and the
  basket on the wagon are awkward. Picked: One clean wagon bed, Text on the sideboard, the crafted bandage drops in from above, the stamp
  rises from behind (not picked: the 8-crate cap; up to 8 crates are one row, more are two rows inside the bed). `FA239.WG2`: `bed251`
  (a box bed cx±92 with a depth of 7: floor, back wall, left end inner face, front sideboard drawn after the crates (`frontEarly`),
  right end outer face; two wheels behind), `wsize251` and `wpos251` (the crates fill the bed), `sPose251` and `finPose251` (the stamp rises
  behind the crate (drawn before the crates while `behind`), swings over toward us, turns, thumps the front, swings back and
  sinks). New `draw246` hooks: `noStation`, `drop` (the item falls from ly-75 and fades in), `stampPose`, `finPose`, `frontEarly`; `barModule`
  takes `V.noText` (r239 passes `Z.noText`), and the line is drawn on the sideboard between two green crosses. Keys: 1 WG2, 2 WG (round 250).
- **Round 252:** the clean wagon is the base ("much better"); "fancify" it and add handles on the left. `wagon252(K)` with `ST252` looks,
  `wheel252` (8 spokes, rim, hub), `handles252` (two pull shafts, the back one behind the bed, a crossbar grip), `rivet252`: F1 Iron-bound
  (iron corner brackets and straps with rivets, iron rims, a leather grip), F2 Painted medic cart (a cream sideboard with a green
  border and lettering, brass corner caps, green rims), F3 Field hospital (dark stain, gold trim and corner diamonds, serif gold lettering,
  gold hubs, a green pennant at the back corner that flutters in the finale). Keys: 1 F1, 2 F2, 3 F3, 4 WG2 (plain).
- **Round 253: F1 Iron-bound LOCKED as the wagon look.** Skill-up add-ons (`window.ADD253`, a switch row in Sound & playback,
  all on): on landing **Crate rock** (rocks on a corner, `damp241`), **Straw burst** (12 straws, one straw stays poking out),
  **Ribbon tail** (the falling roll trails a ribbon that snaps in as it lands); on sealing **Nail pops** (two nails into the lid's lip
  with glints and taps, via `window._nl253` into `lid246`), **Shine sweep** (a shine across the front + the plus glows), **Crates
  jump** (the user's idea: the other crates jump in a ripple on the lid slam and on the stamp). Pitched but not picked: Leaf springs,
  Healing motes, Wagon lantern. Page shows F1 only.
- **Round 254:** the user: "pretty good"; (1) the ribbon trail didn't match the roll's spin (the roll tumbled end over end in 2D while
  a thin strip trailed off its top); (2) no outlines for the unfilled two-row crates (one row has none). Now: with Ribbon tail on, the roll
  falls level and spins on its own axis (`item245`'s new `spin` arg: a tick on the end face, a band moving over the body), and the strip
  unwinds off its top, as wide as the roll, trailing up and winding back in as it lands; the outlines only draw with `Hk.ghosts` (off), so
  front-row crates just pop in with dust.
- **Round 255:** the user: make the wagon differ more from the crates (both were mid-brown wood) and add the green pennant from F3.
  `ST252.F1d` dark oak, `F1g` painted green, `F1r` barn red (F1's iron straps and brackets via `s.iron`, the pennant via `s.flag`; the
  lettering is cream on the painted ones); F1 as it was, plus the pennant, for comparison. Keys: 1 F1d, 2 F1g, 3 F1r, 4 F1.
- **After round 255:** the user: they wanted a different design, not a recolour; they rejected four wagon designs (Iron-frame, Canvas-sided,
  Stake-rack, Wicker) and changing the crates instead. **Keep F1 and the crates as they are, with the pennant; LOCKED.** The page shows F1 only.
  Next: the finale.
- **Round 256 (finale):** pitched Big seal, Crate tower, Banner hoist, Roll out; the user picked **Roll out**. `roll256` and `rollFx256` (on
  `ST252.F1.rollout`): after the last seal the handles lift (`window._hl256` into `handles252`), it strains and rocks on three beats
  (`RB256` .55 / .8 / 1.02) with dust at the wheels, and the pennant whips (`window._pf256`); the held beat leans it back and freezes it;
  at FP239 it lurches and accelerates right (it reaches the recipe as it unlocks) with a dust burst and speed lines, and fades out past
  110 px. `draw246` `Hk.noFin` turns off the old shared finale (hops, chain flash, the big stamp, the last crate's flight). Sound is a
  placeholder.
- **Round 257:** the user: Roll out "doesn't feel very impactful, it just slides to the right". Picked Burnout build-up + Wheelie launch,
  and the launch should feel like an aggressive blast-off. `roll256` and `rollFx256` redefined (the later declarations win) + `wr256`
  (the wheelie rotation about the rear wheel), `wsAt257` (the burnout wheel spin), `window._rattle256` / `_cb256` (the crates rattle, then
  bounce up at launch). Build: the wheels spin in place faster and faster, dirt and gravel spray back from both wheels, the shake grows,
  the crates rattle, the handles lift, the pennant whips; hold: it squats back, the wheels lock, silent; payoff: a white flash + two
  shockwave rings + a cone of dust and grit behind it, a strong module shake (`F1.jolt`), a wheelie (-.24 rad), it rockets right
  (560q²) with long speed streaks, the crates bounce up and thump down as the front lands (.42 s), and it fades out.
- **Round 258:** the user: better, but expecting an exaggerated launch; the horizontal wind lines are too static. Cartoon exaggeration
  (`roll256`, `rollFx256`, `wr256` redefined again; the last declaration wins): the hold pulls it 12 px back and squashes it (scale 1.12 x .84);
  the launch stretches it like a rubber band (1.55 x .72 snapping back), the crates lag behind (`window._cl256`) then catch up, a
  near-upright wheelie (-.62 rad), a much faster exit (1500q²), scorch marks from the start point, orange sparks off the iron rims
  (burnout and launch), a bigger flash, three rings, a billowing dust cloud, a stronger shake. Wind streaks are now separate particles
  (`S.sk258`): born at random heights, each with its own speed, length and width, tapered, growing then fading.
- **Round 259: finale LOCKED** (the exaggerated Roll out, round 258). **Sound:** led with one set, the "Wagon set" (`SFX258`, on by
  default; the placeholders are kept for an A/B through `window.SFX258on`, with a switch and Hear buttons for Skill-up, Seal and Finale in a row
  in Sound & playback): landing = a warm triangle note from PENT42 at 294 Hz stepping (+ a soft octave, a faint straw rustle); seal = a
  soft lid thup + the stamp's warm two-note tone (the root + a fifth) (the nail taps are silent with the set); finale = three whums on the
  burnout beats (`whum`, each a step higher, faint grit), a silent hold, an impact (a 1.4 kHz crack, a low noise body, a triangle chord
  98/147/196, a dust whoosh tail), a soft landing thump; unlock chime lowered (.016 -> .009). r239 skips its own whums when
  `Z.noWhum()`. Measured offline (`meas259`, the loudest 50 ms RMS, no boost): land .0069, lid .0035, stamp .0069, whum .0082,
  impact .0125, thump .0026, unlock .0072 (targets from Enchanting: skill-up .0068, impact .013). I checked silently: every moment at
  every gap, no errors.
- **Round 260 (sound from scratch):** the user didn't like the Wagon set at all. As with Enchanting: four skill-up families (`SK260`: A Wood
  marimba, B Warm bell, C Breath flute, D Warm pluck; the seal's stamp is the family's root + fifth) and four finales (`FN260`: A Cannon,
  B Whip and wheels, C Blast-off, D Fanfare hit; each with `beat(i)` for the three burnout beats + `impact`), picked separately in a row
  (`#sfx260`, which replaces the Wagon/Placeholder row); the buttons play their sound; Hear: Skill-up, Five, Seal, Finale. Every option is
  measured offline at load (`TR260`) and trimmed to the skill-up .0068 / beat .008 / impact .013 targets; I checked silently, no errors.
- **Round 261:** round 260 was "generic music notes, they don't match or feel like a proper skill-up"; finales disliked too. I asked: the user
  picked **Foley + a reward ping** (other choices were plain foley, WoW's own sounds, or their own description). `FOL261` foley: land = a soft
  cloth thud (lowpass 200) + a straw rustle (5 grains, 900-1260 Hz); lid = a wooden clap (bandpass 650) + a low knock; stamp = a firm thunk;
  finale beats `BEAT261` = gravel sprays (denser each beat) + a wheel rumble; impacts `FN261`: A Gravel blast, B Catapult crack, C Whip
  and roll, D Dust boom; pings `SK261` (587-990 Hz, scale-stepped): A Soft ding, B Two-note lift, C Wood ping, D Iron clink; the seal's
  ping is a fifth up; the unlock (`window.PAY261` through r239's SND97) = the ping family rising 0/4/7. Levels auto-trimmed at load
  (`TR261`): foley .0055, ping .0055, beat .008, impact .013, unlock .007; I checked silently, no errors.
- **Round 262: skill-up sound LOCKED** = the `FOL261` foley + **C Wood ping** (`SK261sel = 'C'`; the seal's ping a fifth up; the unlock = the wood ping
  rising 0/4/7). Finale: none of round 261 liked, "dull and unnecessarily loud" (low muffled noise with long rumble tails at .013, about twice
  a skill-up). `FN262`: crisp, short mid-range transients, no long tails, quieter (beats .005, impact .0085), tied to the wood ping: A Wood
  chord launch (rising wood pings on the beats; a clack + a wood-ping chord), B Crack and rattle (gravel crackle; a sharp crack + the crates
  rattling), C Pop and whoosh (airy puffs rising; a pop + a short whoosh), D Skid and knock (skid scrapes; a crack + a double wooden knock).
  Row `#sfx262`; I checked silently, no errors.
- **Round 263:** finale **B Crack and rattle picked**, but the launch snap "sounds like a wooden stick breaking" (a short, bright, narrow crack;
  the same lesson as Lightning: avoid it). B's beats and the crate rattle stay (`rattle263`); four replacement hits (`HIT263`, trimmed to .0085):
  B1 Gravel burst, B2 Whoomp, B3 Crate jolt, B4 Wood-ping hit. Row `#sfx263`; I checked silently, no errors.
- **First Aid sound LOCKED / First Aid DONE (2026-11-20, round 264):** finale sound = B's beats (a gravel crackle + a rising wood ping) +
  **B3 Crate jolt** (every crate thunks at once, a deep rounded knock) + the crate rattle; the unlock = the wood ping rising. The whole:
  `firstaid.html` key 1 (F1). Rounds 239-264. Lessons: (1) the theme mattered more than polish: wraps and wounds never worked; the user's own
  concept (crates packed across the bar) did; (2) cohesion = one setting that holds every piece (the wagon), not loose props;
  (3) "different design" means different parts, not a recolour; (4) finales must be exaggerated (cartoon squash, stretch, wheelie) to feel
  impactful; (5) sound: generic music notes "don't match"; foley of the visible action + one small reward ping did; short bright narrow
  cracks read as "a stick breaking" (twice now); finales quieter (~1.25x a skill-up) and crisp, no long rumbles.
- **Next:** revisit Alchemy and Tailoring (one at a time), then 1.4.0 item 3. The user also doesn't like the locked First Aid craft ring
  (splint): maybe a crate-themed ring to match (ask).

## Alchemy revisit (2026-11-21, from round 265; page `docs/mockups/alchemy.html`, self-contained, not pruned from the harness)

- **Round 265 pitch:** my first pitch (still, grinding trough, layered elixir, lead to gold, living ooze) was rejected: "all the
  same ideas we scrapped" (rounds 98-117 tried them). **Read `skillup-rounds.md` Alchemy (98-117) before pitching again.**
  Second pitch: a bar-long cauldron was rejected ("you throw in an extremely wide stretched-out object; it makes no sense"):
  objects keep real proportions (memory `no-stretched-objects`); glassblowing "not interesting"; the test dummy "interesting,
  worried it wouldn't hit right". Third pitch: picked Cauldron bubbles (Potion cloud and Swiftness snail not picked).
- **Round 265 built (keys 1-2):** **A. Test dummy** (a flask thrown from beyond the left smashes on a dummy, which is knocked a
  step toward the recipe; the splashed potion on the ground is the fill, alive with its effect; finale: a big glowing flask lobs
  in, held beat, smash, smoke, a frog croaks and hops into the recipe; the trail sinks, a new dummy drops in) and **B. Cauldron
  bubbles** (a small cauldron over a fire at the start; a bubble per point drifts into a froth band, the fill; finale: the pot
  shakes and hops while a giant bubble swells, held beat, it drifts along swallowing the froth and pops over the recipe; a potion
  drops in). Potion row Fire/Frost/Nature/Shadow (rotates after a finale). Sound: foley + a warm ping per point, whums + one
  layered impact in the finale (not level-matched yet). Waiting on the user's pick.
- **Round 266:** the user: "surprised how well made these are"; likes B's bubble animations but A's dummy idea better: combine.
  Built (keys 1-4, `drawC(top, kind)`, `FIN266`): the cauldron at the start fires a bubble per point that pops on the dummy and
  knocks it a step toward the recipe; the froth settles behind it as the fill. Four finales: **1. Swallowed** (a giant bubble
  swallows the froth and the dummy, pops over the recipe, the frog drops out, croaks, hops in), **2. Bubble lift** (the bubble
  floats the dummy high, pops, the frog parachutes onto the recipe), **3. Overflow** (a heap of foam spills as a rolling wave that
  carries the dummy into the recipe and crashes), **4. Barrage** (seven faster and faster shots, then a huge bubble; the dummy
  becomes the frog). 265 A/B kept as references (keys 5-6). Checked: all four run without errors at every moment and gap;
  stills of 1 only (the user was using the pane). Checking tip: never leave the pane on a tab with `requestAnimationFrame`
  stubbed out; the user saw "animations aren't playing". Close it and reopen.
- **Round 267:** "I don't like the bubble floor; I still like the potion idea": the original test dummy (flasks), the cauldron as
  where they come from; new ideas for the bar. Pitched Splash trail, Changed ground, Tether rope, Drag furrow; picked the first
  two. Built (keys 1-2, `drawD(top, bar)`, `changedGround`): a filled flask rises out of the brew, arcs over and smashes on the
  dummy (knocked a step toward the recipe); finale as 265 A but the big flask rises out of the shaking cauldron. **1. Splash
  trail** (265 A's potion stain) and **2. Changed ground** (Nature grass and flowers; Frost an ice sheet, the dummy skids; Fire
  scorched earth with embers; Shadow a pool of darkness with motes, no cracks: they'd zig-zag). The panel shows only these two
  (rounds 265-266 still in the file). Checked: no errors at every moment, gap and potion; stills of the four grounds.
- **Round 268:** the user wants a direction that "reads more of progression than a dummy moving across the field", entirely new
  ideas; kinds picked: Refining and Charging, and **revisit the potion cabinet** ("I rushed that one; with the kit improved I'm more
  confident"). The locked round 117 is viewable again as `docs/mockups/alchemy-locked-117.html` (rebuilt from commit a2b779a).
  Built (keys 1-3; 267's changed ground as key 4 for reference): **1. Potion cabinet** (`drawE`: an apothecary cabinet with two
  glass doors; the door opens and a potion is set in from the front onto the next spot, no outlines; finale doors thrown open,
  slammed, the cabinet bulges and rattles, smoke leaks, held beat, it blows: doors burst open, smoke and glass, the potion arcs
  into the recipe, scorch fades, doors creak shut), **2. Refinery line** (`drawF`: mortar, still, filter, crucible on a glass
  pipe; the batch moves on and purifies murky green to teal to clear to gold; impurities drip out; finale gold pulses, the crucible
  flares a column of light, the elixir rises into the recipe), **3. Pressure still** (`drawG`: a riveted copper boiler with a gauge,
  a steam pipe with joints to a whistle; a vapor pulse per point, joints vent; finale needle into the red, rivets pop, held beat,
  the whistle blows and fires the potion into the recipe). Checked: no errors at every moment and gap; stills of each.
- **Round 269:** **base = the potion cabinet** ("I really like the new potion cabinet, let's roll with this"); a quick polish, then
  add-ons. Polish on all (`drawH(top, mode)`, `door269`): doors swing outward on brass hinges past square (no longer covering the
  end potions), floor shadow, back boards, a soft light inside, a brass shelf edge, shaped feet, a brighter crest; potions rise
  into place from the front, squash, rock to a stop; in the finale build-up colored light leaks from the door seams and glows on
  the floor. The user's question (open/close every time or stay open until the finale) as four options: **1. Open and close each
  time**, **2. Open until the finale** (the slam is the first close), **3. Open, the doors react** (the cabinet bobs, the doors
  swing in a little and back), **4. Doors close as it fills** (door angle tracks progress; the slam finishes it).
- **Round 269 → 3 LOCKED (doors open, reacting)**, picked for the user's add-on idea (a placed potion affects the ones around it).
- **Round 270: add-ons** (`ADD` switches, all on; `drawH(top, 'react')`). Pitched neighbor reactions (Ripple hop, Clink jitter, Lean
  and bounce, Color sympathy) and others (Vapor curl, Shelf sags, Glass glint, Living potions); picked: **Ripple hop** (a wave of
  hops outward, highest next to it, with soft taps), **Clink jitter** (the two neighbors rattle against it, three soft clinks),
  **Color sympathy** (neighbors within two slosh and flash the new potion's color), **Glass glint** (a glint sweeps across the
  shelf's glass: the doors stand open edge-on, so it crosses the potions instead of the doors), **Living potions** (slow bubbles
  rise in every potion). Panel shows only the locked cabinet. Checked: no errors at every moment and gap; stills of a placement.
- **Round 270 feedback:** Ripple hop kept ("for sure"). Living potions "you can't really see" (cause: the bubbles were drawn under
  the liquid): now drawn over it, bigger and brighter, popping at the surface with a little arc, plus a shimmering surface line.
  Glass glint "plays as if the doors were closed": now it sweeps across each open door's glass. Clink jitter and Color sympathy:
  no word yet (still on).
- **Round 270 → add-ons LOCKED: Ripple hop + Glass glint** (Clink jitter, Color sympathy, Living potions dropped; switches off).
- **Round 271: the finale.** Pitched A Blow-out (current), B Grand merge, C Shelf snaps, D Revolving cabinet; picked A and D. Built
  (`drawH(top, 'react', 'spin')`): **A. Blow-out** as is; **B. Revolving cabinet** (the doors swing wide and slam; the cabinet turns
  on its feet faster and faster, a whoosh each half turn, light leaking from the seams; it stops on its plank back for the held beat,
  one clunk; whips round, the doors fling open, every potion gold: a gold flash and chord, the glint across the doors, a gold potion
  into the recipe, then the gold potions dissolve into sparkles one by one). The page opens on Reaching the next unlock.
- **Round 271 → A Blow-out LOCKED as the finale story; "improve it heavily"; the Potion row is no longer needed (hidden).**
- **Round 272:** one heavy version (`drawH(top, 'react', 'boom2')`, key 2) against the current (key 1): build-up = the doors swing
  wide and slam, then eight muffled pops inside, faster and faster, each a potion bursting (its color flashes through the glass,
  the cabinet jolts toward that side and hops, smoke puffs from the seams) while it swells; held beat = swollen, silent, a crack
  ticks across the glass; payoff = a layered boom, a flash, three rings, a shake, the doors blown off their hinges spinning away
  off both sides, a rainbow column of smoke, glass and sparkles, the potion rockets up on a smoke trail and arcs into the recipe;
  aftermath = the doors fly back and snap on, open; smoke and scorch clear. Checked: no errors; stills of each beat (fixed: the
  doors first flew inward and crossed over the cabinet).
- **Round 272 feedback:** "not quite": start with the bottles: they should **shake violently before they blow up**, and a
  **better explosion**; the doors blown off is good, but they **don't need to snap back**.
- **Round 273** (`drawH(top, 'react', 'boom3')`, key 2; the current blow-out key 1): build-up 1.5 s with the doors open and
  rattling, every bottle shaking harder and harder (sideways rattle, hops, twists, slosh, glow) to a rising glass rattle; held beat:
  the doors slam, the cabinet swells, light pulses from the seams, a crack ticks across the glass; payoff: a fireball (white-hot
  core + a lobe of each potion's color) swelling and rising into smoke, a shockwave ring, a dust ring along the floor, each potion
  spraying its color, glass, wood splinters, embers, the crest blown up and landing back, the doors blown off and gone; the inside
  charred with embers and small flames that cool; the potion rises out of the smoke into the recipe. Checked: no errors; stills.
- **Round 273 feedback:** "pretty good"; work on the potion effects while they blow up; **no misty effects** (soft gradient
  fireball lobes, smoke puffs, dust ring). Found: the old blow-out's smash (puffs, bubbles) was also playing on top of 273; fixed.
- **Round 274** (keys 1-4, `drawH(top, 'react', 'boom3-<style>')`): the 273 finale with no mist: the blast is a crisp starburst
  (stacked orange, gold, white stars that pop and shrink) + a shockwave line, splinters, embers; potions burst into crisp drops
  (`drop` particles: a highlight, stretched by speed) and glass, and splat on the back wall in their colors, dripping, until the char
  cools. Four bursts: **1. Splash** (a crown of a dozen drops + a splash ring each, all at once), **2. Geysers** (a solid column per
  potion straight up, a fast ripple left to right, falling back as drops), **3. Spikes** (eight liquid spikes snap out and back,
  drops hang a moment then fall), **4. Chain** (the potions burst one after another left to right, pops climbing the scale, then
  the big blast).
- **Round 274 feedback:** the four bursts are "a little too cartoony"; and the "misty" thing was **the glow on the potions** (the soft
  radial glow on each bottle while they shake), not the explosion.
- **Round 275** (keys 1-2): **A. Round 273, no glow** (exactly as seen in 273, including the old blow-out layer, minus the bottle
  glow); **B. Realistic bursts** (`boom3-real`: 273 without the glow, and each bottle's glass shatters into a few shards while its
  liquid goes up in a fine spray of small droplets in its own color, darker and lighter, falling fast; small irregular splashes on
  the back wall run down in thin lines). Lesson: a soft glow on many small objects reads as mist; ask which effect before rebuilding.
- **Round 275 → B (realistic bursts) is the direction**, but **no paint splats on the back wall** (a voice-typing slip first read
  as "I don't really think it's kind of"); make the explosion more satisfyingly impactful.
- **Round 276** (B, key 2; A key 1 unchanged): splats removed. Impact techniques, each a switch (all on; `IMP`, B only):
  **Suck-in** (the cabinet squeezes inward for .12 s before the blast), **White frame** (one white frame with the cabinet's
  silhouette, with a hit-stop), **Camera punch** (a hard downward kick that springs back, then a decaying rumble instead of random
  jitter), **Slow-mo beat** (time at 28% for ~.3 s after the blast so the debris hangs, then snaps back; `TS` scales the clock),
  **Debris lands** (shards and splinters fall to the floor line, bounce and settle with small tinkles, then fade). The boom
  sound gained a sharp crack on top, a sub thump under it and a glass cascade after. Checked: no errors; stills.
- **Round 276 feedback:** "not too bad"; the **slow-mo beat feels like lag** (removed); the explosion **feels like confetti** (the
  fine colored spray, colored fireball lobes, embers); wants **a shockwave explosion, cascading shockwaves**.
- **Round 277** (keys 1-2; 276 as key 3): confetti cut (no colored fireball, no smoke puffs, a third of the embers, five dark drops
  per potion); the blast = a hard white core + crisp shockwaves (a white ring with a warm inner line and a ripple along the floor),
  the camera kicking with each. **1. Center cascade** (five rings from the center, each bigger, thinner, fainter, each a deep whump
  and a kick), **2. Rolling cascade** (a quick ring at each potion rolling out from the middle to both ends, then two big rings).
  Switches left: Suck-in, White frame, Camera punch, Debris lands. Fixed on the way: round 274's starburst block also ran on the
  new modes (`B3S && !REAL`).
- **Round 277 feedback:** "a little awkward, but I like the feeling"; awkward because **all the potions blow up immediately and the
  shockwaves happen after**.
- **Round 278:** each potion now bursts **when the wave reaches it** (`tbOf(s)`): Center cascade: the first ring now reaches the ends
  of the shelf (radius 128 + 36 per ring), and each potion bursts as that ring passes it (a small glass crack each), the others still
  shaking until then; Rolling cascade: each potion bursts with its own ring, rolling from the middle to both ends.
- **Round 278 → LOCKED: 2. Rolling cascade** (2026-11-21). The Alchemy revisit so far: **the potion cabinet** (`drawH(top, 'react',
  'boom3-roll')`, `alchemy.html` key 1): glass doors open the whole time, jostled by each new potion; each potion rises into place
  from the front; add-ons **Ripple hop** + **Glass glint** (on the open doors); finale: the bottles shake violently with the doors
  open and rattling, the doors slam (held beat, a crack), then the doors are blown off and gone, a hard white core, a small
  shockwave at each potion rolling from the middle to both ends (each potion bursts with its ring: shards, a little dark spray),
  then two big rings with whumps; the crest flies and lands; the inside chars and cools; the potion rises out into the recipe.
  Impact: Suck-in, White frame, Camera punch, Debris lands (all on). **Next: a cleanup pass on stills, then the sound** (the
  current sounds are placeholders, not level-matched).
- **Cleanup pass (2026-11-21):** stills at 2.4x of every beat; fixed: the finished potion rose through the "Alchemy 125" header (it
  now rises right of it and arcs into the recipe). Everything else read clean.
- **Round 279: the sound** (`SNDSET`, `UPSETS`, `FINSETS`; old sounds gated by `OLDOK`, a set plays through `playSet` at its gain).
  Auto-leveled at load (`levelSets`: offline render, loudest 50 ms RMS): skill-ups match B, each finale's loudest moment at 1.25x a
  skill-up (A, the old sounds, is not leveled). Skill-up: **A** as it was (~6 events), **B Glass on wood** (a soft knock + one warm
  ting a step higher), **C Slosh and clink** (a slosh, a knock, two close clinks, faint neighbor chatter), **D Bubbly** (bloop,
  set-down, ping: the old Alchemy sound). Finale: **A** as it was (dozens), **B Pressure and thud** (glass rattle faster + three
  rising whums; the slam; silence + one crack tick; a rounded thud with a short crack; soft pops rolling out; two deep whumps; the
  crest; the unlock), **C Minimal** (whums, slam, silence, one big impact + a little glass, unlock), **D Glass cascade** (B with glass
  notes stepping down as the rings roll out). Hear buttons for each. Checked silently: all 16 pairs run without errors.
- **Round 279 feedback:** finale "kind of A", "not feeling these fully"; of A the user likes **the glass rattle** only. **White
  frame removed** from the finale (`IMP.white = false`, switch gone).
- **Round 280: finale sound** (A's exact rattle kept as `rattleA`, plus the slam and the silent beat with one crack tick, then a new
  blast; auto-leveled): **E Wooden boom** (the cabinet booms, hollow and woody, the doors clatter away), **F Glass shatter** (a dense
  burst of breaking glass over a soft low body, little bursts rolling out with the rings), **H Shockwave whooshes** (a punchy thump,
  then a whoosh per ring, rolling outward and deeper). A stays for comparison. Skill-up sound still open (A-D). Checked silently.
- **Round 280 → finale sound A LOCKED** (the original layered set with the glass rattle). Skill-up: D (Bubbly), but the "gain"
  sound is "a little too different or annoying" next to the bubble the user likes (cause guessed: the bell-like sine ping climbing
  into a high, thin range, a different family from the bubble).
- **Round 281: skill-up gain** (D's bloop and set-down kept; a narrow five-note scale that doesn't climb): **D1 Bubble blip** (two
  quick little rising bubbles), **D2 Glass tok** (a round short knock on the glass), **D3 Low marimba** (a warm wooden note an
  octave lower), **D4 Liquid drip** (a soft drip and its lower plop); D as it was for comparison. Auto-leveled; checked silently.
- **Round 282:** "why does it sound like the octave keeps going up instead of more arpeggio-like": the note stepped one scale degree
  higher per point (five in a row = five steps straight up), and D1's blips glided up an octave. Now the gain notes follow an
  arpeggio up and back down over a major chord (`ARP` 0, 4, 7, 12, 7, 4, repeating), and D1's glides are short (x1.25 / x1.7).
  Lesson (sound): a repeated reward note should move in a phrase that turns around (an arpeggio), not climb steadily.
- **Round 283:** "it still sounds like it's going up and up" (five in a row landed on the rising half of the round 282 pattern).
  Now each gain is **itself a quick three-note arpeggio at the same height every point**, alternating two chords (the home chord
  0-4-7, then its relative minor -3-0-4), so nothing climbs across points: D1 bubble blips, D2 glass toks, D3 low marimba, D4 drips
  (the round 281 versions kept in the code as D1old-D4old). Lesson: "arpeggio-like" meant a broken chord inside each sound, not a
  melody across points.
- **Round 283 → D4 LOCKED. ALCHEMY REVISIT DONE (2026-11-21, rounds 265-284, `docs/mockups/alchemy.html`, opens on the locked whole):**
  - Base: **the potion cabinet** (an apothecary cabinet, dark wood, brass crest, two glass doors on brass hinges that stay open past
    square); each point a potion (its own shape and color, a wax seal) rises into place from the front, squashes and rocks; the
    doors swing in a little and the cabinet bobs (door mode `react`).
  - Add-ons: **Ripple hop** (neighbors hop outward in a wave), **Glass glint** (a glint sweeps the open doors' glass).
  - Finale (`boom3-roll`): the bottles shake violently (doors open, rattling); the doors slam (held beat, the cabinet swells,
    light at the seams, a crack); suck-in; the doors are blown off and gone, a white core, a small shockwave at each potion rolling
    from the middle out (each bursts as its ring goes: shards, a little dark spray), two big rings, camera punch, debris falls and
    settles; the crest flies and lands; the inside chars and cools; the potion rises right of the header and arcs into the recipe.
    No white frame, no slow-mo, no potion glow, no splats.
  - Sound: skill-up **D4** (a bubble bloop, a soft set-down, a quick three-note arpeggio of soft drips at the same height each
    point, alternating two chords); finale **A** (the original layered set: glass rattle speeding up + whums, slam, crack, the
    layered blast, rolling cracks, whumps, the crest, the unlock).
  - Lessons: read the old rounds before pitching a revisit (my first pitch repeated scrapped ideas); no bar-wide stretched objects;
    the user's "misty" was the glow on many small potions; "confetti" = many small colored particles; a cascade of crisp shockwaves
    landed where fireballs and starbursts didn't; sync each object's burst to the wave that reaches it; slow-mo reads as lag; the
    white frame was dropped; a repeated reward note should be a small arpeggio inside the sound, not a melody climbing across points.
- **Next:** revisit Tailoring (one profession at a time), then 1.4.0 item 3 (the Create All pile); maybe a crate-themed First Aid
  craft ring (ask).

## Tailoring revisit (2026-11-28, from round 285; page `docs/mockups/tailoring.html`, self-contained)

- **Tried before (rounds 118-123), not to re-pitch:** clothesline (the locked pick), cloth bolt unrolling, clothes rack,
  measuring tape, loom, pincushion, ironing board; finales gust-and-fold, pegs into a basket, snip-and-fold, twirl into the
  garment. The craft ring owns the spool and the plucked thread.
- **The user's direction:** "a machine at work"; only new ideas (no old pick rebuilt).
- **Pitch (round 285):** A Sewing machine, B Cutting press, C Dye hoist, D Carding drums; **picked A and D**.
- **Round 285 (built):** both on one work table, the machine at its left end, the recipe icon at the right:
  **A. Sewing machine** (black with gold lines, no spool; two silk panels come over the table's end and under the needle,
  the sewn length with a straight gold seam runs right as the fill; six strokes a point, the cloth feeds between them;
  finale: it races and hops, a held beat with a thread glint, the sewn length is yanked off like a tablecloth trick into
  the recipe, the machine jumps and lands). **D. Carding drums** (a drum carder on a wooden side board: a tuft drops in
  from above onto the tray each point, the crank turns once, the fleece web with straight fibers grows along the table;
  finale: the crank spins up as tufts pour in, a held beat, the web tears free and rolls itself up, the roll leaps into
  the recipe). First-pass sounds (needle strokes over a whirr / a woolly whoosh, each with the level three-note gain),
  auto-leveled; Zoom (real size, 2x, 3x) and `goTo(t, fam, moment, gap)` for stills.
- **Round 285 → "a little too busy"**: too many parts (a machine + table + cloth; drums + stand + tray + tufts). The user
  asked for new, simpler ideas (kept on the page as hidden refs `oA`, `oD`).
- **Pitch (round 286):** two or three parts, one motion a point: A Tailor's shears, B Knitting needles, C Pleater,
  D Button press; **picked shears, knitting and button press**.
- **Round 286 (built; page letters A-C):** **A. Tailor's shears** (red linen with a dashed chalk line; one snip a point,
  the lower blade under the cloth, the cut halves behind; finale: open wide and tremble, hold, one hard snip through, the
  halves spring apart, fold and fly into the recipe), **B. Knitting needles** (a red/cream striped scarf grows along the
  bar; the working needle dips, wraps and pulls back; finale: faster clicks, hold crossed, cast off, the needles fly up,
  the scarf flicks into the recipe), **C. Button press** (a green coat front and a small lever press; one brass button a
  point, then a hop; double-breasted past 25 points; finale: the lever bears down, a hard clamp, the press flies up, the
  buttons glint left to right, the coat flies into the recipe). Sounds: one soft foley + the level gain each.
- **Round 287** (user: "I like B the most of the 3 and like C's button animations"; pitched four ways to bring C into B,
  the user picked "Rows set like buttons"): **D. Knit rows set like buttons** = B's scarf and needles; each point the
  needle dips, wraps and pulls, then the new rows drop in from just above, squash as they set (glow, ring, glint, a
  small kick) and the needles hop forward to the new front like the press. Finale: B's faster clicks, hold, cast off,
  then C's cascade (every row block glints and hops left to right with a ring), the scarf flies into the recipe. Sound:
  tok + a soft woolly thump with a small bright note + the gain; finale finK + C's falling note cascade. Shown: B and D
  (A shears and C press hidden as references).
- Round 287 verdict: the user did not like D, but **keep D's ring shockwave and set sound in mind** (not the rows
  dropping in). **B (knitting) is the base**; polish it. Main ask: **make it feel more like a progress bar**.
- **Round 288** (pitched four bar-feel ideas, the user picked three; each is B plus one idea, B shown for comparison):
  **E. Framed track** (a dark rounded trough with the gold hairline, faint empty stitch slots, a light fill edge at the
  scarf's front; the hairline brightens in the build-up and flashes at the cast off), **F. Point markers** (one brass
  stitch marker a point on the bar's top edge ahead of the scarf; each pops off with D's ring shockwave and D's set
  sound, `upM`), **G. Shrinking yarn ball** (a red yarn ball at the bar's end is what's left; it shrinks and rolls as
  the scarf grows, used up at the cast off with a ring and fibers, a fresh one drops in). Pitched, not picked: a ghost pattern (the stripes to come as a faint chart).
- Round 288 verdict: **E + F together** (user: "Lets add F to E"); also asked for additions for cleanup, use of space
  and uniqueness, and **a much better needle animation**.
- **Round 289**: **H. Framed track + markers** (E's trough + F's markers, ring shockwave and set sound `upM`). Add-ons
  as toggles on H (the user picked all four): **Fringe ends** (cream tassels at the cast-on end; a matching fringe
  grows at the cast off), **Pattern band** (small cream crosses on red in straight rows instead of stripes), **Next
  marker lit** (the next marker glows gold, the rest dim; past 25 points only every 5th, larger), **Taller stage**
  (needles 1.45x, header 14 px higher, the cast-on end hangs down over the trough's left end). Needles: pitched four
  motions (real knit stroke, clacking pair, live stitches on top, baton twirl); the user asked which reads most
  satisfying; recommended and built **the real knit stroke** (stab into the front loop, wrap, lift the new loop off
  while the left needle tips forward to hand it over; the loop pops onto the marker beat) as a toggle.
- Round 289 verdict: **Next marker lit: keep** (now on by default). The knit-stroke needles "don't seem different than
  the one on H"; **needle motions must differ drastically from each other**. Fringe, pattern and taller stage: no
  verdict yet (toggles stay, off).
- **Round 290** (needle choice on H, next to B's dip and wrap): **Clacking pair** (hinged at the knobs, the tips snap
  shut twice a point with a glint, the rows join on the second clack), **Live stitches on top** (the holding needle lies
  flat over the front carrying cream loops; the working needle swings down in an arc, dives through, lifts a loop onto
  it, a small ring), **Baton twirl** (crossed upright at the front, the pair hops and spins a full turn, landing on the
  new front with a flick of fibers), **Lunge** (held together like a rapier: wind back over the knit, thrust into the
  front with speed streaks, a ring and a kick, recover). Each finale runs its own motion faster and faster and holds its
  moment of tension (`NHOLD`). The knit stroke toggle was removed (code left in).
- Round 290 verdict: **the clacking pair**, but "a little too janky".
- **Round 291**: the clacking pair smoothed (`needlePose` 'clack'): a longer beat for it (0.8 s instead of 0.5), an eased
  open, a quick snap with a tiny rebound, a smaller second open and snap, a dip of the pair on each snap, a rest while
  the rows join (after the second snap) and the pair slides on, then an eased return. Sound `upC`: two soft wooden
  clicks on the snaps, the marker's set (thump + small note) at the pop, then the gain. H now opens on the clacking
  pair with Next marker lit. Fixed: the page's auto-leveling had failed since round 285 (`upD` started a noise at
  -0.02 s, which an OfflineAudioContext refuses), so every sound played unleveled until now; finales were about 2x too loud.
- Round 291 verdict: smoother, but "just the ends tapping each other instead of making a knitting motion".
- **Round 292**: the clacking pair rebuilt as **a real knit stitch** with its clacks where the needles cross: the right
  needle stabs in behind the left one's front stitch (they cross: clack 1), wraps the yarn (one small loop of the tip),
  pulls the new loop back out in front (they uncross: clack 2, a small kick), the left needle tips forward and the old
  stitch slips off into the knit (the rows join at .5-.68 of the 0.8 s beat, the marker pops at .66), both ease back.
  The wrists (knobs) follow the tips a little. `upC` clicks moved to the crossings (0.10 s, 0.32 s), the set at 0.53 s.
  Finale hold: crossed and wrapped (`NHOLD.clack` .25).
- Round 292 verdict: "much better", not quite there; asked what was off, the user picked **the knit doesn't react**.
  Also asked for **a yarn ball idea: yarn running to the needle** that goes into the scarf.
- **Round 293**: the knit reacts (clacking pair only): the pull-through tugs the front rows (last ~9 px) up 2.6 px and
  stretches them; the slip-off drops them back with a small downward bounce. New add-on **Yarn ball + strand** (on by
  default): a small soft red ball past the bar's right end; a thick red yarn strand (2 px, a light highlight; not the
  craft ring's fine thread) sags from it to the working needle's tip; each stitch's wrap pulls it taut and rolls the
  ball; it trembles in the build-up, snaps at the cast off (red fibers) and reattaches when the needles come back.
- Round 293 verdict: **keep both** (the tug and the yarn strand), improve both. Strand: "maybe the placement is off,
  need better use of space"; wants little cross-over but readable (not too short or small). Knit reaction: unsure how;
  from four pitched, picked pulse back, fresh stitch glow, spring edge.
- **Round 294**: yarn ball place choice (`YPOS`): **on the bar's end, to the hand** (new default: a bigger ball, r 8.5
  shrinking to 7, sitting on the trough's right corner; the strand runs to where the right hand holds the needle, 38%
  up from the tip, so it passes above the markers without touching them) vs past the end, to the tip (round 293).
  Knit reaction toggles (`RX`, clacking pair, combinable): **front tug** (kept, on), **pulse back** (one bump of lift
  runs from the front back to the start), **fresh stitch glow** (the new point's span lights cream, then cools),
  **spring edge** (the scarf squeezes ~2 px toward the needles as the loop pulls, springs past its mark and settles; the
  needles and markers follow).
- Round 294 verdict: **keep front tug, pulse back and fresh stitch glow** (now all on; spring edge dropped from the
  panel, code left). Yarn: "on the left side attached to the left needle", but keep the tug from the right needle.
- **Round 295**: yarn place **left** (new default): the ball (r 8.5 shrinking to 7) sits on the trough's left corner over
  the start of the knit; the strand runs just above the knitted part, drapes over the left needle (55% up from its
  tip, a contact point) and on down to the right needle's tip, so the right needle's wrap still pulls it taut and rolls
  the ball (pulled toward the work). Slack kept small (sag 3.5 → 0.8) so it never lies on the knit. The other two
  places stay as choices. It never crosses the markers.
- Round 295 verdict: yarn on the left, but "a little busy"; from four calming ideas the user picked **strand to the left
  needle only**.
- **Round 296**: the strand ends at the left needle (55% up from its tip): one clean line from the ball on the left
  corner. The left needle's slip-off (u .44-.72 of the 0.8 s beat) now tugs it taut and pulls and rolls the ball;
  slack sag 3.5 → 0.5. Not tried: a thinner strand, a smaller ball on the floor, fewer knit reactions.
- Round 296 verdict: back to **the ball on the bar's end** ("I still like that better"), a little higher so the strand's
  tugs don't overlap the markers (ticks).
- **Round 297**: yarn place `above` is the default again: the ball raised 6 px above the trough's right corner (r 8.5
  shrinking to 7), the strand to the right hand **55%** up the working needle (was 38%) with less slack (sag 3.5 → 0.6
  when taut), so it stays clear of the markers even at full slack and in the finale's tremble.
- Round 297 verdict: the yarn sits right; now improve the ball itself and add animation. From four pitched (wound look
  + bowl, tug hop and spin, two balls for stripes, finale unspools), picked **tug hop and spin** and **finale unspools**.
- **Round 298**: the ball: each tug it hops up ~3 px toward the needle (the strand's start follows), turns 1.4 rad over
  the pull (its wraps visibly roll) and lands with a small squash; it still shrinks with progress. Finale: it spins up
  faster and faster (t³) through the build-up, stops dead for the held beat (a tiny tremble), then at the cast off it
  unspools its last bit in 0.3 s (a ring and a fan of red fibers flicked up and left) and a fresh full ball drops in
  from above at 2.9 s with a landing squash (from above, clear of the recipe icon). The strand stays off from the cast
  off until the needles have landed (3.3 s).
- Round 298 verdict: hop and spin fine; **the finale comes later**. Clean up the page's panel to the kept settings. The
  user wanted **different graphics for the ball itself**, not only animation.
- **Round 299**: the panel shows only the kept design (option "Knitting (kept design)" = H with the clacking pair, Next
  marker lit, front tug + pulse back + fresh stitch glow, yarn ball on the bar's end to the right hand); option, add-on,
  needle, yarn-place and reaction rows removed (their code stays; dropped for good: fringe, pattern band, taller stage,
  spring edge, the other needle motions, the left ball, the past-the-end ball). New row **Yarn ball look**: Current
  (gradient + ellipse wraps), **Wound criss-cross** (three crossing layers of straight wraps that slide as it turns, dark
  rim, faint fuzz, a loose tail end on the floor), **Yarn cake** (a center-pull cake: a short drum with straight
  diagonal wraps sliding round its side, a flat top of wound rings, a center hole), **Chunky two-tone** (fat red and
  cream bands crossing, marled like the scarf, a dark icon-style outline, one highlight).
- Round 299 verdict: **Chunky two-tone** ("looks much more 3d with the animation"); the look row is removed, chunky is
  the ball. Kept design at this point = round 300's page.
- **Cleanup pass (round 300)**, zoomed stills at 5, 15 and 50 points (skill-up, five in a row, the last point before
  the unlock): the only collision found: on the last stretch the right needle's knob ran into the yarn ball. Fix: the
  ball rises out of the way (up to 20 px, eased over the last ~75 px of the bar); the strand follows. Everything else
  clear: the header, the markers (every 5th at 50 points), the strand above the markers, the recipe icon. The finale
  was only glanced at (parked for later).
- **Round 301, skill-up sound** (the user picked all four pitched; current as A). The 0.8 s beat: snaps at 0.10 and
  0.32 s, the marker pops at 0.53 s; notes from a pentatonic scale, varied each point; all auto-leveled to upA.
  **A** `upC` (two soft wooden clicks, the marker's thump + small bright note, the gain), **B. Wooden duet** `upKD`
  (the clacks tuned low then a fourth higher like bamboo needles, a felt puff + little bell at the marker), **C.
  Knitter's rhythm** `upKR` (click-clack-click at 0.10/0.20/0.32 s, then a soft swish of yarn pulled taut), **D.
  Marker chime** `upKC` (quiet clicks; a brass ting at the pop that climbs a 10-step scale as the bar fills), **E.
  Woolly pluck** `upKP` (felted thumps, no clicks, a warm kalimba-like pluck). Panel row "Skill-up sound": a click
  plays it once and sets it for the playback.
- Round 301 verdict: **B. Wooden duet**, but "the sound goes up and up too fast". **Round 302**: B's clack notes and
  marker bell no longer climb the scale point by point; they wander around one home note (offsets 0, 2, 0, -3, 2, 0,
  -5, 0 semitones, an 8-point cycle), so repeats vary without rising. B is now the default sound on the page.
- Round 302 verdict: likes B's sounds, but "too much going on?" or the wood and the ding too far apart; keep the
  sounds. B has four moments in 0.8 s (clack, clack, puff + bell, the three-note gain) with ~0.2 s between the second
  clack and the ding. **Round 303**: B as is plus **B2 One ding** `upKD2` (no puff or bell; the gain is the ding, at
  the marker pop 0.53 s), **B3 Closer together** `upKD3` (all kept; puff + bell at 0.42 s right after the second clack,
  the gain at 0.48 s; the sound now leads the marker pop a little), **B4 Wood in the back** `upKD4` (B's timing, the
  clacks half as loud and shorter so the bell and gain lead). The panel row now shows only B and its variants.
- Round 303 verdict: "closer together" meant **closer sound-wise** (tone, pitch), not timing; and bring back **the
  original yarn-placed sound** (round 291's soft thump + small bright note after the clacks) in place of B's puff and
  bell. **Round 304**: **B5** `upKD5` = B's tuned, wandering clacks + A's thump and bright note at the marker pop,
  tuned as one family (the bright note = the high clack an octave up, 880 Hz at the home note as in A; the gain a fifth
  above the high clack). B5 is the page default; B, B2, B4 kept for comparison (B3 dropped from the panel).
- Round 304 verdict: **B5 locked** as the knitting skill-up sound (the panel row removed). The user says the sound they meant "has not been changed yet".
- The sound meant: **the three soft point notes after the thump** (the level gain arpeggio, unchanged in every option
  so far). **Round 305**: B5's body as `b5(i, style)`, the point notes in five styles at 0.64 s, pitches still the level
  two-chord arpeggio a fifth above the high clack: **A** as is (`upKD5`, three sines gliding down a little), **B
  Marimba** `upKM` (short round triangle bars, no glide, wooden like the clacks), **C One warm note** `upKW` (a single
  soft wooden-bell note: sine + 2nd and 3rd partials), **D Two-note rise** `upKT` (two notes a fourth apart, the
  clacks' own interval, an octave up), **E Yarn pluck** `upKY` (two soft plucked twangs). Panel row "Point notes".
- Round 305 verdict: **B. Marimba** point notes (now the page default). The user asks whether the whole sound is too busy for players.
- **Round 306**: my view: fine for one skill-up, busy on repeats (~7 notes in 0.8 s; the bright note and the marimba
  both act as the ding). Built **B. Marimba, lighter** `upKL` next to the full marimba `upKM`: no bright note at the
  thump; on quick repeats (another point within 1.5 s) one marimba note instead of three. A single skill-up sounds
  almost the same. In the addon, batches also fold the skill-up under the craft sound (style guide "Sound").
- Round 306 verdict: **Full marimba** (`upKM` = B5 + marimba point notes) is the locked knitting skill-up sound; the panel row is removed. Next: the finale (parked earlier).
- **Round 307, the finale** (pitched four: bind-off run, wrap the icon, fold into a square, ball reels it in; the user
  picked the first two; the cast off stays as A). Page row "Finale" (`FIN`, `finX`); per-finale length `FIN_FD`.
  **B. Bind-off run** (4.0 s): A's build-up (stitches faster and faster) and held beat; at 1.85 s the clacking pair
  races back from the front to the start over 0.8 s, leaving a cream bind-off edge along the top of the scarf, a ring
  shockwave and a small kick at every marker spot it passes; the needles land at the start with a hop (ready for the
  next round); the bound scarf flies into the recipe 2.7-3.1 s. **C. Wrap the icon** (3.6 s): a glow sweeps along
  the scarf faster and brighter (0-1.5 s), the whole scarf glows in the held beat; then the scarf peels off from its
  start and winds clockwise round the recipe icon (1.85-2.6 s, a striped band up over to the icon's top, 1.1 turns),
  tightens with a pop (ring, kick) at 2.6 s, the recipe closes at 2.75 s. Both keep the ball's unspool and drop-in.
- Round 307 verdict: neither fully liked; **"the wind up is weird: the sticks are winding up, not really doing anything
  for the animation"**. Ran `wow-design-ideas`: the build-up must act on the scene itself. Pitched four stories (snap
  the yarn, ball bursts, shockwave lift, blocking press); the user picked **shockwave lift** and **blocking press**.
- **Round 308**: the needles no longer speed up in these finales (`finX` draws them for the whole finale). **D.
  Shockwave lift** (3.6 s): the pulse runs back along the scarf again and again, faster and higher (`scarfWarp`, each
  column at its own height), while the whole scarf rises ~6 px and glows, its shadow in the trough; the needles hold the
  front and rise with it. Held beat: it hangs taut, trembling, one glint. Payoff 1.85 s: a cascade of nine ring
  shockwaves left to right, each stripe bouncing as its ring reaches it, the needles thrown up; 2.3-2.75 s the scarf
  flips once on its way into the recipe. **E. Blocking press** (3.9 s): the needles lift out of the way; 18 blocking
  pins (brass heads, steel shanks) slam into the top and bottom edges faster and faster, thin steam streaks rise more
  and faster; an iron (real proportions, ~40 px) slides in and hovers with a glint in the held beat; at 1.85 s it slams
  down (a big ring, a kick, steam bursting out to both sides) and presses along the whole scarf, which comes up flat
  with a light sheen gliding across; the iron lifts away, the pins pop off and fly away, the scarf flips into the
  recipe (2.55-2.95 s), the needles drop back. B and C removed from the row (code kept).
- Round 308 verdict: neither liked. "It doesn't have to follow the wind-up process one-to-one, it was a guideline; do
  what makes sense for the profession." Pitched four knitting-native endings (hold it up, pattern reveal, tie with
  yarn, quick finish); the user picked **hold it up** and **quick finish**.
- **Round 309**: **F. Hold it up** (3.3 s, no build-up): the needles move to the scarf's two top corners and hold it
  up like two hands; it rises 13 px out of the trough (22 px crossed the header), hangs with a slight sag and a gentle
  sway, its shadow below; a soft shine runs along it with a few sparkles; at 1.85 s the needles let go upward, it folds
  into a neat bundle and drops into the recipe (2.3-2.65 s); the needles come back at the start. **G. Quick finish**
  (2.0 s): the cast-off edge zips right to left in 0.35 s with the needles riding it, a quick run of brass glints at the
  marker spots, the needles flick up, the scarf slides off the bar's end into the recipe, which glows as it takes it in
  (0.55-1.15 s); the needles drop back. D and E removed from the row (code kept).
- Round 309 verdict: **G. Quick finish**; improve it. Picked all four refinements pitched.
- **Round 310** (G, 2.3 s): **a held beat** 0-0.3 s (the needles pull back 5 px and up 3, freeze, a glint), **the zip**
  0.3-0.65 s with **a ring run** (the ring shockwave at every marker spot it passes, right to left, a small kick each),
  the needles flick up; **the drape** 0.8-1.45 s: the scarf moves right and each column past the bar's end bends down
  (a 7 px dip, rotating, shrinking) and up into the recipe, the tail's last columns flicking up as they go; **the
  gulp**: the icon swells wide then rebounds tall (drawn scaled over itself, never smaller), a ring bursts from it and
  the garment pops at 1.5 s; the needles drop back at the start 1.6-1.95 s. Fixed with it: the yarn ball's unspool
  (it played after the finale ended): in G it spins up through the beat, unspools during the zip (0.35 s) and a fresh
  ball drops in at 1.55 s (`U0`, `U1`). F removed from the row.
- Round 310 verdict: better, but the scarf animation didn't look good (drawn as separate columns that each tilted, it
  broke up like sticks). The user picked **a smooth ribbon flick**. **Round 311**: the scarf is one continuous cloth
  band pulled along a path: the bar, then an arc up over the bar's end (its peak ~58 px easing to 36) and down into the
  recipe; drawn in short stroked segments (a dark edge, red, cream stripes as 19.2 px dashes anchored to the material,
  thin dark cross-bars every 3.2 px for the stitch columns), narrowing to 45% as it goes into the icon.
- Round 311 verdict: still not liked. Asked what the scarf should do; the user picked **a straight slide in**.
  **Round 312**: the scarf slides right as one solid piece (with its cream cast-off edge), eased in, from 0.8 to 1.45 s;
  everything past the recipe icon's left edge is hidden, so the icon swallows it, glowing as it does; then the gulp.
- Round 312 verdict: better, but "feels lacking"; asked for add-ons. Pitched four, the user picked all.
- **Round 313** (G's add-ons, toggles in the panel "Finale add-ons", all on; `FA`; G now 2.8 s): **Speed lines** (live
  red and cream fiber streaks trail the slide, random lengths and speeds, fading), **Frame light run** (a bright light
  chases the scarf along the gold hairline top and bottom, then the whole frame flashes and settles), **Garment reveal**
  (on the gulp the gloves pop up big above the icon with a spin and a sparkle, then settle back in), **Markers reset**
  (the next recipe's markers drop back onto the rim one by one left to right with tiny ring clinks, the first lit). A
  "Play the finale" button. The Finale choice row is gone (G is the finale).
- Round 313 verdict: keep **frame light run, garment reveal, markers reset** (speed lines dropped, `FA.speed` 0); the
  finale motion is locked: **G** with those three. Next: the finale sound.
- **Round 314, finale sound** (led with one design against the placeholder, per wow-design-ideas: one sound per beat,
  the skill-up's family): **B. Foley + marimba** `finG`: a soft wooden tock at 0 s (the needles pull back), silence
  through the held beat; the zip at 0.3 s = a soft band-passed cloth zip under a quick falling five-note marimba run
  (the ring run, right to left); the slide at 0.8 s = a soft low-passed cloth swish; the gulp at 1.5 s = a warm woolly
  thump (110 Hz sine + low noise) with a marimba chord a fifth above the clacks and a faint bell (the garment reveal);
  the markers reset at 1.8 s = three quiet rising marimba notes (the unlock at the module's level). Auto-leveled to
  1.25x a skill-up. Panel row "Finale sound" (A placeholder `finK`, B `finG`).
- Round 314 verdict: likes B; the markers-reset sound should be **the zip's run backwards** (fast, tak-tak-tak, rising). Done: the same five marimba notes reversed (-3, 0, 2, 5, 7 semitones over 880 Hz), 0.065 s apart from 1.72 s, replacing the three rising notes.
- **Round 314: finale sound locked.**

### Tailoring revisit DONE (2026-11-29, rounds 285-314; `docs/mockups/tailoring.html`, opens on the locked design)
- **Base (kept design, option "Knitting (kept design)" = H):** a red and cream striped scarf knits into a dark rounded
  trough with the gold hairline; one brass stitch marker a point sits on the rim ahead of the scarf, the next one lit
  gold (past 25 points every 5th, larger). Each point (0.8 s) the **clacking pair** makes a real knit stitch: the right
  needle stabs in behind the left (they cross: clack), wraps, pulls the loop back out (they uncross: clack), the left
  needle tips forward and the stitch slips off; the knit reacts (**front tug**, **pulse back**, **fresh stitch glow**);
  the marker pops with a ring shockwave. A **chunky two-tone yarn ball** sits just above the bar's right end, its strand
  to the right hand (55% up the working needle, clear of the markers); each tug it hops, turns and lands with a squash;
  it rises out of the needles' way on the last stretch.
- **Skill-up sound** `upKM`: B5 (two tuned wood clacks, low then a fourth higher, wandering around one home note on an
  8-point cycle; the yarn-placed thump + bright note an octave above the high clack) + **three marimba point notes**
  (the level two-chord arpeggio, a fifth above the clacks).
- **Finale G, the quick finish** (2.8 s): a held beat (the needles pull back, freeze, a glint), the cast-off edge zips
  right to left with a ring shockwave at every marker spot, the needles flick up; the scarf slides straight off the
  bar's end as one piece and the recipe icon swallows it (glowing), then gulps (swells, rebounds, a ring); add-ons:
  **frame light run**, **garment reveal** (the gloves pop up big with a spin and a sparkle), **markers reset** (the next
  recipe's markers drop back one by one); the ball unspools during the zip and a fresh one drops in; the needles come
  back at the start.
- **Finale sound** `finG`: a soft wood tock, silence, the zip (cloth zip + a falling five-note marimba run), a cloth
  swish, the gulp (a woolly thump + a marimba chord + a faint bell), the markers reset (the zip's run backwards,
  rising). Auto-leveled at 1.25x a skill-up.
- **Lessons:** (1) "Simpler" meant fewer parts, one motion a point (round 285's machines were too busy). (2) The user
  combines liked pieces from different options ("add F to E"); offer it when two options each have a liked part.
  (3) Needle motions must differ drastically, and a "knitting motion" means the needles cross and a loop is pulled
  through, not tips tapping. (4) The knit must react to the work (tug, pulse, glow). (5) Finale formula is a guideline:
  winding up the tool "doesn't do anything"; the user picked a short, profession-true ending (a quick cast off). (6)
  A cloth band drawn as tilting columns breaks up like sticks; draw cloth as one piece (here, a straight slide won).
  (7) The page's auto-leveling had silently failed from round 285 to 291 (`noise` at a negative time); check
  `GAINS` after adding sounds. (8) Voice-typed "the sound behind the ding" took three questions to place; describe the
  candidate sounds by when they play.

## Build: the crafting Ring (1.4.0 step 6, started 2026-12-02; Alchemy first as the proof of concept)
The user: build one profession's ring, test it in game, then apply all the others at once. **Alchemy BUILT, not yet
tested.** `CraftRing.lua` (ns.CraftRing), driven by Craft.lua (Start/Done/Cancel/Finish); a profession with a KIND plays
on the ring, the rest keep 1.3's beats beside the cast bar until they are built.
- The ring (the mockup's `ringBatch`, r 26): a dark disk (r+15, #06080c .95), the recipe icon in the middle with the
  item-slot border, a 5 px track (white .12) and the fill in the profession's color with a glow, a white head dot with
  a light glow, the time left under it (r+22), the recipe's name when made; a Create All: an outer 2.5 px ring at r+9
  filling gold and "2 / 5" (r+36). Made: a 7 px white flash fading over .3 s and a ring burst (2r, .5 s). It stays
  .9 s after the batch's last item. It sits at the centre of the game's cast bar, which is made transparent (alpha only,
  hooks on OnEvent/OnUpdate/OnShow; never hidden or moved; left alone in Edit Mode) and restored after.
- Alchemy = phase 2b A "Boil over + bubbles", Polish "3 for all" (beats .2 / .42 / .64), fill "as picked" (smooth),
  ring "as picked" (the 11 px glass tube, 8 px liquid): the tube with its edges, the purple liquid glowing more on each
  beat, its sloshing end, bubbles drifting inside, the boil livelier each beat, vapor wisps and bubbles off the head
  (the page's per-frame rolls turned into the same rate at any frame rate), at .86 the foam puff and the foam rising over
  the head; made: magenta, a glow flash in the middle, the ring's glow, a shine and the cork off the top, the foam
  settling. Sounds: the 1.3 files (AlchClink at the start, AlchGlug on the beats, AlchFoam at .86, AlchCork; Q copies
  on items 2-3, silent beats from the 4th), as the page plays them.
- Not done yet: the other nine professions; the Professions window's own overlay cast bar (retail's
  `OverlayPlayerCastingBarFrame`; check whether Forever has one when the window shows a locked bar).
- First in-game pass (the user, 2026-12-02): starts and stops right, "a little pixely" (the 48-segment line rings showed
  ticks at the joins and jagged 1 px edges). Now the rings are textures (`tools/gen_textures.lua` CR*: one per radius
  and width, 256 texels shown 82 px) and the parts are cooldown swipes of the same textures (reversed, set back by
  f x a long duration each frame); lines stay only as a fallback if the swipe API is missing. Not yet tested.
- Second pass (2026-12-02): the cooldown swipe drew nothing on Forever (only the whole rings and the bubbles showed). The
  parts are now two left-half ring textures (`CR*H`) turned (SetRotation) inside two clip frames, one per half of the
  ring (each texture on a child frame of its clip; element frame levels 3 apart). Not yet tested.
- **Tested OK in game (the user, 2026-12-02: "looks pretty good")**: the fill, the Create All ring and count, the made
  ring with the recipe's name. Next: the other nine professions at once, on the same elements (a kind each).
- **Batch of rings (2026-12-02, one commit each, preflight-clean, NOT yet tested in game):** Leatherworking (punches,
  dashed stitch, burnished), Tailoring (spool, plucked thread, scissors), Engineering (wrench in 3 turns, starts up),
  Cooking (pan tosses the food 3 times, heat fill), Enchanting (phase 2b F: motes draw a triangle on EC .3/.44/.58 with
  EnchChime1-3; made: a second triangle makes a star, it turns a sixth while the lines flash, the motes spiral into the
  item; halo ring + 6 twinkles, then a center glint + ring, EnchPing). Test: Professions page "Every crafting ring" →
  Show all (plays each built ring 4.5 s apart); single ones via "Crafting to test" + Test craft (3 s cast).
- **Left:** First Aid (phase 2b E, craft-compare.html ~1510-1534; AidTapA/B, AidDone exist), Blacksmithing (F, ~1110-1152;
  SmithTap/Hiss/Clang exist), Smelting (K, ~1700-1753) and Disenchanting (H, ~1800-1875): these two need detection in
  Craft.lua (a cast in the Mining window → kind "Smelting"; spell 13262, no window → "Disenchanting"), maybe new sounds
  (render-media.html), and entries in GatherPage's CRAFTS list. Professions without a ring keep the 1.3 work beats.
  Not reviewed yet by the wow-addon-reviewer agent (the batch).
- **User notes after the batch test (2026-12-02):** all five look right. Engineering: the crank must be a quick crank at the
  start of each chunk, not a slow swing stretched over the cast. **Rule (the user): an action (a crank, a toss, a punch,
  falling rocks in Smelting...) plays at the same speed on any recipe; a long cast only adds time between actions; ask
  the user when a design could stretch one.** Done: beats take `sec` (a fixed offset) or `when(T)`; Engineering's swing
  .25 s + back .15 s; Cooking's tosses .48/.48/.9 s (the third still lands at the end); Leatherworking's punch jumps .3 s
  and its stitch .3 s ending at the end. Left as they were (progress, not actions): Alchemy's foam rise near the end;
  Tailoring's plucks and Enchanting's lines were already in seconds.
- Tests play at real speed: a real craft remembers its cast time per profession (`DopamineLootCharDB.castT`); Test craft and
  Show all use it (3 s until that profession's first real craft). Recipes differ in cast time; the ring always uses the
  cast's own.
- **The last four rings (2026-12-02, one bundled pass, NOT yet tested in game):**
  - Blacksmithing (phase 2b F, hammer + heat): the hammer over the top right lifts (.27 s), comes down (.12 s) and
    swings back (.18 s) at .25/.5/.75 and on the CLANG (fixed seconds); each blow forges its third white-hot (3 layered
    half rings, cooling to dark red over 1.4 s), sparks off the top, a fan along the curve, embers, the bellows flare.
    Made: white-hot, the burst of 26 sparks + shockwave, the cooling wave round from the top with steam. Sounds:
    SmithT1-3 (new, rising), SmithClang + SmithHiss.
  - First Aid (phase 2b E, splint + heft + relief): sticks laid in (.45 s), three linen ties at .3/.46/.62 (AidTapA/B/C,
    C new) with dust puffs and a jolt; made: a double tug, the knot, a glint, the warm breath and motes, AidDone.
  - Smelting (phase 2b K): a cast in the Mining window (Profession() maps Mining -> "Smelting"). The mould (dark band)
    under a hopper; the cast in 5 heat bands (white-hot at the spout at the top, cooling along the ring; layered half
    rings stand in for the page's gradient); each beat (.25/.5/.75): the bellows flare (-.18 s), ore drops in (-.22 s),
    the glug (SmeltGlug1-3, new), a splash, sparks, the lurch (.3 s, fixed) and a bright wave back along the metal.
    Made: the mould cracks away in 10 pieces, the cast cools to copper from the far end; SmeltClatterTink (new).
    Deliberate difference: the page's small "pop" scale of the ring on each beat is left out (the elements can't scale).
  - Disenchanting (phase 2b H): spell 13262 (no window). The item is the one clicked while the spell targets (hooks on
    Use/PickupContainerItem; else the cast's icon); its icon is hidden and drawn as 8 x 8 slices (SetTexCoord) that
    burn violet and vanish from the edges in (beats .3/.5/.7, a .3 s chunk each, DisCrackle new), embers into the ring.
    Made: 26 embers spiral in, the remains collapse to a point, the pop (ring, glint, sparks, DisStormPop new), then
    the dust (Strange Dust's icon) appears. The made ring shows the item's name.
  - New sounds rendered with `tools/render-media.html` (added to its SOUNDS + QUIET) at the mockup's levels, like the
    other craft sounds (beats -12..-22 dB, the Smelting/Disenchant finales ~-11 dB; the anvil CLANG stays the loudest).
  - The Professions page's "Crafting to test" lists Smelting and Disenchanting too.
- **Tested OK in game (the user, 2026-12-02, Show all: "everything was looking pretty good").** Not yet seen: a real disenchant (the clicked item's icon and name) and a real smelt.
- Real disenchant (the user, 2026-12-02, Rough Boomstick): it burned the spell's icon, not the item: the bag-click hooks never fired (bag addons click securely). Now the item comes from ITEM_LOCK_CHANGED (the game locks it for the cast), before or just after the cast starts (`ns.CraftRing.SetItem`). Smelting real: OK. To retest: a real disenchant.
- Second real try (2026-12-02): still the spell icon (the lock event alone didn't do it). Now three ways at once, the first wins: UNIT_SPELLCAST_SENT's target name -> GetItemInfo's icon; a scan of the bags for the locked item at the start and .05/.2/.5 s after; the lock event. If none works on Forever, the user is fine with the spell icon ("it would be cool if it did").
- Dropped (the user, 2026-12-02: "still doesn't show... lets drop it"): the item hunt is removed; the Disenchanting
  ring shows the spell's icon with no label.

## Build: skill-up scenes (step 6, 2026-12-02)

- `SkillScene.lua`: a profession's own skill-up drawn on the banner's bar (Crafted look only; Simple keeps the plain
  bar). API: `Has(name)`, `Start(name, parent, track, unlock, f0, f1, n, reached)`, `Update(t, a)` (each banner
  frame), `Stop()`. While a scene plays, Skill.lua hides its own bar and skips `PlaySkillUp`; on an unlock the reveal
  waits for the finale (at 1.5 s instead of .95).
- **Mining = the proof of concept** (the user: "do 1 for proof of concept, then all the rest"), from skillup-p2.html
  `r52('A')`: the dug channel + rock ahead, the hit at .45 s (blast, bits, flash, hot glow 1.2 s), notches; on an
  unlock the finale (5 blasts at k*.12, the last at the icon; 12 nuggets roll into the icon; at 1.2 s the icon pops
  and lights, a ring, a white track flash). Sounds `SkMineHit1-3` (a 3rd hit within 8 s plays the Q copy) and
  `SkMineFinale`, rendered from the page (SET52.A), peaks ~-3 dB.
- Test: Professions/gathering page, kind Mining (ore): Test skill-up, and the unlock test for the finale.
- **Herbalism, Fishing, Skinning, Blacksmithing built (5cd3fa8, NOT tested in game).** Sources: Herbalism
  `VAR29.Herbalism.B` + `SET45.D`; Fishing `r44('D')` (FIN44.D on F43 = VAR42.Fishing.B: Depth bands, Water drops);
  Skinning `VAR36.Skinning.A` (fin36 'steps'); Blacksmithing `r82('A')` (r80 D on r77 C). Mockup x/y scaled by
  K = 260/230. Sounds `SkHerb*`, `SkFish*`, `SkSkin*` (Lock, Locked, Chop1-15, Done), `SkSmith*`: rendered in
  render-media.html, driven +7 dB into a limiter at -1.5 dB (Q copies -6 dB). Art: SkEllipse, SkSickle, SkBobber,
  SkFish, SkCurl, SkRing, SkStar, SkAnvil, SkMagma (column-cropped gradient), SkDome, SkCrate, SkIngotHot/Cool.
- Shared now: `Run` (the step-down), `Hit`, `Payoff`, `Slim`, a Line pool, `ns.SkillScene.PayAt(name)` (the reveal
  waits for each kind's payoff; Mining keeps 1.5). A rank's cap (75/150/225) now plays the finale too, with the
  profession's icon as the target (Fishing and Skinning have no herb/ore list; the crafts neither).
- Deliberate differences: the page's payoff chime is left out (the reveal's own Unlock sound plays); leaf/fur
  bits are tinted SkEllipse; the hide's chopped pieces are thick lines (they rotate); the magma bands are one
  gradient per column (their wavy band edges dropped); the bead's emergence squeezes it above the surface instead
  of clipping; the peon is drawn from lines and rects like the page.
- Next: Leatherworking (`r97('C')`, old-rounds.js), Alchemy (`alchemy.html` cabinet), Tailoring (`tailoring.html`
  knitting), Engineering (`r126('A')`), Cooking (`r167('B', K183)`), Enchanting (`enchant.html`), First Aid
  (`firstaid.html`).
- **Tested in game OK (the user, 2026-12-02: "im good with these for now"):** Herbalism, Fishing, Skinning,
  Blacksmithing, after three rounds of fixes. **Lessons for the remaining scenes (drawing small things in game):**
  - The game's Line widgets have hard pixel edges: at 2-3 px a wavy stem or crest looks speckled/jagged, and
    chained segments show dark spots at the joints (each end is softened). For any thin curve that matters, draw a
    **strand of small overlapping soft dots** (`Strand`: Circle.tga every .45 of its size); keep lines for straight
    or faint things (trails, spokes, a faint crest). `Ln` now lengthens each end by half a pixel.
  - Columns of textures (water, magma) must **meet exactly with opaque colors**: overlaps show as vertical lines while
    the banner fades in (each texture takes the host's alpha on its own).
  - Place a texture's shape by where it sits **inside the canvas** (the dome's base was .6 r below the middle, not
    1.2 r): bubbles floated above the magma.
  - Two converging edges thinner than the line between them vanish under it halfway: keep a cut's light edges open
    the whole length and close them only just behind the tip.
  - Cache texture state in the pool (file, layer, rotation, blend; reset texcoords) - hundreds of pieces a frame.
  - A profession with no herb/ore list counts to a stop every 20 points within a rank (the user, 2026-12-02); each
    stop plays the finale toward the profession's icon. The crafts will do the same.
- **Built 2026-12-02, NOT tested in game (one commit each, pushed):** Leatherworking (8d9156a), Alchemy (3e4d2de),
  Tailoring (f9fc1ca), Engineering (55a6df0), Cooking (8ae52a9). Each kind in `SkillScene.lua` ports its locked page
  1:1 with the page's own timings; sounds and art rendered from the page's code in `tools/render-media.html`
  (`SkLeather*`, `SkAlch*`, `SkTail*`, `SkEng*`, `SkCook*`; art `SkRoll*`, `SkBottle*`/`SkLiquid*`, `SkRingW1-4`,
  `SkScarf`/`SkSlots`/`SkYarn*`/`SkMarker`, `SkGear6-12`/`SkGearO6-12`/`SkDrum`/`SkBeam`, `SkBoard`/`SkFood0-1`/`SkLink`/
  `SkCoin*`/`SkSaus*`/`SkCleaver`/`SkShaker`/`SkBowl`). New scene API: `kind.drop` (below the bar: note and banner move
  down), `kind.lift` (above: the bar moves down under the title), `kind.iconY`, and per frame `s.iconSx/iconSy` (Tailoring's
  gulp) and `s.iconDy` (Engineering's recipe thrown up by the blast).
  - Close times as on each page: skillup-p2 kinds close at `CLOSE_AT`; alchemy.html .5 s after the last point,
    tailoring.html .7 s. Payoffs: Leatherworking +2, Alchemy +1.95+1.15, Tailoring +1.5, Engineering +2.45, Cooking +2.95.
  - **Deliberate differences:** Alchemy's bottles sway instead of rotating (rotation only on square textures), the crest
    and the flying doors are simplified, debris is approximated; Tailoring's scarf is a tiled strip (period 38.4); Engineering's
    cogs are capped at radius 10 (few points to the recipe made them huge), an inked wedge shows as the whole cog inking in
    with the pen line at the wedge edge (no pie clip in game), the housing grid is thin rects, the frame's left end a half
    ring; Cooking's ingredient is a pre-drawn strip cropped at the cut (the carrot's highlight line keeps the full-length
    slope), sausage links are sliced textures, a flipping slice doesn't tilt (rotation needs a square size), the mince bits
    don't rotate, the page's one-frame glows last .15 s, the ingredient for the next bar is kept for the session only.
- Next: Enchanting (`enchant.html`, the rotating whole: Fire SPB, Lightning LX3, Arcane AST with their locked sounds),
  First Aid (`firstaid.html`); then a reviewer pass over all seven and the in-game test.
- **Enchanting built 2026-12-03, NOT tested in game** (`enchant.html`'s rotating whole: se192 'clean' + LOCK205 add-ons +
  the three locked finales). The element is picked per sword and changes after each finale (never the same twice, kept
  for the session only). Hit at .8 s (the band's .75 s charge plays first), the finale .4 s later; payoffs at
  fp + .25 (Fire 1.65, Lightning 2.75, Arcane 2.4). Sounds `SkEnFire/Storm/Arc1-5` (+Q), `SkEn*Build` (from the
  finale's start), `SkEn*Pay` (at fp; Arcane +.12), rendered from the page's own synth (one group gain from the loudest
  skill-up; the pays driven +4 dB). Art: `SkEnSword` (colored), `SkEnBlade` (the blade mask: clipped fills are column
  crops of it), `SkEnAura`, `SkEnPlume`, `SkEnFlame`.
  - **Deliberate differences:** the page's shake209 never reached the screen (big209/bigA219 reset it before the base
    translate), so only shk184 and Fire's thrust move the sword; glows clipped to the blade are column strips of the
    blade mask (a radial light becomes a horizontal fade); bolts, runes, the band and the curls are straight line
    segments (no quadratic smoothing), their wide glow strokes soft dots or faint wide lines; the plume's cone is one
    pre-drawn texture squashed for its flicker, 40 of its 80 flame puffs, embers about one a frame (the page spawns 4);
    gradients along lines are two segments.
- **First Aid built 2026-12-03, NOT tested in game** (`firstaid.html` key 1: FA239.F1, the iron-bound supply wagon with
  the pennant, the ADD253 add-ons and the exaggerated Roll out of round 258). The roll lands at .6 s (it falls .55 s
  first), the lid slams .45 s later and the stamp thumps 1 s after the landing; the finale .4 s after the landing,
  burnout beats at .55 / .8 / 1.02, the hold from 1.2, the launch at 1.6, the payoff at 1.85. Everything goes through
  one canvas-style transform (the wagon's squash and wheelie about its back wheel, a crate's rock and squash);
  turned pieces are textured lines (`TLn`, new next to `Ln`: a stretched picture between two points), so the wheelie
  turns the crates, wagon and handles whole. Sounds `SkFaLand1-5`, `SkFaLid1`, `SkFaStamp1-5` (+Q), `SkFaBuild` (the
  three B beats), `SkFaPay` (B3 Crate jolt + the rattle, the unlock rise at .25, the landing thump at .5), rendered
  with the page's measured trims (`faLevels()`, as meas259). Art: `SkFaCrate` (the front, stretched to each crate),
  `SkFaSide`, `SkFaTri`, `SkFaEnd`, `SkFaFlag`, `SkFaRoll`, `SkFaBoard` (the sideboard with its iron and crosses),
  `SkFaBack` (floor, wall, left end), `SkFaPlus`, `SkFaStampS` / `SkFaStampF`.
  - **Deliberate differences:** no "N to X" / "Unlocked!" on the sideboard (the banner's note says it); the stamp's
    turn is a cross-fade of its side-on and face-on pictures (sized between them), not a continuous morph; the lid's
    two plank lines and dark outline, the wheel rims' highlight arc and the falling roll's spin marks are left out;
    a parallelogram is a rect and two corner triangles (once the wagon turns, those triangles are square); the
    shine sweep fades at the crate's edges instead of being clipped; a second-row crate pops in over .3 s from .05 s
    (the page starts it 1 s before the landing, before the banner shows); one roll per skill-up (several points at
    once count as made before, the last one drops); particles are capped by the shared 120.
- **Reviewer pass over the seven (2026-12-03):** no load or runtime errors found. Fixed: First Aid's corner triangles
  while turned are textured lines with flipped coords (an open lid rocking showed notches), its rolls and plus keep one
  scale when turned (no skew at the launch); the shared particle cap `MAX_FX` (Craft.lua) 120 -> 300 (the First Aid
  launch, Alchemy's blast and Enchanting's starfall spawn 100+ at once and were cut off). Left as is: some per-frame
  colour tables in Engineering and Enchanting (small garbage). **The main chunk is near Lua's 200-local limit**
  (~133 file-level locals + the largest do-block): a new scene keeps all its locals inside its own do-block.
- **In-game test of the seven (the user, 2026-12-03): no errors; "pretty impressed ... all pretty good right off the
  bat".** Fixes: the "Five in a row" skill-up test removed (a skill-up comes one at a time; it misplayed scenes);
  Engineering always starts the same way now: the arm rests by the drum with the next cog at the start of every
  banner, a point that finishes a cog carries it over and seats it by the hit, then the arm fetches the next one and
  rests by the drum again (before: with 16 or fewer points to the unlock the cog already hovered over its slot, with
  more the arm was caught mid-trip because its carry started before the banner).

## Mining revisit: the mine cart (1.4.1; round 436, 2026-12-03)
- Page `docs/mockups/mining-cart.html` (a compact page: the skill-up banner only; three tabs; phone boost). Pitched
  three cart ideas next to A; the user picked all three.
- **A. Today's Blast** (approximated from SkillScene.lua: channel, charge at the front, kick, hot glow; the chain of
  blasts into the icon). **B. Lurching cart**: the bar is the rail line; a loaded cart at the front lurches forward
  (a fixed 0.35 s lurch), wheel sparks, the heap grows toward the unlock; unlock = roll to the end and tip into the icon.
  **C. Blast + cart**: A's channel with rails, a red dynamite bundle at the front (the fuse spark runs, it blows), the cart
  rolls up behind and catches three nuggets, a fresh bundle drops in; unlock = a chain of blasts while the cart races to
  the end and dumps. **D. Track then the ride**: calm skill-ups lay the next ties one by one (a wood note each, a
  scale) and the rails click on, the empty cart waits at the start; unlock = the cart rides the whole line faster and
  faster (sparks, bumps), leaps into the icon and spills ore.
- **LOCKED (the user, 2026-12-03): C. Blast + cart** for Mining in 1.4.1: replaces the Blast's skill-up beat with the
  dynamite bundle + the cart that catches the ore; the unlock = the chain of blasts while the full cart races to the end
  and dumps into the icon (mining-cart.html `OPTS.C`).
- **BUILT (2026-12-03, not yet tested in game)**: `SkillScene.lua` KIND.Mining rewritten (the old Blast's sounds
  `SkMineHit*`/`SkMineFinale` are unused now); art `SkCart` (the cart body, tipped with SetRotation about its pivot),
  sounds `SkCartHit<1-8><1-3>` (the clink notes by the point's place, three loudness steps) and `SkCartFinale`, levelled
  to peak near -3 dB (CARTPOST). Times: the fuse is lit at the skill-up (.3 s), the blast .22 s later, the finale .9 s
  after the skill-up, the icon pops 1.35 s into it. Positions along the bar scale 260/340, sizes 12/14; `lift` 14 for
  the cart's heap. Kept from the 1.4.0 Blast: its bolder blast (ring, fireball, chunks), the notches and border.
