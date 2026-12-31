CHARW = 0.6 -- (letters as wide as the game draws our font at this size, measured on a screenshot 2026-12-31)
-- Every settings page of the whole addon in the stand-in: opens each one, goes through its tabs, runs time, presses its test
-- buttons. Looking and testing may change no setting. lua5.1 tools/uimock/pages.lua [saved variables file]
-- ALLOFIT=1: presses everything there is, on every tab (settings do change then; nothing may fail).
-- PAGE="Loot rain" [TAB=2] writes that page as JSON for draw.js to PAGE.json's place given in OUT.
QUIET = true
local now = 0
local PLAIN = { [15211] = 2, [5191] = 3, [12784] = 4, [19019] = 5 }
function GAME() -- the little of the game that the previews ask for
  GetTime = function() return now end
  GetInventoryItemLink = function() end; UnitLevel = function() return 24 end; UnitClass = function() return "Mage", "MAGE", 8 end
  UnitXP = function() return 5200 end; UnitXPMax = function() return 14000 end; GetXPExhaustion = function() return nil end; UnitName = function() return "You" end
  UnitStat = function() return 40, 45, 5, 0 end; UnitPowerType = function() return 0, "MANA" end; SetPortraitTexture = function() end; GetMoney = function() return 0 end; IsInInstance = function() return false end; UnitExists = function() return false end; PlaySound = function() return true, 1 end; PlaySoundFile = PlaySound; StopSound = function() end
  GetFramerate = function() return 60 end; GetScreenWidth = function() return 1920 end; GetScreenHeight = function() return 1080 end; IsShiftKeyDown = function() return false end; IsControlKeyDown = IsShiftKeyDown; IsAltKeyDown = IsShiftKeyDown
  UnitHealth = function() return 900 end; UnitHealthMax = UnitHealth; UnitPower = UnitHealth; UnitPowerMax = UnitHealth; UnitIsDeadOrGhost = IsShiftKeyDown
  C_Item = setmetatable({ GetItemInfoInstant = function(id) return PLAIN[id] and id, "Weapon", "Sword", "INVTYPE_WEAPON", 135316, 2, 7 end,
    GetItemInfo = function(id) id = tonumber(id) or 15211; return "Item " .. id, "|cffffffff|Hitem:" .. id .. "|h[Item]|h|r", PLAIN[id] or 1, 30, 20, "Weapon", "Sword", 1, "INVTYPE_WEAPON", 135316, 100, 2, 7 end,
    IsItemDataCachedByID = function() return true end, GetItemStats = function() return {} end }, { __index = function() return function() end end })
end
dofile("tools/uimock/load.lua")
LOOKS = {} -- (what the New appearances page plays: rarity and style)
NS.ShowNewPopup = function(d) if d.box and d.look then LOOKS[d.quality .. (d.style or "")] = true end end -- (the landings are not loaded here: page.lua tries those)
SettingsPanel:SetSize(920, 724); SettingsPanel:SetPoint("CENTER")
PlayerFrame:SetSize(232, 100); PlayerFrame:SetPoint("TOPLEFT", 200, -30); PlayerFrame.healthbar = CreateFrame("StatusBar", nil, PlayerFrame); PlayerFrame.healthbar:SetSize(124, 20); PlayerFrame.healthbar:SetPoint("TOPLEFT", 87, -43)
PlayerFrame.manabar = CreateFrame("StatusBar", nil, PlayerFrame); PlayerFrame.manabar:SetSize(124, 10); PlayerFrame.manabar:SetPoint("TOPLEFT", 87, -61)
local back = SettingsPanel:CreateTexture(nil, "BACKGROUND"); back:SetColorTexture(0.06, 0.05, 0.04, 1); back:SetAllPoints()
for _, p in ipairs(PANELS) do p[1]:SetParent(SettingsPanel); p[1]:SetPoint("TOPLEFT", 235, -80); p[1]:SetSize(665, 601); p[1]:Hide() end
local function Copy(t, pre, out) for k, v in pairs(t or {}) do if type(v) == "table" then Copy(v, pre .. tostring(k) .. ".", out) else out[pre .. tostring(k)] = v end end; return out end
local was = Copy(NS.settings, "", {})
local bad, where = {}, ""
local function Same()
  if os.getenv("ALLOFIT") then return end
  local is = Copy(NS.settings, "", {})
  for k, v in pairs(was) do if is[k] ~= v then bad[#bad + 1] = where .. ": setting " .. k .. " " .. tostring(v) .. " -> " .. tostring(is[k]) end end
  for k, v in pairs(is) do if was[k] == nil then bad[#bad + 1] = where .. ": new setting " .. k .. " = " .. tostring(v) end end
  was = is
end
local function Try(what, f, ...)
  local a = { ... }
  local ok, e = xpcall(function() f(unpack(a)) end, function(m) return m .. "\n" .. debug.traceback("", 2):sub(1, 700) end)
  if not ok then bad[#bad + 1] = where .. ", " .. what .. ": " .. e end
end
-- What plays in a preview box: the box cuts it off, and the game draws a frame that cuts off its children as one flat
-- piece in its own layer. So the stage must lie over the settings window (HIGH in the game) with everything on it in the
-- same layer; each page must draw something there; and nothing of it may stay behind when the page closes.
SettingsPanel:SetFrameStrata("HIGH")
local OVER = { DIALOG = true, FULLSCREEN = true, FULLSCREEN_DIALOG = true }
local STAGES = { "bag", "looks", "loot", "craft", "level", "rain", "xp" }
local drew, told = {}, {}
local function Tell(m) if not os.getenv("ALLOFIT") and not told[m] then told[m] = true; bad[#bad + 1] = where .. ": " .. m end end
local function OnStage(o, box) local q = o.parent; while q and not box[q] do q = q.parent end; return q and box[q] end
local function Seen()
  local box = {}
  for _, n in ipairs(STAGES) do local s = NS.Stage(n); if s.box then
    box[s] = n
    if not OVER[s:GetFrameStrata()] then Tell("the " .. n .. " preview lies in " .. s:GetFrameStrata() .. ", under the settings window") end
  end end
  if not next(box) then return end
  for i = 1, #ALL do local o = ALL[i]
    if (o.kind == "tex" or o.kind == "fs" or o.kind == "PlayerModel") and o:IsVisible() then
      local n = OnStage(o, box)
      if n then
        drew[where:match("^[^/]+"):gsub(" $", "")] = true
        local st = (o.kind == "PlayerModel" and o or o.parent):GetFrameStrata()
        if st ~= NS.Stage(n):GetFrameStrata() then Tell("the " .. n .. " preview has a piece in " .. st .. ", not its stage's layer") end
      end
    end
  end
end
local function Left()
  local box, n = {}, {}
  for _, k in ipairs(STAGES) do box[NS.Stage(k)] = k end
  for i = 1, #ALL do local o = ALL[i]; if (o.kind == "tex" or o.kind == "fs") and (o.alpha or 1) > 0 and o:IsVisible() then local k = OnStage(o, box); if k then n[k] = (n[k] or 0) + 1 end end end
  return n
end
-- the controls of the test bar must end before its Preview button
local function BarFits(panel)
  for _, q in ipairs(NS.Kit.pages) do if q.panel == panel and q.bar and q.bar.controls then
    local function Edge(o, out) for _, b in ipairs(ALL) do if b.kind == "Button" and b:IsVisible() and b:GetLeft() then
      local u = b; while u and u ~= q.bar do u = u.parent end
      if u and b.label then out[#out + 1] = b end end end end
    local list, at = {}, nil
    Edge(q.bar, list)
    for _, b in ipairs(list) do if b.label.text == "Preview" then at = b:GetLeft() end end
    for _, b in ipairs(list) do if at and b.label.text ~= "Preview" and b.label.text ~= "On screen" and b.label.text ~= "Back to settings" and b:GetRight() > at - 6 then Tell(("%s runs %d px under Preview"):format(b.label.text, b:GetRight() - at)) end end
  end end
end
local ticks = 0
local function Run(sec, step)
  step = step or 1 / 15
  for _ = 1, sec / step do
    now = now + step
    for i = #TIMERS, 1, -1 do local t = TIMERS[i]; if t.off then table.remove(TIMERS, i) elseif t.at <= now then
      if t.every and (not t.n or t.n > 1) then t.at = t.at + t.every; t.n = t.n and t.n - 1 else table.remove(TIMERS, i) end
      Try("timer", t.fn, t)
    end end
    for i = 1, #ALL do local o = ALL[i]; local u = o.scripts.OnUpdate; if u and o:IsVisible() then Try("time", u, o, step) end end
    ticks = ticks + 1; if ticks % 5 == 0 then Seen() end
    if #bad > 200 then return end
  end
end
local function Buttons(p)
  local out = {}
  for _, o in ipairs(ALL) do if o.kind == "Button" and o.scripts.OnClick and o:IsVisible() then
    local q = o; while q and q ~= p do q = q.parent end
    if q then out[#out + 1] = o end
  end end
  return out
end
-- what may be pressed without changing a setting: the tabs and the test bar's buttons with a word on them
local function Harmless(p, b)
  for _, q in ipairs(NS.Kit.pages) do if q.panel == p then
    for _, t in ipairs(q.tabs) do if t.button == b then return true end end
    local o = b; while o and o ~= q.bar do o = o.parent end
    return o ~= nil and q.bar ~= nil and b.v == nil or b.v ~= nil and o ~= nil
  end end
end
local want, tab = os.getenv("PAGE"), tonumber(os.getenv("TAB") or 1)
for _, p in ipairs(PANELS) do
  if want and p[2] == want or not want and p[2] ~= "Loot popups" then -- (that page has page.lua: its landings are not loaded here)
    where = p[2]
    local before = Left()
    Try("open", p[1].Show, p[1])
    Run(0.6)
    BarFits(p[1])
    if want then
      for _, q in ipairs(NS.Kit.pages) do if q.panel == p[1] then q:Pick(q.tabs[tab]) end end
      Run(tonumber(os.getenv("T") or 1))
      local f = io.open(os.getenv("OUT") or "/tmp/page.json", "w"); f:write(Dump()); f:close()
    end
    Same()
    local list = Buttons(p[1])
    if os.getenv("ALLOFIT") then
      for _, q in ipairs(NS.Kit.pages) do if q.panel == p[1] then for _, t in ipairs(q.tabs) do
        q:Pick(t)
        for _, b in ipairs(Buttons(p[1])) do list[#list + 1] = b; if b.scripts.OnEnter then Try("hover", b.scripts.OnEnter, b); Try("hover", b.scripts.OnLeave, b) end
          if b:IsVisible() then where = p[2] .. " / " .. t.button.label.text .. " / " .. (b.label and b.label.text or "?"); Try("press", b.Click, b); Run(0.2, 0.05) end end
      end end end
    end
    for _, b in ipairs(list) do
      local name = b.label and b.label.text or "?"
      if b:IsVisible() and (os.getenv("ALLOFIT") or Harmless(p[1], b)) then where = p[2] .. " / " .. name; Try("press", b.Click, b); Run(1.5, 0.05); Same() end
    end
    where = p[2]
    if not drew[p[2]] and p[2] ~= "Dopamine Loot" and not next(LOOKS) then Tell("nothing drawn in the preview box") end
    Try("close", p[1].Hide, p[1]); Run(0.3); Same()
    for k, n in pairs(Left()) do if n > (before[k] or 0) then Tell(n .. " pieces of the " .. k .. " preview stay on the screen") end end
  end
  if #bad > 200 then break end
end
local seen = {}
for _, b in ipairs(bad) do local e = b:match("%S+%.lua:%d+: [^\n]+") or b; e = e:gsub("%d+%.%d+", "#"); if not seen[e] then seen[e] = true; print(os.getenv("LONG") and b or b:match("^[^\n]+")) end end
print(#bad == 0 and "all pages open, play and close; no setting changed" or #bad .. " problems")
os.exit(#bad == 0 and 0 or 1)
