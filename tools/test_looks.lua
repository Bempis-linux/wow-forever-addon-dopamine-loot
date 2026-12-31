-- What happens when the game says a look is collected (Appearances.lua): new or not, on its item's popup or on the rail.
local now, timers, handler, shown, marked, busy, fight = 100, {}, nil, {}, {}, false, false
GetTime = function() return now end
InCombatLockdown = function() return fight end
C_Timer = { After = function(s, f) timers[#timers + 1] = { now + s, f } end,
  NewTicker = function(s, f) local t = { now + s, f, s }; timers[#timers + 1] = t; function t:Cancel() self.off = true end; return t end }
CreateFrame = function() return { RegisterEvent = function() end, SetScript = function(_, _, f) handler = f end } end
-- sources 1 and 2 share a look; 3 has one you had from 4; 5 to 9 are new; 10 is gray
local SRC = {}
for id, visual in pairs { [1] = 11, [2] = 11, [3] = 12, [4] = 12, [5] = 15, [6] = 16, [7] = 17, [8] = 18, [9] = 19, [10] = 20 } do SRC[id] = { itemID = id * 100, visualID = visual, isCollected = id == 4 } end
C_TransmogCollection = { GetSourceInfo = function(id) return SRC[id] end,
  GetAllAppearanceSources = function(v) local l = {}; for id, s in pairs(SRC) do if s.visualID == v then l[#l + 1] = id end end return l end }
local ns = { settings = {}, Secret = function() return false end, AddAction = function() end, Hosted = function() end, Raining = function() return false end,
  PopupsBusy = function() return busy end, MarkLook = function(id) return marked[id] or false end,
  ItemData = function(id, _, _, f) f { id = id, quality = id == 1000 and 0 or id == 900 and 5 or 3 } end,
  ClothesRail = { On = function() return false end, Show = function(list, n) shown[#shown + 1] = { n, list } end } }
assert(loadfile("DopamineLoot/Appearances.lua"))("DopamineLoot", ns)
local function Run(s)
  for _ = 1, s * 10 do
    now = now + 0.1
    for i = #timers, 1, -1 do local t = timers[i]; if t.off then table.remove(timers, i) elseif t[1] <= now then if t[3] then t[1] = t[1] + t[3] else table.remove(timers, i) end; t[2]() end end
  end
end
local function Get(id) SRC[id].isCollected = true; handler(nil, "TRANSMOG_COLLECTION_SOURCE_ADDED", id) end
handler(nil, "PLAYER_ENTERING_WORLD"); Get(8); Run(5); assert(#shown == 0, "right after a loading screen")
Run(3); Get(1); Get(2); Get(3); Run(4)
assert(#shown == 1 and shown[1][1] == 1 and shown[1][2][1].id == 100, "two items with one look, and one you had")
Get(5); local d = { id = 500 }; ns.TakeLook(d); assert(d.look); Run(4); assert(#shown == 1, "its popup has it")
marked[600] = true; Get(6); Run(4); assert(#shown == 1, "its popup was there already")
fight, busy = true, true; Get(7); Get(9); Run(6); fight = false; Run(3); assert(#shown == 1, "a fight, then popups"); busy = false; Run(1)
assert(#shown == 2 and shown[2][1] == 2 and shown[2][2][1].quality == 5, "together, the best first")
Get(10); Run(4); assert(#shown == 2, "gray")
assert(#timers == 0, "nothing keeps running")
print("looks: all right")
