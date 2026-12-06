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
| 1a | XP on kills | one kill; a pull/AoE merged into one arrival; grinding repeats | **Phase 2 restarts** (new session; reference: Rain + Plunge glow) |
| 1b | XP on quests | one turn-in; turn-ins back to back; a quest that levels you. Ask: the kill idea's bigger payoff, or its own? | open |
| 1c | Level rollover on the bar | fill to the end, roll over, fill the next level; hands off to 2a | open |
| 1d | Rested | see below | open |
| 1e | 10% markers / notches | crossing a 10% mark. **Start from kills round 3 D Notch run** (the user loved it for >=10% crossings), mixed with F Implode-burst or H Light pillar (xp-kills.html at 10773fc). Still ask the cut-off round 4 note | open |
| 1f | Other XP | discovery (exploration XP); whatever small gains Forever has | open |
| 1g | XP sound pass | stepping down across kills, quests, rested (sound fatigue rule) | open |

1d Rested (WoW: rested only doubles **kill** XP; quests don't use it):
- Rested look: the rested stretch and its marker.
- Rested kill: the bonus version of 1a.
- Rested on quests: the fill passes the marker, nothing consumed: a check, not a design.
- Rested runs out: the wind-down / power-down, mid-gain.
- Gaining rested: entering an inn, logging in with more rested (optional, maybe tiny).

### 2. Level-up (Phase 1: Ascension every level, Cinematic every tenth; levelup-r4.html)
| # | Part | Covers | Status |
|---|---|---|---|
| 2a | The bar's end | the moment at the bar's end, taking over from 1c | open |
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
The bar's "own the fill" technique already works in game (`XPBarTest.lua`, round 2), so building can wait for the locks.

## Circle back (notes the user left on locked parts)
- (none yet)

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
