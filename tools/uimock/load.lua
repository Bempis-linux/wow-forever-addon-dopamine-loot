-- Loads the whole addon in toc order in the stand-in, runs its setup and checks what an update may never do: change a
-- setting. lua5.1 tools/uimock/load.lua [saved variables file]
dofile("tools/uimock/mock.lua")
VERB = {}; for v in ("Get Set Is Has Can Does Enable Disable Register Unregister Create Clear Add Remove Play Stop Raise Lower Hook Start Highlight Insert Lock Unlock Refresh Try Num Copy Apply Rotate Reset Propagate Freeze Undress Dress Equip Pause Finish Restart Advance Show Hide Update Desaturate"):gmatch("%a+") do VERB[v] = true end
local real = getmetatable(UIParent).__index
local soft = setmetatable({}, { __call = function() end, __index = function(t) return t end })
getmetatable(UIParent).__index = function(o, k) local v = real(o, k); if v == nil and k ~= "Text" and type(k) == "string" and VERB[k:match("^%u%l+") or ""] then
  if k:match("^Get.*Texture$") or k:match("^Create") or k == "GetFontString" then return function(self) return self:CreateTexture() end end
  return function() return nil end
end; return v end
wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
GetTime = function() return 0 end; STANDARD_TEXT_FONT = "f"; InCombatLockdown = function() return false end
IsMouseButtonDown = InCombatLockdown; GetCursorPosition = function() return 0, 0 end; geterrorhandler = function() return function(e) BAD = (BAD or 0) + 1; print("setup error:", e) end end
hooksecurefunc = function() end; SlashCmdList = {}; UISpecialFrames = {}; tinsert = table.insert; strsplit = function(_, s) return s end; date = os.date; time = os.time
SettingsPanel = CreateFrame("Frame", nil, UIParent); PlayerFrame = CreateFrame("Frame", nil, UIParent)
PANELS = {}
Settings = { RegisterCanvasLayoutSubcategory = function(_, panel, name) PANELS[#PANELS + 1] = { panel, name }; if not QUIET then print("page", name) end; return { GetID = function() return 1 end } end, RegisterCanvasLayoutCategory = function(p, name) table.insert(PANELS, 1, { p, name }); if not QUIET then print("page", name) end; return { GetID = function() return 1 end } end, RegisterAddOnCategory = function() end, OpenToCategory = function() end }
CreateColor = function(r, g, b, a) return { r = r, g = g, b = b, a = a, SetRGB = function() end, SetRGBA = function() end, GetRGB = function() return r, g, b end } end
CreateVector3D = CreateColor
Mixin = function(a) return a end
Enum = setmetatable({}, { __index = function() return soft end })
local known = {}
setmetatable(_G, { __index = function(_, k) if type(k) == "string" and k:match("^C_%u") then return soft end; if not known[k] then known[k] = true end end })
TIMERS = {}
local function Timer(after, fn, every, n) local t = { at = GetTime() + after, fn = fn, every = every, n = n }; function t:Cancel() self.off = true end; function t:IsCancelled() return self.off end; TIMERS[#TIMERS + 1] = t; return t end
C_Timer = { After = function(s, f) Timer(s, f) end, NewTimer = function(s, f) return Timer(s, f) end, NewTicker = function(s, f, n) return Timer(s, f, s, n) end }
if GAME then GAME() end
if arg[1] then dofile(arg[1]) end
local function Copy(t, pre, out) for k, v in pairs(t or {}) do if type(v) == "table" then Copy(v, pre .. tostring(k) .. ".", out) else out[pre .. tostring(k)] = v end end; return out end
local first = DopamineLootDB == nil
local before = Copy(DopamineLootDB and DopamineLootDB.settings, "", {})
local ns, core = {}, nil
for line in io.lines("DopamineLoot/DopamineLoot.toc") do
  line = line:gsub("[\r\n]", ""):gsub("\\", "/")
  if line:match("%.lua$") and not line:match("^Landings") then local f = assert(loadfile("DopamineLoot/" .. line)); f("DopamineLoot", ns) end
end
ns:ADDON_LOADED("DopamineLoot")
NS = ns
print("loaded; new popups:", ns.settings.newPopup, "first install:", first)
assert(ns.settings.newPopup == (first or before.newPopup or false))
local after = Copy(ns.settings, "", {})
for k, v in pairs(before) do if after[k] ~= v then error("setting changed: " .. k .. " " .. tostring(v) .. " -> " .. tostring(after[k])) end end
for k, v in pairs(after) do if before[k] == nil then print("new setting", k, v) end end
assert(not BAD, "setup errors")
