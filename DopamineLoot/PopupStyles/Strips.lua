-- The popup styles as one line: icon, name and triangle on a strip of the style's own material. An older popup folds into one
-- when the next lands, and small finds and loot in a fight come as one from the start (LootStack.lua). Pointed at, it opens
-- with the stats, two to a row. From the locked styles page ("several popups at once").
local _, ns = ...
local Pen, Kit = ns.Pen, ns.StyleKit
local Clamp, Seg, Lerp, Width, Say, C = Pen.Clamp, Pen.Seg, Pen.Lerp, Pen.Width, Pen.Say, Pen.C
local max, min, ceil, floor = math.max, math.min, math.ceil, math.floor
local Num = Kit.Num
local BLACK, CREAM, LABEL = { 0, 0, 0 }, C "#efe6cf", C "#f1ead8"
local ROW = 18

-- Poor and Common only ever come as a strip: their colors
local function Low(poor, common) return C(poor), C(common) end
Kit.NAME[0], Kit.NAME[1] = Low("#a6a29a", "#f2f0ea")
Kit.ENAMEL[0], Kit.ENAMEL[1] = Low("#aaa69d", "#f2f0ea")
local EDGE = { [0] = C "#8d8a84", C "#d8d6d0", C "#1eff00", C "#0070dd", C "#a335ee", C "#ff8000" } -- round the icon
local function Art(q) return max(1, q) end -- (the pieces for Common are Poor's too)

---------------------------------------------------------------------------
-- What they share
---------------------------------------------------------------------------
-- one line, or two smaller ones that stay in the middle; dy from the strip's middle to the line the letters stand on
local function Fold(name, w, top)
  local one = min(top, w / Width(name, 1, "M"))
  local a, b, two = Kit.Break(name)
  if one >= top * 0.84 or not a then return { { s = name, dy = one * 0.34, px = one } } end
  local px = min(13.4, w / two * 100)
  return { { s = a, dy = px * 0.34 - px * 0.52, px = px }, { s = b, dy = px * 0.34 + px * 0.52, px = px } }
end
-- the mockup's other name box: 31 high
local function Boxed(P, w, name)
  name = name or P.g.name
  if P.look then w = w - (P.S.key == "story" and 22 or 27) end -- (room for the hanger: NewLook.lua)
  local f = Kit.FitBox(name, 16, w, 31)
  local list = {}
  for i, s in ipairs(f) do list[i] = { s = s, dy = f.y + (i - 1) * f.lh - 15.5, px = f.px } end
  return list
end
local function Name(P, x, y, col, cut)
  for _, l in ipairs(P.sn) do
    if cut then Say(l.s, x + 0.3, y + l.dy + 1.4, l.px, { 0.886, 0.91, 0.965 }, "left", 0.3, "M", true) end
    Say(l.s, x, y + l.dy, l.px, col, "left", 1, "M")
  end
end
local function Icon(P, x, y, size)
  Pen.Rect(x - 1.2, y - 1, size + 2.4, size + 3, BLACK, 0.65)
  Pen.Rect(x, y, size, size, EDGE[P.q])
  Pen.Rect(x + 1, y + 1, size - 2, size - 2, BLACK)
  Pen.Icon(P.icon, x + 1.4, y + 1.4, size - 2.8, size - 2.8)
end
-- the stats, two to a row. o: px, lpx, gain, loss, label (colors), flat, draw(s, x, y, px, gain, a) for a style's own figures
local function Columns(P, col, px, lpx, off) -- where the second column starts, and one size for all words so none runs into the other
  if P.lpx then return P.col, P.lpx end
  local w = { 0, 0 }
  local function Widest(size)
    w[1], w[2] = 0, 0
    for i, s in ipairs(P.g.stats) do local c = (i - 1) % 2 + 1; w[c] = max(w[c], off + Width(Num(s[1]), px) + 6 + Width(s[2], size)) end
  end
  local room = col * 2 - 4
  Widest(lpx)
  while w[1] + 12 + w[2] > room and lpx > 9 do lpx = lpx - 0.25; Widest(lpx) end
  P.col, P.lpx = w[2] > 0 and min(max(w[1] + 12, col), max(w[1] + 12, room - w[2])) or col, lpx
  return P.col, P.lpx
end
local function Stats(P, x, y, col, o)
  local px, lpx = o.px or 14, o.lpx or 12.5
  col, lpx = Columns(P, col, px, lpx, 0)
  for i, s in ipairs(P.g.stats) do
    local k = Seg(P.sh, 0.3 + (i - 1) * 0.08, 0.65 + (i - 1) * 0.08)
    if k > 0 then
      local cx, yy, n, gain = x + (i - 1) % 2 * col, y + floor((i - 1) / 2) * ROW, Num(s[1]), s[1] > 0
      if o.draw then o.draw(n, cx, yy, px, gain, k) else Say(n, cx, yy, px, gain and (o.gain or Kit.GAIN) or (o.loss or Kit.LOSS), "left", k, "F", o.flat) end
      local w = Width(n, px)
      Say(s[2], cx + w + 6, yy, lpx, o.label or LABEL, "left", k, "F", o.flat)
    end
  end
end
local PLAIN = {}

-- A strip of its own: what it shows, before it has a place. g: the numbers, when the popup it was has them already
function Kit.MakeStrip(style, item, g)
  local T = style.strip
  local P = { S = style, T = T, q = min(5, max(0, item.quality or 1)), icon = item.icon or 134400, g = g or Kit.Gear(item), t = 0, sh = 0,
    look = item.look and not ns.settings.noLookMark or false }
  if P.q < 2 then P.g.stats, P.g.dir = {}, 0 end
  T.lay(P)
  local rows = ceil(#P.g.stats / 2)
  P.open = rows > 0 and T.h + rows * ROW + (T.foot or 6) or T.h
  return P
end
function Kit.StripHeight(P) return Lerp(P.T.h, P.open, Pen.EaseInOut(P.sh)) end
function Kit.DrawStrip(P, y) P.T.draw(P, P.T.x, y, Kit.StripHeight(P), Pen.EaseInOut(P.sh)) end

-- key, width, height, room to the next, left edge from the popup's middle
local function Strip(key, w, h, gap, x, T) T.w, T.h, T.gap, T.x = w, h, gap, x or -w / 2; ns.POPUP_STYLE[key].strip = T end

---------------------------------------------------------------------------
-- Field notes: the name on the open screen, with a soft dark behind it
---------------------------------------------------------------------------
Strip("notes", 232, 40, 8, nil, { foot = 7,
  lay = function(P) P.sn = Boxed(P, 152) end,
  draw = function(P, x, y, h)
    Pen.Shade(x + 107, y + h / 2, 139, h * 0.72, 0.5)
    Icon(P, x + 9, y + 6, 28)
    Name(P, x + 47, y + 20, Kit.NAME[P.q])
    Pen.Tri(x + 217, y + 20, 5.6, P.g.dir)
    Kit.StripMark(P, x + 197, y + 20)
    Stats(P, x + 21, y + 52, 104, PLAIN)
  end })

---------------------------------------------------------------------------
-- War banner: a pennant on an iron post, forked at its end
---------------------------------------------------------------------------
local THREAD = { [0] = C "#b9b4a8", C "#f2efe6", C "#a0ff96", C "#82c3ff", C "#d8a8ff", C "#ffcd82" }
local STITCH = { [0] = C "#a8a295", C "#d8d2c4", C "#8fd47c", C "#8fc0ff", C "#cfa2ff", C "#ffc878" }
local FOOT = { { 0.46, 0.46, 0.44 }, { 0.41, 0.49, 0.57 }, { 0.43, 0.46, 0.51 }, { 0.45, 0.34, 0.48 }, { 0.46, 0.38, 0.33 } }
local FORK, INSET = 12, 14
local ON_CLOTH = { px = 13, lpx = 12, gain = C "#7df08c", loss = C "#ff9a8a", label = CREAM }
local tint = {}
local function Dye(q, t) for i = 1, 3 do tint[i] = 1 - (1 - FOOT[q][i]) * t end return tint end
local function Dashes(x, y, w, col, a)
  while w > 0.5 do local s = min(85, w); Pen.Part("dash", 0, 0, s, 4, x, y - 2, s, 4, a, col); x, w = x + s, w - s end
end
local function Slant(x0, y0, x1, y1, col, a) -- dashes along the fork
  local dx, dy = x1 - x0, y1 - y0
  local len = math.sqrt(dx * dx + dy * dy)
  for d = 0, len - 3, 8.5 do
    local e = min(len, d + 5)
    Pen.Line(x0 + dx * d / len, y0 + dy * d / len, x0 + dx * e / len, y0 + dy * e / len, 1.2, col, a)
  end
end
Strip("banner", 232, 40, 18, nil, { foot = 7,
  lay = function(P) P.sn = Boxed(P, 134) end,
  draw = function(P, x, y, h)
    local q, W, body, half = Art(P.q), P.T.w, P.T.w - FORK, h / 2
    local cloth = "cloth" .. q
    -- the shadow, the cloth in bands that darken on the way down, then the fork's two points
    for i = 0, 1 do
      local s = 2 + i * 2
      Pen.Rect(x + s, y + s, body, h, BLACK, 0.16)
      Pen.Cut(cloth, INSET, 0, 8, 8, x + s + body, y + s, x + s + W, y + s, x + s + body, y + s + half, x + s + body, y + s + half, 0.16, BLACK)
      Pen.Cut(cloth, INSET, 0, 8, 8, x + s + body, y + s + half, x + s + body, y + s + half, x + s + body, y + s + h, x + s + W, y + s + h, 0.16, BLACK)
    end
    local n = 2 * ceil(h / 10)
    for i = 0, n - 1 do
      local a, b = y + h * i / n, h / n
      Pen.Part(cloth, INSET, h * i / n, 196 - INSET * 2, b, x, a, body + 0.2, b + 0.1, 1, Dye(q, (i + 0.5) / n))
    end
    local m = ceil(n / 2) -- (each point in bands too, so its color runs on from the cloth's)
    for i = 0, m - 1 do
      local a, b = i / m, (i + 1) / m
      local wa, wb = FORK * (1 - a), FORK * (1 - b)
      Pen.Cut(cloth, 160, half * a, FORK, half / m, x + body, y + half * a, x + body + wa, y + half * a, x + body, y + half * b + 0.1, x + body + wb, y + half * b + 0.1, 1, Dye(q, (a + b) / 4))
      Pen.Cut(cloth, 160, h - half * b, FORK, half / m, x + body, y + h - half * b, x + body + wb, y + h - half * b, x + body, y + h - half * a + 0.1, x + body + wa, y + h - half * a + 0.1, 1, Dye(q, 1 - (a + b) / 4))
    end
    Pen.Line(x + W, y, x + body, y + half, 1, BLACK, 0.55); Pen.Line(x + body, y + half, x + W, y + h, 1, BLACK, 0.55) -- (a clean edge)
    Pen.Fit("fadeR", x, y, 14, h, 0.55, BLACK)
    local col, vx = STITCH[P.q], x + body - 4.5
    Dashes(x + 1, y + 3.5, W - 7, col, 0.8); Dashes(x + 1, y + h - 3.5, W - 7, col, 0.8)
    Slant(x + W - 6.5, y + 4.5, vx, y + half, col, 0.8); Slant(vx, y + half, x + W - 6.5, y + h - 4.5, col, 0.8)
    Pen.Fit("post", x - 4.5, y - 4, 8, h + 8)
    Pen.Pic("postEnd", x - 0.5, y + h + 3)
    Pen.Save(); Pen.Move(x - 0.5, y - 3); Pen.Size(1, -1); Pen.Pic("postEnd", 0, 0); Pen.Restore()
    Icon(P, x + 9, y + 6, 28)
    Name(P, x + 47, y + 20, THREAD[P.q])
    Pen.Tri(x + 203, y + 20, 5.6, P.g.dir)
    Kit.StripMark(P, x + 183, y + 20)
    Stats(P, x + 19, y + 52, 97, ON_CLOTH)
  end })

---------------------------------------------------------------------------
-- Storybook letter: the woodcut block small beside the icon; the vine grows a leaf for each row
---------------------------------------------------------------------------
local TALE = { [0] = C "#a9a498", C "#efeadc", C "#6fe85c", C "#66adff", C "#c385ff", C "#ffa04a" }
local LETTER, VINE = C "#f6ead2", { { 4, C "#060406", 0.85 }, { 2.3, C "#3f8a34", 1 } }
local ON_VINE = { px = 13, lpx = 12, label = CREAM }
Strip("story", 236, 38, 7, -20, {
  lay = function(P)
    local name = P.g.name
    P.ch = name:match("^[%z\1-\127\194-\244][\128-\191]*") or name:sub(1, 1)
    local rest = name:sub(#P.ch + 1):gsub("^%s+", "")
    P.ch = P.ch:upper()
    P.sn = Boxed(P, 128, rest ~= "" and rest or " ")
    P.big = min(34 * 0.6 / 0.69, 34 * 0.68 / Width(P.ch, 1, "M"))
  end,
  draw = function(P, x, y, h, e)
    local bx, by = x + 38, y + 2
    Icon(P, x + 2, y + 4, 30)
    if e > 0.02 then
      local L = (ceil(#P.g.stats / 2) * ROW - 2) * e
      for _, v in ipairs(VINE) do
        local px, py = bx + 8, by + 32
        for j = 1, 6 do
          local t = j / 6
          local m = 1 - t
          local X, Y = m * m * (bx + 8) + 2 * m * t * (bx + 4) + t * t * (bx + 9), by + 32 + L * t
          Pen.Line(px, py, X, Y + 0.6, v[1], v[2], v[3])
          px, py = X, Y
        end
      end
      for i = 1, #P.g.stats, 2 do
        local k, up = Seg(P.sh, 0.3 + (i - 1) * 0.08, 0.7 + (i - 1) * 0.08), P.g.stats[i][1] > 0
        if k > 0 then
          Pen.Save(); Pen.Move(bx + 7, by + 44 + (i - 1) / 2 * ROW); Pen.Turn(up and -0.42 or 0.62); Pen.Size(0.62 * k)
          Pen.Pic(up and "leafUp" or "leafDn", 0, 0); Pen.Restore()
        end
      end
      Stats(P, bx + 26, by + 47, 94, ON_VINE)
    end
    Pen.Save(); Pen.Move(bx, by); Pen.Size(0.34); Pen.Pic("block" .. Art(P.q), 0, 0); Pen.Restore()
    Say(P.ch, bx + 17, by + 17 + P.big * 0.35, P.big, LETTER, "center", 1, "M")
    Name(P, bx + 39, y + 19, TALE[P.q])
    Pen.Tri(x + 222, y + 19, 5.6, P.g.dir)
    Kit.StripMark(P, x + (P.g.dir ~= 0 and 202 or 218), y + 19)
  end })

---------------------------------------------------------------------------
-- Bounty: a slip of the notice, rolled at its foot; a small seal says better or worse
---------------------------------------------------------------------------
local PRINT = { [0] = C "#6a5236", C "#2b1a0c", C "#143f0e", C "#0c2c66", C "#4a0d88", C "#982c00" }
local ON_PAPER = { px = 13, lpx = 12, gain = Kit.INKUP, loss = Kit.INKDN, label = C "#2b1408", flat = true }
local function Inked(P, x, y, col)
  for _, l in ipairs(P.sn) do for o = 0, 1 do Say(l.s, x + o * 0.35, y + l.dy, l.px, col, "left", 1, "M", true) end end
end
Strip("bounty", 232, 40, 8, nil, { foot = 7,
  lay = function(P) P.sn = Boxed(P, 140) end,
  draw = function(P, x, y, h)
    local W, yy = P.T.w, y + h
    Pen.Part("noticeS", 0, 0, W + 24, h + 11, x - 12, y - 12, W + 24, h + 11)
    Pen.Rect(x, yy, W, 6, BLACK, 0.3)
    Pen.Part("roll", 1, 2, 4, 10, x - 1.5, yy - 3, 4, 6)
    Pen.Part("roll", 6, 2, 10, 10, x + 2.5, yy - 3, W - 5, 6)
    Pen.Part("roll", 19, 2, 4, 10, x + W - 2.5, yy - 3, 4, 6)
    Icon(P, x + 9, y + 6, 28)
    Inked(P, x + 47, y + 20, PRINT[P.q])
    Kit.StripMark(P, x + W - 39, y + 20)
    if P.g.dir ~= 0 then
      Pen.Save(); Pen.Move(x + W - 19, y + 20.5); Pen.Size(0.52); Pen.Pic(P.g.dir > 0 and "waxUp2" or "waxDn1", 0, 0); Pen.Restore()
      Pen.Save(); Pen.Move(x + W - 19, y + 20); Pen.Size(0.36); Pen.Pic(P.g.dir > 0 and "inkUp" or "inkDn", 0, 0, 0.9, P.g.dir > 0 and { 0.2, 0.35, 0.2 } or { 0.45, 0.2, 0.2 }); Pen.Restore()
    end
    Stats(P, x + 21, y + 52, 104, ON_PAPER)
  end })

---------------------------------------------------------------------------
-- Explorer's journal: a torn slip; a second one slides out from under it
---------------------------------------------------------------------------
local INK = { [0] = C "#6b5a40", C "#2a1c0e", C "#1c5a14", C "#123f86", C "#54188c", C "#a03c02" }
Strip("journal", 232, 40, 8, nil, { foot = 13,
  lay = function(P) P.sn = Boxed(P, 152) end,
  draw = function(P, x, y, h, e)
    if e > 0 then
      Pen.Clip(x - 14, y + 32, P.T.w + 28, 200)
      Pen.Pic("pageU", x + 11, y + h - 74)
      Stats(P, x + 27, y + 57, 100, ON_PAPER)
      Pen.ClipEnd()
    end
    Pen.Pic("pageS", x, y)
    Icon(P, x + 9, y + 6, 28)
    Inked(P, x + 47, y + 20, INK[P.q])
    Pen.Tri(x + 217, y + 20, 5.6, P.g.dir, 1, true)
    Kit.StripMark(P, x + 197, y + 20)
  end })

---------------------------------------------------------------------------
-- Vault lock: an iron bar held by a bolt at each end; its tray drops
---------------------------------------------------------------------------
Strip("vault", 240, 40, 6, nil, {
  lay = function(P) P.sn = Fold(P.g.name, P.look and 133 or 158, 17) end,
  draw = function(P, x, y, h, e)
    if e > 0.01 then
      Pen.Clip(x - 5, y + 28, 250, 100)
      Pen.Nine("tray", x + 9, y + h - 70, 222, 70)
      Pen.ClipEnd()
      Pen.Fit("fadeD", x + 11, y + 40, 218, min(12, h - 40), 0.6 * e, BLACK)
    end
    for i = 0, 1 do Pen.Fit("bolt", i == 0 and x - 4 or x + 237, y + 14.2, 7.6, 11.6) end
    Pen.Nine("iron", x, y, 240, 40)
    Icon(P, x + 10, y + 8, 24)
    Name(P, x + 44, y + 20, Kit.ENAMEL[P.q], true)
    Pen.Tri(x + 222, y + 20, 5.8, P.g.dir)
    Kit.StripMark(P, x + (P.g.dir ~= 0 and 202 or 218), y + 20)
    Stats(P, x + 26, y + 57, 99, PLAIN)
  end })

---------------------------------------------------------------------------
-- Power bars: the unit frame made small, its one bar still showing the difference
---------------------------------------------------------------------------
local RING = { [0] = C "#77736c", C "#b5b1a8", C "#58a24c", C "#4c84c4", C "#8f5cc0", C "#cf8233" }
local RULE = { [0] = 12, 12, 12, 26, 42, 62 } -- (the same ruler as PowerBars.lua)
local BARGOLD, MARK = C "#ffd36a", C "#f2ecda"
Strip("bars", 306, 40, 7, -41, {
  lay = function(P)
    P.sn = Fold(P.g.name, P.look and 190 or 216, 17)
    local s = P.g.stats[1]
    if not s then return end
    local have, now = max(0, s[3]), max(0, s[3] + s[1])
    local full = s.head and max(have, now) * 1.12 or max(RULE[P.q], have * 1.06, now * 1.06)
    P.a, P.b = have / full, now / full
    if math.abs(P.b - P.a) < 0.02 then P.b = max(0, P.a + (s[1] > 0 and 0.02 or -0.02)) end
  end,
  draw = function(P, x, y, h, e)
    local cx, cy, grow = x + 19, y + 20, h - 40
    Pen.Save(); Pen.Move(cx, cy); Pen.Size(19 / 41); Pen.Pic("discRim", 0, 0); Pen.Restore()
    Pen.Nine("plateRim", cx, y + 3, 287, 34)
    if grow > 1 then Pen.Nine("plateRim", x + 44, y + 25, 262, grow + 15) end
    Pen.Nine("plateFace", cx, y + 3, 287, 34)
    if grow > 1 then Pen.Nine("plateFace", x + 44, y + 25, 262, grow + 15) end
    Pen.Fit("disc", cx - 20.9, cy - 20.9, 41.8, 41.8, 1, BLACK)
    Pen.Fit("disc", cx - 18.6, cy - 18.6, 37.2, 37.2, 1, RING[P.q])
    Pen.Fit("disc", cx - 17, cy - 17, 34, 34, 1, BLACK)
    Pen.Icon(P.icon, cx - 15, cy - 15, 30, 30, true)
    local two = #P.sn > 1 or not P.a
    Name(P, x + 48, y + (two and 20 or 17), Kit.ENAMEL[P.q])
    Pen.Tri(x + 289, y + 20, 5.8, P.g.dir)
    Kit.StripMark(P, x + (P.g.dir ~= 0 and 269 or 285), y + 20)
    if not two then
      local X, Y, W, H = x + 48, y + 27.5, 222, 4.5
      Pen.Rect(X - 1.2, Y - 0.4, W + 2.4, H + 2.6, BARGOLD, 0.13)
      Pen.Rect(X - 1.2, Y - 1.2, W + 2.4, H + 2.4, BLACK)
      Pen.Fit("trough", X, Y, W, H)
      local a, b = W * P.a, W * P.b
      if min(a, b) > 0.2 then Pen.Fit("steel", X, Y, min(a, b), H) end
      Pen.Fit(b > a and "green" or "red", X + min(a, b), Y, math.abs(b - a), H)
      if P.a > 0.01 then Pen.Rect(X + min(a, b) - 1.3, Y, 2.6, H, BLACK, 0.75); Pen.Rect(X + min(a, b) - 0.5, Y, 1, H, MARK) end
    end
    if e > 0.02 then Stats(P, x + 56, y + 54, 122, PLAIN) end
  end })

---------------------------------------------------------------------------
-- Velvet case: a flat leather case with a brass corner each, the icon in its well; the lower half folds out
---------------------------------------------------------------------------
local function Quilt(q, x, y, w, h)
  local name = "quilt" .. q
  local p = ns.PIECES[name]
  local sw, sh = min(w, p[6]), min(h, p[7])
  Pen.Part(name, (p[6] - sw) / 2, (p[7] - sh) / 2, sw, sh, x, y, w, h)
  Pen.Nine("well", x, y, w, h)
end
Strip("velvet", 246, 40, 6, nil, {
  lay = function(P) P.sn = Fold(P.g.name, P.look and 126 or 150, 17) end,
  draw = function(P, x, y, h, e)
    local q = Art(P.q)
    if e > 0.01 then
      local lower = P.open - 40 + 12
      Pen.Clip(x - 12, y + 34, 280, 200)
      Pen.Nine("leather", x + 10, y + h - lower, 226, lower)
      Quilt(q, x + 16, y + h - lower + 2, 214, lower - 8)
      Pen.Shade(x + 123, y + 40 + (h - 40) / 2, 110, (h - 40) * 0.55, 0.5)
      Pen.ClipEnd()
      Stats(P, x + 28, y + 54.5, 99, PLAIN)
    end
    Pen.Nine("leather", x, y, 246, 40)
    Quilt(q, x + 6, y + 6, 34, 28)
    Icon(P, x + 11, y + 8, 24)
    Name(P, x + 51, y + 20, Kit.ENAMEL[P.q], true)
    Pen.Tri(x + 222, y + 20, 5.8, P.g.dir)
    Kit.StripMark(P, x + (P.g.dir ~= 0 and 202 or 218), y + 20)
  end })

---------------------------------------------------------------------------
-- Coin strap: a narrow strap over the gold; a small coin lands by each stat
---------------------------------------------------------------------------
local GLOW = { up = C "#ffce68", dn = C "#ec6040" }
Strip("strap", 250, 42, 6, nil, {
  lay = function(P)
    P.sn = Fold(P.g.name, P.look and 104 or 128, 17)
    if #P.sn > 1 then for _, l in ipairs(P.sn) do l.px, l.dy = l.px * 0.86, l.dy * 0.86 - 0.4 end end
  end,
  draw = function(P, x, y, h, e)
    if e > 0.02 then
      Pen.Shade(x + 125, y + 42 + (h - 42) / 2, 130, (h - 42) * 0.7 + 4, 0.42 * e)
      local col, lpx = Columns(P, 112, 14, 12.2, 11)
      for i, s in ipairs(P.g.stats) do
        local k, up = Seg(P.sh, 0.25 + (i - 1) * 0.08, 0.6 + (i - 1) * 0.08), s[1] > 0
        if k > 0 then
          local cx, yy = x + 24 + (i - 1) % 2 * col, y + 57 + floor((i - 1) / 2) * ROW
          local an, cy = (1 - k) * 9, yy - 5 - 14 * math.sin(k * math.pi) * (1 - k)
          local c = math.cos(an)
          Pen.Fit((up and "coinUp" or "coinDn") .. (c < 0 and 1 or 0), cx - 6.7, cy - 6.7 * max(0.05, math.abs(c)), 13.4, 13.4 * max(0.05, math.abs(c)), Clamp(k * 4))
          if k < 1 then Pen.Glow(cx, cy, 9, GLOW[up and "up" or "dn"], 0.3 * (1 - k)) end
          local n = Num(s[1])
          local w = Width(n, 14)
          Say(n, cx + 11, yy, 14, up and Kit.GAIN or Kit.LOSS, "left", k)
          Say(s[2], cx + 17 + w, yy, lpx, LABEL, "left", k)
        end
      end
    end
    Pen.Clip(x, y - 6, 250, 26)
    Pen.Save(); Pen.Move(x + 132, y + 14); Pen.Size(0.8, 0.7); Pen.Pic("heap", 0, 0); Pen.Restore()
    Pen.ClipEnd()
    Pen.Save(); Pen.Move(x, y + 7); Pen.Size(250 / 286, 1); Pen.Pic("strapS", 0, 0); Pen.Restore()
    Pen.Save(); Pen.Move(x - 4, y + 7); Pen.Size(0.72, 0.84)
    Pen.Nine("buckle", -10, -14, 50, 71)
    Pen.Move(6, 21); Pen.Turn(-0.5 * Clamp(e * 2)); Pen.Pic("prong", 0, 0)
    Pen.Restore()
    Icon(P, x + 32, y + 12.5, 24)
    Name(P, x + 64, y + 24.5, Kit.ENAMEL[P.q], true)
    Pen.Tri(x + 213, y + 24.5, 5.8, P.g.dir)
    Kit.StripMark(P, x + (P.g.dir ~= 0 and 193 or 209), y + 24.5)
  end })

---------------------------------------------------------------------------
-- Embers: the letters go on glowing, a little lower
---------------------------------------------------------------------------
local FIRE = { [0] = { C "#8f8b84", C "#d6d2ca" }, { C "#d2cdc2", C "#ffffff" }, { C "#3ade34", C "#deffce" }, { C "#308aff", C "#cee7ff" }, { C "#ac52ff", C "#f0d8ff" }, { C "#ff7a16", C "#ffecb2" } }
local GAIN, LOSS = { C "#46dc5c", C "#dcffdc" }, { C "#fa4a36", C "#ffceb8" }
local function Burnt(s, x, y, px, c, heat, a, face) Say(s, x, y, px, Pen.Mix(c[1], c[2], 0.06 + 0.7 * Clamp(heat)), "left", a, face) end
local GLOWING = { label = C "#f3ecd9", draw = function(n, x, y, px, gain, k) Burnt(n, x, y, px, gain and GAIN or LOSS, 0.15 + 0.8 * (1 - k), k) end }
Strip("embers", 236, 30, 5, nil, {
  lay = function(P)
    P.sn, P.wide = Fold(P.g.name, P.look and 148 or 170, 18), 0
    for _, l in ipairs(P.sn) do
      local before = ""
      l.gl = {}
      for ch in l.s:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
        if ch ~= " " then l.gl[#l.gl + 1] = { c = ch, x = Pen.At(before, ch, l.px, "M"), w = Width(ch, l.px, "M") } end
        before = before .. ch
      end
      P.wide = max(P.wide, Width(l.s, l.px, "M"))
    end
  end,
  draw = function(P, x, y, h, e)
    local c, cy, tx, t = FIRE[P.q], y + 15, x + 36, P.t
    Icon(P, x, cy - 13, 26)
    for pass = 1, 2 do
      for li, l in ipairs(P.sn) do
        for i, z in ipairs(l.gl) do
          if pass == 1 then
            z.h = 0.55 * (Clamp((Pen.Noise(z.x * 0.03 + t * 0.33, t * 0.22 + li * 9 + 40) - 0.42) * 1.5) * 0.5 + Pen.Noise(i * 3.7 + 11, t * 1.5) * 0.14)
            Pen.Glow(tx + z.x + z.w / 2, cy + l.dy - l.px * 0.3, l.px * 0.8, c[1], 0.08 + 0.2 * z.h)
          else Burnt(z.c, tx + z.x, cy + l.dy, l.px, c, z.h, 1, "M") end
        end
      end
    end
    Pen.Tri(tx + P.wide + (P.look and 36 or 16), cy, 5.8, P.g.dir)
    Kit.StripMark(P, tx + P.wide + 17, cy)
    if e > 0.02 then Stats(P, tx, y + 45, 98, GLOWING) end
  end })
