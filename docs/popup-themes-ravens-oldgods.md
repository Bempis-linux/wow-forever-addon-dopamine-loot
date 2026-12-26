# New landing themes: Ravens and Old Gods (1.7.0, stage 3)

Beside the locked "From the sky" set (docs/popups.md on the popup branches). Two sibling threads have the other themes.
This round is the **Legendary of each theme only**; the user then decides which themes get all four rarities.

- **Old Gods is LOCKED: `docs/mockups/popup-oldgods-locked.html`** (end of this file).
- **Newest Ravens: `docs/mockups/popup-ravens-oldgods-r2.html`** (Ravens, Old Gods, the locked sky Legendary to compare).
- Sources, film strip and checks: `/mnt/project-files/1.7.0/popups/themes/ravens-oldgods/src-r2/` (`mk.sh` builds the
  page, `film.js` makes strips; they expect the files in `/tmp/pw/nt2`). Round 1 is in `src/`.

## Round 2 (2026-12-24): matched to the addon's art, verdict open

The user on the 3D chests and Treasure: "i dont want 3d ... match our addon", and to check the other themes too. Checked
beside the shipped art (backpack, leather, ore, flask, crate) and the locked landings. That art is a few big flat shapes, two or
three plain tones, a dark edge, one hard highlight, and light for the reward. Timings and ideas are unchanged.

- **Old Gods:** the sculpted lids, eyeball and tentacles are gone; all drawn in flat shapes. Lid = two pointed crescents with
  thorns on the brow and a gold line where the eye lights them; iris = flat gold with uneven spokes; tentacles = one plain shape,
  one shadow side, a few dots. The burst is the iris's own spokes flying out, in place of the blurred wave. Runes are bolder
  and turn into letters from left to right.
- **Ravens:** half as many feathers, bigger, two flat tones; gold only on the tips. Small ravens are plain dark shapes.
  Folded pose redrawn as a cloak: two broad wings, one seam, one point, head bowed; the light grows only in the seam.
  Fewer gold feathers in the burst, and three of different sizes linger.
- In the game: flat textures (lids still a flipbook, tentacles a chain of pieces or a flipbook); no detailed art needed.

The parts of round 1 below about baked art, textured feathers and the iris wave no longer apply.

## Round 1 (2026-12-24), replaced by round 2

Times in seconds from the start. Both follow the structure that worked for blue and orange: hit, dark beat with one
point of light, one release that reveals the item, calm rest. No shake, impact frame or full-screen flash.

**Ravens (RV5).** 0-0.65 twelve ravens stream in unevenly. 0.5-0.84 one great raven rears out of them, gold behind it.
1.0-1.11 it slams its wings shut. To 1.66 stillness: a loose feather, gold leaking between the feathers. 1.66 the wings
are thrown open, turning to gold, and tear apart feather by feather; the item is in the middle. 2.16 a raven flies past
below and the name is there behind it; it then circles above the item, and a feather drifts now and then.

**Old Gods (OG5).** 0-0.3 tentacles feel their way out round a closed lid. 0.3 it cracks open, looks left, right, shuts.
0.78 it snaps wide open at the viewer and the tentacles freeze. 1.28-1.6 the slit pulls thin, all goes dark but the slit.
1.6 the slit tears open with the item in it; the iris goes out as one broken wave, the tentacles burn off from the root.
2.1 the name in runes, turning into letters in clumps. Four small eyes stay, blink, look at the item and sometimes at you.

## How it would be built in the game (nothing tested in game yet)

- Ravens: three feather pictures in black, gold and edge light (generated per pixel), one texture per feather with
  SetRotation and size, about 120 for the two wings. Small ravens and the head: a flipbook and one texture.
- Eye: lids as a 13-step flipbook, eyeball in 7 slit widths under a mask, gaze by moving it.
- Tentacles: a chain of small rotated pieces of one picture (54 each here; fewer, or a flipbook, if that costs too much).
- Runes: one texture per letter over one FontString per letter. The item's hit light is SetLight plus glow in front.

## What the checks and the critic changed

- Shut raven read as an owl: the head now stands clear in profile and the wings meet in one point.
- Burst feathers became crossing sticks: fewer, thrown like darts, most gone 0.5 s after the burst; the ones that linger
  each get their own place to drift from.
- Feathers seen edge-on read as wire: never narrower than half their width.
- Iris wave stopped at a third less size; tentacle remains gone within 0.3 s; four small eyes, not six.
- Runes show as a full line before the first letter turns.

## Lessons (for the kit's animation-craft skill, not added there yet)

- **Living shapes: draw one real part per pixel and build the creature from it.** A wing of 60 copies of a real feather
  on a jointed arm looks and folds like a wing; a wing drawn as one outline does not.
- **Shader-baked, lit art looks 3D and is off theme here.** Draw living things in the addon's flat tones; the movement makes
  them alive, not the surface.
- **Few big parts:** half as many feathers, twice as wide, read better at popup size than many fine ones.
- **The payoff comes from the creature:** its own feathers fly, its own iris is the wave. No generic sparks as the hit.
- **Freeze everything else for a stare;** stillness makes it read as looking at you.

# Round 3: Old Gods as C'Thun and Yogg-Saron (Legendary only)

Page `docs/mockups/popup-oldgods-r3.html`: the two new ones beside round 2's Old Gods Legendary (OG5). Ravens waits; its
newest version stays round 2's. The user: "Maybe we can theme it around wows actual old gods: yoggsaron and cthun", with
three reference pictures (used for shape and color only; the art is ours). Their warning on another theme's portal,
"Careful with the portal that it doesnt look suggestive", is applied here too.

**C'Thun, the gaze (OGC).** 0-0.34 a dark violet eyeball heaves up in a crown of bone claws, thorned eye stalks around
it. 0.31 the yellow iris rolls up into view, its pupil ragged. 0.44-0.84 a green gaze burns across the floor, cuts off,
and every eye turns to you. 1.12 the claws curl in. 1.36 dark: only a green point over the claw tips. 1.62 the eye bursts
in big flat pieces with a spiked, broken gold ring; the item stands there. 2.08 one stalk burns the name in with its own
gaze. Two stalks stay and keep watch.

**Yogg-Saron, the thousand maws (OGY).** 0-0.4 a teal pool, pale scaled tentacles, then a wide olive head that is mostly
mouth. 0.46 the small mouths open one by one, 0.74 the great maw gapes. 1.10 the tentacles whip in, 1.24 the jaws slam:
dark, one gold point behind the fangs. 1.62 skull and jaw break into six pieces, fangs and scales fly to the sides, the
item stands there. 2.14 the name bites shut from two halves along a toothed cut. Two small tentacles stay.

In the game (not tested): the head, jaws, iris and each claw, scale, fang and shard are separate white-and-tinted or
painted textures moved, turned and scaled; tentacles and stalks are chains of turned pieces; the gaze is one stretched
beam texture; the name is revealed by a clip frame (C'Thun) or two clipped copies (Yogg-Saron, whose toothed cut needs a
mask or a straight cut instead).

What the critic changed: C'Thun's eye goes fully dark but for the point, and is gone in the flash before the item shows;
the pupil is ragged; the stalks never close their eyes and carry thorns; the ring has few uneven spikes. Yogg-Saron's
head breaks solid instead of fading, nothing flies in front of the item, the scales are hard kites instead of leaves, and
the name bites shut in under 0.2 s.

Lessons:
- **Check every still for suggestive shapes.** An upright almond with a smooth slit, a glowing dot in it, or the item
  standing inside it reads wrong; so does a bare round knob on a stalk. A ragged pupil, a whole round eyeball, open eyes
  and thorns fix it, and the creature must be gone before the item appears.
- **A creature breaks in solid pieces, it never fades** behind the item.
- Rounded overlapping scales read as leaves; straight-edged kites read as scales.

# Round 4: Yogg-Saron in chains, and a stronger C'Thun (Legendary only)

Page `docs/mockups/popup-oldgods-r4.html`: both beside the locked orange (XBif). The user on the themes so far: "The
animations are a little weak compared to our others, seems a little messy. But the chain one is cool but that would fit
yoggsaron pretty well with blue celestial chains". Both now follow the locked orange's build: one hit, dark with one
point, one release that reveals the item.

**Yogg-Saron in chains (OGY).** 0-0.38 four heavy pale-blue chains shoot in and a titan lock closes over a wide olive head
that is mostly mouth. 0.56, 0.84 and 1.14 he strains, each time harder; the chains bend unevenly. 1.52 the chains win:
the jaws are slammed shut and all four flare white-blue. 1.66 dark, one gold point in the lock. 2.00 the lock gives: the
chains whip away along their own lines, light eats his black silhouette from the middle out (gone by 2.11), and the item
stands there. 2.50 two thin chains lock together under the name and light it; they stay as its underline.

**C'Thun (OGC).** The eye rises in its claws, its gaze sweeps the floor (0.44-0.84) and turns to you. 1.24 it fires
straight at you; the light collapses into one green point by 1.38, everything else dark. 1.86 light eats the dark eye
inside a short, broken gold-green ring, and the item stands there. 2.32 one stalk burns the name in; two keep watch.

In the game (not tested): links, lock, skull, jaw and fangs are separate textures, moved, turned and scaled; the light
eating the silhouette is a growing mask, with the glow drawn behind it.

What the critic changed: a harder slam, a dark silhouette in place of a creature flying apart, no ring for Yogg-Saron, a
darker beat before C'Thun's release, and a round shot at you instead of a lens flare. The sounds have not been listened to.

Lessons:
- **Replaces round 3's "breaks in solid pieces":** pieces of a creature read as mess. Black it out, then let the light eat
  it from the middle; the item is the only thing left.
- **Horns and a brow turn Yogg-Saron into a generic demon.** A low dome, a crown of small mouths and one huge maw are him.
- **Dim just before a slam** so that its light jumps.

# Round 5: the full Old Gods set, one god per rarity

Page `docs/mockups/popup-oldgods-r5.html`, with the locked Burning Legion set to compare. The drawn gods of round 4 are
set aside (sources kept). The user: "In general i think we should lean towards motifs rather than actual uses", and "Good
ideas lets make all 4, it helped making the rarities to see a dorection". So no god is shown, only what it does. The
thread through the set is void shadow: black with a violet edge, and a few violet motes.

- **Uncommon, green: Y'Shaarj, the last breath (YG).** 0-0.30 torn black smoke is sucked together from three sides; one
  heartbeat; 0.46 it is breathed out as a turning sheet with a green edge, gone by 0.8. Plain sparks stay.
- **Rare, blue: N'Zoth, the deep (NB).** 0-0.4 the lit surface sinks away above you. 0.36-1.22 a back far too big for the
  view passes in front of the last light. 1.32 dark. 1.34 one lopsided swell pushes the item up from below. Aura: light on
  the seabed under the item, now and then crossed by a shadow.
- **Epic, purple: Yogg-Saron, the chains (YP).** Three blue titan chains land at 0.16, 0.32 and 0.46 on a knot of violet
  madness. It heaves at 0.68, 1.04 and 1.40, each time harder; 1.70 every chain snaps at once and the links fly. Aura: one
  violet strand coiling round the item, and two broken chain ends.
- **Legendary, orange: C'Thun, the gaze (CO5).** Eleven eyes open one by one in the dark; 1.30 all turn to one spot; from
  1.46 their beams meet there and burn hotter; 1.98 all shut; 2.46 one giant burning iris tears open round the item, narrows
  once, and burns away. Aura: three small eyes that keep watch.

Every hit is at full strength on its first frame (`lum.js`). Both sets play through in order at phone and PC size, and each
piece ends at the same time at 20, 60 and 240 frames a second. Frame cost is close to the locked set's. The sounds have not
been listened to. In the game (not tested): smoke, water, knot and iris would be frame sheets baked from the shaders in
`old4.js`; eyes, beams, links and the glows are separate textures.

What the critic changed: the green burst is a third smaller; blue's passer was a whole fish with even fins and is now only
part of a back; blue's swell lost its point (it looked like a breast); purple lost its rays (too close to the Unstable
core), its arms are thinner and curled, and the pink went (flesh); the giant eye blinks narrower once.

Lessons:
- **Something huge is only huge when you never see its ends.** A whole outline in view reads as a fish or a saw.
- **A smooth dome with a point, a thick straight arm, and pink all look suggestive in stills.** Lopsided, curled and violet
  do not.
- **Glow added over violet turns it pink:** take the red out of the ramp first.

Open: whether the giant eye's likeness to Sauron is welcome, and C'Thun or Yogg-Saron as the Legendary.

# Round 6: Old Gods, second pass of the set

Page `docs/mockups/popup-oldgods-r6.html`: the four in order, and round 5's C'Thun to compare. New pieces are in `set6.js`; green is
untouched. The user on round 5: Y'Shaarj "i think we can lock right off the bat" (**green LOCKED**, `YG`); C'Thun "very impressive but
doesnt feel like it has a cohesive leadup/it happens to fast but i really like the big eye impact and all the small eye ideas"; the
deep "really dang cool but its too big of an area especially for blue"; purple "is the weakest and doesnt really read as yoggsaron and
its a little messy"; and "the blue moment turned out much bigger than the purple and the quality dropped for purple at the same time".

- **Rare: N'Zoth, the deep (ND6).** The same look into deep water at about half the size, fading out instead of having an edge. The
  back that passes has uneven spines. 1.34 the item breaks up through the lit surface, which drops past it and spreads as a ring of
  light on water. It replaces the wave that read as a hill.
- **Epic: Yogg-Saron, the maw (YP6).** 0-0.24 fangs in thorned gums snap shut; 0.40 one titan chain locks them; strains at 0.72,
  1.08 and 1.46 with light behind the teeth; 1.86 the chain breaks and the maw tears open, teeth all round the item, violet roar
  behind. Gums, fangs and chain are drawn flat (canvas shapes), only the light is a shader.
- **Legendary: C'Thun, the gaze (CO6).** Eleven eyes open by 1.20. From 1.20 to 2.50 each in turn burns the piece of one ring nearest
  to it, faster and faster; 2.66 all shut and the ring dies; dark; 3.10 the great eye opens where the ring was, its flesh now dark
  violet and its round pupil ragged. It narrows once and shuts at 3.85.

**The set climbs.** `climb.js` puts the hits side by side at one scale and adds up their light (first frames): green 2.1, blue 5.5,
purple 13.7, orange 16.4; the locked Burning Legion set measures 2.8, 9.2, 15.9, 26.2.

What the critic changed: the first maw stood in a ring of short strokes that read as fur (messy, and suggestive around the item), now
drawn gums with thorns, the same mouth from start to end; two loose links instead of eight; the burned ring pieces were ribbed like
caterpillars, now thin molten strokes; no violet wash over the whole background; the great eye shuts instead of breaking into holes; no
streaks hanging under blue's surface. A tall slit pupil with the item in it was tried and dropped (suggestive). The sounds have not
been listened to. In the game (not tested) the shader parts would be frame sheets.

Lessons:
- **Measure the climb** between rarities before showing a set; size and light of a hit are easy to misjudge one piece at a time.
- **A lead-up holds together when it builds the thing that then happens** (the small eyes burn the great eye's ring).
- **Short strokes along an edge read as fur.** Few big thorns and lobes read as a monster.
- **Fade a drawn creature as one flattened picture**, or its hidden parts show through each other.

# Round 7: Old Gods, third pass of the set

Page `docs/mockups/popup-oldgods-r7.html`; new pieces in `set7.js` (`src-r7/`). Round 6's maw, deep and ring lead-up are out. The user:
the deep "doesnt read to me as a loot popup animation", the maw "has the same issue ... with the use of an actual thing", the great
eye "should stay ... but change it back to orange", and the eyes aura needs a better implementation. They picked the lineup from
pitches in words ("yep sounds good. start building"). In the theme picker: theme "Old Gods", options "Y'Shaarj, The Last Breath" and
so on. Verdict on this round: open.

- **Uncommon: Y'Shaarj, The Last Breath (YG).** Locked, untouched.
- **Rare: N'Zoth, The Bargain (NB7).** A light sinks and is nearly gone; .66 thin dark strands catch it; .94 thrown back up; 1.04 the
  item. From .42 s after the hit the strands take hold once more and the item dims, .82 they let go. Aura: light through water.
- **Epic: Yogg-Saron, The Madness (YM).** Nine flickers from .08 to 1.75, closer and closer, each with one to six shadows of the
  item in wrong places and a wrong or scrambled name; 1.84 they slam together; 2.06 violet blast, real name. Aura: the item's shadow
  hangs behind it and now and then is somewhere else for a moment.
- **Legendary: C'Thun, one of three ways into the same orange eye (CO5's).** What stays for all three: the eye's rim smolders in broken
  arcs, and now and then one small eye opens, glances at the item and shuts.
  - **The Whispers (CW)**, hit 2.90. Three of his lines burn into the dark, each bigger and nearer the spot; different on each play.
  - **The Lights (CL)**, hit 2.44. About 300 embers drift in, stop dead at 1.36, and at 1.60 are an eye that looks at you, then shuts.
  - **The Blink (CB)**, hit 2.62. One eye, blackout, three, blackout, many, blackout, the dark is full, blackout, the great eye.

C'Thun's lines, all from warcraft.wiki.gg/wiki/C'Thun: "Death is close...", "You are already dead.", "Your courage will fail.", "Your
friends will abandon you.", "You will betray your friends.", "You will die.", "You are weak.", "Your heart will explode."

**The climb** (light of the hit's first frames, `climb.js`): green 2.1, blue 7.6, purple 13.7, orange 20.2; Burning Legion is 2.8,
9.2, 15.9, 26.2.

What the critic changed: the Bargain's two thick mirrored hooks looked like crab pincers and framed the sword, now four ragged strands
of unequal length, and its burst is no longer cut flat; at most six shadows in the Madness, and none thrown over the name; the
Whispers start bigger and nearer; the eye of lights is a third smaller and shuts sooner so it doesn't spend the payoff.

Lessons:
- **A shader's field must be bigger than its effect**, or light and smoke end in a straight cut. Bright ground shows it best.
- **Fast flicker:** the lit patch stays lit and only the shadows jump, so the screen itself does not strobe.
- **Two mirrored curves round an item read as pincers.** Uneven number, length and thickness.
- Bent sword silhouettes are drawn once and kept; bending them row by row each frame took over 300 ms.

Open: sounds were never listened to. In the game (not tested) the shader parts would be frame sheets.

# Round 8: Old Gods, last touches

Page `docs/mockups/popup-oldgods-r8.html` (`src-r8/`). The user on round 7: "Really really really cool good job!!", of the Whispers and
the Blink "i dont want to loose either of them", and of the Bargain "the 2nd grab at the very end is unecessary and looses some of the
momentum". Then "Ok lets see them" to two polish ideas, shown beside the current versions. Verdict: "Keep
scorched words but don't keep the updated tendrils i actually like the shadow one better".

- **The Bargain (NB7):** the second grab is out. The name now starts .50 s after the hit, like the locked blue, and the aura fades in
  at .40, so nothing is left waiting where the grab was. Up to the hit it is unchanged.
- **The Bargain, new tendrils (NB8):** the same piece; only the catch differs. Four smooth tapering tendrils from separate roots close one
  after the other, squeeze as the light flares, and keep curling tighter until the throw (shader `coil`).
- **The Whispers, scorched (CW2):** same lines, timing and hit. Letters vary a little in size and lean, their edges are torn, worse on
  each line, with a hot rim round a charred heart; a burned-out line leaves an ember scar that fades in about half a second.
- **The Lights (CL)** is off the page; its source stays in `set7.js`.
- The Last Breath, The Madness, The Blink and the current Whispers are the same frame for frame (`same.js`).

Lessons: torn letters tip into a Halloween font fast; the third line carries the damage and the first stays nearly clean. A hold must
keep creeping, or a drawn grip looks like a logo.

# Old Gods LOCKED (2026-12-24)

Page `docs/mockups/popup-oldgods-locked.html`; frozen with its sources in `/mnt/project-files/1.7.0/popups/locked/oldgods/`.

| Rarity | Name | Key |
|---|---|---|
| Uncommon | Y'Shaarj, The Last Breath | `YG` |
| Rare | N'Zoth, The Bargain (shadow strands, no second grab) | `NB7` |
| Epic | Yogg-Saron, The Madness | `YM` |
| Legendary | C'Thun, The Whispers (scorched words) | `CW2` |
| Legendary | C'Thun, The Blink | `CB` |

The two C'Thuns are separate options. Set aside: `NB8` (smooth tendrils), `CW` (clean letters), `CL` (the Lights). Lessons for the next themes are in
`popup-theme-lessons.md` beside the theme folders. Next theme is Elemental; Ravens comes after it.

## The Madness draws lighter (2026-12-24, evening)

The user: "epic old gods has this choppy animation issue a little bit on the explosion specifically like it lags". Same look, timing and sound; only
how it is drawn changed. Shadow pictures are made at load, the aura waits until the blast is gone, the blast's shader skips empty pixels, its glow is
laid on in one draw, and the page lowers its sharpness only between two pieces, never during one. The page's clock now counts slow frames in full (up to 70 ms), so they no longer play in slow
motion. In software drawing at phone size the
last part of the explosion went from 168-248 ms a frame to about 80-110. Not yet confirmed on the user's phone. Before and after differ by at
most 0.2 of 255 on average per frame; the other four are the same pixel for pixel. The page as it was: `locked/oldgods/before-smooth/`.

# Round 9: The Madness, a softer explosion (2026-12-24, evening)

Page `docs/mockups/popup-oldgods-r9.html` (`src-r9/`): the locked set with a second Epic, `YM2`, beside the current `YM`. The user, after the
lighter drawing: "The yogg saron explosion is a little off maybe the explosion is too hard and static and quick". Undecided; the frozen copy still
holds `YM`. The user also said the phone matters less than how it runs in game, so look and timing come first.

- **Only the explosion differs.** Lead-up, sound, shadow aura and settled look are the same.
- **Longer:** full strength on the first frame, then about 1 s until it is gone (it was .46 s), fast first and easing out.
- **It moves the whole time:** the pattern itself turns and pours outward (shader `rage`) instead of one shape growing and fading; it thins from the
  middle out, in uneven gaps.
- **Soft:** the ramp has no hard steps and no hard edge; fine violet veins keep it from turning blurry.
- **The shadow swords** turn end over end, are carried round by the swirl and are eaten away from uneven spots (`ashArt`, eight pictures of each
  made at load).
- The mockup critic asked for: more motion late, an uneven middle instead of a flat disc, swords apart and without crusty outlines, a readable name. All in.
- Brightness .1 s after the hit is 15, under The Blink's 17. The current five are the same pixel for pixel (`same9.js`).

**The old page made the locked hits look longer.** Its clock counted slow frames short, so they played in slow motion. On a simulated slow phone
(`slow.js`) the first half second after the hit took, compared with true speed: The Last Breath 1.5-1.6 times as long, The Bargain 1.8-2.1, The Madness 2.8,
The Whispers 2.6 and The Blink 2.5 (both 3.1 or more in the next half second). They play at true speed now, so the great eye may feel quicker than what was locked. Not changed.

Lessons: a dark veil under a name turns light violet greenish; lay a magenta-violet one under it first. An explosion that only grows and fades reads as
static, so let the pattern flow. Lock timing only on a page that plays at true speed.

# Round 10: The Madness, the explosion closer to the item (2026-12-24, evening)

Page `docs/mockups/popup-oldgods-r10.html` (`src-r10/`, built by `p14.py`, `p17.py`, `p16.py`, `p18.py` in that order). The user on round 9: "Better in
yoggsaron but maybe a little too big on the explosion". `YM3` is shown beside `YM2`; the old `YM` is off the page but still the one in the frozen copy.

- **Same burst, about two thirds of the reach** at its widest. The first frame stays near full size (scaling the hit too left it no bigger than The
  Bargain's); from there it spreads less. Shadow swords are smaller and break up inside the swirl. Length, swirl, lead-up and sound are the same.
- Light just after the hit: The Bargain 7.6, `YM3` 10.8, `YM2` 13.1, C'Thun's eye 20.
- **Missing sound, fixed.** The Whispers (`CW2`) had been silent since round 8, also in the frozen copy, and `YM2` was silent in round 9: a renamed option needs
  its own line in `SOUNDS`, and every check ran muted. `snd.js` now presses each Play button with sound on.

**Locked (2026-12-24, evening):** the user, asked whether to lock the smaller one: "Yes on yoggsaron". `YM3` is now `YM` in the frozen copy and in
`docs/mockups/popup-oldgods-locked.html`, which the live page shows, with The Whispers' sound back. Every compared frame of all five matches round 10 (`same11.js`).
The frozen copy from before is in `locked/oldgods/before-closer/`. The bigger one (`YM2`) stays in `src-r10/`. The Old Gods set is complete.

# Ravens, round 3: all four built (2026-12-25)

Page `docs/mockups/popup-ravens-r3.html`. Sources in the project files, `1.7.0/popups/themes/ravens-oldgods/src-ravens-r3/`: `mk.sh` builds the
page (the shared files are in `shared/`; the paths inside the scripts point to `/tmp/pw/rv` and `/tmp/pw/og7`), `rkit.js` holds the raven and the light kit.
Each landing has buttons for the original and the Burning Legion landing of its rarity beside it.

- **The Shiny (`RS`, Uncommon, hit .47 s):** a raven swoops through and drops a glint, which lands as the item. A shine runs up the blade, plain sparks.
- **The Crossing (`RC`, Rare, .80 s):** two ravens slice past each other; their cuts run back into the crossing, a dark beat, a burst along both cuts.
  The same two circle behind the item afterwards.
- **The Murder (`RM`, Epic, 1.71 s):** 175 ravens rise, fold and close into one black spear, which hangs and dives. Sixteen of them stay.
- **The Eclipse (`RE`, Legendary, 2.08 s):** 330 ravens cover a gold light until a thin ring is left; silence; they scatter and the light blows through. A
  burning crescent and three ravens stay.

Checked: light just after the hit climbs 1.2, 6.4, 12.4, 26.2 (Burning Legion 2.8, 9.2, 15.9, 26.2); same picture at 20 and 240 frames a second; no page
errors; every button plays with sound; hardly any sound above 5 kHz. The sounds were never judged by ear.

The mockup critic asked for: a spear that isn't a bulb on a shaft (now one long barbed blade in full view), shorter blue cuts, no lines behind the blue
ravens, bigger birds among the small ones, a livelier light that is covered sooner, the item darker behind at the hit, no ring in the purple burst (the orange
one has it). All in. Kept against its advice: the birds that stay do pass behind the item, never in front.

Broken on purpose: The Murder's quiet beat is the spear hanging, not a dark moment after contact; The Eclipse opens with something big and bright.

# Ravens, round 4: The Murder polished (2026-12-25)

The user on round 3: purple is the strongest and its idea stays, but "could use a little work"; orange is the weakest but its aura (the burning crescent) is
liked; blue is weak; green waits until the other three are settled. New ideas for blue and orange are being pitched.

Page `docs/mockups/popup-ravens-r4.html` (`mk4.sh`; `RM2` in `murder2.js`), the new version beside the last (`RM`), the lightning and The Unstable Core. What was weak, and what
changed:
- **The flock hovered** in one spot, small and all alike. Now one river, up and over and down, always speeding up, with much bigger birds up close.
- **The spear snapped together** in .14 s. Now it is built point first as the birds pour in, with the last few folding in while it hangs. New shape: a long black
  blade, uneven wing feathers behind it, light from the right.
- **No beat after contact.** The spear sticks, light cracks through it for .13 s, then it bursts (hit 1.76 s).
- **The birds in the burst had no link to the spear or the rays.** Each now leaves from its own place in the spear, some dragging a blade of light.
- **What stayed looked like gnats.** Now eight bigger ravens on one string sweep round behind the item with three feathers of violet light.
Light just after the hit: 13.9 (last version 12.4, The Unstable Core 15.9, The Crossing 6.4). Same picture at 20 and 240 frames a second.

# Ravens, round 5: The Feather Blades and The Black Sun (2026-12-25)

The user on round 4's Murder: "Purple is very cool lets keep for now". The Crossing and The Eclipse are replaced by two new ideas. Page
`docs/mockups/popup-ravens-r5.html` (`mk5.sh`), each beside the original and the Burning Legion landing of its rarity.

- **The Feather Blades (`RF`, `feathers.js`, Rare, hit .945 s):** seven black feathers stick in the ground round the spot (.19, .32, .43, .475, .515, .55, .60 s), hum, tear
  loose and take aim, slash in together from .895 s. The burst is the same seven cuts going on through. Three feathers drift behind the item.
- **The Black Sun (`RB`, `blacksun.js`, Legendary, hit 1.90 s):** starts dark. A raven brings a spark to the rim of a black sun and drags a line of fire round it, faster and
  faster; the ring closes in one blinding point (1.24 s); the fire is drunk back, the spark falls into the black (1.36-1.68 s); nothing for .2 s; a blast of fire with nine
  dark ravens against it. The burning crescent aura of The Eclipse stays as it was, with its three ravens bigger.
- Light just after the hit: The Feather Blades 6.8, The Murder 13.9, The Black Sun 36 (Burning Legion 9.2, 15.9, 26.2). Same picture at 20 and 240 frames a second.
- The critic's fixes, all in: the blast was a butterfly with four lobes, a gray oval round the sword made it an eye, no raven before the hit (now one carries the fire), the
  blue cuts looked like horns, two drifting feathers made scissors.

# Ravens, round 6: The Vanish and a darker Black Sun (2026-12-26)

The user on round 5: The Black Sun "really cool", but the raven looked on rails, the small star before the blast came out of nowhere, and it might read
too flamey next to Hellfire and The Firestorm; The Feather Blades "kinda cool but not hitting". Page `docs/mockups/popup-ravens-r6.html` (`mk6.sh`).
Dark Souls becomes a theme of its own later; Ravens stays Ravens.

- **The Vanish (`RV`, `vanish.js`, Rare, hit .745 s):** a raven dives, bursts into 17 feathers and blue mist (.34 s), they hang, snap together point down into
  the shape of the weapon (.71 s), and the weapon is there. The raven stays, gliding behind the item, vanishing in a puff now and then.
- **The Black Sun (`RK`, `blacksun2.js`, Legendary, hit 2.10 s):** a raven swoops in fast, brakes, one wingtip grazes the rim and lights it (.46 s), and it kicks
  off and away. Thin pale light runs round both ways and meets in a full eclipse (1.42 s), drains to one bead where the ends met, which winks out in
  place (1.90 s). Nothing for .2 s. Then a wave of darkness with a gold edge, strongest on the bead's side. Ash drifts down. The crescent aura is unchanged.
- Same picture at 20 and 240 frames a second. Critic's fixes, all in: the wave was an even oval with rays all round (an eye), its edge a map coastline; blue's
  cuts were antlers, its mist a square.

**Verdict (2026-12-26):** The Vanish is LOCKED ("Blue is good we can definitely lock it"), frozen in the project files under `1.7.0/popups/locked/ravens/`.
The Black Sun is "not super hitting": the sun "is just there" and would pop up out of nowhere in game, and the raven "awkwardly comes out toches the edge
with little impact and leaves". It needs a new lead-up and impact, or a new idea; the pick is open.

# Ravens, round 7: two new oranges, The Blotting and The Last Feather (2026-12-26)

The user picked pitches 1 and 3 ("Let's see 1 and 3"). In both, the black sun is made on screen. Page `docs/mockups/popup-ravens-r7.html` (`mk7.sh`; `gen7.py` builds the two
pieces from the `.src.js` files, with the crescent aura copied word for word from `blacksun.js`).

- **The Blotting (`RT`, `blotting.src.js`, hit 2.36 s):** a mote of light lifts off the ground and flares into a small sun (.34 s). 128 ravens dive in from every side and cover it
  from one edge to the other, light squeezed out in shafts. It heaves and shoves them back once (1.34 s), the rest slam in, the pile melts into a clean black disc and
  the rim catches (1.84 s). Quiet. Sunlight bursts out; the ravens are already burning on the first frame and are ash within .3 s.
- **The Last Feather (`RL`, `lastfeather.src.js`, hit 1.84 s):** one big black feather swings down, rights itself and drops. Where it touches (.88 s) the air burns away in a torn ring,
  wider than tall, that rounds into the black sun (1.32 s) while the feather burns up from its point. The ring trembles, snaps shut to a point (1.64 s), nothing, then
  a storm of black feathers on the light, burning from the tip in.
- Light just after the hit: The Blotting 32, The Last Feather 36, last round 26, Hellfire 26. The Vanish and The Murder draw the same pictures as on page r6 (`same7.js`).
- Critic's fixes, all in: the pile swapped to a disc in one jump, two clumps of birds looked like The Murder's hit, white with black patches read as a football;
  The Last Feather reused last round's wave, its feather was small, its touch light.

**Verdict (2026-12-26): "Yeah lock blotting".** The Blotting (`RT`) is the Ravens orange, frozen with its sources in
`/mnt/project-files/1.7.0/popups/locked/ravens/orange-the-blotting/`. The Last Feather is set aside. Next for Ravens: the green.

# Old Gods: a new opening for The Bargain (2026-12-26)

The user likes the locked piece, but its water and arms were simply there. Page `docs/mockups/popup-oldgods-bargain-opening.html`, new piece `NB9` in `bargain2.js`
(sources in project files, `themes/ravens-oldgods/src-bargain2/`), beside the untouched `NB7`.

- 0 s: nothing. A light falls. .17 it touches, and the deep bleeds open from that point (`sink2`: a ragged front, lit while it spreads, dragged down by the light).
- .45-.60 the bottom fills and a darkness passes under the light. .48-.84 four arms grow from roots in that dark with curled tips that unroll (`reach`), then close one after the other.
- .84 grab, 1.12 throw, 1.22 hit: the locked drawing, .18 s later than before. Hit and aura are unchanged.
- How the arms join the locked grip: `reach` draws 14 points an arm; at `cl` 1 those points are the grip's own curve with the same noise, so nothing is swapped.
- Critic's fixes: two smooth outer hooks were pincers (one arm now bends outward, all are as ragged as the grip), roots stood outside the dark, the touch had a round halo.

# Ravens, round 8: the green, The Shiny remade (2026-12-26)

The user had "a raven dropping the item" in mind. Page `docs/mockups/popup-ravens-r8.html` (`mk8.sh`), new piece `RS2` in `shiny2.js`, the raven for close up in `ravenhero.js`.
It also plays the whole Ravens set in order: The Shiny, The Vanish, The Murder, The Blotting.

- A raven comes from far off with the item in its claws, throws its wings up to brake (.23-.39), lets go (.36) and beats away into the distance. The item turns three quarters
  and lands point first (.55): one green flash, four splinters of light, a few sparks. A shine runs up the blade and winks at the pommel.
- One feather comes loose, swings down for 1.75 s and stays lying beside the item. That is the green's "what stays".
- The raven: two wings of 15 broad feathers in three dark tones, a row of coverts, one thin lit edge. Wing angles, pitch and claws are posed by hand.
- Critic's fixes: the trail and the sword read as a scythe, the letting go was hidden by the wing, the feather appeared in empty air, the bird stood on the sword instead of holding it.
- The Vanish, The Murder and The Blotting draw the same pictures as on page r7 (`same8.js`).

**Verdict (2026-12-26): "Yeah both changes are really good let's lock".** The Shiny (`RS2`) is the Ravens green, frozen in `/mnt/project-files/1.7.0/popups/locked/ravens/green-the-shiny/`.
The Bargain's new opening is now the locked Old Gods blue: it took over the key `NB7` in `docs/mockups/popup-oldgods-locked.html` and in `locked/oldgods/`; the one before is in
`locked/oldgods/before-opening/`. The other four Old Gods pieces run the same code as before. Still open in Ravens: The Murder (`RM2`).

# Ravens LOCKED (2026-12-26)

"Yes lock murder": the set is complete. Page `docs/mockups/popup-ravens-locked.html`, frozen with its sources in `/mnt/project-files/1.7.0/popups/locked/ravens/` (`src-set/`).

| Rarity | Name | Key |
|---|---|---|
| Uncommon | The Shiny | `RS2` |
| Rare | The Vanish | `RV` |
| Epic | The Murder | `RM2` |
| Legendary | The Blotting | `RT` |
