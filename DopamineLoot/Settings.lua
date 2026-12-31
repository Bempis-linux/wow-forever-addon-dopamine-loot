-- Dopamine Loot settings (Options > AddOns > Dopamine Loot; also /dl): the first page (docs/settings-pages.md, round 3).
-- A switch for every feature, whose name opens its page; then where things are and the sound. No tests here: they are on
-- each feature's own page (Look.lua, FeaturePages.lua). Everything is drawn with ns.Kit (PageKit.lua).
local _, ns = ...

-- "Show popups for" choices, shared with the Loot popups page
ns.QUALITY_CHOICES = {
  { 0, "|cff9d9d9dPoor|r and up" },
  { 1, "|cffffffffCommon|r and up" },
  { 2, "|cff1eff00Uncommon|r and up (default)" },
  { 3, "|cff0070ddRare|r and up" },
  { 4, "|cffa335eeEpic|r and up" },
}

-- The features in the order of their pages: ns.FEATURES[key]. flag: the "no..." setting that turns it off; icon: its cell on
-- Media/Features.blp (tools/emblems/features.js); switched: what else happens then. Its page adds page (Look.lua, FeaturePages.lua)
local ORDER = { "popups", "looks", "rain", "pack", "gather", "craft", "skill", "bag", "xp", "level" }
local CELL = { popups = 0, rain = 1, pack = 2, gather = 3, craft = 4, skill = 5, bag = 6, xp = 7, level = 8, looks = 9 }
local F = {
  popups = { name = "Loot popups", intro = "A moment for each good item you loot.", flag = "noPopup" },
  looks = { name = "New appearances", intro = "See it when you collect a look, also without the item.", flag = "noLooks",
    switched = function(on) if not on then ns.ClothesRail.Stop() end end },
  rain = { name = "Loot rain", intro = "Big hauls shoot up and rain down in front of you.", flag = "noRain" },
  pack = { name = "Loot window", intro = "A backpack that fills while you gather, and rows for small finds.", flag = "noPack",
    switched = function(on) if not on and ns.Pack then ns.Pack.End() end end },
  gather = { name = "Gathering", intro = "Herbs, ore, fish and leather come out with a show.", flag = "noGather" },
  craft = { name = "Crafting", intro = "A ring on the cast bar works along with every craft.", flag = "noCraft" },
  skill = { name = "Skill-ups", intro = "A bar shows each skill point and the next unlock.", flag = "noSkillUp" },
  bag = { name = "Bulging bag", intro = "Your backpack swells when it is nearly full.", flag = "noBag",
    switched = function() if ns.SyncBag then ns.SyncBag() end end },
  xp = { name = "XP bar", intro = "Experience lands on the bar with a hit you can see.", flag = "noXP",
    switched = function(on) if not on and ns.XPBar then ns.XPBar.Stop() elseif on and ns.XPRest then ns.XPRest.Restart() end end },
  level = { name = "Level-up", intro = "Lightning on your frame, then the sheet of what you gained.", flag = "noLevelUp",
    switched = function(on) if not on and ns.LevelUp then ns.LevelUp.Stop() end end },
}
ns.FEATURES = F
for _, key in ipairs(ORDER) do
  local f = F[key]
  f.key, f.icon = key, CELL[key]
  function f.On() return not ns.settings[f.flag] end
  function f.Set(on)
    ns.settings[f.flag] = not on or nil
    if f.switched then f.switched(on) end
  end
end

function ns.MoveFrames()
  if ns.EndPreviews then ns.EndPreviews() end
  ns.Mover.Unlock()
end

local home

local function Rows()
  local rows = { { kind = "title", name = "Features" } }
  for _, key in ipairs(ORDER) do
    local f = F[key]
    rows[#rows + 1] = { kind = "feature", name = f.name, about = f.intro, icon = f.icon, get = f.On, set = f.Set,
      off = function() return not f.On() end,
      open = function() if f.page then Settings.OpenToCategory(f.page.category:GetID()) end end }
  end
  local more = {
    { kind = "title", name = "Places on your screen" },
    { kind = "button", name = "Drag frames into place", button = "Move frames", run = ns.MoveFrames,
      about = "A box over each frame you can move. Close this window to see them." },
    { kind = "button", name = "Put them back", button = "Reset positions", run = function() ns.Mover.Reset() end,
      about = "Every frame back where it started." },
    { kind = "title", name = "Sound" },
    { kind = "check", name = "All sounds", about = "Every Dopamine Loot sound at once. The game's own stay as they are.",
      get = function() return not ns.settings.noSound end, set = function(on) ns.settings.noSound = not on or nil end },
    { kind = "choice", name = "Volume follows", choices = { { "SFX", "Sound effects" }, { "Master", "Master" } },
      get = function() return ns.settings.soundChannel or "SFX" end,
      set = function(v) if v == "SFX" then ns.settings.soundChannel = nil else ns.settings.soundChannel = v end end,
      about = function()
        return ns.settings.soundChannel == "Master" and "The game's Master slider. Plays even with effects muted." or "The game's Sound effects slider."
      end },
    { kind = "button", name = "Every popup sound", button = "Play all", about = "Uncommon to Legendary, one after another.",
      run = function() ns.HearPopups() end },
  }
  for _, r in ipairs(more) do rows[#rows + 1] = r end
  return rows
end

-- What your popups sound like, from Uncommon to Legendary
local hearing = 0
function ns.HearPopups()
  hearing = hearing + 1
  local my, at = hearing, 0
  for q = 2, 5 do
    C_Timer.After(at, function()
      if my ~= hearing or ns.settings.noSound or not (home and home.panel:IsVisible()) then return end
      if ns.settings.newPopup then ns.HearLanding(ns.LandingFor(q)) else ns:PreviewPopupSound(q) end
    end)
    at = at + (ns.settings.newPopup and 3.2 or 1.8)
  end
end

local function Create()
  home = ns.Kit.Page({ main = true, name = ns.TITLE, intro = "What is on. Click a name for its settings and to try it out.",
    corner = { "Move frames", ns.MoveFrames }, tabs = { { "", Rows() } } })
end

-- (the game blocks opening the settings during a fight: /dl then opens them as soon as it ends)
function ns:OpenSettings()
  if InCombatLockdown() then ns.openAfterCombat = true; return end
  if home then Settings.OpenToCategory(home.category:GetID()) end
end

ns.OnInit(Create)

-- /dl and the minimap compartment open the settings
function ns:ToggleUI() self:OpenSettings() end
