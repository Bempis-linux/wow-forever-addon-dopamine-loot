-- The clothes rail on shot.lua's stand-in: VIEW=480,340 MORE=tools/styles/rail.lua PAGES=Kit,Rail node news.js <pieces> <page> out.jpg 4
-- Boxes stand for the 3D models. It also runs the rail at several frame rates and says when and how loud each knock is.
return function(ns, Dump, Now, R)
  local old = R.__index
  setmetatable(R, { __index = function(_, k) if type(k) == "string" and k:match("^%u") then return function() end end end })
  function R:SetScript(n, f) self["_" .. n] = f end function R:IsShown() return self._on end
  function R:GetWidth() return 1920 end function R:GetHeight() return 1080 end function R:GetCenter() return 1170, 896 end function R:GetEffectiveScale() return 1 end
  function R:SetPoint(p, _, _, x, y) self._pt = { p, type(x) == "number" and x or 0, y or 0 } end
  local cx, cy, log, canvases = 0, 0, {}, {}
  GetCursorPosition = function() return cx, cy end; InCombatLockdown = function() return false end
  ns.settings, ns.Stage, ns.Hosted = {}, function() return UIParent end, function() end
  ns.Layer = function(_, f, s) f:SetFrameStrata(s) end
  ns.PopupSpot, ns.PopupUnit = function() return 1170, 835 end, function() return 0.71 end
  ns.PlayFile = function(f) log[#log + 1] = ("%.2f %s"):format(Now(), f:match("rail%-(.-)%.ogg")) end
  local POSE = { shoulder = { tall = 0.5, half = 0.3 }, onehand = { tall = 0.88, half = 0.12 }, ranged = { tall = 0.8, half = 0.3 } }
  ns.Item3D = { LoadModel = function(s) s.kind = s.item.kind; local o = POSE[s.kind]; s.mode = o and "model" or "card"
      if o then s.model:Show() end
      if o then s.pose = { pitch = 0, facing = 0, per = 1, low = 0, tall = o.tall, half = o.half } end end, CheckModel = function() end, Pose = function() end, Shine = function() end }
  local new = ns.NewPenCanvas
  ns.NewPenCanvas = function(p) local c = new(p); canvases[#canvases + 1] = c; return c end
  local frames, make = {}, CreateFrame
  CreateFrame = function(kind, ...) local f = make(kind, ...); frames[#frames + 1] = f; f.model = kind == "PlayerModel"; return f end
  assert(loadfile("DopamineLoot/ClothesRail.lua"))("DopamineLoot", ns)
  local rail, res = ns.ClothesRail, {}
  local ITEMS = { { name = "Shoulders of the Long Watch", quality = 3, icon = "icon", typeText = "Mail Shoulder", kind = "shoulder" }, { name = "Duskforged Greatsword", quality = 4, icon = "icon", typeText = "Two-Handed Swords", kind = "onehand" },
    { name = "Drape of the Winter Road", quality = 2, icon = "icon", typeText = "Cloak" } }
  local function Run(s, fps) fps = fps or 60; for _ = 1, s * fps do Now(Now() + 1 / fps); for _, f in ipairs(frames) do if f._OnUpdate and f._on then f._OnUpdate(f, 1 / fps) end end end end
  local function Snap()
    local out = {}
    Dump(canvases[1], false, out)
    for _, f in ipairs(frames) do if f.model and f._on and f._w then
      local o, w, h = f._pt, f._w, f._h; local item = ITEMS[1]
      out[#out + 1] = ('{"front":false,"clip":null,"file":"model","tc":[0,1,0,1],"p":[%.1f,%.1f,%.1f,%.1f,%.1f,%.1f,%.1f,%.1f],"add":false,"round":false,"c":[1,1,1,0.45]}'):format(o[2] - w / 4 * 0.5, -o[3] - h / 4, o[2] + w / 4 * 0.5, -o[3] - h / 4, o[2] - w / 4 * 0.5, -o[3] + h / 4, o[2] + w / 4 * 0.5, -o[3] + h / 4)
    end end
    Dump(canvases[2], true, out)
    res[#res + 1] = "[" .. table.concat(out, ",") .. "]"
  end
  for n = 3, 1, -1 do
    local list = {}; for i = 1, n do list[i] = ITEMS[n == 1 and 3 or i] end
    Now(0); log = {}
    rail.Show(list, n)
    for _, t in ipairs { 0.55, 0.25, 0.3, 2.4 } do Run(t); Snap() end
    io.stderr:write(n, " pieces: ", table.concat(log, ", "), "\n")
  end
  rail.Show(ITEMS, 7); Run(3.5); cx, cy = 1170, 850; Run(0.4); Snap(); cx = 0; Run(4); Snap(); Run(3); assert(not rail.On(), "it never left")
  for _, fps in ipairs { 12, 20, 60, 144 } do math.randomseed(3); Now(0); log = {}; rail.Show(ITEMS, 3); Run(9, fps); io.stderr:write(fps, " fps: ", #log, " sounds, gone ", tostring(not rail.On()), "\n") end
  print("[" .. table.concat(res, ",\n") .. "]")
end
