-- Dopamine Loot "Loot popups" settings page (PageKit.lua; design: docs/settings-pages.md, round 3). It holds everything
-- about popups: the new ones (LootShow.lua) or, with "Old popups" picked, the ones from before 1.7.0 with all their
-- settings. The preview plays a real popup in a box on the page; On screen plays the same thing for real.
local _, ns = ...
local K = ns.Kit

local page, view
local pick = { q = 4, what = "one", own = nil } -- the test: rarity, which one, an item loaded by its ID
local items = {} -- rarity -> the item the preview shows, kept so that only what you change changes
local itemID = 19019
local RARITY = { [2] = "Uncommon", [3] = "Rare", [4] = "Epic", [5] = "Legendary" }

local function New() return ns.settings.newPopup end
local function Old() return not ns.settings.newPopup end
local function Colored(q, text)
  local r, g, b = ns.QualityColor(q)
  return ("|cff%02x%02x%02x%s|r"):format(r * 255 + 0.5, g * 255 + 0.5, b * 255 + 0.5, text)
end

---------------------------------------------------------------------------
-- The preview
---------------------------------------------------------------------------
local BOX_H = 214
local gen = 0

-- The old popups: their own view in the box (without the arrival, which needs the screen)
local function ShowOld(item)
  if not view then
    view = CreateFrame("Frame", nil, page.box)
    ns.CreateView(view)
    view:SetPoint("CENTER", 0, -4)
    view:SetScript("OnUpdate", function(self, dt) self:Tick(math.min(dt, 0.1)) end)
  end
  view:Show()
  view:SetItem(item)
  view:SetScale(math.min(0.8 * ns.PopupScale(), (BOX_H - 14) / view:GetHeight(), 600 / view:GetWidth()))
end

local function Say(text) page.say:SetText(text or "Preview") end

-- quiet: without its sound (the page has just opened)
local function Play(quiet)
  gen = gen + 1
  local my, q = gen, pick.q
  local function Go(item)
    items[q] = items[q] or item
    if my ~= gen or not page.panel:IsVisible() then return end
    local d = {}
    for k, v in pairs(item) do d[k] = v end
    d.test, d.compact = true, pick.what == "combat" and ns.PopupCompact(d, true) or false
    ns.StopPreview()
    if view then view:Hide() end
    local combat = ns.settings.popupCombat or "compact"
    if pick.what == "combat" then
      Say(combat == "compact" and "In a fight: one line" or combat == "defer" and "It waits, and shows when the fight ends"
        or "In a fight: the same as always")
    elseif pick.what == "pair" then
      Say(q > 2 and ns.settings.popupLow ~= "never" and "An Uncommon looted with it comes as one line" or "They show one after another")
    else Say() end
    if New() and not d.compact then ns.PreviewNewPopup(d, page.box, quiet)
    else
      ShowOld(d)
      if not quiet and not ns.settings.noSound then ns:PreviewPopupSound(d.compact and 2 or q) end
    end
  end
  if pick.own then return Go(pick.own) end
  if items[q] then return Go(items[q]) end
  ns.TestItemData(q, Go)
end

local function OnScreen()
  ns.StopPreview()
  if view then view:Hide() end
  Say()
  if pick.what == "one" and pick.own then
    local d = {}
    for k, v in pairs(pick.own) do d[k] = v end
    d.test, d.push = true, true
    ns:ShowLoot(d)
  elseif pick.what == "pair" then ns.RunAction("testpair")
  else ns.RunAction("test", RARITY[pick.q]:lower() .. (pick.what == "combat" and " combat" or "")) end
  page:ClearTheWay(ns.PopupsBusy)
end

local function Bar(p, bar)
  local rarity = K.Segments(bar, { { 2, "Uncommon" }, { 3, "Rare" }, { 4, "Epic" }, { 5, "Legendary" } },
    function() return not pick.own and pick.q end, function(q) pick.q, pick.own = q, nil; Play() end, ns.QualityColor)
  rarity:SetPoint("LEFT", 8, 0)
  local what = K.Segments(bar, { { "one", "One" }, { "combat", "In combat" }, { "pair", "A pair" } },
    function() return pick.what end, function(v) pick.what = v; Play() end)
  what:SetPoint("LEFT", rarity, "RIGHT", 8, 0)
  local screen = K.Button(bar, "On screen", OnScreen, "WinPlay")
  screen:SetPoint("RIGHT", -8, 0)
  local here = K.Button(bar, "Preview", function() if p.panel:IsVisible() and SettingsPanel:GetAlpha() > 0.5 then Play() end end, "WinPlay")
  here:SetPoint("RIGHT", screen, "LEFT", -6, 0)
  p.here = here
  return { rarity, what }
end

---------------------------------------------------------------------------
-- The rows
---------------------------------------------------------------------------
-- A setting whose default is stored as nil (every reader falls back to it), so defaults can still change
local function Choice(row, key, default)
  row.kind = "choice"
  row.get = function() local v = ns.settings[key]; if v == nil then return default end return v end
  row.set = function(v) if v == default then ns.settings[key] = nil else ns.settings[key] = v end end
  return row
end
local function About(row, words) -- the line under a choice says what the picked one does
  row.about = function() return words[row.get()] or "" end
  return row
end
-- "On" for a "no..." flag
local function Flag(row, key)
  row.kind = "check"
  row.get = function() return not ns.settings[key] end
  row.set = function(on) ns.settings[key] = not on or nil end
  return row
end
local function Percent(v) return math.floor(v * 100 + 0.5) .. "%" end

local STYLE_ABOUT = {
  relic = "The item floats in a soft glow, its name below.", beam = "A cone of light rises under the item.",
  banner = "A ribbon in the item's color with its name on it.", splash = "A slanted banner slashes in behind a big name.",
  aura = "Wisps of light rise behind the item.", achievement = "A round emblem that opens into a bar.",
  runes = "The name starts as runes and settles into letters.", forged = "Each letter is struck white-hot and cools.",
}
local ARRIVAL_ABOUT = {
  fireflies = "Fireflies burst out, circle the item and drift away.", emerald = "A soft green streak and star flare.",
  geyser = "A column of light shoots up through the item.", sapphire = "A big blue lens flare with a bright star.",
  aurora = "Northern lights ripple up over the item.", disint = "Specks of light swirl in and form the item.",
  pool = "The item rises out of a pool of light.", implode = "Motes rush in, blast out, and a galaxy swirls up.",
  eclipse = "A dark disc over a corona of light, then a burst.", starfall = "Stars streak down onto the item one by one.",
  supernova = "A golden flare across the screen and three shockwaves.", meteors = "Golden meteors rain down around the item.",
  seal = "A ring of golden light stamps down behind it.", simple = "Quieter: a burst of sparks.",
}

local function Themes()
  local list = {}
  for _, t in ipairs(ns.THEMES) do
    local names = {}
    for q = 2, 5 do names[#names + 1] = Colored(q, ns.LANDING_NAMES[t[q][1]]) end
    list[#list + 1] = { t.key, t.name, table.concat(names, ", ") }
  end
  list[#list + 1] = { "shuffle", "Shuffle", "A different animation every time, from every theme." }
  return list
end

local look = {
  { kind = "choice", name = "Popups", choices = { { true, "New" }, { false, "Old popups" } },
    get = function() return ns.settings.newPopup and true or false end,
    set = function(v) ns.settings.newPopup = v end, replay = true,
    about = function()
      return New() and "Each rarity lands with its own animation and sound. Your old popups keep their settings."
        or "The popups from before 1.7.0, just as you set them up."
    end },
  Choice({ name = "Theme", when = New, wide = 340, replay = true, choices = Themes, about = function()
    local t = ns.settings.popupTheme or "sky"
    if t == "shuffle" then return "A different animation every time, from every theme." end
    return "Which animations bring your loot in. Change a single rarity under By rarity."
  end }, "popupTheme", "sky"),
  Choice({ name = "Style", when = Old, wide = 330, replay = true, choices = function()
    local list = {}
    for i, s in ipairs(ns.STYLES) do list[i] = { s.key, (s.label:gsub(" %(default%)", "")), STYLE_ABOUT[s.key] } end
    return list
  end }, "popupStyle", "relic"),
  { kind = "slider", name = "Size", about = "How big popups are on your screen.", min = 0.5, max = 1.6, step = 0.05, per = 100, text = Percent,
    get = ns.PopupScale, set = function(v) ns.settings.popupScale = v; ns.ResizeNewPopup() end, size = true,
    -- held: the panel turns to glass and a popup stands on the screen at its real size
    held = function(on)
      if not New() then return end
      if on then
        gen = gen + 1
        ns.StopPreview()
        local my, q = gen, pick.q
        local function Go(item)
          items[q] = items[q] or item
          if my == gen then ns.ShowNewPopup(ns.StillPopup(item)); page:Glass(true) end
        end
        if pick.own or items[q] then Go(pick.own or items[q]) else ns.TestItemData(q, Go) end
      else
        gen = gen + 1
        ns.LetGoNewPopup()
        page:Glass(false)
      end
    end },
  { kind = "choice", name = "Legendary moment", when = Old, replay = true, choices = { { true, "On" }, { false, "Off" } },
    get = function() return not ns.settings.noLegendMoment end, set = function(v) ns.settings.noLegendMoment = not v or nil end,
    about = "The screen dims and a comet brings a Legendary down. Never in combat." },
  { kind = "title", name = "The 3D item", when = Old },
  { kind = "slider", name = "Item size", when = Old, about = "How big the item is inside its popup.", min = 35, max = 230, step = 5,
    text = function(v) return math.floor(v + 0.5) .. "%" end, frame = true,
    get = function() return math.floor(70 / ns.ModelZoom() + 0.5) end, set = function(v) ns.settings.modelZoom = 70 / math.max(v, 1) end },
  { kind = "slider", name = "Weapon tilt", when = Old, about = "90 stands weapons up. If one is upside down, try 270.", min = 0, max = 355, step = 5,
    get = ns.WeaponTilt, set = function(v) ns.settings.weaponTilt = v end, frame = true },
  { kind = "slider", name = "Sway speed", when = Old, about = "How fast the item sways from side to side. 0 keeps it still.", min = 0, max = 3, step = 0.1,
    get = ns.SpinSpeed, set = function(v) ns.settings.spinSpeed = v end },
}
look[3].get = ns.PopupStyle -- (a style that was taken out counts as Relic)
About(look[3], STYLE_ABOUT)

-- By rarity: the new popups pick an animation, the old ones an arrival, a sound and a chime
local rarity = {}
local function SoundOptions()
  local list = { { "none", "None" } }
  for _, s in ipairs(ns.POPUP_SOUNDS) do -- (a sound this client doesn't have isn't offered)
    if SOUNDKIT and SOUNDKIT[s.key] then list[#list + 1] = { s.key, s.label } end
  end
  return list
end
for q = 2, 5 do
  rarity[#rarity + 1] = Choice({ name = function() return Colored(q, RARITY[q]) end, when = New, wide = 300, q = q, replay = true,
    about = function()
      if ns.settings["landing" .. q] then return "Always this one, whatever your theme." end
      local t = ns.settings.popupTheme or "sky"
      if t == "shuffle" then return "A different one every time." end
      return "Your theme plays " .. ns.LANDING_NAMES[ns.LandingFor(q)] .. "."
    end,
    choices = function()
      local list = { { "theme", "From your theme" } }
      for _, t in ipairs(ns.THEMES) do for _, id in ipairs(t[q]) do list[#list + 1] = { id, ns.LANDING_NAMES[id], t.name } end end
      return list
    end }, "landing" .. q, "theme")
end
for q = 2, 5 do
  local label, sound = ns.ARRIVALS[q], ns.SOUND_ROWS[q - 1]
  rarity[#rarity + 1] = { kind = "title", name = RARITY[q], when = Old }
  local arrivals = {}
  for i, a in ipairs(label) do arrivals[i] = { a[1], a[2], ARRIVAL_ABOUT[a[1]] } end
  local arrival = Choice({ name = "Arrival", when = Old, wide = 330, q = q, replay = true, choices = arrivals }, "arrival" .. q, label[1][1])
  arrival.about = function() return (ARRIVAL_ABOUT[ns.ArrivalFor(q)] or "") .. " Press On screen to see it." end
  rarity[#rarity + 1] = arrival
  rarity[#rarity + 1] = Choice({ name = "Sound", when = Old, stay = true, hear = q, choices = SoundOptions,
    about = q == 2 and "For Uncommon and lower. Picking a sound plays it." or "Picking a sound plays it." }, "sound" .. q, sound.default)
  if q > 2 then rarity[#rarity + 1] = Flag({ name = "Extra chime", when = Old, hear = q, about = "Our own chime on top of the game sound." }, "noChime" .. q) end
end

local lowest = {}
for i, c in ipairs(ns.QUALITY_CHOICES) do lowest[i] = { c[1], (c[2]:gsub(" %(default%)", "")) } end
local when = {
  { kind = "choice", name = "Show popups for", choices = lowest, about = "The lowest rarity that gets a popup. Loot rain has its own.",
    get = ns.MinQuality, set = function(v) ns.settings.minQuality = v ~= 2 and v or nil end },
  About(Choice({ name = "One-line popups", choices = { { "smart", "Automatic" }, { "always", "Uncommon and lower" }, { "never", "Never" } } }, "popupLow", "smart"), {
    smart = "Poor and Common come as one line. Uncommon too, unless it's your best find.",
    always = "Poor, Common and Uncommon always come as one line.", never = "Every item gets the full popup." }),
  About(Choice({ name = "In combat", fight = true, choices = { { "compact", "One line" }, { "same", "Same as always" }, { "defer", "Wait" } } }, "popupCombat", "compact"), {
    compact = "Every popup is a single line until the fight is over.", same = "Popups show as usual during a fight.",
    defer = "Popups wait and show when the fight ends." }),
  { kind = "slider", name = "Time on screen", min = 2, max = 15, step = 0.5, per = 20, text = function(v) return math.floor(v * 20 + 0.5) .. "%" end,
    get = function() return ns.settings.popupHold or 5 end, set = function(v) ns.settings.popupHold = v end,
    about = function()
      local s = {}
      for q = 2, 5 do s[#s + 1] = ("%s %.1f s"):format(RARITY[q], ns.HoldTime(q)):gsub("%.0 s", " s") end
      return table.concat(s, ", ") .. "."
    end },
  { kind = "choice", name = "Popups at once", when = Old, choices = { { 1, "1" }, { 2, "2" }, { 3, "3" } }, get = ns.PopupMax,
    set = function(v) ns.settings.popupMax = v ~= 2 and v or nil end, about = "More wait their turn. A better item cuts in." },
}

local function Positions()
  local list = {}
  for _, p in ipairs(ns.POPUP_POSITIONS) do list[#list + 1] = { p.key, (p.label:gsub(" %(default%)", "")) } end
  return list
end
local place = {
  Choice({ name = "Position", choices = Positions, about = "Or drag popups anywhere with Move frames." }, "popupPos", "midright"),
  { kind = "button", name = "Drag popups into place", button = "Move frames", about = "Shows a box for each frame you can move. Close this window to see them.",
    run = function() ns.Mover.Unlock() end },
  About(Choice({ name = "Mouse clicks", when = Old, choices = { { "through", "Click through" }, { "item", "Click popups" } } }, "popupMouse", "through"), {
    through = "Clicks reach the world behind. Pointing at a popup keeps it up.", item = "Click a popup to close it, Shift-click to link it in chat." }),
  { kind = "item", name = "Try any item", button = "Load", about = "Type an item ID to load it in the preview. On screen then shows it for real.",
    get = function() return itemID end, set = function(v) itemID = v end,
    run = function()
      ns.ItemData(itemID, 1, "loot", function(d)
        d.quality = math.max(d.quality or 2, 2)
        pick.own, pick.q, pick.what = d, math.min(d.quality, 5), "one"
        page:Sync()
        Play()
      end)
    end },
}

---------------------------------------------------------------------------
-- What a change shows
---------------------------------------------------------------------------
local function Changed(row)
  if row.hear then
    if not ns.settings.noSound then ns:PreviewPopupSound(row.hear) end
  elseif row.q or row.replay or row.fight then
    if row.q and pick.q ~= row.q then pick.q, pick.own = row.q, nil end
    pick.what = row.fight and "combat" or "one"
    page:Sync()
    Play()
  elseif view and view:IsShown() then
    if row.frame and view.mode == "model" then view:Frame() end
    if row.size then view:SetScale(math.min(0.8 * ns.PopupScale(), (BOX_H - 14) / view:GetHeight(), 600 / view:GetWidth())) end
  end
end

ns.OnInit(function()
  page = K.Page({
    name = "Loot popups", intro = "A moment for each good item you loot.", preview = BOX_H, bar = Bar, changed = Changed,
    switch = { get = function() return not ns.settings.noPopup end, set = function(on) ns.settings.noPopup = not on or nil end },
    tabs = { { "Look", look }, { "By rarity", rarity }, { "When", when }, { "Place", place } },
    shown = function() Play(true) end,
    hidden = function() gen = gen + 1; ns.StopPreview(); if view then view:Hide() end end,
  })
end)

function ns:OpenLook() if page then Settings.OpenToCategory(page.category:GetID()) end end
