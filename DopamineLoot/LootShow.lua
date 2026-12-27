-- Dopamine Loot, the new popup (1.7.0, being built): a landing (Landing.lua) brings the item in, then its name and
-- one line about it show below. Look so far: Field notes, without its hover. On with settings.newPopup (Core.lua);
-- which landing plays comes from the theme or the pick for its rarity (Themes.lua). Gray and white loot keeps the popup from Popup.lua.
-- Everything moves by hand in one OnUpdate: 3D models don't follow animation groups.
local _, ns = ...

local MEDIA = "Interface\\AddOns\\DopamineLoot\\Media\\"
local DIR = "Interface\\AddOns\\DopamineLoot\\Landings\\"
local max, min, sin, exp, pi = math.max, math.min, math.sin, math.exp, math.pi

-- UI units per mockup pixel at the default Size. The mockup's own share of the screen (768 / 720) was too big in game:
-- it reached the quest tracker (user, 2026-12-27)
local PER_PX = 0.71
local function Scale() return PER_PX * ns.PopupScale() / 0.8 end
local OUT_T, HOVER_MAX, MAX_WAITING = 0.8, 10, 12
local READY_WAIT = 1 -- seconds the pictures and the model get to load before it plays anyway

---------------------------------------------------------------------------
-- The 3D item. Sizes come from the model's own box, measured by a hidden scene, so a dagger, a two-hander and a
-- shield sit evenly (docs/popups.md, "Item sizes"). Shares of a two-hander's height; the width it may take.
---------------------------------------------------------------------------
local KINDS = {
  twohand = { 1, 0.6 }, onehand = { 0.88, 0.55 }, fist = { 0.88, 0.55 }, dagger = { 0.72, 0.5 }, ranged = { 0.88, 0.65 },
  crossbow = { 0.66, 0.75 }, wand = { 0.66, 0.45 }, shield = { 0.72, 0.72 }, offhand = { 0.6, 0.6 }, shoulder = { 0.5, 0.65 },
}
local BY_SLOT = {
  INVTYPE_2HWEAPON = "twohand", INVTYPE_WEAPON = "onehand", INVTYPE_WEAPONMAINHAND = "onehand",
  INVTYPE_WEAPONOFFHAND = "onehand", INVTYPE_RANGED = "ranged", INVTYPE_RANGEDRIGHT = "ranged",
  INVTYPE_THROWN = "dagger", INVTYPE_SHIELD = "shield", INVTYPE_HOLDABLE = "offhand", INVTYPE_SHOULDER = "shoulder",
}
local function Kind(item)
  local class, sub = select(6, C_Item.GetItemInfoInstant(item.id))
  if class == 2 and sub == 13 then return "fist" end
  if class == 2 and sub == 15 then return "dagger" end
  if class == 2 and sub == 19 then return "wand" end
  if class == 2 and sub == 18 then return "crossbow" end
  return BY_SLOT[item.equipLoc or ""]
end

local scene
local function Box(actor, method)
  local fn = actor[method]
  if not fn then return end
  local ok, a, b, c, d, e, f = pcall(fn, actor)
  if not ok then return end
  if type(a) == "table" and type(b) == "table" then a, b, c, d, e, f = a.x, a.y, a.z, b.x, b.y, b.z end
  if type(f) ~= "number" then return end
  local x, y, z = d - a, e - b, f - c
  -- (a box not filled in yet can hold anything; only sizes an item can have count, and NaN fails every test)
  if not (x >= 0 and y >= 0 and z >= 0 and max(x, y, z) > 0.05 and max(x, y, z) < 20) then return end
  return x, y, z, (c + f) / 2
end

-- How it stands: pitch, facing, height and width in the model's units, and how far below its frame's middle it is drawn
local function Stand(kind, x, y, z, mid, maxMid)
  local half = pi / 2
  local low = (maxMid or mid) - mid
  if kind == "shield" then return 0, half * 3, z, x, low end
  if kind == "shoulder" then return 0, half, z, x, low end
  if kind == "twohand" or kind == "onehand" or kind == "dagger" then
    -- These always lie along x. One whose box is nearly as wide as it is long has an effect around it (flames) that
    -- the box counts too, like Teebu's Blazing Longsword: go by its length alone, or it comes out tiny, tip to you
    local wide = max(y, z)
    return half, half, x, wide > x * 0.75 and 0 or wide, low
  end
  if z >= x and z >= y then return 0, half, z, x, low end -- already upright (fist weapons)
  if kind == "crossbow" then return half, 0, x, y, low end -- arms spread
  return half, half, x, max(y, z), low -- point down
end

local function Create()
  local p = CreateFrame("Frame", nil, UIParent)
  p:SetSize(2, 2)
  p:SetFrameStrata("HIGH")
  p:EnableMouse(false)
  p.landing = ns.CreateLanding(p)

  p.model = CreateFrame("PlayerModel", nil, p)
  p.model:Hide()
  p.model:SetScript("OnModelLoaded", function() if p.item and p.pose then p:Pose() end end)

  -- no 3D model: its icon on a card with the rarity's edge
  p.card = CreateFrame("Frame", nil, p)
  p.card.edge = p.card:CreateTexture(nil, "BACKGROUND")
  p.card.edge:SetAllPoints()
  p.card.icon = p.card:CreateTexture(nil, "ARTWORK")
  p.card.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
  p.card:Hide()

  -- the white heat on the item as it lands: soft light in front of it (the game can't tint a model)
  local f = CreateFrame("Frame", nil, p)
  p.front = f
  f:SetSize(2, 2)
  p.heat = {}
  for i = 1, 2 do
    local t = f:CreateTexture(nil, "ARTWORK", nil, i)
    t:SetTexture(MEDIA .. "Glow")
    t:SetBlendMode("ADD")
    t:Hide()
    p.heat[i] = t
  end

  -- the words: a breath of shade, the name (it burns in from the left), one line under it
  local w = CreateFrame("Frame", nil, p)
  w:SetSize(2, 2)
  p.words = w
  p.shade = w:CreateTexture(nil, "BACKGROUND")
  p.shade:SetTexture(MEDIA .. "Glow")
  p.shade:SetVertexColor(0.015, 0.015, 0.03)
  p.names = {} -- one or two lines, each in a frame that widens as the name burns in
  for i = 1, 2 do
    local clip = CreateFrame("Frame", nil, w)
    clip:SetClipsChildren(true)
    local t = clip:CreateFontString(nil, "ARTWORK")
    t:SetFont(ns.TITLE_FONT, 21, "") -- (text without a font is an error)
    t:SetShadowOffset(1, -1)
    t:SetShadowColor(0, 0, 0, 0.9)
    t:SetPoint("LEFT", 8, 0)
    p.names[i] = { clip = clip, text = t, w = 0 }
  end
  p.fuse = w:CreateTexture(nil, "OVERLAY")
  p.fuse:SetTexture(MEDIA .. "Glow")
  p.fuse:SetBlendMode("ADD")
  p.fuse:SetVertexColor(1, 0.75, 0.35)
  p.line = w:CreateFontString(nil, "ARTWORK")
  p.line:SetFont(STANDARD_TEXT_FONT, 13, "")
  p.line:SetShadowOffset(1, -1)
  p.line:SetTextColor(1, 0.96, 0.88)

  -- It lives on the screen, or in the settings page's preview box
  function p:Home(parent, strata, base)
    self:SetParent(parent)
    self:SetFrameStrata(strata)
    self:SetFrameLevel(base)
    self.landing:SetLevels(base + 1, base + 30) -- (a landing uses a handful of levels on each side)
    self.model:SetFrameLevel(base + 20)
    self.card:SetFrameLevel(base + 20)
    self.front:SetFrameLevel(base + 21)
    self.words:SetFrameLevel(base + 60)
    for _, l in ipairs(self.names) do l.clip:SetFrameLevel(base + 61) end
  end

  -- Before its moment the model waits past the edge of the screen: it has to be shown to load, and see-through
  -- alone doesn't hide it (in game the weapon stood there from the start)
  function p:ParkModel()
    local m = self.model
    self.lastAlpha = nil
    m:SetSize(200, 200)
    m:ClearAllPoints()
    m:SetPoint("BOTTOMRIGHT", UIParent, "TOPLEFT", -100, 100)
  end

  -- Load the item's model. Until it is measured the popup waits (Update)
  function p:LoadModel()
    local item, m = self.item, self.model
    self.pose, self.kind, self.actorAge = nil, Kind(item), nil
    self.mode = self.kind and m.SetItem and "loading" or "card"
    if self.mode == "card" then return end
    self:ParkModel()
    m:Show()
    m:ClearModel()
    if not pcall(m.SetItem, m, item.id) then self.mode = "card" end
  end

  -- loading -> measuring -> model, or card when either takes too long
  function p:CheckModel()
    local m = self.model
    if self.mode == "loading" then
      local file = m.GetModelFileID and m:GetModelFileID()
      if not file or file == 0 then return end
      if not scene then
        scene = CreateFrame("ModelScene", nil, UIParent) -- tiny but shown: a hidden one may never load its models
        scene:SetSize(4, 4)
        scene:SetPoint("BOTTOMRIGHT")
      end
      if not self.actor then
        local ok, a = pcall(scene.CreateActor, scene)
        self.actor = ok and a or nil
      elseif self.actor.ClearModel then
        self.actor:ClearModel() -- (or the last item's size could be read again)
      end
      if not self.actor or not pcall(self.actor.SetModelByFileID, self.actor, file) then self.mode = "card"; return end
      self.mode, self.measured = "measuring", GetTime()
    elseif self.mode == "measuring" then
      local there = not self.actor.IsLoaded or self.actor:IsLoaded()
      local x, y, z, mid
      if there then x, y, z, mid = Box(self.actor, "GetActiveBoundingBox") end
      if not x then
        if GetTime() - self.measured > 0.5 then self.mode = "card" end
        return
      end
      local _, _, _, maxMid = Box(self.actor, "GetMaxBoundingBox")
      if maxMid and math.abs(maxMid - mid) > 1 then self.mode = "card"; return end -- it would be drawn out of view
      local pitch, facing, h, w, low = Stand(self.kind, x, y, z, mid, maxMid)
      local k = KINDS[self.kind]
      -- the item's height as a share of a two-hander's, unless its width runs out first
      local per = min(k[1] / h, k[2] / w)
      self.pose = { pitch = pitch, facing = facing, tall = h * per, per = per, low = low }
      self.mode = "model"
      self:Pose()
    end
  end

  -- What doesn't change while it plays. The frame is a square twice a two-hander's height; a frame 170 high shows
  -- 35 units a yard at camera setting 2 (measured on 1.60.1), and that grows with the frame
  function p:Pose()
    local m, o = self.model, self.pose
    m:SetPosition(0, 0, 0)
    if m.SetPitch then m:SetPitch(o.pitch) end
    if not self.ownLight and m.GetLight then
      local ok, _, light = pcall(m.GetLight, m)
      if ok and type(light) == "table" then self.ownLight = light end
    end
    -- set once: only the frame grows and shrinks with the item (a camera that follows along jitters)
    m:SetCamDistanceScale(2 * 35 * 2 / 170 / o.per)
  end

  return p
end

local HOT = 3 -- light strength when it is white-hot; about 1 is normal
local function Light(p, r, g, b, k)
  if (p.lit or 0) < 0.01 and k < 0.01 then return end
  p.lit = k
  local own, m = p.ownLight, p.model
  if not own or not m.SetLight then return end
  local L = p.light
  if not L then
    if not (CreateVector3D and CreateColor) then return end
    L = { omnidirectional = own.omnidirectional or false, point = own.point or CreateVector3D(-1, 1, -1),
      ambientColor = CreateColor(1, 1, 1), diffuseColor = CreateColor(1, 1, 1) }
    p.light = L
  end
  local function Mix(c, to)
    local cr, cg, cb = 1, 1, 1
    if type(c) == "table" and c.r then cr, cg, cb = c.r, c.g, c.b end
    to:SetRGB(cr + (r - cr) * k, cg + (g - cg) * k, cb + (b - cb) * k)
  end
  Mix(own.ambientColor, L.ambientColor)
  Mix(own.diffuseColor, L.diffuseColor)
  local a, d = own.ambientIntensity or 0.7, own.diffuseIntensity or 0.8
  L.ambientIntensity, L.diffuseIntensity = a + (HOT - a) * k, d + (HOT - d) * k
  pcall(m.SetLight, m, true, L)
end

-- Put the item where the landing has it this frame
local function PlaceItem(p, x, y, h, turn, _, light, alpha, glow, r, g, b)
  if not x then
    p:ParkModel()
    p.card:Hide()
    for _, t in ipairs(p.heat) do t:Hide() end
    return
  end
  local ground = y - h / 2 -- every item stands on the line the mockup's sword stands on
  local tall = h
  if p.mode == "model" then
    local o, m = p.pose, p.model
    tall = h * o.tall
    if alpha ~= p.lastAlpha then
      p.lastAlpha = alpha
      m:SetAlpha(alpha)
      if m.SetModelAlpha then m:SetModelAlpha(alpha) end
    end
    m:SetSize(h * 2, h * 2)
    m:ClearAllPoints()
    m:SetPoint("CENTER", p, "CENTER", x, ground + tall / 2 + o.low * o.per * h)
    m:SetFacing(o.facing + turn)
    Light(p, r, g, b, min(1, glow))
  else
    tall = h * 0.6
    local c = p.card
    c:Show()
    c:SetAlpha(alpha)
    c:SetSize(max(1, tall * max(0.2, math.abs(math.cos(turn)))), tall)
    c:SetPoint("CENTER", p, "CENTER", x, ground + tall / 2)
    c.icon:ClearAllPoints()
    c.icon:SetPoint("TOPLEFT", 2, -2)
    c.icon:SetPoint("BOTTOMRIGHT", -2, 2)
  end
  -- a wide soft glow in its color, a smaller white one in the middle
  for i, t in ipairs(p.heat) do
    local a = min(1, glow * (i == 1 and 0.9 or 0.8)) * alpha
    t:SetShown(a > 0.01)
    if a > 0.01 then
      local s = i == 1 and 1 or 0.6
      t:SetSize(tall * 0.95 * s, tall * 1.5 * s)
      t:SetPoint("CENTER", p, "CENTER", x, ground + tall / 2)
      if i == 1 then t:SetVertexColor(r, g, b, a) else t:SetVertexColor(1, 1, 1, a) end
    end
  end
  p.ground, p.groundX = ground, x
end

---------------------------------------------------------------------------
-- The words
---------------------------------------------------------------------------
local UP, DOWN = "|T" .. MEDIA .. "TriUp:9:9:0:0:32:32:0:32:0:32:112:224:104|t", "|T" .. MEDIA .. "TriDown:9:9:0:0:32:32:0:32:0:32:255:104:88|t"
local SLOTS = {
  INVTYPE_HEAD = { 1 }, INVTYPE_NECK = { 2 }, INVTYPE_SHOULDER = { 3 }, INVTYPE_CHEST = { 5 }, INVTYPE_ROBE = { 5 },
  INVTYPE_WAIST = { 6 }, INVTYPE_LEGS = { 7 }, INVTYPE_FEET = { 8 }, INVTYPE_WRIST = { 9 }, INVTYPE_HAND = { 10 },
  INVTYPE_FINGER = { 11, 12 }, INVTYPE_TRINKET = { 13, 14 }, INVTYPE_CLOAK = { 15 }, INVTYPE_WEAPON = { 16 },
  INVTYPE_2HWEAPON = { 16 }, INVTYPE_WEAPONMAINHAND = { 16 }, INVTYPE_WEAPONOFFHAND = { 17 }, INVTYPE_SHIELD = { 17 },
  INVTYPE_HOLDABLE = { 17 }, INVTYPE_RANGED = { 18 }, INVTYPE_RANGEDRIGHT = { 18 }, INVTYPE_THROWN = { 18 },
}
local function Dps(link)
  local fn = C_Item.GetItemStats or GetItemStats
  if not fn then return end
  local ok, stats = pcall(fn, link)
  local v = ok and type(stats) == "table" and stats.ITEM_MOD_DAMAGE_PER_SECOND_SHORT
  return type(v) == "number" and v > 0 and v or nil
end
local function ItemLevel(link)
  local ok, _, _, _, ilvl = pcall(C_Item.GetItemInfo or GetItemInfo, link)
  return ok and type(ilvl) == "number" and ilvl > 1 and ilvl or nil
end
-- "53.8 dps" for a weapon, "item level 60" for other gear, with a triangle and the difference to what you wear
local function Line(item)
  local slots = SLOTS[item.equipLoc or ""]
  if not slots or not item.link then return item.typeText or "" end
  local value, read, text = Dps(item.link), Dps, "%.1f dps"
  if not value then value, read, text = ItemLevel(item.link), ItemLevel, "item level %d" end
  if not value then return item.typeText or "" end
  local worn
  for _, s in ipairs(slots) do -- two rings or trinkets: against the weaker one
    local link = GetInventoryItemLink("player", s)
    local v = link and read(link)
    if v and (not worn or v < worn) then worn = v end
  end
  local s = text:format(value)
  local d = worn and value - worn or 0
  if math.abs(d) >= 0.05 then
    s = s .. "   " .. (d > 0 and UP or DOWN) .. (read == Dps and " %.1f" or " %d"):format(math.abs(d))
  end
  return s
end

local NAME_PX = { [2] = 21, [3] = 22.5, [4] = 24, [5] = 26 }
local function SetWords(p)
  local item, k = p.item, p.wk
  local r, g, b = ns.QualityColor(item.quality)
  p.r, p.g, p.b = r, g, b
  local size = (NAME_PX[item.quality] or 21) * k
  local name = (item.name or "") .. ((item.count or 1) > 1 and " x" .. item.count or "")
  local one, two = p.names[1], p.names[2]
  local function Fit(line, text, px)
    line.text:SetFont(ns.TITLE_FONT, px, "")
    line.text:SetText(text)
    line.w = text ~= "" and line.text:GetStringWidth() or 0
  end
  Fit(one, name, size)
  Fit(two, "", size)
  if one.w > 236 * k then -- too wide: two lines, split at the space nearest the middle
    local at, mid = nil, #name / 2
    for i in name:gmatch("() ") do if not at or math.abs(i - mid) < math.abs(at - mid) then at = i end end
    local first, second = at and name:sub(1, at - 1) or name, at and name:sub(at + 1) or ""
    repeat
      Fit(one, first, size)
      Fit(two, second, size)
      size = size - 1
    until max(one.w, two.w) <= 236 * k or size < 14 * k
  end
  p.nameW, p.lineH = max(one.w, two.w), one.text:GetStringHeight()
  p.lines = two.w > 0 and 2 or 1
  p.line:SetFont(STANDARD_TEXT_FONT, 13 * k, "")
  p.line:SetText(Line(item))
  p.burn = min(1.1, max(0.6, (one.w + two.w) / k / 420)) -- seconds it takes to burn in
  p.words:Hide()
end

local function EaseInOut(t) t = min(1, max(0, t)); return t * t * (3 - 2 * t) end
local function Words(p, n) -- n: seconds since the name started
  if n < 0 or not p.ground then return end
  local k, w = p.wk, p.words
  if not w:IsShown() then
    w:Show()
    w:ClearAllPoints()
    w:SetPoint("CENTER", p, "CENTER", p.groundX, p.ground - 22 * k)
    for i, l in ipairs(p.names) do
      l.y = -(i - 1) * p.lineH
      l.clip:ClearAllPoints()
      l.clip:SetPoint("LEFT", w, "CENTER", -l.w / 2 - 8, l.y)
      l.clip:SetHeight(p.lineH + 12)
    end
    p.line:ClearAllPoints()
    p.line:SetPoint("CENTER", w, "CENTER", 0, -(p.lines - 0.5) * p.lineH - 9 * k)
    p.shade:ClearAllPoints()
    p.shade:SetPoint("CENTER", w, "CENTER", 0, -8 * k - (p.lines - 1) * p.lineH / 2)
    p.shade:SetSize(max(p.nameW, p.line:GetStringWidth()) + 110 * k, 110 * k + (p.lines - 1) * p.lineH)
  end
  p.shade:SetAlpha(0.55 * EaseInOut(n / 0.5))
  local lit = min(1, n / p.burn)
  -- hot while it burns, then it cools to the rarity's color
  local hot = lit < 1 and 1 or max(0, 1 - (n - p.burn) / 0.6)
  local cr, cg, cb = p.r + (1 - p.r) * hot * 0.8, p.g + (0.92 - p.g) * hot * 0.8, p.b + (0.62 - p.b) * hot * 0.8
  local at = (p.names[1].w + p.names[2].w) * lit -- how far along the words the flame is
  p.fuse:SetShown(lit < 1)
  for _, l in ipairs(p.names) do
    l.text:SetTextColor(cr, cg, cb)
    l.clip:SetShown(l.w > 0 and at > 0)
    l.clip:SetWidth(max(1, 8 + min(l.w, max(0, at)) + (at >= l.w and 8 or 0)))
    if lit < 1 and at >= 0 and at < l.w then
      local s = (30 + 6 * sin(n * 47)) * k
      p.fuse:SetSize(s, s)
      p.fuse:SetPoint("CENTER", w, "CENTER", -l.w / 2 + at, l.y)
    end
    at = at - l.w
  end
  p.line:SetAlpha(EaseInOut((n - p.burn * 0.85) / 0.3))
end

---------------------------------------------------------------------------
-- Showing one: wait for its pictures and model, play, hold, fade. One at a time; the rest wait their turn.
---------------------------------------------------------------------------
local popup, waiting, lastTake = nil, {}, {}
local driver = CreateFrame("Frame")

-- (takes of a landing's sound play at random, never the same twice in a row)
local function PlayTake(id)
  if ns.settings.noSound then return end
  local n, last = ns.LandingTakes(id), lastTake[id]
  local i = math.random(last and n > 1 and n - 1 or n)
  if last and n > 1 and i >= last then i = i + 1 end
  lastTake[id] = i
  PlaySoundFile(DIR .. id .. "-" .. i .. ".ogg", ns.settings.soundChannel or "SFX")
end

-- The spot (the item's middle): where the popups start if you moved them, else the position picked. The default is where
-- the mockup had it, right of you and above the middle. Share of the width, units added, units from the bottom or top
local SPOTS = {
  midright = { 0.5, 210, -245 }, upleft = { 0.24, 0, -245 }, upper = { 0.5, 0, -260 }, top = { 0.5, 0, -205 }, bottom = { 0.5, -160, 300 },
}
local function Place(p)
  p:ClearAllPoints()
  if p.item.box then p:SetPoint("CENTER", p.item.box, "CENTER", 0, 14); return end
  local W, H = UIParent:GetWidth(), UIParent:GetHeight()
  local spot = SPOTS[ns.settings.popupPos or ""] or SPOTS.midright
  local x, y = W * spot[1] + spot[2], spot[3] < 0 and H + spot[3] or spot[3]
  if ns.settings.popupPos == "custom" and ns.PopupAnchor then
    local ax, ay = ns.PopupAnchor()
    if ax then x, y = ax, ay end
  end
  p:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x, y)
end

local PREVIEW_K = 0.52 -- the settings preview: units per mockup pixel
local function Start(item)
  local p = popup or Create()
  popup = p
  p.item, p.k, p.t, p.wait, p.out, p.held, p.hover = item, item.box and PREVIEW_K or Scale(), nil, 0, nil, 0, false
  p.wk = max(p.k, item.box and 0.66 or 0) -- the words: readable in the small preview too
  p.ground, p.hold = nil, ns.HoldTime(item.quality)
  p.id = item.landing or ns.LandingFor(item.quality)
  if item.box then p:Home(item.box, item.box:GetFrameStrata(), item.box:GetFrameLevel() + 2)
  else p:Home(UIParent, item.test and "DIALOG" or "HIGH", 5) end -- (a test shows above the settings window)
  Place(p)
  p:SetAlpha(1)
  p:Show()
  p.landing:Load(p.id, p.k)
  p.card.icon:SetTexture(item.icon)
  p.card.edge:SetColorTexture(ns.QualityColor(item.quality))
  p:LoadModel()
  SetWords(p)
  PlaceItem(p)
end

local function Stop(p)
  p.landing:Clear()
  p.model:ClearModel()
  p.model:Hide()
  if ns.Tooltip():IsOwned(p) then ns.Tooltip():Hide() end
  p.item = nil
  p:Hide()
end

-- Is the cursor on the item or its words? (by hand: clicks pass through to the world)
local function Over(p)
  if not p.ground or (IsMouselooking and IsMouselooking()) then return false end
  local cx, cy = GetCursorPosition()
  local s = p:GetEffectiveScale()
  local px, py = p:GetCenter()
  local dx, dy = cx / s - px - p.groundX, cy / s - py - p.ground
  return math.abs(dx) < max(60 * p.k, p.nameW / 2) and dy > -60 * p.k and dy < 150 * p.k
end

local function Update(_, dt)
  local p = popup
  dt = min(dt, 0.1)
  if not p or not p.item then
    local nextItem = table.remove(waiting, 1)
    if nextItem then Start(nextItem) else driver:SetScript("OnUpdate", nil) end
    return
  end
  if p.mode == "loading" or p.mode == "measuring" then p:CheckModel() end
  if not p.t then
    p.wait = p.wait + dt
    local made = p.landing:Prepare()
    local ready = made and p.landing:Ready() and (p.mode == "model" or p.mode == "card")
    if not ready and p.wait < READY_WAIT then return end
    if p.mode ~= "model" then p.mode = "card"; p.model:Hide() end
    p.t = 0
    if p.item.still then p.t = p.landing:NameTime() + 2.5 elseif not p.item.quiet then PlayTake(p.id) end
  else
    p.t = p.t + dt
  end
  p.landing:Draw(p.t)
  PlaceItem(p, p.landing:Item())
  local at = p.landing:NameTime()
  Words(p, p.t - at)
  if p.t > at and not p.out and not p.item.box and not p.item.still then -- (a preview stays until the page closes or plays another)
    local over = Over(p)
    if over ~= p.hover then
      p.hover = over
      if over and p.item.link then
        ns.Tooltip():SetOwner(p, "ANCHOR_NONE")
        ns.Tooltip():SetPoint("TOPLEFT", p, "CENTER", 130 * p.k, 40 * p.k)
        ns.Tooltip():SetHyperlink(p.item.link)
        ns.Tooltip():Show()
      elseif ns.Tooltip():IsOwned(p) then
        ns.Tooltip():Hide()
      end
    end
    if p.hover then p.held = p.held + dt end
    if not p.hover or p.held > HOVER_MAX then p.hold = p.hold - dt end -- hovering keeps it, for a while
    if p.hold <= 0 then
      p.out = 0
      if ns.Tooltip():IsOwned(p) then ns.Tooltip():Hide() end
    end
  end
  if p.out then
    p.out = p.out + dt
    p:SetAlpha(max(0, 1 - p.out / OUT_T))
    if p.out >= OUT_T then Stop(p) end
  end
end

-- Does this item get the new popup? (Popup.lua asks; in a fight and for compact ones the old popups stay)
function ns.WantsNewPopup(item)
  if (item.quality or 1) < 2 then return false end
  if item.newPopup then return true end
  if not ns.settings.newPopup then return false end
  if InCombatLockdown() and ns.settings.popupCombat ~= "same" then return false end -- (one line, or it waits: Popup.lua)
  if item.test then return not item.compact end
  return not ns.PopupCompact(item)
end

function ns.ShowNewPopup(item)
  if popup and popup.item and (item.test or popup.item.box) then -- a test doesn't wait for the one on screen
    Stop(popup)
    if item.test then wipe(waiting) end
  end
  if #waiting >= MAX_WAITING then table.remove(waiting, 1) end
  waiting[#waiting + 1] = item
  driver:SetScript("OnUpdate", Update)
end

function ns.NewPopupBusy() return popup and popup.item and not popup.item.box or #waiting > 0 end

-- The settings page: play an item in its preview box with the landing your settings pick (quiet: no sound)
function ns.PreviewNewPopup(item, box, quiet)
  local d = {}
  for k, v in pairs(item) do d[k] = v end
  d.box, d.quiet, d.test, d.newPopup = box, quiet, true, true
  ns.ShowNewPopup(d)
end
-- While the Size slider is held: a popup already settled, no sound, that follows the size and goes when it's let go
function ns.StillPopup(item)
  local d = {}
  for k, v in pairs(item) do d[k] = v end
  d.still, d.test, d.newPopup = true, true, true
  return d
end
function ns.ResizeNewPopup()
  local p = popup
  if not (p and p.item and p.item.still) then return end
  p.k = Scale()
  p.wk, p.landing.k, p.landing.f = p.k, p.k, nil
  SetWords(p)
end
function ns.LetGoNewPopup()
  if waiting[1] and waiting[1].still then wipe(waiting) end
  if popup and popup.item and popup.item.still then popup.out = 0 end
end
function ns.StopPreview()
  if waiting[1] and waiting[1].box then wipe(waiting) end
  if popup and popup.item and popup.item.box then Stop(popup) end
end
