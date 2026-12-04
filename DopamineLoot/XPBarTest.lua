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
        t.fn(math.min(1, u))
        if u >= 1 then table.remove(tasks, i); if t.done then t.done() end end
      end
    end
    if #tasks == 0 then
      for tex in pairs(used) do tex:Hide(); used[tex] = nil; pool[#pool + 1] = tex end
      if fillTex then fillTex:SetAlpha(fillAlpha or 1); fillTex = nil end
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
  if t and not fillTex then fillTex, fillAlpha = t, t:GetAlpha(); t:SetAlpha(0) end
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

ns.AddAction("testxpbar", function(arg) local fn = T[arg or "probe"]; if fn then fn() end end)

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
  for _, r in ipairs(rows) do N.Button(layout, r[1], r[2], function() ns.RunAction("testxpbar", r[3]) end, r[4]) end
end

ns.OnInit(function() if not sub then Create() end end)
