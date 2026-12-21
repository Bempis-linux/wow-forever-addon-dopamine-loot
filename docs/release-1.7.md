# 1.7.0 plan: player requests

_Written 2026-12-21. Milestone 1.7.0 on GitHub: #2, #1, #5. Read `docs/STATE.md` (the mockup contract) and `docs/issues.md` first._

## Order at a glance

| # | Part | Kind | Needs | When |
|---|---|---|---|---|
| 0 | Probe in game | One `/dump` session | You, about 5 minutes | Now (it decides whether #2 can happen at all) |
| 1 | #5 XP effects size and position | Small option, straight to code | No mockups | Now, cheap on budget |
| 2 | Popup remaster + #2 Collected appearances | Full design part (section 5.1) | Kickoff, mockup rounds, build | After the weekly reset, on a full budget |
| 3 | #1 Pickpocketing session | Design part, reuses the loot pack | Kickoff, one round, build | After #2 |
| 4 | Release | Preflight, changelog, tag | | When all three are in |

**Why this order.** Appearances is the fun one, but it is the only part that can turn out impossible on Forever, and it is a full mockup part. The 1.4.0 lesson is that a round started near a usage limit ends half-baked. So spend the tail of this week on the probe (which tells us if #2 is real and what it can listen to) and on #5 (a small code fix, no mockups). Then start #2 fresh after the reset. #1 comes last because it mostly fits into the loot pack that already exists.

---

## 0. Probe (one in-game session)

Done with the **DL Probe** dev addon (installed in AddOns/DLProbe, source in this folder): it opens a copyable log 3 s after login (`/dlprobe` reopens it) and logs appearance events live. Delete the folder after 1.7.0.

**For #2 (appearances):**
- `/dump C_TransmogCollection ~= nil` and `/dump C_TransmogCollection and C_TransmogCollection.GetItemInfo(2489)`
- `/dump C_TransmogCollection and C_TransmogCollection.PlayerHasTransmog and C_TransmogCollection.PlayerHasTransmog(2489)`
- `/dump ERR_LEARN_TRANSMOG_S` (the "X has been added to your appearance collection" chat line; a fallback trigger)
- `/dump C_EventUtils and C_EventUtils.IsEventValid("TRANSMOG_COLLECTION_SOURCE_ADDED")`
- Is there an Appearances tab in the Collections window?

**For #1 (pickpocketing):** not testable yet (no rogue; Pick Pocket needs a low-level rogue). The probe only checks the spell exists. Later: pick a pocket once with an event trace (`/etrace`) open: does `UNIT_SPELLCAST_SUCCEEDED` fire for Pick Pocket (spell 921), then `LOOT_READY`/`LOOT_OPENED`? Is the money a `CHAT_MSG_MONEY` line?

**Result (2026-12-21, client 1.60.1.71542):** the full retail-style API is there. `C_TransmogCollection` (84 functions: GetItemInfo, GetSourceInfo, GetAppearanceSources, PlayerHasTransmog, GetCategoryCollectedCount/Total, IsNewAppearance, GetLatestAppearance), `C_TransmogSets` (42), `C_TransmogOutfitInfo` (69). Events valid: TRANSMOG_COLLECTION_SOURCE_ADDED and friends. Strings: ERR_LEARN_TRANSMOG_S ("%s has been added to your appearance collection."), ERR_COMPLETED_TRANSMOG_SET_S ("You've completed the set %s."), SHOW_APPEARANCE_TOASTS (Blizzard has its own appearance toast). DressUpModel has SetItemAppearance, TryOn, Undress, SetUnit. Armor category names come back empty from GetCategoryInfo (only weapon categories 15-23 listed); check counts for 1-14 by ID. Still to see: SOURCE_ADDED actually firing on a real collect (the probe logs it live).

**Outcomes:** if #2's API is missing and there is no learn message, #2 goes back to the player as "not possible on Forever" (`wontfix` with a reason), and #1 moves up.

---

## 1. #5 XP effects size and position

Requested by agmoyer955: they hide Blizzard's XP bar (One More Mob) and our effects don't fit their bar.

- **1.1 Scope:** an **"XP effects" entry in Move frames** with a scale and a width, so the effects can sit over any bar. No automatic following of other addons' bars (it breaks the "extend the game's UI" rule and would need upkeep for each addon).
- **1.2 What moves:** every XP effect layer (kills, quests, 10%, discover, rested pulse) draws relative to one anchor frame that stands where Blizzard's bar is. Moving or scaling that anchor moves all of them. The fill itself stays on the game's bar.
- **1.3 When Blizzard's bar is hidden:** the effects keep drawing at the anchor (today they hide or sit at the wrong spot). Check with the bar hidden by `/run MainMenuExpBar:Hide()`.
- **1.4 Settings:** Move frames entry ("XP effects", a preview bar outline while unlocked), scale and width on the XP page; Reset puts them back on Blizzard's bar.
- **1.5 Also fix:** the open 1.6.0 item, the "Level-up sheet" box only follows the size slider after a drag.
- **1.6 Test:** One More Mob installed, bar hidden, effects placed over its bar; then the plain game bar, nothing changed.
- Commit "for #5". No mockups (it is an option, not a new look).

---

## 2. #2 Collected appearances (the big one)

Requested by sarifynna; you love collecting transmog. **Its own module**, not a second loot popup (you, 2026-11-21).

### 2.1 Detect (from the probe)
- Best: `TRANSMOG_COLLECTION_SOURCE_ADDED` (gives the source ID, then `GetSourceInfo` for the item, slot and appearance).
- Fallback: parse the `ERR_LEARN_TRANSMOG_S` chat line (needs the item link from it).
- When it fires: looting a soulbound item, equipping a BoE, a quest reward, a vendor buy. All of them count, not only loot.
- New appearance vs. a new source of an appearance you already have: probably only the first gets the full moment; decide in kickoff.

### 2.2 Kickoff questions (`wow-design-kickoff`)
- **The real-world action to act out.** (The 1.4.0 lesson: professions worked because each had a real action to mime.) Candidates to pitch: hanging the piece in a **wardrobe**, **sewing** it onto a mannequin, a **pattern card** filed into a collection book, a **dye or tailor's chalk** outline filling in. Four options max, each its own drawing, payoff and sound.
- **Where on screen:** near the character (like the popups) or near the Collections micro button (where it "goes").
- **What it shows:** the item in 3D on a mannequin (`DressUpModel`, `SetUnit("player")`, `Undress()`, `TryOn`) or alone (`SetItemAppearance`), the slot name, and a count ("Appearances: 1,204", if the API gives totals).
- **Order with the loot popup:** the loot popup plays first, then the appearance moment (wait in the popup queue), or the appearance replaces the popup for that item.
- **Rarity of the moment:** the same for every new appearance, or bigger for a full set completed or a rare model.
- **Sound:** a collecting sound built for repeats (sound-fatigue rule), a fuller one for a set.

### 2.3 Mockup rounds (mockup contract in STATE.md)
- Read wow-design-ideas section 13, taste.md and `wow-animation-craft` first.
- Quality bar: the locked level-up 2b page, the popup Epic arrival, alchemy/tailoring pages.
- Write the physics model per option before drawing; filmstrips at play speed; `mockup-critic`; fix, then show.
- Lock one, then one or two polish rounds.

### 2.4 Build
- New file `Appearance.lua` (module on its own; uses `ns.Mover` for its spot, the popup queue for timing).
- Main switch on the first page; details and a Test button on the Popups page or its own page (decide in kickoff).
- Test action with a fake appearance (an item ID check like the Popups page has).

### 2.5 Test in game
- Loot a new soulbound piece, equip a BoE, take a quest reward. Check a known appearance does nothing. Check in combat (defer like the rain?).

---

## 3. #1 Pickpocketing session

Requested by EkkyBC: a session list of everything pickpocketed and the money, for example over a dungeon run.

- **3.1 Detect:** the Pick Pocket cast (spell 921) marks the next loot as pickpocket loot; its items come through `CHAT_MSG_LOOT` as usual (the only record source stays), money through `CHAT_MSG_MONEY`. Corpse loot is never counted.
- **3.2 Where it lives:** a **Pickpocketing pocket in the loot pack** (LootPack.lua: one pocket per profession, max 3), with its total and worth. The pack already has the session rule, the worth, the timer and the minimized tag.
- **3.3 Session:** the same rule as gathering, or one per dungeon run (enter instance to leave). Kickoff question.
- **3.4 Design round (smaller):** how a picked item lands in its pocket (a sleight-of-hand flick? a coin purse snatch?), the pocket's look (a lockpick or a dagger stitched on it), and the summary at the end of a run. Mockups first; one round should do since it fits the pack.
- **3.5 Build and test:** a dungeon or a few humanoids in the open world; with and without gathering pockets in use (max 3 pockets).
- Watch: LootPack.lua is near 200 main-chunk locals; put pickpocket code in its own file.

---

## 4. Release
- `wow-preflight`, CHANGELOG crediting agmoyer955, sarifynna, EkkyBC; close #1 #2 #5 with the release link (docs/issues.md); update "Coming next" in `docs/curseforge.md`.

---

## 5. Remaster the pre-1.4.0 parts (you, 2026-12-21)

Everything up to 1.5.0 was building the kit; parts made before 1.4.0 never went through the current process (kickoff, contract, critic). 1.3.0's professions were already remade in 1.4.0, and the loot window (backpack) is 1.4.0 too. Left to remaster, each as its own design part:

| Part | From | Files | Notes |
|---|---|---|---|
| Popups (styles + arrivals by rarity) | 0.4 to 1.2 | View.lua, Styles.lua, Popup.lua, Arrivals.lua, Look.lua | 8 styles today; the remaster decides which survive |
| Loot rain | 0.4 to 1.2 | RainCore.lua, Rain.lua, RainFx.lua | Option J (tenth-level rain) waits for this |
| Bulging bag | 1.3.0 | Bag.lua | |
| "Picked up" feed (compact rows) | 1.3.0 | Feed.lua | |
| Settings | 0.4.15 / 1.3.0 | Settings.lua, Pages.lua, Look.lua (+ every page file) | **our own window** (you, 2026-12-21): movable and resizable, off Blizzard's Settings panel (which sometimes breaks our pages); its design kickoff runs in its own thread |

### 5.1 Pairing with appearances (#2)
Design the **popup remaster and the appearance moment together** in 1.7.0: a new appearance almost always comes with an item the popup is already showing (soulbound loot, a BoE you equip), so the two have to hand off cleanly (popup first, then the appearance moment, or the popup turning into it). Designed together they share one look; designed apart, the new appearance moment would be built on top of popups we are about to replace.
- Order inside the part: popup kickoff (which styles stay, the arrival tiers), lock the popup; then the appearance kickoff, designed as the follow-on to the locked popup but still its **own module** (Appearance.lua, its own switch).
- Cost: 1.7.0 grows from three requests to a big release. #5 and #1 are unaffected and can ship in between as a 1.6.x if 1.7.0 runs long.
- The rain, bag, feed and settings remasters follow, one part each, and **come before reputation and the dungeon recap** (you, 2026-12-21). The settings window can start in parallel: it doesn't depend on the popup design.
