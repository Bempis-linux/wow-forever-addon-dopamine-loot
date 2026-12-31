-- The Loot popups page in the stand-in: lua5.1 tools/uimock/page.lua [new|old] [tab 1-4] [list]
CHARW = 0.6
dofile("tools/uimock/mock.lua")
local mode, tab, extra = arg[1] or "new", tonumber(arg[2] or 1), arg[3]
THEME = os.getenv("THEME")
wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
UnitName = function() return "Emberheart" end
GetTime = function() return 0 end
STANDARD_TEXT_FONT = "f"
InCombatLockdown = function() return false end
IsMouseButtonDown = function() return false end
GetCursorPosition = function() return 0, 0 end
SOUNDKIT = setmetatable({}, { __index = function() return 1 end })
SettingsPanel = CreateFrame("Frame", nil, UIParent)
SettingsPanel:SetSize(920, 724); SettingsPanel:SetPoint("CENTER")
local r = SettingsPanel:CreateTexture(nil, "BACKGROUND"); r:SetColorTexture(0.06, 0.05, 0.04, 1); r:SetAllPoints()
Settings = { RegisterCanvasLayoutSubcategory = function(_, panel) panel:SetParent(SettingsPanel); panel:SetPoint("TOPLEFT", 235, -80); panel:SetSize(665, 601); PANEL = panel; return { GetID = function() return 1 end } end }
local inits, played = {}, {}
local colors = { [0] = { .6, .6, .6 }, { 1, 1, 1 }, { .12, 1, 0 }, { 0, .44, .87 }, { .64, .21, .93 }, { 1, .5, 0 } }
local ns = { FEATURES = { popups = { name = "Loot popups", intro = "A moment for each good item you loot.", On = function() return true end, Set = function() end } }, settings = { newPopup = mode == "new", popupTheme = THEME, landing5 = os.getenv("L5"), landing3 = os.getenv("L3") }, ItemData = function(id, _, _, f) f({ id = id, quality = 5, name = "x" }) end, Mover = { Unlock = function() end }, OnInit = function(f) inits[#inits + 1] = f end, AddAction = function() end, RunAction = function(...) played[#played + 1] = table.concat({ ... }, " ") end,
  QualityColor = function(q) local c = colors[q]; return c[1], c[2], c[3] end, ArrivalFor = function(q) return ({ [2] = "fireflies", [3] = "sapphire", [4] = "implode", [5] = "supernova" })[q] end,
  MinQuality = function() return 2 end, PopupMax = function() return 2 end, PopupScale = function() return 0.8 end, ModelZoom = function() return .7 end, WeaponTilt = function() return 90 end, SpinSpeed = function() return .9 end,
  PopupStyle = function() return "relic" end, HoldTime = function(q) return 5 * ({ .5, .5, .8, 1.2, 1.6 })[q] end, PopupCompact = function() return false end,
  StopPreview = function() end, PreviewNewPopup = function(d, _, l) played[#played + 1] = "preview " .. d.quality .. " " .. tostring(l) end, PreviewPopupSound = function() end, ResizeNewPopup = function() end, PopupsBusy = function() return false end,
  StillPopup = function(d) return d end, ShowNewPopup = function() end, LetGoNewPopup = function() end,
  db = {}, OwnPopups = function() return os.getenv("OWN") ~= nil end, SetOwnPopups = function() end,
  TestItemData = function(q, f) f({ id = 1, quality = q, name = "Emberheart" }) end, CreateView = function(v) v.SetItem = function() end; v.Tick = function() end; v:SetSize(200, 180) end }
local function Load(f) assert(loadfile("DopamineLoot/" .. f))("DopamineLoot", ns) end
local function Table(file, from) -- a data table out of a file that needs the whole game to load
  local s = io.open("DopamineLoot/" .. file):read("*a")
  local i = assert(s:find(from, 1, true)); local e = s:find("\n}\n", i, true)
  assert(loadstring("local ns = ...\n" .. s:sub(i, e + 1)))(ns)
end
for _, f in ipairs { "Themes", "PopupStyles/Pieces", "PopupStyles/Pen", "PopupStyles/Shared", "PopupStyles/FieldNotes", "PopupStyles/WarBanner", "PopupStyles/Storybook", "PopupStyles/VaultLock", "PopupStyles/PowerBars",
  "PopupStyles/VelvetCase", "PopupStyles/CoinStrap", "PopupStyles/Bounty", "PopupStyles/Journal", "PopupStyles/Embers", "PopupStyles/Strips", "LootStack", "Emblems", "PageKit" } do Load(f .. ".lua") end
Table("Arrivals.lua", "ns.ARRIVALS = {"); Table("Sounds.lua", "ns.POPUP_SOUNDS = {"); Table("Sounds.lua", "ns.SOUND_ROWS = {"); Table("View.lua", "ns.STYLES = {"); Table("Settings.lua", "ns.QUALITY_CHOICES = {"); Table("Popup.lua", "ns.POPUP_POSITIONS = {")
Load("Look.lua")
for _, f in ipairs(inits) do f() end
PANEL:Show()
local function Walk(o, fn) for _, c in ipairs(o) do fn(c) end end
-- the tabs are the buttons with a label naming them
local names, buttons = { "Look", "By rarity", "When", "Place" }, {}
for _, o in ipairs(ALL or {}) do if o.kind == "Button" and o.label then buttons[o.label.text or ""] = o end end
buttons[names[tab]]:Click()
if extra == "list" then
  for _, o in ipairs(ALL) do if o.kind == "Button" and o.label and o:IsVisible() and o.label.text == arg[4] then o:Click() end end
elseif extra == "click" then -- everything on the page once: nothing may fail, and no setting may change by just looking
  local n = #ALL
  for i = 1, n do local o = ALL[i]; if o.kind == "Button" and o.scripts.OnClick and o:IsVisible() then o:Click(); if o.scripts.OnEnter then o.scripts.OnEnter(o); o.scripts.OnLeave(o) end end end
  io.stderr:write("clicked, played ", #played, "\n")
end
io.write(Dump())
