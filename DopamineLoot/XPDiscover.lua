-- Dopamine Loot: XP for discovering an area (1.5.0, part 1f), on the XP bar module and the light kit. The lock:
-- docs/mockups/xp-discover.html, D Breath with its round 2 sound (recipe in docs/leveling.md): no hit; the front eases
-- onto the new XP while a soft brightening spreads back through the whole fill to its start, then fades out evenly, the
-- bar looking briefly fuller; a short warm swell with one note. About 1 s.
-- Found by the game's "Discovered %s: %d experience gained" line (ERR_ZONE_EXPLORED_XP; on CHAT_MSG_SYSTEM or
-- UI_INFO_MESSAGE, whichever carries it on Forever: docs/leveling.md "1f research"), then the XP is claimed like a kill's.
local _, ns = ...
local X = ns.XPBar
local K = ns.XPKit
local D = X.D
local clamp, lerp = K.clamp, K.lerp

-- the light's stops (0-255; the middle stop's place and the alphas change each frame: one table, filled in place)
local ST = { 0, 236, 224, 255, 0, 0.3, 236, 224, 255, 0, 1, 240, 232, 255, 0 }
local ST_R = { 0, 224, 236, 255, 0, 0.3, 224, 236, 255, 0, 1, 232, 240, 255, 0 }

local function Update(st, edt)
  local g = X.Geo()
  if not g then return true end
  K.Frame(g)
  st.t = st.t + edt
  local t = st.t
  X.To(st.from + st.f * K.eOut(clamp(t / 0.3)))
  local hx = X.HeadX()
  local u, a = K.eOut(clamp(t / 0.35)), math.sin(math.pi * clamp(t / 0.9))
  if a > 0 and hx > g.L + 1 then
    local x0 = lerp(hx, g.L, u)
    local s = X.Pal() == X.PALS.rested and ST_R or ST
    s[6] = math.min(0.3, 20 * K.S / math.max(1, hx - x0))
    s[10], s[15] = 0.28 * a, 0.34 * a
    D.mode = "ADD"
    D.HGrad("bar", x0, hx, g.B, g.T, s, g.L, hx, 1, 3)
    D.mode = "BLEND"
  end
  return t > 0.95 and X.Shown() >= math.min(X.Real() or 0, st.from + st.f) - 0.0005
end

local function Start(from, gain)
  X.Commit(from + gain)
  K.Play("XDS")
  X.Run({ t = 0, from = from, f = gain, update = Update })
  if ns.XPRest then ns.XPRest.DiscoverMist() end -- (rested: a blue mist rises and settles)
end

-- the claim: the line comes before or after its XP
local waiting, lastClaim = nil, -99
local function Flush(tries, my)
  if waiting ~= my then return end
  local from, to = X.Committed(), X.Real()
  if (not from or not to or to <= from + 1e-7) and tries < 5 then
    C_Timer.After(0.1, function() Flush(tries + 1, my) end)
    return
  end
  waiting = nil
  X.Busy("discover", false)
  if from and to and to > from then Start(from, to - from) end
end
local function OnDiscovery(force)
  if not force and (ns.settings.noXP or X.InSim() or not X.Find()) then return end
  local now = GetTime()
  if now - lastClaim < 0.5 then return end -- (the same line on two events)
  lastClaim = now
  local my = {}
  waiting = my
  X.Busy("discover", true)
  C_Timer.After(0.05, function() Flush(0, my) end)
end

local LINE
local function Check(msg)
  if LINE and type(msg) == "string" and not ns.Secret(msg) and msg:find(LINE) then OnDiscovery() end
end

ns.AddAction("xpdiscover", function()
  local lvl = UnitLevel("player") or 1
  if not X.SimStart(lvl + 0.52, ns.settings.testXPLook) then return end
  if ns.XPRest then ns.XPRest.SimFor(0.3, false) end
  lastClaim = -99
  C_Timer.After(0.05, function() if X.InSim() then X.SimGain(0.02); OnDiscovery(true) end end)
  C_Timer.After(1.6, function() X.SimEnd() end)
end)

ns.OnInit(function()
  -- "Discovered %s: %d experience gained" as a pattern (the text up to its number, any order of the placeholders)
  local fmt = ERR_ZONE_EXPLORED_XP or "Discovered %s: %d experience gained"
  fmt = fmt:gsub("%%%d%$", "%%")
  local head = fmt:match("^(.-)%%[sd]")
  if head and #head >= 3 then LINE = "^" .. head:gsub("[%^%$%(%)%.%[%]%*%+%-%?]", "%%%0") end
  local prevSys = ns.CHAT_MSG_SYSTEM
  ns.CHAT_MSG_SYSTEM = function(self, msg, ...) if prevSys then prevSys(self, msg, ...) end; Check(msg) end
  local prevInfo = ns.UI_INFO_MESSAGE
  ns.UI_INFO_MESSAGE = function(self, typ, msg, ...) if prevInfo then prevInfo(self, typ, msg, ...) end; Check(msg) end
  ns:RegisterEvents("CHAT_MSG_SYSTEM", "UI_INFO_MESSAGE")
end)
