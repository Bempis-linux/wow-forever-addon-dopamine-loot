-- A character's own popup settings: switching, changing and logging in again may never touch the shared settings, and what
-- one character sets stays its own. lua5.1 tools/uimock/own.lua [saved variables file]
QUIET = true
dofile("tools/uimock/load.lua")
local function Flat(t, pre, out) for k, v in pairs(t or {}) do if type(v) == "table" then Flat(v, pre .. tostring(k) .. ".", out) else out[pre .. tostring(k)] = v end end; return out end
local function Same(a, b, what)
  for k, v in pairs(a) do assert(b[k] == v, what .. ": " .. k .. " " .. tostring(v) .. " -> " .. tostring(b[k])) end
  for k, v in pairs(b) do assert(a[k] ~= nil, what .. ": new " .. k .. " " .. tostring(v)) end
end
local DB, char = DopamineLootDB, DopamineLootCharDB
local shared = Flat(DB.settings, "", {})
-- every key the Loot popups page writes (but the addon-wide sound switch, which it only reads)
local src, keys, n = io.open("DopamineLoot/Look.lua"):read("*a"), {}, 0
for k in src:gmatch("ns%.settings%.(%w+)") do keys[k] = true end
for k in src:gmatch('}, "(%w+)"') do keys[k] = true end
for q = 2, 5 do for _, k in ipairs({ "landing", "arrival", "sound", "noChime" }) do keys[k .. q] = true end end
keys.noPopup, keys.noSound, keys.landing, keys.arrival, keys.sound, keys.noChime = true, nil, nil, nil, nil, nil
assert(keys.popupPos and keys.popupStyle and keys.minQuality and keys.popupMouse)
local function Relog() NS:ADDON_LOADED("DopamineLoot") end
assert(not NS.OwnPopups() and NS.settings == DB.settings and char.popups == nil, "off by default, nothing saved")
NS.SetOwnPopups(true)
for k in pairs(keys) do assert(NS.settings[k] == DB.settings[k], "it starts as a copy: " .. k) end
for k in pairs(keys) do NS.settings[k] = "mine " .. k; n = n + 1 end
NS.Spots("popups", true).popups = { "TOPLEFT", 1, 2 }; NS.Mover.Apply("popups")
Same(shared, Flat(DB.settings, "", {}), "changing its own")
NS.settings.rainMin = 7; assert(DB.settings.rainMin == 7, "every other setting is still the shared one"); DB.settings.rainMin = shared.rainMin
NS.SetOwnPopups(false)
for k in pairs(keys) do assert(NS.settings[k] == shared[k], "off: the shared one again: " .. k) end
Same(shared, Flat(DB.settings, "", {}), "off")
NS.SetOwnPopups(true)
for k in pairs(keys) do assert(NS.settings[k] == "mine " .. k, "on again: as it was left: " .. k) end
assert(NS.Spots("popups").popups[2] == 1)
NS.settings.newPopup, NS.settings.popupPos, NS.settings.popupStyle = true, nil, nil
DopamineLootCharDB = nil; Relog(); assert(not NS.OwnPopups() and NS.settings.popupTheme == shared.popupTheme, "another character")
DopamineLootCharDB = char; Relog(); assert(NS.OwnPopups() and NS.settings.popupTheme == "mine popupTheme", "back on the first one")
Same(shared, Flat(DB.settings, "", {}), "after all")
print(n .. " popup settings: a character's own never touch the shared ones")
