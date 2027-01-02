# Loot rain remaster (1.8.0)

Mockups only until a piece is locked. No addon code has changed. Page: `docs/mockups/rain-remaster-r1.html`
(one file: rain physics ported from RainCore.lua and Rain.lua, every piece its own class).

## Round 1 (2026-12-31): two starts, two endings

Picked from pitches in words. Whirlwind is scrapped. Starts and endings combine freely, today's included.

| Piece | What happens | Time (big mailbox haul) |
|---|---|---|
| Pressure (start) | loot under the ground line; three knocks stretch it and it never drops back; one piece slips out, lands, and the haul comes out in three shoves | bursts at 1.6 s (today 0.4 s) |
| Slingshot (start) | a band of light catches the loot, each piece pulls it back, the best one lets it go across the screen | releases at 1.9 s |
| Mail Sort (ending) | a pigeonhole rack flips up and tosses the pile; each kind goes to its hole, the best last; a stamp presses the totals; it folds into a crate | 4.8 s, small haul 4.3 s (one by one today 3.5 / 1.9 s) |
| Magnet (ending) | the pull drags loot along the ground, neighbours stick into short chains and fly in, nearest first; the farthest holds out | 2.5 s, small haul 2.0 s (vacuum today 0.9 s) |

Notes for the build:
- Mail Sort skips today's coin merge (coins go into their own hole). At most 5 kinds plus "Other items", money and the best:
  Rare and better first, then the largest counts.
- Rare and better still turn into popups, as today.
- "Every item on its own" (213 items, about 240 pieces) is a test of unstacked stacks, not a design for that setting.
- The rack needs textures (planks, tag, stamp, crate); the band and hump are lines redrawn per frame.

What the first pass got wrong (critic on film strips): Magnet as one smooth ribbon read as beads on a wire; dust at one angle
read as rain; the hump emptied between knocks; Mail Sort's loot jumped with nothing pushing it (the rack now tosses it).

Verdict: Pressure, Slingshot and Mail Sort are keepers; Magnet isn't. The loot should be lifted up together by a magnet or a
magnetic force, then dragged up and over into the bag. Slingshot's loot should fall into the sling, not come from below. The
sounds of Pressure and Slingshot need work (Slingshot's worst); placeholders are fine until the motion is settled.

## Round 2 (2026-12-31): Slingshot and Magnet again

Page: `docs/mockups/rain-remaster-r2.html`, with round 1 (Slingshot + Magnet) beside it. Pressure and Mail Sort are unchanged.

| Piece | What happens | Time (big mailbox haul) |
|---|---|---|
| Slingshot | the band is strung first; loot falls into it from above and each piece's weight stretches it; the best falls last and drives it back | releases at about 2.0 s |
| Magnet: Horseshoe | a drawn magnet jumps out of the bag, switches on, the pile leaves the ground together and sticks to it in one bunch, swings up and over and drops in | 2.9 s |
| Magnet: The pull | no magnet; the pile floats up together in an arch, is squeezed into one lump and hauled up and over | 2.0 s |

Critic's first look at this round: the pull filed along one arch like round 1 (now one lump); the horseshoe's haul went sideways
more than up (now a real arc); ordinary loot already filled the sling, so the best one had no weight (now it does).

Verdict: Slingshot much better, but its physics are off: loot falls down and the sling throws to the side. Magnet: The pull is
cool; combine the Horseshoe's action with a round magnetic force like the pull's, in place of the horseshoe.

## Round 3 (2026-12-31): Slingshot physics and the round field

Page: `docs/mockups/rain-remaster-r3.html`; "All three magnets" shows the new one with both of round 2.

| Piece | What happens | Time (big mailbox haul) |
|---|---|---|
| Slingshot | band between two level anchors; loot falls straight down on it, the best drives it to the bottom, the band throws it all straight up and the squeezed pile spreads | releases at 2.3 s |
| Magnet: Round field | a spark tied to the bag stops over the pile and opens into a round field of broken lines; the pile lifts and sticks, middle first; the field closes in, snaps shut and is reeled up and over | 2.3 s (small 2.2 s) |

How the Slingshot moves (keep this in the build): the pouch is one body with the mass of what has landed, gravity, and a band
force that grows with the stretch (`C * y^2.2`); each landing hands over its momentum. Nothing is timed after the best drops: the
haul leaves where the band goes flat, at the pouch's own speed. Left of the pile goes left, right goes right.

The field's rings close in and flicker in place. They never turn, and neither does loot (Whirlwind is scrapped). The Lodestone
landing is a dark stone with rubble whipping round it, so the two don't look alike.

Critic: ring gaps ran round the circle and read as spinning; the field held its size, then closed softly (now it tightens as it
fills and snaps shut on the last piece); the load hardly sank as it grew; a huge haul stacked into a tower.

Verdict: **the Round field Magnet is LOCKED** ("super cool, that's a keeper"; `class Field` in the r3 page). Slingshot: better
technically, worse to look at: little impact, a weak drawback.

## Round 4 (2026-12-31): Slingshot with power. Three hits picked

Page: `docs/mockups/rain-remaster-r4.html`: one Slingshot with two drawbacks, beside round 1's and today's Big bang.

- The band is strung high. The best item hits the load like a weight and drives it into the ground (4 times round 3's sag); it is
  held there 0.3 s, the sides trembling and drawn in, light running down into the pile.
- The haul goes from the ground to the band's line in 0.07 s and on past the top of the screen. A beat of empty sky, then it slams
  down, light and plain first, the best alone and last; its landing throws the loot near it back up.
- **One big drop** (lets go at 1.8 s): one plunge. **Three hits** (2.3 s): the last three good items each drive it a step deeper.
- Biggest change between two frames at the release, average over the picture: 15 for both, 7 for round 1, 5 for Big bang, 4 for
  round 3.

Critic: a full ring at the release read as a bubble and copied Big bang (removed); the loot was still in the air when the best
landed, so it threw nothing; the hold stood still; the three hits were evenly spaced and the last one travelled least.

## Low-key endings, round 1 (2026-12-31): both out ("kind of awkward")

`docs/mockups/rain-lowkey-r1.html`, its own page, no locked parts touched.

- **Hungry Bag** (3.4 s, any haul): the bag leaves its slot and hops to at most three spots; each landing knocks the loot up and
  into it. It gets fatter and heavier. The best piece of the last mouthful is too big and sticks out: two chews, a gulp, home.
- **Drawstring** (2.3 s, any haul): a roll of cloth hops out of the bag and unrolls under the pile. The cord pulls the bag's side up
  first, the loot slides to the middle, the neck shuts, two hops and a leap home. The sack is flat drawn, two tones.

Critic: the chew showed nothing being chewed, the lid vanished as it turned over, one coin got its own stop; the cloth closed like a
stiff mirrored bowl and a second cord ran through it. All fixed.

## The biting bag, round 1 (2026-12-31): Snapper and Mimic both kept

`docs/mockups/rain-bite-r1.html`. The user asked for a smaller bag that takes less at a time but faster, lunging, "monsterous like a
mimic". One body seen from the side: the flap is the upper jaw, the pouch the lower one, the shoulder strap a simulated tail.
Uneven lunges, each sooner than the last, loot it doesn't take is knocked about; big hauls get a second pass back. One piece is
left: it turns, creeps, sinks, strikes, gulps, leaps home. 2.9 to 3.6 s for any haul.

- **Snapper**: no face. It pounces, and two blades of light close with its jaws.
- **Mimic**: teeth, eyes under the flap. The tongue hooks the last piece, strains, and drags it into the bite.

Critic: the jaws of light stood still in the air while the bag moved (now they follow the mouth), stacked loot hung over nothing (a
column now falls when the bag reaches it), on small hauls the last piece landed on the bag (it is knocked clear now), the tongue was
a stiff pole (now a tapered, whipping strap with a split end).

Round 2, `rain-bite-r2.html` (user: more items should mean more bites, with a cap, and keep the huge gulps): one bite for about three
pieces on the ground, up to 16 and the last one. Past that the bag swells and each bite takes more. Bites and seconds (Snapper / Mimic):
small haul 4, 2.7 / 2.9 s; big mailbox 9, 3.3 / 3.5 s; every item on its own 17 (up to 29 pieces a bite, three passes), 4.4 / 4.5 s.

## Shadow Grab and Swallowed, round 1 (2026-12-31): dropped

`docs/mockups/rain-dark-r1.html`, source `dark.js`.

- **Shadow Grab** (2.3 s, any haul): the shadow under every piece comes loose and drags it to the middle. They join into one pool, a
  huge hand rises out of it round the loot, hangs open, folds over it and shuts. The fist sinks, and its shadow runs to the bag head
  first with the loot lumpy inside. The hand grows with the haul.
- **Swallowed** (3.1 to 3.3 s): the bag gulps and the ground goes soft. Small things sink first and run to the bag as lumps. The best
  piece goes last in uneven tugs, then one side of the ground rears up, folds over it and carries it home as one big lump.

Critic: the closing hand was a swap between two drawings (now the fingers fold over the loot into the fist), the shadows were neon
wire (now one dark shape), the exit was a plain ellipse; the best piece hung in the air on huge hauls, the fold tangled into a loop,
and it read as water (now thick soil with stones, no lump covers the last piece). For the polish pass: the travelling lumps still
look a little like waves on the biggest haul.

Verdict on round 1: Shadow Grab "prett cool but maybe leans too far away from popups"; for Swallowed "the ground was kinda cool but the
swallow st the end i didnt like too much". General: no added earth effects, in line with the old popups, more like Overcharge's explosion.

## Shadow Grab and Swallowed, round 2 (2026-12-31): dropped

`docs/mockups/rain-dark-r2.html`, source `blast.js` (on top of `dark.js`). The best piece now stays in the ending and goes in last.

- **Shadow Grab, lit from inside** (3.2 s): the same hand without its outline, seen only by the light of the loot, which climbs through
  the rarities. In the fist it leaks between the fingers, goes dark, and blows the shadow apart. The best piece hangs, then dives in.
- **Blowout** (Swallowed, 3.4 to 3.6 s): what sinks runs as light under the best piece; the ground there swells, climbs, strains, goes
  dark and blows. The loot flies out as itself and turns to light on its way to the bag.
- **Long fuse** (Swallowed, 3.9 to 4.1 s): everything runs to the bag, which heats up; the best piece races in last, the bag strains, goes dark
  and goes off in a column. The best piece is thrown up and drops back in.

Critic: the swell was one smooth dome (now low, uneven lobes with the piece half in it), the bag's blast lost the loot (the best piece now
comes back out), rings and column ended as thin wires (now gone before that), the light covered the count.

Verdict on round 2 (2027-01-01): "im not really likeing shadow and swallowed". Both are out, every version. Endings still in: Mail Sort,
Magnet (Round field), Snapper, Mimic.

For the polish pass: the user thinks a 3D floor looks odd with the action bars (said about Zero Gravity), and would rather have a
horizontal line like our gold one. So check every ending for ellipses drawn on the ground.

## Finales round 1: Fireworks and Reel In (2027-01-01)

`docs/mockups/rain-finales-r1.html`. Asked for because Snapper and Mimic are basically the same. Light and the flat gold line, no ground.

- **Fireworks** (about 5 s): a spark from the bag runs back along the gold line and lights the loot; it goes up piece by piece (17 launches at
  most, big hauls go up in bundles), bursts in its rarity color, and each burst runs together into one body of light that goes to the bag. The best
  item waits alone until the sky is empty, then goes up as the biggest burst, draws its light back in and dives into the bag.
- **Reel In** (about 3.3 s): the bag bites the end of the gold line and hauls it in, in three pulls, with the loot riding on it. The best item digs
  in, the line's end catches on it, the rest is thrown into the bag. Tug, quiet, snap; the item flies up, lights up, dives. The line shoots back out.
- From the check: many parallel sparks going down to the bag read as rain (so one body per burst); the release belongs on the item and clear of the
  count, not on the bag; a line that gets thinner under tension reads as a wire (so it gets thicker and hotter).
- Not the dropped "Firework" way for loot to come in: this is an ending.
- Next: Checkout, a third finale (the gold line as a conveyor belt, each item scanned in its rarity color).

## Finales round 2: Checkout (2027-01-01)

`docs/mockups/rain-finales-r2.html` (Checkout, with Reel In and Fireworks unchanged beside it).

- **Checkout** (about 3.6 s): a light runs out of the bag along the gold line and sets it rolling as a belt with small arrows. Each piece gets its
  kick as the belt's head reaches it; the best item is bounced to the back of the queue. A standing light scans every piece in its rarity color
  and it hops into the bag, faster and faster. The best item stops the belt, the light recoils and dims, scans it slowly in its color, and it rings
  up: a barcode of light stands on the line on both sides of it. It dives, and the bars drop into the line and run after it.
- While it plays, the coin and item count sits left of the bag slots, out of the loot's way.
- From the check: bars of falling heights read as a skyline, one even height with uneven widths reads as a barcode; bars that let go of the line
  and fade from the foot up read as dripping; common pieces on a huge haul get only a lit edge, or the scans merge into one pale mass.

**Locked 2027-01-01:** Checkout, Reel In and Fireworks (with Mail Sort, Magnet, Snapper and Mimic that makes seven finales).

## The calm finale, round 1: Glide and Glimmer (2027-01-01)

`docs/mockups/rain-calm-r1.html`. The user wants one really calm and/or quick finale. On this page the loot lies as in the game: one flat row
(`Core.Slot`), 40 pieces at most.

- **Glide** (1.1 s): a soft light runs along the gold line and what it passes slides into the bag in one ripple, near pieces first. The best item
  floats just above the line, lets the rest pass under it, and goes in last with a soft glow.
- **Glimmer** (0.9 s): the loot sinks into the gold line and leaves only its light. One glint runs along the line, picks the lights up, takes the
  best item's color and slips into the bag.
- From the check: a best item that stays on the line while others slide through it reads as icons clipping; bright white lights in a row read
  as a dashed wire, so common ones stay dim and uneven.

**Both kept (2027-01-01).** The finales are complete, nine in all: Mail Sort, Magnet, Snapper, Mimic, Checkout, Reel In, Fireworks, and the calm
ones Glide and Glimmer. The polish pass waits for how loot falls, looks and settles (thread "Give falling loot real weight").

## Retro pickups (2027-01-02, awaiting the user's picks)

The user wants the PS1/Spyro feel back (N64 and GameCube count too) and asked to try every pitched idea on one page that
makes comparing easy: https://claude.ai/artifact/EBbU7hsA1sTnMC1BWx9dpd (private). Sixteen ideas; the seven pickups are
from this workstream: 5 Loot Buddy, 6 Combo Counter, 12 Loot Vacuum (a favorite of the user's), 13 Little Helpers,
16 Lazy Pull, 18 Fly to the Counter, 20 Spin Out (a gag that clears gray loot, then today's ending). The nine locked
finales stay as they are. All are ours: a lantern beetle, little hatted helpers, a brass horn on a ribbed hose.

Feel: chunky, bright, bouncy, snappy, hard four-point stars, climbing chimes; no smoky glow, no pixel art.

Learned in the mockup check:
- A count next to the bag gets covered by arriving loot: either lift it above the flight (5, 13, 16) or hide it until the
  end (6, 12, 18).
- A round orange critter reads as a goldfish; wing cases, antennae and a lantern tail fixed it.
- The best item inside the hose was a plain colored lump; the hose's own ribs lit in the item's color read at once.
- A hose drawn as separate rings falls apart when stretched: draw a closed tube, then the ribs.
- Helpers stand beside and behind the best item, not in front of it.
- In the sample hauls up to four white pieces are turned gray for Spin Out, otherwise there is nothing to clear.
- Coins don't merge before a pickup on that page, so it starts sooner; the whole big haul takes 2.5 to 3.9 s.

Sounds are first versions nobody has listened to. Nothing is in the addon.

### Round two (2027-01-02)

Feedback on the first Loot Vacuum: too much of a show, less of the act itself, and not enough Luigi's Mansion. Little Helpers
was liked better than Loot Buddy. Same compare page, numbers 25 to 27; the first versions 12 and 13 stay beside them.
- **25 Loot Vacuum, take two:** no hose, no lights. The bag tips, its flap flies open, loot rattles, drags, lifts and is
  swallowed. The best item and the bag drag at each other, it slips closer in three jerks, hangs at the lip, goes in with
  a thump. About 2 s. Strokes of "air" read as leaves, so only crumbs off the line show the pull.
- **26 Little Helpers, quicker:** the whole crew comes at once, about 2 s. Coins that lie together share one helper, who carries
  a stack. The crew stays until the best item is in, then hops after it.
- **27 Combo Counter:** an on/off extra over any finale, merged from Combo Counter and Fly to the Counter. It counts pieces, not stack
  sizes (x36, not x213), so each arrival is one bump; it stomps in the best item's color at the end.
- Dropped for now: Loot Buddy, Lazy Pull, Spin Out.

### Round three (2027-01-02)

Verdict on round two: **Loot Vacuum (25) kept, Combo Counter (27) dropped, Little Helpers (26) a maybe**: too fast, and it should match
the PS1 feel more, or the PS1 look should affect it.

- **Little Helpers, number 32** (`ideas/32-ps1-helpers.js`, compared with 26): chunky low-poly sacks of our own with big gloves and shoes,
  in three cloth shades and five tie colors. They march out, stack loot on their heads in a wobbling tower and carry it home. The best item
  takes the whole crew: heave, slip, heave again, a slow stagger home with one near-drop, then into the bag. About 3.5 s on a small haul,
  4.3 s on a big one; everyone has a place of their own, and the towers from the left pass while the crew rests between its two heaves. The PS1 look turns the helpers and stars into big dithered pixels; icons stay crisp.
- Learned: in big pixels a group in one color melts into one lump; a dark outline, different cloth shades and wider spacing keep them
  apart. A heavy carry has to be slower than the light ones, or it doesn't read as heavy. Fields named `fx0`/`fy0` on a piece clash with
  the physics.
- Checked on film strips and by the page's own checks only; sounds were never listened to.

Verdict: **Little Helpers 32 kept for PS1 mode**, and the 2D look of 26 kept for when PS1 mode is off, as long as it is slower. So
**number 37** (`ideas/37-helpers-2d.js`, needs 32): 26's drawn pouches, larger, with 32's whole motion and timing. Awaiting a verdict.

### Polish, batch one: Magnet (2027-01-02, the locked one stays)

**Verdict:** the user likes the locked Magnet better than the polish. Number 90 is the one to use: same look and timing, on the new landings. It
needs the PS1 layer of `/mnt/project-files/1.8.0/polish-1/src/fruit.js` (768 units high), or its rings are cut off. Lesson: a lighter touch on
pieces that are already keepers.

The polish pass runs in batches of three or four. Batch one: Pop Off, Pressure, Slingshot (thread "Design new loot rain starts", which owns
the page) and Magnet. Everything must hold up in normal mode (weighted landings, no bounce) and in PS1 mode; Bounce to Float is an option
(maybe the default in PS1 mode), never part of a finale. Sounds get their own round.

- Files: `/mnt/project-files/1.8.0/polish-1/from-magnet/`, 90 = the kept version, 91 = the polish (needs `00-grabkit.js`).
- Same story, 2.6 s (was 2.2 s). New: bold pointed marks in place of thin lines, each moving the way it pulls; the pile lifts from the
  middle outward; pieces push each other into a packed bunch; the best item holds out on the ground and its slam shuts the field; the bunch
  stays whole until near the bag, then pours in with the count stepping up. Hovering items drop to the line first.
- Learned: `s.lift` on a piece belongs to the physics (floating), and `mid` on an ending is a drawing hook. In PS1 mode only the lowest 480
  units are drawn, so a taller effect is cut off at the top.

### Polish, batch two: Mail Sort, Snapper, Mimic (2027-01-02, locked by the user as polished)

- Files: `/mnt/project-files/1.8.0/polish-2/from-finales/` (README there). Kept and polished: 93/94 Mail Sort, 95/96 Snapper, 97/98 Mimic.
  The thread "Design new loot rain starts" puts them on the batch page.
- Same scenes, beats and timing. Mail Sort: knocked loot tumbles, pieces settle into their holes instead of jumping, the rack folds up from one
  end, the stamped totals stay readable in PS1 mode (drawn in the `mid` hook). Snapper and Mimic: the bag turns round instead of flipping over,
  each lunge slides into the next, a soft streak instead of a thin line behind it, loot in the air isn't knocked without being touched.
- Star glints are out (user, on Slingshot: no literal star effects).
- The string sound the user hates is `Snap` in src/snd.js, with its relatives `Zing` and `Creak`: out of the polished files and of the older
  pages for Slingshot and Magnet, Snapper and Mimic, Checkout, and Glide. Placeholders play at .42 at most, main volume .55.
- Learned: a wide band behind the bag reads as a stiff tail; a thin soft streak that starts clear of it reads as speed.

### Polish, batch three: Checkout, Reel In, Fireworks, and the Magnet's lines (2027-01-02, all locked by the user as polished)

Files: `/mnt/project-files/1.8.0/polish-3/from-finales/` (README there). Kept beside polished, light touch, no star shapes, no string sounds.
- **Magnet** (locked; only the lines while it picks the loot up are new): one line curves from the field to each item and pulls tight as the
  item lifts, its tip in the rarity color. A line per coin read as hair, so coins get one only where no item is near.
- **Checkout**: smaller glows, shorter color wash on read pieces; the count stays clear of the belt and the loot; the barcode shows on narrow screens.
- **Reel In**: much smaller white burst at the release; the count sits above the flying loot, which flies lower on narrow screens.
- **Fireworks**: small pops open already spread (they read as asterisks), slimmer lights going home, no big white flash at the last burst.

### Polish, batch four: Special Delivery, Vending Machine, Glide, Glimmer (2027-01-02, all four locked)

Files: `/mnt/project-files/1.8.0/polish-4/from-finales/` (README there). Kept beside polished, light touch, no star shapes.
- **Special Delivery**: falls a little crooked, the lid rocks to the side of each knock, readable block letters on the label in PS1 mode.
- **Vending Machine**: lands with weight, bigger items inside, the burst comes wide and low out of the slot, block letters on the PS1 sign.
- **Glide**: a tiny hop as the light reaches each piece; the count stays clear of the best item.
- **Glimmer**: a drop of light instead of the star; picking up the best item gives a small burst; the count climbs at the end.

### Sounds, round one: Slingshot, Vending Machine, Mimic, Glide (2027-01-02)
Page: https://claude.ai/artifact/QSL8nKqMEbuJyEB9cDdRjj. Files: `/mnt/project-files/1.8.0/sounds-1/` (README there; the sounds are in
`batch/50-sounds.js`). The animations are the locked ones, same motion; only the sound calls changed.
- The guide is the loot hitting the ground, which the user likes ("very ps1 retro"): a round low note that bends into place with one or two clear
  notes two octaves up, a little room, in A major pentatonic. Those sounds stay as they are, and the new ones are in the same key.
- One voice each, no shared ending: **Slingshot** a rubber ball, ends on a big boing; **Vending Machine** an old toy computer in a tin box, ends on a
  four-note tune; **Mimic** a mouth, ends on a gulp and a mm-hm; **Glide** an ocarina, ends on a held chord.
- No strings, air, sweeps or noise. Repeats step down in volume, except the three hits and the kicks, which grow.
- Measured, never listened to: no clipping, the big moments within about 4 dB of the loudest loot landing, almost nothing above 2 kHz.
- Verdict: **Glide locked** (exact copies in `sounds-1/locked/`), Slingshot and Mimic need work, Vending Machine wants another idea.

### Sounds, round two: Slingshot, Vending Machine, Mimic (2027-01-02, awaiting a verdict)
Same page, with round one and the placeholders still on it. Files: `/mnt/project-files/1.8.0/sounds-2/`. Fewer and rounder sounds, no jokes, since Glide,
the plainest of the four, was the one locked.
- **Slingshot**: *Heavy* (built from the loot landing, each hit deeper, one deep punch, a thud with two small bounces) or *Chord* (each hit adds a held
  note, silence, the shot throws the chord up, the best item brings it home).
- **Vending Machine**: *Real machine* (a motor hum that cuts out when the item sticks, deep kicks, the load tumbles out; no beeps, no tune).
- **Mimic**: *Jaws* (a heavy lid dropping shut, no voice) or *Pickups* (each bite picks up a climbing note).
- The other locked pieces get their sounds once these settle the style.

**For the polish pass (2027-01-01):** in the game the loot settles flat along one line and nothing stacks, while the shared mockup code stacks
rows and lets items rest on coins. The thread "Give falling loot real weight" fixes the settling from the addon's own code; take it from there.
Then recheck every finale on a flat spread, above all the ones shown with a pile on "Every item on its own" (Snapper, Mimic, Reel In, Fireworks,
Checkout).

Not decided: unstacking stacks, how much is shown, and warnings at the extremes.
