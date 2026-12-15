# Session state — Dopamine Loot

_Last checkpoint: 2026-12-15, **1.5.0 released (XP: kills, quests, 10%, discovery; tested in game: "pretty good"; the doubled 10% and the level-up stutter fixed). Releases now go out per increment (1.5.1, 1.5.2...). Next: 1h finales + rollover, then rested + the flip (leveling.md "XP build")**. Read this first (`session-resume`),
then CLAUDE.md and **`docs/leveling.md`** (the 1.5.0 workstream file; its parts table and the latest entries at the end)._

## The user's asks, in order (don't drop these)
1. **Next: 1g, the XP sound pass** (start with kit `wow-design-kickoff`). 1d Rested design is done (2026-12-14):
   every rested lock is listed below, with its page. 1g covers levelling every XP sound against the others
   (sound fatigue; game loudness: main sound peaks ~-3 dB): kills, quests (the Whum build isn't levelled), 10% Ember,
   discovery (quiet), the bar's end, and the rested touches.
   **1g progress (2026-12-14):** the user asked for sound rounds first for every locked moment that never had one,
   then the levelling. **1h finales done** (page `docs/mockups/xp-levelend-snd.html`): Forge = Thunk + notes (no
   shimmer), Fuse = Ember crunch, Boil = Simmer to roll. **User's note for the build:** tone/scale the finale sounds
   down and test against a real level-up in game; maybe drop the finale for a plain rollover (leveling.md).
   **Rested sounds all done (2026-12-14; recipes at the end of leveling.md):** rested kill = Darker when grinding folded
   into a new K3 Stretch flares hit; runs out = Echoes away; bar turns blue = today's (twice); rested area = Tonal breath
   (xp-rested-snd.html); NEW inn scene (walking in with no rested) = 5 Turns blue, then resting; quests Snap ripple =
   today's (xp-rested-quests.html); 10% Blue embers = today's (xp-rested-tenth.html); discovery Blue mist = Mist settling
   (xp-rested-discover.html); bar's end Marker lands = Inn voice (xp-rested-levelend.html). **Next: the 1g levelling
   pass** (every XP sound against the kill; repeats step down; the Whum build levelled). **Toning the finales down waits until after the build** (the user, 2026-12-14: "toning down will be later after implementation once i can actually test").
   Pages now open on their Final tab with the sound row on top; the 10% and discovery pages had a startup line that
   set RQT before its declaration (stopped the page), fixed.
   Sound-round lessons: pitch whole designs (never swap one part); four options, critic first; silent checks in a
   background tab, then reload it; "grind" = the XP family's running knocks (Ember crunch, Trrring), not pops/ticks.
   Before building 1f: the in-game /etrace check of the discovery line (leveling.md "1f research").
   View mode is **phone** (2026-12-14, /view mobile): send pages with SendUserFile; none of the rested pages has a phone boost.
   Lesson from 2026-12-13: an effect that rides another effect's clock (tk.t) freezes when that clock stops; give
   touches their own clock, and check motion (not only errors) when stepping a page.
2. **Circle back after 1e**: "once we finish 10% XP gains we can circle back, compare the 2 and see where to separate
   the animations": the quest tick run (notches light back from the bar end) vs the 10% Notch run. State: CLOSED 2026-12-12 (the user: "it's fine, let's lock"): the Spark curtain uses no notches, so the quest tick run keeps them; no comparison needed.
3. **Rested (1d) after the other XP parts** (after 1f): "so we know what to adjust with it and what to add/edit once
   the user is rested". Until then every XP mockup shows the **normal purple**, not rested blue (memory
   xp-purple-until-rested). State: parts table updated; xp-quests-r17 + xp-kills-p2 recolored.
4. **Level rollover (was 1c) and "a quest that levels you" belong to 1h (was level-up 2a)** ("level rollover should be a part
   of level up"). State: parts table updated.
5. **XP flip for every XP moment** ("it needs to apply for all XP moments, not just quest turn-ins"): bar in the top
   half of the screen → the effect mirrors vertically; action bars and the world stay put ("leave the abilities
   below"). 1a (built) needs the flip added at the leveling build. State: rule locked, leveling.md.
6. **Clean the mockup page with every pick** ("we should be doing that as we go to the next mockup"): Deciding now =
   only the open decision; Final plays the locks; old rows hidden. State: memory mockup-page-layout.
7. Loudness: the Whum build sound isn't levelled; level it against the kill sound when XP is built (leveling.md).
8. Still waiting from earlier: **1.4.1 test + release** (below); **layering** left alone (the user, 2026-12-08).

## Locked in 1.5.0 so far (recipes in leveling.md)
- **1d Rested: quests on a rested bar, locked 2026-12-13**: **Snap ripple** (page `docs/mockups/xp-rested-quests.html`), the 1b lock in blue, then a bump of light runs from the front through the rested stretch to the marker, lighting the bar edges; no marker animation. Locked 2026-12-13: 10% crossings = **Blue embers rise** (xp-rested-tenth.html). Locked 2026-12-13: discovery = **Blue mist settles** (xp-rested-discover.html); 2026-12-14: the bar's end = **Marker lands** (xp-rested-levelend.html). **1d Rested design done.** Next: the 1g sound pass, then circle back to the 1h sound round.
- **1d Rested: the rested area, locked 2026-12-13**: **Combined**, one 7 s cycle in an inn or city: the fill pulses softly, a breath runs through the rested stretch to the marker, the marker's soft heartbeat glow, the frame breathing (on with the breath in, fully off with the breath out); entering lights the frame from the marker, leaving lets it all fade with a small halo.
- **1d Rested: rested runs out, locked 2026-12-13**: **U Ghost lifts off**, a blue afterimage of the fill pops off with a knock and lifts a short way, the purple underneath at once, a purple edge settles it (6 rounds; no stars, no blinds/paper).
- **1d Rested: the rested kill, locked 2026-12-13** (page `docs/mockups/xp-rested.html`, Final): **C Drawn from the stretch**, three big motes (a pull four) lift out of the rested stretch and fly back left into the front one after another, the last strikes. Bar in the game's rested blue, stretch to the marker. Round 2 ideas (Vacuum, Siphon, Comet, Skipping ember) set aside.
- **1h the bar's end + rollover, design done 2026-12-13** (page `docs/mockups/xp-levelend.html`, Final tab): three
  build-ups, each with its own finale, **taking turns** (each level-up the next): Forge strikes → Final blow, Lit fuse →
  Detonation, Boiling over → Bubbles rise. The bar heats in small stepped columns: **the pixelated look is deliberate**.
  Open for the build: the game's own ding and level text (leveling.md researcher notes), loudness (1g).
- **1a XP on kills**: built and tested in game 2026-12-07/08 (`XPBar.lua` + `XPKill.lua`; page xp-kills-p2.html).
  Verdict: "pretty dang good". Not yet seen in game: the purple palette on a real non-rested kill, a real AoE volley,
  a real level-up, a quest turn-in's plain slide.
- **1b XP on quests, design done 2026-12-12** (page `docs/mockups/xp-quests-r17.html`, scene `impl2`; Final tab plays
  Normal / Big / Huge / Quest hub run / 3 fast; flip check on Deciding now):
  - Base **Blast, then implode** + Trrring collect, Tick pulses (the tick run), Notch chain; ripple off.
  - Sound **Whum build** (boom; a hum rising under the gulp; layered thud + short Rising).
  - Tiers: under 10% of a level = the lock; **big 10-25% / huge 25%+ = Chain blasts, plain** (3 / 6 notches burst
    stepping back, then come home farthest first). Its four add-on switches were rejected ("leave without addons").
  - **Back to back, by timing**: a turn-in while motes are out feeds the gulp (one snap); one after the snap within 4 s
    plays a short repeat ("pelting" the bar).
- **1f discovery XP, design done 2026-12-12** (page `docs/mockups/xp-discover.html`, Final): **D Breath**, the front
  eases onto the new XP while a soft brightening spreads back through the whole fill and fades; no hit; sound: a 262 Hz
  swell + 392/588 notes (quiet: level it in 1g). Round 1 (objects over the bar) all rejected; round 2 "the bar moves".
- **1e 10% crossings, design done 2026-12-12** (page `docs/mockups/xp-tenth.html`, Final tab; kills only, quests skip it):
  **D Spark curtain, plain** (a thud at the mark, a wall of sparks off the finished part rippling back to the start,
  patter back down); sound **Ember** (layered knock + 110/165 Hz body + crunch, a small G/F chord, a beating hum,
  soft stepping drops); the ripple line **Raised, soft** (`GLINE = 'high'`). Six refinements rejected (no add-ons).
- Parts table (leveling.md): 1a built, 1b done, 1c moved to 2a, 1e + 1f done, **1h next** (bar's end + rollover, was 2a), 1d Rested, 1g, 1g XP
  sound pass; then Level-up (2a bar's end + rollover, 2b Ascension, 2c Cinematic, 2d mid-fight), Rep, build leveling
  in one go, the recap, player requests #1/#2.

## How these rounds went well (keep doing it)
- Checkbox pitches (AskUserQuestion) for options, refinements and diagnoses; four whole options a round.
- Build options on the locked page as switches; check each with `__chk`-style loops (every moment × dt, fill reaches
  its value, no leftover particles) and a silent sound run (OUT.gain 0), then stills of the bar region.
- Run the **mockup-critic** (agent type `wow-addon-kit:mockup-critic` works now) on stills before showing a round.
- Effects that "do nothing" were too small at real size (a 1 px shake for 60 ms): size by the viewing size (phone).

## View and tools
- View mode **phone** (memory view-mode.md): send pages with SendUserFile (display render), Phone boost on.
- Browser pane: open pages from the "mockups" preview server (`.claude/launch.json`, port 8765, uncommitted, never
  commit it) at http://localhost:8765/<page>; file:// gives a frozen data: copy. After hiding the dock, dispatch a
  resize and draw in a later call, or the still is black.
- No node or python: edit with perl/sed (PowerShell mangles JS template literals). Perl script for hue shifts:
  blue → purple was a +45° HSL hue rotation of colors where blue leads.

## REMIND THE USER: 1.4.1 is built but not tested or released
- Version 1.4.1 in the .toc (unreleased), pushed. Not tested in game:
  - **#3 chained rains = B Top up**: a new rain joins the running one (`Rain.lua` `TopUp`/`NewBatch`; docs/rain-chain.md).
    Test with real play: loot 2-3 money corpses fast; quests back to back, also during the coin merge and the pull
    into the bag; a Rare mid-chain still pops up.
  - **#4 chest loot in the herbs pocket**: `Gather.lua` `Detect()`. Test: a chest with an herb (no herb moment);
    herb and ore nodes still gather.
- The game is on the **DEV files** (switched 2026-12-04; 1a was tested on dev). After testing: release 1.4.1
  (`wow-addon-release`; tag only with the user's OK), close #3 and #4.
- **Temporary** `XPBarTest.lua` (page "XP bar (test)"): remove before 1.5.0 ships.

## Open error (not reproduced)
- 2026-12-03 BugGrabber: `Blizzard_Menu/Menu.lua:999` / `:2023` (secret values), "tainted by 'DopamineLoot'", in a
  menu with a submenu. Our only Menu use is `ns.UI.Dropdown` (`Settings.lua`). If it returns: a dropdown on our own frames.

## Design quality bar (match on round 1)
- `docs/mockups/alchemy.html`, `tailoring.html`, `skillup-p2.html` (Cooking), `gathering-p2.html`; for XP:
  `xp-kills-p2.html` and `xp-quests-r17.html`.

## User preferences (beyond CLAUDE.md and memory)
- Privacy: the only public identity is **Bempis**. Never `--no-verify`. Tag/publish only with the user's OK. Only `/dl`.
- Bundle steps (read all, write all, one check + commit). Answers concise. The user voice-types: when a phrase doesn't
  parse, ask. No waiting moments in effects.

## Gotchas
- Lua with backslashes: Write/Edit, never bash. LootPack.lua is near 200 main-chunk locals.
- Media pipeline: `tools/render-media.ps1`, `renderAll(prefix)` in the pane, `bash tools/convert-media.sh`.
- Forever: no `MouseIsOver`; `SetRotation` only on square textures; models after `Show()`; no AnimationGroups.
- Never delete the AddOns junction with `rm -rf`. Words: "Leatherworking" sometimes means Skinning.

## Recent history (newest first)
- 2026-12-13/14: 1d Rested done: rested area Combined; on a rested bar quests Snap ripple, 10% Blue embers rise (after a freeze fix: touches ran on the curtain's clock), discovery Blue mist settles, bar's end Marker lands. Committed 4b6aeae (not pushed).
- 2026-12-13 1h design done: three build-ups with their own finales in turns (after Fissure rounds, build-up rounds A, 5-7, S, N).
- 2026-12-12 1f design done: discovery = D Breath + its own soft swell; 2a moved into XP as 1h (before Rested).
- 2026-12-12 1e design done: Spark curtain plain, sound Ember, glow line Raised soft; refinement add-ons dropped again.
- 2026-12-12 1b design done: sound Whum build, big/huge Chain blasts, back to back by timing, flip rule, purple mockups.
- 2026-12-08..11 1b rounds 1-17 (Blast, then implode locked 2026-12-11). 2026-12-07/08 1a built and tested in game.
- 2026-12-04 XP Phase 2 rounds 1-5: no pick, restart. 2026-12-03 1.4.0 released; 1.4.1 built (untested).
- Earlier: leveling.md, skillup.md, gathering.md, pile.md, rain-chain.md; git log.
