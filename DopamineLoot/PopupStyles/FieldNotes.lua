-- Field notes: nothing but the item, its name and one line. Hover: pointer lines are inked out from the item, each to a note
-- whose number counts up; what you would lose comes in red.
local _, ns = ...
local Pen, Kit = ns.Pen, ns.StyleKit
local Clamp, Seg, EaseOut, EaseInOut, Lerp, Width, Say, C = Pen.Clamp, Pen.Seg, Pen.EaseOut, Pen.EaseInOut, Pen.Lerp, Pen.Width, Pen.Say, Pen.C
local max, min, floor, abs = math.max, math.min, math.floor, math.abs
local PEN, UP, DOWN, BLACK, DARK, WARM, LABEL = C "#f0e6ce", C "#96e296", C "#ff7a6a", { 0, 0, 0 }, C "#08080c", C "#fff0cd", C "#efe6cf"
local TOP = { [2] = 21, [3] = 22.5, [4] = 24, [5] = 26 }
local CURVE = 14 -- pieces of a pointer line before it runs straight

local S = ns.NewPopupStyle { key = "notes", label = "Field notes", about = "Just the item and its name, with inked notes on hover.",
  calm = true, settle = 0.6, x = 10 }

function S.lay(P)
  local g, q = P.g, P.q
  local f = Kit.FitBox(g.name, TOP[q], 236, 40)
  P.n1 = P.bot + 9 + f.y - (#f < 2 and 7 or 0)
  P.ib = P.n1 + (#f - 1) * f.lh + 21
  P.parts = Kit.Parts(f, 0, P.n1)
  P.bw = max(f.w, Kit.ShortWidth(g, 13)) / 2 + 12
  P.dur = Kit.BurnTime(P.parts)
  -- Every line has one shape: it leaves the item level, always climbs, and levels out under its note. The notes are set
  -- first; each pin sits a step below its own note
  local N, H, GAP, RISE = #g.stats, P.foot - P.top, 46, 20
  local nR, nL = floor((N + 1) / 2), floor(N / 2)
  P.pr = H < 84 and 2.5 or 3.4
  local up = P.top + (P.slim and H * 0.14 or P.model and H * 0.25 or 11)
  local low = P.foot - (P.wide and H * 0.16 or P.slim and H * 0.2 or 11)
  local mid = P.wide and P.top + H * 0.6 or (up + low) / 2
  local base = min(low, mid + (nR - 1) * GAP / 2) - RISE
  local thin = P.slim and nL == nR and 14 or 0 -- on a thin blade a pair of pins would sit side by side
  local R, L = {}, {}
  for i = 1, nR do R[i] = base - thin - (nR - i) * GAP end
  for i = 1, nL do L[i] = nL == nR and R[i] + thin or (R[i] + R[i + 1]) / 2 end
  P.pins = {}
  for i, s in ipairs(g.stats) do
    local side = i % 2 == 0 and -1 or 1
    local set, n = side > 0 and R or L, floor((i - 1) / 2)
    local sy = set[n + 1]
    local lo2 = up + (low - up) * (#set > 1 and n / (#set - 1) or 0.5)
    local y = min(low, max(min(up + n * 14, lo2), sy + RISE))
    local half = P.wide and ((y - P.top) / H > 0.62 and P.hw * 0.55 or 4.8) or P.slim and min(P.hw * 0.6, H < 84 and 3.5 or 4.4) or P.hw * 0.7
    local p = { v = s[1], lab = s[2], side = side, x = side * half, y = y, kx = side * (P.hw + 34), sy = sy,
      w = max(Width(Kit.Num(s[1]), 18), Width(s[2], 12)) + 12 }
    local pts, cx = {}, (p.x + p.kx) / 2
    for j = 0, CURVE do
      local t = j / CURVE
      local m = 1 - t
      pts[j + 1] = { m ^ 3 * p.x + 3 * m * m * t * cx + 3 * m * t * t * cx + t ^ 3 * p.kx, m ^ 3 * p.y + 3 * m * m * t * p.y + 3 * m * t * t * p.sy + t ^ 3 * p.sy }
    end
    for j = 1, 4 do pts[#pts + 1] = { p.kx + side * p.w * j / 4, p.sy } end
    p.pts = pts
    P.pins[i] = p
  end
end

function S.beats(P, add)
  for i in ipairs(P.pins) do add(0.12 + (i - 1) * 0.1, "g" .. i) end
end

function S.hit(P)
  local w, t = max(P.bw, P.hw + 6), P.top
  if P.hv > 0.05 then
    for _, p in ipairs(P.pins) do w, t = max(w, abs(p.kx) + p.w + 12), min(t, p.sy - 26) end
  end
  return -w, t, w * 2, P.ib + 8 - t
end

function S.back(P)
  local u, e = Seg(P.n, 0, 0.5), EaseOut(P.hv) * P.keep
  Pen.Shade(0, (P.n1 + P.ib) / 2 - 4, P.bw + 34, 44, 0.42 * u)
  if e > 0 then for _, p in ipairs(P.pins) do Pen.Shade(p.kx + p.side * p.w / 2, p.sy, p.w / 2 + 34, 36, 0.3 * e) end end
end

function S.front(P)
  local n, g, q, ho = P.n, P.g, P.q, P.ho
  if q == 5 then Kit.Burn(P.parts, n, P.dur, Kit.NAME[5])
  else for _, p in ipairs(P.parts) do Say(p.s, p.x, p.y, p.px, Kit.NAME[q], "left", EaseInOut(Seg(n, 0, 0.4)), "M") end end
  local late = q == 5 and P.dur * 0.85 or 0.2
  Kit.Short(g, 0, P.ib, 13, Seg(n, late, late + 0.35), Kit.WARM, Kit.CREAM)
  if ho <= 0 then return end
  for i, p in ipairs(P.pins) do
    local u = ho - (0.04 + (i - 1) * 0.1)
    local d = u > 0 and EaseOut(Clamp(u / 0.34)) * P.keep or 0
    if d > 0.002 then
      local up = p.v > 0
      local col = up and UP or DOWN
      -- the pointer: one pen stroke off the item, full where the pen rests, fine where it flies
      local pts, N = p.pts, #p.pts - 1
      local e = N * d
      local tx, ty
      for pass = 1, 2 do
        for j = 0, min(floor(e), N - 1) do
          local a, b = pts[j + 1], pts[j + 2]
          local part = min(1, e - j)
          tx, ty = Lerp(a[1], b[1], part), Lerp(a[2], b[2], part)
          if pass == 1 then Pen.Line(a[1], a[2], tx, ty, 3.2, BLACK, 0.42)
          else
            local t = j / N
            Pen.Line(a[1], a[2], tx + (tx - a[1]) * 0.06, ty + (ty - a[2]) * 0.06, 1.05 + 0.95 * (abs(t - 0.42) / 0.58) ^ 1.4 * (t > 0.9 and (1 - t) * 10 or 1), Pen.Mix(PEN, col, Clamp((t - 0.45) * 5)), 1)
          end
        end
      end
      if P.out == 0 and d < 1 then Pen.Glow(tx, ty, 7, WARM, 0.7) end
      -- where it touches the item: a small ring
      local r, a = P.pr, Clamp(d * 5)
      Pen.Fit("disc", p.x - r * 1.2, p.y - r * 1.2, r * 2.4, r * 2.4, a, PEN)
      Pen.Fit("disc", p.x - r * 0.84, p.y - r * 0.84, r * 1.68, r * 1.68, a, DARK)
      Pen.Fit("disc", p.x - r * 0.45, p.y - r * 0.45, r * 0.9, r * 0.9, a, col)
      -- the note: its number counts up
      local c = EaseOut(Clamp((u - 0.16) / 0.42))
      local v = p.v == floor(p.v) and floor(p.v * c + 0.5) or floor(p.v * c * 10 + 0.5) / 10
      local x, al = p.kx + p.side * 5, p.side > 0 and "left" or "right"
      Say(Kit.Num(v ~= 0 and v or up and 1 or -1), x, p.sy - 6, 18, up and Kit.GAIN or Kit.LOSS, al, Clamp((u - 0.16) / 0.12) * P.say, "F", nil,
        1 + 0.1 * math.sin(Clamp((u - 0.5) / 0.16) * math.pi))
      Say(p.lab, x, p.sy + 14.5, 12, LABEL, al, Clamp((u - 0.24) / 0.16) * P.say)
    end
  end
end
