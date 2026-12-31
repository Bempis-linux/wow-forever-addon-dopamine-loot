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

Paste with the editor in Markdown mode. The user picked a clean page on 2026-12-31: short paragraphs under plain headings, no emoji, bullets or
tables, and one small emblem of our own beside each feature. The page changes on major releases only: "New in" is replaced with
that release's highlights, and "Coming next" is kept in step with the 1.x milestones on GitHub. It always ends with the
line that a comment on the CurseForge page works too.

The emblems are `docs/curseforge-emblems/*.png`, made by `tools/curseforge-emblems/export.js` at the size they show (34 px),
since Markdown can't resize them. Their links name a commit, so they keep working if the files move; new art needs new links.

```markdown
**Every drop gets its moment.** Dopamine Loot gives your loot, professions and levels the visuals and sounds they deserve. Items land in style beside you, big hauls burst out of the ground, and your XP hits the bar with a punch you can feel.

Made for WoW: Forever. Type `/dl` to try everything without looting a thing.

---

## New in 1.7

Loot popups have been rebuilt, with 41 new animations across eight themes and ten new styles for the item and its name. A small triangle shows whether an item beats what you're wearing, and pointing at the popup shows the stats you'd gain or lose. New appearances now get their own moment, and each character can have its own look.

**Updating?** Your popups and settings stay as they are. The What's new window lets you try the new popups and switch with one click.

---

## What it does

### ![](https://raw.githubusercontent.com/Bempis-linux/wow-forever-addon-dopamine-loot/f7b03d1e73f2acef51101508f646abac02fd67cd/docs/curseforge-emblems/popups.png) Loot popups

Your loot lands beside you, with weapons, shields and shoulders in 3D. Every rarity from Uncommon to Legendary has its own animation and sounds. Use one theme, mix your own, or shuffle them all. Clicks pass straight through, and popups shrink to one line in a fight.

### ![](https://raw.githubusercontent.com/Bempis-linux/wow-forever-addon-dopamine-loot/f7b03d1e73f2acef51101508f646abac02fd67cd/docs/curseforge-emblems/rain.png) Loot rain

Loot three or more things, a pile of gold or a quest reward, and it all flies up from the ground. The best item comes last and lands hardest, then everything gathers into your bag. It waits until combat is over, and Escape skips it.

### ![](https://raw.githubusercontent.com/Bempis-linux/wow-forever-addon-dopamine-loot/f7b03d1e73f2acef51101508f646abac02fd67cd/docs/curseforge-emblems/gathering.png) Gathering

Pluck the herb, crack the ore, pull in the fish, cut the leather. Each has its own animation, and rare finds get a bigger one. On longer trips, a leather backpack keeps track of your haul, what it's worth and your gold per hour.

### ![](https://raw.githubusercontent.com/Bempis-linux/wow-forever-addon-dopamine-loot/f7b03d1e73f2acef51101508f646abac02fd67cd/docs/curseforge-emblems/crafting.png) Crafting and skill-ups

The cast bar becomes a ring with its own animation for each of the ten professions. Skill-ups play on a small scene made for your profession, with a big finale when you reach a new recipe.

### ![](https://raw.githubusercontent.com/Bempis-linux/wow-forever-addon-dopamine-loot/f7b03d1e73f2acef51101508f646abac02fd67cd/docs/curseforge-emblems/leveling.png) Leveling

Kills, quests and new areas all play on the game's own XP bar. When you level up, your player frame charges and bursts, and a sheet counts up everything you gained.

### ![](https://raw.githubusercontent.com/Bempis-linux/wow-forever-addon-dopamine-loot/f7b03d1e73f2acef51101508f646abac02fd67cd/docs/curseforge-emblems/bags.png) Bags

When your backpack is nearly full, it swells and creaks and shows the slots you have left. When it's full, a padlock snaps shut.

---

## Make it yours

Every feature has its own switch and its own settings page with a live preview. Sounds stay gentle and step down during long sessions, so it's still fun hours later. If you preferred the old popups, they're still there.

## Coming next

More popup themes, a new look for the loot rain, and a tally of what you've pickpocketed.

---

*Dopamine Loot saves only your settings and loot history, on your own computer. It sends nothing anywhere.*

## Ideas and bugs

Two of the new features in 1.7 came from players. [Open an issue on GitHub](https://github.com/Bempis-linux/wow-forever-addon-dopamine-loot/issues), or feel free to drop a comment on the CurseForge page!
```
