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
- Verdict: (pending)
