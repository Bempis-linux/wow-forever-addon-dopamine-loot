# The What's new window (first shown with 1.7.0)

_Started 2026-12-23. **Chosen: A, Lands as loot** (the project files, `1.7.0/whats-new/locked/`, design A). **Built 2026-12-31** (`WhatsNew.lua`
the text, `NewsCase.lua` the window; `tools/styles/news.js` draws and clicks it outside the game). Not seen in game yet. "Collected
appearances" joins the list when transmog is built. The sections below are the notes from before it was built._

Asked for by the user (2026-12-23): shown "every time there is a new update and what is new", because "we are leaving the old
defaults so they wont know until they stumble into the settings".

## How it behaves (agreed for round 1)

- Lands by itself once per update, a few seconds after login, never in a fight, an instance or a cinematic. The closed case **waits for your
  click** (user, 2026-12-31: it said "click to open" but opened within a second or two). Nobody clicks for 20 seconds, or Escape: it goes to the
  glowing minimap button unopened and lands again at the next login, until it has been opened and closed once. A fight or your loot takes its
  place at once; it lands once more after it.
- Closing it (button, X, Escape) counts as seen. **Remind me next time** shows it again at the next login.
- **No settings for it.** The user: "The hover tooltip will show on the minimap button we could do that instead of a setting i would
  rather have that". Ctrl-click on the minimap button reopens it, and the button's tooltip says so. The button glows a little
  until the window has been closed once.
- The minimap button can be hidden, so there is a slash command too: `/dl new`. An agreed exception to the rule that `/dl` is
  the only command (user, 2026-12-23: "yes /dl new is good").
- **Try them** plays the real popup in its real place while the window steps aside. **Use the new popups** is the only control that
  changes a setting, and it turns into **Go back to the old ones**.
- New installs don't get it. Skipped releases are listed under "You missed 1.6.0".
- The text is settled right before the release, from what ships.

**Fixed rule:** an update never resets or changes a setting. Only the player's own click in the window may switch the popups.

## What the code does today (main, 1.6.0)

| Click | Minimap button | Addon menu entry |
|---|---|---|
| Left, with any modifier | settings | settings |
| Right | show or hide the loot window | same |
| Shift-right | end the gathering session | same |
| Left drag | moves the button | none |

- The code is `Click` in `LootPack.lua` and `DopamineLoot_OnCompartmentClick` in `Core.lua`. The tooltip (minimap button only)
  lists the three clicks.
- **Ctrl-click is free as a documented action**, but not unhandled: ctrl-left opens settings and ctrl-right toggles the loot
  window, because only Shift is checked. Test Ctrl first, for either button. Both entries need it, plus a tooltip line.
- The button can be hidden (setting `noMinimap`), hence `/dl new`.

## New install, update, skipped versions

- **No version is saved.** `DopamineLootCharDB.version` is a data format number, always 1. Nothing reads the .toc version.
- **New install:** `DopamineLootDB` is nil in `ADDON_LOADED`. `InitDB` creates it at once, so look before that line. Use the
  account table: the character table is also nil for a new alt.
- **Coming from 1.6.0 or older:** `DopamineLootDB` exists and has no saved version. Which older version is unknowable.
- **From 1.7.0 on:** save the last version seen; list every release after it, newest first and open, older ones folded.
- **Trap:** a default is saved as nothing, so a player who never touched the popups has no saved style to recognize. The first
  1.7.0 load must write down "keeps the old popups" for existing players and "new popups" for new ones, in the same step and
  before the version is saved. Do it once; missing it moves players to the new popups without asking.
- Compare versions as numbers per part (1.10.0 is after 1.9.0). Take the version from the notes file, not the .toc: the .toc is
  only bumped at release, so on the dev files the window would never show.
- New installs don't get the window: nothing is new to them. Same for a patch release with no notes.

## What the game allows

| Need | Finding | Sure? |
|---|---|---|
| Combat | Our own plain frame isn't blocked in combat, so waiting is our choice. The settings are blocked: `ns:OpenSettings` already waits for the fight to end | Second part in our code; first not tested in game |
| Login | A few seconds after `PLAYER_ENTERING_WORLD`. If in a fight, an instance or a cinematic, try again when that ends | Our design |
| Instance | `IsInInstance()` | Not used by us yet: check in game |
| Cinematic | `InCinematic()` for simple ones, `IsInCinematicScene()` for cutscenes; the wiki lists the first for Forever | Wiki only |
| Escape | A named frame in `UISpecialFrames`, as `Rain.lua` does. One Escape also skips a running rain. `SetPropagateKeyboardInput` is blocked in combat | In use |
| "Seen" | Hiding the whole UI (Alt+Z, a cinematic) hides the window too. That must not count as closing it: check `UIParent:IsShown()`, as `Rain.lua` does | In use |
| UI scale | The screen is 768 units high at scale 1, about 1200 at 0.64; the user's is 1920 x 1080. Design at 768 high, keep the window under about 640, clamp it to the screen | Wiki, and measured in game |
| Popup inside the window | The Popups page already shows today's popup, with its 3D item, in a clipped box at 0.68 size, but **without the arrival animation**. The new landings need to accept a parent and a scale (the settings previews need the same) | Box in use; new landings not built |
| Popup on the real screen | `ns:ShowLoot` with a test item, as "Show as a real popup" does | In use |
| 3D items | They don't follow AnimationGroups, so the window's own entrance moves by hand in `OnUpdate`. Set them after `Show()` | In use |

What that means for the design: the landings use much more height than a window has (Sky beam comes from the top of the screen).
"Try it" should therefore play on the real screen with the window out of the way, and anything inside the window is a small
framed version. Nothing in the window may need text or buttons over the item model until that is tested.

## Draft text for 1.7.0

"[not final]" is a note for us, never shown. Item names in Morpheus; everything else Friz Quadrata, short, no paragraphs.

**Title:** What's new in Dopamine Loot 1.7.0

**1. Lead (existing players): New loot popups are here**
> Every rarity now lands its own way. You're still on your old popups, and nothing in your settings has changed.

- Button: **Try them** plays one; changes nothing
- Button: **Use the new popups** the only control that changes a setting
- After switching: "New popups are on. Go back any time in Settings > Popups." with **Go back** beside it [page name not final]

**2. An animation for each rarity**
> Green drops in. Blue rides a shower of shooting stars. Purple is struck by lightning. Orange comes down in a beam of light.

[locked set; more animation themes may be added]

**3. New looks** [which styles, and how many, not final]
> Pick how the item and its name are shown, from clean field notes to a cloth war banner.

**4. Better or worse, at a glance** [the hover differs per style; not built]
> A green or red triangle shows if it beats what you're wearing. Hover to see the stats you'd gain or lose.

**5. Settings that are easier to use** [liked, not formally locked; not built]
> One page for each feature, with a short explanation under every setting and a preview on the page.

**6. XP effects where you want them** [built and tested in game]
> Using another XP bar? Move and size our effects to fit it.

**Footer:** "Ctrl-click the minimap button to see this again." / **Remind me next time** / **Close**

The user wants both of these in 1.7.0 if possible, appearances first: a moment for collected appearances (#2), pickpocketing totals
(#1). Neither has a design yet; the mockup shows appearances as a placeholder.

## For round 1 (from wow-addon-kit 0.13.8, PR 3, not merged)

- Pitch in words, the user picks, build at most four, each its own drawing, motion and sound, no shared kit between them.
- It is a real object from the game's world, not a panel with a list. Calm at rest; one impact only, and it belongs to the
  popup being shown, not to the window's entrance.
- Little text. No gilding, characters, zig-zags, lottery, ice, clouds, screen shake or impact frames.
- Judge at real size on a 768-unit screen, plus 1080. Don't echo the locked styles (Field notes, Bounty poster, Explorer's
  journal, War banner) or the game's own settings panel.
- Film strips and stills, then the mockup-critic check, fixes, and only then the user. The user is on PC: attach the .html.
- Show these states: first login after an update, after switching, several versions skipped, reopened later.

## Round 1 (2026-12-23): A chosen

The user: "loot drop is 100% the way to go i really like it for the whats new". The newspaper (B) is set aside, so its font and
picture questions are gone. A frozen copy of the page, its sources and the popup code it uses is in the project files,
`1.7.0/whats-new/locked/`. In the build, the popups shown in the window must be whichever styles are final by then, not the ones in
the mockup.

Sources and build script: project files, `1.7.0/whats-new/src/` (`mk.sh`). The page reads its text from one list, so features and
releases can be added or removed; it was checked with 2, 6 and 8 entries, at UI scale 768, 1080 and 1200, and at phone width.

- **A. Lands as loot.** The locked orange landing brings a buckled leather case named "Dopamine Loot 1.7.0". That is the only
  impact. It moves to the middle and its doors open: list left, live stage in the middle, words and buttons right.
- **B. Goblin newspaper (set aside).** "The Daily Drop" slides in folded and opens. No drawn goblins: type, paper, ink and the addon's own
  popups as moving halftone pictures. Picking a story runs a press roller down the page; using the new popups stamps the coupon.

For the build:
- **A's stage** needs the new landings to accept a parent and a scale, as the settings previews do.
- **B's pictures** (only if it ever comes back) can't be made live: the game has no per-pixel halftone. They are flipbooks of our own art at 12 frames a second,
  so each release with new pictures needs them made. Its lettering is not in the game: paint fixed words (the masthead) into our
  own textures. Headlines change every release, so either paint them too or ship an open-licensed font (the mockup's four are SIL
  OFL); that is a file we didn't make, so ask the user first.
- The fold and the doors are thin slices of a texture (or `SetVertexOffset`). 3D items don't follow such a warp, so they appear only
  once the window is open.
- A printed picture needs an even backdrop and a dot size in whole screen pixels, or it breaks into rings and plaid.

## A release can't go out without its What's new

Wanted by the user: "we need a mechanism to ensure every time we release we are also updating our whats new window".

How a release works today: a pushed `v*` tag starts `.github/workflows/release.yml`, which publishes at once. The kit's
`release-check.sh` compares the .toc version with the changelog, but someone has to remember to run it.

The plan, built with the window in the 1.7.0 build:

1. `DopamineLoot/WhatsNew.lua` holds one entry per release, newest first, and the window is laid out from it:
   ```lua
   { version = "1.7.0", features = { { name = "New loot popups", text = "Every rarity lands its own way." } } },
   { version = "1.7.1", nothing = "Small fixes only" },   -- shows no window, on purpose
   ```
2. `tools/check-release-notes.sh` (from the kit's template, with `whats_new=required`) fails unless the .toc version, the changelog
   section and the newest entry all match the version being released, the text is there, and no placeholder is left (TODO, TBD,
   "placeholder", "not final" and the like).
3. It runs in three places, so forgetting one doesn't matter:
   - **the workflow, before the packager.** Every release goes through this one, and if it fails nothing is published;
   - the pre-push hook, when a `v*` tag is pushed, so a bad tag never leaves the computer;
   - `release-check.sh`, before the tag is made.
4. What it can't judge is whether the text is true. So the release steps say: go through the commits since the last tag, write the
   entry from what really ships, and show the user the wording before tagging.

The template, the hook and the release steps are in the kit, 0.13.10 (branch `claude/project-thread-gvyasf` there, on top of PR 3).
