-- Dopamine Loot gathering (docs/mockups/gathering.html round 3, personalized per profession in
-- docs/mockups/gather-themes.html). Gathering is addictive already: this adds to it without getting in
-- the way for hours.
--   Every gather plays its profession's moment where you clicked (docs/mockups/gathering-p2.html):
--     Herbalism  GatherHerb.lua: the sprout is plucked; several come on a root chain; a rare heaves the ground
--     Mining     GatherOre.lua: a stone shell, cork pop; a rare cracks open and bursts
--     Fishing    GatherFish.lua: a thrash and a little rod; a rare bends it double, then pulls it under
--     Skinning   GatherSkin.lua: a leather tarp skids in, combo cuts; a rare is the Omnislash
--   and the pieces fly into the loot window (LootPack.lua; the last three run on GatherDraw.lua).
--   Rare finds (Uncommon or better) get the bigger burst; their popup comes from the normal loot feed.
--   Calm: after many gathers in 10 minutes (setting gatherCalm, default 40; 0 = never) the moments get
--   small and silent; the loot window and rare finds stay as they are.
-- What counts as a gather (decided once per loot window, kept until a second after it closes): fishing
-- loot; an herb or ore/stone from a game object (a node); a creature's loot that is all leather and
-- hides (skinning). Gathered items don't rain: LootFeed hands them here.
local _, ns = ...
local UIParent = ns.Stage("loot") -- (the whole screen, or a preview box: Core.lua)

local MEDIA = "Interface\\AddOns\\DopamineLoot\\Media\\"
local BORDER = "Interface\\COMMON\\WhiteIconFrame"
local WHITE = "Interface\\Buttons\\WHITE8X8"
local GetInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local GetInfoInstant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
local GetIcon = (C_Item and C_Item.GetItemIconByID) or GetItemIcon
local TRADE_GOODS, GEM = 7, 3
local SUB_HERB, SUB_METAL_STONE, SUB_LEATHER = 9, 7, 6
local CALM_WINDOW, GRACE = 600, 1
local ROW_W, ROW_H = 230, 26
local TEST_FIRST = 100000 -- test gathers number from here: they don't count toward calm

-- the gathering professions (the loot window has their colors)
local PROF = { herb = true, ore = true, fish = true, skin = true }

local layer
local column -- the loot column's anchor (movable): the Picked up list on top, the loot window under it

-- The Picked up list's height (Feed.lua tells us as it grows and fades); LootPack.lua hangs the pack under it
function ns.SetFeedHeight() end
local kind, kindUntil, lootOpen = nil, 0, false
local nodeX, nodeY
local lootId = 0
local detected = false             -- decided once per loot window (LOOT_READY may fire twice with autoloot)
local hist = {}                    -- times of recent real gathers (calm)
local Begin                        -- the gather itself, once per loot window (below)

-- the professions with their own moment (GatherHerb.lua, GatherOre.lua, GatherFish.lua, GatherSkin.lua): it draws the gather and flies the pieces
local function Moment(k) return (k == "herb" and ns.Herb) or (k == "ore" and ns.Ore) or (k == "fish" and ns.Fish) or (k == "skin" and ns.Skin) or nil end
local function On() return not ns.settings.noGather and ns.settings.enabled ~= false end
local function CalmLimit() local v = ns.settings.gatherCalm; if v == nil then return 40 end return v end
local function Calm()
  local now, limit = GetTime(), CalmLimit()
  while hist[1] and now - hist[1] > CALM_WINDOW do table.remove(hist, 1) end
  return limit > 0 and #hist >= limit
end

---------------------------------------------------------------------------
-- What counts as a gather
---------------------------------------------------------------------------
local function Detect()
  if IsFishingLoot and IsFishingLoot() then return "fish" end
  local n = GetNumLootItems and GetNumLootItems() or 0
  local fromObject, fromCreature, herb, ore, any, allLeather = false, false, false, false, false, true
  -- a node holds only what it is a node of: a chest is a game object too, and one with an herb or ore
  -- among gear and potions is not a gather (GitHub #4: chest loot went to the herbs pocket)
  local allHerb, allOre = true, true
  for i = 1, n do
    local link = GetLootSlotLink and GetLootSlotLink(i)
    if link and not ns.Secret(link) and GetInfoInstant then
      any = true
      local _, _, _, _, _, classID, subID = GetInfoInstant(link)
      if classID == TRADE_GOODS and subID == SUB_HERB then herb = true else allHerb = false end
      -- (a gem alone doesn't make it mining: chests drop gems too; a node always gives ore or stone,
      -- and may add gems and other trade goods)
      if classID == TRADE_GOODS and subID == SUB_METAL_STONE then ore = true end
      if classID ~= TRADE_GOODS and classID ~= GEM then allOre = false end
      if not (classID == TRADE_GOODS and subID == SUB_LEATHER) then allLeather = false end
    end
    if GetLootSourceInfo then
      local ok, guid = pcall(GetLootSourceInfo, i)
      if ok and not ns.Secret(guid) and type(guid) == "string" then
        if guid:find("^GameObject") then fromObject = true elseif guid:find("^Creature") then fromCreature = true end
      end
    end
  end
  if fromObject and herb and allHerb then return "herb" end
  if fromObject and ore and allOre then return "ore" end
  if fromCreature and any and allLeather then return "skin" end
end

-- Where the burst goes: the cursor (you clicked the node), else a bit below the middle of the screen
local function NodePoint()
  local s = UIParent:GetEffectiveScale()
  local x, y = GetCursorPosition()
  local w, h = UIParent:GetWidth(), UIParent:GetHeight()
  if x and x > 0 then
    x, y = x / s, y / s
    if x > 40 and x < w - 40 and y > 80 and y < h - 40 then return x, y end
  end
  return w / 2 - 120, h * 0.4
end

local function OnLootReady()
  if detected then return end
  detected = true
  if not On() then kind = nil; return end
  lootId = lootId + 1
  kind = Detect()
  kindUntil = math.huge
  if kind then nodeX, nodeY = NodePoint() end
  -- a herb's moment starts now, from the loot slots: it knows how many pieces and whether one is rare
  local mod = kind and Moment(kind)
  if mod then
    local list = {}
    for i = 1, GetNumLootItems and GetNumLootItems() or 0 do
      local link = GetLootSlotLink and GetLootSlotLink(i)
      local icon, name, qty, currencyID, quality = GetLootSlotInfo(i)
      if link and not ns.Secret(link) and not currencyID and GetInfoInstant then
        local itemID = GetInfoInstant(link)
        if ns.Secret(quality) or type(quality) ~= "number" then quality = 1 end
        if ns.Secret(qty) or type(qty) ~= "number" then qty = 1 end
        if ns.Secret(icon) then icon = false end
        list[#list + 1] = { key = itemID or name, icon = icon or (itemID and GetIcon(itemID)), quality = quality, count = qty }
      end
    end
    if #list > 0 then mod.Start(lootId, nodeX, nodeY, list, Begin(lootId, false)) end
  end
end

-- The loot feed asks: is this loot line from a gather? The kind (nil if not), this gather's number and
-- where its node was, captured now (the item's data may arrive later, after the next gather started)
function ns.GatherKind()
  if not On() or not kind then return nil end
  if lootOpen or GetTime() <= kindUntil then return kind, lootId, nodeX, nodeY end
end


-- How long a rare find's item waits (its popup and its flight into the window) so it shows after the
-- moment's payoff; 0 = right away
function ns.GatherRareDelay(k)
  local mod = Moment(k)
  return mod and mod.RareDelay() or 0
end

---------------------------------------------------------------------------
-- A row in the game's look (the Picked up list, Feed.lua)
---------------------------------------------------------------------------
local function QualityColor(q)
  local c = ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q or 1]
  if c then return c.r, c.g, c.b end
  return 1, 1, 1
end

-- One row in the game's look: the item's icon with its quality border, its name in the quality color, a
-- gold count, a colored stripe on the left (color: {r, g, b}, nil for none). Shared with the Picked up
-- list (Feed.lua) as ns.NewLootRow, so everything small on screen looks the same.
local function NewRow(d, color, parent)
  local row = CreateFrame("Frame", nil, parent)
  row:SetSize(ROW_W, ROW_H)
  if row.SetClipsChildren then row:SetClipsChildren(true) end -- (the shine stays inside)
  local bg = row:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints()
  bg:SetTexture(WHITE)
  if not pcall(bg.SetGradient, bg, "HORIZONTAL", CreateColor(0, 0, 0, 0.62), CreateColor(0, 0, 0, 0.04)) then bg:SetVertexColor(0, 0, 0, 0.4) end
  local stripe = row:CreateTexture(nil, "BORDER")
  stripe:SetPoint("TOPLEFT"); stripe:SetPoint("BOTTOMLEFT")
  stripe:SetWidth(2)
  if color then stripe:SetColorTexture(color[1], color[2], color[3], 0.9) else stripe:Hide() end
  row.flash = row:CreateTexture(nil, "BORDER", nil, 1)
  row.flash:SetAllPoints()
  row.flash:SetColorTexture(1, 0.83, 0.29, 0)
  local icon = row:CreateTexture(nil, "ARTWORK")
  icon:SetSize(ROW_H - 4, ROW_H - 4)
  icon:SetPoint("LEFT", 4, 0)
  icon:SetTexture(d.icon)
  local border = row:CreateTexture(nil, "OVERLAY")
  border:SetTexture(BORDER)
  border:SetAllPoints(icon)
  border:SetVertexColor(QualityColor(d.quality))
  row.border = border
  row.icon = icon
  local name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  name:SetPoint("LEFT", icon, "RIGHT", 7, 0)
  name:SetPoint("RIGHT", row, "RIGHT", -76, 0)
  name:SetJustifyH("LEFT")
  if name.SetWordWrap then name:SetWordWrap(false) end
  name:SetText(d.name)
  name:SetTextColor(QualityColor(d.quality))
  row.nameText = name
  -- the count (docs/mockups/harvest-polish.html, C2 "quiet numbers"): the game's number font, pale gold,
  -- right-aligned in a fixed column so every row lines up; the +N or the stack mark sits just before it
  local count = row:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
  count:SetWidth(26)
  count:SetJustifyH("RIGHT")
  count:SetPoint("RIGHT", -6, 0)
  count:SetTextColor(1, 0.91, 0.66)
  row.count = count
  -- "+N" just left of the count, bold and outlined (the stack badge steps aside while it shows)
  local plus = row:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
  plus:SetFont("Fonts\\FRIZQT__.TTF", 13, "OUTLINE")
  plus:SetPoint("RIGHT", count, "LEFT", -5, 0)
  plus:SetTextColor(0.45, 1, 0.35)
  plus:SetShadowColor(0, 0, 0, 1)
  plus:SetShadowOffset(1, -1)
  plus:SetAlpha(0)
  row.plus = plus
  -- the full-stack mark: a little stack (three gold bars) and how many stacks
  local badge = CreateFrame("Frame", nil, row)
  badge:SetSize(26, 14)
  badge:SetPoint("RIGHT", count, "LEFT", -5, 0)
  for i = 0, 2 do
    local b = badge:CreateTexture(nil, "ARTWORK")
    b:SetColorTexture(1, 0.83, 0.29, 1)
    b:SetSize(8, 2)
    b:SetPoint("LEFT", 0, -4 + i * 4)
  end
  local bt = badge:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  bt:SetPoint("LEFT", 11, 0)
  bt:SetTextColor(1, 0.83, 0.29)
  badge.text = bt
  badge:Hide()
  row.badge = badge
  -- the shine sweeps inside its own clipping frame (a frame clips its children, not its own textures)
  local clip = CreateFrame("Frame", nil, row)
  clip:SetAllPoints()
  if clip.SetClipsChildren then clip:SetClipsChildren(true) end
  local shine = CreateFrame("Frame", nil, clip)
  shine:SetSize(70, ROW_H)
  local st = shine:CreateTexture(nil, "OVERLAY")
  st:SetAllPoints()
  st:SetTexture(MEDIA .. "Shine.tga")
  st:SetBlendMode("ADD")
  st:SetVertexColor(1, 0.9, 0.6)
  shine:Hide()
  row.shine = shine
  row.n, row.plusN, row.plusT, row.testN = 0, 0, -999, 0
  row.maxStack = select(8, GetInfo(d.link or d.id or 0)) or 1
  row.price = select(11, GetInfo(d.link or d.id or 0)) or 0
  row.used = GetTime()
  return row
end
ns.NewLootRow = NewRow
-- Reuses a row for another item (the Picked up list keeps a pool): its icon, border, name and count
function ns.SetLootRow(row, d)
  row.icon:SetTexture(d.icon)
  row.border:SetVertexColor(QualityColor(d.quality))
  row.nameText:SetText(d.name)
  row.nameText:SetTextColor(QualityColor(d.quality))
  row.badge:Hide(); row.plus:SetAlpha(0); row.flash:SetAlpha(0)
  row.count:SetTextColor(1, 0.91, 0.66)
  row.n = 0
end

---------------------------------------------------------------------------
-- A gathered item (from the loot feed, or a test). Each gather (one loot window) plays its moment once;
-- every item flies into the loot window (LootPack.lua: the session rule, the pockets, ns.GatherApi).
---------------------------------------------------------------------------
-- The gather itself, once per loot window: counts toward calm (not tests); true if calm now
local begun = {} -- (gathers already counted: a late line of an earlier gather doesn't count it again)
function Begin(id, test) -- (declared at the top)
  if begun[id] then return Calm() end
  begun[id] = true
  if not test then hist[#hist + 1] = GetTime() end
  return Calm()
end


function ns.Gathered(d, k, id, x, y)
  if not layer then return end
  k = PROF[k] and k or (PROF[kind or ""] and kind) or "herb"
  id = id or lootId
  x, y = x or nodeX, y or nodeY
  if not x then x, y = NodePoint() end
  local test = id > TEST_FIRST
  local mod = Moment(k) -- (every profession has its moment, Gather*.lua: it draws the gather, flies the pieces)
  if not mod then return end
  local calm = Begin(id, test)
  if ns.Pack then ns.Pack.Expect(d, k, id, test) end -- (the loot window: the session rule, the pocket for the pieces)
  mod.Attach(d, id, x, y, test, calm)
end

---------------------------------------------------------------------------
-- Setup, events, tests
---------------------------------------------------------------------------
local function Create()
  layer = CreateFrame("Frame", nil, UIParent)
  layer:SetAllPoints(UIParent)
  -- the loot column (docs/mockups/cohesion.html, V1): one movable spot on the right for everything
  -- small: the Picked up list (Feed.lua) on top, the loot window under it
  column = CreateFrame("Frame", nil, UIParent)
  column:SetSize(ROW_W, 120)
  ns.LootColumn = column
  ns.Mover.Register({ key = "tally", frame = column, root = UIParent, label = "Loot column", point = "TOPRIGHT", x = -18, y = -230, w = ROW_W, h = 120 })
end

ns.OnInit(function()
  Create()
  ns:RegisterEvents("LOOT_READY", "LOOT_OPENED", "LOOT_CLOSED")
  -- LootFeed.lua handles LOOT_OPENED and LOOT_CLOSED too: run both
  local opened, closed = ns.LOOT_OPENED, ns.LOOT_CLOSED
  ns.LOOT_OPENED = function(self, ...)
    if opened then opened(self, ...) end
    lootOpen = true
    OnLootReady() -- (once per window: a no-op after LOOT_READY)
  end
  ns.LOOT_CLOSED = function(self, ...)
    if closed then closed(self, ...) end
    lootOpen, detected = false, false
    kindUntil = GetTime() + GRACE
  end
end)

function ns:LOOT_READY() OnLootReady() end

-- What tests left behind goes, at once (a preview ends)
function ns.StopGatherTests()
  if ns.Herb then ns.Herb.StopTests() end
  ns.GDraw.StopTests()
  if ns.Pack then ns.Pack.EndTest() end
  if ns.ClearFeed then ns.ClearFeed() end
end

-- Test gathers (settings page): kind = herb / ore / fish / skin; rare: a find with the big burst
local TEST_ITEMS = { herb = { 2447, 765 }, ore = { 2770, 2835 }, fish = { 6291 }, skin = { 2318 } }
local TEST_RARE = { herb = 818, ore = 818, fish = 818, skin = 818 } -- Tigerseye (Uncommon)
local testId = TEST_FIRST
local function TestGather(k, rare, count)
  if not layer then return end
  testId = testId + 1
  local id = testId
  local w, h = UIParent:GetWidth(), UIParent:GetHeight()
  local x, y = w / 2 - 140, h * 0.42
  local items = TEST_ITEMS[k] or TEST_ITEMS.herb
  local small = ns.Hosted("loot") -- (in a settings page's preview: no popup)
  local item, n = items[1 + (count and 0 or math.random(#items) - 1)], count or math.random(1, k == "herb" and 6 or 3)
  local mod = Moment(k)
  if mod then -- the moment starts first, as from a loot window (a run spreads out)
    x = x + (id % 5 - 2) * 70
    if rare then n = 2 end -- (the page's rare node: two pieces and the rare find; the rare fish comes alone)
    local list = { { key = item, icon = GetIcon(item), quality = 1, count = n } }
    if rare and (k == "fish" or k == "skin") then list = {} end
    if rare then list[#list + 1] = { key = TEST_RARE[k], icon = GetIcon(TEST_RARE[k]), quality = 2, count = 1 } end
    mod.Start(id, x, y, list, Begin(id, true), true)
  end
  if not (rare and (k == "fish" or k == "skin")) then ns.ItemData(item, n, "test", function(d) ns.Gathered(d, k, id, x, y) end) end
  if rare then
    ns.ItemData(TEST_RARE[k] or 818, 1, "test", function(d)
      d.rare, d.test = true, true -- (a test popup shows above the settings window)
      ns.Gathered(d, k, id, x, y)
      if ns.MinQuality and (d.quality or 0) >= ns.MinQuality() and not ns.settings.noPopup and not small then
        local wait = ns.GatherRareDelay(k)
        if wait > 0 then C_Timer.After(wait, function() ns:ShowLoot(d) end) else ns:ShowLoot(d) end
      end
    end)
  end
end
ns.AddAction("testgather", function(arg)
  local k, mode = arg:match("^(%a+)%s*(%a*)$")
  k = TEST_ITEMS[k] and k or "herb"
  if mode == "run" then
    for i = 0, 4 do ns.TestAfter(i * 0.3, function() TestGather(k) end) end
  else
    TestGather(k, mode == "rare")
  end
end)
