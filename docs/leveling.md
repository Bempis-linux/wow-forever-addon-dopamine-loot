# Leveling: the 1.5.0 workstream (XP, level-up, rep, then the recap and requests)

The current focus. Read this file (not plan.md) when working on 1.5.0. plan.md keeps the Phase 1 picks ("1.4.0 scope,
revised 2026-11-12": XP, Rep, Level-up, the dungeon recap) and the failed first XP Phase 2 (rounds 1-5, "Why XP Phase 2
stalled"). Design rules that apply everywhere are in CLAUDE.md, memory and the kit skill `wow-design-ideas` (section 12
is the XP stall).

## How every part runs (agreed 2026-12-04, the 1.4.0 recipe)
- **One part per session**, a fresh session per part from the handoff (like "Tailoring skill-up", "Enchanting craft").
- **Brief first** (`wow-design-ideas` section 1), with the user's answers: the fantasy, reference games and what hits,
  what A gets right and misses, whether the part may become a concrete WoW object/theme (the scene works the bar).
- **Start each part with the kit's `wow-design-kickoff`** (taste, quality bar, what was tried, framing checkboxes, a
  fresh page from the kit template).
- **Pitch as checkboxes** (1-2 questions x 4 whole-scene options); **build at most four, each drawing its whole scene**
  (no shared option kits), polished, reviewed from stills (`mockup-critic`) at phone size before showing. A = the
  reference or lock, copied, never rewritten. When an option misses, ask why with checkboxes; after a pick, offer named
  refinements as checkboxes.
- **One lock at a time:** base → look/motion → add-ons → finale (where the part has one) → cleanup pass on stills →
  **sound last**, once the look, feel and animation are locked.
- **Sound locked = the part is LOCKED: ready to implement.** Anything the user wants to come back to goes in the
  part's "circle back" note, not into another round.
- **Build in bulk once a section is fully locked** (1.4.0: weeks of design, 2-3 days to build and finish in game,
  because nothing was left open). Building is `wow-mockup-to-addon`.
- **Take the time each part needs** (the user, 2026-12-04): 1.4.0's long design phase was a good thing, the reason the
  build went fast. Don't rush a part to a lock.

## The parts

Status: open / designing / LOCKED / built.

### 1. XP bar (the game keeps its bar; we own its fill and the space above it)
Order of work (2026-12-12): 1f → 1h → 1d Rested → 1g sound pass.
| # | Part | Covers | Status |
|---|---|---|---|
| 1a | XP on kills | one kill; a pull/AoE merged into one arrival; grinding repeats | **built 2026-12-08**, tested in game (XPBar.lua + XPKill.lua; locked on xp-kills-p2.html; recipe + "1a build" at the end of this file) |
| 1b | XP on quests | one turn-in; turn-ins back to back; a quest that levels you. Ask: the kill idea's bigger payoff, or its own? | **design done 2026-12-12** (xp-quests-r17.html; Blast, then implode + Whum build; big/huge = Chain blasts; back to back = feed, then short repeats; level-up hand-off parked for 1h) |
| 1c | ~~Level rollover on the bar~~ | **moved into 2a, now 1h** (the user, 2026-12-12: "level rollover should be a part of level up") | moved |
| 1d | Rested | **moved after 1f and 1h** (the user, 2026-12-12: "rested should happen after we've built out all XP moments so we know what to adjust with it and what to add or edit once the player is rested"): designed last among the XP moments, as changes on top of every locked one; see below | **design done 2026-12-14** (xp-rested*.html; its sounds in 1g) |
| 1e | 10% markers / notches | crossing a 10% mark. **Start from kills round 3 D Notch run** (the user loved it for >=10% crossings), mixed with F Implode-burst or H Light pillar (xp-kills.html at 10773fc). Everything found from earlier sessions: "1e notes" below | **design done 2026-12-12: D Spark curtain, plain; sound Ember; glow line Raised soft** (xp-tenth.html; kills only) |
| 1f | Other XP | **exploration (discovery) only**, per the 2026-12-12 research (below): the first time you enter a named area | **design done 2026-12-12: D Breath + its round 2 sound** (xp-discover.html) |
| 1h | The bar's end + rollover (was 2a) | the moment at the bar's end, the rollover (fill to the end, roll over, fill the next level; was 1c) and the hand-off from a kill or a quest that levels you (parked from 1b). **Moved into XP, before Rested** (the user, 2026-12-12: "2a should be a part of 1 and should be before the rested") | **design done 2026-12-13**: three in turns (Forge → Final blow, Fuse → Detonation, Boil → Bubbles rise), xp-levelend.html; finale sounds done in 1g (xp-levelend-snd.html), toning down after the game test |
| 1g | XP sound pass | stepping down across kills, quests, rested (sound fatigue rule) | **done 2026-12-14**: every locked sound got its round; levelled on the kill-anchored ladder (xp-levels.html); quest peaks + finale toning decided in game |

1e notes: every 10% idea from earlier sessions (collected 2026-12-10 at the user's request, so none is lost):
- **D Notch run** (kills round 3, 2026-12-05; `git show 10773fc:docs/mockups/xp-kills.html`, `OPTS.D`): the user
  "really liked" it, **for >=10% crossings** (not per kill). A pulse of light races through the fill from the bar's left
  end toward its front, speeding up; every notch it passes flares and rings a note (the bar plays its own quick run, the
  "trrring"); the pulse slams into the front (a freeze, a thump) and the fill jumps forward with a burst of sparks.
- **To mix with it** (same page and commit): **F Implode-burst** (`OPTS.F`: a ring closes onto the front with motes
  streaking in, the front glows hotter, a silent held beat, then a burst: freeze, flash, thump, a ring blown outward, a
  cone of sparks ahead) or **H Light pillar** (`OPTS.H`: a narrow beam shoots up from the front with a ring on the bar,
  motes rising in it, rides the front as the XP pours along, then thins and its light falls back into the front).
  Round 3 as a whole was "going in the right direction mockup-wise" (a build, contact, weight, a payoff).
- **Phase 1 lock (xp-r10.html, 2026-11-12):** "quiet kills, loud milestones": quests and 10% crossings get the full
  show; "the +10% tick stays" (a "+10%" text climbing over the mark, a white ring at the mark). Its high **10% ding**
  (1046 + 1568 Hz) was "really annoying" (2026-12-04): muted behind a Dings switch, off by default. No high dings in 1e.
- **10% spout** (Phase 2 round 2 add-on, xp-p2.html): a little fountain at the mark and one drop arcing into the end ring,
  which shows the new percent (replaced the "+10%" text). The ring itself was later dropped ("2 progress bars next to
  each other that show the same exact info"), so the spout's destination is gone; the fountain part could come back.
- **The cut-off note** (round 4, 2026-12-04): "the 10% markers want something", the sentence was cut off. Ask at 1e.
- The kill effect's 10% ring in xp-kills-p2.html is a placeholder (not designed).
- **Watch at 1e:** 1b's B Rolling charge (notch taps quickening into a trrring) is close to Notch run. A quest often
  crosses a 10% mark, so the two can play together (no echo between systems): settle which owns the notch run, and how
  a quest (or a kill) that crosses a mark hands over to the 10% moment.

1d Rested (WoW: rested only doubles **kill** XP; quests don't use it):
- Rested look: the rested stretch and its marker.
- Rested kill: the bonus version of 1a.
- Rested on quests: the fill passes the marker, nothing consumed: a check, not a design.
- Rested runs out: the wind-down / power-down, mid-gain.
- Gaining rested: entering an inn, logging in with more rested (optional, maybe tiny).

### 2. Level-up (Phase 1: Ascension every level, Cinematic every tenth; levelup-r4.html)
| # | Part | Covers | Status |
|---|---|---|---|
| 2a | ~~The bar's end + rollover~~ | **moved into XP as 1h** (2026-12-12) | moved |
| 2b | Ascension | every level. Check: it rises from the feet vs. "extend the WoW UI" | open |
| 2c | Cinematic | every tenth level; unlocks: talents 10, riding 40, the XP bar retiring at 60 | open |
| 2d | Mid-fight | a small version now, the full moment after the fight | open |

### 3. Reputation (Phase 1: Sweep, faction rings; rep-r2.html)
| # | Part | Covers | Status |
|---|---|---|---|
| 3a | Watched bar | gains on the game's rep bar (same "own the fill" as XP) | open |
| 3b | Other factions | rings / rows / off; draggable rings | open |
| 3c | New standing | the standing rolls over; Exalted bigger | open |
| 3d | Losses | quiet | open |

### 4. Dungeon recap (Phase 1: Slim strip + Final medallion; recap-r4.html) — open
### 5. Player requests — open
- #1 pickpocketing; #2 effects for collected appearances (transmog). Issues follow `docs/issues.md`.
### 6. Settings remaster (own draggable window) — suggested for 1.6.0; the user to confirm.

## Order
1a → 1b → 1c + 2 → 1d → 1e/1f/1g → 3 → **build leveling (XP, level-up, rep) in one go, test in game** → 4 → 5 → (6).
**Changed 2026-12-07 (the user):** build 1a in the addon right after its lock, as a proof of concept done properly (reusable XP-bar module + kill effect), test it in game, write the lessons, then 1b onward; the rest still builds in bulk.
The bar's "own the fill" technique already works in game (`XPBarTest.lua`, round 2), so building can wait for the locks.

## Circle back (notes the user left on locked parts)
- **XP bar at the top of the screen** (the user, 2026-12-10): players can place the XP bar at the top (Edit Mode, other
  layouts), so every XP effect needs a **flip**: mirror it vertically (what comes from above comes from below, sparks
  thrown up are thrown down, rims swap), so nothing plays off screen. Applies to 1a (built: the kill star cuts in from
  above the action bars) and every later XP part; likely automatic (bar in the top half of the screen → flipped) with a
  setting to force it. Design each part so it mirrors cleanly; build it with the leveling build.

## Rounds log
Rounds are logged here per part (newest last); move old detail to a rounds file when this grows.

### 1a XP on kills
- 2026-12-04: plan agreed; brief questions asked. **Answers:** a kill should feel like a **reward, not a collection**
  (the loot window already does collecting; an XP collection moment would clash); XP is **energy, light, magic** (other
  ideas welcome); **no space limits** for now; sound later; the settings remaster **stays in 1.5.0** for now. Not
  answered: reference games, what A gets right/misses, the 10% markers note (ask again at 1e).
- Pitch 1 (one-liners, the user picks 4-6): 1 Sigil slam, 2 Arcane flame front, 3 Portal pour, 4 Runestone rise,
  5 Focusing lens, 6 Bell of light, 7 Wings of light, 8 Firework bloom.
- **Kills round 1** (`docs/mockups/xp-kills.html`, a fresh page: xp-p3's engine and A copied; the user picked 1, 3, 4, 6, 7, 8):
  A Rain (the lock), B Sigil slam, C Portal pour, D Runestone rise, E Bell of light, F Wings of light, G Firework bloom.
  Each acts at the fill's front and ends in a contact (hit-stop + thump) and the lock's swell; a pull = one bigger arrival
  (size `KS`: +50% at most); objects 1.35x (`BIG`) for the phone. Sounds are placeholders. Stills checked at 375 px;
  every option fills to the real value (pull, grinding), no errors. `__still(k, moment, t)` renders a muted still.
  **Verdict (2026-12-04): unsuccessful.** "I don't really like the big object ideas, I like more effects like A"; B-G
  all out; the polish is below 1.4.0's rounds. Cause: the kit's "concrete object/theme" rule (from the professions) was
  applied over the user's brief ("energy, light, magic"). XP = effects like A (memory xp-effects-not-objects).
- The user (2026-12-04): this is `wow-design-rounds` **Phase 2** (A = the Phase 1 lock), new ideas through
  `wow-design-ideas`; take the time for polish ("in 1.4.0 the mockups were so good they only needed add-ons").
- **Kills round 2** (same page, round 1's options removed; in git at 38bb0d5): light/energy acting on the bar itself,
  nothing from the fight, no objects. Pitched 7, the user took all: **B Bubble pop** (a bubble swells out of the front,
  wobbles, pops: droplets rain back; with A's swell), **C White-hot** (the gain slams in white-hot, cools to blue, embers
  lift), **D Slingshot** (the front draws back 24 px, snaps past with a crack, springs and settles), **E Breaking wave**
  (a crest heaves up behind the front, curls and crashes onto the empty part; foam glints), **F Glass break** (the empty
  part is glass: star crack, straight cracks, it breaks, shards tumble, the fill floods in), **G Skipping spark** (a spark
  skips along the fill to the front, quicker hops with a note each: the "trrring"; dives in), **H Spark grind** (the front
  grinds forward throwing a fan of sparks back, stops with a bite). Motion pass from stills (8 frames each at 375 px): B
  heavier, fewer droplets; C bigger, longer embers; D deeper draw; E taller wave; F faster, bigger shards; G bigger spark,
  taller hops; H denser, longer sparks. Silent check: every option × pull, grinding, 70% fills to the real value, no
  errors. Sounds are placeholders. **Verdict (2026-12-05):** G Skipping spark and H Spark grind "kind of cool"; F Glass
  break cool but not a direction for XP; C White-hot interesting mostly for the little bubble rising from the bar's end;
  B, D, E not mentioned (out). Next: **completely new ideas, not variations** (wow-design-ideas), the likes as direction:
  kinetic energy at the front, rhythm with a note per beat, sparks thrown off, something small rising from the end.
- Pitch 3 (round 3, one-liners): 1 Lightning strike, 2 Fizz, 3 Notch run, 4 Ground-pound, 5 Implode-burst, 6 Orbit
  merge, 7 Light pillar. **The user took all seven.**
- **Kills round 3** (same page, round 2's options removed; in git at 6643d7c): A Rain + B Lightning strike, C Fizz, D Notch
  run, E Ground-pound, F Implode-burst, G Orbit merge, H Light pillar. Stills checked at 375 px (Fizz bubbles bigger and
  higher, a bigger Ground-pound knot, a wider orbit, a soft oval pillar glow, a bigger burst spray); silent check: every
  option × kill, pull, grinding, 3 pulls, 70% fills to the real value, no errors. Sounds are placeholders. **Verdict (2026-12-05):** D Notch run "really
  like", but for **>=10% crossings** (moved to 1e, mixed with Implode-burst or Light pillar); the rest not kept. For kills
  **A is still the only one that makes sense**: the kill effect is the most common one in the addon (every kill, seen
  hundreds of thousands of times), so it must make sense at that frequency. The user wants more and better options that
  could replace A; if none beat it, A stays.
- Pitch 4 (kills, built for frequency: about half a second, compact at the front, no freeze or world shake on a single
  kill, readable when grinding): 1 Ripple-in, 2 Click-in, 3 Little notch run, 4 Breath, 5 Flint sparks, 6 Rising mote,
  7 Pour, 8 Light seam. **The user took all eight.**
- **Kills round 4** (same page, round 3 in git at 10773fc): A Rain + B Ripple-in, C Click-in, D Little notch run, E Breath,
  F Flint sparks, G Rising mote, H Pour, I Light seam. Grinding is the default moment. A single kill: no freeze, no shake;
  a pull: a small one. One note per kill steps through a pentatonic (grinding not monotone). Stills checked at 375 px
  (Flint sparks made more and longer); silent check: every option x kill, pull, grinding, 3 pulls, 70% fills to the real
  value, no errors. Sounds are placeholders. **Verdict (2026-12-05):** none hit; "a little too similar to each other",
  the user wants options that differ more, to narrow down what to lock. Cause: every option shared one structure (a
  small half-second effect at the front). Next: pitch along the axes that brief leaves open (where on the bar, timing,
  what leads: light, number, sound), each option naming the axis it tests.
- Pitch 5 (kills, one axis per option): 1 Ghost catch-up, 2 Conduit pulse, 3 Rim trace, 4 Hit marker, 5 Charge and
  release, 6 Living current, 7 Streak pips, 8 Melody grind. **The user: some were scrapped before; replace them.**
  Repeats (checked against plan.md XP rounds and this log): Ghost (replaced in the xp-p3 pitch), Conduit pulse (r9 Along
  the bar, p3 D Pulse, p2 Power cells), Hit marker (round 2 White-hot, r4 Sweep), Charge and release (p2 Gathering orb,
  p5 Charge and drop, Heavier chains), Living current (Session glow, in the lock), Streak pips (the lock's chain counter
  "xk"), Melody grind (a note per kill since p3). Only Rim trace was new.
- Pitch 5b: 1 Rim trace, 2 Slat flip, 3 Peel, 4 Dissolve in, 5 Seed, 6 Surface, 7 Dim the world. The user: no to Dim
  the world (dimming the screen on every kill goes against the per-kill rules), Slat flip and Peel "too boring". The
  other four were built before replacements were pitched; the user wanted the replacements pitched first (pitch, picks,
  then build). Replacements: Overcharge, Prism, Dash; **the user added all three.**
- **Kills round 5** (same page, round 4 in git at 5694fa0): A Rain + **B Rim trace** (the fill steps; a light runs once
  round the frame and flares back at the front; a pull: two lights both ways), **C Dissolve in** (specks wink on in random
  order over the front; those on the gain stay and join into fill, the rest wink out), **D Seed** (a seed of light ahead
  of the front grows both ways; its back joins the front, its tip springs back to the gain's end), **E Surface** (a dim
  blurred glow deep in the bar comes up, tightening and brightening into the fill; a glint crosses the glass), **F
  Overcharge** (the front glows past the bar's top and bottom with a crackle, holds, drains back in), **G Prism** (a
  white flash splits into a fan of five colors above the front that melt into blue as the fill lands), **H Dash** (a
  bright head dashes in from ~28 px back leaving three fading copies, stops with a squish). A
  single kill's gain is ~4 px at phone width, so each acts on a wider area around it. Stills checked at 375 px; silent
  check: every option x kill, pull, grinding, 3 pulls, 70% fills to the real value. Sounds are placeholders. **Verdict
  (2026-12-05):** quality went down after round 3 (Orbit merge, Notch run, Implode-burst, Light pillar: "going in the
  right direction mockup-wise"); no kill idea liked since. Cause: rounds 4-5 shrank every option to a few pixels and
  half a second and dropped round 3's craft (a build, contact, weight, a payoff), so they became thin light tricks.
- **Base picked (2026-12-05): A Rain** ("not in a rush"). Next: **variations of A's idea** (XP raining into the new
  part), not add-ons to A: each a whole rain design (what falls, how, from where, how it lands).
- Pitch 6 (rain variations): 1 Cloudburst, 2 One heavy drop, 3 Driving rain, 4 Light needles, 5 Quicksilver beads,
  6 Runoff, 7 Melting number. **The user took all seven.**
- **Kills round 6** (same page, round 5 in git at 7e20173): A Rain + B Cloudburst (a haze gathers above the front and
  showers the new part), C One heavy drop (one fat drop gathers, wobbles, falls; crown splash), D Driving rain (slanted
  streaks land in a row up to the front), E Light needles (needles stab in, stick, melt), F Quicksilver beads (beads land
  on top, bounce, roll into the front), G Runoff (drops land behind the front and run along the top into it), H Melting
  number (the +XP counter drips into the front). All keep A's liquid swell and tap. Stills checked at 375 px (cloud,
  runoff and drips made bigger/brighter); silent check: every option x kill, pull, grinding, 3 pulls, 70% fills to the
  real value, no errors. Sounds are placeholders. **Verdict (2026-12-05): D Driving rain picked** ("I like this one but
  it doesn't feel polished"); one or two polish rounds with wow-design-ideas.
- Critique of round 6's D: drops pop in mid-air (no source); straight lines at a constant speed (no weight); every
  streak the same length, angle and speed (mechanical); a weak contact (a tap and two flecks, the bar doesn't react
  where a drop hits); an even row like a printer; every kill identical when grinding. Fixes for all polish options:
  drops enter from high up and fade in, live varied streaks (length, speed, brightness), acceleration.
- Pitch 7 (Driving rain polish, each a whole version): 1 Gust, 2 Heavy squall, 3 Sheet of rain, 4 Ricochet, 5 Storm
  light, 6 Drum roll, 7 Push wave. The user: **no source** (no clouds or the like; likely the space it takes); a source
  only if it's a good idea. So the drops fade in on a short fall just above the bar, keeping the space compact.
  The user asked for new ideas in place of pitch 7.
- Pitch 7b (Driving rain polish, compact, no source): 1 Converge, 2 Squash and stretch, 3 Window streaks, 4 Parallax,
  5 Slash rain, 6 Last-drop hang, 7 Linked hits. **The user took all seven.**
- **Kills round 7** (same page, round 6 in git at 08a21be): A Rain, B Driving rain as round 6 had it (to compare), and
  C-I the pitch 7b versions. Shared base (`drMake`/`drPos`/`drStreak`): a short fall (~54 px) just above the bar, drops
  fade in, accelerate, vary in length, speed, brightness and slant, and land in a slightly uneven row up to the front.
  All keep A's swell and tap; marks inside the bar are drawn after the swell (`late`). Stills checked at 375 px; silent
  check: every option x kill, pull, grinding, 3 pulls, 70% fills to the real value, no errors. Sounds are placeholders.
  **Verdict (2026-12-05): E Window streaks is the base** ("definitely E"). Next: variations of the rain's look and/or
  add-ons on E.
- Pitch 8 (on E; looks keep E's streaks on the glass, add-ons each add one visible thing): looks 1 Liquid light,
  2 Starlight, 3 Etched glass, 4 The bar's own color (blue, purple while rested); add-ons 5 Wet glass while grinding,
  6 Drip off the bar, 7 Weighted hits, 8 Reflection on the rim. Checked against rounds 1-7 and plan.md (no crown splash,
  needles, glass glint, ripples, storm light or runoff). **The user took all eight.** (Pitch 8 had the rested colors
  backwards: the game's XP bar is blue while rested and purple when not; built that way.)
- **Kills round 8** (same page, round 7 in git at 1e14079; the base is a kit, `win()`, with hooks for the fall, the mark,
  the hit and drawing after the swell): A Window streaks (base), B Liquid light, C Starlight, D Etched glass, E The bar's
  own color (grinding: rested runs out after the 4th kill), F + Wet glass while grinding, G + Drip off the bar, H +
  Weighted hits, I + Reflection on the rim. Stills checked at 375 px (reflections brightened); silent check: every option
  x kill, pull, grinding, 3 pulls, 70% fills to the real value, no errors. Sounds are placeholders.
  **Verdict (2026-12-05): wrong base.** The user misspoke: the base is round 7's **C Converge**; Window streaks not liked
  at all (no marks on the glass). Round 8 is void.
- Pitch 9 (on C Converge): variations 1 Closing fan, 2 Crossfire, 3 Aim then fire, 4 Converge in depth; add-ons
  5 Sunburst afterimage, 6 Front flare, 7 Sparks thrown back, 8 Weighted hits (round 8's H, moved onto Converge).
  The user: replace 1 (Closing fan). Replacement: 1b Homing curves. **The user: build all.**
- **Kills round 9** (same page, round 8 in git at 997de44; the base is a kit, `cvg()`, with hooks for the path, the fall,
  the hit and drawing after the swell): A Converge (base), B Homing curves, C Crossfire, D Aim then fire, E Converge in
  depth, F + Sunburst afterimage, G + Front flare, H + Sparks thrown back, I + Weighted hits. Stills checked at 375 px;
  silent check: every option x kill, pull, grinding, 3 pulls, 70% fills to the real value, no errors. Sounds are
  placeholders.
  **Verdict (2026-12-05):** the user wants to build on the **Phase 1 lock A Rain** instead (variations and add-ons on it).
- Pitch 10 (on A Rain; checked against round 6's rain variations, round 7-9, plan.md's Phase 1/2 add-ons: ripples
  dropped, chains, splash-back, spout): variations 1 Beading ledge, 2 Pools join, 3 Lit from below, 4 Chasing the
  front; add-ons 5 Landing spots, 6 Bubble up (round 2's liked rising bubble), 7 Weighted hits, 8 Glitter wake.
  **The user took all eight.**
- **Kills round 10** (same page, round 9 in git at 4b57805; the lock as a kit, `rn()`): A Rain (the lock), B Beading
  ledge (a spaced row of beads ending over the front, so a 4 px gain still reads as a row), C Pools join, D Lit from
  below, E Chasing the front, F + Landing spots, G + Bubble up, H + Weighted hits, I + Glitter wake. Stills checked at
  375 px (ledge spread out, glitter bigger); silent check: every option x kill, pull, grinding, 3 pulls, 70% fills to
  the real value, no errors. Sounds are placeholders.
  **Verdict (2026-12-05):** "none of these are really differing options"; Weighted hits awkward every time (rounds
  8-10), and its line ran over the empty part (memory no-weighted-hits). Cause: every variation kept the same structure
  (drops fall onto the new part, the fill grows left to right) and changed one detail; rain has now been varied in
  rounds 6, 7 and 10, so the space left is small.
- Pitch 11 (each changes the structure, on its own axis): 1 Merge mid-fall (shape and weight), 2 Fills from the bottom
  (how the bar takes it), 3 Drizzle while grinding (timing: rain over the whole chain), 4 Lock A as it is and move on.
  The user: build 1-3, and pitch more options and add-ons.
- **Kills round 11** (same page, round 10 in git at 5230674): A Rain (the lock), B Merge mid-fall, C Fills from the
  bottom (the rising level reads on pulls; a single kill's 4 px column is small), D Drizzle while grinding (drizzle only
  over the filled side of the front). Stills checked at 375 px; silent check: every option x kill, pull, grinding,
  3 pulls, 70% fills to the real value, no errors. Sounds are placeholders.
- Pitch 12 (more, to add to round 11): options 5 Viscous drops, 6 Snowfall of light, 7 One-beat downpour; add-ons
  8 Fresh glow, 9 Mist off the hits, 10 Counter in step.
  **Verdict (2026-12-05): variations scratched;** the base is **A Rain (the lock)** as it is. Next: add-ons on it, "like
  sparks, splash, shine".
- Pitch 13 (add-ons on A Rain, each one visible thing): sparks 1 Spark kick (per drop), 2 Spark fan (last drop);
  splash 3 Droplet splash (per drop), 4 Big last splash; shine 5 Shine on the new part, 6 Front gleam, 7 Drop glint;
  8 Mist off the hits. **The user took all eight.**
- **Kills round 12** (same page, round 11 in git at bd91995): A Rain (the lock) + B Spark kick, C Spark fan, D Droplet
  splash, E Big last splash, F Shine on the new part, G Front gleam, H Drop glint, I Mist off the hits. Stills checked
  at 375 px (mist made stronger); silent check: every option x kill, pull, grinding, 3 pulls, 70% fills to the real
  value, no errors. Sounds are placeholders.
  **Verdict (2026-12-05):** "new add-ons" (none kept). Likely cause: all eight were small particle or light details
  on the hit (memory bold-addons, impact-over-spectacle).
- Pitch 14 (bolder add-ons, each changes something you'd notice): 1 Plunge glow, 2 Heating chain, 3 Pilot light,
  4 Light threads, 5 Segment glow, 6 Lens drops. **The user took all six.**
- **Kills round 13** (same page, round 12 in git at 07fff58): A Rain (the lock) + B Plunge glow, C Heating chain, D Pilot
  light, E Light threads, F Segment glow, G Lens drops (the canvas copied into each drop, magnified). Stills checked at
  375 px (plunge glow made stronger); silent check: every option x kill, pull, grinding, 3 pulls, 70% fills to the real
  value, no errors. Sounds are placeholders.
  **Verdict (2026-12-05): A Rain + B Plunge glow** (`rn({ hit, lateMore: plungeDraw })` in xp-kills.html at b501d20)
  was the user's pick, but **it is a REFERENCE, not a lock**: the user said it is a Phase 1-quality direction, not a
  design they'd be confident implementing. **1a Phase 2 restarts in a new session** (stop point 2026-12-05).
- **Retrospective (corrected with the user, 2026-12-05):** 13 rounds ended at the Phase 1 result plus one add-on, while
  1.4.0's later rounds (Alchemy and Tailoring revisits, Cooking, gathering) looked finished on round 1. The base moving
  was NOT a cause (exploring a final design moves the base), and the small element doesn't mean the moment has no room.
  A scan of the 1.4.0 sessions found seven habits this session dropped (now kit 0.10.0, `wow-design-ideas` section 13):
  1. **Checkboxes**: 1.4.0 pitched and diagnosed with AskUserQuestion (1-2 questions x 4, multi-select); here pitches
     went out as prose and I guessed why options missed.
  2. **Framing questions first** (what kind of feeling, old ideas back or not, limits); skipped here.
  3. **A fresh page, each option its whole scene**; here every option plugged into shared kits (`win`, `cvg`, `rn`), so
     options came out as variants of one base, capped at the kit's polish. **The biggest cause.**
  4. **Four options fully built**; here 7-9 thin ones a round.
  5. **Named refinement menus** after a pick (Cooking's wrist arc, hit-stop...); not offered here.
  6. **The user's own concept built faithfully**; not asked for here.
  7. **Stills to judge quality**, not only visibility.
- **Restart plan (next session):** run the kit's `wow-design-kickoff` (taste, quality bar, the rounds below as "tried",
  framing checkboxes, a fresh page `docs/mockups/xp-kills-p2.html` from the kit template with Rain + Plunge glow as A),
  pitch as checkboxes, four options each drawn whole, `mockup-critic` on stills before showing. Open question to ask in
  the framing: do the per-kill limits (about half a second, compact near the bar, AoE merged, gentle on repeat) still
  hold, or may Phase 2 go beyond them?
- **Tried and rejected in rounds 1-13** (don't re-pitch unless asked): big objects over the bar (sigil, portal,
  runestone, bell, wings, firework); window streaks; weighted hits / dents that spring back; small particle or light
  details on the hit (sparks, splash, shine, gleam, glint, mist); heating chain, pilot light, light threads, segment
  glow, lens drops. Liked as direction: Rain's drops falling into the fill, Converge (C, round 8-9), the plunge glow.
  Rounds in git: r7 1e14079, r8 997de44, r9 4b57805, r10 5230674, r11 bd91995, r12 07fff58, r13 b501d20.
- **Phase 2 restart (2026-12-05, new session, kit `wow-design-kickoff`).** Framing (checkboxes): the feeling = **a reward
  landing + a hit/impact + growing/refining**; limits kept: **about half a second, AoE merged into one, gentle on
  repeat**; "compact near the bar" **dropped** (it may use the room above the bar); material = **liquid light or the
  fight's own force**; **only new ideas** (no old ones back besides A). References the user picked: **Vampire Survivors
  gems, the Hades / Hollow Knight hit, a Destiny / Borderlands crit, Peggle scoring**. Quality bar: alchemy.html,
  tailoring.html, skillup-p2.html (Cooking), gathering-p2.html.
- Pitch R1 (checkboxes): Slug & slosh, Killing-blow slash, Shockwave reach, Lump pressed in. **The user took all four.**
- **Round 1** (`docs/mockups/xp-kills-p2.html`, a fresh page: round 13's engine and world, A = Rain + Plunge glow copied
  unchanged; B-E each draw their whole scene, own fill and own sound): **B Slug & slosh** (a slug of liquid light forms
  ~84 px above the front, falls, punches in; a bright crest runs along the whole fill as a spring-surface wave), **C
  Killing-blow slash** (a crescent sweeps across the dead mob, tears loose, flies to the front and cuts it: seam, jolt,
  a white flood settling to blue; metallic ping + thud), **D Shockwave reach** (a ring from the dead mob crosses the
  screen; each filled segment jumps as it passes; the gain slams in when it reaches the front), **E Lump pressed in**
  (a faceted lump of light lands on the front, a flat beam presses it in: "ka-chunk", sides squeeze out, white settles
  to blue). Chime notes alternate two chords (never climbing). Checks: every option x kill, grinding, pull, 3 pulls, 70%
  fills to the real value; sound code run silently, no errors. `mockup-critic` on phone stills: E most finished; fixed
  before showing: B's dip (a dent) became a bright crest inside the bar, bigger beads, a shorter fall; C's seam and
  jolt made visible, the cut's noise hiss replaced by a tick, a shorter flight; D's ring made visible, smaller segment
  jumps; E's beam starts just above the lump (not across the action bars), a softer "ka". **Open (critic):** C and D
  start at the dead mob, and WoW has no reliable screen position for a dead mob (nameplates only while shown); they
  may need the player or the bar as the source. Ask with the verdict.
- **Round 1 verdict (2026-12-05):** none kept. B, C, D (checkboxes): **too much per kill, not satisfying, looked
  generic**. E Lump pressed in "pretty well designed" (the beats: land, ka, press, squeeze, settle) but **a lump isn't
  XP**. Round 1's B-E were replaced before any commit (only this log describes them).
- Pitch R2 (checkboxes): Bead pressed in, Reaching peak, Crit stamp, Compress & fire; more: Ring cinch, Fuse burn,
  Flare & return, Tile lock-in. The user took Crit stamp, Compress & fire, Reaching peak, Ring cinch, Fuse burn, Flare &
  return (all six built).
- **Round 2** (same page; compact at the front, each a hit with a hit-stop, XP as light): **B Crit stamp** (the +XP
  number pops like a crit, holds, slams into the bar and its light sinks in; no separate counter), **C Compress & fire**
  (motes spiral into one hot point, it trembles, fires a wide beam that stands in the fill), **D Reaching peak** (the
  liquid at the front rises in a peak to catch a falling drop; neck, snap, plip), **E Ring cinch** (a hoop of light
  drops around the bar, far side behind it, cinches with a click and pinches the fill, snaps open), **F Fuse burn** (a
  spark lands behind the front, a burning edge with a tongue of light races across the new part, pop + bright cap),
  **G Flare & return** (a bead shoots up from the front, hangs with a glint, drops back hard). Checks: every option x
  kill, grinding, pull, 3 pulls, 70% fills to the real value; sound code silent, no errors. `mockup-critic`: C, D and G
  read alike (a point falling in, the same glow ending); fixed: C fires a wide standing beam (G keeps the falling
  point, no trail, a bigger glint, lower), D's peak taller and earlier, B lands left of the front with a thicker
  imprint, E's halo down and a pinch added, F's spark bigger, ticks only on pulls, more weight at the pop. **Open
  (critic, ask with the verdict):** B's big number on every kill vs a smaller one with the big one for pulls; E's hoop
  as an object / an echo of the crafting Ring.
- **Round 2 verdict (2026-12-05): F Fuse burn liked.** The user's concept: "combine it with some kind of light rain or
  tak-tak-taks leading up to the edge". Four readings pitched (checkboxes), **all four ticked**.
- **Round 3** (same page; round 2's other options stay in the file as `R2` but leave the dock): A reference, **B Fuse
  burn (round 2)**, **C Rain lights the fuse** (an even row of drops lands toward the front, tak-tak-tak-tak; the last
  lights the fuse), **D Taks chase the edge** (a spark lights it; drops land on the hot stretch behind the running edge,
  leaving lit marks), **E Taks speed up** (a bead skips toward the front, hops shorter and quicker, a tak per landing;
  the last hop lights it and the edge bursts across), **F Rain feeds the flame** (a flame sits just behind the front;
  each drop flares it and pushes it a step; the last pops it into the new front). The tak is A's tap. Checks: every
  option x kill, grinding, pull, 3 pulls, 70% fills to the real value; sound code silent, no errors. `mockup-critic`:
  E most distinct; fixed: C even (E alone speeds up), spread out, no gaps under 55 ms; D 3 drops on a kill landing
  behind the edge, the spark's odd tone replaced by a tak; F starts back so each push shows, a milder flare on a single
  kill. **Open (critic):** should the taks rise a little in pitch as they speed up (E)? How far back may the lead-up
  start (E travels ~62 px)?
- **Round 3 verdict (2026-12-05):** "slightly poorly designed"; the factor (checkboxes): **the light looks cheap**
  (glows, halos, white blocks) and **the flame itself**. Picked for round 4 (checkboxes): looks **Sparkler head, Molten
  seam, Game-style flare** (not Burning cord); lead-ups **E Taks speed up, C Rain lights it, F Rain feeds it**.
- **Round 4** (same page; round 3 stays in the file as `R3`): three looks on the fuse, B **Sparkler head** (a solid
  white head throwing sharp line-sparks; the pop a big spark burst as the head snaps out), C **Molten seam** (a 3 px
  white seam with a white-hot lip; a bright top line cooling white to pale gold, a light gold tint over the blue; the
  lip throws droplets at the pop), D **Game-style flare** (an additive star flare with thin rays, the long ray and a
  lens streak trailing back along the fill only; the pop blooms with a second flare turned 45 degrees and a hard tick),
  and a **Lead-up switch** on the page (Taks speed up / Rain lights it / Rain feeds it), so every look plays with every
  lead-up. Drops, bead and splash redrawn crisp (hard edges, no glow). Checks: every look x lead-up x kill, grinding,
  pull, 3 pulls, 70% fills to the real value; sound code silent, no errors. `mockup-critic` (fixed): B's ring read as
  an "o" and its star pop matched D (now a solid head, a spark-burst pop, a dimmer hot stretch); C still had a cream
  block (now a thin seam, a top line, a light tint; a white-hot lip off the gold frame; bigger droplets); D's streak and
  right ray crossed the empty bar (now backward only), a lighter glow, a tick at the pop; the splash lost its dark rims.
  Critic's pick: D. **Open (critic):** a pop sound per look (sparkler crackle / molten plunk / flare chime) or one
  shared; C gold on the blue bar or white to pale blue.
- **Round 4 verdict (2026-12-05):** none stuck: "Lets stick with A but remaster it, no ideas are sticking, i think A is
  our best option for xp gains. The existing raindrops are kinda ugly." Drop looks to try (checkboxes): **Glass bead
  drop, Light streak, Motes of light** and **Liquid light comet** (asked for one more; the user hasn't liked any crystal
  look). Also remaster **the landing, the swell and the plunge glow**.
- **Round 5** (same page; round 4 stays in the file as `R4`, the Lead-up switch is gone): A's rain unchanged (count,
  spacing, heights, fall, timing, tak, XP credit), four drop looks each with its own landing: B **Glass bead drop**
  (a clear blue teardrop, a white rim light and highlight; a tiny crown: a flat ring and two droplets), C **Light
  streak** (a bright head with a thin tail that lengthens with speed; a crisp V of light and a flash along the surface),
  D **Motes of light** (crisp four-point sparkles, swaying, twinkling once on landing), E **Liquid light comet** (a
  round drop with a white core and a short tapered liquid tail; splats flat). Shared remaster: the **swell** is a real
  liquid surface that rises where each drop lands and settles (never dips), drawn over the frame like A's; the
  **plunge** is a thin light column to the bottom that spreads there as a line (no halo). Checks: every option x every
  moment fills to the real value, no errors; phone-size stills. `mockup-critic` (fixed): the swell stacked into a
  pale wedge (now one bump per landing, max 4*BIG, tapered at the head, settles by ~0.6 s, closer to the fill colour);
  the plunge was invisible on a phone (now a 2.6 px column with a white bead, 0.18 s down, a 2.5 px bottom line out to
  15*BIG); landings spilled into the empty part (now clipped at the head); B bigger crown droplets and highlight; C
  thicker streak, tail capped, longer V; D landing star smaller (4*BIG) and no fuzzy outline; E narrower hard-edged
  tail, outlined head, a visible splat. Critic’s pick: B. **Open (critic):** a subtle swell inside the frame line or a
  bold rise above it; may landing splashes rise above the bar.
- **Round 5 verdict (2026-12-05):** none: "they all feel kinda stiff, awkward, too big, and/or don't feel like a nice
  gentle impact; the effects have been looking weird." Asked why 1.5.0 struggles when 1.4.0 had excellent animation and
  visual design. Causes the user ticked (checkboxes): **nothing real to copy** (1.4.0 moments acted out real actions:
  a pour, a stitch, a strike; XP's "liquid light" has invented physics, so it comes out stiff) and **stiff motion,
  judged from stills** (A's drops accelerate and stop dead at an even 45 ms beat; nothing eases into the contact; the
  critic only sees frames). Not ticked: too small/too short, sized for the phone. Next: **drop the rules for now**.
- **Round 6** (same page; round 5 stays in the file as `R5`): no rules (none of the earlier limits on size, time,
  objects, glows or the empty bar), and three options that each copy a real thing's motion, picked by the user (checkboxes; Sand trickle not picked):
  B **Fireflies to a lantern** (lights lift slowly out of the kill, wander, pulse on and off with dark gaps, drift in on
  a sine ease with a bow, shrink into the bar; each warms the fill like a lantern; the front eases forward; ~3 s),
  C **Ink drop in water** (the dark empty part is the water: a drop falls in just past the front, carries on along the
  bar with a stem, slowed by drag, rolls into a mushroom cap and blooms in blue clouds and three tip-curled threads;
  the settling ink becomes the fill; ~1.8 s), D **Honey pour** (a stream from a drip 30 px above thins as it falls,
  coils in loops on the bar, laid along the new part; it thins, snaps, the top springs back, a last drop falls, the
  loops flatten and spread into the fill; ~2 s). Checked with filmstrips (motion), not single stills; every option x
  moment fills to the real value (3 runs, random timings), no errors. `mockup-critic` (fixed): B darted (now 1.6-2 s
  sine approach, slow lift-off, real on/off pulses, bigger, sinks in, front eased; fill by count since they can arrive
  out of order); C read as frost (rebuilt with the empty bar as the water); D's source and coil (shorter stream with a
  drip, slower bigger loops on a fixed step, flatten-and-spread instead of sinking, an audible snap). Critic's pick: D,
  then B. **Open (critic):** about 2 s per kill vs ~1.2 s; start at the mob (only B) or above the bar; honey in XP
  blue or warm amber.
- **Round 6 verdict (2026-12-06):** "Firefly is kind of cool; I want to see options of this where it has more impact
  to the XP bar, including impact effects." Pitched four impact versions (checkboxes); all four ticked.
- **Round 7** (same page; round 6 stays in the file as `R6`): round 6's firefly flight shared (`ffMake/ffAt/ffDraw`),
  each option its own contact, effects and hit sound: B **Moth into a lamp** (hover with a small lift, dart straight in;
  a soft tick, sparks thrown up, the lamp flickers bright-dim-bright around the hit, a small freeze), C **Swarm and
  slam** (they gather above the front and circle tighter, pull up, one crisp core drops with a short trail: a freeze, a
  white column and edge flash, a shockwave along the whole fill, sparks, an 88 Hz thump; the whole gain at once),
  D **Embers catching** (warm embers speed into the bar; each catches: a small flame tongue, orange sparks, a warm glow
  creeping along the fill that cools to blue, a soft low crackle, a small freeze), E **Fireflies in a jar** (they speed
  into the glass, bump with a clink and a thin flat ring, bounce, slip in through the top and keep drifting and blinking
  inside the fill; the last makes the jar flare: a gleam along the glass, the top hairline lit, a low tunk under a
  chord). Single kill lengths: about 4-5.7 s (rules off). Checks: every option x moment fills to the real value (2
  runs), sound code silent with no errors; filmstrips. `mockup-critic` (fixed): D and E slowed to a stop before
  contact (now speed into the bar); sparks too small; hit-stops on single kills; B copied C's shockwave (now a lamp
  flicker), harsh 3.2 kHz ticks and crackles softened; C's white ball blob (now tight circling points and a crisp core);
  D's halo now warm; E's clinks an octave lower, the slip-in shown, a physical end. Critic's pick: C, then D.
  **Open (critic):** a freeze on every single kill or only pulls; may an option recolour the fireflies (as D does).
- **Round 7 feedback (2026-12-07, on the PC):** "liking this direction quite a bit", but worried about too much on
  screen at once (the same worry that dropped round 4's orbs: 5+ mobs and loot rain). Picked (checkboxes + notes):
  **zip to the bar** instead of floating long, **faint until near the bar**, and **big impact for big moments** using
  the ideas already liked (quests: A Comet + impact, I Shatter, H Orb fountain's "trrring", the Rising sound; 10%
  crossings: Notch run; level-up: Ascension, Cinematic), to polish later. Changed on the page (all four options): a
  shorter start, a 0.5-0.7 s zip with less bow (D and E speed into the bar), the fireflies dim (25%) and small (60%)
  over the play area and brighten in the last ~95 px above the bar. First hit now 1.2-2.3 s after the kill (was
  2.5-3.4 s), done by 2.6-3.9 s. Fills checked in every moment, no errors.
- **Zip + faint verdict (2026-12-07):** the faintness "reads like it's too weak"; rethink: **not crossing the screen
  much, a nice zippy impact**. Pitched four near-the-bar ideas (checkboxes), all four ticked.
- **Round 8** (same page; round 7 stays in the file as `R7`): everything starts at the bar or just above the action bars,
  done in about 1.5 s: B **Skipping stone** (comes in low from the left along the fill's top, skips with shorter,
  quicker hops, a flat ring, two droplets and a rising tap each (the trrring), dives into the front: a splash crown,
  thump, a small freeze, a ripple), C **Kingfisher dive** (pops up just above the action bars over the front, hovers with
  a flicker, tucks up, dives steeply with a streak: a splash crown falling back, a flat ring, a ripple, a bead sinking),
  D **Shooting star** (a short streak at a slant from above the action bars strikes the front: a freeze, a column and
  six short rays, sparks thrown forward, the fill lurches with a bright edge, a deep hit, embers settle),
  E **Firefly flush** (2-3 fireflies, 5 for a pull, flushed off the action bars near the front: jump, flit, zip down;
  a tick, sparks and a flicker each). Checks: every option x moment fills to the real value (2 runs), sound code silent
  with no errors; filmstrips at PC size. No `mockup-critic` this round (the agent wasn't available in the session).
- **Round 8 verdict (2026-12-07): D Shooting star picked** for kills. Next: refinements (checkbox menu).
- **Round 9** (same page, opens on D; round 8's D stays in the file as `D8`): refinements picked (checkboxes) as
  switches on D, all on by default: **Pull = volley** (several kills at once: two small stars, tak-tak, then the big
  one with the rest of the gain), **Scorch** (a hot mark at the strike cooling white, pale gold, blue over 1.1 s),
  **Fill surge** (the fill shoots up to 10 px past the front with the hit and settles back; replaces the bright jolt
  edge when on). **Hit sound** row to compare: **Crack** (warm crack + low tail, default), **Boom** (round, rumbly),
  **Star note** (a soft bell stepping through the pentatonic kill to kill, over a soft thud). Not picked: angle from the
  fight; the current thud. Checks: every switch combination x moment fills to the real value; all three sounds run
  silent with no errors; a pull filmstrip at PC size. No critic (agent unavailable).
- **Round 9 verdict (2026-12-07):** the ting on the way in is out (the user didn't like a sound before the impact; the
  star now hits in silence until contact). Crack, Boom and Star note all disliked. **Round 9b** (same page, hit sounds
  only): **Felt drum** (default: soft mallet on a deep drum, a small natural pitch settle, felt thud, no click), **Wood
  knock** (two woody partials and a short body, stepping through the pentatonic), **Crystal clink** (glassy inharmonic
  partials with a short shimmer over a soft low contact, stepping through the pentatonic). Small volley stars play at
  half volume and a bit higher. The user tries them "in hopes of narrowing it down"; a game sound stays a later option.
- **Round 9b verdict (2026-12-07):** none of the three; the direction lies between Wood knock and Crystal clink, crystal
  makes the most sense but was too high and glassy. **Round 9c** (four picked from a checkbox pitch, all lower, no
  shimmer): **Muted crystal** (default: the crystal an octave and a half lower, overtones damped, a solid gem tok),
  **Stone tap** (a pebble on stone, dry and mineral), **Kalimba note** (a tine over a wooden box, warm note from the
  scale), **Low bowl** (a small singing bowl, warm metal, short gentle ring).
- **Round 9c verdict (2026-12-07):** none; Kalimba and Low bowl "not a bad direction" but would grate over hours.
  Diagnosis (all ticked): the ring lasts, a clear pitch, too present (and "not sure"). New rules for the per-kill hit:
  stops almost at once, no clear note, quiet under the game. **Round 9d** (picked from a checkbox pitch; Padded knock
  not picked): **Marble in felt** (default: a round, muffled tock), **Ember pop** (a soft pop and two faint crackles;
  goes with the scorch), **Pebble in sand** (a soft, gritty, very short thud). All at 70% of the earlier level, varied
  a little per hit.
- **Round 9d verdict (2026-12-07):** the user likes the direction, but the sounds are "still kind of off" and they
  can't name why. **Round 9e**: a Tune row (Weight, Brightness, Length, Level sliders, 0.4-2, with values shown and a
  Reset) to find it by ear on any of the three sounds; the user reports the values that sound right.
- **Round 9e note (2026-12-07):** before trying the sliders, the user named the goal: **short, gentle, but impact, and
  a collect moment** (collecting energy or a mote). **Round 9f** (all four from a checkbox pitch; each a soft contact
  plus a "taken in" part; Tune sliders kept): **Absorb blip** (default: a muffled tock with a tiny upward blip inside),
  **Drop into water** (a brief rising plip that closes at once), **Swallowed hum** (a low thump, a warm tone swells and
  cuts off), **Damped pickup** (two quick low notes up a fourth, muffled, cut short).
- **Round 9f verdict (2026-12-07):** the user likes **Absorb blip, Swallowed hum and Damped pickup** ("pretty nice";
  Drop into water out) but fears they'd get annoying over hours. **Round 9g**: Long play switches (picked; Rotate the
  three not picked), all on: **Darker on repeat** (in a grind each next kill a little darker and shorter, up to 4
  steps, reset after a 4 s pause; a pull is always full), **Softer front** (18 ms attack instead of 4), **Lower and
  smaller** (4 semitones lower, 25% quieter).
- **Round 9g verdict (2026-12-07):** **Darker on repeat** and **Lower and smaller** help most; **Softer front off**.
  Swallowed hum out; torn between Absorb blip and Damped pickup. Liked "Absorb for kills, pickup for pulls" but the two
  are too different (jarring). **Round 9h**: one family that grows on a pull: **Absorb, 2nd blip on pulls** (default:
  a second blip a fourth up on the pull's big star) and **Pickup, 1 note kills / 2 pulls** (one muffled note per kill,
  both notes on a pull). Plain Absorb blip and Damped pickup stay in the row to compare.
- **Round 9h verdict (2026-12-07): kill sound LOCKED = Absorb, 2nd blip on pulls** (`starSnd` 'absorb2' in
  xp-kills-p2.html): a muffled tock (190 Hz, 4 semitones down) with a tiny upward blip inside (420 -> 700 Hz times the
  pentatonic step, half steps), the pull's big star adds a second blip a fourth up; with **Darker on repeat** (grind
  steps darker and shorter, 4 steps, reset after 4 s, pulls full) and **Lower and smaller** on, **Softer front off**,
  no sound on the way in. Tune sliders at 1.0.
- **Star switches (2026-12-07):** **Pull = volley LOCKED**; Fill surge likely locked; Scorch open. **Round 10** (add-ons,
  all four picked from a checkbox pitch, switches off by default in an "Add-ons" row): **Pulse back** (a pulse races
  back along the fill to its start, 0.4 s), **Gain lit** (the slice this hit added lights white-gold and cools, 0.6 s),
  **Edge shockwave** (a thin line of light runs both ways along the top edge, shorter forward, 0.45 s), **Mote pull-in**
  (6 motes, 2 for a small volley star, on the fill near the front drawn in to the strike from 0.14 s before the streak).
  Checks: zoomed stills of a kill with all four on at PC size. No critic (agent unavailable).
- **Round 10 verdict (2026-12-07):** **Edge shockwave** and **Mote pull-in** kept (now on by default); Gain lit "a good
  idea but doesn't read well"; Pulse back out. The user noted some add-ons had weird interactions with the bar's edges.
  **Round 10b** (new add-ons from a checkbox pitch, off by default): **Gain wipe** (Gain lit redone: a wipe brightest at
  its leading edge across just the gained slice, a blue-white tick at the old front; shows only when the slice is 10 px
  or wider, so pulls, not single kills), **Sparks skitter** (4 of the hit's sparks land on the top rim and skid up to
  30 px, round dashes, life 0.5 s), **Frame glint** (a glint slides forward along the bottom gold rim only; the top rim
  is the shockwave's), **Star glint** (a small four-point star on the front, turned 45 degrees and kept inside the
  bar's height, 0.4 s, halo clipped to the fill). **Edge fixes**: every fill-clipped effect now clips to the bar's
  rounded inside (no square corners past the frame); motes clipped to the bar; shockwave on the gold line and 4 px in
  from the ends; the flash column clipped to the bar (it stuck 2 px past both rims); the surge is a soft brightening
  that fades out past the front (it was a square solid box with a white edge on the empty part) and never passes the
  bar's end; embers are round dots at or behind the front. **mockup-critic** ran (as a general-purpose agent with the
  kit's critic prompt) on zoomed filmstrips; all its fixes applied. Its pick: Sparks skitter (the only one with contact).
- **Round 10b verdict (2026-12-07):** Frame glint liked (more noticeable, or like the shockwave); Gain wipe and Sparks
  skitter not noticeable. Keep working on shockwave/glint, mote pull-in and star glint with variations. Multi-kill: no
  spam. Still awkward bar interactions (user stills: the pull-in made a blob past the front; a hard line on the bar).
  "Overall we need better, more high quality animations."
- **Round 11** (all variations picked from a 4-question checkbox pitch; three pick-one rows, big star only):
  **Rim light**: Shockwave (r10), Stronger shockwave (top rim, bolder heads, stronger afterglow), **Rim run** (default:
  both rims), Rim flare (the frame flares in place, white core cooling to gold), Struck string (a pulse, then an echo
  reflected back from where the heads faded). **Pull-in** (0.32 s before the hit, converging on the strike point):
  **Gather** (default: warm motes drift in, accelerate, peak at contact), Mote stream (a line of motes, no guide line),
  Front inhale (the fill's last stretch dims, flares back softly), Shed by the star (the star drops motes into the
  fill). **Star glint**: **Twinkle** (default: two twinkles, short forward arm), Cross flare (forward arm at most 6 px),
  Resting star (stays on the front until the next kill, fades after 6 s idle), Landing star (shrinks into the front
  during the hit's freeze, kept off the action bars). **Multi-kill** (picked: Bigger, not more + One at a time; the
  user: the first effect must not end abruptly): effects grow with the kill count (K = 1 + 0.12 per extra kill, up to
  5); a new rim, glint or pull-in eases the old one out over 0.18 s. **Quality / edge fixes**: new soft-light helpers
  (rimHead, rimBand, softStar: gradient strokes, round caps, fades before the rounded ends, no hard polygons); scorch is
  a soft glow on both sides of the front; flash column has soft sides; surge starts soft; small volley stars' scorch at
  half strength. Critic (general-purpose agent with the kit's critic prompt) ran on filmstrips; all its fixes applied;
  a grind filmstrip checked the handoff. Its likely picks: Rim run, Gather, Twinkle.
- **Round 11 verdict (2026-12-07): picks** - Pull-in = **Front inhale**; Star glint = **Landing star**; Star switches =
  **Pull = volley + Fill surge** (Scorch off); Rim light between **Rim flare** and **Struck string**. Round 11b: the page
  opens on the picks, and the Rim row adds **Flare + string** (the frame flares at the strike, the pulses run out, the
  echo comes back) to compare with the two.
- **2026-12-07: 1a XP on kills LOCKED** (look and sound; page `docs/mockups/xp-kills-p2.html`, defaults = the lock).
  The user: Rim flare "isn't too noticeable but probably a good pick for small XP gains (kills)". The locked kill effect:
  - **Base D Shooting star**: a short streak cuts in at a slant from just above the action bars (0.17 s, no sound on the
    way in) and strikes the fill's front: a tiny freeze (`hit2`), short rays, a soft-sided flash column inside the bar,
    sparks thrown forward, embers on the rim at/behind the front. **Pull = volley** (2 small stars, then the big one
    with the rest of the gain). **Fill surge** (a soft brightening past the front that fades and settles back). Scorch off.
  - **Pull-in: Front inhale** (0.32 s before the big star lands: the fill's last ~64 px x K dims as its light is drawn
    into the front, the front brightens, 3 motes ride in; on the hit the stretch flares back softly, 0.3 s).
  - **Star glint: Landing star** (timed in real time so it lands during the freeze: a soft four-point star 24 px x K
    shrinks into the front in 0.1 s, arms capped at 1.5x the bar's half-height, then a small glint fades by 0.4 s).
  - **Rim light: Rim flare** (no travel: both gold rims flare around the strike, half-length 44 px x K, a white core
    cooling to gold, gone by 0.85 s; fades before the bar's rounded ends).
  - **Multi-kill**: pull-in, glint and rim play on the big star only and grow with the kill count (K = 1 + 0.12 per
    extra kill, max +5); one at a time: a new one eases the old out over 0.18 s.
  - **Sound**: Absorb, 2nd blip on pulls + Darker on repeat + Lower and smaller (see the round 9h lock above).
  - Helpers to port: rimBand, softStar, r11Pin (inhale), r11Glint (land), r11Rim (flare), r11Claim/r11Live, starSnd.
  Next for 1.5.0 XP: quests and the other big moments (liked ideas kept: quests A Comet + impact, I Shatter, H Orb
  fountain's "trrring", the Rising sound; 10% crossings: Notch run; level-up: Ascension + a Cinematic every 10th level).

### 1a build (2026-12-07): proof of concept, in the addon
- **Files**: `XPBar.lua` (the shared XP bar module: find the bar, own the fill, ease the front at the page's rate 22,
  level rollover, the hit freeze, one-at-a-time claims, per-frame pooled drawing on top of the bar and inside it,
  sparks, test simulation) and `XPKill.lua` (the kill effect, grouping, sounds, the "XP bar" settings page with Test
  kill / pull / grind / pulls / level). First page switch: **XP bar effects** (`noXP`). Sounds: `Media/XPK<v><d><p>`,
  `XPP<v><p>`, `XPS<v><p>` (114 files, ~0.9 MB: one per volume step x darkness x pentatonic step, the game can't set a
  sound's volume), rendered by `tools/render-media.html` (`renderAll('XP')`), a plain kill peaks near -2 dB. Texture
  `Media/XPTail.tga` (the streak's tail, laid along a Line).
- **Multi-kill rules (the user, 2026-12-07)**: every kill sends its own "X dies, you gain N experience" line (party kills
  too, same message); kills are grouped by time: the first starts a **0.25 s** wait, each next one extends it, never past
  **0.6 s** from the first (AoE deaths land within ~0.1-0.4 s; separate kills are a GCD or more apart). **Volley at 2+**
  kills. **One at a time**: a new star plays at once and eases the old rim/glint/pull-in out (0.18 s). The XP amount is
  read from UnitXP, so rested and group bonuses just count (no rested look yet: 1d). A kill that levels you: the fill
  runs to the end, holds 0.4 s, rolls over (plain; placeholder for 1c), testable with **Test level** (pretend XP). No XP
  bar shown (max level, the bar shows reputation): nothing plays. A gain no kill line claims within 0.15 s (quests,
  exploring) slides in plainly. Party kills could be told apart later (combat log PARTY_KILL names the killer).
- **Deliberate differences from the page**: no world jolt (the page's hit shook only "you"; the game can't); the
  session glow and the "+XP x5" counter left out (not in the lock; the game shows its own XP text; ask the user); the
  star starts 10 px (page) above the real action bars' top (the page assumed two rows), kept 30-160 px above the bar;
  the rims sit 0.5 px (page) outside the fill like the page, which on Forever is on the frame's gold line; the page's
  per-hit +-5% weight wobble dropped (the pitch steps vary it); small volley stars always at darkness 0; canvas round
  caps are soft gradient rects; the streak's tail is one tint (white-blue) fading along its length; glows use Glow.tga.
- **Not tested in game yet.** Test list: Test kill / pull / grind / pulls / level on the XP bar page; then real kills
  (one mob; an AoE pull of 3+); a quest turn-in (plain slide, no star); a real level-up; /reload mid-effect.
- **In-game test 1 (the user, 2026-12-08)**: "pretty dang good", "impressed with the animations". Fixes: our fill looked
  brighter/glossier than the game's (sliced by atlas info; now sliced from the game's own fill texcoords, blend copied,
  `DopamineLootDB.xpFillDiag` saved on each take-over) - then "looks pretty dang good"; tests jumped back at the end
  (pretend XP: now ease back); effects stayed blue when not rested: now a **purple palette** for the normal fill
  (`XPBar.Pal()`, picked from the fill's atlas; gold rims and white flashes unchanged). Purple tints are our pick.

### 1b XP on quests
- **Kickoff (2026-12-08, kit `wow-design-kickoff`).** Framing (checkboxes): a turn-in is **its own idea** (not the kill
  star's bigger payoff) and a **reward landing** (something heavy arrives and lands with a hit and a satisfying fill);
  old ideas: **Comet + impact as A** (copied unchanged), the **Orb fountain's trrring** may come back inside a new idea,
  otherwise **only new ideas**; limits: **unsure** → my default: about 1.5 s, may use the room above the bar, back-to-back
  turn-ins step down (shorter, quieter); a quest that levels you: **plain rollover now**, designed so it can **hand off to
  the level-up** later. Quality bar as in STATE.md (alchemy, tailoring, skillup-p2 Cooking, gathering-p2).
- Brief: the element = the game's XP bar (12 px, full width, action bars right above it); fantasy = a reward landing with
  weight; what carries it = the fill's new part; neighbours not to echo = the kill star (a slanted streak into the front),
  loot rain; the bar to clear = the 1.4.0 quality-bar pages.
- Pitch R1 (checkboxes, two questions of four): Rolling charge, Floodgate, Pile driver, Tally run; Pendulum strike,
  Bowstring, Molten channel, Water balloon. **The user ticked all eight**; first to build (checkboxes): **Rolling charge,
  Floodgate, Bowstring** (the other five wait for round 2 if none hits).
- **Round 1** (`docs/mockups/xp-quests.html`, a fresh page: A = Comet + impact with xp-p3.html's engine, swell, segment
  pops and the Rising sound copied line for line; B-D each draw their own scene and sound on the game's plain fill):
  **B Rolling charge** (a ball of light rolls in from the bar's start along the top of the fill, accelerating; each notch
  lights and taps a rising pentatonic note, quickening into the trrring; it drops into the bar at the front: 60 ms freeze,
  deep thunk, flash column, flat ring, crown of droplets; its momentum becomes a surge laying the new part; a G major
  bloom when it stops), **C Floodgate** (a gold gate rises at the front with a clack; currents in the fill run to it and
  light pools above the bar behind it; it strains, trembling and heating, under a low hum; it lifts and a flood hump
  races along the new part with spray, slams at the new front: a sheet of light up, a freeze, a thud, a low open-fifth
  bloom; a wave rolls back along the fill), **D Bowstring** (a line of light from the bar's start to the front, where the
  front is an arrow of light, is drawn up into a V with creaks, held trembling, loosed with a low thwack and a damped
  vibration; the snap runs along the string to the arrow, which flies along the new part laying the fill; it buries
  itself with a thunk, quivers and sinks in; a D major bloom). Back to back: shorter build-ups, quieter, the 3rd without
  the bloom. Moments: Quest, Small quest, 3 in a row, Quest that levels you (plain rollover, a "Level 25" note).
  Checks: every option x moment fills to the real value, no errors; filmstrips at PC size; fixes: B's ball sank past the
  front (now drops at the front), D's string and arrow made bolder.
  `mockup-critic` (general-purpose agent with the kit's prompt) on PC-size filmstrips; fixed: **D rebuilt as a real bow**
  (the first build pulled the string up into a V but fired the arrow sideways: invented physics; now a small bow of light
  stands up at the front, tips 10 px above and below the bar, the string is drawn back along the fill into a V and the
  arrow flies along the bar; nothing past the front); B's surge read like D's trail (now the fill swells 3 px past both
  edges behind the head) and its stop had no hit (now a 50 ms freeze and a soft 90 Hz knock under the chord), hops 3.2 px,
  a faster start; C shorter (pool 0.42 s, the wave back 0.55 s), lower (gate 16 px, pool 10 px), noise bursts replaced by
  a tonal knock and a droplet patter. Critic's pick: B. **Open (critic):** where should the hit land: at the old front
  (B: drops in, then spreads), at the new front (C, D: carried, then slams), or both?
- **Round 1 verdict (2026-12-10):** none of B-D; "they don't feel very satisfying compared to A the lock. A feels much
  more impactful and like you gained a reward."
  The user (2026-12-10): "most likely I will stick with A but I want to see where this can go before I lock too soon"
  (as with kills, where pushing through found the shooting star). What makes A a reward (checkboxes): **one big slam**
  and **the Rising sound** (not ticked: that it comes from you, the liquid swell). Direction: **new ideas built on A's
  strengths**.
- Pitch R2 (checkboxes, every option ends in one big slam with the Rising sound): Heavy lob, Slab drop, Thunderclap,
  Skyfall; Bounce-in, Hammer throw, Wrecking swing. Ticked: **Heavy lob, Thunderclap, Skyfall, Hammer throw, Wrecking
  swing**; asked which four first: "do all 5, I'll take the slowness this round".
- **Round 2** (same page; round 1's B-D in git at 69d9eaf): each option ends in A's own slam (`impact()`: freeze, world
  shake, the shockwave both ways, the quest sound with its step-down) and floods the new part like A; each arrives its
  own way: **B Heavy lob** (swells out of you, dips, heaved up in a high arc, hangs, drops faster as a spot of light grows
  on the front, squash, slam, wide ring, droplets), **C Thunderclap** (leaves you, splits; the halves sweep out wide above
  the front, hang a silent beat, swing in on arcs and clap together just above the front: flattened, a sheet of light
  between them, a ring through the air, the slam), **D Skyfall** (shot straight up off the top of the screen; a silent
  held beat, the front pulses twice; plummets straight down with a long streak: the biggest slam, a column of light, two
  rings, debris), **E Hammer throw** (whirls round you twice on a wire, faster on a widening circle, behind you dimmer;
  released on the tangent that points at the bar, flies flat into the front; the wire whips back), **F Wrecking swing**
  (pulled back from you on a line, hangs, swings down in a big arc into the front side-on, chunks blown forward, rebounds
  and fades). The Quest sound row now applies to every option (Rising by default). Event to slam: A 0.43 s, B 1.2,
  C 0.78, D 1.07, E 1.08, F 0.97. Checks: every option x moment fills to the real value, no errors (the 3-in-a-row moment
  lengthened to 8.4 s so the third lob finishes); full-screen and contact filmstrips at PC size.
- Critic fixes (round 2): B-F now carry A's whole reward layer (the "+XP" counter, segment pops, +10% ticks) so only
  the arrival differs; a soft low hum under each build-up (cut by the slam, quieter back to back); B quicker (apex
  85 px, a 12 px dip-and-heave); C halves r 10, opened 190 px wide; D hold 0.2 s with a ring tightening over the spot;
  E whirl 90x30 with a 2 px wire; F hangs from a visible anchor and hits 20 degrees short of vertical (it smashes down
  into the front instead of skimming). New moment "Quest, bar at 22%" (the front far left of you, so the paths differ).
  Event to slam now: A 0.43 s, B 0.93, C 0.78, D 0.85, E 1.12, F 0.88. Critic: B is the closest to A, E and F both
  swing a ball on a line (keep one), all five share one ball; its pick C Thunderclap. Open question: back to back,
  should the build-up play every time, only on the first turn-in, or be cut under 0.6 s?
- Round 2 verdict (the user, 2026-12-10): "Yeah, let's just iterate on A." B-F set aside (in git at 37be8af); A
  stays the base, refinements next (as switches on A).
- Iterate on A (checkboxes): push **Bigger slam, Comet build-up, Contact pieces** (not "reward after"). Back to back:
  the user was unsure; my recommendation: **Chain** (hand-ins come in twos to fives, each keeps its slam; only the
  first plays the build-up, the next within 3 s launches at once, shockwaves stack, the sound steps down).
- **Round 3** = switches on A (each's first choice is the lock): Slam Locked / Heavier (freeze 0.12 s, impact 1.5,
  62+125 Hz sub-thump stepping down back to back) / Heaviest (impact 2, freeze 0.16 s, the filled part flashes white,
  a second shockwave 0.12 s later); Build-up Off / Gather (0.28 s: motes rise from your feet and spiral in, the comet
  swells, soft hum) / Backswing (0.3 s: swung back and down to the side, held, snapped out faster); Contact Front glint
  (the front brightens inside the fill as the comet nears) / Droplet spray (splashes up, lands back on the fill, away
  from the counter); Back to back Full every time / Chain; new moment "3 fast" (0.7 s apart). Event to slam: off 0.43 s,
  gather 0.70, backswing 0.64. Critic: dropped Light column (light-only payoff) and Crater ring (doubles the
  shockwave), Target ring became the Front glint (the ring sat over the empty part); its likely set: Heavier +
  Backswing + Droplet spray + Chain. Open: is Heaviest's flash too much for how often turn-ins happen?
- Round 3 feedback (the user): back to back "can't really tell a difference" (Chain only skipped the build-up, which
  is off by default), and on the 3rd turn-in "the sound heavily drops in quality to an unsatisfying thump". Fixed: the
  3rd+ plays the short Rising at 72% (never the bare thump); Chain now also grows each chained slam (1x, 1.35x, 1.7x).
  "At this point I'm looking for visual add-ons/polish, then we can focus on specifics."
- Pitch R4 (checkboxes): ticked **Shatter, Molten comet, Skid sparks, Contrail, Surge crest, Afterglow, Counter slam**
  (not Orb fountain). **Round 4** = toggles on A (rows Add-ons / Payoff): Shatter (2 px cracks inside the fill, 7
  shards fall back into the new part, one soft note for the batch), Molten comet (a wide soft 10-point trail, an 11 px
  head, embers that drop), Skid sparks (grind forward along the top of the fill, kick dots, fade before the front),
  Contrail (the path hangs 0.7 s, then motes drift down behind the front), Surge crest (a crest with a 4 px lip leads
  the flood, splashes at the new front), Afterglow (the new part breathes once, 1.2 s), Counter slam (the +XP drops in
  after the freeze and bounces; chained ones drop only 14 px). Critic fixes applied (above); its pick Molten comet +
  Counter slam; clashes: Shatter+Crest+Skid crowd the front, Crest+Front glint double the glow, Molten+Contrail+Shatter
  get swarm-like.
- Round 4 verdict (the user): "I can't really tell much of a difference with any of these add-ons other than Molten
  comet and Contrail, pretty disappointed." Why: the other five live on the 12 px bar inside the slam's half second,
  and were judged from 1:1 bar crops; only the two in open air registered.
  The user's direction: "different in the air options; the molten feels like particles just falling like leaves or
  dust from a spawn point, not burning off the orb, and the contrail is a weak add-on. And probably go bigger at the
  bar, not necessarily more effects, but bigger animations not so focused on inside the bar."
- Pitch R5 (checkboxes): ticked **Meteor burn, Escorts, Shock rings** (in the air) and **Impact plume, Air dome, Big
  number, Debris arcs** (at the bar, above it). **Round 5** = toggles on A replacing round 4's (rows In the air / At the
  bar): Meteor burn (flame tongues 6-10 px wide, 14-20 px long, torn off the back of the orb with 15-50% of its speed,
  fanning sideways, flickering, no gravity), Escorts (two 7.5 px orbs with trails spiral round the comet from 70 px,
  then smack in 0.1 and 0.2 s after it with soft varied taps stepping down), Shock rings (four rings punched across
  the path as it speeds up, the last lingers 0.5 s), Impact plume (14 big drops thrown 90-150 px up, raining back onto
  the fill), Air dome (a half-dome of shock rising ~160 px over the action bars), Big number (the +XP punches up at 2x,
  holds 0.3 s, settles), Debris arcs (5 chunks 10-15 px blown high, two bounces, roll to a stop on the fill). Judged at
  full-screen size this time (memory judge-at-full-screen). Critic: most visible Air dome, Big number, Shock rings;
  plume and debris share a mechanism; dome + plume + debris merge into one blob when on together; burn + rings work in
  flight, dome + big number at the bar. Open: may effects cover the action bars (dome, plume)?
- Round 5 verdict (the user): the in-the-air add-ons "feel too big / too many effects and the animation would need to
  slow down for this to be processed properly; focus on the impact instead". **Air dome liked**; the others "feel
  off, like they don't belong, especially Big number; Debris arcs could work but doesn't really look right". Direction:
  stop piecing together add-ons that don't theme together; **work on comet/impact VARIATIONS** (whole cohesive takes).
- New requirement (the user): **2 or 3 impact levels by XP gained relative to the level** (slam, look and sound
  scale), e.g. under 10-20% lowest, over 20% middle, over 40-60% highest (values not final).
- Pitch R6 (checkboxes): variations Dome slam + Depth charge ticked, "2 new ideas" asked for; Held breath (dimming) out
  for repeatable moments ("could be cool, saved for the right moments"); Hammer stroke out ("the most awkward moments
  were the Bowstring and Backswing"). Tiers: **3: under 10% / 10-25% / 25%+ of a level**.
- Pitch R6b: ticked **Implode-burst, Cannonball, Starburst** (the user, on tiers: "don't worry about the tiers for now,
  we get those once we lock in a style; these lock-ins become the mid-level default, then low/high versions"; and
  "clean up the page: slam, build-up, contact, in the air, at the bar, back to back don't need to be there; just work on
  the design/theme"). Rows hidden (code kept); the page shows Variation, Moment, Quest sound.
- **Round 6** = whole comet + impact variations (row Variation, default Dome slam): **A** (the lock), **Dome slam**
  (A + the Air dome: half-dome R 160 over the action bars, 4.5 px rim held 40%, fill .25), **Depth charge** (the comet
  punches into the fill with a small thud and vanishes, 0.08 s glow from inside bleeding above the bar, then the blast:
  impact 1.5, low boom under the Rising, the biggest dome R 260, drops thrown up that land back on the fill),
  **Implode-burst** (from 45% of the flight 16 motes rush in to the spot on 25-40 px streaks over a soft swell, then a
  quick dome), **Cannonball** (drops onto the fill 200 px behind the front and runs flat along it with a bright run
  inside the fill and a low rumble, a thud and spray up and back; no dome), **Starburst** (9 straight rays fan out above
  the front 0.03 s after the slam and retract, a glassy struck note; no dome). Critic fixes applied (each its own sound
  and look; Depth's beat cut from 0.14 to 0.08 s; Cannon's spray kept off the empty part). Critic pick: Depth charge.
- Round 6 verdict (the user): "these don't really read as different variations or themes, they read as add-ons; I was
  expecting different animations/assets". Depth charge and Dome slam "read the exact same visually"; Cannonball
  "awkward: an unnecessary turn that looks like an awkward L". Keep **Implode** as an idea; Depth charge's idea is
  "kind of cool" but "pretty much the same idea as Implode". Next: new whole themes (own object, flight and impact).
- Pitch R7 (checkboxes): the user wants **themed scenes**, not one object ("we are thinking too safe, a single object
  doing something rather than a scene"; "comet should be a literal burning object with a flaming tail"; galactic
  effects like supernova/black hole for implode); our own drawn art, animations and assets vastly different from each
  other (like the 1.4.0 skill-up rounds). Kept as ideas: Orb cascade, Star core (became Starfall). Picked: **Comet
  strike, Black hole, Tidal wave, Eruption, Starfall**.
- **Round 7** = row Scene (default Comet strike; A the lock kept to compare), each a whole scene ending in A's slam and
  flood (`SCENES` in the page): Comet strike (a tumbling dark rock with a lit rim, a billowing flame tail that cools
  white to blue, the bar lit ahead, crater flash, low boom, molten splash, smoke ring rolling along the bar), Black hole
  (opens above the front with a tilted disk, light streams in from you and around over a hum, collapses with the disk
  spinning up, drops into the bar: supernova of straight rays + the motes thrown back out, rising whoomp), Tidal wave
  (a 130 px wave rises out of the fill behind the front, its lip curls over a dark barrel and crashes on the front:
  spray, a white wash, a sliding wash sound), Eruption (the front cracks and glows under a rumble with a slight shake,
  a column of light with a round head blasts up 240 px, blobs arc over cooling and splat on the new part with soft
  taps), Starfall (five stars pop in with soft notes, quickly merge into one with a chime, it streaks down and
  detonates in a star flash). Critic fixes applied (tail width, no dome on the black hole, the wave's overhang, column
  shape, cracks, taps, shorter star drift, own sounds). Critic note: Starfall and Comet strike both end by dropping
  something from the sky; its likely favourite: Black hole.
- Round 7 verdict (the user): glad we pushed past slight variations ("a little over the top", now zero in), but the
  animation quality is "nowhere near" the 1.4.0 mockups or the rare/epic/legendary popup arrivals. Comet strike way too
  fat and slow (balance visibility against speed); Black hole a good start, but wanted more an explosion -> implosion on
  the bar (the black hole was an idea, not literal); its big partial rings around the hole disliked; Tidal wave cool
  idea, animation "shapy/blocky/amateur"; Eruption stiff/rigid, simple shapes (the scatter of crack lines looks bad);
  Starfall too shapy, its impact "two big shapes that expand rather than an animation"; it should be more like WoW's
  Starfall spell (see the Epic popup arrival). New ideas in the spirit of these, or remakes, are fine.
- Diagnosis (code compared with popups.html and skillup-p2.html): those build everything from light (additive
  'lighter' blending, a hot core inside a soft bloom, thin star4 glints, particles with random delay/life/speed,
  springs and overshoot); round 7 used solid fills, hard lines, few lockstep particles, five scenes in one pass judged
  on stills, slow (0.6-0.75 s to the hit).
- Process agreed (checkboxes, all four): **light kit first** (everything additive, as popups.html/skillup-p2.html), **fewer,
  deeper**, **judge in motion** (filmstrips at real size next to the Epic popup), **fast hit budget** (~0.35-0.45 s).
  Round 8 picks: Starfall (WoW-like), Burst -> Implode, Comet strike lean, and the user's own: an accelerating
  "tak......tak....tak...tak..tak.taktaktak that starts slow and ZIPS".
- **Round 8** (row Scene, default Comet strike lean; `SCENES8` + the light kit `LP`/`lglow`/`lspark`/`lglint`/`lstreak`
  in the page; impact() skips its own ring and dots for these): **Comet strike, lean** (a slim hot comet, low and angled
  from your side, 0.33 s; bloom, four glints popping in turn, sparks thrown back landing on the fill), **Starfall** (7
  stars rain at a slant onto the fill behind the front, a flash, glint and climbing note each; the biggest strikes the
  front at 0.47 s, glints pop back along the fill), **Burst -> Implode** (a quick mote strikes the front at 0.24 s; sparks
  burst back over the fill, slow, are sucked back in to a blinding point; it pops at 0.6 s: white flash, sparks thrown
  out again), **Tak-tak zip** (an orb lands 280 px behind the front and hops in, each hop quicker and lower with a tak
  and a climbing note, then zips flat on a long streak into the front at 0.83 s; a flash rides the fill's head).
  Critic (filmstrips) fixes applied: each scene its own payoff (all shared one), the comet bigger and in from the side,
  Starfall's landings and last star bigger, the burst over the fill only with short streaks, the zip bigger and taller.
  Critic's likely favourite: Starfall.
- Round 8 verdict (the user): **"the animation quality is MUCH better"** (saved as the kit skill `wow-animation-craft`,
  wow-addon-kit 0.11.0). Starfall: wants it **impacting a single spot at the end of the bar, pelting/damaging it**.
  Tak-tak zip: too slow, especially with several turn-ins: **replace it**. All four feel like **one part of a scene**:
  needs more pieces (how it starts, how it travels, the impact, the after). Next pitch: some ideas of mine without their
  influence, some built on what they liked.
- Pitch R9 (checkboxes): every option a whole scene, start -> travel -> impact -> after. Built on the user's likes:
  **Supernova, Meteor swarm, Starfall two-stage (pelting one spot), Undercurrent** (picked to replace the comet: Depth
  charge + Eruption). The user's picks from my own ideas, for round 10: **Arcane volley, Rising souls, Railgun, Charged
  arc** (split into two rounds of four).
- **Round 9** (`SCENES9`; row Scene, default Starfall pelting): **Starfall, pelting** (stars glint into the sky behind the
  front, streak in from varied angles, quicker and quicker, all onto the bar end: each hit chips it (flash, glint,
  sparks, small shake, a thud) and heats it brighter; the biggest blows it open; the hot end seals as the fill floods;
  5 stars, 3 when turn-ins come back to back), **Supernova** (motes pulled off you form a star over the front, it swells,
  collapses, explodes: sparks thrown down and a lance of light into the bar end; embers drift onto the fill),
  **Meteor swarm** (five meteors fly as one tight tumbling cluster on one arc, hit together, ricochet ahead and land one by
  one along the new part with a note each), **Undercurrent** (an orb dives into the fill far behind the front, runs inside
  it as a glow, erupts out of the bar end: a 150 px jet and a geyser of sparks raining along the new part). Turn-in ->
  hit 0.35-0.45 s each. Critic (filmstrips) fixes applied: Swarm's mechanism changed (it read like Starfall), Starfall
  varied, Supernova's motes bigger, burst smaller and down, embers off the empty part, Undercurrent's geyser lower.
  Open (critic): should later back-to-back turn-ins play shorter versions; may the "after" rise above the action bars.
- Round 9 first look (the user): "they all read pretty cool, I like how the animations are turning out"; before deciding,
  wants my four too, with round 9 still viewable: **round 10 is a second page, `docs/mockups/xp-quests-r10.html`**
  (a copy of xp-quests.html with `SCENES10`; round 9 stays on xp-quests.html).
- **Round 10** (my four, whole scenes): **Arcane volley** (three orbs spin up around you, fly out side by side on an
  arc, bam-bam-BAM on one spot 0.1 s apart, each harder; the third is the slam at 0.47 s, its light skids along the new
  part), **Rising souls** (wisps drift straight up off you, gather into an orb above you, it swoops down in an arc in from
  the side at 0.35 s: a splash of light; three late wisps trickle in, a flash and a note each), **Railgun** (a thin aim
  line snaps from you to the front and brightens, an instant bolt, a heavy recoil hit at 0.13 s with sparks skidding back
  low along the fill, light runs back up the line to you), **Charged arc** (sparks gather at you with tiny ticks, a bright
  bolt travels a smooth curve down like a whip crack, welds onto the bar end at 0.28 s in dripping, bouncing sparks; the
  weld glows white and cools to blue). Critic fixes applied (volley's hits spaced 0.1 s and no spinning braid; souls a
  different start and a side-on dive; a softer rail chirp; the arc a travelling segment, sparks off the empty part, no
  buzz). Critic: Railgun likely favourite; open: Volley's multi-hit vs Starfall pelting's; which beam keeps a line
  from you to the bar if both stay.
- Rounds 9 + 10 verdict (the user, top picks so far): **Charged arc, Starfall (pelting), Meteor swarm, Supernova** ("but
  needs some variation/work"). Dropped for now: Undercurrent, Arcane volley, Rising souls, Railgun.
- **Round 11** (third page `docs/mockups/xp-quests-r11.html`, a copy of r10 with `SCENES11`): the user's four picks
  (Charged arc, Starfall pelting, Meteor swarm, Supernova round 9) + three Supernova versions they ticked: **Falling
  nova** (the star forms beside you and itself falls in an arc to the front, swelling; nova on contact: a huge flash, a
  shell of sparks bursting out evenly over the bar end with glints, sparks thrown back, embers; 0.37 s), **Nova in the
  bar** (motes dive into the bar end, a star ignites inside the fill and swells, light spilling out, implodes, explodes up
  and back along the bar; 0.35 s), **Heartbeat nova** (round 9's star beats twice, quicker and brighter, each beat
  knocking sparks onto the fill, then collapses and lances the bar end; 0.40 s). Critic fixes applied (the bar glow kept
  off the empty part, a brighter swell, bigger motes, sparks and embers, Falling nova's own shell, the beats moving
  something). Critic: Nova in the bar the clearest supernova; open: star above the bar (round 9) or inside it.
- **Round 11 verdict + round 12** (2026-12-10): "I really like the impact trill of Starfall, but I like the big impacts of
  Charged arc and the original A idea"; Starfall should come **from the character**, not from a rightward angle (reads
  better). Plan agreed: the trill is the build-up, one big hit the payoff (tiers later: trill length + hit size; the user:
  decide later). Round 12 page `docs/mockups/xp-quests-r12.html` (`SCENES12`; round 11's picks kept in a second row,
  Starfall now launched from you): **Starfall → Arc strike** (four stars from you pelt the bar end, quickening, heating
  it; on the last landing a bolt cracks down a smooth curve and welds on: Charged arc's hit; 0.50 s), **Starfall → Comet
  slam** (the trill, then A's comet in light lands right after the last star: A's freeze, shake, shockwave, Rising;
  0.47 s), **Starfall, heavy last star** (a huge last star slams and shatters into glints popping back along the fill;
  0.47 s), **Arc with a trill** (sparks crackle off the travelling bolt and pelt the bar end ahead of it, quickening,
  a beat, then the weld; 0.42 s). Critic fixes applied (the bolt on the last landing, the comet drawn in light without
  the flat ring, the heavy star its own payoff, the arc's chips quicken with a gap, no gather ticks, streaks capped in
  length). Critic's favourite: Starfall → Arc strike.
- **Round 12 verdict + round 13** (2026-12-10): pick "Starfall with heavy last star, but not actual stars"; wants
  different ideas for the "boom boom boom BAM" shape (not Starfall variants), each considering start/entrance, travel,
  motion, impact, resolution (kit `wow-design-ideas`). Pitched eight; ticked seven ( Ricochet
  bolt, Piledriver, Shatter, Glaive grind, Fill surge, Pulse beam, Arcane missiles); first four: **Glaive grind, Fill
  surge, Arcane missiles, Pulse beam**; Ricochet bolt, Piledriver, Shatter next round. Page
  `docs/mockups/xp-quests-r13.html` (`SCENES13`; row "Earlier": Starfall heavy last star, Starfall → Arc strike,
  Charged arc). Each: three quickening hits then its own BAM: Glaive (a spinning disc hurled from you grinds into the
  bar end in three bites, digs in and bursts, blades flung as glints; 0.40 s), Fill surge (a bead drops into the fill,
  surges run through it, each jolting the end forward a step; the last bursts out the end in a jet straight up; 0.38 s),
  Arcane missiles (a channel at your hand, missiles down one curve; the big one's ring of motes bursts out and is
  sucked back into the spot; 0.40 s), Pulse beam (a thread from you, beads run down and thump; sparks stream down it and
  it drills in, the light splashing back along the bar; 0.33 s). Critic fixes applied (every trill quickens into the
  BAM, own BAM per option, no solid beam column, glaive glow off the empty part, surge blooms visible). Critic flagged
  missiles/beam as close to Starfall's "things from you hit the end"; kept since the user picked them. Phone boost on
  by default (view mode phone).
- **Round 13 verdict + round 14** (2026-12-10): **Fill surge the best of round 13** ("keep that one in mind"); Arcane
  missiles "a little too fast and has a weird angle" (dropped with Glaive and Pulse beam). Round 14 page
  `docs/mockups/xp-quests-r14.html` (`SCENES14`; Fill surge kept; "Earlier": Glaive grind, Starfall heavy last star):
  **Ricochet bolt** (a bolt from you drops onto the fill behind the front and bounces toward it like a dropped ball,
  lower and quicker, then zips low along the fill and drives into the end; the BAM's sparks bounce along the fill;
  0.38 s), **Piledriver** (a bead from you grows into a column of light over the bar end that pumps down in spaced,
  quickening thrusts, the last punching through, the shock running back along the fill with sparks skidding back;
  0.45 s), **Shatter** (a crystal of light flies from you and stabs into the bar end, cracks twice, each crack thudding
  the bar, then shatters into slivers that fall on the fill and wink out; 0.42 s). Critic fixes applied (the ricochet's
  BAM from a fast zip, the piledriver slower with small pull-backs and a wider column, shatter's chips replaced by
  cracks so it isn't missiles again, slivers not star glints, softer pings).
- **Round 14 verdict + round 15** (2026-12-10): "not really liking the direction" of boom-boom-boom-BAM; new directions.
  The user's four ideas, built faithfully on `docs/mockups/xp-quests-r15.html` (`SCENES15`; "Earlier": Fill surge,
  Starfall heavy last star): **Meteor rain** (meteors rain straight down from the sky, no lift; three small ones spread
  over the new fill, then a big one on the bar end; the crater cools; 0.43 s), **Comet + XP wave** (A's comet in light
  from you; on the hit a wave of XP runs outward: forward its crest lays the new fill, back it ripples through the old;
  0.43 s), **Blast, then implode** (starts at the bar end: an explosion throws a dome of motes out, they hang, then are
  sucked back in one by one, each nudging the fill, the last with a snap, then the bar fills; blast 0.04 s, snap
  0.52 s), **Rail grind** (a spark hops onto the bar's left end and grinds along it left to right, faster and faster,
  sparks spraying, soft ticks climbing a scale, then slams into the bar end; 0.43 s). Critic fixes applied (sizes for
  the phone, meteors spread, a strong wave crest, a real blast throw, grind ticks). My four for next round, as the user
  ticked: **Pillar of light, Whip crack, Crescent slash, Rift drop** (Spear throw, Pour, Number slam, Single drop not
  picked); the user wants to lock 4 of my ideas.
- **Round 16** (2026-12-10, the user: "make the next 4 on a new page, then send me both files"): my four on
  `docs/mockups/xp-quests-r16.html` (`SCENES16`; "Earlier": Fill surge, Meteor rain): **Pillar of light** (a wide
  holy-light shaft reaches down from the top of the screen onto the bar end, one hit, then a pool of light spreads back
  along the fill top as the pillar thins and lifts away; 0.28 s), **Whip crack** (a lash of light snaps from you, one
  tight loop runs down it, the tip comes in along the fill and cracks at the bar end; the lash fades from the tip back;
  0.35 s), **Crescent slash** (a blade of light flicks off you to above the bar end and swings a crescent across it,
  thick in the middle, cutting the spot; a cut line flashes and the fill opens along it; 0.27 s), **Rift drop** (a slit
  of light tears open above the bar end, one heavy drop falls straight out and splashes on the end, the rift seals
  behind it; 0.40 s). Critic fixes applied (a wide pillar with its own pool payoff, no whip squiggle and the tip along
  the fill, the slash a real crescent at the bar end so it is not the whip, the rift a slit not an eye, a bigger drop).
  Critic's favourite: the widened Pillar; open: pillar in XP blue or holy gold. Sent with round 15 to the phone.
- **PICK: Blast, then implode** (2026-12-10, the user: "let's go with blast and implode; let's work on polish/cleanup/
  add-ons"). Round 17 page `docs/mockups/xp-quests-r17.html` (`SCENES17.impl2`, switches `XO`, all on; the round 15
  version and Fill surge kept to compare). Ticked: polish **Vacuum gulp** (returns slow then faster, the last few rush
  in together), **Charging end** (the bar end glows brighter and swells with each mote, the snap releases it); add-ons
  **Surge after snap** (the stored light shoots along the new part as one surge laying the new XP), **Trrring collect**
  (a soft tick per mote, climbing a pentatonic across the gulp from a random start, at most one per 25 ms, base
  480 Hz), **Blast shockwave** (A's shockwave both ways at the blast), **Afterglow** (3 px embers drift up, the spot cools
  white to blue). Not ticked: Spiral return, Tighter timing. Critic fixes applied: the dome thrown less far (500-750,
  angles π-1.8π, off the action bars and the empty bar), the blast a lighter flash (70) with no freeze so the snap owns
  the big flash and freeze, a bigger per-mote kick, visible embers. Snap at about 0.47 s after the turn-in. Critic's
  likely favourite: gulp, charge, surge on, afterglow off; open: should the shockwave run over the empty bar.
- **Round 17 fix** (2026-12-11, the user: "none of these options seem to change anything"; "the animation of the bar
  itself when it ripples is very choppy"). Causes: the switches worked but their effects were too small to see at real
  size, the snap added its own shockwave so "Blast shockwave" off still showed one, the trrring ticks were near silent
  (gain .004); the ripple was still the round-6 `waves()`: two hard 3 px white bars and a flat blue box stepping out.
  Fixed: `waves()` redrawn in light (soft gradient crests running out both ways, clipped to the bar, a faint glow
  above, a smooth fade over 0.55 s; this page only, it also changes A's ripple here); the snap has no wave; each switch
  now visibly changes the scene (gulp: inhale streams + a glow at the end during the rush; charge: a growing orb with a
  glint on the end, off = nothing stored; surge: a bright head with a light streak along the fill top and sparks;
  trrring: audible, a soft sine under it; afterglow: 12 embers, a bigger glow cooling over 1.3 s). Checked: all-on vs
  all-off stills differ clearly.
- **Round 17, new add-ons** (2026-12-11): the user: "Trrring collect we definitely keep", the other switches "don't
  really seem to do anything at all"; wants 4 new add-ons, may lock after. Picked **Whole-bar flash**, plus "the rest
  of the bar is rippled, not just the little section". Built (switches, all on; Fountain throw, Number from motes,
  Orbit before dive not picked; the old Charging end / Surge / Blast shockwave / Afterglow switches taken off the page,
  off in code; the gulp timing kept): **Trrring collect**, **Whole-bar flash** (the snap sends a flash back along the
  whole filled bar to its left edge), **Whole-bar ripple** (the blast's light ripple runs the full length of the bar
  both ways over 0.95 s), **Tick pulses** (the whole fill flickers brighter with each tick, stronger as it fills),
  **Notch chain** (small pops at every notch running back along the filled bar from the blast). On vs off stills differ
  clearly. Next: the user's verdict, then lock (sound pass, tiers).
- **Round 17, refine** (2026-12-11, the user: the add-ons "again don't seem to do anything except whole bar flash, take
  that one out and let's refine ripple and notch tick"). Whole-bar flash removed. Ripple rebuilt as a bright raised
  hump of light (a flattened glow over the bar top) running the full bar both ways over 0.95 s, throwing sparks
  (dimmer over the empty part); Notch chain rebuilt: each notch fires as the ripple reaches it (a flash, a spike of
  light up, sparks); Tick pulses roughly doubled (the fill flashes plus a glow at the end). Lesson: effects that only
  brighten the 11 px bar by a few percent don't read on the phone; things that rise above the bar (humps, spikes,
  sparks) do.
- **Round 17, whole bar** (2026-12-11, the user: tick pulses "I see nothing; mix this with notch run, I'm expecting each
  of the previous notches to light up"; "whole bar ripple still does nothing, only a short section ripples, why is the
  whole bar not rippling?"). Cause: the ripple the user sees is A's liquid swell, which only waves the new part (from
  `st.from`) in 3 px steps (also the earlier "choppy"); my ripple was light drawn over the bar, never the bar's shape.
  Fixed: Whole-bar ripple now bulges the fill itself (a wave running out both ways from the blast, a liquid wobble
  behind it, over 1.1 s; the notches ride it) and makes A's swell cover the whole fill; the swell is drawn in 1.5 px
  steps at a slower phase (smooth). Tick pulses = a notch run: each tick lights the next notch back from the end
  (they stay lit, flash out at the snap), drawn after the swell (`S.late`, run in A's `over`) so the swell can't cover
  them.
- **Round 17, the tick run** (2026-12-11, the user: "the tick pulses should light up with the notch run, I guess I want
  it to be a tick run"; "the whole bar ripples at once when it should be a wave that moves with the ticks/notch
  effects"). One front, driven by the ticks: each mote in pushes it one notch back from the bar end (slow, then rushing
  with the gulp; it reaches the last notch at the snap). Whole-bar ripple = the bar bulges at the front (a travelling
  bump with a small wake); Tick pulses = a pulse of light runs from the end to the front per tick, notches light as the
  front passes and stay lit until the snap; Notch chain = a spike and sparks at each notch as it lights. The blast's
  hump and A's whole-fill wobble removed (the swell's wiggle is off for this scene when the ripple is on).
- **Round 17, a bigger ripple** (2026-12-11, the user: "the ripple is barely noticeable"). The tick-run bulge more than
  doubled: 12 px rise (+6 on each tick's kick) over the 11 px bar, 36 px wide, a longer wake, the underside sags with
  it, a bright crest line along its top and a glow over the hump. Reads at phone size (checked on a 45% full-bar still).
- **Round 17, ripple off = no ripple** (2026-12-11, the user: "when ripple is OFF the short section still ripples"). A's
  liquid swell (the new part bulging and waving while XP lands) no longer draws in this scene; the tick-run wave is the
  only ripple, so the switch controls all of it.
- **1b base LOCKED: Blast, then implode** (2026-12-11, the user: "I'm liking trrring, tick, and notch, let's leave out
  ripple"). Page `docs/mockups/xp-quests-r17.html`, scene `impl2`, defaults = the lock: the blast at the bar end (a
  lighter flash, shake, no freeze), a low dome of 16 motes (speeds 500-750, angles π-1.8π), the hang, the vacuum gulp
  (slow, then rushing), the snap when the last is in (the big flash, the freeze, the thump), then the rest of the fill
  runs in. Add-ons ON: **Trrring collect** (a soft tick per mote, climbing a pentatonic from a random start, at most one
  per 25 ms), **Tick pulses** (the tick run: each tick pushes a front one notch back from the end, a pulse of light runs
  to it, notches light as it passes and stay lit until the snap), **Notch chain** (a spike and sparks at each notch as
  it lights). OFF: Whole-bar ripple (the travelling bulge; also hard to build in game: our fill copy can't change
  shape, it would be a raised glow piece). A's liquid swell does not draw in this scene. Everything else on the page's
  switch object (charge, surge, wave, after, flash) is off.
- **Circle back after 1e (10% XP gains)**: the user: "once we finish 10% XP gains we can circle back, compare the 2 and
  see where to separate the animations". The quest tick run lights notches, and the parked 10% idea is a Notch run:
  compare both side by side then and decide what each owns.
- **Still open in 1b**: the sound pass (blast, snap; Trrring is the user's keep), tiers (a small vs a big quest
  version, "decide later"), turn-ins back to back ("3 fast" moment not reviewed), a quest that levels you, and the
  XP flip for top bars.
- **1b sound pass, round 18** (2026-12-11, on `xp-quests-r17.html`, Sound row + Hear row). The user ticked all four
  sets; on the Rising after the snap: "unsure currently" (built as a switch, "+ Rising after the snap", off). Trrring
  stays in every set. Sets (`SNDS`, each: blast, gulp start, snap; the snap steps down on back-to-back turn-ins with the
  same 20 s count as the quest sound): **A** today's (thump + down-glide, up-glide, the Quest sound row's Rising + a low
  thump); **Mirror notes** (the blast falls through the Trrring's pentatonic, the Trrring climbs back, the snap lands a
  soft chord on a low hit); **Struck bowl** (a low bloom; the snap a singing bowl: knock, partials 1/2.71/5.15, a
  slight beat, a 1.8 s tail); **Whum build** (a low boom; a hum swelling and rising under the gulp, stopping 50 ms
  before the snap; a layered thud + a short Rising); **Pop and lock** (a soft pop; a soft click, a low thunk, a small
  ping). Checked silently (every moment, with and without the Rising); loudness not auto-levelled yet.
- **1b sound LOCKED: Whum build** (2026-12-12, the user: "I think I like whum build"). A low boom at the blast; a hum
  that swells and rises under the gulp and stops 50 ms before the snap; the snap a layered thud + a short Rising
  (its own, so the "+ Rising after the snap" switch stays off). Trrring collect plays over it. Page default is now
  `SND = 'whum'`. Loudness still to level against the kill sound when built.
- **Next in 1b: huge turn-ins more dramatic** (the user, same message: "we can make huge xp turnins more dramatic").
  This answers the tiers question: a normal turn-in keeps the lock; a huge one gets a bigger version.
- **1b round 19: big and huge turn-ins** (2026-12-12, same page, row "Big & huge", moments Big quest 15% / Huge quest
  30%). The user picked **two tiers: big = 10-25% of a level (a smaller version), huge = 25%+ (the full one)**; under
  10% plays the lock unchanged (the page's normal Quest moment is now 9%, was 11%). All four ticked, each built on the
  lock (`tierOf`, `st.hv`, helpers `hugeMotes`/`hugeComet`/`hugeChain`/`hugeOver`): **Comet strike** (a comet falls
  straight down onto the bar end with a falling whum; contact = the blast, bigger flash, shake, wave, a deep boom);
  **Chain blasts** (the notches behind the end burst one after another, 3 big / 6 huge, each throwing 3-4 motes with a
  soft low boom stepping down; all implode together); **Wide implode** (22/28 motes spread high over half / all of the
  fill, far ones come home slower, the snap sends a full-length wave); **Overcharge** (after the fill runs in, the front
  shoots past the new value white-hot, settles back with a deeper thud and a small rebound; draws over the empty part).
  Big/huge snaps add a bigger flash and a low layer; the fill runs in slower for Wide and Overcharge.
  Critic pass before showing: comet whoosh noise removed (swell only), contact spray 3-4 px + flashes running along the
  bar, trail capped ~120 px; Chain step 0.1 s, sprays 3-3.5 px, and its own way home (farthest notch's motes first,
  notch by notch toward the end, then the blast's own, then the snap) so it doesn't read like Wide; Overcharge starts
  once the fill has run in (its own beat) and settles on the thud alone (no rebound).
- **1b huge pick: Chain blasts** (2026-12-12, the user: "Chain blasts is really cool, that one"). Page default now
  `HUGE = 'chain'`. Comet strike, Wide implode, Overcharge set aside (still on the row). Open: whether big (10-25%)
  plays the same chain smaller (3 notches, as built) or something else; refinements.
- **1b round 20: Chain blasts refinements** (2026-12-12). Big tier = **a smaller chain** (the user's pick: 3 notches,
  fewer motes; huge 6). Four switches, row "Chain", all on (`XO.cgrow/ccrack/cshake/cecho`, `hugeChainLate`):
  **Bursts grow** (each burst bigger: flash, spray, motes thrown higher; booms don't fade), **Notch cracks** (a vertical
  crack of light opens at each notch as it bursts, seals with a glint when its motes are home), **Shake per burst**
  (stepping up, a bigger one at the snap), **Echo home** (each notch flashes again as its motes leave for home).
- **Page cleanup** (2026-12-12, the user: "clean up the settings page, we should be doing that as we go"). Deciding now
  = the Chain row + moments (huge, big, normal, 3 in a row, 3 fast, levels you) + a short description of the open
  decision. Final = a "Quest turn-in" row (Normal / Big / Huge, each plays the locked choices) + what is locked. Hear
  row moved to Sound & view. Old rows (scenes, add-ons, sound sets, big & huge versions, quest sound) stay in the code,
  hidden.
- **Chain switches made obvious** (2026-12-12, the user: "I can't tell the difference between any of these options";
  picked "Make them obvious"). Bursts grow 1x to 3x down the line (motes thrown up to 2.25x faster, booms rising);
  cracks 6-10 px wide reaching 18-30 px past the bar, sealing with a flash; shake 2-6 px stepping up, the snap ~7 px
  (before: ~1 px for 60 ms, invisible); echo = a big flash, a glint and four sparks shooting up. A Compare row (Plain
  chain / All on, ¼ speed) on Deciding now.
- **1b big/huge LOCKED: Chain blasts, plain** (2026-12-12, the user: "Leave without addons"). All four Chain switches off
  (kept in the code, row hidden). Big = 3 notches, huge = 6; under 10% the lock. Final tab plays Normal / Big / Huge.
- **1b round 21: turn-ins back to back** (2026-12-12; the user ticked Merge into one, Feed the gulp, Short repeats;
  "Each in full" = today's, for comparison). Row "Back to back" on Deciding now (`B2B`, `arriveQ`, `qTick`, `feedInto`):
  **Merge** (a turn-in waits 0.8 s for another, each restarts the wait, cap 2 s; one blast with the XP added: 3 fast
  normal quests = 25.5% = a huge chain), **Feed the gulp** (a turn-in while motes are out throws 8 more with a small
  blast, they join the same gulp; the hang runs 0.25 s longer in this mode; one snap), **Short repeats** (within 4 s
  of the last: 7 motes, short throw, almost no hang, small snap). The "3 fast" moment is now 0.6 s apart.
- **1b back to back LOCKED: both, by timing** (2026-12-12, the user liked Feed the gulp, "feels like you're building a
  bigger reward", and Short repeats, "like you're attacking the XP bar, absolutely pelting it"; picked "Both, by
  timing"). `B2B = 'both'`: a turn-in while the motes are still out feeds the gulp (8 more motes, small blast, one
  snap; the hang runs 0.25 s longer to give it time); one after the snap, within 4 s of the last arrival, plays a
  short repeat. A fed turn-in doesn't upgrade the tier (the chain bursts would already be past). New moment "Quest hub
  run" (Final tab): two quick turn-ins (fed), then two short repeats.
- **Quest that levels you: parked for 2a** (2026-12-12, the user's pick). Today it plays the lock and rolls over plainly.
- **1b XP flip check** (2026-12-12): Deciding now = "Bar position: Bottom / At the top (flipped)" (`FLIP`: the canvas is
  mirrored vertically, text() counter-flips so text stays readable) with moments One quest, Huge quest, Quest hub run,
  Quest that levels you. Same row on Final.
  The user: "most of the time the abilities will still be at the bottom of the screen, so for flipped leave the
  abilities below": flipped, the action bars stay at the bottom (gameUI counter-flips); the page note moves under the bar.
- **XP flip LOCKED as a rule for every XP moment** (2026-12-12, the user: "looks good but it needs to apply for all XP
  moments, not just quest turn-ins"). When the XP bar is at the top of the screen, every XP effect (1a kills, 1b
  quests, 10% crossings, rested, other XP, level-up, rep if it uses a bar) mirrors vertically: what flies up flies
  down, text sits under the bar; the action bars and the world stay as they are. Automatic when the bar is in the top
  half of the screen (plus a setting to force it). 1a (already built in game) needs the flip added at the leveling build.
  Every later XP mockup gets the "Bar position: Bottom / At the top" switch from the start.
- **1b XP on quests: design DONE** (2026-12-12) except the parked level-up hand-off (2a) and a loudness pass on the
  Whum build sound (to level against the kill sound when built). Next 1.5.0 part per the parts table.
- **Mockups purple, not rested blue** (2026-12-12, the user: "in all mockups XP has been blue like rested when it
  should be showing as purple until we get to the rested section later"). xp-quests-r17.html and xp-kills-p2.html
  recolored (every blue shifted +45° in hue to the game's normal purple; gold and white untouched). New XP pages start
  purple. Rested (1d) moved after 1f.

### 1e 10% crossings
- **Kickoff (2026-12-12, kit `wow-design-kickoff`).** Framing (checkboxes): the feeling = **a stage cleared + a small
  celebration**; **kills only** (the user: "this only happens on kills because the moment is small enough to add
  these, otherwise quests are obviously going to pass 10% points and the animation is already rewarding"), so a quest
  that crosses a mark plays only its turn-in (this also settles most of the 1b "watch at 1e" overlap); old ideas: A =
  kills round 3 D **Notch run** (copied), its **Implode-burst** and **Light pillar** mixes may come back, plus new
  ideas; the cut-off round 4 note ("the 10% markers want something"): the user doesn't remember, dropped. The user:
  no number/text ideas ("I haven't liked any of the number ideas").
- Brief: the element = the game's XP bar (12 px, full width, action bars right above; the 10% marks are every second
  of its 19 dividers); fantasy = a stage cleared, with a small celebration; what carries it = the mark the fill just
  passed; neighbours not to echo = the kill star (1a, a slanted streak into the front, plays right before), the quest
  blast-implode and chain blasts (1b), loot rain, the future level-up (2a/2b, must stay bigger); bar to clear =
  xp-kills-p2.html, xp-quests-r17.html; every few minutes while leveling, ~1-1.5 s; flip switch from the start.
- Pitch R1 (checkboxes): Notch firework, Breakthrough, Number slam, Star ignition (ticked: Star ignition,
  Breakthrough; asked for two more), then Slash cut, Hoop run, Spark curtain, Ground pound (ticked: Spark curtain,
  Ground pound). Mixes: both ticked, built as A's ending switches. Round 1 = A + four new.
- **Round 1** (`docs/mockups/xp-tenth.html`, a copy of the 1a lock page: the kill plays the Shooting star lock
  unchanged; the 10% moment starts when the fill passes the mark; `TD.A`-`TD.E`, `TMIX`, `S.tens`, `tenCross`;
  each moment keeps its own clock and freeze): **A Notch run** (round 3 D copied: a pulse races from the bar's start
  to the mark, notches flare and ring a pentatonic run, slam at the mark; endings: Slam / **+ Implode-burst** (round 3
  F, held beat cut .12 → .06 s) / **+ Light pillar** (round 3 H, standing on the mark, no pour)); **B Star ignition**
  (the notch sparks, a four-point star spins up out of it ~27 px, flares white-hot: freeze, low boom, warm G chord,
  sparks all round, a flat ring fired back along the fill; folds back into the notch, a glint twinkles); **C
  Breakthrough** (when a kill that will cross starts, a pane of light stands on the mark and holds the fill there
  (`S.wall`); the front hits it: freeze, a knock, straight cracks up and down; it shatters into 18 shards carried up
  and ahead, the held-back fill surges through); **D Spark curtain** (a thud and flash at the mark, a wall of sparks
  shoots up off the finished part rippling back to the bar's start, tallest at the mark, a light sheet behind them,
  glints patter back down); **E Ground pound** (freeze, deep stomp, flash; a raised ridge of light runs both ways
  along the bar's top edge kicking motes, the action-bar buttons hop as it passes, not when flipped). Moments: kill
  crossing 70% / 20% / 90%, grinding across 60%, 5 at once across 60%; Bar position switch.
  Checks: every option × ending × moment × 30/60/144 fps (+ flipped): fill reaches its value, one 10% moment, ends.
  Fixes from my stills at phone size: B's ring clipped to the filled part (it ran over the empty part); C's pane
  bigger (9 px × bar+36 px) with a glow, 18 bigger shards; D denser (a column every 4.5 px), bolder sparks, a light
  sheet behind them.
  `mockup-critic` pass (stills at 375 px), fixed before showing: the shared white hit ring dropped from B-E (each
  keeps its own hit mark); **B** now stamps back down onto the notch without stopping, so the flare is a contact on
  the bar (was a light-only flare in mid-air after a rise; star 22 px, rise 16 px so it covers the counter less),
  boom with an audible 124/186 Hz body, sparks thrown up only; **C** crack sound 70 ms after the kill's own hit,
  shatter = a short low crunch (700 Hz, 0.04 s) + scale pings (was a 2.2 kHz hiss), shards thrown lower and ahead,
  any heading past the front fades in the air (none land on the empty part); **D** sparks capped ~32 px (were
  ~62, over the left action bar), fewer columns, one sound per phase (a thud, a shimmer under the rise, ~8 visible
  landing ticks with a soft knock each) instead of a pinged run that echoed A's trrring; **E** the action buttons no
  longer move (secure frames can't move in combat): light runs along each button's bottom edge as the ridge passes
  under it; the ridge runs back along the fill only (the right-hand one crossed the empty part); motes fade in the
  air (their landing rings read as bubbles); stomp with a 104/150 Hz body. Critic's pick: C; A its rival. Critic's
  open questions (not asked yet): may 10% effects rise over the action bars; should C's pane show before the
  crossing (it gives it away) or only at contact.
- **Round 1 verdict (2026-12-12):** "Really nice mockups! Very impressed" (the process is saved as a lesson: memory
  round-one-recipe). Liked **D and E** most; **pick: D Spark curtain** ("D is the one I want to go with"). Next:
  named refinements for D as checkboxes; E's liked parts may come back as add-ons on D.
- **Round 2: D refinements** (2026-12-12; the user ticked all six from a named menu): switches on Deciding now (`DX`,
  all off = round 1's D; "All on" / "Plain D"); page cleaned: Deciding now = D's switches + moments + bar position,
  the other options hidden in the code, Final = the pick (plain D). **Button light** (E's light along the action
  buttons' bottom edges, following the ripple; `btnLight`), **Fountain at the mark** (a spark column and 22 sparks
  straight up at the hit, leaning back over the fill, ~55 px, a soft 294 Hz note 60 ms after the thud), **Segments
  light** (every segment of the finished part lights lavender just behind the ripple front), **Afterglow seal** (after
  the patter: a glint runs from the bar's start to the mark, a bright top edge and a wash, notes 262/392/523),
  **Grows with the level** (curtain 0.7x at 20% → 1.4x at 90%; not the fountain), **Ripple inward** (from the bar's
  start to the mark in 0.3 s, the hit lands there; a small spark marks the crossing itself meanwhile).
  Critic pass fixed: fountain over the XP number and the empty part, fountain growing off the bar area, segments
  patchy and white, afterglow invisible at phone size and its note too low for phone speakers, inward's 0.54 s
  wait. Critic's open questions: hit at the crossing or after the inward ripple; segments or afterglow (both light
  the fill); fountain fixed height.
- **1e look LOCKED: D Spark curtain, plain** (2026-12-12, the user: "can't really tell a difference so let's leave
  no addons on this, it's pretty good as is"). All six `DX` switches off (kept in the code, row hidden). Open: the
  sound (today: a low thud 70/140/210 Hz, a shimmer 392/587 under the rise, ~8 landing knocks stepping down with a
  soft pentatonic tick), the 1b circle-back (D uses no notches, so the quest tick run keeps the notches to itself).
- **1e sound round** (2026-12-12; the user picked "Sound round" over keeping today's; I lead with one set against
  today's, per the sound rules). Row "10% sound" on Deciding now (`SND10`, `D10S`, Hear the hit alone):
  **Round 1 (today)** (a 70 / 140 / 210 Hz thud, a 392 + 587 shimmer, ~8 knocks with a pentatonic tick) vs **Ember
  (new, page default)**: a layered hit (a short 220 Hz knock, a 110 / 165 Hz body phones can play, a short low
  crunch at 450 Hz, no hiss) with a small broken chord inside it (G / F alternating, the same height every time); a
  warm hum under the rise (294 + 296.5 Hz beating, 147 Hz under, no sweep); landings as soft drops stepping down
  (698 → 440) over a light knock. Levelled at page load by rendering each hit offline (loudest 50 ms RMS):
  today's 0.051, Ember 0.049 → Ember x1.05. Checked silently: both sets, every moment, plain and inward.
- **1e sound LOCKED: Ember** (2026-12-12). Sound row hidden; Final says it.
- **1e glow line round** (2026-12-12; the user: the ripple's glow line sitting right on top of the XP bar "looks a
  little awkward ... reads like the animation is sitting too low, like a bug ... because of how boxy it is"; it
  either sits higher or gets a new design). Row "Glow line" (`GLINE`): **Today** (the 3 px strip inside the bar's
  top edge), **Raised, soft** (lifted ~5 px above the bar, a soft vertical falloff, a small halo at its front),
  **Comet** (page default: a glowing bead riding just above the bar with a tapering tail, no hard edges), **None**
  (the sparks alone carry the ripple). Checked silently: all four × every moment × bottom/top.
- **1e glow line LOCKED: Raised, soft** (2026-12-12). **1e design done**: D Spark curtain, plain; sound Ember; the
  ripple's front line lifted ~5 px above the bar with a soft falloff and a small halo (`GLINE = 'high'`). Kills only.
  Page xp-tenth.html: Final plays it; Deciding now keeps moments + bar position. Next: the 1b circle-back (quest tick
  run vs 10%: settled, D uses no notches, so quests keep the notches), then 1f other XP.
- **1b/1e circle-back CLOSED** (2026-12-12, the user: "it's fine, let's lock"): the quest tick run keeps the notches,
  the 10% Spark curtain uses none; no side-by-side needed.

### 1f research: other XP on Forever (2026-12-12, wow-api-researcher)
- **Exploration is the only non-kill, non-quest XP source.** Gathering, crafting, dungeon or battleground completion,
  item XP: none in the Classic-era rules (inferred); honor kills give honor, not XP. No installed addon reacts to any
  other XP source.
- Discovery line: `ERR_ZONE_EXPLORED_XP` "Discovered %s: %d experience gained" (no period; max level / XP off:
  `ERR_ZONE_EXPLORED` "Discovered: %s"). Text from the retail 12.0.1 strings in the Ketho VS Code extension
  (`globalstring/enUS.js:8959-8960`), likely the same on Forever; the Spoken_Places addon (Interface 16001) reads these
  globals (`Autoplay.lua:40-41`; its comment has the periods wrong). Build patterns from `_G` at runtime, no trailing
  period. Other no-mob lines (`You gain %d experience.`, `COMBATLOG_XPGAIN_QUEST`, quest `Experience gained: %d.`) fail
  XPKill.lua's `%s dies` match, correctly. No strings exist for gathering, profession, BG, dungeon or item XP.
- **Which event carries it is unproven**: Spoken_Places listens on CHAT_MSG_SYSTEM, CHAT_MSG_COMBAT_XP_GAIN,
  UI_INFO_MESSAGE and UI_ERROR_MESSAGE. Detect: a pattern from `_G.ERR_ZONE_EXPLORED_XP` on CHAT_MSG_SYSTEM +
  UI_INFO_MESSAGE (+ XP_GAIN to be safe), keep one copy, guard `issecretvalue`; it may come before or after
  PLAYER_XP_UPDATE. XPBar.lua already holds an unclaimed gain briefly, so 1f can claim it through that hold.
- **Check in game before building 1f** (not needed for the design):
  `/dump ERR_ZONE_EXPLORED_XP, ERR_ZONE_EXPLORED, ERR_QUEST_REWARD_EXP_I, COMBATLOG_XPGAIN_FIRSTPERSON_UNNAMED, COMBATLOG_XPGAIN_QUEST`, then
  `/etrace`, enter an undiscovered subzone: which event carries "Discovered ...", before or after PLAYER_XP_UPDATE.

### 1f Other XP = discovery (round 1, 2026-12-12)
- Kickoff framing (checkboxes): feeling **"A find" + "Quiet nod"**; frame **"XP bar only"** (not the game's text, not
  map/compass material, not "between kill and quest": smaller than a kill's moment).
- Brief: the first time you enter a named area (~2% of a level, a few times an hour, can land mid-fight); a small
  find at the fill's front, on the bar, its own contact + sound; never the 10% moment (kills only); no echo with the
  1a kill rain or the 1e Spark curtain.
- Pitch: Lantern lit, Drop and rings, Footsteps, Mist parts. All four ticked.
- Page `docs/mockups/xp-discover.html` (copied from xp-tenth.html: kills play 1a + 1e unchanged). `DIS.A`..`D`,
  `DO`, `zoneText` (the game's yellow "Discovered X: N experience gained" line as context). Moments: a discovery,
  between kills, two in a run, front near the start / the end; bar position switch.
- Critic pass rebuilt three: A, B, D were all "a light comes down into the front" (and B was the kill rain's drop):
  **A** now ignites in the front itself (the knock is the ignition), rides it forward, warm glow back through the
  last stretch; **B** rings spread back inside the bar from the front (no falling bead); **C** plain round stamps in a
  flat row ~7 px over the bar, the stepped-over stretch lights up (no white slit); **D** fog of war on the bar: the
  new stretch arrives under a haze that clears from behind toward the front, a star when it clears. Everything within
  ~8 px of the bar (off the action buttons), no high pings (988/1319 cut), no low beating hum. Critic's favourite: C.
  Open questions it raised (ask with the verdict if needed): may a discovery draw over the action buttons; do
  footprints read as a character; mid-fight, play now or after the fight.
- Checked silently: A-D × every moment × bottom/top × 30/60/144 fps: fill reaches its value, done, no leftover
  particles, no 10% moment from a discovery.
- **Round 1 verdict** (2026-12-12): "unsure, don't really like the options; if anything I like the animation of
  footsteps: not the actual steps but the animation of the bar moving; the others I don't really like, and D is too
  square / not connected to the bar". Direction for round 2: **the bar itself moves** (C's quick step forward with the
  stepped-over stretch lighting up), no objects above it; new whole ideas, not variants of C.
- **Round 2** (2026-12-12; ticked: Strides, Unroll, Plant, Breath; round 1 kept in the code as `DIS1`). Each plays on
  the last ~45 px of the fill (the real step is ~7 px at phone width), soft-edged only (`lit`/`patch`, no white slits:
  round 1's "too square"). Critic pass: all four were one recipe (lavender wash + a halo at the front, also where the
  kill's glow lands) → rebuilt: **A Strides** three footfalls of light along the fill, each leaving a fading print, the
  third carries the front (scale taps, high overtone cut); **B Unroll** a curl inside the bar (lit top, shadowed
  underside) rolls to the front, fresh fill behind it, opens with a knock; **C Plant** one firm 0.07 s push, the last
  pixels squash bright then spread once (ring cut: it was round 1's B and echoed the 1e ripple); **D Breath** no
  draw-in: the whole fill brightens evenly back to its start and fades, a warm swell (no hit). Critic's favourite A,
  then C (the only real weight). Its open questions: may the effect move ~34 px of fill (it does) or only the real
  ~7 px; mid-fight now or after the kill rain.
- **Round 2 verdict** (2026-12-12): "I like D a lot" (Breath: the whole fill brightens back to its start and fades).
- **1f look LOCKED: D Breath** (2026-12-12, "Lock D"). Sound round, the user: "I kind of like the sound, so keep it in
  mind as an option, but I want a sound round to see what we got". Row "Sound" (`SDV`, `DSND`, Hear it alone):
  **Round 2 (today)** (a 262 swell + 392/588 notes), **Bowl** (a touched singing bowl, 349/392 alternating, slightly-off
  overtones), **Bloom** (a major chord swelling in bottom note first, two chords alternating), **Kalimba** (two soft
  plucked notes, a falling third, two pairs alternating). Levelled to today's at page load (offline 50 ms RMS):
  Bowl x0.30, Bloom x0.70, Kalimba x0.62. Page: Discovery row hidden (D), Final says the lock.
- **1f sound LOCKED: Round 2 (today's)** (2026-12-12, "still the one from before, today's setting"): a 262 Hz swell
  (.5 s) + 392 Hz (.8 s) + 588 Hz (.8 s), soft. **1f design done**: discovery = D Breath (the front eases onto the new
  XP, `eOut` .3 s, while a soft brightening spreads from the front back to the bar's start in .35 s and fades evenly,
  `sin` over .9 s; no hit) + that sound. Never plays the 10% moment. Page xp-discover.html (Final). Not levelled for
  the game yet (it is quiet: level it in the 1g sound pass).

### 1h The bar's end + rollover (round 1, 2026-12-12)
- Framing (checkboxes): feeling **"Finish line" + "Fresh start"**; hand-off **"Bar only"** and **"Kill = quest"** (the
  same at the bar's end whatever filled it); "unsure if I want it to feed into Ascension" (keep that open).
- Brief: once per level (so it may be bigger than a kill), on the bar; the front reaches the end, a finish, then the
  bar is fresh for the next level (the leftover XP fills in after); no echo with kill rain, the quest blast/implode,
  the 10% Spark curtain, the discovery Breath.
- Pitch 1: Tape break, Seal and peel, Gate, Gong drain → the user: Gate, Gong drain + "2 others". Pitch 2: Lift off,
  Lock click, Overflow pour, Sunrise → **Lock click, Sunrise**. Round 1 = Gate, Gong drain, Lock click, Sunrise.
- Page `docs/mockups/xp-rollover.html` (copied from xp-discover.html): `LV.A`..`D`, `LO`, `startLv` (setShown holds
  the fill at 1 and starts the moment), `lvReset(lv, delay)` (the level goes up, the bar empties), `lvDrive` (fills the
  leftover in, the game's yellow "You have reached level N" as context). Moments: a kill / a quest levels you,
  grinding the last bit; bar position switch. The bar's end is the screen's right edge in game: everything sits inside.
- Critic pass: markers (gate, lock cap) were fading in from 90% over the empty part → now appear only when hit; hit
  sounds got a 250-350 Hz body (phones); A's chord was 1f's Bloom → one warm note; B drained over 1 s ("losing XP") →
  a 0.4 s snap, rings outside the frame only, a hard flare at the strike, one frame pulse (was a 6 Hz flicker); C's
  frame run back to the start echoed discovery → cut, the blink-out is a 2-frame white cut; **D reworked** (its wash
  back along the fill and its sound were the discovery lock, and a flat slab): the fill sinks out through the bar's
  bottom edge while a small warm arc breaks up through the top line near the end, the line flaring gold with a knock
  and a warm two-note answer. Critic's favourite C, then A. Its open questions: markers always part of the frame /
  only when hit (built) / fade in near full; may the fill leave past the screen edge (A turns it to light at the end).
- Checked silently: A-D × kill / quest / grinding × bottom/top × 30/60/144 fps: the level rolls over once, the bar
  ends at the leftover, the moment ends.
- **Round 1 rejected** (2026-12-12): "All these options feel like they fall flat. They don't feel like you reached a
  new level." Diagnosis (checkboxes): missing **a bigger climax** + **a fanfare**. Frame now: bar only + **above the
  action bars** OK; curious about **around the screen** (pitched Edge run + Wave up: built next, as their own set).
- **Round 2 pitch** ticked: Gold overload, Shatter, + "2 other options" → Slam reset, Ignite (Stamp, Launch,
  Overflow, Bloom not picked). Built on the same page (round 1 kept as `LV1`), each with its own fanfare
  (`fanfare(pick, chord)`: quick pickup notes into a held chord, triangle + sine, nothing high leading):
  - **A Gold overload**: the fill turns gold in one fast wave start → end, erupts up from the end as a pillar of light
    over the action bars (gold sparks), the fill pours into it from the start; boom; C-E-G into C.
  - **B Shatter**: straight cracks shoot across the fill end → start, it bursts into purple/gold shards flying up over
    the bars; glassy crash; D-F#-A into D.
  - **C Slam reset**: the front slams the end (big flare, big jolt), the fill squashes toward the end, then blows out
    left as a blast of light bursting out past the start in sparks; crash; G, G, held C (da-da-DAAA).
  - **D Ignite**: the end catches fire, a gold flame front races back end → start burning the fill away, flames over
    the bar, embers drifting up; whoomph + crackle; F-A-C into F as it reaches the start.
- Round 2 critic pass: C and D were one mechanism (a front running back along the bar, echoing 10% and discovery) →
  **D reworked**: the whole fill catches at once, flames along its full width, burns down from the top in 0.4 s. The
  plucked "held chords" sounded like chimes and A/B/D were one tune → a `brass()` voice (sawtooth, lowpass 1300,
  held) and a shape each: A a rising fourth (G → C), B falling A-G-E resolving up to D, C da-da-DAAA, D a slow
  two-note swell (C → F). Hits lost weight on phones → `hitBody()` 220/330 Hz + noise lp 900 (70 Hz kept for PC),
  chords start ~0.15 s+ after the hit. Particles 3-5 px, fewer. A: no sweep, the fill flips gold on the hit and drains
  up the pillar with drops; B: cracks branch from one point at the end, big low shards, glass from triangle notes (no
  hiss); C: no whoosh, one hard 0.12 s shot with no trail. Open questions from the critic: does breaking/burning the
  bar read as "lost XP"; is a column over the right action buttons for ~1 s OK; should the leftover's fill-in get a beat.
- **Round 2 rejected** (2026-12-13): "Why do the animations kind of suck? ... the quality heavily dropped. And why do
  the notches go away / the xp bar entirely changes?" Cause: every option drew its own fill copy (gold, shards,
  squash, fire) over the game's bar, hiding the notches; and the round skipped the round-one recipe (no design-ideas
  pass, no quality-bar page, stills only, critic fixes patched in place). Rule (memory keep-the-bar-intact): the bar's
  fill, notches and frame stay as the game draws them.

### 1h restart (2026-12-13, kit `wow-design-kickoff`, full recipe)
- The user on round 2: "why did you skip the design pass?" (I went from the diagnosis straight to pitches); restart
  with the full recipe ("Full recipe again"). Taste, design-ideas (sections 4 finales, 12, 13) and the quest lock
  (xp-quests-r17 `impl2`: light motes with drag and gravity, a flash at each contact, notches lit, layered sound) re-read.
- Framing (checkboxes): shape **Full finale** (a build-up after the bar fills, a short held beat, the payoff, settle
  clean; once per level, so the no-hold rule for repeated moments doesn't apply); material **XP family at peak** +
  **a WoW-world thing** (a mechanism, not a creature or big object). Earlier framing stands: Finish line + Fresh start,
  bar + above the action bars, kill = quest.
- Brief: (1) the game's XP bar, intact (fill look, 20 notches, frame), + the space above the action bars; once per
  level. (2) The level complete, then a fresh bar: the peak of the XP family. (3) The full fill, then the reset to the
  new level's leftover. (4) Don't echo: kill rain, quest blast/implode + its notch tick run, 10% Spark curtain
  (ripples back along the fill), discovery Breath (brightening back to the start), the game's ding + yellow text,
  Ascension (2b, later). (5) Bar to clear: xp-quests-r17 impl2, xp-tenth D, Alchemy's shockwave cascade finale.
- Pitch (checkboxes): XP family **Overcharge vent, Gather detonate, Notch drumroll, Pressure seal** (all four ticked);
  WoW world **Hearth channel, Thunder Clap** (Lightning strike, Chains break not picked). Six ticked → first four:
  **Gather detonate, Notch drumroll, Pressure seal, Thunder Clap**; Overcharge vent + Hearth channel next round.
- Page **`docs/mockups/xp-levelend.html`** (fresh, from xp-rollover.html with all old 1h options removed; the kill
  lock and 10% lock still play). Own light primitives (`lg`, `lsp`, `lst`, `lring`, `mote`/`motes` with landing on the
  bar's top edge), `hitBody` (220/330 Hz + 70 Hz), `brass` (held). Timing `BU` 1.3 s build, `HO` .3 s hold, `PAY` 1.6 s.
  The game's text shows at the payoff. The fill is only redrawn as the same fill with its notches (C, D) while it
  empties. A detonation of 3 shockwaves + motes raining back; B 20 notch sparks accelerating, all lit, a crown of 20
  beams; C an end cap with cracks per knock, blown off up, a jet; D tremble pulses shaking motes loose, a lift, a
  thunderclap ring emptying the fill as it passes. Resolves: A rising fourth, B arpeggio into D, C da-da-DAAA, D slow
  two-note horn.
- Critic on the first build: B (notch run = quest tick run + 10% curtain; light-only crown) and C (cap off-screen at
  the screen edge) not viable, A's gather = the quest implode; all four landed motes on the bar (kill-rain echo) and
  reused round 2's brass. The user: game's ding **"Unsure"** (my recommendation: keep the full finale, mute the
  game's level-up sound if Forever allows it; researcher checking) and **"D + three new"**. Pitch: Meteor, Divine
  Shield, War drums, Fissure → all ticked; first three with D: **Meteor, War drums, Fissure** (Divine Shield,
  Overcharge vent, Hearth channel wait).
- Round 1 rebuilt: **A Meteor** (targeting circle tightens on the bar at 60%, a meteor falls from mid-screen,
  hangs shuddering, crashes; crater flash, debris fading in the air; the fill on both sides pulled into the crater;
  resolve a struck bowl), **B War drums** (6 pitch-drop drum beats, the frame flaring and a warm vignette from the
  screen's edges per beat, silence, one huge beat + a roar band rising up the screen; resolve one low war horn),
  **C Fissure** (a seam of light along the bar's top edge widens per rumble, stone chips; pillars erupt along the whole
  length, stones thrown up settle into the seam, it closes; no tune), **D Thunder Clap** with the critic's fixes
  (12 larger hanging motes in a line, pulse motes fade, a ripple along the bar + a third ring with jolts, thunder roll,
  no tune). Loudness levelled offline with a group trim `VG`: impacts ~.11 RMS, builds ~.5-.65x of it.
- Critic pass 2: A pass (fixes: the fill no longer pulled into the crater (quest-implode read) → the bar goes white
  from the crater and comes out empty; the circle → a round reticle with four ticks (D owns the flat ring); the bowl
  at 392 + a 196 layer). B would be rejected on sight (red screen edges read as low health; light only) → a thin gold
  rim, the bar as the drumhead (the frame pumps, a shock line through the fill per beat), the big beat throws the fill
  up as a band of light, a 220 Hz horn voice. C looked like D (full-length top line) → the seam grows from one point
  per rumble, 5 staggered low eruptions, lit chips that drop back into the seam and wink out (no dark stones), the
  fill lifted into the eruptions. D: the per-pulse top-edge line removed. The critic's open questions (over the
  action buttons, the whole screen, tonal vs not) are already answered by the framing / meant to differ per option.
- **Game's ding research** (wow-api-researcher, 2026-12-13): `MuteSoundFile`/`UnmuteSoundFile` proven on Forever
  (Narcissus, SpokenPlayers) but take a FileDataID; the level-up sound's ID is **unknown** (may be the event toast's
  server-sent `showSoundKitID` or the engine's spell visual). In-game check: hook `EventToastManagerFrame.DisplayToast`
  to print `showSoundKitID`, then find its file on wago.tools. The yellow line: chat via `ChatFrameUtil.DisplayLevelUp`
  (PLAYER_LEVEL_CHANGED), banner via `EventToastManagerFrame` (can hide; delaying is hacky). Holding the full bar:
  XPBar.lua already has `ROLL_HOLD` (0.4 s) → 1.6 s; the game's own `LevelUpRolloverAnimation` flipbook
  (`LevelUpTexture`) still draws over the bar and needs fading or deferring. Decision on the ding still open.
- **Round (Meteor / War drums / Fissure / Thunder Clap) judged 2026-12-13:** "Thunderclap is probably the best of the
  4 but ... none of these are very dramatic. The 10% crossing animations are much more dramatic and that moment
  happens much more than level up" (at high levels hours apart). The 10% stays as is ("I still really like them").
  Diagnosis (checkboxes, all ticked): too little stuff, too small on screen, build too tame, payoff too short. The
  user asked whether to remake these entirely or pitch new ones; my recommendation: remake the same four from
  scratch at a far bigger scale (the ideas passed; the execution was per-kill sized). Memory levelup-outscale-10pct.
- **Big remake** (the user: "Remake these four"): build 1.5 s with 7-8 escalating beats (amount, light, shake, sound),
  held beat .35 s, payoff at 1.85 s with 2-3 jolts, a 1.5-2 s aftermath. Sparks are pre-drawn glow sprites (about 2
  ms a frame at 220 sparks). A: big reticle, a meteor from the top of the screen with a fiery trail and an ember
  storm, three round shockwaves across the screen, a debris fountain halfway up; B: 8 drum beats, a wave of light
  rising higher each beat, a gold rim, the payoff throws three waves up the whole screen + a gold spark fountain;
  C: the seam races out over 7 rumbles with light shafts leaking up, seven eruptions to a third of the screen, each
  a chip fountain; D: 7 pulses with ground ripples and mote sprays, 100 motes lifted in a band, a flash, a ring to
  the screen edges, a dome rising up the screen, a third ring, a light column, the motes blasted out and drifting
  down. First stills spread sparks like confetti → fewer, bigger, gold-only fountains. Side-by-side with the 10%
  curtain: all four far bigger.
- Critic pass 3 (all four out-scale the 10% now; structure was the issue: each turned into an even dot field, B/C
  builds repeated the curtain). Fixed: A's debris = 50 big chunks with streaks that land on the bar, no floating
  embers, the flash capped round the crater, the meteor creeps down in the hold, flat heat rings (D owns the dome),
  a crater glow 1.2 s, the build as crackle ticks at 300-600 Hz (no wind swells); B's sparks from the drumhead only,
  rim capped at .25-.35, waves as crisp lines, a hard ring at the centre, a third drum + jolt; C: chips keep one
  colour and draw streaks, 40% fewer, no light shafts in the build, eruptions as hard columns to a third of the
  screen with a ring at each foot, a low chord (131/196/262) under the rubble; D: gold-only motes sprayed under each
  ripple, 56 motes in two rows, ring 3's oval bug, the beam cut to 150 px for .15 s, a 330/440 Hz roll for phones.
  Critic's open questions given defaults (to confirm with the user): creep not hover, gold-white sparks, B's rim kept
  faint, C ends on a chord. Strongest per the critic: D, then A.
- **The waiting three built** (the user: "let me see the others that haven't been made yet so I can compare"), added as
  E/F/G next to A-D at the same scale: E Divine Shield (seven plates of holy light seal a tall shell over the bar,
  it blazes, then shatters into 18 curved plates + a gold ring + flakes from the plates + a holy chord), F Overcharge
  (a bead laps a track of light 22 px out round the bar, faster each lap on scale notes; the charge fires up as a
  beam draining the fill, hangs, then slams back onto the bar: flash, three flat shockwaves, a fountain of drops that
  land), G Hearth channel (violet motes spiral in to a point over the bar on stepped channel notes, then it plunges
  into the bar: a sphere flash, a ring of 72 motes thrown out, bowl chime). Critic: E strongest of the three; F's
  first payoff was a firework over the level text → now the slam; G likely rejected on sight (the spiral-in
  repeats the quest implode and the dropped Vortex rain; it was rested blue → violet; light-only → lands on the bar).
- **Seven compared → C Fissure picked** (2026-12-13): "I like fissure the most. I like how it feels like a
  celebration, and it matches the level up design with the gold beams. Although I don't like the horizontal line
  above the XP bar. I like the fissures themselves in the finale." The user's own idea for the build: "the XP bar
  turn gold and start doing the fissure ... and then exploding with the same animation" (the user's explicit
  override of keep-the-bar-intact, for this option). Pitch (checkboxes, all four ticked): **1 Bar turns gold, 2
  Notches crack, 3 Molten from below, 4 Vents foreshadow**, all ending in C's eruptions (shared `fisPay`). The page
  was cleaned with the pick (the user: clean the mockup page, a lock is coming): Deciding now shows only the four
  build-ups (keys 1-4); A-G stay in the code, no buttons; Final notes the pick.
- Critic on the build-ups, fixed: 1 no flat band over the bar in the hold (it was the rejected line again), at most 6
  short cracks inside the bar each with a chip burst; 2 slits stay through the bar (overshoot capped at 4 px, no
  picket fence above it = 10% curtain cousin); 3 no thick outline, a thin hot edge + a strong glow pooled under the
  bar, a few soft heat glows from under the middle (no wall of streaks, no sway), the fill stays readable; 4 vents
  as wide glowing mouths on the top edge. Critic's guess: 1 (the user's own) is the favourite; 2 vs 4 the closest
  pair. Open: should the gold stay after the payoff until the rollover (today the gold fill is lifted away)?
- The user on the build-ups: "The gold bar turning gold might be a little too gold ... I liked in the previous design
  where it was kind of like a white hot gold ... I don't want the bar to be literally turning gold. It just looks like
  butter or a gold bar. But I think I want to mix the bar turning gold with the foreshadowing as well." Built **5.
  White-hot + vents**: additive white-hot light (cream to warm gold, the purple and notches show through) spreads
  from one point per rumble; each eruption spot opens as a vent when the heat reaches it; they blow in that order;
  the lifted fill carries the glow. Page: Deciding now = 5 (new), with 1 and 4 for reference; 2 and 3 hidden. The
  critic was not run on 5 (a merge of two reviewed pieces).
- The user on 5: "Still not quite right because the bar itself isn't changing, it's just getting lighting. I want the
  bar to change, but I want it to use the texture of the first fissure design that I liked." Clarified (checkboxes):
  the texture = the first Fissure's seam (white-hot core, gold halo); the change = **Fill becomes molten** and **Bar
  splits open** (vents not ticked). Built 6 (the purple replaced, solid, by the seam's white-hot gradient from one
  point per rumble, notches burning faint, a gold halo; the molten fill is what lifts away) and 7 (the bar cracks
  from one point and its halves part, a lens-shaped gap up to ~11 px with the white-hot seam inside, chips from the
  crack). Page: Deciding now = 6 and 7 only. No critic run on these (refinements of a picked look).
- The user on 7: "I kind of like bar splits open, but it looks a little awkward. Could see it as a slight sexual
  innuendo ... And also, it's not starting from the center" (the origin was at 40%; the gap was a pointed lens).
  Ticked all four: **Straight split, Splits at notches, Lid lifts, Segments pop**, built as S1-S4 from the exact
  centre (`fisStartC`), the seam's white-hot inside, then C's eruptions. Critic: the lens is gone; S1's glow made
  pill-shaped caps (now clipped to the span, narrower, dark inner edges on the halves); S2's segments squashed (now
  they slide outward by the sum of the gaps, centre slits widest); S3 lifted all at once, not from the centre, and
  looked like S1 → replaced by **Bridge lifts** (the bar breaks at the centre and both halves tilt up on hinges at
  the outer ends, white-hot underneath; no gold outline); S4's tiles were squashed piano keys (now full height,
  alternating tilt, the seam only in the slot under them). Page: Deciding now = S1-S4 only.
- The user on S1-S4: "I'm not super feeling these options. They're not really hitting. Let's try some brand new ideas
  from scratch. And then maybe a new take on the gold bar filling idea ... with that same texture that I liked."
  Pitch (checkboxes): **Forge strikes, Lit fuse, Boiling over** + gold take **Soaks in from the ends** (Melting down,
  Poured in, Rises from below not picked). Built N1-N4: the bar itself heats (`heatBar`/`heatCol`: purple → dim ember
  → orange → the seam's white-hot, the seam's white core and gold halo on the hot part, notches burning faint).
  N1 hammer blows at the centre (flash + vertical spark, the bar flexes, heat spreads; anvil ring); N2 two fuse sparks
  race out from the centre, kicking each rumble (crackle); N3 white-hot bubbles rise and pop with spurts (pitched
  pops); N4 white-hot gold soaks in from both ends with a wobbling liquid lip, meeting at the centre (rising notes,
  a struck chord at the meeting). Critic fixes applied: no mauve mid-heat, a wider whiter core (not "butter"), N1's
  ellipse ring removed (eye/lens risk), bigger bubbles, N4 given a liquid lip and its own sound. Critic favourite: N1.
- The user on N1-N4: "I really like the first three. I like the new design path where they're kind of slightly
  pixelated, but I can't really pick between the three. ... Maybe we keep all three?" Answers: "I'll probably go with
  turns" (each level-up plays the next of the three); keep the **pixelated look** in game (the heat in small vertical
  steps); "out of curiosity I want to see a combined one. I also want to see instead of fissure finale if each 3 had
  4 different finals related to their animation". Finale pitch (checkboxes), ticked: Forge → **Final blow**; Fuse →
  **Detonation, Chain of pops**; Boil → **Geyser, Bubbles rise** (Spark fountain, Grinder shower, Tempered gleam, Twin
  sparklers, Ash lift, Splash crown, Boils over not picked). Built FB/FD/FC/BG/BR (`withFinale`: the build-up's own
  draw + `lv.pay`; the Fissure's sounds split into `fisBuildSnd`/`fisPaySnd`) and **CB Combined** (fuse 0-.6 s to
  ember, four forge blows to near white, boiling from 1.2 s, then the Fissure). Page: "Own finales" row (6) and
  "With the Fissure" row (the three build-ups as they were).
- Critic on the finales, fixed: FB the bar drops hard and settles (no spring-back wobble: the weighted-hits rule),
  the shockwave is bigger and slams into both ends with a flash and sparks, 80 sparks not 130; FD no light column at
  the meeting (ring + column read as a crosshair/eye), bigger end flashes with sparks; FC 12 pops with bigger rings,
  ending in a flat sideways burst along the bar (it matched FD's centre blast), a narrower note range; BG the column
  has a body (stacked glows, a crown of droplets), droplets stay in frame; BR a splash as each bubble tears free,
  notes a fifth lower with more body; CB fuse .45 s, blows .52-1.0, boil 1.05-1.85, boil sound an octave lower with
  low thumps. Defaults chosen (the critic's open questions): the build-up flex stays (the user liked N1 as it was);
  the combined ends in the Fissure (as asked). Critic favourite: FD.
- **1h design done (2026-12-13).** The user: "Forge: final blow / Fuse: detonation / Boil: bubble rise / I dont like
  the combines". Locked: **three build-ups, each with its own finale, taking turns** (each level-up plays the next):
  **Forge strikes → Final blow** (`LV.FB`), **Lit fuse → Detonation** (`LV.FD`), **Boiling over → Bubbles rise**
  (`LV.BR`); page `docs/mockups/xp-levelend.html`, Final tab ("In turns" or one at a time). The bar itself heats in
  small stepped columns (`heatBar`, 1.5 px slices): **the slightly pixelated look is deliberate, keep it in game**.
  Not picked: Chain of pops, Geyser, the combined build-up, the Fissure eruption. Still open for the build: the game's
  own ding sound and level text (researcher notes above; check in game), Forge's per-blow flex (kept as the user saw
  it); loudness of the three not measured (1g sound pass).
- **1h sound round: still to do (circle back).** The user (2026-12-13): "I think we missed sound round"; pitch answers:
  scope **each its own** (Forge, Fuse and Boil each a fully different sound, no shared motif); directions to try
  **Forge & anvil, Fanfare swell, War drums** (Bell tower not picked); the current sounds stay in as option A. "I cant
  test sound right now so write it to circle back later and lets move on to rested."

### 1d Rested, kickoff (2026-12-13)
- Framing (checkboxes): feeling **Double payoff + Stored energy spent + Just the game's blue** (not "calm"); scope
  **all four**: rested kill, rested runs out, gaining rested, how the locked moments look on the blue bar. One at a
  time (memory): **round 1 = the rested kill** (the most frequent), then runs out, gaining, the tint check.
- Brief: a kill while rested pays double; the bonus visibly comes out of the rested stretch (fill → marker) and lands
  on the fill; the bar is the game's blue (keep the bar intact, no redraw); seen every kill for hours (compact, near
  the bar, gentle repeat sound under 1a's); flips with the bar. Quality bar: xp-kills-p2.html, xp-tenth.html.
- Pitch (checkboxes), all four ticked: Second strike, Drawn from the stretch, Marker steps back, Doubled in blue.
  Built on `docs/mockups/xp-rested.html` (a copy of xp-levelend.html: the 1a lock, 10% curtain and 1h play as they
  are): the page's purples turn to the rested blue at draw time (`tintStr`, the inverse of the +45° purple shift); the
  rested stretch (dim blue, front → marker) and the marker (a small diamond on a stem, like the game's tick); while
  rested a kill's f is the doubled gain and the marker moves on by half of it (`restEnd`). Moments rkill / rgrind /
  rpull. A = the 1a lock as it plays on a rested bar; B Second strike (a second star from the rested side, its own
  lighter note); C Drawn from the stretch (3-4 big motes lift out of the stretch and strike the front one after
  another, the last with sparks and a knock); D Spent from the marker (the marker kicks and settles with a flash, a
  spark races back to the front, which jumps the bonus half); E **Blue surge** (replaced "Doubled in blue": two stars
  together read as A with a fatter star and matched B): the bonus surges on from the hit as a band of bright blue that
  cools into the fill. Critic fixes all applied (B's second hit its own sound; C bigger motes + a contact; D no wobble,
  no click noise, notes from a scale, bigger sparks; stretch alpha .5). Critic favourite: D. Open (ask after
  viewing): bonus as a second contact (B, C, D) or one contact (E); is the blue tint alone enough (A).

### 1d Rested, round 2: drawn from the stretch (2026-12-13)
- Round 1 verdict: the user liked **C Drawn from the stretch** and asked for different ideas of that kind. What works in C
  (checkboxes): **comes from the stretch** and **flies back left** (not "one after another", not "last-hit sparks").
- Pitch ticked: **Vacuum pull, Siphon stream** (Slab slides in and Beads roll in not picked), then **Comet back, Skipping ember**
  (Peel-back strip and Collapse to a knot not picked).
- Built on `docs/mockups/xp-rested.html` (row Rested kill: A lock, C round 1, F-I new; keys 1-6). The rested stretch is
  longer now (POOL .35; in game rested runs up to 1.5 levels, so the marker is often far):
  - **F Vacuum pull**: a row of motes lifts off the whole stretch's top edge in one frame, pulled left together while the
    stretch glow closes behind them; one knock, a ring collapsing onto the front. Sound: a struck scale note.
  - **G Siphon stream**: a drain opens in the stretch, a stream arcs over the bar's top into the front (beads running down
    it), the front fills while it runs; a small splash + flat ring. Sound: three taps stepping up the scale.
  - **H Comet back**: a big comet tears up out of the stretch at the marker, arcs left and comes down into the front, a
    bright scrape along the top edge behind it; a heavy knock with the flash column. Sound: a flat low note + the knock.
  - **I Skipping ember**: skips left across the stretch's top (3, a pull 4; shorter and quicker), a ring and a note per
    touch (stepping up, fading), plops into the front with a flat ring.
- Critic fixes: own landing per option (no shared flash + spark spray: it doubled the star's hit), sparks cut to 2-4;
  F kept on the bar's edge (was over the action bars) and made simultaneous; G lifted into an arc with moving beads
  (looked like H as a lit rod); H arcs over the bar (was round 1 D's path) and lost its white wash; no pitch glides
  (F, G, H had them); I's hops lower and slower. Checks ok (A C F-I × 3 moments × flip × 30/144 fps).
- Open (critic): one impact per kill or a second hit? a bar shake on every rested kill? I reuses 1a's Skipping stone idea
  (round 8 B, lost to the Shooting star). Sounds not listened to.
- **Verdict (2026-12-13): "Stick with C drawn". The rested kill is locked: C Drawn from the stretch** (round 1 as built:
  three big motes, a pull four, lift out of the stretch ahead of the front and fly back left into it one after another,
  the last striking with a flash, sparks and `arriveSnd`; `pourSnd` on the lift). Round 2 (F-I) set aside. The page opens
  on Final (Locked: Rested kill; moments; bar position); the round rows are hidden. The stretch is drawn with POOL .35.
  Next Rested parts: rested runs out, gaining rested, the locked moments tinted.

### 1d Rested, part 2: rested runs out, round 1 (2026-12-13)
- The kill that takes the last rested XP: the locked C plays, the front meets the marker, the bar goes back to purple
  (the game swaps the color; our effect is light over it). Once a session, so it may be bigger than a kill.
- Pitch ticked: **Last of the stretch, Blue drains out, Ember gutters** (Marker drops not picked) + "a few other ideas":
  **Husk flakes off** (Marker locks in, Blue scatters, Warning first not picked).
- Built on `xp-rested.html` (Deciding now: Runs out P/L/D/G/H, moments "The last rested kill" (rout1, pool .011) and
  "Grinding to the end" (rout: 3 rested kills, the third uses it up, then a plain purple kill)). The page tint has a
  switch (`TON`); the bar is drawn twice, the purple part clipped (`outSpans`).
  - **P** the game as is (reference). **L Last of the stretch**: the marker is pulled down into the front at full size, one
    heavy knock turns the bar (flash, ring, sparks low and sideways, two low notes).
  - **D Blue drains out**: the blue level drops straight down through the whole fill (a waterline, .35 s), runs out at
    the bottom edge with a knock, a ring and drops at the front; notes step down.
  - **G Ember gutters**: an amber ember at the marker flares twice and snaps out (a knock, amber sparks), the bar turns on
    the snap; a short low chord.
  - **H Husk flakes off**: slanted cracks light across the fill with a knock, the blue flakes off in shards from the front
    back (a note on every other one, from the scale, not a strict descent).
- Critic fixes: L kept the marker full size, sparks off the +XP text, the wash additive; D was a front-to-start sweep like
  H, now the level drops; G was light-only and looked like L (now amber, a snap with a hit, no long fade); H cracks
  slanted 3 px (1 px vertical read as notches), shards brighter with a top edge, fewer and varied notes; a duplicate
  `crackSnd` renamed `huskCrackSnd`. Checks ok (P L D G H × 2 moments × flip × 30/144 fps).

### 1d Rested, runs out, round 2 (2026-12-13)
- Round 1 verdict: "Would like to see some more options, more fun options". Fun pitch (Bubble pop, Marker rolls home,
  Last firework, Popcorn): **Marker rolls home** + "3 other ideas"; next pitch (Bulb blows, Sticker peel, Last drop, Piano
  run) none: "more ideas not necessarily fun, just interesting / themed". Themed pitch on sleep and waking (rested comes
  from the inn): **Wake-up bell, Stars go out, Zzz drift off** (Blanket pulled off not picked).
- Built on `xp-rested.html` (row Runs out: P, R, B, S, Z; round 1 L D G H on a second row; keys 1-5 = P R B S Z):
  - **R Marker rolls home**: the diamond tips onto the bar and rolls back to the start corner over corner (its centre rises
    and falls), purple behind it; a scale note per notch (one octave, stepping down in volume); drops off the start with a
    plunk, a ring and a small shake.
  - **B Wake-up bell**: a spark flies up from the front into the marker (the clapper); one bell ding (inharmonic partials,
    a scale note) with a flash; the whole bar turns on the ding; a half-ring afterglow runs back along the fill.
  - **S Stars go out**: stars (star4, soft cores) come out across the blue fill during the last rested kill; at the change
    they go out in a scattered order with soft notes; the last blinks out with a knock and a ring and turns the whole bar.
  - **Z Zzz drift off**: three Z's (Friz, falls back to Georgia) rise just above the marker with three rising notes; the
    first two fade, the last pops close over the marker with a knock and sparks; the whole bar turns with a soft wash.
- Critic fixes: R, B and S were all a wipe from the marker back (only R keeps it; B and S now turn the whole bar on one
  hit); R spun the wrong way for its direction (skidded) and its notes ran down three octaves; B had no contact (now the
  clapper spark) and its rings reached the action bars and the empty bar; S's stars were "+" crosses and showed for only
  0.3 s; Z popped 40 px up over the buttons and its second Z outlived the pop. Checks ok (all 9 × 2 moments × flip ×
  30/144 fps). Open (critic): Z could use the game's own resting "zzz" art instead of drawn Z's.

### 1d Rested, runs out, round 3 (2026-12-13)
- Round 2 verdict: "Better direction but not feeling like I want to lock any"; liked **Stars go out, Marker rolls home,
  Zzz**; what's missing: "not sure". New whole ideas in that direction, all four ticked; built on `xp-rested.html`
  (row Runs out: P M K N F; row Liked: R S Z; round 1 row hidden; keys 1-5 = P M K N F):
  - **M Moonset, sunrise**: a small crescent moon sits on the bar beside the marker while rested; it sets into the bar,
    a warm dawn rises up through the fill (purple from the bottom up), a small sun breaks over the top edge at the marker
    with a knock and a G major chord.
  - **K Constellation**: stars come out in the fill during the last rested kill; they rise into a low arch just over the
    bar and link front to start (a note per link), drop back into the fill together and land with a knock that turns it.
  - **N Night lifts off**: the blue pops off in one sheet (a knock, a bright seam, sparks), rises; the blue fades before
    its stars: purple underneath.
  - **F Stars fall home**: the stars fall one after another as tiny shooting stars into the start of the bar (a note each);
    the last lands with a knock and the purple sweeps from there to the front.
- Critic fixes: M's sun had no body (now a warm half-disc), its haze tinted the purple pink (now gone by the knock), the
  moon sat over the buttons (now on the bar by the marker); K's arch climbed over the buttons and its flash had no cause
  (now low, the stars drop in and turn the bar; the links fade first, so no zig-zag in the bar); N ended in a long fade
  and read as a second bar (sharp pop, 0.45 s rise, the blue breaks up); F's stars trembled while waiting (removed), its
  landing sat at the screen edge, and the turn was instant (now a sweep from the landing). Checks ok.
- Open (critic): K, N, F share the "stars come out" opening (also round 2's S); M's moon could show only on the last kill.

### 1d Rested, runs out, round 4 (2026-12-13)
- Round 3 verdict: "Why so many constellation/star variations? ... go away from the stars, it reads too much as moonkin
  druid"; liked the turns to purple of **M (dawn rising up through the bar)** and **N (the blue lifting off)**. Next pitch
  (Dawn plain, Lift-off plain, Shutters open, Blind rolls up) none: "new ideas; no more blinds / rolling up paper".
  Ticked: **Marker spent, Mist burns off, Purple tide** + the user's own: "like roll out where the marker is pulled to
  the left somehow" (built as **Reeled home**). Memory: no-stars-theme (also no blinds / sheets / paper).
- Built (row Runs out: P X W T Y; row Liked: R, Z, M, N; keys 1-5 = P X W T Y):
  - **X Marker spent**: a bright drain runs along the top edge from the start into the marker, faster and faster, purple
    behind it (left to right), the marker glowing brighter; it cracks dark with a knock (chips sideways, small ring).
  - **W Mist burns off**: the blue lets go with a knock and a bright seam (purple underneath at once, N's turn) and lifts
    as a low haze (within ~12 px) that thins; a low chord.
  - **T Purple tide**: the purple floods up from below with a bright purple waterline, blue drops spraying off the top
    edge (over the fill only); a contact frame at the top, then the splash and a knock.
  - **Y Reeled home**: a thread from the start catches the marker (a knot), reels it back faster and faster with four
    scale notes speeding up, purple behind it; it slams into the start (knock, small ring, chips low along the bar).
- Critic fixes: X drew motes like the kill just before it and its turn was a crossfade (now the drain along the edge);
  W shared T's bottom-up turn and finish (the critic said replace it; kept because the user ticked it, given N's
  lift-off turn instead) and its haze fogged the buttons; T drops bigger, kept over the fill, a contact frame; Y thread
  thicker with a knot, reel notes, slam kept low. Checks ok (P X W T Y R Z M N × 2 moments × flip × 30/144 fps).

### 1d Rested, runs out, round 5 (2026-12-13)
- Round 4 verdict: "Good direction but not quite there": keep the four general ideas, four new takes:
  1 the marker is used up, 2 the blue goes off the bar upwards ("I liked the animation of lifts off better than most"),
  3 the purple comes up from the bottom/top/sides, 4 the marker moves left and the blue follows it.
- Pitched four takes per idea (checkboxes); picked: **1 Implodes, 2 Ghost lifts off, 3 Rises in columns, 4 Blue trails
  as a chain**. Built as Q U V J (keys 1-4, 5 the game as is; Liked row kept).
  - **Q Implodes**: the marker shrinks to a point, a frame's hold, bursts with a knock; a shockwave (bright front edge, a
    purple flash on the cells behind it) runs back to the start, turning the bar purple.
  - **U Ghost lifts off**: a blue afterimage slab (bright top and bottom edges) pops off with a knock and a seam flash,
    rises ~13 BIG and fades; then a purple top edge settles with a low note.
  - **V Rises in columns**: each notch cell fills purple from the bottom (.2 s each, .045 stagger: a staircase), notes
    climbing; it tops out with every cell's top lit and a knock.
  - **J Blue trails as a chain**: the marker pulls away left just above the frame; the blue lifts off in seven links on
    a flat line behind it; they snap into the start one by one (notes), the last link is the hit.
- Critic fixes: Q ring flat and small (was over the buttons), a real shockwave front (it read like J's wipe); U lower
  lift, solid slab edges, a settle beat; V slower cells (it read as a wipe), 3 BIG lines, a lit top-out; J line only
  flat (no diagonal zig-zag), travel lower, one hit (the slam is a note). Checks ok (P Q U V J R Z M N).

### 1d Rested, runs out, round 6 (2026-12-13)
- Round 5 verdict: "New ideas for 3 and 4. 3 is better but I still don't like it. 4 just doesn't hit as good as the
  roll out did but I didn't like that it rolled. What if it grinded to the left or something". 1 Implodes and 2 Ghost
  lifts off stay on the page (no verdict).
- Pitched (checkboxes); picked for 3: **Surge from the start, Fill from the frame, Pulse from the front**; for 4:
  **Grinding on the frame, Scraped back (three shoves), Dragged (sparks behind)**. Built as SU FR PU / GF SH DR
  (rows "3. Purple comes in", "4. Grinds left"; keys 1-8 in row order, 9 the game as is).
  - SU: a purple surge races start → front with a bright head; the hit pops the marker off.
  - FR: the gold frame glows, purple closes from the top and bottom edges to the centre; a hit at the front pops the marker.
  - PU: three beats from the front, the whole stretch floods purple at once at 35 / 65 / 100%; the third pops the marker.
  - GF: the marker drops onto the frame and grinds left at a steady speed, a gold spark fountain, a hard stop.
  - SH: on the frame, shoved left in three hard scrapes (sparks each), the last slams.
  - DR: tipped on a point (drawn 1.5x), dragged left faster and faster, a fading scratch and blue-white sparks, a heavy strike.
  - Grind sound: low triangle ticks (196/220 + 392/440, no noise), steady (GF), in bursts (SH), quickening (DR).
- Critic fixes: PU crept left in thirds like SH (now beats in place); FR purple hidden by its lines (thinner, faster,
  a hit added; the critic flagged it as close to "shutters", kept since the user picked it); markers knocked off
  instead of fading; SH put on the frame; DR bigger + scratch; grind and knock notes moved up for phone speakers;
  glows kept off the empty part. Critic favourites: SU and DR. Checks ok.

### 1d Rested, runs out: LOCKED 2026-12-13, U Ghost lifts off
- Round 6 verdict: "Now I'm between ghost lift off and fill from the frame"; the page cut to those two; checkbox: **Lock
  Ghost lifts off**.
- The lock (page `xp-rested.html`, mode `U`, Final tab: Locked "Rested runs out: Ghost lifts off", moments "The last
  rested kill" / "Grinding to the end"): when the last rested XP is used up (the exhausting kill's bonus lands), the bar
  is purple at once (the game's swap); a blue afterimage slab of the fill (bright top and bottom edges, additive) pops
  off with a knock, a 4 BIG seam flash on the fill's top and 7 blue-white sparks, lifts 3 BIG in .05 s then ~10 BIG
  more (ease out) while fading over .32 s; then a purple top edge (2.8 BIG) fades over .3 s. The marker fades over .2 s.
  Sound `ghostSnd`: hitBody .55 + 196 Hz triangle at the pop, 98 Hz triangle at .32 (the settle). For the build: add an
  octave-up note to the low ones for phone/laptop speakers (round 6 lesson), level it in 1g.
- Next Rested part: **gaining rested** (the bar turning blue / the marker moving on when rested builds), then the
  locked moments tinted.

### 1d Rested, part 3: gaining rested, round 1 (2026-12-13)
- Framing (checkboxes): moments **Entering an inn or city** (the game starts storing rested) and **Leaving rest**
  (not logging in rested, not the marker creeping); feeling **Calm and gentle** + **A reward waiting** (no hit).
- Pitch: picked Breath in, breath out + Gleam on the stretch, asked for more; then Hearth glow + another; then Slow
  pulse (heartbeat). Not picked: Zzz drift up, Lamp at the marker, Marker sits down, Notches light in turn, Blue settles
  onto the bar, Bar exhales a mist, Glints gather at marker, Warm wave down the bar.
- Built (moments renter / rleave on Deciding now; keys 1-4, E enter, L leave; light only inside the rested stretch):
  - **BR Breath**: a fill with a bright crest breathes out to the marker and back, twice, the marker swelling as it
    arrives; soft chords. Leaving: one breath gathers back into the front, lower chord.
  - **GL Gleam**: a gleam band slides to the marker, which blooms with a bell note. Leaving: the gleam runs back.
  - **HG Hearth glow**: warm amber (255,150,50) heats the bottom half, then the whole stretch, holds, cools to blue;
    warm chord. Leaving: a last faint warmth sinks out downward, one low note.
  - **HB Slow pulse**: the stretch's outline (top and bottom edges) beats twice slowly (.32 s swell), the marker with
    it; low soft beats at 147/196 Hz. Leaving: only the marker beats once.
- Critic fixes: BR and HB looked alike (BR got a crest, HB beats the outline); HG read pink (stronger amber, heat
  bottom-first, a hold); HB's attack was a hit (slower swell) and its 98 Hz note inaudible on phones; HG/HB leaving were
  smaller copies of entering (now sinking out / the marker only); glows kept inside the stretch; GL glint no longer a
  flare. Critic favourite: GL, then HG. Checks ok.

### 1d Rested, gaining rested, round 2 (2026-12-13)
- Round 1 verdict: "Maybe slow pulse with hearth glow?" Built the two put together two ways (row Together; Hearth
  glow and Slow pulse as they were on the next row; keys 1-4):
  - **WB Warm heartbeat**: the beats are the warmth: each lights the stretch's outline amber (255,120,30, 3 BIG edges)
    and warms the inside a bit more (fill capped at .45), the marker swelling warm; after the second beat it cools to
    blue. Leaving: the marker beats once warm, a faint warmth sinks out.
  - **GB Glow, then beats**: the hearth glow rises bottom-first, and as it cools the outline beats twice in the rested
    blue-white. Leaving: one blue outline beat and a warmth sinking out downward.
  - Sound: beats swell in (60 ms, `gswell`, no thump), beat pitch and chord picked from three each per play.
- Critic fixes: WB washed out to white (deeper amber, fill capped); GB was the same still as WB (its beats are blue
  now); beats had a hit-like attack; fixed notes on a frequent moment varied. A new `swell` clashed with the page's own
  (renamed `gswell`). Critic favourite: GB. Checks ok, sounds run silent without errors.

### 1d Rested, part 3b: the bar turns blue, round 1 (2026-12-13)
- Gaining rested round 2 verdict: "Not sure, I think I like previous breath. What is this moment for? Entering a rested
  zone when you're already rested? We need a moment for when you actually gained rested status and your bar turns blue
  too." (Yes: rounds 1-2 were walking into an inn or city, drawn on an already-rested bar.)
- Checkboxes: entering a city = **revisit after the turn-blue lock** (Breath liked); turn blue plays on the **first
  rested gained in an inn** (not on login); feeling: "same kind of feeling as entering a city" (calm, no hit).
- Pitch picked: Breath of blue, Blue from the marker, + Soft blue tide in, Dissolve to blue (not: Blue settles from
  above, Blue seeps up from below, Notches fill in turn, Blue drips from the marker).
- Built (moment `rblue`: purple bar, no stretch or marker; at .4 s the change; the stretch grows to .03 and the marker
  fades in; keys 1-4):
  - **BB Breath of blue**: a crest runs start → front, blue behind it, then out into the new stretch where the marker
    fades in; it breathes back once (lower chord).
  - **BM Blue from the marker**: the marker fades in with a swell and a bell, the blue spreads back front → start.
  - **BT Soft blue tide in**: the blue rises from the fill's bottom edge, a bright water line on its surface; the marker
    rises out of the surface.
  - **BD Dissolve to blue**: nothing moves; an even glow swells and settles while the fill crossfades; the marker last.
  - Sounds: `gswell` chords picked from three per play, no hits.
- Critic fixes: BT and BD were sweeps like BB (now rising from below / in place); BB's breath back too faint; the marker
  showed through the bar while lifting (clipped); BM's glow raised off the frame. Critic favourite: BB. Checks ok.
- **The user, 2026-12-13 (sent with the turn-blue round):** "players won't really see their rested go up because it
  happens so slow, but maybe when you are in a rested area your XP bar can gently glow or pulse as a notification
  something is happening ... and as a leaving rested zone idea the gathering energy can dissipate. We should build
  these 3 moments together so it makes sense as one theme, and draft 4+ different design ideas/scenes for all 3
  moments together." So the rested-area set is one design: **entering** a rested area, **while resting** (a gentle
  glow/pulse the whole time, for minutes: design for frequency, very low key), **leaving** (the gathered energy
  dissipates). Each option = one whole scene across the three. The turn-blue moment (part 3b) stays its own decision.

### 1d Rested, the bar turns blue: LOCKED 2026-12-13, BB Breath of blue
- The user: "I like #1 option for gaining rested". Mode `BB` on `xp-rested.html` (Final tab: Locked "Turns blue: Breath
  of blue", moment "The bar turns blue"). Recipe in the round 1 entry above: at the first rested (UPDATE_EXHAUSTION from
  none, in a rested area) a crest breathes start → front (1.0 s, smoothstep) turning the fill blue behind it; the stretch
  grows from the front and the marker fades in (.4 s); the breath runs back marker → start (1.0 s, .5 alpha). Sound:
  swelling chord from three (BB), a soft note as the marker shows, a lower chord on the way back.
- Next: the rested-area set as one scene (entering / while resting / leaving). Picked to build: **Breathing bar,
  Gathering motes, Hearth ember, Resting heartbeat, Calm tide, Glowing frame** (not: Charging bar, Warm haze).

### 1d Rested, the rested area as one scene, round 1 (2026-12-13)
- Six scenes, each across Entering (`rzin`, then resting) / While resting (`rzstay`, silent, minutes) / Leaving
  (`rzout`, resting then out at 2 s); keys 1-6, E/R/L. Shown on a rested (blue) bar.
  - **ZB Breathing bar**: a breath out along the bar and back; resting a faint breath along the rested stretch every
    7 s; leaving the stretch and marker dim away together.
  - **ZM Gathering motes**: four soft blue motes settle into the stretch from just above; resting one more every 11 s,
    the glow building slowly; leaving the glow lifts off as motes and fades.
  - **ZE Hearth ember**: an ember kindles at the front; resting a low glow swelling every 3.5 s; leaving it cools,
    three soft sparks rise ~10 px.
  - **ZH Resting heartbeat**: the marker beats, each a glow spreading back along the stretch; resting one beat every
    10 s; leaving the beat slows and stops.
  - **ZT Calm tide**: a water line rises in the stretch; resting the level rises and falls every 8 s; leaving it ebbs.
  - **ZF Glowing frame**: blue light runs around the frame from the marker both ways; resting the frame breathes
    faintly blue; leaving the glow spreads outward and fades.
- Critic fixes: resting light limited to the rested stretch (was the whole fill, would pile on kill effects); ZM motes
  were white points over the action buttons (low, blue, soft, every 11 s); ZE too strong and flickering (calmer);
  ZH matched ZF's outline (now beats out of the marker; beats an octave up, .13 s swell); ZT's line was constant and
  its swell copied ZB (now a vertical tide); ZF gold (gilded risk) and thin (blue, runs from the marker); ZB leaving
  was a third sweep (dims in place). Critic favourite: ZE, then ZB. Open questions it raised: always-on faint vs
  spaced pulses; cities as well as inns (capitals: long idle times). Checks ok.
- The user on round 1: "Doesn't seem pressing leaving does anything, neither while resting." The buttons worked, but
  resting was too faint at phone size, its first pulse came up to 7-11 s in, and leaving began 2 s into a faint idle.
  Fixed: resting about twice as bright, pulses every 5-6 s and starting at once; leaving starts at 1 s, opens with a
  visible release (ZE flares, ZM ten motes, ZH a strong last beat, ZT a bright water line, ZF a brighter halo) and
  lasts ~1.5 s. Lesson: a "faint" idle still has to read at phone size in the mockup; tune it down in game if needed.

### 1d Rested, the rested area, round 2 (2026-12-13)
- The user: "Take out 2, 3, 5 (motes, ember, tide), these are my least favorite. I want to see a new option as maybe
  pulsing or growing/gathering energy." Pitch picked: **Charging glow, Growing core** (not: Pulse rings inward, Energy
  fills the stretch). Row now: 1 Breathing bar, 2 Resting heartbeat, 3 Glowing frame, 4 Charging glow, 5 Growing core.
  - **ZC Charging glow**: a charge of light fills the rested stretch forward from the front of the fill, stepping on
    with each pulse (every 5 s, eased), dim (fill .22-.34) with a bright leading edge; leaving it drains back.
  - **ZG Growing core**: a soft core in the middle of the stretch pulses every 4 s (white only at the peaks) and grows
    over ~1.5 min; leaving it bursts both ways (clipped from just behind the front to the marker).
- Critic fixes: ZC was ZH with a held glow (now fills forward like a battery, no marker glow); both too bright for
  minutes of resting; ZC jumped at each pulse and its leave flashed brighter (eased, starts from the current level);
  ZG's burst ran over the empty part (clipped). Critic favourite: ZG. Checks ok.

### 1d Rested, the rested area, round 3 (2026-12-13)
- The user on round 2: "Not quite what I was thinking, scrap the new ones. ... the whole bar is pulsing with power, not
  the whole bar but whatever is filled, the contents of the bar is pulsing." Charging glow and Growing core removed.
  All four takes picked, all on the fill only (clipped start → front), a pulse every 4 s at rest:
  - **PE Even power pulse**: the whole fill brightens as one (.38; entering one stronger pulse; leaving three fading beats).
  - **PT Throb from the middle**: a hard bright core line (3 px) swells out to lit top/bottom edges; leaving sinks to the line.
  - **PG Pulse with a glow edge**: the top rim of the fill glows (faint at rest), a low glow just above (~5 px); leaving lifts ~6 px.
  - **PR Pulse steps through**: the cells between the notches light one by one start → front, hold, let go together
    with a bloom at the front.
- Critic fixes: PE entry capped; PT read as PE with a gloss (hard core + edges); PG had a fill wash (= PE) and its glow
  reached the action buttons; PR slid like ZB (now discrete cells). Critic favourite: PE. Checks ok.

### 1d Rested, the rested area, round 4: combined (2026-12-13)
- The user: "I want to see combined: 1. Glowing frame 2. Breathing bar on the rested parts of XP, the parts your XP
  isn't at yet that leads up to the marker 3. The heartbeat ONLY on the marker 4. Even power pulse on the XP bar."
- Built as option **8 Combined (CO)**, one 7 s flow: the fill pulses (.55 even wash) → a breath runs through the rested
  stretch only (headX → marker, .5-2.7 s) → the marker itself beats lub-dub (2.5/2.85: the diamond swells 1.38/1.25 with
  a white core and a blue glow) as the breath arrives; the frame glows dimly (.25 ± .08) all the time, peaking with the
  beat. Entering: the frame lights from the marker out, then two beats (matching the two beat sounds). Leaving: a weak
  pulse, the breath falls back, one faint beat, the frame halo grows ~4 px and fades.
- Critic fixes: frame period (5 s) drifted against the cycle; frame and fill too bright for minutes; the cycle 6 → 7 s;
  the marker beat was invisible at phone size (now the diamond swells); entering played beats it didn't show; the leave
  halo reached the action buttons. Checks ok (also rkill / rout1 unaffected).
- The user: "the heartbeat on the marker is too drastic, why was it changed? I only wanted the while-resting part of
  the heartbeat of the marker, just how it was, I liked how subtle it was." The critic's "too faint on a phone" fix
  (swelling diamond, white core, sharp lub-dub) is reverted: the marker gets Resting heartbeat's own soft glow
  (zMarkGlow, .45 s rise, 2.2 s fall, .75), one beat per cycle as the breath arrives. Lesson: a part the user picked
  "as it was" stays as it was; don't let a critic fix change it.
- The user: "I like it. Maybe the glowing edge can gently pulse with the breath as well." The frame now swells with the
  breath (.22 → .36 as the breath runs to the marker, then fades), not a slow sine of its own.
- The user: "Not quite. The edge glow can completely turn off with a breath out, and the breath in brings it back up
  to what the glow was before in the while-resting phase." The frame now breathes fully: off → up to its resting level
  (.32) with the breath in (.5-2.7 s, as the breath runs to the marker), held through the heartbeat, faded fully off with
  the breath out (3.2-5.2 s), off until the next breath in. Entering lights the frame from the marker and breathes it
  out, so the first breath in brings it back.
- **LOCK (2026-12-13): the rested area = Combined (CO)** (xp-rested.html, Final: "Rested area: Combined", moments
  Entering an inn / While resting / Leaving). Recipe, one 7 s cycle while in an inn or city:
  - the fill pulses softly (even wash .55 × .38, .5 s rise, 1.6 s fall), fill only;
  - a breath runs through the rested stretch only (front of the fill → marker, .5-2.7 s, edge bright, then fades);
  - the marker's soft heartbeat (Resting heartbeat's own glow, zMarkGlow .75, .45 s rise / 2.2 s fall) as it arrives;
  - the frame breathes: off → up to .32 with the breath in, held through the beat, fully off with the breath out
    (3.2-5.2 s), off until the next breath in;
  - entering: the frame lights out from the marker and breathes out, with two soft beat sounds (the marker glows with
    them); leaving: a weak last pulse, the breath falls back, one faint glow at the marker, the frame halo grows ~4 px
    and fades (`(1-u)^2`, 1.4 s). Resting is silent.

### 1d Rested: the locked moments on a rested bar (2026-12-13)
- Framing (checkboxes): "Do what we did for the XP kills, it was a changed moment now that it's rested. The same moment
  with the extra rested touch so it's more rewarding." Moments: Quests (1b), 10% crossings (1e), Discovery (1f), the
  bar's end (1h) ("unsure on the bar's end since it's already big but we can consider it; may not even add extra to any
  of them but I would rather see than wonder what-if"). One moment at a time, quests first.
- Game fact kept in every design: only kills get the rested bonus; quests, discovery and 10% crossings don't spend
  rested (the stretch keeps its length, the marker moves on with the fill), so no touch may look like rested is spent.
- **Quests, round 1** (new page `docs/mockups/xp-rested-quests.html`, a copy of xp-quests-r17 with the 1b lock as set
  on its Final tab, recolored by the rested tint, a rested stretch of 30% + marker). Pitch picked: Breath answers, Blue
  afterglow, Marker flare (not: Stretch joins the gulp). Built after the snap, with A = blue only:
  - **BA Breath answers**: the rested area's breath runs through the stretch to the marker (.15-1.45 s after the snap),
    then the locked area's soft marker heartbeat; a soft low beat.
  - **AG Blue afterglow**: once the motes are in (.4 s), the whole fill glows blue (.78) and fades from the front back
    to the start over 2 s; a soft high shimmer.
  - **MF Marker flare**: once the motes are in (.45 s), the fill's front sends a 4 px line out to the marker, which
    flares as it arrives; a soft bell.
- Critic fixes: AG and MF played under the snap (now after it); AG too faint; MF's line ran from the marker into the
  fill, reading as rested spent (reversed); BA's heartbeat kept subtle as locked (critic wanted it bigger, not taken).
  Critic favourite: BA. Checks ok (4 × quest/big/huge/hub/fast × flip × dt), sounds ok.
- **Quests, round 2**: the user: "Not feeling these options, 1 more design round before I lock just leaving this blue."
  Pitch picked: Snap ripple, Blue-tipped motes (not: Notch chain runs on, Bigger snap). Round 1's three stay on the page.
  - **SR Snap ripple**: .25 s after the snap a 54 px bump of light runs front → marker in .5 s, lighting the bar's top and
    bottom edges (3.5 px) as it passes; the marker bobs 7 px as it arrives; two soft notes (523, 784 Hz).
  - **BT Blue-tipped motes**: 3 (4 on big/huge) deep-blue motes thrown out with the blast hang higher, then after the
    snap go in one by one (.21 s apart), each with a glint cross (11 px arms) at the front and a tick climbing the scale.
  - Critic: SR is close to the rejected Breath answers (front → marker travel); kept because the user picked a ripple,
    but tuned (bigger, after the snap flash). BT: deeper blue (they read white), bigger glints, wider stagger, lower hang.
    Critic favourite: BT. If the user drops both: lock blue only.
- The user: "I like snap ripple but don't like how the marker animated, just leave the ripple in, no marker animation."
  SR now has no marker bob or glow: the ripple runs to the marker and fades there; the two notes stay.
- **LOCK (2026-12-13): quests on a rested bar = Snap ripple** (xp-rested-quests.html, Final "Rested quest"). The 1b
  lock unchanged in the rested blue; .25 s after the snap a 54 px bump of light runs from the fill's front through the
  rested stretch to the marker in .5 s (smoothstep), lighting the bar's top and bottom edges (3.5 px, 60 px long) as
  it passes, and fades at the marker; the marker doesn't move or glow. Sound: two soft sines, 523 Hz at .25 s and
  784 Hz at .75 s. The stretch keeps its length (quests don't spend rested).
- **10% crossings, round 1** (new page `docs/mockups/xp-rested-tenth.html`, a copy of xp-tenth with the 1e lock: D
  Spark curtain plain, Ember, raised soft line; rested tint; stretch 18% to the marker, a kill moves the marker on half
  as far as the fill; the kill is the plain 1a lock here). All four pitched touches picked:
  - **CR Curtain runs on**: after the ripple back (.55 s), a lower blue spark wall runs front → marker in .5 s and
    settles; three soft climbing notes (587/659/784).
  - **BM Blue mark lingers**: the crossed mark stamped in blue (6 px), held .4 s, fades over 1.8 s; a soft low note.
  - **SP Second patter**: from .85 s, seven blue drops fall from just above the bar onto the rested stretch, each with
    a 10 px landing glint and a high tick.
  - **ER Blue embers rise**: six pale blue embers drift ~10 px up just above the bar and fade over ~1.2 s; a soft swell.
- Critic fixes: CR's notes too quiet; BM read as the thud's leftover (now a bold blue stamp); SP late, too high over the
  buttons, too quiet; ER rose over the action buttons for 2 s and flickered like stars (now low, steady, short).
  Critic favourite: CR, but it shares Snap ripple's front → marker run (cohesive for rested; maybe an echo). Checks ok.
- The user: "The animations are crashing." No script errors in any option × moment (sound on or off), but the rested
  tint's colour cache grew without limit (every new rgba string with a changing alpha is cached; ~600 a second on the
  10% page, 57,000 after a few minutes), which can kill a phone tab. Capped at 4,000 (cleared when full) on
  xp-rested-tenth, xp-rested-quests and xp-rested. Real-time check after: ~100 fps, clock advancing, no errors.
- The user: "The animations freeze before they finish" / "Still freeze" (no red error box). Not reproducible on the
  desktop browser. Done on xp-rested-tenth: the frame loop survives an error (and shows it in a red box); the tint is
  cached by colour, not by alpha (parsed once per colour; desktop 100 → 166 fps); a readout top-right shows the clock
  and fps, to tell a stopped clock from a slow phone. Waiting on the user's readout when it freezes.
- Cause found from the user's phone screenshot (clock running at 60 fps, blue drops standing still): the touches ran
  on the crossing's own clock (tk.t), which stops when the lock's curtain is done (~1.2 s after the hit), so every touch
  that outlasts the curtain froze on its last frame. The touches now keep their own clock (continues after the lock is
  done). The checks had stepped the page but only looked for errors, not for motion: a still taken after the lock ends
  looks the same frozen or not. Debug readout removed; the red error box stays.
- The user: "Ok there we go. I like embers rise but it only happens in a small spot instead of an after effect of the
  chains [the curtain]." ER now rises along the whole curtain: one ember every ~20 px from the mark back to the bar's
  start, each starting as the spark wall passes its spot (the curtain's .5 s ripple), drifting ~10 px up and fading.
- **LOCK (2026-12-13): 10% crossings on a rested bar = Blue embers rise** (xp-rested-tenth.html, Final "Rested 10%").
  The 1e lock unchanged in the rested blue; along the whole curtain (mark → bar start), one pale blue ember every
  ~20 px lifts as the spark wall passes its spot (.15 s + the .5 s ripple), drifts 7-11 px up (×1.35) with a slight
  sway, steady (no flicker), fades over 1.1-1.4 s; glow 8 px blue + 3 px white core. Sound: a soft low swell
  (220 + 330 Hz, .4 s rise).
- **Discovery on a rested bar, round 1** (2026-12-13, page xp-rested-discover.html, a copy of xp-discover.html with
  the 1f lock D Breath + sound Round 2, in the rested blue; the stretch keeps its length, the marker moves on). Picked
  to build from a checkbox pitch: **1 Breath carries on** (a second soft wave from the front through the stretch to the
  marker, ~.5 s, fades; one low 349 Hz note) and **2 Blue mist settles** (a thin haze rises ~11 px above the fill from
  .25 s, soft at both ends, drifting bumps, hangs, settles into the bar; 262/392 Hz swell). Not picked: embers along the
  fill, fill glints. Critic: BC travels front → marker like the quests' Snap ripple (flag it to the user); its stretch
  was nearly white and read as XP gained → capped at .14-.4; its rising note pair → one low note. Mist: hard edges →
  soft ends + bumps; capped below the buttons; starts after the lock's brightening. Loops (3 × 5 moments × flip × dt)
  pass.
- **LOCK (2026-12-13): discovery on a rested bar = Blue mist settles** (xp-rested-discover.html, Final "Rested
  discovery"). The 1f lock (D Breath + Round 2 sound) unchanged in blue; from .25 s a thin blue haze rises up to
  8·BIG px above the fill (front back to the bar start, the breath's .35 s spread), soft ends (15 px left, 26 px at the
  front), two slow drifting alpha bumps (±25%), hangs to .7 s, settles 0.8 s back into the bar with a ≤.25 in-bar lift,
  gone by ~1.85 s. Sound: 262 Hz swell (.3 s rise, 1.1 s) + a quiet 392 Hz. Next: the bar's end (1h) on a rested bar
  (optional: "may not even add extra").
- **The bar's end on a rested bar, round 1** (2026-12-14, page xp-rested-levelend.html, a copy of xp-levelend.html: the
  1h lock in turns, fill in blue; rested carries over, RP = .4 of a level, the stretch back on the fresh bar). Pitched
  four, the user ticked all: **1 Rested pours back** (the stretch rises from the bar's bottom like a liquid level, .7 s,
  the marker's stem flashes with a knock), **2 Marker lands** (knocked loose at the bar's end, a fixed .7 s arc tilting
  ±25°, lands with a knock + one 4·BIG bounce), **3 Blue quench** (from boom + .6 s, the stepped columns cool blue from
  the centre out with wisps up to 9·BIG, gone before the fresh bar fills; a low triangle chime), **4 Second wave** (three
  narrow blue columns pop inside the stretch: front, middle, marker; .6 s; a 120 Hz thud). Critic fixes applied: PB's
  travelling head echoed the quests' Snap ripple → rising level; ML flight fixed-speed (was stretching with the reset
  delay), 3 half-turn spin read as a coin flip → tilt; BQ drew over the empty bar → ends before the fill; SW columns
  stood over the empty part → inside the stretch, smaller, higher thud. Loops (5 × kill/quest × 3 build-ups, flip, dt)
  pass. View mode switched to pc (2026-12-14).
- **LOCK (2026-12-14): the bar's end on a rested bar = Marker lands** (xp-rested-levelend.html, Final "Rested bar's
  end"). The 1h lock in turns, unchanged, fill in blue; the marker sits at the bar's end through the finale, then (from
  fresh-bar fill + .45 − .7 s) a fixed .7 s arc 60·BIG high, 1.35× size with a blue glow, tilting up to ±25°, lands on
  its new spot (leftover + rested pool) with a knock (150 Hz, .05) and one 4·BIG bounce (.3 s, a 175 Hz knock at .018);
  its stem and a white glint appear as it lands, the rested stretch grows in over .35 s. **1d Rested: every locked
  moment on a rested bar is done** (quests Snap ripple, 10% Blue embers rise, discovery Blue mist settles, bar's end
  Marker lands). Next: the 1g sound pass; circle back to the 1h sound round.

### 1g kickoff: sound rounds first (2026-12-14)
- The user: "we haven't done any sound rounds for a while ... we need to do sound rounds for everything that we haven't
  done yet". So 1g starts with a sound round for every locked moment that never had one, then levels them all.
- Had a sound round: 1a kill (Absorb), 1b quests (Whum build), 1e 10% (Ember), 1f discovery (Round 2).
- Still to do, in this order: **1h the three finales** (framing from 2026-12-13: each its own; Forge & anvil, Fanfare
  swell, War drums vs today's), then the **1d rested sounds** one moment at a time: the rested kill (C Drawn from the
  stretch), runs out (U Ghost lifts off), the bar turns blue (BB Breath of blue), the rested area (Combined), quests
  (Snap ripple), 10% (Blue embers rise), discovery (Blue mist settles), the bar's end (Marker lands). Then the levelling
  pass (every XP sound against the kill, repeats stepping down).
- **1h sound round 1** (page `docs/mockups/xp-levelend-snd.html`, a copy of xp-levelend.html; Deciding now: Finale ×
  Sound, Hear it alone). A = today's sound per finale, unchanged; B Forge & anvil, C Fanfare swell, D War drums written
  per finale (9 new; `SET1H`), the scene muted and the picked set played (`snd1h`). Levelled offline (`level1h`):
  builds to Forge A's build, payoffs to the same finale's A. Found: **today's Fuse and Boil builds are near silent**
  (high 600-1175 Hz ticks: loudest 50 ms RMS 0.005 / 0.008 against Forge's 0.067).
  Critic fixes before showing: Final blow sets now hit its beats (jolts P+.1/.22, both ends P+.3); the payoff level is
  capped so it never peaks above A's; buttons wait for the levelling; FD B's payoff no longer copies FB B (a dead iron
  crash + scrap knocks, half the taps); FD C a held pedal that thickens + a stab echoing twice (no climb, no held
  chord); FD D ends on one enormous drum + a rolling low rumble (no patter); BR B shorter bowl tails; BR C pops get a
  knock and circle one chord; BR D boil thinned to 16; new sets use their own low body (no shared hitBody + 44-48 Hz).
  Silent loop (3 finales × 4 sets): no errors. Open for the user: builds of Fuse/Boil B-D are ~10× louder than today's.
- **Round 1 verdict** (2026-12-14): "Don't really like any of these and they seem pretty off when compared to other
  sounds in our addon." Wants 2-4 options per finale; the themes differ so the sounds can't match, "but they should at
  least be not super far off". Framing (checkboxes): borrow the palette from **Whum build, Ember, Absorb** (+ Breath,
  which had its own sound round); options differ by **build shape** and **payoff shape** (not foley accents); today's
  not kept as an option (still the loudness reference).
- **1h sound round 2** (same page): three per finale, all from those four sounds (helpers fWhum, fKnock = Ember's hit,
  fBoom = the Whum snap, fAbsorb, fChord, fBreath, fDrops = Ember's landings, fThick = a hum that thickens).
  Forge: 1 knocks + rebounds + drops, 2 Whum + one deep hit + Breath tail, 3 hum thickens + chord bloom.
  Fuse: 1 Whum + two blips at the ends + blast + drops, 2 spitting knocks + F chord bloom + Breath, 3 hum thickens +
  deep blast with a low roll. Boil: 1 Absorb blips boil + drop-note pops + Breath, 2 Whum + chord + blip pops on the
  chord, 3 hum thickens + soft Breath-note pops. Silent loop clean.
  Critic fixes: FB2 knocks (Absorb on the last blow only) + ends pair; FB3 jolts + ends and a D chord that swells in
  (was a struck G chord like FB1); FD1 blips 70 ms apart; FD2 its own steps (minor pentatonic on 87 Hz), 6 spits; FD3
  a knock run in from both ends (was FD1's blips); BR2 soft blips in the build; BR3 pops stack into a held G chord (was
  BR1's shape). Levelling: the peak cap is measured above 150 Hz (the low thud no longer turns down the notes).
  Buttons show each option's name. Lesson: reload after silent checks (the user got a muted page once).
- **Round 2 verdict** (2026-12-14): "I don't like the Whums or the Hums. None of them are really 'charging' rather
  than getting impacts, pops, etc. I want fuse to sound more like a sizzle/crackle than pops/knocks." Checkboxes:
  charging = **speeding pulse, stepping pitch, stacking layers** ("not really sure what direction"); fuse = **sparkler
  crackle, hiss + spits, crackle into blast**.
- **1h sound round 3** (same page): builds charge, one way per option, no whum or hum; payoffs kept from round 2.
  Forge: 1 Stepping blows (knock + a note a step higher each blow), 2 Speeding taps (knocks between the blows speeding
  into a rattle), 3 Stacking rings (each blow a note that keeps ringing, a G chord piling up, cut at the held beat).
  Fuse: 1 Sparkler crackle (12 → 160 crackles/s + a speeding low pulse), 2 Hiss + spits (a band-passed sizzle
  thickening, a spit + a step-up note on each rumble), 3 Crackle stacks (crackle thickening + an A minor chord piling
  up). Boil: 1 Speeding blips (Absorb blips into a rattle), 2 Stepping bubbles (blip clusters a step higher each
  rumble), 3 Stacking bubbles (held notes piling + blips). Build gain capped at 2.2 (crackles measure quiet, sound loud).
  Critic fixes (round 3): a second `gtone` (round 2's glide helper) had overwritten the page's own, breaking the older
  sounds: renamed `fGlide`. Forge 1 the knock steps with the note (the note leads, .6 s ring); Forge 2 taps are a tick +
  crunch only (the 131 Hz bodies piled into a hum); Forge 3 re-strikes the growing stack each blow (a held chord was a
  hum again); Fuse 1 pulse moved to 247 Hz (phones); Fuse 2 the hiss is a fine quiet crackle (a smooth noise band is an
  air sound); Fuse 3 the stack starts at 220 Hz; Boil 3 blips on the rumbles only (was Boil 1's speeding blips).
- **Round 3 verdict** (2026-12-14): "Not really feeling the impacts for forge and the fuse isn't really landing, I'll
  explain why later, let's focus one at a time." Boil first ("closest for me"): **likes Boil 1 (speeding blips), not its
  impact**; fresh payoff ideas on Boil 1 as the base. Ticked all four pitched: Bloop release, Cork pop, Pressure burst,
  Pops resolve.
- **1h sound round 4 (Boil only)**: build = Boil 1 (`brBuild`); payoffs 1 Bloop release (a big deep bloop rising in
  pitch + a splash; bubbles = small bloops, higher for smaller ones), 2 Cork pop (a hollow cork pop like AlchCork + a
  low thunk; pops on G chord tones, the last held), 3 Pressure burst (a low punch, a soft crack, a short low rumble;
  pops as kalimba-like tines running a tune), 4 Pops resolve (a light wet pop + knock; pops in a C D Em D progression,
  the last bubble the big G resolve). Forge and Fuse wait at round 3.
  Critic fixes (round 4): Bloop's release a solid Ember knock + a short bloop (.05 s, ×1.4; the long glide was a cartoon
  "bwoop" on a 55 Hz phones can't play); Pressure burst + an Ember knock, its tune ends home on D; Pops resolve a
  solid knock at the flash (was too light), plain soft pops (no bloops, Bloop's own sound). Not done: making the last
  bubble the biggest (would change the locked visuals).
- **Round 4 verdict** (2026-12-14): "That wasn't really what I was getting at. I was expecting 3 completely new sound
  designs based on 1. And the part you changed was not what I was talking about: I was talking about the several
  impact sounds while it is bubbling, not the payoff." (= the knocks on the 7 rumbles in the build). Lesson: "base on
  X" = whole new designs inspired by X, not one part swapped; ask which part before rebuilding. A single-part pitch
  was refused: "pitch complete sound designs, not just replacing the one part". Picked from four whole designs:
  **Simmer to roll, Fizz, Lava pot** (not Kettle).
- **1h sound round 5 (Boil only)**: 1 = round 3's Boil 1 unchanged; 2 Simmer to roll (a new bubble stream joins on each
  rumble, higher and quicker, no knocks; a deep glug; pops climb a held G chord), 3 Fizz (tiny warm bubbles into a fizz,
  a deeper bubble burst per rumble; a cork-like pop; pops run up a G arpeggio), 4 Lava pot (big low bloops speeding, a
  heavy gloop per rumble; a gloop burst; low plops stepping down + a low G chord).
  Critic fixes (round 5): Simmer each new stream announced by one lower, full bubble (the rumble shakes had no sound),
  paired pops an octave apart (same-pitch pairs could cancel), pop chirps capped at 600 Hz; Fizz the fizz ×0.7 lower,
  the cork glide .03 s (was a cartoon drop), pops pitched by bubble size + one F chord after the last (was Simmer's
  climb); Lava no knocks on the rumbles (a bigger, longer gloop instead: those were the disliked impacts), an octave on
  the build bloops for phones.
- **Round 5 verdict** (2026-12-14): Boil is between **Simmer to roll and Fizz**, "definitely going to lock one of
  those"; decide after the other two finales are done. Next: Forge or Fuse (both still at round 3; the user: "not really
  feeling the impacts for forge and the fuse isn't really landing, I'll explain why later").
- **Forge, round 6** (2026-12-14). Diagnosis of round 3 Forge (checkboxes): **build-up wrong, doesn't match the visual,
  after the hit wrong** (the impact itself not ticked); the user: "also want to keep the sound of the sparks resting
  after the finale explosion ... bring the original sound for forge back for comparison". Picked from four whole
  designs: **Sparks thrown, Heat crackle, Springing bar** (not Glowing hotter). Page: 1 Original (fbOrig), 2 Sparks
  thrown (each blow a knock + a spray of the original's spark ticks, more each blow; huge spray on the strike), 3 Heat
  crackle (warm low ember crackle growing between the blows, dying down after), 4 Springing bar (a knock + a low twang
  beating at 6 Hz like the bar's flex, tighter each blow; a deep twang on the strike). All: strike, jolts P+.1/.22, end
  slams P+.3, then the original's spark rest (`sparkRest`, at the original's own level).
  Critic fixes (round 6): after the strike the jolts are felt as low bumps (body only) and one slam for the ends (was
  five knocks in .31 s, a string of impacts); build knocks step up a scale (Sparks, Crackle); Sparks capped (2-6 a blow,
  11 on the strike); Crackle ≤40/s in a 500-800 Hz band (was a hiss, like Fuse); Springing bar steps through the scale
  (was chromatic, sour), the strike's twang .5 s (1.2 s read as a hum).
- **Round 6 verdict** (2026-12-14): "sparks and heat sound pretty much the same but I'm not really feeling any of these
  options. Maybe we lean back towards the metal strikes? ... maybe 1 design that's springy." Picked: **Hot iron,
  Ringing anvil, Springy steel** (not Ring + chord).
- **Forge, round 7**: 1 Original; 2 Hot iron (a dull damped metal tonk each blow, heavier and a touch lower; the strike
  the heaviest tonk + a short clang); 3 Ringing anvil (the same anvil ring each blow, louder, rings overlapping; one big
  ring hanging over the tail); 4 Springy steel (a ruler-flick thwang: a 40 ms dip springing back, a fast wobble dying,
  tighter up the scale each blow; a deep thwang on the strike). All end with one slam at the ends + the spark rest.
  Critic fixes (round 7): Hot iron steps a touch up (falling pitch worked against the charge); the anvil's beating layer cut to .2 s (2 Hz beats made a slow wah hum); Springy steel gets the second jolt's bump.
- **Round 7 verdict** (2026-12-14): "Hot iron is the direction but I want a calmer and/or more satisfying sound on the
  strikes." Round 8 (Hot iron variants): 1 Hot iron as it was; 2 Rounder (no click, a soft 8 ms attack, a soft octave
  instead of the metal partial, a longer warm body, gentle growth; a warm fifth under the strike instead of the clang);
  3 Weighted (a deep body + the tonk + a short low crunch + a muted settle; a longer settle on the strike); 4 Muffled
  thunk (hammer into soft hot iron: short, low, round, almost no metal; a little metal only on the strike).
  Critic fixes (round 8): Rounder gets a short soft knock (it had no transient: boops), its 65 Hz hum → 131 Hz; Weighted's body moved up to 110-130 Hz + an octave, no metal partial (the sub was its loudest layer: not calmer, and quiet on phones); Muffled thunk raised to 160 Hz with a stronger octave (phones); the jolt bumps get an octave; the second jolt added where missing.
- **Round 8 verdict** (2026-12-14): "Maybe a little more reward-like/different, I'm not really sure how to describe".
  Checkboxes: base **Muffled thunk**; reward = **chord on the strike + shimmer after**; "a bell would be too grating".
  Round 9: 1 Muffled thunk, 2 + a warm G chord blooming from the strike (bottom first, soft attacks), 3 + a soft shimmer
  after (22 gentle G-scale notes 392-784 Hz thinning out), 4 both. 2-4 use option 1's levelling (same thunk).
  Critic fixes (round 9): the chord's top B starts at P+.3 (clashed with the strike's 474 Hz partial); the shimmer's attack 35 ms, top note 659, level .004 (a 12 ms attack on random notes read as a music box, sat over the spark ticks).
- **Round 9 verdict** (2026-12-14): "I like the shimmer, keep that, but the part I am iffy on is the impacts, not the
  finale." The end is fixed: the thunk strike + shimmer + spark rest. Round 10 (the 7 blows only; all four ticked):
  1 round 9's thunk blows; 2 Thunk + notes (a warm note per blow up G A B D E G A); 3 Thunk + sparks (2-3 spark ticks
  per blow); 4 Muted clink (a short damped clink around 330 Hz, no ring); 5 Deep thump (110 + 220 Hz round thump +
  a low crunch, heavier each blow).
  Critic fixes (round 10): sparks per blow 2.5x louder (were lost under the levelled thunk); the clink steps on G-scale notes from 294 Hz (0.4-semitone steps were out of key with the shimmer); the thump's tail .14 s (ran together into a hum) with stronger 220 + a 330 Hz layer for phones.
- **Forge → Final blow sound LOCKED** (2026-12-14, round 10): **Thunk + notes, no shimmer**: each blow a soft muffled
  thunk (fThunk 160 Hz, up .4 semitone a blow) carrying a warm note up G A B D E G A (196-440 Hz, 15 ms attack, .5 s);
  the strike a big soft thunk (131) + a short low clang (196, 474), jolt bumps (98/196, 110), a soft slam at the ends
  (thunk 131), then the original's spark rest (16 ticks 600-1000 Hz from P+.5). Page xp-levelend-snd.html, FB option 1.
- **Fuse, round 4** (2026-12-14). What's off: **the crackle** (only). Picked all four whole designs: 1 Sputter + notes
  (sparse low pops, a brighter pop + a note up E minor on each rumble); 2 Ticking timer (soft wooden ticks speeding up,
  a heavier tock per rumble, a faint low sputter); 3 Firecracker string (bursts of 2-5 snaps on the rumbles, quiet
  between); 4 Ember sparks (no crackle: a soft low glow stepping up per rumble + a few spark flicks). All share round
  3's Sparkler payoff (two blips as the ends crack, the big blast, soft drops).
  Critic fixes (round 4 Fuse): sputter pops louder with a 280-380 Hz layer (phones); the timer's tick 330 Hz (440 tinky) and tock 262 + 131 Hz; quiet snaps between the firecracker bursts; Ember sparks' held glow notes (a hum) → short soft glow notes per rumble + one between; builds raised to ~0.75-1.0 of the Forge build (short pops measure lower than they sound).
- **Fuse round 4 verdict** (2026-12-14): "don't really like any of these. I was expecting more of a 'grind' sound
  similar to other designs we've had for XP." Ticked: the quests' Trrring, a grinding-wheel scrape, Ember's crunch.
  Round 5: 1 Trrring fuse (Trrring ticks 480 tri + 240 sine speeding .14 → .026 s, climbing the scale; a knock per
  rumble); 2 Grinding wheel (rough grains 40 → 140/s, a step up a G scale per rumble, a scrape burst on each); 3 Ember
  crunch (small Ember knocks rolling faster, a fifth joins halfway, a bigger knock per rumble). Same blast (fdBlast).
  Critic fixes (round 5 Fuse): the Trrring an octave lower (360/180 Hz; the top steps went tinky); the grind's grains ±14% pitch with twice the low noise (one pitch buzzed like a hum); the running Ember knocks short (.07 s; .3 s knocks piled into a drone).
- **Fuse → Detonation sound LOCKED** (2026-12-14, round 5): **Ember crunch**: short Ember knocks (220 tri + 110 sine,
  .07 s + a 450 Hz crunch) rolling along the fuse, gaps .13 → .035 s, a short fifth (165) joins halfway, a bigger Ember
  knock on each rumble stepping up (110 × 0,2,4,5,7,9,12 semitones); held beat; payoff fdBlast (two Absorb blips as the
  ends crack, fBoom + low knock + a 400 Hz roll where the fronts meet, Ember's soft drops). Page FD option 1.
  Boil page now shows only Simmer to roll and Fizz for the last pick.
- **Boil → Bubbles rise sound LOCKED** (2026-12-14): **Simmer to roll** (a stream of bubbles joins per rumble, each
  announced by a bigger lower bubble; held beat; a deep glug as it lets go; the 13 pops climb a G chord that holds).
  Page BR option 2. **1h sound round done**: Forge = Thunk + notes (no shimmer), Fuse = Ember crunch, Boil = Simmer to roll.
- **The user's note for the build (2026-12-14):** "we should consider maybe toning/scaling down the sounds; I want to
  test with an actual level-up because I don't want to take away from the actual level-up moment in game. Maybe we'll
  scrap the finale bar moment and just have normal roll-over." So: build 1h so the finale's sounds (and the finale
  itself) can be scaled down or switched off for a plain rollover, and decide after an in-game test next to the game's
  own ding and level-up text.

### 1g rested sound rounds (2026-12-14)
- **Rested kill, round 1** (page `docs/mockups/xp-rested-snd.html`, Final tab, "Rested kill sound" row; a copy of
  xp-rested.html with the C mote landings hooked: lift .36 s, land i of n, arrive). Ticked all four: 1 Today (pourSnd +
  arriveSnd); 2 Absorb echoes (a softer Absorb blip per mote, G A B up, the last fuller); 3 Second contact (no notes:
  one soft muffled hit as the last mote strikes); 4 Drops in water (a soft rising bloop per mote, E D C down, a low
  splash under the last); 5 Warm arpeggio (a soft low G on the lift, D G B as they land: a tiny chord).
  Critic fixes: snote ignores VG, so the new sets now step down on repeats (sn wrapper); echoes 1.5x and drops ~2x louder (were far under today's); drops' rise narrowed to f*.92 (three wide bloops read cartoonish); Second contact's pitch varies per kill (147-220); the arpeggio short (.25 s) and its chord turns each kill (G, C, D, Em).
- **Rested kill round 1 verdict** (2026-12-14): "I like 2 and 5 but it gets a little annoying when grinding, which was
  the biggest point for kill XP gains." Ticked: Fold on repeats, One note per kill, Darker when grinding (not Tune
  across kills). Round 2 (default moment Grinding): 1 Echoes and 2 Arpeggio as round 1; 3 Fold (full arpeggio on a
  single kill, then 3 notes, 1 note, then nothing until a 6 s pause); 4 One note per kill (only the last mote, an
  Absorb-like blip on a turning chord note); 5 Darker (echoes quieter x.72, 2 semitones lower and duller each kill in
  a row, back after 6 s).
  Critic fixes (round 2): One note's chord note random, never the same twice (a fixed cycle became a 4-note earworm); Darker drops only 3 semitones once (a whole step a kill sounded sad and went silent on phones), the rest is filter + volume (x.8).
- **Rested kill round 2 verdict** (2026-12-14): **Darker when grinding** is the sound. But "the several hits back to the
  bar make it feel like a multiple-kill moment ... maybe the animation should be changed"; "maybe the kill moment
  itself gets some more effects/glow". Round 3 (visual, same page, "Rested hit" row): one star for the whole gain, the
  hit grows when rested; sound = Absorb + one Darker blip on the hit. K1 Blue bloom (a wide soft blue glow seeping
  into the stretch), K2 Halo + sparks (blue rings + 10 blue-tipped sparks), K3 Stretch flares (the stretch flashes, a
  band runs front → marker), K4 Heavier star (bigger star with a blue tail, a heavier blue-white flash, more sparks,
  more shake), K5 Marker pulse (the marker glows and rings at the same instant; the user's own idea).
  Critic fixes (round 3): each option's sound fits it (K4 a lower fuller hit, K5 a soft note from the marker); K1 linger .45 s; K2 one 22 px ring, 6 sparks (36 px clipped the buttons); K3 a gradient (no solid fill), the band .25 s and brighter, a glint on the marker; K4's tail shallower and shorter (clutter); K5's ring max 12 px.
- **Rested kill LOCKED** (2026-12-14, round 3): **K3 Stretch flares** + the Darker-when-grinding sound. One star for
  the whole doubled gain (the 1a lock); on the hit the rested stretch (front → marker) flashes as a gradient (bright at
  the front, .14 s), a bright band (30 px) runs along it to the marker in .25 s (eased) and ends in a small glint on the
  marker; no motes. Sound: the kill's Absorb + one Darker blip on the hit (rkBlipD at semi(4), 1.5, full; each kill in
  a row x.8 quieter, filter x.75, -3 semitones from the 2nd; back after a 6 s pause). Replaces C Drawn from the stretch
  (its three motes read as three kills). Page xp-rested-snd.html (restHit, rkHitSnd).
- **Rested runs out, sound round 1** (2026-12-14; same page, Final, "Runs out sound" row, moment The last rested kill):
  1 Today (ghostSnd: hitBody .55 + low G, low C at .32); 2 Pop-off + fade (a soft low Absorb-family pop, then G and D
  stepping down as it lifts, quiet as purple settles); 3 Lift and land (a soft D easing up a step as it rises; a soft
  knock + warm low G as the purple edge lands at .32). Ticked: keep Today, Pop-off + fade, Lift and land. Fix found:
  the K rested hits never set st.bonus, so the run-out never started after them (now set on the hit).
  Critic fixes: Pop-off's pop low and round (no rising blip: it sounded like a second kill hit), its notes rise D → G (a drop read sad), both louder; Lift and land's lift two separate notes D, E (the glide was siren-like), louder.
- **Runs out round 1 verdict** (2026-12-14): "I kind of like them but they seem too 'upbeat' for something that is a
  loss of power / loss of a bonus." Ticked all four: round 2 = 1 Pop-off, 2 Lift and land (round 1); 3 Glow going out
  (lift/land, the notes darken as they ring: a closing filter, a dull low G on the landing); 4 One step down (pop, then
  one warm fifth drop G → C); 5 Minor color (lift/land in E minor); 6 Unplugged (no notes: a muffled low thunk, a duller
  settle).
  Critic fixes (round 2): Glow's lift notes sawtooth (a closing filter barely changes a triangle) and falling E → D; One step down's C lands with the purple edge (.32); Minor's lift falls E → B and its chord an octave up in triangles (phones); Unplugged gets a 392/330 Hz lowpassed triangle body (was near silent on phones).
- **Runs out round 2 verdict** (2026-12-14): none; "of the 6 I still prefer 1 and 2, so maybe brand new ideas or keep
  one of those 2". Round 3 (new mechanisms; Pop-off + fade and Lift and land kept): 3 Winding down (four soft ticks on
  one pitch slowing and stopping, a soft knock as purple lands); 4 Pulled away (a low D swells in and is cut off as
  the ghost is gone, a quiet settle); 5 Echoes away (the pop and three quieter, duller echoes, no notes).
  Critic fixes (round 3): Winding down's ticks near-flat in volume (the slowing carries it, not fading like Echoes) at 0/.05/.11/.20, knock at .34; Pulled away's octave louder (phones); Echoes away x.7 per echo with a stronger 240 Hz part (the last echoes were inaudible).
- **Rested runs out sound LOCKED** (2026-12-14, round 3): **Echoes away**: the soft low pop as the ghost pops off
  (sn 120 Hz lp 1600 + noise 450 + 240 Hz triangle), then three echoes at .12/.23/.33 s, each x.7 quieter with the
  lowpass x.6 duller; no notes. Page xp-rested-snd.html (RXSET.echo), with U Ghost lifts off.
- **Bar turns blue, sound round 1** (2026-12-14; Final tab, "Turns blue sound" row, moment The bar turns blue). The
  user: "I really like bar turns blue and entering an inn already" (today's sounds kept as option 1). Ticked: 2 Echoes
  in (the runs-out lock mirrored: dull echoes nearing into a warm pop + G as the marker appears), 3 Glow coming on (a
  G chord swelling in dull and brightening, a filter opening; a round note on the marker), 4 Breath in, breath out
  (D then G rising, a gentle knock + G on the marker, a lower chord breathing back).
- **New design need (the user, 2026-12-14):** "we may need a 'Bar turns blue + entering an inn' animation to combine
  both of them for the case you walk into an inn and it turns blue at the same time, which is always the case if you
  are not rested." To design after the rested sound rounds (or when the user picks it): one scene for entering an
  inn with no rested (Breath of blue + the rested-area entrance together).
  Critic fixes: each option its own ending (they all closed on the same low chord): Echoes in ends with two faint echoes, Glow with the chord coming back dull (a closing filter), Breath keeps the lower chord; Echoes' pops 220/440 Hz, lowpass >= 900, evenly spaced (were near silent on phones); Glow in triangles opening only to 1200 Hz (sawtooth was buzzy); Breath's D and G overlap (two plucks before), its knock at 330 Hz.
- **Bar turns blue sound LOCKED** (2026-12-14): **today's** (blueSnd: a soft swelling chord as the breath runs, a high
  note as the marker fades in, a lower chord as it breathes back). The user: "Still like 1 the best." The three new
  options were built as ticked; they were not redesigned around the user's note that they already like today's
  turns-blue and entering-an-inn sounds (asked 2026-12-14, answered honestly).
- **Rested area, sound round 1** (2026-12-14; Final tab, "Rested area sound" row; Moment: Entering an inn / While
  resting / Leaving). Ticked: 2 Tonal breath (a G chord swelling in like an inhale + the two soft heartbeats; one very
  soft swelled note per 7 s breath while resting, G / D alternating; the chord sinking out note by note on leaving);
  3 Welcome and farewell (entering D G B rising + the heartbeats; silent resting; leaving D G an octave lower).
  1 = today's (the user likes the entering sound).
  Critic fixes: Tonal breath's resting note skips the first cycle and leaving (it stacked on the entering/leaving sounds), steps down x.7 a cycle and stops after the 4th (fatigue), G/D at 196/294 (147 Hz is lost on laptops); its entering notes swell in one after another (was too close to today's chord); Welcome's notes overlap (.15 s) with a soft sine top (it sounded like a notification ding-ding-ding).
- **Rested area round 1 verdict** (2026-12-14): "between 1 and 2" (today's, Tonal breath); open. Proposed: decide
  inside the combined "turns blue + entering an inn" scene, where the entering sound plays with the locked turns-blue
  sound. (The user asked what happened to the turns-blue round: it was locked as today's on "Still like 1 the best".)
- **Walking into an inn with no rested, round 1** (2026-12-14; page xp-rested-snd.html, Final tab, rows "Inn scene" +
  "Entering sound", Moment "Entering, not rested"). One scene for the always-together case: the bar turns blue (Breath
  of blue) and the rested area (Combined) starts, then the resting cycle. The entering sound is a switch (today's or
  Tonal breath): the user is between the two and decides them here. Ticked: 1 In sequence (Breath of blue, then
  instead of breathing back the frame lights from the new marker with the two heartbeats), 2 One breath (one crest
  turns the fill blue and lights the frame behind it, the frame closes around the marker with the heartbeats), 3 Marker
  leads (the marker first with the turns-blue note, the blue spreads back from it while the frame runs out to both
  ends; heartbeats on arrival). Frame First (the frame lights, its glow sinks into the fill) not ticked.
  Critic fixes: In sequence's entering chord uses another voicing (it repeated the turns-blue chord's notes); One breath's frame lines brighter while the crest runs; Marker leads' first heartbeat stronger. Not taken: the marker swelling on its beats (the user asked for the glow only, 2026-12-13).
- **Inn scene round 1 verdict:** "between 2 and 3"; asked what would settle it, the user ticked **Merge them**. Round 2:
  option 4 **Marker, then one breath** (the marker first with the turns-blue note and a glow, 0-.35 s; one crest from
  the start of the bar to the front .35-1.45 s turning the fill blue and lighting the frame behind it; the frame
  closes around by 1.85 s with the two heartbeats at 1.45/1.8 = the entering sound's beats; then the resting cycle).
  Critic (round 2): reads as one scene, both liked parts kept. Its timing note was a misread still time (the crest is at half way at a=.9 s, as planned); the heartbeat as the marker appears is meant (from 3); the blue stretch beside the purple before the crest arrives is kept (the marker's stretch shows first).
- **Inn scene round 3** (2026-12-14). The user: "I liked the original blue bar appears ... instead of combining both
  animations, bar turning blue stays the same but we ensure that the while resting and then the leave resting applies
  here." Option 5 **Turns blue, then resting**: Breath of blue exactly as locked (its own sound, breath-back
  included), then the Combined resting cycle fades in over 1 s (no entering animation); leaving = the locked one.
  The sound switch now only decides resting/leaving: today's (silent resting) or Tonal breath (a note per breath from
  the 2nd cycle, x.7 each, stops after the 4th).
- **Inn scene LOCKED** (2026-12-14): **5 Turns blue, then resting** (the user: "Lock 5 but lets do quick sound round
  for turning blue"). Resting/leaving sound (today's vs Tonal breath) still open; turns-blue sound reopened for a
  quick round 2 (round 1's Echoes in, Glow coming on, Breath in/out lost to today's).
- **Turns-blue sound round 2** (2026-12-14; Final tab, "Turns blue sound" row, heard inside inn scene 5). Ticked:
  2 Water fills (soft bubbles rising G A B D E G with the fill, a deeper gloop on the marker, a low swell back),
  3 Rising run (D G B D climbing with the crest, G on the marker, D as it breathes back), 4 Calm exhale (a very soft
  low tone in, one warm G chord on the marker, its soft echo back). Not ticked: Warm pad + bell.
  Critic fixes: Water's bubbles slow and barely gliding (6% over .15 s, .035 s attack: they were cartoon bloops), its drop and swell at 196/294 (147 is lost on phones); Rising run lands on G+B together, not a jump to high G (a 'done' chime); Calm exhale's start twice as loud with a soft octave, its echo at 196 up.
- **Turns-blue sound LOCKED again as today's** (2026-12-14, round 2: "Keep 1"). Water fills, Rising run, Calm exhale
  stay on the page as reference.
- **Resting sound round 2** (2026-12-14). Asked to pick today's / Tonal breath, the user: "We need to do proper sound
  rounds". Whole designs for entering (already rested) + resting + leaving; ticked Distant bell, Settle in / get up,
  "2 new options". Built (Final tab, "Resting sound" row; a button plays five minutes of resting sounds in 30 s):
  3 Distant bell (a mellow low bell + warm chord in; one far tone ~every 42 s, G/A, stepping down to a floor; two
  rising a fifth out), 4 Settle in, get up (D B G down in, silent, G B D up out), 5 Idle strum (new: a soft low strum
  in; one plucked scale note every ~28 s, quieter, stops after six; a quick strum up out), 6 Door knocks (new: two
  soft knocks + a warm note in; silent; a knock, a low note and a softer closing knock out). 1 Today, 2 Tonal breath
  kept for reference; Welcome and farewell dropped.
  Critic fixes: the bell's resting tone stops after eight (it rang forever) with a slower, softer attack (it sounded like an electric piano); Settle's leaving a held G+D swell (its rising notes matched Idle strum's); Strum's fifth pluck over a G bass, not a rough A over G; Door's knocks softer than its notes and the closing knock lower (it was the same pitch).
- **Resting sound LOCKED: Tonal breath** (2026-12-14, round 2: "I think i still like tonal breath"): entering
  (already rested) the notes of a G chord swelling in one after another + the two soft heartbeats; resting one soft
  swelled note per 7 s breath from the 2nd cycle (G/D 196/294 + soft octave), x.7 each, silent after the 4th;
  leaving the chord sinking out note by note + a faint heartbeat. With the inn scene (5) the entering is the turns-blue
  sound (today's, locked) and Tonal breath's resting part follows. Bell, Settle, Strum, Door stay as reference.
- **Snap ripple sound round 1** (2026-12-14; page xp-rested-quests.html, Final tab "Ripple sound" row; t = 0 the
  snap, ripple .25-.75 s). 1 Today (C5, G5). Ticked: 2 Echo of the snap (the snap's body three times softer and
  duller down the bar, a round knock at the marker), 3 Rested chime pair (G4, then D5 over G4, rounder), 4 Ripple
  ticks (four soft muted ticks climbing G A B D with the ripple, the last warmer). Not ticked: Low sweep note.
  Critic fixes: Echo of the snap quieter (it was ~3x today's and could read as a second snap; the closing knock no louder than the echoes); Rested chime pair swells in like the inn's chords instead of struck notes (it was today's two notes moved down); Ripple ticks spaced to land the last one as the ripple reaches the marker (.75 s).
- **Snap ripple sound LOCKED: today's** (2026-12-14, "1"): two soft notes, C5 (523) at .25 s and G5 (784) at .75 s, through the reverb swell. Echo, chime, ticks stay as reference.
- **Blue embers sound round 1** (2026-12-14; page xp-rested-tenth.html, Final tab "Embers sound" row). All four
  ticked: 2 Glow fading (G + D triangle swell darkening with a closing filter), 3 Rising ember notes (G A B D, very
  soft, the last held), 4 Ember settle (four rounder drops stepping up D E G A), 5 Inn echo (one swelled note
  alternating G / D per crossing, a cousin of Tonal breath). 1 = today's swell. Page fix: a startup line set RQT before
  its declaration (a load error that stopped the page); moved to the end.
  Critic fixes: the Ember chord alternates G B D / F A C per crossing, so every option now fits both: Rising notes G A C D (B clashed with F), Ember settle C D G A with a softer attack (E clashed, and it echoed the Ember's own drops), Inn echo G or C following that crossing's chord, without the random detune (its octave pair beat); Glow fading louder and not closing below 400 Hz (phones); Rising notes louder.
- **Blue embers sound LOCKED: today's** (2026-12-14, "1"): one soft low swell (220 + 330 Hz, .4 s rise). The four others stay as reference.
- **Blue mist sound round 1** (2026-12-14; page xp-rested-discover.html, Final tab "Mist sound" row). Ticked: 2 Mist
  settling (G chord swelling with the haze, an A on top drifting down to G as it settles), 3 Air-free shimmer (G4 / D5
  fading in and out with the haze's bumps, a round low G as it settles). 1 = today's. Same page fix as the 10% page
  (a startup line set RQT before its declaration).
  Critic fixes: no whole-step rubs or near-unisons with the discovery's own 262/392/588 while it rings: Mist settling G + E (not D), its A ends before the G comes in, E louder for phones; Air-free shimmer E4 / G5 (D5 beat against the discovery's 588 at 1 Hz) and louder.
- **Blue mist sound LOCKED: Mist settling** (2026-12-14, "2"): with the haze a G3 (196, .012) + E4 (330, .009) swell
  (.35 s rise, 1.6 / 1.1 s), an A4 (440, .006) on top that ends at ~.8 s, then G4 (392, .007) swelling in at .85 s as
  the mist settles (the chord lands home). Plain sines, no detune.
- **Marker lands sound round 1** (2026-12-14; page xp-rested-levelend.html, Final tab "Landing sound" row). All four
  ticked: 2 Rounder knocks (196 Hz knock + faint G, a softer 220 on the bounce), 3 Arc swell + land (a short C→E swell
  to the arc's top, knock + warm G chord), 4 Inn voice (a soft knock, G B D swelling in one after another), 5 Silent
  arc, one note (one soft G on landing). 1 = today's knocks.
  Critic fixes: Rounder knocks' G louder and shorter (phones); Arc swell is two steady notes (C, E) in the arc's second half instead of a glide over the finale's end, its knock on G (170 rubbed the chord), the chord shorter; Inn voice's knock on G, its notes quicker and shorter (it read like a second fanfare); Silent arc gets a light knock under the note (no contact before) and an audible octave. Bounce left silent in 4 and 5 as pitched.
- **Marker lands sound LOCKED: Inn voice** (2026-12-14, "4"): on landing a soft knock (rknock 196 Hz, .03), then
  G3 B3 D4 (196/247/294, .011 each) swelling in .08 s apart (.12 s rise, .6 s fall); the bounce silent; nothing during
  the arc. **Every rested sound round is done** (kill K3 + Darker; runs out Echoes away; turns blue today's; resting
  Tonal breath; inn scene 5; Snap ripple today's; Blue embers today's; Blue mist Mist settling; Marker lands Inn
  voice). Next: the 1g levelling pass.
- The user (2026-12-14): toning the finale sounds down waits until after implementation, tested in game.

## 1g levelling pass (2026-12-14)
- Framing (checkboxes): ladder **kill-anchored**: kill 0 dB (its game file peaks -3 dB, as built: tools/render-media
  levelXP), pull +1, quest +3 (big +3.5, huge +4), 10% +1, discovery -4, rested touches -3 under their own moment
  (rested kill -3, Snap ripple 0, Blue embers -2, Blue mist -7), runs out -2, inn: turns blue -6, entering / leaving
  -8, resting note -10; Marker lands 0 for now (the finales stay out until the game test). Loudest peaks ~-3 dB.
- Method: every locked sound rendered offline in its own mockup page (an OfflineAudioContext behind a proxy whose clock
  follows the page's S.age, stepping tick(); cached reverbs nulled), measured (loudest 100 ms RMS above 150 Hz = what
  phones play, and the peak), saved as WAV. Page **docs/mockups/xp-levels.html** embeds them (8-bit mu-law), applies
  the ladder at game level, plays a normal / rested / inn session, and lets the ladder numbers be edited.
- Measured in the mockups (100 ms loudness vs the kill): quest +20.9 dB, big +21.1, huge +22.0, 10% +18.5, pull +3.8,
  discovery +4.4, rested kill hit +10.8, runs out +8.1, turns blue +9.3, Snap ripple +5.3, Blue embers +6.5, Blue mist
  +9.7, Marker lands +8.2, entering +7.7, resting note +1.8, leaving +3.1. (The kill is far quieter than everything in
  the mockups; in game it is the -3 dB reference.)
- Open: on the ladder the quests would peak +0.7 / +4.1 / +5.5 dBFS (their low boom). The page offers: limit the
  quests at -3 dB (ladder kept; the tiers end ~+2.5 each), everything down (the kill drops ~8.5 dB from today), or
  quests only as loud as fits (normal -0.7, big -3.6, huge -4.5 vs the kill).
- **Deferred (the user, 2026-12-14): "maybe we decide later after implementation".** Build with the ladder as written;
  the quests' peak handling (limit / as loud as fits / everything down) is picked in game, together with toning the
  finales down. xp-levels.html keeps all three switches for that test.

## XP build (2026-12-14): all of XP now, released as we go
- The user (2026-12-14): "Lets build all xp right now we can do an early start to 1.5.0 and release as we go i want to
  start releasing more often". Order: 1b quests, then 1e 10% + 1f discovery, 1h finales + rollover, 1d rested + the
  flip; each piece is tested in game and can ship on its own.
- **Shared light kit** `XPKit.lua`: the mockups' additive light (lglow, lspark, lstreak, lglint) and particles (lp:
  spark, flash, glint, ember) on XPBar.D (new: `D.mode` "ADD"/"BLEND" per draw, `D.TexRot`, `X.extras` drawn each
  frame after the scenes). `K.Y(rel)` turns the page's "px below the bar's top" into a game y and mirrors it when the
  bar is in the top half of the screen (the flip, for every piece built on the kit). New texture `XPGlint` (two thin
  crossed diamonds; tools/gen_textures.lua).
- **1b quests built** (`XPQuest.lua`), the Final tab's lock: Blast, then implode + Trrring collect, Tick pulses, Notch
  chain; Whum build; big / huge = Chain blasts plain (3 / 6 notches); back to back by timing (feed while the motes are
  out, short repeat within 4 s after a snap). Found by `QUEST_TURNED_IN` (chained after LootFeed.lua's quest money) or
  the "Experience gained" system line, then the XP is claimed like a kill group (XPBar's unclaimed-gain hold went
  0.15 -> 0.3 s so the event can come after the XP). Tests on the XP bar page: Test quest / big / huge / hub.
- Sounds (tools/render-media.html, the page's synth): XQB blast, XQG1-8 gulp swell by length, XQT<key><step> ticks,
  XQS<tier><step-down><key> snaps (the 2nd / 3rd in 20 s at 75 / 60%), XQC0-5 chain bursts; 63 files, 1.2 MB.
  Levelled +3 dB over the kill (from the kill file's own level, 1g ladder); a limiter holds the peaks at -3 dB
  (provisional, the in-game decision; files peak -2 dB after OGG like XPK000).
- Deliberate differences: no screen shake (the game can't); the page's per-hit freeze kept (0.095 s, X.Freeze);
  the fill eases at the bar's rate 22 toward each step instead of jumping; Forever's bar assumed to have 20 segments
  for the notch chain; the motes' blend additive (the kill's star stays as built).
- **1e 10% built** (`XPTenth.lua`): D Spark curtain plain + Ember + the Raised soft line, as the page; starts when the
  fill passes the mark after a kill's star (XPKill registers every mark a kill crosses; quests and discoveries skip it).
  Sounds X10H0/1 (hit + the hum under the rise, G / F alternating), X10L0-7 (the landing drops); +1 dB over the kill.
  Tests: Test 10% (a kill crossing 70%), Test grind 10% (eight kills across 60%).
- **1f discovery built** (`XPDiscover.lua`): D Breath + its round 2 sound (XDS, -4 dB under the kill). Detected from
  ERR_ZONE_EXPLORED_XP on both CHAT_MSG_SYSTEM and UI_INFO_MESSAGE (the /etrace check was skipped: both are listened
  to and deduplicated; worth a look in game). Test discovery on the XP bar page.
- Deliberate differences (1e): glow halos are the Glow texture tinted (the page's radial gradient ran white to purple);
  the rising sparks' streaks are a pale line over a soft purple one (the page's gradient stroke with a shadow).

### Increment 1 tested and released (2026-12-15, 1.5.0)
- In game: "animations look pretty good for what we have so far". Two problems, both fixed and confirmed:
  - several 10% effects at once: on a low-level character one kill crosses two marks. Now one scene per kill, at the
    furthest mark; a kill that ends the level plays none (the level-up is its own moment); the same mark within 3 s once.
  - a stutter on a real level-up: X.D shared one pool per kind, so slots swapped files every frame when many effects
    drew together. Pools are now per kind + file + blend + sublevel (XPBar.lua Pool).
- Released as 1.5.0 (1.4.1 was never released; its two fixes ship in it). XPBarTest.lua moved to deprecated/xpbar-probe/.
  Next: 1h finales, then rested + the flip; the XP section is released once all of it is done.
- Correction (same day): 1.5.0 was published by mistake (the user meant "release each section once it is finished",
  not each increment). Taken down: GitHub release deleted, CurseForge file removed by the user; the v1.5.0 tag stays
  (a repo rule protects tags). XP ships once the whole section is done (finales, rested, the flip), after asking.

### 1h built: the bar's end + rollover (2026-12-15, increment 2; not tested in game yet)
- `XPLevel.lua`. XPBar's Step calls `X.onLevelEnd(level)` when the fill reaches the end; the finale returns a
  controller `{ empty, release }` and runs its scene: the bar holds full through the build (BU 1.5 s, seven rumbles
  FRB), the held beat (HO .35), then at PAY the fill draws empty (`empty`); `release` comes rd later (FB 1.1, FD 1.3,
  BR 1.4) and the new level eases in from the bar's start over 0.5 s (eOut, `st.roll`), as the page's lvReset does.
  Safety: the hold lets go after 12 s whatever happens; Release() and every scene end release it.
- In turns (each level-up the next, `settings.xpFinaleTurn`, kept between sessions) or one fixed, or **Off** (the
  plain rollover the user asked to keep possible: "maybe we'll scrap the finale bar moment"): setting `xpFinale` on
  the XP bar page; tests Test forge / fuse / boil (and Test level plays the setting).
- The heated bar: its own textures on the StatusBar (backing, top half, darker bottom half per 1.5 px slice, 19 notches)
  plus additive glow bands and white-hot cores every other slice on a HIGH frame; made once per bar, recolored per
  frame, re-anchored only when a slice's flex offset changes. Colors = the page's heatCol stops.
- Everything is computed in the page's px (x from the bar's left, y down from its top) and drawn through PX/PY (× S,
  mirrored by the flip through K.Y): flex, chips (gravity 900, landing 3*BIG above the bar with a flash), sprays,
  flashes, rings (lring as line segments), bubbles (Circle + the new XPBubble outline texture).
- The scene's clock is real time, as on the page (lvDrive gets the real dt), so the single sound file stays in step;
  the per-blow and payoff freezes (X.Freeze) slow only the fill and the other moments.
- Bubbles rise: the 13 bubbles are a fixed table (`BUB`, in XPLevel.lua and in the render) so the pops in the sound
  land on the visual pops; the page's travel time is kept and the height is the same share of the game's screen.
- Sounds `XLFB/XLFD/XLBR.ogg`: rendered offline in xp-levelend-snd.html itself (its SET1H play() with the page's own
  levelling gains SG1H: FB1 b 2.2 p 1.48, FD1 b 1.69 p .40, BR2 b 2.2 p .80), one shared gain so the loudest peak is
  -3 dB (FB -4.4, FD -3.7, BR -3.0; means -25 to -30 with the tails). Toning down waits for the in-game test.
- Deliberate differences: no screen shake (the game can't); no page text (the game shows its own level-up text and
  plays its ding); per-frame spawn chances (Fuse's spitting chips) scaled to the frame rate.
- Not yet: the rested bar's end (Marker lands) comes with 1d; the 10% watcher skips level-ending gains (as before).

### Rested research (2026-12-15, api researcher; retail annotations, not verified on Forever)
- GetXPExhaustion() number or nil (treat nil/<=0 as not rested); GetRestState() 1 = rested, 2 = normal; IsResting().
  Events UPDATE_EXHAUSTION, PLAYER_UPDATE_RESTING (no payloads), PLAYER_XP_UPDATE; their order on a rested kill is
  unknown: recompute from UnitXP/UnitXPMax/GetXPExhaustion on either, coalesced per frame.
- The bar: `bar.ExhaustionTick` (Button, the marker pip, `CENTER` at x = (xp + exhaustion)/max * width, y +2; hidden
  under 1% / over 99%, and when the rested end is past the bar's end, then no band and no tick, just the blue fill);
  `bar.ExhaustionLevelFillBar` (the rested band, atlas Fill-Prediction, on the bar frame under the StatusBar).
  The fill turns rested/normal on UPDATE_EXHAUSTION (atlas Fill-Rested vs Fill-Experience).
- Resting is not shown on the XP bar at all (only on the PlayerFrame). The 1.5-level cap isn't exposed.
- Check in game: /dump GetXPExhaustion(), GetRestState(), IsResting(); /etrace a rested kill.
- Review fixes (same day): the heat strip's textures are kept for the session and made ahead of time (40 a frame, 3 s
  after entering the world; moved over if the StatusBar changes), and each slice caches what it shows (heat stepped
  to 1/64, flex offset to a quarter unit, Show/Hide only on change), so a frame touches only changed slices (the first
  version made ~5-10k widget calls a frame, and every texture at the level-up itself); a finale ending hides the strip
  only if it still owns it (two levels in one gain); a cut-short finale stops its sound (StopSound); the level-end hook
  runs in a pcall; a test doesn't use up the next finale's turn.
- Known, left as is: a kill landing during the finale aims its star at the bar's end (the fill is held there); at the
  level cap the game hides the bar, so the last ding gets no finale.

## 1d Rested built (2026-12-16, XPRest.lua; not tested in game)
- **Rested kill** K3 Stretch flares on the big star's hit (XPKill Hit -> R.KillHit), sound XRK<kill volume step><kill in
  a row 0-4> (Darker when grinding; back after 6 s). The marker is the game's `bar.ExhaustionTick` (its centre); when the
  stretch runs past the bar's end there is no tick: the flare runs to the bar's end, no glint.
- **Runs out** U Ghost lifts off once the fill has caught up with the last rested gain (min .1 s, max 2.5 s wait); our
  fill is kept blue (a wipe base) until the ghost pops; sound XRO (Echoes away).
- **Turns blue** BB Breath of blue at the first rested in a rested area (not in the first 5 s after login): our fill
  shows the purple art with the rested art laid over it up to the crest (XPBar X.Hold / X.Wipe, a second fill texture
  sliced by atlas info: check in game that it matches the game's fill, the 1a note says atlas slices looked glossier);
  the game's stretch and marker fade in (the page grows the stretch); sound XRB<chord>.
- **Rested area** Combined (7 s cycle) as an ambient scene (XPBar ignores ambient scenes for handing the fill back):
  entering (already rested) + XRI, the resting notes XRN1-4 then silent, leaving + XRL; at login in an inn it starts
  quietly; after turning blue in an inn it fades in at 2.6 s (inn scene 5). Events PLAYER_UPDATE_RESTING + UPDATE_EXHAUSTION.
- **Touches**: quests Snap ripple at the snap (XRQ), 10% Blue embers at the curtain's hit (XRE), discovery Blue mist (XRD),
  the bar's end Marker lands (the game's pip art flown in a texture of ours, the game's pip faded meanwhile; XRM on
  landing). Only when rested now (R.Has).
- Sounds rendered by tools/render-media.html (renderAll('XR'), 38 files) on the 1g ladder.
- Tests (XP bar page): rested kill, rested grind, runs out, turns blue, resting in an inn, walking into an inn not
  rested, a rested level-up; quests/10%/discovery get their touch with Test colors = Rested.
- Deliberate differences: the game's marker vanishes at once when rested runs out; turning blue fades the stretch in
  instead of growing it; no shake.
- The flip for 1a kills built (2026-12-16): the bar in the top half mirrors the star (it comes from below, 76+10 BIG px
  under the bar), the sparks, rays and rim embers; the rim bands and the in-bar light are symmetric already.
- Review fixes (2026-12-16): the marker scene ends if the finale ends early (or a newer finale takes the pip); the
  resting glow comes back after tests, Alt+Z/vehicles (retry every 5 s while resting) and re-enabling XP effects;
  quiet restarts are silent; entering/leaving sounds at most once in 30 s (walking in and out of a door); the pip flies
  to the bar's end when the game hides its marker (rested past this level). To check in game: SetRotation on the pip
  atlas (tilted in flight: drop the tilt if it shears); the pip art comes from tick.Normal or GetNormalTexture.
- 2026-12-16, the user in game: the finale sounds were barely audible at a real level-up (peaks -3 dB but the body
  -25 to -37 dB RMS, under the game's own ding). Raised in place with ffmpeg: `acompressor=threshold=-40dB:ratio=4:
  attack=10:release=250,volume=24dB,alimiter=limit=0.89:attack=4:release=100:level=false` (libvorbis q5) on the
  page's renders: body now -17 to -23 dB RMS per half second, peaks -1.4 to -2 dB, means -20 to -21. Re-rendering from
  xp-levelend-snd.html needs the same chain after it.
- 2026-12-16, the user: tests clashed with the game's bar (the rested marker stayed at the real spot). In a test the
  game's rested marker, rested band and XP text now hide (they show the real XP), and a test with pretend rested draws
  copies of the marker and band (the game's own art) at its pretend spots; the effects' fades go to the copies
  (XPRest SetRest / Copies, XPBar X.onSimOver). A test on a non-rested look shows no rested at all.
- 2026-12-16, the user: walking into an inn showed nothing (no rested yet: the game gives it slowly, the bar turns
  blue only when the first arrives). Picked: **resting starts at once**: entering a rested area plays the entering
  light + XRI and the breath at once; with no rested yet only the frame and the fill's pulse (no stretch, no marker
  glow); when the first rested arrives the bar turns blue and the full breath takes over. Not at max level.
- 2026-12-16, the user (screenshot): the GLOW looked square, not matching the bar's border (I misread it as the fill:
  the fill was right all along). The saved diag shows the
  game rounds its fill with a MaskTexture on the StatusBar (`UI-HUD-ExperienceBar-Fill-MASK`; the fill's own
  GetNumMaskTextures said 0). Our fill, the wipe fill and the test's band copy now take the same masks (XPBar Masks).
- 2026-12-16, the user: the marker effects played on a marker that doesn't exist (the mockups put it above the bar; the
  game's pip sits on the bar's top edge); keep the look but use the game's own marker. Now every marker moment (the
  kill's glint, turning blue's glow, the resting heartbeat, the level-up landing) is centred on the real pip's spot
  (MarkY: the tick's rect; a test's pretend marker on the same line) and lights the pip itself: TickFlash, an additive
  copy of the pip's art, a little bigger, with the soft glow behind.
- 2026-12-16, in game: the fill looked thin/square, then dark. Tried mapping the game's texcoords into the atlas's place on
  its sheet: WRONG (the test fill turned a flat dark blue; the user: it was right before). Reverted: the game's texcoords
  are used as they are (they were right). The dark fill came with the fill mask (Fill-MASK), which is out too.
- Tests always play the entering sound (the 30 s door limit is for real play).
- 2026-12-16, the user: only sounds that play often step down; inn moments, gaining and losing rested must not be
  lowered. The XRB/XRI/XRL/XRN/XRO files are now each at a -3 dB peak (ffmpeg volume + limiter on the renders; the
  resting notes no longer step down 1-4, still silent after the fourth). The rested kill blip XRK steps 1.5 dB less per
  kill in a row and sits 3 dB higher (it vanished under the kill when grinding).
- 2026-12-16, the user: the glow looked boxy. The resting frame (a box of lines) is now a soft halo above and below
  the bar, fading away from it, tapered at both ends; our in-bar light takes the game's bar mask (Fill-MASK, the
  bar's rounded shape) when that mask spans the whole bar (diag field barMask says which).

### 2b Ascension: framing (2026-12-16)
- Kickoff: design-rounds + design-ideas (the kit has no separate kickoff skill in 0.9.8).
- The user: "I still like the idea of showing your stats go up to what they are now, that's the main focus of this.
  And I'm most likely going to scrap the XP finale animations so it doesn't take away from this." So 2b is the
  every-level moment; 1h finales likely become Off (plain rollover), decided after 2b.
- Carries: **the new level number** and **what you gained** (stats rolling to their new values). Asked what the game
  itself does on a level-up (researcher checking Forever: banner or chat lines, PLAYER_LEVEL_UP payload, UnitStat).
- 2026-12-17, the user in game (screenshots), fixed, not yet seen in game:
  - **Rested art wrong in turning blue / walking into an inn**: the wipe's fill2 sliced the rested atlas by its
    atlas-info (sheet) coords, but texcoords on an atlas texture are relative to the atlas here (the game's own fill
    reads 0..f, 0..1): it showed a thin strip of the art. Now 0..u, 0..1 (also FillTC's fallback when the game's fill is
    empty). The tested game-coords path is unchanged.
  - **Tiny white squares above the bar after a kill**: the rim embers (1-2 px Circle dots) and the 1 px plain ray lines.
    Embers are soft glows now, rays use XPTail (soft across, fading outward). Every D.Dot / D.Glow / K.Glow picks small
    soft art below 16/24 px (XPDotS, XPGlowS 16x16) and never draws under 3 px (D.px = screen px per UI unit).
  - **Pixelated glows**: the XP glow is XPGlow (gaussian, no kink or rim banding) instead of the popups' Glow; the
    resting halo was 4 stepped strips per end: now one HGrad with a smooth taper over XPFadeUp/XPFadeDn.
  - **Square light not bound to the bar**: every "bar" Rect/HGrad draws on XPBand (soft top and bottom). The mask hunt
    is saved to DopamineLootDB.xpBarMask (the fill diag overwrote it before).
  - **Inn breath handoff abrupt** (the stretch filled to the marker at once): turning blue now grows the stretch from
    the front over 0.6 s (a soft light runs out, the game's stretch fades in behind, the marker glows last; a test's copy
    grows with it, bandGrow). The scene is 2.6 s (the breath back starts at 1.6 s).
  - **Quest notches too square**: a lit notch is XPNotch, a soft line tapered at both ends (was a solid rect).
- What the game does (researcher, retail annotations; Forever unverified except as noted): PLAYER_LEVEL_UP fires with
  the level (proven on Forever); retail payload adds health/power/talent/stat deltas (no Spirit); UnitStat works on
  Forever (snapshot 1-5 + UnitHealthMax/UnitPowerMax before, read again just after the ding). Retail shows a "Level X"
  toast (EventToastManagerFrame, server-sent) and one chat line; whether Forever does is to check on one real ding
  (print the PLAYER_LEVEL_UP args; hook EventToastManagerFrame:DisplayToast). The golden light and ding are the server's.
- Pitch (checkboxes): ticked A Ascension (r4), B Bars stretch (the player frame's health/mana bars grow, portrait
  level rolls), C Odometer, D Shockwave read-out, G Forge strike, H Rising tide; not E Pour off the bar, F Stamps in a
  row. Asked for two new ideas, "I don't really want a ledger/journal vibe": picked I Zoom punch, K Shatter (not J Slice
  reveal, L Arc hand-off). **Round 1 builds A, B, D, I**; C, G, H, K wait for round 2.
- The user asked if this covers every 10th level: answered 2c is its own part; picked **together**: each round-1
  option also gets a Level 10 version (grows into the big moment + the unlock: talents 10, riding 40, the top 60).
- **Changed (the user, same day):** "we should lock an ascension first then mockup cinematics. But these should
  release to curse together, not separately." So round 1 has no Level 10 versions; 2c is designed after the 2b lock,
  and 2b + 2c ship in one CurseForge release.
- **Round 1 built** (`docs/mockups/levelup-2b.html`, a fixed 1280x720 game screen fitted to the pane; the player frame,
  XP bar and action bars drawn; the XP bar plain-rolls over; phone boost on). Options: **A Ascension** (r4's layout G
  copied, its gather exit; added a struck bowl on the halo close and a soft pluck per stat), **B Bars stretch** (a light
  strike rolls the frame's level with a shudder; the health then mana bar stretch ~560 px past the frame as a swelling
  band, hold, snap back with a thwack at the new max; stat tiles drop out from under the frame, slide back at the end),
  **D Shockwave read-out** (the level falls and slams, damped squash; a ground ellipse wave knocks each stat up as it
  reaches it, the stat rolls mid-hop and lands with its +N; a second wave knocks up the trainer line; all lift away),
  **I Zoom punch** (the level rushes from a speck with speed streaks, hits at 3.3x with rings and a streak burst, settles
  with an overshoot; stats fly in from the same point, overshoot and stop hard with a thud; all recede into the point).
  Sounds warm, under ~1.5 kHz: impacts (low body + knock + short low noise + bowl), whum swells, pentatonic plucks and
  knocks stepping down in volume. Checked: muted stills of every option through the end, no errors, layouts moved off
  the character (D, I), B's band made thicker to read at phone size. The mockup-critic agent is not available in this
  kit version: self-review only.
- The user on the phone: "the mockup is hard to see, it's too small on my phone" (16:9 screen at portrait width).
  Fixed on both pages: each option zooms to where it plays (`view` per option, "Zoom to the action" on by default),
  the phone screen is 60vh tall, and **tapping the game screen goes full screen** (and replays); sideways it reads big.
  Lesson: phone pages need a full-screen mode; a whole 16:9 game screen at portrait width is unreadable.
- **Round 1, second page** (the user: "build the other 4 on another page while I check these"):
  `docs/mockups/levelup-2b-r2.html`, same base. **C Odometer** (a counter drops in with a thud; the level drums roll
  23 to 24 with an overshoot and a shudder; each stat's drums roll with odometer carry and stop with a clunk, +N
  stamped; the counter lifts away), **G Forge strike** (the old level glows on a slab of light; four blades of light
  strike it, faster and hotter, each throwing two sparks that arc out and become stats, centre-out; the fifth strike
  reshapes it into 24 with a shockwave, cooling to purple; all sinks into the slab), **H Rising tide** (a flat sheet
  of light floods up from the screen bottom, no wavy surface; the level rides the crest, it bobs and settles, the
  stats surface one by one; it drains away taking them), **K Shatter** (old values rise on panes of light, tense and
  crack; one hit; a wave bursts each pane into shards as it reaches it; shards fall, bounce once on a floor line and
  fade; the new values glow where the panes stood). Checked muted through the end, no errors; layouts moved above the
  character and clear of the player frame.
- **Verdict on round 1 (both pages):** "I don't really like any of the mockups design-wise; the original Ascension I
  think is best. All of the rest read more as cinematic than a level-up info moment." So **A Ascension is the base**;
  B, C, D, G, H, I, K dropped for 2b. Lesson: the every-level moment is an **info moment** (compact, readable, by the
  character), not a screen-filling show; big staging belongs to 2c Cinematic (the dropped ones may serve as 2c ideas).
- The user: "I want more mockups, I'm not locking it; I'm just saying all the ones designed so far read as
  cinematic." 2c: none of the dropped ones carried over ("start fresh"). Pitched eight compact info moments, all
  ticked: M Combat text (the game's floating-text style), N Tooltip card (game tooltip under the player frame),
  O Growth bars (each stat's bar extends by its gain), P From the XP bar (a panel rises out of the bar), Q Ground
  ring, R Nameplate, S Stat orbit, T Side tally. Round 2 = two pages, A on each: r3 (M, N, O, P), r4 (Q, R, S, T).
- **Round 2 built** (A on each page, zoom views, full-screen tap): `levelup-2b-r3.html`: M Combat text (outlined
  floating text, "LEVEL 24" crit-pop high over the head, gains rising alternately), N Tooltip card (game tooltip under
  the player frame: Level 24 in gold, rows old -> new with the gain in game green, folds up), O Growth bars (a slim bar
  per stat on your left; the gain extends past the old length, glowing; numbers roll at the end), P From the XP bar (a
  light runs along the bar; a panel rises out of it with the level and two rows of stats; sinks back).
  `levelup-2b-r4.html`: Q Ground ring (a ring draws at your feet, back half under you; a pulse runs round, each stat
  rises out of the ground as it passes; the level at the front), R Nameplate (name + level badge over your head, the
  level rolls; two rows of chips slide out from under it and tuck back), S Stat orbit (badges circle you once, behind
  and in front, then settle in an arc over your head; the level inside the arc; they fly back into you), T Side tally
  (gains stamp in one per line on your left, then rise into a counting total card: LEVEL 24, +59 HP, +35 MP, +10
  stats, +1 talent; the panel shrinks to the card). Muted checks of every option to the end, no errors; spacing fixes
  from stills (M level above the text, R chip widths, S level under the arc, T card on top).
- **Verdict on round 2 (2026-12-16):** "Not really feeling any of these; maybe the mockup quality isn't that good? Or
  too plain? But I don't want too much going on on screen, especially as we keep adding to this addon." Not locking.
  Note: **effects that ring or circle the player aren't really possible** (an addon draws in screen space: it can't
  know where the character stands on screen, its size with camera zoom, or put things behind it). This also hits A
  Ascension's halo from the feet and Q, S. Feasible anchors: the game's UI (player frame, XP bar, the level-up toast
  if Forever shows one) or a fixed screen spot.
- Diagnosis (mine): round 2 broke deep-not-wide: eight thin options on a shared kit, built fast, no light-kit polish or
  sound design, several anchored to the character. Two rounds without a keeper: settle the anchor first, then a few
  deep options at the xp-kills-p2 / xp-tenth quality bar.
- **Next (picked):** anchors to use: **the game's level-up toast** (stats added under its "Level X", if Forever shows
  one), **the player frame**, **a fixed screen spot** (top centre, where the game puts its banners); not the XP bar,
  not around the character. Round 3 = **deep, few, polished**: three options (one per anchor), each at the
  xp-kills-p2 / xp-tenth quality bar (additive light kit, real contact + hit sound, judged in motion at full screen),
  copy a quality page's kit rather than this round's quick base; A stays for reference only (its feet-halo is not
  feasible as is). Phone: full-screen tap + zoom views stay. Open check on a real ding: does Forever show the toast?
  (`/run hooksecurefunc(EventToastManagerFrame,"DisplayToast",function(s) local t=s.currentDisplayingToast; t=t and t.toastInfo; if t then print(t.title,t.subtitle,t.showSoundKitID) end end)`
  before the ding; and `/run local f=CreateFrame("Frame") f:RegisterEvent("PLAYER_LEVEL_UP") f:SetScript("OnEvent",function(_,_,...) print(...) end)`.)
- The user on round quality: "Why do your mockups keep going back to quick and shared mockups? I've never asked for
  that ... I want high quality mockups. And if we pick > 4 we just make 2+ different pages knowing it goes slower."
  Cause: rounds spliced into the last page's quick base; and this session loaded kit 0.9.8 (no kickoff /
  animation-craft), so the light kit and filmstrips were skipped. Now: kickoff + animation-craft read from the kit
  source (C:/dev/wow-addons/wow-addon-kit), pages from the template + light kit (memory deep-not-wide, kit-source-path).
- **Round 3 pitch** (anchors: "fixed space / player health bar etc", continue here). Player frame: Refill sweep,
  Level drop, Glint pass + new Portrait fill (not XP hand-off, not Number stamps). Fixed spot (top centre): Gathering
  light, Stat pips, Compact drop + new Block stack (not Opening line, not Stamp row). Two pages:
  `levelup-2b-frame.html`, `levelup-2b-spot.html`. A Ascension not on them (its feet halo isn't feasible; it stays in
  levelup-2b.html as the reference).
- **Round 3 built (2026-12-16)**: from the kit template + light kit, each option its own scene, hit and sounds (autoLevel).
  Page 1 `levelup-2b-frame.html` (player frame): B Refill sweep (level pops, a light head refills health then mana,
  lands with flash/glints/sparks, frame jolts; stat strip slides out), C Level drop (24 falls into the frame's level
  spot, knocks 23 out, squash + thud; a row of six stat tiles drops out under the frame), D Glint pass (a slanted glint
  crosses the frame, each part flips as it passes; chips pop in), E Portrait fill (a channel of light climbs a stat
  column ticking each stat, fills the portrait like a vial, bursts; level flips). Page 2 `levelup-2b-spot.html` (top
  centre): F Gathering light (streaks converge into LEVEL 24, sparks hand out the stats three each side), G Stat pips
  (a pip per point gained, dots fly from the level to light them), H Compact drop (24 lands on a short line, stats hop
  off it into a row), I Block stack (a block of light per point gained drops onto its stat's column).
  Checks: every option at dt 1/240, 1/60, 0.05 (no draw errors, particles cleared), filmstrips, critic pass (fixed:
  C's tiles to one row, D's chip slots shown before the glint, E ordered Strength-first, F's own split layout and
  streaks fade before the number, H's hops kept clear of the number, I's gain labels dropped). Critic notes left for
  the user: B/D both sweep left-to-right; C/H are both drops (the user picked both, on different anchors).
- **Round 3 verdict (2026-12-16)**: fixed spot "much better mockups"; parked, the user will come back to them. Player
  frame: "3 of the 4 ... are exactly the same with slight entrance differences" (B, C, D all ended as the frame + a row
  of chips under it): restart the frame page completely. The user wants one earlier idea back: round 1's B, "the health
  and mana bars had a huge flash and they extended out". Memory deep-not-wide: options must not share an end layout.
- **Round 4 (player frame), picked**: Bars stretch (back), Bars morph, Level badge grows, Frame widens, Bars overflow
  (not Combat text rise, Portrait stamp, Number ladder). Five, so two pages: `levelup-2b-frame.html` (J Bars stretch,
  K Bars morph, L Level badge) and `levelup-2b-frame2.html` (M Frame widens, N Bars overflow); round 3's frame page
  (B-E) was replaced. End layouts, one each: J two long swollen bars holding the stats and +59/+35; K six thin stat
  bars in the frame's place; L a big 24 at the frame's corner with the stats on a curve under the frame; M a section
  opening on the frame's right with a 2x3 grid; N stats standing on a line under the frame where drops fell.
  Checks: no draw errors at three frame steps, particles cleared, filmstrips. Critic: L and N both ended as a row under
  the frame, so L's stats now hang in a column under the badge, outside the frame. Also fixed: J's in-bar labels made
  white, J's +59/+35 waits for the flash to fade, M's grid given more room, N fades out.
- 2026-12-17, the user: the resting notes would get annoying over hours in a city (crafting, auctions). Now **one**
  resting note (XRN1, on the first breath) per stay, then silent; the entering/leaving chords keep their 30 s door limit.
  XRN2-4 are unused (left in Media).
- 2026-12-17, the user (after testing the fixes: "everything looks much better"):
  - The resting breath is **silent** (no resting note at all); XRN1-4 moved to deprecated/xp-finales/Media.
  - Kills: the **rim embers are gone** (the user picked them as the "weird texture sitting on the bar").
  - **The level-up finales (1h) are set aside**: deprecated/xp-finales/ (XPLevel.lua, XL*.ogg, XRM.ogg, XPBubble.tga,
    README), with the rested "Marker lands" touch; the page's finale choice and tests are gone. Too much next to the
    coming 2b Ascension / 2c Cinematic. Replacement: **a calm transition of the bar into the next level** (not a show),
    to be picked in a mockup round; until then the plain rollover (XPBar ROLL_HOLD + 0.5 s ease).
  - Quest orbs look foggy/blurry next to everything else: a **mockup round** on their animation.
- **1b quest orbs, round 1 (2026-12-17)**, page docs/mockups/xp-quests-orbs.html (a copy of xp-quests-r17 with hooks:
  ORBS[ORB].hang/rush/init/land/frame; the scene, timing, chain and sound stay locked). Pitched 8, the user picked 4:
  A today's (16 px glow + spark: sixteen overlap into a haze), B Pinpoint sparks (hard point, 5 px glow, motion streak,
  twinkle), C Light trails (crisp orbs drawing thin fading lines; curved paths home), D Bead string (they snap into a
  straight row above the bar on a thin line, reeled in nearest first, the string shuffling up), E Charged pellets
  (white-hot core, crackle flicks, slammed in at 0.55x the time, a hit flash + 3 sparks each). Not built: shards,
  shrinking rings, tight orbit, droplets. Waiting for the user's verdict.
- Next after the orbs: **the level transition** round (a calm animation of the bar rolling into the next level, not
  a show; replaces the finales).
- **1b quest orbs LOCKED (2026-12-17): B Pinpoint sparks** (the user: "go with pinpoint sparks"). Built in XPQuest.lua:
  hanging = K.Glow 5 S (CB, .55) + a white D.Dot 1.7 S twinkling .65+.35 sin(38 t + phase) + K.Glint 6 S at .5 when the
  twinkle peaks (> .97), a streak (2 S wide, .8) of min(18 S, speed * .03) behind it while it moves faster than 40 S/s;
  pulled in = K.Cap needle (2.2 S, at most 40 S, tail at e - .3) + K.Glow 5 S (.6) + white dot 1.8 S. The rest of the
  scene unchanged. Not seen in game yet.
- **Level transition, round 1 (2026-12-17)**, page docs/mockups/xp-levelup.html (the orbs page plus LVS options that
  draw the fill while the level turns over; moments: a quest that levels you with 2% / 10% left over). Calm, no sound of
  ours (the game's ding). Pitched 8, the user picked 4: A today's plain rollover (hold .4 s, leftover eases in .5 s),
  B Sweep reset (a bright edge sweeps start to end in .7 s, the new level behind it), C Notch run (notches light from the
  end back to the start .035 s apart, each segment emptying; then the leftover eases in), D Exhale (an even glow, the fill
  fades out like a breath, the new XP rises in), E Rewind (a shine over the full bar, the fill runs back to empty, then
  regrows). Not built: pour off the end, fold to the start, carry spark, sink and slide. Waiting for the pick.
  - 1b of the round (the user: every option showed the quest's notch run; "let me toggle a kill or quest"): rows What
    levels you (a kill: a simplified 1a star strikes the front / a quest as locked) and Left over (2% / 10%); the quest's
    lit notches now clear in 0.15 s when the level turns over (**build note: the addon must do the same**, XPQuest's
    st.nl light fades on the level-up).
  - The user: between C, D and E; **C dropped** ("I want the notches more unique for the quest animation": notch
    effects stay the quest's own). D Exhale and E Rewind remain.
- **Level transition LOCKED (2026-12-17): E Rewind** (the user picked it over D Exhale). Built in XPBar.lua (Step's
  level end, RewFill / RewLight): at full the bar holds REW_SHINE + REW_BACK; 0-.35 s a white shine (HGrad on the bar,
  80 S wide, peak .45) runs start to end (x = L + W * tt/.35 * 1.1 - 30 S); .35-.8 s the fill runs back 1 - u^3 with a
  bright front (XPNotch 4 S x H + 4 S, .8, + K.Glow 12 S CB .55, fading .8-.85); then the new level's XP eases in over
  .4 s (st.roll dur). X.levelAt marks the moment: XPQuest's lit notches clear in .15 s (st.born guards older scenes).
  No sound of ours. The old finale path (X.onLevelEnd) is kept for a later hook but nothing sets it. Not seen in game.
  - 2026-12-17, the user: no "sparkles" on the orbs: the star glint at each twinkle's peak is gone (addon and pages); the twinkle and streaks stay.
  - 2026-12-17, the user (screenshot on grass): the orbs were hard to see: bigger now: white point 2.9 S (was 1.7), glow 8 S at .65 (was 5 S .55), flight streak 2.8 S; pulled in: point 3 S, glow 8 S .7, needle 3 S.
    The twinkle never dims below .8 (was .65).
- 2026-12-17, the user: the quest's lit notches sat a pixel or two off the game's. Now X.Notches(g) reads the game's divider textures (thin, bar-tall, under the bar; ours flagged dlOurs and skipped; pairs within 2 px merged; 10-25 found or the even i/20 split); what it saw goes to DopamineLootDB.xpNotchDiag. Not seen in game.
  - In game: no divider textures (found 0 of 12 regions: the notches are in the frame art). Measured on the user's screenshot: lit notches every 59.5 px, the game's every 59.6, ours 1 px left at every notch: the even split now adds one screen pixel (1 / D.px).

### 1e 10% crossings: energy restart (2026-12-17)
- The user: "I really like our current 10% but it seems too 'sparkly' compared to other moments that feel more like
  power/energy (kills, quest turn-ins, discovery too even though it's simple)." Kickoff (kit 0.10.0) re-read.
- Framing (checkboxes): feeling = **Surge through the bar, Charge then discharge, Ground hit** (not a release at the
  mark); "remember mark is only when rested" (the rested marker only shows when rested: in 1e "the mark" means the 10%
  divider the fill passes, never the rested marker). Old ideas: **only new**. And: "I still really like our current 10%,
  I just don't think thematically it fits": **two pages**: one of new ideas, one of **variations of the Spark curtain**
  that read as a different theme (not slight changes). A = the current lock (xp-tenth Final) on both, copied.
- Brief: element = the game's XP bar (action bars right above, a kill star just struck the front); fantasy = a stage
  cleared with a jolt of power (energy, force, contact), not glitter; carries it = the finished part of the bar and the
  divider just passed; don't echo = kill streak (1a), quest blast-implode and **its notch run (notches stay the
  quest's)**, discovery breath, Rewind level-up, loot rain; bar to clear = xp-kills-p2, xp-quests-r17, xp-tenth D.
  Every few minutes, ~1-1.5 s, flips with the bar, nothing over the empty part, no held wind-ups, no zig-zags.
- Pitch (checkboxes), all built in full, A = the current lock (copied) on each page:
  - **Page 1, new** (`docs/mockups/xp-tenth-energy.html`): **Power surge** (a packet of current runs from the bar's
    start along the fill, speeding up and heating, slams the front: flash, the fill jolts bright, deep thump), **Shock
    slam** (the front stamps down; a pressure dome bursts up and spreads back over the fill, flattening into the bar
    with a heavy knock, light kicked off the top edge), **Arc jump** (a smooth plasma arch leaps from the last 10%
    divider to the new one over the fill, lands with a hit, a short charge crawls into the bar), **Overload pulse** (the
    fill throbs twice like a heartbeat, the second beat fires a pressure wave forward that hits the front with a thud).
    Not picked: Capacitor discharge, Conduit charge, Piston drive, Core flare.
  - **Page 2, Spark curtain variations** (`docs/mockups/xp-tenth-curtain.html`; same structure: a wall off the fill,
    tallest at the front, rippling back, falling back): **Plasma wall** (straight vertical plasma tongues, pulled back
    into the bar), **Force field** (a see-through barrier with a hard bright top edge surges up and slams back down
    with a thump), **Power columns** (fewer thick beams shoot up front-to-start, each a hit with a knock, retract like
    pistons), **Pressure bands** (stacked horizontal bands of force lift off one after another, ripple back, settle).
- Build recipe (round-one-recipe): copy xp-tenth.html (its Final = A, unchanged); each option its own drawing, timing
  and sound (warm, contact + weight, no air sounds, Ember's level as the reference); muted checks per moment and fps;
  stills at full screen and phone size; mockup-critic; fix everything; then show (view mode pc).
- **Round 2 built (2026-12-17)**: `docs/mockups/xp-tenth-energy.html` (page 1, new) and `xp-tenth-curtain.html` (page 2,
  Spark curtain re-themed), both copies of xp-tenth.html: A = its Final (TD.D plain, Ember, glow line Raised soft),
  unchanged. Row "10% moment" on Deciding now; the round's code is one block per page after the comment "1e energy
  restart" (purple light kit with per-option particles `tk.P` on the option's own clock; each option its own scene and
  `snd`; `lvl10` matches every main hit to the lock's by the loudest 50 ms RMS above 150 Hz, so sub-bass doesn't count;
  checks `__chk2` (every option x 5 moments x 1/30..1/240 x flipped: fill lands, one moment, ends, no particle left),
  `__len`, stills `__tst`/`__zg`/`__film1`). Times from the crossing:
  - Page 1: **B Power surge** (a packet of current runs the fill from the bar's start, speeding up and heating under a
    swelling hum, slams the front at 0.42 s: a bloom leaning back, the fill jolts bright, discharge thrown back; 1.07 s),
    **C Shock slam** (a 15 px slab of light stamps the front at 0.1 s with a dull heavy knock; a low quarter-dome band
    of light, max ~24 px, spreads back over the fill kicking light off the top edge and flattens into the bar at 0.6 s:
    a struck-bowl note, the fill's top edge lights once; 1.03 s), **D Arc jump** (light gathers above the last 10%
    divider, a smooth plasma arch, 18-26*BIG tall, leaps to the mark and lands at 0.35 s with a ringing hit and a bell
    arpeggio; the arch drains into the landing and a charge crawls back through the last tenth; 1.0 s), **E Overload
    pulse** (the whole fill throbs at once: lub at the crossing, dub at 0.3 s overloads it, glow swelling past the bar
    and bursting at the front: a broad bloom, discharge, a ringing major chord; 0.9 s).
  - Page 2: **B Plasma wall** (a glowing sheet on the fill's top edge with broad straight round-topped tongues rising
    out of it, rippling back from the mark, burning (brightness flicker only), pulled back into the bar in order; 1.1 s),
    **C Force field** (a see-through barrier with a hard bright straight top edge, ribs and two scan lines, rises from
    the mark back, then slams down all at once at 0.52 s: thump + glassy knock, the fill's top edge flashes; 1.0 s),
    **D Power columns** (3-8 thick beams shoot up mark-to-start 75 ms apart, each a hit (one pitch, only the volume
    steps down), piston heads, retract; 0.9 s). **E Pressure bands set aside before showing** (stacked bands read as
    blinds/shutters, the user's ruled-out look; code kept as TD.PB).
  - My own stills fixes: Plasma wall's touching triangles read as a saw-tooth (zig-zag rule) → separate round tongues;
    Overload's compressed light was a flat white block over the fill → lavender, glow off the edges; Force field body
    and Power columns too thin; Pressure bands over the button row.
  - `mockup-critic` (run as a general-purpose agent with the kit's critic file: the agent type isn't registered here),
    all fixed before showing: the shared "fill's whole top edge flashes" ending kept only in Shock slam (page 1) and
    Force field (page 2); upright white lenses crossing the fill wash made a **four-point star** at the mark (PS, OP, PC's
    flattened head) → broad 2:1 blooms / a round head; every hit used one recipe on a 49-65 Hz sine (a boom on
    headphones, a click on phones) → bodies at 87-110 Hz and an own top per option (PS bright knock, SS stony press +
    struck bowl, AJ bell arpeggio, OP ringing chord, PW crackle, FF glassy knock, PC one pitch); PS's accelerating
    knocks read as a drum roll → a swelling hum only; SS's dome was 22 beads (string of pearls) and 32*BIG tall → one
    stroked band, 18*BIG; SS's slab 9 → 15*BIG; AJ arch min 18*BIG (phone); **Overload looked like Power surge** (both
    ran light from the start into the front) → rebuilt with no sweep, the dub is the hit; heartbeats 58 → 98 Hz; Plasma
    wall read as the Spark curtain again (thin streaks, glowing tips) → broad tongues out of one root sheet, no tip
    glow; Force field's 0.27 s stand before the slam (a held beat) → TS .6 → .42, body brighter; Power columns' knocks
    stepped down a scale (a tom fill echoing the quest's notch run) → one pitch. Critic's picks: Power surge (Arc jump
    the rival); Power columns (Force field second). Open questions for the user: may the 10% effect rise over the
    action bars (most options reach ~24-35 px up, as A does); is AJ lighting the last tenth between two dividers clear
    of the quest's notches; page 2 has three options: build a fourth?
- **Round 2 answers, page 1 (2026-12-17):** liked **B Power surge** (C Shock slam, D Arc jump, E Overload pulse not
  ticked). Page 2: I had only put page 1 in the pane ("you haven't opened page 2"): opened it in its own tab after.
  Open points: **page 2 needs a fourth** (ticked); "rising over the action bars OK" and "Arc jump's tenth OK" not ticked
  (not confirmed either way: ask before an option rises far over the buttons).
- **Round 2 verdict (2026-12-17):** page 2: ticked only **A, keep the Spark curtain**; the user: "i still like spark
  curtain the best lets keep it but let me see slight variations of this one now". So the restart ends on the lock;
  next = slight variations of D Spark curtain (pitched as a named menu first). Page 1's liked Power surge may come in
  as a variation. The fourth page-2 idea (Surge crest / Segment flares / Slam-down wall / Charge lift) was not built.
- **Spark curtain variations, round 1 (2026-12-17)**: the user, from a named menu: "i was thinking more variations on
  the sparks/textures", ticked **Less glitter** and **Hotter core** (Surge lead-in and Heavier landing not ticked).
  Page `docs/mockups/xp-tenth-sparks.html` (a copy of xp-tenth.html; A = the lock, unchanged): `TD.V` = TD.D's draw
  copied (plain, glow line Raised soft, Ember) with only the drawing of the sheet, sparks and landings switchable.
  Row "Spark look": A Today / **B Less glitter** (`SPK='streak'`: short straight streaks, at least 5*BIG long, no
  twinkling dot at the top of the flight) / **C Embers** (soft round ember, 5.5*BIG bloom, short tail, steady glow; lands
  as a soft glow) / **D Filaments** (thin upright slivers, longer the faster, lands as a thin line). Row "Hotter core"
  (`HOT`, works on any look): sheet and sparks white-hot warm (255,240,226) at the base fading to lavender. Checks
  (`__chk2` per look x hot): all ok. Not run past the critic (a slight-variation menu the user asked for).
- **1e energy restart CLOSED (2026-12-17): A, the Spark curtain, stays locked unchanged** (the user: "i think A is still
  my favorite lets keep it"). None of the variations (Less glitter, Embers, Filaments, Hotter core) or round 2 options
  taken; no addon change needed (XPTenth already plays the lock). Pages kept for reference: xp-tenth-energy.html,
  xp-tenth-curtain.html, xp-tenth-sparks.html. Learned: the user's "too sparkly" was not enough to replace a liked lock;
  offer the lock as A on every page (they kept it twice).
- 2026-12-17, the user: walking in and out of an inn took several tries before the sound played (the shared 30 s door limit, and no sound when coming back in during the fade). Picked **every time**: the enter (XRI) and leave (XRL) sounds play on every enter and leave, also back in during the fade.
- 2026-12-17, the user (screenshot): the rested discovery mist **was** pixelated after all (8 px columns of different heights; I had reverted my fix when they first said it looked fine). Now one HGrad over XPFadeUp/Dn (Dn when flipped), up to 48 stops carrying the drift and the end fades; height even. Not seen in game.
- **Round 5 (2026-12-17), restart from scratch, "power-up moments"**: the user likes numbers that really count up and
  an effect on the health/mana bars because their max went up (round 1 B's huge spike). Only on Blizzard's own player
  frame: detect it (PlayerFrame_GetHealthBar/GetManaBar, PlayerFrame:IsVisible, parent UIParent, known unit-frame addons;
  draw on our own frame, read rects only; bar values can be secret in combat; unverified on Forever). No odometers or
  slot-style counters (memory no-lottery-designs). Pages: `levelup-2b-r5a.html` P Spike and snap (row under the frame),
  Q Heartbeat (frame grows taller, stats inside), R Bars stand up (upright gauges + row under them), S Ignition chain
  (row to the right of the frame); `levelup-2b-r5b.html` T Sums that land (top-centre panel), U Pieces lock on (column
  under the portrait), V Overcharge (staircase down-right). XP bar shows the shipped Rewind. Checks: no draw errors at
  three frame steps on both pages; page 1 filmstrips fixed (P spike made fat, Q edge flare off the portrait, R bars no
  longer cross). **Not done yet: page 2 filmstrips, the mockup-critic pass, a sound listen.**
- **Round 5 verdict (2026-12-17)**: "I really like overcharge but dont like the stats this one has": keep V's charge-up on
  the frame (edge + bars whitening, sparks, tremble, the blow), new designs for the rest. Heartbeat "kind of cool but would
  prefer to see numbers ticking up". Spike and snap "cool but dont like how its done here": variations. Also: no
  odometers/slot counters (memory no-lottery-designs).
- **Round 6 (2026-12-17)**, picked from checkbox pitches: `levelup-2b-r6a.html` (Overcharge family, shared charge-up
  `chargeOf/chargeLight/chargeBeats`, BLOW .5 s): W Charge pays out (the frame stays lit; a column under the frame; 11
  beads of stored charge drop one point each, the glow dimming per pulse), X Vent jet (the charge vents out the right edge;
  stats ride the jet ticking and drop into a row beside the frame), Y Bars overload (bars burst wider/taller white-hot, stats
  tick inside them, cool to green/blue, shrink back). `levelup-2b-r6b.html`: Q Heartbeat, ticking (5 beats, max numbers
  count through every value on beat 2, stats +1 per beat from beat 3), Z Rubber band (both bars spike, then an elastic
  wobble thin/long and short/thick; every inward swing ticks the max a step and each stat +1; a row under the frame jiggles
  with them), AA Charge and spike (the charge releases as one spike of both bars; the snap is the hit; a 2x3 grid slides
  out from behind the frame's right edge, ticking). Not built: Level core; Tip drops stats, Number rides tip.
  Checks: no draw errors at three frame steps on both pages; filmstrips: X jet and Y overload toned down for readability,
  W beads enlarged, Z row and AA grid spaced wider.
  Critic (round 6): fixed Z's wobble (bigger rebounds, -60 px squash, brighter head), Q's "+n" bigger, AA's hit flash
  smaller, X's row tied to the frame with hairlines, Y's max numbers bigger. Raised, not changed: the stats to the
  right of the frame (X, AA) sit where the default target frame is; under the frame (W, Z) is party-frame space.
- **Round 6 verdict (2026-12-17)**: Z Rubber band "way too goofy" (drop). AA "definitely the thought i had in my head" but
  not the spike animation itself: variations of how it jets out and comes back. X "really like", not how the stats are
  placed or the little connecting line. Y "pretty cool" but feasibility and readability worries. W "kind of what i had in
  my head" but not the payout; wants numbers ticking. **Numbers**: every stat's number rolls upward one value at a time,
  quickly, all at once; no slot/casino theme, only that motion.
- **Round 7 (2026-12-17)**, `levelup-2b-r7.html`: only the release differs (the user: variations of how AA "jets out and
  comes back"). Shared on purpose: the Overcharge charge-up and the end, a **stat tray** docked under the player frame and
  styled as part of it (the user: "inside the frame" if feasible, else under it "designed to look like it is a part of the
  frame like our craft all window"; our own panel, since Blizzard's frame can't grow), where all six stats roll upward one
  value at a time (0.14 s a step, columns 0.04 s apart). A Lance (one tapered lance out .12 s, straight back .16 s, one
  heavy hit), B Pulse jet (three shrinking bursts, a dim thread left out there, one pull back = the hit), C Thrust and draw
  (fast thrust as two strands, green and blue; slow draw back pouring light into the bars; soft settle), D Twin bolts
  (health bolt out/back with a hit, then mana). Critic fixes applied (timing, pull size, C strands and fill, bolt size,
  tray pace, noise moved to 650-700 Hz). Open: the jet reaches over the target frame (right of the player frame).
- **Round 7 verdict (2026-12-17)**: "of them all i like C the most but dont like the animation quite just yet". Sounds:
  the app's browser pane plays no audio on the user's PC (a test tone was silent twice); pages now also open in the
  default browser (memory pane-no-sound).
- **Round 8 (2026-12-17), the user's concept**, `levelup-2b-r8.html` E Sparkler vent (C kept on the page for comparison):
  "the health/mana pulse or power in some way, not jetting out; we use the vent jet animation, kind of like a celebratory
  sparkler; while its going the numbers are ticking up; instead of all at once it goes left to right ticking each number".
  Built: the Overcharge charge-up; at the blow a power surge (no jet), a bright wave runs left to right along both bars and
  repeats each time a stat finishes; the frame's right edge vents a short jet (70-110 px) throwing sparks (140-300 px/s,
  gravity 460) that kicks harder on every finished stat, then sputters out; the docked tray ticks LEFT TO RIGHT (0.12 s a
  point, 0.22 s between stats, the live stat lit gold). Critic fixes applied (wave under the bar text, the pause, flash
  size, shorter spray, bigger +N). Open: the spray still reaches ~80 px right, toward the target frame.
  2026-12-17, the user: "why doesnt the vent match what was previously on X i wanted it to look the same". I had read
  "kind of like a celebratory sparkler" as a new spark spray; it meant X's jet itself. **E's vent is now X's jet copied
  unchanged** (390 px cone, 24 px, streaming light, sputter on drying up); a finished stat shoots a burst of light down it.
  Lesson: when the user names an earlier option's piece, copy that piece as it was (memory: copy-named-pieces).
- **Round 8b (2026-12-17)**, the user: "I want cooler animations for the health/mana bar"; "for the numbers ticking i dont
  want a delay inbetween each number and maybe a smoother tick with less pause". Ticks now 0.085 s a point, no pause
  between stats. Pitched four bar effects (checkboxes); picked three, built as E1-E3 on one factory (makeE / BAR_FX):
  E1 Charging cells (a cell per stat point lights with its tick, full-bar flash at the end), E2 Bulge ripple (a pulse
  swells the bars 3 px as it runs, one per point; critic: near the rejected weighted hits, so it is the user's call),
  E3 Ember aura (bars glow hot in a halo, big embers rise, flare per point). Not picked: Circuit loop. Critic fixes
  applied (E1 dim cells 0.18 + slower flash, E2 swell clipped + softer wash, E3 bigger embers + stronger halo). Bar text
  now drawn last with a shadow. The pane plays no sound on the user's PC; pages open there anyway (user's call).
- **Round 8b verdict (2026-12-17)**: "charging cells looks the most put together"; Ember aura liked "because it makes it
  look like loot" but not its look; "i dont like the sparkler" (the vent is dropped); wants "variations of the bars coming
  out and back again or just more animations in general on the bar that 'change' the shape" (our art added onto and
  around Blizzard's, which can't change); the counting is "much better", wants ideas for other ways the numbers tick.
- **Round 9 (2026-12-17)**, `levelup-2b-r9.html` (makeF, no vent; E1 kept for reference): picked from a checkbox pitch,
  F Telescope (three nested sections slide out right, 4/3 px thinner each, click and lock with a gold collar, the new
  length fills as points tick, collapse back one by one, the bar flashes home) and G Loot rim (item-quality border
  green -> blue after stat 2 -> purple after stat 4, ring off the rim, corner glints, shine sweep, motes, fades after).
  Not picked: Cells spill out, Ghost lift. Number ticks are a page switch: Roll (round 8), Push up (new value pushes in
  from below, ghosts fade up 6 px), Light wipe (one sweep per stat, >= 0.3 s, the value counting behind the line).
  Not picked: Punch count, Gains fly in. Critic fixes applied (section beds, collar, fill glow, rim off "Hero" and the
  portrait, brighter shine, wipe per stat). Shown on the phone (/view mobile).
- **Round 9 verdict (2026-12-17)**: "lets work on the nameplate/healthbars first and then well mockup entire designs for the
  popup stats" (the tray/stats are a later, separate part); charging cells "look pretty nice"; Telescope out; loot rim
  liked "quite a bit", around the whole nameplate or just the bars undecided.
- **Round 10 (2026-12-17)**, `levelup-2b-r10.html` (E1 and G kept; a Rim switch: just the bars / whole nameplate): picked
  all four of a checkbox pitch: H Rim of cells (a segmented border, 3 short cells per stat point lighting round from the
  top left, green/blue/purple thirds, the loop closes with a flash and ring), I Rarity cells (cells light white, green,
  blue, purple, orange; hold; settle back left to right), J Quality meter (E1's cells in a rim that thickens per cell and
  steps a quality each third), K Loot beam (a pillar behind the frame, steps a quality each third with a bar flash, a
  1-2 px jolt and a thud). Critic fixes applied (H gaps and cells, I no grey + outlined bar text, J rings, K motes and
  the step hits). Critic favourite: H. Sent to the phone.
- **Round 10 verdict (2026-12-17)**: "these combinations dont look that great"; around the bars beats the whole frame;
  they don't combine with the cells; go "the loot aura direction": the GOLD ember aura of E3 ("it looks more like loot
  rarities than the gold loot aura that i liked"), variations of the aura, and variations of the bars coming out and
  back in like the charge/spike. Rarity colours are out.
- **Round 11 (2026-12-17)**, `levelup-2b-r11.html` (makeL; around the bars only): picked all of a checkbox pitch. Options
  = the out-and-back motion: L Spike redone (gold spearhead out 0.09 s, back 0.12 s, hit + jolt), M Stretch and snap (a
  gold copy of the bars stretches 230 px, holds, snaps back in 0.08 s, its own hit at the left end), N Pour back (jets
  out, liquid gold pours back right to left filling the bars, soft splash), O Flare and fall (a burst up off the bars,
  embers fall back and land with sparks, a small jolt). A switch = the gold aura: Ember aura redone (E3 strength: a
  halo on each bar, embers 0.9-1.4 s), Gold glitter, Molten edge (hot outline, one seam of heat, rising heat), Gold
  flare (soft tongues of light, kept below the name). Critic fixes applied; critic favourite L + the ember aura.
- **Round 11 verdict + round 12 (2026-12-17)**: the user: "some more variations, i like the ember aura though. Lets do
  new designs suggested by you from scratch no restrictions other than one using ember aura, just use the existing stat
  climb as a placeholder". Pitched eight as checkboxes; picked six (not
  picked: Current race, Crack and seal), built as two pages of three (deep, not wide), all on makeR + `FX` (each option
  its own whole scene, the Overcharge charge-up kept, the stat tray unchanged as a placeholder):
  - `levelup-2b-r12a.html`: **P Ember stoke** (the ember aura as a fire: every stat point stokes a puff of embers that
    climbs higher, the glow over the bars grows; a roar of 42 embers on the last point, then a warm glow that fades),
    **Q Slam down** (a gold copy of the bars drops 72 px in 0.2 s and slams on: flash, sparks off both ends, the frame
    jolts down, a flat ring of light kicks out along the bottom edge; each stat lands a small tap), **R Shockwave rings**
    (three pumps: the release, the 3rd stat, the last; pressure glows up between them; each pushes a bar-shaped ring out,
    the last biggest with a thud and sparks all round).
  - `levelup-2b-r12b.html`: **S Gold pulled in** (40 motes from the screen around the frame curve into the bars over the
    ticks; the bars swell with light; a flash full with a hit off the right end), **T Overflow spill** (gold fills the
    bars left to right, bulges past the right end and drips; on the last stat the drips are pulled back in, flash and
    thump), **U Shatter and reform** (a glass pane of light forms in the charge, shatters into 24 straight-cut shards
    that hang; they click back one by one with the ticks; whole again: a bright ring of sparks, then it fades).
  - Checks: 0 draw errors for all six at three frame rates; P toned down (the roar washed the bars white), T's spill
    made longer and its drips bigger (they hid under the tray).
  - Critic fixes applied: cream flashes capped at 0.3 (S, T, Q, U washed the bars), sparks s 2.4 for the phone; Q ring
    rx 30+110, drop 40 px from alpha 0.6; P fire kept below the name (glow 14 px, short embers), halo steps every 3
    points, a top-edge beat + 1 px jolt per point, roar jolt 3 px; T holds at full 0.15 s, bulge 40 px, ends on the pop
    alone, drips stop near the frame, dull knocks instead of bent bloops; U shards home without outlines (the mesh read
    as a zig-zag), off the portrait, slower burst, break noise 700 Hz, clicks under 1 kHz; S motes from close around
    the frame; R rings spread 30 px as a soft band, a bump on every point. Critic ranking: Q, P, T, U, S, R (S echoes
    the XP pull-in; R near the rejected whole-frame rim).
- **Round 12 verdict + round 13 (2026-12-17)**: the user: "I like ember strokes still, and I like shockwave rings, but
  they're a little too low impact. So maybe they can be added as an effect to S gold pulled in, which is my favorite ...
  more evenly grabbing gold from around ... a little more impactful ... the shockwaves could be added to that ... at the
  end it could finish with the ember or stoke." Built `levelup-2b-r13.html` (gatherFX: evenMotes golden-angle spacing on
  a 178 x 74 px ellipse round the bars, every arrival a flash + 3 sparks + a small kick; ringPump soft band rings + rim
  sparks; emberFinish = P's roar + warm glow): S (round 12, reference), **W Steady pull** (40 motes one at a time, 3
  pumps), **X Three waves** (3 waves of 13 close in at once, each a pump, growing), **Y A volley per stat** (6 volleys
  of 6, a small pump each, the last big). 0 draw errors; the finish glows toned down (the bars washed cream).
  - Critic fixes applied: the gather runs on its own clock (~1.8 s, not squeezed into the placeholder tray's 0.8 s),
    so W = 24 motes over 1.6 s (tink every 2nd, kick 0.3), X = waves of 10/14/18 landing at +0.45/+1.05/+1.75 (each
    lands before the next sets off; one shared flash per wave), **Y replaced: One big slam** (36 motes appear all round
    and tighten in one accelerating spiral of 1.2 s, land together, the biggest pump). Rings: 4+38 x size px wide, kept
    low (vertical x0.25), big-pump flash 0.45, jolt 1.2+2.6 x size. The ember finish comes 0.18 s after the last hit
    (its own beat, small flash); E.done dropped here. Motes bigger (spark 3.5, streak 8); spawn spots skip the panel and
    the top edge. 0 draw errors.
- **Round 13 verdict + round 14 (2026-12-17)**: the user: "Not quite but keep the shockwaves. I want to see it coming from
  all directions and hitting the edges of the bar instead of the middle ... the amount and speed of the gold from the
  first mockup [S] ... going straight in instead of curving ... more spread out"; "keep the embers at the end. But the
  embers seem to be more centered rather than spread out". Built `levelup-2b-r14.html`: S (reference) and **Z Edge
  strikes** (S's 40 motes and timing; start spots golden-angle on a 250 x 120 px ellipse x0.85-1.3, the top of the
  screen too; straight, speeding up; each strikes the bars' outline where it was heading (edgeHit): flash, a short piece
  of that edge lit, sparks bouncing back off it; three pumps; the ember finish 0.18 s after the last stat, 46 embers
  from the whole length of both bars, fanning out). 0 draw errors.
  - Critic fix (the first build still read as converging on the middle: starts and hits on rays through the centre):
    hits chosen first, evenly along the outline (top 50%, bottom 30%, right end 20%, left end skipped by the portrait),
    each mote launched from 140-260 px outside its spot along the edge's normal turned up to ±50°, in shuffled order;
    motes clipped off the portrait; lit edge pieces 4 px, 24/12 long with a glow; embers from the top edge only over
    the whole length (+12 px each side), drifting ±15, six small flashes along the bars instead of one in the centre;
    the ember roar 0.25 s after the last hit. 0 draw errors.
- **Round 14 feedback (2026-12-17)**: "I think i like it but they spawn in weird i was expecting similar to the original
  gold coins. Show me in the original way except the coins go straight instead of curve and hit the edges again". Z now
  uses S's spawn spots exactly (x from the frame's left +20 to 560, y 8-164, at least 95 px from the bars, the same
  pop-in, 40 coins, S's timing); each flies straight to a random spot on the edge facing it (right end if level with the
  bars and right of them, else the top or bottom edge). S's field sits mostly right of the frame, so many hit the right
  end. 0 draw errors.
  - "Its still spawning weird they are spawning mostly right of the bar instead of around it": spawns now spread evenly
    by angle all round the bars (165 x 68 px ellipse x0.9-1.25 from the bars' centre, y 8-164, re-rolled off the panel
    and tray), shuffled in time; coins level with the bars on the left hit the left end; no portrait clip on the coins.
    0 draw errors.
  - The user: "There we go much better. But i dont like when the coins cross over each other". Each coin now takes the
    outline spot in the same clockwise order as its place round the frame (spots spaced evenly along the outline), then
    an untangle pass swaps the targets of any two crossing paths until none cross: 0 crossings in 20 random runs.
- **2026-12-17: 2b bars LOCKED: Z Edge strikes** (page `docs/mockups/levelup-2b-r14.html`, option Z; the user: "There we
  go lock and now stat popup"). The bars' part of the every-level-up moment:
  - Opens with the **Overcharge charge-up** on the player frame (chargeOf/chargeSparks/chargeLight; DING .55, BLOW .5).
  - **40 gold coins** pop in evenly all round the frame (angle slots on a 165 x 68 px ellipse x0.9-1.25 round the bars'
    centre, y 8-164, re-rolled off the panel and tray; 0.25 s glow-in), arriving one after another from BLOW+0.4 to the
    last stat, flights 0.45-0.6 s, **straight in, speeding up** (eIn), streak 7 px + spark 3.
  - Each strikes **the edge of the bars** (barsR outline) at the spot in the same clockwise order as its place round the
    frame (evenly spaced along the outline), untangled so **no two paths cross**: flash 26, a lit piece of that edge
    (4 px, 24/12 long, three glows), 4 sparks bouncing back off it, a 0.3 px kick; a tink every 3rd coin. The bars
    swell with the light that has arrived (gold fill up to 0.25).
  - **Three shockwave pumps** (ringPump: bars flash, a soft bar-shaped band ring 4+38 x size px wide, vertical x0.25,
    rim sparks; R.pump) at BLOW+0.4 (0.7), the 3rd stat (0.95), the last stat (1.5, flash 0.45, jolt ~5 px).
  - **The ember finish** 0.25 s after the last stat (emberFinish, round 14 version): 46 embers off the whole length of
    the top edge (bx-12 to the right end +12, drift ±15), six small flashes along the bars, then the ember-aura glow
    sinks and fades over ~2 s; P.roar. E.done dropped.
  - The stat tray under the frame is still the placeholder: **next = the stat popup, designed as whole designs**.

### 2b stat popup (2026-12-17)
- **Kickoff** (wow-design-kickoff): framing answers: placement "let each design choose"; feeling "a reward being
  counted"; "only new ideas" (nothing from earlier stat rounds). Brief: the stats moment that plays with the locked bars
  (Z) on every level-up; what carries it = the numbers climbing point by point; neighbours not to echo = Z's coins,
  rings and embers (share the gold, not the shapes); bar = the skill-up and gathering pages.
- Pitch 1 (checkboxes): picked Character sheet, Stat meters, Growing columns, Old to new, Compact summary line (not:
  Ledger with a total, Tally strikes, Spotlight one at a time); the user: "Youve pitched these other ideas before let me
  see some more unique ideas". Pitch 2: picked Combat text rise, Typewriter strikes, Light-traced digits, Born from the
  level, Hot numbers cool (not: Quest reward panel, Digits crash in, Climbing numbers).
- **Round 1**, three pages (`levelup-2b-stats-r1a/b/c.html`, makeT = the locked bars + one stat design T1-T10, each its
  own drawing and sounds): a: A Character sheet (game-pane list drops under the frame, rows count top to bottom, finish
  green with an up arrow), B Stat meters (segmented meters slide out right of the frame, a cell per point), C Growing
  columns (a column chart under the frame, a springy step per point), D Old to new (a comparison tooltip right of the
  frame, rows arrive, old struck, new counts in green); b: E Compact summary line (one line beside the level: +10 stats
  +59 health +35 mana +1 talent; a hover opens details), F Combat text rise (gains pop off the frame as floating combat
  text and stack beside it), G Typewriter strikes (typed key by key, each point struck over the value, a bell at the
  end); c: H Light-traced digits (a point of light writes each number in straight strokes, once per point), I Born from
  the level (a big 24 beside the frame cracks and pours light into six counters), J Hot numbers cool (white-hot while
  counting, cooling to gold). 0 draw errors on all.
- Round 1 critic fixes applied: text sizes for the phone (labels >= 10-11 px, gains 11-12, values 13; A's arrow 6);
  coins re-rolled off each right-side panel (makeT `avoid`, AVOID in Z's spawn check); the bell (G) and the light-trace
  finish (H) dropped so the ember roar is the one finish; A rows 15 px; B a to-scale track + big cells for the points
  gained; C columns all start level and grow 11 px per point; D a 2 px strike, bigger arrow, a quiet settle at the end;
  E shorter ("HP", "MP"), talent shown only when it arrives, warmer ticks; F one text every 0.5 s, each lands with a
  bump, flash and note; G in the game font, cursor gone at the end; H one slanted light trace per stat ending in a stamp
  (thump), a 3x2 grid (no longer J's layout); I a real split with a flash, each stat's gain drops out of the number
  into its counter with a flash (no stream); J a contact beat (drop + flash) as each number goes white-hot.
  Critic's ranking: J, D, A, G, F, I, E, H, C, B. Open questions it raised: placement (under = party frames, right =
  the target frame), what to show (only stats or also HP/MP/talent), one sound per stat or per point.
- **Round 1 verdict** (user): "character sheet is the best informationally and i like the green numbers"; typewriter
  "i like the sound effects of the numbers but its too slow"; light-traced digits least favourite; born from the level
  "dont like it almost seems like its leaning towards cinematic". Asked for new ideas with that in mind, "dont just mash
  up the ideas. Atleast not yet" (so: full list readable, green gains, quick snappy per-number sounds, nothing big).
- Round 2 pitch (checkboxes, all show the full list with green gains and snappy per-number sounds): picked Quest tracker
  ticks, Talent ranks, Needle gauges, Bag stack counts, Point pool, Combo counter (not: Abacus beads, Embossed plate).
- **Round 2** (`levelup-2b-stats-r2a/b.html`, T11-T16, 0.085 s a point, ~1 s for all): a: K Quest tracker ticks (bare
  outlined objective lines beside the frame, "x/y" while counting, a flash + blip per point, green with a chord when
  done), L Talent ranks (six talent-style buttons under the frame, each point clicks the button and steps "+N" in the
  rank box, the total under it), M Needle gauges (six dials under the frame, the needle kicks a notch per point over a
  0-4 range and wobbles, the gained arc lights green), N Bag stack counts (a 3x2 bag beside the frame, each point hops
  the slot and pops its corner count green); b: A Character sheet kept for comparison, O Point pool (a pool of 11 under
  the frame, green "+1"s hop to their stats, the pool shrinks away at 0), P Combo counter (a "+N points" streak count
  beside the frame with a climbing pitch, each stat's line snaps in as it finishes). Critic: K strongest, then L; L and N
  look alike (tiles with a corner number; icons would separate them: we have none in the mockup), K/O/P all end as A's
  list. Fixes applied: K nudge 5 px and x/y only while counting; L/M/N a chord per finished stat; L gain in the rank
  box; M bigger (R 21, 3-5 px strokes, 11 px labels, fixed range); N 42 px slots, 8 px hop, gain under the slot; O lift
  ticks, the pool shrinks away; P moved clear of the level number. Not done: sparks still cross the text at the start.
- **Round 2 verdict** (user): "let's just work on character sheet" (all of K-P dropped). Notes: no "Level 24" and no
  "Character" in the header (removed, unless a fun header idea); make it come out of the nameplate (the player frame)
  like a drawer, "doesn't have to literally be a drawer". Next: polish/changes/additions to A, pitched as checkboxes.
- Character sheet refinement pitch (checkboxes): opening = Frame grows down, Drawer slide, Pull tab (built as three
  versions; not: rows drop one by one); header = Health and mana row; additions = Typewriter number sounds (at the
  sheet's speed), Moving row highlight, Green row finish, Talent row set apart. The user on the talent point: "talents
  feel a little more impactful than a few extra points in some stats. So maybe some ideas on what to do for talent
  point gain."
- Talent pitch: picked Stamped in, Talent button lights, Points to the talents (not: Side tab sticks out).
- **Round 3** (`levelup-2b-stats-r3.html`, r17: sheetBody + makeSheet(open, talent)): A round 1 sheet; B Frame grows
  down (the frame's edge stretches down, a glowing edge leading, 6 px bump) + talent Stamped in (gold row drops 20 px,
  squash, 1.5 px shake, deep chord); C Drawer slide (gold-edged front lip, a shadow under the frame, thunk + rebound,
  slides back in) + Talent button lights (26 px button clicks and lights gold, rank box 1, "ready to spend", row
  flash); D Pull tab (a 40x12 tab peeks 0.4 s, then leads, the sheet follows 0.07 s behind) + Points to the talents
  (own hit + row flash, a gold line to the menu bar's talent button which keeps pulsing; the menu bar is shown close,
  in game it is bottom right). Shared: sheet under the bars (x bx-8 to the frame's right edge), no header; top row
  "+59 Health +35 Mana" counting with the bars; one gold highlight stepping down the rows; a typewriter strike per point;
  green sweep + soft chime per finished row; the talent row under a hairline, its beat 0.28 s after Spirit. Critic
  fixes applied (talent beat moved off Spirit's finish, quieter row chimes, louder talent sounds, distinct openings,
  bigger tab/button). Open: does the game already pulse the talent micro button on level-up (then D echoes it); the
  ember roar comes ~0.05 s after the talent beat.
- **Round 3 verdict** (user): "I like B" (frame grows down + talent stamped in). Changes asked: the grey "Talent point"
  placeholder replaced by the stamp is awkward; health/mana numbers to the right of the words, in the health/mana
  colors (green, blue); classes without mana (rogues, warriors) must be handled. Asked for add-on ideas and changes.
- Round 4 pitch: talent slot "I'm not sure, maybe some mock-up design ideas. It doesn't have to be a stamp"; add-ons
  picked: rows light as the edge passes, finish glint, hover holds it open, tucks back with a thunk, biggest gain
  marked, arrow pop (not: unspent talent pip, trainer reminder row). The user: "I was also talking about the look of
  it too". Look picked: stat icons, faint row stripes, class-colored accent, health/mana chips (not: old -> new
  numbers, wider full frame, larger type).
- **Round 4** (`levelup-2b-stats-r4.html`, r18 makeSheet4): A = round 3 B; all others share the polish (chips with the
  word then the gain in bar green/blue, icon stand-ins, stripes .06, a class-color 2 px top strip with the border kept
  gold, rows light as the edge passes, one gold highlight, biggest gain 15 px + green tint + double arrow, arrow hop
  3 px, a thin glint down the numbers, closes with a thunk; hover holding it open is in-game only). Talent arrivals
  (all with the ember finish, T = DONE + .25): B frame stretches one more row + stamp; C a dark gold-edged "+1 Talent"
  tab slides out of the sheet's right edge and latches; D frame stretches, Talent points strikes 0->1 and the row fills
  gold; E a "+1 Talent" badge stamps onto the frame's top edge by the level (replaced the hanging tab: it looked like
  B finished); F = B for a warrior (Health chip only, warrior tan). Critic fixes applied (class color off the border,
  C off the solid gold slab, D without a waiting row, own sounds for C and E, thinner glint, readable biggest gain).
- **Round 4 verdict** (user, phone screenshot of B): talent arrival **B (stretch + stamp) kept**. Drop: icons, faint
  row stripes, class identifier strip, rows lighting as the edge passes ("or maybe do it differently like a glint
  border quickly shines or the number itself shines"), the biggest-gain mark ("not in this way... the double arrows
  makes it look off"). Unsure about the health/mana pills: wants other ideas to compare.
- Round 5 pitch, first try: health/mana "Kind of lame... i was expecting more since this is a pretty simple window";
  opening shines "Toggleable. Why not more suggestions?"; and "when i give you feedback its to help define a direction
  for new ideas im not giving a strict guideline you mostly just spat back the ideas i gave you" (memory
  likes-steer-not-variants updated). Second pitch (my own ideas): health/mana picked Filling gauges, Heart and droplet
  (with the pills and one plain line); opening switches picked Typed reveal, Frame light flows in, Drawer catch (with
  Border glint, Numbers shine); biggest gain picked Heavier last strike, Lingering pulse; extras picked Click level to
  reopen (in game). Not picked: bars hand it over, tags off the bar ends, rows unfold, drawn underline, hover old
  values, drop shadow, click to dismiss.
- **Round 5** (`levelup-2b-stats-r5.html`, r19 makeSheet5 + switches under the option buttons): A = round 4 B;
  B pills, C one plain line, D filling gauges (thin 5 px gauges under the word/number, filling from the old max's share
  to full), E heart and droplet (21 px shapes filling the same way). All: icons, stripes, class strip, rows-lit and the
  biggest-gain mark removed; health/mana get a finish chime + glow; no mana = one centred 130 px item. Switches: border
  glint (own note) or frame light flows in; numbers shine (staggered after the sheet lands); typed reveal (0.075 s a
  key); drawer catch (frame dips 5.5 px instead of the bump, own latch); heavier last strike (120 Hz body, 1.5 pop) or
  lingering pulse (one 0.5 s pulse after the last row); no-mana class. Finish glint now a slanted shine across the
  numbers column. Defaults on: border glint, drawer catch, heavier strike. Critic ranked B, C, E, D (gauges read as a
  second pair of bars).
- Round 5 feedback: "I don't see any of the addons changing anything" (the switches worked but the effects were too
  faint) and the green swipe across finished rows is disliked (removed from B-E; A keeps it as the old reference).
  Switches made bold: border glint 0.45 s with a 50 px lit trail, 16 px glow, closing along the bottom edge; frame
  light flow 14-spot trail; numbers shine = glow 30 + a slanted streak across each number, 0.09 s apart after the
  landing; typed reveal types the names too (0.03 s a letter, a cursor block, a clack every 3rd letter) then the
  values (0.075 s a key); drawer catch dip 8 px; heavier last strike adds a green flash on the number; pulse 0.7 s.
- **Round 5 verdict**: health/mana = **Filling gauges** (D) picked. The switches "arent very noticable so lets scrap
  these addons and focus on some brand new actual noticable/impactful addons"; focus: signify the highest stat ("the
  highest stat or its row is pulsing or glowing until the window goes away, etc.").
- Round 6 pitch (top stat, my ideas): picked Breathing glow, Pointer on the edge, Champion number (not: Raised row);
  impact add-ons picked Gains slam in, Rows snap in, Final total stamp (not: Gauges pour into the bars).
- **Round 6** (`levelup-2b-stats-r6.html`, r20 = r19 + TOPM/topPost; health/mana gauges; switches: gains slam in, rows
  snap in): A no mark; B breathing glow (a flat green band with 2 px lines, breathing every 1.5 s from the last stat
  until close); C tab on the edge (critic: a chevron repeats the "double arrows" dislike, so a gold tab grows out of
  the right border at that row, with a faint gold band on the row, tapping outward ~0.7 Hz); D champion number (13 ->
  22 px with an overshoot and a beat, an 8 px shine every 1.5 s). Critic fixes: snaps after the sheet lands (0.06 s
  apart, 30 px, overshoot, fade), slam 1.8x with the thud replacing the row chime and a 3 px jolt of that row, the
  arrow after the slam. The total stamp was dropped (it echoed the talent stamp and hung off the corner). Open: "highest
  stat" = biggest gain or highest total? ties (all +1 at low levels)?
- **2b STAT SHEET LOCKED (2026-12-17): B breathing glow + gains slam in + rows snap in** ("Good lock B, gain slams, row
  snap"), with the note: a class without mana gets one Health gauge as wide as both together. Locked page:
  `levelup-2b-stats-final.html` (A = locked, B = no-mana class; code r20 in the page: makeSheet5('gauge') with TOPM
  'breath', SW.slam, SW.snap). Recipe:
  - Place: under the player frame's bars (x = bars' left - 8 to the frame's right edge, 190 px), joined to the frame
    (no top border; the frame's bottom hairline is covered where the sheet joins). Dark panel .94, gold hairline .35,
    bottom corners r 8.
  - Open at the bars' gather start - 0.15 s: the height grows over 0.28 s (eOut) with a glowing 2 px gold edge leading,
    then a 6 px spring bump (40 rad/s, decay 16); sound T17.grow. Close at the end - 1.0 s: shrinks over 0.3 s (eIn),
    the edge glowing, then T17.thunk.
  - Top: filling gauges: word (11 px #e2dac6) left, gain right (12 px bold; health #36d24a, mana #7fb2ff), a 5 px
    gauge under them filling from the old max's share to full as the gains count (0.5 s with the bars, a white front
    line + glow); a chime (T19.hm) and a glow when they finish. No mana: one Health gauge at full width. A gold .28
    hairline under it.
  - Rows (Strength..Spirit, 17 px apart, names 11 px, values 13 px right at w-48): after the sheet lands each row snaps
    in from -30 px (eBack, 0.12 s, fading in over the first 40%), 0.06 s apart, a tick (T20.tick) each. One gold
    highlight bar (fading gradient + 2 px edge) steps down to the counting row. Each point = a typewriter strike
    (T7b.strike) and a 1.3 pop; values white while counting, green #1eff00 when done.
  - Each finished gain "+N" slams in: 1.8x to 1 over 0.12 s (eIn), then a thud (T20.thud, replaces the row chime) and a
    3 px jolt of that row; then the up arrow fades in and hops 3 px.
  - Biggest gain (here Intellect +3): **lit hairlines** (round 7 D, locked 2026-12-17, replaces the breathing glow):
    from the last stat + 0.1 s (fade in 0.2 s) until close, the sheet's two side borders light gold (rgba 255,225,140,
    alpha .55-1) beside that row: 4 px x 28 px bars, a 34 px gold light falling inward from each side (.35-.65), an
    additive glow r 26-36 (.6-1) at each border; all breathing every 1.5 s. The row's text stays as it is.
  - Talent point: with the ember finish (DONE + 0.25) the frame grows one more row (28 px, 0.2 s + bump; T18.grow2)
    and a gold-edged "+1 Talent point" row drops 20 px, squashes and stamps in (T17.stamp, deep chord, glow).
  - Finish: a slanted 4 px shine crosses the numbers column at T + 0.5 (T18.glint).
  - In game: clicking the frame's level number reopens the sheet for the last level-up; hovering keeps it open (up to
    10 s, like the popups).
  - Top stat = the biggest gain this level. Ties (decided 2026-12-17): mark the class's main stat when it is among the
    tied (warrior/paladin Strength, rogue/hunter Agility, mage/priest/warlock Intellect, druid/shaman by spec, else
    the first tied in sheet order).
- Top-stat mark reopened (2026-12-17): "Breathing glow is the best of these but i dont fully like it but i like the
  idea some different ideas like this". Diagnosis ticked: flat band (reads as a selected list row), wrong colour (the
  green blends with the green numbers). Picked to build: Glowing text, Heartbeat number, Lit hairlines, Twinkling
  glints, Light from the left, Gold-to-green shift (not: too subtle, breathing speed, underline, running outline).
- **Round 7** (`levelup-2b-stats-r7a.html` A breath, B glowing text, C heartbeat number, D lit hairlines;
  `-r7b.html` A breath, E twinkling glints, F light from the left, G gold-to-green shift; code r22, TOPM modes text/
  heart/hair/glints/lamp/shift, all from the last stat + 0.1 s until close, on the locked sheet with slam + snap).
  Strengthened after phone-size stills (text glow blur 10-22 + gold light behind the words, heartbeat 1.55x/1.3x,
  hairlines 4 px x 28 with 34 px inner light, glints 18 px).
- **Round 7 verdict: LOCK D Lit hairlines** ("Lock lit hairlines"); the locked page and the recipe above are updated.

### 2c Cinematic: framing (2026-12-17)
- Kickoff from the kit source (taste + habits re-read). Quality bar: STATE's list (alchemy, tailoring, skillup-p2,
  gathering-p2, xp-kills-p2, xp-quests-r17); the 2b locks (`levelup-2b-r14.html`, `levelup-2b-stats-final.html`).
- Framing answers: **replaces 2b** on tenth levels ("unless theres something you highly recommend it joins 2b in some
  way"). Feeling: "Every 10 levels is usually a pretty big milestone: 10 talents, 20 cool class abilities like cat form,
  ghost wolf, etc, 30 usually more cool abilities, 40 mount and capstone talent ... it should feel: refreshing,
  accomplished, rewarding". Space: each design chooses. Content: **the unlock + the stats** ("only the level" only if
  the design uses 2b for the stats). A journey recap is "pretty cool but it would need to record data" (answer: the
  addon can record it per character from now on; /played gives time this level via TIME_PLAYED_MSG).
- Brief: who = a player hitting 10/20/30/40/50/60 (six times per character); feeling = refreshed, accomplished,
  rewarded; carries = new level, this level's unlock (talents, class abilities with their real icons, riding, the XP
  bar retiring at 60), stat gains; limits = a few seconds, may be big, nothing circles the character, no stars theme,
  impact over spectacle; sound = a full rare milestone.
- Pitch 1 (my eight): picked Ten-level ring, The frame's number takes off, Drop from above, 2b supercharged, The bars
  pour into it, Fresh reset (not: The ability lands, Stamped in a row). "Im kind of tired of seeing stamped ideas. And
  before we start mockups would like to see more unique or themed ideas."
- Pitch 2 (themed): picked all of Beacon chain, Trainer's call, Padlock snaps open, Class crest surge, New dawn, Planted
  banner, A scene per milestone (not: Fresh water rinse). **13 to build: four pages of four** (deep, not wide);
  page 1 = the themed four (Beacon chain, Trainer's call, Padlock, Class crest).
- **Round 1 built (2c), three pages** (`levelup-2c.html` A-D, `-p2.html` E-H, `-p3.html` I-L; scratchpad sources
  c2-common.js + c2-p1/p2/p3.js, build script build2c.sh; 19 -> 20 druid, Cat Form as the unlock):
  A Beacon chain, B Trainer's call, C Padlock snaps open, D Class crest surge; E New dawn, F Planted banner, G Ten-level
  ring, H Drop from above; I The frame's number takes off, J The bars pour into it, K Fresh reset, L 2b supercharged.
  Page 4 = A scene per milestone (not built yet). Critic on page 1: C and D shared a three-beat build and A/C/D shared
  one end layout (Level 20 / icon / stat row) and the bigHit sound; stamps on "Level 20". Fixed: every option has its
  own end layout (A beacon row + fire line, B "!" of light with side columns, C the lock face becomes a strongbox
  holding the list, D one bolt from the frame's level into the crest, stats in side arcs), own climax sounds
  (unlock, surge, clear, plant, ring, slam, arrive, set, fresh), particles s 3+, no scale stamps. Page 1 sent; pages 2-3
  with the critic.
- Critic on pages 2-3, fixed: H/I/J ended on one picture (big "20", stats one side, icon the other): I now flies home
  after 1.3 s and its details unfold in a column under the player frame; J keeps its green/blue/purple layers (only a
  gold rim + glint on the set), gauges 10 px; H has no squash (the bars take the hit), its foot clears the XP bar, one
  arc for the icon. E's sun is light (no solid disc). F's stats are written on the cloth (no side panel), cloth wider.
  G moved up 44 px (off the character), smaller burst, ability + talent stacked on its right. K lifts 16 px with 3.5 px
  rims and the band lands on the last clunk with its own hit. L got a gold ring burst off the frame on the release and
  its own wing chime. Open for the user: F is a drawn object (pole + cloth); K in combat can only show overlay rims
  (the UI can't move in combat); replace (A-K) vs join (L).
- **Page 4 built** (`levelup-2c-p4.html`, scratchpad c2-p4.js): A scene per milestone, one family layout (Level N on
  top, the milestone's scene, a caption, one stat line): 10 a talent emblem lands, three lines of light grow to the
  three tree icons; 20/30 the ability rises out of an empty action-bar slot and lands mid-screen (30 = 20's scene with
  Tranquility); 40 a horseshoe of light strikes a ground line twice (riding + capstone caption); 50 columns of light
  grow to each stat (nothing unlocks at 50; no stat line there); 60 the XP bar's light lifts out and becomes the title's
  underline, the empty bar sinks away (stats under the title). Critic fixed: 10 had no sounds ('2c.seg' was missing)
  and a fan that read as a share icon; 20/30 now show the action bar; sparks 6-7, lines 4-5; 50's gains were 1.5 px
  (now from a floor, at least 12 px, light only); 60's stats sat on the character's head. Open: 30 shares 20's scene;
  60 moves the game's XP bar (combat: fall back to a fade?).
- **Round 1 verdict (user, 2026-12-17):** none of the directions; "scrap the idea of using what you unlock as the
  highlight and more the level itself". All mockups "a little low quality". **E New dawn is the favourite**: build on
  it or new ideas like it. So: the level number is the hero; the unlock/stats are secondary at most; a quality bar like
  the professions/XP pages, not 13 quick options.
- **Round 2 pitch (level is the hero, like the dawn):** dawn likes = the fresh cool palette + the horizon line. Picked
  six: Dawn deeper, Above the clouds, Still lake, After the storm (page 1); Forest light, Waterfall (page 2).
- **Round 2 built** (`levelup-2c-r2.html` D Dawn, C Above the clouds, L Still lake, S After the storm; `-r2b.html` F Forest
  light, W Waterfall; scratchpad c2-r2.js / c2-r2b.js): the big "20" (gold, 104-108 px) is the hero; a quiet one-line
  stat footer after. Critic: D/C/L all "rose through a surface" -> C now drops onto the cloud sea (dent + puff out),
  clouds got lit tops; D's 19 shatters into shards, thicker glowing horizon, warm sweep on the 20; L's reflection read
  as "50" -> fades within 50 px with light lines, shiver under 0.6 s; S keeps the 19 until the middle shaft lands on it,
  torn clouds stay, shafts from the gaps; rain and splash sounds pitched (no hiss). W's gap edge softened (still an
  oval window: watch the verdict).
- **Round 2 verdict (user, 2026-12-18):** Forest light "is cool" (reminded them of a classic adventure game's forest);
  **Dawn "is probably the way to go"** but not round 2's sun: the turning rays out, go back to round 1's sun (a tight
  ball of warm light). Asked for "a version where instead of stats written have stat bars on the horizon". Ticked three
  bar ideas: line breaks into bars, bars rise like a skyline, health/mana as the horizon.
- **Round 3 built** (`levelup-2c-r3.html`, scratchpad c2-r3.js on top of c2-r2h.js; sounds R2C7): one Dawn base
  (`dawnScene`: night to morning, grey 19 shatters at the clear, round 1's sun 1.35x with LEVEL 20 at 84 px, the 20
  shows from the clear only). A written line (reference); B the horizon snaps into 7 segments (Health, Mana, five
  stats) that thicken to 14 px bars and fill centre-out, stat fill = gain / biggest gain, "+N" above, talent in gold
  under; C upright bars stand out of the horizon (4 each side of the sun, lit on the sun side, height by gain, gold
  talent bar); D the horizon is two long bars (Health green over Mana blue) filled by the running light from the
  centre, the five stats + talent hang under as ticks of light (length by gain).
- Critic on round 3, fixed: Health/Mana bars were always full next to gain-scaled stats (read as decoration) -> B/C
  scale Mana against Health, C puts them wider on the outer ends with the stats capped lower, D fills them to the old
  value (dim) and the dawn light adds the gain as a bright piece at both ends; B bars 19 px with a gold talent piece
  (no text line), a low tone in the split chime; C names 14 px, longer hold; D bars 10 px with a 2 px gap, labels on
  one row (no ragged zig-zag), a flare and a low knock as each tick drops, both bar labels above the ends.
- **Round 3 verdict (user, 2026-12-18):** nothing locked ("the dawn is cool" but no keeper). **Restart from scratch**:
  entirely new ideas, the level is the hero, few restrictions ("I want to see your ideas"). New no's: **no punch, no
  ledger, no slot/casino**.
- **Round 4 pitch (restart, 2026-12-18):** picked Film title card, Ember gathering, Written in sand, Thaw; then (asked for
  "more ideas not in theme of a profession": Bloom = herb, Molten pour = smithing were out) Summit, Wind through grass,
  Lighthouse sweep. Not picked: Prism, Stone monument, Misted glass.
- **Round 4 built** (`levelup-2c-r4.html` T/E/W/I, `-r4b.html` M/G/H; scratchpad c2-r4.js, c2-r4b.js, c2-r4foot.js;
  sounds R2C8/R2C9): T letterbox bars, a grey "Level 19" title flickers and cuts to black, the 20 slams in (bars jolt,
  5 px gold underline, 16 px lens streak), credits line; E 110 embers rise from the bottom corners and leave coals that
  build the 20 left to right, it catches into a flickering coal-orange 20 with a heat column; W a stroke traces the 20
  into the sand (dashed stroke along the glyph), a wave reaching furthest over the number, the grooves left full of
  bright sky-water; I the 19 in a rough frosted ice block, three cracks, chunks tumble and slide on the ground, the 20
  warms from icy blue to gold with an ice rim on the shaded side, drips; M mountains in parallax, the view climbs, the
  20 on a snow-capped summit with a low note and a snow puff; G a gust across a field of grass, the stalks inside the
  20 stay pressed and glow gold; H dusk, a lighthouse beam sweeps over a dark 20 (gold where it lies), returns and
  locks on. Stat line now 18 px on a soft dark band (phone). Critic page 1 fixed: same gold ending everywhere -> each 20
  keeps its material; film had no contact; embers too small, crossing trails, rising through the character; sand
  "writing" was a wipe and the wave a straight fog line (now one broad reach, no scallops); ice block a UI rectangle,
  hard light rod, high crack pings.
- Critic on page 2, fixed: the same gold ending again -> Summit's 20 is snow-ice white (warm on the sun side) seated
  on the snow cap, the range jolts at the stop, bigger snow puff, ridge strokes only near the cap, stats lower; Grass
  got a warm sky, horizon line and low sun, 3-3.6 px blades, the whole 20 flattens at once (dark) with a chaff puff on
  the press thump, then turns gold; Lighthouse: warm violet dusk over a sea (no starry night), a plain tower at the
  source, warm lamp beam, dust only in the beam (7 px), the lock clamps with a jolt and the light cracks out of the
  20 from its centre (lamp-white). Open: the turning beam is near the disliked turning rays (ask).
- **Round 4 verdict (user, 2026-12-18):** "these don't read very good, they would need A LOT of work to be final
  products"; best were Film title card and Ember gathering. **Cinematics feel "a little overboard"**: the user is
  not feeling a separate cinematic any more; idea instead: "crank up the level up moments" (2b) on tenth levels.
- **New direction (user, 2026-12-18): "2b, but bigger" on tenth levels** instead of a separate cinematic scene ("it
  doesn't necessarily have to be more effects, the whole moment can be changed and/or added on to"; the stat sheet
  "depends on the mockup"). Pitch picks to build (six = two pages): **Ember strike** (embers instead of coins strike
  the bars' edges, the frame's level burns orange into 20 then cools to gold), **Title strike** (after the pumps a big
  LEVEL 20 strikes onto a thin band beside the frame with a deep hit, then slides into the frame's level), **Decade
  pips** (six pips 10-60 under the frame, earlier ones light, the new decade strikes in on the last pump),
  **Overflow** (health/mana fill past their ends on the last pump and the overflow draws the stat sheet's sides in
  light), **Frame tier-up** (the frame border cracks and re-forms brighter/thicker for a few seconds), **Afterglow**
  (the frame keeps a warm ember glow + thin gold edge ~30 s after). Not picked: Screen-wide wave, Second wave.
  Base for every option: the locked Z Edge strikes (`levelup-2b-r14.html`) + the locked stat sheet
  (`levelup-2b-stats-final.html`), copied unchanged; each option changes or adds to it.
- **Tenth level, round 1 built (2026-12-18):** `levelup-2b-tenth.html` (A locked, B Ember strike, C Title strike,
  D Decade pips, E Overflow) and `levelup-2b-tenth2.html` (A, F Frame tier-up, G Afterglow); source scratchpad
  `t10.js` (makeX = makeT with hooks: M bars part, lv, inner on the frame, post over the sheet; sounds R30S),
  `buildt10.sh <out> <page>` splices it into a copy of levelup-2b-stats-final.html with the level as 19 -> 20.
  Critic fixes: B embers in two tight streams next to the frame, bigger orange hit flares, the burning 20 at ~1.75x;
  C band fades as the 20 leaves, the 20 stays big until 70% of its flight; D wider glowing 10->20 line, labels
  moved left, gap to the sheet; E thicker streams and drops, own ending (the talent row lights blue/green, streams
  fade; no gold border); F pieces jump 15-25 px and turn, then snap back; G no gold edge, a warm ember bed under the
  frame + 1-2 big embers, a flare on the sheet's thunk. Critic's favourite: C, then F. Open questions: C's band
  spot (right of the frame is where the target frame sits), G as a tail for any winner, sheet changes.
- **Tenth level, round 1 verdict (2026-12-18):** no keeper; "the past few mockups were playing a little too safe as
  addons rather than dramaticizing the lvl up moment". Ember strike: the IDEA is liked (the gold coins change), not
  how it's done; on tenth levels make it dramatic, e.g. the bars get **pelted with meteors** instead of coins, with
  much bigger impact effects on the health/mana bars' borders. Decade pips: the idea liked, but "too detached"
  (a column under the portrait); it must attach to the moment. Not commented: C, E, F, G. Next: bold whole-moment
  pitches (checkboxes), Meteor strike built as named.
- **Tenth level round 2 picks (2026-12-18):** big moments **Meteor strike** (named: meteors pelt the bars instead of
  coins, heavy impacts on the bars' borders), **Collapse & blast** (the frame crushes toward the portrait, then blasts
  back out with a shockwave and debris off the bar borders), **Eruption** (the bars boil, cracks split their borders,
  they burst spewing molten chunks that rain back and fuse them whole). Not picked: Level crash, Hammer blows.
  Decade pips joined to the frame: **Sheet's top edge**, **Rivets on the rim** (pips in the frame's bottom border,
  the new one driven in, the sheet hangs from them), **Sheet hinge** (the sheet swings open from the pip row),
  **Top crest** (pips along the frame's top edge, the new one drops in on the last hit). Not picked: on the bars,
  pips are the hits, on the level badge, pips form the number.
- **Tenth level round 2 built (2026-12-18):** `levelup-2b-tenth-r2.html` (A, B Meteor strike, C Collapse & blast,
  D Eruption) and `levelup-2b-tenth-r2b.html` (A, E sheet-edge track, F rivets on the rim, G sheet hinge, H top crest);
  source scratchpad `t10r2.js`, built by `buildt10r2.sh`. makeX hooks added: pf (frame props), xf (scale frame + sheet),
  sxf/sover (sheet transform/overlay), under, jolt. Critic fixes: B heavier hits (7 px down, 14 for the last), some on
  the seam above the mana bar and both right ends, the last flash capped so the 20 stays readable; C squeeze cut to
  0.8 s with every 4th streak a hit, a blast of its own (the bars' light flies off sideways + a flat shockwave), stats
  count after; D bars drop only to ~60%, a lighter wash, cracks kept off the centre text with dark edges; pips r 12
  with 11 px numbers, F's 20 driven in sideways along the rim (not dropped like H) and the sheet hanging 22 px lower on
  8 px struts, H's crest above the edge clear of the name. Critic's pick: B; pips: H then E. Pips still play on the
  coin moment (open question: pair them with the picked big moment).
- **Tenth level round 2 verdict (2026-12-18):** "the meteors are cool", wants variations on them. Eruption: "VERY
  interesting... not the erupting gold parts but the health and mana exploding out and then re-filling the bar", but a
  concern: with non-default bar art (other unit-frame addons) it "would probably not work at all". C and the pips
  (E-H) not commented.
- **Round 3 picks + frames (2026-12-18):** meteor variations to build: **Meteors burst bars** (each hit knocks a piece of
  health/mana out, the last one blows the bars apart, the pieces rain back and refill) and **Volleys** (3, 5, 8, each wave
  with a pump). Not picked: One colossal meteor, Lodge & detonate. Custom frames: our own copy of the bars over the
  game's during the moment, a fixed-spot fallback "probably best", but players can move/resize the frame and bars, so
  the effect must follow the frame's real place and size; effects that rely on the default Blizzard frame may simply
  be switched off when it can't be done ("the trade off for someone using many addons"). Next: eruption ideas (the
  health/mana bursting out and refilling, without the gold parts) pitched as whole designs.
- **Round 3 picks, continued (2026-12-18):** eruption ideas: **Shatter & rebuild**, **Geysers**, **Spill & pour back**
  (not picked: Inflate & pop). And the user liked how D Eruption's burst works (chunks out, rain back, the bars refill),
  only not its lead-in (the boil and cracks): new lead-ins to build before that same burst: **Coins overcharge** (the
  locked coins pack the bars until the last bursts them), **Heartbeat** (beats faster and harder, the last bursts),
  **Level slam** (the 20 rises and slams onto the bars). Not picked: Overfill. Meteors burst bars is the fourth lead-in.
- **Tenth level round 3 built (2026-12-18):** `levelup-2b-tenth-r3.html` (A, B Meteors burst the bars, C Volleys,
  D Coins overcharge, E Heartbeat) and `levelup-2b-tenth-r3b.html` (A, F Shatter & rebuild, G Geysers, H Spill & pour
  back, I Level slam); source scratchpad `t10r3.js` (r3snd.js + r3head.js + t10r3body.js), `buildt10r3.sh`. Shared
  `eruBurst` = round 2's liked burst (30 chunks, the bars drop and refill as they land, fuse chord, ember finish);
  `meteorGen(plan)` = the meteor kit. Critic fixes: meteor flashes capped (.55, white .45, 150 ms) so the bar text
  shows; volleys from three sides (upper right, above, upper left); D swell at most 2.5 px; E four beats, the frame
  punch is the beat (no swell, no red disc); F uneven glass triangles thrown sideways, no hang (back after 0.3 s);
  G no boiling spots in the lead-in, taller wider fountains; H pools moved right of the sheet; I rise 0.22 s. Critic's
  pick: B, then D. Open: a short white-out at the burst ok?
- **Tenth level round 3 verdict (2026-12-18):** "try meteors again but without the breaking" (no notches), and the last
  meteor knocks the health/mana out; "retextured to only health for no mana classes"; "the whole bar get knocked out
  not just half of it" (the burst empties the bars fully, then they refill). Other options not commented.
- **Tenth level round 4 built (2026-12-18):** `levelup-2b-tenth-r4.html`: A, B Meteors knock it out (12 meteors, no
  notches; the last, 2.2x, knocks the whole fill out: the full-width fill lifts off as one slab for 0.4 s and breaks
  into 36 solid bar-coloured chunks, the bars at zero with "0 / 1,101", the numbers counting back up as the chunks land),
  C the same for a class without mana (health only, green chunks, the second bar left at "0 / 100", the sheet without
  mana). Source scratchpad `t10r4.js` (r4head/r4kit/r4body), `buildt10r4.sh`. Open: hide the rage/energy bar during
  the moment, or leave it?
- **Round 4 fix (2026-12-18):** the chunks had been changed to solid rectangles on the critic's advice; the user hadn't
  asked ("i didnt ask to change those"): round 2's glowing chunks with trails are back. The rest of round 4 stays.
- **Tenth level, rethink (2026-12-18):** no "since level 10" recap (time/kills/quests): it fails for players who install
  mid-way. The user is torn between a bigger every-level moment and a cinematic; leaning "meet halfway": the level-up
  upsized halfway to a cinematic, or a slightly downsized cinematic; "the 10th lvl moment to feel special, like a big
  accomplishment, and lots of dopamine"; "most down for the highest dopamine effects". On round 4's meteors: "i do
  really like it" but "not really different enough for a big 10th lvl gain ... not big/different enough for a player
  to remember it and expect it for the next 10th lvl milestone. Overall what we have feels forgettable". Rarity argues
  for a big moment (days between milestones after 30).
- **Tenth level, cinematic first (2026-12-18):** "lets focus on the cinematic moment FIRST then we can focus on the
  presentation of stats/info". A signature halfway-to-cinematic moment (whole screen a few seconds, lands on the frame).
  Picked to build: **Screen-wide meteor**, **Gold downpour**; wants more ideas. Not picked: The number lands, Milestone
  ladder (as a design). Framing OK: dim the world, waits for combat (the screen part), grows per milestone; fanfare
  depends on the moment.
- **Cinematic round 1 built (2026-12-18):** `levelup-tenth-c1.html` (whole game screen, no stat sheet yet; source
  scratchpad `c10body.js` + r3snd/r4head/r4kit, `buildc10.sh`): B Screen-wide meteor (world dims, a colossal meteor
  crosses the top of the screen from the top right corner, crashes into the frame: screen shake, a shockwave past every
  edge, debris across the screen, the bars knocked out and refilled with round 2's glowing chunks), C Gold downpour (a
  gold band along the top, ~190 coins pour down over 2.3 s and swoop into the bars, the bars swell, then burst empty and
  refill), D Supernova (light streaks in from every edge, the frame crushes to half size, a white point, then a blast:
  screen flash, two rings past the edges, the bars sweep full), E Coin geyser (the bars erupt ~170 coins for 1.6 s that
  arc over the screen and bounce along the bottom). Checked in motion and stills; the mockup-critic agent was not
  available this time (own review: meteor made bigger on approach, ring halos lighter).
- **Tenth level, ideas not tied to the frame (2026-12-18):** the user asked for ideas not tied to the player frame/bars.
  Not picked: Fireworks, Lightning storm, Edge firestorm, Confetti cannons, Screen shatter, War banner drop, Medal slam,
  Bonfire rise ("more ideas"); Camera orbit, Chapter card, You cheer, Milestone unlock, Game's achievement, Mega level
  number. **Picked to build: Hero portrait (a big 3D model of your character rises mid-screen and cheers), The UI
  celebrates (a wave of light over the whole UI: buttons hop, bags, minimap, bars, ending on the XP bar), Gold flood
  (liquid gold surges up from the bottom, drains into the XP bar), Treasure hoard (gold pours into a growing pile at
  the bottom middle).** ("normal UI ideas" meant normal mockup ideas, not UI-based ones.)
- **Round 2 built (2026-12-18):** `levelup-tenth-c2.html` (scratchpad `d10body.js` on c10lib, `buildd10.sh`), whole
  screen with a minimap and bag slots added: F Hero portrait (stand-in figure for the PlayerModel: rises, turns, cheers,
  ring + sparks, "Level 20"), G The UI celebrates (frame hop, minimap pulse, 12 action buttons pop left to right, bags
  jingle, XP bar flashes gold all at once + "Level 20"), H Gold flood (gold surges to 36% of the screen, rocks, drains
  into the XP bar), I Treasure hoard (140 coins pour from a gap at the top into a growing pile, a huge coin crowns it),
  **J Ten levels of loot (the user's idea, 2026-12-18): a loot rain of everything picked up since the last tenth level
  (fountain from the ground, "Level 10 → 20: 47 items" counting up, items stream into the bag one by one, the best drop
  last at 3x with its rarity arrival and name).** Install mid-way = a smaller rain; evens out by the next milestone.
- **J parked (user, 2026-12-18):** "maybe we can add this as an option later once we rework loot rain". J is not a
  candidate for this round; it comes back as a tenth-level option with the loot rain rework (the remaster, STATE.md
  Priorities). Round 2 is judged on F-I; round 1 (B-E) still has no verdict.
- **Heartbeat supernova (the user's idea, 2026-12-18):** "a 'heartbeat' supernova and with the added health/mana getting
  shot out and back in". Checkboxes: heartbeat = beats before the blast; bars = blasted out as glowing chunks AND bars
  stay / only light flies ("ticked multiple just to see how it would work"), so two variants. Page
  `levelup-tenth-heart.html` (scratchpad `h10body.js` on c10, `buildh10.sh`): D Supernova unchanged for comparison;
  three lub-dub beats at BLOW+.3/.85/1.32 (frame squeezes to .84/.68/.52, bars whiter, the dark lifts on each beat, a
  thin ring out per beat, deep thump sounds X.lub/X.dub), the blast at BLOW+1.75 as D. **K chunks**: 64 glowing chunks
  (the round 2 look) flung across the screen, hang and shimmer, stream back from +1.0 to +2.2 s, bars refill and count
  up. **L light**: bars stay full; 38 green/blue ribbons loop out across the screen and curve home, a chime climbing a
  scale, each landing raises max health/mana (1,042 → 1,101).
- **Heartbeat on the XP bar (user, 2026-12-18):** "Lets do K on the XP bar instead... since the bar is now empty they can
  continue to fade off or some other interaction... to afterwards display the stats and level info". Checkboxes: chunks
  after = Fade off, Rain onto the action bar; info = Mid-screen title, Locked stat sheet on the frame. Page
  `levelup-tenth-xpheart.html` (scratchpad `x10body.js`, `buildx10.sh`): the full XP bar beats three times (fill crushes
  to the middle, swells per beat, flat ellipse rings), blasts at HT; its fill flies out as purple chunks, the bar stays
  empty until the info, then the new level's XP grows in. M fade + title, N fade + stat sheet, O action bar rain + title,
  P rain + stat sheet. Title = "Level 20" slam (serif) + four gain lines (talent in gold); sheet = 2b option A started at
  HT+1.5. Note: on tenth levels this replaces the Rewind turnover.
- **Tenth-level title screen, pitch 1 (2026-12-18):** the user wants "a very satisfying stat TITLE sheet... like we did
  with the small stat sheet"; the XP bar animation is undecided ("gonna think on it"). Pitched Hammer stamps, Odometer
  drums, Combo counter, Equalizer pillars, Shockwave push, Tile slam grid, Big typewriter, Glass break. Verdict: only
  **Big typewriter** ticked; "Most of these are options ive turned down and stop suggestion odometer and hammer", "Not
  very impressed with the above suggestions". Framing: no opinion. Next pitch: new mechanisms grown from the locked
  small sheet, none of the rejected ones (memory no-repeat-rejected-pitches).
- **Title screen, pitch 2 (2026-12-18):** picked **Hairline columns** (two tall gold light columns frame the title, each
  slammed gain flares both at its row's height, the biggest widest and breathing), **Snap cascade** (letters of Level 20
  snap in one by one, then rows as a fast wave, ticks climbing a scale, gains slam last), **Edge gauges** (health up the
  left screen edge, mana up the right, thin and tall; their fronts strike as each stat counts), **Sheet drops from the
  20** (the 20's underline becomes the glowing gold edge pulling a dark panel down; the small sheet's opening at title
  size). Not picked: Gauge sweep, Chunks become numbers, Gains feed the 20, Champion first. With Big typewriter: five
  options = two pages.
- **Title screen, round 1 built (2026-12-18):** `levelup-tenth-title.html` (T Big typewriter, H Hairline columns,
  S Snap cascade, D Sheet drops from the 20) and `levelup-tenth-title2.html` (E Edge gauges, R the XP-heart page's title
  for comparison). All play after big moment M (chunks fade off); a "Skip to the title" box (on) starts at the title.
  Sources kept in `docs/mockups/src/` (titles.js + buildtitle.sh, which splices them into a copy of
  levelup-tenth-xpheart.html): no more scratchpad-only sources. Own checks (muted stills, 0 draw errors); fixed: H's
  inward title light lingered as a line through the 20, T's talent row on the sheet edge, S's health/mana row crowded,
  E's left gauge under the player frame. The mockup-critic agent isn't available in this session.
- **Title round 1 verdict (2026-12-18):** wrong direction: "I was expecting new design and animations for a different
  cinematic stat screen / stats presented not reusing assets". So: the tenth-level stats get their OWN cinematic look
  and motion, nothing from the small sheet (no dark panel with rows, no typewriter strikes, no slam-in gains, no lit
  hairlines, no gauges as on the sheet). Next: a fresh checkbox pitch of cinematic stat presentations.
- **Cinematic stat screen pitch (2026-12-18):** picked **Montage cuts** (letterbox, a hard cut per stat, pull back to
  a credits layout), **Ember script** (embers from the bottom corners gather into each line, it catches coal-orange and
  cools), **Dawn sweep** (horizon, a rising sun's light lights each line from the bottom up, Level 20 last),
  **Heartbeat reveal** (beats speed up, each ring from the 20 reveals the next stat), **Depth fly-through** (each stat
  rushes out of the distance past you and settles around the 20), **Kinetic type** (trailer motion graphics: giant
  words slide and lock, numbers drop, all compact into a block). Not picked: Focus pull, Radial bloom. Two pages.
- **Cinematic stat screens built (2026-12-18):** `levelup-tenth-cine.html` (A Montage cuts, B Ember script, C Dawn sweep,
  D Heartbeat reveal) and `levelup-tenth-cine2.html` (E Depth fly-through, F Kinetic type); source
  `docs/mockups/src/cine.js`, built by `bash src/buildcine.sh <out> <keys> <h1>` (splices into a copy of
  levelup-tenth-xpheart.html, after big moment M). Each takes the whole screen with its own backdrop, type and sounds
  (CNS); nothing from the small sheet. Own muted checks, 0 draw errors; fixed: montage credits and the kinetic/depth
  final layouts too small for the phone, kinetic columns touching, the dawn sun washing out the bottom lines, the
  heartbeat talent point on top of Stamina.

#### Tenth level, direction check (2026-12-19)
- Verdict on every tenth-level page so far: "none of them are really speaking to me"; nothing kept.
- Framing answers: feeling = earned milestone + quiet pride (weighty, understated). Screen size and length: unsure,
  decide once something is in game. Way forward: leaning to build the locked 2b and move on, curious what can be built
  up later. A future tenth-level round should start from that feeling, not from the old pages.
- References the user picked (2026-12-19): Souls "Victory achieved", Zelda heart container, WoW's own gold column, plus
  Persona 5 (flashy but not loud), Pokémon level-ups (satisfying, low-key) and above all **Pokémon evolution** (the long
  grind, a sudden "Oh?", the fanfare). Nothing that stays on screen. "Ideas could come from other games."
- **Quiet pride round built** (all six picked): `levelup-tenth-quiet.html` A Evolution "Oh?", B Victory line,
  C Held aloft, D Gold column; `levelup-tenth-quiet2.html` E Persona cut-in, F Approach glow. Each is the whole moment
  (no stat sheet). Source `docs/mockups/src/quiet.js`, built by `bash src/buildquiet.sh <out> <keys> "<h1>"` (copies
  levelup-tenth-xpheart.html, replaces OPTS and the world's XP bar per option, adds the QS sounds). Muted checks,
  0 draw errors. Fixes from stills: the evolution's inward dots read as a starfield (now soft rings closing in), the
  flash and the number's flight arc toned down, Souls line in a lining-figure serif, emblem and captions bigger for the
  phone, the column softer, the Persona gold band no longer leaves a block on exit, the approach wave stronger.

Quiet pride verdict (2026-12-19): **B Victory line (Souls) liked best**; E Persona "cool but pretty off theme". Overall
these lose satisfaction against the every-level 2b (Edge strikes + stat sheet), which is more satisfying in animation
and sound. Lesson: the tenth level must not drop the contact, weight and hit sounds that make 2b work.
Next (user): **a new tenth-level round built from 2b** (keep its contact and hit sounds, scale them up, each option a
different mechanism), **one option mixed with the Souls Victory line**. Why 2b works (user): the hit sounds, it shows real
gains, and it is "not short but snappy and nice impacts".
- **2b-built tenth round, picks (2026-12-19):** all four: **Ten heavy strikes** (after the coins, ten big gold bolts
  each a deep hit + pump, each lights a notch on the frame's rim, the tenth lights the 20), **Ricochet to sheet** (coins
  bounce off the bars down into the sheet; every stat point lands as its own hit, a note higher each), **Struck chord**
  (sound-led: every strike the next note of a rising scale, pumps add harmony, the last hit a full chord + bigger flash),
  **Gains strike back** (after the sheet counts, each gain flies up as a gold bolt and slams into the bars, biggest
  last). Souls mix: my recommendation taken, **Gains fill the line** (the band + LEVEL 20 mid-screen, the sheet's gains
  fly up and slam into the line under it).
- **2b-built tenth round built (2026-12-19):** `levelup-tenth-2b5.html` (A locked, B Ten heavy strikes, C Ricochet to
  sheet, D Struck chord, E Gains strike back) + `levelup-tenth-2b5b.html` (A, F Souls line, gains fill it; whole
  screen). Source `docs/mockups/src/t10b.js` + `buildt10b.sh <out> <keys> "<h1>"` (copies levelup-2b-tenth.html; adds to
  makeX: o.gap (slower counting), o.jolt (extra frame kick), o.mute (silence locked sounds an option replaces)).
  Fixes from stills: B thicker bolts and notches; C smaller landing flash (it hid the number); D softer last flash and
  ring (it whited out the bars); E the "+N" lifts from the real gain spot, bigger; F the gains fly down the left and
  sweep in under the title (they crossed it), bigger line. Checked muted at 3 dt, no errors; no critic pass, sound
  not heard.
- **Super-dopamine tenth level, picks (2026-12-19)** (user: "What if we have a super dopamine option for every 10 lvls?";
  the 2b5 round's verdict not given yet). Picked all but Legendary level: **Overload** (2b's charge past full, the frame
  erupts, three waves of hundreds of coins from every screen edge, each a heavier pump, a double-size sheet where every gain
  hits), **Hit-stop** (the last wave lands on a freeze-frame, colors drained for a quarter second, snaps back gold with the
  biggest hit; the gains blast out of the frame), **UI drum roll** (every Blizzard frame on screen takes a gold hit in a
  fast run toward the player frame, a drum hit each, building into 2b at full size), **Gold fever** (about 20 s after the
  ding where kill/XP/loot effects go gold and hit harder, a fever timer burning down on the XP bar), **Chain bolts** (each
  gain a gold bolt chaining across the action buttons, then slamming into its row), **Fanfare riff** (sound-led: rising
  fast hits, each a screen-edge flash landing one gain, a held chord on the talent point), **Unlocks slam in** (what the
  level unlocks: talent point, spell ranks to train, the mount at 40/60, as icons slamming in). Not picked: Legendary
  level. User note: **"not just some more effects on the stat sheet but a super cracked out version"**: each option is a
  wild whole-screen version, not the 2b sheet with extras.
- **Super-dopamine round built (2026-12-19):** `levelup-tenth-super.html` (A locked, B Overload, C Hit-stop, D UI drum
  roll, E Chain bolts) + `levelup-tenth-super2.html` (A, F Gold fever, G Fanfare riff, H Unlocks slam in), all on the
  whole game screen. Source `docs/mockups/src/t10s.js` + `buildt10s.sh <out> <keys> "<h1>"` (copies levelup-2b-tenth.html;
  adds to makeX: o.pre (extra game UI drawn under the frame: minimap, chat, bags, target frame in D), o.warp (remaps the
  locked moment's time: the hit-stop freeze, the drum roll's 1.5 s lead-in), o.noSheet (B C D E G draw their own big gains
  instead of the 2b sheet), o.mute, o.jolt). Fixes from stills: B and D/G value and +N spread apart (they touched on the
  pop), C's gains as two lines on a wider arc (they overlapped), E's sheet and bolts bigger (read small on the whole
  screen), F's nameplates, coin pops, orbs and timer bigger, G's last edge flash softer, H's icons bigger and higher (the
  labels hit the XP bar). Checked muted at 3 dt, no errors; sound not heard, no critic pass.

- **Super-dopamine verdict (2026-12-19): Overload is the direction**, but the stat screen must be "just as polished and
  satisfying as the normal version" (the super round's double-size rows weren't). Picks from the checkbox pitch:
  build-ups Coin storm (the built one), Overflow, Collapsing rings (UI surge not picked); stat screens Grand sheet, Gauge
  sheet, Coin-fed rows, Before and after (all four).
- **Overload round built (2026-12-19)**: `levelup-tenth-ovl.html` (page 1, the build-ups: B Coin storm, C Overflow,
  D Collapsing rings, all ending in the Grand sheet) + `levelup-tenth-ovl2.html` (page 2, the stat screens after the
  Coin storm: E Grand sheet, F Gauge sheet, G Coin-fed rows, H Before and after). Source `src/t10o.js` (on t10s.js lines
  1-40) + `src/buildt10o.sh`. The stat screen is one panel mid-screen (560 wide): a "Level 20" header opening from its
  center, the body growing down with the locked sheet's glowing edge and bump, health/mana gauges, rows 44 px, lit side
  hairlines on the biggest gain, the talent row stamped in after one more grow. Fixes from stills: the rings started
  off screen (r0 1300, u^2), the talent row dropped across Spirit (clipped, 26 px drop), sheet widened. Muted checks ok
  on both pages; sound not heard, no critic pass (agent unavailable).

- **Overload round verdict (2026-12-20)**: still iffy on the stat sheet (diagnosis checkbox: "Not hitting hard": the
  gains don't land as hard as the build-up; not menu-like, not slow, not the place). The coins are cool; the user wants
  different coin variations, "your ideas, no restrictions" (e.g. coins pulled in, ember exploding, a few pulses and
  fading). Picks: Gravity pull, Ember burst, Blow out snap back, Ribbon streams (not: Fading pulses, Fountain, Spin-up,
  Molten pour).
- **Coin variations built (2026-12-20)**: `levelup-tenth-coins.html` (A locked, B Coin storm for comparison, C Gravity
  pull, D Ember burst, E Blow out snap back, F Ribbon streams; each keeps the locked every-level sheet, the stat screen
  is its own round). Source `src/t10c.js` (on t10s.js 1-40 + t10o.js minus OPTS) + `src/buildt10c.sh`. Fixes from
  stills: E's coins bunched near the frame (now spread evenly round the screen edge), F's streams too thin (rate x2.3,
  wider, from top-mid/top-right/bottom-right/bottom-left), D's last burst too small. Note: `__film` times are page
  time (lt + .55). Muted checks ok; sound not heard.
- Next for the sheet: make the gains hit as hard as the build-up (pitch as checkboxes after the coin pick).

### Tenth level: whole-scene rounds (2026-12-20)
- **Coin variations verdict**: Gravity pull and Ribbon streams cool, but "nothing's quite landed because everything has
  been variations of each other". The user wants the charge-up redesigned per scene too (not 2b's coins + a new finale;
  not always charge-then-explode) and a differently designed show of the level and stats. **These may be the last
  rounds: if no direction lands, ship the level-up as is and circle back or cancel.** Go all out: whole cohesive
  scenes, full polish, add-ons, flair (memory whole-scene-pitches).
- **Rules agreed (checkboxes)**: tenth level only (every level keeps 2b); touch only the player frame, the XP bar and
  free screen space (no action bar etc.: each needs guards for other addons); stats: every gain + health/mana + talent,
  highlights-first allowed; length whatever fits; dimming depends on the scene; where the gains settle: the scene
  decides; each scene one material, the level and stats shown in it (cohesive, not effect after effect); process:
  every scene built finished (flair + sound), then named refinement/add-on menus on the picks. The user wants 8+ scenes.
- Rejected in the pitches: Spotlight stage (a lighthouse-like scene looked bad and uncohesive before), Golden tree (wants
  a mythical world tree), Still water (too much screen; wants compact water), Circuit, Fuse line, Victory band, and the
  first-set one-liners not picked (Pillar, Arc lightning, Prism, Coin mosaic, Forge pour, Ladder, Echo levels, Rising
  tide, Pulse echoes, Engrave).
- **The 11 picked scenes** (beat sheets as pitched, in the session's AskUserQuestion previews; summary here):
  1. Loom of light: shuttle sparks string taut threads to the screen edges, the weave frames a panel, LEVEL 20 in thick
     thread, taut thrum; rows woven, +N = a knot cinched; talent knot; unravels into the frame. Plucked strings.
  2. Gravity well: a dark lens on the bars, 19 sucked in, the screen's light/motes/coins pulled in (slow then fast),
     silence, release boom; 20 flung out then slotted; rows thrown out on arcs, catch beside the frame; pulled back.
  3. Magnet sweep: gold dust over the screen, a vertical line sweeps right to left gathering a crest, crashes into the
     frame, splash coins form 20 and rain into rows (a breaking wave); a return sweep wipes them.
  4. War drum cadence: boom . boom . boom-boom . BOOM, each beat a drum-skin ring + a gain landing on the beat; a roll
     on the XP bar notches; LEVEL 20 drops on the final strike; talent on the echo beat; taps out.
  5. Lantern rise: eight lights lift off the XP bar notches, float up, burst open with weight into gains; LEVEL 20
     highest; drift back into the frame. The calm one.
  6. Unchained: seven light chains latch onto the frame, strain (heat, vibration), snap one by one freeing gains; the
     thickest frees LEVEL 20; links bounce and dissolve.
  7. Victory slashes: six fast slashes leave seams that split open with **embers and effects leaking out** (user note),
     a gain inside each; a big X reveals LEVEL 20; a last cut drops the talent; seams heal shut.
  8. Ribbon rivers: four ribbons anchor the frame to the corners, coins flow in to a flood, snap; ribbons spring out and
     lay down as rows (coins tumbling off the ends); retract like tape measures.
  9. World tree: roots grip the XP bar, an ancient trunk surges up, a glowing canopy; one great branch reaches the frame
     and feeds it (health/mana, seed-lights per stat); the canopy heart opens LEVEL 20; a golden seed rolls down for
     the talent; gold autumn, sinks back.
  10. Wellspring (compact, under the frame): a pool, the spring bursts; surges carry each gain up, crown, it floats on
      the pool; the tallest surge carries LEVEL 20; calms and closes.
  11. Water orb (compact, beside the frame): droplets merge into a wobbling sphere; gains rise inside, refracted; it
      swells and bursts; LEVEL 20 left in the air, gains drop as rows; evaporate into the frame.
- Pages: 1 = 1-4, 2 = 5-8, 3 = 9-11 (`levelup-tenth-scene1/2/3.html`), each scene drawn from scratch on a bare frame
  (no 2b coins/charge), sources `src/t10w*.js` + `src/buildt10w.sh`.
- **Built 2026-12-20, all three pages sent, verdict waiting.** Build: `bash src/buildt10w.sh levelup-tenth-sceneN.html t10wN.js "<h1>"` (inc = t10s.js 1-40 + t10w.js, the bare-frame harness makeW with gainRow/thr/qb, + the page; sound maps T6S base, T7S page 1, T8S page 2, T9S page 3 merged as TPS). All `__checkAll` ok at 3 dt. Fixes from stills: Loom warps dim after the thrum and the rows get a dark backing; Gravity well 20 hangs at (760,170); Magnet sweep crest glow; War drum rows bigger, notches brighter; Victory slashes seams have dark cores with hot rims (gains readable), seams spread so none overlap, LEVEL 20 drawn over the talent cut; World tree branch thicker, LEVEL 20 on a dark halo; Wellspring bigger rows, the level jet beside them; Water orb bigger, rows land bottom-first. Names that clashed with the base: pop, sq, run (now bmp, sqz, lrun); thr and qb live in t10w.js.
- **Whole-scene verdict (2026-12-20): Gravity well and Wellspring liked best; all felt "a little sloppy".** Wanted: Gravity
  well heavily cleaned up and polished, a really polished stat sheet (every sheet so far was rows or text), a better pull,
  and a much better interaction with the health/mana bars: real hits like the every-level coins pelting the bar edges
  (impacts, shockwaves, the ember finale).
- **Gravity polish round, picks via checkboxes:** pulls Space bends, Three yanks, Clean up the current; bars Drained then
  slammed, Squash and kick, plus hits Infall strikes, Ricochet gains, Yank pounds; sheets Character card, Growth bars,
  Stat medallions; add-ons Shockwave warp, Stats sucked back. Combined as three whole scenes (recommended, picked).
- **Built `levelup-tenth-gravity.html`** (src `t10g.js`, `buildt10w.sh`; sounds T10S): B Space bends (a real tile warp of
  the world toward the well + bent grid lines, bars drained from the ends into the well, slammed full from the middle
  with overshoot and end hits) -> Character card (crest the 20 slots into, gauges fed by +59/+35 flying from the bars,
  flipping stat tiles with old > new and gain pills, a gold talent medallion); C Three yanks (fixed-speed lurches, the
  bars pounded each time: flash, ring, embers, the frame squashing; the release kicks it out) -> Growth bars (twenty
  level pips, gain blocks fired out of the well and slammed onto each bar's end, values counting); D cleaned pull
  (spinning coins, strikers hitting the bar edges with bulges into the well, bars heating) + ricochet pieces striking the
  frame's edge -> Stat medallions (LEVEL 20 title, health/mana bows, five medallions in a smile, talent medallion). All:
  shockwave warp on the release (shared warpWorld, ~4 ms/frame), the sheet sucked back into a reopened well at the end.
  makeW got an `xf(t)` hook (a transform around the frame). Verdict waiting.
- **2026-12-20: Gravity polish verdict.** Sheets: B Character card and C Growth bars both good, polish both (B: numbers
  count up from 0 and "burn/grind" up; C: really cool bar animations, stats not green, e.g. yellow). Animation: no black
  hole on the bars, no spinning coins, no bending space; go toward B's siphon (draining), e.g. an implosion where sparks
  blow out, hold, then are sucked back in. **The bar impacts are not as satisfying as the every-level moment.**
  Picks (checkboxes): siphons Breath in + Siphon from the screen; hits every-level recipe bigger, crescendo barrage,
  heavy strikes; card: heat count, burned-in borders, forged crest, card shine and weight; bars: charged fill, molten
  bars, bar pulse and ripple.
- **2026-12-20: Siphon round BUILT: `levelup-tenth-siphon.html`** (src `t10h.js` on top of `t10g.js`; buildt10w.sh now
  takes `a.js+b.js`, dropping OPTS/TPS from all but the last). Hits reuse the locked edge-strike recipe (hitAt /
  strikeFly / edgeLights: flash, lit edge piece, bounce sparks, tink, bars swelling gold); heavy strikes (w>1.5) add a
  ringPump each and a frame kick away from the hit. Release at 3.0: bars flash white, double shockwave, ember finish;
  the 20 flies out of the bars to the sheet. Sheets flow back into the bars (no well).
  B Breath in (80 sparks blown out, hang, pulled back farthest first, every-level hits x80, pumps) -> card;
  C Breath in, heavy (cloud gathered into ten clumps, ten heavy bolts on a beat) -> growth bars;
  D screen-edge streams, crescendo (drumroll of ticks rising in pitch, then three heavy slams) -> card;
  E screen-edge streams, 80 every-level hits -> growth bars.
  Card: drops in with weight, crest heats from iron to white then gold, numbers grind up from 0 hot orange with embers
  and a clink then cool to white, tile borders burn in like fuses, talent medallion in the sixth tile slot, a slow
  glint. Growth bars: stats gold, charged fill from 0 with a white-hot front, molten gain blocks cooling to a lighter
  tint, a pulse back along the bar, neighbours shiver, the biggest jolts the panel. Checked (all ok at dt 1/60 and .05,
  LP 0), stills fixed (cloud kept off the top edge, talent out of the tiles' way, gain tint). Verdict waiting.
- **2026-12-20: Siphon round verdict.** "Getting closer": the stat sheets (card, growth bars) are a good direction; the
  sparks/power animation went backwards: busy, not punchy; hits weaker than 2b; a smaller moment/area. Wanted: new
  scenes (not necessarily sparks or embers) with effects spanning the screen (the frame stays put). Rejected pitches:
  Center stage, Ten echoes, Bars reach, Camera punch-in, XP bar overflow, Meet in the middle, Frame dive, Molten flood,
  Closing frame, Perimeter run, Corner flare. Picked: Light tide, Three beams, Wellspring bigger, Bank shot, Chain
  eruption, Burst rays, Pulse cannon, Crossfire.
- **2026-12-20: High-impact round BUILT: `levelup-tenth-impact1.html` (B Light tide -> card, C Three beams -> growth,
  D Wellspring bigger -> card, E Bank shot -> growth) + `-impact2.html` (B Chain eruption -> card, C Burst rays ->
  growth, D Pulse cannon -> card, E Crossfire -> growth)**; src `t10i.js` (shared heavyHits + page 1) and `t10j.js`.
  Every bar hit (heavyHits): the contact holds HS 0.07 s (white flash, the screen lit), then a burst back off the struck
  side, a shockwave pump, ringSparks, the struck side lit end to end, the bars' fill stepping up per hit, the frame
  shaken and shoved away from the side (side 'c' = struck from inside: whole outline). Release at 3.0 (release2, or
  releaseWater for the Wellspring), the 20 flies to the sheet, the sheet flows back into the bars. Checks ok (dt 1/60,
  .05, LP 0); fixed from stills: tide wall banding and stepped fade, beam halo hard edge, jet trail beads, thin jets,
  grey haze from many hits (washK), small cannon orbs, the last rays over the panel. Verdict waiting.
- **2026-12-20: High-impact verdict.** Ricochet (Bank shot) and Crossfire liked as ideas but "still kind of low impact";
  scenes don't read as scenes ("a scene means all parts interact", not things popping up one after another). Ricochet:
  faster and faster to blindingly fast, after-image lines, a freeze, start from the level number, end slamming the
  nameplate with echoing shockwaves. Crossfire: slow shots building into heavy gunfire. Impact = sound, impact
  animations, impact frames, and not being afraid to change the animation (stop reusing the same assets).
  Picked (all): Ricochet Light-speed freeze, Bullet time, Multiball, Echo replay; Crossfire Barrage, Overheat,
  Four-side drumline, Return fire.
- **2026-12-20: Ricochet & Crossfire round BUILT: `levelup-tenth-rico.html` + `levelup-tenth-cross.html`** (src
  `t10k.js` = the new impact kit + Ricochet, `t10l.js` = Crossfire; built on t10g/h/i). A new kit, none of the 2b pieces:
  anime hit spikes (straight white spikes, gone in 0.2 s), black/white impact frames with radial lines and the frame as a
  silhouette, a shock band racing through the bars' fill and back, the frame squashing (xf) and shoved away, chromatic
  echo rings (red/white/cyan), speed lines, capsule bolts with after-images, whole-screen shake (the canvas copied onto
  itself), tracers + muzzle spikes + gun-line edge glows + bars heating gold/orange/white + smoke for gunfire, IK.* sounds
  (slam with echoes, bounces climbing in pitch). Each scene builds its sheet: its projectiles (bolts, echo rings, tracers,
  arcs) land each stat at the sheet's own reveal times (sheetTargets; NOFLY turns off the growth panel's own flights,
  except Overheat). Checks ok (dt 1/60, .05, LP 0); fixed: card showing before the slam, oversized bounce spikes, thin
  gunfire (now both sides every ~0.03 s). Verdict waiting.
- **2026-12-20: Ricochet & Crossfire verdict: worse.** The animation quality dropped on both pages. Impact frames
  rejected (removed from t10k.js, impactFrame now returns at once). The nameplate hit (flat spikes, thin ellipse
  shockwave) looks cheap. The ricochet doesn't move like a ricochet: random hops between edge points, not reflections.
  Causes (my diagnosis): eight scenes in one pass instead of a few deep ones; a brand-new kit swapped in wholesale
  instead of improving the 14-round-tuned hit; judged only on small stills, never in motion; no physics model.

### 2b revisit: one round against the lock (2026-12-20)
- Kickoff (kit 0.11.0, from source: design-ideas 1-2, 4, 7, 12-13, taste.md, animation-craft). Framing: the new options
  redesign **both together** (what flies in and the stats are one scene); what to improve: "Unsure".
- Brief: the every-level moment on the player frame, XP bar and free space; shows the new level, every stat gain,
  health/mana and the talent point; neighbours not to echo = the bar's Rewind and the tenth level (meteors, Eruption,
  Gravity well, the Ricochet bolt stay reserved for it); bar = the lock (`levelup-2b-stats-final.html`, bars + sheet),
  the popup Epic arrival, the 1.4.0 skill-up and gathering pages.
- Pitch (checkboxes, eight whole scenes): ticked **XP pays out, Seam split, Flywheel, Relay to the level**; not
  Knock-up, Fuse, Lift and settle.
- Round page `docs/mockups/levelup-2b-rev.html` (copy of the locked page: A = the lock unchanged; B-E written from
  scratch in `src/rev.js`, each its own frame/sheet/hits/sound). If none beats A, keep the lock and go to the tenth level.
- **Built** (filmstrips, 0 draw errors, no leftover particles at 3 frame steps). Critic (ranking B, E, C, D) fixes applied:
  each option its own landing (B: gold fills the number from below like a liquid, embers, +N fades; C: a bright line
  runs down, each row knocks and counts point by point; D: cells knocked 7 px along the fling, +N fades; E: flash only,
  numbers column a lit track); "+59 / +35" beside the bars in B, C, D (E has them in its rows); B first hit 0.8 s (was
  1.08), heads 6/8 px; C's frame stays open 5 px with light in the gap, clamps shut on the sheet, no band fill; D: no
  ring (banned "ring around a thing"), comet heads only, talent cell "+1"; E: spark 4-7 px, talent fired out of the
  level burst 0.14 s later. Open questions for the user: B's arcs cross the play area in game (no camera); E's climbing
  note per landing vs sound fatigue.
- **Verdict (2026-12-20): keep A, the lock.** None of B-E beat it (the user ticked only "Keep A"; the open points
  were skipped, not answered). The 2b lock stands; next is the tenth level from scratch.


### Tenth level from scratch (2026-12-20, fresh restart)
- Framing (checkboxes): feeling **Power surge + Tally of the climb** (not: earned milestone, transformation); length
  **about 3 s** from the ding to calm (the sheet stays readable after). Fixed: frame/XP bar/free space only, every gain +
  health/mana + talent point, hits at least as hard as 2b, the user's Ricochet built faithfully as one option.
- Pitch: Ricochet (the user's, always) + ticked all four: Barrage of the climb, Gold column, Surge current, Meteor tally
  (asked which three first: all four again). Per deep-not-wide: two pages, built one option at a time:
  `levelup-tenth-n1.html` (A = 2b lock, R Ricochet, Barrage), `levelup-tenth-n2.html` (A, Gold column, Surge, Meteor).
  Source `docs/mockups/src/t10n.js` (+ `buildt10n.sh`). Level 29 -> 30; totals since level 20 (yellow, grinding from 0).
- Ricochet model: bolt from the level number; real reflections off the screen edges (start angle solved numerically so
  the path after 5 bounces runs into the frame's name); speed x1.35 a bounce (1400 px/s start); after-images held on
  the last segments; slam: knocked frame, three echoing soft-band shockwaves; the totals fly out of the impact (drag,
  then home into the sheet rows) and grind up.
- Built all five (0 draw errors, no leftover particles at 3 frame steps). Ricochet: 5 real bounces, slam 2.02 s;
  Barrage: level hit 1.88 s; Gold column lock 2.09 s; Surge overload 1.6 s; Meteor big hit 1.84 s.
- Critic (ranking R > G > M > K > U): fixed: R no star glints (removed from every option), echo bands wide and soft,
  head 4.5-12.5 px, after-images 4+ px, totals burst out of the frame's right edge (not over the frame's text), half
  the sparks; G sheet knocked open by the first slug, final bloom softer; M impacts at the bar ends (not the text),
  talent cell hidden until it lands; U current 30-230/s with short streaks, vessel light only over the bars (lighter),
  overload 1.6 s, totals grind in 0.3 s; K slabs lighter (more light, less fill), labels 12 px light. Not changed (asked
  the user): G, K and M share one skeleton (ten deliveries, gaps x0.74, the tenth biggest); M's meteors near the
  shooting-star look; K near a gold stack / pillar; U may still read as a swarm.
- **Verdict (2026-12-21): the tenth level is dropped for now.** The user: "This isnt working out for every 10lvl
  moments. lets implement the lvl up locked moment and we can call it for 1.6.0 once it looks good in game". Next:
  build the locked 2b (bars Z Edge strikes + the stat sheet) in the addon; 1.6.0 ships once it looks good in game.

### 2b build (1.6.0): inventory, game mapping, deliberate differences (2026-12-21)
The user: "lets implement the lvl up locked moment and we can call it for 1.6.0 once it looks good in game". Built in
`DopamineLoot/LevelUp.lua` from `levelup-2b-stats-final.html` A (bars FX.gatherZ + makeSheet5('gauge'), TOPM 'hair',
SW.slam, SW.snap). The user's screenshot of Forever's default player frame (2026-12-21): round portrait with the level
in a badge at its bottom-left, the name banner above slim health/mana bars in a gold-edged box.
- **Beats** (s from PLAYER_LEVEL_UP): charge 0 (LUCharge); blow 0.5 (LUBlow, flash 160, 22 sparks, glints at the level
  and the bars' right end; the level number turns new, pops 1.6x); coins strike 0.9 -> 1.685 (40, 0.02 s apart, tink
  every 3rd); pumps 0.9 (0.7), 1.175 (0.95), 1.685 (1.5); ember finish 1.935 (LURoar); health/mana count 0.6-1.1
  (LUHm at 1.1); sheet opens 0.45 (LUGrow), rows snap 0.75 + 0.06 i (LUTick i), points from 0.75 to 1.685 (LUStrike),
  each gain slams +0.12 after its last point (LUThud i), lit hairlines from the last stat + 0.1, talent row grows 1.715
  (LUGrow2) and stamps 1.935 (LUStamp), shine 2.435 (LUGlint), close 5.2-5.5 (LUThunk), end 6.2.
- **Spaces**: the bars' effects in the page's px anchored so the real health bar's top-left is the page's (110, 58)
  and its width 168 px (S = width / 168); the sheet in px at the player frame's own scale.
- **Sounds**: the page's own synth rendered by tools/render-media.html (`renderAll('LU')`, 32 files LU*): each at the
  page's autoLevel gain (checked equal to the page's LEVEL table; S.tink, T18.glint, T20.tick come out at gain 1 in
  the page too: its RMS window goes NaN on them), through its master compressor, one post gain so the blow peaks at
  -3 dB, the -3 dB limiter. Peaks: blow, pumps, roar -2 dB; stamp -6; strikes/thuds -9 to -10; ticks/tinks -20/-25.
- **Art**: tools/gen_textures.lua LULine (soft stroke for Lines), LUCorner / LUCornerRim (the sheet's bottom corners
  and their hairline), LUArrow; the XP kit's XPGlow/XPGlowS/XPTail/XPGlint for the light.
- **Deliberate differences** (say so to the user):
  - No frame shake (the page jolts the whole frame on hits and pumps): Blizzard's player frame is a secure frame we
    don't move; only the sheet's rows jolt (their 3 px).
  - The bars' clock is the page's whatever the gains: the points spread over 0.75-1.685 s (the page: 0.085 s apart
    for 11 points), so fewer points tick slower, more tick faster, and the last still lands with the big pump.
  - A stat with +0 gets no strike, slam or arrow (its row snaps in and stays white).
  - The sheet is as wide as the name+bars box (the page: bars' left - 8 to the frame's edge); it hangs from just
    under the mana bar, covering the box's bottom edge where it joins.
  - The charge light runs round the name+bars box (square corners, like the box); the shockwave band is cut at the
    portrait's right edge (the page hid it over the portrait circle).
  - The level number: ours drawn over the game's (faded to 0 for 1.3 s, then restored), the old level until the blow.
  - The game's own health/mana numbers on the bars aren't counted (Blizzard's text); the sheet's gauges count.
  - Hovering the sheet holds it (up to 10 s, mouse passes through, the popups' check); clicking the level number
    (out of combat) replays the sheet for the last level-up.
- **Data**: PLAYER_LEVEL_UP deltas when they are numbers (health, power, talents, Str/Agi/Sta/Int, a 10th arg as
  Spirit), else the difference from a snapshot taken at login and after each level-up; the new values read 0.4 s after
  the ding; stats are the base values (UnitStat's first: no gear or buffs, so a buff isn't taken for a gain), a
  secret value falls back to the snapshot or shows only the gain; reopening replays the ding's own numbers.
  Reopen = a hook on the player frame's OnClick (no button over it: the reviewer found one ate the frame's clicks).
  Talent row: the event's numNewTalents, or level >= 10 when it gives nothing or 0. No mana (UnitPowerType ~= 0
  or no mana bar): one Health gauge. Ties for the top stat: the class's main stat.
- **First in-game test (2026-12-21): "pretty good right off the bat"**; UI scale and a 200% frame both follow. Fixes:
  the sheet's text measured once a moment and its columns placed from it (Friz is wider than the page's font and
  the box ~128 px, not 190: labels and numbers ran together), shrunk only when it can't fit; the charge light and the
  sheet's sides on the frame's own border art (the smallest visible player-frame texture holding the name and the
  bars, within 15% of the bar's width), else the old estimate.
- **Second test (2026-12-21)**: text fits. Fixed: the bottom-right corner was unflipped (SRect didn't return its texture);
  the sheet stuck out ~4 px past the frame (the border art's rect has padding: the sheet's sides are now the bars ±2);
  the light played under the frame and the sheet (now: sheet = frame's highest child level + 2, the bars' light +10,
  post +12; the clip is its own UIParent child); a "Level-up sheet size" slider (60-160%) for the sheet on its own.
- **Third test (2026-12-21)**: sheet still 1-2 px right: moved 1.5 left (bars -3.5 / +0.5). Light still under the frame
  and the band cut straight at the portrait: layering now takes the highest strata too (children can sit in a higher
  one), and the band is cut by the portrait's circle (radius + 4), as the page hid it behind the circle.
- **Fourth test**: the band now whole (over the portrait; cut by the circle it read as a sideways U); the sheet's right side
  at the bars' right - 1.5, tucked under the border's rounded corner (at +0.5 a notch showed).
- **Other unit-frame addons** (user, 2026-12-21: picked "sheet at a movable spot"): when Blizzard's player frame is
  hidden (ElvUI, SUF, ...), or the first-page switch "Level-up sheet on its own" (`levelUpAlone`, the user asked for a
  toggle) is on, only the sheet plays (no bars, starts at 0.4 s), 190 px wide at a Move frames spot ("levelup",
  default TOPLEFT 110, -110), its top closed by the gold hairline instead of the join.
- **Health bar rect can be secret** (2026-12-27, build 71619): `GetRect` on the player's health bar at times returns four
  secret values, out of combat too, while the player frame, mana bar, name and level stay readable; the moment then
  quit without an error. `BarRect` works the bars' place out from the player frame (`SPOT`, the last readable spot or
  the measured default); if that can't be read either, the sheet plays alone.
- **To check in game**: the PLAYER_LEVEL_UP payload (spirit? talents?), whether UnitStat has updated 0.4 s after the
  ding, the sheet's join under the box, sizes at real scale, sound levels.

### STATE.md archive (moved here at the 2026-12-21 stop point: the 2b revisit and tenth-level asks)
## Earlier asks (2026-12-20; both done or dropped, kept for history)
The user: "We need a new session. Make a stop point to pitch new ideas and 1 recreation of richochet. I think it would be
worth revisiting our normal lvl up moments too to see how much better they could be if at all we can do whatever order
is recommended." Recommended order (tell the user, they may flip it):
1. **DONE 2026-12-20: 2b revisit round (`levelup-2b-rev.html`): the lock stays.** (Was: revisit the every-level moment (2b) first, one round.) Why first: it plays every level, and the tenth level must
   out-hit it without echoing it, so its quality sets the tenth level's bar. Kickoff (framing checkboxes: what to
   improve, bars, sheet or both), then four whole options with the locked 2b as A (`levelup-2b-r14.html` bars +
   `levelup-2b-stats-final.html` sheet, copied unchanged). If none beats the lock in that round, keep the lock, move on.
   
2. **DROPPED for 1.6.0 (user, 2026-12-21: "This isnt working out"). Tenth level from scratch (was: round 1 built 2026-12-21: `levelup-tenth-n1.html` R Ricochet + G Barrage, `-n2.html` K Gold column + U Surge + M Meteor; src `src/t10n.js`, `buildt10n.sh`; waiting for the verdict, log in leveling.md "Tenth level from scratch"):** pitch new whole-scene ideas (checkboxes with beat sheets) **plus one faithful
   recreation of the user's Ricochet concept** (below), built at full quality. State: not started; all earlier tenth
   pages are history, not bases.
Fresh session from this file (kit section 12: three rounds without a keeper = restart in a new session).

## Mockup contract (read before ANY mockup work; user + Claude, 2026-12-20)
Why: 1.5.x and 1.6.0 rounds ran long. The installed kit was 0.9.8, so the kickoff, critic, taste and animation-craft
lessons (0.9.9-0.11.0) never loaded, and the tenth-level session didn't read them from source. Every round:
1. Run `wow-design-kickoff`; read wow-design-ideas (section 13 + taste.md) and `wow-animation-craft` before pitching.
2. Quality bar = the locked 2b hit (`levelup-2b-r14.html`), the popup Epic arrival (`popups.html`), plus alchemy.html,
   tailoring.html, skillup-p2.html, gathering-p2.html, xp-kills-p2.html, xp-quests-r17.html: layered additive light,
   hot cores in blooms, glints, streaks, springs. Never flat spike triangles, thin single-line rings or ellipses,
   impact frames, or ray fans as plain strokes.
3. Four options max, built one at a time, each its own drawing, payoff and sound (no shared kit options plug into).
4. Motion copies real physics (reflection, momentum, drag); write the model before drawing.
5. Filmstrips at play speed and full screen beside the quality bar; `mockup-critic` agent on them; fix all, then show.
6. "Don't reuse assets" = not the every-level moment's coins/strikes; never lower the craft. An ambiguous direction
   word gets one checkbox question before building.

## Tenth level: the brief for the restart
- **Fixed:** the every-level 2b (Edge strikes + stat sheet) is locked unless step 1 replaces it. The tenth level
  touches only the player frame, the XP bar and free screen space; shows every gain, health/mana and the talent point;
  hits at least as hard as 2b (contact, weight, hit sounds; "not short but snappy and nice impacts"). A scene = all
  parts interact (what flies is what lands the stats), escalating to a finale (design-ideas section 4).
- **The user's Ricochet (build faithfully):** a bolt shoots out of the level number, ricochets with real reflections,
  speeds up until blindingly fast, after-image lines on the screen / a "freeze", then slams hard into the nameplate with
  shockwaves that echo; the stats come out of that.
- **Liked over the rounds (direction, not bases):** meteors pelting the bars; health/mana exploding out and refilling
  (Eruption; worry: other unit-frame addons); Souls "Victory achieved" line; Gravity well; Wellspring; the stat sheets'
  direction (a card whose numbers grind up from 0; growth bars, stats yellow not green); Crossfire as an idea (slow shots
  building to heavy gunfire). Wanted feeling once: earned milestone + quiet pride; references: Souls, Zelda heart
  container, WoW's gold column, Persona 5, Pokémon evolution.
- **Rejected (never again):** impact frames; flat spike stars, thin ellipse shockwaves; random-hop ricochets; black
  hole, spinning coins, bent space; busy spark/ember swarms, small-area moments; odometers, hammers/stamps, combo
  counters, equalizer pillars, tile slams, glass break, blinds/shutters, stars/constellations, lottery, characters,
  gilded, zig-zags, time/kill recaps, anything around the character, any other game UI.
- History: leveling.md "Tenth level" sections (read the verdicts only). Last pages: `levelup-tenth-rico.html`,
  `-cross.html` (src t10k.js/t10l.js; verdict: worse, impact frames removed).


### STATE.md archive (moved here at the 2026-12-20 stop point)
## Priorities (user, 2026-12-18)
- **Now:** level-up moments (2b + tenth level) and player requests (#1 pickpocketing, #2 appearances, #5 XP effect size/position). Also in 1.6.0: reputation, dungeon recap (may be pushed off for a full rework).
- **Later, the remaster idea:** take every part made before 1.4.0 (1.3.0 and older: popups, loot rain, bag, loot window, settings...) through the current mockup process (kickoff, checkbox pitches, four whole options, critic), to see how much they improve. The loot rain is a candidate. **Option J (a tenth-level loot rain of every drop since the last tenth level, round 2) is parked until that rework**: add it then as a tenth-level option (user, 2026-12-18).

## Tenth level, NEXT (stop point 2026-12-18)
- **2026-12-19 verdict: none of the tenth-level pages speak to the user** (xpheart, heart, c1/c2, cine, title: nothing kept). Wanted feeling: **earned milestone + quiet pride** (weighty, understated; not a loud celebration). Size/length undecided until one is seen in game. **Quiet pride verdict (2026-12-19): B Victory line (Souls) liked best; Persona cool but off theme; overall these lose satisfaction vs. the every-level 2b (bars + sheet), which is more satisfying in animation and sound.** **Ricochet & Crossfire round BUILT (2026-12-20), verdict waiting: `levelup-tenth-rico.html` (Light-speed freeze, Bullet time, Multiball, Echo replay) + `-cross.html` (Barrage, Overheat, Four-side drumline, Return fire); src `t10k.js` (new impact kit) + `t10l.js`. The user wants real scenes (all parts interact), escalation, impact frames, no reused assets. High-impact round before it: `levelup-tenth-impact1.html` (Light tide, Three beams, Wellspring bigger, Bank shot) + `-impact2.html` (Chain eruption, Burst rays, Pulse cannon, Crossfire); src `t10i.js` + `t10j.js`. Siphon verdict before it: sheets good, the animation went backwards (busy, weak hits, small area); scenes should span the screen with few punchy hits. Siphon round (2026-12-20): `levelup-tenth-siphon.html` (B Breath in -> card, C Breath in heavy -> growth bars, D screen siphon crescendo -> card, E screen siphon -> growth bars; src `t10h.js` + `t10g.js`). Gravity verdict before it: no black hole, spinning coins or bent space; siphon direction; bar hits must match the every-level moment; polish card + growth bars. Gravity well polish round (2026-12-20): `levelup-tenth-gravity.html` (B Space bends + Character card, C Three yanks + Growth bars, D Stat medallions; src `t10g.js`). The user liked Gravity well and Wellspring best of the whole scenes (all "a little sloppy"); Wellspring is not polished yet.** Whole-scene round before it: 11 scenes on `levelup-tenth-scene1/2/3.html` (1: Loom, Gravity well, Magnet sweep, War drum; 2: Lantern rise, Unchained, Victory slashes, Ribbon rivers; 3: World tree, Wellspring, Water orb; next: named refinement/add-on menus on the picks) (see leveling.md "Tenth level: whole-scene rounds": the rules agreed and every beat sheet). Possibly the last rounds: if nothing lands, ship the level-up as is.** Before it, coin variations: `levelup-tenth-coins.html` (C Gravity pull, D Ember burst, E Blow out snap back, F Ribbon streams; src `t10c.js` + `buildt10c.sh`). Sheet verdict: still iffy, "not hitting hard" (next: make the gains hit as hard as the build-up). Before it, the **Overload round:** `levelup-tenth-ovl.html` (build-ups B Coin storm, C Overflow, D Collapsing rings, all into the Grand sheet) + `-ovl2.html` (stat screens after the Coin storm: E Grand sheet, F Gauge sheet, G Coin-fed rows, H Before and after); source `src/t10o.js` + `buildt10o.sh`. Verdict on the super round before it: **Overload is the direction; the stat screen must be as polished as the every-level sheet.** Super-dopamine round: `levelup-tenth-super.html` (B Overload, C Hit-stop, D UI drum roll, E Chain bolts) + `-super2.html` (F Gold fever, G Fanfare riff, H Unlocks slam in); source `src/t10s.js` + `buildt10s.sh`; user note: not the 2b sheet with extras but a "super cracked out version". The 2b-built round before it (verdict not given yet): `levelup-tenth-2b5.html` (B Ten heavy strikes, C Ricochet to sheet, D Struck chord, E Gains strike back) + `-2b5b.html` (F Souls line, gains fill it); source `src/t10b.js` + `buildt10b.sh`. The quiet round was: `levelup-tenth-quiet.html` (A Evolution "Oh?", B Victory line, C Held aloft, D Gold column) + `-quiet2.html` (E Persona cut-in, F Approach glow); source `src/quiet.js` + `src/buildquiet.sh`. If none lands, build 2b and park the tenth level. Older notes:
- **Cinematic stat screens** (2026-12-18): `levelup-tenth-cine.html` (A Montage cuts,
  B Ember script, C Dawn sweep, D Heartbeat reveal) + `levelup-tenth-cine2.html` (E Depth fly-through, F Kinetic type).
  The earlier title round (`levelup-tenth-title*.html`, grown from the small sheet) was the wrong direction: the user
  wants new cinematic looks that reuse nothing from the small sheet. Sources live in `docs/mockups/src/` (cine.js +
  buildcine.sh), not the scratchpad. Log: leveling.md "Cinematic stat screens built". Rejected-list rules still apply (never odometers, hammers/stamps, combo counters,
  equalizer pillars, tile slams, shockwave push, glass break).
- **The big moment, undecided** ("unsure on the xp bar animation, gonna think on it"). Latest pages, newest first:
  `levelup-tenth-xpheart.html` (heartbeat supernova on the XP bar: three heartbeats, the fill blasts out as purple
  chunks; M/N chunks fade off, O/P rain onto the action bar; M/O mid-screen title, N/P the locked sheet),
  `levelup-tenth-heart.html` (heartbeat supernova on the player frame: K chunks, L light, D old Supernova),
  `levelup-tenth-c2.html` (F-I; J parked), `levelup-tenth-c1.html` (B-E), `levelup-2b-tenth-r4.html` (meteors). All
  logged at the end of leveling.md. The user rejected time/kill recaps (fail for mid-way installs). Sources in the
  session scratchpad (gone on reboot): pages rebuild only from the HTML now.
- All levelup-tenth*.html pages are uncommitted (commit with the 2b work, only when asked).

## Where to pick up: 2b Ascension (the every-level-up moment), designing
- The design log is leveling.md "### 2b Ascension: framing (2026-12-16)" down to "Round 4 (player frame), picked".
  Rounds 1-2 had no keeper (round 1 `levelup-2b` + `-r2` read as cinematic; round 2 `-r3` + `-r4` too plain). Round 3:
  the fixed-spot page `levelup-2b-spot.html` (F Gathering light, G Stat pips, H Compact drop, I Block stack) was "much
  better", **parked** for the user to come back to; its player-frame page was restarted as round 4.
- **2026-12-17: the bars part is LOCKED: Z Edge strikes** (`levelup-2b-r14.html`; full recipe in leveling.md "2b bars
  LOCKED"): Overcharge charge-up, 40 gold coins from all round flying straight into the bars' edges (no crossings),
  three shockwave pumps, an ember finish. Rounds 5-14 led there (all logged).
- **2026-12-17: the stat sheet is LOCKED too** (`levelup-2b-stats-final.html`, recipe in leveling.md "2b STAT SHEET LOCKED"): the frame grows down into a sheet (health/mana filling gauges, rows snap in, typewriter strikes, gains slam in, the biggest gain gets lit gold side hairlines, the talent point stamps into one more row). Rounds 1-6 of the stat popup are logged. Top stat = biggest gain; ties go to the class main stat.
- **2c (2026-12-18): no separate cinematic scene**; the "2b, but bigger" picks were built (tenth rounds 1-4) and found "forgettable", so the tenth level became a whole-screen big moment (see "Tenth level, NEXT").
- All levelup-2c*.html pages are uncommitted too.
- All `docs/mockups/levelup-2b*.html` pages are **uncommitted**: commit them with the next 2b commit.
- What changed around 2b in the main session (2026-12-17), so the design fits:
  - **The 1h level-up finales are gone** (set aside in `deprecated/xp-finales/`). The bar now does a calm **Rewind** on
    every level-up (a shine runs over the full bar, the fill rewinds to empty, the new level's XP fills in; XPBar.lua).
    2b plays alongside it: the info moment (new level + what you gained) must not echo the Rewind (no light sweeping the
    XP bar) and the bar's turnover stays calm; the show belongs to 2b/2c. Memory levelup-outscale-10pct (superseded).
  - **The XP bar settings page is gone** (it was only tests; code in `deprecated/xp-test-page/`). 2b/2c tests need a home
    when built: ask (the first page's quick tests, or bring a test page back).
  - 2b + 2c (Cinematic, every tenth level) **ship together in 1.6.0**. GitHub milestone **1.6.0** (opened 2026-12-17)
    lists level-ups (in the works now), reputation, dungeon recap, pickpocketing #1, appearances #2: "keep everything
    together for now" (the user isn't sure of the split yet). CurseForge "Coming next" says the same.
  - Still to ask on the user's next real ding: the two `/run` lines in leveling.md (does Forever show a level-up toast;
    the PLAYER_LEVEL_UP payload). Real level-ups work in game (Rewind tested).
- Rules for these rounds: nothing circles the character (not feasible); anchors = the game's level-up toast (if Forever
  has one), the player frame, a fixed screen spot; deep, not wide (four full options, no shared quick base, no shared end
  layouts); kickoff from the kit source (memory kit-source-path).

## Done today (2026-12-17, main session)
- XP fixes from in-game tests: soft glows (small textures, D.px), no kill rim embers, rested art in the wipe, the inn
  stretch grows, soft quest notches lined up with the game's (1 px right of i/20), Pinpoint-spark quest orbs (bigger,
  no glints), the Rewind level-up, a smooth rested discovery mist, inn enter/leave sounds every time, resting silent,
  the loot window's "Worth from" double tooltip (label too long for the dropdown).
- 1e 10% energy round (side session): pages `xp-tenth-energy/curtain/sparks.html`; **the Spark curtain stays**.
- Released 1.5.1; issues #3 #4 closed with release comments; milestone 1.5.0 renamed 1.5.1 and closed.
- XP checks still open in real play: only **turning blue** (rested from 0 in an inn); fine in tests.
- **Release rule** (memory release-whole-sections): no bump, dated changelog or tag until the user says "release new
  version". Commit only when asked.

## Locked designs
All XP locks and their pages are in leveling.md (parts table + recipes): 1a kills (xp-kills-p2), 1b quests
(xp-quests-r17; orbs xp-quests-orbs B Pinpoint sparks), 1e 10% (xp-tenth), 1f discovery (xp-discover), level transition
Rewind (xp-levelup E; the 1h finales are set aside), 1d rested (xp-rested*.html), 1g sound levels (xp-levels.html).

## How design rounds go well (keep doing it)
- Checkbox pitches (AskUserQuestion) for options, refinements and diagnoses; four whole options a round.
- Check each option in motion (every moment × dt), silent sound runs, stills; **mockup-critic** before showing.
- Size effects for the viewing size (phone); judge at full screen.

## View and tools
- View mode **pc** (memory view-mode.md): open pages in the browser pane; on the phone, send them with SendUserFile.
- Browser pane: pages from the "mockups" preview server (`.claude/launch.json`, port 8765, **never commit it**:
  preflight's 2 errors are only that file).
- Sounds: `tools/render-media.ps1` (background) + `renderAll('XR')` in the pane + `bash tools/convert-media.sh`;
  the finale and rested level fixes were ffmpeg passes on the OGGs (chains in leveling.md): re-renders need them again.
- No node or python: perl/sed or the Edit tool. In-game data: `DopamineLootDB.xpFillDiag` (fill/mask diag),
  BugGrabber in the account SavedVariables (CLAUDE.local.md).

## Open error (not reproduced)
- 2026-12-03 BugGrabber: `Blizzard_Menu/Menu.lua:2023` secret values "tainted by 'DopamineLoot'" in a menu with a
  submenu; our only Menu use is `ns.UI.Dropdown` (`Settings.lua`).

