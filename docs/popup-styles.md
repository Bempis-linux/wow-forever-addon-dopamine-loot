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

## Round 2: `docs/mockups/popup-styles-r2.html` (judged 2026-12-23)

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

**Verdict.** War banner's fixes are good. The new four feel too big and too busy, and the Tavern sign's drop "takes away from
the moment" the weapon just had. Order: Bounty poster, Journal, Tavern sign, Smith's tag. Liked: the hovers of the poster and the
journal, and the old Field notes pointer lines. Tavern sign and Smith's tag are set aside.

**Two rules from it, for every style from now on:**
1. **One impact only.** The landing is the show. The style fades in quietly afterwards: no drop, no bounce, no entrance sound.
2. **Small and calm until you hover.** At rest: the item, its name and one short line. All the fun is in the hover.

## Round 3: `docs/mockups/popup-styles-r3.html` (judged 2026-12-23)

The page opens at the real size on screen (1280x720); the close-up is an option. Side title is unchanged, as a reference.

| Style | At rest | On hover |
|---|---|---|
| Bounty poster | A 218x76 torn strip under the item, the rest rolled up at its foot | Unrolls; the type as a heading, then a wax seal per stat in two columns |
| Field notes | No box: item, name, one line on a breath of shade | A pen line per stat runs off the item, the number counts up |
| Explorer's journal | One 182-wide page (wider only for a wide item), calmer wash and compass | Side notes slide out, only as tall as their rows; the quill writes |
| War banner | Same design, about 196 wide; fades in, no unrolling | As before: lets out more cloth with the stats |

- **Long names never make anything grow**: the name gets a box of a fixed size, takes one or two lines and shrinks to fit.
- The one short line is the number and its arrow (the type for rings and trinkets); the type moved into the poster's hover.
- **Waits after the landing** before the fade (0.4-0.65 s long): Uncommon 0.16 s, Rare 0.34, Epic 0.42, Legendary 0.3.
  Journal on Epic waits 0.78 s, because the pale page made the last lightning marks look like scribbles.
- Checked with film strips of each landing with and without every style: the new ones start only after the burst.
- A backing hides the item's glow at its edge, so the glow shrinks to the page or cloth as that fades in.
- In the game: strip and page are our own generated textures; the unroll is a clip frame, the seals and stamp textures, the
  pen lines drawn with Line objects revealed one piece at a time.

**Verdict.** "Very nice". Field notes is the favorite clean style and stays as it is; the journal is a nice improvement; War banner is
"really cool". Out: the "compared with" text (clutter), arrows with a stem (use triangles), Side title's short underline
(reads as a glitch). Fix the pointer line that ran flat into a kink. Worry: how the journal and the banner look with several popups up.

## Round 4: `docs/mockups/popup-styles-r4.html` (judged 2026-12-23)

- "Compared with" and the stemmed arrow are gone from all five; an upgrade is a green triangle up, a downgrade a red one down.
- **Field notes lines:** the notes are placed first, and each pin sits 20 px below its own note, so every line leaves the item level,
  climbs and levels out in the same curve. Only small items, where pins must crowd, climb more. On a thin blade the right side
  steps up 14 px, so two pins never touch.
- **Side title** has no rule at rest or on hover.
- **Several at once.** Today (`Popup.lua`) the newest takes the first place, older ones slide down whole, 2 at once by default.
  - *All whole* (as today): on a 720-high screen three journals or banners run into the action bar or off the screen.
  - *Only the newest whole* (recommended): an older popup folds into a 232x40 strip of its own material (icon, name in a fixed box,
    triangle) as the next one starts to land. Hover opens it to its stats. The strip can also be the compact one-line popup that
    low loot and combat already use.
  - Whatever you open stays open until the mouse has left the whole stack for 0.3 s, so nothing slides out from under it.

**Verdict.** Strips are in: only the newest popup stays whole.

**LOCKED (2026-12-23): Field notes, Bounty poster, Explorer's journal, War banner**, as in `popup-styles-r4.html`. Don't change their
look; later work builds new versions beside them. Side title is redesigned (its r4 version stays in that file).

## Round 5: Side title as the big bold name; a polished Bounty poster beside the locked one (verdict open)

Page `docs/mockups/popup-styles-r5.html`, sources in the project files under `styles-src/r5/`.

- **Side title:** the name is the whole design. Solid letters (dark edge, a solid side, a lit face) set as one block of one to
  four lines, each scaled to the block's width, up to a cap. The block has a fixed box per rarity (212x66 Uncommon to 290x102
  Legendary), so a long name gets smaller lines, not a bigger popup; a name with a comma breaks there. No shadow behind it: the
  edge makes it readable on bright, dark and grass. Hover: the block steps back to about two thirds and the stats are set
  under it in the same solid letters, one per beat, the labels closing up as they arrive. In game: FontStrings with an
  outline plus offset copies for the side.
- **Bounty poster, polished** (`poster2`; the locked one is untouched): the weapon's point goes through the parchment, icons
  and shoulders get a small nail; the seals squash as they are pressed and carry a triangle, with the number in ink
  beside them (so it keeps its decimal); the bottom edge drops a little too far, settles and curls, and the notice swings a hair.
- **Epic waits:** Side title .66 s, polished poster .8 s, because the last lightning still crossed them earlier.

## Round 6: every style on one page

Page `docs/mockups/popup-styles-r6.html`, sources in the project files under `styles-src/r6/` (one core for all nine; replaces
the separate hovers page for comparing). Nine versions: Field notes, Side title, Bounty poster (locked and polished), Explorer's
journal, War banner, Embers, Vault lock, Power bars. "All side by side" scrolls; "Showing" switches styles off so the rest
sit next to each other. Every style has its one-line strip for older popups, and "An empty slot" is a third comparison.

Changed in the last three while merging (their own thread's files are untouched):
- On Epic they wait until the lightning is gone (Embers .6 s, Vault lock and Power bars .7 s; other rarities as the calm styles).
  They started inside the burst before, against the one-impact rule.
- Vault lock: with several popups up the tray opened empty (the stack and the dials used the same field, `P.dy`; now
  `P.dialY`). Dials land sooner (first at .42 s, then every .13 s), and its strip is 40 high.
- Embers: more space between the two lines of a long name. Power bars: a slightly taller name area, and an item without a dps or
  armor number gets its first stat's label beside the bar, not on it.

### Where a "new appearance" could sit (1.7.0 transmog; nothing drawn yet)

| Style | Place | Fit |
|---|---|---|
| Field notes | a short line under the dps line; on hover, one more note on a pointer line | fine, but one more line of text |
| Side title | on the dps line, to its right, where the block leaves free width | good |
| Bounty poster (both) | a stamp on the notice's upper corner, beside the pin | very good |
| Explorer's journal | a stamp or sketch mark in a page corner; on hover, a side note | very good |
| War banner | a small badge on the rod, or stitched beside the roundel | very good |
| Embers | only beside or under the dps line | tightest: no surface to put a mark on, and more loose text spoils it |
| Vault lock | the plate's lower corners, either side of the dps line, as a small lit stone | good |
| Power bars | a small badge on the portrait ring, as unit frames do | very good |

In the strips there is room for one small mark between the name and the triangle, if the name gives up about 20 px. No style
lacks a place; Embers is the only weak one.

**Verdict (2026-12-23).** Very good polish; strips in each style's own material "very nicely done" (leave them). Vault lock "really
really cool", wants a treasure chest. Embers' animation liked, unsure about the curved name. To fix: a hard line on Rare, closing a
hover far too fast in every style, weapons that look cut off or stuck in the ground, the weapon under the Power bars ring, a Power
bars frame that is "too shiny and off theme maybe", and the Side title's letters. Picked for Side title: Brushstroke and Storybook letter.

## Round 7: the fixes, two new side titles, a chest

Page `docs/mockups/popup-styles-r7.html`, sources in the project files under `styles-src/r7/`. New test item: a sword that points up.

**Fixed everywhere**
- **Hard line on Rare:** the landing's blue cooling light was clipped to a box over the lower 45% of the item, and the light column
  behind it was a plain rectangle. The light now fades upward, the column has soft sides. The light also no longer
  touches an icon's black edge, which drew a pale line around it. In game: light the icon's picture, never its border.
- **Weapons whole:** all four landings hid the weapon's lowest 9 px (Uncommon, Rare) or 13 px (Epic, Legendary) until the name
  came in. Nothing is hidden now; the hits are the same. In game: no clip on the model at all, and no style may cover a weapon or
  count on its point being down.
- **Closing is its own movement** (.7 s, .3 s when it had barely opened): the stats fade first, then the object folds back. It
  never plays the opening backwards. Leaving halfway closes from there; coming back picks up where it was. Folded strips close in .42 s.

**New or changed styles**
- **Brushstroke** (`brush`): one stroke in the rarity's paint from behind the item, the name on it in cream; hover: a dark
  stroke comes back the other way with the stats in two columns. The paint is solid to just past the text, then frays. In game: a
  few shipped stroke textures (white, tinted), stretched in three parts so the ends keep their bristles, revealed by a
  ragged mask that slides along; stats fade in as it passes.
- **Storybook letter** (`story`): a carved block, one size for every letter, with one sprig in two corners; the big letter is a
  Morpheus FontString on top, so any letter works, "The" included; it is scaled down only for wide ones (M, W). The rest of
  the name fits a fixed box. Hover: a vine grows down and each stat opens as a leaf, green up or red hanging. In game: one block
  texture per rarity (or one, tinted), a vine texture revealed by a mask, one leaf texture tinted, turned and scaled. The
  title stays where it is on hover.
- **Bounty, polished:** hangs from a cord that runs up behind the item. In game: two cord textures below the model.
- **Vault lock:** the item stands on the plate's brass foot instead of in a slot.
- **Treasure chest, Embers with a straight name, Power bars in forged iron, carved slate and the addon's own panel** come from
  the hovers thread (`docs/popup-styles-hovers.md`, round 3). After the design review the chest's wood is calmer and darker behind
  the name, its brass duller, and its embers stay under the stats.

**Verdict (2026-12-23).** Kept: Storybook letter ("a good save"), Power bars with the addon panel, and the locked Bounty poster, not the
polished one. The Treasure chest is "a big miss"; a chest is still wanted, but a different one. Concern: empty space on the papers
(Bounty and Explorer's journal), to be filled without making them busy; the user's own ideas are accents on the paper such as an ink pot,
and a quill that rests on a corner of the journal and moves from there on hover.

**LOCKED (2026-12-23): Storybook letter and Power bars (addon panel)** join Field notes, Bounty poster, Explorer's journal and War
banner. The frozen copy is `locked/r7/` in the project files (its README names the file of each).

- Not mentioned, so read as follows until the user says otherwise: Storybook wins over Brushstroke, and Embers goes on with the
  straight name.
- Set aside, sources kept: Brushstroke, polished Bounty, curved Embers, the iron and slate Power bars, this chest.

**Also LOCKED (2026-12-23): Vault lock**, as in round 7, with the small brass stand (user: "Yep"). It is in `locked/r7/` too.

## Round 8: the papers with less empty space (`docs/mockups/popup-styles-r8.html`)

The locked Journal and Bounty stay as they are; each has two new versions beside it. Sources: `styles-src/r8/` in the project files
(`papers.js`; `journal.js` and `poster.js` only gained hooks). The new chests are made in the hovers thread.

- **First, in all four, the paper is trimmed** to what is on it. That alone removes most of the empty space.
- **Journal, quill** (`journalq`): an ink pot with the quill on the bottom right corner. On hover the quill writes the stats, lifts off
  the page and is back in the pot. Two pencil sketches in the margins: the item's height, and hills (a fern on short items).
- **Journal, quiet** (`journals`): a turned-down corner, a second fold that ends above the name, one ring of a cup.
- **Bounty, stamp** (`posterq`): the brass stamp stands on the corner, presses each seal, lifts away and is back.
- **Bounty, quiet** (`posters`): one printed border line, two nail holes, one fold in the gap above the type.
- **Pace:** stats start at 0.16 s and follow every 0.13 s (locked: 0.19 and 0.14 to 0.19), so four are there by about 0.75 s.
- **Tried and left out:** the faded crest behind the seals (it ran behind the stat names and smudged them), an ink ring and dots on the
  quill version, a double border, folds through the text.
- **In game:** pot, quill and stamp are one texture each (the pot in two, so the nib goes in behind the rim); sketches, ring, corner,
  border and holes are part of the paper or small textures on it, placed from its corners because the paper's width follows the name.
  On short pages the slips sit 9 px higher and the feather leans out, so it never covers a stat.
- Strips for older popups are the locked ones, unchanged.

**Verdict (2026-12-23).** "For both, I like the quieter options. I think it looks nice. I'm on the fence for the quill."
- **LOCKED: Bounty, quiet** (`posters`). It replaces the earlier locked Bounty, whose source is kept. Frozen in `locked/r8/`.
- **LOCKED: Journal, quiet** (`journals`), after a second look ("Yes"). It replaces the earlier locked Journal, source kept. The quill still
  writes the stats on hover; the ink pot was the darkest thing on the page and pulled the eye from the weapon.
- Set aside, sources kept: Journal with the ink pot, Bounty with the stamp.

## Locked set (2026-12-24)

Ten styles, frozen in `1.7.0/popups/locked/` in the project files (its README names the folder, file and key of each): Field notes, Storybook
letter, Bounty (quiet), Journal (quiet), War banner, Vault lock, Power bars (addon panel), **Velvet case** and **Coin strap**, and Embers with the
straight name.

- Velvet case and Coin strap: "Yeah lets keep both screw it i like customization". Built in the hovers thread
  (`docs/popup-styles-hovers.md`, round 5). Banded planks is set aside.
- Embers with the straight name is settled unless the user objects: they have not answered about it.
