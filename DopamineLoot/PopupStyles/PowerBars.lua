-- Power bars: a unit frame of the addon's own dark panels. The item over a round emblem, its name and one bar beside it.
-- Hover: a bar per stat fills to what you have, then runs past it in green or drains back in red.
local _, ns = ...
local Pen, Kit = ns.Pen, ns.StyleKit
local Clamp, Seg, EaseOut, EaseInOut, Lerp, Width, Say, C = Pen.Clamp, Pen.Seg, Pen.EaseOut, Pen.EaseInOut, Pen.Lerp, Pen.Width, Pen.Say, Pen.C
local Rnd = Pen.Rnd
local max, min, exp, floor, abs, pi = math.max, math.min, math.exp, math.floor, math.abs, math.pi
local R, BAR, NUMS, TALL, PITCH, NAMES = 37, 164, 45, 14, 19, 34 -- emblem, a bar's length, room for the numbers, a bar's height, rows, name
local LEAST, MORE = 66, 46 -- the shortest bar, how much wider the panel gets at most
local DYE = { [2] = C "#58a24c", [3] = C "#4c84c4", [4] = C "#8f5cc0", [5] = C "#cf8233" }
-- one fair scale: every stat of a popup is measured on the same ruler, set by what a good item of that rarity can carry
local RULE = { [2] = 12, [3] = 26, [4] = 42, [5] = 62 }
local BLACK, SLOT, MARK, WHITE, NOTCH = C "#050506", C "#ffd36a", C "#f2ecda", C "#fffaeb", C "#040609"
local GAINL, LOSSL, STEELL, SPARK, SPARK2 = C "#3cbe5a", C "#dc402c", C "#aabed2", C "#40c85a", C "#c8f5c8"

local S = ns.NewPopupStyle { key = "bars", label = "Power bars", about = "A panel like a unit frame, with a bar for every stat.",
  settle = 0.8, wait = { [4] = 0.7 }, x = -60, round = true }

function S.lay(P)
  local g, q = P.g, P.q
  P.cy = (P.top + P.foot) / 2
  P.bx = max(R + 12, P.hw + 9)
  P.xr = R + 12 + BAR + NUMS
  P.bw = P.xr - NUMS - P.bx
  -- long names of stats: the panel gets wider for them, so every bar keeps room to move
  local words = {}
  for i, s in ipairs(g.stats) do if not (i == 1 and s.head) then words[#words + 1] = s[2] end end
  P.lpx = Kit.FitPx(words, 12.5, P.bw + MORE - LEAST - 8, 9)
  local need = 0
  for _, s in ipairs(words) do need = max(need, Width(s, P.lpx) + 8 + LEAST) end
  if need > P.bw then P.xr, P.bw = P.xr + need - P.bw, need end
  P.py = P.cy - (NAMES + TALL + 7) / 2
  P.by = P.py + NAMES + 1
  local nw = P.xr - P.bx - 2
  local lines, px = { g.name }, min(20, nw / Width(g.name, 1, "M"))
  local a, b, two = Kit.Break(g.name)
  if px < 16 and a then lines, px = { a, b }, min(14.2, nw / two * 100) end
  P.parts = {}
  for i, s in ipairs(lines) do
    P.parts[i] = { s = s, x = P.bx + 1, y = P.py + (#lines > 1 and i * 14.2 - 0.2 or NAMES / 2 + px * 0.34 + 1), px = px, w = Width(s, px, "M") }
  end
  local big = RULE[q]
  for _, s in ipairs(g.stats) do if not s.head then big = max(big, max(s[3], s[3] + s[1]) * 1.06) end end
  P.rows, P.last = {}, 0
  local label = 0
  for i, s in ipairs(g.stats) do
    local v, have, first = s[1], max(0, s[3]), i == 1
    local now = max(0, have + v)
    local full = s.head and max(have, now) * 1.12 or big
    local t0 = first and 0 or 0.1 + (i - 1) * 0.095 + Rnd(-0.01, 0.01)
    local t1 = first and 0.06 or t0 + (have > 0 and 0.24 or 0.06)
    local least = first and 0.02 or 0.04
    local r = { v = v, a = have / full, b = now / full, t0 = t0, t1 = t1, t2 = t1 + (v > 0 and 0.17 or 0.28), y = P.by + (i - 1) * PITCH + (first and 0 or 4), bits = {} }
    if abs(r.b - r.a) < least then r.b = r.a + (v > 0 and least or -least) end
    r.b = max(0, r.b)
    r.inside = first and s.head -- the head number is written in its own bar
    r.lab = r.inside and g.numS .. " " .. g.unit or s[2]
    if not r.inside then label = max(label, Width(r.lab, P.lpx) + 8) end
    if v > 0 then for j = 1, 6 do r.bits[j] = { Rnd(0, 0.07), Rnd(8, 74), Rnd(-36, 24), Rnd(0.6, 1.5), Rnd(0.18, 0.42), math.random(0, 7) } end end
    P.rows[i], P.last = r, r.t2
  end
  for _, r in ipairs(P.rows) do local w = r.inside and 0 or label; r.x, r.w = P.bx + w, P.bw - w end
  P.h0 = NAMES + TALL + 7
  P.h1 = P.h0 + (#g.stats > 1 and (#g.stats - 1) * PITCH + 5 or 0)
end
function S.beats(P, add)
  local at = math.random(0, 4)
  for i, r in ipairs(P.rows) do add(max(0.02, r.t1), r.v > 0 and "g" .. (at + i * 2) % 5 + 1 or "l" .. i % 2 + 1) end
end

function S.hit(P)
  local t = min(P.top, P.cy - R - 4) - 6
  local b = max(P.foot + 2, P.cy + R + 8, P.hv > 0.02 and P.py + P.h1 or 0) + 6
  local l = max(R + 7, P.hw) + 6
  return -l, t, P.xr + 14 + l, b - t
end

-- everything but the writing lies behind the item: first all rims, then all faces, so it reads as one piece
function S.back(P)
  local n = P.n
  local a = Seg(n, 0, 0.28)
  if a <= 0 then return end
  local w = (P.xr + 7) * EaseOut(Seg(n, 0.1, 0.42))
  local grow = (P.h1 - P.h0) * Seg(P.ho, 0.03, 0.03 + 0.1 * max(1, #P.rows - 1)) * P.keep
  local lx = P.bx - 7
  Pen.Save(); Pen.Fade(a)
  Pen.Pic("discRim", 0, P.cy)
  if w > 14 then Pen.Nine("plateRim", 0, P.py, w, P.h0) end
  if grow > 1 then Pen.Nine("plateRim", lx, P.py + P.h0 - 12, P.xr + 7 - lx, grow + 12) end
  if w > 14 then Pen.Nine("plateFace", 0, P.py, w, P.h0) end
  if grow > 1 then Pen.Nine("plateFace", lx, P.py + P.h0 - 12, P.xr + 7 - lx, grow + 12) end
  Pen.Pic("disc" .. P.q, 0, P.cy)
  -- the rarity's ring, drawn shut clockwise from the top
  local shut = EaseInOut(Seg(n, 0.05, 0.5)) * 2 * pi
  local part = 0.27
  Pen.Save(); Pen.Move(0, P.cy)
  for i = 0, math.ceil(shut / part) - 1 do
    Pen.Save(); Pen.Turn(min(i * part, max(0, shut - part)) + part / 2); Pen.Pic("arc", 0, 0, 1, DYE[P.q]); Pen.Restore()
  end
  Pen.Restore()
  Pen.Restore()
end

-- One bar, sunk into the plate. fill: how much of yours is in; go: how far the difference has run; d: seconds since it hit
local function Gauge(r, x, y, w, h, fill, go, d, open)
  local gain = r.v > 0
  local xa, xb, a = x + w * fill, x + w * Lerp(r.a, r.b, go), r.a
  Pen.Rect(x - 1.2, y - 0.4, w + 2.4, h + 2.6, SLOT, 0.13)
  Pen.Rect(x - 1.2, y - 1.2, w + 2.4, h + 2.4, BLACK)
  Pen.Fit("trough", x, y, w, h)
  local function Fill(name, x0, x1, al) if x1 - x0 > 0.2 then Pen.Fit(name, x0, y, x1 - x0, h, al) end end
  if gain then
    Fill("steel", x, xa)
    if go > 0 then Fill("green", xa, xb) end
  elseif go <= 0 then Fill("steel", x, xa)
  else Fill("steel", x, xb); Fill("red", xb, xa, 0.86) end
  local N = open and 5 or 10
  for i = 1, N - 1 do if open or w * i / N > Width(r.lab, 12) + 9 then Pen.Rect(x + w * i / N - 0.4, y, 0.8, h, NOTCH, 0.42) end end
  if go > 0 and a > 0.01 then
    local nx = gain and xa or xb
    Pen.Rect(nx - 1.3, y, 2.6, h, BLACK, 0.75)
    Pen.Rect(nx - 0.5, y, 1, h, MARK)
  end
  -- a bright front while it moves and a short warm hit
  local c, ym = gain and GAINL or LOSSL, y + h / 2
  local front = go <= 0 and fill > 0.005 and fill < a * 0.985 and xa or go > 0 and go < 1 and xb
  local flash = d > 0 and exp(-d * 12) or 0
  if front then
    Pen.Fit("glow", front - 13, y, 26, h, 0.55, front == xa and STEELL or c, true)
    Pen.Rect(front - 1.5, y, 1.6, h, WHITE, 0.8, true)
  end
  if flash > 0.02 then
    Pen.Rect(min(xa, xb), y, abs(xb - xa), h, WHITE, 0.5 * flash, true)
    Pen.Fit("glow", xb - 24, y - 4, 48, h + 8, 0.5 * flash, c, true)
  end
  return x + w * r.b, ym
end

function S.front(P)
  local n, g, q, ho = P.n, P.g, P.q, P.ho
  if n <= 0 then return end
  local late = q == 5 and 0.55 or 0.3
  if q == 5 then Kit.Burn(P.parts, n, P.dur, Kit.ENAMEL[5])
  else
    local a = Seg(n, 0.18, 0.46)
    for _, p in ipairs(P.parts) do Say(p.s, p.x + 5 * (1 - EaseOut(a)), p.y, p.px, Kit.ENAMEL[q], "left", a, "M") end
  end
  if #P.rows == 0 then
    Kit.Short(g, P.bx + 1 + Kit.ShortWidth(g, 12.5) / 2, P.by + 11, 12.5, Seg(n, late - 0.1, late + 0.1), Kit.WORD, Kit.CREAM)
    return
  end
  for i, r in ipairs(P.rows) do
    local first, gain = i == 1, r.v > 0
    local k = first and Seg(n, late - 0.1, late + 0.1) or EaseOut(Seg(ho, r.t0 - 0.06, r.t0 + 0.08)) * P.say
    if k > 0 then
      -- the first bar is there at rest, already showing the difference; the rest fill to yours and then move
      local fill = r.a * EaseOut(first and Seg(n, late, late + 0.32) or Seg(ho, r.t0, max(r.t0 + 0.02, r.t1 - 0.03)))
      local u = first and Seg(n, late + 0.36, late + 0.58) or Seg(ho, r.t1, r.t2)
      local go = gain and 1 - (1 - u) ^ 2.2 or EaseInOut(u)
      local d = first and (ho > 0 and ho - 0.06 or 9) or ho - r.t2
      Pen.Save(); Pen.Fade(k)
      local x1, y1 = Gauge(r, r.x, r.y + (first and 0 or 1), r.w, TALL - (first and 0 or 2), fill, go, d, not first)
      if r.inside then Say(r.lab, r.x + 5, r.y + 11, 12, Kit.CREAM) else Say(r.lab, P.bx, r.y + 11.5, P.lpx, Kit.WORD) end
      Pen.Restore()
      if first then
        Pen.Tri(P.xr - NUMS + 15, r.y + TALL / 2, 6, gain and 1 or -1, Seg(n, late + 0.4, late + 0.6) * (1 - Seg(ho, 0, 0.08) * (P.out > 0.5 and P.keep or 1)))
      end
      local na = (first and Seg(ho, 0.06, 0.12) or Clamp(u * 5)) * P.say
      if na > 0 then
        local v = (first or u >= 1) and r.v or r.v * go
        if r.v == floor(r.v) then v = v > 0 and max(1, floor(v + 0.5)) or min(-1, -floor(0.5 - v)) end
        local s = Kit.Num(v)
        Say(s, P.xr - 1, r.y + 12, min(14.5, (NUMS - 6) / Width(Kit.Num(r.v), 1)), gain and Kit.GAIN or Kit.LOSS, "right", na, "F", nil, d > 0 and 1 + 0.3 * exp(-d * 14) or 1)
      end
      if gain and d > -0.02 and d < 0.5 then
        for _, b in ipairs(r.bits) do
          local e0 = d - b[1]
          if e0 > 0 and e0 <= b[5] then
            local e, z = (1 - exp(-5 * e0)) / 5, e0 / b[5]
            Pen.Flake(x1 + b[2] * e, y1 + b[3] * e + 26 * e0 * e0, b[4] * (1 - z * 0.6), math.atan2(b[3], b[2]), SPARK, SPARK2, (1 - z) * 0.8, 1.4, b[6])
          end
        end
      end
    end
  end
end
