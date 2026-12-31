-- Explorer's journal: a page torn out of a field book, the item on a wash of its color inside a penciled compass, its name in
-- ink. Hover: the page folds out to both sides and a quill writes a stat for each, with a little arrow to the item; what you
-- would lose is crossed out in red.
local _, ns = ...
local Pen, Kit = ns.Pen, ns.StyleKit
local Clamp, Seg, EaseOut, EaseInOut, EaseBack, Lerp, Width, Say, C = Pen.Clamp, Pen.Seg, Pen.EaseOut, Pen.EaseInOut, Pen.EaseBack, Pen.Lerp, Pen.Width, Pen.Say, Pen.C
local max, min, floor, abs, sin, cos = math.max, math.min, math.floor, math.abs, math.sin, math.cos
local TOP = { [2] = 19, [3] = 20, [4] = 21, [5] = 22 }
local INK = { [2] = C "#1c5a14", [3] = C "#123f86", [4] = C "#54188c", [5] = C "#a03c02" }
local SOFT, DARK, FAINT, LABEL, FOLD, STRIKE, ARROW = C "#5a4024", C "#2a1a0c", C "#8f6a3c", C "#20130a", C "#28160a", C "#c8160e", C "#301e0c"
local TALL = { [0] = 66, 66, 66, 104, 104, 150 } -- a fold-out for so many stats
local START, EACH, TILT = 0.2, 0.19, -0.014

local S = ns.NewPopupStyle { key = "journal", label = "Explorer's journal", about = "A page from a field book. A quill writes the stats.",
  calm = true, settle = 0.6, wait = { [4] = 0.78 }, x = 45 }

function S.lay(P)
  local g, q = P.g, P.q
  local want = TOP[q]
  local one, _, _, two = Width(g.name, want, "M"), Kit.Break(g.name)
  P.W = max(min(182, max(148, min(one, two and two * want / 100 or 1e9) + 34)), P.hw * 2 + 44)
  local f = Kit.FitBox(g.name, want, P.W - 28, 38)
  local pad = max(17, 42 - (P.foot - P.top) / 2)
  P.T = P.top - pad
  local nb, single = P.bot + pad * 0.55, #f < 2 and 9 or 0
  P.parts = Kit.Parts(f, 0, nb + f.y - single * 0.5)
  P.ib = nb + 51 - single
  P.H = P.ib + 13 - P.T
  P.fd, P.dur = 0.3, Kit.BurnTime(P.parts, 0.5, 1)
  P.cy = (P.top + P.foot) / 2
  P.R = min(P.W * 0.5 - 20, max(31, min(56, (P.foot - P.top) * 0.52)))
  local lw = 0
  for _, s in ipairs(g.stats) do lw = max(lw, Width(s[2], 12.5)) end
  P.fw = max(96, min(132, lw + 28))
  P.fh = min(P.H - 12, TALL[#g.stats])
  P.fy = P.T + max(6, min(P.H - P.fh - 8, P.cy - P.T - P.fh / 2))
  -- each stat: which side, its place, and the arrow to the item
  P.notes = {}
  local N = #g.stats
  for i, s in ipairs(g.stats) do
    local d = i % 2 == 0 and 1 or -1
    local count, row = d > 0 and floor(N / 2) or floor((N + 1) / 2), floor((i - 1) / 2)
    local o = { v = s[1], s = Kit.Num(s[1]), l = s[2], d = d, x = d * (P.W / 2 - 4 + P.fw / 2), t = START + (i - 1) * EACH }
    o.y = P.fy + P.fh / 2 + (row - (count - 1) / 2) * min(48, (P.fh - 12) / count)
    o.nw, o.lpx = Width(o.s, 17), min(12.5, (P.fw - 26) / Width(o.l, 1))
    o.lw = Width(o.l, o.lpx)
    local x0, x1, y1 = o.x - d * (o.nw / 2 + 9), d * (P.hw + 13), max(P.top + 10, min(P.foot - 8, o.y - 4))
    o.path = { x0, o.y - 7, (x0 + x1) / 2, min(o.y - 7, y1) - 13, x1, y1 }
    P.notes[i] = o
  end
  P.done = START + N * EACH + 0.1
end
function S.beats(P, add)
  for i, o in ipairs(P.notes) do add(o.t, "g" .. (i - 1) % 4 + 1) end
end

function S.hit(P)
  local o = P.hv > 0.05 and P.fw or 0
  return -P.W / 2 - o - 4, P.T - 4, P.W + o * 2 + 8, P.H + 8
end

local function Tilt(P, dy) Pen.Move(-P.W / 2, P.T + P.H / 2 + (dy or 0)); Pen.Turn(TILT); Pen.Move(P.W / 2, -P.T - P.H / 2) end
local function Paper(name, x, y, w, h, pw, ph) -- a sheet with its shadow, to size
  local sx, sy = w / pw, h / ph
  Pen.Fit(name, x - 12 * sx, y - 12 * sy, w + 24 * sx, h + 24 * sy)
end

function S.back(P)
  local n, g, q, ho, W, H, T = P.n, P.g, P.q, P.ho, P.W, P.H, P.T
  Pen.Save(); Pen.Fade(EaseInOut(Clamp(n / 0.65))); Tilt(P, 7 * (1 - EaseOut(Clamp(n / 0.6))))
  -- the fold-outs swing open from the page's own edges: thin and dark at first, flat and lit when open
  local op = ho > 0 and EaseBack(Clamp(ho / 0.26)) * P.keep or 0
  if op > 0.01 then
    for s = 0, 1 do
      local d = s == 1 and 1 or -1
      Pen.Save(); Pen.Move(d * (W / 2 - 7), P.fy); Pen.Size(d * op, 1); Pen.Lean((1 - min(1, op)) * 0.22)
      Paper("slip" .. s, 0, 0, P.fw, P.fh, 114, 104)
      if op < 0.98 then Pen.Rect(2, 2, P.fw - 4, P.fh - 4, FOLD, (1 - op) * 0.6) end
      Pen.Fit("fadeR", 4, 5, 13, P.fh - 10, 0.5, FOLD)
      Pen.Restore()
    end
  end
  Paper("page", -W / 2, T, W, H, 165, 235)
  Pen.Save(); Pen.Move(0, P.cy); Pen.Size(P.R / 50); Pen.Pic("wash" .. q, 0, 0); Pen.Restore()
  if q == 5 then
    for _, p in ipairs(P.parts) do Say(p.s, p.x, p.y, p.px, FAINT, "left", 0.7, "M", true) end
    Kit.Burn(P.parts, n - P.fd, P.dur, INK[5], true)
  else
    for _, p in ipairs(P.parts) do
      Say(p.s, p.x + 0.35, p.y, p.px, INK[q], "left", 1, "M", true)
      Say(p.s, p.x, p.y, p.px, INK[q], "left", 1, "M", true)
    end
  end
  Kit.Short(g, 0, P.ib, 12.5, q == 5 and Seg(n, P.fd + P.dur * 0.85, P.fd + P.dur * 0.85 + 0.3) or 1, SOFT, DARK, true)
  Pen.Restore()
end

-- the writing goes over the item's glow, so it stays sharp
local nx, ny
local function Write(part, s, x, y, px, w, col)
  if part <= 0 then return end
  if part < 1 then
    Pen.Clip(x - 3, y - px, (w + 7) * part, px * 1.5)
    nx, ny = x + w * part, y - 2 + sin(part * 26) * 3
  end
  Say(s, x, y, px, col, "left", 1, "F", true)
  if px > 15 then Say(s, x + 0.4, y, px, col, "left", 1, "F", true) end
  if part < 1 then Pen.ClipEnd() end
end
function S.front(P)
  local ho = P.ho
  if ho <= 0 or P.say <= 0 then return end
  Pen.Save(); Pen.Fade(P.say); Tilt(P)
  nx = nil
  for _, o in ipairs(P.notes) do
    local u = ho - o.t
    if u > 0 then
      Write(Clamp(u / 0.06), o.s, o.x - o.nw / 2, o.y, 17, o.nw, o.v > 0 and Kit.INKUP or Kit.INKDN)
      Write(Clamp((u - 0.06) / 0.08), o.l, o.x - o.lw / 2, o.y + 15, o.lpx, o.lw, LABEL)
      local c, st = Clamp((u - 0.14) / 0.05), o.v < 0 and Clamp((u - 0.2) / 0.09) or 0
      if st > 0 then
        local x0, w = o.x - o.lw / 2 - 5, (o.lw + 10) * st
        Pen.Line(x0, o.y + 11.6, x0 + w, o.y + 11.6 - 2.2 * st, 1.35, STRIKE, 0.72)
        if st < 1 and not nx then nx, ny = x0 + w, o.y + 12 end
      end
      if c > 0 then
        local p = o.path
        local x, y = p[1], p[2]
        for j = 1, 9 do
          local t = j / 9 * c
          local m = 1 - t
          local X, Y = m * m * p[1] + 2 * m * t * p[3] + t * t * p[5], m * m * p[2] + 2 * m * t * p[4] + t * t * p[6]
          Pen.Line(x, y, X + (X - x) * 0.06, Y + (Y - y) * 0.06, 1.5, ARROW, 0.9)
          x, y = X, Y
        end
        if c >= 1 then
          local an = math.atan2(p[6] - p[4], p[5] - p[3])
          for _, k in ipairs { -0.5, 0.5 } do Pen.Line(p[5] - 7 * cos(an + k), p[6] - 7 * sin(an + k), p[5], p[6], 1.5, ARROW, 0.9) end
        else nx, ny = x, y end
      end
    end
  end
  -- the quill: at the nib while it writes, gone when the last word is dry
  if ho < P.done + 0.22 then
    local nib = P.nib or { -P.W / 2 - 30, P.T + 40 }
    if nx then nib[1], nib[2] = nx, ny end
    P.nib = nib
    local pen = P.pen
    if not pen or ho < 0.03 then pen = { nib[1], nib[2] }; P.pen = pen else pen[1], pen[2] = Lerp(pen[1], nib[1], 0.45), Lerp(pen[2], nib[2], 0.45) end
    local t, out = Clamp(ho / 0.2), Seg(ho, P.done, P.done + 0.22)
    Pen.Pic("quill", pen[1] + out * 26, pen[2] - out * 26 - (1 - t) * 20, t * (1 - out))
  end
  Pen.Restore()
end
