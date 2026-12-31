-- Embers: the name is what the landing left burning, letters of light with no panel and no shade. Heat wanders through them and
-- now and then a spark lifts off. Hover: the item steps aside, sparks are stirred up out of the letters and settle beside it
-- as the stats.
local _, ns = ...
local Pen, Kit = ns.Pen, ns.StyleKit
local Clamp, Seg, EaseOut, EaseInOut, Lerp, Width, Say, C = Pen.Clamp, Pen.Seg, Pen.EaseOut, Pen.EaseInOut, Pen.Lerp, Pen.Width, Pen.Say, Pen.C
local Rnd, Noise, Mix = Pen.Rnd, Pen.Noise, Pen.Mix
local max, min, sin, exp, floor, abs = math.max, math.min, math.sin, math.exp, math.floor, math.abs
local FIRE = { -- each rarity: the body of a letter, its pale heart
  [2] = { C "#3ade34", C "#deffce" }, [3] = { C "#308aff", C "#cee7ff" }, [4] = { C "#ac52ff", C "#f0d8ff" }, [5] = { C "#ff7a16", C "#ffecb2" },
}
local GAIN, LOSS = { C "#46dc5c", C "#dcffdc" }, { C "#fa4a36", C "#ffceb8" }
local TOP = { [2] = 25, [3] = 27, [4] = 28, [5] = 30 }
local FUSE, HEART, LABEL, WHITE, LINE = C "#ffa03c", C "#fffae6", C "#f3ecd9", C "#fffcf4", {}
for q = 2, 5 do local a, b = FIRE[q][1], C "#fff6e4"; LINE[q] = {}; for i = 1, 3 do LINE[q][i] = a[i] + (b[i] - a[i]) * 0.62 end end
local WIDE, LEAD, PX, LX, ROW = 262, 1.18, 18.5, 14, 23
local STRAYS = { [2] = 5, [3] = 6, [4] = 7, [5] = 9 }

local S = ns.NewPopupStyle { key = "embers", label = "Embers", about = "The name glows like embers. Sparks fly up to write the stats.",
  settle = 0.75, wait = { [4] = 0.6 }, x = 0, gap = 5 }

-- the letters of a text, one by one (a letter can take several bytes)
local function Letters(s) return s:gmatch("[%z\1-\127\194-\244][\128-\191]*") end
local function Burnt(s, x, y, px, col, heat, a, face)
  Say(s, x, y, px, Mix(col[1], col[2], 0.06 + 0.7 * Clamp(heat)), "left", a, face)
end

function S.lay(P)
  local g, q = P.g, P.q
  P.dur = 0.6
  local lines = { g.name }
  local px = min(TOP[q], WIDE / Width(g.name, 1, "M"))
  local a, b, two = Kit.Break(g.name)
  if px < 21 and a then lines, px = { a, b }, min(21, WIDE / two * 100) end
  P.px = px
  P.base = P.bot + 5 + (P.under > 0 and 6 or 0) + px * 0.84 -- (clear of what the landing left on the ground)
  P.gl = {}
  local total, widest = 0, 0
  for li, s in ipairs(lines) do
    local w = Width(s, px, "M")
    widest = max(widest, w)
    local before = ""
    for ch in Letters(s) do
      local x = -w / 2 + Pen.At(before, ch, px, "M")
      before = before .. ch
      if ch ~= " " then
        P.gl[#P.gl + 1] = { c = ch, x = x, w = Width(ch, px, "M"), li = li, y = P.base + (li - 1) * px * LEAD, h = 0 }
        total = total + P.gl[#P.gl].w
      end
    end
  end
  local at = 0
  for _, z in ipairs(P.gl) do
    z.at = q == 5 and at / total * P.dur or abs(z.x + z.w / 2) / 131 * 0.3 + (z.li - 1) * 0.08 + Rnd(0, 0.07)
    at = at + z.w
  end
  P.nw = widest / 2
  P.ib = P.base + (#lines - 1) * px * LEAD + 22
  P.line = g.num and g.numS .. " " .. g.unit or g.type
  P.lineW = Width(P.line, 14) + (g.dir ~= 0 and 17 or 0)
  -- stray sparks: each lifts off a letter on its own clock
  P.strays = {}
  for i = 1, STRAYS[q] do
    P.strays[i] = { T = Rnd(2.3, 4.6), ph = Rnd(0, 1), up = Rnd(20, 58), life = Rnd(0.4, 0.72), s = Rnd(0, 1) < 0.3 and Rnd(2.3, 3.3) or Rnd(0.8, 1.7),
      w = Rnd(0.7, 1.6), sd = math.random(0, 999), cut = math.random(0, 7) }
  end
  -- the stats: one column right beside the item, the pair centered over the name
  local N, nW, lW = #g.stats, 0, 0
  for _, s in ipairs(g.stats) do nW, lW = max(nW, Width(Kit.Num(s[1]), PX)), max(lW, Width(s[2], LX)) end
  local all = P.hw * 2 + 28 + nW + lW
  P.shift, P.T = all / 2 - P.hw, all
  local sx = -all / 2 + P.hw * 2 + 20
  local y1 = min(P.base - 27 - px * 0.82, (P.top + P.foot) / 2 + N * ROW / 2 - 5)
  P.rows, P.last = {}, 0
  for k, s in ipairs(g.stats) do
    local str, hx, y = Kit.Num(s[1]), sx + nW, y1 - (N - k) * ROW
    local t0 = 0.06 + (k - 1) * 0.1 + Rnd(-0.02, 0.02)
    local t1 = t0 + Rnd(0.32, 0.4)
    local w = Width(str, PX)
    local r = { v = s[1], s = str, lab = s[2], x = hx - w, hx = hx, y = y, t1 = t1, cx = hx - w / 2, sp = {} }
    P.last = max(P.last, t1)
    -- four or five sparks out of the letters; the first one lights the figure, the others burn out into the word
    for j = 0, 3 + k % 2 do
      local z = P.gl[math.random(#P.gl)]
      local x0, yy = z.x + z.w / 2, y - 6 + (j > 0 and Rnd(-5, 5) or 0)
      local y0, bend = z.y - px * 0.35, Rnd(24, 62) * (Rnd(0, 1) < 0.72 and 1 or -1)
      local x1 = j > 0 and hx + Rnd(4, 12 + Width(s[2], LX)) or r.cx
      r.sp[j + 1] = { x0, y0, x0 + bend * 0.5, Lerp(y0, yy, Rnd(0.3, 0.5)), x1 + bend, Lerp(y0, yy, Rnd(0.85, 1.1)) - 8, x1, yy,
        t0 = t0 + (j > 0 and Rnd(-0.06, 0.2) or 0), t1 = j > 0 and t1 + Rnd(0, 0.24) or t1,
        s = j > 0 and (Rnd(0, 1) < 0.3 and Rnd(1.9, 2.5) or Rnd(0.7, 1.4)) or 2.7, cut = math.random(0, 7) }
    end
    P.rows[k] = r
  end
  P.rowTop = P.rows[1] and P.rows[1].y - 18 or P.top
end

function S.step(P) P.dx = -P.shift * EaseInOut(Seg(P.ho, 0, 0.3)) * P.keep end
function S.beats(P, add)
  local at = math.random(0, 4)
  add(0.02, "o1")
  for i, r in ipairs(P.rows) do add(r.t1, r.v > 0 and "g" .. (at + i * 2) % 5 + 1 or "l" .. i % 2 + 1) end
end

function S.hit(P)
  local o = P.hv > 0.02
  local w = max(P.nw, P.lineW / 2, 60, o and P.T / 2 or 0) + 10
  local t = (o and min(P.top, P.rowTop) or P.top) - 6
  return -w, t, w * 2, P.ib + 10 - t
end

local function Along(s, k)
  local m = 1 - k
  local a, b, c, d = m * m * m, 3 * m * m * k, 3 * m * k * k, k * k * k
  return a * s[1] + b * s[3] + c * s[5] + d * s[7], a * s[2] + b * s[4] + c * s[6] + d * s[8]
end
local warm, pale = {}, {}
local function Into(to, a, b, t) for i = 1, 3 do to[i] = a[i] + (b[i] - a[i]) * t end return to end

function S.back() end
function S.front(P)
  local n, g, q, ho, t, px = P.n, P.g, P.q, P.ho, P.t, P.px
  local fire = FIRE[q]
  local stir = EaseOut(Seg(ho, 0, 0.18)) * (1 - 0.55 * Seg(ho, 0.3, P.last + 0.45)) * P.keep
  -- the light the letters throw, then the letters
  local head
  for i, z in ipairs(P.gl) do
    local a = n - z.at
    if a > 0 then
      local wander = Clamp((Noise(z.x * 0.03 + t * 0.33, t * 0.22 + z.li * 9 + 40) - 0.42) * 1.5) * 0.5 + Noise(i * 3.7 + 11, t * 1.5) * 0.14
      z.h = Clamp(wander + stir * 0.42 * Noise(i * 2.3, t * 7) + 1.1 * exp(-a * (q == 5 and 3.6 or 4.6)))
      Pen.Glow(z.x + z.w / 2, z.y - px * 0.3, px * (0.72 + 0.26 * z.h), fire[1], (0.1 + 0.26 * z.h) * Clamp(a / 0.1))
    elseif not head then head = z end
  end
  for _, z in ipairs(P.gl) do
    local a = n - z.at
    if a > 0 then Burnt(z.c, z.x, z.y, px, fire, z.h, Clamp(a / 0.09), "M") end
  end
  if q == 5 and n < P.dur and head then -- the landing's fuse lights them one by one
    Pen.Glow(head.x, head.y - px * 0.3, 22, FUSE, 0.6)
    Pen.Glow(head.x, head.y - px * 0.3, 8, HEART, 1)
  end
  local la = Seg(n, q == 5 and 0.55 or 0.34, q == 5 and 0.9 or 0.66)
  Say(P.line, -P.lineW / 2, P.ib, 14, Mix(LINE[q], WHITE, 0.3 + 0.2 * Noise(t * 0.6, 5)), "left", la)
  Pen.Tri(P.lineW / 2 - 6, P.ib - 4.8, 6.2, g.dir, la)
  if n > 0.4 then
    for _, e in ipairs(P.strays) do
      local c = t / e.T + e.ph
      local k = floor(c)
      local u = (c - k) / e.life
      if u < 1 then
        local z = P.gl[(e.sd + k * 37) % #P.gl + 1]
        Pen.Flake(z.x + z.w / 2 + sin(u * 5 * e.w + e.sd) * (3 + 7 * u), z.y - px * 0.45 - e.up * (1 - (1 - u) ^ 1.7), e.s * (1 - u * 0.5), e.sd + u * 4,
          fire[1], fire[2], Clamp(u * 9) * (1 - u) * Clamp((n - 0.4) * 2), 1, e.cut)
      end
    end
  end
  if ho <= 0 then return end
  Pen.Save(); Pen.Fade(P.say)
  for _, o in ipairs(P.rows) do
    local to = o.v > 0 and GAIN or LOSS
    for _, s in ipairs(o.sp) do
      local u = Seg(ho, s.t0, s.t1)
      if u > 0 and u < 1 then
        local e = EaseInOut(u) * 0.55 + u * 0.45
        local x, y = Along(s, e)
        local bx, by = Along(s, max(0, e - 0.09))
        local turn = Seg(u, 0.8, 1)
        Into(warm, fire[1], to[1], turn)
        Into(pale, fire[2], to[2], turn)
        local dx, dy = x - bx, y - by -- a short tail that narrows to nothing
        local len, an = math.sqrt(dx * dx + dy * dy), math.atan2(dy, dx)
        Pen.Save(); Pen.Move(x, y); Pen.Turn(an); Pen.Size(len / 40, s.s * 0.19); Pen.Pic("tail", 0, 0, 0.55, warm, true); Pen.Restore()
        Pen.Flake(x, y, s.s, an + sin(ho * 23 + s.cut) * 0.5, warm, pale, Clamp(u * 10) * (1 - Seg(u, 0.9, 1) * 0.5), 1.25, s.cut)
      end
    end
  end
  for _, o in ipairs(P.rows) do
    local d = ho - o.t1
    if d > 0 then
      local gain = o.v > 0
      local c = gain and GAIN or LOSS
      local on = Clamp(d / 0.08)
      Pen.Fit("glow", o.cx - 32, o.y - 25, 64, 38, (0.17 + 0.05 * sin(t * (gain and 2.1 or 4.7) + o.y) + 0.7 * exp(-d * 8)) * on, c[1], true)
      Burnt(o.s, o.x, o.y, PX, c, 0.1 + 0.1 * Noise(o.x * 0.3, t * 1.4) + 1.1 * exp(-d * 6), Clamp(d / 0.06))
      Say(o.lab, o.hx + 8, o.y, LX, LABEL, "left", EaseOut(Seg(ho, o.t1 + 0.04, o.t1 + 0.24)))
    end
  end
  Pen.Restore()
end
