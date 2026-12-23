# Popup remaster (1.7.0, with #2 collected appearances)

_Workstream doc. Started 2026-12-21 (kickoff, `wow-design-kickoff`, kit 0.11.0). Plan: `docs/release-1.7.md`
section 5.1. Mockup contract: `docs/STATE.md`. The appearance moment gets its own kickoff after the popup is locked._

## Where the popup is today (built 0.3 to 1.2, before the current process)

- **8 styles**, all choices on the Popups page: Relic (default: the item on a soft glow, name below), Beam (a cone of
  light from a disc), Banner (a ribbon with a diamond emblem), Splash and Aura (a slanted banner slashing in, wisps),
  Achievement (the Capsule: an emblem opening into a rounded bar), Rune decode (letters flicker from runes), Forged
  letters (each letter struck white-hot). Files: View.lua (1,078 lines), Styles.lua, Popup.lua, Arrivals.lua, Look.lua.
- **Rarity** works as an arrival layered on whichever style: Rare a spark burst, Epic adds star4 glints, Legendary
  more of both, two shockwaves and embers (`popups.html`). Poor/Common and most Uncommons come **compact** (one line),
  which the Picked up feed turns into rows. Time on screen grows with rarity. Items sway; Epic+ turn once first.
- Placement (`placement.html`): right of the character, two at once, clicks pass through, compact in combat.

## What was tried before (don't re-pitch unless asked)
- Halo lens style (dropped 0.4.7). Toast style with the game's loot-toast art (set aside 0.4.14, `deprecated/toast/`).
- Brush stroke and Ember burn-in styles (dropped 2026-11-09). Body armor on a mannequin in the popup (dropped
  2026-11-04: probed, didn't look right; note the appearance moment may revisit a mannequin with `DressUpModel`).
- Card flip on click (lottery feel; the taste file now rules lottery metaphors out). Our synthesized arrival sounds
  ("artificial": replaced by game sound kits plus our own chimes).

## The quality bar (open before round 1)
`levelup-2b-r14.html` (the locked 2b hit), `popups.html` Epic arrival, `alchemy.html`, `tailoring.html`,
`skillup-p2.html`, `gathering-p2.html`, `xp-kills-p2.html`, `xp-quests-r17.html`. Layered additive light, hot cores in
blooms, glints, streaks, springs (`wow-animation-craft`).

## The brief (five lines, draft)
1. **Element and space:** the loot popup, right of the character mid-screen, up to two at once; the Picked up rows
   above, the XP bar and level-up sheet elsewhere. Seen on every Uncommon+ drop: thousands of times.
2. **Fantasy:** "something good just dropped and it's mine": the item lands in front of you with weight. Ruled out:
   lottery reveals, gilded filigree, characters, zig-zags.
3. **What carries the moment:** the item (its 3D model or icon) and its rarity; the name in Morpheus.
4. **Neighbors not to echo:** the loot rain, the gathering moments, the level-up Edge strikes, the XP kills. Share
   the golds, not shapes or motions.
5. **The bar to clear:** the pages above, not today's popups.

## Kickoff decisions (asked 2026-12-21, answers go here)
- **Which styles stay (user, 2026-12-21): one new popup.** Round 1 pitches four new whole popups; one is locked and
  built. The 8 old styles are not redesigned: they stay as they are behind an **"Old popups" switch** on the Popups
  page (the page shows the old style picker when it is on).
- **Upgrades keep their popups (user, 2026-12-21):** players who already have the addon stay on the old popups and
  their settings until they switch to the new one themselves; new installs get the new popup. Build: a settings
  version check at load (existing DopamineLootDB = old popups on).
- **In-game "What's new" (user, 2026-12-21):** a What's new window in the game after an update shows what the
  release can do (the new popup with a Try it button) without changing anyone's settings. Its own small design
  part, after the popup lock.
- **How rarity tiers work (user, 2026-12-21): a ladder built into the design.** One popup with a ladder by rarity, sized for how often
  each tier plays (Uncommon compact and quick, Rare fuller, Epic a real hit, Legendary the showpiece), instead of
  the same arrival bolted onto any style.
- **Framing (checkbox questions still to ask at round 1):** the feeling (landing with weight / unveiling / forging /
  a trophy placed); whether the 3D model stays the centre; sound per tier (game kits vs. our own, sound fatigue).

## Hand-off to the rounds (`wow-design-rounds`)
- Fresh page `docs/mockups/popup-r1.html` from the kit template; option A = today's Relic + Epic arrival copied
  unchanged as the reference; B, C, D written from scratch, each its own drawing, motion and sound.
- Show every option at all five rarities on one strip (Uncommon to Legendary) so the ladder is judged together.
- Physics model per option first, filmstrips at play speed, `mockup-critic`, fix, then show (`view-mockup`).
- After the popup lock: the appearance moment kickoff (release-1.7.md 2.2), as the popup's follow-on, own module
  `Appearance.lua`, own switch.

## Round 1 (2026-12-21, `docs/mockups/popup-r1.html`)
Pitched in the thread instead of checkboxes (the user was away and asked to get as far as possible); the user can
swap any of them. Each option draws its whole popup with its own motion and sound; the ladder is built into each one.
Shared content only: the four test swords (model + icon), the game screen. Moments: **Ladder** (all four rarities
side by side, 0.25 s apart) and each rarity alone at the real spot (860, 300 on a 1280x720 screen).
- **A. Relic (today):** copied unchanged from popups.html (relic, arrival by rarity, Legendary extras "now").
- **B. Drop:** falls and bites point first into a ledge of light in the quality color, quivers (9 Hz, damped); the
  impact pushes the name out from under the ledge. Ladder = fall height and weight: Uncommon a 50 px compact drop,
  Rare 170 px + dust skidding along the ledge, Epic thrown + 60 ms hit-stop + hilt glints, Legendary from the top of
  the screen trailing fire, 90 ms hit-stop, the ledge's ends answer 0.12 s later, embers. Hit at about 0.2/0.35/0.4/0.31 s.
- **C. Seam:** a seam of light tears open, light pours up, the item rises through it lit from below; the seal runs in
  from both ends and meets under it with a flash, then the name comes out below and the seam fades. Ladder = how wide
  it opens (gap 6/11/17/28 px, seam 270/210/260/330 px). Seal at about 0.36/0.42/0.48/0.51 s.
- **D. Skid:** the style guide's dark panel (gold hairline, quality stripe, icon in a socket) is thrown in from the
  right and brakes on constant friction, dips on its front corner, rocks back; the icon lurches into the socket wall.
  Ladder = how hard it's thrown (130/330/470/720 px in 0.2/0.32/0.4/0.52 s): sparks from Rare, light runs round the
  hairline from Epic, Legendary a burning track that cools in about 1 s, the panel compresses at the stop, a spark
  spray and glints. Sound: soft tonal scrape ticks, a clunk, warm notes.
- **E. Mount:** an upright mount slides up; the item is lowered into its recess (eased, placed rather than dropped)
  and a pair of clamps catches it; later clamps fire on shrinking gaps; light runs out along the edges; a name plate
  slides out underneath. Ladder = clamps 1/1/2/3; Legendary vents light from the top.
- Critic pass (general-purpose agent with the kit's mockup-critic role): all four FIX; fixed: B name after the flash,
  softer freeze-white, bigger Uncommon, no noise click on Uncommon; C payoffs earlier (seal by ~0.5 s), fewer mixed
  spill sparks with drag, uplight as a glow not a white sword, seam fades after the seal (so B and C differ at rest);
  D tonal scrape ticks instead of noise, track cools by ~1.2 s, Legendary's own stop hit; E mount slides up, item goes
  in behind the top lip, bolder clamps with contact glints, Legendary vent as rising sparks, a placed (eased) descent
  instead of B's free fall. Critic's pick: B.
- Open questions for the user (checkboxes): the feeling (landing with weight / unveiling / a trophy placed / momentum);
  is a point-down sword OK (weapons stand upright today); show one non-weapon item next round; model vs icon at the
  centre (D uses the icon).

## Round 1 verdicts (user, 2026-12-21)

- Liked: **Drop** (the fall and its trail; but it read as made for swords only), **Seam** (the item rising), **Skid**
  (very satisfying, the skid sound, clean frame). Mount not mentioned: dropped.
- All three had less impact than today's popups, which by default play big arrivals per rarity. Round 1's reference
  A (Relic + plain sparks) understated that.

## Round 2 (docs/mockups/popup-r2.html)

- A = today's real defaults (Relic + Fireflies / Sapphire flare / Implosion + galaxy / the Legendary moment with the
  comet and supernova), ported from popup-designs.html: the bar to match.
- B Drop v2: drop height and weight per rarity (Epic and Legendary from the top of the screen), hit-stops, the ledge
  whips wide, shock heads run along it throwing sparks; weapons stick, armor lands on its base and rocks, small items
  bounce (Helmet and Ring moments). Legendary: dim, the ledge across the screen, a band of light lifts off it.
- C Seam v2: everything vertical: a pillar of streaks while open, the seal's pulse climbs the item and bursts from the
  tip (Epic: a halo of glints). Legendary: the tear rips down from the top of the screen, a beam back up, gold rain.
- D Skid v2: scrape ticks kept; payoffs are momentum: a flare on ahead from the front corner (Rare, Epic), a wave
  through the panel blowing out of the rear (Epic 320 px, Legendary to the screen edge), a cooling scorch track.
- Critic fixes: no option copies A's full-screen white flash (each has its own Legendary beat), item lighting capped
  so shading stays, names wait for the light to drop, Uncommon payoffs added to all three, D's track softer, tinted
  and gone by 1.5 s, ladder lanes contained.
- Open questions: point-down swords in Drop? 3D model or icon in the centre? Customization inside the new design?

## Round 2 verdict and round 3 (docs/mockups/popup-r3.html)

- User, 2026-12-21: **Drop** is the pick. Worry: losing today's customization. Answer: nothing is lost (the old styles
  and arrivals stay behind the Old popups switch with their settings); Drop gets a short list of its own choices.
- Round 3 = Drop with a Drop settings tab driving the live preview: how hard it lands per rarity (Calm / Normal / Big,
  each with its own sound weight), item (3D model / icon), weapons (point first / upright), ledge (light / stone slab
  that cracks), Legendary screen dim, Uncommon compact, size 80-130%, time on screen, reset. Rarity filter, position
  and volume stay on their own pages. A Mixed loot moment shows sword, ring, helmet, sword. A = today for reference.
- Critic: cut Ledge "None" (sparks ran along nothing) and the separate sound choice (sound follows impact); Big made
  visibly bigger (longer stop, jolt, a second shock on Epic/Legendary; Uncommon Big capped at 220 px); names get a
  dark backing; Legendary band follows the ledge width; helmet rim light; upright blade not washed white.

## Round 3 verdict and the staged plan (user, 2026-12-22)

Round 3 feedback: the rarities "just got wider" (one effect scaled up) instead of what made today's popups fun: each
rarity is its own animation (Fireflies, Sapphire flare, Implosion, comet + Supernova). The stone ledge is out as a
style. Drop is not locked. One thing at a time, building up:

1. **Stage 1: how it lands and shows.** Physics, animation and effects per rarity; every rarity a different
   animation, not one effect scaled. The item is shown plainly (3D sword, name under it) so only the arrival is judged.
   Per rarity: three new animations plus today's default as the reference; the user picks one per rarity (or more as
   choices, like today's Arrivals page).
2. **Stage 2: styles** (what Relic, Spotlight etc. are today): the frame and look around the item, built on the stage 1
   arrivals.
3. **Stage 3: what is shown.** Weapons stay 3D, and so do shoulders (`PlayerModel:SetItem`, View.lua MODEL_SLOTS).
   Helms are in MODEL_SLOTS too, but none of the seven tried ever loaded, so they show the flat card ("Item sizes"). Everything else shows its icon unless body armor can be 3D: see "Armor in 3D" below.

### Armor in 3D (for stage 3)

- Body armor (chest, legs, hands, feet, wrist, waist, back) has no model of its own: it is textures and geosets on a
  body. The only way to show it is on a body: a `DressUpModel`, `SetUnit("player")` or a bare body
  (`SetAutoDress(false)` / `Undress()`), `TryOn(link)`, camera zoomed to the slot.
- Tried before (0.4.22-0.4.23, `deprecated/asset-check/README.md`): every DressUpModel method exists on Forever;
  `TryOn` reported success but nothing showed because the geometry wasn't loaded (`IsGeoReady` false at
  `OnModelLoaded`). The fix (wait for `IsGeoReady`, then dress) was written but never run in game. Dropped 2026-11-04.
- New since then (probe 2026-12-21): `SetItemAppearance` exists on PlayerModel and DressUpModel, and
  `C_TransmogCollection.GetItemInfo` gives an item's appearanceID.
- In-game tests that would settle it:
  1. `PlayerModel:SetItemAppearance(appearanceID)` for a chest, boots and a cloak: does anything render alone?
     (Expected: no, but it is one line to try.)
  2. The mannequin with the `IsGeoReady` wait: `Undress()`, `TryOn(link)` for chest, legs, boots, gloves; does it
     show, how long until it does, and does a zoom per slot (`SetPortraitZoom` / `SetPosition`) frame it well?
  3. Cost: one DressUpModel per popup; with 2 popups at once, any frame drop?
  4. Whose body: the player's own race (`SetUnit("player")`, undressed) vs a neutral one (no `SetCustomRace`, so
     only the player's).

## Stage 1, round 4 (docs/mockups/popup-r4.html; live page https://claude.ai/artifact/MY5RzNFaXToYnReRGzLFfy)

Three new arrivals per rarity, each its own mechanism, next to today's default (grey); star one per rarity, "Your
picks side by side". Uncommon: Drop (short fall, bite, chips), Bubble (floats up in a bubble that pops), Pendulum
(swings in on a thread that dissolves). Rare: Skipping stone (three skips with ripples, stands up), Rise (round 2's
Seam), Frost lock (flies in spinning, frost locks it, shatters). Epic: Rift (a tear opens, item pushed out, snaps
shut), Summoning (ground circle, six runes, beams draw the item top-down), Orbit (sweeps in on a tightening orbit,
echoes snap in, ring of glints). Legendary: Forge (hot metal, three hammer strikes cool it), Sunrise (silhouette
against a rising sun, flare, corona), Geode (crystal falls, cracks, splits open like a book).
Critic fixes: soft edges in place of hard dashes and zig-zags, glint bursts kept only in Skipping stone, Orbit and
Forge (each other option has its own ending), shells/columns/rings no longer shared, Uncommons kept short, the phone
view frames the spot. Open: a rarity glow at rest (here or stage 2)?

## Stage 1, round 5: themes (docs/mockups/popup-r5.html)

Round 4 verdict (user, 2026-12-22): only **Drop** (Uncommon) and **Sunrise** (Legendary) liked; Summoning "interesting
but not quite there". Asked for themes: one idea through all four rarities, each rarity its own animation, e.g. Drop
where Uncommon stays as it is and Legendary comes down as a flaming meteor.
- **Drop**: Uncommon as before; Rare Plunge (thrown in at an angle, sticks, springs upright); Epic Slam (from the top of
  the screen, hit-stop, purple cracks, a dust ring, thrown chunks); Legendary Meteor (dim, a star, a burning meteor,
  hit-stop, fire fountain, molten cracks that cool, the blade cools from hot).
- **Dawn**: First light (a sun sliver over a horizon, item rises dark to lit); Sunbeam (a slanted shaft, item floats
  down); Halo (12 streaks become beads on a ring that locks); Sunrise (as liked).
- **Summoning** (reworked): Sigil (a ring and triangle, a spark runs round, item pops up); Inscribe (item appears as
  pure light and cools); Summoning (ornate circle, rune beams draw the item top-down, the circle lifts and breaks);
  Grand summoning (three stacked gold circles, the item descends and each folds into it).
- Today's four kept as the bar. Each theme has "All four" (side by side) and per-rarity buttons.
Critic fixes: Plunge's ledge only as it nears and a held landing glow; Slam gets a dust ring and lit shards so it no
longer rests like Meteor; Meteor's flare capped (no full-width line), cracks cool fully, a warm glow stays; First
light taller; Halo heavier ring; Sunrise corona kept in its lane; Sigil bigger with its own spark; Summoning beams
brighter; Grand's name waits for the sparks. Open: a rarity glow at rest?

## Round 6: one animation, finished (docs/mockups/popup-r6.html)

Round 5 verdict (user, 2026-12-22): "the animations feel low quality compared to the old ones", and so did the rounds
before it. New plan: find out what today's popups have that rounds 4-5 lack, then build one animation (Drop's
Legendary, the Meteor) to final quality next to today's Legendary; the rest waits until it beats today's.

What was missing (Arrivals.lua, Popup.lua's Legendary moment and the page's copy of today, against rounds 4-5):
- **Size of the light.** Today's sparks are soft motes 4-8 px with a glow; round 5's were 1-2 px specks, invisible on a
  phone. Cracks and rings were hairlines.
- **A hit made of many layers at once.** Supernova stacks a flash, a white core, a three-layer flare (7 / 40 / 110 px
  tall), a star, three rings, 70 sparks and 14 glints in the same tenth of a second. Ours had one or two.
- **Something that stays.** Today's keeps a halo and rising embers for 3 s, plus a rarity glow behind the item (the
  Relic backlight). Ours went bare a second after the hit, so the rest frame looked unfinished.
- **Colour over life.** Fire that cools white, gold, orange, red as it ages; round 5 gave every spark one colour.
- **Tails from the path.** A long tail sampled from the flight curve (today's comet: 500 px); ours drew a short
  streak from a few frames of history.
- **Breadth.** 12 animations a round (the kit's rule is four, one at a time) left each a sketch.

The Meteor (OPTS.X5, timing in its header): dim, a star kindles at the top left, a curved accelerating fall with the
blade white-hot point first in the head, a 4-layer tail cooling white to red, embers shed; the ground lights up as it
nears; 0.07 s hit-stop, then a fire fountain (140 sparks, colour by temperature, landing as coals), a ground shock of
64 sparks, 6 molten rocks, glints, smoke; a crater whose molten bed cools to a lasting ember glow, embers rising 16/s,
a warm backlight, a glint on the blade every 1.5 s; the blade cools to steel. Hit at 0.77 s (today's comet: 0.75 s).
Critic: motion and fountain at the bar; fixed the hit frame wash, payoff scale, rest state, rocks, blade in flight.

Round 6 verdict (user, 2026-12-22): "pretty good", but it should read much more as a Legendary moment. Added: a
build-up (motes spiral into the impact point over the last 0.24 s, a rising note), a 0.1 s hit-stop, a legendary
pillar of fire and light (560 px, flared soft base, flicker, fire rising up it, narrowing away by ~1.6 s) whose soft
afterglow stays behind the blade during the hold, the blade's reveal (pops 1.45 -> 1.08 -> 1.15 and makes one full
turn as it cools; the Legendary rests 1.15x bigger), embers circling up around the blade, a held warm chord.

## Round 7: three takes on the Meteor's hit (docs/mockups/popup-r7.html)

Verdict on 6b (user, 2026-12-22): the settled look (embers, scorch, how the sword sits) is liked and stays; the
animation and impact still lack punch. Adding layers didn't fix it, so three takes on where the force comes from, all
ending in the same settled look (shared on purpose); the pillar and the sword's full turn are gone (they spread the
hit out):
- **Impact frame (XA)**: a steep fall accelerating to the last frame (0.34 s), blackout for 0.08 s, one white-hot
  frame with black silhouettes, one black frame, then colour back mid-explosion with a camera kick down and a zoom.
- **Bullet time (XB)**: the last 0.12 s of the fall at a fifth of the speed (dark, hanging embers, a drone), then a
  snap with no hit-stop: a 24 px shake, a zoom kick, 150 varied sparks racing flat along the ground off screen.
- **Eruption (XC)**: a fast fall that buries itself, 0.18 s of dark while the ground glows red and trembles, then the
  ground blows (a short burst, 200 sparks, rocks, shake, zoom) and throws the sword up spinning; it falls back and
  plants with a second hit.
Critic: A passes (cleanest punch); fixed the tan wash after the hit, B's dotted ring and uniform sparks, C's long
pause, long column and flat white blade. Open: keep C's spinning throw (close to the removed turn)?

## Round 8: two new falls and landings (docs/mockups/popup-r8.html)

Verdict on round 7 (user, 2026-12-22): none of the three; the way it comes in and the way it lands must change, the
weapon must not appear until it lands, some bullet time can stay for suspense; the settled look stays. Two versions
(the motion checked against rounds 5-7: no diagonal strike, no fountain-and-flare hit), what falls is only a molten
rock (molten pores, a hot leading side, a fire aura):
- **Plow (XP)**: skims in low from the right, skips once, plows a glowing trench toward the spot throwing sparks
  ahead, slows into bullet time, sits trembling while it heats (about 0.9 s), swells white-hot and bursts: shards,
  shake, zoom kick, the sword revealed standing in the crater.
- **Splash (XS)**: falls from deep in the sky toward you (a star that grows to a 90 px rock on a closing spiral),
  slows near the ground, hits with a hard flash and liquefies: an uneven crown of molten drops, ripples, and the sword
  rises out of the pool hilt first, dripping, and plants.
Critic fixes applied: Plow's split frame before the sword, a longer building hold, the trench gone by the settle;
Splash bigger and wider, a hard contact flash, an uneven crown, short ripples.

## Round 9 (paused): Meteor into today's burst (docs/mockups/popup-r9.html)

Round 8 verdict (user): "way less impact than before" (trembling, melting and rising spread the energy out). Built one
take from today's Legendary burst outward (its layers copied unchanged), a new fall in front (rock only, .1 s hang at
.3 speed, last stretch .06 s), a 4-frame hit-stop impact frame (white .84, the sword's dark silhouette), the sword
popping in with the burst, the settled crater. Measured (mean luma, 1/60 steps): today jump 100, cover 1%; Impact
frame (r7) jump 178, cover 81%; this jump 178, cover 82%, peak at the contact frame; shake 14 px + kick 1.08/18 px plus
today's keyframes. Critic open points: the grey wash when today's flash plays over the dim right after the white
frame; the impact frame reads as a blank slide; the rock too small on a phone; the crater too faint. Paused for pitches
(user: "pitch a few ideas like in 1.4.0"); this is pitch 1.

## Round 10: the four picked pitches (docs/mockups/popup-r10.html)

Pitches (2026-12-22): 1 Straight into today's burst, 2 Buried then erupts, 3 Mould break, 4 Ground buckles, 5 Meteor
shower drumroll, 6 Lightning strike, 7 Sky beam. The user picked 4, 5, 6 and 7; each built as its own scene (XG, XM,
XL, XB), weapon hidden until the hit, a slow beat (.25-.3 speed), one sharp instant, its own settled mark (cracked slab
ring, five smouldering craters, a branching lightning scar, a burnt ring).
Measured (mean luma jump at the hit / screen over luma 150 at the peak / contact to peak), today's Legendary 100 / 1% /
0 ms with a 4 px shake: Ground buckles 145 / 82% / 0, Meteor shower 140 / 82% / 0, Lightning 149 / 82% / 0, Sky beam
143 / 82% / 0; shakes 16-18 px with a zoom kick of 1.08-1.09. Critic: Lightning strongest; Sky beam closest to today's
look; settled frames could each carry a bigger lasting mark.

### Round 10 verdict (user, 2026-12-22): a "falling from the sky" theme

"Very impressed." Kept: **Sky beam** (reads most as Legendary; unchanged) and **Lightning strike** (the animation is
liked, the clouds weren't: they are gone, the sky darkens and sheet lightning flickers above the frame; bolt, timing
and charged sword unchanged). Set aside (code kept in popup-r10.html, off the dock): Ground buckles, Meteor shower.
Set: **From the sky**, Lightning strike = Epic, Sky beam = Legendary; Uncommon and Rare pitched next. One or two more
themes come after this set is done (user: "would like to think up another theme or 2"); not started.

## Round 11: the rest of the From the sky set (docs/mockups/popup-r11.html)

Picked from the pitches (user, 2026-12-22): Uncommon U1 Drop, U2 Shooting star; Rare R1 Comet, R2 Falling shards.
**No ice or frost** (user: ice animations read "too mage-y"): Falling shards are pieces of a broken star, heavy dark
metal chunks tilted and half buried, with white-hot bases and a molten seam (a first take with cyan rims read as ice
spikes and was redone); the Comet's thin blue-white foot ring (read as a frost nova) became a dust puff and a local bloom.
Epic: Lightning softened (flash .55, one re-strike, shake 9, kick 1.04, violet afterglow) beside full strength, both on
the Epic sword. A "Play the set" row plays Uncommon to Legendary in order with a choice per rarity.
Measured jump at the hit: Uncommon 0 (no screen flash), Comet 25, Shards 30, Epic softened 108 (full 151), Legendary
Sky beam 143; today's Legendary 100.

## Round 12: Uncommon and Rare rebuilt to the set's craft (popup-r11.html, same page)

User: "not really feeling the same level of quality on uncommon and rare as the other 2". Frame-by-frame against Sky
beam and Lightning, the round 11 lower tiers were made by taking things away and lost the scene with the size. Missing:
a sky that reacts (Sky beam's opening glow, Lightning's dark sky and sheet light); suspense the ground shows first (the
tightening ring, the static and the streamer); light joining sky and ground at the hit (the beam, the bolt); the ground
answering (a wave, dust blown out, a mark); the item lit by the event and cooling; a settled mark worth looking at
(burnt ring, scar) with an afterglow above the item; a sound with an approach, a hold and a hit.
Rebuilt Comet (Rare) and Shooting star (Uncommon) with all of these, smaller and shorter: faint stars come out, the
comet's or star's light reaches the ground first as a pool tightening on the spot, a short column of light at the hit
(Comet 300 px, Star 90 px), a soft ground wave and dust, the item lit and cooling, settled marks (Comet: a scorched
crater with flickering star-fire beads; Star: a star of light resting at its foot). Critic fixes: no thin blue-white
ring (frost nova) and no four-point sparkles on the Comet; the Star's settled mark visible to the end. Measured jump:
Star 0, Comet 26, softened Lightning 108. New "Beside Lightning + Sky beam" button (thirds). Drop and Falling shards
not rebuilt (still on the page).

### Round 12 verdict and Comet rework (user, 2026-12-22)

Green: the user leans to **Drop** (the lowest-level animation); its quality pass comes after blue. Blue is the focus:
Comet "maybe the way to go" but **no screen dim, no effects at the top of the screen, no bullet time for blues**. Comet
reworked: one unbroken fall from just above and right of the item, speeding up into the hit; the ground pool, hit
column, ground wave, crater and star-fire rim kept. Jump 24. Other blue ideas pitched in words.

## Round 13: three more blues (popup-r11.html, Rare row)

User picked Bounce, Skid to a stop and Three beats (of four pitches). Built under the blue rules (no dim, nothing at the
top of the screen, no bullet time, no ice), each with its own hit and mark after a critic found the first pass's hits
and endings merged into the Comet's column:
- **Bounce** (XRb): a blue-hot star-stone (not the item, to stay apart from green's Drop) strikes beside the spot,
  bounces once in a high arc, and cracks open on the spot; pieces of the stone lie around the crater, the first scorch stays.
- **Skid to a stop** (XRs): a dark meteorite lands low beside the spot, skids in ploughing a glowing furrow, rocks,
  knocks open; light spills out sideways along the ground; the shell halves lie either side of the cooling furrow.
- **Three beats** (XR3): three blue sparks drop on the spot, each bigger; the third is the hit, the three rings pulse
  out together; three nested rings stay pressed into the ground.
Measured jump: 18-20 each (Comet 24, softened Lightning 108).

### Round 13 verdict and the blue hit raised (user, 2026-12-22)

"Not fully satisfied with blues ... least favorite are skid and bounce ... I want more impact": the step from blue to
purple was far bigger than green to blue. Skid and Bounce set aside (code kept, off the dock; they split the energy over
several moments). Comet and Three beats raised in the hit only (rules kept: no dim, nothing at the top, no bullet time,
no ice): flash .34 held .05 s and out over .3 s, shake 11 px, kick 1.055 / 11 px, 80 sparks, a wider ground wave (Comet)
or wider pulsing rings (Three beats). Ladder now (jump at the hit): green 0, blue 61, Epic softened 108, Legendary 143.

## Round 14: blue as something the sky does (2026-12-22)

The user picked Thunderclap and Whirlwind from the sky-phenomena pitches, then the Shooting-star shower from two
"starfall-feel" pitches (Stardust not picked). All three are on popup-r11.html in the Rare row and the Play the set
selector, next to Comet for comparison.

- **Thunderclap (XRt):** air pressed down from the sky into a clear dome (soft body, smeared rim, bands rolling down,
  streaks of air inside), its shadow tightening; it slams: one shockwave thick near the viewer, dust, flat sparks; the
  item in the middle of an uneven dent.
- **Dust devil (XRw, was "Whirlwind"):** renamed and no blue on the funnel, so it reads as weather and not a warrior or
  shaman ability. Grows as it wanders onto the spot, leans into its path, picks up grit, waist necks to a thread, bursts
  sideways (dust and grit flat along the ground, a dark dust wave). Settled: a broken spiral of swept grit.
- **Shooting-star shower (XRs2):** five meteors (white-hot heads, blue tails, no star shapes) come down steeply, trails
  overlapping, each landing closer and harder; the fifth is the hit, debris thrown on along its line; scorches dim one
  by one.
- Measured hit (brightness jump): 60.2 / 59.7 / 60.5, between green Drop (0) and the softened Epic (107.8).
- Each has its own item finish (no shared mini beam above the item), and the name sits 10 px lower so it clears the
  ground mark. The critic pass flagged the wireframe dome, the coil-like funnel, the class-spell read of Whirlwind, the
  flat spear-like star angle and the vector spiral; all fixed before showing.

## Round 15: Shooting-star shower taken further (2026-12-22)

Verdict on round 14: the Shooting-star shower is the direction for blue ("not all the way there"); Thunderclap and Dust
devil set aside (off the dock, code kept in the page). The user's notes: it feels low impact, should be more dramatic,
and not so wide ("it feels like it's not part of the loot popup if the animation reaches out too wide"); design every
part (start, falling, impact, finale, settle); a scorch fits the Sky beam (it burns down) but not falling stars; the
ending doesn't have to be a mark, e.g. an aura on the loot.

- **Start:** the spot stirs (blue motes pulled in) and a glimmer opens up-left, where the shower comes from.
- **Falling:** five steep meteors from that one point; the first four land close round the item (within about the
  name's width), each clearly bigger (sizes 1, 1.3, 1.7, 2.2), each knocking the blue glow on the spot one step up;
  a beat, then the fifth, much bigger (3.2).
- **Impact:** white core with a deep blue rim, flat flare along the ground, a short light burst no taller than the
  item, a tight ring, the shake; the pale flash is shorter (gone in about .2 s). Measured jump 70 (was 60; Epic 108).
- **Finale:** pieces of the star thrown up fall back round the item as hot streaks cooling to blue, each with a small
  ping where it lands, glitter a moment and fade.
- **Settle:** no ground mark (chosen over glitter in the ground): the item keeps the star's light, a blue aura that
  breathes, motes drifting up.
- Colours moved from pale white-blue to the Rare blue; white only on the heads and the core.

## Round 16: the shower straight down, a comet finale, no shake (2026-12-22)

User on round 15: "pretty cool", but not angled; **no screen shake** (the game can't move the screen, so no shake and
no camera kick or zoom in any piece); no dust after the last impact; the last impact more of a comet, bigger. Next,
after blue: more for purple (Lightning, liked as it is: replace what the shake gave it, don't redo the strike) and
orange (Sky beam), then green last (Drop gets a small crisp hit of its own so the ladder climbs evenly).

- Meteors fall straight down from mid-height above the spot (nothing at the top of the screen); thicker tapered tails
  stepping up 1, 1.3, 1.7, 2.2; no ground rings for them, just a spark splash.
- The fifth is a comet (4.2x): a big flickering head with a halo and coma, stretching along its fall in the last
  100 ms, shedding sparks, then the hit.
- No shake, no camera move, no dust or chunks. The hit is carried by light: an additive flash from the item outward
  (it only brightens, never greys), a white core with a deep blue rim, a narrow upward spray, a quick ring.
- The item keeps its colours (only a thin white heat), then the breathing blue aura. Measured jump 81.5 (Epic 108,
  which gets more in the purple pass).

## Round 17: the shower's impact as an implosion (2026-12-22)

User on round 16: "pretty cool on blue"; the sparks falling after the impact read as rain. Picked "Pulled back in" as an
implosion. Also: no options like a shell cracking open or an actual rock/meteor (the comet stays light, not stone).
- The spray and the falling pieces are gone: nothing falls after the comet.
- At the hit the comet's light bursts out in a tight ring of 18 star pieces round the item (out in .1 s), they hang
  and flicker for a blink (.14 s), then snap back into the item (.12 s) with streaks; their arrival is a pulse of
  light that lights the aura (the aura's first breath is bigger). The name comes in after that.
- The star flare (a four-point star) was not added: the hit didn't need it. Measured jump 81.4.

## Round 18: two bigger endings for the shower (2026-12-22)

User on round 17: the implosion lost impact ("too small and quick"). Picked two endings to compare, both after the same
start and fall (shared on purpose so only the ending differs):
- **Implode, then explode (XRs2):** the comet lands, its light and a shrinking ring are sucked into one point (.14 s),
  the point charges for .12 s (growing, pulsing faster, a small cross glint), then detonates: the flash, two waves of
  rays (fast and short, slower and longer), a thick ground ring with a soft fill, a pillar of light behind the item
  fading over .8 s; then the aura. The item is hidden until the blast.
- **Triple shockwave (XRs4):** the comet lands, three rings pulse out along the ground, building: the first two small
  and thin with a local glow only, the third big, thick and slow with the full flash, a ray burst, a short wall of
  light rising off the ring and a pillar behind the item; then the aura.
- Both: jump ~82 (Epic 108), endings last about .8 s instead of .36; the critic read implode-then-explode as stronger.

## Round 19: implode-then-explode picked, sparks made irregular (2026-12-22)

User on round 18: implode-then-explode has the better reveal and drama (triple shockwave set aside, off the dock); the
sparks coming in and going out looked "perfect" (too even, a drawn pattern). Now:
- Pieces sucked in: clumps and gaps (5 clumps plus strays), sizes .45-1.9, brightness .55-1, staggered starts and
  arrivals with the big pieces leading, curved paths. The clean shrinking ring is gone (it read as a drawn shape); a
  soft contracting glow instead.
- Rays out: clumped angles, lengths 45-175, widths .35-1.7, per-ray delay and speed, a slight bend, brightness mixed;
  the biggest get a bright tip; the second wave only uses the thicker ones.
- Same reveal, timing and strength (jump 82).
Lesson for every piece: nothing evenly spaced or uniform; vary count, size, speed, timing and path.

## Round 20: the shower's sparks as glowing bodies, not wires (2026-12-22)

User on round 19: "much better", but the sparks still looked "wire-y" (thin even lines, crisp, bent, tied to the
centre). Now every spark going in and out is a body: a fat soft hot head (white-blue, cooling to blue), a short tail of
fading glows that tapers to nothing, a flicker, and specks crumbling off behind it late in its life. No lines, no bend;
the burst sparks start a little away from the centre. The ground ring lost its crisp hairline edge. Unevenness, reveal,
timing and strength unchanged (jump 82).
Lesson: sparks read as light when they are glowing bodies with short tapering tails, not lines.

## Blue locked (2026-12-22)

User: "much better, let's lock it". **Rare = Shooting-star shower, ending "Implode, then explode"** (XRs2 on
popup-r11.html, round 20 state). Next: purple (Lightning), then orange (Sky beam), green (Drop) last.

## Round 21: Lightning without screen shake (2026-12-22)

Purple pass. The strike itself is unchanged (liked). What the shake gave is won back around it:
- **Before:** violet static crackles over the ground near the spot, growing wider and denser with uneven gaps, over a
  violet glow pool that brightens; the streamer reaches up to the leader as before.
- **Hit:** a hold of about .1 s as it lands (hit-stop), and the sword itself jolts (down, a little sideways, a small
  tilt, settling in about .2 s); no screen shake, no camera kick.
- **After:** arcs snap from the blade into the ground now and then (uneven gaps), each with a small pop of sparks; the
  impact ring is narrower (half as wide) and broken into four uneven pieces with a violet edge; three glints scattered
  unevenly instead of nine in a row.
- Flash a little brighter: softened 124 (was 108), full 157; blue is 82, Sky beam 143 (orange gets its pass next,
  and must end up on top).

## Round 22: Lightning, back to the liked strike (2026-12-22)

User on round 21: "the lightning looks worse"; and the page should show only what is being looked at or compared.
- The page now shows only this round's three (the full set's code stays in the page, off the dock).
- Back to the Lightning they liked (full strength, clouds removed), round 21's extras dropped.
  **A** as liked, with its shake (reference only: the game can't shake the screen); **B** the same with only the shake
  and camera kick taken out; **C** shake out plus one bold change to the hit: an impact frame (the first 60 ms of the
  strike cut to black with only the bolt and the sword in pure white), then straight into a full white flash.
- Jump: A 150.7, B 150.5, C 150.8.

Round 22 verdict: the impact frame added nothing; **no impact frames in any rarity** (user rule). New ideas for
Lightning get pitched in words first (additions and polish around the liked strike), then only the picks are built.

## Round 23: Lightning, three new ideas (2026-12-22)

From six pitches the user picked 1 Thunder after the light, 5 Double strike and (curious) 2 Lightning scar, built as
three separate options on the strike they like (no shake, no impact frame), plus that strike as the reference. The
page shows only these four.
- **1 Thunder after the light (XLt):** the strike, half a beat of quiet, then the thunder at +.45 s: a deep boom, a
  violet light pulse, lopsided puffs of lit air rolling out along the ground at their own speeds (faster to one side),
  uneven dust and lifted embers.
- **2 Double strike (XLd):** a thin violet bolt straight down first (no screen flash), .3 s of a charge flickering on
  the ground, then the real strike, its bolt 1.7x thicker.
- **3 Lightning scar (XLc):** violet cracks race out from the sword (branches staggered by distance), burn white-hot,
  then cool tips first through deep violet to a dim glow; violet embers.
- The old thin oval ring is off all three (it read as a wire). Jumps ~150 (the strike's own flash).

## Round 24: Lightning, the hit as an explosion (2026-12-22)

User: the three ideas didn't change the effect enough; try an explosion at the strike; asked whether the reference was
changed (a small arc rises from the ground before the strike). Checked: that arc (the streamer reaching up to the
leader) is in round 10's Lightning (commit 35deee5) and in the "much better" version (c1a9679), so it was there from the
start. The reference is now a verbatim copy of c1a9679's Lightning (XLo; only id, name and rarity colour changed), so
edits to the shared lightning code can't touch it.
- **1 Plasma burst (XLp):** no rising arc, no shake. At the strike a violent burst of white-hot plasma blows out:
  46 uneven blobs, cooling white to violet as they fly (about 165 px), crackling arcs snapping through, a violet glow.
- **2 Eruption (XLe):** no rising arc, no shake. Tongues of violet plasma burst up out of the ground around the sword
  (13, uneven heights up to 2.3x the sword, white-hot at the root), then tear apart from the top into rising embers.
- **Verdict (2026-12-22):** the user likes **Plasma burst** (XLp): chosen for purple (Epic), open to touch-ups once all
  four tiers play together. Eruption set aside. Next: orange (Sky beam), ideas pitched first.

## Round 25: Sky beam with more sauce (2026-12-22)

The user picked the coordinator's combination: Converging light into the slam, the beam detonates, a sunburst ending.
Page: a frozen copy of the liked Sky beam (XBo, c1a9679 verbatim, shake included) and the new one (XBx), no shake:
- **Start:** five shafts of sunlight at uneven angles and widths swing in one by one (0.1-0.6 s), pivoting on the spot,
  each with a rising bell; they fuse as the beam drops.
- **Impact:** the full beam slams down and holds 0.42 s, burning the ring, spitting sparks at its foot.
- **Finale:** it squeezes to a thread (0.22 s), then detonates: a lumpy gold-white fireball (uneven lobes, ~230 px),
  a clumped front of hot bodies, sparks with tails thrown out; the sword is revealed in the blast.
- **Settle:** the burnt ring, up to 11 uneven sunlight rays turning slowly behind the sword, embers drifting up.
Flashes kept light (0.25 at the slam, 0.45 at the blast) after the critic flagged full washes.

## Round 26: Sky beam without the shake; all four together (2026-12-22)

The user preferred the original Sky beam over round 25's additions ("the original is better"). Orange = the liked
Sky beam (frozen copy) with only the shake and camera kick taken out (XBn); round 25's XBx set aside. Filmstrips of
both side by side: identical except the slam's first ~0.2 s, where the original pushes the view down ~20 px with an 8%
zoom kick; the no-shake one loses some weight there. Possible single fix, pitched in words only.
Then the user asked to see all four for the progression. Page: XU1 Drop, XRs2 shower (implode-explode), XLp Plasma
burst, XBn Sky beam without shake, one button each and one that plays all four with a 0.8 s pause. Measured jump:
0 / 82 / 151 / 142 (Epic is brighter at the hit than Legendary).

## Round 27: Conduit (purple) and Solar flare (orange) (2026-12-22)

User: blue has much more polish at the impact (gather, hold, release that reveals the item); orange has nothing like
it and purple doesn't feel struck by lightning. Picked the coordinator's Conduit and Solar flare. One change each.
- **Conduit (XLk):** the bolt now ends on the sword's pommel; the sword appears in it at contact. The bolt stays
  locked on 0.4 s while a white-hot current runs down the blade (front speeding up, the blade above it white and
  violet, sparks and small arcs spitting off the front). When it reaches the ground the Plasma burst goes off from the
  base. The burst, flash and scar are unchanged.
- **Solar flare (XBf):** the no-shake Sky beam unchanged through the slam. From 0.3 s the burnt ring ignites (uneven
  tongues), from 0.5 s four loops of solar fire curl up over the sword (thick ragged strokes, a bright running head,
  hot spots flowing along), at 1.3 s they whip outward and widen, with a heat wave of uneven fire clumps, sparks and
  a light gold flash (.4); then the settle as before.
Page: blue XRs2, XLp, XLk, XBn, XBf.

## Round 28: impacts rebuilt the way blue's works; orange first (2026-12-22)

User: Conduit and Solar flare "don't look good at all": messy, blurry, not hitting; blue is super clear. Diagnosis
(coordinator, agreed): blue goes dark to one point, one flash, then a clean sword, one ring and separate sparks with
dark space between; ours revealed the sword before the payoff and piled soft layers on it. Both set aside.
- **Orange, Sky beam ember burst (XBe):** build-up and slam as liked (no shake, slam flash shortened). The beam cuts
  out at 0.22 s; dark beat to 0.62 s with only the burnt ring smouldering and one point of light swelling; then one
  release: a short white-gold flash, a local bloom, 88 sharp embers (solid bright cores, short tails, three size
  classes, gold cooling to deep orange, 30% turning to rise), one clean ring, the sword revealed. The burnt ring fades
  out by 1 s after the release, so the end is sword + halo + name. No glints, dust or extra rings.
- Checked with a 6x4 film strip every 0.13 s against blue's (`/tmp/pw/strip.sh`), and the critic.
- **Verdict:** "now we're talkin, this is much better!" Frozen as XBe1. The user asked for ideas to make it more of a
  Legendary moment; of the coordinator's four they picked "the name ignites" (not "forged in the blast": the item is
  Blizzard's 3D model).

## Round 29: purple violet fork burst; orange name ignites (2026-12-22)

- **Purple (XLv), built the way blue works:** the storm and the leader as liked (no rising arc). The bolt strikes
  (short lavender-white flash .28), then the whole bolt is pulled down into the contact point (0.07-0.3 s) and a single
  violet point swells in the dark (to 0.5 s). Release: a violet ball of light (~380 px outer), a short flash (.3),
  13 forked bolts at uneven angles and lengths snapping out in three waves (0-0.26 s, each 0.1-0.17 s, with a flicker),
  a few violet sparks; the sword revealed, electrified: bursts of 2-3 violet arcs on the blade every 0.3-0.55 s and a
  violet halo. No scar, cracks, glints, dust or orange.
- **Orange + the name ignites (XBi):** XBe1 unchanged until the name; then the name burns in left to right like a lit
  fuse (speed by width, 0.55-1.1 s), a white-gold head, the last letters hot (gradient) cooling to Legendary orange,
  tiny embers lifting off the letters; the underline lights with it; the item type fades in after.
- **What the game's 3D models allow** (Arrivals.lua already notes a model can't be cut by a moving mask): SetLight
  (ambient/diffuse colour and intensity), SetModelAlpha, scale/facing are available; a flat colour fill (silhouette)
  and partial masks are not (confirmed in game 2026-12-23, see "Lighting test in game"). So the mockups' white-hot or violet-charged sword maps to SetLight in that colour fading
  back, plus our own additive glow textures behind/over the model. Everything else (balls of light, embers, forks,
  rings, flashes) is our own textures. The fuse name maps to one FontString per letter (or SetAlphaGradient) with our
  own glow texture as the head.
- **Verdict:** orange **locked as XBi** (ember burst + the name ignites: "small but worth keeping"). Purple XLv is a
  miss: "the strike got worse"; the strike itself must never slow (anticipation may); line-drawn crackle reads as an
  amateur mess. Back to the original Lightning as the base.

## Round 30: purple, the original with static sparks (2026-12-23)

Before: XLo (the original, frozen, with its shake). After: XLz, a copy of it with only the shake taken out and the
crackling arcs on the sword replaced by static-shock sparks (the user's idea): uneven bursts of 4-13 tiny blue-white
bodies popping off the blade edge with a small pop glow, dying in 0.1-0.3 s, busy right after the strike and then
occasional. No drawn lines. Flash and scar untouched (one change).
- **Verdict on XLz:** "it just looks like the old unlocked orange moment". Found: the original Lightning (and every
  lightning copy) drew the Legendary sword (model 5, the same as orange) with the orange Legendary name, a gold glow,
  gold and blue four-point stars, gold sparks, dust and an expanding ground ring, cooling to gold: all orange's.

## Round 31: purple, four separate ideas (2026-12-23)

A clean base shared by all four (XPb): the original strike at its speed, no shake; the Epic sword (model 4) and the
Epic name; all violet (no gold glow, ground ring, dust, stars or orange sparks); flash .26 lavender instead of the grey
.78 plus a local violet light; the scar fades out by 1.3 s; no crackling arcs on the sword; a soft violet halo after.
- **1 Blown transformer (XP1):** at the hit, 220 white-hot violet sparks blast out low and wide, skip once off the
  ground and die (0.4-0.8 s), with a flat violet flare on the ground.
- **2 Flicker strike (XP2):** the bolt flashes three times in 0.16 s on three slightly different paths, each lighting
  the sword, with a flash each.
- **3 Live charge (XP3):** after the strike the sword's violet glow and charge surge and stutter like a bad power
  line (0.25-1.7 s) with a buzz, then settle to a steady violet glow.
- **4 Static before the strike (XP4):** no leader and no slow beat: quiet, darker, 16 sparks of static lift off the
  ground and hover while a hum climbs, then the bolt hits with no warning at the same moment.
Page: XLo (original) + the four (+ the clean base).
- **Verdict:** the user likes **1 Blown transformer and 2 Flicker strike**; combine them.

## Round 32: purple 1 + 2 combined (2026-12-23)

XP12 (mode 'combo' on the clean violet base; XP1 and XP2 unchanged beside it): three flickers, fast and uneven (0-0.03,
0.05-0.075, 0.115-0.16 s), the first two lighter, the third the hardest (thicker bolt, bigger light, stronger flash).
The third sets off the transformer spray (220 white-hot violet sparks low and wide, skipping once) and the sword appears
in it. One payoff; the first flash still lands at the original moment, so the strike is no slower. Checked at phone width.
- **Verdict:** "yep lets go": **purple LOCKED = XP12** (flicker strike that blows the transformer), frozen as XPL
  (purpleLocked, a copy of purpleOpt as of round 32).

## Round 33: green Drop with a small crisp hit (2026-12-23)

XU1c: the Drop's fall unchanged. The landing rebuilt to blue's clarity: a local green-white bloom (130 px, gone in
0.3 s), 32 crisp green spark bodies (4 bigger) thrown out low and up with short tails and dark space between, one clean
green ring (gold-free, ~70 px), no dust; still no screen flash so it stays below blue. Page: XU1, XU1c, blue.
Critic pass: the ring was a perfect ellipse and a soft haze blurred the sparks. Fixed: the ring is 3-5 arcs of random
length and brightness with gaps, the bloom is smaller (80 px) and quicker, the sparks split unevenly left/right.
- **Verdict:** "I like the new shockwave but i dont like the sparks they dont really make sense and they look like water
  drops". Round 34: greenRing(bold): XG1 = A, the broken ring as it was with no spark spray and no drifting motes;
  XG2 = B, the ring a bit wider and thicker and the flash at the point brighter. Both put a green glow and hairline
  under the name (R10name gained an optional colour NC, default orange; the locked options are unchanged).
  Page: XU1, XG1, XG2, blue.
- **Verdict:** "A but we didnt have to remove the sparks aura that it had, just the sparks imapct".
  **Green LOCKED = A + the Drop's drifting motes**, frozen as XGL (greenLocked; ring as in A, green name glow, no impact
  spray). All four tiers are now locked: green XGL, blue XRs2, purple XPL (XP12), orange XBi.

## Round 35: the four locked landings on one page (2026-12-23)

The page shows only XGL, XRs2, XPL, XBi with "All in order". Strip (strips/final-four.jpg): the length climbs (green
~0.5 s, blue ~1.6 s, purple ~1.8 s, orange ~2.5 s) and so does the size. Watch: blue's full-screen white flash is the
brightest frame of the four, purple's peak is a local violet bloom with no screen flash, and orange's flash is warm
and softer. So in peak brightness, blue outshines both higher tiers.
- **Verdict:** "Yeah maybe we should remove the extra birhgt flash. Agreed on the glow but purple has the orange glow too".

## Round 36: blue without the screen flash; name glows in each tier's colour (2026-12-23)

XRsL (showerLocked, frozen): XRs2 with only the two screen-wide 1000 px wash glows removed; the 150 px burst at the
sword, the implosion, ring, sparks and timing are unchanged. XRs2 stays as the old copy. R10name's glow and hairline now
take the tier colour: blue on XRsL, violet on XPL (edited in purpleLocked), green on XGL; orange keeps its own.
Strip check: the release still reads as a hit (a tight near-white bloom after the dark beat), more focused, less shock.
Blue's core is still about as bright as purple's peak, which is bigger but dimmer. Orange's wash tops all four.
Page: XRs2, XRsL, then the line-up XGL, XRsL, XPL, XBi ("Green to orange" plays the four).
- **Verdict:** "I think they look good". **The final set is locked**, as on the page:
  - Uncommon (green): XGL, the Drop with the broken shockwave ring, drifting motes and a green name glow.
  - Rare (blue): XRsL, the shooting-star shower (implode, then explode) with no screen-wide flash and a blue name glow.
  - Epic (purple): XPL, the flicker strike that blows the transformer, with a violet name glow.
  - Legendary (orange): XBi, the ember burst with the igniting name.
  Left as they are: blue's faint gray halo and purple's strike heat (offered, not asked for).
  Lessons are in wow-addon-kit 0.13.4 (wow-animation-craft section 10).

## Lighting test in game (2026-12-23)

A throwaway addon (DL Light Test, `/dllight`; client 1.60.1 build 71619) held real weapons beside pictures of the four
locked mockups at the same moments: light only, light + our glow art, light + glow + a fog-colored second copy of the
model. Numbers are the average brightness of the weapon's own pixels in the screenshots (0-255).

- **No color fill: the line above stands.** `SetFogColor` is accepted, but nothing changes on screen, with the fog range
  as it is (0 to 1) or squeezed (0 to 0.01): the pictures are the same. The copy showed up as a plain, unlit weapon and
  dulled the lit one under it. Don't build it.
- **`SetLight` works but isn't enough alone.** At about twice the normal strength the hit is only 1.3-1.6 times as bright
  as the settled weapon (green 118 to 184, blue 128 to 167, purple 96 to 146, Thunderfury 125 to 154). It brightens the
  weapon's own texture, so dark and strongly colored parts keep their color. Stronger light was not tried.
- **Light + glow in front is the way.** Weapon brightness at the hit, light only / with glow:

| | Hit | Against the mockup |
|---|---|---|
| Green (XGL) | 184 / 225 | Close: near-white blade, and it settles as fast. |
| Blue (XRsL) | 167 / 201 | Short at the hit, where the mockup's burst hides the blade; that burst wasn't in the test. The settled blue aura is close. |
| Purple (XPL) | 146 / 252 | Matches at the hit (97% of the blade is white). Then the violet goes too soon: at 0.3 s it is back to gray steel, the mockup is still pale violet. |
| Orange (XBi) | 154 / 198 | Open. Only Thunderfury was tested: its core goes white, but the blade stays blue and its own effect keeps playing. The warm glow around it matches. |

**What the build does differently from the mockup:**
1. The white-hot blade is a bright soft glow in front of the model plus `SetLight`, not a recolored blade. Purple's
   strength at the hit (several stacked glows in front) is the level to aim for.
2. Blue: draw the burst's white core in front of the weapon at the release, so the weapon comes out of the light.
3. Purple: hold a violet glow in front for about 1.5 s, fading. The light alone doesn't turn the metal violet.
4. Orange: more warm-white glow in front at the release. A weapon with strong colors or its own effect keeps them.
5. A blade-long glow strip shows beside curved or thin weapons (seen on blue). Use wide, round-edged glows.
6. Fit the size per weapon: at one camera setting Thunderfury overflows its space while the others fit.
7. Direction: pitch 270 degrees points the weapon up, so the mockups' point-down needs 90 (to confirm in the build).

## Item sizes (2026-12-23: tested in three runs; the rule for the build is settled)

User, 2026-12-23: how much weapon sizes differ is an issue. Nothing is built until everything is designed.

### Rule for the build

| Kind | Shows | Height | Width limit | Turned to you |
|---|---|---|---|---|
| Two-hand | 3D | 1 | .6 | side, facing 90 |
| One-hand, fist | 3D | .88 | .55 | side, facing 90 |
| Dagger, thrown | 3D | .72 | .5 | side, facing 90 |
| Bow, gun | 3D | .88 | .65 | side, facing 90 (gun not tested) |
| Crossbow | 3D | .66 | .75 | facing 0, arms spread |
| Wand | 3D | .66 | .45 | side, facing 90 |
| Shield | 3D | .72 | .72 | facing 270, its front |
| Held off-hand | 3D | .6 | .6 | side, facing 90 |
| Shoulder | 3D | .5 | .65 | facing 90, the outer plate |
| Helm, all else | flat card | | | |

Height and width are shares of the two-hander's height, which each rarity's design sets. The styles may tune them.

1. **Load** with `SetItem`, as View.lua does. No loaded event and no file ID after 1 s: the flat card, for good (a late model
   doesn't swap in). In the test everything that loaded did so at once.
2. **Measure** with the hidden `ModelScene` actor: the active box and the max box. No plausible active box (0.05-20 units)
   within 0.5 s: the flat card. The popup waits for this before it opens, so nothing changes on screen.
3. **Stand up** the longest side for the kinds shown from the side, by pitch (90 points down, 270 up). An item whose longest
   side is already Z (fist weapons) gets no pitch.
4. **Fit:** px per unit = the smaller of height / box height and width / box width; camera scale = 2 * 35 / px per unit in a
   170 px tall frame (the 35 grows with the frame's height). Lowest point on the ground line, by moving the frame.
5. **Too low:** `PlayerModel` centers on the max box, which effects can stretch. Gap = max box center Z - active box center Z.
   Raise the frame by gap * px per unit. On the two low items that comes within about 6 px of what the screenshot shows
   (worked out from it, not run in game).
6. **Loads but stays invisible:** the same cause. The gap is 9.6 on Rhok'delar and 9.9 on Brightly Glowing Stone, against
   0-0.33 on the ten that show. Gap over 1: the flat card. This needs no list of items.
7. **Exceptions by item ID:** none needed. Optional: Skullflame Shield (1168) lies on its side; pitch 270 stands it up.

**Helms:** a flat card. The likely reason they never load is that the game keeps a separate helm model per race and
gender, so the item alone names no model (likely: the client's `ComponentModelFileData` table has race and gender
columns; not confirmed for these helms). The other way is the player's own
character in a `DressUpModel`, undressed, wearing the helm, zoomed on the head. Not worth it for popups: it never
worked here (see "Armor in 3D"), costs a whole character per popup, and shows a face more than an item. If the mannequin
gets built for the appearance moment, helms can use it there. Drop INVTYPE_HEAD from MODEL_SLOTS in the build, which also
saves the 1 s wait, and correct "helms" in the 3D line of `docs/curseforge.md`.

### How it was tested

- **Today:** View.lua sets one camera distance for every item (`ModelZoom` x the style's zoom x `MODEL_ROOM`), so items
  show at their models' own relative size. Nothing adjusts per item, except the player's one "Item size" slider.
- **Can the game tell a model's size?** `PlayerModel`, which draws the item, has no call for it. A `ModelScene` actor does
  (`GetActiveBoundingBox`), so: `PlayerModel:GetModelFileID()`, a hidden actor with `SetModelByFileID`, read its box.
  It works on this client (run 1 below).
- **Fit:** a set height per kind, as a share of the rarity's height (two-hand 1, one-hand and ranged .88, dagger .72,
  shield .72, wand .66, off-hand, helm and shoulder .6), a width limit per kind (.45-.75), whichever is smaller; the
  lowest point on the ground line. The shares are a first guess, to be tuned on the test's screenshot.
- **If the box is missing or wrong** (a model with a large effect may report too big a box): a camera setting per kind,
  plus a short list of exceptions by item ID (Thunderfury first).
- **Test:** DL Size Test (`/dlsize`), 20 items over all kinds: one camera distance on top, fitted below, the box and
  camera distance written under each.

### Run 1 (screenshot, client 1.60.1 build 71619)

- **The size is reported and right.** All 18 models that loaded gave one. At one camera distance most weapons come out at
  33-38 px per unit of reported length (the smallest, Gut Ripper, 31), whether 0.7 or 3.1 units long, so the default
  camera is the same for every item and the box can drive the fit.
- **The fit works.** Seven one-handers from 1.0 to 3.1 units long (not the fist weapon) became about 80 px tall, seven
  two-handers 84-95 px. Thunderfury needs no exception.
- **Floating tips: the test's own scale guess** (55 px per unit against about 35), not the box. With the right number the
  tips should touch the line; run 2 checks it. Perdition's Blade is drawn about 12 px lower than the others at the same
  camera distance (explained in run 3).
- **The huge numbers are `GetCameraDistance`**, which returned garbage for some items. They pushed the sizes out of view
  but weren't used in the fit. The build doesn't call it, and ignores a box that isn't a plausible size (0.05-20 units).
- **Stand up the longest side**, not always X: the fist weapon's long side is Z, so tipping it up laid it down.
- **Shields show edge-on at facing 0.** View.lua also uses facing 0 for them, so today's popups should have it too
  (not checked in game).
- **Left open for run 2:** Rhok'delar loaded but drew nothing; Lionheart Helm and Herod's Shoulder never loaded.

### Run 2 (screenshot, same build)

- **35 px per unit is right:** fitted items stand on the line, bows, crossbow, off-hands and the fist weapon included.
- **Which side faces you:** shields 270 degrees (clear on Draconian Deflector and Skullflame, less sure on 19349), bows
  from the side (90 or 270; a thin line at 0), the crossbow from 0 or 180 (arms spread).
- **Drawn too low (explained in run 3):** Perdition's Blade and Skullflame Shield, though their boxes look normal.
- **Loads and reports a size but draws nothing (explained in run 3):** Rhok'delar, Brightly Glowing Stone.
- **Helms and shoulders:** Lionheart Helm, 16963, 18817 and Herod's Shoulder never loaded, with the same `SetItem` call as
  View.lua (which clears the model first) or with `SetItemAppearance`. They can be shown, though: the user's popup on
  2026-12-22 showed Unstable Crystalline Shoulderpads (273047, leather) in 3D. Why that one and not these isn't known, and
  the code doesn't answer it: View.lua falls back to the flat card whenever nothing loads.
- **Run 3** (`/dlsize` again): 13 helms and shoulders, 273047 and the worn ones included, each loaded four ways, with
  whether the character can wear it; the two empty items the same four ways; the two low ones turned, with the max box;
  the crossbow and shields fitted on their better side.

### Run 3 (screenshot, same build)

- **Shoulders load:** five of six, leather and plate among them, worn or not, in all four ways. Herod's Shoulder never does (see below).
  Facing 90 shows the broad outer plate on four of the five; facing 0, today's side, shows them edge-on or from inside.
- **Shoulders came out up to about 18% taller than planned** and dipped under the line: they are small, so the camera is
  close and the near side looks bigger. Hence .5 instead of .6.
- **Herod's Shoulder, likely cause (the user's idea, 2026-12-23):** the pad shows on one shoulder only, and the call loads
  the other, empty side. It fits: item display data holds two models per item (`ItemDisplayInfo.ModelResourcesID[2]`).
  Not confirmed: this item's own row wasn't read.
- **The other side can't be asked for:** `SetItem`, `SetItemAppearance` and the ModelScene actor's `SetModelByHyperlink`
  take no side (retail API docs). `SetModel` with the other side's file ID would need a hand-kept list of files, and
  probably textures too. A dressed character would show it, at the same cost as for helms. So one-sided shoulders that
  load nothing get the flat card, by rule 1, with no list.
- **Helms:** none of six loaded in any way, whether or not the character can wear them (seven tried over the runs).
- **Max box:** its center matches the active box on everything that sits right, and is higher on the two low items
  (0.26 and 0.33) and far higher on the two invisible ones. The drop stays the same however the item is turned.
- **Crossbow, Draconian Deflector and 19349** read well on the side chosen for them.
