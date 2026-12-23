# The What's new window (first shown with 1.7.0)

_Started 2026-12-23. Preparation only: no mockup yet. The user is picking the behavior and the design direction._

Asked for by the user (2026-12-23): shown "every time there is a new update and what is new", because "we are leaving the old
defaults so they wont know until they stumble into the settings". Open: only once per update, or every login until "don't show
again"; and a click on the minimap button to bring it back.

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
- The button can be hidden (setting `noMinimap`), so the window also needs a link on the first settings page.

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

**Footer:** "Ctrl-click the minimap button to see this again." [waiting for the user's pick] / "Don't show again" [same] / **Close**

Planned for 1.7.0 but with no design yet, so not in the draft: a moment for collected appearances (#2), pickpocketing totals (#1).

## For round 1 (from wow-addon-kit 0.13.8, PR 3, not merged)

- Pitch in words, the user picks, build at most four, each its own drawing, motion and sound, no shared kit between them.
- It is a real object from the game's world, not a panel with a list. Calm at rest; one impact only, and it belongs to the
  popup being shown, not to the window's entrance.
- Little text. No gilding, characters, zig-zags, lottery, ice, clouds, screen shake or impact frames.
- Judge at real size on a 768-unit screen, plus 1080. Don't echo the locked styles (Field notes, Bounty poster, Explorer's
  journal, War banner) or the game's own settings panel.
- Film strips and stills, then the mockup-critic check, fixes, and only then the user. The user is on PC: attach the .html.
- Show these states: first login after an update, after switching, several versions skipped, reopened later.
