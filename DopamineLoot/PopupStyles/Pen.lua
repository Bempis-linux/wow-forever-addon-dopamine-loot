-- Dopamine Loot popup styles: the pen they are drawn with. It works like the canvas of the mockups they come from: mockup
-- pixels, y down, from the landing's spot (the item's middle), with moves, turns and sizes that nest (Save / Restore). Every
-- frame draws all of it again; textures and texts are kept in the order they are drawn, so most calls change nothing.
local _, ns = ...

local floor, ceil, max, min, abs, sqrt, cos, sin = math.floor, math.ceil, math.max, math.min, math.abs, math.sqrt, math.cos, math.sin
local DIR = "Interface\\AddOns\\DopamineLoot\\PopupStyles\\"
local LAYERS = { [0] = "BACKGROUND", "BORDER", "ARTWORK", "OVERLAY" }
local UL, LL, UR, LR = 1, 2, 3, 4 -- the corners as SetVertexOffset numbers them

local Pen = {}
ns.Pen = Pen

---------------------------------------------------------------------------
-- Numbers and colors
---------------------------------------------------------------------------
function Pen.Clamp(v) return v < 0 and 0 or v > 1 and 1 or v end
local Clamp = Pen.Clamp
function Pen.Lerp(a, b, t) return a + (b - a) * t end
function Pen.Seg(v, a, b) return Clamp((v - a) / (b - a)) end
function Pen.EaseOut(t) return 1 - (1 - t) ^ 3 end
function Pen.EaseInOut(t) return t < 0.5 and 4 * t * t * t or 1 - (2 - 2 * t) ^ 3 / 2 end
function Pen.EaseBack(t) return 1 + 2.7 * (t - 1) ^ 3 + 1.7 * (t - 1) ^ 2 end
function Pen.Rnd(a, b) return a + math.random() * (b - a) end
function Pen.C(hex) -- "#rrggbb" to a color
  return { tonumber(hex:sub(2, 3), 16) / 255, tonumber(hex:sub(4, 5), 16) / 255, tonumber(hex:sub(6, 7), 16) / 255 }
end
local mixed = {}
function Pen.Mix(a, b, t) -- (one table, used at once)
  for i = 1, 3 do mixed[i] = a[i] + (b[i] - a[i]) * t end
  return mixed
end
-- smooth noise, 0 to 1
local NOISE = {}
do
  local s = 7
  for i = 0, 1023 do s = s * 16807 % 2147483647; NOISE[i] = s / 2147483647 end
end
function Pen.Noise(x, y)
  local xi, yi = floor(x), floor(y)
  local a, b = x - xi, y - yi
  local u, v = a * a * (3 - 2 * a), b * b * (3 - 2 * b)
  local p, q = NOISE[(xi * 57 + yi * 131) % 1024], NOISE[(xi * 57 + 57 + yi * 131) % 1024]
  local r, w = NOISE[(xi * 57 + yi * 131 + 131) % 1024], NOISE[(xi * 57 + 188 + yi * 131) % 1024]
  return p + (q - p) * u + (r - p) * v + (p - q - r + w) * u * v
end

---------------------------------------------------------------------------
-- A canvas: frames ("sheets") one over the other, each with room for 64 steps. A cut (Clip) takes a sheet of its own.
---------------------------------------------------------------------------
local cur, k                  -- the canvas being drawn on, UI units per mockup pixel
local ma, mb, mc, md, me, mf  -- the matrix, as a canvas has it
local ga                      -- how see-through everything is
local stack, depth = {}, 0
local clips, clipDepth = {}, 0

function ns.NewPenCanvas(parent)
  local root = CreateFrame("Frame", nil, parent)
  root:SetSize(2, 2)
  root:SetPoint("CENTER")
  root:EnableMouse(false)
  return { root = root, sheets = {}, stamp = 0, level = 1 }
end

function Pen.SetLevel(cv, level)
  cv.level = level
  for i, s in ipairs(cv.sheets) do s.frame:SetFrameLevel(level + i - 1) end
end

local function NewSheet() -- the next one up, cut to the current rectangle if there is one
  cur.at = cur.at + 1
  cur.step, cur.wrote = 0, false
  local s = cur.sheets[cur.at]
  if not s then
    local f = CreateFrame("Frame", nil, cur.root)
    f:EnableMouse(false)
    f:SetFrameLevel(cur.level + cur.at - 1)
    s = { frame = f, tex = {}, ico = {}, txt = {} }
    cur.sheets[cur.at] = s
  end
  cur.sheet = s
  local c = clipDepth > 0 and clips[clipDepth] or nil
  if c then
    s.frame:SetClipsChildren(true)
    s.frame:ClearAllPoints()
    s.frame:SetPoint("TOPLEFT", cur.root, "CENTER", c[1] * k, -c[2] * k)
    s.frame:SetSize(max(0.01, c[3] * k), max(0.01, c[4] * k))
    s.cut = true
  elseif s.cut ~= false then
    s.cut = false
    s.frame:SetClipsChildren(false)
    s.frame:ClearAllPoints()
    s.frame:SetPoint("CENTER", cur.root)
    s.frame:SetSize(2, 2)
  end
end

function Pen.Begin(cv, scale)
  cur, k = cv, scale
  cv.stamp = cv.stamp + 1
  cv.at = 0
  ma, mb, mc, md, me, mf, ga, depth, clipDepth = 1, 0, 0, 1, 0, 0, 1, 0, 0
  NewSheet()
end
function Pen.Finish() -- what this frame didn't use goes away
  local now = cur.stamp
  for _, s in ipairs(cur.sheets) do
    for _, t in pairs(s.tex) do if t.on and t.stamp ~= now then t.on = false; t:Hide() end end
    for _, t in ipairs(s.ico) do if t.on and t.stamp ~= now then t.on, t.rest = false, GetTime(); t:Hide() end end
    for _, t in pairs(s.txt) do if t.on and t.stamp ~= now then t.on = false; t:Hide() end end
  end
end
function Pen.Clear(cv, scale) Pen.Begin(cv, scale or 1); Pen.Finish() end

function Pen.Save()
  local s = stack[depth + 1]
  if not s then s = {}; stack[depth + 1] = s end
  depth = depth + 1
  s[1], s[2], s[3], s[4], s[5], s[6], s[7] = ma, mb, mc, md, me, mf, ga
end
function Pen.Restore()
  local s = stack[depth]
  depth = depth - 1
  ma, mb, mc, md, me, mf, ga = s[1], s[2], s[3], s[4], s[5], s[6], s[7]
end
function Pen.Move(x, y) me, mf = me + ma * x + mc * y, mf + mb * x + md * y end
function Pen.Size(x, y) y = y or x; ma, mb, mc, md = ma * x, mb * x, mc * y, md * y end
function Pen.Turn(a)
  local c, s = cos(a), sin(a)
  ma, mb, mc, md = ma * c + mc * s, mb * c + md * s, mc * c - ma * s, md * c - mb * s
end
function Pen.Lean(b) ma, mb = ma + mc * b, mb + md * b end -- x also moves y
function Pen.Fade(a) ga = ga * Clamp(a) end

-- Only this rectangle shows, until ClipEnd
function Pen.Clip(x, y, w, h)
  local x0, y0 = ma * x + mc * y + me, mb * x + md * y + mf
  local x1, y1 = x0 + abs(ma) * w, y0 + abs(md) * h
  local up = clipDepth > 0 and clips[clipDepth] or nil
  if up then x0, y0, x1, y1 = max(x0, up[1]), max(y0, up[2]), min(x1, up[1] + up[3]), min(y1, up[2] + up[4]) end
  clipDepth = clipDepth + 1
  local c = clips[clipDepth]
  if not c then c = {}; clips[clipDepth] = c end
  c[1], c[2], c[3], c[4] = x0, y0, max(0, x1 - x0), max(0, y1 - y0)
  NewSheet()
end
function Pen.ClipEnd() clipDepth = clipDepth - 1; NewSheet() end
local function Hidden() -- nothing to see: all cut away, or see-through
  local c = clipDepth > 0 and clips[clipDepth]
  return ga <= 0.004 or c and (c[3] < 0.05 or c[4] < 0.05)
end

---------------------------------------------------------------------------
-- Pictures
---------------------------------------------------------------------------
local function Order(t, o) if t.order ~= o then t.order = o; t:SetDrawLayer(LAYERS[floor(o / 16)], o % 16 - 8) end end
local function NewTexture(o)
  local t = cur.sheet.frame:CreateTexture(nil, LAYERS[floor(o / 16)], nil, o % 16 - 8)
  if t.SetSnapToPixelGrid then t:SetSnapToPixelGrid(false); t:SetTexelSnappingBias(0) end
  t.order = o
  return t
end
-- The game's icons get textures of their own, and one stays the same icon until it has been hidden for a while. Letting
-- go of an icon while the game still reads it from the disk is the likely cause of a crash of the whole game.
local REST = 10
local function IconTexture(icon, o)
  local list, old = cur.sheet.ico, nil
  for _, t in ipairs(list) do
    if t.stamp ~= cur.stamp then
      if t.page == icon then return t end
      if not old and not t.on and t.rest and GetTime() - t.rest > REST then old = t end
    end
  end
  if not old then old = NewTexture(o); list[#list + 1] = old end
  return old
end
local function Texture(icon)
  if cur.wrote then cur.step, cur.wrote = ceil(cur.step / 16) * 16, false end -- (a text lies over its whole layer)
  if cur.step >= 64 then NewSheet() end
  local o = cur.step
  cur.step = o + 1
  local s = cur.sheet
  local t
  if icon then t = IconTexture(icon, o); Order(t, o)
  else
    t = s.tex[o]
    if not t then t = NewTexture(o); s.tex[o] = t end
  end
  t.stamp = cur.stamp
  if not t.on then t.on = true; t:Show() end
  if t.round then t.round = false; t:RemoveMaskTexture(t.mask) end
  return t
end

local PIECES_ON = {} -- our own pages; anything else is a picture of the game's (an icon), loaded the way the game does
for _, p in pairs(ns.PIECES) do PIECES_ON[p[1]] = true end
local function Look(t, page, l, r, tp, b, cr, cg, cb, a, add)
  if t.page ~= page then
    t.page = page
    if PIECES_ON[page] then t:SetTexture(DIR .. page, nil, nil, "TRILINEAR") else t:SetTexture(page) end
  end
  add = add and true or false
  if t.add ~= add then t.add = add; t:SetBlendMode(add and "ADD" or "BLEND") end
  if t.l ~= l or t.r ~= r or t.t ~= tp or t.b ~= b then t.l, t.r, t.t, t.b = l, r, tp, b; t:SetTexCoord(l, r, tp, b) end
  if t.cr ~= cr or t.cg ~= cg or t.cb ~= cb or t.ca ~= a then t.cr, t.cg, t.cb, t.ca = cr, cg, cb, a; t:SetVertexColor(cr, cg, cb, a) end
end

-- Corners on the canvas (before the scale): top left, top right, bottom left, bottom right
local function Corners(t, x0, y0, x1, y1, x2, y2, x3, y3)
  if t.kind ~= 2 then
    t.kind = 2
    t:ClearAllPoints()
    t:SetPoint("TOPLEFT", cur.root, "CENTER")
    t:SetSize(1, 1)
    t.x = nil
  end
  if t.x == x0 and t.y == y0 and t.x1 == x1 and t.y1 == y1 and t.x2 == x2 and t.y2 == y2 and t.x3 == x3 and t.y3 == y3 and t.k == k then return end
  t.x, t.y, t.x1, t.y1, t.x2, t.y2, t.x3, t.y3, t.k = x0, y0, x1, y1, x2, y2, x3, y3, k
  t:SetVertexOffset(UL, x0 * k, -y0 * k)
  t:SetVertexOffset(UR, x1 * k - 1, -y1 * k)
  t:SetVertexOffset(LL, x2 * k, 1 - y2 * k)
  t:SetVertexOffset(LR, x3 * k - 1, 1 - y3 * k)
end

local function Quad(page, x, y, w, h, l, r, tp, b, col, a, add)
  local t = Texture(not PIECES_ON[page] and page)
  local cr, cg, cb = 1, 1, 1
  if col then cr, cg, cb = col[1], col[2], col[3] end
  if abs(mb) < 1e-4 and abs(mc) < 1e-4 then -- upright: an ordinary texture
    local X, Y, W, H = ma * x + me, md * y + mf, ma * w, md * h
    if W < 0 then X, W, l, r = X + W, -W, r, l end
    if H < 0 then Y, H, tp, b = Y + H, -H, b, tp end
    if t.kind ~= 1 then
      if t.kind == 2 then for i = 1, 4 do t:SetVertexOffset(i, 0, 0) end end
      t.kind, t.x = 1, nil
      t:ClearAllPoints()
    end
    if t.x ~= X or t.y ~= Y or t.k ~= k then t.x, t.y = X, Y; t:SetPoint("TOPLEFT", cur.root, "CENTER", X * k, -Y * k) end
    if t.w ~= W or t.h ~= H or t.k ~= k then t.w, t.h = W, H; t:SetSize(max(0.01, W * k), max(0.01, H * k)) end
    t.k = k
  else
    local X, Y = ma * x + mc * y + me, mb * x + md * y + mf
    local ax, ay, bx, by = ma * w, mb * w, mc * h, md * h
    t.w = nil
    Corners(t, X, Y, X + ax, Y + ay, X + bx, Y + by, X + ax + bx, Y + ay + by)
  end
  Look(t, page, l, r, tp, b, cr, cg, cb, Clamp(ga * a), add)
  return t
end

local P = ns.PIECES
-- A piece with its own origin at x, y
function Pen.Pic(name, x, y, a, col, add)
  a = a or 1
  if a * ga <= 0.004 or Hidden() then return end
  local p = P[name]
  Quad(p[1], x - p[8], y - p[9], p[6], p[7], p[2], p[3], p[4], p[5], col, a, add)
end
-- A piece stretched over a rectangle
function Pen.Fit(name, x, y, w, h, a, col, add)
  a = a or 1
  if a * ga <= 0.004 or w <= 0 or h <= 0 or Hidden() then return end
  local p = P[name]
  Quad(p[1], x, y, w, h, p[2], p[3], p[4], p[5], col, a, add)
end
-- A part of a piece (in the piece's own mockup pixels) over a rectangle
function Pen.Part(name, sx, sy, sw, sh, x, y, w, h, a, col, add)
  a = a or 1
  if a * ga <= 0.004 or w <= 0 or h <= 0 or Hidden() then return end
  local p = P[name]
  local du, dv = (p[3] - p[2]) / p[6], (p[5] - p[4]) / p[7]
  Quad(p[1], x, y, w, h, p[2] + sx * du, p[2] + (sx + sw) * du, p[4] + sy * dv, p[4] + (sy + sh) * dv, col, a, add)
end
-- A panel: its corners keep their size, the rest stretches. x, y, w, h: the panel itself, its shadow lies outside
function Pen.Nine(name, x, y, w, h, a, col)
  local p = P[name]
  local n, m = p[10], p[11]
  local X, Y, W, H = x - m, y - m, w + m * 2, h + m * 2
  local cx, cy = min(n, W / 2), min(n, H / 2)
  local part = Pen.Part
  local pw, ph = p[6], p[7]
  for j = 0, 2 do
    local sy, sh = j == 0 and 0 or j == 1 and n or ph - cy, j == 1 and ph - n * 2 or cy
    local dy, dh = j == 0 and Y or j == 1 and Y + cy or Y + H - cy, j == 1 and H - cy * 2 or cy
    part(name, 0, sy, cx, sh, X, dy, cx, dh, a, col)
    part(name, n, sy, pw - n * 2, sh, X + cx, dy, W - cx * 2, dh, a, col)
    part(name, pw - cx, sy, cx, sh, X + W - cx, dy, cx, dh, a, col)
  end
end
-- An item's own icon, square or cut round
function Pen.Icon(icon, x, y, w, h, round)
  if Hidden() then return end
  local t = Quad(icon, x, y, w, h, 0.07, 0.93, 0.07, 0.93, nil, 1)
  if not round or not t.AddMaskTexture then return end
  if not t.mask then
    t.mask = cur.sheet.frame:CreateMaskTexture()
    t.mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    t.mask:SetAllPoints(t)
  end
  t.round = true
  t:AddMaskTexture(t.mask)
end
-- A part of a piece between any four corners: top left, top right, bottom left, bottom right
function Pen.Cut(name, sx, sy, sw, sh, x0, y0, x1, y1, x2, y2, x3, y3, a, col)
  if Hidden() then return end
  local p = P[name]
  local du, dv = (p[3] - p[2]) / p[6], (p[5] - p[4]) / p[7]
  local t = Texture()
  t.w = nil
  local function X(x, y) return ma * x + mc * y + me end
  local function Y(x, y) return mb * x + md * y + mf end
  Corners(t, X(x0, y0), Y(x0, y0), X(x1, y1), Y(x1, y1), X(x2, y2), Y(x2, y2), X(x3, y3), Y(x3, y3))
  Look(t, p[1], p[2] + sx * du, p[2] + (sx + sw) * du, p[4] + sy * dv, p[4] + (sy + sh) * dv, col[1], col[2], col[3], Clamp(ga * (a or 1)))
end
-- Part of a piece with its top and bottom edge moved sideways: cloth that hangs
function Pen.Slice(name, sx, sy, sw, sh, x0, x1, y, w, h, a, col)
  if Hidden() then return end
  local p = P[name]
  local du, dv = (p[3] - p[2]) / p[6], (p[5] - p[4]) / p[7]
  local t = Texture()
  t.w = nil
  local X, Y, X2, Y2 = me + ma * x0, mf + md * y, me + ma * x1, mf + md * (y + h)
  Corners(t, X, Y, X + ma * w, Y, X2, Y2, X2 + ma * w, Y2)
  Look(t, p[1], p[2] + sx * du, p[2] + (sx + sw) * du, p[4] + sy * dv, p[4] + (sy + sh) * dv, col[1], col[2], col[3], Clamp(ga * (a or 1)))
end
function Pen.Rect(x, y, w, h, col, a, add) Pen.Fit("sq", x, y, w, h, a, col, add) end
-- A soft light, and a soft dark
function Pen.Glow(x, y, r, col, a) Pen.Fit("glow", x - r, y - r, r * 2, r * 2, a, col, true) end
local DARK = { 0.02, 0.02, 0.035 }
function Pen.Shade(x, y, rx, ry, a) Pen.Fit("shade", x - rx, y - ry, rx * 2, ry * 2, a, DARK) end
function Pen.Line(x0, y0, x1, y1, w, col, a, add)
  local dx, dy = x1 - x0, y1 - y0
  local len = sqrt(dx * dx + dy * dy)
  if len < 0.01 or (a or 1) * ga <= 0.004 or Hidden() then return end
  Pen.Save()
  local c, s = dx / len, dy / len
  me, mf = me + ma * x0 + mc * y0, mf + mb * x0 + md * y0
  ma, mb, mc, md = ma * c + mc * s, mb * c + md * s, mc * c - ma * s, md * c - mb * s
  local h = w / 0.8 + 0.15 -- (the strip is soft at both sides)
  Pen.Fit("ln", 0, -h / 2, len, h, a, col, add)
  Pen.Restore()
end
function Pen.Tri(x, y, s, dir, a, ink) -- s: half its width, as the mockup has it
  if dir == 0 then return end
  Pen.Save(); Pen.Move(x, y); Pen.Size(s / 10)
  Pen.Pic(ink and (dir > 0 and "inkUp" or "inkDn") or dir > 0 and "triUp" or "triDn", 0, 0, a)
  Pen.Restore()
end
function Pen.Star(x, y, r, col, a)
  if a <= 0.01 or r < 0.3 then return end
  Pen.Glow(x, y, r * 1.1, col, a * 0.55)
  Pen.Fit("star", x - r * 1.07, y - r * 1.07, r * 2.14, r * 2.14, a, nil, true)
end
function Pen.Flake(x, y, s, an, c1, c2, a, long, cut) -- an ember: a ragged chip of light with a hot heart
  if a <= 0.01 then return end
  Pen.Glow(x, y, s * 5.4, c1, a * 0.44)
  long = long or 1
  Pen.Save(); Pen.Move(x, y); Pen.Turn(an); Pen.Size(s / 10 * long, s / 10 / sqrt(long))
  Pen.Pic("chip" .. cut % 4, 0, 0, a, c1, true)
  Pen.Size(0.62, 0.6)
  Pen.Pic("chip" .. (cut + 3) % 4, 2.9, -1, a, c2, true)
  Pen.Restore()
end

---------------------------------------------------------------------------
-- Words. y is the line the letters stand on, as in the mockup; the game places a text by its middle
---------------------------------------------------------------------------
local FACE = { F = STANDARD_TEXT_FONT, M = ns.TITLE_FONT }
local ruler, widths, rk = nil, { F = {}, M = {} }, nil
-- How wide a text comes out. Small letters come out wider than big ones made small (the game sets each on whole pixels, and
-- the dark edge takes room), so a text is measured at the size it will have on screen: Pen.Measure(scale) before laying out
function Pen.Measure(scale) rk = scale end
function Pen.Width(s, px, face)
  face = face or "F"
  local size, per = 32, px / 32
  if rk and px >= 6 and px <= 40 then size = floor(px * rk * 20 + 0.5) / 20; per = 1 / rk end
  local of = widths[face][size]
  if not of then of = {}; widths[face][size] = of end
  local w = of[s]
  if not w then
    if not ruler then ruler = UIParent:CreateFontString(nil, "ARTWORK"); ruler:Hide() end
    ruler:SetFont(FACE[face] or STANDARD_TEXT_FONT, max(1, size), size < 32 and "OUTLINE" or "")
    ruler:SetText(s)
    w = ruler.GetUnboundedStringWidth and ruler:GetUnboundedStringWidth() or ruler:GetStringWidth()
    of[s] = w
  end
  return w * per
end
-- Where a letter begins when a text is written one letter at a time: before is the text up to it. The game adds the room of
-- the dark edge to every text it measures and leaves out a space at the end, so the width of "N" alone put a gap after it
-- ("N ew appearance", seen in game 2026-12-31). Measured with the letter, less the letter, both fall away
function Pen.At(before, ch, px, face) return before ~= "" and Pen.Width(before .. ch, px, face) - Pen.Width(ch, px, face) or 0 end
function Pen.ForgetWidths() widths.F, widths.M = {}, {} end

-- al: "left", "right" or "center". flat: no dark edge (ink on paper). pop: grows the text without a new font size
function Pen.Say(s, x, y, px, col, al, a, face, flat, pop)
  a = Clamp((a or 1) * ga)
  if a <= 0.004 or s == "" or Hidden() then return end
  if cur.step >= 64 then NewSheet() end
  local o = cur.step
  cur.step, cur.wrote = o + 1, true
  local list = cur.sheet.txt
  local t = list[o]
  if not t then
    t = cur.sheet.frame:CreateFontString(nil, LAYERS[floor(o / 16)], nil)
    t:SetDrawLayer(LAYERS[floor(o / 16)], o % 16 - 8)
    t:SetWordWrap(false)
    list[o] = t
  end
  t.stamp = cur.stamp
  if not t.on then t.on = true; t:Show() end
  local scale = sqrt(abs(ma * md - mb * mc))
  local size, look = floor(px * scale * k * 20 + 0.5) / 20, flat and "" or "OUTLINE"
  face = face or "F"
  if t.size ~= size or t.look ~= look or t.face ~= face then
    t.size, t.look, t.face, t.s = size, look, face, nil
    t:SetFont(FACE[face] or STANDARD_TEXT_FONT, max(1, size), look)
  end
  if t.s ~= s then t.s = s; t:SetText(s) end
  pop = pop or 1
  if t.pop ~= pop and t.SetTextScale then t.pop = pop; t:SetTextScale(pop) end
  local X, Y = ma * x + mc * y + me, mb * x + md * y + mf - px * scale * 0.35 * pop
  local at = al == "right" and "RIGHT" or al == "center" and "CENTER" or "LEFT"
  if t.at ~= at or t.x ~= X or t.y ~= Y or t.k ~= k then
    if t.at ~= at then t:ClearAllPoints() end
    t.at, t.x, t.y, t.k = at, X, Y, k
    t:SetPoint(at, cur.root, "CENTER", X * k, -Y * k)
  end
  if t.cr ~= col[1] or t.cg ~= col[2] or t.cb ~= col[3] or t.ca ~= a then
    t.cr, t.cg, t.cb, t.ca = col[1], col[2], col[3], a
    t:SetTextColor(col[1], col[2], col[3], a)
  end
end
