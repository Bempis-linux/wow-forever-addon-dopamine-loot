# Dopamine Loot

A World of Warcraft addon. General WoW addon knowledge, house style, and tooling come from the
**wow-addon-kit** plugin (`wow-addon-dev` skill); this file holds only what's specific to Dopamine Loot.

## Target

| | |
|---|---|
| Clients | WoW Forever |
| `## Interface:` | `16001` (recompute with the kit's `clients.sh` after game patches) |
| Addon folder | `DopamineLoot/` (linked into each client's `Interface\AddOns\` with a junction) |
| Slash command | `/dl`: opens the settings; `/dl new`: the What's new window, agreed by the user 2026-12-23 (1.0: every other command, the log window and debug logging were removed) |
| Saved data | `DopamineLootDB` (account: settings), `DopamineLootCharDB` (per character: seen items, recent loot, stats; its own Loot popups settings when switched on) |
| Client folder | `_forever_` (product `wowf`; released 2026-11-04, the beta was `_classic_beta_`) |

Machine paths (WoW root, client folders, account folder) are in `CLAUDE.local.md` (gitignored).

## Layout

```
DopamineLoot/            the addon; load order in DopamineLoot.toc
  Core.lua                 saved data, events, /dl, Test actions (ns.AddAction, ns.RunAction)
  LootMsg.lua              pure parser of "You receive loot" lines (tools/test_lootmsg.lua)
  Sounds.lua               popup sounds per rarity (settings sound2..5, game kits) + our chimes (noChime3..5), rain sets (OGG)
  View.lua                 the popup view: Relic, Beam, Banner, Splash, Aura; model or tilting card, flash, arrivals by rarity
  Styles.lua               more popup styles as kits hooked into View: Achievement (Capsule), Rune decode,
                           Forged letters
  Popup.lua                popup stack, motion, waiting queue (uses View)
  Landing.lua              the player for the 1.7.0 landings: draws a landing's data (Landings/*.lua + *.blp, made by
                           tools/landings from the locked mockups) with pooled textures placed by their corners
  Themes.lua               the 8 themes of the new popup, their landings per rarity and names; ns.LandingFor(q)
  PopupStyles/             the ten 1.7.0 styles (name, line, hover): Pieces.lua + *.blp (art, tools/styles/pack.py), Pen.lua (ns.Pen, a
                           canvas-like pen in mockup px), Shared.lua (ns.StyleKit: stat changes, opening, what landings leave), one file each
  LootStack.lua            the new popups' older ones and small finds as one line each (drawn by PopupStyles/Strips.lua), newest first
  LootShow.lua             the new popup: landing, measured 3D item, then its style; one at a time, preview in the settings
  ClothesRail.lua          a new look without the item: up to three pieces on a rail, 3D on hangers (stage "looks"; ns.LOOK = heading colors)
  Appearances.lua          spots new looks (TRANSMOG_COLLECTION_SOURCE_ADDED): marks the item's popup (item.look) or plays the rail;
                           PopupStyles/NewLook.lua puts the hanger and "New appearance" on each style (art: tools/styles/look.js)
  WhatsNew.lua             what the What's new window says, one entry per release (tools/check-release-notes.sh wants it before a release)
  NewsCase.lua             the What's new window (docs/whats-new.md): a leather case that lands as loot once per update; Ctrl-click the
                           minimap button or /dl new reopens it; the version seen is DopamineLootDB.newsSeen
  RainCore.lua             loot rain, the pure part: ns.RainCore (physics, timing, spacing, coins; tools/test_rain.lua)
  Rain.lua                 loot rain drawing: sprites and every effect (ns.RAIN_FX switches)
  LootFeed.lua             CHAT_MSG_LOOT -> item data -> burst collector (+ looted money) -> popup or rain
  Bag.lua                  the bulging bag: overlay on the backpack button at <=4 free normal slots (squash,
                           game quality border + corner count, full-bag snap on UI_ERROR_MESSAGE, release puff)
  Mover.lua                drag-to-move for any of our frames: ns.Mover.Register{key, frame, label, point, x, y,
                           preview}; "Move frames" (Unlock) / Done (Lock) / Reset; saved in settings.pos
  Gather.lua               gathering: detect at LOOT_READY (fishing, node herb/ore, all-leather skinning), node
                           burst, harvest tally (movable), merging +N, calm
  GatherHerb.lua           the herb moment (gathering-p2.html): entrance, pluck, Root chain, rare; pooled
                           textures/lines redrawn per frame in the page's coordinates; rows count as pieces land
  GatherDraw.lua           ns.GDraw: the shared runner for the other gathering moments (canvases incl. a clip frame,
                           primitives, flights, landings and row credit); a profession is a "kind" on it
  GatherOre.lua            the ore moment (kind on GDraw): Burrow + Hop, the stone shell + cork pop, Sky burst, rare
                           Gaps + Burst
  GatherFish.lua           the fish moment (kind on GDraw): Drop + spring rod, Thrash + little rod, Juggle for
                           several, rare Bent double + Pulled under
  GatherSkin.lua           the skin moment (kind on GDraw): the leather tarp skids in, Combo cuts, rare Omnislash
  LootPack.lua             the loot window: the backpack (pockets catch gathers), session rule, minimap button, its page
  Feed.lua                 "Picked up" list: compact popups become harvest-style rows at the top of the loot column
  CraftTray.lua            Create All tray under ProfessionsFrame: items tumble into a heap, count, shake + sparkle
  Craft.lua                crafting: trade-skill casts (window open) play the profession's work beats over the cast,
                           the payoff when made; batches; crafted items -> Crafted rows (tools/gen_craft_sounds.sh)
  CraftRing.lua            the crafting Ring on the cast bar: a kind per profession (elements = ring textures CR*,
                           parts = half rings turned in clip frames), beats, payoff; professions without one keep Craft.lua's
  SkillScene.lua           skill-up scenes per profession on the banner's bar (Mining first); Skill.lua runs them
  Skill.lua                skill-up banner (CHAT_MSG_SKILL): bar in the profession's color to the next unlock
  SkillBar.lua             skill bars: crafting ones made of the material with a tool at the tip (ns.MakeSkillBar)
  Settings.lua             the first page (PageKit): a switch per feature (ns.FEATURES), Move frames, sound
  FeaturePages.lua         the page of every other feature: test bar, live preview (its stage moves into the box: ns.Stage,
                           ns.HostStage in Core.lua), rows; tools/uimock/pages.lua opens and presses all of it
  Emblems.lua              the small emblems of landings and themes on the popups page (tools/emblems, Media/Emblems.blp)
  PageKit.lua              ns.Kit: the 1.7.0 settings pages (docs/settings-pages.md): test bar, live preview, tabs, rows, our own
                           list of choices; fades the game's panel while a test plays on the screen
  Look.lua                 "Loot popups" page (PageKit): New or Old popups, theme, animation per rarity, when, place
  Arrivals.lua             popup arrivals per rarity (ns.ARRIVALS, ns.ArrivalFor), old popups only
  XPBar.lua                the XP bar (1.5.0): owns the game's fill, positions = level + fraction, scenes, pooled
                           per-frame drawing (X.D); XPKill.lua kills (its test page set aside in deprecated/xp-test-page/, 1.5.1); XPKit.lua the light kit
                           (additive glows, particles, mockup units, the flip); XPQuest/XPTenth/XPDiscover.lua the moments
  LevelUp.lua              the level-up (1.6.0): charge + gold Edge strikes on the player frame's bars, the stat sheet
                           under them (alone at a Move frames spot when another addon replaces the frame)
  Media/*.tga, *.ogg       original art (tools/gen_textures.lua, white, tinted in game) and sounds
                           (tools/gen_sounds.sh, ffmpeg-synthesized)
docs/plan.md             design, data model, roadmap, rain ideas
docs/skillup.md          the skill-up workstream (current focus): status, locked craft rings, page notes; skillup-rounds.md = every round
docs/mockups/            HTML mockups (rain.html: the rain prototype, same physics, effect toggles)
docs/STATE.md            session handoff
docs/side-projects/      parked side projects (murloc/: the murloc + peon companion); not part of any release, read only when asked
tools/styles/            packs the styles' art; shot.js draws styles beside their mockup, whole.py a landing with a style round it
tools/uimock/            draws a settings page outside the game (page.lua, draw.js); load.lua loads the whole addon and checks
                         that no saved setting changes
tools/                   gen_textures.lua, gen_sounds.sh, test_*.lua (run by wow-preflight),
                         addon-mode.ps1 (switch the game between the dev files and a released copy)
deprecated/chest-show/   the set-aside chest show (Rain.lua as of 0.4.5, media, README); not loaded
deprecated/toast/        the set-aside Toast popup style (View.lua as of 0.4.13, an unfinished diff, README)
deprecated/asset-check/  the dev tools taken out for 1.0: /dl assets page and /dl armortest (Assets.lua, README)
deprecated/xpbar-probe/  the 1.5.0 XP bar probe page (XPBarTest.lua, README); not loaded
.pkgmeta, .github/       release packaging: BigWigs packager; a pushed v* tag builds the GitHub release zip
CHANGELOG.md             player-facing release notes (the packager uses it as the release changelog)
docs/direction.md        the feel to protect, the look back at 1.7.0, the next signature theme
docs/curseforge.md       CurseForge listing copy (summary, description, categories) checked against its moderation rules
docs/issues.md           how GitHub issues and player requests are handled (labels, milestones, close on release)
reports/                 daily feedback reports from the scheduled task (gitignored: they quote player handles)
```

## Session continuity (read first)

- **Start of every session**: `docs/STATE.md` is loaded by the hook; follow it. It names the current workstream file
  (now `docs/skillup.md`): read that, **not plan.md in full** (143 KB; open only the section you need).
- **Keep it current** (skill `session-checkpoint`): after every pushed increment, whenever something is
  learned that isn't written down, and before the user stops or resets. Nothing important may live only
  in the chat.

## Workflow

- Before any pitch, mockup or polish: read `docs/direction.md` (the PS1/Spyro feel; label each idea retro or cinematic
  and let the user choose).
- Before every in-game test and every push: `wow-preflight`.
- After the user tests: `wow-test-debug`.
- Unsure an API exists on the target client: `wow-api-researcher` agent.
- Every design part (or restart) starts with the kit skill `wow-design-kickoff`.
- Before showing any mockup round: run the `mockup-critic` agent on stills (standing request from the user), fix what
  it flags, then show the round.

## Privacy

Public repo under the handle **Bempis**, the only personal identifier allowed anywhere tracked. Nothing
else personal in tracked files or commits (real name, email, Windows username, Battle.net ID, character
names, realm); `.privacy-patterns` (gitignored) lists the strings preflight blocks. Repo-local git
identity only; never change the global git config.

## Addon-specific notes

Decisions (don't undo without asking; details in `docs/plan.md`):
- `CHAT_MSG_LOOT` self lines are the only record source; the loot-window snapshot is for timing/fallback;
  bag events never create records.
- Default filter Uncommon+; NEW/UPGRADE are badges and louder tiers, not filters.
- Inspector opens with **Alt+Right-click** (Baganator owns Alt+click), configurable.
- 3+ shown items, quest money, or loot money from a setting (default 1g) → loot rain (Vampire-Survivors
  feel); deferred in combat. The loot flies up from the ground by default (setting `rainFrom`). Animations (setting
  `rainStyle`, 2026-11-08): Fountain (default), Quick burst, Big bang; Firework, Vortex, Meteor shower and Geyser
  were dropped by the user (a removed choice moves to Quick burst). The gather into the bag is one by one or a
  Vacuum (setting `rainGather`). The chest
  show (containers, shake, rarity tease) was set aside 2026-10-14: `deprecated/chest-show/`, not loaded.
- Seen set and loot history per character; settings account-wide. No login toast.
- **Settings layout** (1.7.0, docs/settings-pages.md round 3): the first page holds the on/off switches, Move frames and sound;
  every feature has its own page with its switch, tests, a live preview and details. All on `ns.Kit` (PageKit.lua).
- **Settings pages only** (user, 2026-11-04; overrides the kit's command/page parity): `/dl` opens the
  settings and there are no other commands. Every setting and test is a control on a page (number field
  or drag slider, choice, Test button); visual settings update a live preview on the page. Test buttons
  run `ns.RunAction`. No log window: the addon prints nothing.
- Popup styles Relic (default) / Beam / Banner / Splash / Aura / Achievement / Rune decode / Forged
  letters (Brush stroke and Ember burn-in dropped by the user 2026-11-09; the last three picked in docs/mockups/achievement.html, 2026-11-07; Halo lens dropped 0.4.7; the Toast style set aside 0.4.14:
  `deprecated/toast/`, README lists what needs work)
  are all options; weapons stand upright
  (`Model:SetPitch`, not SetRoll). Arrivals by rarity play in every style: Rare a burst of sparks,
  Epic adds star4 glints, Legendary more of both plus two shockwaves and embers (picked in
  docs/mockups/popups.html). Items sway; Epic+ turn once first. Keep popup animations simple.
- Popup placement (0.4.20, picked in docs/mockups/placement.html): right of the character, mid-screen by
  default; Poor/Common come compact (one line), an Uncommon too unless it is the best of its loot; clicks
  pass through (hover holds, up to 10 s); 2 at once; time on screen by rarity; compact in combat.
- **Style guide** (`docs/style-guide.md`, cohesion pass 2026-11-12): every piece follows it so the addon reads
  as one: two golds (accent `#ffd36a`, game `#ffd100`), Morpheus only for item names and the biggest titles
  (Friz Quadrata for the rest), dark rounded panels with a gold hairline (fading rows for lists), one Ring
  recipe, and **money always with the game's coins as in the bags** (`GetCoinTextureString`, never "2g 39s").
- **Sound fatigue, always** (user, 2026-11-15): every repeated sound (XP gains, skill-ups, loot, rain, craft beats)
  is designed for hours of repeats: gentle timbres (no hiss, sharp clicks or cartoon pitch drops) but not monotone,
  notes varied from a scale, repeats stepping down in volume across systems, a skill-up folded under the craft sound
  in a batch, rare milestones in full. Details: style guide "Sound".
- Visual changes: show mockups first, the user picks, then build. Generated art comes from
  `tools/gen_textures.lua` (check it rendered with ffmpeg before pushing).
- Assets: Blizzard's game assets (models, textures, icons, sounds, referenced by path or ID) and our
  own generated ones are both fine; pick what fits. **When designing, present both as options**
  (custom vs. Blizzard asset for each piece) and let the user choose. Never ship files we didn't make
  (no extracted game files or other addons' media in `Media/`). Models driven by hand in `OnUpdate`,
  set after `Show()`, no AnimationGroups.

## Dev files vs. the released copy (tools/addon-mode.ps1)

The user plays either the dev files (a junction to this repo) or a released copy (the CurseForge app's
install, or a release zip); "switch to dev" / "switch to release" means run the script (exact command
with the client path in CLAUDE.local.md), then tell the user to `/reload`. `status` shows which is in use.
The copy not in use is parked in `<client>\Interface\DopamineLoot.release` (outside AddOns). Both share
the saved data.
- **Only install or update through the CurseForge app while on release.** On dev, `AddOns\DopamineLoot`
  is the junction. Seen 2026-11-05: installing while on dev, the app replaced the junction with its own
  folder (the repo was untouched), but an update might write through it instead (`git status` shows
  it; `git checkout -- DopamineLoot` undoes it). Keep auto-update off for Dopamine Loot in the app.
- Never remove the junction with `rm -rf` or `Remove-Item -Recurse` (that follows the link into the
  repo); the script removes it as a link only.
