# Session state — Dopamine Loot

_Last checkpoint: 2026-12-17, **stop point**. **1.5.1 is RELEASED** (tag v1.5.1, commit fd43fa0: the whole XP section
+ the 1.4.1 fixes; GitHub zip checked, CurseForge upload by the packager, CurseForge description pasted by the user).
**Current work: 2b Ascension (level-ups) for 1.6.0.** Read this first, then CLAUDE.md and `docs/leveling.md` (open the
"2b Ascension: framing" section to its end, not the whole file)._

## Where to pick up: 2b Ascension (the every-level-up moment), designing
- The design log is leveling.md "### 2b Ascension: framing (2026-12-16)" down to "Round 4 (player frame), picked".
  Rounds 1-2 had no keeper (round 1 `levelup-2b` + `-r2` read as cinematic; round 2 `-r3` + `-r4` too plain). Round 3:
  the fixed-spot page `levelup-2b-spot.html` (F Gathering light, G Stat pips, H Compact drop, I Block stack) was "much
  better", **parked** for the user to come back to; its player-frame page was restarted as round 4.
- **Round 4 is built and waiting for the user's verdict**: `levelup-2b-frame.html` (J Bars stretch, K Bars morph,
  L Level badge) and `levelup-2b-frame2.html` (M Frame widens, N Bars overflow); one end layout each, critic pass done.
- Those pages (all `docs/mockups/levelup-2b*.html`, 7 files) are **uncommitted**: commit them with the next 2b commit.
- What changed around 2b in the main session (2026-12-17), so the design fits:
  - **The 1h level-up finales are gone** (set aside in `deprecated/xp-finales/`). The bar now does a calm **Rewind** on
    every level-up (a shine runs over the full bar, the fill rewinds to empty, the new level's XP fills in; XPBar.lua).
    2b plays alongside it: the info moment (new level + what you gained) must not echo the Rewind (no light sweeping the
    XP bar) and the bar's turnover stays calm; the show belongs to 2b/2c. Memory levelup-outscale-10pct (superseded).
  - **The XP bar settings page is gone** (it was only tests; code in `deprecated/xp-test-page/`). 2b/2c tests need a home
    when built: ask (the first page's quick tests, or bring a test page back).
  - 2b + 2c (Cinematic, every tenth level) **ship together in 1.6.0**. GitHub milestone **1.6.0** (opened 2026-12-17)
    lists level-ups (in the works now), reputation, dungeon recap, pickpocketing #1, appearances #2: "keep everything
    together for now" (the user isn't sure of the split yet). CurseForge "Coming next" says the same.
  - Still to ask on the user's next real ding: the two `/run` lines in leveling.md (does Forever show a level-up toast;
    the PLAYER_LEVEL_UP payload). Real level-ups work in game (Rewind tested).
- Rules for these rounds: nothing circles the character (not feasible); anchors = the game's level-up toast (if Forever
  has one), the player frame, a fixed screen spot; deep, not wide (four full options, no shared quick base, no shared end
  layouts); kickoff from the kit source (memory kit-source-path).

## Done today (2026-12-17, main session)
- XP fixes from in-game tests: soft glows (small textures, D.px), no kill rim embers, rested art in the wipe, the inn
  stretch grows, soft quest notches lined up with the game's (1 px right of i/20), Pinpoint-spark quest orbs (bigger,
  no glints), the Rewind level-up, a smooth rested discovery mist, inn enter/leave sounds every time, resting silent,
  the loot window's "Worth from" double tooltip (label too long for the dropdown).
- 1e 10% energy round (side session): pages `xp-tenth-energy/curtain/sparks.html`; **the Spark curtain stays**.
- Released 1.5.1; issues #3 #4 closed with release comments; milestone 1.5.0 renamed 1.5.1 and closed.
- XP checks still open in real play: only **turning blue** (rested from 0 in an inn); fine in tests.
- **Release rule** (memory release-whole-sections): no bump, dated changelog or tag until the user says "release new
  version". Commit only when asked.

## Locked designs
All XP locks and their pages are in leveling.md (parts table + recipes): 1a kills (xp-kills-p2), 1b quests
(xp-quests-r17; orbs xp-quests-orbs B Pinpoint sparks), 1e 10% (xp-tenth), 1f discovery (xp-discover), level transition
Rewind (xp-levelup E; the 1h finales are set aside), 1d rested (xp-rested*.html), 1g sound levels (xp-levels.html).

## How design rounds go well (keep doing it)
- Checkbox pitches (AskUserQuestion) for options, refinements and diagnoses; four whole options a round.
- Check each option in motion (every moment × dt), silent sound runs, stills; **mockup-critic** before showing.
- Size effects for the viewing size (phone); judge at full screen.

## View and tools
- View mode **pc** (memory view-mode.md): open pages in the browser pane; on the phone, send them with SendUserFile.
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
- 2026-12-17: XP fixes from in-game tests, 1e energy round (Spark curtain kept), **1.5.1 released**, GitHub tidied; stop point.
- 2026-12-16: in-game fixes to the XP build; 2b rounds 1-4 (side session).
- 2026-12-15/16: built 1h finales, 1d rested (+38 sounds), the kill flip; two reviewer passes fixed.
- 2026-12-15: 1.5.0 published by mistake, taken down (release deleted, CurseForge file archived; tag stays).
- 2026-12-14: 1g sound rounds + levelling pass done. 2026-12-13/14: 1d Rested design done.
- 2026-12-12/13: 1b, 1e, 1f, 1h designs done. 2026-12-07/08: 1a built and tested.
- Earlier: leveling.md, skillup.md, gathering.md, pile.md, rain-chain.md; git log.
