# Set aside: the XP level-up finales (2026-12-17)

The user dropped the three level-up finales (1h: Forge strikes, Lit fuse, Boiling over, "In turns") before 1.5.x
shipped: too much next to the coming Ascension / Cinematic level-up moments. A plain, calm transition of the bar
into the next level is being designed instead (docs/leveling.md).

- `XPLevel.lua` the finales as built (hooked in through `X.onLevelEnd` in XPBar.lua, which now returns nil: the plain
  rollover). Its rested touch "Marker lands" (the pip knocked loose, flying to the fresh bar) lived in XPRest.lua
  (`R.LevelEnd`, LUpdate/Pip): removed with it; see git history before 2026-12-17.
- `Media/XL*.ogg` finale sounds, `XRM.ogg` the marker's landing, `XPBubble.tga` (tools/gen_textures.lua writes it
  here).
- `Media/XRN1-4.ogg` the resting notes, dropped the same day (the user: annoying over hours in a city).

Not loaded. Settings `xpFinale` / `xpFinaleTurn` may remain in saved data; nothing reads them.
