-- War banner: a dyed cloth on an iron rod hangs behind the item, a woven roundel framing it, the name stitched in pale thread.
-- Hover: the cloth lets out more length and the stats are on it.
local _, ns = ...
local Pen, Kit = ns.Pen, ns.StyleKit
local Seg, EaseOut, EaseInOut, Lerp, Width, Say, C = Pen.Seg, Pen.EaseOut, Pen.EaseInOut, Pen.Lerp, Pen.Width, Pen.Say, Pen.C
local max, min, sin, floor = math.max, math.min, math.sin, math.floor
local TOP = { [2] = 20, [3] = 21, [4] = 22.5, [5] = 24 }
local THREAD = { [2] = C "#a0ff96", [3] = C "#82c3ff", [4] = C "#d8a8ff", [5] = C "#ffcd82" }
local STITCH = { [2] = C "#8fd47c", [3] = C "#8fc0ff", [4] = C "#cfa2ff", [5] = C "#ffc878" }
-- the dye darkens on the way down: what is left of the top's color at the foot
local FOOT = { [2] = { 0.41, 0.49, 0.57 }, [3] = { 0.43, 0.46, 0.51 }, [4] = { 0.45, 0.34, 0.48 }, [5] = { 0.46, 0.38, 0.33 } }
local GAIN, LOSS, LABEL, SOFT, BLACK, CREAM, NIGHT = C "#7df08c", C "#ff9a8a", C "#f3ead6", C "#efe4cc", { 0, 0, 0 }, C "#fff0dc", C "#080304"
local FOLDS = { { 0.13, 0.16, 0.3, true }, { 0.3, 0.13, 0.1 }, { 0.71, 0.13, 0.08 }, { 0.86, 0.17, 0.32, true } }
local SLICE = 12

local S = ns.NewPopupStyle { key = "banner", label = "War banner", about = "A dyed banner on an iron rod. It lets out more cloth on hover.",
  calm = true, settle = 0.6, x = 0 }

function S.lay(P)
  local g = P.g
  P.W = max(196, P.hw * 2 + 66)
  -- the stats stay inside the stitching: a wider cloth for long names, then smaller words
  P.numW, P.labW = 0, 0
  local words = {}
  for i, s in ipairs(g.stats) do words[i], P.numW = s[2], max(P.numW, Width(Kit.Num(s[1]), 15)) end
  P.lpx = Kit.FitPx(words, 12.5, max(P.W, 236) - 40 - P.numW - 9, 9)
  for _, s in ipairs(words) do P.labW = max(P.labW, Width(s, P.lpx)) end
  P.W = max(P.W, P.numW + 9 + P.labW + 40)
  local f = Kit.FitBox(g.name, TOP[P.q], P.W - 34, 40)
  local H, mid = P.foot - P.top, (P.top + P.foot) / 2
  P.R = min(66, max(28, P.slim and H * 0.34 or math.sqrt(P.hw ^ 2 + (H / 2) ^ 2) + 4))
  P.mid = mid
  P.ry = P.slim and P.top - 18 or min(mid - P.R - 14, P.top - 12)
  P.nb = max(P.slim and 0 or mid + P.R, P.bot) + 5
  local one = #f < 2 and 10 or 0
  P.n1 = P.nb + f.y - one * 0.5
  P.ib = P.nb + 55 - one
  P.L0 = P.ib + 14 - P.ry
  P.L1 = P.L0 + (#g.stats > 0 and 16 + #g.stats * 21 or 0)
  P.parts = Kit.Parts(f, 0, P.n1)
  P.dur = Kit.BurnTime(P.parts)
end
-- how much cloth hangs down now (asked for before the first drawing too, to place it)
local function Long(P) return Lerp(P.L0, P.L1, EaseOut(Seg(P.hv, 0, 0.8)) * P.keep) end
function S.hit(P) return -P.W / 2 - 8, P.ry - 8, P.W + 16, Long(P) + 38 end

local function Sway(P, y) return sin(P.t * 1.5 - y * 0.016) * (0.35 + P.sway) * y / 130 end
local tint = {}
function S.back(P)
  local n, q, W, y0 = P.n, P.q, P.W, P.ry
  local x0, len = -W / 2, Long(P) * Lerp(0.9, 1, EaseOut(Seg(n, 0, 0.7)))
  P.len = len
  Pen.Save()
  Pen.Fade(EaseInOut(Seg(n, 0, 0.5)))
  local off = Sway(P, len + 13)
  -- its shadow
  for i = 0, 2 do
    Pen.Rect(x0 + 7 - i * 2 + off * 0.7, y0, W + i * 4, len + 7, BLACK, 0.13)
    Pen.Fit("tail" .. q, x0 + 7 - i * 2 + off, y0 + len + 7, W + i * 4, 26 + i, 0.13, BLACK)
  end
  -- the weave in slices, each leaning into the next, so it hangs and stirs
  local all, dark = P.L1 + 60, FOOT[q]
  local y = 0
  while y < len do
    local h = min(SLICE - y % SLICE, len - y)
    local src = y % 228
    h = min(h, 228 - src)
    local t = (y + h / 2) / all
    for i = 1, 3 do tint[i] = 1 - (1 - dark[i]) * t end
    Pen.Slice("cloth" .. q, 0, src, 196, h, x0 + Sway(P, y), x0 + Sway(P, y + h), y0 + y, W, h + 0.15, 1, tint)
    y = y + h
  end
  for i = 1, 3 do tint[i] = 1 - (1 - dark[i]) * len / all end
  Pen.Slice("tail" .. q, 0, 0, 196, 26, x0 + Sway(P, len), x0 + Sway(P, len + 26), y0 + len, W, 26, 1, tint)
  local r = P.R / 50
  Pen.Save(); Pen.Move(Sway(P, P.mid - y0), P.mid); Pen.Size(r); Pen.Pic("roundel" .. q, 0, 0); Pen.Restore()
  if W / 2 - P.R > 34 then
    local w = W / 2 - P.R - 21
    Pen.Fit("fadeR", P.R + 5, P.mid - 0.8, w * 1.2, 1.6, 0.75, STITCH[q])
    Pen.Save(); Pen.Size(-1, 1); Pen.Fit("fadeR", P.R + 5, P.mid - 0.8, w * 1.2, 1.6, 0.75, STITCH[q]); Pen.Restore()
  end
  -- folds: soft bands drifting slowly over the whole hang
  for _, f in ipairs(FOLDS) do
    local w = W * f[2]
    Pen.Fit("band", x0 + W * (f[1] + 0.012 * sin(P.t * 0.9 + f[1] * 9)) - w / 2, y0, w, len + ((f[1] < 0.2 or f[1] > 0.8) and 14 or 5), f[3], f[4] and BLACK or CREAM)
  end
  Pen.Fit("fadeD", x0, y0, W, 26, 0.6, BLACK)
  -- the rod: dark iron, a spear leaf at each end
  local rw = W / 2 + 13
  Pen.Fit("rod", -rw, y0 - 4, rw * 2, 8)
  Pen.Pic("rodEnd", rw, y0)
  Pen.Save(); Pen.Size(-1, 1); Pen.Pic("rodEnd", rw, y0); Pen.Restore()
  Pen.Restore()
end

function S.front(P)
  local n, g, q, hv = P.n, P.g, P.q, P.hv
  local bottom = P.ry + P.len
  local on = Sway(P, P.n1 - P.ry)
  Pen.Save(); Pen.Move(on, 0)
  if q == 5 then Kit.Burn(P.parts, n, P.dur, THREAD[5])
  else for _, p in ipairs(P.parts) do Say(p.s, p.x, p.y, p.px, THREAD[q], "left", Seg(n, 0.22, 0.6), "M") end end
  local late = q == 5 and P.dur * 0.85 or 0.45
  Kit.Short(g, 0, P.ib, 13, Seg(n, late, late + 0.35), SOFT, Kit.CREAM)
  Pen.Restore()
  if hv <= 0 then return end
  Pen.Clip(-P.W, P.ry, P.W * 2, max(0, P.len - 2))
  local y0, k = P.ib + 12, Seg(hv, 0.1, 0.5) * P.keep
  local h = max(0, bottom - y0 + 4)
  Pen.Fit("shade", -P.W * 0.62, y0 - h * 0.35, P.W * 1.24, h * 1.7, 0.5 * k, NIGHT)
  for x = -P.W / 2 + 24, P.W / 2 - 30, 10 do Pen.Rect(x + Sway(P, y0 - P.ry), y0 - 0.7, 6, 1.4, STITCH[q], 0.6 * k) end
  local hx = -(P.numW + 9 + P.labW) / 2 + P.numW
  for i, s in ipairs(g.stats) do
    local y = y0 + i * 21
    local a, dx = Seg(hv, 0.3 + (i - 1) * 0.09, 0.6 + (i - 1) * 0.09) * P.say, Sway(P, y - P.ry)
    Say(Kit.Num(s[1]), hx + dx, y, 15, s[1] > 0 and GAIN or LOSS, "right", a)
    Say(s[2], hx + 9 + dx, y, P.lpx, LABEL, "left", a)
  end
  Pen.ClipEnd()
end
