-- Dopamine Loot: rested XP on the XP bar (1.5.0, part 1d), on the XP bar module and the light kit. The locks
-- (docs/leveling.md "1d Rested", sounds in its 1g entries; pages docs/mockups/xp-rested.html, xp-rested-snd.html):
--   the rested kill   K3 Stretch flares: on the kill's hit the rested stretch (the front to the game's rested marker)
--                     flashes, a band of light runs along it to the marker and ends in a glint; sound: the kill's own
--                     plus one Darker-when-grinding blip (XRK<volume step><kill in a row>)
--   runs out          U Ghost lifts off: when the last rested is used, a blue afterimage of the fill pops off the bar
--                     and lifts away, the purple already underneath; a purple edge settles it; sound Echoes away (XRO)
--   turns blue        BB Breath of blue: the first rested gained in a rested area (not at login): a crest runs from the
--                     bar's start to the front turning the fill blue behind it, the stretch and marker fade in, the
--                     breath runs back; sound today's chord (XRB<chord>)
-- Page px are times S (the bar's height / 12); "below the bar's top" goes through K.Y (the flip). The rested stretch and
-- marker are the game's own (bar.ExhaustionLevelFillBar, bar.ExhaustionTick): read, and only faded, never hidden.
-- Deliberate differences: the game's marker vanishes the moment rested runs out (the page fades it over .2 s); turning
-- blue fades the game's stretch and marker in (the page grows the stretch from the front); no screen shake.
local _, ns = ...
local UIParent = ns.Stage("xp") -- (the whole screen, or a preview box: Core.lua)
local X = ns.XPBar
local K = ns.XPKit
local D = X.D
local clamp, lerp, rnd = K.clamp, K.lerp, K.rnd
local R = {}
ns.XPRest = R

local BIG = 1.35
local RB = { 150 / 255, 195 / 255, 1 }
local RBW = { 215 / 255, 232 / 255, 1 }
local LCP = { 196 / 255, 150 / 255, 1 }
local function ss(u) u = clamp(u); return u * u * (3 - 2 * u) end

---------------------------------------------------------------------------
-- Rested state: the game's (GetXPExhaustion), or a test's pretend pool
---------------------------------------------------------------------------
local exh, restedAt, loginAt = 0, -99, GetTime() -- (loginAt: no turn-blue or run-out in the first seconds: the login)
local function ReadExh()
  local e = GetXPExhaustion and GetXPExhaustion()
  if e ~= nil and ns.Secret(e) then return nil end
  return (type(e) == "number" and e > 0) and e or 0
end
-- a test's rested: { f0 = the position it starts at, pool = rested left as a fraction of a level, used, gone }
R.sim = nil
local function Sim() if R.sim and not X.InSim() then R.sim = nil end return R.sim end

-- was this gain rested (a bonus)? The game may drop the rested before the kill's star lands: a short memory
function R.Bonused()
  if X.InSim() then local s = Sim(); return s ~= nil and not s.gone end
  return exh > 0 or GetTime() - restedAt < 2
end

-- rested now (a touch on a moment plays)
function R.Has()
  if X.InSim() then local s = Sim(); return s ~= nil and not s.gone end
  return exh > 0
end

-- the fill's end as it shows now (ours while an effect owns it, else the game's)
local function Head(g)
  if X.Shown() then return X.HeadX() end
  return X.PosX(X.Real() or 0)
end
-- the rested marker: x, y (y nil: past the bar's end, no marker); nil when there is no rested
-- The marker is the game's own (bar.ExhaustionTick, its pip sitting on the bar's top edge; in game 2026-12-16 the
-- mockups' marker above the bar didn't exist): its spot is read from it, and the marker's light is its own art lit up
-- (TickFlash: an additive copy of the pip, a little bigger), with a soft glow behind
local function TickOf()
  local bar = X.Find()
  local tick = bar and bar.ExhaustionTick
  local nt = tick and (tick.Normal or (tick.GetNormalTexture and tick:GetNormalTexture()))
  return tick, nt
end
local function MarkY(g)
  local tick = TickOf()
  if tick then
    local _, b, _, h = X.Rect(tick)
    if b and h and h > 0 then return b + h / 2 end
  end
  return g.T
end
local flF, flash, flN = nil, {}, 0
local function TickFlash(x, y, k, grow)
  if k <= 0.01 then return end
  local tick, nt = TickOf()
  if not nt then return end
  if not flF then flF = CreateFrame("Frame", nil, UIParent); flF:SetAllPoints(UIParent); ns.Layer(UIParent, flF, "HIGH") end
  flN = flN + 1
  local t = flash[flN]
  if not t then t = flF:CreateTexture(nil, "ARTWORK"); t:SetBlendMode("ADD"); flash[flN] = t end
  local a = nt:GetAtlas()
  if a then if t.atlas ~= a then t.atlas = a; t:SetAtlas(a) end
  else t.atlas = nil; t:SetTexture(nt:GetTexture()); t:SetTexCoord(nt:GetTexCoord()) end
  local _, _, w, h = X.Rect(tick)
  w, h = (w and w > 0) and w or 10, (h and h > 0) and h or 14
  local s = 1 + (grow or 0)
  t:ClearAllPoints()
  t:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x, y)
  t:SetSize(w * s, h * s)
  t:SetVertexColor(RBW[1], RBW[2], RBW[3], math.min(1, k))
  t:Show()
end
local function FlashEnd() -- (the frame's end: unused flashes hidden)
  for i = flN + 1, #flash do flash[i]:Hide() end
  flN = 0
end
X.extras = X.extras or {}
X.extras[#X.extras + 1] = { draw = FlashEnd, alive = function() return false end, stop = function() flN = 0; FlashEnd() end }

function R.Marker(g)
  local s = Sim()
  if s then
    if s.gone then return nil end
    local sh = X.Shown() or s.f0
    local f = (s.f0 - math.floor(s.f0)) + s.pool + (sh - s.f0) * (s.half and 0.5 or 1) -- (a kill test: half of each gain
    -- is the bonus, the page's restEnd; other moments use no rested: the stretch moves on with the fill)
    if f >= 0.99 then return g.R, nil end
    return g.L + g.W * math.max(0, f), MarkY(g)
  end
  local bar = X.Find()
  local tick = bar and bar.ExhaustionTick
  if tick and tick:IsShown() then
    local l, b, w, h = X.Rect(tick)
    if l then return l + w / 2, b + h / 2 end
  end
  if exh > 0 and X.OwnSpot() then -- (the own spot has no game marker: where the rested runs out, worked out)
    local max, real = UnitXPMax("player"), X.Real()
    if max and max > 0 and real and not ns.Secret(max) then
      local f = (real - math.floor(real)) + exh / max
      if f < 0.99 then return g.L + g.W * f, g.T end
    end
  end
  if exh > 0 then return g.R, nil end -- (the stretch reaches past this level: no marker, the bar's end)
  return nil
end

---------------------------------------------------------------------------
-- The rested kill: K3 Stretch flares (on the hit, its own clock)
---------------------------------------------------------------------------
-- stops for D.HGrad: u, r, g, b (0-255), a; the alphas are set per frame
local FL = { 0, 215, 232, 255, 0, 1, 150, 195, 255, 0 }
local BAND = { 0, 150, 195, 255, 0, 0.8, 215, 232, 255, 0, 1, 215, 232, 255, 0 }
local function KUpdate(sc, edt)
  local g = X.Geo()
  if not g then return true end
  K.Frame(g)
  sc.t = sc.t + edt
  local a, S = sc.t, g.S
  local mx, my = R.Marker(g)
  if not mx then return a > 0.6 end
  local tx = sc.tx
  D.mode = "ADD"
  if mx > tx + 2 * S then
    if a < 0.14 then
      FL[5], FL[10] = 0.6 * (1 - a / 0.14), 0.12 * (1 - a / 0.14)
      D.HGrad("bar", tx, mx, g.B, g.T, FL, g.L, g.R, 1, 4)
    end
    local u = math.min(1, a / 0.25)
    local px = lerp(tx, mx, 1 - (1 - u) ^ 2)
    local al = 1 - math.max(0, (a - 0.22) / 0.15)
    if al > 0 then
      BAND[10] = al
      D.HGrad("bar", px - 30 * BIG * S, px + 4 * BIG * S, g.B, g.T, BAND, tx, mx, 1, 4)
    end
  end
  local ma = a - 0.24
  if my and ma > 0 and ma < 0.3 then
    K.Glow(mx, my, 12 * BIG * S * (1 + ma), RB, 0.9 * (1 - ma / 0.3), 3)
    TickFlash(mx, my, 1 - ma / 0.3, 0.15 + ma)
  end
  return a > 0.6
end

local rep, repT = 0, -99
-- from the kill scene's big hit: vs = the kill's volume step (0-3), tx = where it struck, gain = the gain (a level's
-- fraction, for a test's pool)
function R.KillHit(vs, tx, gain)
  if ns.settings.noXP or not R.Bonused() then return end
  local now = GetTime()
  rep = (now - repT < 6) and math.min(4, rep + 1) or 0 -- (kills in a row: darker; back after a 6 s pause)
  repT = now
  K.Play(("XRK%d%d"):format(math.max(0, math.min(3, vs or 0)), rep))
  X.Run({ t = 0, tx = tx, update = KUpdate })
  local s = Sim()
  if s and not s.gone then -- (a test: half the gain was the bonus; the pool used up = it runs out)
    s.used = (s.used or 0) + (gain or 0) / 2
    if s.used >= s.pool then s.gone = true; R.RunOut() end
  end
end

---------------------------------------------------------------------------
-- Rested runs out: U Ghost lifts off (once the fill has caught up with the last rested gain)
---------------------------------------------------------------------------
local GHOST = { 0, 50, 95, 205, 0.6, 1, 110, 160, 245, 0.8 } -- bottom -> top (y up)
local GHOSTF = { 0, 110, 160, 245, 0.8, 1, 50, 95, 205, 0.6 } -- (flipped: the page's top is the game's bottom)
local function Span(rel0, rel1) local y0, y1 = K.Y(rel0), K.Y(rel1); if y0 > y1 then y0, y1 = y1, y0 end return y0, y1 end
local function OUpdate(sc, _, dt)
  local g = X.Geo()
  if not g then return true end
  K.Frame(g)
  local S = g.S
  if not sc.h then -- waiting for the last bonus to land (at most 2.5 s)
    sc.wait = sc.wait + dt
    local sh, re = X.Shown(), X.Real()
    if (sc.wait < 0.1 or (sh and re and sh < re - 0.0005)) and sc.wait < 2.5 then return false end
    sc.h = Head(g)
    X.Wipe(nil) -- (the purple shows now)
    X.SetLook("normal") -- (a test's pretend rested is gone too)
    K.Play("XRO")
    local top = K.Top()
    for _ = 1, 7 do
      X.Spark(rnd(g.L + 4 * S, math.max(g.L + 5 * S, sc.h - 4 * S)), top, rnd(-25, 25) * BIG * S, rnd(40, 70) * BIG * S * K.V,
        500 * S * K.V, rnd(0.25, 0.4), rnd(1.3, 1.6) * BIG * S, false)
    end
  end
  sc.t = sc.t + dt
  local a, h = sc.t, sc.h
  if h <= g.L + S then return a > 0.65 end
  D.mode = "ADD"
  local u = clamp(a / 0.32)
  local lift = a < 0.05 and 3 * BIG * a / 0.05 or 3 * BIG + 10 * BIG * (1 - (1 - u) ^ 2)
  local al = (1 - u) ^ 1.3
  if al > 0.004 then
    local y0, y1 = Span(12 - lift, -lift)
    D.VGrad("top", y0, y1, g.L, h, K.V == 1 and GHOST or GHOSTF, al, 3)
    local t0, t1 = Span(-lift, -lift + 1.4 * BIG)
    D.Rect("top", g.L, t0, h, t1, RBW[1], RBW[2], RBW[3], al, 4)
    local b0, b1 = Span(12 - lift - 1.5 * BIG, 12 - lift)
    D.Rect("top", g.L, b0, h, b1, RBW[1], RBW[2], RBW[3], al, 4)
  end
  if a >= 0.32 then
    local k = (a - 0.32) / 0.3
    if k < 1 then local e0, e1 = Span(-1.4 * BIG, 1.4 * BIG); D.Rect("top", g.L, e0, h, e1, LCP[1], LCP[2], LCP[3], 0.95 * (1 - k), 4) end
  end
  if a < 0.22 then
    local s0, s1 = Span(0, 4 * BIG)
    D.Rect("bar", g.L, s0, h, s1, RBW[1], RBW[2], RBW[3], 1 - a / 0.22, 4)
  end
  return a > 0.65
end
local outPending
local KEEPBLUE = { base = "rested", over = "normal", f = 0 }
function R.RunOut()
  if ns.settings.noXP or not X.Find() or outPending then return end
  if X.Shown() then X.Wipe(KEEPBLUE) end -- (blue until the ghost pops off)
  outPending = true
  X.Run({ t = 0, wait = 0, update = OUpdate, onEnd = function() outPending = nil end })
end

---------------------------------------------------------------------------
-- The bar turns blue: BB Breath of blue (2.4 s)
---------------------------------------------------------------------------
local CREST = { 0, 215, 232, 255, 0, 1, 215, 232, 255, 0.85 }
local GROW = { 0, 150, 195, 255, 0, 0.85, 215, 232, 255, 0, 1, 235, 242, 255, 0 } -- (alphas per frame)
local bandGrow = 1 -- how much of the rested stretch shows (turning blue grows it from the front; a test's copy follows)
local TRAIL = { 0, 150, 195, 255, 0, 1, 150, 195, 255, 0.3 }
local BACK = { 0, 215, 232, 255, 0, 1, 150, 195, 255, 0 }
-- the game's rested stretch and marker: faded (never hidden); kept by reference so they always come back to 1 (when
-- the bar is gone X.Find finds nothing). In a test they show the real XP, not the test's: the game's stay hidden and
-- the test draws copies of them (the game's own art) at its pretend spots; the effects' fades go to the copies.
local faded = {} -- [region] = "tick" | "band" | "text"
local tickA, bandA = 1, 1 -- what the effects want for the marker and the stretch
local function SetRest(ta, ba)
  tickA, bandA = ta, ba
  if X.InSim() then return end
  local bar = X.Find()
  if bar then
    if bar.ExhaustionLevelFillBar then faded[bar.ExhaustionLevelFillBar] = "band" end
    if bar.ExhaustionTick then faded[bar.ExhaustionTick] = "tick" end
  end
  for f, kind in pairs(faded) do f:SetAlpha(kind == "tick" and ta or (kind == "band" and ba or 1)) end
  if ta >= 1 and ba >= 1 then wipe(faded) end
end
local function GameRest(a) SetRest(a, a) end
R.GameRest = GameRest

local cBand, cPipF, cPip, simHid
local function SimOver()
  if not simHid then return end
  simHid = false
  if cBand then cBand:Hide() end
  if cPipF then cPipF:Hide() end
  SetRest(1, 1) -- (a scene still running sets its own again next frame)
end
X.onSimOver = SimOver
local function Copies(g)
  local bar = X.Find()
  if not bar then return end
  local tick, band = bar.ExhaustionTick, bar.ExhaustionLevelFillBar
  local text = bar.OverlayFrame and bar.OverlayFrame.Text
  if tick then faded[tick] = "tick"; tick:SetAlpha(0) end
  if band then faded[band] = "band"; band:SetAlpha(0) end
  if text then faded[text] = "text"; text:SetAlpha(0) end -- ("XP 1234 / 5000": the real numbers)
  simHid = true
  local s = Sim()
  local mx = s and not s.gone and R.Marker(g)
  local sb, sw = g.sb, g.sb:GetWidth()
  local u0 = (Head(g) - g.L) / g.W
  local u1 = mx and math.min(1, (mx - g.L) / g.W)
  local ub = u1 and u0 + (u1 - u0) * bandGrow -- (turning blue: the stretch grows from the front)
  if band and band.GetAtlas and u1 and u1 > u0 + 0.002 and bandA > 0.01 then
    if not cBand or cBand:GetParent() ~= band:GetParent() then
      if cBand then cBand:Hide() end
      cBand = band:GetParent():CreateTexture(nil, "ARTWORK")
      for i = 1, (band.GetNumMaskTextures and band:GetNumMaskTextures() or 0) do local m = band:GetMaskTexture(i); if m then cBand:AddMaskTexture(m) end end
    end
    local layer, sub = band:GetDrawLayer()
    cBand:SetDrawLayer(layer, sub or 0)
    local a = band:GetAtlas()
    if a then cBand:SetAtlas(a) else cBand:SetTexture(band:GetTexture()) end
    local r, gg, b = band:GetVertexColor()
    cBand:SetVertexColor(r, gg, b, 1)
    cBand:SetBlendMode(band:GetBlendMode() or "BLEND")
    cBand:ClearAllPoints()
    cBand:SetPoint("TOPLEFT", sb, "TOPLEFT", sw * u0, 0)
    cBand:SetPoint("BOTTOMRIGHT", sb, "BOTTOMLEFT", sw * ub, 0)
    cBand:SetAlpha(bandA)
    cBand:Show()
  elseif cBand then cBand:Hide() end
  local nt = tick and (tick.Normal or (tick.GetNormalTexture and tick:GetNormalTexture()))
  if nt and u1 and u1 < 0.99 and tickA > 0.01 then
    if not cPipF or cPipF:GetParent() ~= tick:GetParent() then
      if cPipF then cPipF:Hide() end
      cPipF = CreateFrame("Frame", nil, tick:GetParent())
      cPip = cPipF:CreateTexture(nil, "ARTWORK")
      cPip:SetAllPoints(cPipF)
    end
    cPipF:SetFrameStrata(tick:GetFrameStrata())
    cPipF:SetFrameLevel(tick:GetFrameLevel())
    local a = nt:GetAtlas()
    if a then cPip:SetAtlas(a) else cPip:SetTexture(nt:GetTexture()); cPip:SetTexCoord(nt:GetTexCoord()) end
    cPip:SetBlendMode(nt:GetBlendMode() or "BLEND")
    cPipF:SetSize(tick:GetSize())
    local _, _, _, _, oy = tick:GetPoint(1)
    cPipF:ClearAllPoints()
    cPipF:SetPoint("CENTER", sb, "LEFT", sw * u1, oy or 2)
    cPipF:SetAlpha(tickA)
    cPipF:Show()
  elseif cPipF then cPipF:Hide() end
end
X.extras = X.extras or {}
X.extras[#X.extras + 1] = {
  draw = function(_, g) if X.InSim() then Copies(g) elseif simHid then SimOver() end end,
  alive = function() return false end,
  stop = SimOver,
}
local function MGlow(mx, gy, S, k)
  if k <= 0.01 then return end
  K.Glow(mx, gy, (8 + 5 * k) * BIG * S, RB, 0.7 * k, 3)
  TickFlash(mx, gy, 0.9 * k, 0.15 * k)
end
local function BUpdate(sc, _, dt)
  local g = X.Geo()
  if not g then return true end
  K.Frame(g)
  sc.t = sc.t + dt
  local a, S = sc.t, g.S
  local h = Head(g)
  local mx, my = R.Marker(g)
  if not mx or mx < h then mx = math.min(g.R, h + 0.03 * g.W) end
  my = my or MarkY(g)
  local gy = my -- (on the game's marker itself)
  D.mode = "ADD"
  if a < 1.0 then
    GameRest(0)
    local p = ss(a / 1.0)
    local x = lerp(g.L, h, p)
    if sc.held then sc.w.f = (x - g.L) / g.W; X.Wipe(sc.w) end
    D.HGrad("bar", x - 9 * BIG * S, x + 2 * S, g.B, g.T, CREST, g.L, g.R, 1, 4)
    D.HGrad("bar", g.L, x, g.B, g.T, TRAIL, g.L, g.R, 1, 3)
    return false
  end
  if not sc.blue then sc.blue = true; X.Wipe(nil); X.SetLook("rested") end
  if a < 1.6 then
    -- the stretch grows from the front to the marker (it filled up to the marker at once: the user, 2026-12-17, too
    -- abrupt): a soft light runs out, the stretch fading in behind it (a test's copy grows with it), the marker last
    local k = (a - 1.0) / 0.6
    local e = K.eOut(k)
    bandGrow = e
    SetRest(ss(clamp((k - 0.55) / 0.45)), ss(clamp(k / 0.8)))
    if mx > h + S then
      local x = lerp(h, mx, e)
      GROW[5], GROW[10], GROW[15] = 0.12 * (1 - k), 0.45 * (1 - 0.5 * k), 0.75 * (1 - k)
      D.HGrad("bar", h, math.max(h + 1, x + 3 * S), g.B, g.T, GROW, h, mx, 1, 4)
    end
    MGlow(mx, gy, S, ss(clamp((k - 0.5) / 0.5)))
    return false
  end
  bandGrow = 1
  GameRest(1)
  if a < 2.6 then
    local u = (a - 1.6) / 1.0
    local w = math.sin(math.pi * u)
    local x = lerp(mx, g.L, u)
    BACK[5] = 0.5 * w
    D.HGrad("bar", x, mx, g.B, g.T, BACK, g.L, g.R, 1, 4)
    K.Streak(x, K.Y(1), x, K.Y(11), 2 * BIG * S, 0.6 * w, RBW)
    MGlow(mx, gy, S, 1 - u)
    return false
  end
  return true
end
local blueOn
local function BEnd(sc)
  blueOn = nil
  bandGrow = 1
  GameRest(1)
  X.Wipe(nil)
  if sc.held then X.Busy("rest", false) end
end
function R.TurnBlue()
  if ns.settings.noXP or blueOn or not X.Find() then return end
  local sc = { t = 0, update = BUpdate, onEnd = BEnd, w = { base = "normal", over = "rested", f = 0 } }
  blueOn = sc
  sc.held = X.LookAtlas("normal") ~= nil and X.Hold("rest", true) -- (no purple art found: the light alone)
  K.Play("XRB" .. math.random(0, 2))
  X.Run(sc)
end


---------------------------------------------------------------------------
-- The rested area (an inn or a city): Combined, one 7 s cycle while resting (the fill pulses softly, a breath runs
-- through the rested stretch to the marker, the marker's soft heartbeat glow, the frame lit with the breath in and
-- fully off with the breath out); entering lights the frame from the marker; leaving lets it fade with a small halo.
-- Sound Tonal breath: entering a G chord swelling in + two heartbeats (XRI), the resting breath silent (the user,
-- 2026-12-17: hours in a city), leaving the chord sinking out (XRL). Walking in with no rested: the bar turns blue
-- (above), then the resting cycle fades in (the inn scene, 5 Turns blue, then resting).
---------------------------------------------------------------------------
local function zenv(u, atk, dec)
  if u < 0 then return 0 end
  if u < atk then return math.sin(math.pi / 2 * u / atk) end
  return math.exp(-(u - atk) * dec)
end
local CO_C = 7
local function coFrameLv(t)
  if t < 0.5 then return 0 end
  if t < 2.7 then return 0.32 * ss((t - 0.5) / 2.2) end
  if t < 3.2 then return 0.32 end
  if t < 5.2 then return 0.32 * (1 - ss((t - 3.2) / 2)) end
  return 0
end
local function coLv(t) return 0.75 * zenv(t - 2.3, 0.45, 2.2) end

-- this frame's places (game units): the bar, the fill's end, the marker (x; y nil when it is past the bar's end)
local A = {}
local function APlace(g)
  A.g, A.S, A.h = g, g.S, Head(g)
  local mx, my = R.Marker(g)
  if not mx or mx < A.h then mx = math.min(g.R, A.h + 0.02 * g.W) end
  A.mx, A.my = mx, my
  A.rest = R.Has() -- (resting with no rested yet: the frame and the pulse only, no stretch or marker)
end
-- The frame as a soft halo (the user, 2026-12-16: the box of lines looked boxy next to the round bar): light just above
-- and just below the bar fading away from it, with a thin bright core at the bar's edge, tapered at both ends
-- (2026-12-17, the user: the glow looked pixelated: it was four stepped strips per end with hard-edged linear fades;
-- now one smooth horizontal taper over a texture that fades away from the bar)
local HT = { 0, 0, 0, 0, 0, 0.1, 0, 0, 0, 0.28, 0.2, 0, 0, 0, 0.72, 0.3, 0, 0, 0, 1, 0.7, 0, 0, 0, 1, 0.8, 0, 0, 0, 0.72, 0.9, 0, 0, 0, 0.28, 1, 0, 0, 0, 0 }
local function HSet(c, e) -- the color, and the taper's length as a fraction of the run (each end)
  for i = 1, #HT, 5 do HT[i + 1], HT[i + 2], HT[i + 3] = c[1] * 255, c[2] * 255, c[3] * 255 end
  HT[6], HT[11], HT[16] = e / 3, e * 2 / 3, e
  HT[21], HT[26], HT[31] = 1 - e, 1 - e * 2 / 3, 1 - e / 3
end
local function Halo(x0, x1, al, c, gap, h)
  local g, S = A.g, A.S
  local gp = gap * S
  HSet(c, math.min(28 * S, (x1 - x0) / 2) / (x1 - x0))
  D.HGrad("top", x0, x1, g.T + gp, g.T + gp + h, HT, nil, nil, al, 3, "XPFadeUp")
  D.HGrad("top", x0, x1, g.B - gp - h, g.B - gp, HT, nil, nil, al, 3, "XPFadeDn")
end
local function HaloRun(x0, x1, al, c, gap)
  if al <= 0.01 or x1 - x0 < 2 then return end
  local S = A.S
  Halo(x0, x1, 0.45 * al, c, gap, 6 * BIG * S) -- (the soft spread)
  Halo(x0, x1, 0.8 * al, RBW, gap, 2.4 * BIG * S) -- (the core along the edge)
end
-- the frame from the marker out to both ends (p 0..1)
local function zFrameRun(p, al, c)
  if al <= 0.01 then return end
  local g = A.g
  HaloRun(lerp(A.mx, g.L, p), lerp(A.mx, g.R, p), al, c, 1)
end
-- the frame grown out by grow px (leaving's halo)
local function zFrame2(al, grow)
  if al <= 0.01 then return end
  HaloRun(A.g.L, A.g.R, al, RB, 1 + grow)
end
local function zMarkGlow(lv)
  if lv <= 0.01 or not A.my or not A.rest then return end
  K.Glow(A.mx, A.my, (7 + 5 * lv) * BIG * A.S, RB, 0.7 * lv, 3)
  TickFlash(A.mx, A.my, 0.8 * lv, 0.1 * lv)
end
local function pEven(p)
  if p <= 0.01 or A.h <= A.g.L + A.S then return end
  D.Rect("bar", A.g.L, A.g.B, A.h, A.g.T, RBW[1], RBW[2], RBW[3], 0.38 * p, 3)
end
local BR1 = { 0, 150, 195, 255, 0, 1, 215, 232, 255, 0 }
local BR2 = { 0, 215, 232, 255, 0, 1, 215, 232, 255, 0 }
local function zBreathR(reach, al)
  if al <= 0.01 or reach <= 0.01 or not A.rest then return end
  local g, S = A.g, A.S
  local x0, x1 = A.h, math.min(g.R, A.mx)
  if x1 <= x0 + S then return end
  local x = lerp(x0, x1, reach)
  BR1[5], BR1[10] = 0.15 * al, 0.5 * al
  D.HGrad("bar", x0, math.max(x0 + 1, x), g.B, g.T, BR1, x0, x1, 1, 3)
  BR2[10] = 0.85 * al
  D.HGrad("bar", x - 6 * BIG * S, x + S, g.B, g.T, BR2, x0, x1, 1, 4)
end
local function idle(t, k)
  local c = t % CO_C
  zFrameRun(1, k * coFrameLv(c), RB)
  pEven(0.55 * k * zenv(c, 0.5, 1.6))
  local r = (c - 0.5) / 2.2
  if r > 0 and r < 1 then zBreathR(math.sin(math.pi / 2 * math.min(1, r / 0.85)), 0.7 * k * (r < 0.85 and 1 or 1 - (r - 0.85) / 0.15)) end
  zMarkGlow(k * coLv(c))
end
local function enter(a)
  local p = ss(a / 0.6)
  zFrameRun(p, a < 0.6 and 0.7 or 0.7 * (1 - ss((a - 0.6) / 0.8)), RBW)
  zMarkGlow(coLv(a + 1.4))
end
local function leave(a)
  local u = clamp(a / 1.4)
  if u < 1 then zFrame2(0.85 * (1 - u) ^ 2, 3 * BIG * K.eOut(u)) end
  pEven(0.35 * zenv(a, 0.3, 1.4))
  local r = clamp(a / 1.2)
  if r < 1 then zBreathR(0.9 * (1 - K.eOut(r)), 0.6 * (1 - r)) end
  zMarkGlow(0.5 * zenv(a - 0.2, 0.1, 0.7) * (1 - clamp(a / 2)))
end

local area -- the running scene: { mode = "enter" | "idle" | "blue" (after turning blue), t, out (leaving's time) }
local function AUpdate(sc, _, dt)
  local g = X.Geo()
  if not g then return true end
  K.Frame(g)
  sc.t = sc.t + dt
  APlace(g)
  D.mode = "ADD"
  if sc.out then
    sc.out = sc.out + dt
    leave(sc.out)
    return sc.out >= 2
  end
  local t = sc.t
  local Te = sc.mode == "enter" and 1.4 or (sc.mode == "blue" and 2.6 or 0)
  if t < Te then
    if sc.mode == "enter" then enter(t) end
    return false
  end
  local it = t - Te
  idle(it, sc.mode == "quiet" and math.min(1, it) or clamp(it / 1))
  return false
end
local Restart
local function AEnd(sc)
  if area == sc then area = nil end
  if sc.test or not sc.out then C_Timer.After(1, Restart) end -- (cut short, or a test over: back quietly if still resting)
end
-- start (mode: "enter" with its sound, "blue" after turning blue, "quiet" at login or coming back)
local function AreaStart(mode, test)
  if ns.settings.noXP or not X.Geo() then return end
  if area and not area.out then return end
  -- the enter and leave sounds play every time (the user, 2026-12-17: a shared 30 s door limit hid them on real visits)
  if mode == "enter" then K.Play("XRI" .. math.random(0, 2)) end
  if area then area.out = nil; area.t = 999; area.mode = "quiet"; return end -- (back in before it faded: resting again)
  area = { t = 0, mode = mode, ambient = true, test = test, update = AUpdate, onEnd = AEnd }
  X.Run(area)
end
local function AreaLeave()
  if not area or area.out then return end
  area.out = 0
  K.Play("XRL" .. math.random(0, 2))
end
local function MaxLevel()
  local m = GetMaxLevelForPlayerExpansion and GetMaxLevelForPlayerExpansion() or MAX_PLAYER_LEVEL
  return type(m) == "number" and (UnitLevel("player") or 0) >= m
end
Restart = function()
  if area or ns.settings.noXP then return end
  if X.InSim() then C_Timer.After(2, Restart) return end
  if not (IsResting and IsResting()) or MaxLevel() then return end
  if not X.Geo() then C_Timer.After(5, Restart) return end -- (the bar hidden for now: Alt+Z, a vehicle)
  AreaStart("quiet")
end
R.Restart = function() C_Timer.After(0.5, Restart) end

---------------------------------------------------------------------------
-- The touches on the other moments when rested (each its own scene and clock)
---------------------------------------------------------------------------
-- Quests: Snap ripple (from the snap: a bump of light runs from the front to the marker in .5 s, from .25 s, lighting
-- the bar's top and bottom edges as it passes; the marker stays still). Sound XRQ (C5, G5)
local SR_IN = { 0, 215, 232, 255, 0, 0.5, 215, 232, 255, 0, 1, 215, 232, 255, 0 }
local SR_ED = { 0, 215, 232, 255, 0, 0.5, 215, 232, 255, 0, 1, 215, 232, 255, 0 }
local function QUpdate(sc, edt)
  local g = X.Geo()
  if not g then return true end
  K.Frame(g)
  sc.t = sc.t + edt
  local a = sc.t - 0.25
  if a < 0 then return false end
  local u = a / 0.5
  if u >= 1 then return true end
  APlace(g)
  local S, x0, x1 = g.S, A.h, A.mx
  local x = x0 + (x1 - x0) * ss(u)
  local f = math.sin(math.pi * math.min(1, u * 1.3)) * 0.5 + 0.5
  D.mode = "ADD"
  SR_IN[10] = 0.9 * f
  D.HGrad("bar", x - 27 * S, x + 27 * S, g.B, g.T, SR_IN, x0, x1 + S, 1, 4)
  SR_ED[10] = f
  local e0, e1 = Span(-3.5, 0)
  D.HGrad("top", x - 30 * S, x + 30 * S, e0, e1, SR_ED, nil, nil, 1, 3)
  e0, e1 = Span(12, 15.5)
  D.HGrad("top", x - 30 * S, x + 30 * S, e0, e1, SR_ED, nil, nil, 1, 3)
  K.Glow(x, K.Y(-2), 10 * S, RB, 0.5 * f, 3)
  return false
end
function R.QuestSnap()
  if ns.settings.noXP or not R.Has() then return end
  K.Play("XRQ")
  X.Run({ t = 0, update = QUpdate })
end

-- 10% crossings: Blue embers rise (as the spark wall passes, sparks turn into blue embers, one every ~16 px from the
-- mark back to the start, drifting up just above the bar, swaying, fading over about a second). Sound XRE
local function EUpdate(sc, edt)
  local g = X.Geo()
  if not g then return true end
  K.Frame(g)
  sc.t = sc.t + edt
  local s, S = sc.t - 0.15, g.S
  if s > 2.2 then return true end
  if s < 0 then return false end
  if not sc.em then
    local span = sc.mx - g.L - 4 * S
    local N = math.max(8, math.floor(span / (16 * BIG * S) + 0.5))
    sc.em = {}
    for i = 0, N - 1 do
      local d = (i + rnd(0.1, 0.9)) / N
      sc.em[#sc.em + 1] = { x = sc.mx - 2 * S - d * span, y0 = rnd(1, 4) * BIG, v = rnd(7, 11) * BIG, ph = rnd(0, 6), at = d * 0.5 + rnd(0, 0.08), l = rnd(1.1, 1.4) }
    end
  end
  D.mode = "ADD"
  for _, e in ipairs(sc.em) do
    local t = s - e.at
    if t >= 0 and t <= e.l then
      local k = t < 0.2 and t / 0.2 or 1 - t / e.l
      local x, y = e.x + math.sin(t * 2.2 + e.ph) * 4 * BIG * S, K.Y(-(e.y0 + e.v * t))
      K.Glow(x, y, 8 * BIG * S, RB, k, 3)
      K.Glow(x, y, 3 * BIG * S, RBW, k, 4)
    end
  end
  return false
end
function R.TenthEmbers(mx)
  if ns.settings.noXP or not R.Has() then return end
  K.Play("XRE")
  X.Run({ t = 0, mx = mx, update = EUpdate })
end

-- Discovery: Blue mist settles (as the breath spreads back, a thin blue haze rises just above the whole fill, drifting
-- a little, hangs, then settles back into the bar; ~1.4 s). Sound XRD (Mist settling)
local MS = {} -- (the mist's stops, rebuilt each frame)
local function MUpdate(sc, edt)
  local g = X.Geo()
  if not g then return true end
  K.Frame(g)
  sc.t = sc.t + edt
  local a = sc.t - 0.25
  if a > 1.6 then return true end
  if a < 0 then return false end
  local S, hx = g.S, Head(g)
  local rise = ss(a / 0.4)
  local settle = a < 0.7 and 0 or ss((a - 0.7) / 0.8)
  local h = 8 * BIG * rise * (1 - settle) + 0.5
  local al = 0.75 * math.min(1, a / 0.3) * (1 - settle * 0.9)
  local x0 = lerp(hx, g.L, 1 - (1 - clamp(a / 0.35)) ^ 3)
  if al <= 0.01 or hx - x0 < 2 * S then return false end
  D.mode = "ADD"
  -- one smooth band over a soft texture fading away from the bar, its brightness varying along it (the user,
  -- 2026-12-17: the mist was 8 px columns of different heights and looked pixelated); the drift is in the brightness
  local dr, span, n = a * 6 * BIG, hx - x0, 0
  local steps = math.max(2, math.min(48, math.floor(span / (14 * S))))
  for i = 0, steps do
    local x = x0 + span * i / steps
    local px = (x - g.L) / S
    local e = math.max(0, math.min(1, px / 15, (hx - x) / S / 26))
    local bump = 1 + 0.25 * math.sin((px + dr) / (38 * BIG) * math.pi * 2) * math.sin((px - dr * 0.7) / (61 * BIG) * math.pi * 2 + 1)
    MS[n + 1], MS[n + 2], MS[n + 3], MS[n + 4], MS[n + 5] = i / steps, 195, 220, 255, math.max(0, math.min(1, al * e * bump))
    n = n + 5
  end
  for i = #MS, n + 1, -1 do MS[i] = nil end
  local y0, y1 = Span(-h, 1)
  D.HGrad("top", x0, hx, y0, y1, MS, nil, nil, 1, 3, K.V == 1 and "XPFadeUp" or "XPFadeDn")
  if settle > 0 then D.Rect("bar", x0, g.B, hx, g.T, RBW[1], RBW[2], RBW[3], 0.25 * math.sin(math.pi * settle), 4) end
  return false
end
function R.DiscoverMist()
  if ns.settings.noXP or not R.Has() then return end
  K.Play("XRD")
  X.Run({ t = 0, update = MUpdate })
end

---------------------------------------------------------------------------
-- Events: the rested amount and the resting state changing (coalesced to one look a frame)
---------------------------------------------------------------------------
local pending, wasResting
local function Check()
  pending = nil
  local e = ReadExh()
  if e == nil then return end
  local was = exh
  exh = e
  if e > 0 or was > 0 then restedAt = GetTime() end -- (the kill that used the last of it still counts as rested)
  local resting = IsResting and IsResting() or false
  local wasR = wasResting
  wasResting = resting
  if X.InSim() and resting and e > 0 then C_Timer.After(2, Restart) end -- (after the test)
  if ns.settings.noXP or X.InSim() or GetTime() - loginAt < 5 then return end
  if was <= 0 and e > 0 and resting then R.TurnBlue(); AreaStart("blue")
  elseif was > 0 and e <= 0 then R.RunOut(); AreaLeave()
  elseif resting and not wasR then AreaStart("enter") -- (rested or not: resting starts at once)
  elseif wasR and not resting then AreaLeave() end
end
local function Soon() if not pending then pending = true; C_Timer.After(0, Check) end end
function ns:UPDATE_EXHAUSTION() Soon() end
function ns:PLAYER_UPDATE_RESTING() Soon() end

---------------------------------------------------------------------------
-- Tests (actions; the XP bar test page is set aside in deprecated/xp-test-page)
---------------------------------------------------------------------------
-- a test starting on a rested look gets a pretend pool (called by the moments' tests after they start); half: a kill
-- test (half of each gain is the bonus)
function R.SimFor(pool, half)
  local p, np = X.Real(), R.nextPool
  R.nextPool = nil
  if not p or X.Pal() ~= X.PALS.rested then R.sim = nil return end
  R.sim = { f0 = p, pool = pool or np or 0.35, half = half ~= false }
end
local testGen = 0
ns.AddAction("xprest", function(arg)
  testGen = testGen + 1
  local my = testGen
  if arg == "blue" or arg == "inn" or arg == "area" then
    if not X.SimStart(nil, arg == "area" and "rested" or "normal") then return end
    local mine = { f0 = X.Real(), pool = arg == "area" and 0.2 or 0.03 }
    R.sim = mine
    if arg == "area" then AreaStart("enter", true) else R.TurnBlue() end
    if arg == "inn" then AreaStart("blue", true) end
    local stay = arg == "blue" and 2.6 or 11
    C_Timer.After(stay, function() if my == testGen and R.sim == mine and arg ~= "blue" then AreaLeave() end end)
    C_Timer.After(stay + (arg == "blue" and 0 or 2.1), function() if my == testGen and R.sim == mine then X.SimEnd() end end)
    return
  end
  X.testLook = "rested"
  if arg == "out" then R.nextPool = 0.004 end -- (one kill uses it up)
  ns.RunAction("xpkill", arg == "grind" and "grind" or (arg == "level" and "level" or "kill"))
  R.nextPool, X.testLook = nil, nil -- (the test took them, or never started)
end)

ns.OnInit(function()
  ns:RegisterEvents("UPDATE_EXHAUSTION", "PLAYER_UPDATE_RESTING")
  local prev = ns.PLAYER_ENTERING_WORLD
  ns.PLAYER_ENTERING_WORLD = function(self, ...)
    if prev then prev(self, ...) end
    loginAt = GetTime()
    exh = ReadExh() or 0
    if exh > 0 then restedAt = GetTime() end
    wasResting = IsResting and IsResting() or false
    C_Timer.After(1, Restart) -- (in an inn already: the resting glow, quietly)
  end
  ns:RegisterEvents("PLAYER_ENTERING_WORLD")
end)
