# Session state — Dopamine Loot

_Last checkpoint: 2026-12-12, **stop point after 1b XP on quests (design done)**. Read this first (`session-resume`),
then CLAUDE.md and **`docs/leveling.md`** (the 1.5.0 workstream file; its parts table and the latest entries at the end)._

## The user's asks, in order (don't drop these)
1. **Next session: 1e, 10% crossings** ("I'll do it in another session"). Start with the kit skill `wow-design-kickoff`,
   then checkbox pitches. Start from kills round 3 D **Notch run** (the user loved it for >=10% crossings), per the
   parts table. New page: purple, with the "Bar position: Bottom / At the top" switch from the start.
2. **Circle back after 1e**: "once we finish 10% XP gains we can circle back, compare the 2 and see where to separate
   the animations": the quest tick run (notches light back from the bar end) vs the 10% Notch run. State: noted.
3. **Rested (1d) after the other XP parts** (after 1f): "so we know what to adjust with it and what to add/edit once
   the user is rested". Until then every XP mockup shows the **normal purple**, not rested blue (memory
   xp-purple-until-rested). State: parts table updated; xp-quests-r17 + xp-kills-p2 recolored.
4. **Level rollover (was 1c) and "a quest that levels you" belong to level-up 2a** ("level rollover should be a part
   of level up"). State: parts table updated.
5. **XP flip for every XP moment** ("it needs to apply for all XP moments, not just quest turn-ins"): bar in the top
   half of the screen → the effect mirrors vertically; action bars and the world stay put ("leave the abilities
   below"). 1a (built) needs the flip added at the leveling build. State: rule locked, leveling.md.
6. **Clean the mockup page with every pick** ("we should be doing that as we go to the next mockup"): Deciding now =
   only the open decision; Final plays the locks; old rows hidden. State: memory mockup-page-layout.
7. Loudness: the Whum build sound isn't levelled; level it against the kill sound when XP is built (leveling.md).
8. Still waiting from earlier: **1.4.1 test + release** (below); **layering** left alone (the user, 2026-12-08).

## Locked in 1.5.0 so far (recipes in leveling.md)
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
- Parts table (leveling.md): 1a built, 1b done, 1c moved to 2a, 1d Rested after 1f, **1e next**, 1f other XP, 1g XP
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
- 2026-12-12 1b design done: sound Whum build, big/huge Chain blasts, back to back by timing, flip rule, purple mockups.
- 2026-12-08..11 1b rounds 1-17 (Blast, then implode locked 2026-12-11). 2026-12-07/08 1a built and tested in game.
- 2026-12-04 XP Phase 2 rounds 1-5: no pick, restart. 2026-12-03 1.4.0 released; 1.4.1 built (untested).
- Earlier: leveling.md, skillup.md, gathering.md, pile.md, rain-chain.md; git log.
