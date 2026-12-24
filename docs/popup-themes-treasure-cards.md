# Popup landing themes: Treasure and Darkmoon card (1.7.0, stage 3)

Page: `docs/mockups/landings-treasure-cards.html`; sources and `mk.sh` in the project files, `1.7.0/popups/themes-treasure-cards/src/`
(`film.js` makes the film strips). Earlier landings: `docs/popups.md` (branch of the popup thread until merged).

## Round 1: the Legendary of each theme (2026-12-24). Verdict: the 3D look is off theme

Both are built on hit, dark beat, one release, clean settle, and hit at about 2 s, as the locked sky beam does.

- **Treasure (TR):** three coins pop out of a pool of light, a fountain of about 170 coins follows (four uneven jets), they land and
  heap up. One bigger coin hangs above in the dark, shows its crown, drops, and its blow kicks every coin outward; the item
  stands there. About 35 coins stay in uneven heaps and glint now and then.
- **Darkmoon card (DM):** a midnight card spins in face down and stops upright. The moon on its back fills, light leaks round its edges,
  it turns slowly to its bright edge and holds in the dark, then whips round. The golden face burns open from the middle on the item,
  which stands before a dark moon with an uneven golden corona. No suits, hands or tables.

Changed after the critic: no drawn shockwave ring (the coins carry the blow), coins never cover the item's tip, more coins stay;
the item shows through the burning hole only, the corona is gold with violet tips (all violet read as Epic).
No streaks behind falling coins: they read as rain.

## Round 2: the same animations in flat art (2026-12-24). Verdict: open

The coins had been shaded per pixel as if modeled (relief, thick edges, a pile in perspective). The user: match the addon, no 3D.
The timings, sounds and reveals are unchanged.

- **Treasure:** the coins are flat, round and face on, like the game's coins in the loot rain, and turn only in the plane. The last coin
  is the same art with a crown; it spins in the plane and settles upright. Coins rest side by side along the ground with one low hump.
- **Darkmoon card:** the back's gold was embossed, the moon looked like a photo, and the turn was in perspective. Now the gold is flat ink, the
  moon a plain painted disc, and the turn only squeezes the card's width. The dark moon and its corona are light, and stay.
- The style guide says no card flips (a chance metaphor). The user asked for Darkmoon cards, so the turn stands until they say otherwise.

For the build: every piece is a flat texture (`bakeFlat`, `stamp` in `bake.js`); coins use `SetRotation`, the turn is the texture's width.
The opening face is a short flipbook and has to draw over the item's model; nothing needs a mask or color fill on the model.
