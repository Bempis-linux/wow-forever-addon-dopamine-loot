-- Vault lock: the lock plate of a treasure chest, blackened iron with a brass keyhole the item stands in like a key. The name
-- is cut into the metal and filled with the rarity's enamel. Hover: the plate's tray drops, thick dials whip round and snap
-- onto their mark, each lighting its figure up; the last one throws the side bolts.
local _, ns = ...
local Pen, Kit = ns.Pen, ns.StyleKit
local Clamp, Seg, EaseOut, EaseInOut, Lerp, Width, Say, C = Pen.Clamp, Pen.Seg, Pen.EaseOut, Pen.EaseInOut, Pen.Lerp, Pen.Width, Pen.Say, Pen.C
local Rnd = Pen.Rnd
local max, min, sin, cos, exp = math.max, math.min, math.sin, math.cos, math.exp
local W, INNER = 268, 228 -- the plate, and the room for the name
local SHORT, TALL = 73, 101 -- its height; taller with a window for a new look (NewLook.lua)
local LINE, BRIGHT, COLD = C "#cfc8b6", C "#fff4da", C "#a7a196"
local PINK, GREEN, BLACK, WHITE, PIN, SHINE = C "#ff9080", C "#8dfa9c", { 0, 0, 0 }, C "#fffaec", C "#d9a04a", C "#fff0d2"
local GO, STOP = { 0.25, 0.886, 0.384 }, { 1, 0.275, 0.18 }

local S = ns.NewPopupStyle { key = "vault", label = "Vault lock", about = "An iron lock plate. Dials spin and snap to each stat.",
  settle = 0.75, wait = { [4] = 0.7 }, x = 0, gap = 14 }

local function Spring(t, w, d) return t < 0 and 0 or exp(-t * d) * cos(t * w) end
-- how far round a dial is, t seconds from its snap: fast, slowing past the mark, then back on it at once
local OVER, BACK = 0.42, 0.055
local function Angle(t, w)
  if t < -BACK - 0.1 then return OVER - w * 0.05 + w * (t + BACK + 0.1) end
  if t < -BACK then return OVER - w * 0.05 * (1 - (t + BACK + 0.1) / 0.1) ^ 2 end
  if t < 0 then return OVER * (1 - ((t + BACK) / BACK) ^ 2) end
  return -0.07 * exp(-t * 26) * sin(t * 70)
end

function S.lay(P)
  local g, q = P.g, P.q
  P.py, P.high = P.bot + 4, P.look and TALL or SHORT
  P.nb = Kit.NameBox(g.name, INNER, Kit.TOP[q] + 1, 37)
  P.parts = Kit.Parts(P.nb, 0, P.py + 10)
  P.ib = P.py + 63
  local n = #g.stats
  local R = n > 4 and 22 or 26
  local pit = n > 4 and 52 or n > 3 and 62 or 70
  P.R, P.ty, P.dials, P.npx = R, P.py + P.high - 5, {}, 17
  P.last = 0
  for i, s in ipairs(g.stats) do
    local d = { v = s[1], s = Kit.Num(s[1]), ls = Kit.Narrow(s[2]), x = (i - 1 - (n - 1) / 2) * pit,
      hit = 0.42 + (i - 1) * 0.13 + (i > 1 and i == n and 0.07 or 0) + Rnd(-0.012, 0.012), w = Rnd(26, 34), way = i % 2 == 0 and -1 or 1 }
    P.dials[i], P.last = d, d.hit
    P.npx = min(P.npx, R * 0.73 * 2 * 0.88 / Width(d.s, 1))
    if #d.ls > 1 then P.two = true end
  end
  P.tw = W - (n > 4 and 2 or 16)
  P.th = 39 + R * 2 + (P.two and 12 or 0)
  P.dialY = P.ty + 13 + R
  local words = {}
  for _, d in ipairs(P.dials) do for _, l in ipairs(d.ls) do words[#words + 1] = l end end
  P.lpx = Kit.FitPx(words, n > 4 and 11.5 or 12.5, pit - 4) -- (names next to each other never touch)
end
function S.beats(P, add)
  local n = #P.dials
  if n == 0 then return end
  add(0.03, "o1")
  for i, t in ipairs { 0.16, 0.24, 0.33, 0.43, 0.54 } do if t < P.dials[1].hit - 0.1 then add(t, "t" .. (i - 1) % 3 + 1) end end
  for i, d in ipairs(P.dials) do add(d.hit, d.v > 0 and "g" .. i or "l1") end
  add(P.dials[n].hit + 0.13, "e1")
end

function S.hit(P)
  local b = P.hv > 0.02 and P.ty + P.th + 6 or P.py + P.high + 8
  return -W / 2 - 8, P.top - 6, W + 16, b - P.top + 6
end

local function Dial(P, d, ho)
  local k, gain, R, z = ho - d.hit, d.v > 0, P.R, P.R / 26
  local col = gain and GO or STOP
  local pop = k > 0 and 1 + 0.1 * exp(-k * 15) or 1 - 0.03 * Seg(k, -BACK, 0)
  Pen.Save(); Pen.Move(d.x, P.dialY); Pen.Size(pop * z)
  Pen.Pic("dial", 0, 0)
  if k > 0 then Pen.Pic(gain and "litUp" or "litDn", 0, 0, 0.95 * (0.62 + 0.38 * exp(-k * 6))) end -- the lit well
  local an = Angle(k, d.w) * d.way
  local fast = k < -BACK - 0.1 and 1 or k < -BACK and 0.35 or 0
  local m = fast > 0 and 4 or 1
  for j = 0, m - 1 do
    Pen.Save(); Pen.Turn(an + (j - (m - 1) / 2) * 0.13 * fast); Pen.Pic("marks", 0, 0, m > 1 and 0.4 or 1); Pen.Restore()
  end
  if k > 0 then
    Pen.Glow(0, 0, 39, col, 0.1 + 0.62 * exp(-k * 9))
    Pen.Pic("wellRing", 0, 0, 0.35 + 0.6 * exp(-k * 7), col, true)
    local flash = exp(-k * 20)
    if flash > 0.02 then Pen.Save(); Pen.Size(0.95); Pen.Pic("disc", 0, 0, 0.7 * flash, WHITE, true); Pen.Restore() end
  end
  Pen.Restore()
  if k > 0 then Say(d.s, d.x, P.dialY + P.npx * 0.36, P.npx, gain and GREEN or PINK, "center", Seg(k, 0, 0.03), "F", nil, pop * (1 + 0.35 * exp(-k * 22))) end
  -- the pin every dial has to stop on
  local py = P.dialY - R - 6
  Pen.Rect(d.x - 2, py - 0.2, 4.4, 7.4, BLACK, 0.6)
  Pen.Rect(d.x - 1.7, py, 3.4, 6, PIN)
  Pen.Rect(d.x - 1.7, py, 1, 6, BRIGHT, 0.7)
  for i, s in ipairs(d.ls) do Say(s, d.x, P.dialY + R + 16 + (i - 1) * 12, P.lpx, k > 0 and Kit.WORD or COLD, "center") end
end

function S.back() end
function S.front(P)
  local n, g, q, ho = P.n, P.g, P.q, P.ho
  local a, late, jolt = Seg(n, 0, 0.3), q == 5 and 0.1 or 0.16, 0
  for _, d in ipairs(P.dials) do
    local k = ho - d.hit
    if k > 0 and k < 0.3 then jolt = jolt + 1.5 * Spring(k, 62, 17) end
  end
  -- the tray slides down out of the plate
  local op = EaseOut(Seg(ho, 0, 0.17)) * P.keep
  if op > 0 then
    Pen.Clip(-W / 2 - 20, P.py + P.high - 12, W + 40, P.th + 40)
    Pen.Save(); Pen.Move(0, -(P.th + 4) * (1 - op) + jolt)
    Pen.Nine("tray", -P.tw / 2, P.ty, P.tw, P.th)
    Pen.Fit("fadeD", -P.tw / 2 + 2, P.ty, P.tw - 4, 16, 0.6, BLACK)
    for _, d in ipairs(P.dials) do Dial(P, d, ho) end
    Pen.Restore()
    Pen.ClipEnd()
  end
  if a <= 0 then return end
  Pen.Save(); Pen.Fade(a); Pen.Move(0, (1 - EaseOut(a)) * 5 + jolt * 0.5)
  -- the side bolts stick out while it is locked, and are thrown at the end
  local L = P.last + 0.13
  local thrown = ho < L and 0 or P.keep * (1 + 0.5 * Spring(ho - L, 40, 13) - 0.5 * exp(-(ho - L) * 30))
  local bw = Lerp(5, 11, min(1.4, max(0, thrown)))
  for i = 1, 4 do
    local x, y = i < 3 and -W / 2 - bw or W / 2 - 2, P.py + (i % 2 == 0 and 41 or 23)
    Pen.Fit("bolt", x, y - 0.8, bw + 2, 11.4)
  end
  Pen.Pic(P.look and "plateTall" or "plate", -W / 2, P.py)
  Pen.Pic("collar", 0, P.py)
  local gl = Seg(ho, L, L + 0.45) -- the last bolt: one glint across the iron
  if gl > 0 and gl < 1 then
    Pen.Clip(-W / 2 + 3, P.py + 2, W - 6, P.high - 4)
    Pen.Fit("band", Lerp(-W / 2 - 40, W / 2 + 40, EaseInOut(gl)) - 34, P.py, 68, P.high, 0.3, SHINE, true)
    Pen.ClipEnd()
  end
  Kit.CutName(P, P.parts, Kit.ENAMEL[q])
  local b = Seg(n, late, late + 0.3)
  if g.num then
    local x = -(Width(g.numS, 14) + 4 + Width(g.unit, 13.5) + (g.dir ~= 0 and 18 or 0)) / 2
    Say(g.numS, x, P.ib, 14, BRIGHT, "left", b)
    x = x + Width(g.numS, 14) + 4
    Say(g.unit, x, P.ib, 13.5, LINE, "left", b)
    Pen.Tri(x + Width(g.unit, 13.5) + 12, P.ib - 4.7, 6, g.dir, b)
  else
    Say(g.type, 0, P.ib, 13.5, LINE, "center", b)
  end
  Pen.Restore()
end
