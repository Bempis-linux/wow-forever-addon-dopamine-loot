-- Dopamine Loot, new appearances (1.7.0): the game says you collected a look you didn't have. If its item just landed in
-- your bags and gets a new popup, the popup carries the mark (PopupStyles/NewLook.lua). Any other look comes on the clothes
-- rail (ClothesRail.lua), all that arrived together on one, once popups, rain and the fight are over.
local _, ns = ...

local MATCH = 2.5      -- seconds a look waits for its item's popup before it goes to the rail
local QUIET_START = 6  -- after a loading screen the game may go through your bags: nothing of that is news
local looks = {}       -- { id, t, d (its item data) }: seen, and not shown yet
local seen = {}        -- looks shown this session, by their number: two items with the same look can come together
local since = 0

function ns.LooksOn() return ns.settings.enabled ~= false and not ns.settings.noLooks end
function ns.LookMin() return ns.settings.lookMin or 2 end

local function Info(source)
  local fn = C_TransmogCollection and C_TransmogCollection.GetSourceInfo
  local ok, info = pcall(fn, source)
  return ok and type(info) == "table" and info.itemID and info or nil
end
-- Did you have this look already, from another item?
local function Had(info, source)
  local ok, all = pcall(C_TransmogCollection.GetAllAppearanceSources, info.visualID)
  if not ok or type(all) ~= "table" then return false end
  for _, id in pairs(all) do
    local other = id ~= source and Info(id)
    if other and other.isCollected then return true end
  end
  return false
end

local ticker
local function Tick()
  local now, ready, waits = GetTime(), {}, false
  for _, l in ipairs(looks) do
    if now - l.t < MATCH then waits = true elseif l.d then ready[#ready + 1] = l.d end
  end
  if waits or InCombatLockdown() or ns.PopupsBusy() or ns.Raining() or ns.ClothesRail.On() or ns.Hosted("looks") then return end
  looks = {}
  ticker:Cancel()
  ticker = nil
  if #ready == 0 or not ns.LooksOn() or ns.settings.noLookRail then return end
  table.sort(ready, function(a, b) return (a.quality or 0) > (b.quality or 0) end) -- the best three hang on it
  ns.ClothesRail.Show({ ready[1], ready[2], ready[3] }, #ready)
end

local function New(source, again)
  local info = Info(source)
  if not info then
    if not again then C_Timer.After(0.4, function() New(source, true) end) end
    return
  end
  local visual = info.visualID or source
  if seen[visual] or info.visualID and Had(info, source) then return end
  seen[visual] = true
  if ns.MarkLook(info.itemID) then return end -- its popup is there already
  local l = { id = info.itemID, t = GetTime() }
  looks[#looks + 1] = l
  ns.ItemData(info.itemID, 1, "look", function(d)
    if (d.quality or 0) >= ns.LookMin() then l.d = d end
  end)
  ticker = ticker or C_Timer.NewTicker(0.4, Tick)
end

-- A popup is about to show this item: is its look new? Then it isn't for the rail anymore
function ns.TakeLook(item)
  for i, l in ipairs(looks) do
    if l.id == item.id and not item.test then
      table.remove(looks, i)
      item.look = true
      return
    end
  end
end

local ev = CreateFrame("Frame")
pcall(ev.RegisterEvent, ev, "TRANSMOG_COLLECTION_SOURCE_ADDED")
pcall(ev.RegisterEvent, ev, "PLAYER_ENTERING_WORLD")
ev:SetScript("OnEvent", function(_, event, source)
  if event == "PLAYER_ENTERING_WORLD" then since = GetTime(); return end
  if not ns.LooksOn() or GetTime() - since < QUIET_START or ns.Secret(source) or not source then return end
  New(source)
end)

---------------------------------------------------------------------------
-- Tests (the New appearances page)
---------------------------------------------------------------------------
-- Serpent's Shoulders, Cruel Barb, Cape of the Brotherhood
local SAMPLE = { 5404, 5191, 5193 }
ns.AddAction("looktest", function(arg) -- how many looks, 1 to 3
  local n = math.max(1, math.min(3, tonumber(arg) or 1))
  local list, got, gone = {}, 0, false
  local function Go()
    if gone or got == 0 then return end
    gone = true
    local all = {}
    for i = 1, 3 do if list[i] then all[#all + 1] = list[i] end end
    ns.ClothesRail.Show(all, #all)
  end
  for i = 1, n do
    ns.ItemData(SAMPLE[i], 1, "look", function(d)
      d.test = true
      if not list[i] then list[i] = d; got = got + 1 end
      if got == n then Go() end
    end)
  end
  ns.TestAfter(1.2, Go)
end)
-- a popup whose item brought a new look
ns.AddAction("lookpopup", function(arg)
  local q, style = arg:match("^(%d*)%s*(%a*)") -- (style: its key, else yours)
  ns.TestItemData(tonumber(q) or 4, function(d)
    d.look, d.newPopup, d.style = true, true, style ~= "" and style or nil
    ns:ShowLoot(d)
  end)
end)
