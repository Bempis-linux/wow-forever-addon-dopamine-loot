-- The What's new window: the update drops as loot. A leather case lands with the orange landing, comes to the middle and its
-- two doors swing open: what is new on the left, a lit stage in the middle, the words and buttons on the right. It folds shut
-- to step aside and goes into the minimap button when it is closed. Its words are in WhatsNew.lua, its art is the page "Case" of
-- PopupStyles/ (tools/styles/case.js), its rules in docs/whats-new.md: only the player's own click ever changes a setting.
local _, ns = ...
local Pen, Kit = ns.Pen, ns.StyleKit
local Clamp, Seg, EaseOut, EaseInOut, Lerp, Width, Say, C = Pen.Clamp, Pen.Seg, Pen.EaseOut, Pen.EaseInOut, Pen.Lerp, Pen.Width, Pen.Say, Pen.C
local max, min, sin, cos, abs, floor, exp, pi = math.max, math.min, math.sin, math.cos, math.abs, math.floor, math.exp, math.pi
local BODY, TALL, DOOR = 400, 456, 200                    -- the case's body, its height, a door (mockup px, from its middle, y down)
local STAGE = { x = -182, y = -136, w = 364, h = 300 }
local LANDING = "XBif"
local CREAM, SOFT, GOLD, BRIGHT, INK = C "#efe6d2", C "#b9ad95", C "#ffd36a", C "#fff3d6", C "#22150a"
local WHITE, BLACK, NIGHT, LEATHER = { 1, 1, 1 }, { 0, 0, 0 }, C "#0c0705", C "#120b08"
local LINE, HOT, AMBER, VIOLET, LILAC = C "#be966a", C "#e0b25c", C "#ffba60", C "#be96ff", C "#c8aaff"
local TINT = { [2] = C "#4fe03a", [3] = C "#4aa3ff", [4] = C "#c57bff", [5] = C "#ff9a3a" }
local RARITY = { [2] = "Green", [3] = "Blue", [4] = "Purple", [5] = "Orange" }

local News = {}
ns.News = News
local win, under, over, box, land    -- the window, the drawing below and above the stage, the stage, the landing
local A = { x = 0, y = 0, s = 1, doorL = 0, doorR = 0, ui = 0, al = 1, sel = 1, q = 5, hv = {} }
local entries, feats = {}, {}
local driver = CreateFrame("Frame")

---------------------------------------------------------------------------
-- Which releases to tell about
---------------------------------------------------------------------------
local function Newer(a, b) -- "1.10.0" is newer than "1.9.0"
  local function Next(s) local n, rest = s:match("^(%d+)%.?(.*)$"); return tonumber(n) or 0, rest or "" end
  while a ~= "" or b ~= "" do
    local x, y
    x, a = Next(a); y, b = Next(b)
    if x ~= y then return x > y end
  end
  return false
end
News.Newer = Newer
-- since: the last version whose news you closed; nil: an update from before versions were kept, so only the newest counts
function News.Since(list, since)
  local out = {}
  for i, e in ipairs(list) do
    if (since and Newer(e.version, since) or not since and i == 1) and e.features then out[#out + 1] = e end
  end
  return out
end
local function Newest() return ns.WHATS_NEW[1].version end
local function Use(list)
  entries, feats = list, {}
  for _, e in ipairs(list) do
    for _, f in ipairs(e.features) do feats[#feats + 1] = f; f.version = e.version end
  end
end
local function LastWithNews()
  for _, e in ipairs(ns.WHATS_NEW) do if e.features then return { e } end end
  return {}
end

---------------------------------------------------------------------------
-- Small helpers
---------------------------------------------------------------------------
local function Sound(name)
  if ns.settings.noSound then return end
  PlaySoundFile("Interface\\AddOns\\DopamineLoot\\PopupStyles\\case-" .. name .. ".ogg", ns.settings.soundChannel or "SFX")
end
local function Text(s, x, y, px, col, al, face, a) Say(s, x, y, px, col, al or "left", a, face, true) end
local wrapped = {}
local function Wrap(s, px, w, face)
  local key = s .. px .. (face or "") .. floor(A.s * 100)
  if wrapped[key] then return wrapped[key] end
  local out, line = {}, nil
  for word in s:gmatch("%S+") do
    local try = line and line .. " " .. word or word
    if line and Width(try, px, face) > w then out[#out + 1] = line; line = word else line = try end
  end
  out[#out + 1] = line
  wrapped[key] = out
  return out
end
local function HomeScale() -- a little bigger on screens with many units, so its text stays readable
  local W, H = UIParent:GetWidth(), UIParent:GetHeight()
  return min((H / 768) ^ 0.75, W * 0.96 / (BODY + DOOR * 2), H * 0.86 / TALL)
end
local function Home() return 0, UIParent:GetHeight() * 0.022, HomeScale() end
local function ButtonSpot() -- where it goes when it is closed: the minimap button, or the minimap when that is hidden
  local W, H = UIParent:GetWidth(), UIParent:GetHeight()
  local b = ns.Pack and ns.Pack.MinimapButton and ns.Pack.MinimapButton() or Minimap
  local x, y = nil, nil
  if b then x, y = b:GetCenter() end
  if not x then return W * 0.44, H * 0.4 end
  local r = b:GetEffectiveScale() / UIParent:GetEffectiveScale()
  return x * r - W / 2, y * r - H / 2
end

-- What you can click: gathered as it is drawn, in the window's own pixels
local hits, hot, mx, my = {}, nil, -9999, -9999
local function Hit(id, x, y, w, h, fn)
  hits[#hits + 1] = { id, x, y, w, h, fn }
  return hot == id
end
local function Ease(id, on, dt) local v = Lerp(A.hv[id] or 0, on and 1 or 0, min(1, (dt or A.dt) * 14)); A.hv[id] = v; return v end

---------------------------------------------------------------------------
-- The stage
---------------------------------------------------------------------------
local items = {}
local function Preview(item, more)
  more.boxK, more.newPopup = 0.72 * A.s, true
  ns.PreviewNewPopup(item, box, more.quiet, more)
end
local function WithItem(q, fn) -- an item of this rarity; it can take a moment to load
  if items[q] then return fn(items[q]) end
  local want = A.scene
  ns.TestItemData(q, function(d) items[q] = d; if A.scene == want and A.vis then fn(d) end end)
end
local function StyleKey() return A.style or ns.PopupStyleNow().key end
local SCENES = {}
SCENES.land = { popup = true,
  start = function() WithItem(A.q, function(d) Preview(d, { style = StyleKey(), quiet = A.first }) end) end,
  controls = function()
    local list = {}
    for q = 2, 5 do list[#list + 1] = { id = "q" .. q, label = RARITY[q], col = TINT[q], on = A.q == q, fn = function() A.q = q; News.SetScene() end } end
    return list
  end }
SCENES.looks = { popup = true,
  start = function() WithItem(4, function(d) Preview(d, { style = StyleKey(), quiet = true, settled = true, auto = true, mute = true }) end) end,
  step = function(by)
    local at = 1
    for i, s in ipairs(ns.POPUP_STYLES) do if s.key == StyleKey() then at = i end end
    A.style = ns.POPUP_STYLES[(at - 1 + by) % #ns.POPUP_STYLES + 1].key
    Sound("pick"); News.SetScene()
  end }
SCENES.better = { popup = true,
  start = function() WithItem(4, function(d)
    Preview(d, { style = StyleKey(), quiet = true, settled = true, auto = true, mute = true, compare = A.worse and "worse" or "better" })
  end) end,
  controls = function()
    local function Pick(v) return function() A.worse = v; Sound("pick"); News.SetScene() end end
    return { { id = "up", label = "Better", on = not A.worse, fn = Pick(false) }, { id = "dn", label = "Worse", on = A.worse, fn = Pick(true) } }
  end }

SCENES.wardrobe = { popup = true, -- the hanger, on a style of theirs
  start = function() WithItem(3, function(d)
    local look = {}
    for k, v in pairs(d) do look[k] = v end
    look.look = true
    Preview(look, { style = StyleKey(), quiet = true })
  end) end }

local function Panel(x, y, w, h, col, a, line, la)
  Pen.Nine("btn", x, y, w, h, a, col)
  if line then Pen.Nine("btnLine", x, y, w, h, la, line) end
end
-- a settings page in small: a slider moves, a switch goes off and on, and the preview follows
SCENES.settings = { draw = function(t)
  t = t % 9
  local v = t < 1.2 and 0.35 or t < 2.8 and Lerp(0.35, 0.85, EaseInOut(Seg(t, 1.2, 2.8))) or t < 6.4 and 0.85 or Lerp(0.85, 0.35, EaseInOut(Seg(t, 6.4, 8)))
  local on = t < 4.2 or t > 5.4
  local sw = Ease("scene-switch", on)
  Text("Loot popups", 22, 36, 17, GOLD)
  Pen.Fit("fadeR", 22, 45, 320, 1.4, 0.7, HOT)
  local function Row(y, name, line, lit)
    if lit then Pen.Rect(12, y - 20, 178, 58, GOLD, 0.07) end
    Text(name, 22, y, 13.5, WHITE); Text(line, 22, y + 17, 11.5, SOFT)
  end
  Row(78, "Show popups", on and "On: a popup for each item" or "Off: no popups", t > 3.6 and t < 6)
  Row(148, "Size", ("%d%% of the normal size"):format(floor(70 + v * 60 + 0.5)), t > 0.8 and t < 3 or t > 6.2)
  Row(232, "Position", "Right of your character")
  Panel(146, 66, 34, 16, Pen.Mix(C "#38343a", C "#4b7d34", sw), 1)
  Pen.Save(); Pen.Move(154 + 18 * sw, 74); Pen.Size(0.88); Pen.Pic("knob", 0, 0, 1, CREAM); Pen.Restore()
  Pen.Rect(22, 186, 158, 5, C "#3a3426"); Pen.Rect(22, 186, 158 * v, 5, C "#c89b48")
  Pen.Pic("knob", 22 + 158 * v, 188.5, 1, C "#ffe3a0")
  Panel(204, 60, 140, 206, C "#0a0a0e", 1, HOT, 0.5)
  Text("Preview", 274, 284, 11.5, SOFT, "center")
  local item = items[4]
  if not item then WithItem(4, function() end) return end
  local z = 0.62 + v * 0.5
  Pen.Save(); Pen.Move(274, 150); Pen.Size(z); Pen.Fade(sw)
  Pen.Glow(0, 0, 74, TINT[4], 0.5)
  Pen.Rect(-31, -31, 62, 62, TINT[4]); Pen.Icon(item.icon, -29, -29, 58, 58)
  local f = Kit.FitBox(item.name, 14, 118, 34)
  Pen.Restore()
  -- (one font size, grown: a size of its own for every frame of the slider would leave the game with hundreds of fonts)
  for i, s in ipairs(f) do Say(s, 274, 150 + z * (40 + f.y + (i - 1) * f.lh), floor(f.px), TINT[4], "center", sw, "M", nil, z) end
end }
-- the XP bar: its box is moved and stretched, then a kill strikes it
SCENES.xp = { draw = function(t)
  t = t % 7.5
  Pen.Save(); Pen.Move(STAGE.w / 2, STAGE.h / 2)
  local m, g = EaseInOut(Seg(t, 0.9, 2)), EaseInOut(Seg(t, 2.2, 3.2))
  local y, w, h, u = Lerp(98, -6, m), Lerp(230, 312, g), Lerp(12, 19, g), t - 4.5
  local x, f = -w / 2, u < 0 and 0.46 or Lerp(0.46, 0.6, EaseOut(Seg(u, 0, 0.45)))
  local ex, cy = x + w * f, y + h / 2
  Pen.Rect(-115, 98, 230, 1, SOFT, 0.25); Pen.Rect(-115, 109, 230, 1, SOFT, 0.25)
  Pen.Rect(x - 3, y - 3, w + 6, h + 6, C "#6d5c38"); Pen.Rect(x - 2, y - 2, w + 4, h + 4, C "#0a0812")
  Pen.Rect(x, y, w * f, h, C "#6a2bb0"); Pen.Fit("fadeD", x, y, w * f, h, 0.8, C "#cf9cff")
  for i = 1, 9 do Pen.Rect(x + w * i / 10, y, 1, h, BLACK, 0.4) end
  local a = Seg(t, 0.3, 0.6) * (1 - Seg(t, 3.5, 3.9))
  if a > 0 then
    Pen.Save(); Pen.Fade(a)
    for _, r in ipairs { { x - 9, y - 9, w + 18, 1.6 }, { x - 9, y + h + 8, w + 18, 1.6 }, { x - 9, y - 9, 1.6, h + 18 }, { x + w + 8, y - 9, 1.6, h + 18 } } do Pen.Rect(r[1], r[2], r[3], r[4], GOLD) end
    for i = 0, 3 do Pen.Rect((i % 2 == 0 and x - 12 or x + w + 5), (i < 2 and y - 12 or y + h + 5), 7, 7, GOLD) end
    Text("XP effects", 0, y - 18, 13, GOLD, "center")
    Pen.Restore()
  end
  if u < 0 and u > -0.5 then
    local q = 1 + u / 0.5
    local e = q * 0.35 + q ^ 3 * 0.65
    local function At(z) z = max(0, z); return Lerp(ex + 150, ex, z), Lerp(cy - 150, cy, z ^ 1.5) end
    for i = 0, 6 do
      local x0, y0 = At(e - 0.05 * (i + 1)); local x1, y1 = At(e - 0.05 * i)
      Pen.Line(x0, y0, x1, y1, (9 - i) * 0.6, VIOLET, (1 - i / 7) * 0.8, true)
    end
    local px, py = At(e)
    Pen.Glow(px, py, 20, VIOLET, 0.9); Pen.Glow(px, py, 8, WHITE, 1)
  elseif u >= 0 and u < 1.6 then
    Pen.Glow(ex, cy, 80, VIOLET, exp(-u * 5)); Pen.Glow(ex, cy, 26, WHITE, exp(-u * 8))
    for i = 0, 15 do
      local an, sp, life = pi + ((i * 0.618) % 1 - 0.5) * 2.4, 60 + (i * 0.377) % 1 * 170, 0.5 + (i * 0.731) % 1 * 0.8
      if u < life then
        local d = (1 - exp(-3 * u)) / 3 * sp
        Pen.Glow(ex + cos(an) * d, cy + sin(an) * d + 90 * u * u, 5 + (i % 3) * 2, i % 2 == 0 and LILAC or WHITE, 1 - u / life)
      end
    end
    Pen.Star(ex, cy, 30 * exp(-u * 3), LILAC, exp(-u * 3))
  end
  Pen.Restore()
end }

local function Feature() return feats[A.sel] end
function News.SetScene()
  A.scene, A.sceneT = SCENES[Feature().scene] or {}, 0
  ns.StopPreview()
  if A.scene.start then A.scene.start() end
end
local function Pick(i, first)
  A.sel, A.first = i, first
  if not first then Sound("pick") end
  News.SetScene()
  A.first = false
end

---------------------------------------------------------------------------
-- What it does
---------------------------------------------------------------------------
local function Move(dur, fn, done) A.busy, A.mo = true, { t = 0, dur = dur, fn = fn, done = done }; fn(0) end
local function HideAll()
  A.vis, A.busy, A.mo, A.aside, A.scene, land.on = false, false, nil, false, nil, false
  A.doorL, A.doorR, A.ui = 0, 0, 0
  ns.StopPreview()
  land.player:Clear()
  Pen.Clear(under); Pen.Clear(over)
  win.esc:Hide(); win:Hide()
  driver:SetScript("OnUpdate", nil)
end
local function Open(x, y, s)
  local hx, hy, hs = Home()
  local ax, ay, as = x or A.x, y or A.y, s or A.s
  A.vis, A.aside, A.ui, A.al = true, false, 0, 1
  win.esc:Show()
  local latch, wide
  Move(1.28, function(u)
    local t = u * 1.28
    local e = EaseInOut(Seg(t, 0, 0.74))
    A.x, A.y, A.s = Lerp(ax, hx, e), Lerp(ay, hy, e), Lerp(as, hs, e)
    A.doorL, A.doorR = EaseInOut(Seg(t, 0.42, 1.1)) * pi, EaseInOut(Seg(t, 0.5, 1.18)) * pi
    A.ui = Seg(t, 1.06, 1.28)
    if t > 0.42 and not latch then latch = true; Sound("latch") end
    if t > 1.02 and not wide then wide = true; Sound("open") end
  end, function() A.busy = false; Pick(A.sel, true) end)
end
local function Shut(x, y, s, o, after)
  local ax, ay, as, clap = A.x, A.y, A.s, false
  ns.StopPreview()
  A.scene = nil
  Move(0.92, function(u)
    local t = u * 0.92
    A.ui = 1 - Seg(t, 0, 0.1)
    A.doorL, A.doorR = (1 - EaseInOut(Seg(t, 0.06, 0.5))) * pi, (1 - EaseInOut(Seg(t, 0, 0.46))) * pi
    local e = EaseInOut(Seg(t, 0.42, 0.92))
    A.x, A.y, A.s = Lerp(ax, x, e), Lerp(ay, y, e) + (o.arc or 0) * sin(pi * e), Lerp(as, s, e)
    if o.fade then A.al = 1 - Seg(t, 0.86, 0.92) end
    if t > 0.48 and not clap then clap = true; Sound("shut") end
  end, function() A.busy = false; after() end)
end
local function Mark(seen) -- closed: it won't come back by itself. "Remind me" and a fight leave it for the next time
  if seen then DopamineLootDB.newsSeen = Newest() end
  if ns.Pack and ns.Pack.GlowButton then ns.Pack.GlowButton(DopamineLootDB.newsSeen ~= Newest()) end
end
function News.Close(seen, after)
  if A.busy or not A.vis then return end
  if not seen then News.later = true end -- (the next login, not the next loading screen)
  Mark(seen)
  local x, y = ButtonSpot()
  Shut(x, y, 0.05 * HomeScale(), { arc = 60, fade = true }, function() HideAll(); Sound("home"); if after then after() end end)
end
local function TryIt() -- the window steps aside for the real thing, in its real place
  if A.busy then return end
  local q, style = Feature().scene == "land" and A.q or 4, StyleKey()
  Shut(-UIParent:GetWidth() * 0.27, UIParent:GetHeight() * 0.05, 0.36 * HomeScale(), {}, function()
    A.aside, A.back = true, 1
    ns.TestItemData(q, function(d)
      if not A.aside then return end
      d.newPopup, d.style = true, style
      ns.ShowNewPopup(d)
      A.shown = true
    end)
  end)
end
-- The only thing here that changes a setting
local function UseLabel()
  if not ns.settings.newPopup then return "Use the new popups", true end
  if A.style and A.style ~= ns.PopupStyleNow().key then return "Use this look", true end
  return "Go back to the old ones", false
end
local function Switch()
  local s = ns.settings
  local label = UseLabel()
  if label == "Go back to the old ones" then s.newPopup = false; Sound("back")
  else
    s.newPopup = true
    if A.style then s.newStyle = A.style end
    Sound("use")
  end
  A.flash = 1
end

local function Unpack() -- the case that landed comes to the middle and opens
  if not land.on or land.gone then return end
  land.gone = 0
  Open(land.x, land.y, land.s)
end
local PATIENCE = 20 -- seconds the closed case waits for your click
local function PutAway() -- nobody clicked: it goes to the glowing minimap button unopened and lands again at the next login
  if not land.on or land.gone then return end
  News.later = true
  Mark(false)
  if not land.x then HideAll() return end
  land.gone = 0
  A.vis, A.ui, A.doorL, A.doorR, A.al = true, 0, 0, 0, 1
  local x, y = ButtonSpot()
  local ax, ay, as, s = land.x, land.y, land.s, 0.05 * HomeScale()
  Move(0.62, function(u)
    local e = EaseInOut(u)
    A.x, A.y, A.s, A.al = Lerp(ax, x, e), Lerp(ay, y, e) + 60 * sin(pi * e), Lerp(as, s, e), 1 - Seg(u, 0.9, 1)
  end, function() HideAll(); Sound("home") end)
end
-- A fight or your own loot wants the place where the closed case waits: it is gone at once and lands again when it is calm,
-- but only once more, so that it doesn't keep falling between your loot
function News.MakeRoom()
  if not win or not win:IsShown() or not land.on or land.gone then return end
  HideAll()
  if News.landedTwice then News.later = true else News.landedTwice = true; News.Soon(3) end
end
local function Escape()
  if land.on and not land.gone then PutAway(); return
  elseif A.busy then return
  elseif A.aside then Open()
  elseif A.vis then News.Close(true) end
end

---------------------------------------------------------------------------
-- Drawing
---------------------------------------------------------------------------
local function Shadow(x, y, w, h)
  for i = 1, 7 do local r = i * 4.5; Pen.Nine("btn", x - r, y - r + 12, w + r * 2, h + r * 2, 0.085, BLACK) end
end
local shade = {}
-- a door turned by `an` (0 shut, pi flat open) about its hinge, in upright slices
local function Door(side, an)
  local c, sn = cos(an), sin(an)
  local shut = an < pi / 2
  local name, dir = "case" .. (shut and "Out" or "In") .. (side < 0 and "L" or "R"), -side
  local hx = side * BODY / 2
  if an < 0.001 or an > pi - 0.001 then Pen.Pic(name, shut and (side < 0 and -DOOR or 0) or (side < 0 and hx - DOOR or hx), -TALL / 2); return end
  if abs(c) < 0.012 then return end
  local N = 14
  local k = 1 - sn * (c > 0 and 0.55 or 0.42)
  shade[1], shade[2], shade[3] = k, k, k
  local function At(u) local f = 1500 / (1500 - u * DOOR * sn); return hx + dir * u * DOOR * c * f, f end
  for i = 0, N - 1 do
    local j = c > 0 and i or N - 1 - i
    local u0, u1 = j / N, (j + 1) / N
    local x0, f0 = At(u0); local x1, f1 = At(u1)
    local from = ((side < 0) == (c > 0)) and u0 or 1 - u1
    if x0 > x1 then x0, x1, f0, f1 = x1, x0, f1, f0 end
    local h = TALL / 2
    Pen.Cut(name, from * DOOR, 0, DOOR / N, TALL, x0 - 0.3, -h * f0, x1 + 0.3, -h * f1, x0 - 0.3, h * f0, x1 + 0.3, h * f1, 1, shade)
  end
end
-- The version struck into the clasp. Its letters keep one font size and are scaled, or every step of a move would need a new one
local function Clasp(s, a)
  if a <= 0 then return end
  local v = entries[1].version:gsub("%.0$", "")
  local want = #v > 3 and 34 or 45
  local px = 24 / s
  Say(v, 0, 17, px, C "#ffeebe", "center", 0.6 * a, "M", true, want * s / 24)
  Say(v, 0, 15.6, px, C "#3a270c", "center", a, "M", true, want * s / 24)
end
local function Side(k) -- its depth, seen a little from the right until it has come round to face you
  local d = 26 * (1 - k)
  if d < 0.5 then return end
  Pen.Part("caseSide", 0, 0, d, TALL, BODY / 2 - 1, -TALL / 2 + d * 0.32, d, TALL - d * 0.32, 1, C "#6a6260")
end

local function Tab(c, x, y, w, h)
  local o = Ease(c.id, Hit(c.id, x, y, w, h, c.fn))
  Panel(x, y, w, h, c.on and GOLD or CREAM, c.on and 0.17 or 0.045 + 0.07 * o, c.on and HOT or LINE, c.on and 1 or 0.38 + 0.4 * o)
  Text(c.label, x + w / 2, y + h / 2 + 4.6, 13, c.col or c.on and BRIGHT or CREAM, "center")
end
local function Button(id, x, y, w, h, label, main, fn)
  local o = Ease(id, Hit(id, x, y, w, h, fn))
  if main then Panel(x, y, w, h, Pen.Mix(C "#c4923e", C "#e2b058", o), 1, C "#f0cd86", 1)
  else Panel(x, y, w, h, CREAM, 0.05 + 0.09 * o, LINE, 0.55 + 0.4 * o) end
  Text(label, x + w / 2, y + h / 2 + 4.8, Kit.FitPx({ label }, 13.5, w - 12), main and INK or CREAM, "center")
end

local function Middle()
  local n, f = entries[1], Feature()
  Text("What's new in Dopamine Loot " .. n.version, 0, -190, Kit.FitPx({ "What's new in Dopamine Loot " .. n.version }, 19, 360), GOLD, "center", "M")
  local on = ns.settings.newPopup
  local lit = (A.flash or 0) > 0 and WHITE or CREAM
  local popups = false
  for _, x in ipairs(feats) do popups = popups or x.switches end
  if not popups then Text("Nothing in your settings has changed.", 0, -160, 13, CREAM, "center")
  elseif A.switched then
    Text(on and "You're on the new popups now." or "You're back on your old popups.", 0, -168, 13, lit, "center")
    Text(on and "Your old ones are kept, with all their settings." or "Everything is as it was.", 0, -151, 13, CREAM, "center")
  else
    Text("Nothing in your settings has changed.", 0, -168, 13, CREAM, "center")
    Text(on and "You're on the new popups." or "You're still on your old popups.", 0, -151, 13, CREAM, "center")
  end
  local scene, y = SCENES[f.scene] or {}, 175
  if scene.step then -- the looks, one at a time
    local at = 1
    for i, s in ipairs(ns.POPUP_STYLES) do if s.key == StyleKey() then at = i end end
    Tab({ id = "prev", label = "<", fn = function() scene.step(-1) end }, -140, y, 34, 28)
    Tab({ id = "next", label = ">", fn = function() scene.step(1) end }, 106, y, 34, 28)
    Text(ns.POPUP_STYLES[at].label, 0, y + 14, 14, BRIGHT, "center")
    Text(at .. " of " .. #ns.POPUP_STYLES, 0, y + 29, 11.5, SOFT, "center")
  elseif scene.controls then
    local list, all = scene.controls(), -6
    for _, c in ipairs(list) do c.w = Width(c.label, 13) + 22; all = all + c.w + 6 end
    local x = -all / 2
    for _, c in ipairs(list) do Tab(c, x, y, c.w, 28); x = x + c.w + 6 end
  else Text(f.version ~= n.version and "Came with " .. f.version or "A small preview", 0, y + 19, 12.5, SOFT, "center") end
end
local function List() -- a leather tag for each feature; their height follows how many there are
  local x, w = -BODY / 2 - DOOR + 17, DOOR - 34
  local heads = #entries > 1 and #entries or 0
  local y, room = -TALL / 2 + 24, TALL - 48 - heads * 23
  local h = min(#feats < 4 and 120 or 64, (room - (#feats - 1) * 6) / #feats)
  local i = 0
  for e, n in ipairs(entries) do
    if heads > 0 then Text((e == 1 and "New in " or "You missed ") .. n.version, x + 2, y + 13, 12, e == 1 and GOLD or SOFT); y = y + 23 end
    for _, f in ipairs(n.features) do
      i = i + 1
      local at = i
      local on = A.sel == at
      local o = Ease("f" .. at, Hit("f" .. at, x, y, w, h, function() if A.sel ~= at then Pick(at) end end))
      local k = Ease("on" .. at, on)
      local d = 0.48 + 0.2 * o + 0.4 * k
      Pen.Part("caseTag", 0, 0, w, min(64, h), x, y, w, h, 1, Pen.Mix(BLACK, WHITE, min(1, d)))
      Pen.Nine("btnLine", x, y, w, h, 0.28 + 0.4 * o + 0.5 * k, Pen.Mix(LINE, HOT, k))
      local z = min(h > 80 and 40 or 32, h - 8)
      Pen.Save(); Pen.Move(x + 9 + z / 2, y + h / 2); Pen.Size(z / 32); Pen.Pic("news_" .. f.icon, 0, 0); Pen.Restore()
      local ls = Wrap(f.name, 13, w - z - 24)
      for j = 1, min(2, #ls) do Text(ls[j], x + 17 + z, y + h / 2 + 4.8 + (j - (min(2, #ls) + 1) / 2) * 15.5, 13, on and BRIGHT or CREAM) end
      y = y + h + 6
    end
  end
end
local function Words()
  local x, w, f, y = BODY / 2 + 18, DOOR - 36, Feature(), -TALL / 2 + 62
  local T = Wrap(f.name, 20, w, "M")
  for i, l in ipairs(T) do Text(l, x, y + (i - 1) * 24, 20, C "#fff0cf", "left", "M") end
  y = y + (#T - 1) * 24 + 26
  local B = Wrap(f.text, 14, w)
  for i, l in ipairs(B) do Text(l, x, y + (i - 1) * 19, 14, CREAM) end
  y = y + #B * 19 + 10
  if f.switches then
    Button("try", x, y, w, 34, "Try them", false, TryIt)
    local label, main = UseLabel()
    Button("use", x, y + 41, w, 34, label, main, function() Switch(); A.switched = true end)
    local fl = A.flash or 0
    if fl > 0 then local g = 8 * (1 - fl); Pen.Nine("btnLine", x - g, y + 41 - g, w + g * 2, 34 + g * 2, fl, GOLD) end
  elseif f.scene == "settings" then
    Button("set", x, y, w, 34, "Open the settings", false, function() News.Close(true, function() ns:OpenSettings() end) end)
  end
  local b = TALL / 2 - 98
  local again = "Ctrl-click the minimap button"
  if ns.settings.noMinimap then again = "Type /dl new" end
  Text("See this again:", x, b - 34, 12.5, SOFT)
  Text(again, x, b - 17, Kit.FitPx({ again }, 12.5, w), SOFT)
  Button("rem", x, b, w, 32, "Remind me next time", false, function() News.Close(false) end)
  Button("close", x, b + 39, w, 32, "Close", false, function() News.Close(true) end)
  local cx, cy = BODY / 2 + DOOR - 28, -TALL / 2 + 28
  local col = Pen.Mix(SOFT, WHITE, Ease("x", Hit("x", cx - 13, cy - 13, 26, 26, function() News.Close(true) end)))
  local r, g, bl = col[1], col[2], col[3]
  col = { r, g, bl }
  Pen.Line(cx - 5, cy - 5, cx + 5, cy + 5, 2, col, 1); Pen.Line(cx + 5, cy - 5, cx - 5, cy + 5, 2, col, 1)
end

local function DrawCase()
  local open = A.doorL > 0.01 or A.doorR > 0.01
  local wl, wr = max(0, -cos(A.doorL)) * DOOR, max(0, -cos(A.doorR)) * DOOR
  Pen.Begin(under, 1); Pen.Fade(A.al); Pen.Move(A.x, -A.y); Pen.Size(A.s)
  Shadow(-BODY / 2 - wl, -TALL / 2, BODY + wl + wr, TALL)
  Side(Clamp((A.s / HomeScale() - 0.3) / 0.5))
  if open then
    Pen.Pic("caseBody", -BODY / 2, -TALL / 2)
    Pen.Fit("caseFloor", STAGE.x, STAGE.y, STAGE.w, STAGE.h)
    local s = A.scene
    if s and s.draw and A.ui > 0 then
      Pen.Clip(STAGE.x, STAGE.y, STAGE.w, STAGE.h)
      Pen.Save(); Pen.Move(STAGE.x, STAGE.y); Pen.Fade(A.ui * EaseOut(Seg(A.sceneT, 0, 0.28)))
      s.draw(A.sceneT)
      Pen.Restore(); Pen.ClipEnd()
    end
    local glow = sin(Clamp(A.doorL / pi) * pi) -- light comes out as it opens
    if glow > 0.02 then Pen.Clip(-BODY / 2, -TALL / 2, BODY, TALL); Pen.Glow(0, 10, 330, AMBER, 0.4 * glow); Pen.ClipEnd() end
  end
  Pen.Finish()
  Pen.Begin(over, 1); Pen.Fade(A.al); Pen.Move(A.x, -A.y); Pen.Size(A.s)
  if open then Pen.Fit("fadeD", STAGE.x, STAGE.y, STAGE.w, 26, 0.7, BLACK) end
  Door(-1, A.doorL); Door(1, A.doorR)
  Clasp(A.s, 1 - Seg(max(A.doorL, A.doorR), 0.02, 0.25))
  for side = -1, 1, 2 do
    local a = Clamp(((side < 0 and A.doorL or A.doorR) - 1.2) / 0.5)
    if a > 0 then for y = -150, 150, 150 do Pen.Pic("caseHinge", side * BODY / 2, y, a) end end
  end
  if A.ui > 0 then
    Pen.Save(); Pen.Fade(A.ui); Middle(); List(); Words(); Pen.Restore()
  end
  if A.aside and not A.busy then
    Say("Click to go back", 0, TALL / 2 + 44, 34, CREAM, "center", 0.9)
    Hit("back", -BODY / 2, -TALL / 2, BODY, TALL + 60, function() ns.StopTest(); Open() end)
  end
  Pen.Finish()
end

-- The case as the item of the orange landing
local function DrawLanding(dt)
  local p, k = land.player, land.k
  if not land.t then
    land.wait = land.wait + dt
    local made = p:Prepare()
    if not (made and p:Ready()) and land.wait < 1 then return end
    land.t = 0
    if not ns.settings.noSound then
      PlaySoundFile("Interface\\AddOns\\DopamineLoot\\Landings\\" .. LANDING .. "-1.ogg", ns.settings.soundChannel or "SFX")
    end
  end
  land.t = land.t + dt
  p:Draw(land.t)
  if land.gone then
    land.gone = land.gone + dt
    p:SetFade(max(0, 1 - land.gone / 0.5))
    if land.gone >= 0.5 then land.on = false; p:Clear() end
    return
  end
  local x, y, h, turn, _, _, alpha, glow, r, g, b = p:Item()
  local n = land.t - p:NameTime()
  Pen.Begin(under, 1); Pen.Finish()
  Pen.Begin(over, 1)
  if x then
    local _, _, rest = p:RestItem()
    local s = 150 / TALL * h / rest
    local ground = y - h / 2 + h * 0.118
    land.x, land.y, land.s = land.sx + x, land.sy + ground + TALL * s / 2, s
    Pen.Save(); Pen.Fade(alpha); Pen.Move(land.x, -land.y); Pen.Size(s * (0.9 + 0.1 * cos(turn * 2)), s)
    Side(0)
    Pen.Pic("caseOutL", -DOOR, -TALL / 2); Pen.Pic("caseOutR", 0, -TALL / 2)
    Pen.Rect(-1.2, -TALL / 2, 2.4, TALL, BLACK, 0.5)
    Clasp(s, 1)
    if glow > 0.01 then local c = { r, g, b }; Pen.Glow(0, 0, 330, c, min(0.75, glow)); Pen.Glow(0, 0, 170, WHITE, min(0.4, glow * 0.5)) end
    Pen.Restore()
    if n > 0 then
      Pen.Save(); Pen.Move(land.x, -(land.sy + ground)); Pen.Size(k)
      Kit.Burn(land.parts, n, 0.8, Kit.NAME[5])
      Say("Click to open", 0, 66, 13, CREAM, "center", Seg(n, 1, 1.4))
      Pen.Restore()
      Hit("land", land.x - 90 * k, -land.y - 90 * k, 180 * k, 230 * k, Unpack)
    end
  end
  Pen.Finish()
  if n > 0 and hot ~= "land" then land.idle = land.idle + dt; if land.idle > PATIENCE then PutAway() end end
end

local function Update(_, dt)
  dt = min(dt, 0.1)
  A.dt = dt
  A.flash = max(0, (A.flash or 0) - dt / 0.7)
  if A.mo then
    local m = A.mo
    m.t = m.t + dt
    m.fn(Clamp(m.t / m.dur))
    if m.t >= m.dur then A.mo = nil; m.done() end
    if not win:IsShown() then return end
  end
  -- the cursor in the window's pixels; what lies under it was drawn last time
  local cx, cy = GetCursorPosition()
  local es, W, H = UIParent:GetEffectiveScale(), UIParent:GetWidth(), UIParent:GetHeight()
  cx, cy = cx / es - W / 2, cy / es - H / 2
  local flat = land.on and not land.gone
  if flat then mx, my = cx, -cy else mx, my = (cx - A.x) / A.s, (A.y - cy) / A.s end
  hot = nil
  if not A.busy then for i = #hits, 1, -1 do local z = hits[i]; if mx > z[2] and mx < z[2] + z[4] and my > z[3] and my < z[3] + z[5] then hot = z[1]; break end end end
  wipe(hits)
  if land.on then DrawLanding(dt) end
  if A.vis then
    Pen.Measure(A.s)
    if A.scene then
      A.sceneT = A.sceneT + dt
      -- your own loot takes the popup away from the stage: it comes back when that is over
      if A.scene.popup and not A.busy and not ns.PreviewIn(box) and not ns.NewPopupBusy() then
        A.empty = (A.empty or 0) + dt
        if A.empty > 1.5 then A.empty = 0; A.first = true; News.SetScene(); A.first = false end
      else A.empty = 0 end
    end
    DrawCase()
    local px, py = (STAGE.x + STAGE.w / 2) * A.s, (STAGE.y + STAGE.h / 2) * A.s
    box:ClearAllPoints()
    box:SetPoint("CENTER", win, "CENTER", A.x + px, A.y - py)
    box:SetSize(STAGE.w * A.s, STAGE.h * A.s)
    box:SetAlpha(A.ui)
    if A.aside and not A.busy and A.shown and not ns.NewPopupBusy() then
      A.back = A.back - dt
      if A.back <= 0 then A.shown = false; Open() end
    end
  end
  -- only the case itself takes the mouse
  local c = win.catch
  c:ClearAllPoints()
  if flat then
    if land.x then
      c:SetPoint("CENTER", win, "CENTER", land.x, land.y - 25 * land.k); c:SetSize(180 * land.k, 230 * land.k); c:Show()
    else c:Hide() end
  else
    local w = A.doorL > pi / 2 and BODY + DOOR * 2 or BODY
    c:SetPoint("CENTER", win, "CENTER", A.x, A.y - (A.aside and 30 * A.s or 0)); c:SetSize(w * A.s, (TALL + (A.aside and 60 or 0)) * A.s); c:Show()
  end
end

---------------------------------------------------------------------------
-- When
---------------------------------------------------------------------------
local function Create()
  if win then return end
  win = CreateFrame("Frame", nil, UIParent)
  win:SetSize(2, 2); win:SetPoint("CENTER"); win:SetFrameStrata("DIALOG"); win:SetFrameLevel(10)
  land = { player = nil }
  local spot = CreateFrame("Frame", nil, win)
  spot:SetSize(2, 2)
  land.spot, land.player = spot, ns.CreateLanding(spot)
  under, over = ns.NewPenCanvas(win), ns.NewPenCanvas(win)
  Pen.SetLevel(under, 100); Pen.SetLevel(over, 260)
  land.player:SetLevels(20, 230)
  box = CreateFrame("Frame", nil, win)
  box:SetFrameLevel(120); box:SetClipsChildren(true); box:SetSize(100, 100); box:SetPoint("CENTER")
  local c = CreateFrame("Frame", nil, win)
  c:SetFrameLevel(300); c:EnableMouse(true); c:SetSize(2, 2)
  c:SetScript("OnMouseUp", function()
    if not hot or A.busy then return end
    for i = #hits, 1, -1 do if hits[i][1] == hot then hits[i][6](); return end end
  end)
  win.catch = c
  -- Escape: the game hides every frame it knows by name. This one stands in, so the case can fold up by itself
  local e = CreateFrame("Frame", "DopamineLootNewsEscape", UIParent)
  e:SetSize(1, 1); e:SetPoint("TOPLEFT"); e:Hide()
  e:SetScript("OnHide", function(self)
    if self:IsShown() or not win:IsShown() then return end -- (the whole screen was hidden, or it is closing anyway)
    Escape()
    if A.vis or land.on then self:Show() end
  end)
  if UISpecialFrames then tinsert(UISpecialFrames, "DopamineLootNewsEscape") end
  win.esc = e
  win:Hide()
end
local function Fresh()
  Create()
  if win:IsShown() then HideAll() end
  A.sel, A.q, A.style, A.worse, A.switched, A.shown, A.hv = 1, 5, nil, false, false, false, {}
  wipe(hits); hot = nil
  win:Show()
  driver:SetScript("OnUpdate", Update)
end
-- the first look after an update: it lands where loot lands
function News.Land()
  Fresh()
  local x, y = ns.PopupSpot()
  land.k = ns.PopupUnit()
  land.sx, land.sy = x - UIParent:GetWidth() / 2, y - UIParent:GetHeight() / 2
  land.spot:ClearAllPoints(); land.spot:SetPoint("CENTER", win, "CENTER", land.sx, land.sy)
  land.on, land.gone, land.t, land.wait, land.x, land.idle = true, nil, nil, 0, nil, 0
  land.player:Load(LANDING, land.k); land.player:SetFade(1)
  Pen.Measure(land.k)
  local s = "Dopamine Loot " .. entries[1].version
  local w = Width(s, 26, "M")
  land.parts = { { s = s, x = -w / 2, y = 44, px = 26, w = w } }
  win.esc:Show()
end
-- from the minimap button or /dl new: no landing, that is only for the first look
function News.Reopen()
  if win and win:IsShown() then
    if A.aside and not A.busy then Open() elseif land.on then Unpack() end
    return
  end
  if #entries == 0 then Use(LastWithNews()) end
  if #entries == 0 then return end
  Fresh()
  local x, y = ButtonSpot()
  Open(x, y, 0.05 * HomeScale())
end

local function Calm() -- no fight, dungeon, cinematic, hidden screen or loot on it
  return not InCombatLockdown() and not (IsInInstance and IsInInstance()) and not (InCinematic and InCinematic())
    and not (IsInCinematicScene and IsInCinematicScene()) and UIParent:IsShown() and not ns.NewPopupBusy()
end
local waiting
local function Wait(secs)
  if waiting or not C_Timer then return end
  waiting = true
  C_Timer.After(secs, function()
    waiting = false
    if DopamineLootDB.newsSeen == Newest() or News.later or win and win:IsShown() then return end
    if Calm() then News.Land() else Wait(3) end
  end)
end
News.Soon = Wait

ns.OnInit(function()
  local db = DopamineLootDB
  if ns.firstInstall then db.newsSeen = Newest() end -- (nothing is new to a new player)
  if db.newsSeen ~= Newest() then
    Use(News.Since(ns.WHATS_NEW, db.newsSeen))
    if #entries == 0 then db.newsSeen = Newest() else News.due = true end
  end
  if #entries == 0 then Use(LastWithNews()) end
  local f = CreateFrame("Frame")
  f:RegisterEvent("PLAYER_ENTERING_WORLD"); f:RegisterEvent("PLAYER_REGEN_DISABLED"); f:RegisterEvent("PLAYER_REGEN_ENABLED")
  f:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_REGEN_DISABLED" then -- a fight: out of the way at once, and back when it is over
      News.MakeRoom()
      if win and win:IsShown() then News.again = true; HideAll() end
    elseif event == "PLAYER_REGEN_ENABLED" then
      if News.again then News.again = false; C_Timer.After(1.5, function() if not InCombatLockdown() then News.Reopen() end end) end
    elseif News.due then
      Mark(false); Wait(5)
    end
  end)
end)
