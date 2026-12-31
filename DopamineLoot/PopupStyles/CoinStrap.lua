-- Coin strap: a buckled leather strap holds the gold back, with the name on it. Hover: the buckle gives, and a coin per stat is
-- tossed up from behind the strap, falls behind it and lands below with its number struck on it.
local _, ns = ...
local Pen, Kit = ns.Pen, ns.StyleKit
local Clamp, Seg, EaseOut, EaseInOut, Lerp, Width, Say, C = Pen.Clamp, Pen.Seg, Pen.EaseOut, Pen.EaseInOut, Pen.Lerp, Pen.Width, Pen.Say, Pen.C
local Rnd = Pen.Rnd
local max, min, sin, cos, exp, abs, floor, sqrt, pi = math.max, math.min, math.sin, math.cos, math.exp, math.abs, math.floor, math.sqrt, math.pi
local W, COIN = 286, 46
local EDGE = { Up = { C "#5f360a", C "#b87a1e", C "#ffce68", C "#3a1d02", C "#fffad6" }, Dn = { C "#36100a", C "#852c18", C "#ec6040", C "#fff0e4", C "#280802" } }
local SOFT, GLINT, PALE = C "#f0e4cc", C "#fff0be", C "#fff8dc"

local S = ns.NewPopupStyle { key = "strap", label = "Coin strap", about = "Gold held back by a strap. A coin flips up for each stat.",
  calm = true, settle = 0.7, wait = { [4] = 0.6 }, x = 0, gap = 20 }

function S.lay(P)
  local g, q = P.g, P.q
  local nb = Kit.NameBox(g.name, 212, Kit.TOP[q], 34)
  local two = #nb > 1
  P.sh = (two and 70 or 58) + (P.look and 25 or 0) -- (room for the words: NewLook.lua)
  P.qy = P.bot + 27
  P.parts = Kit.Parts(nb, 4, P.qy + (two and 8.5 or 3))
  P.ib = P.qy + P.sh - (P.look and 37 or 11)
  P.x0 = -W / 2 + 2
  local n = #g.stats
  local pitch = n > 4 and 56 or 62
  P.cy = P.qy + P.sh + 11 + COIN / 2
  P.coins, P.npx, P.last = {}, 17, 0
  for i, s in ipairs(g.stats) do
    local x = (i - 1 - (n - 1) / 2) * pitch
    local fx = x * 0.55 + Rnd(-9, 9)
    if abs(fx) < 24 then fx = (i % 2 == 0 and -1 or 1) * Rnd(26, 34) end -- not in front of the item's foot
    local t0, dt = 0.08 + (i - 1) * 0.08 + Rnd(-0.014, 0.014), Rnd(0.52, 0.59)
    local o = { v = s[1], s = Kit.Num(s[1]), ls = Kit.Narrow(s[2]), x = x, fx = fx, t0 = t0, dt = dt, t1 = t0 + dt, up = P.qy - Rnd(34, 50),
      turns = 2 + (i - 1) % 2, ex = Rnd(0.8, 1.4), kind = s[1] > 0 and "Up" or "Dn" }
    P.npx = min(P.npx, COIN * 0.67 / Width(o.s, 1))
    if #o.ls > 1 then P.two = true end
    P.coins[i], P.last = o, max(P.last, o.t1)
  end
  local words = {}
  for _, o in ipairs(P.coins) do for _, l in ipairs(o.ls) do words[#words + 1] = l end end
  P.lpx = Kit.FitPx(words, 12, pitch - 4)
  P.rw = (n - 1) * pitch / 2 + 32
  P.bb = P.cy + COIN / 2 + (P.two and 28 or 17)
  P.glints = {}
  for i = 1, 6 do P.glints[i] = { x = Rnd(-92, 92), y = Rnd(4, 15), T = Rnd(2.2, 4.8), ph = Rnd(0, 1), s = Rnd(2.6, 4.6) } end
end
function S.beats(P, add)
  add(0.02, "o1")
  for i, o in ipairs(P.coins) do add(o.t0, "t" .. (i - 1) % 3 + 1); add(o.t1, o.v > 0 and "g" .. i or "l1") end
end

function S.hit(P) return -W / 2 - 8, P.top - 4, W + 16, (P.hv > 0.02 and P.bb + 4 or P.qy + P.sh + 8) - P.top end

-- a coin seen at an angle: its face squeezed, its edge below or above it
local function Coin(kind, x, y, d, an, s, px, a)
  local c = cos(an)
  local sq, r, e = abs(c), d / 2, EDGE[kind]
  local th, way = d * 0.075 * abs(sin(an)), sin(an) * c > 0 and 1 or -1
  if th > 0.3 then
    local ry = max(0.4, r * sq * 0.95) * 1.1
    Pen.Fit("disc", x - r * 1.045, y + way * th / 2 - ry, r * 2.09, ry * 2, a, e[1])
    Pen.Rect(x - r * 0.93, y - th / 2, r * 1.86, th, e[2], a)
  end
  local w, h = d / 58 * 60, max(0.02, sq) * d / 58 * 60
  Pen.Fit("coin" .. kind .. (c < 0 and 1 or 0), x - w / 2, y - way * th / 2 - h / 2, w, h, a)
  if s and c > 0.35 then
    local k = Seg(c, 0.35, 0.7) * (a or 1) -- (the game can't squeeze letters: they come up as the coin turns to you)
    Say(s, x + 0.3, y + px * 0.36 + 1, px, e[5], "center", 0.8 * k, "F", true)
    Say(s, x, y + px * 0.36, px, e[4], "center", k, "F", true)
    Say(s, x + 0.35, y + px * 0.36, px, e[4], "center", k, "F", true)
  end
end

Kit.Coin = Coin

function S.back(P)
  local n, ho, q, t = P.n, P.ho, P.q, P.t
  local a = EaseInOut(Seg(n, 0, 0.36))
  if a <= 0 then return end
  Pen.Save(); Pen.Fade(a)
  local op = Seg(ho, 0.3, 0.7) * P.keep
  if op > 0 then Pen.Shade(0, P.cy + 8, P.rw + 28, 46, 0.55 * op) end
  local kick = 0
  if P.out == 0 then for _, o in ipairs(P.coins) do if ho > o.t0 then kick = kick + exp(-(ho - o.t0) * 13) * sin(min(1, (ho - o.t0) / 0.05) * 1.57) end end end
  Pen.Shade(0, P.qy + 2, 128, 20, 0.5)
  Pen.Pic("heap", 0, P.qy - kick * 1.8)
  for _, g in ipairs(P.glints) do
    local k = t / g.T + g.ph
    local w = (k - floor(k)) * g.T / 0.5
    if w < 1 then Pen.Star(g.x + 9 * sin(floor(k) * 7.7), P.qy - g.y, g.s * sin(w * pi) * 1.4, GLINT, 0.85 * sin(w * pi)) end
  end
  -- coins: up from behind the strap, down behind it, out below
  for _, o in ipairs(ho > 0 and P.coins or {}) do
    local e = ho - o.t0
    if e > 0 then
      local back, hit, u, y0, gain = 1 - P.keep, e - o.dt, Clamp(e / o.dt), P.qy + 12, o.v > 0
      local x, y, d, an
      if back > 0 then
        local v = P.keep ^ o.ex * u
        x, y, d, an = Lerp(o.fx, o.x, v), Lerp(y0 + 20, P.cy, v), Lerp(30, COIN, v), (1 - v) * pi * 2
      else
        local rise, fall = sqrt(y0 - o.up), sqrt(P.cy - o.up)
        local tt = u * (rise + fall) - rise
        x, y, d, an = Lerp(o.fx, o.x, u), o.up + tt * tt, Lerp(26, COIN, EaseOut(u)), (1 - u ^ 0.9) * pi * 2 * o.turns
        if hit > 0 then
          y = y - (gain and 8 or 3.5) * max(0, sin(min(hit / 0.2, 1) * pi))
          an = 0.75 * exp(-hit * 7) * sin(hit * 21)
        end
      end
      if u >= 1 or back > 0 then Pen.Shade(x, y + d / 2 + 1, d * 0.42, 4.5, 0.55) end
      Coin(o.kind, x, y, d, an, (back > 0 or u > 0.72) and o.s, P.npx * d / COIN, 1)
      if hit > 0 then
        local h = exp(-hit * 7)
        if P.out == 0 and h > 0.02 then
          Pen.Glow(x, y, 36, EDGE[o.kind][3], 0.5 * h)
          if gain then Pen.Star(x - d * 0.3, y - d * 0.32, 9 * sin(min(1, hit / 0.32) * pi), PALE, 0.95) end
        end
        for j, l in ipairs(o.ls) do Say(l, o.x, P.cy + COIN / 2 + 14 + (j - 1) * 11.5, P.lpx, Kit.WORD, "center", Seg(hit, 0, 0.16) * P.say) end
      end
    end
  end
  -- the strap over them, then the buckle: its prong lifts, and the strap gives a little
  local un = ho > 0 and Clamp(ho / 0.08) * P.keep or 0
  P.give = un * 2.5 + kick * 0.8
  if P.look then Pen.Pic("strap" .. P.sh .. "_" .. q, P.x0 + P.give, P.qy) -- (its tip can't be stretched this far)
  else Pen.Nine("strap" .. q, P.x0 + P.give, P.qy, W, P.sh) end
  Pen.Nine("buckle", P.x0 - 12, P.qy - 18, 50, P.sh + 36)
  Pen.Save(); Pen.Move(P.x0 + 6, P.qy + P.sh / 2)
  Pen.Turn(-un * (0.5 + 0.22 * exp(-ho * 7) * sin(ho * 34))); Pen.Pic("prong", 0, 0)
  Pen.Restore()
  Pen.Restore()
end

function S.front(P)
  local n, q = P.n, P.q
  if n <= 0 then return end
  Pen.Save(); Pen.Move(P.give or 0, 0)
  Kit.CutName(P, P.parts, Kit.ENAMEL[q])
  local late = q == 5 and 0.5 or 0.2
  Kit.Short(P.g, 4, P.ib, 13, Seg(n, late, late + 0.3), SOFT, Kit.CREAM)
  Pen.Restore()
end
