-- Velvet case: the item lies on the quilted lining of a leather case, its name on the leather below. Hover: the clasp snaps
-- and the other half folds open beside it, with the stats on its lining.
local _, ns = ...
local Pen, Kit = ns.Pen, ns.StyleKit
local Clamp, Seg, EaseOut, EaseInOut, Lerp, Width, Say, C = Pen.Clamp, Pen.Seg, Pen.EaseOut, Pen.EaseInOut, Pen.Lerp, Pen.Width, Pen.Say, Pen.C
local max, min, sin, exp, ceil, abs, pi = math.max, math.min, math.sin, math.exp, math.ceil, math.abs, math.pi
local EDGE, SNAP, FOLD, OPEN = 9, 0.1, 0.15, 0.47 -- the leather's width round the velvet; when the clasp gives, the fold starts and ends
local GAIN, LOSS, LABEL, BLACK, SPARK = C "#74f084", C "#ff7a68", C "#f6efdf", { 0, 0, 0 }, C "#ffe2a0"

local S = ns.NewPopupStyle { key = "velvet", label = "Velvet case", about = "The item lies on velvet. The case folds open on hover.",
  calm = true, settle = 0.7, wait = { [4] = 0.5 }, x = -20, gap = 13 }

local function Fold(t)
  if t < FOLD then return 0 end
  if t < OPEN then return ((t - FOLD) / (OPEN - FOLD)) ^ 1.35 end
  return 1 - 0.06 * abs(sin((t - OPEN) * 15)) * exp(-(t - OPEN) * 10)
end

function S.lay(P)
  local g, q = P.g, P.q
  local W, pad = max(180, ceil(P.hw * 2 + 70)), q >= 4 and 15 or 13
  P.W, P.wy = W, P.top - pad
  P.wh = ceil(P.bot + pad - P.wy)
  P.ct = P.wy - EDGE
  local nb = Kit.NameBox(g.name, W - 26, Kit.TOP[q] + 0.5, 40)
  local one = #nb < 2
  P.parts = Kit.Parts(nb, 0, P.wy + P.wh + (one and 2 or 6))
  P.ib = P.wy + P.wh + (one and 53 or 64)
  P.H = ceil(P.ib + 12 - P.ct) + (P.look and 33 or 0) -- (room for the label: NewLook.lua)
  -- the other half: as tall as the velvet, and only as wide as the stats
  local n = #g.stats
  local lh = min(P.H, max(P.wh + EDGE * 2, n * 23 + 30))
  P.lh, P.LP, P.NP = lh, 13, min(19, 14 + lh / max(1, n) * 0.12)
  local nw, lw = 0, 0
  for _, s in ipairs(g.stats) do nw, lw = max(nw, Width(Kit.Num(s[1]), P.NP)), max(lw, Width(s[2], P.LP)) end
  P.LW = ceil(nw + 47 + lw + EDGE)
  local pitch = min(31, (lh - EDGE * 2 - 10) / max(1, n))
  local y0, x0 = P.ct + lh / 2 - (n - 1) * pitch / 2 + 6, W / 2 + (P.LW - EDGE) / 2 - (nw + 7 + lw) / 2 + nw
  P.rows = {}
  for i, s in ipairs(g.stats) do P.rows[i] = { v = s[1], s = Kit.Num(s[1]), l = s[2], x = x0, y = y0 + (i - 1) * pitch, t = 0.5 + (i - 1) * 0.07 } end
end
function S.beats(P, add)
  add(SNAP, "o1"); add(FOLD, "o2"); add(OPEN, "o3")
  for i, r in ipairs(P.rows) do add(r.t, (r.v > 0 and "g" or "l") .. i) end
end

function S.hit(P) return -P.W / 2 - 6, P.ct - 6, P.W + 16 + (P.hv > 0.02 and P.LW + 4 or 0), P.H + 14 end

local function Velvet(name, x, y, w, h, wide, tall) -- as much of the quilt as fits, from its middle
  local sw, sh = min(w, wide), min(h, tall)
  Pen.Part(name, (wide - sw) / 2, (tall - sh) / 2, sw, sh, x, y, w, h)
  Pen.Nine("well", x, y, w, h)
end

function S.back(P)
  local q, ho, W, ct = P.q, P.ho, P.W, P.ct
  local a = EaseInOut(Seg(P.n, 0, 0.4))
  if a <= 0 then return end
  local xr, u = W / 2, ho > 0 and Fold(ho) * P.keep or 0
  Pen.Save(); Pen.Fade(a)
  if u > 0.004 then
    Pen.Save(); Pen.Move(xr - 1, 0); Pen.Size(u, 1)
    Pen.Nine("leatherR", 0, ct, P.LW, P.lh)
    Velvet("quiltR" .. q, 2, ct + EDGE, P.LW - 2 - EDGE, P.lh - EDGE * 2, 200, 210)
    if u < 0.99 then Pen.Rect(0, ct, P.LW, P.lh, BLACK, (1 - u) * 0.75) end
    Pen.Restore()
    Pen.Shade(xr + (P.LW - EDGE) / 2 * u, ct + P.lh / 2, P.LW * 0.54 * u, P.lh * 0.5, 0.74 * u * P.say)
    Pen.Fit("fadeR", xr, ct + 1, 14 * u, P.lh - 2, 0.6, BLACK)
  end
  Pen.Nine("leather", -W / 2, ct, W, P.H)
  Velvet("quilt" .. q, -W / 2 + EDGE, P.wy, W - EDGE * 2, P.wh, 220, 210)
  if u > 0.02 then for _, f in ipairs { 0.2, 0.8 } do Pen.Pic("hinge", xr, ct + P.lh * f, Clamp(u * 3)) end end
  -- the clasp: its tongue holds the edge, springs up, and lies back on the leather
  local cy, up = ct + P.lh / 2, ho < SNAP and 0 or Clamp((ho - SNAP) / 0.07) * P.keep
  local gone = 1 - Seg(u, 0.02, 0.3)
  if gone > 0 then
    Pen.Pic("clasp", xr, cy, gone)
    Pen.Save(); Pen.Move(xr - 3, cy)
    local turn = Lerp(1, -1, up)
    Pen.Size(abs(turn) < 0.02 and 0.02 or turn, 1 + 0.25 * sin(up * pi)); Pen.Pic("tongue", 0, 0, gone); Pen.Restore()
  end
  if u > 0.02 and gone < 1 then
    Pen.Save(); Pen.Move(xr - 1 + P.LW * u, cy); Pen.Size(u, 1)
    Pen.Pic("clasp", 0, 0, 1 - gone); Pen.Pic("tongue", -3, 0, 1 - gone)
    Pen.Restore()
  end
  local flash = ho > SNAP and P.out == 0 and exp(-(ho - SNAP) * 9) or 0
  if flash > 0.02 then Pen.Star(xr, cy, 13 * flash + 2, SPARK, flash) end
  -- the item's own shadow on the velvet, close under it
  Pen.Shade(4, (P.top + P.foot) / 2 + 6, P.hw + 12, (P.foot - P.top) / 2 + 10, 0.62)
  Pen.Restore()
end

function S.front(P)
  local n, ho, q = P.n, P.ho, P.q
  if n <= 0 then return end
  Kit.CutName(P, P.parts, Kit.ENAMEL[q])
  local late = q == 5 and 0.5 or 0.2
  Kit.Short(P.g, 0, P.ib, 13, Seg(n, late, late + 0.3), Kit.WARM, Kit.CREAM)
  if ho <= 0 then return end
  for _, o in ipairs(P.rows) do
    local h = ho - o.t
    if h > 0 then
      local hot, k = exp(-h * 6) * Seg(h, 0, 0.05), P.say * Seg(h, 0, 0.14)
      if hot > 0.02 and P.out == 0 then Pen.Fit("glow", o.x - 49, o.y - 24, 98, 38, 0.5 * hot, Kit.LIT[q], true) end
      local dx = (1 - EaseOut(Clamp(h / 0.22))) * -7
      Say(o.s, o.x + dx, o.y, P.NP, o.v > 0 and GAIN or LOSS, "right", k)
      Say(o.l, o.x + 7 + dx, o.y, P.LP, LABEL, "left", k)
    end
  end
end
