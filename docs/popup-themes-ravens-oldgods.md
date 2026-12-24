# New landing themes: Ravens and Old Gods (1.7.0, stage 3)

Beside the locked "From the sky" set (docs/popups.md on the popup branches). Two sibling threads have the other themes.
This round is the **Legendary of each theme only**; the user then decides which themes get all four rarities.

- **Current page: `docs/mockups/popup-ravens-oldgods-r2.html`** (Ravens, Old Gods, the locked sky Legendary to compare).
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
