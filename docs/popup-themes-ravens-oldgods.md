# New landing themes: Ravens and Old Gods (1.7.0, stage 3)

Beside the locked "From the sky" set (docs/popups.md on the popup branches). Two sibling threads have the other themes.
This round is the **Legendary of each theme only**; the user then decides which themes get all four rarities.

- Page: `docs/mockups/popup-ravens-oldgods-r1.html` (Ravens, Old Gods, the locked sky Legendary to compare).
- Sources, art generator, film strip and checks: `/mnt/project-files/1.7.0/popups/themes/ravens-oldgods/src/` (`mk.sh`
  builds the page, `bake.js` redraws the eye pictures, `film.js` makes strips; both expect the files in `/tmp/pw/nt`).

## Round 1 (2026-12-24), verdict open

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
- **Bake detailed art with a shader** (height, light, wet shine) into a flipbook, then animate the flipbook. It shows what
  the game can do and is already the art for the build.
- **The payoff comes from the creature:** its own feathers fly, its own iris is the wave. No generic sparks as the hit.
- **Freeze everything else for a stare;** stillness makes it read as looking at you.
