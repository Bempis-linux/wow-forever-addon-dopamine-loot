# Session state — Dopamine Loot

- **Loot rain remaster (1.8.0)**: mockups. Picked: Magnet (Round field), Slingshot (Three hits), the biting bag (Snapper and Mimic). Mail Sort is a keeper too. Shadow Grab and Swallowed were dropped (2027-01-01). Finales Fireworks, Reel In and Checkout are locked too (rain-finales-r2.html). The calm ones Glide and Glimmer are both kept (rain-calm-r1.html), so the nine finales are complete; their polish waits for the falling-loot work (thread "Give falling loot real weight"). Full polish and sounds once the ideas are locked. Read docs/loot-rain.md. No addon code changed. Retro pickups: Loot Vacuum is kept, Combo Counter dropped, Little Helpers is kept as number 32 in PS1 mode, its slower 2D version for the normal mode (number 37) waits for a verdict. Polish pass: Mail Sort, Snapper, Mimic, Magnet (new pick-up lines), Checkout, Reel In, Fireworks, Special Delivery, Vending Machine, Glide and Glimmer are locked as polished. Glide's sounds are locked; sound round two (Slingshot, Vending Machine, Mimic) waits for a verdict; the rest get sounds after it. Retro pickups are on the shared compare page: docs/loot-rain.md, "Retro pickups".

_Last checkpoint: 2026-12-31. 1.6.1 released (tag v1.6.1, on 1.6.0 plus the level-up fix only: main also holds #5, which
ships with 1.7.0); 1.7.0 under way (#5 done; plan docs/release-1.7.md). Read this first, then
CLAUDE.md. Kit plugin 0.11.0. Older STATE detail: leveling.md "STATE.md archive" sections._

## NOW: 1.7.0 = player requests, bugs and additions (user, 2026-12-21)
- **The plan: `docs/release-1.7.md`** (order, sub-sections per part, the probe results). Order: #5 done; next the
  **popup remaster designed together with #2 collected appearances** (popup kickoff first, then the appearance moment
  as its follow-on, its own module); then #1 pickpocketing (can't be tested in game yet: no rogue). After 1.7.0 the
  other pre-1.4.0 parts get remastered (rain, bag, Picked up rows, settings).
- **Done 2026-12-21: #5** "XP effects at their own spot" (setting xpOwnSpot, sliders xpOwnW/xpOwnH, Move frames key
  xpfx; the game's bar left alone, our fill invisible there). Tested in game by the user.
- **Transmog API on Forever: all there** (probe 2026-12-21, plan section 0). The DL Probe dev addon sits in
  `AddOns\DLProbe` (not in the repo): delete it after 1.7.0.
- Each design part starts with `wow-design-kickoff` (and the mockup contract below); small fixes and options go
  straight to code. A request done in dev: commit "for #N"; close only when the release ships (docs/issues.md).
- Reputation and the dungeon recap come after the remaster. The tenth-level moment was dropped (history in leveling.md).
- Small open item from 1.6.0: the Move frames box for "Level-up sheet" only follows the sheet-size slider after a
  drag (a one-frame-late `Mover.Fit` in `L.Size` was tried and pulled before release, untested).
- Done 2026-12-21: GitHub milestone 1.6.0 closed, 1.7.0 opened with #1 #2 #5; the CurseForge page text in
  `docs/curseforge.md` (one "What's new" for 1.5 and 1.6, "Coming next" = 1.7.0) given to the user to paste.
- The game is on the **dev files** (switched 2026-12-21 for #5).

## NOW, step 2: the new popups are being built (2026-12-27, branch claude/project-thread-s3v4kl)
- All landings and their sounds are locked (41 in the addon: Barrage was taken out 2026-12-31 on the user's word, its mockup stays in the project files). They are **converted**, not redrawn: `tools/landings/README.md` (record
  the mockup, compile to texture pages + a data file, `Landing.lua` plays it). `one.sh <set> <id> auto` does one and
  leaves `out/<id>.jpg`, the mockup beside the game. All 42 are in; `Themes.lua` lists them.
- First in-game test (Barrage, 2026-12-27): look, size and speed good. Sound was too quiet twice; `sounds.sh` now lifts
  every landing (more for the rarer ones, less bass). Vertex offsets, raw bytes in Lua data and BLP pages work in game.
- Several at once (2026-12-31): with another one waiting, a popup folds into one line in its style (`PopupStyles/Strips.lua`)
  and lies under it, over it low on the screen (`LootStack.lua`); lines are also the new look of one-line popups, Poor and Common
  included. Emblems of landings and themes on the popups page: `tools/emblems`, `Emblems.lua`. Neither seen in game yet.
- New popup: `LootShow.lua` plays a landing, then its style. Settings: the "Loot popups" page (`Look.lua` on `PageKit.lua`,
  docs/settings-pages.md): New / Old popups, theme or Shuffle, an animation per rarity, tests in a preview or on the screen.
  Existing installs keep the old popups (`newPopup` is stored on the first 1.7.0 load, Core.lua); new installs get the new ones.
- Left out: C'Thun's whispers always say the same three lines (the mockup picks from eight).
- What's new window built 2026-12-31 (`WhatsNew.lua`, `NewsCase.lua`, docs/whats-new.md), not seen in game yet; its text is settled right before the
  release (theme count, collected appearances). Settings pages all built 2026-12-31 (docs/settings-pages.md), not
  seen in game yet. **Next: transmog** (Hanger, Clothes Rail; locked by the user 2026-12-31), then three new themes.
- Client crash 2026-12-31 (What's new, Easier settings): likely an item icon let go while still loading; `Pen.Icon` keeps icons on
  textures of their own now (tools/test_icons.lua). Not confirmed in game.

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


## Priorities (user, 2026-12-21)
- 1.7.0: player requests, bugs and additions (#1, #2, #5 and what comes in).
- Next, before reputation and the dungeon recap (user, 2026-12-21): the remaster, every pre-1.4.0 part through the
  current process (popups with #2 appearances, loot rain, bag, Picked up rows, settings). Settings becomes **our own
  movable, resizable window** instead of pages in Blizzard's Settings panel (it sometimes breaks there). Then reputation,
  dungeon recap. Option J (a tenth-level loot rain of every drop since the last tenth level)
  waits for the loot rain rework.

## Not yet verified in game
- XP: only **turning blue** (rested from 0 in an inn) unchecked in real play.
- Level-up on a **real ding** (tested only with the Test button): the PLAYER_LEVEL_UP payload on Forever (Spirit?
  talent points?), the gains matching the character sheet; with ElvUI or another unit-frame addon (sheet alone,
  the switch greyed). The `/run` lines are in leveling.md "2b build (1.6.0)".

## Locked designs
XP locks and pages: leveling.md (1a kills xp-kills-p2, 1b quests xp-quests-r17, 1e 10% xp-tenth, 1f xp-discover,
Rewind xp-levelup E, 1d rested, 1g sound levels). Level-up (built, 1.6.0): leveling.md "2b bars LOCKED", "2b STAT
SHEET LOCKED", "2b build (1.6.0)".

## View and tools
- The user is often on the phone (Remote Control): send pages with SendUserFile (display render); `view-mockup` skill.
- Preview server "mockups" (`.claude/launch.json`, port 8765, root docs/mockups, **never commit it**). The pane plays
  no sound; checks muted (`window.__mute`), reload after.
- A fresh mockup round starts from the kit template (old level-up pages build from `docs/mockups/src/`).
- No node or python: perl/sed or Edit. Sounds: `tools/render-media.ps1` + `bash tools/convert-media.sh`.

## User preferences (beyond CLAUDE.md and memory)
- Privacy: only **Bempis**. Never `--no-verify`. No bump/changelog/tag until "release new version". Commit only when asked.
- Answers concise; voice-typed, so ask when a phrase doesn't parse. Tokens matter: no wasted rounds.

## Gotchas
- Lua with backslashes: Write/Edit, never bash heredocs. LootPack.lua is near 200 main-chunk locals.
- The XP fill uses the game's texcoords as they are (tested twice): don't remap them.
- Forever: no `MouseIsOver`; `SetRotation` only on square textures; models after `Show()`; no AnimationGroups.
- Never delete the AddOns junction with `rm -rf`. The game is on the **dev files** (see NOW).
- Open error (not reproduced): 2026-12-03 `Blizzard_Menu/Menu.lua:2023` taint in a submenu menu (`ns.UI.Dropdown`).

## Recent history (newest first)
- 2026-12-21: 2b revisit kept the lock; tenth level dropped; 2b built (LevelUp.lua), four in-game fix rounds, 1.6.0
  released; 1.7.0 milestone; stop point.
- 2026-12-20: tenth-level rounds (gravity, siphon, high impact, ricochet/crossfire): no keeper; process diagnosed, kit
  updated to 0.11.0, restart planned. Stop point.
- 2026-12-18: 1.5.2 (herb pops once, #6). 2026-12-17: 2b bars + sheet locked; 1.5.1 released.
- 2026-12-16: 2b rounds 1-4. 2026-12-15/16: 1h finales, 1d rested. Earlier: leveling.md, skillup.md, git log.

## 1.7.0 landings, first in-game test (2026-12-27)

Fixed after it, to be confirmed in game: the weapon stood there from the start (now it waits off screen, `ParkModel` in LootShow.lua;
`SetAlpha(0)` was not enough), it stuttered as it appeared (camera set once, size not rounded, motion glides between the 60 recorded
frames a second in `Player:Item`), the mockup's sword in the four From the Sky landings, spikes in Shooting Stars.
Second round, same day, also to be confirmed in game: big landings were cut off in a square (more room, soft sides), painted parts ran at
30 frames a second (now 60; Jolly Roger was the user's example), textures are made before a landing plays (`Player:Prepare`), and
weapons with an effect around them, like Teebu's Blazing Longsword, came out tiny and turned (`Stand` in LootShow.lua).

## The ten popup styles (1.7.0), in the addon since 2026-12-31

In `DopamineLoot/PopupStyles/`, picked with the Style row of the Loot popups page (`settings.newStyle`, nil = Field notes). Compared
with the locked mockups at rest, opening and open (`tools/styles/shot.js`) and with the landings round them (`whole.py`).

**First in-game test (2026-12-31), fixed, to be confirmed in game:** thin art was solid black (pointer lines, vine stem) because the BLP pages
held only 4 smaller copies and the game drew the missing ones black (inferred from what broke; `pack.py` now goes down to 1 px); texts came out
wider than measured at small sizes (`Pen.Measure`, then `Pen.Width` at the size on screen); long stat names fit in every style (`Kit.FitPx`,
`Kit.Narrow`); the game lists a resistance under two keys (`SameStat`); hover sounds play on every hover (`tools/test_styles.lua`).
While you point at a popup, what its landing left behind fades out and comes back after (`Player:SetFade`; Flambé's bowl stays): our pick, the
user judges it in game.
Try long names outside the game with `STATS='[...]'` for `shot.js`.

- The name starts below what a landing leaves standing (`ns.LANDING_LEAVES`, mockup px, measured with `rest.py`). Flambé's bowl stays
  over the style (`ns.LANDING_OVER`); other Epic/Legendary bursts stay behind it.
- Pointing at a popup opens its style when the item changes a stat, else the game's tooltip shows. Tests of something you wear compare
  with a made-up piece. The settings preview opens too.
- Hover sounds are the mockup's own (`tools/styles/sounds.js`), one small file per beat; War banner has none, as locked.
- **Sunbreak's beam fixed (2026-12-31), confirmed in game by the user** (as were the "New appearance" gap and the settings per character): it was cut short in some frames and whole in others. Now one stretched
  picture from past the top of the screen, and the glow where it enters hangs at the screen's top (`SkyLift` in Landing.lua). New
  `.blp` files: full restart of the game. The other From the Sky landings don't change length; no other landing has such a beam.
- **1.7.0 release prep done (2026-12-31), nothing published.** Written: .toc version, CHANGELOG.md, WhatsNew.lua, README.md,
  docs/curseforge.md. The user said to release without the smaller landing files (2026-12-31). That work (`tools/landings/shrink.py`, 115 to 92 MB, not seen in game) is kept on branch `claude/project-thread-umoi8k`, commit 4877ebe, for 1.8.0. It was reverted here, so **merging that branch again won't bring it back: revert the revert or cherry-pick it**. Before the tag: their go to publish; put the real date in
  CHANGELOG.md. Then: merge the PR into main, tag v1.7.0 there, check the zip (about 115 MB, 1.6.1 was 7; CurseForge's size limit isn't
  confirmed), the user pastes the CurseForge description (it corrects the helms line), close #2 and #5, move #1 to 1.8.0.
- **On the PC (2e8deb2, then facfcaa: the gap in "N ew appearance"):** the New appearances preview plays a loot popup with the hanger (any rarity, any style); Loot popups
  has "Own settings for this character" (user, 2026-12-31: "some people may want to theme them for their character/class"):
  `DopamineLootCharDB.popups` = { on, set, pos }, `ns.settings` reads those keys there while it is on (Core.lua, `OWN`: a new key
  on that page goes in the list; `tools/uimock/own.lua` checks it). Off by default, the shared settings are never touched.
- **On the PC at bba4266, the user checked it in game 2026-12-31 ("everything seems to be in working order"); a real appearance unlock is still untested:** the What's new case waits for your click (NewsCase.lua, docs/whats-new.md); every settings preview was empty and left its stand-in on the screen (ns.HostStage / ns.Layer, Core.lua); the War banner stood too low in previews; test bars overlapped. Lua only (`/reload`).
- **Transmog (2026-12-31), built, never seen in game:** the hanger and "New appearance" on every style and one-line popup (`NewLook.lua`),
  the clothes rail for looks without the item (`ClothesRail.lua`), detection (`Appearances.lua`), a settings page and a What's new entry.
  Words and hanger are made of the same thing in each style, Bounty stays rose (locked 2026-12-31: "matched definitely"); the rail's heading is brass.
  The art is baked by `tools/styles/look.js` from the locked page; `LOOK=1` for `shot.js` shows it beside the mockup.
  To check in game: when the game reports a look next to its loot message, and how real models fit and swing on the rail (`TILT`).
- The Madness draws a sword-shaped shadow by design; it stays a sword for other items.

