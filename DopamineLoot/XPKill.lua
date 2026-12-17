-- Dopamine Loot: XP on kills (1.5.0, part 1a), on the XP bar module (XPBar.lua). The lock: docs/mockups/xp-kills-p2.html
-- option D with the page's defaults (recipe at the end of docs/leveling.md): a shooting star streaks in from just above
-- the action bars and strikes the fill's front (a tiny freeze, short rays, a soft flash column, sparks thrown forward,
-- embers on the rim, the fill surges past the front and settles); Front inhale before the big star lands, Landing star
-- glint, Rim flare; several kills at once are a volley (two small stars, then the big one). Sound: Absorb with a 2nd
-- blip on pulls, darker on repeat, lower and smaller (tools/render-media.html renders XPK/XPP/XPS*.ogg).
-- Sizes are the mockup's px (its bar is 12 px tall) times S = the real bar's height / 12, so they keep their size
-- against the bar; BIG is the page's own enlargement, kept. Times are the page's.
--
-- How kills are found: every kill sends its own "X dies, you gain N experience" line (party kills too). Kills that
-- arrive together are one group: the first starts a 0.25 s wait, each next one extends it, never past 0.6 s from the
-- first (AoE deaths land within ~0.1-0.4 s; separate kills are a global cooldown or more apart). The XP itself is read
-- from UnitXP (XPBar.lua), so rested and group bonuses are simply counted in.
local _, ns = ...
local X = ns.XPBar
local D = X.D
local P -- the colors for the fill as it shows now (XPBar.Pal), set each frame
local MEDIA = "Interface\\AddOns\\DopamineLoot\\Media\\"

local BIG = 1.35          -- the page's sizes as the user saw them
local TS = 0.17           -- the streak's flight
local WAIT, MAX_WAIT = 0.25, 0.6
local Sstep = X.Sstep
local function rnd(a, b) return a + math.random() * (b - a) end
local function lerp(a, b, u) return a + (b - a) * u end
local function eOut3(u) return 1 - (1 - u) ^ 3 end
local function KOf(n) return n > 1 and 1 + 0.12 * math.min(n - 1, 5) or 1 end -- effects grow with the kill count

-- gradient stops: u, r, g, b, a (0-255 colors, alpha 0-1; times the call's alpha)
local FLASH = { 0, 255, 255, 255, 0, 0.5, 255, 255, 255, 1, 1, 255, 255, 255, 0 }
local RIM_GOLD = { 0, 255, 206, 110, 0, 0.5, 255, 206, 110, 1, 1, 255, 206, 110, 0 }
local RIM_WHITE = { 0, 255, 252, 240, 0, 0.5, 255, 252, 240, 1, 1, 255, 252, 240, 0 }

---------------------------------------------------------------------------
-- Drawing helpers (the page's soft-light helpers: rimBand, softStar, the fade before the bar's rounded ends)
---------------------------------------------------------------------------
local function EndFade(g, x) return Sstep(g.L + 2 * g.S, g.L + 18 * g.S, x) * Sstep(g.R - 2 * g.S, g.R - 18 * g.S, x) end

-- a soft band of light on a rim, brightest in the middle, fading to nothing at both ends (core w, a faint wider sheen)
local function RimBand(g, y, cx, half, al, w, stops)
  if al < 0.01 or half < 1 then return end
  local x0, x1 = math.max(g.L + 3 * g.S, cx - half), math.min(g.R - 3 * g.S, cx + half)
  if x1 - x0 < 1 then return end
  al = al * EndFade(g, cx)
  local hh, ch = (w + 1.8) * g.S / 2, w * g.S / 2
  D.HGrad("top", cx - half, cx + half, y - hh, y + hh, stops, x0, x1, al * 0.3, 1)
  D.HGrad("top", cx - half, cx + half, y - ch, y + ch, stops, x0, x1, al, 2)
end

-- a soft four-point star of light: four arms fading out from a round core
local function SoftStar(x, y, rx, ry, al, w)
  if al < 0.01 then return end
  local hw = w / 2
  D.HGrad("top", x - rx, x, y - hw, y + hw, P.ARM_IN, nil, nil, al, 6)
  D.HGrad("top", x, x + rx, y - hw, y + hw, P.ARM_OUT, nil, nil, al, 6)
  D.VGrad("top", y - ry, y, x - hw, x + hw, P.ARM_IN, al, 6)
  D.VGrad("top", y, y + ry, x - hw, x + hw, P.ARM_OUT, al, 6)
  D.Dot("top", x, y, w * 0.85, 1, 1, 1, al, 7)
end

-- Where the star starts: 10 px (page) above the top of the action bars, or the page's two rows when there are none
-- The flip (as every XP moment): the bar in the top half of the screen mirrors the effect: V -1, the outer edge its bottom
local V, EDGE = 1, 0
local function Flip(g) V = (g.cy > UIParent:GetHeight() / 2) and -1 or 1; EDGE = V == 1 and g.T or g.B end
local function StarTop(g)
  if V == -1 then return g.B - (76 + 10 * BIG) * g.S end -- (flipped: the action bars stay where they are; the star comes from below)
  local ab = MainActionBar or MainMenuBar
  local _, b, _, h = X.Rect(ab)
  local top = (b and b + h > g.T + 10) and (b + h) or (g.T + 76 * g.S)
  return math.max(g.T + 30 * g.S, math.min(g.T + 160 * g.S, top + 10 * BIG * g.S))
end

---------------------------------------------------------------------------
-- Sound: one file per level (the game can't set a sound's volume): the volume steps down with the groups in the last
-- 30 s (100/70/50/35%), a grind steps darker (kills within 4 s of the last, up to 4; a pause or a pull resets it), the
-- pitch walks the pentatonic scale star by star
---------------------------------------------------------------------------
local kv, srep, slast, kn = {}, 0, -99, 0
local function KillVol(now)
  for i = #kv, 1, -1 do if now - kv[i] >= 30 then table.remove(kv, i) end end
  local n = #kv
  kv[#kv + 1] = now
  return math.min(n, 3)
end
local function StarRep(sc, big, now)
  if not big then return srep end
  if sc.n > 1 or now - slast > 4 then srep = 0 else srep = math.min(4, srep + 1) end
  slast = now
  return sc.n > 1 and 0 or srep
end
local function Sound(sc, big, now)
  local rep = StarRep(sc, big, now)
  kn = (kn + 1) % 6
  if ns.settings.noSound then return end
  local name
  if not big then name = ("XPS%d%d"):format(sc.vs, kn)
  elseif sc.n > 1 then name = ("XPP%d%d"):format(sc.vs, kn)
  else name = ("XPK%d%d%d"):format(sc.vs, math.min(rep, sc.vs < 3 and sc.vs or 4), kn) end
  PlaySoundFile(MEDIA .. name .. ".ogg", ns.settings.soundChannel or "SFX")
end

---------------------------------------------------------------------------
-- The scene: one per group of kills
---------------------------------------------------------------------------
-- Front inhale, before the big star lands (0.32 s each side of the hit): the fill's last stretch dims as its light is
-- drawn into the front (3 motes ride in), then flares back softly on the hit
local function Pin(sc, s, g, pre, hx)
  s.pin = s.pin or X.Claim("pin")
  local PL = X.Live(s.pin)
  if PL <= 0 then return end
  local S = g.S
  local u = math.max(0, math.min(1, (pre + 0.32) / 0.32))
  local span = 64 * BIG * S * sc.K
  if pre < 0 and hx > g.L then
    D.HGrad("bar", hx - span, hx, g.B, g.T, P.DIM, g.L, hx, u * PL, 2)
    D.Glow("bar", hx, g.cy, (2 + 7 * u) * BIG * S, 0.5 * u * u * PL, 3, g.L, g.B, hx, g.T)
    if not s.ih then s.ih = {}; for i = 1, 3 do s.ih[i] = { d = rnd(20, 60) * BIG * S, y = rnd(-0.25, 0.25) * g.H } end end
    local pp, al = u ^ 2.4, Sstep(0, 0.2, u) * (1 - Sstep(0.85, 1, u)) * PL
    for i = 1, 3 do
      local o = s.ih[i]
      D.Dot("bar", hx - o.d * (1 - pp), g.cy - o.y * (1 - pp), 1.1 * BIG * S, P.moteN[1], P.moteN[2], P.moteN[3], al, 3, g.L, g.B, hx, g.T)
    end
  elseif pre >= 0 and pre < 0.3 then
    local x1 = hx + 3 * BIG * S
    D.HGrad("bar", x1 - span, x1, g.B, g.T, P.FLAREBACK, g.L, g.R, (1 - Sstep(0, 0.3, pre)) * PL, 3)
  end
end

local function Hit(sc, s, big, tx, g, now)
  s.hit = sc.t
  sc.tgt = math.max(sc.tgt, s.share)
  X.To(sc.from + sc.f * sc.tgt)
  local k = big and 1.3 * s.k or 0.5
  X.Freeze((big and 0.045 or 0.015) * (1 + (k - 1) * 0.5))
  Sound(sc, big, now)
  local S = g.S
  for i = 1, big and (sc.n > 1 and 14 or 10) or 4 do -- sparks thrown forward and up
    local an, vv = rnd(-2.6, -0.35), rnd(90, 210) * BIG * S * s.k
    X.Spark(tx, EDGE, math.cos(an) * vv + 40 * BIG * S, -math.sin(an) * vv * V, 600 * S * V, rnd(0.35, 0.6), rnd(1.4, 2.1) * BIG * S, i % 3 == 1)
  end
  local f = { x = tx, at = sc.t, k = s.k, big = big, atAge = now }
  if big then
    f.rim, f.sg = X.Claim("rim"), X.Claim("sg")
    if s.share == 1 and ns.XPRest then ns.XPRest.KillHit(sc.vs, tx, sc.f) end -- (rested: the stretch flares)
    f.emb = {}
    for i = 1, 5 do f.emb[i] = { x = tx + rnd(-14, 0) * BIG * S, life = rnd(0.5, 0.9) } end
    sc.bf = sc.bf or f
  end
  sc.fx[#sc.fx + 1] = f
end

local function Update(sc, edt, _, now)
  local g = X.Geo()
  if not g then return true end
  sc.t = sc.t + edt
  P = X.Pal()
  local S = g.S
  Flip(g)
  sc.sy = sc.sy or StarTop(g)
  local hx = X.HeadX()
  for _, s in ipairs(sc.stars) do
    if s.share == 1 then
      local pre = sc.t - (s.at + TS)
      if pre >= -0.32 and pre < 0.32 then Pin(sc, s, g, pre, hx) end
    end
  end
  -- the stars: a short bright streak at a slant, then the strike
  for _, s in ipairs(sc.stars) do
    local t = sc.t - s.at
    if not s.hit and t >= 0 then
      local big = s.share == 1
      local tx = X.PosX(sc.from + sc.f * s.share)
      local sx = math.max(g.L + 6 * S, tx - 64 * BIG * S + s.dx * BIG * S)
      local sy, ty = big and sc.sy or sc.sy - 6 * BIG * S * V, g.cy + S * V
      if t < TS then
        local u = t / TS
        local e = u * (0.55 + 0.45 * u)
        local x, y = lerp(sx, tx, e), lerp(sy, ty, e)
        local u0 = math.max(0, (t - 0.133) / TS) -- the tail: where the head was 8 frames ago (the page's trail of 9)
        local e0 = u0 * (0.55 + 0.45 * u0)
        D.Line(lerp(sx, tx, e0), lerp(sy, ty, e0), x, y, 2.6 * BIG * S * s.k, P.coreN[1], P.coreN[2], P.coreN[3], 0.95, "XPTail", 3)
        local r = 2 * BIG * S * s.k
        D.Glow("top", x, y, r * 2.6, 0.55, 3)
        D.Dot("top", x, y, r, 1, 1, 1, 1, 4)
      else
        Hit(sc, s, big, tx, g, now)
      end
    end
  end
  -- after each strike: short rays, a soft flash column inside the bar, embers on the rim
  for _, f in ipairs(sc.fx) do
    local a = sc.t - f.at
    if a < 0.14 then
      local fl = 1 - a / 0.14
      local kk = f.big and f.k or f.k * 0.6
      local r1, r2 = 3 * BIG * S, (6 + 9 * (1 - fl)) * BIG * S * kk
      for i = 0, 5 do
        local an = -math.pi / 2 + (i - 2.5) * 0.5
        local c, sn = math.cos(an), -math.sin(an) -- (y up)
        D.Line(f.x + c * r1, EDGE + sn * r1 * V, f.x + c * r2, EDGE + sn * r2 * V, 1.6 * S, 1, 1, 1, fl, nil, 2)
      end
      local hw = 2.6 * BIG * S
      D.HGrad("bar", f.x - hw, f.x + hw, g.B, g.T, FLASH, g.L, g.R, fl * fl, 3)
    end
    if f.emb then
      for _, e in ipairs(f.emb) do
        if a < e.life then D.Dot("top", e.x, EDGE + 0.8 * S * V, S, 1, 236 / 255, 200 / 255, 1 - a / e.life, 4) end
      end
    end
  end
  -- Fill surge: on the big hit, a soft brightening shoots past the front and settles back
  local bf = sc.bf
  if bf then
    local a = sc.t - bf.at
    local over = 10 * BIG * S * bf.k * math.sin(math.min(1, a / 0.05) * math.pi / 2) * math.exp(-math.max(0, a - 0.05) * 8)
    over = math.min(over, g.R - hx)
    if over > 0.4 * S then D.HGrad("bar", hx - 3 * S, hx + over, g.B, g.T, P.SURGE, g.L, g.R, 1, 3) end
  end
  -- drawn last: Rim flare (both gold rims flare around the strike, a white core cooling to gold) and the Landing star
  for _, f in ipairs(sc.fx) do
    if f.big then
      local a = sc.t - f.at
      if a < 0.85 then
        local L = X.Live(f.rim)
        local al = Sstep(0, 0.04, a) * math.exp(-a * 3.4) * L
        local half = 44 * BIG * S * sc.K * (0.8 + 0.2 * eOut3(math.min(1, a / 0.2)))
        local wh = 1 - Sstep(0.04, 0.5, a)
        for side = 1, 2 do
          local y = side == 1 and g.T + 0.5 * S or g.B - 0.5 * S
          RimBand(g, y, f.x, half, al, 2.4, RIM_GOLD)
          RimBand(g, y, f.x, half * 0.55, al * wh, 2.2, RIM_WHITE)
        end
      end
      local ag = now - f.atAge -- real time: it lands during the hit's freeze
      if ag < 0.4 then
        local L = X.Live(f.sg)
        local v = math.min(1, ag / 0.1)
        local r = lerp(24 * BIG * S * sc.K, 5 * BIG * S, v * v)
        local al = (ag < 0.1 and 0.7 + 0.3 * v or 1 - Sstep(0.1, 0.4, ag)) * L
        local cap = g.H / 2 + S
        local ry = ag < 0.1 and math.min(cap * 1.5, r * 0.8) or math.min(cap, r)
        if ag < 0.1 then D.Glow("top", hx, g.cy, r * 0.5, 0.25 * al, 5) end
        SoftStar(hx, g.cy, ag < 0.1 and r or r * (1 - 0.4 * Sstep(0.1, 0.4, ag)), ry, al, (ag < 0.1 and 2 + 0.4 * v or 1.8) * S)
      end
    end
  end
  -- done: every star landed, the fill caught up, the big hit's last light gone
  local all = true
  for _, s in ipairs(sc.stars) do if not s.hit then all = false end end
  if not X.Shown() then return true end
  return all and bf and sc.t - bf.at > 1.2 and X.Shown() >= math.min(X.Real() or 0, sc.from + sc.f) - 0.0005
end

local function NewScene(from, gain, n, now)
  local sc = { t = 0, from = from, f = gain, n = n, K = KOf(n), tgt = 0, fx = {}, update = Update, vs = KillVol(now) }
  if n > 1 then -- Pull = volley: two small stars (tak-tak), then the big one with the rest
    sc.stars = { { at = 0.1, k = 0.7, share = 0.2, dx = -16 }, { at = 0.19, k = 0.75, share = 0.4, dx = 12 }, { at = 0.3, k = 1.3, share = 1, dx = 0 } }
  else
    sc.stars = { { at = 0.1, k = 1, share = 1, dx = 0 } }
  end
  X.Commit(from + gain)
  if ns.XPTenth then ns.XPTenth.Watch(from, from + gain) end -- (a 10% mark it crosses plays once the fill passes it)
  return sc
end

---------------------------------------------------------------------------
-- Kills into groups
---------------------------------------------------------------------------
local group, gen = nil, 0
local function Flush(tries)
  local gr = group
  group = nil
  local from, to = X.Committed(), X.Real()
  if (not from or not to or to <= from + 1e-7) and tries < 3 then -- the XP itself hasn't come yet: a little longer
    group = gr
    C_Timer.After(0.1, function() if group == gr then Flush(tries + 1) end end)
    return
  end
  X.Busy("kill", false)
  if not from or not to or to <= from then return end
  X.Run(NewScene(from, to - from, gr.n, GetTime()))
end

local testGen = 0
X.onStop = function() group = nil; gen = gen + 1; testGen = testGen + 1 end -- (a new test ends the last one's timers)

local function AddKill(force)
  if not force and (ns.settings.noXP or X.InSim() or not X.Find()) then return end -- (a test runs on pretend XP)
  local now = GetTime()
  if not group then group = { n = 0, start = now } end
  X.Busy("kill", true)
  group.n = group.n + 1
  gen = gen + 1
  local my, gr = gen, group
  C_Timer.After(math.max(0, math.min(WAIT, gr.start + MAX_WAIT - now)), function() if my == gen and group == gr then Flush(0) end end)
end

-- "%s dies, you gain %d experience." (and its rested / group / raid versions, which start the same) as a pattern
local KILL
local function KillPattern()
  local fmt = COMBATLOG_XPGAIN_FIRSTPERSON or "%s dies, you gain %d experience."
  fmt = fmt:gsub("%%%d%$", "%%")
  if not fmt:find("%%s") or not fmt:find("%%d") then return "dies, you gain" end
  -- the format up to and including its last placeholder (the rested/group versions add text after it), in any order
  local head = fmt:match("^(.*%%[sd])")
  local p = head:gsub("[%^%$%(%)%.%[%]%*%+%-%?]", "%%%0")
  p = p:gsub("%%s", "\1"):gsub("%%d", "\2")
  p = p:gsub("\1", ".+"):gsub("\2", "[%%d%%.,]+")
  return "^" .. p
end

function ns:CHAT_MSG_COMBAT_XP_GAIN(msg)
  if type(msg) ~= "string" or ns.Secret(msg) then return end
  if msg:find(KILL) then AddKill() end
end
function ns:PLAYER_XP_UPDATE() X.OnXP() end

---------------------------------------------------------------------------
-- Tests (the XP bar page): a pretend XP value, then kills fed through the same grouping as real ones; the real
-- XP comes back once everything has landed
---------------------------------------------------------------------------
local PLANS = { -- { seconds, kills } ; the page's moments
  kill = { { 0, 1 } },
  pull = { { 0, 5 } },
  grind = { { 0, 1 }, { 1.2, 1 }, { 2.4, 1 }, { 3.6, 1 }, { 4.8, 1 }, { 6, 1 }, { 7.2, 1 }, { 8.4, 1 } },
  pulls = { { 0, 5 }, { 2, 5 }, { 4, 5 } },
  level = { { 0, 1 } },
  c70 = { { 0, 1 } },
  grind60 = { { 0, 1 }, { 1.2, 1 }, { 2.4, 1 }, { 3.6, 1 }, { 4.8, 1 }, { 6, 1 }, { 7.2, 1 }, { 8.4, 1 } },
}
local STARTS = { c70 = 0.692, grind60 = 0.565 } -- (fractions of the level the test starts at)
ns.AddAction("xpkill", function(arg)
  local plan = PLANS[arg] or PLANS.kill
  local start
  if arg == "level" then local r = UnitLevel("player") or 1; start = r + 0.992 end
  if STARTS[arg] then start = (UnitLevel("player") or 1) + STARTS[arg] end
  local look = X.testLook or ns.settings.testXPLook
  X.testLook = nil
  if not X.SimStart(start, look) then return end
  if ns.XPRest then ns.XPRest.SimFor() end
  testGen = testGen + 1
  local my = testGen
  for i, step in ipairs(plan) do
    C_Timer.After(step[1] + 0.05, function()
      if my ~= testGen or not X.InSim() then return end
      for j = 1, step[2] do X.SimGain(0.011 + 0.001 * ((i + j) % 3)); AddKill(true) end
    end)
  end
  C_Timer.After(plan[#plan][1] + 0.8, function() if my == testGen then X.SimEnd() end end)
end)

ns.OnInit(function()
  KILL = KillPattern()
  X.enabled = function() return not ns.settings.noXP end
  ns:RegisterEvents("CHAT_MSG_COMBAT_XP_GAIN", "PLAYER_XP_UPDATE", "PLAYER_LEVEL_UP")
  -- in the world: the XP as it is (after Bag.lua's and LootFeed.lua's own handlers)
  local prev = ns.PLAYER_ENTERING_WORLD
  ns.PLAYER_ENTERING_WORLD = function(self, ...)
    if prev then prev(self, ...) end
    X.Resync()
  end
  ns:RegisterEvents("PLAYER_ENTERING_WORLD")
end)
function ns:PLAYER_LEVEL_UP(level) X.LevelUp(level); C_Timer.After(0.2, X.OnXP) end -- (the level can come after its XP; XPBar.lua handles both orders)

---------------------------------------------------------------------------
-- The page: tests (the main switch is on the first page)
---------------------------------------------------------------------------
local page
ns.OnInit(function()
  if page then return end
  local N = ns.Native
  local cat, layout = N.Page("XP bar", ns.settingsCategory)
  page = cat
  N.Header(layout, "Try it (your real XP comes back afterwards)")
  N.Choice(cat, "testXPLook", "Test colors", {
    { "auto", "As your bar is now" }, { "rested", "Rested (blue)" }, { "normal", "Not rested (purple)" },
  }, "auto", "The look the tests below play in: your bar as it is, or rested (blue) or not rested (purple). Real kills always follow your bar.")
  N.Button(layout, "One kill", "Test kill", function() ns.RunAction("xpkill", "kill") end,
    "A shooting star strikes the end of your XP and the bar fills on, as for one kill.")
  N.Button(layout, "Five kills at once", "Test pull", function() ns.RunAction("xpkill", "pull") end,
    "An AoE pull: two small stars, then a big one with the rest of the XP.")
  N.Button(layout, "Grinding", "Test grind", function() ns.RunAction("xpkill", "grind") end,
    "Eight kills, one every 1.2 seconds: the sound gets a little darker and quieter on each repeat.")
  N.Button(layout, "Three pulls in a row", "Test pulls", function() ns.RunAction("xpkill", "pulls") end,
    "Three pulls of five, two seconds apart.")
  N.Choice(cat, "xpFinale", "Level-up finale", {
    { "turns", "In turns (each level the next)" }, { "FB", "Forge strikes" }, { "FD", "Lit fuse" }, { "BR", "Boiling over" },
    { "off", "Off (the bar just rolls over)" },
  }, "turns", "When the bar fills up, it heats up and ends in a finale before the new level starts: hammer blows and a final strike, a lit fuse that detonates, or a boil that sends bubbles up the screen. In turns plays the next one each level.")
  N.Button(layout, "A kill that levels you", "Test level", function() ns.RunAction("xpkill", "level") end,
    "Pretends you are a kill away from the next level: the bar fills to the end and plays the level-up finale (as set above).")
  N.Button(layout, "Level-up: Forge strikes", "Test forge", function() ns.RunAction("xplevel", "FB") end,
    "Hammer blows at the centre heat the bar to white-hot, then one massive last blow (with XP bar effects on).")
  N.Button(layout, "Level-up: Lit fuse", "Test fuse", function() ns.RunAction("xplevel", "FD") end,
    "Two sparks race to the ends, the ends crack and two fronts meet in a detonation.")
  N.Button(layout, "Level-up: Boiling over", "Test boil", function() ns.RunAction("xplevel", "BR") end,
    "The bar boils, then big bubbles break free and float up the screen.")
  N.Button(layout, "A kill crossing 70%", "Test 10%", function() ns.RunAction("xpkill", "c70") end,
    "The kill's star lands, then a wall of sparks shoots up off the finished part and patters back down.")
  N.Button(layout, "Grinding across 60%", "Test grind 10%", function() ns.RunAction("xpkill", "grind60") end,
    "Eight kills in a row; one of them crosses the 60% mark.")
  N.Button(layout, "A quest turn-in", "Test quest", function() ns.RunAction("xpquest", "quest") end,
    "A blast at the end of your XP throws motes over the bar; they are sucked back in, ticking up a scale, and snap in.")
  N.Button(layout, "A big quest (10-25% of a level)", "Test big", function() ns.RunAction("xpquest", "big") end,
    "The three notches behind the end burst one after another first.")
  N.Button(layout, "A huge quest (25%+ of a level)", "Test huge", function() ns.RunAction("xpquest", "huge") end,
    "Six notches burst in a chain before the gulp.")
  N.Button(layout, "A quest hub run", "Test hub", function() ns.RunAction("xpquest", "hub") end,
    "Two quick turn-ins (the second feeds the first one's motes), then two more after the snap (short repeats).")
  N.Button(layout, "Discovering an area", "Test discovery", function() ns.RunAction("xpdiscover") end,
    "The whole bar takes one soft breath of light as the new XP eases in.")
  N.Button(layout, "A rested kill", "Test rested kill", function() ns.RunAction("xprest", "kill") end,
    "On the kill's hit the rested part of the bar flares and a band of light runs to the rested marker.")
  N.Button(layout, "Grinding while rested", "Test rested grind", function() ns.RunAction("xprest", "grind") end,
    "Eight rested kills in a row: the rested blip gets darker and quieter on each repeat.")
  N.Button(layout, "Rested runs out", "Test runs out", function() ns.RunAction("xprest", "out") end,
    "A kill uses up the last rested XP: a blue ghost of the bar lifts off and fades, the purple underneath.")
  N.Button(layout, "The bar turns blue", "Test turns blue", function() ns.RunAction("xprest", "blue") end,
    "Resting in an inn or a city gives you your first rested XP: a breath of light turns the bar blue.")
  N.Button(layout, "Resting in an inn (already rested)", "Test resting", function() ns.RunAction("xprest", "area") end,
    "Walking in: the frame lights up from the rested marker; then the slow resting breath (every 7 seconds); then walking out.")
  N.Button(layout, "Walking into an inn, not rested", "Test inn", function() ns.RunAction("xprest", "inn") end,
    "The bar turns blue, the resting breath fades in, then walking out.")
  N.Button(layout, "A rested level-up", "Test rested level", function() ns.RunAction("xprest", "level") end,
    "The finale knocks the rested marker loose; it flies over and lands on the fresh bar. (Quests, 10% and discovery get their rested touch when Test colors is Rested.)")
end)
