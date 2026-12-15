-- Dopamine Loot: a TEMPORARY test page for 1.5.0 (not for release): what can we draw on Blizzard's default XP bar?
-- Finds the bar (Forever runs the modern StatusTrackingBarManager; the old MainMenuExpBar as a fallback), records
-- what it found in DopamineLootDB.xpProbe (read after /reload), and plays sample effects on our own frames over it.
-- Never moves, resizes or re-parents Blizzard's frames; the only change to them is the fill's alpha during "Own the
-- fill" and "Swell", restored at the end. Remove this file (and its .toc line) before 1.5.0 ships.
local _, ns = ...

local MEDIA = "Interface\\AddOns\\DopamineLoot\\Media\\"
local XPL = { 0.78, 0.58, 1 }

-- The XP bar on screen: the bar object and its StatusBar, or nil
local function FindBar()
  local m = StatusTrackingBarManager
  if m and m.barContainers then
    for i, c in ipairs(m.barContainers) do
      local b = c.GetShownBar and c:GetShownBar()
      if b and (b.isExpBar or b.barIndex == 4) and b.StatusBar then return b, b.StatusBar, c, "modern " .. i end
    end
    return nil, nil, nil, "modern, no XP bar shown"
  end
  if MainMenuExpBar then return MainMenuExpBar, MainMenuExpBar, nil, "classic" end
  return nil, nil, nil, "none"
end

-- A frame's rect in UIParent units
local function Rect(f)
  if not f or not f.GetRect then return nil end
  local l, b, w, h = f:GetRect()
  if not l then return nil end
  local s = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
  return l * s, b * s, w * s, h * s
end
local function Frac(sb)
  local lo, hi = sb:GetMinMaxValues()
  if not hi or hi <= lo then return 0 end
  return math.max(0, math.min(1, (sb:GetValue() - lo) / (hi - lo)))
end
local function R(f) local l, b, w, h = Rect(f); if not l then return "none" end return string.format("%.0f,%.0f %.0fx%.0f", l, b, w, h) end

---------------------------------------------------------------------------
-- One full-screen effects frame above the bar, a texture pool and a task runner
---------------------------------------------------------------------------
local fx, pool, used, tasks = nil, {}, {}, {}
local fillTex, fillAlpha

local function Fx()
  if fx then return fx end
  fx = CreateFrame("Frame", nil, UIParent)
  fx:SetAllPoints(UIParent)
  fx:SetFrameStrata("HIGH")
  fx:Hide()
  fx:SetScript("OnUpdate", function(_, dt)
    local now = GetTime()
    for i = #tasks, 1, -1 do
      local t = tasks[i]
      local u = (now - t.at) / t.dur
      if u >= 0 then
        local ok = pcall(t.fn, math.min(1, u)) -- a failing task is dropped, so the cleanup still runs
        if not ok or u >= 1 then table.remove(tasks, i); if ok and t.done then pcall(t.done) end end
      end
    end
    if #tasks == 0 then
      for tex in pairs(used) do tex:Hide(); used[tex] = nil; pool[#pool + 1] = tex end
      if fillTex then fillTex:SetAlpha(fillAlpha or 1); fillTex = nil end
      if ns.xpTestCleanup then ns.xpTestCleanup() end
      fx:Hide()
    end
  end)
  return fx
end
local function Tex(file, blend)
  local t = table.remove(pool) or Fx():CreateTexture(nil, "OVERLAY")
  t:ClearAllPoints(); t:SetTexCoord(0, 1, 0, 1); t:SetAlpha(1); t:SetVertexColor(1, 1, 1)
  if file and file:find("^atlas:") then t:SetAtlas(file:sub(7)) elseif file then t:SetTexture(MEDIA .. file) else t:SetColorTexture(1, 1, 1) end
  t:SetBlendMode(blend or "BLEND")
  used[t] = true
  t:Show()
  return t
end
local function Put(t, x, y, w, h, point) t:ClearAllPoints(); t:SetPoint(point or "CENTER", UIParent, "BOTTOMLEFT", x, y); t:SetSize(w, h) end
local function After(delay, dur, fn, done) tasks[#tasks + 1] = { at = GetTime() + delay, dur = dur, fn = fn, done = done }; Fx():Show() end
local function eOut(u) return 1 - (1 - u) ^ 3 end
local function HideFill(sb)
  local t = sb.GetStatusBarTexture and sb:GetStatusBarTexture()
  if ns.xpOwnOff then ns.xpOwnOff() end -- round 1 runs on the game's own fill
  if t and not fillTex then fillTex, fillAlpha = t, 1; t:SetAlpha(0) end
end
local function FillAtlas(sb)
  local t = sb.GetStatusBarTexture and sb:GetStatusBarTexture()
  local a = t and t.GetAtlas and t:GetAtlas()
  return a and ("atlas:" .. a) or nil
end

-- A note above the bar for a few seconds (the addon prints nothing to chat)
local note
local function Note(text, secs)
  if not note then
    note = UIParent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    note:SetJustifyH("LEFT")
  end
  local _, sb = FindBar()
  note:ClearAllPoints()
  local l, b, _, h = Rect(sb)
  if l then note:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", l, b + h + 60) else note:SetPoint("CENTER", UIParent, "CENTER", 0, -120) end
  note:SetText(text)
  note:Show()
  C_Timer.After(secs or 8, function() note:Hide() end)
end

---------------------------------------------------------------------------
-- The tests
---------------------------------------------------------------------------
local T = {}

-- What the bar is and where everything sits; saved for reading after /reload, outlined on screen
function T.probe()
  local bar, sb, c, kind = FindBar()
  local p = { kind = kind, when = date("%Y-%m-%d %H:%M"), ui = string.format("%.0fx%.0f scale %.2f", UIParent:GetWidth(), UIParent:GetHeight(), UIParent:GetEffectiveScale()) }
  if sb then
    p.statusBar, p.bar, p.container = R(sb), R(bar), R(c)
    p.type = sb:GetObjectType()
    p.frac = Frac(sb)
    p.fillAtlas = FillAtlas(sb)
    p.strata, p.level = sb:GetFrameStrata(), sb:GetFrameLevel()
    p.rested = bar.ExhaustionLevelFillBar and (bar.ExhaustionLevelFillBar:IsShown() and "shown" or "hidden") or "none"
    p.tick = bar.ExhaustionTick and (bar.ExhaustionTick:IsShown() and "shown" or "hidden") or "none"
    p.frameAtlas = c and c.BarFrameTexture and c.BarFrameTexture.GetAtlas and c.BarFrameTexture:GetAtlas() or "none"
    p.flare = sb.GainFlareAnimationTexture and "yes" or "no"
  end
  p.secondary = R(SecondaryStatusTrackingBarContainer)
  p.mainActionBar = R(MainActionBar or MainMenuBar)
  p.microMenu = R(MicroMenuContainer or MicroMenu)
  p.bags = R(BagsBar or MainMenuBarBackpackButton)
  DopamineLootDB.xpProbe = p
  if not sb then Note("No XP bar found (" .. kind .. ").", 10) return end
  local l, b, w, h = Rect(sb)
  local col = { 1, 0.83, 0.42 }
  for _, e in ipairs({ { l, b + h, w, 1 }, { l, b - 1, w, 1 }, { l - 1, b, 1, h }, { l + w, b, 1, h } }) do
    local t = Tex(); t:SetVertexColor(col[1], col[2], col[3]); Put(t, e[1], e[2], e[3], e[4], "BOTTOMLEFT")
  end
  After(0, 8, function() end)
  Note(string.format("XP bar found (%s): %.0f x %.0f, %.0f%% full. Outlined in gold. Details saved for Claude.", kind, w, h, p.frac * 100), 8)
end

-- A light sweeps over a "new part" (the last 6% before the fill's end)
function T.sweep()
  local _, sb = FindBar(); if not sb then return T.probe() end
  local l, b, w, h = Rect(sb)
  local f = Frac(sb); local f0 = math.max(0, f - 0.06)
  local x0, x1, cy = l + w * f0, l + w * f, b + h / 2
  local glow = Tex(nil, "ADD"); glow:SetVertexColor(XPL[1], XPL[2], XPL[3])
  local band = Tex("Glow", "ADD")
  After(0, 1.2, function(u)
    Put(glow, x0, b, math.max(1, x1 - x0), h, "BOTTOMLEFT"); glow:SetAlpha(0.6 * (1 - u))
    Put(band, x0 + (x1 - x0) * eOut(math.min(1, u * 1.4)), cy, 30, h * 3); band:SetAlpha(u < 0.7 and 1 or (1 - u) / 0.3)
  end)
end

-- Our own copy of the fill (Blizzard's atlas) over the bar; it swells taller than the bar, then settles
function T.swell()
  local _, sb = FindBar(); if not sb then return T.probe() end
  local l, b, w, h = Rect(sb)
  local f = Frac(sb)
  HideFill(sb)
  local fill = Tex(FillAtlas(sb))
  local shine = Tex(nil, "ADD"); shine:SetVertexColor(XPL[1], XPL[2], XPL[3])
  After(0, 1.4, function(u)
    local s = (u < 0.25 and eOut(u / 0.25) or math.max(0, 1 - (u - 0.25) / 0.75) * math.cos((u - 0.25) * 9) ^ 2) * 6
    Put(fill, l, b + h / 2, w * f, h + s, "LEFT")
    Put(shine, l, b + h / 2, w * f, h + s, "LEFT"); shine:SetAlpha(0.25 * s / 6)
  end)
end

-- Own the fill: Blizzard's fill hidden, ours steps forward in three firm notches to where the bar really is
function T.ratchet()
  local _, sb = FindBar(); if not sb then return T.probe() end
  local l, b, w, h = Rect(sb)
  local f = Frac(sb); local f0 = math.max(0, f - 0.06)
  HideFill(sb)
  local fill = Tex(FillAtlas(sb))
  local flash = Tex(nil, "ADD")
  local function draw(v) Put(fill, l, b + h / 2, math.max(1, w * v), h, "LEFT") end
  draw(f0)
  for i = 1, 3 do
    local a, z = f0 + (f - f0) * (i - 1) / 3, f0 + (f - f0) * i / 3
    After(0.4 + (i - 1) * 0.5, 0.12, function(u) draw(a + (z - a) * eOut(u)) end, function()
      After(0, 0.3, function(u) Put(flash, l + w * z - 2, b + h / 2, 4, h + 8); flash:SetAlpha(1 - u) end)
    end)
  end
  After(2.2, 0.6, function() draw(f) end)
end

-- Drops fall onto the fill's end, one after another, each with a small flash
function T.drops()
  local _, sb = FindBar(); if not sb then return T.probe() end
  local l, b, w, h = Rect(sb)
  local f = Frac(sb)
  for i = 1, 6 do
    local d = Tex("Mote", "ADD"); d:SetVertexColor(XPL[1], XPL[2], XPL[3]); d:SetAlpha(0)
    local x = l + w * math.max(0, f - 0.05 + 0.01 * i)
    local y0 = b + h + 70 + (i % 3) * 15
    After((i - 1) * 0.07, 0.3, function(u) Put(d, x, y0 + (b + h / 2 - y0) * u * u, 6, 9); d:SetAlpha(1) end, function()
      d:SetAlpha(0)
      local r = Tex("Ring", "ADD"); r:SetVertexColor(XPL[1], XPL[2], XPL[3])
      After(0, 0.3, function(u) Put(r, x, b + h / 2, 4 + 14 * u, 4 + 14 * u); r:SetAlpha(1 - u) end)
    end)
  end
end

-- The quest comet: from the middle of the screen (about where you stand) in an arc to the fill's end, then the slam:
-- a white ring, shockwaves both ways along the bar, our layer shakes (Blizzard's bar can't)
function T.comet()
  local _, sb = FindBar(); if not sb then return T.probe() end
  local l, b, w, h = Rect(sb)
  local f = Frac(sb)
  local x0, y0 = UIParent:GetWidth() / 2, UIParent:GetHeight() * 0.42
  local tx, ty = l + w * f, b + h / 2
  local cx, cy = x0 + (tx - x0) * 0.4, y0 + 120
  local head = Tex("Glow", "ADD"); head:SetVertexColor(1, 1, 1)
  local core = Tex("Mote", "ADD")
  local trail = {}
  for i = 1, 8 do trail[i] = Tex("Glow", "ADD"); trail[i]:SetVertexColor(XPL[1], XPL[2], XPL[3]) end
  local function at(v) local a = 1 - v; return a * a * x0 + 2 * a * v * cx + v * v * tx, a * a * y0 + 2 * a * v * cy + v * v * ty end
  After(0, 0.42, function(u)
    local v = u * u * 0.7 + u * 0.3
    local x, y = at(v); Put(head, x, y, 26, 26); Put(core, x, y, 8, 8)
    for i = 1, 8 do local tx2, ty2 = at(math.max(0, v - i * 0.03)); Put(trail[i], tx2, ty2, 18 - i * 1.6, 18 - i * 1.6); trail[i]:SetAlpha((1 - i / 9) * 0.7) end
  end, function()
    head:SetAlpha(0); core:SetAlpha(0); for i = 1, 8 do trail[i]:SetAlpha(0) end
    local ring = Tex("Ring", "ADD")
    local wl, wr = Tex("Glow", "ADD"), Tex("Glow", "ADD")
    wl:SetVertexColor(XPL[1], XPL[2], XPL[3]); wr:SetVertexColor(XPL[1], XPL[2], XPL[3])
    local flash = Tex(nil, "ADD"); flash:SetVertexColor(XPL[1], XPL[2], XPL[3])
    After(0, 0.5, function(u)
      local sx, sy = 0, 0
      if u < 0.35 then local k = (1 - u / 0.35) * 2; sx, sy = (math.random() * 2 - 1) * k, (math.random() * 2 - 1) * k end
      Put(ring, tx + sx, ty + sy, 8 + 70 * eOut(u), 8 + 70 * eOut(u)); ring:SetAlpha(1 - u)
      local d = 220 * eOut(u)
      Put(wl, math.max(l, tx - d) + sx, ty + sy, 40, h * 3); wl:SetAlpha(1 - u)
      Put(wr, math.min(l + w, tx + d) + sx, ty + sy, 40, h * 3); wr:SetAlpha(1 - u)
      Put(flash, l + sx, b + sy, w, h, "BOTTOMLEFT"); flash:SetAlpha(0.45 * (1 - u))
    end)
  end)
end

-- A small ring just right of the bar's end, where the next level could sit: is there room?
function T.ring()
  local _, sb = FindBar(); if not sb then return T.probe() end
  local l, b, w, h = Rect(sb)
  local x, y = l + w + 18, b + h / 2
  local ring = Tex("Ring"); ring:SetVertexColor(1, 0.83, 0.42)
  local glow = Tex("Glow", "ADD"); glow:SetVertexColor(XPL[1], XPL[2], XPL[3])
  After(0, 5, function(u)
    Put(ring, x, y, 24, 24); ring:SetAlpha(u > 0.85 and (1 - u) / 0.15 or 1)
    local p = (u * 3) % 1; Put(glow, x, y, 30 + 10 * p, 30 + 10 * p); glow:SetAlpha(0.5 * (1 - p))
  end)
end

-- One segment (a twentieth of the bar) under the fill's end pops: does it line up with notches in the bar's art?
function T.segment()
  local _, sb = FindBar(); if not sb then return T.probe() end
  local l, b, w, h = Rect(sb)
  local k = math.max(0, math.floor(Frac(sb) * 20 - 0.0001))
  local s = Tex(nil, "ADD"); s:SetVertexColor(1, 1, 1)
  local marks = {}
  for i = 1, 19 do marks[i] = Tex(); marks[i]:SetVertexColor(1, 0.83, 0.42); Put(marks[i], l + w * i / 20, b + h + 2, 1, 4, "BOTTOM") end
  After(0, 1.6, function(u)
    local p = u < 0.15 and u / 0.15 or 1 - (u - 0.15) / 0.85
    Put(s, l + w * k / 20, b + h / 2, w / 20, h + 4 * p, "LEFT"); s:SetAlpha(0.7 * p)
  end)
  After(0, 4, function(u) for i = 1, 19 do marks[i]:SetAlpha(u > 0.8 and (1 - u) / 0.2 or 1) end end)
end

-- Everything in a row
function T.all()
  local order = { "sweep", "drops", "ratchet", "swell", "segment", "comet", "ring" }
  for i, n in ipairs(order) do C_Timer.After((i - 1) * 2.6, T[n]) end
end

---------------------------------------------------------------------------
-- Round 2: our own fill. The game's bar stays (frame, notches, text, rested marker, Edit Mode, fades); only its fill
-- is hidden, and ours is drawn on the game's StatusBar in the same spot, layer and texture, one sublevel up, so the
-- bar's own frame and notches still draw over it. Effects light the bar from the inside with copies of its own fill.
---------------------------------------------------------------------------
local O = { on = false }
local lpool, lused = {}, {}

local function Their(sb) return sb.GetStatusBarTexture and sb:GetStatusBarTexture() end
local function Layer(sb, plus)
  local t = Their(sb)
  local layer, sub = "ARTWORK", 0
  if t and t.GetDrawLayer then layer, sub = t:GetDrawLayer() end
  return layer, math.min(7, (sub or 0) + plus)
end
-- The full width of the game's fill area (its fill's width at 100%), from the fill as it is now
local function FullW(sb) -- the game positions its fill inside the StatusBar, so the bar frame is the reference
  return sb:GetWidth()
end
-- The fill's texture coordinates for the part of the bar from f0 to f1 (fractions of the whole bar): the game's own
-- when it's the whole fill, else a slice of the atlas (the art spans the whole bar)
local function FillTC(tex, sb, f0, f1)
  local t, real = Their(sb), Frac(sb)
  if f0 <= 0 and math.abs(f1 - real) < 0.0005 then tex:SetTexCoord(t:GetTexCoord()) return end
  local a = t:GetAtlas()
  local info = a and C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(a)
  local L, R, Tp, B = 0, 1, 0, 1
  if info then L, R, Tp, B = info.leftTexCoord, info.rightTexCoord, info.topTexCoord, info.bottomTexCoord end
  tex:SetTexCoord(L + (R - L) * f0, L + (R - L) * f1, Tp, B)
end
-- A light on the bar itself (a texture on the game's StatusBar, under its frame): the fill's own art, added
local function LTex(sb, white)
  local t = table.remove(lpool)
  if not t or t:GetParent() ~= sb then t = sb:CreateTexture(nil, "ARTWORK") end
  local layer, sub = Layer(sb, 2)
  t:SetDrawLayer(layer, sub)
  t:ClearAllPoints(); t:SetAlpha(0); t:SetVertexColor(1, 1, 1)
  if white then t:SetColorTexture(1, 1, 1)
  else local a = Their(sb):GetAtlas(); if a then t:SetAtlas(a) else t:SetTexture(Their(sb):GetTexture()) end end
  t:SetBlendMode("ADD")
  t.white = white
  lused[t] = true
  t:Show()
  return t
end
local function LPut(t, sb, f0, f1, grow)
  local w, their = FullW(sb), Their(sb)
  f0, f1 = math.max(0, f0), math.max(f0 + 0.0005, f1)
  t:ClearAllPoints()
  t:SetPoint("TOPLEFT", sb, "TOPLEFT", w * f0, grow or 0)
  t:SetPoint("BOTTOMRIGHT", sb, "BOTTOMLEFT", w * f1, -(grow or 0))
  if not t.white then FillTC(t, sb, f0, f1) end
end
ns.xpTestCleanup = function()
  for t in pairs(lused) do t:Hide(); lused[t] = nil; lpool[#lpool + 1] = t end
  O.held, O.swell = nil, 0
  if O.rebuildHold then O.rebuildHold:SetAlpha(1); O.rebuildHold, O.rebuilding = nil, nil end
end

-- The driver: every frame, our fill copies the game's (texture, color, size, rested state), held back or swollen
local function Drive()
  local _, sb = FindBar()
  if not sb then return end
  local their = Their(sb)
  if not their then return end
  if O.sb ~= sb then
    if O.sb and O.their then O.their:SetAlpha(1) end
    if O.fill then O.fill:Hide() end
    O.sb, O.their, O.atlas = sb, their, nil
    O.fills = O.fills or {}
    O.fills[sb] = O.fills[sb] or sb:CreateTexture(nil, "ARTWORK")
    O.fill = O.fills[sb]
  end
  local layer, sub = Layer(sb, 1)
  O.fill:SetDrawLayer(layer, sub)
  their:SetAlpha(0)
  local a = their:GetAtlas()
  if a and a ~= O.atlas then O.atlas = a; O.fill:SetAtlas(a) elseif not a then O.fill:SetTexture(their:GetTexture()) end
  local r, g, b = their:GetVertexColor() -- the color only: its alpha is the 0 we hide it with
  O.fill:SetVertexColor(r, g, b, 1)
  O.fill:SetAlpha(1)
  local real = Frac(sb)
  local shown = O.held and math.min(O.held, real) or real
  if shown <= 0.0005 then O.fill:Hide() return end
  local s = O.swell or 0
  O.fill:ClearAllPoints()
  O.fill:SetPoint("TOPLEFT", sb, "TOPLEFT", 0, s)
  O.fill:SetPoint("BOTTOMRIGHT", sb, "BOTTOMLEFT", FullW(sb) * shown, -s)
  FillTC(O.fill, sb, 0, shown)
  O.fill:Show()
end
local function OwnFill(on)
  O.on = on
  if not O.drv then O.drv = CreateFrame("Frame"); O.drv:SetScript("OnUpdate", Drive) end
  if on then O.drv:Show(); Drive()
  else
    O.drv:Hide()
    if O.their then O.their:SetAlpha(1) end
    if O.fill then O.fill:Hide() end
    O.sb, O.their, O.atlas = nil, nil, nil
  end
end
local function Ready() if not O.on then OwnFill(true) end local _, sb = FindBar(); return sb end
ns.xpOwnOff = function() if O.on then OwnFill(false) end end

-- Sparks thrown up from the bar's top edge at a fraction of the bar
local function Sparks(sb, f, n, spread)
  local l, b, w, h = Rect(sb)
  for i = 1, n do
    local s = Tex("Mote", "ADD"); s:SetVertexColor(0.75, 0.85, 1)
    local vx, vy = (math.random() * 2 - 1) * (spread or 60), 60 + math.random() * 90
    local x0, y0 = l + w * f, b + h
    After(0, 0.55 + math.random() * 0.25, function(u)
      local tt = u * 0.7
      Put(s, x0 + vx * tt, y0 + vy * tt - 260 * tt * tt, 5, 7); s:SetAlpha(1 - u)
    end)
  end
end
local function Hold(sb, back) O.held = math.max(0, Frac(sb) - back); return O.held end
local function Step(sb, from, to, dur, delay)
  After(delay or 0, dur, function(u) O.held = from + (to - from) * eOut(u) end)
  local lt = LTex(sb)
  After(delay or 0, 0.45, function(u) LPut(lt, sb, from, to); lt:SetAlpha(u < 0.15 and 1 or 1 - (u - 0.15) / 0.85) end)
end
local function Release(delay) After(delay, 0.05, function() end, function() O.held = nil end) end

local T2 = {}
function T2.own() OwnFill(not O.on) end

-- What our fill and the game's are doing, on screen (and saved for a /reload)
function T2.diag()
  local _, sb = FindBar()
  if not sb then return Note("No XP bar found.", 10) end
  local their = Their(sb)
  local function info(t)
    if not t then return "none" end
    local l, b, w, h = Rect(t)
    local layer, sub = t:GetDrawLayer()
    local vr, vg, vb, va = t:GetVertexColor()
    local tc = { t:GetTexCoord() }
    return string.format("shown %s, alpha %.2f, vertex %.2f %.2f %.2f %.2f, %s %s, layer %s %s, atlas %s, tc %.3f-%.3f",
      tostring(t:IsShown()), t:GetAlpha(), vr or -1, vg or -1, vb or -1, va or -1,
      l and string.format("%.0f,%.0f", l, b) or "no rect", w and string.format("%.0fx%.0f", w, h) or "",
      tostring(layer), tostring(sub), tostring(t:GetAtlas()), tc[1] or -1, tc[5] or -1)
  end
  local lines = {
    "Own fill: " .. (O.on and "on" or "off") .. string.format(", bar %.0f%% full, StatusBar %s", Frac(sb) * 100, R(sb)),
    "Game's fill: " .. info(their),
    "Our fill: " .. info(O.fill),
  }
  DopamineLootDB.xpDiag = lines
  Note(table.concat(lines, "\n"), 20)
end

-- Drops: brighter, bigger, with a streak; each lands at the fill's end, pushes it on a little and lights that bit
function T2.drops()
  local sb = Ready(); if not sb then return T.probe() end
  local l, b, w, h = Rect(sb)
  local real = Frac(sb); local f = Hold(sb, 0.05)
  local n = 6
  for i = 1, n do
    local from, to = f + (real - f) * (i - 1) / n, f + (real - f) * i / n
    local d, tr = Tex("Mote", "ADD"), Tex("Glow", "ADD")
    d:SetVertexColor(0.8, 0.9, 1); tr:SetVertexColor(0.45, 0.6, 1); d:SetAlpha(0); tr:SetAlpha(0)
    local x = l + w * to
    local y0 = b + h + 90
    After((i - 1) * 0.11, 0.26, function(u)
      local y = y0 + (b + h / 2 - y0) * u * u
      Put(d, x, y, 9, 14); d:SetAlpha(1)
      Put(tr, x, y + 14, 7, 30); tr:SetAlpha(0.6)
    end, function()
      d:SetAlpha(0); tr:SetAlpha(0)
      Step(sb, from, to, 0.1)
      Sparks(sb, to, 3, 35)
    end)
  end
  Release((n - 1) * 0.11 + 0.6)
end

-- Ratchet: the new part held back, then three firm steps, each lighting the bit it adds and a bright catch at the end
function T2.ratchet()
  local sb = Ready(); if not sb then return T.probe() end
  local real = Frac(sb); local f = Hold(sb, 0.06)
  for i = 1, 3 do
    local from, to = f + (real - f) * (i - 1) / 3, f + (real - f) * i / 3
    Step(sb, from, to, 0.09, 0.35 + (i - 1) * 0.45)
    local c = LTex(sb, true)
    After(0.35 + (i - 1) * 0.45 + 0.09, 0.3, function(u) LPut(c, sb, to - 0.0025, to); c:SetAlpha(0.9 * (1 - u)) end)
  end
  Release(0.35 + 2 * 0.45 + 0.6)
end

-- Swell: the fill pushes forward and swells a few pixels past the bar, the new part glowing, then settles in a bounce
function T2.swell()
  local sb = Ready(); if not sb then return T.probe() end
  local real = Frac(sb); local f = Hold(sb, 0.06)
  local lt = LTex(sb)
  After(0, 1.3, function(u)
    O.held = f + (real - f) * eOut(math.min(1, u / 0.35))
    O.swell = (u < 0.2 and eOut(u / 0.2) or math.max(0, 1 - (u - 0.2) / 0.8) * math.abs(math.cos((u - 0.2) * 8))) * 3
    LPut(lt, sb, f, O.held, O.swell); lt:SetAlpha(0.7 * (1 - u))
  end)
  Release(1.35)
end

-- Segment: the last finished segment (between two of the bar's 20 notches) flashes bright and fades
function T2.segment()
  local sb = Ready(); if not sb then return T.probe() end
  local real = Frac(sb)
  local k = math.max(0, math.floor(real * 20 - 0.0001) - 1)
  local a, wt = LTex(sb), LTex(sb, true)
  After(0, 0.9, function(u)
    local p = u < 0.1 and u / 0.1 or 1 - (u - 0.1) / 0.9
    LPut(a, sb, k / 20, (k + 1) / 20, 1.5 * p); a:SetAlpha(p)
    LPut(wt, sb, k / 20, (k + 1) / 20); wt:SetAlpha(0.35 * p)
  end)
  Sparks(sb, (k + 0.5) / 20, 6, 50)
end

-- Sweep: a crisp band of the fill's own light runs over the new part, inside the bar
function T2.sweep()
  local sb = Ready(); if not sb then return T.probe() end
  local real = Frac(sb); local f = math.max(0, real - 0.06)
  local band, rest = LTex(sb), LTex(sb)
  After(0, 0.8, function(u)
    local x = f + (real - f) * eOut(u)
    LPut(band, sb, math.max(f, x - 0.012), x); band:SetAlpha(u < 0.85 and 1 or (1 - u) / 0.15)
    LPut(rest, sb, f, x); rest:SetAlpha(0.35 * (1 - u))
  end)
end

-- The quest comet: the flight above the bar as before; the slam is inside the bar: the new part held back until
-- the hit, then it floods in, the whole fill flashes, two crests run both ways along the fill, sparks fly up
function T2.comet()
  local sb = Ready(); if not sb then return T.probe() end
  local l, b, w, h = Rect(sb)
  local real = Frac(sb); local f = Hold(sb, 0.08)
  local x0, y0 = UIParent:GetWidth() / 2, UIParent:GetHeight() * 0.42
  local tx, ty = l + w * f, b + h / 2
  local cx, cy = x0 + (tx - x0) * 0.4, y0 + 120
  local head, core = Tex("Glow", "ADD"), Tex("Mote", "ADD")
  head:SetVertexColor(0.7, 0.8, 1)
  local trail = {}
  for i = 1, 8 do trail[i] = Tex("Glow", "ADD"); trail[i]:SetVertexColor(0.45, 0.6, 1) end
  local function at(v) local a = 1 - v; return a * a * x0 + 2 * a * v * cx + v * v * tx, a * a * y0 + 2 * a * v * cy + v * v * ty end
  After(0, 0.42, function(u)
    local v = u * u * 0.7 + u * 0.3
    local x, y = at(v); Put(head, x, y, 26, 26); Put(core, x, y, 8, 8)
    for i = 1, 8 do local x2, y2 = at(math.max(0, v - i * 0.03)); Put(trail[i], x2, y2, 18 - i * 1.6, 18 - i * 1.6); trail[i]:SetAlpha((1 - i / 9) * 0.7) end
  end, function()
    head:SetAlpha(0); core:SetAlpha(0); for i = 1, 8 do trail[i]:SetAlpha(0) end
    After(0, 0.3, function(u) O.held = f + (real - f) * eOut(u) end)
    local all, cl, cr, wl, wr = LTex(sb), LTex(sb), LTex(sb), LTex(sb, true), LTex(sb, true)
    After(0, 0.6, function(u)
      LPut(all, sb, 0, O.held or real); all:SetAlpha(0.6 * (1 - u))
      local dl = f * eOut(u)
      local dr = f + (real - f) * eOut(math.min(1, u * 1.8))
      LPut(cl, sb, math.max(0, f - dl - 0.02), f - dl + 0.001, 1 - u); cl:SetAlpha(1 - u)
      LPut(wl, sb, math.max(0, f - dl - 0.003), f - dl + 0.001); wl:SetAlpha(0.8 * (1 - u))
      LPut(cr, sb, math.max(f, dr - 0.02), dr, 1 - u); cr:SetAlpha(1 - u)
      LPut(wr, sb, math.max(f, dr - 0.003), dr); wr:SetAlpha(0.8 * (1 - u))
    end)
    Sparks(sb, f, 14, 90)
  end)
  Release(1.2)
end

-- The full rebuild, as a check: the whole game bar hidden for a few seconds and our copy of all of it (background,
-- fill, frame with its notches) shown in its place, which can do anything: here it bounces
function T2.rebuild()
  local bar, sb, c = FindBar(); if not sb then return T.probe() end
  if O.rebuilding then return end
  if O.on then OwnFill(false) end
  local hold = c or bar
  O.rebuilding, O.rebuildHold = true, hold
  local parts = {}
  local function copy(src, blend)
    if not src or not src.IsShown or not src:IsShown() then return end
    local l, b, w, h = Rect(src); if not l then return end
    local a = src.GetAtlas and src:GetAtlas()
    local t = Tex(a and ("atlas:" .. a) or nil, blend)
    if not a then if src.GetTexture and src:GetTexture() then t:SetTexture(src:GetTexture()) else return end end
    if src.GetTexCoord then t:SetTexCoord(src:GetTexCoord()) end
    if src.GetVertexColor then t:SetVertexColor(src:GetVertexColor()) end
    parts[#parts + 1] = { t = t, x = l + w / 2, y = b + h / 2, w = w, h = h }
  end
  copy(sb.Background); copy(sb.Underlay); copy(Their(sb)); copy(bar.ExhaustionLevelFillBar)
  copy(c and c.BarFrameTexture)
  local l, b, w, h = Rect(sb)
  local cx, cy = l + w / 2, b + h / 2
  After(0, 3.2, function(u)
    hold:SetAlpha(0)
    local k = 1 + 0.08 * math.max(0, math.sin(u * 3.2 * 6)) * (1 - u)
    for _, p in ipairs(parts) do Put(p.t, cx + (p.x - cx) * k, cy + (p.y - cy) * k, p.w * k, p.h * k) end
  end, function() hold:SetAlpha(1); O.rebuilding = nil end)
end

function T2.all()
  local order = { "sweep", "drops", "ratchet", "swell", "segment", "comet" }
  for i, n in ipairs(order) do C_Timer.After((i - 1) * 2.4, T2[n]) end
end

ns.AddAction("testxpbar", function(arg)
  arg = arg or "probe"
  local two = arg:match("^2(.+)")
  local fn = two and T2[two] or T[arg]
  if fn then fn() end
end)

---------------------------------------------------------------------------
-- The page
---------------------------------------------------------------------------
local sub
local function Create()
  local N = ns.Native
  local cat, layout = N.Page("XP bar (test)", ns.settingsCategory)
  sub = cat
  N.Header(layout, "What can we draw on the game's XP bar? (a test for 1.5.0, not a feature)")
  local rows = {
    { "Find the bar", "Find it", "probe", "Finds the XP bar, outlines it in gold and saves what it found for Claude to read after a /reload." },
    { "A light sweeps the new part", "Sweep", "sweep", "Our layer over the bar: a light runs over the last bit of your XP." },
    { "Drops fall onto the bar", "Drops", "drops", "Six drops fall onto the end of your XP and splash." },
    { "Our own fill steps forward", "Ratchet", "ratchet", "The game's fill is hidden for a moment; our copy steps forward in three notches, then the game's comes back." },
    { "The fill swells taller", "Swell", "swell", "Our copy of the fill grows taller than the bar and settles back." },
    { "A segment pops (+ where 20 segments would be)", "Segment", "segment", "One twentieth of the bar pops; gold marks above the bar show the 20 segments, to compare with the bar's own notches." },
    { "Quest comet + slam", "Comet", "comet", "A comet from the middle of the screen slams into the end of your XP: ring, shockwaves along the bar, a little shake." },
    { "A ring right of the bar", "Ring", "ring", "A small ring where the next level could sit: is there room in your layout?" },
    { "All of them in a row", "All", "all", "Every test above, one after another." },
  }
  N.Header(layout, "Round 2: our own fill inside the game's bar")
  local rows2 = {
    { "Our fill instead of the game's (on/off)", "Own fill", "2own", "Hides the game's fill and draws ours in the same spot. You should see no change at all. The tests below turn it on." },
    { "What is our fill doing?", "Diagnose", "2diag", "Shows above the bar, for 20 seconds, what the game's fill and ours are doing (take a screenshot for Claude)." },
    { "A light sweeps the new part", "Sweep", "2sweep", "A band of the bar's own light runs over the last bit of your XP, inside the bar." },
    { "Drops fall onto the bar", "Drops", "2drops", "Six drops land at the end of your XP; each pushes it on a little and lights that bit." },
    { "The fill steps forward", "Ratchet", "2ratchet", "Your last bit of XP is held back, then comes in three firm steps." },
    { "The fill swells", "Swell", "2swell", "The fill pushes forward, swells a few pixels past the bar and settles." },
    { "A segment pops", "Segment", "2segment", "The last finished segment (between two notches) flashes and throws sparks." },
    { "Quest comet + slam", "Comet", "2comet", "The comet slams in; the new part floods in, the fill flashes, crests run both ways, sparks fly up." },
    { "All of them in a row", "All", "2all", "Every round 2 test, one after another." },
    { "Check: rebuild the whole bar", "Rebuild", "2rebuild", "Hides the game's whole bar for 3 seconds and shows our copy of all of it, which bounces. Does the copy look identical?" },
  }
  for _, r in ipairs(rows2) do N.Button(layout, r[1], r[2], function() ns.RunAction("testxpbar", r[3]) end, r[4]) end
  N.Header(layout, "Round 1 (for comparison)")
  for _, r in ipairs(rows) do N.Button(layout, r[1], r[2], function() ns.RunAction("testxpbar", r[3]) end, r[4]) end
end

ns.OnInit(function() if not sub then Create() end end)
