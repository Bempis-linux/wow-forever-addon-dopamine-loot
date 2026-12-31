-- Storybook letter: the name opens like a chapter in an old book, its first letter painted big in a woodcut block, the rest
-- small and clean beside it. Hover: a vine grows down out of the block, and each stat opens on it as a leaf.
local _, ns = ...
local Pen, Kit = ns.Pen, ns.StyleKit
local Clamp, Seg, EaseOut, EaseInOut, EaseBack, Width, Say, C = Pen.Clamp, Pen.Seg, Pen.EaseOut, Pen.EaseInOut, Pen.EaseBack, Pen.Width, Pen.Say, Pen.C
local max, min, sin, cos, floor = math.max, math.min, math.sin, math.cos, math.floor
local BLOCK = { [2] = 58, [3] = 62, [4] = 67, [5] = 71 }
local TOP = { [2] = 21, [3] = 22.5, [4] = 24, [5] = 25.5 }
local NAME = { [2] = C "#6fe85c", [3] = C "#66adff", [4] = C "#c385ff", [5] = C "#ffa04a" }
local LETTER, LABEL, SOFT = C "#f6ead2", C "#f4ecd8", C "#efe6cf"
local VINE = { { 4.6, C "#060406", 0.85 }, { 2.7, C "#3f8a34", 1 }, { 1, C "#c4f096", 0.75 } }
local ROW, STEP = 22, 5

local S = ns.NewPopupStyle { key = "story", label = "Storybook letter", about = "The name opens like a chapter. Stats grow on a vine.",
  calm = true, settle = 0.6, scale = 1.12, wait = { [4] = 0.66 }, x = -90 }

function S.lay(P)
  local g, q = P.g, P.q
  local T = BLOCK[q]
  P.T = T
  -- the first letter, whole also when it takes more than one byte
  P.ch = g.name:match("^[%z\1-\127\194-\244][\128-\191]*") or g.name:sub(1, 1)
  local rest = g.name:sub(#P.ch + 1):gsub("^%s+", "")
  P.ch = P.ch:upper()
  local f = Kit.FitBox(rest ~= "" and rest or " ", TOP[q], 216, T * 0.7)
  P.f = f
  P.bx = max(26, P.hw) + 17
  P.tx = P.bx + T + 2.5
  local mid = P.slim and P.foot - min(96, (P.foot - P.top) * 0.54) or (P.top + P.foot) / 2
  P.y0 = mid - T / 2 - 12
  local n = #f
  local top = (T - (n * f.lh + 19)) / 2
  P.n1 = n > 1 and top + f.px * 0.86 or T * 0.62
  P.ib = n > 1 and top + n * f.lh + 14.5 or T * 0.62 + 19.5
  P.parts = {}
  for i, s in ipairs(f) do P.parts[i] = { s = s, x = P.tx, y = P.y0 + P.n1 + (i - 1) * f.lh, px = f.px, w = Width(s, f.px, "M") } end
  P.fd, P.dur = 0.3, Kit.BurnTime(P.parts, 0.5, 1)
  local w = Width(P.ch, 1, "M")
  P.big = min(T * 0.6 / 0.69, T * 0.68 / w)
  local N = #g.stats
  P.low = P.look and 42 or 0 -- (NewLook.lua has a line there)
  P.vl = 26 + P.low + max(0, N - 1) * ROW
  P.nw, P.lw = 0, 0
  for _, s in ipairs(g.stats) do P.nw, P.lw = max(P.nw, Width(Kit.Num(s[1]), 17)), max(P.lw, Width(s[2], 14)) end
  P.W1 = max(P.tx - P.bx + max(f.w, 5 + Kit.ShortWidth(g, 14), P.look and Kit.LookWidth(17) + 5 or 0), 59 + P.nw + P.lw)
  -- the vine: down the margin in slow, uneven bends, with a curl at its foot
  local pts, r = {}, q * 1.7
  for y = 0, P.vl, STEP do pts[#pts + 1] = { sin(y * 0.062 + r) * 3.1 * min(1, y / 16) + sin(y * 0.021 + r) * 1.4, y } end
  P.down = #pts
  local cx, cy = pts[#pts][1], pts[#pts][2]
  for i = 1, 12 do
    local a, R = i / 12 * 5, 6.4 * (1 - i / 12 * 0.72)
    pts[#pts + 1] = { cx - 6.4 + cos(a) * R, cy + sin(a) * R }
  end
  P.pts = pts
end

function S.beats(P, add)
  add(0.02, "o1")
  for i, s in ipairs(P.g.stats) do add(0.18 + (i - 1) * 0.12, s[1] > 0 and "g" .. i or "l1") end
end

function S.hit(P)
  local t = min(P.top, P.y0) - 6
  local b = max(P.foot + 4, P.y0 + P.T + 5, P.hv > 0.02 and P.y0 + P.T + P.vl + 14 or 0)
  return -P.hw - 8, t, P.bx + P.hw + P.W1 + 18, b - t
end

local function Leaf(x, y, k, up, sway)
  if k <= 0.01 then return end
  local o = min(1, k)
  Pen.Save(); Pen.Move(x, y)
  Pen.Turn((up and -0.42 or 0.62) * o + (up and 0.9 or -0.7) * (1 - o) + sway)
  Pen.Size(k, k * (0.35 + 0.65 * o))
  Pen.Pic(up and "leafUp" or "leafDn", 0, 0)
  Pen.Restore()
end

function S.back() end
function S.front(P)
  local n, g, q, ho = P.n, P.g, P.q, P.ho
  local T, y = P.T, P.y0
  if ho > 0 then
    local grow = EaseInOut(Seg(ho, 0.03, 0.12 + #g.stats * 0.12)) * P.keep
    local X, Y, pts = P.bx + 16, y + T - 3, P.pts
    local m = grow * (#pts - 1)
    for _, v in ipairs(VINE) do
      local dx = v[1] == 1 and -0.5 or 0
      for i = 1, math.ceil(m) do
        local a, b, part = pts[i], pts[i + 1], min(1, m - i + 1)
        Pen.Line(X + a[1] + dx, Y + a[2], X + dx + a[1] + (b[1] - a[1]) * part * 1.05, Y + a[2] + (b[2] - a[2]) * part * 1.05, v[1], v[2], v[3])
      end
    end
    for i, s in ipairs(g.stats) do
      local u, yy = ho - (0.16 + (i - 1) * 0.12), 17 + P.low + (i - 1) * ROW
      if u > 0 then
        local at = pts[min(#pts, floor(yy / STEP + 0.5) + 1)]
        Leaf(X + at[1], Y + yy, EaseBack(Clamp(u / 0.3)) * P.keep * Clamp((m * STEP - yy + 6) / 6), s[1] > 0, 0.05 * sin(P.t * 1.3 + (i - 1) * 1.9))
        local a = Seg(u, 0.08, 0.22) * P.say
        local nx, by = P.bx + 50 + P.nw + 6 * (1 - EaseOut(Clamp(u / 0.3))), Y + yy + 4
        Say(Kit.Num(s[1]), nx, by, 17, s[1] > 0 and Kit.GAIN or Kit.LOSS, "right", a)
        Say(s[2], nx + 9, by - 0.5, 14, LABEL, "left", a)
      end
    end
  end
  Pen.Save(); Pen.Fade(EaseInOut(Seg(n, 0, 0.42)))
  Pen.Save(); Pen.Move(P.bx, y); Pen.Size(T / 100); Pen.Pic("block" .. q, 0, 0); Pen.Restore()
  Say(P.ch, P.bx + T / 2, y + T / 2 + P.big * 0.35, P.big, LETTER, "center", 1, "M")
  Pen.Restore()
  if q == 5 then Kit.Burn(P.parts, n - P.fd, P.dur, NAME[5])
  else for i, p in ipairs(P.parts) do Say(p.s, p.x, p.y, p.px, NAME[q], "left", Seg(n, 0.08 + i * 0.1, 0.4 + i * 0.1), "M") end end
  Kit.Short(g, P.tx + 5 + Kit.ShortWidth(g, 14) / 2, y + P.ib, 14, Seg(n, 0.45, 0.75), SOFT, Kit.CREAM)
end
