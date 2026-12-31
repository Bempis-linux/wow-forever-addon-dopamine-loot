# Making the download smaller

Set aside on 2026-12-31: 1.7.0 ships without it (the user's decision), to be picked up after the release. Everything is on the
branch `claude/project-thread-umoi8k`: the tools, and all 41 landings already shrunk (from the 1.7.0 files at `ff58994`).
Not tested in game yet.

## What fills the zip (1.7.0, 114.6 MB)

| | MB in the zip |
|---|---|
| Landing pictures (`Landings/*.blp`) | 84 |
| Landing data (`Landings/*.lua`, already compressed inside) | 13 |
| All sounds (already OGG) | 12 |
| Popup styles, other art, code | 5 |

The largest landings: RT 11.4, UH5 9.5, UX 7.4, WK4 6.7, PJ 6.1.

## What the shrink step does: 114.6 to 91.7 MB

`tools/landings/shrink.py` (with `squeeze.cpp`), run by `one.sh` right after `pack.py`:

1. **Cells in a new order**: the same place on screen, frame after frame, side by side. No pixel changes; the cell numbers in the
   Lua data are rewritten to match. On the four landings tried this alone saved 3 to 9% of their cell pages.
2. **Look-alike blocks**: for each 4 x 4 block, one zip has just seen, when it looks the same. No value moves more than 10 of 255,
   2 or 3 in smooth places. This is the big part.
3. **zopfli** for the Lua data's compressed string: about 0.5 MB, no change at all.
4. `ZIPOPT: -9` in `release.yml`: about 1 MB with zip here. Not seen working in the release job itself.

`Landing.lua` and the sounds don't change. Run the step **once, on files fresh from `pack.py`**: every run moves the colors further.

## Checked, outside the game

- `ab.js` draws two versions of a landing with the difference x 8. All 41 at 4 moments: same placement, size and order; average
  color change under 0.5 of 255. Sunbreak's beam at 6 more moments looks the same.
- `smoke.lua` ends with "all played"; `tools/test_*.lua` pass. The full wow-preflight has not run on this branch.

## What didn't work, or isn't worth it

- **The same limit everywhere** left faint streaks in the soft glows: they are stored small and drawn large, which makes every change
  bigger. So sprites drawn over 1.6 times their stored size are left alone, and half-size cells may move 3 at most.
- **JPEG** (the wiki says the game takes it): the light pages came out larger, 11 MB against 7.
- **Switchable sections** (load on demand) don't shrink the download, everyone still gets every file. Estimated gain: up to about
  12 MB of memory (the landing data). Pictures are only loaded when a landing plays.
- **30 painted pictures a second** instead of 60 would save the most, but the user saw the low frame rate in game on 2026-12-27.
- **A second addon** for the art: the user doesn't want one.

## Still open

- Storing the landing data in columns, as the change from the frame before: measured about 3 MB less. The player would have to undo
  it in Lua when a landing loads, which could make the game hitch; not tried.

## Picking it up again

1. **Don't rely on merging the branch.** Its commit `4877ebe` is in main's history and taken out again there by `cf32df2`, so git counts
   it as merged and would bring nothing back. On a fresh branch from main, revert `cf32df2`, or take the files:
   `git checkout origin/claude/project-thread-umoi8k -- tools/landings .github/workflows/release.yml docs/addon-size.md`
   (look at the difference first if those changed since), and `DopamineLoot/Landings` too if no landing changed since `ff58994`.
   Otherwise run `python3 tools/landings/shrink.py DopamineLoot/Landings <id>...` on the unshrunk files of every landing.
2. Compare with `ab.js`, run `smoke.lua` and wow-preflight, then test in game after a full restart (big glows and Sunbreak first).
3. Correct the download size in `CHANGELOG.md` and `docs/STATE.md`.
