# Session state — Dopamine Loot

_Last checkpoint: 2026-12-16 (2b rounds 1-2 done, round 3 next). **The XP section (1a-1h) is built and in in-game testing; nothing since
d0e5bc2 is committed.** Read this first (`session-resume`), then CLAUDE.md and **`docs/leveling.md`** (the 1.5.0
workstream; its parts table, then the newest entries at the end: "1d Rested built" and the 2026-12-16 in-game notes)._

0. **2026-12-17: fixed the user's XP list** (rested art in the wipe, kill squares, pixelated glows, bar-bound light, inn
   breath growing, soft quest notches; leveling.md last entry). Uncommitted; next: the user tests in game.
   Then (same day): resting silent, kill rim embers out, finales set aside (deprecated/xp-finales/); open: the quest orbs
   LOCKED B Pinpoint sparks; level transition LOCKED E Rewind (xp-levelup.html); both built, not seen in game. Needs a full restart (toc changed).
1. **Tomorrow: "a few more issues i want to fix"** in the XP section (the user names them). Then keep testing it in game.
   Release only once the whole XP section passes, and **ask first** ("release X as version Y?"): the v1.5.0 tag exists
   (protected, can't be reused), so it ships as **1.5.1** unless the tag is removed. Commit only when the user asks.
2. **2b Ascension (every level-up), designing** (leveling.md "2b Ascension: framing" to the end): two rounds, no keeper
   (round 1 levelup-2b + -r2 read as cinematic; round 2 levelup-2b-r3 + -r4 too plain). Next: **round 3, deep and few**
   on the picked anchors (game level-up toast, player frame, fixed screen spot), at the kill/10% page quality. Nothing
   circles the character (not feasible). 2c Cinematic only after the 2b lock; **2b + 2c ship in one release**.
   Ask the user for the two /run lines on their next real ding (toast check, PLAYER_LEVEL_UP payload; in leveling.md).
3. XP in game (2026-12-17): real level-up, real rested, kills and the flipped bar all good. Open: **turning blue**
   in real play (it plays only when rested goes from 0 to more in a rested area: spend all rested, then sit in an inn).
   **Don't release yet** (the user); 1.5.1 also carries the 1.4.1 fixes (the user: no issues with them). nothing bumped (the user: no release step until "release new version"),
   Next: a round of new ideas for 1e (10%): "too sparkly" next to kills, quests
   and discovery, which feel like power/energy.
   **Picked 2026-12-17 (leveling.md "1e 10% crossings: energy restart")**: two pages to build, 4 options each + A.
   **Round 2 built and shown 2026-12-17** (uncommitted): `xp-tenth-energy.html` (A + Power surge, Shock slam, Arc jump,
   Overload pulse) and `xp-tenth-curtain.html` (A + Plasma wall, Force field, Power columns; Pressure bands set aside:
   read as blinds). Critic pass fixed. Picks: page 1 liked Power surge; page 2 kept A. **Verdict: keep the Spark curtain**, now slight variations on its sparks/textures: `xp-tenth-sparks.html` (Less glitter, Embers, Filaments; Hotter core switch). **Closed 2026-12-17: A kept unchanged**, no addon change. The user then said "lets keep it and release": release still needs the words "release new version" and the main session (it holds the uncommitted XP work).
4. Still waiting from earlier: **1.4.1** ships inside 1.5.1.

## XP section: built, testing (2026-12-16, uncommitted)
- New files: `XPLevel.lua` (1h finales Forge/Fuse/Boil in turns), `XPRest.lua` (every 1d rested lock), `XPBubble.tga`,
  `XL*.ogg`, `XR*.ogg` (full restart after first pull). Flip added to kills (`XPKill.lua`). CHANGELOG 1.5.0 section
  updated (finales, rested, flip).
- Fixed today from the user's tests (details in leveling.md):
  - Tests: the game's rested marker, band and XP text hide in a test; a rested test draws copies (game art) at its
    pretend spots (`XPRest` Copies/SetRest, `X.onSimOver`).
  - Finale sounds raised (compressor + limiter, body -17..-23 dB RMS): were barely audible under the game's ding.
  - Walking into an inn with no rested: **resting starts at once** (picked): frame + pulse, full breath once rested.
  - Marker effects sit on the **game's real pip** (on the bar's top edge) and light its own art (`TickFlash`).
  - **Only frequent sounds step down**: inn enter/leave, resting notes, turns blue, runs out at full level (-3 dB peak);
    the rested kill blip steps down gently. Memory long-session-sounds updated.
  - **The glow** looked boxy (the user meant the glow, NOT the fill): resting frame is now a soft halo; in-bar light
    takes the bar's mask (`BarMask`, only if it spans the bar; diag field `barMask`). Not seen in game yet.
  - **My mistake**: I changed the fill's texcoords + added a fill mask on a theory; the fill went dark/flat and the
    user had to re-test a solved problem. **Reverted** to the tested code. Memory keep-tested-findings.

## Locked designs
All XP locks and their pages are listed in leveling.md (parts table + recipes): 1a kills (xp-kills-p2), 1b quests
(xp-quests-r17), 1e 10% (xp-tenth), 1f discovery (xp-discover), 1h finales (xp-levelend, sounds xp-levelend-snd),
1d rested (xp-rested*.html), 1g sound levels (xp-levels.html).

## How design rounds go well (keep doing it)
- Checkbox pitches (AskUserQuestion) for options, refinements and diagnoses; four whole options a round.
- Check each option in motion (every moment × dt), silent sound runs, stills; **mockup-critic** before showing.
- Size effects for the viewing size (phone); judge at full screen.

## View and tools
- View mode **phone** (memory view-mode.md): send pages with SendUserFile (display render).
- Browser pane: pages from the "mockups" preview server (`.claude/launch.json`, port 8765, **never commit it**:
  preflight's 2 errors are only that file).
- Sounds: `tools/render-media.ps1` (background) + `renderAll('XR')` in the pane + `bash tools/convert-media.sh`;
  the finale and rested level fixes were ffmpeg passes on the OGGs (chains in leveling.md): re-renders need them again.
- No node or python: perl/sed or the Edit tool. In-game data: `DopamineLootDB.xpFillDiag` (fill/mask diag),
  BugGrabber in the account SavedVariables (CLAUDE.local.md).

## Open error (not reproduced)
- 2026-12-03 BugGrabber: `Blizzard_Menu/Menu.lua:2023` secret values "tainted by 'DopamineLoot'" in a menu with a
  submenu; our only Menu use is `ns.UI.Dropdown` (`Settings.lua`).

## Design quality bar (match on round 1)
- `docs/mockups/alchemy.html`, `tailoring.html`, `skillup-p2.html`, `gathering-p2.html`; XP: `xp-kills-p2.html`,
  `xp-quests-r17.html`.

## User preferences (beyond CLAUDE.md and memory)
- Privacy: the only public identity is **Bempis**. Never `--no-verify`. Tag/publish only with the user's OK. Only `/dl`.
- Bundle steps. Answers concise. The user voice-types: when a phrase doesn't parse, ask which part they mean
  (2026-12-16: "the glow looked square" was read as the fill).

## Gotchas
- Lua with backslashes: Write/Edit, never bash heredocs. LootPack.lua is near 200 main-chunk locals.
- The XP fill uses the game's own texcoords as they are (tested 2026-12-07 and again 2026-12-16): don't remap them.
- Forever: no `MouseIsOver`; `SetRotation` only reliable on square textures; models after `Show()`; no AnimationGroups.
- Never delete the AddOns junction with `rm -rf`. The game is on the **DEV files**.

## Recent history (newest first)
- 2026-12-16: in-game fixes to the XP build (above); stop point.
- 2026-12-15/16: built 1h finales, 1d rested (+38 sounds), the kill flip; two reviewer passes fixed.
- 2026-12-15: 1.5.0 published by mistake, taken down (release deleted, CurseForge file archived; tag stays).
- 2026-12-14: 1g sound rounds + levelling pass done. 2026-12-13/14: 1d Rested design done.
- 2026-12-12/13: 1b, 1e, 1f, 1h designs done. 2026-12-07/08: 1a built and tested.
- Earlier: leveling.md, skillup.md, gathering.md, pile.md, rain-chain.md; git log.
