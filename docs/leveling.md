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
| # | Part | Covers | Status |
|---|---|---|---|
| 1a | XP on kills | one kill; a pull/AoE merged into one arrival; grinding repeats | **built 2026-12-08**, tested in game (XPBar.lua + XPKill.lua; locked on xp-kills-p2.html; recipe + "1a build" at the end of this file) |
| 1b | XP on quests | one turn-in; turn-ins back to back; a quest that levels you. Ask: the kill idea's bigger payoff, or its own? | **design done 2026-12-12** (xp-quests-r17.html; Blast, then implode + Whum build; big/huge = Chain blasts; back to back = feed, then short repeats; level-up hand-off parked for 2a) |
| 1c | ~~Level rollover on the bar~~ | **moved into 2a** (the user, 2026-12-12: "level rollover should be a part of level up") | moved |
| 1d | Rested | **moved after 1f** (the user, 2026-12-12: "rested should happen after we've built out all XP moments so we know what to adjust with it and what to add or edit once the player is rested"): designed last among the XP moments, as changes on top of every locked one; see below | later |
| 1e | 10% markers / notches | crossing a 10% mark. **Start from kills round 3 D Notch run** (the user loved it for >=10% crossings), mixed with F Implode-burst or H Light pillar (xp-kills.html at 10773fc). Everything found from earlier sessions: "1e notes" below | open |
| 1f | Other XP | discovery (exploration XP); whatever small gains Forever has | open |
| 1g | XP sound pass | stepping down across kills, quests, rested (sound fatigue rule) | open |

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
| 2a | The bar's end + rollover | the moment at the bar's end, the rollover (fill to the end, roll over, fill the next level; was 1c) and the hand-off from a kill or a quest that levels you (parked from 1b) | open |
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
