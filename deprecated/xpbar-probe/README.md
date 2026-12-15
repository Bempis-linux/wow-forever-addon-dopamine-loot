# The XP bar probe (set aside 2026-12-15, for 1.5.0)

Not loaded by the addon: a developer page from the start of 1.5.0, taken out of the release so players never see it.

- `XPBarTest-1.5.0.lua`: `DopamineLoot/XPBarTest.lua` as it was. It found Blizzard's XP bar (StatusTrackingBarManager,
  the old MainMenuExpBar as a fallback), saved what it found in `DopamineLootDB.xpProbe` / `xpDiag`, played sample
  effects over the bar and had a "Diagnose" button for the fill. To use it again, copy it back into `DopamineLoot/`
  and add `XPBarTest.lua` as the last line of `DopamineLoot.toc`.
