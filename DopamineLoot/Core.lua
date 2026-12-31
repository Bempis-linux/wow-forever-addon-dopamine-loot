-- Dopamine Loot core: namespace, saved data, event dispatch, /dl
local ADDON, ns = ...
_G.DopamineLoot = ns -- for /dump DopamineLoot.db while debugging

ns.TITLE = "Dopamine Loot"
local DB_VERSION = 1

-- Our own tooltip (settings tips, item tooltips on popups), never the game's shared GameTooltip:
-- the game shows unit tooltips with health bars on that one, and with secret values in play our
-- code touching it could leave it "tainted by DopamineLoot". A named global: the template needs one.
local tooltip
function ns.Tooltip()
  if not tooltip then
    tooltip = CreateFrame("GameTooltip", "DopamineLootTooltip", UIParent, "GameTooltipTemplate")
    tooltip:SetFrameStrata("TOOLTIP")
  end
  return tooltip
end

-- Newer clients hide some unit values in combat and instances ("secret values"); passing one on
-- to another API is an error, so check anything read from a unit first
function ns.Secret(v) return issecretvalue ~= nil and issecretvalue(v) or false end

---------------------------------------------------------------------------
-- Saved data: settings are account-wide (DopamineLootDB.settings); game progress is per character
-- (DopamineLootCharDB), since an alt hasn't done what your main has
---------------------------------------------------------------------------
local inits = {}
-- Feature files register setup that needs saved data: ns.OnInit(function() ... end)
function ns.OnInit(fn) inits[#inits + 1] = fn end

-- One character can have loot popups of its own (Loot popups page): DopamineLootCharDB.popups = { on, set, pos }. While it
-- is on, ns.settings reads and writes these keys in set and every other one in the shared settings. The shared settings are
-- never touched by switching, and set stays saved while it is off.
local OWN = {}
for k in ("noPopup newPopup newStyle popupTheme popupScale popupStyle modelZoom weaponTilt spinSpeed noLegendMoment " ..
  "minQuality popupLow popupCombat popupHold popupMax popupPos popupMouse"):gmatch("%S+") do OWN[k] = true end
for q = 2, 5 do for _, k in ipairs({ "landing", "arrival", "sound", "noChime" }) do OWN[k .. q] = true end end
local function UseSettings()
  local shared, own = DopamineLootDB.settings, DopamineLootCharDB.popups
  if not (own and own.on) then ns.settings = shared; return end
  local set = own.set
  ns.settings = setmetatable({}, {
    __index = function(_, k) if OWN[k] then return set[k] end return shared[k] end,
    __newindex = function(_, k, v) if OWN[k] then set[k] = v else shared[k] = v end end })
end
function ns.OwnPopups() local own = ns.db.popups; return own and own.on or false end
local function CopyShared(own)
  own.set, own.pos = {}, {}
  for k in pairs(OWN) do own.set[k] = DopamineLootDB.settings[k] end
  local p = DopamineLootDB.settings.pos and DopamineLootDB.settings.pos.popups
  if p then own.pos.popups = { p[1], p[2], p[3] } end
end
-- on: the first time it starts as a copy of the shared ones, later as this character left it
function ns.SetOwnPopups(on)
  local own = ns.db.popups or {}
  ns.db.popups = own
  if on and not own.set then CopyShared(own) end
  own.on = on and true or false
  UseSettings()
  if ns.Mover then ns.Mover.Apply("popups") end
end
-- where the moved frames are saved (Mover.lua); the popups' own spot belongs to their settings
function ns.Spots(key, make)
  if key == "popups" and ns.OwnPopups() then return ns.db.popups.pos end
  local s = DopamineLootDB.settings
  if make then s.pos = s.pos or {} end
  return s.pos
end

local function InitDB()
  local first = DopamineLootDB == nil -- (never installed before)
  ns.firstInstall = first
  DopamineLootDB = DopamineLootDB or {}
  DopamineLootCharDB = DopamineLootCharDB or {}
  DopamineLootDB.settings = DopamineLootDB.settings or {}
  DopamineLootCharDB.version = DopamineLootCharDB.version or DB_VERSION
  -- gone before 1.0: the dev tools' results and debug logging
  DopamineLootDB.assetCheck, DopamineLootDB.armorTest, DopamineLootDB.settings.debug = nil, nil, nil
  -- 1.7.0 brought the new popups: only a first install starts with them. Everyone else keeps the ones they have until
  -- they switch on the Loot popups page. Saved right away, so nobody's popups ever change by themselves
  local s = DopamineLootDB.settings
  if s.newPopup == nil then s.newPopup = first end
  ns.db = DopamineLootCharDB
  UseSettings()
end

---------------------------------------------------------------------------
-- Events: ns[EVENT_NAME](ns, ...) handles each one; feature files define handlers and call
-- ns:RegisterEvents("EVENT", ...) from an ns.OnInit function
---------------------------------------------------------------------------
local ev = CreateFrame("Frame")
ev:SetScript("OnEvent", function(_, event, ...)
  local fn = ns[event]
  if fn then fn(ns, ...) end
end)
ev:RegisterEvent("ADDON_LOADED")

function ns:RegisterEvents(...)
  for i = 1, select("#", ...) do pcall(ev.RegisterEvent, ev, (select(i, ...))) end
end

function ns:ADDON_LOADED(name)
  if name ~= ADDON then return end
  ev:UnregisterEvent("ADDON_LOADED")
  InitDB()
  for _, fn in ipairs(inits) do -- one broken feature must not stop the ones after it
    local ok, err = pcall(fn)
    if not ok then geterrorhandler()(err) end
  end
end

---------------------------------------------------------------------------
-- Actions: the settings pages' Test buttons run them by name. Feature files add their own:
--   ns.AddAction("rain", function(arg) ... end)    ns.RunAction("rain", "8")
-- The only slash command is /dl, which opens the settings; /dl new shows the What's new window again (the minimap button can be hidden).
---------------------------------------------------------------------------
---------------------------------------------------------------------------
-- Stages: what a feature draws on instead of UIParent (its file says local UIParent = ns.Stage("rain")). A stage lies
-- over the whole screen; a settings page can put one in its preview box for a while (ns.HostStage), where the same
-- effect plays small and cut off at the box's edges. Its frames are never handed to another parent: that would reset
-- which layer they lie in.
---------------------------------------------------------------------------
-- The first preview of a settings page plays without its sound (ns.quiet): our sound files go through these
function ns.PlayFile(...) if not ns.quiet then return PlaySoundFile(...) end end
function ns.PlayGameSound(...) if not ns.quiet then return PlaySound(...) end end

local stages = {}
local era = 0
-- A step of a test that comes later: dropped when a preview has started or ended since (it would play in the wrong place)
function ns.TestAfter(secs, fn)
  local my = era
  C_Timer.After(secs, function() if my == era then fn() end end)
end
function ns.DropTests() era = era + 1 end -- what a test still had coming
function ns.Stage(name)
  local s = stages[name]
  if not s then
    s = CreateFrame("Frame", nil, UIParent)
    s:SetAllPoints(UIParent)
    s.frames, s.layer = {}, {} -- (ns.Layer)
    stages[name] = s
  end
  return s
end
-- A stage's frames get their layer (strata) here. The game draws a frame that cuts off its children as one flat piece, in
-- that frame's own layer, whatever layers the children ask for. So in a preview box the stage and everything on it share
-- one layer over the settings window; left in its own it lay behind the window and every box looked empty (2026-12-31)
local HOSTED = "FULLSCREEN"
local function Lift(s)
  s:SetFrameStrata(s.box and HOSTED or "MEDIUM")
  for _, f in ipairs(s.frames) do f:SetFrameStrata(s.box and HOSTED or s.layer[f]) end
end
function ns.Layer(stage, f, strata)
  if not stage.layer[f] then stage.frames[#stage.frames + 1] = f end
  stage.layer[f] = strata
  f:SetFrameStrata(stage.box and HOSTED or strata)
end
-- on(true) and on(false) dress the stage for the box and undo it (they run after the move, and before the way back)
function ns.HostStage(name, box, k, on)
  local s = ns.Stage(name)
  if s.box then ns.HomeStage(name) end
  era = era + 1
  s:ClearAllPoints()
  s:SetScale(k * box:GetEffectiveScale() / UIParent:GetEffectiveScale())
  s:SetPoint("TOPLEFT", box, "TOPLEFT")
  s:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT")
  s:SetClipsChildren(true)
  s.box, s.undress = box, on
  Lift(s)
  if s.double then s.double:Show() end -- (a stand-in for the game's own frame, only for the box)
  if on then on(true, s) end
end
function ns.HomeStage(name)
  local s = stages[name]
  if not s or not s.box then return end
  era = era + 1
  local undress = s.undress
  s.undress = nil
  if undress then
    local ok, err = pcall(undress, false, s) -- (whatever goes wrong, the stage goes home)
    if not ok then geterrorhandler()(err) end
  end
  s.box = nil
  if s.double then s.double:Hide() end
  Lift(s)
  s:SetClipsChildren(false)
  s:SetScale(1)
  s:ClearAllPoints()
  s:SetAllPoints(UIParent)
end
function ns.Hosted(name) return stages[name] ~= nil and stages[name].box ~= nil end

local actions = {}
function ns.AddAction(name, fn) actions[name] = fn end
function ns.RunAction(name, arg)
  local fn = actions[name]
  if fn then fn(arg or "") end
end

local function OpenSettings() if ns.ToggleUI then ns:ToggleUI() end end
SLASH_DOPAMINELOOT1 = "/dl"
SlashCmdList.DOPAMINELOOT = function(msg)
  if (msg or ""):lower():match("^%s*new%s*$") and ns.News then ns.News.Reopen() else OpenSettings() end
end

-- Minimap addon-compartment entry (## AddonCompartmentFunc in the .toc)
-- (left: settings; right: show or hide the loot window; shift-right: end the gathering session, LootPack.lua;
-- Ctrl with either: the What's new window, NewsCase.lua)
function DopamineLoot_OnCompartmentClick(_, button)
  if IsControlKeyDown() and ns.News then ns.News.Reopen()
  elseif ns.Pack and button == "RightButton" then ns.Pack.Click(button) else OpenSettings() end
end
