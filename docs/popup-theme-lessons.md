# What made the Burning Legion set work

For whoever builds the next theme (Elemental, Old Gods, Ravens, Darkmoon cards, Treasure). Eleven rounds, locked 2026-12-24. The round notes
are in `popup-themes-elemental-legion.md`; the general craft rules are in wow-addon-kit, skill `wow-animation-craft`, section 12.

## The idea
- **Motifs, spells and effects, not drawn creatures or buildings.** Demons, a rising Dark Portal and falling eyes were all turned down. The eye goes
  to the drawing and judges it, and the hit comes second.
- **Four different spells, not one spell four times.** The all-green set failed although each piece was fine alone. Each rarity gets its own
  color, shape, direction and rhythm: green stands up at once, blue clicks into place and shoots up, purple swells and bursts outward, orange
  sucks inward and erupts. One small shared accent (a touch of fel green) ties them together.
- **The color follows the rarity**, and the theme bends to fit it.

## The build-up
- **One clear action that tightens.** Several steps (chains, runes, then a gate) killed the suspense because each had to hurry.
- **It is about the thing that explodes.** A ring closing on an empty middle was weaker than a small core that swallows fire, because the core is
  what blows up.
- **Make the change readable on the object:** smaller, hotter and shakier with each gulp. A swell at each gulp of more than about a tenth
  read as growing.
- **Uneven and faster:** gaps of .42, .31, .22, .15, .11, .08 s, from uneven directions.
- **Then nothing.** About 0.4 s of dark with a single point, a small tell (a green spark, one high note), and the hit.

## The hit
- **Full strength on its first frame.** Nine frames to reach the peak felt soft. Measured: green 27 to 41, blue 39 to 66, purple 49 to 89, orange 15 to
  about 128 (the sky Legendary 26 to 127).
- **The build-up stays smaller and dimmer than the hit**, or there is nowhere left to go.
- **Darker right behind the weapon**, so its shape is clear from the first frame.

## What stays
- **It grows out of the landing** (runes that don't fade with the circle, shadow that curls back, ground that smolders) and it is quiet.
- **It follows the rarity.** Uncommon stays plain: a flame that kept burning looked too good for it.
- The weapon's tip hangs clear of it, and nothing passes over the item or its name.

## Showing a round
- **If a change should be noticed, make it obvious at a glance.** Round 10's hellfire was reworked in many small ways, and the user saw no difference.
- **Check close-ups at the phone's real pixels, beside a locked piece** (`zoom.js`). Film strips hide blur, and ours hid it for two rounds.
- **Fire drawn small and scaled up is blurry.** Work it out for every pixel (`SHADERS` in `magic.js`) and don't lower the page's resolution to save time.

## Shapes that turn into something else
| Drawn | Reads as | Instead |
|---|---|---|
| Tapered wavy tail on a round head | tadpole | broad torn far end, winding round the core |
| Even spiral arms | pinwheel | cracks at rest, swirl only while something goes in |
| Equal tongues all round | flower or leaf | uneven clumps and gaps |
| Two wisps bowing out | almond | all strands follow the same turn |
| Big dark pocket behind the weapon | doorway | small, and still moving fire |
| Ground fire from plain noise | camouflage | streaks running outward, flattened |
| Small round cells in fire | blur | long stretched licks |
| Green flames with dark edges | grass or crystals | bright right up to the edge |
| Soft brown haze | smoke | faint narrow rising streaks |

## Not settled
In game the fire would need frame sheets baked at full size. That is untested, and so is how many the addon can carry.
