-- Dopamine Loot: the level-up (1.6.0), the locked 2b moment (docs/mockups/levelup-2b-stats-final.html, A; recipes in
-- docs/leveling.md "2b bars LOCKED", "2b STAT SHEET LOCKED", the build notes in "2b build (1.6.0)"). On the game's
-- player frame: the Overcharge charge-up (the frame's edge and bars brighten, sparks, the level number swells) blows at
-- 0.5 s; 40 gold coins strike the bars' edges one after another, three shockwave pumps, an ember finish; a stat sheet
-- grows down under the bars (health/mana gauges, the stats counting point by point, the gains slamming in, lit hairlines
-- on the biggest gain, the talent point stamped in, a shine) and tucks back at 5.2 s.
-- Drawing: our own frames over the player frame (never Blizzard's: we only read their rects; the level number is faded
-- and our copy drawn over it). Two spaces, both turned into UIParent units (y up) at draw time:
--   the page's space (px, y down): the bars' effects, anchored so the real health bar's top-left is the page's (110, 58)
--   and its width the page's 168 px (S = UI units per page px);
--   the sheet's space (px from the sheet's top-left, y down), at the player frame's own scale (k).
local _, ns = ...
local PlaySoundFile = ns.PlayFile
local UIParent = ns.Stage("level") -- (the whole screen, or a preview box: Core.lua)
local L = {}
ns.LevelUp = L

local MEDIA = "Interface\\AddOns\\DopamineLoot\\Media\\"
local FONT = "Fonts\\FRIZQT__.TTF"
local exp, sin, cos, sqrt, abs, min, max, floor, pi = math.exp, math.sin, math.cos, math.sqrt, math.abs, math.min, math.max, math.floor, math.pi

local function clamp(v, a, b) a = a or 0; b = b or 1; return v < a and a or (v > b and b or v) end
local function rnd(a, b) return a + math.random() * (b - a) end
local function eOut(t) return 1 - (1 - t) ^ 3 end
local function eIn(t) return t * t * t end
local function eInOut(t) return t < 0.5 and 4 * t * t * t or 1 - (-2 * t + 2) ^ 3 / 2 end
local function eBack(t) return 1 + 2.7 * (t - 1) ^ 3 + 1.7 * (t - 1) ^ 2 end

-- The page's clock (seconds from the ding). The bars keep the page's clock whatever the gains (the page: 11 points);
-- the stats' points spread over the same span, so the last one still lands with the big pump.
local BLOW, R0, LENGTH = 0.5, 0.6, 6.2
local CLOSE = LENGTH - 1.0
local CNT0 = R0 + 0.15    -- the stats' count starts
local DONE = 1.685        -- the last point (the page's P.DONE)
local FIN = 0.25
local PUMPS = { { BLOW + 0.4, 0.7 }, { 1.175, 0.95 }, { DONE, 1.5 } }
local NCOIN = 40
local H0 = 33 + 5 * 17 + 5 -- the sheet's height before the talent row

-- colors (0-1)
local function C(r, g, b) return { r / 255, g / 255, b / 255 } end
local GOLD, GOLDW, CB, CL, CW = C(255, 196, 80), C(255, 236, 180), C(255, 190, 80), C(255, 228, 160), { 1, 1, 1 }
local GG, HPC, MPC, ACC = C(30, 255, 0), C(54, 210, 74), C(74, 140, 255), C(255, 211, 106)
local HPT, MPT = C(54, 210, 74), C(127, 178, 255)  -- the gains' text colors (#36d24a, #7fb2ff)
local TXT, LIVE, VLIVE, WHITE = C(226, 218, 198), C(255, 243, 200), C(255, 246, 208), { 1, 1, 1 }
local LVGOLD, LVHOT = { 1, 0.82, 0 }, C(255, 246, 208)
local CHG, CFL, CEO, CEF, CGB = C(255, 220, 150), C(255, 240, 200), C(255, 225, 160), C(255, 215, 150), C(20, 20, 20)
local CDK, CHR, CJN, CBK = C(10, 10, 14), C(255, 225, 140), C(11, 11, 15), { 0, 0, 0 }
local STAT_NAMES = { "Strength", "Agility", "Stamina", "Intellect", "Spirit" }
-- the class's main stat (ties for the biggest gain)
local MAIN = { WARRIOR = 1, PALADIN = 1, ROGUE = 2, HUNTER = 2, MAGE = 4, PRIEST = 4, WARLOCK = 4, DRUID = 4, SHAMAN = 4 }

---------------------------------------------------------------------------
-- Drawing: pooled textures, lines and texts, redrawn every frame (unused ones hidden at the frame's end)
---------------------------------------------------------------------------
local run -- the one playing: { t, fired = {}, data, coins, hits, ... }
local ov, clip, host, post, drv
local pools, all = {}, {}
local C0, C1 = CreateColor(1, 1, 1, 1), CreateColor(1, 1, 1, 1)

local function Frames()
  if ov then return end
  ov = CreateFrame("Frame", nil, UIParent)
  ov:SetAllPoints(UIParent)
  ov:Hide()
  clip = CreateFrame("Frame", nil, UIParent) -- (a frame clips its child frames, not its own textures: the sheet goes on host;
  clip:Hide()                                 -- its own parent, so the bars' light can sit above it)
  clip:SetClipsChildren(true)
  host = CreateFrame("Frame", nil, clip)
  host:SetAllPoints(UIParent)
  post = CreateFrame("Frame", nil, ov)
  post:SetAllPoints(UIParent)
  pools.ov, pools.host, pools.post = { f = ov }, { f = host }, { f = post }
end

local function Slot(par, kind, file, blend, sub)
  local byP = pools[par]
  local byK = byP[kind]; if not byK then byK = {}; byP[kind] = byK end
  local fk = file or false
  local m = byK[fk]; if not m then m = {}; byK[fk] = m end
  local sk = (blend == "ADD" and 100 or 0) + sub
  local p = m[sk]
  if not p then p = { n = 0 }; m[sk] = p; all[#all + 1] = p end
  p.n = p.n + 1
  local o = p[p.n]
  if not o then
    local f = byP.f
    if kind == "line" then o = f:CreateLine(nil, "ARTWORK")
    elseif kind == "text" then
      local h = CreateFrame("Frame", nil, f)
      h:SetSize(1, 1)
      local fs = h:CreateFontString(nil, "OVERLAY")
      fs:SetShadowColor(0, 0, 0, 0.95); fs:SetShadowOffset(1, -1)
      h.fs = fs
      o = h
    else o = f:CreateTexture(nil, "ARTWORK") end
    if kind ~= "text" then
      if file then o:SetTexture(MEDIA .. file) else o:SetColorTexture(1, 1, 1, 1) end
      o:SetBlendMode(blend)
      o:SetDrawLayer("ARTWORK", sub)
    end
    p[p.n] = o
  end
  o:Show()
  return o
end
local function Begin() for i = 1, #all do all[i].n = 0 end end
local function End() for i = 1, #all do local p = all[i]; for j = p.n + 1, #p do if p[j]:IsShown() then p[j]:Hide() end end end end

local mode = "BLEND" -- the blend of what is drawn next
-- a rect (UIParent units, x0 < x1, y0 < y1), plain or a file
local function Rect(par, x0, y0, x1, y1, c, a, sub, file)
  if a <= 0.004 or x1 - x0 <= 0.01 or y1 - y0 <= 0.01 then return end
  local t = Slot(par, "tex", file, mode, sub or 0)
  t:SetVertexColor(c[1], c[2], c[3], min(1, a))
  t:SetTexCoord(0, 1, 0, 1)
  t:ClearAllPoints()
  t:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x0, y0)
  t:SetSize(x1 - x0, y1 - y0)
  return t
end
-- a gradient rect: "HORIZONTAL" (a0 left, a1 right) or "VERTICAL" (a0 bottom, a1 top), one color
local function Grad(par, x0, y0, x1, y1, dir, c, a0, a1, sub, c2)
  if (a0 <= 0.004 and a1 <= 0.004) or x1 - x0 <= 0.01 or y1 - y0 <= 0.01 then return end
  local t = Slot(par, "grad", nil, mode, sub or 0) -- (its own pool: a gradient stays set on a texture)
  c2 = c2 or c
  t:SetVertexColor(1, 1, 1, 1)
  C0:SetRGBA(c[1], c[2], c[3], min(1, a0)); C1:SetRGBA(c2[1], c2[2], c2[3], min(1, a1))
  t:SetGradient(dir, C0, C1)
  t:ClearAllPoints()
  t:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x0, y0)
  t:SetSize(x1 - x0, y1 - y0)
end
-- the page's lglow: a soft round light of radius r (additive), small ones from small art
local px = 1 -- screen pixels per UI unit
local function Glow(par, x, y, r, c, a, sub)
  if a <= 0.004 or r <= 0.2 then return end
  local d = r * 2 * px
  if d < 3 then a = a * d / 3; r = 1.5 / px; d = 3 end
  local m = mode; mode = "ADD"
  Rect(par, x - r, y - r, x + r, y + r, c, min(1, a / 0.9), sub or 3, d < 24 and "XPGlowS" or "XPGlow")
  mode = m
end
local function Line(par, x0, y0, x1, y1, w, c, a, file, sub)
  if a <= 0.004 or (abs(x1 - x0) < 0.05 and abs(y1 - y0) < 0.05) then return end
  local l = Slot(par, "line", file, mode, sub or 2)
  l:SetVertexColor(c[1], c[2], c[3], min(1, a))
  l:SetThickness(max(0.5, w))
  l:SetStartPoint("BOTTOMLEFT", UIParent, x0, y0)
  l:SetEndPoint("BOTTOMLEFT", UIParent, x1, y1)
end
-- the light kit (the page's lspark, lstreak, lglint), additive
local function Spark(par, x, y, s, a, c) Glow(par, x, y, s * 3.4, c or CB, a * 0.5, 3); Glow(par, x, y, s * 1.2, CW, a, 4) end
local function Streak(par, x0, y0, x1, y1, w, a, c)
  if a <= 0.004 then return end
  local m = mode; mode = "ADD"
  Line(par, x0, y0, x1, y1, w, c or CB, a * 0.55, "XPTail", 2)
  Line(par, x0, y0, x1, y1, w * 0.38, CW, a, "XPTail", 3)
  mode = m
end
local function Glint(par, x, y, s, rot, a)
  if a <= 0.004 or s <= 0.5 then return end
  Glow(par, x, y, s * 0.7, CB, a * 0.6, 4)
  local m = mode; mode = "ADD"
  local t = Rect(par, x - s, y - s, x + s, y + s, CW, a, 5, "XPGlint")
  mode = m
  if t then t:SetRotation(rot) end
end
-- text: x, y the page's baseline point (left, right or center), size in UI units, sc a scale about that point
local function Text(par, s, x, y, size, c, align, a, sc, bold)
  if a <= 0.004 then return end
  local h = Slot(par, "text", nil, "BLEND", 0)
  local fs = h.fs
  size = max(4, floor(size + 0.5))
  local flags = bold and "OUTLINE" or ""
  if h.size ~= size or h.flags ~= flags then h.size, h.flags = size, flags; fs:SetFont(FONT, size, flags) end
  if h.txt ~= s then h.txt = s; fs:SetText(s) end
  fs:SetTextColor(c[1], c[2], c[3], min(1, a))
  sc = sc or 1
  h:SetScale(sc)
  align = align or "LEFT"
  if h.align ~= align then h.align = align; fs:ClearAllPoints(); fs:SetPoint(align, h, align, 0, 0) end
  h:ClearAllPoints()
  h:SetPoint(align, UIParent, "BOTTOMLEFT", x / sc, (y + size * 0.35) / sc) -- (baseline -> the text's middle)
end

---------------------------------------------------------------------------
-- The player frame: its pieces' rects, read live (Edit Mode can move or scale it)
---------------------------------------------------------------------------
local function Rect4(f, o) -- (o: a table to fill, so a frame's redraw makes no garbage)
  if not f or not f.GetRect then return nil end
  local ok, l, b, w, h = pcall(f.GetRect, f)
  if not ok or ns.Secret(l) or ns.Secret(b) or ns.Secret(w) or ns.Secret(h) or not l then return nil end
  local s = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
  o = o or {}
  local x, y = l * s - UIParent:GetLeft(), b * s - UIParent:GetBottom()
  o.L, o.B, o.R, o.T, o.W, o.H = x, y, x + w * s, y + h * s, w * s, h * s
  return o
end
-- In a settings page's preview it plays on a stand-in: a small player frame of our own in the box
local double
local function Double()
  if double then return double end
  local d = CreateFrame("Frame", nil, UIParent)
  d:SetSize(232, 66)
  d:SetPoint("TOP", 0, -8)
  ns.Layer(UIParent, d, "HIGH")
  local function Bar(r, gr, b, y, h)
    local s = CreateFrame("Frame", nil, d)
    s:SetPoint("BOTTOMLEFT", 87, y)
    s:SetSize(140, h)
    local t = s:CreateTexture(nil, "ARTWORK")
    t:SetAllPoints()
    t:SetColorTexture(r, gr, b, 1)
    return s
  end
  local edge = d:CreateTexture(nil, "BACKGROUND", nil, 0) -- (the gold edge the light runs round: FindBox takes it)
  edge:SetPoint("BOTTOMLEFT", 83, 2)
  edge:SetSize(148, 60)
  edge:SetColorTexture(0.55, 0.45, 0.25, 1)
  local back = d:CreateTexture(nil, "BACKGROUND", nil, 1)
  back:SetPoint("TOPLEFT", edge, 1, -1)
  back:SetPoint("BOTTOMRIGHT", edge, -1, 1)
  back:SetColorTexture(0.05, 0.05, 0.07, 1)
  d.hb, d.mb = Bar(0.1, 0.62, 0.16, 18, 20), Bar(0.12, 0.35, 0.85, 6, 10)
  local ring = d:CreateTexture(nil, "ARTWORK", nil, 0)
  ring:SetTexture(MEDIA .. "Circle.tga")
  ring:SetVertexColor(0.55, 0.45, 0.25, 1)
  ring:SetSize(66, 66)
  ring:SetPoint("LEFT", 14, 0)
  d.portrait = d:CreateTexture(nil, "ARTWORK", nil, 1)
  d.portrait:SetSize(60, 60)
  d.portrait:SetPoint("CENTER", ring)
  d.name = d:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  d.name:SetPoint("BOTTOMLEFT", d.hb, "TOPLEFT", 2, 5)
  d.lv = d:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  d.lv:SetPoint("CENTER", ring, "BOTTOMLEFT", 10, 8)
  double, UIParent.double = d, d -- (hidden when the box closes)
  return d
end
function L.AloneIn(stage)
  L.alone:ClearAllPoints()
  L.alone:SetPoint("TOP", stage, "TOP", 0, -14)
end
function L.ShowDouble(on)
  local d = Double()
  SetPortraitTexture(d.portrait, "player")
  d.name:SetText(UnitName("player"))
  d.lv:SetText(tostring(UnitLevel("player") or 1))
  d:SetShown(on)
end
local function PF() if ns.Hosted("level") then return double end return PlayerFrame end
local function LV() if ns.Hosted("level") then return double and double.lv end return _G.PlayerLevelText end
local function Path(f, ...) for i = 1, select("#", ...) do f = f and f[(select(i, ...))] end return f end
local function Bars()
  local pf = PF()
  if not pf then return end
  if pf == double then return pf.hb, pf.mb end
  local hb = (PlayerFrame_GetHealthBar and PlayerFrame_GetHealthBar()) or pf.healthbar or _G.PlayerFrameHealthBar
    or Path(pf, "PlayerFrameContent", "PlayerFrameContentMain", "HealthBarsContainer", "HealthBar")
  local mb = (PlayerFrame_GetManaBar and PlayerFrame_GetManaBar()) or pf.manabar or _G.PlayerFrameManaBar
    or Path(pf, "PlayerFrameContent", "PlayerFrameContentMain", "ManaBarArea", "ManaBar")
  return hb, mb
end

-- The game at times makes the health bar's rect a secret value (seen in game 2026-12-27, build 71619, out of combat)
-- while the frame's own stays readable: the bar's place is then worked out from the player frame. SPOT = the bars' left,
-- bottom, width and height as shares of the frame's (Forever's default frame, measured in game: 232 x 100), kept up to
-- date from every readable rect.
local SPOT = { hp = { 87 / 232, 37 / 100, 124 / 232, 20 / 100 }, mp = { 87 / 232, 29 / 100, 124 / 232, 10 / 100 } }
local pfR = {}
local function BarRect(f, key, o)
  local r = Rect4(f, o)
  if PF() == double then return r end
  local p = Rect4(PlayerFrame, pfR)
  if not p or p.W <= 0 or p.H <= 0 then return r end
  local s = SPOT[key]
  if r then
    if r.W > 0 and r.H > 0 then s[1], s[2], s[3], s[4] = (r.L - p.L) / p.W, (r.B - p.B) / p.H, r.W / p.W, r.H / p.H end
    return r
  end
  o.W, o.H = s[3] * p.W, s[4] * p.H
  o.L, o.B = p.L + s[1] * p.W, p.B + s[2] * p.H
  o.R, o.T = o.L + o.W, o.B + o.H
  return o
end

-- Over the player frame, in its strata (other windows still cover us as they cover it)
local STRATA = { BACKGROUND = 1, LOW = 2, MEDIUM = 3, HIGH = 4, DIALOG = 5, FULLSCREEN = 6, FULLSCREEN_DIALOG = 7, TOOLTIP = 8 }
local top = {}
-- the highest strata and frame level among a frame and its children (its art can sit on children in a higher strata)
local function TopLevel(f, depth)
  if depth > 6 or not f.GetFrameLevel then return end
  if f.IsShown and not f:IsShown() then return end
  local s = f:GetFrameStrata()
  local si = STRATA[s] or 2
  local l = f:GetFrameLevel()
  if si > top.si or (si == top.si and l > top.lvl) then top.si, top.strata, top.lvl = si, s, l end
  if f.GetChildren then for i = 1, select("#", f:GetChildren()) do TopLevel((select(i, f:GetChildren())), depth + 1) end end
end
local function Layer()
  local pf = PF()
  local strata, lvl = "LOW", 10
  if pf then
    if run then run.pfLevel = pf:GetFrameLevel() end
    top.si, top.strata, top.lvl = 0, "LOW", 0
    TopLevel(pf, 0) -- (the frame's art sits on child frames: above all of them)
    strata, lvl = top.strata, top.lvl
  end
  ns.Layer(UIParent, ov, strata); ns.Layer(UIParent, clip, strata); ns.Layer(UIParent, host, strata); ns.Layer(UIParent, post, strata)
  -- the sheet over the frame, the bars' light (coins, sparks, glows) over the sheet
  clip:SetFrameLevel(lvl + 2); host:SetFrameLevel(lvl + 3); ov:SetFrameLevel(lvl + 10); post:SetFrameLevel(lvl + 12)
end

local g = { rhp = {}, rbox = {}, ralone = {}, rmp = {}, rnm = {}, rpor = {}, rlv = {}, body = {}, nomp = {} } -- this level-up's geometry
-- the frame's own box art round the name and the bars (the gold border): the smallest visible texture of the player
-- frame that holds them both, so the charge light and the sheet sit flush on it (found once a moment; nil = estimate)
local boxSeen, boxR = {}, {}
local function FindBox(hp, mp, nm)
  local best, bestA
  wipe(boxSeen)
  local function Look(f, depth)
    if not f or boxSeen[f] or depth > 5 then return end
    boxSeen[f] = true
    if f.GetRegions then
      for i = 1, select("#", f:GetRegions()) do
        local r = select(i, f:GetRegions())
        if r and r.GetObjectType and r:GetObjectType() == "Texture" and r:IsVisible() then
          local b = Rect4(r, boxR)
          if b and b.L <= hp.L + 2 and b.R >= hp.R - 2 and b.T >= (nm and nm.T or hp.T) - 2 and b.B <= (mp or hp).B + 2
            and b.L >= hp.L - hp.W * 0.15 and b.R <= hp.R + hp.W * 0.15 -- (not the whole frame's art, portrait and all)
            and b.T <= (nm and nm.T or hp.T) + hp.H * 1.5 and b.B >= (mp or hp).B - hp.H * 1.5 then
            local a = b.W * b.H
            if not bestA or a < bestA then best, bestA = r, a end
          end
        end
      end
    end
    if f.GetChildren then for i = 1, select("#", f:GetChildren()) do Look((select(i, f:GetChildren())), depth + 1) end end
  end
  Look(PF(), 0)
  return best
end

-- another unit-frame addon hides Blizzard's player frame: then only the sheet plays, at its own movable spot
local alone = CreateFrame("Frame", nil, UIParent)
alone:SetSize(190, H0 + 28)
L.alone = alone
ns.Mover.Register({ key = "levelup", frame = alone, root = UIParent, label = "Level-up sheet",
  point = "TOPLEFT", x = 110, y = -110 })

-- its size (the frame resized, not scaled, so its saved spot holds); the Move frames box follows
function L.Size()
  local sz = ns.settings and ns.settings.levelUpScale or 1
  if alone.sz ~= sz then
    alone.sz = sz; alone:SetSize(190 * sz, (H0 + 28) * sz)
    ns.Mover.Fit("levelup")
  end
  return sz
end

local function AloneGeo()
  local sz = L.Size()
  local a = Rect4(alone, g.ralone)
  if not a then return nil end
  g.alone, g.k = true, sz * alone:GetEffectiveScale() / UIParent:GetEffectiveScale()
  g.sx, g.sw, g.stop, g.mp, g.lv = a.L, a.W, a.T, nil, nil
  return g
end
local function Geo()
  local pf = PF()
  if ns.settings.levelUpAlone or not pf or not pf:IsVisible() then return AloneGeo() end
  local hb, mb = Bars()
  local hp = hb and BarRect(hb, "hp", g.rhp)
  if not hp or hp.W < 20 then return AloneGeo() end -- (no place for the bars to be had: the sheet still plays)
  g.alone = nil
  local mp = (mb and mb:IsVisible()) and BarRect(mb, "mp", g.rmp) or nil
  g.k = pf:GetEffectiveScale() / UIParent:GetEffectiveScale()
  local k = g.k
  g.S = hp.W / 168
  local S = g.S
  g.ox, g.oy = hp.L - 110 * S, hp.T + 58 * S
  local nomp = g.nomp
  nomp.L, nomp.R, nomp.B, nomp.T, nomp.W, nomp.H = hp.L, hp.R, hp.B - 4 * k, hp.B - 4 * k, hp.W, 0
  g.hp, g.mp = hp, mp or nomp
  g.barsB = (mp or hp).B
  -- the box round the name and the bars (the frame's body; the charge light runs round it)
  local nm = Rect4(pf == double and pf.name or _G.PlayerName, g.rnm)
  local bd = g.body
  if run and run.box == nil then run.box = FindBox(hp, mp, nm) or false end
  local bx = run and run.box and Rect4(run.box, g.rbox)
  if bx then -- (flush on the frame's own border)
    bd.L, bd.R, bd.T, bd.B = bx.L, bx.R, bx.T, bx.B
  else
    bd.L, bd.R, bd.T, bd.B = hp.L - 3 * k, max(hp.R, g.mp.R) + 3 * k, (nm and nm.T or hp.T + 18 * k) + 3 * k, g.barsB - 3 * k
    if nm then bd.L = min(bd.L, nm.L - 3 * k) end
  end
  -- the portrait (the shockwave band stays off it) and the level number
  local por = Rect4(pf == double and pf.portrait or Path(pf, "PlayerFrameContainer", "PlayerPortrait") or _G.PlayerPortrait or pf.portrait, g.rpor)
  g.porR = por and por.R or hp.L - 4 * k
  g.por = por
  local lv = LV()
  local lr = lv and lv:IsVisible() and Rect4(lv, g.rlv)
  g.lv = lr and lv or nil -- (Blizzard hides it at times: a role icon, a vehicle; then no level number of ours)
  if lr then g.lvx, g.lvy = (lr.L + lr.R) / 2, (lr.B + lr.T) / 2 else g.lvx, g.lvy = g.body.R - 10 * k, g.body.T - 8 * k end
  -- the sheet: under the bars, as wide as the body box, joined to it
  -- (its sides on the bars' border, 2 px out: the border art's own rect has blank padding)
  g.sx = min(hp.L, g.mp.L) - 3.5 * k -- (1.5 to the left of even: flush in game, 2026-12-21)
  g.sw, g.stop = max(hp.R, g.mp.R) - 1.5 * k - g.sx, g.barsB - 4 * k -- (the right side tucked under the border's rounded corner)
  return g
end
-- the page's space -> UIParent
local function MX(x) return g.ox + x * g.S end
local function MY(y) return g.oy - y * g.S end
-- the sheet's space -> UIParent
local function SX(x) return g.sx + x * g.k end
local function SY(y) return g.stop - y * g.k end

---------------------------------------------------------------------------
-- Particles (the page's lp): spawned in UIParent units with page velocities times u (S or k), y flipped
---------------------------------------------------------------------------
local LP, spare = {}, {}
local function P(kind, x, y, u, o)
  local p = table.remove(spare) or {}
  p.kind, p.x, p.y, p.u = kind, x, y, u
  p.vx, p.vy, p.g = (o.vx or 0) * u, -(o.vy or 0) * u, -(o.g or 0) * u
  p.drag, p.s, p.life, p.age = o.drag or 0, (o.s or 2) * u, o.life or 0.6, 0
  p.rgb, p.a, p.rot, p.tw = o.rgb, o.a or 1, o.rot or rnd(-0.4, 0.4), rnd(0, 6.28)
  LP[#LP + 1] = p
end
local function DrawLP(dt)
  for i = #LP, 1, -1 do
    local p = LP[i]
    p.age = p.age + dt
    local d = exp(-p.drag * dt)
    p.vx = p.vx * d; p.vy = p.vy * d + p.g * dt
    p.x = p.x + p.vx * dt; p.y = p.y + p.vy * dt
    if p.age >= p.life then table.remove(LP, i); spare[#spare + 1] = p
    else
      local k = clamp(p.age / p.life)
      local c = p.rgb or CB
      if p.kind == "spark" then
        local sp = sqrt(p.vx * p.vx + p.vy * p.vy)
        local Ln, a = min(26 * p.u, sp * 0.04), 1 - k * k
        if Ln > 1.5 * p.u then Streak("post", p.x - p.vx / sp * Ln, p.y - p.vy / sp * Ln, p.x, p.y, p.s * 1.5, a * 0.8, c) end
        Spark("post", p.x, p.y, p.s * (1 - k * 0.5), a, c)
      elseif p.kind == "ember" then
        Spark("post", p.x, p.y, p.s, (1 - k) * (0.55 + 0.45 * sin(p.age * 34 + p.tw)), c)
      elseif p.kind == "glint" then
        local u = clamp(p.age / (p.life * 0.3))
        local sc = u < 1 and max(0, eBack(u)) or 1
        Glint("post", p.x, p.y, p.s * sc * (1 - clamp((k - 0.55) / 0.45)), p.rot + p.age * 1.6, 1 - clamp((k - 0.5) / 0.5))
      else -- flash
        Glow("post", p.x, p.y, p.s * (0.35 + 0.65 * eOut(clamp(k * 3))), p.rgb or CW, (1 - k) ^ 2 * p.a, 3)
      end
    end
  end
end
local function ClearLP() for i = #LP, 1, -1 do spare[#spare + 1] = LP[i]; LP[i] = nil end end

---------------------------------------------------------------------------
-- Sound (one file per pitch: the game can't set a sound's pitch)
---------------------------------------------------------------------------
local function Snd(name)
  if ns.settings.noSound then return end
  PlaySoundFile(MEDIA .. name .. ".ogg", ns.settings.soundChannel or "SFX")
end

---------------------------------------------------------------------------
-- The moment
---------------------------------------------------------------------------
-- the beats' keys, made once (not a new string every frame)
local function Memo(prefix) return setmetatable({}, { __index = function(t, i) local s = prefix .. i; t[i] = s; return s end }) end
local KSN, KSL, KPUMP = Memo("sn"), Memo("sl"), Memo("pump")
local TK = setmetatable({}, { __index = function(t, i) local r = Memo("tk" .. i .. "."); t[i] = r; return r end })
-- a beat: true once, the first frame at or past its time (checked before anything is built)
local function Due(key, time) if run.t >= time and not run.fired[key] then run.fired[key] = true; return true end return false end

local function num(v) return type(v) == "number" and not ns.Secret(v) and v or nil end
-- a stat without gear and buffs (the base: what a level raises; a buff between two reads isn't a gain)
local function BaseStat(i)
  local base = UnitStat("player", i) -- (the first value: without gear and buffs, which come as the positive/negative parts)
  return num(base)
end
-- the stats: deltas from the event (or the test), the new values read once the sheet opens (the game has updated them)
local function Resolve(d)
  if d.resolved then return end
  d.resolved = true
  d.st = {}
  local total = 0
  for i = 1, 5 do
    local cur = BaseStat(i)
    local dl = d.delta[i]
    if not dl and cur and d.snap and d.snap[i] then dl = cur - d.snap[i] end
    dl = max(0, dl or 0)
    local n, known = cur, true -- (a secret value: from the snapshot, else the row shows only its gain)
    if not n then if d.snap and d.snap[i] then n = d.snap[i] + dl else n, known = dl, false end end
    d.st[i] = { n - dl, n, known }
    total = total + dl
  end
  local hm = num(UnitHealthMax("player"))
  local hd = d.hpDelta
  if not hd and hm and d.snap and d.snap.hp then hd = hm - d.snap.hp end
  d.hp = hd and max(0, hd) or 0
  d.hpShare = (hm and hm > 0) and clamp((hm - d.hp) / hm) or 0.9
  local mm = num(UnitPowerMax("player", 0))
  local md = d.mpDelta
  if not md and mm and d.snap and d.snap.mp then md = mm - d.snap.mp end
  d.mp = md and max(0, md) or 0
  d.mpShare = (mm and mm > 0) and clamp((mm - d.mp) / mm) or 0.9
  d.tal = (d.tal or 0) > 0 and 1 or 0
  total = total + d.tal
  -- each point's moment: spread from the count's start to DONE (the page: 0.085 s apart for its 11 points)
  local gap = total > 0 and (DONE - CNT0) / total or 0.085
  d.gap = gap
  d.starts, d.ends = {}, {}
  local c = CNT0
  for i = 1, 5 do d.starts[i] = c; c = c + (d.st[i][2] - d.st[i][1]) * gap; d.ends[i] = c end
  -- the biggest gain; ties: the class's main stat when it is among them, else the first
  local best, bi = 0, nil
  for i = 1, 5 do local gn = d.st[i][2] - d.st[i][1]; if gn > best then best, bi = gn, i end end
  local _, cls = UnitClass("player")
  local m = MAIN[cls or ""]
  if bi and m and d.st[m][2] - d.st[m][1] == best then bi = m end
  d.big = bi
end

-- the 40 coins: start spots evenly round the bars, targets on the bars' outline in the same order, no crossings
local function BarsR() -- the page's barsR (bx-2, hy-2, bw+4, down to the mana bar's bottom + 2), in page px
  local S = g.S
  local x0, y0 = 108, 56
  local y1 = (g.oy - g.barsB) / S + 2
  return x0, y0, 172, y1 - y0
end
local function RimPt(rx, ry, rw, rh, d)
  local Ln = 2 * (rw + rh)
  d = ((d % Ln) + Ln) % Ln
  if d < rw then return rx + d, ry end
  d = d - rw
  if d < rh then return rx + rw, ry + d end
  d = d - rh
  if d < rw then return rx + rw - d, ry + rh end
  d = d - rw
  return rx, ry + rh - d
end
local function MakeCoins()
  local rx, ry, rw, rh = BarsR()
  local cx, cy = rx + rw / 2, ry + rh / 2
  local S, k = g.S, g.k
  -- keep-out: the body box (+6) and the space under it (+50), the portrait, all in page px
  local bL, bR = (g.body.L - g.ox) / S - 6, (g.body.R - g.ox) / S + 6
  local bT, bB = (g.oy - g.body.T) / S - 6, (g.oy - g.body.B) / S + 50
  local topY = (g.oy - (UIParent:GetHeight() - 8)) / S -- the screen's top, 8 in
  local pr = g.por
  local off = rnd(0, 6.2832)
  local order = {}
  for i = 1, NCOIN do order[i] = i - 1 end
  for i = NCOIN, 2, -1 do local j = math.random(i); order[i], order[j] = order[j], order[i] end
  local coins = {}
  local Ln = 2 * (rw + rh)
  -- the outline spot facing the first angle (edgeHit), as a distance along the outline
  local hx, hy
  do
    local dx, dy = cos(off) * 100, sin(off) * 100
    local kk = min(rw / 2 / max(abs(dx), 1e-6), rh / 2 / max(abs(dy), 1e-6))
    hx, hy = cx + dx * kk, cy + dy * kk
  end
  local d0
  if hy <= ry + 0.5 then d0 = hx - rx elseif hx >= rx + rw - 0.5 then d0 = rw + hy - ry
  elseif hy >= ry + rh - 0.5 then d0 = rw + rh + (rx + rw - hx) else d0 = 2 * rw + rh + (ry + rh - hy) end
  for i = 1, NCOIN do
    local x, y
    for _ = 1, 20 do
      local a = off + 6.2832 * (order[i] + rnd(0, 1)) / NCOIN
      local r = rnd(0.9, 1.25)
      x, y = cx + cos(a) * 165 * r, max(topY, cy + sin(a) * 68 * r)
      local inBody = x > bL and x < bR and y > bT and y < bB
      local inPor = pr and MX(x) > pr.L and MX(x) < pr.R and MY(y) > pr.B and MY(y) < pr.T
      if not inBody and not inPor then break end
    end
    local d = (((d0 + Ln * (order[i] + 0.5) / NCOIN) % Ln) + Ln) % Ln
    local tx, ty = RimPt(rx, ry, rw, rh, d)
    local side = d < rw and "t" or d < rw + rh and "r" or d < 2 * rw + rh and "b" or "l"
    coins[i] = { x = x, y = y, tx = tx, ty = ty, side = side, ta = BLOW + 0.4 + (DONE - BLOW - 0.4) * (i - 1) / (NCOIN - 1), fl = rnd(0.45, 0.6) }
  end
  -- untangle: swap the targets of two coins whose paths cross, until none do
  local function o(px1, py1, qx, qy, sx, sy) local v = (qx - px1) * (sy - py1) - (qy - py1) * (sx - px1); return v > 0 and 1 or v < 0 and -1 or 0 end
  local function X(a, b)
    return o(a.x, a.y, a.tx, a.ty, b.x, b.y) * o(a.x, a.y, a.tx, a.ty, b.tx, b.ty) < 0 and o(b.x, b.y, b.tx, b.ty, a.x, a.y) * o(b.x, b.y, b.tx, b.ty, a.tx, a.ty) < 0
  end
  for _ = 1, 60 do
    local any = false
    for i = 1, NCOIN do for j = i + 1, NCOIN do
      local a, b = coins[i], coins[j]
      if X(a, b) then a.tx, b.tx = b.tx, a.tx; a.ty, b.ty = b.ty, a.ty; a.side, b.side = b.side, a.side; any = true end
    end end
    if not any then break end
  end
  return coins
end

-- the bars as page rects: { x, y (top), w, h }
local function BarList()
  local S = g.S
  local l = run.bars
  l[1].x, l[1].y, l[1].w, l[1].h = 110, 58, 168, g.hp.H / S
  if run.data.manaBar then l[2].x, l[2].y, l[2].w, l[2].h = 110, (g.oy - g.mp.T) / S, 168, g.mp.H / S; l.n = 2 else l.n = 1 end
  return l
end
local function MRect(par, x, y, w, h, c, a, sub) Rect(par, MX(x), MY(y + h), MX(x + w), MY(y), c, a, sub) end
local function MStroke(par, x, y, w, h, lw, c, a)
  local x0, x1, y0, y1 = MX(x), MX(x + w), MY(y + h), MY(y)
  local t = lw * g.S
  Rect(par, x0, y1 - t / 2, x1, y1 + t / 2, c, a, 2); Rect(par, x0, y0 - t / 2, x1, y0 + t / 2, c, a, 2)
  Rect(par, x0 - t / 2, y0 + t / 2, x0 + t / 2, y1 - t / 2, c, a, 2); Rect(par, x1 - t / 2, y0 + t / 2, x1 + t / 2, y1 - t / 2, c, a, 2)
end

-- the charge-up: (t/BLOW)^1.6 until the blow
local function Charge(t) if t < 0 or t >= BLOW then return 0 end return (t / BLOW) ^ 1.6 end
local function ChargeDraw(t, dt)
  local ch = Charge(t)
  if ch <= 0 then return end
  local S = g.S
  -- sparks jumping off the frame's top and bottom edges, faster and faster
  if math.random() <= 0.25 + 1.4 * ch then
    local x, top = rnd(g.body.L, g.body.R), math.random() < 0.5
    P("spark", x, top and g.body.T or g.body.B, S, { vx = rnd(-60, 60), vy = (top and -1 or 1) * rnd(60, 180), drag = 6, life = rnd(0.12, 0.22), s = 1.1 })
  end
  local a = clamp(ch * 1.1)
  mode = "ADD"
  local b, w = g.body, (1 + 2 * a) * S
  Rect("ov", b.L, b.T - w / 2, b.R, b.T + w / 2, CHG, a, 4)
  Rect("ov", b.L, b.B - w / 2, b.R, b.B + w / 2, CHG, a, 4)
  Rect("ov", b.L - w / 2, b.B, b.L + w / 2, b.T, CHG, a, 4)
  Rect("ov", b.R - w / 2, b.B, b.R + w / 2, b.T, CHG, a, 4)
  local bl = BarList()
  for i = 1, bl.n do local r = bl[i]; MRect("ov", r.x, r.y, r.w, r.h, CW, 0.45 * a, 3) end
  Glow("ov", g.lvx, g.lvy, 20 * S, CB, 0.5 * a)
  mode = "BLEND"
end

-- one shockwave pump: the bars flash, a soft bar-shaped band pushes out (kept off the portrait)
local function Seg(x0, y0, x1, y1, w, c, a, file)
  Line("ov", x0, y0, x1, y1, w, c, a, file, 2) -- (the whole band, over the portrait too: the user, 2026-12-21)
end
local function Band(x, y, w, h, rr, lw, c, a, file)
  -- a rounded rect outline in page px (y down), corners in 3 segments each
  local pts, n = run.pts, 0
  local function add(px1, py1) n = n + 1; pts[n * 2 - 1], pts[n * 2] = MX(px1), MY(py1) end
  rr = min(rr, w / 2, h / 2)
  local cs = { { x + w - rr, y + rr, -pi / 2 }, { x + w - rr, y + h - rr, 0 }, { x + rr, y + h - rr, pi / 2 }, { x + rr, y + rr, pi } }
  for _, q in ipairs(cs) do for s = 0, 3 do local an = q[3] + s * pi / 6; add(q[1] + cos(an) * rr, q[2] + sin(an) * rr) end end
  for i = 1, n do
    local j = i % n + 1
    Seg(pts[i * 2 - 1], pts[i * 2], pts[j * 2 - 1], pts[j * 2], lw * g.S, c, a, file)
  end
end
local function Pump(t, p, big)
  local u = t - p
  if u < 0 or u > 1.1 then return end
  local v, sw = u / (0.55 + 0.15 * big), exp(-u * 10)
  local rx, ry, rw, rh = BarsR()
  mode = "ADD"
  if sw > 0.02 then
    local bl = BarList()
    for i = 1, bl.n do local r = bl[i]; MRect("ov", r.x, r.y, r.w, r.h, CFL, min(big >= 1.3 and 0.45 or 0.25, 0.4 * sw * big), 3) end
    MStroke("ov", rx - 2 * sw, ry - 2 * sw, rw + 4 * sw, rh + 4 * sw, 2, CW, 0.9 * sw)
  end
  if v < 1 then
    local d, a = (4 + 38 * big) * eOut(v), (1 - v) * (1 - v)
    local bx, by, bw, bh, br = rx - d, ry - d * 0.25, rw + 2 * d, rh + d * 0.5, 4 + d * 0.3
    Band(bx, by, bw, bh, br, 8 + 5 * big, GOLD, 0.45 * a * min(1, big) * 1.6, "LULine") -- (the soft art's middle is the stroke's full)
    Band(bx, by, bw, bh, br, 3, GOLDW, 0.9 * a)
  end
  mode = "BLEND"
end
local function PumpSparks(big)
  local rx, ry, rw, rh = BarsR()
  local Ln, n = 2 * (rw + rh), floor(8 + 18 * big + 0.5)
  for q = 0, n - 1 do
    local x, y = RimPt(rx, ry, rw, rh, Ln * (q + rnd(0, 0.5)) / n)
    local dx, dy = x - (rx + rw / 2), (y - (ry + rh / 2)) * 4
    local m = sqrt(dx * dx + dy * dy); if m == 0 then m = 1 end
    P("spark", MX(x), MY(y), g.S, { vx = dx / m * rnd(110, 200) * (0.6 + 0.4 * big), vy = dy / m * rnd(80, 140) * (0.6 + 0.4 * big), drag = 3, life = rnd(0.3, 0.5), s = 2.4, rgb = GOLDW })
  end
end

-- the ember finish: a roar of embers off the whole top edge, then a warm glow that sinks and fades
local function Embers(t, dt)
  local T0 = DONE + FIN
  local S = g.S
  local btop = MY(58)
  if Due("roar", T0) then
    Snd("LURoar")
    for q = 0, 5 do P("flash", MX(110 + 168 * (q + 0.5) / 6), btop, S, { s = 30, life = 0.3, rgb = GOLD, a = 0.4 }) end
    for q = 0, 45 do P("ember", MX(110 - 12 + 192 * (q + rnd(0, 1)) / 46), btop + rnd(-2, 2) * S, S, { vx = rnd(-15, 15), vy = -rnd(80, 150), drag = 1.8, life = rnd(0.6, 0.9), s = rnd(3, 4.6), rgb = q % 3 == 0 and GOLDW or GOLD }) end
  end
  if t < T0 then return end
  local roar = t < T0 + 1.6 and exp(-(t - T0) * 2.4) or 0
  local I = 0.55 * (1 - clamp((t - T0 - 0.7) / 1.3)) + roar
  if I <= 0.03 then return end
  mode = "ADD"
  local bl = BarList()
  for i = 1, bl.n do
    local r = bl[i]
    for j = 0, 6 do Glow("ov", MX(110 + 168 * j / 6), MY(r.y + r.h / 2), r.h * (1.6 + 0.5 * roar) * S, GOLD, min(0.18, 0.16 * I)) end
    MStroke("ov", r.x - 0.5, r.y - 0.5, r.w + 1, r.h + 1, 1.2, CEO, min(1, 0.85 * I))
    MRect("ov", r.x, r.y, r.w, r.h, CEF, min(0.14, 0.12 * I), 3)
  end
  Grad("ov", MX(110), btop, MX(278), btop + 14 * S, "VERTICAL", GOLD, min(0.3, 0.2 * I + 0.2 * roar), 0, 3)
  mode = "BLEND"
  local n = floor(1.7 * 0.4 * I * (dt / (1 / 60)) + math.random() - 0.3 + 0.5)
  for _ = 1, n do P("ember", MX(110 + rnd(0, 168)), btop + rnd(-1, 2) * S, S, { vx = rnd(-15, 15), vy = -rnd(25, 45) * 1.4, drag = 1.4, life = rnd(0.5, 0.8), s = rnd(2.5, 3.5), rgb = GOLD }) end
end

local NORM = { t = { 0, -1 }, b = { 0, 1 }, l = { -1, 0 }, r = { 1, 0 } }
local function Gather(t)
  if t < BLOW then return end
  local S = g.S
  for k2, pp in ipairs(PUMPS) do
    if Due(KPUMP[k2], pp[1]) then Snd("LUPump" .. (pp[2] < 0.9 and 0 or pp[2] < 1.3 and 1 or 2)); PumpSparks(pp[2]) end
  end
  local arr = 0
  mode = "ADD"
  for i, m in ipairs(run.coins) do
    if t >= m.ta then
      arr = arr + 1
      if not m.hit then
        m.hit = true
        local hx, hy = MX(m.tx), MY(m.ty)
        local eh = run.hits; eh[#eh + 1] = m
        P("flash", hx, hy, S, { s = 26, life = 0.2, rgb = CL, a = 0.85 })
        local nrm = NORM[m.side]
        local nx, ny = nrm[1], nrm[2]
        for _ = 1, 4 do P("spark", hx, hy, S, { vx = nx * rnd(60, 140) + rnd(-70, 70) * (nx ~= 0 and 0.4 or 1), vy = ny * rnd(60, 140) + rnd(-70, 70) * (ny ~= 0 and 0.4 or 1), drag = 3, life = 0.3, s = 2.4, rgb = GOLDW }) end
        if (i - 1) % 3 == 0 then Snd("LUTink" .. (((i - 1) / 3) % 8)) end
      end
    else
      local u = (t - (m.ta - m.fl)) / m.fl
      if u >= -0.25 then
        if u < 0 then Glow("ov", MX(m.x), MY(m.y), 9 * S, GOLD, 0.6 * (1 + u / 0.25))
        else -- straight in, speeding up
          local e, e0 = eIn(u), eIn(max(0, u - 0.15))
          local x, y = m.x + (m.tx - m.x) * e, m.y + (m.ty - m.y) * e
          local x0, y0 = m.x + (m.tx - m.x) * e0, m.y + (m.ty - m.y) * e0
          Streak("ov", MX(x0), MY(y0), MX(x), MY(y), 7 * S, 0.9, GOLD)
          Spark("ov", MX(x), MY(y), 3 * S, 1, GOLDW)
        end
      end
    end
  end
  -- each hit lights a short piece of the edge it struck
  for _, h in ipairs(run.hits) do
    local a = 1 - (t - h.ta) / 0.35
    if a > 0 then
      local hz = h.side == "t" or h.side == "b"
      local Ln = hz and 24 or 12
      local cx, cy = MX(h.tx), MY(h.ty)
      local ex, ey = hz and Ln * S or 0, hz and 0 or Ln * S
      Line("ov", cx - ex, cy - ey, cx, cy, 4 * S, CW, 0.95 * a, "XPTail", 4)
      Line("ov", cx + ex, cy + ey, cx, cy, 4 * S, CW, 0.95 * a, "XPTail", 4)
      for kk = -1, 1 do Glow("ov", cx + kk * ex * 0.5, cy + kk * ey * 0.5, 8 * S, GOLD, 0.45 * a) end
    end
  end
  -- the bars swell with the light that has arrived; the ember finish takes over after the last hit
  local prog = arr / NCOIN
  local I = t < DONE + FIN and 0.12 + 0.4 * prog or 0
  if I > 0.01 then
    local bl = BarList()
    for i = 1, bl.n do
      local r = bl[i]
      MRect("ov", r.x, r.y, r.w, r.h, GOLD, min(0.25, 0.4 * I), 3)
      for j = 0, 6 do Glow("ov", MX(110 + 168 * j / 6), MY(r.y + r.h / 2), r.h * (1.2 + 0.8 * prog) * S, GOLD, min(0.22, 0.25 * I)) end
      MStroke("ov", r.x - 0.5, r.y - 0.5, r.w + 1, r.h + 1, 1, GOLDW, min(0.9, 0.7 * I))
    end
  end
  mode = "BLEND"
  for _, pp in ipairs(PUMPS) do Pump(t, pp[1], pp[2]) end
end

-- the level number: ours over the game's (faded out while it plays), the old level until the blow
local LVEND = 1.3
local function Level(t)
  local lv = g.lv
  if not lv or t > LVEND then return end
  local ch = Charge(t)
  local sc = t < BLOW and 1 + 0.15 * ch or 1 + 0.6 * exp(-(t - BLOW) * 8)
  local _, size = lv:GetFont()
  size = (size or 12) * g.k
  local n = run.data.level
  Text("post", tostring(t < BLOW and n - 1 or n), g.lvx, g.lvy - size * 0.35, size, ch > 0.5 and LVHOT or LVGOLD, "CENTER", 1, sc)
end

---------------------------------------------------------------------------
-- The stat sheet (sheet space: px from its top-left, y down; times k)
---------------------------------------------------------------------------
local function SRect(par, x, y, w, h, c, a, sub, file) return Rect(par, SX(x), SY(y + h), SX(x + w), SY(y), c, a, sub, file) end
local function SText(s, x, y, size, c, align, a, sc, bold) Text("host", s, SX(x), SY(y), size * g.k, c, align, a, sc, bold) end
local function SArrow(x, y, s, c, a) -- the page's arrowUp: tip at y - s, base at y, 1.6 s wide
  SRect("host", x - s * 0.8, y - s, s * 1.6, s, c, a, 5, "LUArrow")
end

-- fitting the sheet's text to its width (Friz runs wider than the page's font, and the game's box is narrower than
-- the page's 190 px): the words measured once a moment, the columns placed from them, the text shrunk only if needed
local meas
local function TW(s, size, bold)
  if not meas then meas = UIParent:CreateFontString(nil, "BACKGROUND"); meas:SetAlpha(0) end
  meas:SetFont(FONT, size, bold and "OUTLINE" or "")
  meas:SetText(s)
  return meas:GetStringWidth() or 0
end
local function Fit(d, w)
  local f = run.fit
  if f then return f end
  f = {}
  local lw, vw, gw = 0, 0, TW("+0", 12, true)
  for i = 1, 5 do
    lw = max(lw, TW(STAT_NAMES[i], 11))
    if d.st[i][3] then vw = max(vw, TW(tostring(d.st[i][2]), 13, true)) end
    gw = max(gw, TW("+" .. (d.st[i][2] - d.st[i][1]), 12, true))
  end
  local need = 8 + lw + 7 + vw + 5 + 10 + 4 + gw + 6
  local fs = min(1, w / need)
  f.fs = fs
  f.gainR = w - 6
  f.arrowX = f.gainR - gw * fs - 4 - 5 * fs
  f.valR = f.arrowX - 5 * fs - 5
  f.valL = f.valR - vw * fs
  -- the gauges' header: word left, gain right, in each half
  f.m, f.gap = w < 170 and 6 or 8, w < 170 and 8 or 12
  local n = d.manaBar and 2 or 1
  f.cw = n == 1 and w - 2 * f.m or (w - 2 * f.m - f.gap) / 2
  local hw = TW("Health", 11) + TW("+" .. d.hp, 12, true)
  if n == 2 then hw = max(hw, TW("Mana", 11) + TW("+" .. d.mp, 12, true)) end
  f.hfs = min(1, f.cw / (hw + 5))
  run.fit = f
  return f
end

local function Gauges(t, d, w)
  local hp = floor(d.hp * eOut(clamp((t - R0) / 0.5)) + 0.5)
  local mp = floor(d.mp * eOut(clamp((t - R0) / 0.5)) + 0.5)
  local fh, fm = d.hp > 0 and hp / d.hp or 1, d.mp > 0 and mp / d.mp or 1
  local fin = t >= R0 + 0.5 and exp(-(t - R0 - 0.5) * 8) or 0
  local items = run.items
  items[1].word, items[1].val, items[1].f, items[1].c, items[1].tc = "Health", hp, d.hpShare + (1 - d.hpShare) * fh, HPC, HPT
  local n = 1
  if d.manaBar then n = 2; items[2].word, items[2].val, items[2].f, items[2].c, items[2].tc = "Mana", mp, d.mpShare + (1 - d.mpShare) * fm, MPC, MPT end
  local f = Fit(d, w)
  local cw = f.cw
  for k2 = 1, n do
    local it = items[k2]
    local cx = f.m + (k2 - 1) * (cw + f.gap)
    if fin > 0.02 then mode = "ADD"; Glow("host", SX(cx + cw - 20), SY(15), 26 * g.k, it.c, 0.5 * fin); mode = "BLEND" end
    SText(it.word, cx, 15, 11 * f.hfs, TXT, "LEFT", 1)
    SText("+" .. it.val, cx + cw, 15, 12 * f.hfs, it.tc, "RIGHT", 1, 1, true)
    local gy, gh = 21, 5
    SRect("host", cx - 1, gy - 1, cw + 2, gh + 2, CBK, 1, -2)
    SRect("host", cx, gy, cw, gh, CGB, 1, -1)
    local fw = cw * clamp(it.f)
    if fw > 0.1 then Grad("host", SX(cx), SY(gy + gh), SX(cx + fw), SY(gy), "VERTICAL", it.c, 0.55, 0.95, 0) end
    if it.f > 0 and it.f < 1 then
      mode = "ADD"
      Glow("host", SX(cx + fw), SY(gy + gh / 2), 10 * g.k, it.c, 0.9)
      SRect("host", cx + fw - 1.5, gy, 1.5, gh, CW, 0.9, 4)
      mode = "BLEND"
    end
  end
end

local function Sheet(t, dt)
  local d = run.data
  if not d.resolved then return end
  local t0, tC, T = R0 - 0.15, CLOSE, DONE + 0.25
  local w = g.sw / g.k
  local hasTal = d.tal > 0
  local ext = 0
  if hasTal and t >= T - 0.22 then
    local v = clamp((t - (T - 0.22)) / 0.2)
    ext = 28 * eOut(v) + (v >= 1 and 3 * exp(-(t - T + 0.02) * 16) * sin((t - T + 0.02) * 40) or 0)
  end
  if hasTal and Due("g2", T - 0.22) then Snd("LUGrow2") end
  local H = H0 + ext
  local u, c = clamp((t - t0) / 0.28), clamp((t - tC) / 0.3)
  local bump = (u >= 1 and t < tC) and 6 * exp(-(t - t0 - 0.28) * 16) * sin((t - t0 - 0.28) * 40) or 0
  local hh = t < t0 and 0 or (t < tC and H0 * eOut(u) + bump + ext or H * (1 - eIn(c)))
  if Due("og", t0) then Snd("LUGrow") end
  if Due("cl", tC + 0.3) then Snd("LUThunk") end
  if Due("hf", R0 + 0.5) then Snd("LUHm") end
  if hh <= 0.5 then clip:Hide(); return end
  -- the clip: the sheet as far as it has grown
  clip:Show()
  clip:ClearAllPoints()
  clip:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", SX(0), SY(0))
  clip:SetSize(g.sw, hh * g.k)
  -- the panel: dark, a gold hairline down the sides and round the bottom corners (r 8)
  local DARK, HAIR = CDK, ACC
  local r8 = min(8, hh)
  SRect("host", 0, 0, w, hh - r8, DARK, 0.94, -8)
  SRect("host", r8, hh - r8, w - 2 * r8, r8, DARK, 0.94, -8)
  local cl = SRect("host", 0, hh - r8, r8, r8, DARK, 0.94, -8, "LUCorner")
  local cr = SRect("host", w - r8, hh - r8, r8, r8, DARK, 0.94, -8, "LUCorner")
  if cr then cr:SetTexCoord(1, 0, 0, 1) end
  if cl then cl:SetTexCoord(0, 1, 0, 1) end
  SRect("host", 0, 0, 1, hh - r8, HAIR, 0.35, -7); SRect("host", w - 1, 0, 1, hh - r8, HAIR, 0.35, -7)
  SRect("host", r8, hh - 1, w - 2 * r8, 1, HAIR, 0.35, -7)
  local rl = SRect("host", 0, hh - r8, r8, r8, HAIR, 0.35, -7, "LUCornerRim")
  local rr = SRect("host", w - r8, hh - r8, r8, r8, HAIR, 0.35, -7, "LUCornerRim")
  if rr then rr:SetTexCoord(1, 0, 0, 1) end
  if rl then rl:SetTexCoord(0, 1, 0, 1) end
  Gauges(t, d, w)
  SRect("host", 8, 29, w - 16, 1, ACC, 0.28, -6)
  local function rowY(i) return 33 + (i - 1) * 17 end
  -- one highlight steps down to the counting row
  local cur
  for i = 1, 5 do if t >= d.starts[i] - 0.03 then cur = i end end
  local hlA = cur and 1 - clamp((t - d.ends[5] - 0.1) / 0.2) or 0
  if hlA > 0 then
    local s = d.starts[cur] - 0.03
    local from = cur > 1 and rowY(cur - 1) or rowY(1)
    local hy = from + (rowY(cur) - from) * eOut(clamp((t - s) / 0.08))
    Grad("host", SX(4), SY(hy + 16), SX(w - 4), SY(hy), "HORIZONTAL", ACC, 0.26 * hlA, 0, -5)
    SRect("host", 4, hy, 2, 16, ACC, 0.85 * hlA, -4)
  end
  local bT = d.ends[5] + 0.1
  local fit = Fit(d, w)
  for i = 1, 5 do
    local o, n = d.st[i][1], d.st[i][2]
    local gain = n - o
    local ry, s0, s1 = rowY(i), d.starts[i], d.ends[i]
    local live, done = gain > 0 and t >= s0 - 0.03 and t < s1, gain > 0 and t >= s1
    local snT = t0 + 0.3 + (i - 1) * 0.06
    local su = clamp((t - snT) / 0.12)
    local dx = su < 1 and -30 * (1 - eBack(su)) or 0
    local dy = (done and t >= s1 + 0.12 and t < s1 + 0.22) and 3 * sin((t - s1 - 0.12) * 90) * (1 - (t - s1 - 0.12) / 0.1) or 0
    local ra = clamp(su / 0.4)
    if Due(KSN[i], snT) then Snd("LUTick" .. (i - 1)) end
    for p = 1, gain do if t >= s0 + (p - 1) * d.gap and not run.fired[TK[i][p]] then run.fired[TK[i][p]] = true; Snd("LUStrike" .. ((p + i - 1) % 2)) end end
    -- the biggest gain: lit hairlines on the sheet's sides beside its row, breathing every 1.5 s
    if i == d.big and t >= bT then
      local fa = (1 - c) * clamp((t - bT) / 0.2)
      local br = 0.5 + 0.5 * sin((t - bT) * pi * 2 / 1.5 - pi / 2)
      SRect("host", -1 + dx, ry - 6 + dy, 4, 28, CHR, (0.55 + 0.45 * br) * fa * ra, 1)
      SRect("host", w - 3 + dx, ry - 6 + dy, 4, 28, CHR, (0.55 + 0.45 * br) * fa * ra, 1)
      local la = (0.35 + 0.3 * br) * fa * ra
      Grad("host", SX(3 + dx), SY(ry + 17 + dy), SX(37 + dx), SY(ry - 1 + dy), "HORIZONTAL", ACC, la, 0, 0)
      Grad("host", SX(w - 37 + dx), SY(ry + 17 + dy), SX(w - 3 + dx), SY(ry - 1 + dy), "HORIZONTAL", ACC, 0, la, 0)
      mode = "ADD"
      Glow("host", SX(1 + dx), SY(ry + 8 + dy), (26 + 10 * br) * g.k, ACC, (0.6 + 0.4 * br) * fa * ra)
      Glow("host", SX(w - 1 + dx), SY(ry + 8 + dy), (26 + 10 * br) * g.k, ACC, (0.6 + 0.4 * br) * fa * ra)
      mode = "BLEND"
    end
    SText(STAT_NAMES[i], 8 + dx, ry + 12 + dy, 11 * fit.fs, live and LIVE or TXT, "LEFT", ra)
    -- the value counts point by point, each point a pop
    local v, since = o, 9
    if gain > 0 and t >= s0 then
      local kk = min(gain - 1, floor((t - s0) / d.gap))
      v = min(n, o + 1 + floor((t - s0) / d.gap)); since = t - (s0 + kk * d.gap)
    end
    local pop = (gain > 0 and t >= s0 and since < 0.12) and 1 + 0.3 * (1 - since / 0.12) or 1
    if d.st[i][3] then SText(tostring(v), fit.valR + dx, ry + 12 + dy, 13 * fit.fs, done and GG or live and VLIVE or WHITE, "RIGHT", ra, pop, true) end -- (unknown: only the gain)
    if done then
      local a = clamp((t - s1 - 0.12) / 0.15)
      local ay = -3 * sin(pi * clamp((t - s1 - 0.12) / 0.18))
      SArrow(fit.arrowX + dx, ry + 11 + ay + dy, 6 * fit.fs, GG, a * ra)
      local sl = clamp((t - s1) / 0.12)
      if Due(KSL[i], s1 + 0.12) then Snd("LUThud" .. (i - 1)) end
      SText("+" .. gain, fit.gainR + dx, ry + 12 + dy, 12 * fit.fs, GG, "RIGHT", min(1, 0.4 + sl) * ra, 1 + 0.8 * (1 - eIn(sl)), true)
    end
  end
  -- the finish: a slanted shine across the numbers
  local gu = (t - (T + 0.5)) / 0.4
  if Due("gl", T + 0.5) then Snd("LUGlint") end
  if gu > 0 and gu < 1 then
    local lo, hi = fit.valL - 4, w - 4
    local gx = lo - 4 + (hi - lo + 8) * eInOut(gu)
    local y1, y2 = rowY(1), rowY(5) + 16
    local xa, xb = gx + 10, gx - 10 -- from (xa, y1) to (xb, y2), clipped to x in lo .. hi (the numbers)
    local function at(x) return y1 + (y2 - y1) * (xa - x) / (xa - xb) end
    local ax, ay, bx2, by = xa, y1, xb, y2
    if ax > hi then ax, ay = hi, at(hi) end
    if bx2 < lo then bx2, by = lo, at(lo) end
    if ax > bx2 then mode = "ADD"; Line("host", SX(ax), SY(ay), SX(bx2), SY(by), 4 * g.k, CW, 0.45 * sin(gu * pi), nil, 5); mode = "BLEND" end
  end
  -- the talent point: one more row, a gold-edged "+1 Talent point" drops, squashes and stamps in
  if ext > 1 then
    local ty = H0 + 3
    SRect("host", 8, ty - 3, w - 16, 1, ACC, 0.28, -6)
    if t >= T - 0.12 then
      if Due("ts", T) then Snd("LUStamp"); P("flash", SX(w / 2), SY(ty + 10), g.k, { s = 60, life = 0.35, rgb = ACC, a = 0.6 }) end
      local age = t - T
      local uu = clamp((t - (T - 0.12)) / 0.12)
      local ddy = -20 * (1 - eIn(uu)) + ((age >= 0 and age < 0.1) and 1.5 * sin(age * 90) * (1 - age / 0.1) or 0)
      local sq = (age >= 0 and age < 0.14) and 1 - 0.14 * sin(age / 0.14 * pi) or 1
      local gl = age >= 0 and exp(-age * 3) or 0
      local sx = 1 + (1 - sq) * 0.4
      local cx, by = w / 2, ty + 20 + ddy -- (scaled about the row's bottom middle)
      local rw2, rh2 = (w - 12) * sx, 20 * sq
      SRect("host", cx - rw2 / 2, by - rh2, rw2, rh2, ACC, 0.12, -3)
      local lw2, la2 = 1 + gl, 0.45 + 0.5 * gl
      SRect("host", cx - rw2 / 2, by - rh2, rw2, lw2, ACC, la2, -2); SRect("host", cx - rw2 / 2, by - lw2, rw2, lw2, ACC, la2, -2)
      SRect("host", cx - rw2 / 2, by - rh2, lw2, rh2, ACC, la2, -2); SRect("host", cx + rw2 / 2 - lw2, by - rh2, lw2, rh2, ACC, la2, -2)
      if gl > 0.02 then mode = "ADD"; Glow("host", SX(cx), SY(by - rh2 / 2), 70 * g.k, ACC, 0.25 * gl); mode = "BLEND" end
      SText("+1 Talent point", cx, by - 5 * sq, 13, ACC, "CENTER", 1, sq, true)
    end
  end
  -- the growing (or closing) edge: a glowing 2 px gold line leading
  if u < 1 or c > 0 or (ext > 0 and ext < 27) then
    local ga = c > 0 and 1 - c or 1
    SRect("post", 2, hh - 2, w - 4, 2, ACC, ga, 2)
    mode = "ADD"
    Grad("post", SX(2), SY(hh + 2 / g.k), SX(w - 2), SY(hh - 10), "VERTICAL", ACC, 0.35 * ga, 0, 1)
    mode = "BLEND"
  end
  if g.alone then -- (on its own: the hairline closes the top too)
    SRect("host", 0, 0, w, 1, ACC, 0.55, 2)
  else -- the join: the frame's bottom edge covered where the sheet hangs from it
    SRect("post", 1, -1, w - 2, 3, CJN, 1, -8)
  end
end

---------------------------------------------------------------------------
-- The driver
---------------------------------------------------------------------------
local function Finish()
  run = nil
  ClearLP()
  if drv then drv:Hide() end
  if ov then Begin(); End(); clip:Hide(); ov:Hide() end
  local lv = LV()
  if lv and L.lvFaded then lv:SetAlpha(L.lvAlpha or 1); L.lvFaded = nil end
end
L.Stop = Finish

-- the cursor over the sheet (once it has moved since the sheet opened, and not while turning the camera)
local function Over()
  if not clip:IsShown() then return false end
  local cx, cy = GetCursorPosition()
  if not run.moved or (IsMouselooking and IsMouselooking()) then return false end
  local s = UIParent:GetEffectiveScale()
  cx, cy = cx / s - UIParent:GetLeft(), cy / s - UIParent:GetBottom()
  return cx >= g.sx and cx <= g.sx + g.sw and cy <= g.stop and cy >= g.stop - (H0 + 28) * g.k
end

local function Tick(_, dt)
  if not run then return Finish() end
  dt = min(dt, 0.05)
  run.t = run.t + dt
  local t = run.t
  -- the cursor moving (a hover only counts once it has moved since the moment began)
  local cx, cy = GetCursorPosition()
  if cx ~= run.cx or cy ~= run.cy then run.moved = true end
  -- hovering the sheet keeps it open (up to 10 s; the mouse passes through: checked by hand, like the popups)
  if t > CLOSE - 0.05 and t < CLOSE and run.data.sheet and (run.held or 0) < 10 and Over() then
    run.held = (run.held or 0) + dt; run.t = CLOSE - 0.05; t = run.t
  end
  if not Geo() then return Finish() end
  if g.alone and run.data.bars then -- (the frame went away mid-play: the sheet carries on alone)
    run.data.bars = false
    local lv = LV()
    if lv and L.lvFaded then lv:SetAlpha(L.lvAlpha or 1); L.lvFaded = nil end
  end
  if PF():GetFrameLevel() ~= run.pfLevel then Layer() end -- (clicking the frame raises it: stay above it)
  local ph = GetPhysicalScreenSize and select(2, GetPhysicalScreenSize())
  local uh = UIParent:GetHeight()
  px = (ph and uh and uh > 0) and ph / uh or 1
  Begin()
  local d = run.data
  if t >= 0.4 then Resolve(d) end
  if d.bars then
    if Due("charge", 0) then Snd("LUCharge") end
    if Due("blow", BLOW) then
      Snd("LUBlow")
      local S = g.S
      local b = g.body
      P("flash", (b.L + b.R) / 2, (b.B + b.T) / 2, S, { s = 160, life = 0.4, rgb = CL, a = 0.75 })
      for _ = 1, 22 do
        local a = rnd(0, 6.28)
        P("spark", rnd(b.L, b.R), rnd(b.B, b.T), S, { vx = cos(a) * rnd(120, 340), vy = sin(a) * rnd(120, 340), drag = 4, life = rnd(0.3, 0.55), s = 1.4 })
      end
      P("glint", g.lvx, g.lvy, S, { s = 11, life = 0.55 })
      P("glint", MX(278), MY(58), S, { s = 11, life = 0.55 })
    end
    ChargeDraw(t, dt)
    Gather(t)
    Embers(t, dt)
    Level(t)
    local lv = g.lv
    if lv then
      if t <= LVEND and not L.lvFaded then L.lvAlpha = lv:GetAlpha(); L.lvFaded = true; lv:SetAlpha(0)
      elseif t > LVEND and L.lvFaded then lv:SetAlpha(L.lvAlpha or 1); L.lvFaded = nil end
    end
  end
  if d.sheet then Sheet(t, dt) else clip:Hide() end
  DrawLP(dt)
  End()
  if t >= LENGTH and #LP == 0 then Finish() end
end

-- Play: data = { level, delta = { str, agi, sta, int, spi } (nil = read by difference), hpDelta, mpDelta, tal, snap,
-- bars = true (the whole moment) or false (the sheet again, reopened from the level number) }
local function Play(data)
  if run then Finish() end
  Frames()
  if not Geo() then return false end
  if g.alone then data.bars = false end -- (no frame to strike: the sheet alone)
  data.manaBar = (g.alone or (g.mp and g.mp.H > 0)) and (UnitPowerType("player") == 0 or data.forceMana)
  local cx, cy = GetCursorPosition()
  run = { t = data.bars and 0 or R0 - 0.2, fired = {}, data = data, hits = {}, pts = {}, cx = cx, cy = cy,
    bars = { { }, { }, n = 0 }, items = { {}, {} } }
  Geo() -- (again, now that run is set: finds the frame's border art)
  Layer()
  if data.bars then run.coins = MakeCoins() else run.coins = {} end
  ov:Show()
  if not drv then drv = CreateFrame("Frame"); drv:SetScript("OnUpdate", function(f, dt) -- (an error ends the moment once, the level number restored)
    local ok, err = pcall(Tick, f, dt)
    if not ok then Finish(); geterrorhandler()(err) end
  end) end
  drv:Show()
  return true
end

---------------------------------------------------------------------------
-- The game's level-ups, the snapshot they're compared with, the test, reopening
---------------------------------------------------------------------------
local snap
local function Snap()
  snap = { hp = num(UnitHealthMax("player")), mp = num(UnitPowerMax("player", 0)) }
  for i = 1, 5 do snap[i] = BaseStat(i) end
end
L.last = nil

function L.OnLevel(level, hpD, mpD, tal, _, str, agi, sta, int, spi)
  if type(level) ~= "number" or ns.Secret(level) then return end
  local data = { level = level, bars = true, sheet = true, snap = snap,
    delta = { num(str), num(agi), num(sta), num(int), num(spi) }, hpDelta = num(hpD), mpDelta = num(mpD), tal = num(tal) }
  if not data.tal or data.tal == 0 then data.tal = level >= 10 and 1 or 0 end -- (unverified on Forever: one point a level from 10)
  L.last = data
  C_Timer.After(LENGTH, Snap) -- (the next level is compared with this one, played or not)
  if ns.settings.noLevelUp then return end
  Play(data)
end

-- the test: one level-up with the page's gains (+2 +1 +2 +3 +2, a talent point, +59 health, +35 mana)
ns.AddAction("levelup", function()
  local lvl = UnitLevel("player") or 2
  local data = { level = lvl, bars = true, sheet = true, delta = { 2, 1, 2, 3, 2 }, hpDelta = 59, mpDelta = 35, tal = 1, test = true }
  L.last = data
  Play(data)
end)


-- clicking the level number reopens the sheet for the last level-up (out of combat): a hook on the player frame's own
-- click, so the frame still targets you and its menu and tooltip are untouched
local function OverLevel()
  local lv = _G.PlayerLevelText
  local r = lv and lv:IsVisible() and Rect4(lv)
  if not r then return false end
  local s = UIParent:GetEffectiveScale()
  local cx, cy = GetCursorPosition()
  cx, cy = cx / s, cy / s
  return cx >= r.L - 4 and cx <= r.R + 4 and cy >= r.B - 4 and cy <= r.T + 4
end
local hooked
local function Hot()
  if hooked or not PlayerFrame then return end
  hooked = true
  PlayerFrame:HookScript("OnClick", function(_, btn) -- (after the frame's own click: targeting yourself still works)
    local d = L.last
    if btn ~= "LeftButton" or not d or ns.settings.noLevelUp or InCombatLockdown() or not OverLevel() then return end
    local r = {} -- (the same gains as the ding showed: its resolved values, not read again)
    for k2, v in pairs(d) do r[k2] = v end
    r.bars = false
    Play(r)
  end)
end

ns.OnInit(function()
  ns:RegisterEvents("PLAYER_ENTERING_WORLD")
  L.Size()
  local prev = ns.PLAYER_ENTERING_WORLD
  ns.PLAYER_ENTERING_WORLD = function(self, ...) if prev then prev(self, ...) end; C_Timer.After(2, Snap); Hot() end
end)
