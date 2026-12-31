-- The What's new window on shot.lua's stand-in, for news.js: opens it, clicks through it and dumps what it draws
return function(ns, Dump, Now, R)
  local old = R.__index
  setmetatable(R, { __index = function(_, k) if type(k) == "string" and k:match("^%u") then return function() end end end })
  function R:SetScript(n, f) self["_" .. n] = f end function R:IsShown() return self._on end function R:IsVisible() return self._on end
  function R:GetWidth() return 1920 end function R:GetHeight() return 1080 end function R:GetCenter() return 1800, 900 end function R:GetEffectiveScale() return 1 end
  function R:SetPoint(p, _, _, x, y) self._pt = { p, type(x) == "number" and x or 0, y or 0 } end
  function R:Hide() local was = self._on; self._on = false; if was and self._OnHide then self._OnHide(self) end end
  local cx, cy, frames = 0, 0, {}
  local make = CreateFrame
  CreateFrame = function(...) local f = make(...); frames[#frames + 1] = f; return f end
  Minimap, UISpecialFrames, tinsert, DopamineLootDB, C_Timer = UIParent, {}, table.insert, { settings = {} }, { After = function(_, f) ns.later = f end }
  GetCursorPosition = function() return cx, cy end; InCombatLockdown = function() return false end; IsControlKeyDown = InCombatLockdown
  local log = setmetatable({}, { __newindex = function(t, i, v) rawset(t, i, v); io.stderr:write(v, "\n") end })
  PlaySoundFile = function(f) log[#log + 1] = f:match("[^\\]+$") end
  ns.settings = { newPopup = false }
  local busy = false
  ns.StopPreview = function() end; ns.PreviewIn = function() return true end; ns.NewPopupBusy = function() return busy end; ns.StopTest = function() end
  ns.PreviewNewPopup = function(d, _, _, m) log[#log + 1] = "preview " .. d.quality .. " " .. tostring(m.style) end
  ns.ShowNewPopup = function(d) log[#log + 1] = "popup " .. d.quality .. " " .. d.style; busy = true end
  ns.TestItemData = function(q, f) f { quality = q, name = "Emberheart, Oath of Ash", icon = "icon" } end
  ns.PopupSpot, ns.PopupUnit = function() return 1170, 835 end, function() return 0.71 end
  local pt = {}
  ns.CreateLanding = function()
    return { SetLevels = function() end, Load = function() end, SetFade = function(_, a) assert(a >= 0 and a <= 1) end, Clear = function() end, Prepare = function() return true end, Ready = function() return true end,
      NameTime = function() return 0.8 end, Draw = function(s, t) s.t = t end, RestItem = function() return 0, 0, 161 end,
      Item = function(s) if s.t < 0.4 then return end return 0, 0, 161 * 0.71, 0.2, 0, 0, 1, math.max(0, 1 - (s.t - 0.4) * 2), 1, 0.7, 0.3 end }
  end
  local init
  ns.OnInit = function(f) init = f end
  assert(loadfile("DopamineLoot/WhatsNew.lua"))("DopamineLoot", ns)
  if os.getenv("MISSED") then
    table.insert(ns.WHATS_NEW, 1, { version = "1.8.0", features = { { name = "Something else", icon = "wardrobe", scene = "xp", text = "Words about it." } } })
    DopamineLootDB.newsSeen = "1.6.0"
  end
  assert(loadfile("DopamineLoot/NewsCase.lua"))("DopamineLoot", ns)
  local N = ns.News
  assert(N.Newer("1.10.0", "1.9.0") and not N.Newer("1.7.0", "1.7.0") and N.Newer("1.7.1", "1.7") and not N.Newer("1.7", "1.7.0"))
  local L = { { version = "1.7.2", nothing = "x" }, { version = "1.7.1", features = {} }, { version = "1.7.0", features = {} } }
  assert(#N.Since(L, "1.7.0") == 1 and #N.Since(L, nil) == 0 and #N.Since(L, "1.6.0") == 2 and #N.Since(L, "1.7.2") == 0)
  init()
  local driver, canvases = nil, {}
  for _, f in ipairs(frames) do if f._OnEvent then f._OnEvent(f, "PLAYER_ENTERING_WORLD") end end
  local new = ns.NewPenCanvas
  ns.NewPenCanvas = function(p) local c = new(p); canvases[#canvases + 1] = c; return c end
  assert(ns.later); ns.later()
  local function Run(s) for _ = 1, s * 60 do Now(Now() + 1 / 60); for _, f in ipairs(frames) do if f._OnUpdate then f._OnUpdate(f, 1 / 60) end end end end
  local res = {}
  local function Snap() local out = {}; for i, c in ipairs(canvases) do Dump(c, i == 2, out) end; res[#res + 1] = "[" .. table.concat(out, ",") .. "]"; log[#log + 1] = "-- snap " .. #res .. ": " .. #out end
  local catch; for _, f in ipairs(frames) do if f._OnMouseUp then catch = f end end
  local up = {}; for i = 1, 20 do local n, v = debug.getupvalue(catch._OnMouseUp, i); if n then up[n] = v end end
  local hits, A = up.hits, up.A
  local function Press(id) for _, h in ipairs(hits) do if h[1] == id then cx, cy = 960 + A.x + (h[2] + h[4] / 2) * A.s, 540 + A.y - (h[3] + h[5] / 2) * A.s; Run(0.05); catch._OnMouseUp(catch); cx, cy = 0, 0; return end end error("nothing to click: " .. id) end
  local function driver_shown() for _, f in ipairs(frames) do if f._OnUpdate then return true end end return false end
  local function Now2(what) log[#log + 1] = what .. ": new popups " .. tostring(ns.settings.newPopup) .. ", style " .. tostring(ns.settings.newStyle) .. ", seen " .. tostring(DopamineLootDB.newsSeen) end
  Run(0.75); Snap(); Run(1.5); Snap()
  Run(15); assert(not A.vis, "it opened by itself") -- it waits for the click, then goes to the minimap button until the next login
  Run(9); assert(not driver_shown() and N.later and DopamineLootDB.newsSeen == nil, "it stayed")
  N.later = nil; N.Land(); Run(2); N.MakeRoom(); assert(not driver_shown()); ns.later(); Run(2); assert(driver_shown()) -- loot in between: it lands once more
  N.MakeRoom(); assert(N.later and not driver_shown()); N.later = nil; N.Land(); Run(2.3)
  for _, h in ipairs(hits) do if h[1] == "land" then cx, cy = 960 + h[2] + h[4] / 2, 540 - h[3] - h[5] / 2 end end
  Run(25); assert(not A.vis, "opened under the cursor"); catch._OnMouseUp(catch); cx, cy = 0, 0
  Run(0.4); Snap(); Run(0.3); Snap(); Run(1); Snap()
  if os.getenv("MISSED") then print("[" .. table.concat(res, ",\n") .. "]"); return end
  for i = 2, 5 do Press("f" .. i); Run(i == 5 and 4.9 or 1); Snap() end
  Press("f2"); Run(0.3); Press("next"); Run(0.3)
  Press("try"); Run(2); Snap(); assert(busy and not ns.settings.newPopup)
  Press("back"); busy = false; Run(2); Now2("after trying"); assert(not ns.settings.newPopup and ns.settings.newStyle == nil)
  Press("use"); Run(1); Snap(); Now2("after using"); assert(ns.settings.newPopup and ns.settings.newStyle)
  Press("use"); Run(1); Now2("after going back"); assert(not ns.settings.newPopup and DopamineLootDB.newsSeen == nil)
  Press("rem"); Run(1.5); Now2("after remind me"); assert(DopamineLootDB.newsSeen == nil)
  N.Reopen(); Run(2.5); Snap(); Press("close"); Run(1.5); Now2("after closing"); assert(DopamineLootDB.newsSeen == ns.WHATS_NEW[1].version)
  print("[" .. table.concat(res, ",\n") .. "]")
end
