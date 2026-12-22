-- Dopamine Loot's own settings window: what is in it (docs/mockups/settings-window-r8.html, docs/settings-window.md).
-- One entry per feature: its name, color, switch, groups of settings and tests. WindowKit.lua draws the controls,
-- Window.lua the window, WindowCompact.lua the small panel. Adding a setting here puts it on its page and in the search.
--
-- A setting: kind "t" (switch), "s" (slider), "c" (choice), "b" (button), "i" (item ID), "h" (a heading).
--   key      its name in ns.settings; off = true: a "no..." flag (saved means off)
--   def      the default, never saved: a setting back at its default leaves the saved data
--   to, from the saved value from the shown one and back (percent sliders); changed(v) runs after a change
--   o        choices { value, name, what it does }; tip or say(v): the line under the name
--   needs    the id of the switch this depends on; blocked() -> why it does nothing right now
local _, ns = ...

local Win = {}
ns.Win = Win

local RARITY = { [0] = "Poor", "Common", "Uncommon", "Rare", "Epic", "Legendary" }
Win.RARITY = RARITY
Win.LIGHT = { [0] = { 0.78, 0.78, 0.78 }, { 0.96, 0.96, 0.96 }, { 0.47, 1, 0.43 }, { 0.35, 0.68, 1 }, { 0.78, 0.47, 1 }, { 1, 0.69, 0.33 } }

local function UpTo(q, v) return { v or q, RARITY[q] .. (q < 5 and " and up" or ""), nil, q } end
local function Round(v) return math.floor(v + 0.5) end
local function One(v) return (("%.1f"):format(v):gsub("%.0$", "")) end
local function Percent(v) return v / 100 end
local function FromPercent(v) return Round(v * 100) end

local function T(id, key, off, name, def, tip, more)
  local s = more or {}
  s.k, s.id, s.key, s.off, s.name, s.def, s.tip = "t", id, key, off, name, def, tip
  return s
end
local function S(id, key, name, min, max, step, def, unit, tip, more)
  local s = more or {}
  s.k, s.id, s.key, s.name, s.min, s.max, s.step, s.def, s.unit, s.tip = "s", id, key, name, min, max, step, def, unit, tip
  return s
end
local function C(id, key, name, options, def, tip, more)
  local s = more or {}
  s.k, s.id, s.key, s.name, s.o, s.def, s.tip = "c", id, key, name, options, def, tip
  return s
end
local function B(id, name, button, tip, run) return { k = "b", id = id, name = name, bt = button, tip = tip, run = run } end
local function H(name) return { k = "h", name = name } end
local function Fx(key, name, tip, more) return T("fx" .. key, "noRain" .. key, true, name, true, tip, more) end

local function Names(list) local o = {}; for i, n in ipairs(list) do o[i] = { n, n } end; return o end
local function Run(name, arg) return function() ns.RunAction(name, type(arg) == "function" and arg() or arg) end end

-- the rarity the popup and rain tests show (one pick for both)
function Win.TestRarity() return math.max(2, math.min(5, ns.settings.testQuality or 4)) end
function Win.SetTestRarity(q) ns.settings.testQuality, ns.settings.testRainBest = q, q end
local WORDS = { [2] = "uncommon", [3] = "rare", [4] = "epic", [5] = "legendary" }

local HOLDS = { { 2, 0.5 }, { 3, 0.8 }, { 4, 1.2 }, { 5, 1.6 } } -- (View.lua HOLD)
local function HoldLine(v)
  local parts = {}
  for i, h in ipairs(HOLDS) do parts[i] = RARITY[h[1]] .. " " .. One(v / 20 * h[2]) .. " s" end
  return table.concat(parts, ", ") .. "."
end

local SOUND_DEF = { [2] = "UI_TRANSMOG_ITEM_CLICK", [3] = "UI_RAID_LOOT_TOAST_LESSER_ITEM_WON", [4] = "UI_EPICLOOT_TOAST", [5] = "UI_LEGENDARY_LOOT_TOAST" }
local function SoundChoices() -- only the kits this client has
  local list = { { "none", "None" } }
  for _, s in ipairs(ns.POPUP_SOUNDS) do
    if SOUNDKIT and SOUNDKIT[s.key] then list[#list + 1] = { s.key, s.label } end
  end
  return list
end
local ARRIVE = {
  fireflies = "Fireflies burst out, circle the item and drift away.", emerald = "A soft green streak and star flare.",
  geyser = "A column of light shoots up through the item.", sapphire = "A big blue lens flare with a bright star.",
  aurora = "Northern lights ripple up over the item.", disint = "Specks of light swirl in and form the item.",
  pool = "The item rises out of a pool of light.", implode = "Motes rush in, blast out, and a galaxy swirls up.",
  eclipse = "A dark disc over a corona of light, then a burst.", starfall = "Stars streak down onto the item one by one.",
  supernova = "A golden flare across the screen and three shockwaves.", meteors = "Golden meteors rain down around the item.",
  seal = "A ring of golden light stamps down behind it.", simple = "The quiet one: a burst of sparks.",
}
local function Arrivals(q)
  local o = {}
  for i, a in ipairs(ns.ARRIVALS[q]) do o[i] = { a[1], a[2], ARRIVE[a[1]] } end
  return o
end
local function RarityRows()
  local list = {}
  for q = 2, 5 do
    list[#list + 1] = C("arr" .. q, "arrival" .. q, RARITY[q] .. ": arrival", function() return Arrivals(q) end, false, nil,
      { q = q, col = "arrival", first = true })
    list[#list + 1] = C("snd" .. q, "sound" .. q, RARITY[q] .. ": sound", SoundChoices, SOUND_DEF[q], "The game sound this popup plays.",
      { q = q, col = "sound", stay = true, changed = function() ns:PreviewPopupSound(q) end })
    if q > 2 then
      list[#list + 1] = T("ch" .. q, "noChime" .. q, true, RARITY[q] .. ": extra chime", true, "Our own chime on top of the game sound.", { q = q, col = "chime" })
    end
  end
  return list
end

local MONEY = { 0, 1000, 5000, 10000, 50000, 100000, 500000 }
local function MoneyChoices()
  local list, cur, listed = {}, ns.CoinRainMin(), false
  for i, c in ipairs(MONEY) do
    list[i] = { c, c == 0 and "Any amount" or ns.MoneyName(c) }
    listed = listed or c == cur
  end
  if not listed then list[#list + 1] = { cur, ns.MoneyName(cur) } end
  return list
end
local function Bags() if ns.SyncBag then ns.SyncBag() end end
local function XP(name) return function(...) if ns.XPBar and ns.XPBar[name] then ns.XPBar[name](...) end end end

local GATHERS = { { "herb", "Herbalism" }, { "ore", "Mining" }, { "fish", "Fishing" }, { "skin", "Skinning" } }
local function Gather() return ns.settings.testGather or "herb" end
local function Craft() return ns.settings.testCraft or "Tailoring" end
local function Skill() return ns.settings.testSkill or "Mining" end
local function With(get, word) return function() return get() .. " " .. word end end

local item = 19019 -- "Try any item"

local FEATURES = {
  { k = "popup", name = "Loot popups", icon = "INV_Sword_04", color = { 0.56, 0.25, 0.84 }, key = "noPopup", rarity = true,
    sum = function() return Win.Show("style") .. " style, " .. Win.Show("minq") end,
    quick = { "style", "pscale", "pos" },
    groups = {
      { "When", {
        C("minq", "minQuality", "Show popups for", { UpTo(0), UpTo(1), UpTo(2), UpTo(3), UpTo(4) }, 2, "The lowest rarity that gets a popup. Loot rain has its own.", { tint = true }),
        C("low", "popupLow", "One-line popups", {
          { "smart", "Automatic", "Poor and Common come as one line. Uncommon too, unless it's your best find." },
          { "always", "Uncommon and lower", "Poor, Common and Uncommon always come as one line." },
          { "never", "Never", "Every item gets the full popup." } }, "smart"),
        C("combat", "popupCombat", "In combat", {
          { "compact", "One line", "Every popup is a single line until the fight is over." },
          { "same", "Same as always", "Popups show as usual during a fight." },
          { "defer", "Wait", "Popups wait and show when the fight ends." } }, "compact"),
        S("hold", "popupHold", "Time on screen", 40, 300, 10, 100, "%", nil, { to = function(v) return v / 20 end, from = function(v) return Round(v * 20) end, say = HoldLine }),
        C("pmax", "popupMax", "Popups at once", { { 1, "1" }, { 2, "2" }, { 3, "3" } }, 2, "More wait their turn. A better item cuts in."),
      } },
      { "Look", {
        C("style", "popupStyle", "Style", {
          { "relic", "Relic", "The item floats in a soft glow, its name below." }, { "beam", "Beam", "A cone of light rises under the item." },
          { "banner", "Banner", "A ribbon in the item's color with its name on it." }, { "splash", "Splash", "A slanted banner slashes in behind a big name." },
          { "aura", "Aura", "Wisps of light rise behind the item." }, { "achievement", "Achievement", "A round emblem that opens into a bar." },
          { "runes", "Rune decode", "The name starts as runes and settles into letters." }, { "forged", "Forged letters", "Each letter is struck white-hot and cools." } }, "relic",
          nil, { redraw = true }),
        S("pscale", "popupScale", "Size", 50, 160, 5, 80, "%", "How big popups are on your screen.", { to = Percent, from = FromPercent, redraw = true }),
        T("legend", "noLegendMoment", true, "Legendary moment", true, "The screen dims and a comet brings a Legendary down. Never in combat."),
        H("The 3D item"),
        S("zoom", "modelZoom", "Item size", 35, 230, 5, 100, "%", "How big the item is inside its popup.", { to = function(v) return 70 / v end, from = function(v) return Round(70 / v) end, redraw = "frame" }),
        S("tilt", "weaponTilt", "Weapon tilt", 0, 355, 5, 90, "\194\176", "90 stands weapons up. If one is upside down, try 270.", { redraw = "frame" }),
        S("spin", "spinSpeed", "Sway speed", 0, 3, 0.1, 0.9, "", "How fast the item sways from side to side.", { fmt = function(v) return v <= 0 and "Still" or One(v) end }),
      } },
      { "By rarity", RarityRows(), "rarity" },
      { "Place", {
        C("pos", "popupPos", "Position", { { "midright", "Right of you" }, { "upleft", "Upper left" }, { "upper", "Upper middle" },
          { "top", "Top of the screen" }, { "bottom", "Above the action bars" } }, "midright", "Or drag popups anywhere with Move frames.", { extra = { custom = "Where you put it" } }),
        C("mouse", "popupMouse", "Mouse clicks", {
          { "through", "Click through", "Clicks reach the world behind. Pointing at a popup keeps it up." },
          { "item", "Click popups", "Click a popup to close it, Shift-click to link it in chat." } }, "through"),
        { k = "i", id = "item", name = "Try any item", bt = "Show", tip = "Type an item ID to see it as a popup.",
          get = function() return item end, set = function(v) item = v end, run = function() ns.RunAction("model", tostring(item)) end },
      } },
    },
    tests = {
      { "Show one", Run("test", function() return WORDS[Win.TestRarity()] end) },
      { "In combat", Run("test", function() return WORDS[Win.TestRarity()] .. " combat" end) },
      { "Show a pair", Run("testpair") },
    } },

  { k = "rain", name = "Loot rain", icon = "INV_Misc_Coin_01", color = { 0.79, 0.54, 0.12 }, key = "noRain", rarity = true,
    sum = function() return Win.Show("rstyle") .. ", from " .. Win.Get("rmin") .. " items" end,
    quick = { "rstyle", "floor" },
    groups = {
      { "When", {
        S("rmin", "rainMin", "Items for a rain", 2, 20, 1, 3, " items", "Loot this many at once and they rain. Fewer show as popups."),
        C("cmin", "coinRainMin", "Money for a rain", MoneyChoices, 10000, "Looted money rains from this much. Quest money always does."),
        C("always", "rainAlways", "Rain for a single item", { { false, "Never" }, UpTo(2), UpTo(3), UpTo(4), UpTo(5) }, false, "An item this good rains even on its own.", { tint = true }),
        C("incl", "rainMinQuality", "Items in the rain", { { 0, "Everything" }, UpTo(1), UpTo(2), UpTo(3) }, 0, "The lowest rarity that joins the rain.", { tint = true }),
        Fx("Calm", "Calm when repeated", "Rain after rain comes out quicker and quieter."),
      } },
      { "The rain", {
        C("rstyle", "rainStyle", "Animation", {
          { "fountain", "Fountain", "Loot sprays up one by one, the best last and highest." },
          { "burst", "Quick burst", "Everything blows up at once and lands in a second or two." },
          { "bang", "Big bang", "A point of light bursts and loot bounces off every edge." } }, "fountain"),
        C("from", "rainFrom", "Loot comes from", { { "ground", "The middle" }, { "spread", "Along the ground" }, { "below", "Below the screen" }, { "middle", "Mid-screen" } }, "ground",
          "Where the loot shoots up from.", { blocked = function() return ns.settings.rainStyle == "bang" and "The Big bang always starts mid-screen." end }),
        S("floor", "rainFloor", "Landing height", 0, 30, 1, 0, "%", "Raise it to land the loot above your action bars."),
        C("burstS", "openSound", "Burst sound", {
          { "size", "By haul size", "Small hauls stay quiet, a Rare or better gets the big burst." },
          { "always", "Always big", "Every rain starts with the big burst." }, { "never", "Never", "Rains start without a burst sound." } }, "size"),
      } },
      { "Afterwards", {
        C("stay", "stayQuality", "Popups after the rain", { UpTo(2), UpTo(3), UpTo(4) }, 3, "These turn into popups when the rain ends.", { tint = true }),
        Fx("Gather", "Gather into the bag", "Everything else flies into your backpack."),
        C("how", "rainGather", "How it gathers", {
          { "one", "One by one", "Each item flies in with a note of its own." },
          { "vacuum", "Vacuum", "All of it is sucked in with one gulp. Quicker on big hauls." } }, "one", nil, { needs = "fxGather" }),
        T("chord", "rainChord", false, "Chord at the end", false, "A soft chord once the last item is in.", { needs = "fxGather" }),
        Fx("Escape", "Skip with Escape", "Escape ends the rain at once."),
      } },
      { "Effects", {
        H("Movement"),
        Fx("Best", "Best item last", "The best item flies highest and lands last."), Fx("Windup", "Wind-up and burst", "A glow swells where the loot starts."),
        Fx("Hang", "Finale for the best", "It hangs in the air, then slams down."), Fx("Escalate", "Build-up", "Items come out faster and faster."),
        Fx("Hitstop", "Slow-motion hit", "A blink of slow motion on the best landing."), Fx("Spacing", "Spread out", "Landed items slide apart."),
        H("Light and dust"),
        Fx("Beam", "Loot beam", "A pillar of light over Rare and better."), Fx("Landings", "Landings by rarity", "Better items land with sparks."),
        Fx("Trails", "Trails", "Rare and better leave a trail."), Fx("Shadows", "Shadows", "A soft shadow under each item."),
        Fx("Ground", "Ground line", "A faint line where the loot lands."), Fx("Dust", "Dust puff", "A puff where an item first lands."),
        Fx("Pulse", "Screen-edge glow", "The screen's edges glow for an Epic."), Fx("Names", "Item names", "Rare and better show their name."),
        Fx("Poor", "Dull gray items", "Gray items fly lower and smaller."),
        H("Money"),
        Fx("Coins", "Coins", "Money rains as coins, with a total."), Fx("Merge", "Coins merge up", "Silver joins up into gold with a chime.", { needs = "fxCoins" }),
        Fx("Twinkle", "Coins twinkle", "Coins on the ground glint.", { needs = "fxCoins" }),
      }, "grid" },
    },
    with = {
      C("tsize", "testRain", "Items", { { 3, "3 items" }, { 8, "8 items" }, { 15, "15 items" }, { 30, "30 items" }, { 60, "60 items" } }, 8, "How many items the test rains.", { test = true, unit = " items" }),
      C("tmoney", "testMoney", "Money", function()
        local o = {}
        for i, m in ipairs({ { "54c", 54 }, { "35s 20c", 3520 }, { "2g 35s", 23500 }, { "25g", 250000 } }) do o[i] = { m[1], ns.MoneyName(m[2]) } end
        return o
      end, "2g 35s", "How much money the test rains.", { test = true }),
    },
    tests = {
      { "Rain items", Run("rain", function() return tostring(ns.settings.testRain or 8) end) },
      { "Rain money", Run("testcoins", function() return ns.settings.testMoney or "2g 35s" end) },
      { "Quest reward", Run("testquest") },
    } },

  { k = "column", name = "Loot window", icon = "INV_Misc_Bag_10_Green", color = { 0.6, 0.4, 0.2 }, key = "noPack",
    changed = function(on) if not on and ns.Pack then ns.Pack.End() end end,
    sum = function() return Win.Get("auto") and "Opens after " .. Win.Get("packN") .. " gathers" or "Opens from the minimap" end,
    quick = { "packS", "feed" },
    groups = {
      { "Opening", {
        T("auto", "noPackAuto", true, "Opens by itself", true, "It opens once you're really gathering. Off: only from the minimap."),
        S("packN", "packN", "Opens after", 2, 15, 1, 5, " gathers", nil, { needs = "auto", say = function(v) return v .. " gathers within " .. Win.Get("packM") .. " minutes count as a session." end }),
        S("packM", "packMins", "Time window", 2, 30, 1, 10, " min", "How close together those gathers have to be.", { needs = "auto" }),
        S("packE", "packEnd", "Closes after", 5, 60, 5, 15, " min", "Minutes without a gather before it closes."),
        T("packC", "noPackCombat", true, "Hide in combat", true, "It tucks away for a fight and comes back after."),
        T("packMin", "packStartMin", false, "Start minimized", false, "Opens as the little pack."),
      } },
      { "Look and extras", {
        S("packS", "packScale", "Size", 60, 160, 5, 100, "%", "How big the loot window is.", { to = Percent, from = FromPercent }),
        T("packT", "noPackTools", true, "Tools on the pack", true, "Your gathering tools hang on it, and a lantern at night."),
        C("worth", "packWorth", "Haul's worth", { { "auction", "Auction price", "Needs Auctionator or TradeSkillMaster." }, { "vendor", "Vendor price", "What a vendor pays for it." } }, "auction"),
        T("packSnd", "noPackSound", true, "Window sounds", true, "Leather and wood taps as it opens and closes."),
        H("Extras"),
        T("feed", "noFeed", true, "Picked up rows", true, "Small finds list as rows instead of popping up."),
        T("minimap", "noMinimap", true, "Minimap button", true, "Left-click: these settings. Right-click: the loot window.", { changed = function() if ns.Pack then ns.Pack.SyncMinimap() end end }),
        B("best", "Best gold per hour", "Reset", "Forgets this character's record.", function() ns.db.packBest = nil end),
      } },
    },
    tests = { { "Fill it", Run("testgather", With(Gather, "run")) }, { "At night", function() if ns.Pack then ns.Pack.TestNight() end end } } },

  { k = "gather", name = "Gathering", icon = "INV_Misc_Herb_07", color = { 0.25, 0.56, 0.29 }, key = "noGather",
    sum = function() local v = Win.Get("calm"); return v > 0 and "Calms after " .. v or "Never calms down" end,
    quick = {}, tester = "gk",
    groups = { { "Calm", {
      S("calm", "gatherCalm", "Calm down after", 0, 100, 5, 40, " gathers", nil, { fmt = function(v) return v > 0 and v .. " gathers" or "Never" end,
        say = function(v) return v > 0 and "On a long run, effects then get shorter and quieter." or "Every gather plays in full, however long the run." end }),
    } } },
    with = { C("gk", "testGather", "Profession", GATHERS, "herb", "Which gather the tests play.", { test = true }) },
    tests = { { "Gather one", Run("testgather", Gather) }, { "Five in a row", Run("testgather", With(Gather, "run")) },
      { "Something rare", Run("testgather", With(Gather, "rare")) }, { "An unlock", Run("testskill", With(Gather, "unlock")) } } },

  { k = "craft", name = "Crafting", icon = "Trade_BlackSmithing", color = { 0.75, 0.34, 0.16 }, key = "noCraft",
    sum = function() return Win.Get("tray") and "Create All pile on" or "Create All pile off" end,
    quick = { "tray" }, tester = "ck",
    groups = { { "Create All", { T("tray", "noCraftTray", true, "Create All pile", true, "Every item made drops onto a little bench under the profession window.") } } },
    with = { C("ck", "testCraft", "Profession", Names({ "Leatherworking", "Alchemy", "Tailoring", "Engineering", "Cooking", "Blacksmithing", "Enchanting", "First Aid", "Smelting", "Disenchanting" }),
      "Tailoring", "Which craft the tests play.", { test = true }) },
    tests = { { "Craft one", Run("testcraft", With(Craft, "1")) }, { "Create All", Run("testcraft", With(Craft, "6")) },
      { "Sixty quickly", Run("testcraft", With(Craft, "60")) }, { "Every ring", Run("testcraftall") } } },

  { k = "skill", name = "Skill-ups", icon = "INV_Misc_Book_09", color = { 0.18, 0.45, 0.71 }, key = "noSkillUp",
    sum = function() return Win.Show("look") .. " bar" end,
    quick = { "look" }, tester = "sk",
    groups = { { "Look", { C("look", "skillBarLook", "Bar look", {
      { "crafted", "Crafted", "Made of the profession's material, with a tool at its tip." }, { "simple", "Simple", "A plain bar in the profession's color." } }, "crafted") } } },
    with = { C("sk", "testSkill", "Profession", Names({ "Mining", "Herbalism", "Fishing", "Skinning", "Alchemy", "Blacksmithing", "Cooking", "Enchanting", "Engineering", "First Aid", "Leatherworking", "Tailoring" }),
      "Mining", "Which skill the tests raise.", { test = true }) },
    tests = { { "One skill-up", Run("testskillup", With(Skill, "one")) }, { "Fill the bar", Run("testskillup", With(Skill, "fill")) },
      { "Next unlock", Run("testskillup", With(Skill, "unlock")) }, { "Every bar", Run("testcraftskill", "all") } } },

  { k = "bag", name = "Bulging bag", icon = "INV_Misc_Bag_08", color = { 0.36, 0.56, 0.22 }, key = "noBag", changed = Bags,
    sum = function() return Win.Get("count") and "Shows free slots" or "No number" end, quick = { "count" },
    groups = { { "Look", { T("count", "noBagCount", true, "Slots-left number", true, "Your free slots in the bag's corner, a red 0 when it's full.", { changed = Bags }) } } },
    tests = { { "Fill it up", Run("testbag") } } },

  { k = "xp", name = "XP bar", icon = "Spell_Arcane_StarFire", color = { 0.54, 0.31, 0.88 }, key = "noXP",
    changed = function(on) if not on then XP("Stop")() elseif ns.XPRest then ns.XPRest.Restart() end end,
    sum = function() return Win.Get("own") and "Separate bar" or "On the game's bar" end, quick = { "own", "ownW", "ownH" },
    groups = { { "Where", {
      T("own", "xpOwnSpot", false, "Separate XP bar", false, "At its own spot, for when another addon replaces the game's XP bar.", { changed = XP("OwnSpotChanged") }),
      S("ownW", "xpOwnW", "Width", 100, 1600, 10, 570, "", "Match it to your XP bar.", { needs = "own", changed = XP("StandSize") }),
      S("ownH", "xpOwnH", "Height", 4, 40, 1, 10, "", "Match it to your XP bar.", { needs = "own", changed = XP("StandSize") }),
    } } },
    tests = { { "A kill", Run("xpkill", "kill") }, { "A quest", Run("xpquest", "quest") } } },

  { k = "level", name = "Level-up", icon = "INV_Crown_01", color = { 0.82, 0.6, 0.14 }, key = "noLevelUp",
    changed = function(on) if not on and ns.LevelUp then ns.LevelUp.Stop() end end,
    sum = function() return Win.Get("alone") and "Stat sheet only" or "On your frame" end, quick = { "alone", "lscale" },
    groups = { { "Look", {
      T("alone", "levelUpAlone", false, "Stat sheet only", false, "The sheet on its own, at a spot you choose with Move frames.", {
        changed = function() if ns.LevelUp then ns.LevelUp.Stop() end end,
        -- another addon replaced the player frame: there is no frame to play on, so the sheet always stands alone
        forced = function() return not (PlayerFrame and PlayerFrame:IsVisible()) end, forcedWhy = "Always on: another addon replaces your player frame." }),
      S("lscale", "levelUpScale", "Sheet size", 60, 160, 5, 100, "%", "How big the sheet is on its own.", { needs = "alone", to = Percent, from = FromPercent,
        changed = function() if ns.LevelUp then ns.LevelUp.Size() end end }),
    } } },
    tests = { { "Level up", Run("levelup") } } },

  { k = "general", name = "Sound and places", icon = "INV_Misc_Gear_01", color = { 0.47, 0.5, 0.55 },
    sum = function() return Win.Get("sound") and "Sounds on" or "Sounds off" end, quick = { "sound", "move" },
    groups = { { "General", {
      T("sound", "noSound", true, "All sounds", true, "Every Dopamine Loot sound at once."),
      C("chan", "soundChannel", "Volume follows", { { "SFX", "Sound effects", "The game's Sound effects slider." }, { "Master", "Master", "The game's Master slider. Plays even with effects muted." } }, "SFX"),
      B("hear", "Every popup sound", "Play all", "Uncommon to Legendary, one after another.", function()
        for q = 2, 5 do C_Timer.After((q - 2) * 1.6, function() ns:PreviewPopupSound(q) end) end
      end),
      H("Places"),
      B("move", "Drag frames into place", "Move frames", "A box over each frame you can move.", function() Win.MoveFrames() end),
      B("reset", "Put them back", "Reset positions", "Every frame back where it started.", function() ns.Mover.Reset() end),
    } } },
    tests = {} },
}
Win.FEATURES = FEATURES

local features, settings = {}, {} -- by key, by id
for _, f in ipairs(FEATURES) do
  features[f.k] = f
  f.all = {}
  local function Take(list, group)
    for _, s in ipairs(list) do
      s.f, s.group = f, group
      if s.id then settings[s.id] = s end
      if s.id and s.key and not s.test then f.all[#f.all + 1] = s end
    end
  end
  for _, g in ipairs(f.groups) do Take(g[2], g[1]) end
  if f.with then Take(f.with, "Test with") end
end
function Win.Feature(k) return features[k] end
function Win.Setting(id) return settings[id] end

function Win.Choices(s) return type(s.o) == "function" and s.o() or s.o end
function Win.Default(s)
  if s.first then return Win.Choices(s)[1][1] end -- (arrivals: the list's first)
  return s.def
end

-- The value a setting has now, in the units the window shows
local function Read(s)
  local raw = ns.settings[s.key]
  if s.k == "t" then
    if s.forced and s.forced() then return true end
    if s.off then return not raw end
    return raw and true or false
  end
  if raw == nil then return Win.Default(s) end
  if s.from then return s.from(raw) end
  return raw
end
function Win.Get(id) return Read(type(id) == "table" and id or settings[id]) end

-- Listeners hear every change (the pages on screen redraw what they show)
local listeners = {}
function Win.OnChange(fn) listeners[#listeners + 1] = fn end
function Win.Changed(s) for _, fn in ipairs(listeners) do fn(s) end end

function Win.Set(s, v)
  if type(s) == "string" then s = settings[s] end
  if s.forced and s.forced() then return end
  if Read(s) == v then return end
  local raw = v
  if s.k == "t" then
    if s.off then raw = (not v) or nil else raw = v or nil end
  elseif v == Win.Default(s) then raw = nil -- back at the default: nothing saved
  elseif s.to then raw = s.to(v) end
  ns.settings[s.key] = raw
  if s.changed then s.changed(v) end
  Win.Changed(s)
end

function Win.IsOn(f) return not f.key or not ns.settings[f.key] end
function Win.SetOn(f, on)
  if not f.key or Win.IsOn(f) == on then return end
  ns.settings[f.key] = (not on) or nil
  if f.changed then f.changed(on) end
  Win.Changed(nil)
end

-- A value in words: "Relic", "80%", "On"
function Win.Text(s, v)
  if v == nil then v = Read(s) end
  if s.k == "t" then return v and "On" or "Off" end
  if s.k == "s" then
    if s.fmt then return s.fmt(v) end
    return One(v) .. (s.unit or "")
  end
  for _, o in ipairs(Win.Choices(s)) do if o[1] == v then return o[2], o end end
  if s.extra and s.extra[v] then return s.extra[v] end
  return tostring(v) .. (s.unit or "")
end
function Win.Show(id) return (Win.Text(settings[id])) end

-- Why a setting does nothing right now (nil: it works)
function Win.Blocked(s)
  if s.forced and s.forced() then return s.forcedWhy end
  local why = s.blocked and s.blocked()
  if why then return why end
  if s.needs and not Read(settings[s.needs]) then return "Turn on \"" .. settings[s.needs].name .. "\" to use this." end
end

-- The line under a setting's name: what it does as it is set now
function Win.About(s)
  local why = Win.Blocked(s)
  if why then return why end
  if s.say then return s.say(Read(s)) end
  if s.k == "c" then
    local _, o = Win.Text(s)
    if o and o[3] then return o[3] end
  end
  return s.tip or ""
end

function Win.IsChanged(s) return s.key ~= nil and not s.test and not (s.forced and s.forced()) and Read(s) ~= Win.Default(s) end
function Win.ChangedIn(list)
  local out = {}
  for _, s in ipairs(list) do if s.key and Win.IsChanged(s) then out[#out + 1] = s end end
  return out
end

-- Settings whose name, explanation, group, feature or choices hold the text: { { feature, { settings } }, ... }
function Win.Find(text)
  text = strtrim(text):lower()
  local hits = {}
  if text == "" then return hits end
  for _, f in ipairs(FEATURES) do
    local mine = {}
    for _, g in ipairs(f.groups) do
      for _, s in ipairs(g[2]) do
        if s.id then
          local hay = { s.name, g[1], f.name, s.tip or "" }
          if s.k == "c" then for _, o in ipairs(Win.Choices(s)) do hay[#hay + 1] = o[2]; hay[#hay + 1] = o[3] or "" end end
          if table.concat(hay, " "):lower():find(text, 1, true) then mine[#mine + 1] = s end
        end
      end
    end
    if #mine > 0 then hits[#hits + 1] = { f, mine } end
  end
  return hits
end
