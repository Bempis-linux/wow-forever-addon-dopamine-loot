-- Draws popup styles on a stand-in for the game, for shot.js: lua5.1 shot.lua <cases.lua> > out.json. Run from the repo root.
local all, now = {}, 0
wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
STANDARD_TEXT_FONT, UIParent, GetTime = "F", nil, function() return now end
local ORD = { BACKGROUND = 0, BORDER = 1, ARTWORK = 2, OVERLAY = 3 }
local R = {}; R.__index = R

local W = dofile(arg[1])
local function Measure(font, s) local w = 0; for ch in s:gmatch("[%z\1-\127\194-\244][\128-\191]*") do w = w + (W.widths[font][ch] or 0.6) end return w end
function R:SetTexture(f) self._file = f and f:match("[^\\]+$") end
function R:SetTexCoord(l, r, t, b) assert(b); self._tc = { l, r, t, b } end
function R:SetVertexOffset(i, x, y) assert(x == x and y == y); self._v = self._v or {}; self._v[i] = { x, y } end
function R:SetVertexColor(r, g, b, a) assert(a and a >= 0 and a <= 1, "alpha"); self._col = { r, g, b, a } end
R.SetTextColor = R.SetVertexColor
function R:SetBlendMode(m) self._mode = m end
function R:SetDrawLayer(l, s) self._z = ORD[l] * 16 + (s or 0) + 8 end
function R:Show() self._on = true end function R:Hide() self._on = false end
function R:ClearAllPoints() self._pt = nil end
function R:SetPoint(p, _, _, x, y) assert(not self._pt or self._pt[1] == p, "two points"); self._pt = { p, x or 0, y or 0 } end
function R:SetSize(w, h) assert(w > 0 and h > 0 and w == w); self._w, self._h = w, h end
function R:SetFont(f, px, fl) assert(f and px > 0); self._font, self._px, self._flags = f, px, fl end
function R:SetText(s) assert(self._font); self._s = s end
-- as the game measures: a space at the end does not count, and the dark edge takes room round every text, long or short
function R:GetStringWidth() return Measure(self._font, (self._s:gsub("%s+$", ""))) * self._px + (self._flags == "OUTLINE" and 3 or 0) end
function R:SetTextScale(k) assert(k > 0); self._pop = k end
function R:SetFrameLevel(n) self._lv = n end function R:SetClipsChildren(on) self._clip = on end
function R:CreateMaskTexture() return setmetatable({}, R) end function R:SetAllPoints() end
function R:AddMaskTexture() self._round = true end function R:RemoveMaskTexture() self._round = false end
function R:SetSnapToPixelGrid() end R.SetTexelSnappingBias = R.SetSnapToPixelGrid; R.EnableMouse = R.SetSnapToPixelGrid; R.SetWordWrap = R.SetSnapToPixelGrid
local function New(kind, f) local o = setmetatable({ _kind = kind, _f = f, _col = { 1, 1, 1, 1 }, _on = true }, R); all[#all + 1] = o; return o end
function R:CreateTexture(_, l, _, s) local t = New("tex", self); t:SetDrawLayer(l, s); return t end
function R:CreateFontString(_, l) local t = New("txt", self); t:SetDrawLayer(l); return t end
CreateFrame = function() return New("frame") end
UIParent = New("frame")
local ns = { settings = { noSound = true }, TITLE_FONT = "M" }
for _, f in ipairs(W.files) do assert(loadfile("DopamineLoot/PopupStyles/" .. f))("DopamineLoot", ns) end
local Pen, Kit = ns.Pen, ns.StyleKit
Kit.Gear = function(item) return item.g end
local K = 1
local function Dump(cv, front, out)
  local L = {}
  for _, s in ipairs(cv.sheets) do for _, t in pairs(s.tex) do if t._on then L[#L + 1] = t end end for _, t in pairs(s.ico) do if t._on then L[#L + 1] = t end end for _, t in pairs(s.txt) do if t._on then L[#L + 1] = t end end end
  table.sort(L, function(a, b) local x, y = a._f._lv * 200 + math.floor(a._z / 16) * 40 + (a._kind == "txt" and 20 or 0) + a._z % 16, b._f._lv * 200 + math.floor(b._z / 16) * 40 + (b._kind == "txt" and 20 or 0) + b._z % 16; return x < y end)
  for _, t in ipairs(L) do
    local c, f = t._col, t._f
    local clip = f._clip and ("[%.2f,%.2f,%.2f,%.2f]"):format(f._pt[2], -f._pt[3], f._w, f._h) or "null"
    local col = ("%.3f,%.3f,%.3f,%.3f"):format(c[1], c[2], c[3], c[4])
    if t._kind == "txt" then
      out[#out + 1] = ('{"front":%s,"clip":%s,"s":%q,"at":"%s","x":%.2f,"y":%.2f,"px":%.2f,"font":"%s","line":%s,"c":[%s]}'):format(tostring(front), clip, t._s, t._pt[1], t._pt[2], -t._pt[3], t._px * (t._pop or 1), t._font, tostring((t._flags or "") ~= ""), col)
    else
      local x, y, v = t._pt[2], -t._pt[3], t._v or {}
      local function P(i, dx, dy) local o = v[i] or { 0, 0 }; return ("%.2f,%.2f"):format(x + dx + o[1], y + dy - o[2]) end
      out[#out + 1] = ('{"front":%s,"clip":%s,"file":"%s","tc":[%.6f,%.6f,%.6f,%.6f],"p":[%s,%s,%s,%s],"add":%s,"round":%s,"c":[%s]}'):format(tostring(front), clip, t._file, t._tc[1], t._tc[2], t._tc[3], t._tc[4],
        P(1, 0, 0), P(3, t._w, 0), P(2, 0, t._h), P(4, t._w, t._h), tostring(t._mode == "ADD"), tostring(t._round or false), col)
    end
  end
end
local res = {}
for _, c in ipairs(W.cases) do
  math.randomseed(5)
  local style = assert(ns.POPUP_STYLE[c.style], c.style)
  local strip = c.strip and Kit.MakeStrip(style, { quality = c.low or c.o.q, icon = "icon", name = "", look = c.look }, c.g)
  local P = Kit.Make(style, c, c.o)
  P.wait = 0
  local back, front = ns.NewPenCanvas(UIParent), ns.NewPenCanvas(UIParent)
  Pen.SetLevel(back, 1); Pen.SetLevel(front, 100)
  local most, frames, clock = 0, 0, os.clock()
  local function Draw() Pen.Begin(back, K); style.back(P); Pen.Finish(); Pen.Begin(front, K); style.front(P); Pen.Finish(); style.hit(P); frames = frames + 1 end
  local t = 0
  if strip then strip.sh, c.n, c.open, c.shut = c.open, 0, 0, 0; Pen.Begin(back, K); Kit.DrawStrip(strip, 0); Pen.Finish() end
  while t < c.n do Kit.Step(P, 1 / 60, true, false); t = t + 1 / 60; Draw() end
  for _ = 1, c.open * 60 do Kit.Step(P, 1 / 60, true, true); Draw() end
  for _ = 1, c.shut * 60 do Kit.Step(P, 1 / 60, true, false); Draw() end
  if c.lines then -- older popups under it, as LootStack.lua lays them
    local _, y, _, h = style.hit(P)
    y = y + h + 12
    Pen.Begin(back, K); style.back(P)
    for i, n in ipairs { { "Bloodvine Shoulderguards", 4, 1 }, { "Loop of Green Copper", 2, 0 } } do
      local L = Kit.MakeStrip(style, { quality = n[2], icon = "icon", name = "" }, { name = n[1], dir = n[3], stats = n[3] ~= 0 and { { 47, "Armor", 210, head = true } } or {} })
      Kit.DrawStrip(L, y); y = y + L.T.h + L.T.gap
    end
    Pen.Finish()
  end
  local out = {}
  Dump(back, false, out); Dump(front, true, out)
  io.stderr:write(("%s q%d: %d on screen, %d back sheets, %d front, %.2f ms\n"):format(c.style, c.o.q, #out, #back.sheets, #front.sheets, (os.clock() - clock) * 1000 / frames))
  out[#out + 1] = ('{"dx":%.2f}'):format(P.dx)
  res[#res + 1] = "[" .. table.concat(out, ",") .. "]"
end
if W.more then dofile(W.more)(ns, Dump, function(v) now = v or now; return now end, R) else print("[" .. table.concat(res, ",\n") .. "]") end
