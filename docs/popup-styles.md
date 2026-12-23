# Popup styles (1.7.0): how the weapon and its text are shown

Follows the four locked landings in `docs/popups.md` (green XGL, blue XRsL, purple XPL, orange XBi). A style only draws
the item's name, line and hover; the landing plays first, untouched. Animation themes and the in-game picker come later.

The bar (user): presents well; reads clean; good use of space, no awkward empty space; useful info but not overwhelming;
stylish. In every style: dps or armor with a green up / red down arrow against what is equipped, in place of the item
level, and the plus/minus stats on hover.

## Round 1: `docs/mockups/popup-styles-r1.html`

Seven pitched in words; the user picked five (Ring inscription and Underline not picked).

| Style | At rest | On hover |
|---|---|---|
| Split title | The weapon cuts its own name in two; one-word names stand under it | Gains left, losses right, along a line of light from the tip |
| Side title | Weapon 1.28x, name beside it as large as the blade is tall | Name shrinks to a heading, stats take its place |
| Plaque | Slim dark plate, weapon sunk in a slot in its top edge | The plate opens a second part below |
| Field notes | Item on a measured line, name under it | A line draws from the item to each stat |
| War banner | Cloth in the tier's color cut to the item's size, name in pale thread | The cloth lets out more length |

- **Weapon sizes**: each weapon is fitted to a set height for its kind (dagger 0.8, sword 1, big two-hander 1.1) with a
  width limit, point on the same ground spot. The page has all three in every style.
- Split, Side and Banner show the full point once the landing has settled; Plaque and Field notes keep it sunk.

**Verdict** (user, 2026-12-23), in order: War banner (favorite: unique, the cloth texture), Side title, Split title (nice, but
it can't fit every weapon and armor type), Field notes (likes the hover, reads as a scale), Plaque (too simple). They love
that each hover is unique, and want anything that makes the stats more fun to read. Kept: War banner and Side title.

### What is compared
- Weapon: dps against the main hand. Dual wielding: a one-hander against the weaker of the two; off-hand-only against the
  off hand. A two-hander: dps against the main hand, while the hover subtracts main and off hand together.
- Ranged and wands: the ranged slot. Shields, armor and cloaks: armor.
- Rings, necks, trinkets, held off-hands: only the type, no arrow; the hover compares with the lower item level of a pair.
- Empty slot: up arrow, all stats plus. Same value: no arrow. An item the character can't use: the number, no arrow.
- Potions and materials: name and type; hovering only holds the popup.
- Known limit: a caster weapon's dps arrow can mislead; the hover shows the stats that matter.

### Can the game do it
- `C_Item.GetItemStats(link)` is documented for 1.60.x; an installed addon that supports 16001 reads dps
  (`ITEM_MOD_DAMAGE_PER_SECOND_SHORT`) and armor (`RESISTANCE0_NAME`) from it. `GetInventoryItemLink` is used in
  `LootFeed.lua` already.
- **Unconfirmed in game**: that the dps key comes back for this client's weapons, and the exact stat keys. Check with
  `/dump C_Item.GetItemStats(GetInventoryItemLink("player", 16))`.
- Damage range and speed are not in it, so no style uses them.
- **Unconfirmed**: measuring and fitting real weapon models to a set height (checked in a separate thread).

### Found on the way
The locked purple in `popup-r11.html` still has a 17 px screen shake and a zoom in its `cam()`. This page leaves it out,
as the user ruled out screen shake; drop it in the build too.

## Round 2: `docs/mockups/popup-styles-r2.html` (awaiting the user's verdict)

Four new ones from five pitches (Merchant's scales not picked), next to the repaired War banner and Side title.

| Style | At rest | On hover |
|---|---|---|
| Tavern sign | Oak boards strapped with iron, on two chains; the item in a niche, the name carved. Drops, then swings out | A plank drops on chains for each stat, painted green or red |
| Smith's tag | Leather tag on a cord tied to the item, name burned in. The smallest | Flips over; the stats are stamped on the suede side |
| Explorer's journal | Torn cream page, the item on a wash of its tier's color in a pencil compass, name in ink. Turns in like a page | The page folds out both ways and a quill writes the stats with arrows; losses crossed out |
| Bounty poster | Brown notice nailed up, printed frame and rays, name in block letters set to one width | A slip per stat, each sealed with a wax stamp; they drop off on closing |

- **Icons and 3D items share one layout.** Every style frames the item itself (niche, cord, wash, printed rays), so an icon
  looks finished too. Helms never load as a 3D item model in the game test (`docs/popups.md`, "Item sizes"), so they are icons here; shoulders are 3D.
- Purple: the four new objects wait 0.1-0.22 s, so nothing covers the lightning strike.
- Up to 5 stats fit on a 720-high screen with the longest name (Tavern sign tightens its planks for it).
- In the game: wood, leather and paper become our own generated textures; the flip, page turn and fold-outs are width scaling,
  the writing is a clip frame, chains and planks are rotated textures.

**Repaired.** War banner: seam where the tail joins the cloth, box-shaped shadow under the notch, a leftover roll line when
unrolling, text not moving with the cloth, the blade hanging with a flat end, the blue beam ending in a hard edge, the
ground ring crossing in front of the cloth. Side title: the name overlapping itself on hover (now it wipes into the blade and the
heading wipes out), the line crossing letters, the line sliding through the stats.
