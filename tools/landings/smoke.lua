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
function M:GetFrameLevel() return 5 end function M:GetFrameStrata() return "MEDIUM" end function M:GetEffectiveScale() return 0.64 end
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
local ns = { settings = {}, PopupScale = function() return SCALE or .8 end, PopupCompact = function() return false end, HoldTime = function() return 8 end, TITLE_FONT = "f", QualityColor = function() return 1, .5, 0 end, Tooltip = function() return tip end, AddAction = function(n, f) acts[n] = f end }
local D = "DopamineLoot/"
for _, f in ipairs({ "Landing.lua", "Themes.lua", "PopupStyles/Pieces.lua", "PopupStyles/Pen.lua", "PopupStyles/Shared.lua", "PopupStyles/FieldNotes.lua", "PopupStyles/WarBanner.lua",
  "PopupStyles/Storybook.lua", "PopupStyles/VaultLock.lua", "PopupStyles/PowerBars.lua", "PopupStyles/VelvetCase.lua", "PopupStyles/CoinStrap.lua", "PopupStyles/Bounty.lua",
  "PopupStyles/Journal.lua", "PopupStyles/Embers.lua", "LootShow.lua" }) do assert(loadfile(D .. f))("DopamineLoot", ns) end
for id in pairs(ns.LANDING_NAMES) do
  local f = loadfile(D .. "Landings/" .. id .. ".lua")
  if f then f("DopamineLoot", ns) else print("no landing yet", id) end
end
local driver = frames[#frames]
local function Steps(secs) for _ = 1, secs * 60 do now = now + 1 / 60; if driver.OnUpdate then driver.OnUpdate(driver, 1 / 60) end end end
local function Run(item, secs)
  assert(ns.WantsNewPopup(item)); ns.ShowNewPopup(item); local mark = {}
  for i = 1, secs * 60 do now = now + 1 / 60; if driver.OnUpdate then driver.OnUpdate(driver, 1 / 60) else print("over at", ("%.2f"):format(now)); break end end
end
local it = { id = 1, link = "x", quality = 5, name = "Emberheart, Oath of Ash", equipLoc = "INVTYPE_2HWEAPON", newPopup = true, landing = "WQ5", test = true, icon = 1 }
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
      it.style, it.quality, it.landing = S.key, q, ns.THEMES[1][q][1]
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
ns.ShowNewPopup(ns.StillPopup(mine)); Steps(15); assert(ns.NewPopupBusy())
for i = 5, 16 do SCALE = i / 10; ns.ResizeNewPopup(); Steps(0.1) end
ns.LetGoNewPopup(); Steps(2); assert(not ns.NewPopupBusy())
print("all played")
