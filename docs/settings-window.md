# Our own settings window

Status 2026-12-21: kickoff done, **round 1 built, waiting for the user's pick**. Nothing in the addon has changed.
Page: `docs/mockups/settings-window-r1.html` (A = today, B to E = four whole windows).

## Why

The user (2026-12-21) wants the settings out of Blizzard's Options window: a page of our own that can be moved and
sized, because the Blizzard panel sometimes breaks. Design the window first, so each remastered feature can drop its page
into it later.

Today: seven or eight canvas pages registered in the game's Options (`Settings.lua`, `Look.lua`, `Arrivals.lua`,
`RainFx.lua`, `LootPack.lua`, `Pages.lua`, `GatherPage.lua`), about 70 settings and 28 tests. Fixed size and place, over
the middle of the screen where most tests play. A feature's switch is on the first page and its details on another.
`Settings.OpenToCategory` is blocked in combat, so `ns:OpenSettings` waits for the fight to end.

## Brief

1. For: a player changing one thing quickly, and one who enjoys tuning all of it.
2. It must move, resize, stay on screen, remember its place, and close on Escape.
3. You see the effect of a change without closing the window.
4. A feature's switch, details and tests sit together.
5. New features (Old popups, What's new, appearances) get a slot without a redesign.

Quality bar: the 1.4.0 crafting and gathering pages, `docs/style-guide.md`. Already tried: `docs/mockups/settings.html`
(0.4.15, the layout of today's pages inside Blizzard's window). `plan.md` noted "our own settings window" on 2026-12-04.

## What the game allows

| Need | Finding |
|---|---|
| Moving | `SetMovable`, `SetClampedToScreen`, `StopMovingOrSizing`: used by two addons that run on Forever (EasyFishing, BugSack; code read, Interface 16001) |
| Resizing | `SetResizable`, `SetResizeBounds`, `StartSizing` are on warcraft.wiki.gg, but **not seen in use on Forever**: check in game before building |
| Combat | Our own unprotected frame should open in combat, unlike the Options panel. Check in game |
| Escape | `UISpecialFrames` (already used in `Rain.lua`). Not `SetPropagateKeyboardInput`: blocked for addons in combat since 10.1.5 |
| Dropdowns | Drawing our own avoids the open Blizzard_Menu taint error (STATE.md gotchas) |

Keep one entry in the game's Options with a button that opens our window, so players still find it there.

## Round 1

Shared by all options: the game screen, the settings data, and simple stand-ins for our effects (the real ones are
designed already and aren't up for judgment). Each option has its own layout, controls, transitions and sounds.

| Option | Idea | Default / small / wide | Build cost |
|---|---|---|---|
| A. Today | Our pages in the game's Options window | 860x580, fixed | none |
| B. Stage | The chosen feature performs on a lit stage in the window and replays on every change; list at the left. Wide: the stage stands at the side. Small: the list is a row of icons | 780x610 / 430x520 / 1060x600 | medium: a live preview per feature on one stage |
| C. Screen map | A live mini copy of the screen. Click a piece: the map moves in and its settings slide out. Drag a piece: the real frame moves, so Move frames isn't needed. Small: map plus a feature list | 880x527 / 430x580 / 1080x640 | high: a mini scene per piece, zoom, dragging |
| D. Wall | A tile per feature with its own scene and switch. A tile grows to fill the window; settings are cards with their explanations written out | 800x580 / 380x520 / 1100x600 | high: nine tile scenes |
| E. Rail | A slim list at the screen edge. Play runs the real effect on the real screen and the rail fades if it is in the way. Search field, rolls up to a strip of icons, sits at either side | 306x580 / 240x380 / 350x640 | low: no previews |

**Critic** (stills and films, 2026-12-21): four distinct ideas, small fixes to each, none a rebuild. Fixed after it: B a
shorter stage, a fading scroll edge, every test in the small size, icon names on hover; C the project's golds in place of
blue, the map starts below the title bar, the rain waits for the pointer, all choices shown; D a close button in an opened
feature, one labelled On/Off switch, dark gold-edged buttons; E long values wrap, a solid backing, slider handles; Escape
closes all. The critic's likely favorite was B, then D.

**Checked:** every option at three sizes, the "Show me" walkthroughs, a phone-size page, and for B a real mouse drag,
corner resize, slider and Escape. No page errors. **Not checked:** the sounds by ear, anything in game.

**Recommendation:** B, with E's search field and C's drag-to-place map as its "Sound and places" page.

## Open questions

- Which window, and which extras from the others it should carry.
- All four new windows put a feature's switch next to its details. That replaces the CLAUDE.md rule "Main on/off switches
  live on the first page only"; change the rule when the user picks.
- "A kill" and "A quest" under XP bar aren't tests in the addon today (the XP test page was set aside in 1.5.1).
- Where "Old popups" and "What's new" go, once the popup remaster (`docs/popups.md`) locks them.
