# Our own settings window

**DROPPED by the user 2026-12-22 after the first in-game test**: the game's own panel "was easier to go through and navigate".
What replaces it: `docs/settings-pages.md`. The rest of this file is history.

**SETTINGS WINDOW LOCKED (2026-12-22): round 8** ("Lock it and build"), `docs/mockups/settings-window-r8.html`. It replaces the
round 6 lock. Earlier rounds: `settings-window-r1.html` (A = today, B to E) to `settings-window-r7.html`.

## In the addon (test build 1, 2026-12-22, not yet tested in the game)

| File | What |
|---|---|
| `WindowData.lua` | Every feature, setting and test (`Win.FEATURES`), their values and defaults. A default is saved as nil. New pages go here |
| `WindowKit.lua` | The controls and drawing (`Win.K`), one motion driver (`K.Move`), hover labels, the choice list |
| `Window.lua` | The full window: moving and sizing (`Win.Panel`), tiles, pages, search; `ns:ToggleUI` (`/dl`, minimap) |
| `WindowCompact.lua` | Compact; plays the feature's test 0.26 s after a change (the eye turns that off) |

- Moving and sizing follow the cursor by hand, so `StartSizing` and `SetResizable` are not needed. Place, size and the last
  feature are in `settings.win` (`full`, `compact`, `last`).
- Escape closes an open choice list first: the list takes the window's name in `UISpecialFrames` while it is open.
- `Move frames` has gold boxes, Undo and Done, and comes back to the window it was opened from.
- **Not as the mockup, on purpose**: the wheel over a slider scrolls the page; corners are square.
- **Still to build**: each feature's own animated scene (now its icon on its color; Loot popups shows the real popup), preview
  on hover, a scene that drains or fills sideways with its switch (now it fades to gray), Compact stepping aside while an effect plays, an effect held while
  its slider moves.
- The Blizzard pages stay until this is tested; then one entry with a button is left there.
- New files: the first test needs a full restart of the game.

Check in the game: drag, size from each edge and the corner, the same place after `/reload`, opening in combat, Escape, a page
of each feature, Compact, Move frames, and that the live popup stays inside its frame (does a 3D model get clipped?). Also how a tile
looks going gray when it is switched off: the user will judge it in the game ("we can circle back if it looks bad").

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

**User (2026-12-21):** "I really like D. I think E would be nice to have as a "compact" menu option maybe good for more
easily seeing your settings impacted on your screen."

## Round 2: one window, two forms

| Piece | How it works |
|---|---|
| Full window | The wall: a tile per feature with its scene and On/Off switch, 5/4/3/2 across. 800x590 (min 360x360, max 1180x690) |
| Opened feature | The tile grows in 0.3 s. A row of ten icons jumps straight to another feature; then scene and tests, tabs, cards |
| Find a setting | Searches names, groups and explanations across every feature; results can be changed right there. Long choices show as one value, a click opens them all |
| Compact | 306x590 (min 240x280, max 380x700), at either side of the screen. Same switches, golds, icons and settings as the wall. Rolls up to a 44 px strip of icons |
| Fold | The Compact button folds the panel into the list in 0.3 s and back, with the same feature or search open. Each form keeps its own size and place |
| Changes on screen | In compact, a change shows on the real effect. Size, place, tilt and other things you can judge on a standing effect hold it on screen until 1.1 s after the last change; the rest replay it 0.26 s after the change. The sound is skipped when the last one was under 1.5 s ago. A switch at the bottom turns this off |
| Effect behind the list | The list goes nearly clear except the row in use, and comes back when the mouse moves on |

Decided here, easy to change: `/dl` reopens the form used last; Escape closes either form.

**Critic** (2026-12-21): ready to lock after six small fixes, all made: the walkthrough's drags, no blank moment when
jumping between features, the fold keeps the feature's name, all ten tiles and icons fit the small size, long choices
folded in search, slider handles clear of their labels.

**Checked:** every feature opened in both forms, three sizes, a phone-size page, the walkthroughs, and with a real mouse:
folding both ways, a slider holding its effect, Escape. No page errors. **Not checked:** the sounds by ear, anything in game.

**For the build:** the wall needs a small scene per feature; compact needs none, because it calls the real effects through
the existing tests. Holding an effect while a slider moves needs a "hold" in the popup, loot window, XP bar and level-up
code. Building compact first would give a usable window early.

## Round 3: a simpler compact

**User (2026-12-21):** "when you open up a section there's so many settings shown, maybe the compact should only really have
the ability to test settings and/or show simple options not all the options?"

Compact now shows one feature at a time, picked from the same ten icons as the full window: its switch, up to three tests, what
to test with, and at most three simple options. "More settings" opens the same feature in the full window ("Open in the full
window" where nothing is left out). The panel is 306 wide (240 to 380) and always as tall as its content, about 205 to 300; the
arrow rolls it up to the icons (70). The eye turns "show changes on screen" off. Search is in the full window only.

| Feature | Tests | Simple options |
|---|---|---|
| Loot popups | Show one, In combat, Show a pair; rarity | Style, Size, Position |
| Loot rain | Rain items, Rain money, Quest reward; rarity | Animation, Landing height |
| Loot window | Fill it, At night | Size, Picked up rows |
| Gathering | Gather one, Five in a row, Something rare; profession | none |
| Crafting | Craft one, Create All, Sixty quickly; profession | Create All pile |
| Skill-ups | One skill-up, Fill the bar, Next unlock; profession | Bar look |
| Bulging bag | Fill it up | Slots-left number |
| XP bar | A kill, A quest | At their own spot (Width and Height appear when it is on) |
| Level-up | Level up | Sheet on its own (Sheet size appears when it is on) |
| Sound and places | none | All sounds, Move frames |

The popup row follows today's popups; it changes with the popup remaster (`docs/popups.md`).

**Critic:** pass with small fixes, all made: options that don't apply yet are hidden, "Profession" became "Test with", at most
three tests, and every panel ends with a way to the full window. **Checked:** as in round 2, all ten features in compact.

## Round 4: play buttons

**User (2026-12-22):** "Settings page looks good but i want the play buttons to look more like play buttons visually they dont
look interactable."

Every test is now a **play key**: a raised bronze key with a gold disc and a dark triangle. Hover lights the key and the disc, a
press sinks it 3 px, and while the test plays the key stays lit and a ring runs around the disc. In compact the disc (28) sits
above the label, in equal columns (one row at every width); in the full window it sits beside the label (24, or 22 when the
window is small). "Show" (item ID) and "Play all" (popup sounds) use a small one. Only things that play use this look: other
buttons ("Move frames", "Reset") stay flat. Compact is now about 205 to 330 tall. Nothing else changed.

**Critic:** pass; its fixes are in (a stronger playing state, "Something rare" shortened to "A rare one", bigger small triangles).
**Checked:** hover, press and playing with a real mouse, all ten features in compact, the full window, narrow and phone sizes.

## Round 5: four modern play buttons

**User (2026-12-22), on round 4:** "i dont like how they turned out it looks like early 2000s windows". So: no bevels, raised
edges or bronze gradients; flat and modern, and still clearly pressable. Each option is in the real window, in both forms:

| | Idea | Playing |
|---|---|---|
| A Gold | A flat, solid gold button with a dark play sign beside the name | stays bright, a dark line crosses its bottom edge |
| B Circles | No box: a round play button (40) with the name under it; fills with gold when pointed at | the ring around it counts along |
| C Little screens | A small picture of each test with a gold play badge; it moves when pointed at | a gold time line under the picture |
| D Player | One player: a big play button, the test's name, arrows that skip to the next test and play it | a gold line along the bottom |

Notes for the build: C needs a small live scene per test (the most work, and the tallest at about 350); D shows one test at a time
but all of them fit in compact, so nothing is cut to three. The small "Show" and "Play all" buttons follow the pick (C uses B's).

**Critic:** B and D pass; its fixes for A (bigger sign, no drained look, capped width) and C (smaller badge, fuller pictures, a
night picture) are in. **Checked:** as in round 4, for each option.

## Round 6: round 3's play buttons are back

**User (2026-12-22), on round 5:** "For settings A but the buttons are a little big. Lets just keep them as before any changes".
**Play buttons picked: round 3's**, slim (27 high in compact) with a thin gold outline, gold text and a small play sign; the
"Something rare" label is back too. Rounds 4 (raised keys) and 5 (Gold, Circles, Little screens, Player) are dropped; A Gold was the
favourite of round 5. The other reading, A's solid gold at round 3's size, was not built: do it only if the user asks.

## Round 7: the polish (2026-12-22)

User, before any build: "I want to work on polishing the settings window so its functional, sleek, and presents
information". One polished version of round 6, same structure (wall, compact, switches on tiles, slim play buttons).
Page: `docs/mockups/settings-window-r7.html`. User: "I like it", with two changes (made on the same
page, below); **the addon build is on hold until the user locks it**.

- **One line per setting**: name, what it does *as set now* (the chosen option's own explanation), control in one right-hand
  column. Replaces the uneven cards. Under 620 px wide the control goes below the text.
- **Fewer tabs**: popups 7 to 4 (When, Look, By rarity, Place), rain 7 to 4 (When, The rain, Afterwards, Effects). *By rarity*
  is one table: arrival, sound, extra chime and a play button per rarity. What the tests use (rarity, profession, haul,
  money) sits beside the test buttons. Features with few settings have no tabs and a bigger scene.
- **Changed settings show**: "↺ 80%" (click = back to the default), a dot on the tab, "Reset 3 changes" with undo; sliders
  have a tick at the default and the number can be typed.
- **Nothing silently does nothing**: a setting that needs another is dimmed and says which; a strip says when the feature or
  all sounds are off, with a button to turn it on.
- Each tile has a line saying how it's set. One flat switch everywhere. Up to 3 choices are side by side, longer ones a stepper
  whose name opens the full list with explanations and the default marked. Search also finds choices ("vacuum").
- **Move frames** works in the mockup: the window steps aside, boxes named after the features, Undo and Done.

- **Top bar** (user's follow-up): icons only. A Move frames icon in both forms, Compact as just its icon again, and our own
  hover labels (name, plus a short line where needed) on every icon. No sound icon there: sound is switched only on Sound and
  places, so it isn't muted by accident.

Renamed labels (the settings themselves are unchanged): Compact popups = One-line popups (compact is now the window's word);
Smart = Automatic; In combat Compact = One line; Pass through / Popups catch clicks = Click through / Click popups; Rain from = Items
for a rain; Money rain from = Money for a rain; Always rain for = Rain for a single item; Become popups = Popups after the rain;
Gathers for a session = Opens after; Within = Time window; Session ends after = Closes after; Worth from = Haul's worth.
Time on screen shows a percentage (100% = `popupHold` 5) with the real seconds per rarity below it.

For the build, beyond the list below: the preview's item kind (weapon, helm, potion) and Poor/Common previews from today's
Popups page aren't in the mockup; the stat sheet is forced on its own when another addon replaces the player frame; the fade at
the bottom of a list is a gradient texture over it, not a mask; only the hovered tile animates.

## Round 8: the last polish (2026-12-22)

User asked for "polish recommendations to make this feel modern ... animation, feedback, UX" and approved four of six ("lets go with
your recomendations"). Page: `docs/mockups/settings-window-r8.html`. Awaiting the lock; the build stays on hold until then.

1. **Preview on hover**: pointing at a choice (style, arrival, one-line, combat, rain animation, origin, gather, bar look, test
   profession/haul) plays it in the scene, labelled "Preview: Beam"; nothing is saved until the click, and clicking doesn't restart it.
   80 ms before it starts, 90 ms after leaving. Sounds still play only on click. Compact previews on the real screen.
2. **Switches you can feel**: off drains the tile gray from the top (0.42 s); on fills it from below (0.3 s), then the effect plays once.
3. **Motion**: one highlight slides between tabs, icons and side-by-side choices (0.18 s); rows ease in (0.17 s, 16 ms apart); a
   changed or reset setting flashes gold (0.42 s, not while dragging); sliders glide on reset.
4. **Calmer**: no row dividers or tile/slider outlines, a faint tint of the feature's color, a tidier rain test row.

Saved for later (user agreed): one-click presets (Everything / Balanced / Calm), "New" dots after an update.
Ruled out: frosted glass (addons can't blur the game), extra click sounds.

For the build: the hovered value goes to the preview as an override, never into the saved settings; the drain is a dark overlay with a
sliding edge plus desaturated textures (WoW has no partial desaturation; check the model call for 3D items); the scene needs a clipping
frame, so test early that models and glows respect it; tints are precomputed colors. Arrivals in the scene are stand-ins for the real ones.

## For the build

- First check in game: `SetResizable`, `SetResizeBounds` and `StartSizing` on Forever, and opening the window in combat.
- Compact first (no scenes needed, it calls the existing tests), then the wall; today's pages stay until the new window covers them.
- "A kill" and "A quest" under XP bar aren't tests in the addon today (the XP test page was set aside in 1.5.1): add them back.
- "Old popups" and "What's new" get their place once the popup remaster (`docs/popups.md`) locks them; the popup row in compact
  follows it too.
- Listen to the window's sounds (never checked by ear) against the style guide's sound fatigue rule.
