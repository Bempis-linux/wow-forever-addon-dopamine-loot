-- Dopamine Loot: XP on quests (1.5.0, part 1b), on the XP bar module and the light kit (XPBar.lua, XPKit.lua).
-- The lock: docs/mockups/xp-quests-r17.html, scene impl2 "Blast, then implode" as on its Final tab (recipe in
-- docs/leveling.md): a blast at the fill's front throws a dome of motes out over the fill; they slow and hang, then are
-- sucked back in faster and faster (the gulp), each ticking a note up a scale (Trrring collect); every tick sends a pulse
-- of light down the bar and pushes a front one notch back, lighting each notch it passes (Tick pulses, Notch chain); the
-- last goes in with a snap and the rest of the bar fills. Sound: Whum build. Big turn-ins (10-25% of a level) and huge
-- ones (25%+) burst 3 / 6 notches in a chain stepping back first (Chain blasts, plain). Back to back: a turn-in while the
-- motes are still out feeds the gulp; one within 4 s after the snap plays a short repeat.
-- Sizes and speeds are the page's px times S (XPKit.lua); times are the page's.
local _, ns = ...
local X = ns.XPBar
local K = ns.XPKit
local clamp, lerp, rnd = K.clamp, K.lerp, K.rnd
local PI = math.pi
local PENT = { 0, 2, 4, 7, 9, 12, 14 }
local NOTES = { 0, 2, -3 } -- the blast's key (the page's st.no), one per turn-in; the snap's Rising picks its own

local events = {}   -- running turn-ins
local recent = {}   -- snap times in the last 20 s (the snap steps down: 100 / 75 / 60%)
local lastQ = -99   -- the last turn-in, for short repeats

local function TierOf(f) return f >= 0.25 and 2 or (f >= 0.1 and 1 or 0) end

-- the notches left of x (from the bar's end back); Forever's bar has 20 segments
local function NotchesLeft(g, x, out)
  for i = #out, 1, -1 do out[i] = nil end
  local xs = X.Notches(g) -- (where the game draws them)
  for i = #xs, 1, -1 do local nx = xs[i]; if nx < x - 4 * g.S then out[#out + 1] = nx end end
  return out
end

local function LandTo(st, frac)
  if frac <= st.landed then return end
  st.landed = frac
  X.To(st.from + st.f * frac)
end

local function GulpSound(st, t)
  local last = 0
  for _, m in ipairs(st.m) do last = math.max(last, m.back + m.dur) end
  local dur = last - t
  K.Play(("XQG%d"):format(math.max(1, math.min(8, math.floor(dur * 10 + 0.5)))))
end

---------------------------------------------------------------------------
-- The blast: motes thrown out (and, for big ones, the chain's notches), their gulp order
---------------------------------------------------------------------------
local function Blast(st, g)
  local S = K.S
  local tx, N = st.tx, st.short and 7 or 16
  st.ex = true
  K.P("flash", tx, st.cy, { s = 70, life = 0.24 }); K.P("flash", tx, st.cy, { s = 30, life = 0.12 })
  K.Play("XQB")
  local y0 = K.Y(-1)
  st.m = {}
  for i = 0, N - 1 do
    local a, sp = PI * (1.0 + 0.8 * i / (N - 1)) + rnd(-0.06, 0.06), rnd(500, 750)
    st.m[#st.m + 1] = { x = tx - 2 * S, y = y0, vx = math.cos(a) * sp * S, vy = -math.sin(a) * sp * S * K.V, s = rnd(3.4, 4.6) * S }
  end
  local hang = 0
  if st.hv then -- Chain blasts: the nearest notches back from the front burst one after another, their motes held until then
    local nsx = NotchesLeft(g, tx, {})
    local C, per = math.min(#nsx, st.tier == 2 and 6 or 3), st.tier == 2 and 4 or 3
    st.ch = {}
    for i = 0, C - 1 do
      local at = st.EX + 0.06 + i * 0.1
      st.ch[#st.ch + 1] = { x = nsx[i + 1], at = at, i = i }
      for j = 0, per - 1 do
        local a, sp = PI * (1.1 + 0.8 * (j + 0.5) / per) + rnd(-0.1, 0.1), rnd(320, 480) * (0.8 + 0.2 * st.TS)
        st.m[#st.m + 1] = { x = nsx[i + 1], y = y0, vx = math.cos(a) * sp * S, vy = -math.sin(a) * sp * S * K.V, s = rnd(3.2, 4.2) * S, at = at, ci = i, cj = j }
      end
    end
    hang = st.EX - 0.04 + C * 0.1 + 0.06
    st.C = C
  end
  N = #st.m
  -- the gulp: slowly at first, faster and faster (a random order)
  local ord = {}
  for i = 1, N do ord[i] = i end
  for i = N, 2, -1 do local j = math.random(i); ord[i], ord[j] = ord[j], ord[i] end
  for k, i in ipairs(ord) do
    local x, m = (k - 1) / (N - 1), st.m[i]
    m.back = 0.18 + 0.2 * (1 - (1 - x) ^ 2); m.dur = 0.15 - 0.08 * x
  end
  if hang > 0 then -- the chain's motes come home farthest first, after the extra hang
    local base, C = 0.18 + hang, st.C or 0
    for _, m in ipairs(st.m) do
      if m.ci then m.back = base + (C - 1 - m.ci) * 0.09 + m.cj * 0.014; m.dur = 0.12
      else m.back = base + C * 0.09 + (m.back - 0.18) * 0.6 end
    end
  end
  if st.short then for i, m in ipairs(st.m) do m.back = 0.1 + (i - 1) * 0.012; m.dur = 0.1 end
  else for _, m in ipairs(st.m) do m.back = m.back + 0.25 end end -- (room for another turn-in to feed it)
  for _ = 1, 12 do
    K.P("spark", tx, K.Y(0), { vx = rnd(-260, 40), vy = -rnd(100, 300), g = 1000, s = rnd(1.6, 2.2), life = 0.4, maxL = 12, land = 1 })
  end
end

-- A turn-in while the motes are still out: its XP joins, 8 more motes are thrown and join the same gulp
local function Feed(st, gain)
  local S = K.S
  local nf = st.f + gain
  st.landed = st.landed * st.f / nf; st.pre = st.pre * st.f / nf; st.f = nf
  X.Commit(st.from + nf)
  K.P("flash", st.tx, st.cy, { s = 60, life = 0.22 })
  K.Play("XQB")
  local y0 = K.Y(-1)
  for i = 0, 7 do
    local a, sp = PI * (1.05 + 0.7 * i / 7) + rnd(-0.06, 0.06), rnd(450, 650)
    st.m[#st.m + 1] = { x = st.tx - 2 * S, y = y0, vx = math.cos(a) * sp * S, vy = -math.sin(a) * sp * S * K.V, s = rnd(3.4, 4.6) * S, back = st.t + 0.5 + i * 0.03, dur = 0.12 }
  end
  if st.sn then GulpSound(st, st.t) end
end

local function Snap(st, g)
  st.hit = st.t
  X.Freeze(0.07 * 1.35)
  local now = GetTime()
  for i = #recent, 1, -1 do if now - recent[i] >= 20 then table.remove(recent, i) end end
  local q = math.min(#recent, 2)
  recent[#recent + 1] = now
  K.Play(("XQS%d%d%d"):format(st.hv and st.tier or 0, q, math.random(0, 2)))
  if ns.XPRest then ns.XPRest.QuestSnap() end -- (rested: a ripple runs to the marker)
  local tx, cy = st.tx, st.cy
  if st.hv then K.P("flash", tx, cy, { s = 60 + 60 * st.TS, life = 0.32 }) end
  K.P("flash", tx, cy, { s = 90, life = 0.26 })
  K.P("glint", tx - 3 * K.S, cy, { s = 24, life = 0.3 })
  for _ = 1, 12 do
    K.P("spark", tx - 3 * K.S, K.Y(0), { vx = rnd(-200, -40), vy = -rnd(40, 160), g = 900, s = rnd(1.6, 2.2), life = 0.4, maxL = 12, land = 1 })
  end
end

---------------------------------------------------------------------------
-- The scene
---------------------------------------------------------------------------
local nsx = {}
local function Update(st, edt, dt, now)
  local g = X.Geo()
  if not g then return true end
  K.Frame(g)
  X.D.mode = "ADD"
  -- (done below; onEnd drops it from the running list on every way a scene can end)
  st.t = st.t + edt
  local t, S = st.t, K.S
  if not st.tx then st.tx = X.PosX(st.from) end
  st.cy = K.Y(6)
  local tx, cy = st.tx, st.cy
  if not st.ex and t >= st.EX then Blast(st, g) end
  -- the chain: each notch bursts in turn, stepping back along the bar
  if st.ch then
    for _, c in ipairs(st.ch) do
      if not c.done and t >= c.at then
        c.done = true
        K.P("flash", c.x, cy, { s = 56, life = 0.22 }); K.P("flash", c.x, cy, { s = 22, life = 0.1 })
        K.P("glint", c.x, K.Y(-2), { s = 16, life = 0.24 })
        for _ = 1, 7 do K.P("spark", c.x, K.Y(0), { vx = rnd(-160, 160), vy = -rnd(120, 300), g = 1000, s = rnd(3, 3.5), life = 0.4, maxL = 12, land = 1 }) end
        K.Play("XQC" .. c.i)
      end
    end
  end
  if st.m then
    local N, left = #st.m, 0
    local top = K.Y(-1)
    local Tx = tx - 3 * S
    for _, m in ipairs(st.m) do
      if not m.inn then
        left = left + 1
        if t < m.back then
          if not m.at or t >= m.at then -- (a chain mote waits for its notch)
            local d = math.exp(-4.6 * dt)
            m.vx, m.vy = m.vx * d, m.vy * d
            m.x, m.y = m.x + m.vx * dt, m.y + m.vy * dt
            if (m.y - top) * K.V < 0 then m.y = top end -- they stay above the bar
            if st.hv then
              local v2 = math.sqrt(m.vx * m.vx + m.vy * m.vy) / S
              if v2 > 500 then K.Streak(m.x - m.vx * 0.025, m.y - m.vy * 0.025, m.x, m.y, 2.6 * S, math.min(0.7, v2 / 2000)) end
            end
            -- Pinpoint sparks (docs/mockups/xp-quests-orbs.html B, picked 2026-12-17: the soft 16 px glows overlapped into
            -- a haze): a hard white point in a tight 5 px glow, a short streak along its motion while it flies, a
            -- twinkle on its own beat while it hangs (no star glints: the user, 2026-12-17)
            m.ph = m.ph or rnd(0, 6.28)
            local sp = math.sqrt(m.vx * m.vx + m.vy * m.vy)
            if sp > 40 * S then
              local L = math.min(18 * S, sp * 0.03)
              K.Streak(m.x - m.vx / sp * L, m.y - m.vy / sp * L, m.x, m.y, 2.8 * S, 0.8)
            end
            local tw = 0.8 + 0.2 * math.sin(t * 38 + m.ph) -- (never below .8: they must read on bright ground)
            K.Glow(m.x, m.y, 8 * S, K.CB, 0.65) -- (bigger: hard to see on bright ground, the user 2026-12-17)
            X.D.Dot("top", m.x, m.y, 2.9 * S, 1, 1, 1, tw, 6)
          end
        else
          m.sx, m.sy = m.sx or m.x, m.sy or m.y
          local u = clamp((t - m.back) / m.dur)
          local e = K.eIn(u)
          local x, y = lerp(m.sx, Tx, e), lerp(m.sy, cy, e)
          local e0 = math.max(0, e - 0.3) -- (pulled in as a thin bright needle)
          K.Cap(lerp(m.sx, Tx, e0), lerp(m.sy, cy, e0), x, y, 3 * S, 1, 40 * S)
          K.Glow(x, y, 8 * S, K.CB, 0.7)
          X.D.Dot("top", x, y, 3 * S, 1, 1, 1, 1, 6)
          if u >= 1 then -- in: a tick
            m.inn = true
            st.nin = st.nin + 1
            st.pre = st.pre + 0.4 / N
            LandTo(st, st.pre)
            K.P("flash", Tx, cy, { s = 14, life = 0.1 })
            st.pt = t
            if t - st.lt >= 0.025 then
              st.lt = t
              K.Play(("XQT%d%d"):format(st.no, math.min(6, math.floor(st.nin * 7 / N))))
            end
            if not st.sn then st.sn = true; GulpSound(st, t) end
          end
        end
      end
    end
    if left == 0 and not st.hit then Snap(st, g) end
    -- the gulp's rush: a glow over the front, lines from where each rushing mote started
    if not st.hit then
      local rush = 0
      for _, m in ipairs(st.m) do if not m.inn and t >= m.back then rush = rush + 1 end end
      if rush > 0 then
        local k2 = 1 - rush / N
        K.Glow(Tx, K.Y(-2), (30 + 40 * k2) * S, K.CB, 0.25 + 0.3 * k2)
        for _, m in ipairs(st.m) do if not m.inn and t >= m.back then K.Streak(m.sx or m.x, m.sy or m.y, Tx, cy, 2.2 * S, 0.35) end end
      end
    end
    -- the tick run: each tick pushes a front one notch back from the bar's end; a pulse of light runs down to it, every
    -- notch it passes lights (and sparks) and stays lit until the snap
    NotchesLeft(g, tx, nsx)
    if st.pt and st.tpl ~= st.pt then st.tpl = st.pt; st.tps[#st.tps + 1] = { at = t, x0 = Tx }; st.kick = t end
    local lit = math.min(#nsx, math.ceil(st.nin * #nsx / N))
    local tgt = lit > 0 and nsx[lit] or Tx
    st.fx = st.fx + (tgt - st.fx) * (1 - math.exp(-dt * 16))
    local alive = not st.hit and math.min(1, st.nin * 2) or clamp(1 - (t - st.hit) / 0.45)
    local kick = st.kick and math.max(0, 1 - (t - st.kick) / 0.12) or 0
    local fx = st.fx
    for i = 1, #nsx do
      if not st.nl[i] and fx <= nsx[i] + 2 * S then
        st.nl[i] = t
        K.P("spark", nsx[i], K.Y(-1), { vy = -420, drag = 7, s = 3.2, life = 0.24, maxL = 24 })
        for _ = 1, 4 do K.P("spark", nsx[i], K.Y(0), { vx = rnd(-60, 60), vy = -rnd(120, 240), g = 900, s = rnd(2, 2.7), life = 0.35, maxL = 10, land = 1 }) end
        K.P("flash", nsx[i], cy, { s = 30, life = 0.2, rgb = K.CL })
      end
    end
    for _, p in ipairs(st.tps) do
      local u = (t - p.at) / 0.09
      if u >= 0 and u <= 1.6 then
        local x = lerp(p.x0, fx, math.min(1, K.eOut(u)))
        local a = u <= 1 and 1 or 1 - (u - 1) / 0.6
        K.Streak(math.min(p.x0, x + 40 * S), cy, x, cy, 4 * S, 0.8 * a)
        K.Glow(x, cy, 16 * S, K.CW, 0.7 * a, 5)
      end
    end
    K.Glow(fx, cy, (14 + 10 * kick) * S, K.CB, 0.6 * alive, 5)
    K.Glow(fx, K.Y(-2), (8 + 6 * kick) * S, K.CW, 0.7 * alive * (0.5 + 0.5 * kick), 5)
    for i = 1, #nsx do
      local at = st.nl[i]
      if at then
        local fl = math.max(0, 1 - (t - at) / 0.25)
        local out = not st.hit and 1 or clamp(1 - (t - st.hit - 0.1) / 0.5)
        local lv = X.levelAt -- (the level turning over: the lit notches clear in 0.15 s, the rewind plays on a clean bar)
        if lv and lv >= st.born then out = out * clamp(1 - (GetTime() - lv) / 0.15) end
        local hf = not st.hit and 0 or math.max(0, 1 - (t - st.hit) / 0.2)
        local al = out * (0.6 + 0.4 * fl + 0.5 * hf)
        if al > 0 then
          local ya, yb = K.Y(-3 - 4 * fl), K.Y(15)
          -- a soft line tapered at both ends (the user, 2026-12-17: the solid rect was too square)
          X.D.Tex("top", "XPNotch", nsx[i], (ya + yb) / 2, 5 * S, math.abs(yb - ya) + 4 * S, 243 / 255, 235 / 255, 1, math.min(1, al * 1.15), 6)
          K.Glow(nsx[i], cy, (12 + 8 * fl + 10 * hf) * S, K.CB, 0.7 * al, 5)
          K.Glow(nsx[i], cy, 5 * S, K.CW, 0.8 * al, 6)
        end
      end
    end
  end
  if st.hit then LandTo(st, lerp(st.pre, 1, K.eOut(clamp((t - st.hit) / st.run)))) end
  X.D.mode = "BLEND"
  return st.hit and t - st.hit > math.max(st.run, 0.6)
end

local function OnEnd(st) for i = #events, 1, -1 do if events[i] == st then table.remove(events, i) end end end

local function Start(from, gain)
  local now = GetTime()
  -- back to back: a turn-in while another's motes are still out feeds that gulp
  for _, st in ipairs(events) do
    if st.m and not st.hit then lastQ = now; Feed(st, gain); return end
  end
  local short = now - lastQ < 4
  lastQ = now
  local tier = TierOf(gain)
  local st = { born = GetTime(), t = 0, from = from, f = gain, landed = 0, pre = 0, nin = 0, lt = -1, tier = tier, short = short,
    hv = tier > 0 and not short, TS = tier == 2 and 1 or 0.6, EX = 0.04, no = math.random(0, 2),
    run = clamp(0.15 + gain * 2, 0.15, 0.4), nl = {}, tps = {}, update = Update, onEnd = OnEnd }
  local g = X.Geo()
  if not g then return end
  st.fx = X.PosX(from) - 3 * g.S
  events[#events + 1] = st
  X.Commit(from + gain)
  X.Run(st)
end

---------------------------------------------------------------------------
-- Turn-ins: the quest's event (or its "Experience gained" line) claims the XP that comes with it
---------------------------------------------------------------------------
local waiting, lastEvent, lastId = nil, -99, nil
local function Flush(tries, my)
  if waiting ~= my then return end
  local from, to = X.Committed(), X.Real()
  if (not from or not to or to <= from + 1e-7) and tries < 5 then
    C_Timer.After(0.1, function() Flush(tries + 1, my) end)
    return
  end
  waiting = nil
  X.Busy("quest", false)
  if from and to and to > from then Start(from, to - from) end
end

local function OnTurnIn(force)
  if not force and (ns.settings.noXP or X.InSim() or not X.Find()) then return end
  local my = {}
  waiting = my
  X.Busy("quest", true)
  C_Timer.After(0.05, function() Flush(0, my) end)
end

local EXP_LINE
-- (the event and its chat line are the same turn-in: the line counts only when no event came just before it; two
-- different quests within a moment both count, by their IDs)
local function OnQuestTurnedIn(id, xp)
  if type(xp) == "number" and not ns.Secret(xp) and xp <= 0 then return end
  local now = GetTime()
  if id and id == lastId and now - lastEvent < 0.5 then return end
  lastEvent, lastId = now, id
  OnTurnIn()
end
local prevSys
local function OnSystem(self, msg, ...)
  if prevSys then prevSys(self, msg, ...) end
  if EXP_LINE and type(msg) == "string" and not ns.Secret(msg) and msg:find(EXP_LINE) and GetTime() - lastEvent >= 0.5 then OnTurnIn() end
end

local testGen = 0
X.onStopQuest = function() for i = #events, 1, -1 do events[i] = nil end; waiting = nil; testGen = testGen + 1 end

---------------------------------------------------------------------------
-- Tests (actions; the XP bar test page is set aside in deprecated/xp-test-page)
---------------------------------------------------------------------------
local PLANS = { -- { seconds, gain }; the page's moments
  quest = { { 0, 0.09 } }, big = { { 0, 0.15 } }, huge = { { 0, 0.3 } },
  hub = { { 0, 0.09 }, { 0.55, 0.08 }, { 2.2, 0.085 }, { 2.9, 0.07 } },
}
ns.AddAction("xpquest", function(arg)
  local plan = PLANS[arg] or PLANS.quest
  local lvl = UnitLevel("player") or 1
  if not X.SimStart(lvl + (arg == "huge" and 0.42 or (arg == "hub" and 0.3 or 0.52)), ns.settings.testXPLook) then return end
  if ns.XPRest then ns.XPRest.SimFor(0.3, false) end
  for i = #events, 1, -1 do events[i] = nil end
  lastQ, lastEvent = -99, -99
  testGen = testGen + 1
  local my = testGen
  for _, step in ipairs(plan) do
    C_Timer.After(step[1] + 0.05, function()
      if my ~= testGen or not X.InSim() then return end
      X.SimGain(step[2]); OnTurnIn(true)
    end)
  end
  C_Timer.After(plan[#plan][1] + 2.5, function() if my == testGen then X.SimEnd() end end)
end)

ns.OnInit(function()
  local fmt = ERR_QUEST_REWARD_EXP_I or "Experience gained: %d."
  fmt = fmt:gsub("%%%d%$", "%%")
  local head = fmt:match("^(.-)%%d")
  if head and #head > 3 then EXP_LINE = "^" .. head:gsub("[%^%$%(%)%.%[%]%*%+%-%?]", "%%%0") end
  local prevQ = ns.QUEST_TURNED_IN -- (LootFeed.lua's: quest money)
  ns.QUEST_TURNED_IN = function(self, id, xp, ...)
    if prevQ then prevQ(self, id, xp, ...) end
    OnQuestTurnedIn(id, xp)
  end
  ns:RegisterEvents("QUEST_TURNED_IN")
  prevSys = ns.CHAT_MSG_SYSTEM
  ns.CHAT_MSG_SYSTEM = OnSystem
  ns:RegisterEvents("CHAT_MSG_SYSTEM")
  local stop = X.onStop
  X.onStop = function() if stop then stop() end; X.onStopQuest() end
end)
