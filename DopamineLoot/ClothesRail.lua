-- Dopamine Loot, the clothes rail (1.7.0): what you see when you get the look of an item but not the item. A brass rail is
-- pushed in from the edge of the screen and stops, so the hangers slide on along it, knock against its stop ring and each
-- other, and swing until they hang still. All of that is worked out from pushes, friction and weight (Sub), never eased.
-- Port of the locked mockup's rail.js, in its pixels; 0,0 is the middle of the rail. Appearances.lua says when it comes.
local _, ns = ...
local UIParent = ns.Stage("looks") -- (or a settings page's preview box: Core.lua)
local Pen, Kit = ns.Pen, ns.StyleKit
local Clamp, Seg, EaseOut, EaseInOut, Rnd, Width, Say, C = Pen.Clamp, Pen.Seg, Pen.EaseOut, Pen.EaseInOut, Pen.Rnd, Pen.Width, Pen.Say, Pen.C
local max, min, abs, sin, cos, exp, floor, ceil, sqrt, pi = math.max, math.min, math.abs, math.sin, math.cos, math.exp, math.floor, math.ceil, math.sqrt, math.pi

ns.LOOK = { C "#fff8dc", C "#f0c978", C "#c8923f" } -- the heading: brass, as the rail

-- L: how far below the rail a piece's weight hangs; PITCH, SLACK: room for each piece; MU: how well a hook holds on;
-- A: how hard the rail is caught at the end, AC: how much it rubs on the way, VB: its speed when it is caught
local L, PITCH, SLACK, MU, A, AC, VB, PAD, ARM = 56, 100, 30, 520, 7200, 380, 1020, 47, 47
local ABOVE = 86                  -- the rail stands this far over the popups' spot
local PIVOT, ICON, ICON_Y = 36.4, 69, 43
local BOX = { shoulder = { 82, 66, 62 } } -- the box a model is fitted into: width, height, its middle under the rail
local BOX_ANY = { 74, 112, 70 }
local SWING = { shoulder = 8, dagger = 6.9, ranged = 6.7 } -- how fast each kind swings
local NAME = { [0] = C "#9d9d9d", C "#ffffff", C "#1eff00", C "#4c9dff", C "#c07cff", C "#ff8000" }
local EDGE = { [0] = C "#8d8a84", C "#d8d6d0", C "#1eff00", C "#0070dd", C "#a335ee", C "#ff8000" }
local LIGHT, BLACK, WHITE, TYPE, KNOCK = { 0.9, 0.88, 0.84 }, { 0, 0, 0 }, { 1, 1, 1 }, C "#fff6e0", { 1, 0.886, 0.627 }
local READY_WAIT, HOVER_MAX = 1.2, 10

local Rail = {}
ns.ClothesRail = Rail
local R -- the one on screen: its frame, canvases and pieces are used again

---------------------------------------------------------------------------
-- Sounds: one per knock you see. A knock's strength picks the loud or the quiet file
---------------------------------------------------------------------------
local take = {}
local function Hear(kind, v)
  if R.silent or ns.settings.noSound then return end
  if (kind == "stop" or kind == "bump") and v < 0.55 then kind = kind .. "-low" end
  take[kind] = (take[kind] or math.random(0, 2)) % 3 + 1
  ns.PlayFile("Interface\\AddOns\\DopamineLoot\\PopupStyles\\rail-" .. kind .. "-" .. take[kind] .. ".ogg", ns.settings.soundChannel or "SFX")
end

---------------------------------------------------------------------------
-- How it moves
---------------------------------------------------------------------------
local function Chance(seed) -- the same numbers for the trial run and the real one
  return function() seed = seed * 16807 % 2147483647; return seed / 2147483647 end
end
local function Begin()
  local r = Chance(R.seed)
  r()
  local db = VB * VB / 2 / A
  R.t, R.out, R.V0 = 0, nil, sqrt(VB * VB + 2 * AC * (R.dist - db))
  R.tb = (R.V0 - VB) / AC
  R.T = R.tb + VB / A
  for i = 1, R.n do
    local p = R.p[i]
    p.u = R.span - 2
    for j = i, R.n - 1 do p.u = p.u - (PITCH - 3 + ((R.seed + j) % 2 == 1 and 15 or 4) + (R.seed * 7 + j * 31) % 4) end
    p.v, p.a, p.w, p.b, p.bw, p.sh = 0, -0.07 + (r() - 0.5) * 0.16, 0, 0, 0, nil
    p.mu, p.tick = MU * (0.88 + 0.24 * r()), 0.04 + 0.09 * r()
  end
  R.tilt, R.tw, R.lastStop, R.lastBump, R.gleam, R.calm, R.rested = 0, 0, -1, -1, nil, 0, false
end
-- the rail: how far it still has to go, and how hard it is being slowed: harder than a hook can hold on, at the end
local function At()
  if R.out then return 1250 * R.out * R.out, 2500 end
  local t = R.t
  if t >= R.T then return 0, 0 end
  if t < R.tb then return R.dist - R.V0 * t + 0.5 * AC * t * t, AC end
  return 0.5 * A * (R.T - t) ^ 2, A
end
local function Sign(v) return v > 0 and 1 or v < 0 and -1 or 0 end
local function Kick(p, dv) p.v = p.v + dv; p.w = p.w - dv / L * 0.13 end
local function HitRing(p, s)
  local v = s < 0 and -p.v or p.v
  if v <= 0 then return end
  Kick(p, -s * v * 1.42)
  if s < 0 and v > 40 and R.t - R.lastStop > 0.06 then
    R.lastStop, R.gleam, R.gleamV = R.t, R.t, max(0.3, min(1, v / 300))
    R.tw = R.tw + v * 0.0009
    Hear("stop", max(0.22, min(1, v / 300)))
  end
end
local function Sub(h)
  R.t = R.t + h
  if R.out then R.out = R.out + h end
  local X, acc0 = At()
  R.X = X
  for i = 1, R.n do -- along the rail: only friction moves a hook with it
    local p = R.p[i]
    local v0, acc = p.v, -acc0
    if abs(v0) < 14 and abs(acc0) < p.mu * 1.25 then p.v, acc = 0, 0
    else acc = acc - Sign(v0 ~= 0 and v0 or -acc0) * p.mu end
    p.v = p.v + acc * h
    if v0 ~= 0 and Sign(v0) ~= Sign(p.v) and abs(acc0) < p.mu then p.v = 0 end
    p.u = p.u + p.v * h
    p.aa = (p.v - v0) / h + acc0
    if R.t < R.T then
      p.tick = p.tick - h
      if p.tick <= 0 then Hear("tick", 1); p.tick = Rnd(0.07, 0.13) * (1 + 1.6 * R.t / R.T) end
    end
    if p.u < 0 then p.u = 0; HitRing(p, -1) end
    if p.u > R.span then p.u = R.span; HitRing(p, 1) end
  end
  for i = 1, R.n - 1 do -- neighbors: the arms knock beside the rail, and what hangs from them can knock lower down
    local a, b = R.p[i], R.p[i + 1]
    local M = a.m + b.m
    local ka, kb, gap = b.m / M, a.m / M, b.u - a.u - ARM * 2 - 1
    if gap < 0 then
      local rel = b.v - a.v
      if rel < 0 then
        Kick(a, 1.5 * rel * ka); Kick(b, -1.5 * rel * kb)
        if -rel > 40 and R.t - R.lastBump > 0.035 then
          R.lastBump = R.t
          Hear("bump", max(0.2, min(1, -rel / 260)))
          R.tw = R.tw - rel * 0.00016 * (R.seed % 2 == 1 and 1 or -1)
        end
      end
      if a.u + gap / 2 < 0 then b.u = b.u - gap elseif b.u - gap / 2 > R.span then a.u = a.u + gap
      else a.u, b.u = a.u + gap / 2, b.u - gap / 2 end
    end
    local low = b.a - a.a + (max(0, gap) + 9) / 62
    if low < 0 then
      local rw = b.w - a.w
      if rw < 0 then
        a.w, b.w = a.w + 1.4 * rw * ka, b.w - 1.4 * rw * kb
        if -rw > 1.1 and R.t - R.lastBump > 0.07 then R.lastBump = R.t; Hear("bump", max(0.16, min(0.6, -rw / 7))) end
      end
      a.a, b.a = a.a + low / 2, b.a - low / 2
    end
  end
  local e = 0
  for i = 1, R.n do -- each swings on its hook, and the piece on it a little more
    local p = R.p[i]
    local pull = p.om * p.om * sin(p.a)
    local stop = abs(p.a) > 0.5 and 260 * (p.a - 0.5 * Sign(p.a)) + 7 * p.w or 0
    p.w = p.w + (-pull - p.aa * 0.56 / L * cos(p.a) - (R.t > R.T + 0.4 and 2.6 or 1.5) * p.w - stop) * h
    p.a = p.a + p.w * h
    p.bw = p.bw + (-210 * p.b - 9 * p.bw + pull * 0.55) * h
    p.b = p.b + p.bw * h
    e = max(e, abs(p.w) * 0.14, abs(p.a), abs(p.v) / 300)
  end
  R.tw = R.tw + (-300 * R.tilt - 9 * R.tw) * h
  R.tilt = R.tilt + R.tw * h
  if R.t > R.T and not R.out and not R.rested then
    R.calm = e < 0.085 and R.calm + h or 0
    if R.calm > 0.05 then R.rested = true; Hear("rest", 1) end
  end
end
local function Step(dt)
  local n = max(1, ceil(dt / 0.0025))
  for _ = 1, n do Sub(dt / n) end
  R.fade = R.out and 1 - EaseInOut(Clamp(R.out / 0.3)) or 1
  for i = 1, R.n do local p = R.p[i]; if p.sh then p.sh = p.sh + dt end end
end

---------------------------------------------------------------------------
-- Laying it out, once the models are measured
---------------------------------------------------------------------------
-- a name on one to three lines, as big as its room lets it be; another line only when it helps
local function FitName(name, room, top)
  local words = {}
  for w in name:gmatch("%S+") do words[#words + 1] = w end
  local best -- (of two as big, the more even one)
  local function Try(...)
    local ls, w = { ... }, 0
    for _, s in ipairs(ls) do w = max(w, Width(s, 100, "M")) end
    local px = min(top, room / w * 100)
    if not best or px > best.px * (#ls > #best.ls and 1.08 or 1) or #ls == #best.ls and px == best.px and w < best.w then best = { ls = ls, px = px, w = w } end
  end
  local n = #words
  local function Join(a, b) return table.concat(words, " ", a, b) end
  Try(name)
  for i = 1, n - 1 do Try(Join(1, i), Join(i + 1, n)) end
  for i = 1, n - 2 do for j = i + 1, n - 1 do Try(Join(1, i), Join(i + 1, j), Join(j + 1, n)) end end
  return best.ls, best.px
end
local function Lay()
  local n = R.n
  R.span = (n - 1) * PITCH + SLACK + 6
  R.half = floor(R.span / 2 + PAD + 0.5)
  R.low, R.lines, R.lh = 0, 1, 0
  for i = 1, n do
    local p = R.p[i]
    local real = p.mode == "model"
    p.gy, p.bot = (111 + 44) / 2, 111
    if real then
      local box = BOX[p.kind] or BOX_ANY
      p.H = min(box[1] / (p.pose.half * 2), box[2] / p.pose.tall)
      p.gy = box[3]
      p.bot = p.gy + p.pose.tall * p.H / 2
    else p.model:Hide() end
    p.om = (SWING[p.kind] or real and 6.4 or 7.4) + i * 0.13
    p.m = real and p.kind ~= "dagger" and p.kind ~= "ranged" and 1.25 or 1
    p.ls, p.px = FitName(p.item.name or "", n > 1 and 87 or 150, n > 1 and 14.5 or 17)
    p.nx = nil
    R.low, R.lines, R.lh = max(R.low, p.bot), max(R.lines, #p.ls), max(R.lh, p.px * 1.14)
  end
  R.ny = R.low + 22
  R.iy = R.ny + (R.lines - 1) * R.lh + 20
  -- where it all comes to rest is worked out first, so the pieces end up around the spot
  local silent = R.silent
  R.silent = true
  Begin()
  for _ = 1, 600 do Step(1 / 200) end
  local s = 0
  for i = 1, n do s = s + R.p[i].u end
  R.shift, R.silent = R.span / 2 - s / n, silent
  Begin()
end

---------------------------------------------------------------------------
-- Drawing
---------------------------------------------------------------------------
local TILT = -1 -- which way a model's pitch follows its hanger
local function Hang(p, x, y, fade) -- the model in front of its hanger, turning with it
  local m, o, k = p.model, p.pose, R.k
  local a, H = p.a + p.b, p.H * k
  x = x + p.gy * sin(p.a) + (p.gy - PIVOT) * (sin(a) - sin(p.a))
  y = y + p.gy * cos(p.a) + (p.gy - PIVOT) * (cos(a) - cos(p.a))
  m:SetSize(H * 2, H * 2)
  m:ClearAllPoints()
  m:SetPoint("CENTER", R.frame, "CENTER", x * k, -y * k + o.low * o.per * H)
  m:SetFacing(o.facing)
  if m.SetPitch and p.kind ~= "crossbow" then m:SetPitch(o.pitch + (p.kind == "shield" and -TILT or TILT) * a) end
  if p.alpha ~= fade then
    p.alpha = fade
    m:SetAlpha(fade)
    if m.SetModelAlpha then m:SetModelAlpha(fade) end
  end
  local u = p.sh and Clamp(p.sh / 0.42) or 0
  p:Shine(1, 0.97, 0.9, 0.24 * sin(pi * u) * (1 - u * 0.5))
end
local function Card(p) -- no model: the item's picture on two clips
  local s, y, q = ICON, ICON_Y, min(5, max(0, p.item.quality or 1))
  Pen.Rect(-s / 2 - 1.5, y, s + 3, s + 4, BLACK, 0.3)
  Pen.Rect(-s / 2, y, s, s, BLACK)
  Pen.Rect(-s / 2 + 2, y + 2, s - 4, s - 4, EDGE[q])
  Pen.Rect(-s / 2 + 3.6, y + 3.6, s - 7.2, s - 7.2, BLACK)
  Pen.Icon(p.item.icon or 134400, -s / 2 + 4.4, y + 4.4, s - 8.8, s - 8.8)
  if p.sh and p.sh < 0.55 then -- one glint across it
    local w = s - 8
    local x = -s / 2 + 4 + (-46 + (w + 46) * EaseInOut(p.sh / 0.55))
    local x0, x1 = max(x, -s / 2 + 4), min(x + 46, s / 2 - 4)
    if x1 > x0 then Pen.Part("band", (x0 - x) / 46 * 64, 0, (x1 - x0) / 46 * 64, 4, x0, y + 4, x1 - x0, w, 0.5, TYPE, true) end
  end
  Pen.Pic("railClip", -17, 33); Pen.Pic("railClip", 17, 33)
end
local function Draw()
  local n, t, T, vis, k = R.n, R.t, R.T, R.fade, R.k
  local X, left = R.shift + R.X, -R.span / 2
  local head, words = Seg(t, T + 0.1, T + 0.5) * vis, Seg(t, T + 0.72, T + 1.15) * vis
  Pen.Begin(R.back, k)
  -- a breath of shade under the words
  Pen.Shade(0, -38, 128, 26, 0.4 * head)
  Pen.Shade(0, (R.ny + R.iy) / 2 - 6, n > 1 and R.span / 2 + 88 or 104, 36 + (R.lines - 1) * 9, 0.34 * words)
  Pen.Save(); Pen.Move(X, 0); Pen.Turn(R.tilt)
  for i = 1, n do -- each piece's soft light once it hangs
    local p = R.p[i]
    if p.sh then
      Pen.Glow(left + p.u + p.gy * sin(p.a), p.gy * cos(p.a), 66, Kit.LIT[p.item.quality or 1] or LIGHT, (0.15 + 0.22 * exp(-p.sh * 4)) * Clamp(p.sh / 0.3) * vis)
    end
  end
  for i = 1, n do local p = R.p[i]; Pen.Save(); Pen.Move(left + p.u, 0); Pen.Turn(-p.a); Pen.Pic("railHook0", 0, 0); Pen.Restore() end
  Pen.Pic("rail" .. n, 0, 0)
  Pen.Pic("railRing", left - 9.5, 0); Pen.Pic("railRing", -left + 9.5, 0)
  for i = 1, n do
    local p = R.p[i]
    local real = p.mode == "model"
    Pen.Save(); Pen.Move(left + p.u, 0); Pen.Turn(-p.a)
    Pen.Pic("railHook1", 0, 0)
    Pen.Pic(real and "railArmsDim" or "railArms", 0, 0)
    if not real then Pen.Move(0, PIVOT); Pen.Turn(-p.b); Pen.Move(0, -PIVOT); Card(p) end
    Pen.Restore()
    if real then local x = left + p.u; Hang(p, X + x, x * sin(R.tilt), 1) end
  end
  Pen.Restore()
  Pen.Finish()

  Pen.Begin(R.over, k)
  if R.gleam and t - R.gleam < 0.3 then -- the knock: one small star where hook meets ring
    local u = (t - R.gleam) / 0.3
    Pen.Star(X + left - 6, -3, 13 * R.gleamV * sin(pi * u ^ 0.55), KNOCK, (1 - u) * 0.95)
  end
  -- the names stand still, so they are read, not chased
  for i = 1, n do
    local p = R.p[i]
    local a, x = Seg(t, T + 0.63 + i * 0.09, T + 1.01 + i * 0.09) * vis, R.shift + left + p.u
    p.nx = (not p.nx or a <= 0) and x or p.nx + (x - p.nx) * R.ease
    for j, s in ipairs(p.ls) do Say(s, p.nx, R.ny + (j - 1) * p.px * 1.14, p.px, NAME[min(5, max(0, p.item.quality or 1))], "center", a, "M") end
  end
  local p = R.last
  if p then Say(p.item.typeText or "", p.nx, R.ny + (#p.ls - 1) * p.px * 1.14 + 18, 13, TYPE, "center", vis * EaseInOut(Clamp(R.hk / 0.8))) end
  local s = R.count > 1 and R.count .. " new appearances" or "New appearance"
  local w, y = Width(s, 27, "M"), -30 + 5 * (1 - EaseOut(Seg(t, T + 0.1, T + 0.5)))
  ns.StyleKit.Metal(s, -w / 2, y, 27, ns.LOOK, head, "M")
  ns.StyleKit.Sheen(t - T - 0.55, -w / 2, w, y, 27, -w / 2, s, "M", 0.7)
  Pen.Finish()
end

---------------------------------------------------------------------------
-- Showing it
---------------------------------------------------------------------------
local function Create()
  R = { p = {} }
  local f = CreateFrame("Frame", nil, UIParent)
  R.frame = f
  f:SetSize(2, 2)
  f:EnableMouse(false)
  f:Hide()
  R.back, R.over = ns.NewPenCanvas(f), ns.NewPenCanvas(f)
end
local function Piece(i)
  local p = R.p[i]
  if p then return p end
  p = {}
  for name, fn in pairs(ns.Item3D) do p[name] = fn end
  p.model = CreateFrame("PlayerModel", nil, R.frame)
  p.model:Hide()
  p.model:SetScript("OnModelLoaded", function() if p.item and p.pose then p:Pose() end end)
  R.p[i] = p
  return p
end

function Rail.Stop()
  if not R or not R.on then return end
  R.on, R.t = false, nil
  for i = 1, R.n do local p = R.p[i]; p.model:ClearModel(); p.model:Hide(); p.item = nil end
  Pen.Clear(R.back); Pen.Clear(R.over)
  R.frame:Hide()
end

local function Over() -- the piece under the cursor
  if R.out or R.t < R.T + 0.6 or (IsMouselooking and IsMouselooking()) then return end
  local cx, cy = GetCursorPosition()
  local s = R.frame:GetEffectiveScale()
  local px, py = R.frame:GetCenter()
  if not px then return end
  local x, y = (cx / s - px) / R.k, (py - cy / s) / R.k
  if y < -12 or y > R.iy + 6 then return nil, x end
  for i = 1, R.n do local p = R.p[i]; if abs(x - (R.shift - R.span / 2 + p.u)) < 48 then return p, x end end
  return nil, x
end

local function Update(_, dt)
  dt = min(dt, 0.1)
  if not R.t then -- the models load past the edge of the screen
    R.wait = R.wait + dt
    local ready = true
    for i = 1, R.n do
      local p = R.p[i]
      if p.mode == "loading" or p.mode == "measuring" then p:CheckModel() end
      if p.mode ~= "model" and p.mode ~= "card" then ready = false end
    end
    if not ready and R.wait < READY_WAIT then return end
    Pen.Measure(R.k)
    Lay()
    return
  end
  local p, x = Over()
  if p and p ~= R.hovered then
    local d = R.mx and x ~= R.mx and Sign(x - R.mx) or 1
    p.w, p.bw = p.w + d * 2.5, p.bw + d * 2
    Hear("tick", 1)
    R.last = p
  end
  R.hovered, R.mx = p, x
  R.hk = max(0, min(1, R.hk + (p and dt or -dt) / 0.22))
  R.pointed = p and R.pointed + dt or R.pointed
  R.idle = p and R.pointed < HOVER_MAX and 0 or R.idle + dt
  for i = 1, R.n do local o = R.p[i]; if not o.sh and R.t > R.T - 0.01 + i * 0.13 then o.sh = 0 end end
  if not R.out and R.t > R.T + 4.6 + R.n * 0.5 and R.idle > 1.2 then R.out = 0 end
  R.ease = 1 - 0.88 ^ (dt * 60)
  Step(dt)
  if R.out and (R.X > R.dist + 20 or R.out > 2) then return Rail.Stop() end
  Draw()
end

-- list: up to three items { id, name, quality, icon, typeText, equipLoc }; count: how many looks there are in all
function Rail.Show(list, count, silent)
  if not R then Create() end
  Rail.Stop()
  local box = ns.Hosted("looks")
  R.n, R.count, R.silent, R.k = min(3, #list), max(count or 0, #list), silent, box and 0.71 or ns.PopupUnit()
  R.on, R.wait, R.seed = true, 0, math.random(1, 9999)
  R.last, R.hovered, R.mx, R.hk, R.idle, R.pointed, R.ease = nil, nil, nil, 0, 0, 0, 0.12
  local f, x, y = R.frame, nil, nil
  f:SetFrameStrata(box and UIParent:GetFrameStrata() or list[1].test and "DIALOG" or "HIGH")
  local base = (box and UIParent:GetFrameLevel() or 0) + 5
  f:SetFrameLevel(base)
  Pen.SetLevel(R.back, base + 1)
  Pen.SetLevel(R.over, base + 60)
  f:ClearAllPoints()
  if box then x, y = UIParent:GetWidth() / 2, UIParent:GetHeight() - 62 * R.k
  else x, y = ns.PopupSpot(); y = y + ABOVE * R.k end
  f:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x, y)
  local half = ((R.n - 1) * PITCH + SLACK + 6) / 2 + PAD
  R.dist = max(420, (UIParent:GetWidth() - x) / R.k + 26 + half)
  for i = 1, R.n do
    local p = Piece(i)
    p.item, p.alpha, p.pose = list[i], nil, nil
    p.model:SetFrameLevel(base + 50)
    p:LoadModel()
  end
  for i = R.n + 1, #R.p do R.p[i].model:Hide() end
  f:SetScript("OnUpdate", Update)
  f:Show()
end

-- Is it on screen? hurry: a popup wants the place, so it goes once it has been read
function Rail.Busy(hurry)
  if not R or not R.on then return false end
  if hurry and R.t and not R.out and R.t > R.T + 2.4 and not R.hovered then R.out = 0 end
  return not (R.out and R.out > 0.3)
end
-- Is one playing, to its last frame?
function Rail.On() return R ~= nil and R.on or false end
