# Session state — Dopamine Loot

_Last checkpoint: 2026-12-03 (late night). The game is on the **DEV files**. 1.3.1 is the latest release. **Built and
TESTED OK in game (the user, 2026-12-03), committed**: the open pack polish + red wool mini roll (LootPack.lua), the framed growing
workshop pile (CraftTray.lua), Mining "Blast + cart" (SkillScene.lua), their new media (PackN*, Pile*, SkCart*), plus the
mockups/docs of rounds 411, 428-436 (pile sound +4 dB after the test); the replaced media removed. Next:
commit and release 1.4.0. **The Mining cart ships in 1.4.0** (the user, 2026-12-03; it was planned for 1.4.1)._

## NEXT SESSION: what is left, in the user's order (2026-12-03: "finish the loot window, then the polish/redesign of the maximized window, then the Create All pile, then release, then the mining animations shortly after")

### 1. Loot window: the open (maximized) pack's polish — BUILT 2026-12-03, TEST IN GAME NEXT (1.4.0)
- Designed 2026-12-03 in rounds 411 and 428-431 (`docs/gathering.md`; the build list is "The locked open pack (rounds
  429-431)"). The user's lessons: **no new textures** (grain/canvas rejected; keep the little pack's flat look) and
  **"polish" meant design changes**, not finishes; the structural redesigns (satchel, tool roll, pack frame, tackle
  case, round 428) were not it either.
- Locked: red **wool roll** (spiral ends, stripes) whose straps buckle on the flap; a **long rectangular flap**,
  "Harvest" plain; a **sewn-on label** on the flap with the hanging purse + money and the watch + time (no band);
  **contrast** (darker body, tan pockets), **fewer stitches**, **fuller pockets** with **stud flaps** and corner
  patches. The **little pack's roll** is the same red wool.
- The mockup (`docs/mockups/loot-window.html`) opens on the locked pack; Final tab row "1b. Polish". The 411/428 code
  (`FIN`, `RDS`) stays in the page, off the dock.
- **Next: build it** in `DopamineLoot/LootPack.lua` (wow-mockup-to-addon; new art via `tools/render-media.html` PARTs,
  `renderAll('Pack…')`; LootPack.lua is near 200 main-chunk locals: put new state in tables). Not committed yet: the
  mockup and docs changes of 2026-12-03 (late).
- **Loot window, not yet verified in game:** the night lantern (daytime so far; the "Test night" button exists), the
  coin icons, the worth following "Worth from" (39e1f3e), gold per hour / pace easing over a 5-minute minimum window,
  a real (non-test) gathering session with the ledger and New best!.

### 2. The calmer Create All pile (1.4.0)
- The user, 2026-12-03, after seeing the market stall in game: **"a little too high-key"**. Keep it fun but **smaller
  and less distracting**: it sits under the profession window while you craft and should support crafting, not compete
  with it (`docs/pile.md` "Revisit"). A design round first (pitch one-liners, A = today's stall, page
  `docs/mockups/pile.html`), then rebuild `DopamineLoot/CraftTray.lua`. Remember its rules: under the window, nothing
  flies across the screen, quiet under the craft animations and skill-ups, no characters.
- **Rounds 432-434** (2026-12-03, `docs/pile.md`): the user picked the **workbench corner** (432 D, 224 x 112 at the
  window's bottom right); 433 develops it (framed, growing, cubby wall), 434 tries ledger book, hearth mantel, pegboard.
  **LOCKED (round 435): the framed growing workshop** (`growF`; heights 58 / 100 / 142 px, never taller). Built 2026-12-03 (not yet tested in game). Was next:
  rebuild `CraftTray.lua` from it (build list at the end of `docs/pile.md`).

### 3. Release 1.4.0 (only with the user's OK in chat)
- `wow-addon-release`: CHANGELOG (professions remaster: crafting rings, skill-up scenes, gathering moments, the loot
  window + minimap button + ledger, the Create All stall), version bump, `docs/curseforge.md` "Coming next", close the
  1.4.0 milestone per `docs/issues.md`. Tag/publish only on the user's yes.

### 4. 1.4.1, shortly after: the Mining animations
- **Revisit the Mining skill-up as a mine cart on rails** (the user, 2026-12-02): Sapper's rail cart (round 128 D),
  the cart lurching forward, maybe the dynamite bundle; round 127 E's demolition elements (`docs/skillup.md` "Mining
  revisit note", `docs/plan.md` 1.4.1). Design round first (Mining only).
- **Round 436 is out** (2026-12-03, `docs/mockups/mining-cart.html`, logged at the end of `docs/skillup.md`): A Blast,
  B Lurching cart, C Blast + cart, D Track then the ride. **LOCKED: C. Blast + cart.** Built 2026-12-03 (not yet tested in game; new media: full client restart).
- 1.4.1+: Phase 3 Polish for skill-up and gathering.

### Later (not 1.4.x unless the user says)
- 2b rank-up celebration (Journeyman/Expert/Artisan); profession-themed piles; the "Picked up" rows rework with the loot
  popups (maybe 1.6.0; round 412 starts in `loot-window.html` `FEEDK`); goals as their own system; a crate-themed First
  Aid craft ring (ask); 1.5.0 = leveling (XP, rep, level-up), the dungeon recap, player issues #1 pickpocketing, #2 appearances.

### How to work (the user)
- **Bundle steps**: read all, write all, one preflight + commit for several parts (memory `bundle-steps`).
- Pitch one-liners before building a round; four options; A = current; three tabs on mockup pages; view mode pc.

## Build gotchas (2026-12-01)
- `renderAll(prefix)` in `tools/render-media.html` renders only the sounds/parts starting with prefix; clear
  `tools/out/` of old files first so `convert-media.sh` converts only those. Lua edits with backslashes: use
  Write/Edit, never bash. Loot window art pipeline and Lua limits (LootPack.lua is near 200 main-chunk locals: put new
  state in tables like `L`, `tl`) are in the build notes at the end of `docs/gathering.md`.
- Detail lives in `docs/skillup.md`, `docs/gathering.md`, `docs/pile.md`; history in git log.

## Where things stand
- **1.3.1 is the latest release** (2026-11-10). **The game is on the DEV files** (`tools/addon-mode.ps1`, command in
  CLAUDE.local.md; then `/reload`).
- **1.4.0 = the professions remaster only.** Built and tested in game: the crafting rings (all ten), the skill-up scenes
  (all), the gathering moments (all four), the Create All market stall (to be calmed, above), the loot window
  increments 1-3 (little pack, motions, sounds, tools tested OK; the ledger "looks pretty good and seems to work").
  Leveling and the dungeon recap moved to 1.5.0.

## Earlier: gathering animations (history) (1.4.0 item 4, Phase 2; the user's pick 2026-11-29)
- The user picked gathering over item 3 (the Create All pile) and item 2b (a rank-up celebration); both are still open.
- Scope (plan.md "1.4.0 order" item 4): the node burst, merging +N, climbing notes, the harvest tally (`Gather.lua`
  today). Read their current design in `docs/plan.md` first; Phase 2 = Finalization (new designs inspired by the picks).
- Log rounds in its own file `docs/gathering.md` (a second session works on the pile at the same time). Run
  `wow-design-ideas` before pitching; pitch one-liners, four options, one piece of gathering at a time.
- **Progress (2026-11-29, rounds 315-323, page `docs/mockups/gathering-p2.html`; the old `gathering.html` is Phase 1's
  page, kept):** Herbalism's motion is locked: normal = **P. Pluck** (Pikmin's pluck feel), several herbs = **Root
  chain**, rare = **1+2 Mix, no roots** (failed yanks, the ground heaves, POP + shockwaves + the Fountain throw). The user
  wants **upgrades** (whole moments like the skill-up redesigns), not more bursts in Phase 1's style. Add-ons locked
  (round 320): weight on the POP, row catch, calm pluck. Sound (rounds 321-323): **C. Foley + marimba**, the rare's
  build-up a **ground groan** (no rising pitch: "charging" was disliked). **Herbalism is DONE.** Open: keep the old
  climbing note for herbs? (the page has it off); a quick grow-in for the herb sprout before it's plucked (the user,
  circle back). Mockup pages now use the bottom-dock layout of `gathering-p2.html` (memory `mockup-page-layout`).
- **Mining motion locked (rounds 324-332):** normal = **Stone shell + Cork pop** (sprout-sized, faceted stone; flakes
  knocked off; the ore takes the mined ore's color), rare = **Gaps + Burst, dramatic**, sound **B. Stone foley +
  marimba** (round 333). **Mining is DONE.** Lesson: what shows on screen must be small and believable. The page has a
  Herbalism | Mining | Fishing switch in its dock and levels its sounds once after it draws.
- **Fishing is DONE (rounds 334-345):** catch = **Thrash + little rod** (a ~40 px rod beside the bobber, tugged by
  each thrash, springs back and yanks the fish out; a player setting when built, on by default: it may echo the
  Fishing skill-up's reel), rare = **Bent double + Pulled under** (the herb rare's level: three stages, a still beat,
  payoff at 1.75 s), sound **C. Pop + marimba with bloop tugs** (no marimba on the tugs). The phone layout of the
  page: a 40% dock, the description behind "ⓘ About". Next: Skinning (then merging +N, climbing notes and the
  tally). Details: `docs/gathering.md`.
- **Skinning is DONE (rounds 346-354):** the original knife slash, remastered. Normal: a plain **leather tarp** (the
  user's reference: two-tone, stitched, no frills) **skids in**, then **Combo cuts**; the leather POPs to its row.
  Rare: **Omnislash** (dashing cuts that stay as scars, hit-stop per cut, the screen dims, a drop slash). Sound **B.
  Cuts that bite** (a warm swish + a leather thup, the POP, marimba landings).
- **Entrances DONE (rounds 355-366)**, normal and rare: Herbalism **Push up + Boing** (a Pikmin pop: the mound grows
  and swells, the sprout bursts out on a bendy stem and sways), Mining **Burrow + Hop**, Fishing **Drop + spring** (the
  little rod; the bobber is the game's), Skinning **Skid in**. Rule: an entrance starts off screen or from nothing
  visible, never with the object already there. The herb tugs and rare build became a **soil crumble** (round 360:
  short low knocks read as wood).
- **Several items DONE (rounds 367-375):** each profession its own moment: Herbalism the Root chain, Mining **Sky
  burst** (the stone launches and bursts like a firework, the ores rain out), Fishing **Juggle** with Rod gives (the
  extras hop onto the little rod's tip, which dips and flicks each up), Skinning **Flip toss** (the tarp flips like a
  pancake, the pieces fall out). Lesson: options must differ in story/mechanism, not props or starting points (the
  user called three rounds "too similar").
- **The mockup page** shows three tabs only: Deciding now / Final / Sound & view (the user found the old page
  "extremely messy"); the rule is in kit 0.9.5 (wow-design-rounds) and memory `mockup-page-layout`.
- **Gathering Phase 2 animations DONE (all four)**, committed (86efaaa, 2026-11-30). The page opens on Final (every
  locked gather: One / Several / Rare / Rare + several; the Little rod setting).
- **Loot window remaster STARTED (2026-11-30, round 376, `docs/mockups/loot-window.html`, log in `docs/gathering.md`):** round 376 rejected (too big; the strip became the minimized window, the skyline the session recap); round 377 rejected (variations, not remasters). Order agreed: 0 content (LOCKED: worth auction+vendor via Auctionator/TSM, gold/h + bests, highlights, goals), 1 look, 2 icons, 3 gains, 4 window motion, 5 recap, 6 sound, 7 settings; Picked up after. Round 378 (step 1, the look): favorites Lantern sign + the tray's coin stacks. Round 379: Lantern v2 vs Tray v2; the user asked for a caravan theme first. Round 380 (caravan) not it; round 381 (wagon) set aside: the user restarted from scratch. Round 382: five new windows; the user picked the **Backpack** (bedroll, flap, stitched pockets, tools on the sides). Round 383 polish: still too busy. Round 384: only the now (items, money, time; the rest to the recap), max 3 pockets (2 gathering + fishing). Round 385: rod lashed (kept), redesigned pick/sickle/knife in three spots (bedroll straps, flap loops, angled + sheath), water pouch, night lantern, profession toggles in the dock. Round 386 themes: all too "chibi", no sickle fit. Round 387: real proportions in four drawing STYLES (Outlined, Painted, Etched, Silhouette); Herbalism = herb bundle, trowel or shears (no sickle). Round 388: placement LOCKED (tools head-down on the right half behind the bag, rod lashed left, lantern bottom-right at night); water pouch removed; Herbalism = trowel. Round 389: four tool designs in Painted; the user LOCKED **Classic** (curved pick, leaf trowel, upswept skinner, cork rod + reel, cage lantern). Round 390: the minimized pack, three designs (Rolled bedroll, Belt of pouches, Little pack + one line), then 3b (+ colored totals) and 3c (+ the shoulder strap with pocket tags, purse, watch); the user LOCKED **3c**. Step 1 (the look) DONE. Round 391 (step 2, buttons): stamped leather tabs, brass rivets, metal pins (the user's add), pack objects; the user picked metal pins. Round 392: pins reworked (raised silver symbols, muted enamel, pinned into the leather with a wobble): better, needs more. Round 393: four pin designs (cut-out symbols, cloisonné set, name plates, pewter + gem). Round 394: 392's shapes in pewter with cast symbols, the recap a bar chart: too shiny; the user keeps pewter + gem with the bar chart. Round 395: the icons carved in: LOCKED. Step 2 DONE. Round 396 (step 3, gains): **Pocket catch LOCKED** (the pocket flap catches the item, the total rolls up); Round 397: **Held-open flap LOCKED** (open while several of a pocket's items fly in; snaps shut, total rolls up). Round 398: the ×N stack count is DROPPED (no options liked). Goals are MOVED OUT of the loot window (the user, 2026-12-01: their own system later). Round 399: minimized gains LOCKED (tag catch + swing + purse coin). **Step 3 DONE**; Round 400 (step 4, window motion): minimize/open **Flap and buckle LOCKED**; Round 402: appear/close, Unbuckle variants (pockets pop out, drop + unbuckle, burst open); waiting on the pick. Round 403: items hold in the air while the pack moves; session rule (5 gathers / 10 min, Picked up rows before that); a minimap button (right-click show/hide, shift-right-click end session, left = settings), all in plan.md 1.4.0 item 5. Rounds 401-404 appear ideas not it; round 405 from scratch (minimap, bags, filled up); round 406 **LOCKED**: open/close = the little pack hops out of the minimap button and turns into the full pack. **Step 4 DONE**; Round 407-408 (step 5, the recap): **Field ledger LOCKED** (the pack tucks away while it is open; numbers wait 10 min; finds + an inked skyline on the right page). Round 409 (step 6, sound): quiet catches (no sound per catch; foley for minimize/open, open/close, the ledger; marimba for New best!/End session); v2 softer (same character, not it); v3 air + felt too out of the way (no air sounds: memory no-air-sounds); round 410 **Leather + wood LOCKED** (tuned leather/wood taps, short low motifs; catches silent). **Step 6 DONE**. Step 7 (settings): the list is noted in plan.md for the build (no mockup). The Picked up rows moved out (loot popups module; a later revisit, perhaps 1.6.0). **The loot window design is DONE**; next: the rest of 1.4.0 (open: the Create All pile, a rank-up celebration, the minimap button look, then building).
- **Earlier stop point: remaster the harvest window entirely** (the user's plan; no picture of it
  yet, so pitch four whole, clearly different redesigns after `wow-design-ideas`, not reskins). Agreed order:
  1. **The window as a whole** (it holds this session's haul by profession with counts, the pace "37 in 12 min ·
     ~185/h", what the haul sells for (game coins, style guide), lingers longer when farming, steps away in a fight,
     movable, quiet enough for hours on screen). Today's version: `Gather.lua` header + `docs/plan.md`.
  2. **Then merging +N and the gold ×N stack badge**, designed for the picked window (+N: gathers within 1.5 s add up
     on one label; ×N: a full stack stamps a badge with a shine). Re-check every gather's landing (the row catch) here.
  3. **Then the climbing notes** (a note climbing a step per gather in a run, reset after 8 s; off on the page now);
     decide whether to keep them at all, since every gather has its own sound now.
  Put the window's options in Deciding now on `gathering-p2.html` (the locked gathers in Final land in them), or a new
  page from its shell; three tabs only. Log rounds in `docs/gathering.md` from round 376.
- Also open: the design-ideas skill could take the Tailoring revisit's lessons (end of `docs/skillup.md`); a
  crate-themed First Aid craft ring (the user doesn't like the splint ring; ask).

## 1.5.0 = leveling (XP, rep, level-up) + the dungeon recap + player requests (leveling and the recap moved here 2026-11-30)
- plan.md roadmap row "1.5" (gather more first, then pick the set): pickpocketing gains (GitHub #1) and collected
  appearances as **its own module**, not another popup (#2); the dice roll is there too. Issues follow `docs/issues.md`
  (labels `planned`/`player-request`, milestones 1.4.0 and 1.5.0, close on release, never "Closes #N" in commits). Keep
  CurseForge's "Coming next" (`docs/curseforge.md`) and the milestone blurbs in step.
- Side projects (not 1.4.0, don't read unless asked): `docs/side-projects/` (murloc/: the murloc + peon companion).

## Not yet verified in game
- The recipe-color line after a real crafting skill-up; big batches (100+) sinking the pile; `/dl` in combat; a
  dungeon (secret loot text?); vendor buys must not pop; gathering with Baganator's bags.

## User preferences (beyond CLAUDE.md and memory, which hold the design rules)
- Privacy first: the only public identity is **Bempis**. Never `--no-verify` unless the user says so. Tag or publish
  only with the user's OK in chat. Only `/dl`; everything is a control on a settings page.
- Mockups first, the user picks. **Pitch one-liners before building** a new direction; keep the current pick as A.
  **One profession at a time.** Show pages with the `/view` skill (view mode is **pc** now: the browser pane).
  Answers concise. The user voice-types: when a phrase doesn't parse, ask instead of guessing.

## Gotchas
- Mockup checks in the browser pane: never leave a tab with `requestAnimationFrame` stubbed (stills freeze the page; the
  user saw "animations aren't playing"): close the tab and `preview_start` it again after every check or edit. Stills:
  `goTo` steps the clock, `shot` redraws zoomed, then `zoom` the region. Check for parse errors by injecting the script.
- In `alchemy.html` options share `drawH`; an earlier round's effect block can leak into a new mode: gate each block by
  its mode (`B3S`, `REAL`, `SW`), and check particle counts by shape when something looks off.
- sed on one-line JS: a `//` comment swallows the rest of the line (use `/* */`). Bash collapses `\\`: write Lua with
  Write/Edit. sed: an unescaped apostrophe in a JS string breaks a page (use ’). No node or python here.
- Privacy scans: Git Bash `grep -i` and `grep -F -i -f` crash: lowercase with `tr`, check patterns one at a time with `grep -F`.
- Media pipeline: `tools/render-media.ps1` (serves `tools/render-media.html` on :8765), `await renderAll()` in the
  pane, then `bash tools/convert-media.sh`.
- Forever: no `MouseIsOver`; `SetRotation` only on square textures; models after `Show()`; no AnimationGroups.
- Never delete a junction with `rm -rf`. Kit: **wow-addon-kit 0.9.4** (2026-11-21, pushed, installed at user and project
  scope; source `C:\dev\wow-addons\wow-addon-kit`, reinstall with the CLI's `plugin marketplace update bempis` then
  `plugin update wow-addon-kit@bempis --scope user|project`). New skill changes take effect after a restart.
- Words: "Leatherworking" sometimes means Skinning; the pile = the Create All tray.

## Open questions / waiting on the user
- XP: with-loot handling; Calm-when-busy (maybe one addon-wide sound budget).
- Paste `docs/curseforge.md` into CurseForge; update the release copy to 1.3.1 in the app.

## Recent history (newest first)
- 2026-11-29: Tailoring revisit DONE (rounds 285-314, `tailoring.html`): knitting replaces the clothesline.
- 2026-11-21: Alchemy revisit DONE (rounds 265-284, `alchemy.html`): the potion cabinet replaces the bench; lessons in
  `docs/skillup.md` and kit 0.9.4 `wow-design-ideas` section 11 (pushed, installed).
- 2026-11-21: first player issues: #1 pickpocketing, #2 appearances (both milestone 1.5.0); the issue process
  (`docs/issues.md`), milestone blurbs and CurseForge "Coming next" set up with the user.
- 2026-11-20: First Aid DONE (rounds 239-264): supply crates across the bar on one wagon, a blast-off finale, foley + a ping.
- 2026-11-20: Enchanting DONE (rounds 184-238): the runeblade with three rotating elements.
- 2026-11-19: Cooking DONE (rounds 167-183): the angled board cleaver; Engineering DONE (rounds 124-166).
- 2026-11-18: Tailoring DONE (rounds 118-123: the clothesline). 2026-11-17: Alchemy DONE (rounds 98-117: the bench).
- 2026-11-16: skill-ups split out (`docs/skillup.md`, `docs/skillup-rounds.md`).
- 2026-11-15: gatherers and Blacksmithing DONE. 2026-11-10 1.3.1. 2026-11-04 1.0.0 on WoW Forever.
