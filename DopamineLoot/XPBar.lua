-- Dopamine Loot: the XP bar module (1.5.0), shared by every XP effect (kills now; quests, rested, level-up later).
-- The game keeps its XP bar (frame, notches, text, rested part, Edit Mode); while an effect plays we own its fill:
-- the game's fill is faded to alpha 0 (never hidden, moved or re-parented) and ours is drawn on the game's StatusBar in
-- the same spot, art and layer, one sublevel up, so the bar's own frame and notches still draw over it (plan.md "XP bar
-- test results", tested 2026-12-04). New XP is held back and let in when an effect lands; then the game's fill returns.
--   XPBar.Geo()                the fill area in UIParent units: { L, B, W, H, T, R, cy, S } (S = mockup px -> ours, H / 12)
--   XPBar.HeadX(), PosX(pos)   where our fill ends now / where a position would be (past this level: the bar's end)
--   XPBar.Real(), Committed(), To(pos), Commit(pos)   positions are level + fraction; To() eases our fill there
--   XPBar.Busy(key, on)        something is about to claim the new XP (a kill line waiting for its group)
--   XPBar.Run(scene)           scene.update(scene, edt, dt, now) every frame until it returns true; edt is slowed
--                              during a hit's freeze (XPBar.Freeze), like the mockups' draw-only hit-stop
--   XPBar.Claim(kind) / Live(token)   one at a time: a new claim eases the old effect out over 0.18 s
--   XPBar.D                    per-frame pooled drawing (redrawn every frame): on top of the bar, or inside it
--   XPBar.SimStart/SimGain/SimEnd     tests: a pretend XP value, through the same path as real gains
local _, ns = ...
local X = {}
ns.XPBar = X

local MEDIA = "Interface\\AddOns\\DopamineLoot\\Media\\"
local EASE = 22   -- the mockup's r6Ease rate for the front
local ROLL_HOLD = 0.4 -- a gain that levels you: the full bar holds this long, then rolls over (placeholder until 1c)

local st = { busy = {}, scenes = {}, hitUntil = 0 }

---------------------------------------------------------------------------
-- The bar
---------------------------------------------------------------------------
-- The XP bar on screen: the bar object and its StatusBar, or nil (max level, or the bar shows reputation instead)
function X.Find()
  local m = StatusTrackingBarManager
  if m and m.barContainers then
    for _, c in ipairs(m.barContainers) do
      local b = c.GetShownBar and c:GetShownBar()
      if b and (b.isExpBar or b.barIndex == 4) and b.StatusBar and b.StatusBar:IsVisible() then return b, b.StatusBar end
    end
    return nil
  end
  if MainMenuExpBar and MainMenuExpBar:IsVisible() then return MainMenuExpBar, MainMenuExpBar end
  return nil
end

local function Their(sb) return sb and sb.GetStatusBarTexture and sb:GetStatusBarTexture() end

-- A frame's rect in UIParent units
local function Rect(f)
  if not f or not f.GetRect then return nil end
  local l, b, w, h = f:GetRect()
  if not l then return nil end
  local s = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
  return l * s, b * s, w * s, h * s
end
X.Rect = Rect

local geo = {}
local function Geo()
  local _, sb = X.Find()
  if not sb then return nil end
  local l, b, w, h = Rect(sb)
  if not l or w < 10 or h < 2 then return nil end
  geo.sb, geo.L, geo.B, geo.W, geo.H = sb, l, b, w, h
  geo.T, geo.R, geo.cy, geo.S = b + h, l + w, b + h / 2, h / 12
  geo.k = sb:GetEffectiveScale() / UIParent:GetEffectiveScale()
  return geo
end
X.Geo = Geo

---------------------------------------------------------------------------
-- XP positions: level + fraction of the level, so a gain that levels you is one continuous move
---------------------------------------------------------------------------
local function ReadGame()
  local lvl, cur, max = UnitLevel("player"), UnitXP("player"), UnitXPMax("player")
  if ns.Secret(cur) or ns.Secret(max) or not max or max <= 0 or not lvl then return nil end
  lvl = math.max(lvl, st.lvl or 0) -- a level-up seen before UnitLevel shows it
  return lvl + math.min(cur / max, 0.99999)
end

function X.Real() return st.real end
function X.Shown() return st.shown end
-- How far the effects have promised to take the fill (a new effect starts from here)
function X.Committed()
  if not st.own then return st.real end
  return math.max(st.committed or st.shown, st.shown)
end
function X.Commit(pos) st.committed = math.max(st.committed or pos, pos) end
-- Ease our fill to pos (never past the real XP; never back)
function X.To(pos) if st.goal then st.goal = math.max(st.goal, pos) end end
function X.Busy(key, on) st.busy[key] = on or nil; if on then X.Wake() end end

local function Frac(p) return p - math.floor(p) end
function X.HeadX()
  local g = Geo()
  if not g then return 0 end
  if not st.own or not st.shown then return g.L end
  return g.L + g.W * Frac(st.shown)
end
-- Where a position sits on the bar as it shows now: past the shown level, the bar's end
function X.PosX(p)
  local g = Geo()
  if not g then return 0 end
  local base = math.floor((st.shown or p) + 1e-9)
  if p >= base + 1 then return g.R end
  return g.L + g.W * math.max(0, p - base)
end

---------------------------------------------------------------------------
-- Our fill (the game's art, sliced to our length)
---------------------------------------------------------------------------
local fill, fill2, fillOn, drv
local infoOf = {} -- (atlas info, once per atlas)
local function Layer(sb, plus)
  local t = Their(sb)
  local layer, sub = "ARTWORK", 0
  if t and t.GetDrawLayer then layer, sub = t:GetDrawLayer() end
  return layer, math.max(-8, math.min(7, (sub or 0) + plus))
end
X.Layer = Layer

-- The fill's texture coordinates for 0..f of the bar, taken from the game's own fill: its coordinates map 0..its
-- length, so ours are the same art at the same scale (in game 2026-12-07 a slice by the atlas info looked brighter and
-- glossier than the game's: a different part of the art). The atlas info is the fallback when the game's fill is empty.
local tcs = {}
local function FillTC(tex, sb, f)
  local t = Their(sb)
  local tw, w = t:GetWidth() or 0, sb:GetWidth() or 0
  if tw >= 1 and w > 0 then
    local ulx, uly, llx, lly, urx = t:GetTexCoord()
    local r = math.min(1, tw / w) -- the game's fill as a fraction of the bar
    local u1 = ulx + (urx - ulx) * f / r
    tcs.mode, tcs.ulx, tcs.urx, tcs.uly, tcs.lly, tcs.r = "game", ulx, urx, uly, lly, r
    tex:SetTexCoord(ulx, u1, uly, lly)
    return
  end
  local a = t:GetAtlas()
  local info = a and C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(a)
  local L, R, Tp, B = 0, 1, 0, 1
  if info then L, R, Tp, B = info.leftTexCoord, info.rightTexCoord, info.topTexCoord, info.bottomTexCoord end
  tcs.mode, tcs.atlas = "atlas", a
  tex:SetTexCoord(L, L + (R - L) * f, Tp, B)
end

-- What the game's fill and ours are (saved once per take-over, for reading after a /reload if they still differ)
local function SaveDiag(sb)
  local t = Their(sb)
  if not t or not DopamineLootDB then return end
  local a = t:GetAtlas()
  local info = a and C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(a)
  local tc = { t:GetTexCoord() }
  local l1, s1 = t:GetDrawLayer()
  local d = {
    when = date("%Y-%m-%d %H:%M"), atlas = tostring(a), file = tostring(t:GetTexture()), blend = t:GetBlendMode(),
    layer = tostring(l1) .. " " .. tostring(s1), size = string.format("%.1fx%.1f of %.1f", t:GetWidth() or 0, t:GetHeight() or 0, sb:GetWidth() or 0),
    tc = table.concat({ tc[1], tc[2], tc[3], tc[4], tc[5], tc[6], tc[7], tc[8] }, " "), vertex = table.concat({ t:GetVertexColor() }, " "),
    info = info and string.format("%.4f %.4f %.4f %.4f tiles %s/%s", info.leftTexCoord, info.rightTexCoord, info.topTexCoord, info.bottomTexCoord, tostring(info.tilesHorizontally), tostring(info.tilesVertically)) or "none",
    ours = tcs.mode, desat = t.IsDesaturated and tostring(t:IsDesaturated()) or "?",
    hTile = t.GetHorizTile and tostring(t:GetHorizTile()) or "?", mask = t.GetNumMaskTextures and t:GetNumMaskTextures() or "?",
  }
  local regions = {}
  for _, r in ipairs({ sb:GetRegions() }) do
    if r.GetAtlas then
      local lr, sr = r:GetDrawLayer()
      regions[#regions + 1] = string.format("%s %s %s a%.2f %s", tostring(r:GetAtlas() or r:GetTexture()), tostring(lr), tostring(sr), r:GetAlpha(), r:IsShown() and "shown" or "hidden")
    end
  end
  d.regions = regions
  -- layering: our effects frame vs the action bars (the user asked whether bars cover some effects)
  local function SL(f) return f and f.GetFrameStrata and (f:GetFrameStrata() .. " " .. f:GetFrameLevel()) or "none" end
  d.strata = { ours = SL(fx), xpBar = SL(sb), actionBar = SL(MainActionBar or MainMenuBar),
    bar2 = SL(MultiBarBottomLeft), bar3 = SL(MultiBarBottomRight), button1 = SL(ActionButton1) }
  DopamineLootDB.xpFillDiag = d
end

local function DrawFill(sb, f)
  local their = Their(sb)
  if not their then return end
  if not fill or fill:GetParent() ~= sb then
    if fill then fill:Hide() end
    fill = sb:CreateTexture(nil, "ARTWORK")
    fill.atlas = nil
  end
  fill:SetDrawLayer(Layer(sb, 1))
  if fillOn and fillOn ~= their then fillOn:SetAlpha(1) end -- the bar changed under us: the old fill comes back
  if fillOn ~= their then SaveDiag(sb) end -- (before we hide it: its own alpha and state)
  their:SetAlpha(0)
  fillOn = their
  fill:SetBlendMode(their:GetBlendMode() or "BLEND")
  local look = st.wipe and st.wipe.base or st.look
  local a = (look and X.LookAtlas(look)) or their:GetAtlas()
  if a then if a ~= fill.atlas then fill.atlas = a; fill:SetAtlas(a) end
  else fill.atlas = nil; fill:SetTexture(their:GetTexture()) end
  local r, g, b = their:GetVertexColor() -- the color only: its alpha is the 0 we hide it with
  fill:SetVertexColor(r, g, b, 1)
  if f <= 0.0005 then fill:Hide(); if fill2 then fill2:Hide() end return end
  fill:ClearAllPoints()
  fill:SetPoint("TOPLEFT", sb, "TOPLEFT", 0, 0)
  fill:SetPoint("BOTTOMRIGHT", sb, "BOTTOMLEFT", sb:GetWidth() * math.min(1, f), 0)
  FillTC(fill, sb, math.min(1, f))
  fill:Show()
  -- a wipe (the bar turning blue): the other look's art over 0..w of the fill (a slice of the art by its atlas info)
  local w = st.wipe
  local oa = w and X.LookAtlas(w.over)
  if not oa or w.f <= 0.0005 then if fill2 then fill2:Hide() end return end
  if not fill2 or fill2:GetParent() ~= sb then
    if fill2 then fill2:Hide() end
    fill2 = sb:CreateTexture(nil, "ARTWORK")
    fill2.atlas = nil
  end
  local sl, ss = Layer(sb, 1)
  fill2:SetDrawLayer(sl, math.min(7, ss + 1))
  fill2:SetBlendMode(fill:GetBlendMode())
  if fill2.atlas ~= oa then fill2.atlas = oa; fill2:SetAtlas(oa) end
  fill2:SetVertexColor(r, g, b, 1)
  local u = math.min(f, w.f, 1)
  local info = infoOf[oa]
  if info == nil then info = C_Texture.GetAtlasInfo(oa) or false; infoOf[oa] = info end
  fill2:ClearAllPoints()
  fill2:SetPoint("TOPLEFT", sb, "TOPLEFT", 0, 0)
  fill2:SetPoint("BOTTOMRIGHT", sb, "BOTTOMLEFT", sb:GetWidth() * u, 0)
  if info then
    fill2:SetTexCoord(info.leftTexCoord, info.leftTexCoord + (info.rightTexCoord - info.leftTexCoord) * u, info.topTexCoord, info.bottomTexCoord)
  end
  fill2:Show()
end

local function Release()
  st.own, st.shown, st.goal, st.committed, st.holdUntil, st.back, st.look, st.wipe = false, nil, nil, nil, nil, nil, nil, nil
  if st.lvCtl then st.lvCtl.release = true end
  st.lvCtl, st.roll = nil, nil
  if fillOn then fillOn:SetAlpha(1); fillOn = nil end
  if fill then fill:Hide() end
  if fill2 then fill2:Hide() end
end

-- Start owning the fill, showing pos (the XP before the new gain)
local function Own(pos)
  if not st.own then st.own, st.shown, st.goal, st.committed = true, pos, pos, pos end
  X.Wake()
end

---------------------------------------------------------------------------
-- Per-frame drawing: pooled textures and lines, redrawn each frame (unused ones hidden at the frame's end).
-- "top": over the bar and the screen around it (a frame of our own); "bar": inside the bar, on the game's StatusBar
-- under its frame. Coordinates are UIParent units, y up. Gradients use one reused pair of colors (no garbage).
---------------------------------------------------------------------------
local D = { mode = "BLEND" } -- mode: the blend of what is drawn next ("ADD" for the light kit's additive light)
X.D = D
local fx
local pools = {} -- every pool (Pool below), for Begin/End
local C0, C1 = CreateColor(1, 1, 1, 1), CreateColor(1, 1, 1, 1)

local function FxFrame()
  if not fx then
    fx = CreateFrame("Frame", nil, UIParent)
    fx:SetAllPoints(UIParent)
    fx:SetFrameStrata("HIGH")
  end
  return fx
end

-- One pool per kind, file, blend and sublevel: a slot keeps its texture and state from frame to frame (one shared pool
-- had slots swapping files every frame when many effects drew at once: hundreds of SetTexture calls a frame, a stutter)
local keyed = { top = {}, bar = {}, line = {} }
local barOwner
local function Pool(kind, file, sub)
  local byFile = keyed[kind]
  local fk = file or false
  local m = byFile[fk]
  if not m then m = {}; byFile[fk] = m end
  local sk = D.mode == "ADD" and -(sub or 0) - 100 or (sub or 0)
  local p = m[sk]
  if not p then p = { n = 0 }; m[sk] = p; pools[#pools + 1] = p end
  return p
end

-- The bar's rounded shape: the game keeps a mask on its StatusBar (UI-HUD-ExperienceBar-Fill-MASK, for its own gain
-- animations); our in-bar light takes it so it rounds off with the bar (the user, 2026-12-16: the glow looked boxy). Only
-- when the mask spans the whole bar (a mask the size of the game's fill would cut our light off past it).
local maskOf = {}
local function BarMask(sb, t)
  local m = maskOf[sb]
  if m == nil then
    m = false
    for _, r in ipairs({ sb:GetRegions() }) do
      if r.IsObjectType and r:IsObjectType("MaskTexture") and (r:GetWidth() or 0) >= 0.9 * (sb:GetWidth() or 1) then m = r break end
    end
    maskOf[sb] = m
    if DopamineLootDB and DopamineLootDB.xpFillDiag then DopamineLootDB.xpFillDiag.barMask = m and string.format("%.0fx%.0f of %.0fx%.0f", m:GetWidth(), m:GetHeight(), sb:GetWidth(), sb:GetHeight()) or "none whole-bar" end
  end
  if m and t.AddMaskTexture then t:AddMaskTexture(m) end
end
local function Get(kind, file, sub)
  if kind == "bar" and barOwner ~= geo.sb then -- the bar's StatusBar changed: its old textures go
    for _, m in pairs(keyed.bar) do for _, p in pairs(m) do
      for i = 1, #p do p[i]:Hide() end
      for i = #p, 1, -1 do p[i] = nil end
      p.n = 0
    end end
    barOwner = geo.sb
  end
  local p = Pool(kind, file, sub)
  p.n = p.n + 1
  local t = p[p.n]
  if not t then
    if kind == "line" then t = FxFrame():CreateLine(nil, "OVERLAY")
    elseif kind == "bar" then t = geo.sb:CreateTexture(nil, "ARTWORK"); BarMask(geo.sb, t)
    else t = FxFrame():CreateTexture(nil, "OVERLAY") end
    p[p.n] = t
  end
  local key = file or false -- (a new slot's nil must not pass for "plain" already set)
  if t.file ~= key then
    t.file = key
    if file then t:SetTexture(MEDIA .. file) else t:SetColorTexture(1, 1, 1, 1) end
  end
  if kind == "bar" then
    local layer, s = Layer(geo.sb, sub or 2)
    if t.layer ~= layer or t.sub ~= s then t.layer, t.sub = layer, s; t:SetDrawLayer(layer, s) end
  elseif t.sub ~= (sub or 0) then t.sub = sub or 0; t:SetDrawLayer("OVERLAY", t.sub) end
  if not t.tc then t.tc = true; t:SetTexCoord(0, 1, 0, 1) end
  if kind ~= "line" then
    if t.blend ~= D.mode then t.blend = D.mode; t:SetBlendMode(D.mode) end
    if t.rot then t.rot = nil; t:SetRotation(0) end
  elseif t.blend ~= D.mode then t.blend = D.mode; t:SetBlendMode(D.mode) end
  t:Show()
  return t
end

-- Put a texture's rect (UIParent units) on screen; "bar" textures are anchored to the StatusBar in its own scale
local function Place(kind, t, x0, y0, x1, y1)
  t:ClearAllPoints()
  if kind == "bar" then
    local k = geo.k
    t:SetPoint("BOTTOMLEFT", geo.sb, "BOTTOMLEFT", (x0 - geo.L) / k, (y0 - geo.B) / k)
    t:SetSize(math.max(0.01, (x1 - x0) / k), math.max(0.01, (y1 - y0) / k))
  else
    t:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x0, y0)
    t:SetSize(math.max(0.01, x1 - x0), math.max(0.01, y1 - y0))
  end
end

function D.Begin() D.mode = "BLEND"; for _, p in pairs(pools) do p.n = 0 end end
function D.End()
  for _, p in pairs(pools) do for i = p.n + 1, #p do if p[i]:IsShown() then p[i]:Hide() end end end
end

-- A solid rect
function D.Rect(kind, x0, y0, x1, y1, r, g, b, a, sub)
  if a <= 0.004 or x1 <= x0 or y1 <= y0 then return end
  local t = Get(kind, nil, sub)
  t:SetVertexColor(r, g, b, a)
  Place(kind, t, x0, y0, x1, y1)
end

-- A piecewise linear gradient along x (stops: { u, r, g, b, a, u, r, g, b, a, ... } with u 0..1 over x0..x1), clipped
-- to cx0..cx1, every alpha times am; one texture per stretch between two stops
local function Lerp(a, b, u) return a + (b - a) * u end
function D.HGrad(kind, x0, x1, y0, y1, stops, cx0, cx1, am, sub)
  if (am or 1) <= 0.004 or x1 <= x0 or y1 <= y0 then return end
  am = am or 1
  for i = 1, #stops - 5, 5 do
    local u0, u1 = stops[i], stops[i + 5]
    local xa, xb = x0 + (x1 - x0) * u0, x0 + (x1 - x0) * u1
    local ca, cb = math.max(xa, cx0 or xa), math.min(xb, cx1 or xb)
    if cb - ca > 0.05 and (stops[i + 4] > 0 or stops[i + 9] > 0) then
      local va, vb = (ca - xa) / (xb - xa), (cb - xa) / (xb - xa)
      C0:SetRGBA(Lerp(stops[i + 1], stops[i + 6], va) / 255, Lerp(stops[i + 2], stops[i + 7], va) / 255, Lerp(stops[i + 3], stops[i + 8], va) / 255, Lerp(stops[i + 4], stops[i + 9], va) * am)
      C1:SetRGBA(Lerp(stops[i + 1], stops[i + 6], vb) / 255, Lerp(stops[i + 2], stops[i + 7], vb) / 255, Lerp(stops[i + 3], stops[i + 8], vb) / 255, Lerp(stops[i + 4], stops[i + 9], vb) * am)
      local t = Get(kind, nil, sub)
      t:SetVertexColor(1, 1, 1, 1)
      t:SetGradient("HORIZONTAL", C0, C1)
      Place(kind, t, ca, y0, cb, y1)
    end
  end
end

-- The same along y (u 0 at y0, the bottom)
function D.VGrad(kind, y0, y1, x0, x1, stops, am, sub)
  if (am or 1) <= 0.004 or x1 <= x0 or y1 <= y0 then return end
  am = am or 1
  for i = 1, #stops - 5, 5 do
    local ya, yb = y0 + (y1 - y0) * stops[i], y0 + (y1 - y0) * stops[i + 5]
    if yb - ya > 0.05 and (stops[i + 4] > 0 or stops[i + 9] > 0) then
      C0:SetRGBA(stops[i + 1] / 255, stops[i + 2] / 255, stops[i + 3] / 255, stops[i + 4] * am)
      C1:SetRGBA(stops[i + 6] / 255, stops[i + 7] / 255, stops[i + 8] / 255, stops[i + 9] * am)
      local t = Get(kind, nil, sub)
      t:SetVertexColor(1, 1, 1, 1)
      t:SetGradient("VERTICAL", C0, C1)
      Place(kind, t, x0, ya, x1, yb)
    end
  end
end

-- A texture centred on x, y (w x h), cropped to the clip rect cx0, cy0, cx1, cy1 if given (texcoords follow the crop)
-- The same, turned by rot (radians; square art only, no crop)
function D.TexRot(kind, file, x, y, s, rot, r, g, b, a, sub)
  if a <= 0.004 or s <= 0 then return end
  local t = Get(kind, file, sub)
  t:SetVertexColor(r, g, b, a)
  Place(kind, t, x - s / 2, y - s / 2, x + s / 2, y + s / 2)
  if rot ~= 0 then t:SetRotation(rot); t.rot = true end
end

function D.Tex(kind, file, x, y, w, h, r, g, b, a, sub, cx0, cy0, cx1, cy1)
  if a <= 0.004 or w <= 0 or h <= 0 then return end
  local x0, x1, y0, y1 = x - w / 2, x + w / 2, y - h / 2, y + h / 2
  local u0, u1, v0, v1 = 0, 1, 0, 1
  if cx0 then
    local a0, a1, b0, b1 = math.max(x0, cx0), math.min(x1, cx1), math.max(y0, cy0), math.min(y1, cy1)
    if a1 <= a0 or b1 <= b0 then return end
    u0, u1 = (a0 - x0) / w, (a1 - x0) / w
    v0, v1 = (y1 - b1) / h, (y1 - b0) / h -- texcoord v runs top to bottom
    x0, x1, y0, y1 = a0, a1, b0, b1
  end
  local t = Get(kind, file, sub)
  t:SetVertexColor(r, g, b, a)
  if u0 ~= 0 or u1 ~= 1 or v0 ~= 0 or v1 ~= 1 then t:SetTexCoord(u0, u1, v0, v1); t.tc = nil end
  Place(kind, t, x0, y0, x1, y1)
end

---------------------------------------------------------------------------
-- Colors: the effects' light takes the fill's color, rested blue (the mockups') or the normal purple (the user,
-- 2026-12-08: "when not rested it still has blue effects"), picked from the art the game's fill shows. Gold rims and
-- white flashes are the same in both. Colors 0-255; stop tables for D.HGrad/VGrad built once per palette.
---------------------------------------------------------------------------
local function Stops(...) return { ... } end
local function Pal(p)
  local c, e, f, d, s1, s2 = p.core, p.edge, p.flare, p.dim, p.surge1, p.surge2
  p.SURGE = Stops(0, s1[1], s1[2], s1[3], 0, 0.3, s1[1], s1[2], s1[3], 0.5, 0.6, s2[1], s2[2], s2[3], 0.55, 1, s2[1], s2[2], s2[3], 0)
  p.DIM = Stops(0, d[1], d[2], d[3], 0, 0.7, d[1], d[2], d[3], 0.45, 1, d[1], d[2], d[3], 0)
  p.FLAREBACK = Stops(0, c[1], c[2], c[3], 0, 0.8, f[1], f[2], f[3], 0.6, 1, f[1], f[2], f[3], 0)
  p.ARM_IN = Stops(0, e[1], e[2], e[3], 0, 1, 255, 255, 255, 1)   -- faint at u 0, white at the star's centre (u 1)
  p.ARM_OUT = Stops(0, 255, 255, 255, 1, 1, e[1], e[2], e[3], 0)
  for _, k in ipairs({ "core", "spark", "mote" }) do p[k .. "N"] = { p[k][1] / 255, p[k][2] / 255, p[k][3] / 255 } end
  return p
end
local PALS = {
  rested = Pal({ core = { 235, 242, 255 }, spark = { 219, 230, 255 }, edge = { 225, 236, 255 }, mote = { 240, 246, 255 },
    flare = { 245, 249, 255 }, dim = { 8, 12, 36 }, surge1 = { 150, 185, 255 }, surge2 = { 120, 160, 255 } }),
  normal = Pal({ core = { 243, 234, 255 }, spark = { 233, 216, 255 }, edge = { 236, 224, 255 }, mote = { 247, 240, 255 },
    flare = { 250, 245, 255 }, dim = { 22, 8, 36 }, surge1 = { 196, 150, 255 }, surge2 = { 168, 108, 240 } }),
}
X.PALS = PALS
-- The palette for the fill as it shows now
function X.Pal()
  if st.look then return PALS[st.look] end
  local t = geo.sb and Their(geo.sb)
  local a = t and t:GetAtlas()
  if a then return a:lower():find("rested") and PALS.rested or PALS.normal end
  return (GetRestState and GetRestState() == 1) and PALS.rested or PALS.normal
end

-- Tests can show the other look (the XP bar page's "Test colors"): the fill art for rested or not, if the game has it
-- (Forever's rested fill is UI-HUD-ExperienceBar-Fill-Rested; the plain one's name is guessed from it and checked)
local LOOK_ATLAS = {
  rested = { "UI-HUD-ExperienceBar-Fill-Rested" },
  normal = { "UI-HUD-ExperienceBar-Fill-Experience", "UI-HUD-ExperienceBar-Fill-XP", "UI-HUD-ExperienceBar-Fill" },
}
local lookFound = {}
function X.LookAtlas(look)
  if lookFound[look] == nil then
    lookFound[look] = false
    for _, n in ipairs(LOOK_ATLAS[look] or {}) do
      if C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(n) then lookFound[look] = n; break end
    end
  end
  return lookFound[look] or nil
end

-- A soft round light (the mockups' glowHalo: a light core fading out), radius r, in the palette's light
function D.Glow(kind, x, y, r, a, sub, cx0, cy0, cx1, cy1)
  local c = X.Pal().coreN
  D.Tex(kind, "Glow", x, y, r * 2, r * 2, c[1], c[2], c[3], math.min(1, a / 0.9), sub, cx0, cy0, cx1, cy1)
end
-- A round dot of radius r
function D.Dot(kind, x, y, r, cr, cg, cb, a, sub, cx0, cy0, cx1, cy1)
  D.Tex(kind, "Circle", x, y, r * 2, r * 2, cr, cg, cb, a, sub, cx0, cy0, cx1, cy1)
end

-- A line on top (thickness w); file = a texture laid along it (u from start to end), nil for a plain one
function D.Line(x0, y0, x1, y1, w, r, g, b, a, file, sub)
  if a <= 0.004 or (math.abs(x1 - x0) < 0.05 and math.abs(y1 - y0) < 0.05) then return end
  local l = Get("line", file, sub)
  l:SetVertexColor(r, g, b, a)
  l:SetThickness(w)
  l:SetStartPoint("BOTTOMLEFT", UIParent, x0, y0)
  l:SetEndPoint("BOTTOMLEFT", UIParent, x1, y1)
end

---------------------------------------------------------------------------
-- One at a time: claims, and the freeze
---------------------------------------------------------------------------
local function Sstep(a, b, x) local t = math.max(0, math.min(1, (x - a) / (b - a))); return t * t * (3 - 2 * t) end
X.Sstep = Sstep
local claims = {}
function X.Claim(kind)
  local old = claims[kind]
  if old then old.sup = GetTime() end
  local tok = {}
  claims[kind] = tok
  return tok
end
function X.Live(tok) if not tok or not tok.sup then return 1 end return 1 - Sstep(0, 0.18, GetTime() - tok.sup) end
function X.Freeze(dur) st.hitUntil = GetTime() + dur end

---------------------------------------------------------------------------
-- Sparks: thrown from a hit, falling under gravity, fading over their life (the mockups' spawn/stepP dots with a
-- soft glow); real time, so they keep flying through a freeze
---------------------------------------------------------------------------
local sparks, spare = {}, {}
local WHITE = { 1, 1, 1 }
-- x, y, vx, vy (UI units per second, y up), gravity, life (s), radius, white (else pale blue)
function X.Spark(x, y, vx, vy, grav, life, size, white)
  local p = table.remove(spare) or {}
  p.x, p.y, p.vx, p.vy, p.g, p.age, p.life, p.size, p.white = x, y, vx, vy, grav, 0, life, size, white
  sparks[#sparks + 1] = p
  X.Wake()
end
function X.SparksAlive() return #sparks > 0 end
function X.DrawSparks(dt, g)
  for i = #sparks, 1, -1 do
    local p = sparks[i]
    p.age = p.age + dt
    if p.age >= p.life then
      table.remove(sparks, i); spare[#spare + 1] = p
    else
      p.vy = p.vy - p.g * dt; p.x = p.x + p.vx * dt; p.y = p.y + p.vy * dt
      local a = 1 - p.age / p.life
      local c = p.white and WHITE or X.Pal().sparkN
      D.Glow("top", p.x, p.y, p.size + 5 * g.S, 0.45 * a, 4)
      D.Dot("top", p.x, p.y, p.size, c[1], c[2], c[3], a, 5)
    end
  end
end

---------------------------------------------------------------------------
-- The driver: ease the front, run the scenes, draw our fill; hand the fill back when all is quiet
---------------------------------------------------------------------------
local function Step(edt, now)
  if st.holdUntil then
    local c = st.lvCtl -- a level-up finale holds the full bar until it lets go (holdUntil: a safety limit)
    if now < st.holdUntil and not (c and c.release) then return end
    st.holdUntil, st.lvCtl = nil, nil
    st.shown = st.wrapTo
    if c then st.roll = { from = st.wrapTo, t = 0 } end -- (the new level eases in over 0.5 s, as on the page)
  end
  if st.roll then
    local r = st.roll
    r.t = r.t + edt
    local g = math.min(st.goal, st.real or st.goal, math.floor(r.from + 1e-9) + 1 - 1e-7)
    local u = math.min(1, r.t / 0.5)
    st.shown = math.max(r.from, r.from + (g - r.from) * (1 - (1 - u) ^ 3))
    if u >= 1 then st.roll = nil end
    return
  end
  if st.back then -- after a test: slide back down to the real XP (a level the test crossed: from the bar's start)
    if math.floor(st.shown + 1e-9) > math.floor(st.real) then st.shown = math.floor(st.real) + 0.99999 end
    st.shown = st.shown + (st.real - st.shown) * (1 - math.exp(-edt * 8))
    if st.shown - st.real < 0.0003 then st.shown, st.back = st.real, nil end
    return
  end
  if st.real and st.real < st.shown - 1e-4 then st.shown, st.goal = st.real, st.real return end -- the real XP is below ours
  local g = math.min(st.goal, st.real or st.goal)
  local nextInt = math.floor(st.shown + 1e-9) + 1
  local tgt = g >= nextInt and nextInt or g
  if tgt <= st.shown then return end
  st.shown = st.shown + (tgt - st.shown) * (1 - math.exp(-edt * EASE))
  if tgt == nextInt and nextInt - st.shown < 0.0015 then
    st.shown, st.holdUntil, st.wrapTo = nextInt - 1e-7, now + ROLL_HOLD, nextInt -- full: hold, then roll over
    local c -- (a finale: { empty, release } it sets as it plays)
    if X.onLevelEnd then
      local ok, r = pcall(X.onLevelEnd, nextInt)
      if ok then c = r else geterrorhandler()(r) end
    end
    if c then st.lvCtl, st.holdUntil = c, now + 12 end
  elseif tgt - st.shown < 0.0001 then st.shown = tgt end
end

local function ExtrasAlive() for _, e in ipairs(X.extras or {}) do if e.alive() then return true end end return false end
-- quiet: nothing but ambient scenes (the resting glow, minutes long: it never holds the fill)
local function Quiet()
  if next(st.busy) then return false end
  for _, sc in ipairs(st.scenes) do if not sc.ambient then return false end end
  return true
end
local function Ambient() return #st.scenes > 0 end

local function Tick(_, dt)
  local now = GetTime()
  local g = Geo()
  if not g then -- the bar went away (max level, Edit Mode swap, the bar now shows reputation): drop everything
    for i = #st.scenes, 1, -1 do local sc = st.scenes[i]; st.scenes[i] = nil; if sc.onEnd then pcall(sc.onEnd, sc) end end
    for _, e in ipairs(X.extras or {}) do e.stop() end
    if st.sim then st.sim, st.simEnd = nil, nil; st.real = ReadGame() end -- a test can't finish without the bar
    D.Begin(); D.End(); Release()
    if not next(st.busy) then drv:Hide() end
    return
  end
  local edt = now < st.hitUntil and dt * 0.06 or dt
  if st.own then
    if Quiet() then st.goal = math.max(st.goal, st.real or st.goal); st.committed = st.goal end
    Step(edt, now)
  end
  D.Begin()
  for i = #st.scenes, 1, -1 do
    local sc = st.scenes[i]
    local ok, done = pcall(sc.update, sc, edt, dt, now)
    D.mode = "BLEND"
    if not ok then geterrorhandler()(done) end
    if not ok or done then table.remove(st.scenes, i); if sc.onEnd then pcall(sc.onEnd, sc) end end
  end
  X.DrawSparks(dt, g)
  for _, e in ipairs(X.extras or {}) do local ok, err = pcall(e.draw, dt, g); if not ok then geterrorhandler()(err) end end
  D.End()
  if st.own then DrawFill(g.sb, st.holdUntil and ((st.lvCtl and st.lvCtl.empty) and 0 or 1) or Frac(st.shown)) end
  -- all quiet: the fill has caught up, nothing is waiting or flying
  -- (a test keeps the fill until it ends: between its pretend kills it looks quiet, and handing back dropped its look)
  if Quiet() and not st.holdUntil and not st.roll and not st.back and not X.SparksAlive() and not ExtrasAlive() and (not st.sim or st.simEnd) then
    if st.simEnd then -- a test is over: our fill eases back to the real XP (the pretend XP was never gained)
      st.sim, st.simEnd = nil, nil
      if X.onSimOver then X.onSimOver() end -- (the game's parts a test hid come back)
      st.real = ReadGame()
      if not st.real then Release(); if not Ambient() then drv:Hide() end return end
      if st.real < st.shown then st.back = true end
      st.goal, st.committed = st.real, st.real
      return
    end
    if not st.own or not st.real or st.shown >= st.real - 0.0001 then
      if st.own then Release() end
      if not Ambient() then drv:Hide() end
    end
  end
end

function X.Wake()
  if not drv then drv = CreateFrame("Frame"); drv:Hide(); drv:SetScript("OnUpdate", Tick) end
  drv:Show()
end

function X.Run(scene)
  st.scenes[#st.scenes + 1] = scene
  X.Wake()
end

-- Turned off (or a test cut short): everything stops and the game's fill is back at once
function X.Stop()
  for i = #st.scenes, 1, -1 do local sc = st.scenes[i]; st.scenes[i] = nil; if sc.onEnd then pcall(sc.onEnd, sc) end end
  for k in pairs(st.busy) do st.busy[k] = nil end
  if X.onStop then X.onStop() end -- (the kill grouping drops its waiting group with the busy flag)
  st.sim, st.simEnd = nil, nil
  for i = #sparks, 1, -1 do spare[#spare + 1] = sparks[i]; sparks[i] = nil end
  for _, e in ipairs(X.extras or {}) do e.stop() end
  D.Begin(); D.End()
  Release()
  st.real = ReadGame()
  if drv then drv:Hide() end
end

---------------------------------------------------------------------------
-- XP changes (real, or a test's pretend value)
---------------------------------------------------------------------------
local fresh = 0
local function Gain(new)
  local old = st.real
  -- the XP came before the level: most of a level gone at once is a level-up (a small drop is the level's max
  -- changing between two reads; Step and the hand-back cope with a real value below ours)
  if old and math.floor(new) == math.floor(old) and old - new > 0.5 then new = new + 1; st.lvl = math.floor(new) end
  st.real = new
  if not old or new <= old + 1e-9 then return end
  if not X.Find() then return end
  if not st.own then Own(old) end
  -- held a moment: a kill line or a quest event may come just after its XP; unclaimed (a quest, exploring), the driver lets it in plainly
  fresh = fresh + 1
  local my = fresh
  X.Busy("fresh", true)
  C_Timer.After(0.3, function() if my == fresh then X.Busy("fresh", false) end end)
end

function X.OnXP()
  if st.sim then return end
  if not X.enabled or not X.enabled() then st.real = ReadGame(); return end
  local new = ReadGame()
  if new then Gain(new) else st.real = nil end
end
function X.Resync() if not st.sim then st.lvl = nil; st.real = ReadGame() end end
function X.LevelUp(level) if type(level) == "number" and not ns.Secret(level) then st.lvl = math.max(st.lvl or 0, level) end end

-- Tests: start from pos (default: the XP as it is), then add fractions of a level; SimEnd puts the real XP back once
-- everything has landed
function X.SimStart(pos, look)
  if not X.Find() then return false end
  X.Stop()
  local real = ReadGame()
  if not real then return false end
  st.sim = pos or real
  st.look = (look == "rested" or look == "normal") and look or nil
  st.real = st.sim
  Own(st.sim)
  return true
end
function X.SimGain(add) if st.sim then st.sim = st.sim + add; Gain(st.sim) end end
function X.SimEnd() if st.sim then st.simEnd = true; X.Wake() end end
function X.InSim() return st.sim ~= nil end
-- A test's look changes (its pretend rested runs out or comes): "rested", "normal" or nil (the bar as it is)
function X.SetLook(look) if st.sim then st.look = look end end
-- Hold our fill with no gain (an effect that changes the fill's look; key as for Busy), and the wipe over it:
-- { base = the look under it, over = the look laid over 0..f of the fill, f } or nil
function X.Hold(key, on)
  if on and not st.own then
    local r = st.real or ReadGame()
    if not r or not X.Find() then return false end
    st.real = r
    Own(r)
  end
  X.Busy(key, on)
  return true
end
function X.Wipe(w) st.wipe = w end
