# Popup landing themes: Treasure and Darkmoon card (1.7.0, stage 3)

Page: `docs/mockups/landings-treasure-cards.html`; sources and `mk.sh` in the project files, `1.7.0/popups/themes-treasure-cards/src/`
(`film.js` makes the film strips). Earlier landings: `docs/popups.md` (branch of the popup thread until merged).

## Round 1: the Legendary of each theme (2026-12-24). Verdict: open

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

For the build: coins, the turning card, the burning face and the corona are flipbook textures (worked out per pixel in `bake.js`);
nothing needs a mask or a color fill on the 3D item. The burning face has to draw over the item's model.
