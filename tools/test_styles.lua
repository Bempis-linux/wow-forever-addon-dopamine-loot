-- The popup styles' shared part without the game: an item's stats by name, and the hover sounds. lua5.1 tools/test_styles.lua
math.randomseed(3)
local played, now = {}, {}
RESISTANCE0_NAME, RESISTANCE2_NAME, RESISTANCE3_NAME, ITEM_MOD_MANA_REGENERATION_SHORT = "Armor", "Fire Resistance", "Nature Resistance", "Mana Regeneration per 5 sec"
C_Item = { GetItemStats = function(l) return l == "worn" and {} or now end, GetItemInfo = function() return "x", "x", 1, 10 end }
GetInventoryItemLink = function() return "worn" end
PlaySoundFile = function(f) played[#played + 1] = f end
local none = function() end
local ns = { settings = {}, Pen = setmetatable({ Clamp = function(v) return v < 0 and 0 or v > 1 and 1 or v end, C = function() return {} end,
  Seg = function(v, a, b) return math.max(0, math.min(1, (v - a) / (b - a))) end, EaseInOut = function(t) return t end,
  Lerp = function(a, b, t) return a + (b - a) * t end, Width = function(s, px) return #s * px * 0.5 end }, { __index = function() return none end }) }
assert(loadfile("DopamineLoot/PopupStyles/Shared.lua"))("DopamineLoot", ns)
local Kit = ns.StyleKit

now = { ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 41.8, ITEM_MOD_NATURE_RESISTANCE_SHORT = 9, RESISTANCE3_NAME = 9, ITEM_MOD_FIRE_RESISTANCE_SHORT = 8,
  ITEM_MOD_MANA_REGENERATION_SHORT = 1, ITEM_MOD_BIG_LUCK_SHORT = 2 }
local g = Kit.Gear { link = "new", equipLoc = "INVTYPE_WEAPON", name = "Thunderfury" }
local seen = {}
for _, s in ipairs(g.stats) do assert(not seen[s[2]], "twice: " .. s[2]); seen[s[2]] = s[1] end
assert(seen["Nature Resistance"] == 9 and seen["Fire Resistance"] == 8 and seen["Mana per 5 sec"] == 1 and seen["Big Luck"] == 2, "names")

-- every time you point at it all its sounds play: after it closed, and when you come back while it is still closing
local S = ns.NewPopupStyle { key = "t", lay = none, beats = function(_, add) add(0.02, "o1"); add(0.3, "g1"); add(0.5, "g2") end }
now = { RESISTANCE0_NAME = 20 }
local P = Kit.Make(S, { link = "new", equipLoc = "INVTYPE_HEAD", name = "Hat" }, { q = 3, foot = 0, tall = 10, half = 5, h = 10 })
local function Run(time, over) for _ = 1, time * 60 do Kit.Step(P, 1 / 60, true, over) end local n = #played; played = {}; return n end
assert(Run(2, false) == 0)
assert(Run(1.5, true) == 3); Run(1, false)
assert(Run(1.5, true) == 3, "second hover"); Run(0.35, false)
assert(Run(1.5, true) == 3, "back while closing"); Run(0.05, false)
assert(Run(1.5, true) == 0, "a slip over the edge is no new hover")
print("styles: ok")
