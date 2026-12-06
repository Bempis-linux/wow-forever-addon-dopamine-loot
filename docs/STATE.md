# Session state — Dopamine Loot

_Last checkpoint: 2026-12-05, stop point: 1a XP on kills restarts Phase 2 in a new session. Read this first
(`session-resume`), then CLAUDE.md and **`docs/leveling.md`** (the 1.5.0 workstream file)._

## NEXT SESSION: restart 1a (XP on kills) Phase 2, the 1.4.0 way
- **Start with the kit skill `wow-design-kickoff`** (kit 0.10.0; refresh the plugin first if the session lists an older
  version). It loads the user's taste (`wow-design-ideas/references/taste.md`), section 13 (the seven 1.4.0 habits),
  the quality bar below, and what was tried (leveling.md 1a: rounds 1-13 and the "Tried and rejected" list), asks
  framing checkboxes, and copies a fresh page from the kit template to `docs/mockups/xp-kills-p2.html`.
- **Reference, not lock: A = Rain + Plunge glow** (xp-kills.html at b501d20, `rn({ hit, lateMore: plungeDraw })`),
  copied in unchanged. The user's goal: a final, elaborate, polished design ready to implement, like Alchemy and
  Tailoring in 1.4.0. The base moving while exploring is fine.
- Pitch as checkboxes (1-2 questions x 4); build at most four, **each drawing its whole scene** (no shared option kit:
  that was the biggest cause of the thin rounds); `mockup-critic` on phone-size stills before showing.
- **Ask in the framing:** do the per-kill limits (about half a second, compact near the bar, AoE merged into one,
  gentle on repeat) still hold, or may Phase 2 go beyond them? (Asked 2026-12-05, not answered.)

## Design quality bar (match this level on round 1)
- `docs/mockups/alchemy.html` — the Alchemy revisit: the potion cabinet, each option a whole scene, the shockwave finale.
- `docs/mockups/tailoring.html` — the Tailoring revisit.
- `docs/mockups/skillup-p2.html` — Cooking (rounds 167-183, the most successful session) and the first four professions.
- `docs/mockups/gathering-p2.html` — the gathering moments (herb, ore, fish, skin).

## CURRENT: 1.5.0 split into parts, one per session (`docs/leveling.md`)
- Agreed 2026-12-04: XP (kills, quests, rollover, rested + sub-parts, 10% markers, other XP, sound pass), Level-up,
  Rep, then build leveling in one go, the recap, requests #1/#2; settings remaster suggested for 1.6.0 (confirm).
- Each part: kickoff → checkbox pitch → base → look → add-ons → finale → cleanup → **sound last; sound locked = part
  LOCKED**, ready to implement. Build in bulk once a section is locked.
- After XP: Rep, Level-up, build leveling, the dungeon recap, then player requests #1 and #2 (plan.md "Moved to **1.5.0**").
- Issues follow `docs/issues.md` (close on release, never "Closes #N" in commits). Keep CurseForge's "Coming next"
  (`docs/curseforge.md`) and the 1.5.0 milestone blurb in step (milestone blurb not checked yet).

## XP Phase 2 so far (2026-12-04): the default XP bar, rounds 1-5 (stopped; see NEXT SESSION)
- The user wants XP effects as an **extension of the WoW UI** (on Blizzard's default XP bar, no own bar, no other
  addons needed). Research (plan.md "Direction"): Forever runs the modern `StatusTrackingBarManager`; the XP bar is
  `container:GetShownBar()` with `isExpBar`, its `StatusBar` child the real bar; nothing protected; never
  SetPoint/SetSize Blizzard's frames (Edit Mode owns them, and can move them); draw on our own frames over it.
- **Temporary test page** `XPBarTest.lua` (settings page "XP bar (test)"; remove before 1.5.0 ships): Find it (saves
  `DopamineLootDB.xpProbe`), Sweep, Drops, Ratchet (hides the game's fill, ours steps), Swell, Segment, Comet, Ring, All.
  After the user tests: read `xpProbe` + their verdicts, then pitch Phase 2 (the pitch so far is in plan.md).
- **Round 1 verdict (the user, 2026-12-04, screenshots):** everything shows but looks janky: the bar on Forever is
  full-width, **blue**, with 20 notches; Sweep awkward, Drops hard to see, Ratchet/Swell an abrupt "takeover" (our
  copy didn't match), Segment like Sweep, Comet "boxed corners" (glows spill past the rounded frame), Ring fits.
  The user asked about rebuilding the bar; picked: **own the fill** (game frame stays, its fill hidden, ours drawn on
  its StatusBar one sublevel up, effects lit from inside with copies of the fill) + a full-rebuild check button.
- **Round 2** (the page's top section) is built. First try: "Own fill" hid the game's fill but ours never showed
  (anchored to the game's fill texture, which has no usable rect); **fixed, untested**: anchored to the StatusBar.
  Then "copied alpha 0" fixed: **round 2 tested 2026-12-04, works** (results + Phase 2 design rules in plan.md "XP bar
  test results"). Full rebuild: no. **Next: Phase 2 pitch for kills + quests within those rules**; 1.4.1 checks still
  untested.
- xp-p2.html: kills' after-chime removed; Quest sound row (Thump / Rising / Dramatic rise); Dings switch.
- The game is on the **DEV files** now (switched 2026-12-04). View mode is **phone** (memory view-mode.md).
- **xp-p3.html round 4** (orbs that fly into the bar; the user wants collectables flying into a UI bar, with impact): round 4 verdict in plan.md: kills only now, round 5 built (A Rain, B Streak, C Crystal toss, D Tether reel; moments "5 at once", "3 pulls"): no verdict, the user stopped the approach; quests parked (A best, Shatter cool, Fountain's trrring liked, Gulp weakest); no ring, no add-ons, Loop off by default. Then rested + level rollover + level-up at the bar end.

## REMIND THE USER: 1.4.1 is built but not tested or released
- **Version 1.4.1** in the .toc (unreleased), pushed. Two fixes, both **not tested in game**:
  - **#3 chained rains** = **B Top up** (locked, "Just B"): a new rain joins the one still going (nothing restarts,
    vanishes or waits; one tally, one ending). `Rain.lua` `TopUp`/`NewBatch`; spec, notes and review fixes in
    `docs/rain-chain.md`; page `docs/mockups/rain-chain.html`. Test with real play (the settings' Test buttons still
    replace a running rain): loot 2-3 money corpses fast; turn in quests back to back, also during the coin merge and
    the pull into the bag; a Rare mid-chain still pops up.
  - **#4 chest loot in the herbs pocket**: `Gather.lua` `Detect()`: an object is an herb node only if every item is an
    herb, an ore node only with ore/stone and the rest trade goods or gems. Test: a chest with an herb (no herb
    moment/pocket); herb and ore nodes still gather (watch for a real node that now gets missed).
- **The game is on the RELEASED copy** (the user's call, 2026-12-03; it was 1.3.1, the user updates it to 1.4.0 in the
  CurseForge app). Testing needs `tools/addon-mode.ps1 dev` (command in CLAUDE.local.md), then `/reload`.
- After testing: release 1.4.1 (`wow-addon-release`; tag only with the user's OK), close #3 and #4.

## Open error (not reproduced)
- 2026-12-03 BugGrabber: `Blizzard_Menu/Menu.lua:999` (secret number, x10) and `:2023` (secret boolean), "tainted by
  'DopamineLoot'", in a menu with a submenu (likely a unit right-click menu). Our only Menu use is `ns.UI.Dropdown`
  (`Settings.lua`, `WowStyle1DropdownTemplate`); theory: our dropdown opened first and tainted the shared menu pool.
  The user couldn't reproduce it. If it returns: a dropdown on our own frames (same signature, style-guide panel).

## Where things stand
- **1.4.0 is the latest release** (2026-12-03): the professions remaster (crafting rings, skill-up scenes, gathering
  moments, the Create All workshop pile, the backpack loot window), all tested in game by the user.
- **Dropped:** the Phase 3 Polish pass for skill-up and gathering (the user: crafting is good; new finales would be
  "too extra and a waste of time").
- Not verified in game: the loot window's night lantern at real night, "Worth from" with auction prices, gold per hour
  easing, a real session with the ledger and New best!; the recipe-color line after a real skill-up; 100+ batches
  sinking the pile; a dungeon (secret loot text?); vendor buys must not pop; gathering with Baganator's bags.

## Later (not scheduled)
- Rank-up celebration (Journeyman/Expert/Artisan); profession-themed piles; the "Picked up" rows rework with the loot
  popups (maybe 1.6.0; round 412 in `loot-window.html` `FEEDK`); goals as their own system; a crate-themed First Aid
  craft ring (ask). Side projects: `docs/side-projects/` (only when asked).

## User preferences (beyond CLAUDE.md and memory)
- Privacy: the only public identity is **Bempis**. Never `--no-verify`. Tag/publish only with the user's OK. Only `/dl`.
- Mockups first, the user picks. Run `wow-design-ideas`, **pitch one-liners** before building; four options, A =
  current; one sub-system at a time; three tabs on mockup pages (Deciding now / Final / Sound & view); view mode **pc**.
- **Bundle steps** (read all, write all, one preflight + commit). Answers concise. The user voice-types: when a phrase
  doesn't parse, ask. The user doesn't like waiting moments in effects (why #3 is Top up, not a queue).

## Gotchas
- Browser pane: a page opened from a file is a snapshot: navigate it again after edits. Clicking buttons via
  `javascript_tool` keeps WebAudio silent (no user gesture): a quiet way to check scenes.
- Lua with backslashes: Write/Edit, never bash. sed on one-line JS: `//` swallows the line; use ’ in JS strings.
  No node or python on this machine. Git Bash `grep -i -f` crashes (lowercase with `tr`).
- LootPack.lua is near 200 main-chunk locals (state goes in tables). Media pipeline: `tools/render-media.ps1`, then
  `renderAll(prefix)` in the pane, then `bash tools/convert-media.sh` (clear `tools/out/` first).
- Forever: no `MouseIsOver`; `SetRotation` only on square textures; models after `Show()`; no AnimationGroups.
- Never delete the AddOns junction with `rm -rf`. Kit: wow-addon-kit 0.9.7 (0.9.6-0.9.7: the XP stall lessons, wow-design-ideas section 12).
- Words: "Leatherworking" sometimes means Skinning; the pile = the Create All tray.

## Open questions
- XP: how to handle XP that comes with loot; calm-when-busy (maybe one addon-wide sound budget).

## Recent history (newest first)
- 2026-12-04 XP Phase 2 rounds 1-5 (xp-p2, xp-p3): no pick; stop point with the 1.4.0 comparison and a restart plan (plan.md).
- 2026-12-03 1.4.1 (unreleased): #3 Top up built + reviewed (8 fixes); #4 chest detection fixed; polish pass dropped.
- 2026-12-03 1.4.0 released: the professions remaster. Game switched to the released copy.
- 2026-11-29/30: gathering Phase 2 done (all four + entrances + several items); loot window remaster started.
- 2026-11-21: first player issues #1, #2 (milestone 1.5.0); Alchemy revisit done. 2026-11-29: Tailoring revisit done.
- 2026-11-15..20: skill-up scenes done for every profession. 2026-11-10 1.3.1. 2026-11-04 1.0.0 on WoW Forever.
- Detail: `docs/skillup.md`, `docs/gathering.md`, `docs/pile.md`, `docs/rain-chain.md`; history in git log.
