-- Dopamine Loot gathering (docs/mockups/gathering.html round 3, personalized per profession in
-- docs/mockups/gather-themes.html). Gathering is addictive already: this adds to it without getting in
-- the way for hours.
--   Every gather plays its profession's moment where you clicked (docs/mockups/gathering-p2.html):
--     Herbalism  GatherHerb.lua: the sprout is plucked; several come on a root chain; a rare heaves the ground
--     Mining     GatherOre.lua: a stone shell, cork pop; a rare cracks open and bursts
--     Fishing    GatherFish.lua: a thrash and a little rod; a rare bends it double, then pulls it under
--     Skinning   GatherSkin.lua: a leather tarp skids in, combo cuts; a rare is the Omnislash
--   and the pieces fly into the harvest window (the last three run on GatherDraw.lua).
--   The harvest window: what you gathered this session, grouped by profession (Herbs, Ore, Fish,
--   Leather), in the game's look; the pace ("37 in 12 min · ~185/h") and what the haul sells for; a
--   "+N" that adds up while gathers come fast; a full stack (the item's real stack size) stamps a gold
--   "×N" badge on its row with a shine. It lingers by how much you gather (12 s for one herb picked on
--   the way, up to 90 s farming), steps away when a fight starts, hides on right-click; it comes back
--   on the next gather. Movable (Mover.lua: "Move frames").
--   Rare finds (Uncommon or better) get the bigger burst; their popup comes from the normal loot feed.
--   Calm: after many gathers in 10 minutes (setting gatherCalm, default 40; 0 = never) the bursts get
--   small and silent; the window, stacks and rare finds stay as they are.
-- What counts as a gather (decided once per loot window, kept until a second after it closes): fishing
-- loot; an herb or ore/stone from a game object (a node); a creature's loot that is all leather and
-- hides (skinning). Gathered items don't rain: LootFeed hands them here.
local _, ns = ...

local MEDIA = "Interface\\AddOns\\DopamineLoot\\Media\\"
local BORDER = "Interface\\COMMON\\WhiteIconFrame"
local STAR = "Interface\\Cooldown\\star4" -- the game's four-point sparkle
local WHITE = "Interface\\Buttons\\WHITE8X8"
local MORPHEUS = "Fonts\\MORPHEUS.TTF"
local GetInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local GetInfoInstant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
local GetIcon = (C_Item and C_Item.GetItemIconByID) or GetItemIcon
local TRADE_GOODS = 7
local SUB_HERB, SUB_METAL_STONE, SUB_LEATHER = 9, 7, 6
local CALM_WINDOW, GRACE, MERGE_T, MAX_ROWS, MAX_FX = 600, 1, 1.5, 8, 120
-- How long the window stays after the last gather: 12 s for a herb picked on the way while questing,
-- 2 s more for each gather in the last 10 minutes, up to 90 s in a real farming run
local LINGER_MIN, LINGER_PER, LINGER_MAX = 12, 2, 90
local ROW_W, ROW_H, SEC_H, TOP_H = 230, 26, 16, 32
local TEST_FIRST = 100000 -- test gathers number from here: they don't count toward calm

-- Each profession's section in the window: its name, color, and an item whose icon heads it
local PROF = {
  herb = { label = "Herbs", color = { 0.31, 0.75, 0.29 }, icon = 2447 },
  ore = { label = "Ore", color = { 0.82, 0.48, 0.23 }, icon = 2770 },
  fish = { label = "Fish", color = { 0.23, 0.55, 1 }, icon = 6291 },
  skin = { label = "Leather", color = { 0.69, 0.48, 0.27 }, icon = 2318 },
}

local layer, tally, header, total, paceText, valueText
local column -- the loot column's anchor (movable); the harvest window hangs under the Picked up list

-- The Picked up list's height (Feed.lua tells us as it grows and fades): the harvest window sits under it
function ns.SetFeedHeight(h)
  if not (tally and column) then return end
  tally:ClearAllPoints()
  tally:SetPoint("TOPRIGHT", column, "TOPRIGHT", 0, -(h > 0 and h + 8 or 0))
end
local rows, rowList = {}, {}       -- rows by item; every row in display order
local sections, sectionOrder = {}, {}
local fx, tweens = {}, {}
local fxOn = false                 -- any particle alive (else the particle loop is skipped)
local kind, kindUntil, lootOpen = nil, 0, false
local nodeX, nodeY
local lootId = 0
local detected = false             -- decided once per loot window (LOOT_READY may fire twice with autoloot)
local hist = {}                    -- times of recent real gathers (calm, linger)
local Begin                        -- the gather itself, once per loot window (below)
local sum, value, sessionStart = 0, 0, nil
local lastShown = -999
local dismissedAt                  -- set when the window is sent away early (right-click, combat)

-- the professions with their own moment (GatherHerb.lua, GatherOre.lua, GatherFish.lua, GatherSkin.lua): it draws the gather and flies the pieces
local function Moment(k) return (k == "herb" and ns.Herb) or (k == "ore" and ns.Ore) or (k == "fish" and ns.Fish) or (k == "skin" and ns.Skin) or nil end
local function On() return not ns.settings.noGather and ns.settings.enabled ~= false end
local function CalmLimit() local v = ns.settings.gatherCalm; if v == nil then return 40 end return v end
local function Calm()
  local now, limit = GetTime(), CalmLimit()
  while hist[1] and now - hist[1] > CALM_WINDOW do table.remove(hist, 1) end
  return limit > 0 and #hist >= limit
end
local function Linger()
  Calm() -- (drops gathers older than 10 minutes)
  return math.min(LINGER_MAX, LINGER_MIN + LINGER_PER * #hist)
end
local function R(a, b) return a + math.random() * (b - a) end

---------------------------------------------------------------------------
-- What counts as a gather
---------------------------------------------------------------------------
local function Detect()
  if IsFishingLoot and IsFishingLoot() then return "fish" end
  local n = GetNumLootItems and GetNumLootItems() or 0
  local fromObject, fromCreature, herb, ore, any, allLeather = false, false, false, false, false, true
  for i = 1, n do
    local link = GetLootSlotLink and GetLootSlotLink(i)
    if link and not ns.Secret(link) and GetInfoInstant then
      any = true
      local _, _, _, _, _, classID, subID = GetInfoInstant(link)
      if classID == TRADE_GOODS and subID == SUB_HERB then herb = true end
      -- (a gem alone doesn't make it mining: chests drop gems too; a node always gives ore or stone)
      if classID == TRADE_GOODS and subID == SUB_METAL_STONE then ore = true end
      if not (classID == TRADE_GOODS and subID == SUB_LEATHER) then allLeather = false end
    end
    if GetLootSourceInfo then
      local ok, guid = pcall(GetLootSourceInfo, i)
      if ok and not ns.Secret(guid) and type(guid) == "string" then
        if guid:find("^GameObject") then fromObject = true elseif guid:find("^Creature") then fromCreature = true end
      end
    end
  end
  if fromObject and herb then return "herb" end
  if fromObject and ore then return "ore" end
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

---------------------------------------------------------------------------
-- Little effects: plain textures moved in one OnUpdate, and tweens.
-- Fx o: file, x, y (screen), vx, vy, g (falling), or path(u) -> dx, dy, rot; size .. size1; life, delay;
-- rot, spin; r, gg, b, a; add (additive); fade (fades all the way), pulse (grows in and out: glints)
---------------------------------------------------------------------------
local function Fx(o)
  local p
  for _, q in ipairs(fx) do if not q.on then p = q; break end end
  if not p then
    if #fx >= MAX_FX then return end
    p = { tex = layer:CreateTexture(nil, "OVERLAY") }
    fx[#fx + 1] = p
  end
  p.on, p.t, fxOn = true, -(o.delay or 0), true
  p.x, p.y, p.vx, p.vy, p.g, p.path = o.x, o.y, o.vx or 0, o.vy or 0, o.g or 0, o.path
  p.size, p.size1, p.life, p.a = o.size, o.size1 or o.size, o.life, o.a or 1
  p.rot, p.spin, p.fade, p.pulse, p.flat = o.rot or 0, o.spin or 0, o.fade, o.pulse, o.flat or 1
  p.tex:SetTexture(o.file)
  p.tex:SetVertexColor(o.r or 1, o.gg or 1, o.b or 1)
  p.tex:SetBlendMode(o.add and "ADD" or "BLEND")
  p.tex:SetRotation(p.rot)
  p.tex:Hide()
end

local function Tween(dur, fn, delay) tweens[#tweens + 1] = { t = -(delay or 0), dur = dur, fn = fn } end

local function StepFx(dt)
  fxOn = false
  for _, p in ipairs(fx) do
    if p.on then
      fxOn = true
      p.t = p.t + dt
      if p.t >= p.life then p.on = false; p.tex:Hide()
      elseif p.t >= 0 then
        local u = p.t / p.life
        local x, y, rot
        if p.path then
          local dx, dy, r = p.path(u)
          x, y, rot = p.x + dx, p.y + dy, r
        else
          x, y = p.x + p.vx * p.t, p.y + p.vy * p.t - 0.5 * p.g * p.t * p.t
          rot = p.rot + p.spin * p.t
        end
        local s = p.pulse and p.size1 * math.sin(math.pi * math.min(1, u * 1.4)) or p.size + (p.size1 - p.size) * u
        p.tex:ClearAllPoints()
        p.tex:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x, y)
        p.tex:SetSize(math.max(0.1, s), math.max(0.1, s * p.flat))
        p.tex:SetRotation(rot)
        p.tex:SetAlpha(p.a * (p.fade and (1 - u) or math.min(1, (1 - u) * 4)))
        p.tex:Show()
      end
    end
  end
end

local function Step(_, dt)
  if fxOn then StepFx(dt) end
  for i = #tweens, 1, -1 do
    local w = tweens[i]
    w.t = w.t + dt
    if w.t >= 0 then
      local u = math.min(1, w.t / w.dur)
      w.fn(u)
      if u >= 1 then table.remove(tweens, i) end
    end
  end
  -- the window fades after a while without gathering, or at once when dismissed (not while it's being placed)
  if tally and tally:IsShown() and not (ns.Mover and ns.Mover.IsUnlocked()) then
    local now = GetTime()
    local start, dur = lastShown + Linger(), 0.6
    if dismissedAt then start, dur = dismissedAt, 0.3 end
    if now > start then
      local a = 1 - (now - start) / dur
      if a <= 0 then tally:Hide(); tally:SetFrameStrata("MEDIUM") else tally:SetAlpha(math.min(tally:GetAlpha(), a)) end
    end
  end
end

-- Hides the window now (right-click, a fight starting); it comes back on the next gather
local function Dismiss()
  if tally and tally:IsShown() and not (ns.Mover and ns.Mover.IsUnlocked()) then dismissedAt = GetTime() end
end

local function Glint(x, y, size, r, g, b, life, delay)
  Fx({ file = STAR, x = x, y = y, size = size, size1 = size, pulse = true, life = life, delay = delay, add = true, r = r, gg = g, b = b,
    rot = R(0, 0.5), spin = 1 })
end

-- How long a rare find's item waits (its popup and its flight into the window) so it shows after the
-- moment's payoff; 0 = right away
function ns.GatherRareDelay(k)
  local mod = Moment(k)
  return mod and mod.RareDelay() or 0
end

---------------------------------------------------------------------------
-- The harvest window: a header (Harvest, total), the pace and value line, then a section per
-- profession with its rows
---------------------------------------------------------------------------
local function QualityColor(q)
  local c = ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q or 1]
  if c then return c.r, c.g, c.b end
  return 1, 1, 1
end

local function Layout()
  local y = -TOP_H
  for _, k in ipairs(sectionOrder) do
    local s = sections[k]
    if #s.rows > 0 then
      s.head:ClearAllPoints()
      s.head:SetPoint("TOPRIGHT", tally, "TOPRIGHT", 0, y)
      s.head:Show()
      y = y - SEC_H
      for _, row in ipairs(s.rows) do
        row:ClearAllPoints()
        row:SetPoint("TOPRIGHT", tally, "TOPRIGHT", 0, y)
        y = y - ROW_H - 2
      end
      y = y - 3
    else
      s.head:Hide()
    end
  end
  tally:SetHeight(-y)
end

local function Section(k)
  local s = sections[k]
  if s then return s end
  local P = PROF[k] or PROF.herb
  local c = P.color
  local head = CreateFrame("Frame", nil, tally)
  head:SetSize(ROW_W, SEC_H)
  -- a small glowing diamond in the profession's color (harvest-polish.html, S2 "color pip")
  local glow = head:CreateTexture(nil, "BORDER")
  glow:SetSize(16, 16)
  glow:SetPoint("LEFT", 2, 0)
  glow:SetTexture(MEDIA .. "Glow.tga")
  glow:SetBlendMode("ADD")
  glow:SetVertexColor(c[1], c[2], c[3], 0.6)
  local ic = head:CreateTexture(nil, "ARTWORK")
  ic:SetSize(8, 8)
  ic:SetPoint("CENTER", glow, "CENTER")
  ic:SetTexture(MEDIA .. "Diamond.tga")
  ic:SetVertexColor(c[1], c[2], c[3])
  local text = head:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  text:SetPoint("LEFT", ic, "RIGHT", 4, 0)
  text:SetText(P.label:upper())
  text:SetTextColor(c[1], c[2], c[3])
  local line = head:CreateTexture(nil, "ARTWORK")
  line:SetTexture(WHITE)
  line:SetHeight(1)
  line:SetPoint("LEFT", text, "RIGHT", 6, 0)
  line:SetPoint("RIGHT", head, "RIGHT", -4, 0)
  if not pcall(line.SetGradient, line, "HORIZONTAL", CreateColor(c[1], c[2], c[3], 0.6), CreateColor(c[1], c[2], c[3], 0)) then
    line:SetVertexColor(c[1], c[2], c[3], 0.4)
  end
  s = { head = head, rows = {}, color = c }
  sections[k] = s
  sectionOrder[#sectionOrder + 1] = k
  return s
end

-- One row in the game's look: the item's icon with its quality border, its name in the quality color, a
-- gold count, a colored stripe on the left (color: {r, g, b}, nil for none). Shared with the Picked up
-- list (Feed.lua) as ns.NewLootRow, so everything small on screen looks the same.
local function NewRow(d, color, parent)
  local row = CreateFrame("Frame", nil, parent or tally)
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

local function RemoveRow(row)
  row.dead = true -- (a piece still flying to it counts into a fresh row instead)
  row:Hide()
  for i, r in ipairs(rowList) do if r == row then table.remove(rowList, i); break end end
  for _, s in pairs(sections) do
    for i, r in ipairs(s.rows) do if r == row then table.remove(s.rows, i); break end end
  end
  for key, r in pairs(rows) do if r == row then rows[key] = nil end end
end

local function Row(d, k)
  local key = d.id or d.name
  local row = rows[key]
  if row then row.used = GetTime(); return row end
  if #rowList >= MAX_ROWS then -- drop the one updated longest ago
    local old
    for _, r in ipairs(rowList) do if not old or r.used < old.used then old = r end end
    RemoveRow(old)
  end
  local s = Section(k)
  row = NewRow(d, s.color, tally)
  rows[key] = row
  rowList[#rowList + 1] = row
  s.rows[#s.rows + 1] = row
  Layout()
  row:SetAlpha(0)
  Tween(0.25, function(u) row:SetAlpha(u) end)
  return row
end

-- "+N" beside the row; gathers within MERGE_T seconds add up on the same label
local function Plus(row, n)
  local now = GetTime()
  row.plusN = (now - row.plusT < MERGE_T) and row.plusN + n or n
  row.plusT = now
  row.plus:SetText("+" .. row.plusN)
  local my = now
  row.plusAt = my
  Tween(1.9, function(u)
    if row.plusAt ~= my then return end
    local a = u < 0.75 and 1 or 1 - (u - 0.75) / 0.25
    row.plus:SetAlpha(a)
    row.badge:SetAlpha(1 - a)
    row.plus:SetTextHeight(13 * (u < 0.12 and 1.35 - 0.35 * u / 0.12 or 1))
  end)
end

local function Money(copper)
  if GetCoinTextureString then return GetCoinTextureString(copper) end
  return ns.MoneyName and ns.MoneyName(copper) or tostring(copper)
end

-- The pace and value line: "37 in 12 min · ~185/h" (the rate after two minutes), what the haul sells for
local function Meta()
  if not sessionStart then return end
  local secs = math.max(1, GetTime() - sessionStart)
  local text = ("%d min"):format(math.max(1, math.ceil(secs / 60))) -- (the total is in the header)
  if secs >= 120 then text = text .. (" · ~%d/h"):format(math.floor(sum * 3600 / secs + 0.5)) end
  paceText:SetText(text)
  valueText:SetText(value > 0 and ("worth " .. Money(value)) or "")
end

-- A full stack: the badge stamps on, a shine sweeps the row, glints, a chime
local function Milestone(row, stacks)
  row.plusAt = nil -- the "+N" steps aside at once so the stamp is seen
  row.plus:SetAlpha(0)
  row.badge.text:SetText("×" .. stacks)
  row.badge:SetWidth(row.badge.text:GetStringWidth() + 12)
  row.badge:Show()
  Tween(0.42, function(u)
    local s = u < 0.6 and 2.2 - 1.3 * u / 0.6 or 0.9 + 0.1 * (u - 0.6) / 0.4
    row.badge:SetScale(s)
    row.badge:SetAlpha(math.min(1, u / 0.3))
  end)
  row.shine:Show()
  Tween(0.7, function(u)
    row.shine:ClearAllPoints()
    row.shine:SetPoint("LEFT", row, "LEFT", -70 + (ROW_W + 80) * u, 0)
    if u >= 1 then row.shine:Hide() end
  end)
  Tween(1.1, function(u) row.flash:SetAlpha(0.35 * (1 - u)) end)
  local l, b, w, h = row:GetLeft(), row:GetBottom(), row:GetWidth(), row:GetHeight()
  if l then
    local k = row:GetEffectiveScale() / UIParent:GetEffectiveScale()
    for i = 1, 8 do Glint((l + R(10, w - 10)) * k, (b + R(0, h)) * k, R(12, 18), 1, 0.89, 0.54, 0.5, i * 0.05) end
  end
  ns:PlayGatherStack()
end

-- test: from a test button (kept apart: the next real gather takes them back out)
local testSum = 0
local function Count(row, add, test)
  local before = row.n
  row.n = row.n + add
  sum = sum + add
  value = value + add * (row.price or 0)
  if test then row.testN = row.testN + add; testSum = testSum + add end
  row.count:SetText(row.n)
  total:SetText(sum)
  Meta()
  Tween(0.22, function(u) local w = 1 - u; row.count:SetTextColor(1, 0.91 + 0.09 * w, 0.66 + 0.34 * w) end)
  local size = row.maxStack or 1
  if size > 1 and math.floor(row.n / size) > math.floor(before / size) then Milestone(row, math.floor(row.n / size)) end
end

-- The first real gather after tests: the test amounts come back out (rows only tests filled go away)
local function ClearTests()
  if testSum == 0 then return end
  for i = #rowList, 1, -1 do
    local row = rowList[i]
    if row.testN > 0 then
      row.n = row.n - row.testN
      sum = sum - row.testN
      value = value - row.testN * (row.price or 0)
      row.testN = 0
      if row.n <= 0 then RemoveRow(row) else row.count:SetText(row.n) end
    end
  end
  testSum = 0
  if sum <= 0 then sum, value, sessionStart = 0, 0, nil end
  total:SetText(sum > 0 and sum or "")
  Layout()
  paceText:SetText(""); valueText:SetText("")
  Meta()
end

local function ShowTally()
  if ns.Pack or ns.settings.noGatherTally then return false end -- (the loot window, LootPack.lua, replaces the harvest window; this code goes once the pack is done)
  lastShown, dismissedAt = GetTime(), nil
  tally:SetAlpha(1)
  tally:Show()
  return true
end

---------------------------------------------------------------------------
-- A gathered item (from the loot feed, or a test). Each gather (one loot window) bursts once; every
-- item flies into the window. Herbs: their moment (GatherHerb.lua) flies the pieces, rows count as they land.
---------------------------------------------------------------------------
-- The gather itself, once per loot window: counts toward calm (not tests); true if calm now
local begun = {} -- (gathers already counted: a late line of an earlier gather doesn't count it again)
function Begin(id, test) -- (declared at the top)
  if begun[id] then return Calm() end
  begun[id] = true
  if not test then hist[#hist + 1] = GetTime() end
  return Calm()
end

-- (GatherHerb.lua) the row an item counts into, if it has one; an item's count landing in its row
ns.GatherApi = {
  RowFor = function(key) local row = rows[key]; return row and not row.dead and row or nil end,
  CountIn = function(d, add, test, k)
    if ns.settings.noGatherTally or not tally or not d.name then return end
    if not tally:IsShown() then ShowTally() end
    sessionStart = sessionStart or GetTime()
    local row = Row(d, k or "herb")
    Plus(row, add)
    Count(row, add, test)
  end,
}

function ns.Gathered(d, k, id, x, y)
  if not layer then return end
  k = PROF[k] and k or (PROF[kind or ""] and kind) or "herb"
  id = id or lootId
  x, y = x or nodeX, y or nodeY
  if not x then x, y = NodePoint() end
  local test = id > TEST_FIRST
  -- a test is shown above the settings window (the window drops back down when it fades)
  if test then tally:SetFrameStrata("FULLSCREEN_DIALOG") end
  local mod = Moment(k) -- (every profession has its moment, Gather*.lua: it draws the gather, flies the pieces)
  if not mod then return end
  local calm = Begin(id, test)
  if ns.Pack then ns.Pack.Expect(d, k, id, test) end -- (the loot window: the session rule, the pocket for the pieces)
  local shown = d.name and ShowTally()
  if shown and not test then ClearTests() end
  if shown then sessionStart = sessionStart or GetTime(); Row(d, k) end
  mod.Attach(d, id, x, y, test, calm)
end

---------------------------------------------------------------------------
-- Setup, events, tests
---------------------------------------------------------------------------
local function Create()
  layer = CreateFrame("Frame", nil, UIParent)
  layer:SetAllPoints(UIParent)
  layer:SetFrameStrata("FULLSCREEN_DIALOG") -- bursts and flying pieces (above the settings window for tests)
  layer:SetFrameLevel(100) -- (above the window too, when a test raises it to the same strata)
  layer:SetScript("OnUpdate", Step)
  -- the loot column (docs/mockups/cohesion.html, V1): one movable spot on the right for everything
  -- small: the Picked up list (Feed.lua) on top, the harvest window under it
  column = CreateFrame("Frame", nil, UIParent)
  column:SetSize(ROW_W, 120)
  ns.LootColumn = column
  tally = CreateFrame("Frame", nil, UIParent)
  tally:SetFrameStrata("MEDIUM")
  tally:SetSize(ROW_W, TOP_H)
  tally:Hide()
  ns.SetFeedHeight(0)
  -- right-click sends it away until the next gather (only clicks on it are caught; it's small)
  tally:EnableMouse(true)
  tally:SetScript("OnMouseUp", function(_, button) if button == "RightButton" then Dismiss() end end)
  tally:SetScript("OnEnter", function(self)
    ns.Tooltip():SetOwner(self, "ANCHOR_LEFT")
    ns.Tooltip():SetText("Harvest", 1, 0.82, 0)
    ns.Tooltip():AddLine("What you gathered this session, how fast, and what it sells for at a vendor. Right-click to hide it; it comes back on your next gather.", 1, 1, 1, true)
    ns.Tooltip():Show()
  end)
  tally:SetScript("OnLeave", function(self) if ns.Tooltip():IsOwned(self) then ns.Tooltip():Hide() end end)
  header = tally:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  header:SetPoint("TOPLEFT", 4, 0)
  header:SetText("Harvest")
  total = tally:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  total:SetPoint("TOPRIGHT", -6, 0)
  total:SetText("")
  paceText = tally:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  paceText:SetPoint("TOPLEFT", 4, -15)
  paceText:SetTextColor(0.73, 0.69, 0.6)
  valueText = tally:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  valueText:SetPoint("TOPRIGHT", -6, -15)
  local wantSample, sampleRow
  ns.Mover.Register({ key = "tally", frame = column, label = "Loot column", point = "TOPRIGHT", x = -18, y = -230,
    w = ROW_W, h = 120, preview = function(on)
      if ns.Pack or ns.settings.noGatherTally then return end
      if on then -- a sample row while it's being placed (when the window is empty)
        if #rowList == 0 and not wantSample then
          wantSample = true
          ns.ItemData(2447, 1, "test", function(d)
            if wantSample and #rowList == 0 then sampleRow = Row(d, "herb"); sampleRow.count:SetText("12") end
          end)
        end
        tally:SetAlpha(1); tally:Show()
      else
        wantSample = false
        if sampleRow then -- take the sample out (unless a real gather counted into it meanwhile)
          if sampleRow.n == 0 then RemoveRow(sampleRow); Layout() else sampleRow.count:SetText(sampleRow.n) end
          sampleRow = nil
        end
        if #rowList == 0 then tally:Hide() end
        lastShown = GetTime()
      end
    end })
end

ns.OnInit(function()
  Create()
  ns:RegisterEvents("LOOT_READY", "LOOT_OPENED", "LOOT_CLOSED", "PLAYER_REGEN_DISABLED")
  -- a fight starts: the window steps out of the way (back on the next gather)
  local regen = ns.PLAYER_REGEN_DISABLED
  ns.PLAYER_REGEN_DISABLED = function(self, ...)
    if regen then regen(self, ...) end
    Dismiss()
  end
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
  local item, n = items[1 + (count and 0 or math.random(#items) - 1)], count or math.random(1, 3)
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
      if ns.MinQuality and (d.quality or 0) >= ns.MinQuality() and not ns.settings.noPopup then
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
    for i = 0, 4 do C_Timer.After(i * 0.3, function() TestGather(k) end) end
  elseif mode == "stack" then -- tops the first item up to just under a full stack, then gathers into it
    local d0 = TEST_ITEMS[k][1]
    ns.ItemData(d0, 1, "test", function(d)
      if not ShowTally() then return end
      local row = Row(d, k)
      local size = row.maxStack or 20
      local need = size - row.n % size
      if need > 3 then Count(row, need - 3, true) end
      C_Timer.After(0.3, function() TestGather(k, false, 3) end)
    end)
  else
    TestGather(k, mode == "rare")
  end
end)
