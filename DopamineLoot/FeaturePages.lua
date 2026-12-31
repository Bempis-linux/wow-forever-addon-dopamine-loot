-- Dopamine Loot settings pages of every feature but the popups (Look.lua): Loot rain, Loot window, Gathering, Crafting,
-- Skill-ups, Bulging bag, XP bar, Level-up (PageKit.lua; design: docs/settings-pages.md, round 3).
-- The preview plays the real effect: its stage (ns.Stage in Core.lua, normally the whole screen) moves into the box on the
-- page. It goes back when the page closes, a fight starts, frames are moved, or On screen plays it for real.
local _, ns = ...
local K = ns.Kit

---------------------------------------------------------------------------
-- Rows
---------------------------------------------------------------------------
-- A setting whose default is stored as nil (every reader falls back to it), so defaults can still change
local function Get(key, default) return function() local v = ns.settings[key]; if v == nil then return default end return v end end
local function Set(key, default, after)
  return function(v)
    if v == default then ns.settings[key] = nil else ns.settings[key] = v end
    if after then after(v) end
  end
end
local function With(row, more) for k, v in pairs(more or {}) do row[k] = v end return row end
local function Title(name) return { kind = "title", name = name } end
-- "On" for a "no..." flag; Switch: for a setting that is off by default
local function Flag(key, name, about, more)
  local row = With({ kind = "check", name = name, about = about, get = function() return not ns.settings[key] end }, more)
  row.set = function(on) ns.settings[key] = not on or nil; if row.after then row.after(on) end end
  return row
end
local function Switch(key, name, about, more)
  local row = With({ kind = "check", name = name, about = about, get = function() return ns.settings[key] and true or false end }, more)
  row.set = function(on) ns.settings[key] = on or nil; if row.after then row.after(on) end end
  return row
end
-- (a slider's default is stored when picked, as before: these settings always held the number)
local function Slide(key, name, about, lo, hi, step, default, unit, more)
  local row = With({ kind = "slider", name = name, about = about, min = lo, max = hi, step = step, get = Get(key, default),
    text = function(v) return math.floor(v + 0.5) .. unit end }, more)
  row.set = function(v) ns.settings[key] = v; if row.after then row.after(v) end end
  return row
end
-- words: value -> the line that says what the picked one does
local function Choose(key, name, about, choices, default, more)
  local row = With({ kind = "choice", name = name, choices = choices, get = Get(key, default) }, more)
  row.set = Set(key, default, row.after)
  row.about = type(about) == "table" and function() return about[row.get()] or "" end or about
  if type(about) == "table" and type(choices) == "table" then for _, c in ipairs(choices) do c[3] = c[3] or about[c[1]] end end
  return row
end
local function TurnOn(name, on) return function() if not on() then return ("Turn on \"%s\" to use this."):format(name) end end end
local function Percent(v) return math.floor(v * 100 + 0.5) .. "%" end

local NAMES = { [0] = "Poor", "Common", "Uncommon", "Rare", "Epic", "Legendary" }
local function Colored(q, text)
  local r, g, b = ns.QualityColor(q)
  return ("|cff%02x%02x%02x%s|r"):format(r * 255 + 0.5, g * 255 + 0.5, b * 255 + 0.5, text)
end
local function Up(q) return Colored(q, NAMES[q]) .. (q < 5 and " and up" or "") end

---------------------------------------------------------------------------
-- A page and its preview
---------------------------------------------------------------------------
local live -- the page whose preview has a stage

local function Home()
  local p = live
  if not p then return end
  live, ns.quiet = nil, nil
  p.page:Pause()
  ns.HomeStage(p.stage)
  if p.back then p.back() end
end
ns.EndPreviews = Home

-- spec: key (ns.FEATURES), stage and scale (what moves into the box, and how big things are there), height (the box),
-- dress(stage) (after it moved in), stop() (what plays ends at once), back() (after it moved out), rows or tabs,
-- run(screen) -> the seconds it takes, or a function that says if it still plays; controls(page, bar, Pick) -> the test bar
local function Feature(spec)
  local f = ns.FEATURES[spec.key]
  local p = spec
  local page, out -- out: a test on the screen was started from here

  -- quiet: without its sound (the page has just opened)
  local function Play(quiet)
    page:Pause()
    if InCombatLockdown() or not page.panel:IsVisible() then return end
    if live ~= p then Home() end
    ns.DropTests()
    p.stop()
    ns.HostStage(p.stage, page.box, type(p.scale) == "function" and p.scale() or p.scale, function(on, stage)
      if on then if p.dress then p.dress(stage) end else p.stop() end
    end)
    live = p
    page.say:SetText(f.On() and "Preview" or "Preview. It is off: turn it on at the top right.")
    ns.quiet = quiet
    local long = p.run(false)
    page:Later(type(long) == "number" and long or 4, function() ns.quiet = nil end)
  end
  local function OnScreen()
    if InCombatLockdown() then return end
    Home()
    ns.DropTests()
    p.stop()
    out = true
    local t0 = GetTime()
    local long = p.run(true)
    if type(long) == "number" then
      page:Later(long + 0.5, p.stop)
      page:ClearTheWay(function() return GetTime() - t0 < long end)
    else
      page:ClearTheWay(function() return GetTime() - t0 < 2.5 or long() end)
    end
  end
  local function Bar(pg, bar)
    local controls = p.controls and p.controls(pg, bar, function() Play() end) or {}
    if p.what then
      local t = K.Text(bar, 13, K.COL.muted)
      t:SetPoint("LEFT", 10, 0)
      t:SetText(p.what)
    end
    local screen = K.Button(bar, "On screen", OnScreen, "WinPlay")
    screen:SetPoint("RIGHT", -8, 0)
    local here = K.Button(bar, "Preview", function() if pg.panel:IsVisible() and SettingsPanel:GetAlpha() > 0.5 then Play() end end, "WinPlay")
    here:SetPoint("RIGHT", screen, "LEFT", -6, 0)
    return controls
  end
  -- a change plays the preview again, once the value has rested
  local function Changed(row) if row.play then page:Later(0.4, Play) end end

  page = K.Page({ name = f.name, intro = f.intro, preview = p.height, bar = Bar, changed = Changed, tabs = p.tabs,
    switch = { get = f.On, set = function(on) f.Set(on); page:Later(0.1, Play) end },
    shown = function() Play(true) end, hidden = function()
      if live == p then Home() elseif out then ns.DropTests(); p.stop() end
      out = nil
    end })
  p.page, f.page = page, page
  return page
end

-- The controls of a test bar, left to right
local function Row(...)
  local list, prev = { ... }, nil
  for _, c in ipairs(list) do
    c:ClearAllPoints()
    if prev then c:SetPoint("LEFT", prev, "RIGHT", 8, 0) else c:SetPoint("LEFT", 8, 0) end
    prev = c
  end
  return list
end
-- A line across the screen (the landing height while its slider is held) or a frame's outline (an effect's own spot)
local line
local function Line(share)
  if not line then
    line = CreateFrame("Frame", nil, UIParent)
    line:SetFrameStrata("FULLSCREEN_DIALOG")
    line:SetHeight(2)
    K.Rect(line, "ARTWORK", K.COL.gold, 0.9):SetAllPoints()
  end
  line:SetShown(share ~= nil)
  if not share then return end
  line:ClearAllPoints()
  line:SetPoint("LEFT", UIParent, "BOTTOMLEFT", 0, UIParent:GetHeight() * share + 2)
  line:SetPoint("RIGHT", UIParent, "BOTTOMRIGHT", 0, UIParent:GetHeight() * share + 2)
end

---------------------------------------------------------------------------
-- Loot rain
---------------------------------------------------------------------------
local function Rain()
  local what = "items"
  local function Fx(key, name, about, more) return Flag("noRain" .. key, name, about, With({ play = true }, more)) end
  local COINS = { 0, 1000, 5000, 10000, 50000, 100000, 500000 }
  local function Money() -- (a value of yours that isn't in the list stays in it)
    local list, now, listed = {}, ns.CoinRainMin(), false
    for _, c in ipairs(COINS) do list[#list + 1] = { c, c == 0 and "Any amount" or ns.MoneyName(c) }; listed = listed or c == now end
    if not listed then list[#list + 1] = { now, ns.MoneyName(now) } end
    return list
  end
  local function Sizes()
    local list, now, listed = {}, ns.settings.testRain or 8, false
    for _, n in ipairs({ 1, 3, 8, 15, 30, 60 }) do list[#list + 1] = { n, n == 1 and "1 item" or n .. " items" }; listed = listed or n == now end
    if not listed then list[#list + 1] = { now, now .. " items" } end
    return list
  end
  local bangs = function() if ns.RainStyle() == "bang" then return "The Big bang always starts mid-screen." end end
  local gathers = TurnOn("Gather into the bag", function() return not ns.settings.noRainGather end)
  local coins = TurnOn("Coins", function() return not ns.settings.noRainCoins end)
  local page
  local when = {
    Slide("rainMin", "Items for a rain", "Loot this many at once and they rain. Fewer show as popups.", 2, 20, 1, 3, " items"),
    With(Choose("coinRainMin", "Money for a rain", "Looted money rains from this much. Quest money always does.", Money, 10000), { get = ns.CoinRainMin }),
    Choose("rainAlways", "Rain for a single item", "An item this good rains even on its own.",
      { { false, "Never" }, { 2, Up(2) }, { 3, Up(3) }, { 4, Up(4) }, { 5, Up(5) } }, false),
    Choose("rainMinQuality", "Items in the rain", "The lowest rarity that joins the rain.",
      { { 0, "Everything" }, { 1, Up(1) }, { 2, Up(2) }, { 3, Up(3) } }, 0),
    Flag("noRainCalm", "Calm when repeated", "Rain after rain comes out quicker and quieter."),
  }
  local rain = {
    With(Choose("rainStyle", "Animation", { fountain = "Loot sprays up one by one, the best last and highest.",
      burst = "Everything blows up at once and lands in a second or two.", bang = "A point of light bursts and loot bounces off every edge." },
      { { "fountain", "Fountain" }, { "burst", "Quick burst" }, { "bang", "Big bang" } }, "fountain"), { get = ns.RainStyle, play = true }),
    Choose("rainFrom", "Loot comes from", "Where the loot shoots up from.",
      { { "ground", "The middle" }, { "spread", "Along the ground" }, { "below", "Below the screen" }, { "middle", "Mid-screen" } }, "ground",
      { need = bangs, play = true }),
    Slide("rainFloor", "Landing height", "Raise it to land the loot above your action bars.", 0, 30, 1, 0, "%", { play = true,
      after = function(v) if line and line:IsShown() then Line(v / 100) end end,
      held = function(on) Line(on and (ns.settings.rainFloor or 0) / 100 or nil); page:Glass(on) end }),
    Choose("openSound", "Burst sound", { size = "Small hauls stay quiet, a Rare or better gets the big burst.",
      always = "Every rain starts with the big burst.", never = "Rains start without a burst sound." },
      { { "size", "By haul size" }, { "always", "Always big" }, { "never", "Never" } }, "size", { play = true }),
  }
  local after = {
    Choose("stayQuality", "Popups after the rain", "These turn into popups when the rain ends.", { { 2, Up(2) }, { 3, Up(3) }, { 4, Up(4) } }, 3),
    Fx("Gather", "Gather into the bag", "Everything else flies into your backpack."),
    Choose("rainGather", "How it gathers", { one = "Each item flies in with a note of its own.",
      vacuum = "All of it is sucked in with one gulp. Quicker on big hauls." },
      { { "one", "One by one" }, { "vacuum", "Vacuum" } }, "one", { need = gathers, play = true }),
    Switch("rainChord", "Chord at the end", "A soft chord once the last item is in.", { need = gathers }),
    Flag("noRainEscape", "Skip with Escape", "Escape ends the rain at once."),
  }
  local effects = {
    Title("Movement"),
    Fx("Best", "Best item last", "The best item flies highest and lands last."), Fx("Windup", "Wind-up and burst", "A glow swells where the loot starts."),
    Fx("Hang", "Finale for the best", "It hangs in the air, then slams down."), Fx("Escalate", "Build-up", "Items come out faster and faster."),
    Fx("Hitstop", "Slow-motion hit", "A blink of slow motion on the best landing."), Fx("Spacing", "Spread out", "Landed items slide apart."),
    Title("Light and dust"),
    Fx("Beam", "Loot beam", "A pillar of light over Rare and better."), Fx("Landings", "Landings by rarity", "Better items land with sparks."),
    Fx("Trails", "Trails", "Rare and better leave a trail."), Fx("Shadows", "Shadows", "A soft shadow under each item."),
    Fx("Ground", "Ground line", "A faint line where the loot lands."), Fx("Dust", "Dust puff", "A puff where an item first lands."),
    Fx("Pulse", "Screen-edge glow", "The screen's edges glow for an Epic."), Fx("Names", "Item names", "Rare and better show their name."),
    Fx("Poor", "Dull gray items", "Gray items fly lower and smaller."),
    Title("Money"),
    Fx("Coins", "Coins", "Money rains as coins, with a total."), Fx("Merge", "Coins merge up", "Silver joins up into gold with a chime.", { need = coins }),
    Fx("Twinkle", "Coins twinkle", "Coins on the ground glint.", { need = coins }),
  }
  page = Feature({ key = "rain", stage = "rain", scale = 0.5, height = 200, stop = ns.StopRain,
    tabs = { { "When", when }, { "The rain", rain }, { "Afterwards", after }, { "Effects", effects } },
    controls = function(_, bar, play)
      local test = K.Segments(bar, { { "items", "Items" }, { "money", "Money" }, { "quest", "Quest" } }, function() return what end,
        function(v) what = v; page:Sync(); play() end)
      local size = K.Drop(bar, { width = 100, wide = 130, choices = Sizes, get = Get("testRain", 8) }, function(v) Set("testRain", 8)(v); page:Sync(); play() end)
      local best = K.Drop(bar, { width = 112, wide = 150, choices = { { 2, Colored(2, NAMES[2]) }, { 3, Colored(3, NAMES[3]) }, { 4, Colored(4, NAMES[4]) }, { 5, Colored(5, NAMES[5]) } },
        get = Get("testRainBest", 4) }, function(v) Set("testRainBest", 4)(v); page:Sync(); play() end)
      local money = K.Drop(bar, { width = 130, wide = 150, choices = { { "54c", "54 copper" }, { "35s 20c", "35 silver 20" }, { "2g 35s", "2 gold 35" }, { "25g", "25 gold" } },
        get = Get("testMoney", "2g 35s") }, function(v) Set("testMoney", "2g 35s")(v); page:Sync(); play() end)
      Row(test, size, best)
      money:SetPoint("LEFT", test, "RIGHT", 8, 0)
      return { test, size, best, money, { Sync = function() size:SetShown(what == "items"); best:SetShown(what == "items"); money:SetShown(what == "money") end } }
    end,
    run = function()
      if what == "items" then ns.RunAction("rain", tostring(ns.settings.testRain or 8))
      elseif what == "money" then ns.RunAction("testcoins", ns.settings.testMoney or "2g 35s")
      else ns.RunAction("testquest") end
      return ns.Raining
    end })
end

---------------------------------------------------------------------------
-- Loot window and Gathering: one stage (the gathers fly into the window)
---------------------------------------------------------------------------
local function LootDress(stage) -- the loot column beside the middle
  ns.LootColumn:ClearAllPoints()
  ns.LootColumn:SetPoint("TOPRIGHT", stage, "TOP", 300, -14)
end
local function LootBack() ns.Mover.Apply("tally") end

local function Pack()
  local what = "fill"
  local page
  local auto = TurnOn("Opens by itself", function() return not ns.settings.noPackAuto end)
  local function Sessions() return ("%d gathers within %d minutes count as a session."):format(ns.settings.packN or 5, ns.settings.packMins or 10) end
  local opening = {
    Flag("noPackAuto", "Opens by itself", "It opens once you're really gathering. Off: only from the minimap."),
    Slide("packN", "Opens after", Sessions, 2, 15, 1, 5, " gathers", { need = auto }),
    Slide("packMins", "Time window", "How close together those gathers have to be.", 2, 30, 1, 10, " min", { need = auto }),
    Slide("packEnd", "Closes after", "Minutes without a gather before it closes.", 5, 60, 5, 15, " min"),
    Flag("noPackCombat", "Hide in combat", "It tucks away for a fight and comes back after."),
    Switch("packStartMin", "Start minimized", "Opens as the little pack.", { play = true }),
  }
  local look = {
    Slide("packScale", "Size", "How big the loot window is.", 0.6, 1.6, 0.05, 1, "%", { per = 100, text = Percent, after = function(v) ns.Pack.SetScale(v) end }),
    Flag("noPackTools", "Tools on the pack", "Your gathering tools hang on it, and a lantern at night."),
    Choose("packWorth", "Haul's worth", { auction = "Needs Auctionator or TradeSkillMaster.", vendor = "What a vendor pays for it." },
      { { "auction", "Auction price" }, { "vendor", "Vendor price" } }, "auction"),
    Flag("noPackSound", "Window sounds", "Leather and wood taps as it opens and closes."),
    Title("Extras"),
    Flag("noFeed", "Picked up rows", "Small finds list as rows instead of popping up."),
    Flag("noMinimap", "Minimap button", "Left-click: these settings. Right-click: the loot window.", { after = function() ns.Pack.SyncMinimap() end }),
    { kind = "button", name = "Best gold per hour", button = "Reset", about = "Forgets this character's record.", run = function() ns.db.packBest = nil end },
  }
  page = Feature({ key = "pack", stage = "loot", scale = 0.62, height = 230, stop = ns.StopGatherTests, dress = LootDress, back = LootBack,
    tabs = { { "Opening", opening }, { "Look and extras", look } },
    controls = function(_, bar, play)
      return Row(K.Segments(bar, { { "fill", "Filling up" }, { "night", "At night" } }, function() return what end,
        function(v) what = v; page:Sync(); play() end))
    end,
    run = function()
      if what == "night" then ns.Pack.Night(30) end
      for i, kind in ipairs({ "herb", "ore", "skin", "herb", "ore" }) do ns.TestAfter((i - 1) * 0.8, function() ns.RunAction("testgather", kind) end) end
      return 9
    end })
end

local KINDS = { { "herb", "Herbalism" }, { "ore", "Mining" }, { "fish", "Fishing" }, { "skin", "Skinning" } }
local function Gathering()
  local what = "one"
  local page
  page = Feature({ key = "gather", stage = "loot", scale = 0.62, height = 250, stop = ns.StopGatherTests, dress = LootDress, back = LootBack,
    tabs = { { "Calm", {
      Slide("gatherCalm", "Calm down after", function()
        return (ns.settings.gatherCalm or 40) > 0 and "On a long run, effects then get shorter and quieter." or "Every gather plays in full, however long the run."
      end, 0, 100, 5, 40, " gathers", { text = function(v) return v > 0 and math.floor(v + 0.5) .. " gathers" or "Never" end }),
    } } },
    controls = function(_, bar, play)
      return Row(K.Drop(bar, { width = 128, wide = 160, choices = KINDS, get = Get("testGather", "herb") }, function(v) Set("testGather", "herb")(v); page:Sync(); play() end),
        K.Segments(bar, { { "one", "One" }, { "run", "Five in a row" }, { "rare", "Something rare" } }, function() return what end,
          function(v) what = v; page:Sync(); play() end))
    end,
    run = function()
      ns.RunAction("testgather", (ns.settings.testGather or "herb") .. (what ~= "one" and " " .. what or ""))
      return what == "run" and 6.5 or 5.5
    end })
end

---------------------------------------------------------------------------
-- Crafting and Skill-ups
---------------------------------------------------------------------------
local CRAFTS = {}
for i, n in ipairs({ "Leatherworking", "Alchemy", "Tailoring", "Engineering", "Cooking", "Blacksmithing", "Enchanting", "First Aid", "Smelting", "Disenchanting" }) do CRAFTS[i] = { n, n } end
local function Crafting()
  local what = "one"
  local page
  local function Pile() return what ~= "one" and not ns.settings.noCraftTray end -- (the pile beside the ring)
  page = Feature({ key = "craft", stage = "craft", scale = function() return Pile() and 1.1 or 1.8 end, height = 250, stop = ns.StopCraftTest,
    dress = function(stage) stage.aside = Pile() end,
    tabs = { { "Create All", {
      Flag("noCraftTray", "Create All pile", "Every item made drops onto a little bench under the profession window.", { play = true }) } } },
    controls = function(_, bar, play)
      return Row(K.Drop(bar, { width = 138, wide = 170, choices = CRAFTS, get = Get("testCraft", "Tailoring") }, function(v) Set("testCraft", "Tailoring")(v); page:Sync(); play() end),
        K.Segments(bar, { { "one", "One" }, { "six", "Create All" }, { "sixty", "Sixty quickly" } }, function() return what end,
          function(v) what = v; page:Sync(); play() end))
    end,
    run = function()
      local name = ns.settings.testCraft or "Tailoring"
      ns.RunAction("testcraft", name .. (what == "one" and " 1" or what == "six" and " 6" or " 60"))
      return what == "one" and (ns.db and ns.db.castT and ns.db.castT[name] or 3) + 2 or what == "six" and 13 or 35
    end })
end

local function Skills()
  local what = "one"
  local page
  local skills = {}
  for i, n in ipairs({ "Mining", "Herbalism", "Fishing", "Skinning", "Alchemy", "Blacksmithing", "Cooking", "Enchanting", "Engineering",
    "First Aid", "Leatherworking", "Tailoring" }) do skills[i] = { n, n } end
  page = Feature({ key = "skill", stage = "craft", scale = 1.6, height = 250, stop = ns.HideSkillUp,
    dress = function(stage)
      local b = ns.SkillBanner()
      b:ClearAllPoints()
      b:SetPoint("TOP", stage, "TOP", 0, -26)
    end,
    back = function() ns.Mover.Apply("skill") end,
    tabs = { { "Look", {
      Choose("skillBarLook", "Bar look", { crafted = "Made of the profession's material, with a tool at its tip.", simple = "A plain bar in the profession's color." },
        { { "crafted", "Crafted" }, { "simple", "Simple" } }, "crafted", { play = true }) } } },
    controls = function(_, bar, play)
      return Row(K.Drop(bar, { width = 138, wide = 170, choices = skills, get = Get("testSkill", "Mining") }, function(v) Set("testSkill", "Mining")(v); page:Sync(); play() end),
        K.Segments(bar, { { "one", "One point" }, { "fill", "Fill the bar" }, { "unlock", "Unlock" } }, function() return what end,
          function(v) what = v; page:Sync(); play() end))
    end,
    run = function()
      ns.RunAction("testskillup", (ns.settings.testSkill or "Mining") .. " " .. what)
      return what == "fill" and 14 or what == "unlock" and 7 or 5
    end })
end

---------------------------------------------------------------------------
-- Bulging bag, XP bar, Level-up
---------------------------------------------------------------------------
local function Bag()
  Feature({ key = "bag", stage = "bag", scale = 2.4, height = 250, stop = ns.StopBagTest, back = ns.SyncBag, what = "The bag fills up, then empties",
    tabs = { { "Look", {
      Flag("noBagCount", "Slots-left number", "Your free slots in the bag's corner, a red 0 when it's full.", { after = function() ns.SyncBag() end, play = true }) } } },
    run = function() ns.RunAction("testbag"); return 10 end })
end

local function XP()
  local X = ns.XPBar
  local what = "kill"
  local page
  local own = TurnOn("Separate XP bar", function() return ns.settings.xpOwnSpot end)
  local function Held(on) X.ShowOwn(on); page:Glass(on) end
  page = Feature({ key = "xp", stage = "xp", scale = 1.15, height = 250, stop = X.Stop, dress = function() X.Double() end,
    back = function() ns.Mover.Apply("xpfx"); if ns.XPRest then ns.XPRest.Restart() end end,
    tabs = { { "Where", {
      Switch("xpOwnSpot", "Separate XP bar", "At its own spot, for when another addon replaces the game's XP bar.", { after = function() Home(); X.OwnSpotChanged() end, play = true }),
      Slide("xpOwnW", "Width", "Match it to your XP bar.", 100, 1600, 10, 570, "", { need = own, after = X.StandSize, held = Held }),
      Slide("xpOwnH", "Height", "Match it to your XP bar. The effects grow with it.", 4, 40, 1, 10, "", { need = own, after = X.StandSize, held = Held }) } } },
    controls = function(_, bar, play)
      return Row(K.Segments(bar, { { "kill", "A kill" }, { "quest", "A quest" } }, function() return what end, function(v) what = v; page:Sync(); play() end))
    end,
    run = function() ns.RunAction(what == "quest" and "xpquest" or "xpkill", ""); return 6 end })
end

local function Level()
  local L = ns.LevelUp
  local function Forced() return not (PlayerFrame and PlayerFrame:IsVisible()) end
  local function Alone() return ns.settings.levelUpAlone or Forced() end
  local sheet = Switch("levelUpAlone", "Stat sheet only", "The sheet on its own, at a spot you choose with Move frames.", { play = true, after = L.Stop,
    need = function() if Forced() then return "Always on while another addon replaces your player frame." end end })
  sheet.get = function() return Alone() and true or false end
  Feature({ key = "level", stage = "level", scale = 1, height = 250, stop = L.Stop, what = "You gain a level",
    dress = function(stage) L.ShowDouble(not Alone()); L.AloneIn(stage) end,
    back = function() ns.Mover.Apply("levelup") end,
    tabs = { { "Look", { sheet,
      Slide("levelUpScale", "Sheet size", "How big the sheet is on its own.", 0.6, 1.6, 0.05, 1, "%", { per = 100, text = Percent, play = true, after = L.Size,
        need = TurnOn("Stat sheet only", Alone) }) } } },
    run = function() ns.RunAction("levelup"); return 7.5 end })
end

---------------------------------------------------------------------------
-- New appearances
---------------------------------------------------------------------------
local function Looks()
  local what, q, many, style = "popup", 4, "3", nil -- style: tried here only, your own stays as it is
  local page, take = nil, 0
  local rail = TurnOn("Clothes rail", function() return not ns.settings.noLookRail end)
  local function Play(screen)
    if what == "rail" then ns.RunAction("looktest", many); return 8 end
    if screen then ns.RunAction("lookpopup", q .. " " .. (style or "")); return ns.PopupsBusy end
    take = take + 1
    local my, quiet = take, ns.quiet
    ns.TestItemData(q, function(d)
      if my ~= take or what ~= "popup" or not page.panel:IsVisible() then return end
      d.look, d.style = true, style
      ns.PreviewNewPopup(d, page.box, quiet, { boxK = 0.62 }) -- (its landing, then the style: point at it to open it)
    end)
    return 6
  end
  local function Styles()
    local list = { { false, "Your style" } }
    for _, S in ipairs(ns.POPUP_STYLES) do list[#list + 1] = { S.key, S.label } end
    return list
  end
  page = Feature({ key = "looks", stage = "looks", scale = 1.1, height = 250,
    stop = function() ns.ClothesRail.Stop(); ns.StopPreview(); ns.StopTest() end,
    tabs = { { "When", {
      Flag("noLookRail", "Clothes rail", "A look you get without the item slides in on a rail. Several come together."),
      Choose("lookMin", "Looks on the rail", "The lowest rarity that gets the rail.", { { 0, "Everything" }, { 1, Up(1) }, { 2, Up(2) }, { 3, Up(3) }, { 4, Up(4) } }, 2, { need = rail }),
      Flag("noLookMark", "Mark on loot popups", "When the item is yours too, its popup says the look is new.",
        { play = true, need = function() if not ns.settings.newPopup then return "Only the new loot popups have it." end end }),
      { kind = "choice", name = "Try it on a style", about = "Plays the mark on that style in the preview. Your own style stays as it is.", choices = Styles, play = true,
        get = function() return style or false end, set = function(v) style, what = v or nil, "popup" end },
    } } },
    controls = function(_, bar, play)
      local kind = K.Segments(bar, { { "popup", "Loot popup" }, { "rail", "Clothes rail" } }, function() return what end, function(v) what = v; page:Sync(); play() end)
      local rarity = K.Drop(bar, { width = 112, wide = 150, choices = { { 2, Colored(2, NAMES[2]) }, { 3, Colored(3, NAMES[3]) }, { 4, Colored(4, NAMES[4]) }, { 5, Colored(5, NAMES[5]) } },
        get = function() return q end }, function(v) q = v; page:Sync(); play() end)
      local looks = K.Drop(bar, { width = 112, wide = 130, choices = { { "1", "One look" }, { "2", "Two looks" }, { "3", "Three looks" } }, get = function() return many end },
        function(v) many = v; page:Sync(); play() end)
      Row(kind, rarity)
      looks:SetPoint("LEFT", kind, "RIGHT", 8, 0)
      return { kind, rarity, looks, { Sync = function() rarity:SetShown(what == "popup"); looks:SetShown(what == "rail") end } }
    end,
    run = Play })
end

ns.OnInit(function()
  Looks(); Rain(); Pack(); Gathering(); Crafting(); Skills(); Bag(); XP(); Level()
end)
