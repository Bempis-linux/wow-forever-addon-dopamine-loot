-- Dopamine Loot, the new popup (1.7.0, being built): a landing (Landing.lua) brings the item in, then its
-- style (PopupStyles/) shows its name and one line, and opens with what it changes for you when you point at it. On with settings.newPopup (Core.lua);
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
    return half, half, x, wide > x * 0.75 and x * 0.2 or wide, low
  end
  if z >= x and z >= y then return 0, half, z, x, low end -- already upright (fist weapons)
  if kind == "crossbow" then return half, 0, x, y, low end -- arms spread
  return half, half, x, max(y, z), low -- point down
end

-- An item's model: loading, measuring, posing and lighting it. Its owner has item, model (a PlayerModel) and gets these
-- functions; mode says how far it is (the clothes rail in LookRail.lua hangs its pieces with them too)
local Item3D = {}
ns.Item3D = Item3D

-- Before its moment the model waits past the edge of the screen: it has to be shown to load, and see-through
-- alone doesn't hide it (in game the weapon stood there from the start)
function Item3D:ParkModel()
  local m = self.model
  self.lastAlpha = nil
  m:SetSize(200, 200)
  m:ClearAllPoints()
  m:SetPoint("BOTTOMRIGHT", UIParent, "TOPLEFT", -100, 100)
end

-- Load the item's model. Until it is measured the popup waits (Update)
function Item3D:LoadModel()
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
function Item3D:CheckModel()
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
    self.pose = { pitch = pitch, facing = facing, tall = h * per, half = w * per / 2, per = per, low = low }
    self.mode = "model"
    self:Pose()
  end
end

-- What doesn't change while it plays. The frame is a square twice a two-hander's height; a frame 170 high shows
-- 35 units a yard at camera setting 2 (measured on 1.60.1), and that grows with the frame
function Item3D:Pose()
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

local HOT = 3 -- light strength when it is white-hot; about 1 is normal
function Item3D:Shine(r, g, b, k)
  local p = self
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

local function Create()
  local p = CreateFrame("Frame", nil, UIParent)
  p:SetSize(2, 2)
  p:SetFrameStrata("HIGH")
  p:EnableMouse(false)
  p.stage = CreateFrame("Frame", nil, p) -- the landing and the item: a style may move them aside
  p.stage:SetSize(2, 2)
  p.stage:SetPoint("CENTER")
  p.landing = ns.CreateLanding(p.stage)
  p.back, p.over = ns.NewPenCanvas(p), ns.NewPenCanvas(p) -- the style's drawing behind the item and in front of everything

  p.model = CreateFrame("PlayerModel", nil, p.stage)
  p.model:Hide()
  p.model:SetScript("OnModelLoaded", function() if p.item and p.pose then p:Pose() end end)

  -- no 3D model: its icon on a card with the rarity's edge
  p.card = CreateFrame("Frame", nil, p.stage)
  p.card.edge = p.card:CreateTexture(nil, "BACKGROUND")
  p.card.edge:SetAllPoints()
  p.card.icon = p.card:CreateTexture(nil, "ARTWORK")
  p.card.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
  p.card:Hide()

  -- the white heat on the item as it lands: soft light in front of it (the game can't tint a model)
  local f = CreateFrame("Frame", nil, p.stage)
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

  -- It lives on the screen, or in the settings page's preview box
  function p:Home(parent, strata, base)
    self:SetParent(parent)
    self:SetFrameStrata(strata)
    self:SetFrameLevel(base)
    -- a plain landing's light plays over the style's paper; an Epic's or Legendary's big burst stays behind it
    ns.Pen.SetLevel(self.back, base + (self.item.quality >= 4 and not ns.LANDING_OVER[self.id] and 30 or 1))
    self.stage:SetFrameLevel(base)
    self.landing:SetLevels(base + 15, base + 60)
    self.model:SetFrameLevel(base + 50)
    self.card:SetFrameLevel(base + 50)
    self.front:SetFrameLevel(base + 51)
    ns.Pen.SetLevel(self.over, base + 75)
  end
  for name, fn in pairs(Item3D) do p[name] = fn end
  return p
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
    m:SetPoint("CENTER", p.stage, "CENTER", x, ground + tall / 2 + o.low * o.per * h)
    m:SetFacing(o.facing + turn)
    p:Shine(r, g, b, min(1, glow))
  else
    tall = h * 0.6
    local c = p.card
    c:Show()
    c:SetAlpha(alpha)
    c:SetSize(max(1, tall * max(0.2, math.abs(math.cos(turn)))), tall)
    c:SetPoint("CENTER", p.stage, "CENTER", x, ground + tall / 2)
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
      t:SetPoint("CENTER", p.stage, "CENTER", x, ground + tall / 2)
      if i == 1 then t:SetVertexColor(r, g, b, a) else t:SetVertexColor(1, 1, 1, a) end
    end
  end
  p.ground, p.groundX = ground, x
end

---------------------------------------------------------------------------
-- The style (PopupStyles/): laid out once the item is measured, round the place where the landing leaves it
---------------------------------------------------------------------------
local SLIM = { twohand = true, onehand = true, dagger = true, ranged = true, wand = true }
local function Dress(p)
  local S, item = p.S, p.item
  local _, y, h = p.landing:RestItem()
  local scale = S.scale or 1
  h, y = h * scale, y * scale
  local real = p.mode == "model"
  local tall, half = h * 0.6, h * 0.3 -- (the icon's card)
  if real then tall, half = h * p.pose.tall, h * p.pose.half end
  local sub = real and SLIM[p.kind] and select(7, C_Item.GetItemInfoInstant(item.id))
  ns.Pen.Measure(p.k)
  p.P = ns.StyleKit.Make(S, item, { q = min(5, item.quality), id = p.id, foot = y + h / 2, tall = tall, half = half, h = h,
    model = real, slim = real and SLIM[p.kind] or false, wide = sub == 0 or sub == 1 }) -- (axes)
end
local function DrawStyle(p)
  local P, Pen = p.P, ns.Pen
  p.stage:SetPoint("CENTER", (P.dx or 0) * p.k, 0)
  Pen.Begin(p.back, p.k); p.S.back(P); Pen.Finish()
  Pen.Begin(p.over, p.k); p.S.front(P); Pen.Finish()
end
-- The middle of the popup, closed or open: the settings preview keeps that in the middle of its box
local function Middle(P, open)
  local hv, keep, long = P.hv, P.keep, P.long
  P.hv, P.keep = open and 1 or 0, 1
  if long then P.long = open and P.H1 > P.H0 and P.H1 + (P.S.tail or 0) or P.H0 end
  local x, y, w, h = P.S.hit(P)
  P.hv, P.keep, P.long = hv, keep, long
  return x + w / 2, y + h / 2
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

ns.HearLanding = PlayTake

-- With another one waiting, a popup folds into its line (LootStack.lua) once it has stood there whole this long
local WHOLE = { [2] = 1.6, [3] = 2, [4] = 2.6, [5] = 3.4 }
local FOLD_T = 0.17

-- The spot (the item's middle): where the popups start if you moved them, else the position picked. The default is where
-- the mockup had it, right of you and above the middle. Share of the width, units added, units from the bottom or top
local SPOTS = {
  midright = { 0.5, 210, -245 }, upleft = { 0.24, 0, -245 }, upper = { 0.5, 0, -260 }, top = { 0.5, 0, -205 }, bottom = { 0.5, -160, 300 },
}
local function Spot()
  local W, H = UIParent:GetWidth(), UIParent:GetHeight()
  local spot = SPOTS[ns.settings.popupPos or ""] or SPOTS.midright
  local x, y = W * spot[1] + spot[2], spot[3] < 0 and H + spot[3] or spot[3]
  if ns.settings.popupPos == "custom" and ns.PopupAnchor then
    local ax, ay = ns.PopupAnchor()
    if ax then x, y = ax, ay end
  end
  return x, y, y < H * 0.45
end
ns.PopupSpot, ns.PopupUnit = Spot, Scale -- (the What's new case lands there too)
local function Place(p)
  p:ClearAllPoints()
  if p.item.box then
    local x, y = 0, 14 / p.k
    if p.P then
      local ax, ay = Middle(p.P)
      local bx, by = Middle(p.P, #p.P.g.stats > 0)
      local u = p.P.open
      x, y = -(ax + (bx - ax) * u), ay + (by - ay) * u
    end
    p:SetPoint("CENTER", p.item.box, "CENTER", x * p.k, y * p.k)
    return
  end
  local x, y = Spot()
  p:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x + (p.S.x or 0) * p.k, y) -- (a style that reaches to one side stands off to the other)
end

local PREVIEW_K = 0.52 -- the settings preview: units per mockup pixel
local function Start(item)
  local p = popup or Create()
  popup = p
  p.item, p.k, p.t, p.wait, p.out, p.held, p.hover = item, item.box and (item.boxK or PREVIEW_K) or Scale(), nil, 0, nil, 0, false
  p.fold, p.clear = nil, 0
  p.landing:SetFade(1)
  p.landing.sky = item.box or UIParent
  p.S, p.P = ns.POPUP_STYLE[item.style or ""] or ns.PopupStyleNow(), nil
  p.hold = ns.HoldTime(item.quality)
  p.id = item.landing or ns.LandingFor(item.quality)
  if item.box then p:Home(item.box, item.box:GetFrameStrata(), item.box:GetFrameLevel() + 2)
  else p:Home(UIParent, item.test and "DIALOG" or "HIGH", 5) end -- (a test shows above the settings window)
  p:SetAlpha(1)
  p:Show()
  p.stage:SetPoint("CENTER")
  p.landing:Load(p.id, p.k * (p.S.scale or 1))
  p.card.icon:SetTexture(item.icon)
  p.card.edge:SetColorTexture(ns.QualityColor(item.quality))
  p:LoadModel()
  PlaceItem(p)
end

local function Stop(p)
  p.landing:Clear()
  ns.Pen.Clear(p.back)
  ns.Pen.Clear(p.over)
  p.model:ClearModel()
  p.model:Hide()
  if ns.Tooltip():IsOwned(p) then ns.Tooltip():Hide() end
  p.item = nil
  p:Hide()
end

-- Is the cursor on it? (by hand: clicks pass through to the world)
local function Over(p)
  if not p.P or (IsMouselooking and IsMouselooking()) then return false end
  local cx, cy = GetCursorPosition()
  local s = p:GetEffectiveScale()
  local px, py = p:GetCenter()
  local x, y, w, h = p.S.hit(p.P)
  local dx, dy = (cx / s - px) / p.k - x, (py - cy / s) / p.k - y
  return dx > 0 and dx < w and dy > 0 and dy < h
end

-- The lines under it (or over it, low on the screen): they lie past the edge of the whole popup, also while it's open
local function PlaceLine(s, style)
  local x, y = Spot()
  s:ClearAllPoints()
  s:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x + (style.x or 0) * Scale(), y)
end
local function StepLines(dt)
  if not ns.LootStack.Busy() and not (popup and popup.item) then return end
  local _, _, up = Spot()
  local edge
  local p = popup
  if p and p.item and p.P and not p.item.box then
    local _, y, _, h = p.S.hit(p.P)
    edge = up and y or y + h
  end
  local cx, cy
  if not (IsMouselooking and IsMouselooking()) then cx, cy = GetCursorPosition() end
  ns.LootStack.Step(dt, edge, up, Scale(), PlaceLine, cx, cy)
end
-- It has faded: leave its line where it stood
local function FoldAway(p)
  local item, S, g, hold = p.item, p.S, p.P.g, p.hold
  Stop(p)
  local T = S.strip
  ns.Pen.Measure(Scale())
  ns.LootStack.Add(item, S, g, hold, -T.h / 2)
end

local function Update(_, dt)
  local p = popup
  dt = min(dt, 0.1)
  StepLines(dt)
  if not p or not p.item then
    if waiting[1] and not waiting[1].box and ns.ClothesRail.Busy(true) then return end -- (it leaves the place first)
    local nextItem = table.remove(waiting, 1)
    if nextItem then Start(nextItem) elseif not ns.LootStack.Busy() then driver:SetScript("OnUpdate", nil) end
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
    Dress(p)
    Place(p)
    if p.item.still then
      p.t = p.landing:NameTime() + 2.5
      p.P.wait, p.P.n = 0, 5
    elseif not p.item.quiet then PlayTake(p.id) end
    if p.item.settled then p.t = p.landing:NameTime() + 2.5 end -- (the landing is over: only its style comes in)
    p.P.mute = p.item.mute
  else
    p.t = p.t + dt
  end
  p.landing:Draw(p.t)
  PlaceItem(p, p.landing:Item())
  local at = p.landing:NameTime()
  local P, landed = p.P, p.t > at
  local over = landed and not p.out and not p.item.still and (Over(p) or p.item.auto and P.n > 1.1 and P.n < 6) and p.held <= HOVER_MAX
  ns.StyleKit.Step(P, dt, landed, over)
  if not ns.LANDING_OVER[p.id] then -- (Flambé's bowl holds the item: it stays)
    local on = P.ho > 0 and P.out == 0
    p.clear = max(0, min(1, (p.clear or 0) + (on and dt / 0.3 or -dt / 0.5)))
    p.landing:SetFade(1 - p.clear * p.clear * (3 - 2 * p.clear))
  end
  DrawStyle(p)
  if p.item.box and P.open ~= p.wasOpen then p.wasOpen = P.open; Place(p) end
  if P.n >= 0 and not p.out and not p.item.box and not p.item.still then -- (a preview stays until the page closes or plays another)
    if over ~= p.hover then
      p.hover = over
      if over and p.item.link and #P.g.stats == 0 then -- nothing to open: the game's own tooltip
        ns.Tooltip():SetOwner(p, "ANCHOR_NONE")
        ns.Tooltip():SetPoint("TOPLEFT", p, "CENTER", 130 * p.k, 40 * p.k)
        ns.Tooltip():SetHyperlink(p.item.link)
        ns.Tooltip():Show()
      elseif ns.Tooltip():IsOwned(p) then
        ns.Tooltip():Hide()
      end
    end
    if p.hover then p.held = p.held + dt end
    if not p.hover then p.hold = p.hold - dt end -- hovering keeps it, for a while
    if P.ho > 0 then p.hold = max(p.hold, 1) end -- (it closes before it goes)
    if waiting[1] and not waiting[1].box and P.ho <= 0 and not p.hover and P.n > (WHOLE[p.item.quality] or 2) then
      p.fold = (p.fold or 0) + dt
      p:SetAlpha(max(0, 1 - p.fold / FOLD_T))
      if p.fold >= FOLD_T then return FoldAway(p) end
    elseif p.fold then p.fold = nil; p:SetAlpha(1)
    elseif p.hold <= 0 then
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

-- Does this item get the new popup whole? (Popup.lua asks; what comes as one line goes to ns.ShowLine)
function ns.WantsNewPopup(item)
  if (item.quality or 1) < 2 then return false end
  if item.newPopup then return true end
  if not ns.settings.newPopup then return false end
  if InCombatLockdown() and ns.settings.popupCombat ~= "same" then return false end -- (one line, or it waits: Popup.lua)
  if item.test then return not item.compact end
  return not ns.PopupCompact(item)
end

-- One line in the style's material, without a landing: small finds, and loot in a fight
function ns.ShowLine(item)
  if popup and popup.item and popup.item.box then Stop(popup) end
  ns.Pen.Measure(Scale())
  ns.LootStack.Add(item, ns.POPUP_STYLE[item.style or ""] or ns.PopupStyleNow(), nil, ns.HoldTime(item.quality or 1))
  ns:PlayTierSound(item.quality or 1)
  driver:SetScript("OnUpdate", Update)
end

function ns.ShowNewPopup(item)
  if item.test and not item.box then ns.ClothesRail.Stop() end
  if popup and popup.item and (item.test or popup.item.box) and not item.follow then -- a test doesn't wait for the one on screen
    Stop(popup)
    if item.test then wipe(waiting) end
  end
  if item.test and not item.follow then ns.LootStack.Clear() end
  if #waiting >= MAX_WAITING then table.remove(waiting, 1) end
  waiting[#waiting + 1] = item
  driver:SetScript("OnUpdate", Update)
end

-- The game says this item's look is new, after its popup came (Appearances.lua). False once it's too late to say so there
function ns.MarkLook(id)
  local p = popup
  if p and p.item and p.item.id == id and not p.item.test and (not p.P or p.P.n < 0) then
    p.item.look = true
    if p.P then ns.StyleKit.Relay(p.P, p.item); Place(p) end
    return true
  end
  for _, item in ipairs(waiting) do if item.id == id and not item.test then item.look = true; return true end end
  return ns.LootStack.Mark(id)
end

function ns.NewPopupBusy() return popup and popup.item and not popup.item.box or #waiting > 0 or ns.LootStack.Busy() end

-- The settings page: play an item in its preview box with the landing your settings pick (quiet: no sound)
-- more: boxK (its size), settled (without its landing), auto (it opens by itself), mute (no hover sounds), compare ("better"/"worse")
function ns.PreviewNewPopup(item, box, quiet, more)
  local d = {}
  for k, v in pairs(item) do d[k] = v end
  for k, v in pairs(more or {}) do d[k] = v end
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
  p.landing.k, p.landing.f = p.k * (p.S.scale or 1), nil
  if p.P then Place(p) end
end
function ns.LetGoNewPopup()
  if waiting[1] and waiting[1].still then wipe(waiting) end
  if popup and popup.item and popup.item.still then popup.out = 0 end
end
-- Is this box's popup playing or about to?
function ns.PreviewIn(box)
  return popup and popup.item and popup.item.box == box or waiting[1] and waiting[1].box == box or false
end
function ns.StopTest() -- a test on the screen, before its time
  if waiting[1] and waiting[1].test then wipe(waiting) end
  if popup and popup.item and popup.item.test then Stop(popup) end
  ns.LootStack.Clear()
end
function ns.StopPreview()
  ns.LootStack.StopPreview()
  if waiting[1] and waiting[1].box then wipe(waiting) end
  if popup and popup.item and popup.item.box then Stop(popup) end
end
