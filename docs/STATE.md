# Session state — Dopamine Loot

_Last checkpoint: 2026-11-21 (player requests: 1.5 roadmap row, GitHub issue process, "Coming next" on CurseForge; the Alchemy revisit continues). Kept short on purpose (the start-up hook loads it into every session): status, the current
focus and pointers. Detail lives in the workstream file named below; history in git log._

## Where things stand
- **1.3.1 is the latest release** (2026-11-10). **The game is on the RELEASED copy**: switch to dev before testing new
  work (`tools/addon-mode.ps1`, command in CLAUDE.local.md; then `/reload`).
- **1.4.0 = the professions redesign + leveling (+ the dungeon recap if the budget allows).** Design only so far. The
  to-do order is plan.md "1.4.0 order" (unchanged): 1 crafting API checks (done), **2 skill-up gains (now)**, 3 the
  Create All pile, 4 gathering, 5 the loot window, 6 build the professions; 7-10 XP, rep, level-up, build; 11 dungeon
  recap; 12 release. Crafting redesign: design DONE (`docs/mockups/craft-compare.html`).
- **Current focus: the Tailoring revisit.** **Alchemy revisit DONE** (2026-11-21, rounds 265-284, page `docs/mockups/alchemy.html`): the potion cabinet (open reacting doors, Ripple hop + Glass glint, the shaking-bottles Rolling cascade blow-out, sound D4 + A); its entry and lessons are at the end of `docs/skillup.md`. Then 1.4.0 item 3 (the Create All pile). **First Aid DONE** (2026-11-20, rounds 239-264, page
  `docs/mockups/firstaid.html`): an iron-bound supply wagon with a green pennant; crafted bandages drop into crates across
  the bar (up to 8 in one row, more in two rows), which are sealed (the lid slams, a stamp rises from behind and prints a
  green plus on the front); add-ons (crate rock, a straw burst, a ribbon tail, nail pops, a shine sweep, crates jump);
  finale Roll out (a burnout, a squat, a blast-off wheelie); sound = foley + Wood ping, finale gravel crackle + Crate jolt + rattle.
  Lessons (theme over polish, one setting, exaggerated finales, foley + a reward ping) are at the end of `docs/skillup.md`.
  **Enchanting DONE** (rounds 184-238, `docs/mockups/enchant.html`). The user views on the phone (`/view`). Don't read
  plan.md or `docs/skillup-rounds.md` unless an old round's detail is needed. Done: all eleven professions plus First Aid.
  Next: revisit Alchemy, then Tailoring (one at a time; the user, 2026-11-19); maybe a crate-themed First Aid craft ring (the user
  doesn't like the splint ring; ask); then 1.4.0 item 3 (the Create All pile).
  **Before any design pitch, use the kit skill `wow-design-ideas`** (updated after Cooking, see Gotchas).
- **1.5.0 = player requests** (plan.md roadmap row "1.5"; gather more first, then pick the set): pickpocketing gains
  (GitHub #1) and collected appearances as **its own module**, not another popup (#2); the dice roll is there too.
  Issues follow `docs/issues.md` (labels `planned`/`player-request`, milestones 1.4.0 and 1.5.0, close on release, never
  "Closes #N" in commits). Keep CurseForge's "Coming next" (`docs/curseforge.md`) and the milestone blurbs in step.
- Side projects (not 1.4.0, don't read unless asked): `docs/side-projects/` (murloc/: the murloc + peon companion).

## Not yet verified in game
- The recipe-color line after a real crafting skill-up; big batches (100+) sinking the pile; `/dl` in combat; a
  dungeon (secret loot text?); vendor buys must not pop; gathering with Baganator's bags.

## User preferences (beyond CLAUDE.md and memory, which hold the design rules)
- Privacy first: the only public identity is **Bempis**. Never `--no-verify` unless the user says so. Tag or publish
  only with the user's OK in chat. Only `/dl`; everything is a control on a settings page.
- Mockups first, the user picks. **Pitch one-liners before building** a new direction; keep the current pick as A.
  **One profession at a time.** Show pages with the `/view` skill. Answers concise.

## Gotchas
- Media pipeline: `tools/render-media.ps1` (serves `tools/render-media.html` on :8765), `await renderAll()` in the
  pane, then `bash tools/convert-media.sh`.
- Bash collapses `\\`: write Lua with Write/Edit. `grep -F -i -f` on the privacy file crashes Git Bash's grep: check
  patterns one at a time. sed: an unescaped apostrophe in a JS string breaks a page (use ’). No node or python here.
- Forever: no `MouseIsOver`; `SetRotation` only on square textures; models after `Show()`; no AnimationGroups.
- Never delete a junction with `rm -rf`. Kit: **wow-addon-kit 0.9.3** (2026-11-20, pushed, installed at user and project
  scope): `wow-design-ideas` has the Cooking (3b, 8), Enchanting (6, 9) and **First Aid (new failure rows, section 10)** lessons;
  `wow-design-rounds` gained checking notes (the browser pane's local-page snapshot: close the tab and reopen after edits;
  stills via a frozen loop + `goTo`; append and redefine per round). New skill changes take effect after a restart.
- Mockup pages per profession now: `enchant.html`, `firstaid.html` (each pruned from the shared harness). `skillup-p2.html`
  is near its 524,288-byte cap; for the Alchemy revisit, start a page of its own the same way.
- Git Bash `grep -i` crashes here: for privacy scans, lowercase with `tr` and use `grep -F` without `-i`.
- Words: "Leatherworking" sometimes means Skinning; the pile = the Create All tray.
- Crafting compare page: profession buttons 1-10; mute only the run (`play(); S.mute = true`); no `shadowBlur` inside
  rotated transforms (perf).

## Open questions / waiting on the user
- XP: with-loot handling; Calm-when-busy (maybe one addon-wide sound budget).
- Paste `docs/curseforge.md` into CurseForge; update the release copy to 1.3.1 in the app.

## Recent history (newest first)
- 2026-11-21: Alchemy revisit DONE (rounds 265-284, `alchemy.html`, a page of its own): the potion cabinet replaces the bench; lessons
  (read old rounds before pitching; glow on many small things reads as mist; crisp cascading shockwaves; a reward note as a small
  arpeggio inside the sound) at the end of `docs/skillup.md` and in the kit skill `wow-design-ideas` section 11 (kit 0.9.4, committed, not pushed or installed yet).
- 2026-11-21: first player issues: #1 pickpocketing (EkkyBC), #2 appearances (from sarifynna's CurseForge comment); both
  on milestone 1.5.0. The issue process (`docs/issues.md`), milestone blurbs and CurseForge "Coming next" set up with the user.
- 2026-11-20: First Aid skill-up DONE (rounds 239-264, 26 rounds): wraps and wounds never landed; the user's own concept (supply
  crates across the bar) did, then cohesion through one setting (the wagon), an exaggerated blast-off finale, foley + a Wood ping.
- 2026-11-20: Enchanting skill-up DONE (rounds 184-238, 55 rounds): the runeblade with three rotating elements,
  each with its own ring, add-ons, finale and sound; sound lessons: a tone leads, the finale lands as an impact, no long roars.
- 2026-11-19: Cooking skill-up DONE (rounds 167-183, 17 rounds; the user's most successful session): the angled
  board cleaver (Carrot, Cucumber, Sausage, rotating after a finale), elbow-arc chop with hit-stop and a flipping slice; slice
  ripple + still shaker, apex shing, board shockwave + chunk spray; finale slam, slash, mince, flip, stuck, the mince into a
  bowl into the recipe; sound v3 warm (two a skill-up, six in the finale).
- 2026-11-19: Engineering skill-up DONE (rounds 124-166: the Revolver drum gear train in a blueprint housing, inked
  steps on long gaps; finale Overheat and blow-out + warning beacon + victory fountain; sound
  Electric, refined: 3 soft events a skill-up, a quiet beating-chord unlock). Took 43 rounds; the lessons are in the
  new kit skill `wow-design-ideas`.
- 2026-11-18: Tailoring skill-up DONE (rounds 118-123: a clothesline in bar mode X, line dips; finale gust and fold;
  sound Wooden pegs). Brainstorm → base → finales for the two favorites → add-ons → sound took 6 rounds.
- 2026-11-17: Alchemy skill-up DONE (rounds 98-117: a bench of bottles in bar mode X, neighbor clink; finale fizz,
  pop, spray + rain back; sound Bubbly). New: barModule mode X (the bar is an object), a gap switch (5/15/50) on the page;
  the 1.4.0 list gained 2b, a rank-up celebration.
- 2026-11-16: skill-ups split out (`docs/skillup.md`, `docs/skillup-rounds.md`; plan.md no longer holds the rounds);
  STATE.md cut to this; the murloc moved to `docs/side-projects/`.
- 2026-11-15: skill-up gatherers and Blacksmithing DONE (rounds 15-82). 2026-11-14: crafting Phase 3 Polish done.
- 2026-11-10 1.3.1. 2026-11-04 1.0.0 on WoW Forever.
