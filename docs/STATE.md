# Session state — Dopamine Loot

_Last checkpoint: 2026-12-12, **1b quests design done** (1a XP on kills built and tested 2026-12-08). Read this first
(`session-resume`), then CLAUDE.md and **`docs/leveling.md`** (the 1.5.0 workstream file; "1b base LOCKED" is the latest)._

## CURRENT: 1b XP on quests, design DONE 2026-12-12 (Blast, then implode + Trrring, Tick pulses, Notch chain; Whum build; big/huge = Chain blasts; back to back = feed, then short repeats; flip rule for all XP)
- Page `docs/mockups/xp-quests-r17.html` (scene impl2, defaults = the lock); recipe in leveling.md "1b base LOCKED".
  Sound LOCKED 2026-12-12 (Whum build); big (10%+) / huge (25%+) = Chain blasts, plain; back to back = feed the gulp, then short repeats (all LOCKED). Still open: a quest that levels you. After 1e (10%
  gains), circle back: compare the quest tick run with the 10% Notch run and split what each owns.
- View mode is **phone** (2026-12-11); open pages from the "mockups" preview server (port 8765), not file:// (the pane
  serves a frozen data: copy that never updates on reload).

## EARLIER: 1b XP on quests (design) started with the kit skill `wow-design-kickoff`
- The user's call (2026-12-08): the kill build answered the "does it work" question; move on to the next 1.5.0 section.
  1b quests per the parts table in leveling.md (one turn-in; turn-ins back to back; a quest that levels you; ask: the
  kill idea's bigger payoff, or its own?). Liked ideas kept: quests A Comet + impact, I Shatter, H Orb fountain's
  "trrring", the Rising sound. Build quests on `XPBar.lua` (it already owns the fill, eases, rolls over, has palettes,
  pooled drawing, claims, sparks and the test sim); a quest gain arrives today as a plain slide (no kill line claims it).
- Leave alone for now (the user, 2026-12-08): **layering** (whether action bars cover some effects). The addon saves
  `DopamineLootDB.xpFillDiag.strata` on each take-over if it comes back.

## DONE: 1a XP on kills, built and tested in game (2026-12-07/08), commits 5811200 + the stop point
- `XPBar.lua` (shared module) + `XPKill.lua` (effect, grouping, sounds, "XP bar" page: Test colors + 5 tests), first-page
  switch "XP bar effects" (`noXP`), 114 `Media/XP*.ogg` + `XPTail.tga`. Rules the user picked: 0.25 s group wait extended
  per kill, cap 0.6 s; volley at 2+; one at a time; party kills count; plain level rollover; nothing without an XP bar;
  rested counted plainly. Details, deliberate differences, test notes: leveling.md "1a build".
- **In-game verdict (the user, 2026-12-08)**: "pretty dang good", "impressed with the animations and the way it works".
  Fixed after test 1: our fill's art (now sliced from the game's own texcoords: looked identical after), tests ease back
  to the real XP, purple palette when not rested.
- **Not yet seen in game**: the purple palette on a real non-rested kill (screens looked right), the "Not rested" test
  look (fixed 2026-12-08 after "test colors didn't change anything": the test handed the fill back before its first kill; the purple fill is `UI-HUD-ExperienceBar-Fill-Experience`, confirmed), a real AoE volley, a real
  level-up, a quest turn-in's plain slide. Unanswered: session glow / "+XP x5" counter (left out).
- Lessons for the remaining XP parts: build on XPBar.lua; copy the game's own texcoords for any copy of its art; tests
  run on pretend XP and must ease back; take colors from `XPBar.Pal()` (rested blue / normal purple).

## Notes from the 1a design (still useful for 1b)
- **1a XP on kills is LOCKED** on `docs/mockups/xp-kills-p2.html` (defaults = the lock): D Shooting star + Pull =
  volley + Fill surge (Scorch off), Front inhale pull-in, Landing star glint, Rim flare, multi-kill rules (big star
  only, grows with kills, one at a time with a 0.18 s ease-out), sound Absorb + 2nd blip on pulls, Darker on repeat,
  Lower and smaller. Full recipe in leveling.md ("1a XP on kills LOCKED"). Build in bulk later with the rest of XP.
- Next part: start with the kit skill `wow-design-kickoff`, then checkbox pitches. Ideas the user liked for bigger
  moments (polish later): quests A Comet + impact, I Shatter, H Orb fountain's "trrring", the Rising sound; 10%
  crossings: Notch run; level-up: Ascension + a Cinematic every 10th level. The kill effect's 10% ring in the mockup
  is a placeholder.
- What worked this session (2026-12-07): copy a real action's motion and judge filmstrips (zoomed crops of the bar),
  checkbox pitches of whole ideas, then refinements as switches; soft-light helpers (gradient strokes, round caps,
  fades before the bar's rounded ends) fixed the "square leftovers / hard lines" the user saw. Sound took 8 sub-rounds:
  the user wants short, gentle, with impact, a "collect" feel, no ring, no clear repeated pitch, quiet, darker on repeat.
- `mockup-critic` isn't loaded as an agent type in these sessions: run it as a general-purpose agent with the kit's
  `agents/mockup-critic.md` prompt and image paths (worked well).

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
