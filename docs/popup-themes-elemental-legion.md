# Popup landing themes: Elemental and Burning Legion (1.7.0, stage 3)

New landing themes beside the locked "From the sky" set (docs/popups.md). Legendary only this round; the user then
decides which themes get all four rarities. Page: `docs/mockups/popup-themes-elemental-legion-r1.html`, sources in
`docs/mockups/src/popup-themes-elemental-legion/` (they build in `/tmp/t`: copy them there, then `sh mk.sh`).

## Brief (user, 2026-12-23)
- Elemental: an "avatar" idea. No air. Earth is rock coming out of the ground and breaking the crust, probably a higher
  rarity; the Legendary uses water, earth and fire together. Rock is allowed in this theme only.
- Warlock was asked for, mixed with the Legion, then dropped: strictly Burning Legion, no class themes.
- Still holds: no shake, impact frames or full-screen flash; nothing like water drops or rain; whole weapon visible;
  nothing evenly spaced; hit, dark beat with one point, one release that reveals the item, clean settle.

## Round 1 (2026-12-24, awaiting the verdict)
- **EL5 Elemental** (release at 2.30 s): a seam of light, the crust breaks outward and eight stones punch up on uneven
  beats with an overshoot; water (0.62) and fire (0.84) leap out and orbit on opposite tilts with loose rock between
  them, the orbits tighten and speed up, all meet in one point (2.02); dark; release: water and fire whip out along
  their own planes, the rocks fly, the stones are shoved outward and lit gold. Thin ribbons circle behind the sword,
  gone by about 6 s.
- **BL5 Burning Legion** (release at 2.20 s): the dark gathers (0-0.7), eyes part (0.72), open wide (1.12), blaze and light
  up brow and horns (1.46), snap shut (1.84); black, one fel spark; hellfire: a column behind the sword, a broken ring of
  fire running outward, cracked glowing ground that cools. Orange halo and name.
- The name ignites as in the locked Sky beam, the fuse's head in the theme's colour.
- Critic (kit role) said FIX on both; applied: ribbons no longer cross the blade, a real first break (light, chips,
  overshoot), the crust fades into the ground, even spread of embers; the ring tapers at its sides, the column stays green
  behind the blade, no lit outline all round the head, no nose lines, horns hidden until the eyes light them.

## How it is drawn, and what that means for the build
Rocks, stones and crust are painted once per pixel (WebGL) into picture sheets (`art_*.webp`: plain, lit warm, lit cool; the
lit ones are laid over additively, which is how the stones catch the fire and the flash). Water, fire, the head and the
hellfire are painted live per pixel in the mockup. The addon can't run shaders, so each of those becomes a frame sheet
rendered from the same code; not tried in game yet, and the sheets' size on disk needs a check before the build.
Checks: every piece at 1/240, 1/60 and 0.05 s steps ends by itself; dark, grass and bright grounds; phone width.

## Round 2 (2026-12-24): flat, in the addon's own hand

User on the 3D look (said about the chests and Treasure, and asked for every theme): "i dont want 3d", "match our addon".
Page: `docs/mockups/popup-themes-elemental-legion-r2.html` (same live link). Same ideas, timing and sounds as round 1; only the drawing changed.

- **Compared with** the shipped mining textures (`MineFlake*`, `MineCore*`, `MineGem`, `SkEnFlame`), the mining and fishing moments and the locked landings:
  the addon draws small flat shapes in two or three shades, and lets glow, rays and rings do the work.
- **Elemental:** stones, slabs and loose rock are flat facets in the mining stone's greys, gold light and rays come from the break, water is three
  flat blue bands, fire three nested flame shapes. The stones sink back after the release; both streams stay behind the sword.
- **Burning Legion:** the demon is one flat silhouette with lit planes; the horns have one lit face and a thin edge; the fel fire is curling tongues in
  flat greens on a common bed; the cracks are tapered shapes.
- **Tried and dropped:** wide leaf-shaped flames read as lettuce, a skyline of peaks as mountains; glowing noise fire looked rendered next to flat stone.
- No WebGL and no baked pictures any more (round 1's painter is in `src/.../r1/`). Everything is polygons and glows.
- Checks: ends at 1/240, 1/60 and 1/20 s steps with no page errors; stills on dark, bright and grass ground; PC and phone layout. One critique pass
  on stills, its fixes applied, not run again after them. Not watched at live speed, not heard, not tried in the game.

## Round 3 (2026-12-24): Burning Legion Legendary, two new ways in

Page: `docs/mockups/popup-themes-elemental-legion-r3.html`; sources in `docs/mockups/src/popup-themes-elemental-legion/`
(`legion2.src.js` is the new code; `mkl2.py` lifts the horns, ground and demon from round 2's frozen `legion.js`).
All six themes are being done, one at a time, Burning Legion first. The user liked round 2's fire, circle and cracks
and allowed changing them to feel more like a Legendary moment.

- **The slam** (BL6): a burning claw hangs, winds up and slams; the circle runs out from under the palm; dark, one light
  under it; the column with the weapon, then the demon's face behind it as the column drops; the fire goes into the weapon.
- **The falling eyes** (BL7): the eyes drop out of the face, each burns half a circle, they meet in the middle; dark, one
  point; the circle bursts out, two flames curl into horns round the weapon and the eyes open between them.
- Both: the weapon keeps four small flames while the cracks cool. BL5 is round 2's version, unchanged, for comparison.

Lessons:
- A filled, bright fire face looked silly (twice). Horns made of fire with only the eyes in the empty space worked.
- Column, face, eye flames and sparks peaking together was a pile-up; the same parts one after another read clearly.
- Two trails curling into the middle of a circle make a yin-yang mark: the trail stops at the circle, only the eyes go in.
- Sparks need short lives; dots still hanging after the fire is gone look like a mistake.

Checked on film strips (dark, bright and grass) and at three frame rates. Not watched at live speed, heard, or tried in game.

## Round 4 (2026-12-24): three spell scenes, no demons

Round 3 was turned down: the user wants Burning Legion to be spells and effects, not demons, and several scenes that differ
from each other instead of more versions of one. Page: `docs/mockups/popup-themes-elemental-legion-r4.html`; the code is
`spells.src.js` (built by `mksp.py`, which lifts the cracks and the flames of the circle from round 2's `legion.js`); the page
files of round 3 are in `src/.../r3/`.

- **The ritual** (LR1): fire closes a circle, runes stand up out of it faster and faster, the centre pulls it all in; dark,
  one point; an eruption throws the weapon up. It hangs over the runes, which keep smoldering.
- **The fel portal** (LR2): a point of fire burns a wide, round, jagged gate through the air and drinks in what is near; it
  collapses; dark, one point; the edge breaks into burning pieces and the weapon comes out of the depth.
- **The breaking seal** (LR3): chains bind a knot of fel fire, it heaves three times and they heat up, they crush it; dark,
  one point; every link snaps and the fire leaves along the chains' lines. Three broken links stay, cooling.

Rules from this round:
- The portal must never look suggestive (user): always as wide as it is tall, hard broken edges, no slit, oval or petal at
  any moment, also while opening and closing.
- Round-headed sparks with tails read as tadpoles: sparks are flat slivers, what the portal pulls in are cornered chips.
- Things that read as something else on stills: a fire ball in rings = an eye; plates with bright seams = a football; flames
  pointing out all round = a cannabis leaf; loose flame tips = leaves; two runes stacked = a little figure.
- Runes: chisel cuts that touch each other read as runes, loose cuts read as shards. Ours are invented; keep them clear of
  real ones (cross, Sowilo, Tiwaz, Algiz, Othala, Wolfsangel).

Checked on film strips (dark and bright), at phone and PC size, and at three frame rates. Not watched at live speed, heard, or
tried in game.

## Round 5 (2026-12-24): the Dark Portal

The user's verdict on round 4: "a little weak compared to our others", "a little messy"; the chains suit Yogg-Saron (moved to
the Old Gods theme). New direction: the Dark Portal itself, rising out of the ground. Page:
`docs/mockups/popup-themes-elemental-legion-r5.html`, only the Dark Portal and the locked sky Legendary (XBi) to compare. The code
is `gate.js`; round 4's page files are in `src/.../r4/`.

- **The Dark Portal** (DP): green light cracks the ground (0.02 s); spikes first, then three uneven heaves (0.26, 0.60, 0.94);
  it stops dead (1.22) with a low bank of dust; silence; the guardians' eyes (1.46, 1.56) while the stone sinks into the dark;
  the gate ignites and the weapon comes through in one hit (1.96, XBi's is at 2.0); the blast lights the bowls; the name from
  2.62; the gate goes dark behind it and is gone by about 4.2.
- Tried and cut: the bowls catching one by one, fire climbing the frame, and a collapse to one star. They put the hit at 3.18 s.
  The two pairs of eyes are the one point in the dark beat now.
- The guardians are stone and never move; only their eyes light (demon designs were turned down).

How it is drawn: the gate is painted once by code into three still pictures (dead violet stone, lit green, night) and light is
cross-faded between them. In the game that is three textures and alpha, plus wisps, rays and slabs as separate pieces.

Lessons:
- One heavy object with painted detail, lit by its own light, beats many small outlined shapes. That was round 4's mess.
- The swirl: nested torn edges read as ripped paper, scalloped layers as a flower. Tapered wisps winding inward over a soft green
  rim read as the Dark Portal at once.
- Dim stone with a darker picture, never by lowering its alpha: on bright ground the gate turned to glass.
- An empty pointed hood opening is an almond slit: give it a squared collar and a shaded face.
- A ruled bright outline and a pale square read as a lit screen: uneven edge pieces, green with a small white core.

Checked on film strips (dark and bright), at phone and PC size, and at three frame rates. Not watched at live speed, heard, or
tried in game.

## Round 6 (2026-12-24): the gate gets swallowed

Verdict on round 5: "really really cool but its just not hitting for me as much as i want to like it". Our guess, not confirmed by
the user: the hit never left the frame, so the rise was the biggest moment. The user picked "the gate gets swallowed" out of
three pitches (the others: thrown through, the Legion's mark). Page: `docs/mockups/popup-themes-elemental-legion-r6.html` (this one,
round 5's portal unchanged, XBi). Code: `swallow.js`; `gate.js` now shares the rise through `gateKit`. Round 5's page files are in
`src/.../r5/`.

- **The gate gets swallowed** (DS): the same rise, faster (stops at 0.88 s); eyes (0.99, 1.05); the portal opens too hard (1.12)
  and the stone cracks; it is dragged in from 1.28: statues and steps, beams, serpent, corners last; one star (1.90); release
  (2.13, the weapon shows at 2.15; XBi's at 2.0). The whirl blows back open as a broken ring of fel fire that flies off the
  stage. A soft glow of the portal stays behind the weapon.
- The pieces: ten jagged pieces cut from the same gate picture. Each point goes half its own way (that bends the stone) and half
  with its piece as a lump (that keeps it a piece). In the game: one texture per piece, moved, turned, scaled and bent with
  vertex offsets; untested.

Lessons:
- 24 pieces bent fully toward the middle turned into dark claws and feathers. Ten chunky ones in waves read at once.
- Outward curved strokes with a dark outline read as grass blades and pea pods. The same strokes laid along a ring, as light, read as
  the portal bursting.
- A trace drawn with lines reads as a frame or a logo; a blurred, broken glow does not.
- The backing of the whirl must stay inside its green edge, or black crescents show on bright ground.

Checked on film strips (dark and bright), at phone and PC size, and at three frame rates. Not watched at live speed, heard, or
tried in game.

## Round 7 (2026-12-24): the corruption, the fel storm

Verdict on round 6: "pretty cool but doesnt have the same feeling of suspense that our other orange has since everything has to
happen so fast", and "most important of all i want it to feel punchy atleast the impact". Both Dark Portals are set aside
(`gate.js`, `swallow.js`, page files in `src/.../r6/`). The user picked two of the pitches. Both are pure light: no objects, no
creatures. Page: `docs/mockups/popup-themes-elemental-legion-r7.html` (the two, and XBi). Code: `storm.js`.

- **The corruption** (CO): the gold light of any good drop; green gets in from one side and eats the beams from their ends inward in
  four lunges (0.50, 0.95, 1.32, 1.60); the gold pushes back after each, weaker; choked at 1.80; dark with one trembling point
  1.98 to 2.44; then the same beams thrown back out at once, gold at the root, green at the end.
- **The fel storm** (FS): green fire whips into one whirl and snatches tighter four times (0.62, 1.06, 1.40, 1.64), slipping back
  a little between; shut at 1.80; dark 1.94 to 2.40; then three uneven arms swing wide open.

Why round 6 had no punch, measured with `lum.js` (mean brightness of the popup area, one line per frame):

| | before | first bright frame | peak | frames to peak |
|---|---|---|---|---|
| XBi, beam (1.38 s) | 26 | 127 | 127 | 1 |
| XBi, reveal (2.0 s) | 13 | 65 | 82 | 3 |
| r6, gate swallowed | 9 | | 101 | 9 |
| CO (2.44 s) | 9 | 127 | 127 | 1 |
| FS (2.40 s) | 9 | 116 | 119 | 1 to 4 |

Lessons:
- A hit is one frame. A burst that grows over nine frames has the same peak and no punch. Start at full size and full light,
  with the weapon at full brightness on that frame, and let everything after it fall.
- Suspense is one thing repeating at uneven, shortening gaps, with a small give between. A new element resets it.
- Veins creeping over a glow read as kelp; beams changing color from the ends inward read as corruption at once.
- A burst of equal curved strokes round a center reads as a flower or feathers. Three arms of unequal size do not.
- A tight ring with a dark middle reads as an eye. Let the strands run in to the middle as it tightens.
- An expanding filled disc looks muddy over beams; the beams alone are stronger.

Checked on film strips (dark and bright), at phone and PC size, and at three frame rates. Not watched at live speed, heard, or
tried in game.

## Round 8 (2026-12-24): the set, with two Epics to choose from

Verdict on round 7: the fel storm is the Legendary direction, still open to changes; the corruption was turned down as the Epic too.
The user picked two Epics to compare. Page: `docs/mockups/popup-themes-elemental-legion-r8.html` (all five, and the four in
order with either Epic). Code: `kindle.js`; round 7's page files are in `src/.../r7/`.

The fire is fel green in every rarity. The light inside the burst and the glow that stays on the item are the rarity's color.

- **Uncommon, the flare** (FG): a spark, one small flame (0.12), gulps shut (0.29), and one sharp flame snaps up off the item (0.38).
- **Rare, the ring** (FB): fire runs round the ground after its own tail (0.06 to 0.90), slams in, dark (1.02), and goes up blue with
  the item while the ring is thrown back out (1.16).
- **Epic 1, rain of fire from below** (EJ): five jets, each its own flame, closer and sooner (0.16, 0.56, 0.86, 1.08, 1.23); dark with
  a glow in the ground (1.42); the biggest under the item (1.86).
- **Epic 2, the unstable core** (EC): a lump of fire gives on one side, clenches, gives on another (0.46, 0.80, 1.04, 1.20), purple breaking
  through; shrinks (1.36), dark (1.54), blows along one tilted line (1.86).
- **Legendary, the fel storm** (FS): unchanged.

Brightness on the hit's first frame (`lum.js`, `ref.js` for the sky set; before -> after):

| | Uncommon | Rare | Epic | Legendary |
|---|---|---|---|---|
| Burning Legion | 27 -> 35 | 27 -> 52 | 17 -> 73, 16 -> 77 | 9 -> 116 |
| Sky set | 27 -> 28 | 27 -> 44 | 11 -> 66, second hit 91 | 26 -> 127, second hit 65 |

Lessons:
- Separate blades standing on a ring read as grass, loose licks round a ball as fingers or a paw, hugging strokes as a fruit, bubbles as broccoli.
  A fireball read at once when the lump was one melted body with ragged, uneven tips on top.
- A dark edge under each stroke turns fire into kelp. Lay the green under the whole flame first, then all the light over it.
- A soft edge that grows with the stroke's width shows as a pale kite round wide flames. Keep it a few px.
- A torn-off lick must thin and fade as it goes, or it is a leaf.
- A dark oval behind the weapon is an almond slit on bright ground. A dark outline in the weapon's own shape works.
- The storm's ray picture was painted by the browser on the hit's first frame, about 0.4 s of stutter the first time it played. It is
  painted at load now. Check the slowest frame on a fresh page, not after the screenshots.

In the game: the core is worked out per pixel here; there it would be soft glows laid over each other, or a frame sheet. Untested.

Checked on film strips (dark and bright), at phone and PC size, and at three frame rates. Not watched at live speed, heard, or
tried in game.

## Round 9: Burning Legion, four kinds of magic

Verdict on round 8: the unstable core for Epic, but the four felt too alike and less polished than the sky set, and they don't all have
to be green fire. The cause: every piece had the same recipe (shrink to a dot, dark, burst). Now each rarity has its own color,
shape, direction and rhythm, and only the Legendary has the dark beat. Code: `magic.js` (the four), `sky.js` (the locked sky set, for the page).

The sky set, from film strips, as the bar:

| | Direction | Rhythm | Hit and settle |
|---|---|---|---|
| Uncommon | down | one beat, lands at 0.27 | small flash, thin broken ring, soft halo, motes |
| Rare | down, then out | three uneven small stars, a big one, pieces snap in, burst at 1.15 | double ring, clumps of two sizes of bits, bits stay at the foot |
| Epic | down, in jagged branches | stop and go, strike at 1.58, last flicker at 1.70 | low wide spark spray, scorch fades |
| Legendary | in, then up and down | long hold, slam at 1.38, dark, release at 2.0 | widening ring, big embers, the name burns in |

What carries it: even glows with crisp cores, a ground they touch, bits in clearly different sizes, something left behind.

The Legion set (a little fel green in each):
- **Uncommon, the fel flame** (MG, green): a spark, then a full flame at 0.20. Tears away upward, a small lick stays at the foot.
- **Rare, the summoning** (MB, blue): eight runes click in unevenly (0.07 to 0.80), the circle flares (0.86), drops open into a round portal
  flat on the ground (0.94), the item shoots up out of it (1.12), the hole closes.
- **Epic, the unstable core** (MP, purple): a heart of light with shadow winding over it. Seven tears (0.42 to 1.44), bigger and shakier at
  each, never smaller; stops dead at 1.52, blows at 1.64.
- **Legendary, hellfire** (MO, red and orange): fire comes in from all sides, four snatches (0.66, 1.08, 1.40, 1.62), dark from 1.92, a
  tower of flame at 2.36 that leaves the ground burning.

Brightness on the hit's first frame: 27 -> 40, 39 -> 66, 48 -> 89, 14 -> 106.

How it is drawn, and why it looks better: fire, shadow and the portal are worked out from tiling noise on a small grid and drawn up soft
(`field`), and glows come from a small blurred copy of the bright parts (`bloom`) instead of stacked strokes, which had shown bands.

Lessons:
- A black ball with a bright rim is a hole. The light belongs inside, with shadow strips winding over it.
- Smoke-dark edges are right in the storm but look charred on the tower; its edge goes from orange to deep red to nothing.
- A flame with a flat foot stands on a shelf. Let the bottom edge be ragged and run fire out over the ground.
- A burst of equal tongues is a flower: a few much longer, gaps between, dying at different times.
- Straight parallel light streaks read as wires or rain, also when they go up.
- White light on white: on bright ground the runes and rings need their own blue, drawn normally, under the glow.
- Noise that scrolls by `t * speed` where the speed also changes can stand still. Scroll by time since the hit.

In the game: the fire, core and portal would be frame sheets made with the texture tool, the runes, rings and glows ordinary textures. Untested.

Kept for later: Rain of Fire, Summon Infernal, falling things, a purple or small Dark Portal.

Checked on film strips (dark and bright), at phone and PC size, and at three frame rates. Not watched at live speed, heard, or
tried in game.

## Round 10: a stronger hellfire, and an aura for each piece

Verdict on round 9: "Much much better", green, blue and purple the best, hellfire very cool but could use a little work. The fel flame, the
summoning and the unstable core are frozen; `same.js` compares them frame by frame with round 9 (no frame differs with the auras off).

**Hellfire, new** (MN, `hell2.js`; the round 9 one is MO):
- The ring comes in dark red and smoldering and heats up at each snatch, so size goes down while heat goes up.
- The last spark turns fel green 0.15 s before the hit, with one small high note.
- The hit (2.36): fire runs out flat along the ground, wider than the ring ever was, and a broader tower goes up. First frame 15 -> 126 (round
  9: 14 -> 106; the sky Legendary's beam 26 -> 127).
- The fire is darker close to the weapon, so its shape is clear from the first frame.
- The tower lets go in tongues at different times. The ground keeps smoldering, with small fel licks that come and go.

**Auras** (`auras.js`), one quiet loop behind the item in place of the drifting sparks, each grown out of what the landing leaves:
- Uncommon: the lick at its foot keeps burning; now and then one climbs a side.
- Rare: three runes don't fade with the circle. They lift off the ground and go round the item, dimmer at the back.
- Epic: shadow curls round it in an S; now and then light shows inside one stretch.
- Legendary: smoldering ground, faint warmth rising, embers in uneven puffs. A real heat shimmer (bending what is behind) isn't something
  addon textures can do, so the warmth is a soft rising texture.

Lessons:
- A big dark pocket behind the weapon turned the tower into a doorway. Keep it close to the weapon, and keep it moving fire, only darker.
- Fire on the ground drawn from plain noise looks like camouflage. Streaks that run outward from the middle, flattened, read as a blast.
- Small green flames with dark edges are grass or crystals. Bright all the way to a soft edge, coming and going, they are fire.
- Two wisps bowing out on both sides make an almond. Let all strands follow the same turn.
- A warm haze in big soft shapes is brown smoke. Narrow rising streaks, faint.

How heavy it is: the working out of the fire takes about a tenth of the time, the rest is painting, which a phone does on its graphics chip
(none here). With the processor slowed four times the set's middle frame is 10 to 22 ms, against 37 for the sky Rare and 1 to 8 for the
other sky pieces; the hits are the heaviest moments (up to about 70 to 130). The page draws a little coarser by itself if frames come slow.

Kept for later: the sky set's own auras, if these are liked.

Checked on film strips (dark and bright), at phone and PC size, and at three frame rates. Not watched at live speed, heard, or
tried in game.

## Round 11 (2026-12-24): sharper, and a new build-up for hellfire

Verdict on round 10: the fire looks "a little pixelated/blurry" next to the sky set, no visible difference between the two hellfires ("the
little core exploding into hellfire is the best part but the leadup doesnt feel as strong"), auras are a plus except green's.

**Sharp fire.** Cause: the fire was worked out on a coarse grid (coarser again on phones) and scaled up, and the round 10 page lowered its
picture further when frames came slow. Now `field.paint` in `magic.js` takes a shader name (`SHADERS`): the same recipe and the same noise,
worked out for every pixel on the graphics chip, with a clean outer edge and a few painted steps of heat. Without WebGL2 the old grid still
draws it. The fel flame, summoning and unstable core keep design and timing; first-hit brightness is the same as before (27 -> 41, 39 -> 66,
49 -> 89). The page now draws at up to 3 dots per point and never below 2.

**Hellfire, the core** (MC, `hell3.js`; last round's ring is MN in `hell2.js`):
- A cracked ember hangs in the dark. Seven streams of fire come in from off-screen at .50, .92, 1.23, 1.45, 1.60, 1.71 and 1.79 s.
- Each gulp: it bulges a little, is knocked along the stream's way, flares, and is crushed to a size smaller and hotter (27 down to 9, dark
  red to white). The light on the ground shrinks with it.
- Shut at 1.84, dark at 1.93, green tell at 2.21, hit at 2.36 with the round 10 eruption, its tower now made of long licks.
- Sound: a short pull and a soft knock per gulp, each with its own rising note; then silence, the one high note, the hit.

**Auras:** green is back to sparks for good. Orange's coals lie lower and flatter so the sword's tip clears them, with fewer embers. A rune that
passes in front of the Rare sword fades out earlier. The Aura/Sparks switch stays.

Lessons:
- Check close-ups at a phone's real pixels (`zoom.js`), not only film strips: small strips hide blur.
- A tapered wavy tail on a round head reads as a tadpole. Streams need a broad, torn far end, and wind round the core as they go in.
- Evenly spaced spiral arms on the ember read as a pinwheel; cracks at rest, and swirl only while it swallows.
- A gulp that visibly swells the core reads as growing. Keep the bulge to about a tenth.
- Fire made of small round cells looks blurry even when sharp; long stretched licks read as fire.

In game the fire would need frame sheets baked at full size, untested. Checked on stills and film strips at phone and PC size and at three
frame rates; not watched at live speed, heard, timed on a real phone, or tried in game.

## Locked (2026-12-24)

The user locked the set after round 11 ("Very very nice i think we can lock these"): MG with sparks, MB, MP and MC, with auras for blue, purple and
orange. A bigger core that jolts harder was
tried after the lock; the user preferred hellfire as it was, so it is back to round 11 exactly (compared frame for frame, 0 of 150 differ). The
bigger core is kept in `bigger-core/`. The
locked page is `docs/mockups/popup-themes-elemental-legion-locked.html`; round 11's own shell and code are in `r11/`. What we learned, for the next
themes: `popup-theme-lessons.md`.

## Elemental, the full set (2026-12-24)

Built from the pitch the user liked, all four rarities. Page `docs/mockups/popup-themes-elemental-r3.html` (r1 and r2 were Elemental's early tries),
sources in `docs/mockups/src/popup-themes-elemental/`, on top of the Legion modules (`mkE.sh`).

- **Uncommon, The Wisp** (EG, hit .50): a green spirit darts in, goes round once, bursts in a small swirl. Plain sparks stay.
- **Rare, The Tide** (EB, hit 1.20): a ribbon of water winds up and wrings tighter at .40, .68 and .86, one point of light, then whips open as a ring.
  No droplets or spray. The ring shrinks into the aura, a thin band round the ground.
- **Epic, The Upheaval** (EP, hit 1.70): five heaves (.22 to 1.36), six heavy slabs, a dark beat, then purple stone smashes up near full height on
  the first frame. The crystals sink to low stumps as the aura.
- **Legendary, The Convergence** (EO, hit 2.38): water, stone and fire spiral in with five crashes (.56 to 1.57), fuse at 1.70, steam cools the
  lump to dark rock, its seams light, it erupts in ropes of molten stone. A cooling crust stays.
- Mean brightness on the hit, same measure: 40, 46, 80, 102.

Lessons:
- A trail whose radius dips to the middle and back draws petals; squeeze the spiral about half way instead.
- Lens-shaped steam streaks read as rice grains; torn strands from one swirl shader read as steam.
- Many thin radial lines on lifted slabs read as a thatched hut; six thick slabs with visible sides read as crust.
- Cooled ropes left in the air read as burnt twigs; fade them while their cracks still glow.

Checked on stills at phone and PC size and at three step sizes; not watched at live speed, heard, timed on a real phone, or tried in game. The page
needs WebGL 2. In game the water and lava would need frame sheets, untested.

## Elemental, round 2 (page r4): seven new pieces

Verdict on r3 (Wisp, Tide, Upheaval, Convergence): turned down, the level of animation didn't match the locked sets.
Only The Tide's water ring aura is a keeper; both new blues settle into it.

Page `docs/mockups/popup-themes-elemental-r4.html`, built by `mkE4.sh` (sources in `docs/mockups/src/popup-themes-elemental/`):
`el_r4.js` has The Wisps (EW), The Drop (ED) and The Undertow (EU); `el_r5.js` has The Resonance (ER), The Standoff (EA),
The Backdraft (EK) and The Cataclysm (EC). `filmp.js` films any piece as a dense strip, for comparing motion with the locked
sets frame by frame.

What the locked pieces do that r3 didn't: several different events in the lead-up, a dark beat, a tall structure of light on
the hit's very first frame, and the item visibly thrown by it.

Seen on strips while building this round:
- Two sides pushing against each other read as one frozen shape until the line was really shoved left and right.
- A dot inside a ring reads as an eye; torn streams trailing in toward the dot don't.
- Sand let go in long wavy grains reads as hair, in short straight grains in clumps as sand.
- Lava jets that cool while still standing read as black claws; they have to be gone while still hot.
- The rest-state aura needs its own room above the name: check at phone size.

## Elemental, round 3 (page r5): The Drop alone

Verdict on r4: none lock, The Drop is closest. Choppy, static ripples, the blast hangs behind the ring, and the set doesn't match the
locked ones. Only The Drop was reworked: `el_drop.js` on `lgt.js`, built by `mkE5.sh`. The green, purple and oranges wait.

## Choppy animation: cause and cure (Elemental, The Drop r5)

Measured per frame with src/perf5.js (390x844, scale 2, software drawing, so only the comparison counts), median / worst:
The Drop r4 87 / 229 ms, r5 21 / 80. The Blink 48 / 96, The Bargain 35 / 81, The Summoning 36 / 98, hellfire 133 / 232.

- **Too many pictures a frame.** Every shader effect (`field` + `bloom`) was drawn on the shared WebGL canvas, copied to the page, drawn
  again for its glow, and blurred twice. The Drop's blast did that for six effects at once. Cure: `lgt.js` draws everything a frame
  needs into one WebGL sheet, then lays the pieces on the page; light gets its soft falloff inside the shader, so it needs no blurred copy.
- **The clock slowed down.** The page counted at most 33 ms per frame, so any slower frame played in slow motion, worst at the
  explosion. Now up to 70 ms count. The other theme pages, the locked Old Gods one included, share this page code.
- **The picture was resized mid-play.** On a slow phone the page dropped its resolution during the animation, a visible hitch. Now only
  between plays. Same shared page code.
- **The warm-up missed what comes after the hit.** One slow frame (160 to 215 ms) on the first play after loading, as the water ring first
  appeared. The clock after the hit starts when the hit is passed, so jumping the warm-up straight to 1.4 s only drew the hit's first
  frame. Step there in small steps and draw a frame in each phase, in both views. Check with `first.js`: a fresh load's first play must
  peak like the later ones (now 80 to 89 ms against 81 to 92, in software drawing).
- **Held shapes read as choppy too.** Ripples that stopped for 0.14 s looked frozen. One clock that runs, turns round and speeds up
  back never stands still.

## Matching the locked sets: light, not material

- The locked sets look made of light; the r4 water and fire looked like a solid, marbled material with cut edges. Light is added to
  black: faint is deep blue, bright is white (`TAIL.light` in lgt.js), fine threads, soft falloff.
- A blast belongs in the middle of its ring: far half of the ring, blast, item, near wisps, near half of the ring.
- What stays should grow out of the hit: the water ring rises from the outgoing ripple instead of fading in above it.
- Seen on strips: thin arcs of water read as grass going up and a wire tent coming down; short glowing beads don't. One thin jet reads
  as a stalk. A flared top of threads reads as a plume of feathers. A fine web of light on the water reads as cracked ice when bright.

## The Drop r6: the splash is water, and one canvas

Verdict on r5: "Much much better on the drop its almost there but it lags quite a bit and the water splash upwards reads more like flame".
Page r6, sources in `src/popup-themes-elemental/r6/` (built by `mk6.sh`): `waters.js` (the shaders), `drop6.js` (the piece), `stage.js` (drawing).

- **Why r5 read as flame:** streaks that taper and fade as they rise, with a hot core. Water keeps one body with an edge. The new splash is a
  single distance field: a tall jet, a wall and three uneven arms with rounded ends, joined with a smooth minimum, so the water webs between
  them and a bead draws out a neck before it lets go. Lit from one side: near white where the surface turns to the light, almost gone elsewhere.
- **Weight:** full height at once, slows, hangs, then falls faster and faster; the middle drops first; one ripple runs out to the ring where it
  lands. Four beads, no rain.
- **Shapes that turned into something else:** one rounded column = a finger; five even arms = a hand; pointed tips = a crown or flame; a
  sinking cone = a tent; the same line all round = neon.
- **Ring:** comes up thin and low; at rest its values are r5's.
- **Drawing:** one visible WebGL canvas for everything. No copying between canvases, no reading back, no blur filters while it plays.
  Software timing (390x844, scale 2, median / worst): 20 / 47 ms, but that did not predict r5's lag on a real phone, so it proves little.
- **The first press of Play** also opened the browser's sound, which held up a frame by 333 ms in one run here. Now sound opens first, then it plays.
- After each play the page shows its frames per second, its slowest frame and when that was.

## The Drop r7: light first, then the water

Verdict on r6: "Agree drop is better but seems a little off still compared to our other effects". Page r7 has New (`ED`) and Last (`E6`, r6
unchanged); sources in `src/popup-themes-elemental/r7/` (`mk7.sh`). Filmed at one zoom beside The Bargain, The Summoning and the shooting stars.

- **White heat.** The locked blues go through pale blue to pure white; r6 stayed one saturated blue. The light curve now whitens sooner
  (`LITV` in stage.js), and the hit starts as a white burst round the spot, out of which the water comes. No screen-wide flash.
- **Jets, not a body.** One smooth body with a lit edge read as a drawn, glassy object however it was filled. Now ten thin curved jets,
  uneven in height, lean and thickness, over a low wall of water. Each swells and narrows along its length, more and more, until it comes
  apart into beads: that is how a real jet breaks up. They go dark from the tip down and are gone about 0.3 s after the hit.
- **Tried and dropped:** a torn sheet with many small holes (reads as fire); contour lines inside the body (reads as marble); jets made of
  separate short pieces (reads as dashed lines and fireworks); teardrop beads (reads as rice grains, and as rain once they fall).
- **Spray:** about 120 fine bright points that brake hard and hang, joining what stays round the item.
- **No dimming:** the scene dim is gone and the dark pool is a third as strong. Ripples are half as wide, brighter and broken.
- The ring at rest is unchanged.

## Elemental, page r8: three new blues in clean light (2026-12-24)

The Drop and its water ring are dropped (user: "looks too real", "doesnt match our addon effects", compare everything with the
original 4). Three pieces built from the sky set's own recipe (glow, body with a short tail, thin ring, point), 2D canvas,
sources in `docs/mockups/src/popup-themes-elemental/r8/` (`mk8.sh`):
- **The Breaker** (`breaker.js`, hit at 1.09 s): one stroke of light. Everything is divided by a distance that shrinks evenly, so the far
  line grows and speeds up by itself; one number (the curl) bends the flat line into a breaking wave. Rest: the line lies still
  under the item.
- **The Echo** (`echo.js`, 1.32 s): three rings leave at one speed at different times and stop at the same instant; each snaps home on
  its own tick and lifts the point a step. Rest: three points circling where the rings were.
- **The Frozen Rain** (`rain.js`, 1.24 s): needles stop in one frame, 0.36 s of silence, all shoot into one point and go back out the
  way they came. Rest: a few needles hanging beside the item.
The page also has the original blue (XRsL). Checked on film strips beside XRsL and XBi; not seen live on a real screen.

## Elemental, page r9: The Echo, with streams (2026-12-24)

**LOCKED as the Rare (2026-12-24).** Verdict on r8: they match the original 4 "more", but feel "pale in comparison to burning legion". The bar is now both: the original 4 for
crispness, Burning Legion for the level of animation. The Breaker is dropped, The Frozen Rain is set aside; The Echo goes on.
Sources in `src/popup-themes-elemental/r9/` (`echo2.js`, `kit9.js`, `mk9.sh`; `legion/` is the locked page's code, so The Summoning plays
as locked). `breaker2.js` there is an unfinished, never shown version. Hit at 1.56 s.
- **Streams:** each ring that snaps home drags arms of fine strands with it (two, three, four arms; one arm of each sea-green). They keep
  turning until the middle has swallowed them.
- **The middle grows in steps:** a point, then a ball of light arcs running round it, bigger with each ring. The third strains it, it
  folds to one point, 0.1 s of dark, then the hit.
- **The hit in layers:** white burst and item, short shaft of light, one ring, five arms flung outward, sparks.
- **At rest:** three lights circling under the item, each with a braided tail.
Checked on film strips beside XRsL, The Summoning and Hellfire at one zoom, and on all four grounds (on the very bright one the
streams turn mostly white). Not seen live on a real screen; sounds measured, not heard.

## Elemental, page r10: The Wisps and The Pillars (2026-12-24)

Sources in `src/popup-themes-elemental/r10/` (`mk10.sh`): `wisps.js` on `kitgreen.js`, `pillars.js` on `kitviolet.js` (both kits are
kit9 in another color); `echo2.js`, `kit9.js`, `snd9.js` and `legion/` are the locked pieces, unchanged. The page also plays XGL, MG, E2, XPL, MP.
- **The Wisps** (`W3`, Uncommon, hit at 1.00 s): the eager one shoots in and overshoots, the second circles, the third dawdles off to
  the side. One goes off (.56) and leaves a seed, two (.75) makes it bigger, it folds to a point; the late one jumps and dashes in
  (.89). Tails are five strands along each one's own path. Plain sparks at rest. Hit ring half the width of The Echo's.
- **The Pillars** (`PI`, Epic, hit at 1.59 s): seven columns at .05, .33, .60, .82, .99, 1.12 and 1.20 s, each taller and closer; light
  runs from every foot into the middle, which grows; all drop at 1.37, dark till 1.59, then a shaft straight up with the item in it.
  At rest: low glowing blades where the pillars stood.
- **Tried and dropped:** columns with two shaded faces, a cut top and a shine across (cut amethyst, a 3D look); stubs as low prisms
  (gift boxes), as flat glowing tiles (floor lights), as round-footed needles (claws). Now each column is a few upright blades of light,
  white at the foot, that thin out to nothing at the top.
- **Next:** Primal Might (Legendary) brings back the wisps, the rings and the pillars; it waits until these two are liked.
Checked on film strips beside the locked greens, purples and The Echo, and on all grounds. Not seen live on a real screen, sounds not heard.

## Elemental, page r11: the third wisp (2026-12-24)

Verdict on r10: The Pillars is dropped ("read more like purple fire or a summoning spell"; the user wants earth: boulders, pebbles,
earthbending). The Wisps is "pretty good", but the third "just sits there waiting for the animation instead of being a part of it".
- **New** (`W4` in `src/popup-themes-elemental/r11/wisps.js`, `mk11.sh`): the third is off screen until .54, tears in from the right, passes
  just over the spot as two goes off (.75), overshoots, whips round one tight turn (.80 to .905) and dives in at 1.00. The rest and the
  total length are unchanged. **Last** (`W3`) is r10's.
- Tried first: one and a half turns of the loop. Its own tail closed the ring, which looked like a still circle, so waiting again.

### Page r12: The Wisps as one dance

The late third wisp of r11 (`W4`) was turned down: it came out of nowhere, shot across and arced back in. In `W5`
(`wisps.js`, option `dance`) all three come in together from different sides on one shared, tightening spiral. The first
dives in and goes off, then the second; after each pop a few strands of its light run into the third, which gets brighter
and faster, keeps to its circle, and winds into the middle for the hit. Length, hit and settle are unchanged.
`src/r12/path.js` (project files) plots the three paths as dots, which shows kinks and turn-backs at a glance.

### Page r13: The Stomp and The Clap (purple, made of rock)

After The Pillars ("purple fire or a summoning spell") the user asked for earth, boulders and pebbles, like earthbending,
and picked these two pitches. Sources in `src/popup-themes-elemental/r13/`:

- `stones.js`: the rocks. `stone()` draws one from its outline in a few flat shades (lit slopes, a front with a ridge, a
  dark edge, a crack, a violet lower rim kept as its own picture). `shatter()` cuts any outline into chunky pieces that fit
  together. `Rubble` gives loose stones weight, `Dust` skims the ground, `Crust` tips slabs up as the blow runs outward.
- `stomp.js` (`ST`): small thud, big thud, boulders hang and strain, are punched into one spot, press together for about
  60 ms with light only in their cracks, then smash.
- `clap.js` (`CL`): two walls cut along the same broken line; each blow knocks off outer blocks, the third shatters both.

What made it read as rock: a mid-brown stone with violet only on edges and in cracks; big, medium and small pieces; heavy
falls that land. What broke it on stills: a regular grid of blocks (herringbone), thin wedges (paper), wide violet slopes or
white-hot seams (crystal), a light column or a violet ring (a spell), and a hit where the light came before the stones met.

### Page r14: a bigger Stomp, and the end of the Wisps' spiral

The Clap was scrapped ("really awkward"). The Stomp was liked, with more punch wanted. `stomp2.js` (`S2`):

- Three thuds in steps (pebbles hop, the ground splits and boulder crowns show, five boulders burst out), in sound as well.
- The boulders hang in a close ring, strain out of step, pull back while the light dims, and go in within three to four frames.
- 95 ms of dark and near silence with one point of light in the crushed stone, then the blast at full strength on one frame.
- Half the debris fans up, half goes out low; three chunks pass the viewer in perspective and leave the picture solid.
- The crater's slabs are thrown up and land one after the other, the tall cracked one last. The item stands in the crater.

Mean brightness round the spot jumps by about 43 on the hit, against 23 for the version before (`lum14.js`).

The Wisps (`W6`, option `flow`): measured per frame, the third wisp's speed fell from about 1,150 to 400 px/s over the last
tenth of a second, which is what looked stiff. Its last turns are now worked out step by step from a target speed, so it holds
about 1,000 to 1,100 px/s while the turn per frame keeps growing up to the hit (`path2.js` prints both).

**Verdict on r14 (2026-12-24):** The Wisps (`W6`) is **LOCKED as the Uncommon**. The Stomp "isnt hitting" for the user, also in the bigger
version, so it is set aside with its files in `src/popup-themes-elemental/r14/`. The Epic is open again.

The locked two play in `docs/mockups/popup-elemental-locked.html` (sources in `src/popup-elemental-locked/`, built with `mk15.sh`).
Thirty stills each match the approved pages pixel for pixel.

### Page r16: The Heave (purple, turned down)

Picked from three new earth pitches after The Stomp was turned down. One boulder is the only thing to watch (`heave.js`, `HV`):

- Two heaves that climb and stick, then it tears free (0.95 s), soil running off its lower edge.
- It hangs and trembles while one fault runs through it in three rushes. The fault follows the lines the boulder is cut along.
- Light out with one glint (1.44 s), a last strain up, then a drop of four frames. Two to three frames of contact, then the hit (1.69 s).
- The pieces fly straight away from the point of impact, the top upward, so it does not read as a shell opening to both sides.
- Rest: the item stands in the hole the boulder left, two cracked lumps beside it.

Mean brightness jumps from 35 to 67 in one frame (`lum16.js`). Checked on stills on all four grounds and at phone and PC size;
sounds not heard, not seen on a real screen.

**Verdict on r16 (2026-12-24):** The Heave is "still not hitting"; set aside, files in `src/popup-themes-elemental/r16/`.

### Page r17: The Lodestone (LOCKED by the user as the Epic, 2026-12-24)

`lode.js` (`LS`): a small dark stone hums over the spot and pulls the ground to it.

- Seventeen stones, cut from one lump, each fly to their own place in it. The clicks run from 0.50 to 1.305 s, each gap about an
  eighth shorter than the last.
- Each path is worked out backward from its landing (`flight`): speed only rises and the circle only tightens. Measured with
  `path17.js`: speed and turn per frame both climb up to the click.
- The lump crushes itself to a point (1.42 s), 75 ms of dark, hit at 1.495 s. The stones fly out the way the lump was turning, each
  dragging its light. Five pebbles stay circling low round the item.

Mean brightness jumps from 25 to 64 in one frame. Checked on stills on four grounds and at phone and PC size; sounds not heard, not
seen on a real screen.

Verdict (2026-12-24): "Yeah this is good nice save". Locked as the Epic exactly as it stands in r17. It plays with The Wisps and The Echo in
`docs/mockups/popup-elemental-locked.html`; 30 of 30 stills there are identical to r17, and to the earlier locked page for the other two.

### Page r18: Primal Might (orange, set aside)

`PM` in `primal.js`, light in `kitprime.js`, stones from `stones.js`, built with `mk18.sh` (needs `legion/` from the locked Burning Legion page).
On the page beside Hellfire (`MC`), the original orange (`XBi`) and The Lodestone (`LS`).

- Story: a small living flame hangs over the spot. Three wisps wind in (.47, .56, .635 s) and it catches. That knocks three rings out over
  the ground, which snap back into it (.86, .95, 1.03). Six stones rip loose and slam in, closer and closer together (1.26 to 1.585). It crushes
  to a point (1.72), a silent dark beat, and at 1.91 a dome of fire tears outward with the item in the middle. One wisp, one blue light and one
  stone stay, circling the item.
- The flame (`pmcore`) and the dome (`pmnova`) are worked out per pixel like Hellfire's fire; in the game they need frame sheets, untested.
- Picture brightness goes 16 to 119 in one frame (Hellfire 14 to 101, original orange 12 to 63, The Lodestone 25 to 64).
- The critic flagged five things on stills, all changed: the ring snap was a tangle of loops, the fire was marbled, the dome fell apart into scraps
  hanging point down, the growing flame looked like a spinning saw blade, and the white item melted into a yellow middle.
- Checked: no page errors on phone and PC, plays to the end at three time steps, all four grounds, close view. In the cloud browser without a
  graphics chip it ran at 35 frames a second, Hellfire at 20. Not checked: sound by ear, a real screen.

**Verdict on r18 (2026-12-24):** "The explosion is cool but the whole thing isnt very cohesive to me". Set aside, files kept; its explosion is
reused in The Firestorm. Four new tries follow: The Firestorm, The Phoenix King, The Avatar State, The Twin Dragons.

### Page r19: The Firestorm (orange, liked, compared with three more in r20)

`FS` in `firestorm.js`, built with `mk19.sh` (needs `legion/` from the locked Burning Legion page). Beside Primal Might, Hellfire and the
original orange.

- One element and one turn: `OM(t)` drives everything. Ribbons of fire race in over the ground, wind up into a column that tightens and
  speeds up from orange to white, down to one thread (1.60 s). Dark beat, hit at 1.88 s: the dome of fire opens still turning the same way.
- Aura: one ribbon of the blast is caught, winds inward and keeps circling low round the item.
- Picture brightness goes 16 to 118 in one frame (Hellfire 14 to 101).
- The critic's four must-fixes on stills are changed: the last ribbon sprouted from nothing, it folded in a knot where it turns, it crossed the
  sword tip, and the start of the column looked like a campfire.
- Checked: no page errors on phone and PC, plays to the end at three time steps, all four grounds, close view, 22 frames a second in the cloud
  browser without a graphics chip (Hellfire 19). Not checked: sound by ear, a real screen, in game (frame sheets).

**First reaction to r19 (2026-12-24):** "Fire storm did turn out pretty dang cool especially the aura ring. But i wanna see the other 3 before i
decide". The Firestorm stays as it is.

### Page r20: four oranges (The Firestorm picked; the other three set aside, files kept)

The Firestorm (`FS`, unchanged) beside three new ones, each with its own build-up, explosion and aura; Hellfire and the original orange to
compare. Built with `mk20.sh` (needs `legion/` from the locked Burning Legion page); shared parts in `kitend.js`.

- **The Phoenix King** (`PK`, `phoenix.js`): a tilted sliver of flame, a see-through ball of heat swells round it in three breaths; closes
  (1.52 s), dark beat, hit at 1.90 s as one pair of wings of fire, which draws in to small wings behind the item.
- **The Avatar State** (`AV`, `avatar.js`): rings of fire, water and stone wake at the same moment, melt into one gold ring that closes
  (1.56 s); hit at 1.88 s tears the three outward; one ring made of all three stays.
- **The Twin Dragons** (`TD`, `dragons.js`): a red and a blue dragon of fire circle into one knot (1.60 s); hit at 1.90 s: two huge orange
  dragons tear away in opposite directions; a small red and a small blue ribbon stay, chasing each other.
- Picture brightness in one frame: 16 to 118 (FS), 16 to 104 (PK), 15 to 116 (AV), 15 to 101 (TD), 14 to 101 (Hellfire).
- Checked: no page errors on phone and PC, all play to the end at three time steps, four grounds, close view. A critic saw an earlier
  build of the three; its must-fixes are changed. Frames a second in the cloud browser without a graphics chip: 22, 21, 23, 11 (Hellfire 17).
  Not checked: sound by ear, a real screen, in game (frame sheets).

**Verdict on r20 (2026-12-24):** The Firestorm is the pick ("i like firestorm still best"; the Phoenix King "didnt turn out very good", the
Avatar State "is cool"). Three changes asked: the storm "gets awkwardly skinny toward the end like its just transformed like shrinking a
picture in a word document"; more emphasis on "the little fire core/start right before the explosion after the storm"; the opening pinwheel
"is turning akwwardly", maybe counterclockwise.

### Page r21: The Firestorm, new (locked 2026-12-25)

`FS2` in `firestorm2.js` beside `FS` (unchanged) and Hellfire, built with `mk21.sh`.

- **Turn:** everything runs counterclockwise. In `FS` the outer end of each ribbon ran ahead of its head; reversing alone fixes that, since the
  spiral's shape stays. Explosion and aura are the same drawings, mirrored.
- **Storm's end:** the column keeps its width. From 1.08 s it becomes a funnel that runs down into the core, each ribbon's top leaving a little
  after the last (`topEnd`, `PULL`), thickness kept (`tk`).
- **Core:** catches inside the column, is bare from about 1.65 s, strains with uneven arms to 2.06 s, goes out from the rim inward to a bright
  bead (2.15 s), quiet beat, hit at 2.36 s (was 1.88).
- The turn's top speed is lower (17 rad/s, was 25): at 30 frames a second five ribbons at 25 can look like they run backwards.
- A critic's three must-fixes on stills are changed (core round like a sun, core shrinking as a scaled picture, two prongs like horns at 1.54).
- Checked: no page errors on phone and PC, plays to the end at three time steps, four grounds, close view, brightness 17 to 118 in one frame,
  22 frames a second in the cloud browser (before 23, Hellfire 19). Not checked: sound by ear, a real screen, in game.

**Verdict on r21 (2026-12-25):** "Much better let's lock it". `FS2` is the locked Legendary and the Elemental set is complete: The Wisps (`W6`), The
Echo (`E2`), The Lodestone (`LS`), The Firestorm (`FS2`).

All four play in `docs/mockups/popup-elemental-locked.html`, one by one or in order (sources in `src/popup-elemental-locked/`, built with `mk22.sh`).
30 of 30 stills of each piece are identical to the version that was locked, with the random numbers fixed. In game: nothing of the set is built yet.
