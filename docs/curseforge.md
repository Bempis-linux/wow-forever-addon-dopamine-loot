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

Paste with the editor in Markdown mode. The "What's new" block at the top is replaced on each minor release (1.x.0) with that release's highlights; patch releases (1.x.y) leave it. The "Coming next" block below it is updated whenever the focus changes (keep it in step with the 1.x milestones on GitHub).

```markdown
# ✨ Loot that feels like loot ✨

Every drop gets its moment. Items pop up beside you **turning in 3D**, big hauls **burst out of the ground** as a rain of loot and coins, and your professions get their own little shows.

---

## 🆕 What's new in 1.4.0: the professions remaster

- 🔨 **Crafting rings:** while you craft, the cast bar becomes a ring in your profession's color with its own animation for all ten professions.
- 📈 **Skill-up scenes:** every profession's skill-up bar is a little scene, with a big finale when you reach a new recipe (a mine blast and an ore cart for Mining).
- 🌿 **Gathering moments:** pluck the herb, crack the ore out of its stone, pull the fish out of the water, cut the leather, each with a rare version.
- 🎒 **The loot window:** a leather backpack with a pocket per profession, your tools, a lantern at night, a ledger with gold per hour, and a minimap button.
- 🧺 **Create All:** a small workshop corner under the profession window that grows with the batch.

Full notes in the changelog.

---

## 🔭 Coming next

**Working on now: 1.5.0**

- ⭐ **Leveling:** XP gains light up your XP bar, and leveling up gets a proper moment.
- 🏰 **Dungeon recap:** a summary of your run.
- 🥷 **Pickpocketing gains:** a session list of everything you've pickpocketed and what it's worth.
- 👗 **Collected appearances:** a moment when you collect a new appearance.

The old designs stay available as options. Got an idea? [Open an issue on GitHub](https://github.com/Bempis-linux/wow-forever-addon-dopamine-loot/issues).

---

## 🎁 Loot popups

- 🗡️ **The real item, in 3D:** weapons, shields, helms and shoulders turn beside your character; everything else shows as a tilting card.
- 🎨 **Eight styles:** Relic, Beam, Banner, Splash, Aura, Achievement, Rune decode and Forged letters, each with a live preview.
- 💎 **Arrivals by rarity**, your pick for each: fireflies or an emerald flare for green, a sapphire flare or an aurora for blue, an implosion, eclipse or starfall for purple. A **Legendary** dims the screen and a comet streaks down before a supernova.
- 🤫 **Out of your way:** clicks pass straight through, hover a card to keep it, and in a fight it stays small.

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

Type **`/dl`** (or Options › AddOns › Dopamine Loot). Every feature has its own switch on the first page, and every page has **Test buttons**, so you can see it all without looting a thing.

| Page | What's there |
|---|---|
| **Dopamine Loot** | every feature on or off, move frames, quick tests |
| **Popups** | style, size, placement, the 3D item, with a live preview |
| **Arrivals** | how each rarity arrives |
| **Loot rain** | when it rains, the animation, where it flies from, every effect |
| **Sounds** | the sound for each rarity |
| **Loot window** | when the backpack opens, its size and sounds, the tools, worth from vendor or auction prices, the minimap button |
| **Professions** | gathering, the Create All pile, the skill-up bar look |

---

- 🎮 Made for **WoW: Forever**
- 🔒 Saves only your settings. Sends nothing anywhere, prints nothing to chat.
- 🐞 Bugs and ideas: [open an issue on GitHub](https://github.com/Bempis-linux/wow-forever-addon-dopamine-loot/issues)
```
