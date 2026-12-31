# CurseForge listing

What to paste into the CurseForge project form, written against CurseForge's Moderation Policies
(support.curseforge.com, article 9000197279) and "How to pass moderation review" (checked 2026-11-05).

| Field | Value |
|---|---|
| Name | Dopamine Loot |
| Project ID | 1784686 (`## X-Curse-Project-ID` in the .toc; uploads need the `CF_API_KEY` repo secret) |
| Game / flavor | World of Warcraft, **Forever** (game version 1.60.1; the packager tags the file itself) |
| Categories | Bags & Inventory (main); Audio & Video; Miscellaneous |
| License | MIT |
| Source | https://github.com/Bempis-linux/wow-forever-addon-dopamine-loot |
| Issues | https://github.com/Bempis-linux/wow-forever-addon-dopamine-loot/issues |
| Avatar | 400x400 PNG, original art (picked from `docs/mockups/avatar.html`) |
| Screenshots | take in game: a Rare/Epic popup, a loot rain mid-air, the Loot rain settings page |

## Summary (one sentence, shown in search results)

(Live on CurseForge, as written there by the user:) A fun addon that uses visuals and sounds to spice up
simple looting and quest rewards.

(First draft:) Turns every drop into a small celebration: items pop up turning in 3D, and big hauls burst from the
ground as a rain of loot and coins.

## Description

Paste with the editor in Markdown mode. The "What's new" block at the top is replaced on each minor release (1.x.0) with that release's highlights (small minor releases may share one: 1.5 and 1.6 do); patch releases (1.x.y) leave it. The "Coming next" block below it is updated whenever the focus changes (keep it in step with the 1.x milestones on GitHub).

```markdown
# ✨ Loot that feels like loot ✨

Every drop gets its moment. Items **land in style** beside you, big hauls **burst out of the ground** as a rain of loot and coins, your professions get their own little shows, and your **XP and level-ups land on the game's own UI** with a hit you can feel.

---

## 🆕 What's new in 1.7: new loot popups

- 🎁 **41 new animations in eight themes:** every rarity from Uncommon to Legendary lands its own way, with its own sounds.
- 🎨 **Ten new styles** for the item and its name, from inked field notes to a cloth war banner.
- 🔺 **Better or worse at a glance:** a triangle shows if it beats what you're wearing. Point at the popup to see the stats you'd gain or lose.
- 👗 **New appearances:** collect a new look and the popup says so. Looks you get without the item slide in on a clothes rail.
- 🧙 **Per character:** give each character its own theme and style.
- ⚙️ **New settings pages:** one page per feature, with a live preview.
- 📐 **XP effects anywhere:** move and size them to fit another addon's XP bar.

**Updating? Your popups and settings stay as they are.** A What's new window lets you try the new popups and switch with one click. Full notes in the changelog.

---

## 🔭 Coming next

- 🎁 More popup themes.
- 🌧️ A new look for the loot rain.
- 🥷 **Pickpocketing gains:** what you've pickpocketed and what it's worth.
- 🐞 Bugs you've reported, and other requests as they come in.

Later: reputation and a dungeon recap.

Got an idea? [Open an issue on GitHub](https://github.com/Bempis-linux/wow-forever-addon-dopamine-loot/issues).

---

## 🎁 Loot popups

- 🗡️ **The real item, in 3D:** weapons, shields and shoulders show as 3D models. Everything else, helms included, shows as its icon.
- 🌠 **Eight themes:** From the Sky, Burning Legion, Old Gods, Elemental, Ravens, Uldum, Pirates and Grand Voyage. Use one, mix your own per rarity, or shuffle them all.
- 🎨 **Ten styles:** Field notes, War banner, Storybook letter, Vault lock, Power bars, Velvet case, Coin strap, Bounty, Explorer's journal and Embers, each with a live preview.
- 📚 **Several at once:** older popups fold into one line under the newest.
- 🤫 **Out of your way:** clicks pass straight through, point at a popup to keep it, and in a fight it stays to one line.
- 🕰️ **Liked the old ones?** They're still there, with all eight of their styles.

## 🌧️ Loot rain

- 💥 **Big hauls explode:** loot three or more things, a pile of gold, or a quest reward, and it all flies up from the ground: as a **Fountain**, a **Quick burst** or a **Big bang**.
- 🏆 **Best for last:** the best item waits a beat, flies highest and slams down, harder the rarer it is.
- 🪙 **Coins that shine:** silver merges into gold, and a tally counts your money up above the bag.
- 🔦 **Beams and names** over Rare and better; gray junk lands dull and heavy.
- 🎒 **Clean finish:** everything gathers into your bag, one by one or in one quick vacuum.
- ⚔️ Waits until combat is over. **Escape** skips it.

## ⛏️ Gathering

- 🌿 **A moment for each profession:** pluck the herb out of the ground, crack the ore out of its stone, pull the fish out of the water on a springing rod, cut the leather.
- ✨ **Rare finds** get a bigger version: the ground heaves before the herb pops, the stone bursts, the rod bends double.
- 🎒 **The loot window:** once you're really gathering, a leather backpack catches each gather in a pocket per profession, with what the haul is worth and how long you've been out. Your tools hang on it, a lantern lights it at night, and the ledger shows your gold per hour and your best. Minimize it into a little pack; the **minimap button** shows or hides it.
- 🎵 It all **calms down by itself** on long farming runs.

## ⭐ Leveling

- ⚔️ **On the game's XP bar:** kills strike it, quest turn-ins burst and pull their XP back in, every 10% throws up sparks, new areas make it breathe, and a level-up rewinds it into your next level.
- 💤 **Rested XP** gets its own blue touches: in an inn, on rested kills, and when it runs out.
- 🆙 **Level-ups:** your frame charges up and blows, gold strikes your bars, and a sheet counts up what you gained.
- 🔁 **Made for hours of leveling:** quick, compact, and the sounds stay gentle and step down while you grind.
- ↕️ Works with the bar at the bottom or the top of the screen.

## 🔨 Crafting and skill-ups

- 🧵 **Crafting rings:** while you craft, the cast bar becomes a ring in your profession's color with its own animation for all ten professions, landing when the item is made.
- 📦 **Create All** drops each item onto the shelves of a small workshop corner under the profession window, which grows with the batch. Long batches stay calm: the sounds step down after the first item.
- 📈 **Skill-up scenes:** your new skill on a bar that's a little scene for your profession, with something happening on every point and a big finale when you reach a new recipe. Prefer it plain? Pick the **simple bar**.
- 🌱 Reach a new herb or ore and it **shows you what you can gather now**; after a crafting skill-up it tells you when a recipe changed color.

## 🎒 Bags and the side column

- 🎒 **Bulging bag:** nearly full, your backpack swells with each item, sags and creaks, and shows the slots left. Full, items bounce off and a padlock snaps shut.
- 📋 **Side column:** small finds (and everything during a fight) list as rows under "Picked up" and leave after a few seconds.

## 🔊 Sounds

- A sound per rarity, picked **by ear** from the game's own sounds, plus our own chimes, coins and thuds that **climb in pitch** as the loot keeps coming.

## ⚙️ Settings

Type **`/dl`** (or Options › AddOns › Dopamine Loot). Every feature has its own switch on the first page, and every page has a **live preview** and a test on your screen, so you can see it all without looting a thing.

| Page | What's there |
|---|---|
| **Dopamine Loot** | every feature on or off, move frames, sound |
| **Loot popups** | theme and style, an animation per rarity, when and where they show, settings per character |
| **New appearances** | the mark on popups and the clothes rail |
| **Loot rain** | when it rains, the animation, where it flies from, every effect |
| **Loot window** | the backpack, the small-finds rows, the minimap button |
| **Gathering**, **Crafting**, **Skill-ups**, **Bulging bag** | each with its own switch, tests and preview |
| **XP bar**, **Level-up** | tests, and where the effects play |


---

- 🎮 Made for **WoW: Forever**
- 🔒 Saves only your settings and loot history, on your computer. Sends nothing anywhere, prints nothing to chat.
- 🐞 Bugs and ideas: [open an issue on GitHub](https://github.com/Bempis-linux/wow-forever-addon-dopamine-loot/issues)
```
