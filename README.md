# Dopamine Loot

Loot that feels like loot. A World of Warcraft addon for **WoW: Forever** (Interface `16001`).

- **Loot popups**: each item you loot lands beside your character with an animation for its rarity. Eight themes (From
  the Sky, Burning Legion, Old Gods, Elemental, Ravens, Uldum, Pirates, Grand Voyage), or shuffle them all. Weapons,
  shields and shoulders show in 3D, everything else as its icon. Ten styles for the item and its name, from Field notes to
  Embers; point at one to see the stats you'd gain or lose. The popups from before 1.7.0 are still there.
- **New appearances**: collect a new look and its popup says so; looks you get without the item come in on a clothes rail.
- **Loot rain**: loot several things at once, a pile of money or a quest reward, and it all bursts up and
  settles: as a Fountain, a Quick burst or a Big bang from the middle of the screen. The best item gets a
  finale and slams down, harder the rarer it is. Coins merge into silver and gold, Rare+ items get a light
  beam, everything gathers into your bag (one by one, or in one quick vacuum) and a money tally counts it
  up above the bag.
- **Sounds**: a sound per rarity (the game's own, picked by ear) plus soft thuds, a pouch and coins for the
  rain, moving gently in pitch as the loot keeps coming.
- **Gathering**: every herb, ore, fish or skin bursts where you gathered it, with its own sound, and flies
  into a harvest window that tallies the session by profession (pace, worth, full stacks). Rare finds get
  their own moment. It calms down by itself on long farming runs.
- **Crafting**: while you craft, a small touch of your profession plays by your cast bar (punches in a
  leather strip, a potion boiling over, stitches and a snip, gears, a sizzle and a flip, hammer taps, runes,
  a green plus) and lands when the item is made. A Create All drops every item into a growing pile under the
  profession window.
- **Skill-ups**: a banner with your new skill and a bar toward what's next, made of the profession's
  material with a little tool that moves (or a simple bar, if you prefer), and a reveal when you can gather
  something new.
- **XP bar**: your XP lands on the game's own XP bar: a shooting star for each kill (a volley for a pull), a
  burst that's pulled back in for a quest turn-in, a wall of sparks at every 10%, a soft breath of light
  when you discover an area, and a level-up that rewinds the bar into your next level. Rested XP gets its own
  blue touches (in an inn, on rested kills, when it runs out).
- **Level-ups**: your player frame charges up and blows, gold strikes its bars, and a sheet grows under it
  with your new health, mana and stats counting up and your talent point stamped in.
- **Bulging bag**: when your bags are nearly full, the backpack button swells with each item and creaks;
  when full, items bounce off a padlock.
- **Side column**: small loot lists as rows under "Picked up" instead of popping up. Popups, the column and
  the skill-up banner can be dragged where you want them (Move frames).

It stays out of the way: common loot and loot in combat come as one compact line, clicks pass through
the popups, and the rain waits until the fight is over.

## Install

Download `DopamineLoot-v<version>-forever.zip` from the
[releases](https://github.com/Bempis-linux/wow-forever-addon-dopamine-loot/releases) and unzip it into
`World of Warcraft\_forever_\Interface\AddOns\`, so that you have `AddOns\DopamineLoot\DopamineLoot.toc`.
Then restart the game (or `/reload` if it is already running).

## Use

Type `/dl` (or go to **Options > AddOns > Dopamine Loot**). The first page switches each feature on or off, moves the frames
and sets the sound. Every feature has its own page with its settings, a live preview and a test on your screen. Loot popups
can have their own settings per character. `/dl new` shows what's new in this version.

## Bugs and ideas

Open an issue on GitHub. Say what you looted and what you saw (a screenshot helps), and paste any Lua
error (BugSack shows them).

## Development

Built with the [wow-addon-kit](https://github.com/Bempis-linux/wow-addon-kit) Claude Code plugin. Design
and roadmap: [docs/plan.md](docs/plan.md). Releases are built by the BigWigs packager
(`.pkgmeta`, `.github/workflows/release.yml`) when a `v*` tag is pushed. MIT license.
