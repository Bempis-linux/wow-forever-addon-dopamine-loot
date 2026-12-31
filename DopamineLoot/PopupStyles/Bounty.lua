-- Bounty: a notice under the item with the name printed on it, the rest of it rolled up at its foot. Hover: it unrolls, and
-- every stat is sealed onto it with a stamp in wax.
local _, ns = ...
local Pen, Kit = ns.Pen, ns.StyleKit
local Clamp, Seg, EaseOut, EaseInOut, Lerp, Width, Say, C = Pen.Clamp, Pen.Seg, Pen.EaseOut, Pen.EaseInOut, Pen.Lerp, Pen.Width, Pen.Say, Pen.C
local max, min, floor, ceil, abs = math.max, math.min, math.floor, math.ceil, math.abs
local W, PAGE, ROW, S0, SP = 206, 330, 37, 0.19, 0.14 -- the paper; a row of seals; when the first seal comes, and how fast the next
local INK = { [2] = C "#143f0e", [3] = C "#0c2c66", [4] = C "#4a0d88", [5] = C "#982c00" }
local PRESS, SOFT, FAINT, LIGHT, BROWN, SHADOW = C "#2b1408", C "#4a2a12", C "#8a6238", C "#ffe6b4", C "#321806", { 0, 0, 0 }
local WAX = { up = { C "#0f3d12", C "#eaffdf" }, dn = { C "#4d0805", C "#ffe6de" } }

local S = ns.NewPopupStyle { key = "bounty", tail = 4, label = "Bounty", about = "A wanted notice. It unrolls and each stat is sealed in wax.",
  calm = true, settle = 0.6, x = 0 }

function S.lay(P)
  local g = P.g
  local up, mix = Kit.FitBox(g.name:upper(), 21, W - 50, 36), Kit.FitBox(g.name, 19, W - 50, 36)
  local f = up.px >= 13 and up or mix
  local one = #f < 2 and 9 or 0
  P.T = P.bot + 9
  P.parts = Kit.Parts(f, 0, P.T + 13 + f.y - one * 0.5)
  P.ib, P.H0 = P.T + 64 - one, 80 - one + (P.look and 33 or 0) -- (room for the ribbon: NewLook.lua)
  P.fd, P.dur = 0.3, Kit.BurnTime(P.parts, 0.5, 1)
  local N = #g.stats
  P.cw = (W - 14) / 2
  local sy = P.H0 + 23
  P.seals = {}
  local n = { 0, 0 }
  for i, s in ipairs(g.stats) do
    local gain = s[1] > 0
    local v = abs(s[1]) >= 10 and floor(abs(s[1]) + 0.5) * (gain and 1 or -1) or s[1]
    local o = { v = v, s = Kit.Num(v), x = N % 2 == 1 and i == N and 0 or (i % 2 == 0 and 1 or -1) * P.cw / 2, y = sy + floor((i - 1) / 2) * ROW + ROW / 2, t = S0 + (i - 1) * SP }
    o.x = o.x - P.cw / 2 + 19
    n[gain and 1 or 2] = n[gain and 1 or 2] + 1
    o.wax = gain and "waxUp" .. (n[1] - 1) % 3 + 1 or "waxDn" .. (n[2] - 1) % 2 + 1
    o.col = gain and WAX.up or WAX.dn
    o.px = min(16, 33 / Width(o.s, 1))
    local lab = s[2]
    if Width(lab, 12.5) <= P.cw - 42 then o.ls, o.lpx = { lab }, 12.5
    else
      o.ls = Kit.Narrow(lab)
      local w = 0
      for _, l in ipairs(o.ls) do w = max(w, Width(l, 1)) end
      o.lpx = min(12, (P.cw - 40) / w)
    end
    P.seals[i] = o
  end
  P.H1 = N > 0 and sy + ceil(N / 2) * ROW + 5 or P.H0
  P.type = g.type:upper()
  P.long = P.H0
end
function S.beats(P, add)
  add(0.02, "o1")
  for i, o in ipairs(P.seals) do add(o.t + 0.11, "g" .. i) end
end

function S.hit(P)
  local t = min(P.top - 4, P.T - 4)
  return -W / 2 - 6, t, W + 12, P.T + P.long + 12 - t
end

function S.back(P)
  local n, g, q, ho, T = P.n, P.g, P.q, P.ho, P.T
  local x0, open = -W / 2, P.H1 > P.H0 and P.H1 + S.tail or P.H0
  local L = Lerp(P.H0, open, EaseOut(Clamp(ho / 0.3)) * P.keep)
  P.long = L
  Pen.Save(); Pen.Fade(EaseInOut(Clamp(n / 0.5))); Pen.Move(0, 6 * (1 - EaseOut(Clamp(n / 0.6))))
  -- the paper down to its roll (its foot is never seen), with the shadow round it
  Pen.Part("notice", 0, 0, W + 24, L + 12, x0 - 12, T - 12, W + 24, L + 12)
  Pen.Fit("fold", x0 + 2, T + P.H0 - 9, W - 4, 8, 0.6)
  local shown = L - P.H0
  if shown > 6 then
    -- what kind of item it is, printed between two rules
    local tw, y = Width(P.type, 10.5) * 1.06, T + P.H0 + 13
    local a = Clamp((shown - 6) / 12)
    Say(P.type, 0, y, 10.5, PRESS, "center", a, "F", true)
    local e = W / 2 - tw / 2 - 9
    if e > 18 then Pen.Rect(x0 + 13, y - 4.4, e - 13, 1.2, PRESS, a * 0.85); Pen.Rect(x0 + W - e, y - 4.4, e - 13, 1.2, PRESS, a * 0.85) end
  end
  -- the name, printed twice a hair apart, so the letters are full
  if q == 5 then
    for _, p in ipairs(P.parts) do Say(p.s, p.x, p.y, p.px, FAINT, "left", 0.6, "M", true) end
    Kit.Burn(P.parts, n - P.fd, P.dur, INK[5], true)
  else
    for _, p in ipairs(P.parts) do
      Say(p.s, p.x + 0.4, p.y + 1, p.px, LIGHT, "left", 0.6, "M", true)
      Say(p.s, p.x, p.y, p.px, INK[q], "left", 1, "M", true)
      Say(p.s, p.x + 0.45, p.y, p.px, INK[q], "left", 1, "M", true)
    end
  end
  Kit.Short(g, 0, P.ib, 12.5, q == 5 and Seg(n, P.fd + P.dur * 0.85, P.fd + P.dur * 0.85 + 0.3) or 1, SOFT, PRESS, true)
  if ho > 0 and shown > 1 then
    Pen.Clip(x0 - 6, T, W + 12, L)
    for _, o in ipairs(P.seals) do
      local cy = T + o.y
      for j, l in ipairs(o.ls) do Say(l, o.x + 21, cy + 4.4 + (j - 1 - (#o.ls - 1) / 2) * 12.5, o.lpx, PRESS, "left", 1, "F", true) end
      local u = ho - o.t
      if u >= 0.11 then
        local sq = 0.84 * (1 + 0.16 * (1 - Clamp((u - 0.11) / 0.12)))
        Pen.Save(); Pen.Move(o.x, cy); Pen.Size(sq, 1.68 - sq); Pen.Pic(o.wax, 0, 0); Pen.Restore()
        Say(o.s, o.x, cy + o.px * 0.3 - 1, o.px * 0.84, o.col[1], "center", 1, "F", true)
        Say(o.s, o.x, cy + o.px * 0.3 + 0.5, o.px * 0.84, o.col[2], "center", 1, "F", true)
        Say(o.s, o.x + 0.3, cy + o.px * 0.3 + 0.5, o.px * 0.84, o.col[2], "center", 1, "F", true)
      end
    end
    Pen.ClipEnd()
  end
  -- the roll at its foot: thick at rest, thin once the notice is out
  local r, y = Lerp(5.2, 3, open > P.H0 and shown / (open - P.H0) or 0), T + L
  Pen.Save(); Pen.Move(0, y - r - 7); Pen.Size(1, -1); Pen.Fit("fadeD", x0 + 1, -7, W - 2, 7, 0.4, BROWN); Pen.Restore()
  Pen.Rect(x0 + 1, y - r + 4, W, r * 2, SHADOW, 0.28)
  Pen.Part("roll", 1, 2, 4, 10, x0 - 2, y - r, 4, r * 2)
  Pen.Part("roll", 6, 2, 10, 10, x0 + 2, y - r, W - 4, r * 2)
  Pen.Part("roll", 19, 2, 4, 10, x0 + W - 2, y - r, 4, r * 2)
  for _, o in ipairs(ho > 0 and P.seals or {}) do -- the stamp
    local u = ho - o.t
    if u > 0.03 and u < 0.3 then
      local dn = Clamp((u - 0.03) / 0.08)
      local a, yy = dn, -40 * (1 - dn * dn)
      if u >= 0.11 then a, yy = 1 - Clamp((u - 0.13) / 0.15), -34 * EaseOut(Clamp((u - 0.13) / 0.16)) end
      Pen.Save(); Pen.Move(o.x, T + o.y + 6 + yy); Pen.Size(0.84); Pen.Pic("stamp", 0, 0, a * P.say); Pen.Restore()
    end
  end
  Pen.Restore()
end
function S.front() end
