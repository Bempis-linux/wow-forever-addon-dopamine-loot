# Session state — Dopamine Loot

_Last checkpoint: 2026-12-20 (stop point). 1.5.2 released (8598d42); working on 1.6.0 level-ups. Read this first, then
CLAUDE.md. Kit plugin now 0.11.0 (kickoff, critic, animation-craft load on their own; restart the app if a session
still shows 0.9.8). Older STATE detail: leveling.md "STATE.md archive (2026-12-20)"._

## NOW (2026-12-21): 1.6.0 released (the level-up: 2b bars + stat sheet, LevelUp.lua; tested in game over four rounds, notes in leveling.md "2b build (1.6.0)")
- **Next release 1.7.0 = player requests, bugs and additions** (user, 2026-12-21): open issues #1 pickpocketing, #2 appearances, #5 XP effect size/position, plus new reports (docs/issues.md). Reputation and the dungeon recap wait. The tenth-level moment was dropped. CurseForge "What's new"/"Coming next" updated in docs/curseforge.md (the user pastes it in); GitHub: milestone 1.6.0 closed, 1.7.0 opened with #1 #2 #5 (2026-12-21). CurseForge "What's new" covers 1.5 and 1.6 together (user).
- Unchecked: the Move frames box only follows the sheet-size slider after a drag (a one-frame-late refit was tried and pulled before release, untested).

## Earlier asks (2026-12-20; both done or dropped, kept for history)
The user: "We need a new session. Make a stop point to pitch new ideas and 1 recreation of richochet. I think it would be
worth revisiting our normal lvl up moments too to see how much better they could be if at all we can do whatever order
is recommended." Recommended order (tell the user, they may flip it):
1. **DONE 2026-12-20: 2b revisit round (`levelup-2b-rev.html`): the lock stays.** (Was: revisit the every-level moment (2b) first, one round.) Why first: it plays every level, and the tenth level must
   out-hit it without echoing it, so its quality sets the tenth level's bar. Kickoff (framing checkboxes: what to
   improve, bars, sheet or both), then four whole options with the locked 2b as A (`levelup-2b-r14.html` bars +
   `levelup-2b-stats-final.html` sheet, copied unchanged). If none beats the lock in that round, keep the lock, move on.
   
2. **DROPPED for 1.6.0 (user, 2026-12-21: "This isnt working out"). Tenth level from scratch (was: round 1 built 2026-12-21: `levelup-tenth-n1.html` R Ricochet + G Barrage, `-n2.html` K Gold column + U Surge + M Meteor; src `src/t10n.js`, `buildt10n.sh`; waiting for the verdict, log in leveling.md "Tenth level from scratch"):** pitch new whole-scene ideas (checkboxes with beat sheets) **plus one faithful
   recreation of the user's Ricochet concept** (below), built at full quality. State: not started; all earlier tenth
   pages are history, not bases.
Fresh session from this file (kit section 12: three rounds without a keeper = restart in a new session).

## Mockup contract (read before ANY mockup work; user + Claude, 2026-12-20)
Why: 1.5.x and 1.6.0 rounds ran long. The installed kit was 0.9.8, so the kickoff, critic, taste and animation-craft
lessons (0.9.9-0.11.0) never loaded, and the tenth-level session didn't read them from source. Every round:
1. Run `wow-design-kickoff`; read wow-design-ideas (section 13 + taste.md) and `wow-animation-craft` before pitching.
2. Quality bar = the locked 2b hit (`levelup-2b-r14.html`), the popup Epic arrival (`popups.html`), plus alchemy.html,
   tailoring.html, skillup-p2.html, gathering-p2.html, xp-kills-p2.html, xp-quests-r17.html: layered additive light,
   hot cores in blooms, glints, streaks, springs. Never flat spike triangles, thin single-line rings or ellipses,
   impact frames, or ray fans as plain strokes.
3. Four options max, built one at a time, each its own drawing, payoff and sound (no shared kit options plug into).
4. Motion copies real physics (reflection, momentum, drag); write the model before drawing.
5. Filmstrips at play speed and full screen beside the quality bar; `mockup-critic` agent on them; fix all, then show.
6. "Don't reuse assets" = not the every-level moment's coins/strikes; never lower the craft. An ambiguous direction
   word gets one checkbox question before building.

## Tenth level: the brief for the restart
- **Fixed:** the every-level 2b (Edge strikes + stat sheet) is locked unless step 1 replaces it. The tenth level
  touches only the player frame, the XP bar and free screen space; shows every gain, health/mana and the talent point;
  hits at least as hard as 2b (contact, weight, hit sounds; "not short but snappy and nice impacts"). A scene = all
  parts interact (what flies is what lands the stats), escalating to a finale (design-ideas section 4).
- **The user's Ricochet (build faithfully):** a bolt shoots out of the level number, ricochets with real reflections,
  speeds up until blindingly fast, after-image lines on the screen / a "freeze", then slams hard into the nameplate with
  shockwaves that echo; the stats come out of that.
- **Liked over the rounds (direction, not bases):** meteors pelting the bars; health/mana exploding out and refilling
  (Eruption; worry: other unit-frame addons); Souls "Victory achieved" line; Gravity well; Wellspring; the stat sheets'
  direction (a card whose numbers grind up from 0; growth bars, stats yellow not green); Crossfire as an idea (slow shots
  building to heavy gunfire). Wanted feeling once: earned milestone + quiet pride; references: Souls, Zelda heart
  container, WoW's gold column, Persona 5, Pokémon evolution.
- **Rejected (never again):** impact frames; flat spike stars, thin ellipse shockwaves; random-hop ricochets; black
  hole, spinning coins, bent space; busy spark/ember swarms, small-area moments; odometers, hammers/stamps, combo
  counters, equalizer pillars, tile slams, glass break, blinds/shutters, stars/constellations, lottery, characters,
  gilded, zig-zags, time/kill recaps, anything around the character, any other game UI.
- History: leveling.md "Tenth level" sections (read the verdicts only). Last pages: `levelup-tenth-rico.html`,
  `-cross.html` (src t10k.js/t10l.js; verdict: worse, impact frames removed).

## Priorities (user, 2026-12-18)
- 1.6.0 (GitHub milestone): level-ups (2b + tenth), reputation, dungeon recap (may move), pickpocketing #1,
  appearances #2, XP effect size/position #5. "Keep everything together for now."
- Later, the remaster: run every pre-1.4.0 part (popups, loot rain, bag, loot window, settings) through the current
  process. Option J (a tenth-level loot rain of every drop since the last tenth level) waits for the loot rain rework.

## Not yet verified in game
- 2b/tenth are mockups only. XP: only **turning blue** (rested from 0 in an inn) unchecked in real play.
- On the next real ding, the two `/run` lines in leveling.md (Forever level-up toast? PLAYER_LEVEL_UP payload).
- When 2b is built, its tests need a home (the first page's quick tests or a test page): ask.

## Locked designs
XP locks and pages: leveling.md (1a kills xp-kills-p2, 1b quests xp-quests-r17, 1e 10% xp-tenth, 1f xp-discover,
Rewind xp-levelup E, 1d rested, 1g sound levels). 2b bars "Z Edge strikes" + 2b stat sheet: leveling.md "2b bars
LOCKED", "2b STAT SHEET LOCKED". The bar does a calm Rewind every level; 2b must not echo it.

## View and tools
- The user is often on the phone (Remote Control): send pages with SendUserFile (display render); `view-mockup` skill.
- Preview server "mockups" (`.claude/launch.json`, port 8765, root docs/mockups, **never commit it**). The pane plays
  no sound; checks muted (`window.__mute`), reload after.
- Tenth-level pages build from `docs/mockups/src/` (`buildt10w.sh out.html a.js+b.js "h1"`); a fresh round starts from
  the kit template instead.
- No node or python: perl/sed or Edit. Sounds: `tools/render-media.ps1` + `bash tools/convert-media.sh`.

## User preferences (beyond CLAUDE.md and memory)
- Privacy: only **Bempis**. Never `--no-verify`. No bump/changelog/tag until "release new version". Commit only when asked.
- Answers concise; voice-typed, so ask when a phrase doesn't parse. Tokens matter: no wasted rounds.

## Gotchas
- Lua with backslashes: Write/Edit, never bash heredocs. LootPack.lua is near 200 main-chunk locals.
- The XP fill uses the game's texcoords as they are (tested twice): don't remap them.
- Forever: no `MouseIsOver`; `SetRotation` only on square textures; models after `Show()`; no AnimationGroups.
- Never delete the AddOns junction with `rm -rf`. The game is on the **DEV files**.
- Open error (not reproduced): 2026-12-03 `Blizzard_Menu/Menu.lua:2023` taint in a submenu menu (`ns.UI.Dropdown`).

## Recent history (newest first)
- 2026-12-20: tenth-level rounds (gravity, siphon, high impact, ricochet/crossfire): no keeper; process diagnosed, kit
  updated to 0.11.0, restart planned. Stop point.
- 2026-12-18: 1.5.2 (herb pops once, #6). 2026-12-17: 2b bars + sheet locked; 1.5.1 released.
- 2026-12-16: 2b rounds 1-4. 2026-12-15/16: 1h finales, 1d rested. Earlier: leveling.md, skillup.md, git log.
