# Popup styles with playful hovers (1.7.0)

`docs/mockups/popup-styles-hovers-r1.html` (sources in the project files, `1.7.0/popups/styles-src/hovers/`). Companion to
`docs/popup-styles.md` (branch `claude/project-thread-5wje6b`), which holds the comparison rules. Awaiting the user's verdict.

Rules for every style (after round 2's verdict): the landing is the only impact and the style enters quietly; at rest only
the item, its name and one short line; the fun is in the hover; the name always gets the same box (238 x 37, two lines at most).

| Style | At rest | On hover |
|---|---|---|
| Embers | No frame; 5-8 chips of the landing's light, in its color, drift by the item | Each flies off with a stat: gains rise over the item, losses go round the name and sink under it |
| Slot reels | A short brass rail between name and line | The rail widens, a window drops per stat, drums spin and stop left to right, lit green or red |
| Face-off | The equipped item as a 17 px icon ending the line | The new item steps aside, the icon grows into the equipped item; a rope with a ribbon per stat |
| Power bars | A thin bar under the line: yours against the new number | The bar becomes the first of a stack: fills to yours, then surges green or drains red |

- Timing: a hover is complete in about 0.9-1.5 s by stat count; leaving plays it backwards in 0.22 s. On purple every style waits 0.2 s more, so
  the name never sits under the strike's flash.
- Power bars: a full bar is the better of the two items, so a small stat's gain can look large. The number is the truth.
- Empty slot: Face-off shows an empty frame and the ribbons slide over unopposed; the others say nothing is worn yet.
- Critic pass applied: losses no longer cross the name, larger reel labels and thicker bars, Face-off words in one column per
  side and the worn item's name no longer dims.

## In the game
- Ordinary textures, font strings, status bars and clip frames cover all four. Brass, rope, ribbon and bar fill become our
  own generated textures. The reels are digits moving inside a clip frame; the drum's shading is a texture on top.
- **Unconfirmed:** a second item model beside the first in one popup (Face-off), its load time on hover, and its fit.
  If it loads late, the icon simply stays. Also the dps and stat keys, as in `docs/popup-styles.md`.
