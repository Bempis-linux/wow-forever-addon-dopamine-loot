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
  ns.settings, ns.db = DopamineLootDB.settings, DopamineLootCharDB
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
