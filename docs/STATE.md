# Session state — Dopamine Loot

_Last checkpoint: 2026-12-03 (evening): **Loot window increment 3 BUILT, NOT tested in game: the field ledger (chart pin, numbers after 10 min, best per character, finds, inked skyline, End session, Reset your best); the old harvest tally removed from Gather.lua (notes at the end of docs/gathering.md). Next: the user tests it (full restart: new art), then the open pack's polish rounds.** Earlier: **Loot window increment 2 BUILT (d2202ee, pushed), the little pack + strap and its peek TESTED OK in game after fixes (68bc732; the user: "working good and so is the hover"); the motions, sounds, tools and lantern not confirmed yet: the little pack + strap, the motions + sounds, the tools and night lantern (notes at the end of docs/gathering.md). Order now (the user): finish the loot window (increment 3 the ledger next), then the open pack's polish rounds, the calmer Create All pile, release 1.4.0, then Mining (1.4.1).** Earlier 2026-12-03: **All seven crafting skill-up scenes built and TESTED in game OK (the user: "all pretty good right off the bat"; Engineering start made consistent, "Five in a row" test removed, end of docs/skillup.md): Leatherworking, Alchemy, Tailoring, Engineering, Cooking, Enchanting, First Aid (ef2a10a; pushed; build notes at the end of docs/skillup.md); next: reviewer pass fixes, then the in-game test (full restart: new media). Later revisits: the loot window's open look at the Mining revisit (docs/gathering.md); the Create All pile is too high-key in game, make it calmer (docs/pile.md).** 2026-12-02 (later): Leatherworking..Cooking built. Earlier 2026-12-02: **Skill-up scenes: Mining, Herbalism, Fishing, Skinning, Blacksmithing tested OK in game (2026-12-02; lessons at the end of docs/skillup.md); 7 crafting scenes to go, building now (list at the end of docs/skillup.md).** **Skinning tested in game OK (the user, 2026-12-02: every test and a real skin, "looks great").** **The crafting Ring for Alchemy is tested OK in game (the user, 2026-12-02, after two fixes: "looks pretty good"; a Create All of 5 and of 3).** The rings are smooth textures (`CR*.tga`); the filling parts are two half rings (`CR*H.tga`) turned inside two clip frames (the cooldown swipe draws nothing on Forever). **STOP POINT (2026-12-02, weekly budget): rings BUILT, not tested in game: Leatherworking, Tailoring, Engineering, Cooking, Enchanting** (one commit each, pushed; a "Every crafting ring → Show all" test on the Professions page; single ones via "Crafting to test" + Test craft). **All ten rings are built and tested in game OK** (the user, 2026-12-02, Show all: "everything was looking pretty good"; a real disenchant/smelt not yet seen; notes at the end of `docs/skillup.md`). The user tested the five OK (2026-12-02); actions now play at a fixed speed on any cast time (rule in `docs/skillup.md`; the user: "looks good", 2026-12-02). Skill-up scenes started: **Mining built (SkillScene.lua) as the proof of concept, NOT yet tested in game**; the rest follow once it is OK; the Mining cart revisit waits for 1.4.1; **the loot window increment 1 built (LootPack.lua, NOT tested in game)**, increments 2-3 listed at the end of docs/gathering.md (notes at the end of `docs/skillup.md`). Ring: `CraftRing.lua`, notes at the end of `docs/skillup.md`.; 2026-12-01: **1.4.0 step 6 (the build) STARTED.** Build order picked by the user: the Create All pile
first. **The pile is BUILT** (f2a5c3f, pushed): `CraftTray.lua` is the market stall, sounds `Media/Pile*.ogg` rendered
with `renderAll('Pile')`, build notes and deliberate differences at the end of `docs/pile.md`. **Tested in game
and OK** (the user, 2026-12-01: the test and a real Create All of 2; a batch ending after its 1st item was fixed in
4137b20: Forever says 0 left before the last cast, so Craft.lua waits the full gap while the batch expects more). The
game is on the DEV files. **Gathering moments: one profession per increment (the user). Herbalism BUILT and
tested OK in game** (the user: "much better", after the fixes) (`GatherHerb.lua`, sounds `Herb*.ogg` via `renderAll('Herb')` through the page's compressor,
`Leaf.tga`; build notes at the end of `docs/gathering.md`; climbing notes removed). First test: a hole left on screen (fixed),
sounds 12 dB louder, the rare 14 dB more (user asks); the pile sounds +9 dB too ("pretty quiet"). **Mining BUILT and tested in game, no errors (the user, 2026-12-01)** (`GatherOre.lua` on the new shared runner `GatherDraw.lua`, sounds `Ore*.ogg` peaking -1.4..-2.7 dB, sprites `Mine*.tga`; notes at the end of `docs/gathering.md`). **Fishing BUILT and tested in game, no errors (the user, 2026-12-02: tests and a real catch, "reads pretty good")** (`GatherFish.lua`, sounds `Fish*.ogg` -1.0..-3.1 dB, `FishColumn.tga`; notes at the end of `docs/gathering.md`). **Skinning BUILT 2026-12-02, NOT yet tested in game** (`GatherSkin.lua`, sounds `Skin*.ogg` -2.2..-3.6 dB, `SkinTarp*.tga`; the old skin burst and its skinRare setting removed, so every profession runs its moment; notes at the end of `docs/gathering.md`). Next: the user tests Skinning (full restart: new file), then the crafting Ring + skill-up gains; every new sound checked with volumedetect (main ~-3 dB).
Remaining pieces after gathering: the crafting Ring (cast bar) + each profession's skill-up gains (`craft-compare.html`,
`docs/skillup.md`, `alchemy.html`, `tailoring.html`); the loot window + minimap button (`loot-window.html`, plan.md
item 5; it brings the herb row catch)._

## Build gotchas (2026-12-01)
- `renderAll(prefix)` in `tools/render-media.html` renders only the sounds starting with prefix (no art); clear
  `tools/out/` first so `convert-media.sh` converts only those. Lua edits with backslashes: use Write/Edit, never bash.
Kept short on purpose (the start-up hook loads it into every session): status, the current focus and pointers. Detail
lives in `docs/skillup.md`, `docs/gathering.md`; history in git log._

## Now: the Create All pile (1.4.0 item 3) design is DONE
- **FINAL summary in `docs/pile.md`** ("FINAL", rounds 413-427), page `docs/mockups/pile.html` (opens on the final stall;
  a stand-in of Forever's profession window from the user's screenshots). The market stall under the window: items drop
  out of the window's edge onto a profession-coloured awning, bounce, tumble onto a two-tier counter; full spots become
  corked glass jars; a chalk signpost count; the awning unrolls on open, the lantern lights/snuffs; the combined ending
  (belly, hold, snap → ripple + hop wave, close); wooden-market sound. It replaces `CraftTray.lua`'s H3 Tumble in the build.
- Rules learned (in `docs/pile.md`): the pile stays **under the window** and feels part of it; **nothing flies across
  the screen**; fun small interactions; quiet under the craft animations and skill-ups; no characters (memory
  `no-characters`). Rejected rounds' pages were never committed (scratch copies only); their logs are in `docs/pile.md`.
- Next (the user, 2026-12-01): **2b pushed off**; the leftovers: the climbing notes DROPPED (remove GatherNote* in the build; the sprout grow-in was covered by the entrances) (the minimap button is the addon's own icon, settled earlier); **no design leftovers**: next then 6 the build, 7 release.

## Where things stand
- **1.3.1 is the latest release** (2026-11-10). **The game is on the RELEASED copy**: switch to dev before testing new
  work (`tools/addon-mode.ps1`, command in CLAUDE.local.md; then `/reload`). Everything is committed and pushed at each stop point.
- **1.4.0 = the professions remaster only** (the user, 2026-11-30: after a break, release something; it's big enough).
  Design only so far. Order (plan.md "1.4.0 order"): 1 crafting API checks (done), 2 skill-up gains (done; 2b a
  rank-up celebration open), 3 the Create All pile (design done, 2026-12-01), 4 gathering (done), 5 the loot window (design done,
  2026-12-01), 6 build the professions, 7 release. **Leveling (XP, rep, level-up) and the dungeon recap moved to 1.5.0.**
  Crafting redesign: design DONE (`docs/mockups/craft-compare.html`).
- **Skill-up gains:** every profession is designed. **Alchemy revisit DONE** (2026-11-21, rounds 265-284,
  `docs/mockups/alchemy.html`, opens on the locked whole): the potion cabinet (open glass doors that react, Ripple hop +
  Glass glint; finale: the bottles shake violently, the doors slam, a Rolling cascade of shockwaves bursts each potion and
  blows the doors off; sound skill-up D4, finale A). Its full entry and lessons are at the end of `docs/skillup.md`.
- **Tailoring revisit DONE** (2026-11-29, rounds 285-314, `docs/mockups/tailoring.html`, opens on the locked design):
  knitting on a framed track with lit markers, the clacking pair making real stitches, a chunky two-tone yarn ball; skill-up
  sound B5 + marimba; finale G (a quick cast off, the scarf slides into the recipe) + frame light run, garment reveal,
  markers reset; finale sound foley + marimba. Full entry and lessons at the end of `docs/skillup.md`.

## Session 1: gathering animations (1.4.0 item 4, Phase 2; the user's pick 2026-11-29)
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
