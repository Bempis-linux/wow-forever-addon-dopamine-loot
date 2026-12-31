-- plays the whole new popup on a stand-in for the game, to catch errors
dofile("tools/landings/unzip.lua")
local now = 0
GetTime = function() return now end
wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
math.random = math.random
local log = {}
local M = {}
local function Obj(kind) return setmetatable({ kind = kind, shown = true, w = 100, h = 14, a = 1 }, { __index = function(_, k) return M[k] or (type(k) == "string" and k:match("^[SEHC]%u?%l") and function() end) or nil end }) end
function M:CreateTexture() return Obj("tex") end
function M:CreateFontString() return Obj("fs") end
function M:Show() self.shown = true end function M:Hide() self.shown = false end
function M:SetShown(v) assert(v ~= nil); self.shown = v end function M:IsShown() return self.shown end
function M:GetFrameLevel() return 5 end function M:GetFrameStrata() return "MEDIUM" end function M:GetEffectiveScale() return 0.64 end function M:GetTop() return 768 end
function M:GetCenter() return 900, 450 end function M:GetWidth() return 1365 end function M:GetHeight() return 768 end
function M:SetFrameLevel(n) assert(n) end
function M:SetVertexOffset(i, x, y) assert(i and x == x and y == y) end
function M:GetStringWidth() return self.txt and #self.txt * 9 or 0 end function M:GetStringHeight() return 22 end
function M:SetText(t) assert(self.font, "Font not set"); assert(type(t) == "string"); self.txt = t end
function M:SetSize(a, b) assert(a == a and b == b and a > 0 and b > 0, "size") self.sz = { a, b } end
function M:SetPoint(...) for i = 1, select("#", ...) do local v = select(i, ...); assert(v ~= nil, "nil point"); if type(v) == "number" then assert(v == v and math.abs(v) < 1e5) end end self.pt = { ... } end
function M:SetAlpha(v) assert(type(v) == "number" and v >= 0 and v <= 1.0001, tostring(v)); self.a = v end
function M:SetVertexColor(r, g, b, a) assert(b) end
function M:SetCamDistanceScale(v) assert(v > 0); self.cam = v end
function M:GetModelFileID() return self.item and NOMODEL == nil and 123 or nil end
function M:SetItem(id) self.item = id end function M:ClearModel() end
function M:GetLight() return true, { ambientIntensity = .7, diffuseIntensity = .8 } end function M:SetLight(_, l) assert(l.ambientIntensity) end
function M:CreateActor() return Obj("actor") end function M:SetModelByFileID() end function M:IsLoaded() return true end
function M:GetActiveBoundingBox() return { x = -1.2, y = -.1, z = -.2 }, { x = .3, y = .1, z = .2 } end M.GetMaxBoundingBox = M.GetActiveBoundingBox
function M:CreateMaskTexture() return Obj("mask") end function M:SetAllPoints() end function M:AddMaskTexture() end function M:RemoveMaskTexture() end
function M:SetScript(n, f) self[n] = f end function M:IsOwned() return self.owned end function M:SetOwner() self.owned = true end
function M:SetPosition() end M.SetPitch = function() end M.SetFacing = function(_, v) assert(v) end M.IsObjectLoaded = function() return now > 0.2 end
function M:SetFont(f, s) assert(f and s > 0); self.font = s end
local frames = {}
CreateFrame = function(k) local f = Obj(k); frames[#frames + 1] = f; return f end
UIParent = Obj("ui"); STANDARD_TEXT_FONT = "x"; GetCursorPosition = function() return CX or 0, CY or 0 end; InCombatLockdown = function() return false end
CreateVector3D = function() return {} end CreateColor = function() return { SetRGB = function(_, r, g, b) assert(b) end } end
PlaySoundFile = function(f, c) print("sound", f:match("[^\\]+$"), c, ("%.2f"):format(now)) end
C_Item = { GetItemInfoInstant = function() return 1, "", "", "INVTYPE_2HWEAPON", 1, 2, 8 end, GetItemStats = function(l) return { ITEM_MOD_DAMAGE_PER_SECOND_SHORT = l == "worn" and 40 or 53.8 } end, GetItemInfo = function() return "a", "b", 5, 60 end }
GetInventoryItemLink = function() return "worn" end
local tip = Obj("tip"); local acts = {}
local ns = { settings = {}, PopupScale = function() return SCALE or .8 end, PopupCompact = function() return false end, HoldTime = function() return 8 end, TITLE_FONT = "f", QualityColor = function() return 1, .5, 0 end, Tooltip = function() return tip end, AddAction = function(n, f) acts[n] = f end, PlayTierSound = function() end }
local D = "DopamineLoot/"
for _, f in ipairs({ "Landing.lua", "Themes.lua", "PopupStyles/Pieces.lua", "PopupStyles/Pen.lua", "PopupStyles/Shared.lua", "PopupStyles/FieldNotes.lua", "PopupStyles/WarBanner.lua",
  "PopupStyles/Storybook.lua", "PopupStyles/VaultLock.lua", "PopupStyles/PowerBars.lua", "PopupStyles/VelvetCase.lua", "PopupStyles/CoinStrap.lua", "PopupStyles/Bounty.lua",
  "PopupStyles/Journal.lua", "PopupStyles/Embers.lua", "PopupStyles/Strips.lua", "PopupStyles/NewLook.lua", "LootStack.lua", "LootShow.lua" }) do assert(loadfile(D .. f))("DopamineLoot", ns) end
for id in pairs(ns.LANDING_NAMES) do
  local f = loadfile(D .. "Landings/" .. id .. ".lua")
  if f then f("DopamineLoot", ns) else print("no landing yet", id) end
end
local driver = frames[#frames]
ns.Stage, ns.Hosted, ns.PlayFile = function() return UIParent end, function() end, PlaySoundFile
ns.Layer = function(_, f, s) f:SetFrameStrata(s) end
assert(loadfile(D .. "ClothesRail.lua"))("DopamineLoot", ns)
do -- the clothes rail: models measured and hung, icons; then a popup wants its place, and the rail lets it have it
  local list = {}
  for i = 1, 3 do list[i] = { id = i, name = "Shoulders of the Long Watch", quality = i + 1, equipLoc = "INVTYPE_2HWEAPON", icon = 1, typeText = "Sword" } end
  local function Rail(s) for _ = 1, s * 60 do now = now + 1 / 60; for _, f in ipairs(frames) do if f ~= driver and f.OnUpdate and f.shown then f.OnUpdate(f, 1 / 60) end end end end
  for n = 1, 3 do NOMODEL = n == 2 or nil; ns.ClothesRail.Show({ list[1], list[2], n > 2 and list[3] or nil }, n); Rail(14); assert(not ns.ClothesRail.On(), "the rail stays") end
  ns.ClothesRail.Show(list, 5); Rail(2); assert(ns.ClothesRail.Busy(true)); Rail(3); ns.ClothesRail.Busy(true); Rail(0.5); assert(not ns.ClothesRail.Busy(true)); Rail(2); assert(not ns.ClothesRail.On())
end
local function Steps(secs) for _ = 1, secs * 60 do now = now + 1 / 60; if driver.OnUpdate then driver.OnUpdate(driver, 1 / 60) end end end
local function Run(item, secs)
  assert(ns.WantsNewPopup(item)); ns.ShowNewPopup(item); local mark = {}
  for i = 1, secs * 60 do now = now + 1 / 60; if driver.OnUpdate then driver.OnUpdate(driver, 1 / 60) else print("over at", ("%.2f"):format(now)); break end end
end
local it = { id = 1, link = "x", quality = 5, name = "Emberheart, Oath of Ash", equipLoc = "INVTYPE_2HWEAPON", newPopup = true, landing = "WK4", test = true, icon = 1 }
Run(it, 20)
for _, f in ipairs(frames) do if f.cam then print("model size", f.sz[1], "cam", f.cam, "at", f.pt[4], f.pt[5]) end end
NOMODEL = true; CX, CY = 900 * .64, 450 * .64; Run(it, 25)
NOMODEL = nil; CX = 0; Run(it, 3); Run(it, 20)

local opened = {}
local step = ns.StyleKit.Step
ns.StyleKit.Step = function(P, ...) step(P, ...); if P.open > 0.9 then opened[P.S.key] = true end end
-- every style, for every rarity: at rest, pointed at (it opens), left again; with a model and with the icon
for _, S in ipairs(ns.POPUP_STYLES) do
  for q = 2, 5 do
    for _, icon in ipairs { false, true } do
      NOMODEL, CX = icon or nil, 0
      it.look = q > 2; it.style, it.quality, it.landing = S.key, q, ns.THEMES[1][q][1]
      Run(it, 5)
      CX = 900 * .64; Steps(1.5); CX = 0; Steps(0.3); CX = 900 * .64; Steps(1); CX = 0; Steps(12)
      assert(not ns.NewPopupBusy(), S.key)
    end
  end
end
it.style = nil
for _, S in ipairs(ns.POPUP_STYLES) do assert(opened[S.key], S.key .. ' never opened') end

-- every landing, short, at its rarity
NOMODEL = nil
for _, t in ipairs(ns.THEMES) do
  for q = 2, 5 do
    for _, id in ipairs(t[q]) do
      if ns.LANDINGS[id] then
        it.landing, it.quality = id, q
        Run(it, 8)
      end
    end
  end
end
-- and what the settings pick
ns.settings = { newPopup = true, popupTheme = "shuffle" }
for q = 2, 5 do for _ = 1, 20 do assert(ns.LandingRarity(ns.LandingFor(q)) == q) end end
ns.settings.popupTheme = "uldum"
assert(ns.LandingFor(3) == "UN4" and ns.LandingFor(5) == "UX" and not ns.WantsNewPopup({ quality = 1 }))
-- the settings page: a preview in its box, a real one that cuts in, and the popup that stands still while its size changes
ns.settings = { newPopup = true, popupTheme = "legion", landing4 = "LS" }
assert(ns.LandingFor(4) == "LS" and ns.LandingFor(5) == "MC")
local box = Obj("box")
local mine = { id = 1, link = "x", quality = 4, name = "Oath", equipLoc = "INVTYPE_2HWEAPON", icon = 1 }
ns.PreviewNewPopup(mine, box); Steps(20)
assert(not ns.NewPopupBusy(), "a preview doesn't count as on the screen")
ns.ShowNewPopup(mine); assert(ns.NewPopupBusy()); Steps(25); assert(not ns.NewPopupBusy())
ns.PreviewNewPopup(mine, box, true); Steps(1); ns.StopPreview(); Steps(1)
-- in every style the popup stands in the middle of its box from its first frame, closed or open (War banner began half its height too low)
local make, laid = ns.StyleKit.Make, nil
ns.StyleKit.Make = function(...) laid = make(...); return laid end
for _, S in ipairs(ns.POPUP_STYLES) do
  local d = { id = 1, link = "x", quality = 5, name = "Oath", equipLoc = "INVTYPE_2HWEAPON", icon = 1, look = true }
  laid = nil
  ns.PreviewNewPopup(d, box, true, { style = S.key, settled = true, auto = true, mute = true })
  local wide
  for _ = 1, 70 do
    Steps(0.05)
    if laid and (laid.open < 0.001 or laid.open > 0.999) then
      local _, y, _, h = S.hit(laid)
      local pt; for _, f in ipairs(frames) do if f.pt and f.pt[2] == box then pt = f.pt end end
      assert(math.abs(pt[5] / 0.52 - (y + h / 2)) < 0.6, ("%s stands %.0f too low"):format(S.key, y + h / 2 - pt[5] / 0.52))
      wide = wide or laid.open > 0.999
    end
  end
  assert(wide, S.key .. " never opened in its box")
  assert(laid, "no style"); ns.StopPreview(); Steps(0.2)
end
ns.StyleKit.Make = make
ns.ShowNewPopup(ns.StillPopup(mine)); Steps(15); assert(ns.NewPopupBusy())
for i = 5, 16 do SCALE = i / 10; ns.ResizeNewPopup(); Steps(0.1) end
ns.LetGoNewPopup(); Steps(2); assert(not ns.NewPopupBusy())
-- several at once, for every style: older ones fold into lines, a small find comes as one, pointing at them opens them
SCALE = nil
local widest, most = 0, 0
local draw = ns.StyleKit.DrawStrip
local seen, openedLine = {}, {}
ns.StyleKit.DrawStrip = function(P, y) assert(y == y); draw(P, y); seen[P.S.key .. P.q] = true; if P.sh > 0.9 then openedLine[P.S.key] = true end end
for _, pos in ipairs { "midright", "bottom" } do
  for _, S in ipairs(ns.POPUP_STYLES) do
    ns.settings = { newPopup = true, newStyle = S.key, popupPos = pos }
    for q = 2, 5 do ns.ShowNewPopup({ id = 1, link = "x", quality = q, look = q > 3, name = "Oath of the Long Winter Moon", equipLoc = "INVTYPE_2HWEAPON", icon = 1 }) end
    for q = 0, 5 do ns.ShowLine({ id = 1, link = "x", quality = q, name = "Oath", equipLoc = "INVTYPE_2HWEAPON", icon = 1 }) end
    for i = 1, 240 do
      Steps(0.1); most = math.max(most, #ns.LootStack.list)
      local s = ns.LootStack.list[math.floor(i / 20) % 3 + 1]; -- (the cursor goes from line to line)
      if s and i % 20 > 6 then local T, k = s.P.T, 0.71; CX, CY = (900 + (T.x + 60) * k) * .64, (450 - (s.y + 10) * k) * .64 else CX, CY = 0, 0 end
    end
    CX, CY = 0, 0; Steps(30)
    assert(not ns.NewPopupBusy(), S.key .. " stays")
    assert(openedLine[S.key], S.key .. " line never opened")
    for q = 0, 5 do assert(seen[S.key .. q], S.key .. q .. " never drawn as a line") end
    ns.LootStack.Preview({ id = 1, link = "x", quality = 2, name = "Oath", equipLoc = "INVTYPE_2HWEAPON", icon = 1 }, box)
  end
end
for _, f in ipairs(frames) do if f.OnUpdate and f ~= driver and f:IsShown() then for _ = 1, 60 do f.OnUpdate(f, 1 / 60) end end end
print("lines at once, at most", most)
print("all played")
