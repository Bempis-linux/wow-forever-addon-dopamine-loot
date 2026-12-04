# Chained loot rains (GitHub #3): the workstream (1.4.1)

Page: `docs/mockups/rain-chain.html` (Fountain + Coins merge up + one-by-one gather, the defaults; three quest
turn-ins as the test case).

## What the game does today (Rain.lua `ns:Rain`, checked 2026-12-03)
- A second rain while the first is **in the air or its coins are merging** (`not state.settleAt`): everything not
  handed off (all items, landed ones too) is relaunched with the new loot; coins on the ground vanish and the money
  not yet counted rains again; the tally carries what it already shows; no second wind-up.
- A second rain once the first is **settling** (the gather into the bag, or the tally's hold/fade): `Skip()` cuts it
  off at once (sprites vanish, Rare+ not yet handed off become popups), the tally starts from zero, the new rain starts
  with its wind-up.

## Round 1 (2026-12-03)
- The user's concern with the issue's idea (queue the next rain until the merge/pull is done): waiting would be
  annoying. Pitched A today, **B Top up** (new loot joins what is there: nothing restarts, nothing waits, landed loot
  stays, running merges and the pull finish, the tally keeps counting, its ending plays once), C Quick handoff (the old
  rain finishes at double speed while the new starts), **D Top up + streak** (B plus a ×2/×3 by the money with a soft
  bell a step higher per joined rain).
- The user: **"B for sure"**; wants to see how D looks. Built A, B, D (keys `A/B/D:quick|merge|pull`).
- Verdict (2026-12-03): **"Just B". #3 LOCKED: B Top up** (no streak; C was never built).

## Build spec (B Top up)
- A new burst while a rain is going (any phase, including the merge, the gather and the tally's hold/fade) is added
  to it: its coins and items go into the launch queue (no wind-up, no Big bang core; the same Fountain/burst launch),
  starting at once. Nothing already on screen restarts, vanishes or waits.
- Landed loot stays where it rests; running merges finish; sprites already leaving (popups, gather, fade) carry on.
- When everything new rests: its coin piles merge (only the new ones), then it settles (only what isn't leaving yet).
- The tally never resets: money and +N keep counting up; the final flourish and hold play once, after the last.
- The new burst's best gets its own show (hang + slam, or the Big bang core) when no best is waiting to launch;
  if one is waiting, the better of the two keeps the show and the other flies with the rest.
- Built 2026-12-03 in `Rain.lua` (`TopUp`, `NewBatch`): money is counted per burst (`st.batches`: each burst's
  coins count toward its own amount), merge piles are numbered on (`st.groups`), `StartMerge` takes only new piles,
  `Settle` only what isn't leaving, leaving sprites keep moving while a top-up rains; the rain chord waits for the
  last settle. Top-ups don't count toward the calm.
- Test rains (settings' Test buttons) still replace a running rain (unchanged).
