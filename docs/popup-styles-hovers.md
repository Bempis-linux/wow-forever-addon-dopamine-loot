# Popup styles with playful hovers (1.7.0)

`docs/mockups/popup-styles-hovers-r1.html` (sources in the project files, `1.7.0/popups/styles-src/hovers/`). Companion to
`docs/popup-styles.md` (branch `claude/project-thread-5wje6b`), which holds the comparison rules. Round 1's verdict and round 2 are below; round 2 awaits the user's verdict.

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
- Empty slot: Face-off shows an empty frame and the ribbons slide over unopposed; the others only show gains.
- Critic pass applied: losses no longer cross the name, larger reel labels and thicker bars, Face-off words in one column per
  side and the worn item's name no longer dims.

## In the game
- Ordinary textures, font strings, status bars and clip frames cover all four. Brass, rope, ribbon and bar fill become our
  own generated textures. The reels are digits moving inside a clip frame; the drum's shading is a texture on top.
- **Unconfirmed:** a second item model beside the first in one popup (Face-off), its load time on hover, and its fit.
  If it loads late, the icon simply stays. Also the dps and stat keys, as in `docs/popup-styles.md`.

## Round 1 verdict (2026-12-23)
- Embers: "a really fun idea". Slot reels: cool, but wants a better kick and to read less like a car odometer or a flip
  calendar; slot themes aren't usually a favorite. Power bars: cool, but "a little too wooden", and should fit the addon's
  own bars. Face-off: cool but very loud, set aside.
- All styles: no "compared with ..." line, and triangles instead of stemmed arrows. Done in the sources, not in the round 1 page.
- Open: many of the clean styles share the same weapon + text + shadow look at rest. No redesign until the user picks a direction.

## What the Power bars should share with the XP bar
The XP bar is the game's own art with our light on it (`XPBar.lua`, `XPKit.lua`; mockup recipe in `xp-quests-r17.html`).
- Fill: one clean color, smooth and glossy from bright on top to deep at the bottom (mockup `#ab5bff` to `#571a8c`). No grain.
  The streaky tan-gold fill is what reads as wood.
- Track: near-black with a hint of the fill's color (`#110718`), square ends, thin dark notches (20 parts). No gold pill outline.
- Motion: the front eases fast (rate 22) and stays bright while it moves; a hit is a white flash with a colored bloom, and a
  shine runs over a finished bar (0.35 s). The sparks come from the same light kit.
- Color carries meaning: purple and blue belong to XP, so stat bars need another base color, with green and red for the change.

## Round 2 (2026-12-23): three styles, each with its own shape
`docs/mockups/popup-styles-hovers-r2.html`, sources in the project files, `styles-src/hovers-r2/`. The user approved the directions.

| Style | At rest | On hover |
|---|---|---|
| Embers | The name is burning letters in a shallow curve under the item, no panel, no shade; a few sparks lift off | The item steps aside, sparks fly out of the letters into one stat column beside it |
| Vault lock (was Slot reels) | Iron lock plate, name cut in and enamelled, item standing in a brass collar | A tray drops; dials spin, run past their mark, snap back and light up; the side bolts throw |
| Power bars | A unit frame: item through a portrait ring, name and one bar beside it | A bar per stat fills to yours (pale steel), then gains green or loses red |

- Legendary: the landing's fuse lights Embers' letters one by one, and pours the enamel into Vault lock's cut letters.
- Power bars scale: every stat shares one ruler (a point is the same length in each row), sized by what an item of that level can
  carry, never less than the biggest value shown. The dps or armor bar has its own ruler. A tiny change still gets 4% of the bar.
- The ring sits on the weapon's middle, on an axe's head, or low enough to cover a short weapon's tip. Icons are masked round.
- Older popups fold into a strip (`STY.x.strip` in `stack.js`): lit letters without a panel, a slim iron plate, a party-frame row.

In the game: letters are one FontString each (`FontString:SetRotation` is listed on Warcraft Wiki, not tried on Forever; without it,
only shift them up and down); the pale-to-deep blend inside a letter needs stacked clipped copies. The dials are a still base
texture plus a rotating marks texture. The ring's lower lip is a second texture over the model.

## Round 2 verdict (2026-12-23)

- Vault lock: "really really cool", and the user wondered about a treasure chest.
- Embers: the animation is liked; the user is unsure about the curved name.
- Power bars: the shape and idea are liked; the frame is "too shiny and off theme maybe", and the weapon did not pass in front of
  the emblem.
- All styles: no weapon may look cut off or stuck in the ground, since some may point up in game.

## Round 3: for the merged page

Built on the merged sources (`styles-src/r6`), saved in `styles-src/hovers-r3/`, for the styles thread's next page. Not shown on a
page of its own.

- **Treasure chest** (`chest`): a small banded chest under the item, shut at rest, its name inlaid on the front. The metal follows
  the rarity. Hover: the hasp lets go, the lid cracks and strains with light behind it, swings past its top and drops onto its stop.
  The item rides up on the lid (`P.lift`), and the stats rise out of the mouth into the lit lining, in two columns. A two-line name
  gets a slightly taller chest, so the type is never squeezed.
- **Power bars**, one layout in three materials: `frameiron` (blackened hammered iron), `framestone` (chipped slate), `frameours`
  (the addon's dark panel, gold hairline and ring). Emblem, plate and the panel that grows are one outline in one material. The
  rarity is only a thin dyed ring. The bars are flatter, with no shine sweeping over them. Everything but the text is drawn behind
  the item, and the emblem is centered on the item's middle, so it doesn't matter which way a weapon points.
- **Embers**: `embers` (curved) and `embers2` (straight) share everything but the sag.
- First tries that failed: slate with a horizontal grain read as old wood; cloudy iron read as smoke; warm brown iron read as leather.
- In game: the open lid needs its height animated (a texture whose height follows sin of the angle, the front following cos); the
  stats need a clipping frame at the chest's mouth. Not tested on Forever.

## Round 3 verdict (2026-12-23)

- Kept: Power bars in the addon panel. The coordinator goes with the straight Embers name unless the user objects.
- Treasure chest: "a big miss". Likely why: a flat front view, the name on dark wood, and a lid that opens into a plain panel.
- The user asked for all three new chest pitches, and "really like[s] the coin flip idea for stats".

## Round 4: three treasure chests

Sources in `styles-src/chests-r8/` (`chests.js`, art in `chestart.js`), built on `r7`, for the styles thread's page.

- The art is real 3D now: our own models (`docs/mockups/chest-art/*.py`), rendered with Blender's Python package (`pip install bpy`,
  no GPU needed, about 15 minutes for everything) and packed as sprite sheets. Wood, metal, velvet and light are separate layers, so a rarity is only a tint.
- **Little chest, big burst** (`chest1`): shut under the item. Hover: three rattles, the lid flies open and pushes the item up, and
  the stats fly out as light and land in a row under the name.
- **Open hoard** (`chest2`): open and heaped with gold. Hover: a coin per stat flips up, spins and lands face up beside the chest, gold
  for a gain, copper for a loss. Leaving flips them back into the pile.
- **Velvet case** (`chest3`): the item laid in a lined case seen from above, sized to the item. Hover: a drawer slides out of its side.
- The item always clears the open lid, whichever way it points.
- In game: 13 lid pictures for the burst chest, 9 for the hoard and 24 per coin fit in a few texture sheets stepped with `SetTexCoord`; the metal, velvet and light
  layers are tinted with `SetVertexColor`, the light in ADD mode. The coin's number is a FontString that has to be squashed or
  hidden while the coin turns. Not tested on Forever.

## Round 4 verdict (2026-12-24)

- The rendered 3D look is off theme for the addon. The velvet case idea is liked.
- What missed on both chests: "it just sits there i was expecting chest motifs like our vault safe not a literal chest".

## Round 5: chest parts as the popup

Sources in `styles-src/chests-r9/` (`chests.js`, all painted on canvas, no pictures), page `popup-styles-chests-r2.html`. It replaces
the rendered chests (`docs/mockups/chest-art/` is kept only as a record).

What makes the locked styles and the shipped art one family, used as the test here: seen straight on with no perspective; one material
to a piece with light from above; a thin dark outline and one inner line (a groove, stitches or a gold hairline); small brass trim;
the name and stats on the material itself; the piece does something (dials turn, cloth unrolls) instead of standing under the item.

- **Velvet case** (`chest3`): the item lies on quilted velvet in the rarity's color, its name on the leather below. Hover: the clasp
  snaps and the other half folds open to the right with the stats on its lining.
- **Coin strap** (`chest2`): a buckled leather strap holds back a heap of gold, stitched in the rarity's color. Hover: a coin per
  stat is tossed up from behind the strap, falls behind it and lands below. Gold is a gain, red copper is a loss. Coins never cross the name.
- **Banded planks** (`chest1`): painted boards in the rarity's color under two brass bands. Hover: the latches swing out, the boards
  spring apart and the stats spread out on the lining between them.
- The critic pass took out a rattle and a burst of sparks on Banded planks (a second impact), moved the case's clasp onto the leaf that
  opens, and made losses as strong as gains.
- In game: the case's leaf is a width animation; the strap is three layers (heap, coins, strap); the boards are two textures and a
  lining in a clipping frame. Not tested on Forever.
