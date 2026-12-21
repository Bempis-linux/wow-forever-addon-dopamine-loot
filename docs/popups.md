# Popup remaster (1.7.0, with #2 collected appearances)

_Workstream doc. Started 2026-12-21 (kickoff, `wow-design-kickoff`, kit 0.11.0). Plan: `docs/release-1.7.md`
section 5.1. Mockup contract: `docs/STATE.md`. The appearance moment gets its own kickoff after the popup is locked._

## Where the popup is today (built 0.3 to 1.2, before the current process)

- **8 styles**, all choices on the Popups page: Relic (default: the item on a soft glow, name below), Beam (a cone of
  light from a disc), Banner (a ribbon with a diamond emblem), Splash and Aura (a slanted banner slashing in, wisps),
  Achievement (the Capsule: an emblem opening into a rounded bar), Rune decode (letters flicker from runes), Forged
  letters (each letter struck white-hot). Files: View.lua (1,078 lines), Styles.lua, Popup.lua, Arrivals.lua, Look.lua.
- **Rarity** works as an arrival layered on whichever style: Rare a spark burst, Epic adds star4 glints, Legendary
  more of both, two shockwaves and embers (`popups.html`). Poor/Common and most Uncommons come **compact** (one line),
  which the Picked up feed turns into rows. Time on screen grows with rarity. Items sway; Epic+ turn once first.
- Placement (`placement.html`): right of the character, two at once, clicks pass through, compact in combat.

## What was tried before (don't re-pitch unless asked)
- Halo lens style (dropped 0.4.7). Toast style with the game's loot-toast art (set aside 0.4.14, `deprecated/toast/`).
- Brush stroke and Ember burn-in styles (dropped 2026-11-09). Body armor on a mannequin in the popup (dropped
  2026-11-04: probed, didn't look right; note the appearance moment may revisit a mannequin with `DressUpModel`).
- Card flip on click (lottery feel; the taste file now rules lottery metaphors out). Our synthesized arrival sounds
  ("artificial": replaced by game sound kits plus our own chimes).

## The quality bar (open before round 1)
`levelup-2b-r14.html` (the locked 2b hit), `popups.html` Epic arrival, `alchemy.html`, `tailoring.html`,
`skillup-p2.html`, `gathering-p2.html`, `xp-kills-p2.html`, `xp-quests-r17.html`. Layered additive light, hot cores in
blooms, glints, streaks, springs (`wow-animation-craft`).

## The brief (five lines, draft)
1. **Element and space:** the loot popup, right of the character mid-screen, up to two at once; the Picked up rows
   above, the XP bar and level-up sheet elsewhere. Seen on every Uncommon+ drop: thousands of times.
2. **Fantasy:** "something good just dropped and it's mine": the item lands in front of you with weight. Ruled out:
   lottery reveals, gilded filigree, characters, zig-zags.
3. **What carries the moment:** the item (its 3D model or icon) and its rarity; the name in Morpheus.
4. **Neighbors not to echo:** the loot rain, the gathering moments, the level-up Edge strikes, the XP kills. Share
   the golds, not shapes or motions.
5. **The bar to clear:** the pages above, not today's popups.

## Kickoff decisions (asked 2026-12-21, answers go here)
- **Which styles stay (user, 2026-12-21): one new popup.** Round 1 pitches four new whole popups; one is locked and
  built. The 8 old styles are not redesigned: they stay as they are behind an **"Old popups" switch** on the Popups
  page (the page shows the old style picker when it is on).
- **Upgrades keep their popups (user, 2026-12-21):** players who already have the addon stay on the old popups and
  their settings until they switch to the new one themselves; new installs get the new popup. Build: a settings
  version check at load (existing DopamineLootDB = old popups on).
- **In-game "What's new" (user, 2026-12-21):** a What's new window in the game after an update shows what the
  release can do (the new popup with a Try it button) without changing anyone's settings. Its own small design
  part, after the popup lock.
- **How rarity tiers work (user, 2026-12-21): a ladder built into the design.** One popup with a ladder by rarity, sized for how often
  each tier plays (Uncommon compact and quick, Rare fuller, Epic a real hit, Legendary the showpiece), instead of
  the same arrival bolted onto any style.
- **Framing (checkbox questions still to ask at round 1):** the feeling (landing with weight / unveiling / forging /
  a trophy placed); whether the 3D model stays the centre; sound per tier (game kits vs. our own, sound fatigue).

## Hand-off to the rounds (`wow-design-rounds`)
- Fresh page `docs/mockups/popup-r1.html` from the kit template; option A = today's Relic + Epic arrival copied
  unchanged as the reference; B, C, D written from scratch, each its own drawing, motion and sound.
- Show every option at all five rarities on one strip (Uncommon to Legendary) so the ladder is judged together.
- Physics model per option first, filmstrips at play speed, `mockup-critic`, fix, then show (`view-mockup`).
- After the popup lock: the appearance moment kickoff (release-1.7.md 2.2), as the popup's follow-on, own module
  `Appearance.lua`, own switch.
