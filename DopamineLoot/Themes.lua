-- Dopamine Loot: the themes of the new popup and their landings (Landings/<id>.lua, made by tools/landings).
-- Each theme has one or more landings per rarity; the first is the one you get when you pick the theme.
local _, ns = ...

ns.THEMES = {
  { key = "sky", name = "From the Sky", [2] = { "XGLf" }, [3] = { "XRsLf" }, [4] = { "XPLf" }, [5] = { "XBif" } },
  { key = "legion", name = "Burning Legion", [2] = { "MG" }, [3] = { "MB" }, [4] = { "MP" }, [5] = { "MC" } },
  { key = "oldgods", name = "Old Gods", [2] = { "YG" }, [3] = { "NB7" }, [4] = { "YM" }, [5] = { "CB", "CW2" } },
  { key = "elemental", name = "Elemental", [2] = { "W6" }, [3] = { "E2" }, [4] = { "LS" }, [5] = { "FS2" } },
  { key = "ravens", name = "Ravens", [2] = { "RS2" }, [3] = { "RV" }, [4] = { "RM2" }, [5] = { "RT" } },
  { key = "uldum", name = "Uldum", [2] = { "UG" }, [3] = { "UN4", "US5" }, [4] = { "UH5" }, [5] = { "UX", "UO" } },
  { key = "pirates", name = "Pirates", [2] = { "PD5" }, [3] = { "PC" }, [4] = { "PR" }, [5] = { "PH2", "PJ" } },
  { key = "crew", name = "Grand Voyage", [2] = { "WA", "YC" }, [3] = { "WJ4", "JW", "BV" }, [4] = { "WZ5", "ZS3", "SP2" }, [5] = { "WK4" } },
}

ns.LANDING_NAMES = {
  XGLf = "Skydrop", XRsLf = "Shooting Stars", XPLf = "Thunderstrike", XBif = "Sunbreak",
  MG = "Fel Flame", MB = "The Summoning", MP = "Unstable Core", MC = "Hellfire",
  YG = "Y'Shaarj, The Last Breath", NB7 = "N'Zoth, The Bargain", YM = "Yogg-Saron, The Madness",
  CB = "C'Thun, The Blink", CW2 = "C'Thun, The Whispers",
  W6 = "Wisps", E2 = "Echo", LS = "Lodestone", FS2 = "Firestorm",
  RS2 = "Something Shiny", RV = "Without a Trace", RM2 = "The Murder", RT = "Black Sun",
  UG = "Last Grain", UN4 = "Night Wind", US5 = "Scarab", UH5 = "Sinkhole", UX = "Glass Storm", UO = "Origination",
  PD5 = "Lucky Doubloon", PC = "True North", PR = "Dead Man's Lantern", PH2 = "Captain's Hoard", PJ = "Jolly Roger",
  WA = "Tangerine", YC = "Rumble Candy", WJ4 = "Star Slam", JW = "Hard to Starboard", BV = "Frozen Note",
  WZ5 = "Pinwheel", ZS3 = "Three Cuts", SP2 = "Flamb\195\169", WK4 = "King's Presence",
}

-- How many takes a landing's sound has (Landings/<id>-<n>.ogg)
function ns.LandingTakes(id) return id == "BV" and 5 or 3 end

-- The landing for loot of this rarity: from the theme picked (setting popupTheme), or any theme with "shuffle"
local lastShuffle = {}
local GONE = { WQ5 = "WK4" } -- a landing taken out, and what plays for those who had picked it (Barrage, 2026-12-31)
-- What you picked for this rarity yourself, whatever the theme: a landing, "shuffle", or nil
function ns.OwnLanding(q)
  local own = ns.settings["landing" .. q]
  own = GONE[own or ""] or own
  return own and (own == "shuffle" or ns.LANDING_NAMES[own]) and own or nil
end
function ns.LandingFor(q)
  q = math.min(q or 1, 5)
  local pick = ns.settings.popupTheme or "sky"
  local own = ns.OwnLanding(q)
  if own and own ~= "shuffle" then return own end
  if own or pick == "shuffle" then -- any landing of this rarity, from every theme, never the same twice in a row
    local all = {}
    for _, t in ipairs(ns.THEMES) do
      for _, id in ipairs(t[q] or {}) do if id ~= lastShuffle[q] then all[#all + 1] = id end end
    end
    lastShuffle[q] = all[1] and all[math.random(#all)]
    return lastShuffle[q]
  end
  for _, t in ipairs(ns.THEMES) do if t.key == pick then return t[q] and t[q][1] end end
  return ns.THEMES[1][q] and ns.THEMES[1][q][1]
end

-- A theme by its key (nil for "shuffle")
function ns.ThemeByKey(key)
  for _, t in ipairs(ns.THEMES) do if t.key == key then return t end end
end

-- The rarity a landing belongs to
function ns.LandingRarity(id)
  for _, t in ipairs(ns.THEMES) do
    for q = 2, 5 do for _, v in ipairs(t[q]) do if v == id then return q end end end
  end
end
