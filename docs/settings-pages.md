# Settings pages (inside the game's Options panel)

Where this stands, newest first. The page: `docs/mockups/settings-pages-r3.html`.

**Built (2026-12-31).** All pages: `Settings.lua` (first page), `Look.lua` (Loot popups), `FeaturePages.lua` (the other eight), on
`PageKit.lua`. A preview plays the real effect: its frames hang on a "stage" (`ns.Stage`, normally the whole screen) that moves into
the box while the page is open. The first preview after opening a page is silent. The old plain pages are gone (`RainFx.lua`,
`Pages.lua`, `GatherPage.lua`, the block in `LootPack.lua`). Checked outside the game with `tools/uimock/pages.lua` (every page, tab
and button; with the user's real settings nothing changes by looking or testing).
First seen in the game 2026-12-31: every box but Loot popups' was empty. A frame that clips its children is drawn flat in its own layer, so a hosted stage and all on it now share one layer over the window (`ns.Layer`, Core.lua); the stand-ins (bag, XP bar, player frame: `stage.double`) hide with the box. Checked by the user the same day: working. Not checked by name: the panel coming back when a fight starts,
Escape while it is away, the game's own option pages after a fade, BugSack.

**The hold it ended (user, 2026-12-23): "Lets wait to build everything all at once."** The settings pages get built together with the new
popups, not before. The design stands at round 3 (liked, never called locked in so many words). When the build starts: base it on
`main`, read "Hard requirement", "The fade test" (what is left to check) and "Build notes" below, and fit the Loot popups page to
what the popups' own settings have become by then.

## Round 3 (2026-12-22): no play buttons on the first page

User on round 2: "settings looks good but i dont like the repeated "play button" on the main settings page, lets just leave the
play buttons to their respective pages". The first page is switches, Move frames, reset positions and sound. Not locked in so
many words yet: no build before the lock and the fade test.

**Hard requirement for the build** (user, twice): "users should not loose their selected settings". Same keys, same defaults, no
migration that drops a value. Check with the user's real saved file from before the window (project files,
`backups/2026-12-22-settings-before-window/`, never commit it): load the new pages, open every one, close, and compare every
value; nothing may differ.

**The fade test**: `tools/DLFadeTest/`, a separate addon with its own page (no saved data; not part of a release). It fades the
panel with `SetAlpha` only, moves its bar or slider to the top edge meanwhile, and counts blocked actions. It also shows the real
panel, page and screen sizes: copy them here. What to look for: errors in BugSack, a drag cut off when the slider moves, the
panel coming back when a fight starts. Delete it from the AddOns folder afterwards.

**Result (2026-12-23, user in game): fading works.** "it looked to work with slider and fade button". The page read: no blocked
actions, 2 fades by button, 1 by slider, 0 brought back by a fight; panel 920 x 724, page 665 x 601, screen 1920 x 1080 units,
panel layer MEDIUM, not protected.
Not seen yet, so **check these in the first build**: the panel coming straight back when a fight starts, Escape while it is away,
the game's own option pages after a fade, and BugSack.

## Round 2 (2026-12-22): one set of play controls

User on round 1: "I like the settings but the only thing is the play buttons and the again button is weird, the user should be
able to use the same options that play does on your screen in the preview window." Everything else stays.
- The test bar holds what to play (rarity or profession, which test, rain amount) and two slim outlined buttons: Preview plays it
  on the page, On screen plays the same thing for real (it reads "Play again" while the panel is away). No Again button.
- Picking an option plays it in the preview at once, with its sound. Pointing at a choice in a list stays silent.
- The arrows in the By rarity table play that rarity's full popup in the preview (they switch the test back to One).
- "In combat" plays what its setting says, in both places. The first page has On screen only, with each page's picked test.

## Round 1 (2026-12-22): one finished design

Our own movable window (`docs/settings-window.md`) was built, tested in game and **dropped by the user the same day**:
the game's own panel "was easier to go through and navigate". So the settings stay in Options > AddOns, remade.

User's picks out of the pitched ideas:
1. One page per feature: its switch, settings and tests together. The first page is the list of switches and Move frames.
2. The test bar stays put while the settings scroll.
3. One "By rarity" table: arrival, sound, chime and play per rarity. Replaces the Arrivals page and most of Sounds.
5. Explanations you can see: a short gray line under every setting, saying what it does right now.
6. A live preview on more pages, because the panel can't be moved and hides what a test shows.

Not picked: folded fine-tuning, "changed" marks. Never again: a one-click reset of settings.

Added by us for the reason behind 6: **a test clears the way**. The panel fades out, the test bar slides to the top edge
of the screen, and all of it comes back when the effect ends (or Back to settings / Escape). Holding a size slider
(popup size, landing height, loot window size, XP bar width and height, stat sheet size) does the same with that one row.

## What the panel allows

- 920 x 724 units, always in the middle; we can't move or resize it. Our page gets 665 x 601 (measured in game), so the build is
  11 narrower and 3 shorter than the mockup's page: take it from the label column. The user's screen is 1920 x 1080 units, so
  the panel covers less of it than in the mockup, which assumes the usual 768 high screen. Lay out from the page's real size.
- The panel sits in layer MEDIUM: what we show on the screen must not depend on being under it or over it.
- Can't be opened in combat (`/dl` waits for the fight to end). Our pages aren't found by its search box.
- The list on the left shows our category and one level under it.
- Fading: `SettingsPanel:SetAlpha()` isn't protected and writes no fields, so it shouldn't taint. Worked in game with no
  blocked actions (2026-12-23). The bar is our own frame, moved to `UIParent` while the panel is faded. Never
  `HideUIPanel` and reopen. Put the alpha back on page hide, panel hide, combat start and errors. A faded panel still
  catches clicks where it is.
- The lists of choices must be our own frames (`K.OpenList` in `WindowKit.lua` on this branch): the game's dropdowns run
  through the shared `Blizzard_Menu` and gave "tainted by DopamineLoot" errors (2026-12-04, still open on main).

## Build notes

- Base the build on `main`, not on this branch (it holds the dropped window). Same setting keys, same defaults: updates
  never change anyone's settings.
- Previews host the real drawing in a box on the page. Popups do that today; rain, gathering, the ring, the bars, the bag
  and the sheet need to accept a parent and a scale.
