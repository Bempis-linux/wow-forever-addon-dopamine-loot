-- Dopamine Loot popup styles: the sign of a new look (1.7.0). When the item brings an appearance you didn't have (item.look,
-- Appearances.lua), every style says so in its own way: a hanger and the words "New appearance" on a piece of the style's
-- material that comes out quietly after the landing and the name. Without it a popup is as it always was. A one-line popup
-- has no room for words and keeps the hanger. From the locked page's hanger.js; the art is cut by tools/styles/look.js.
local _, ns = ...
local Pen, Kit = ns.Pen, ns.StyleKit
local Clamp, Seg, EaseOut, EaseInOut, Lerp, Width, Say, C = Pen.Clamp, Pen.Seg, Pen.EaseOut, Pen.EaseInOut, Pen.Lerp, Pen.Width, Pen.Say, Pen.C
local max, min, floor, sin, cos, exp, abs, sqrt, pi = math.max, math.min, math.floor, math.sin, math.cos, math.exp, math.abs, math.sqrt, math.pi
local TEXT = "New appearance"
local LEN = 0.7 -- seconds from its start until all of it is there

-- The words are made of the same thing as the hanger: a pen, a vine, ink, thread, metal. (Matched, not all rose: picked by the user, 2026-12-31.)
local PEN, INK, YELLOW, CLOTH = C "#f4ead2", C "#42260e", C "#ffd36a", C "#ffe0ec"
local VINE = { C "#fbf7bd", C "#dde07a", C "#b3b248" }
local GOLD = { C "#fffbe0", C "#ffd86e", C "#d89f38" }
local BRIGHT = { C "#fffdf0", C "#ffdd8c", C "#e0a94c" }
local THREAD = { [2] = C "#dcf7d2", [3] = C "#dcebff", [4] = C "#efe0ff", [5] = C "#ffecc6" }
local HOT = { [2] = C "#deffce", [3] = C "#cee7ff", [4] = C "#f0d8ff", [5] = C "#ffecb2" }
local SHINE, WARM = { 1, 0.98, 0.882 }, { 1, 0.69, 0.282 }
local CUT, BLACK, WHITE = C "#300616", { 0, 0, 0 }, { 1, 1, 1 }

---------------------------------------------------------------------------
-- The hanger: one line from the tip of its hook round the shoulders and back to the neck, 20 wide, drawn on in pictures
---------------------------------------------------------------------------
local HANG, LONG = {}, 0 -- the line itself, for the light at the pen's tip
do
  local function Curve(x0, y0, x1, y1, x2, y2, n)
    for i = 1, n do local t = i / n; local m = 1 - t; HANG[#HANG + 1] = { m * m * x0 + 2 * m * t * x1 + t * t * x2, m * m * y0 + 2 * m * t * y1 + t * t * y2 } end
  end
  HANG[1] = { -2.9, -5.7 }
  for i = 0, 16 do local a = pi * (1 + i / 16 * 1.12); HANG[#HANG + 1] = { cos(a) * 2.8, -6.3 + sin(a) * 2.8 } end
  local e = HANG[#HANG]
  Curve(e[1], e[2], 0.1, -3.4, 0, -1.2, 6)
  Curve(0, -1.2, 4.6, 0.4, 8.9, 3.4, 10); Curve(8.9, 3.4, 11, 5, 8.4, 6, 6); Curve(8.4, 6, 0, 6.2, -8.4, 6, 12)
  Curve(-8.4, 6, -11, 5, -8.9, 3.4, 6); Curve(-8.9, 3.4, -4.6, 0.4, 0, -1.2, 10)
  for i, p in ipairs(HANG) do
    local o = HANG[i - 1]
    LONG = LONG + (o and sqrt((p[1] - o[1]) ^ 2 + (p[2] - o[2]) ^ 2) or 0)
    p[3] = LONG
  end
end
local function Tip(k)
  local d, i = LONG * k, 2
  while i < #HANG and HANG[i][3] < d do i = i + 1 end
  local a, b = HANG[i - 1], HANG[i]
  local t = Clamp((d - a[3]) / (b[3] - a[3]))
  return Lerp(a[1], b[1], t), Lerp(a[2], b[2], t)
end
local HUNG = -7.5 -- where a hanger hangs by its hook
local TIPS = { notes = { 8, C "#fff0cd", 0.7 }, vault = { 6, C "#ffc86e", 0.85 }, embers = { 13, nil, 0.7 } }
local FIRE = { [2] = C "#3ade34", [3] = C "#308aff", [4] = C "#ac52ff", [5] = C "#ff7a16" }
local count = {}
local function Count(name) -- how many pictures it is drawn on in
  local n = count[name]
  if not n then
    n = 0
    while ns.PIECES[name .. "_" .. n + 1] do n = n + 1 end
    count[name] = n
  end
  return n
end
-- x, y: its middle; w: how wide its 20 come out; k: how much of it is drawn; swing: it hangs from its hook
local function Hanger(P, x, y, w, k, turn, swing)
  if k <= 0 then return end
  local key = P.S.key
  local name = "hang_" .. key
  if key == "banner" or key == "embers" then name = name .. max(2, P.q) end
  Pen.Save(); Pen.Move(x, y); Pen.Size(w / 20)
  if turn then Pen.Turn(turn) end
  if swing and swing ~= 0 then Pen.Move(0, HUNG); Pen.Turn(swing); Pen.Move(0, -HUNG) end
  local n = Count(name)
  local at = min(1, k) * n
  local i = floor(at)
  if i > 0 then Pen.Pic(name .. "_" .. i, 0, 0) end
  if i < n and at - i > 0.01 then Pen.Pic(name .. "_" .. i + 1, 0, 0, at - i) end
  local tip = k < 1 and TIPS[key]
  if tip and (key ~= "vault" or k > 0.25) then
    local tx, ty = Tip(key == "vault" and Seg(k, 0.25, 1) or k)
    Pen.Glow(tx, ty, tip[1], tip[2] or FIRE[max(2, P.q)], tip[3])
    if key == "embers" then Pen.Glow(tx, ty, 4.5, HOT[max(2, P.q)], 1) end
  end
  Pen.Restore()
end

---------------------------------------------------------------------------
-- The words
---------------------------------------------------------------------------
local function Letters(x, y, px, col, k, flat) -- one after another, as they are written
  local n = #TEXT
  for i = 1, n do
    local a = Seg(k, (i - 1) / n * 0.75, (i - 1) / n * 0.75 + 0.25)
    if a <= 0 then return end
    local ch = TEXT:sub(i, i)
    if ch ~= " " then Say(ch, x + (i > 1 and Width(TEXT:sub(1, i - 1), px) or 0), y, px, col, "left", a, "F", flat) end
  end
end
local function OnCloth(x, y, px) -- printed on cloth: no edge, a dark lip
  Say(TEXT, x + 0.3, y + 1, px, CUT, "left", 0.75, "F", true)
  Say(TEXT, x, y, px, CLOTH, "left", 1, "F", true)
end
-- Metal catches light from above. The game gives a text one color, so it is written once for each band of color, cut to its band
local function Bands(x, y, w, px, m, write)
  write(m[3])
  local top, h = y - px * 0.9, px * 0.2
  for i = 0, 3 do
    local u = (i + 0.5) * 0.222
    Pen.Clip(x - 4, i > 0 and top + i * h or top - px, w + 8, i > 0 and h or h + px)
    write(u < 0.45 and Pen.Mix(m[1], m[2], u / 0.45) or Pen.Mix(m[2], m[3], (u - 0.45) / 0.55))
    Pen.ClipEnd()
  end
end
function Kit.Metal(s, x, y, px, m, a, face) -- x: its left edge
  Bands(x, y, Width(s, px, face), px, m, function(col) Say(s, x, y, px, col, "left", a, face) end)
end
-- Light running once over the words, and over the hanger x says there is: the same again, brighter, seen through a moving slit
local SLITS = { { 24, 0.45 }, { 12, 0.75 } }
function Kit.Sheen(t, x, w, y, px, tx, s, face, T)
  T = T or 0.55
  if t <= 0 or t >= T then return end
  local u = t / T
  local c, a = x - 14 + (w + 28) * u, sin(pi * u)
  for _, b in ipairs(SLITS) do
    Pen.Clip(c - b[1], y - px * 1.5, b[1] * 2, px * 2.2)
    Say(s or TEXT, tx, y, px, SHINE, "left", b[2] * a, face, true)
    if tx > x then Pen.Save(); Pen.Move(x + px * 0.86, y - px * 0.3); Pen.Size(px * 0.086); Pen.Pic("hangLight", 0, 0, b[2] * a, SHINE, true); Pen.Restore() end
    Pen.ClipEnd()
  end
end
local function Reveal(name, x, y, w, k, h, wide) -- a stroke drawn from left to right; wide: how long it was baked
  if k <= 0 then return end
  Pen.Clip(x - 4, y - 8, 4 + (w + 6) * k, h)
  Pen.Save(); Pen.Move(x, y); Pen.Size(w / wide, 1); Pen.Pic(name, 0, 0); Pen.Restore()
  Pen.ClipEnd()
end
function Kit.LookWidth(px) return px * 2.22 + Width(TEXT, px) end
local function Fit(px, room) while px > 9 and Kit.LookWidth(px) > room do px = px - 0.25 end return px end
-- hanger and words on one line; x: its left edge, y: the line the letters stand on
local function Line(P, x, y, px, k, col, flat, more)
  if k <= 0 then return end
  Hanger(P, x + px * 0.86, y - px * 0.3, px * 1.72, EaseInOut(Seg(k, 0, 0.62)), nil, P.swing)
  local tx, a = x + px * 2.22 + (more or 0), Seg(k, 0.3, 1)
  if type(col[1]) == "table" then Bands(tx, y, Width(TEXT, px), px, col, function(c) Letters(tx, y, px, c, a) end)
  else Letters(tx, y, px, col, a, flat) end
end

---------------------------------------------------------------------------
-- Where each style has it. more: how much longer the popup gets at its foot, over: at its top. under: behind the style, back: over
-- its paper, front: over everything; t: seconds since it began (below 0 before), k: 0 to 1 over LEN
---------------------------------------------------------------------------
local L = {}
L.notes = { more = 35, swings = true, front = function(P, t, k) -- the pen finishes with a stroke under it
  local px, y = 18, P.ib + 27
  local w = Kit.LookWidth(px)
  local x = -w / 2
  Pen.Shade(0, y - 6, 112, 20, 0.46 * Seg(k, 0, 0.5))
  Line(P, x, y, px, k, PEN)
  local u = EaseInOut(Seg(t, LEN - 0.02, LEN + 0.3))
  Reveal("lookStroke", x, y, w, u, 30, 154)
  if u > 0 and u < 1 then Pen.Glow(x + 3 + (w - 4) * u, y + 8.6 - 2.4 * sin(u * 3) + 1.1 * sin(u * 7.5), 8, TIPS.notes[2], 0.7) end
end }
L.story = { swings = true, front = function(P, t, k) -- a tendril runs on under the words, with two small leaves
  local px, x, y = 17, P.tx - 1, P.y0 + P.ib + 25
  Line(P, x, y, px, k, VINE, nil, 5)
  local x0, w = x + px * 1.72 + 8, Kit.LookWidth(px) + 5 - px * 1.72 - 2
  local u = EaseInOut(Seg(t, LEN - 0.1, LEN + 0.35))
  Reveal("lookTendril", x0, y, w, u, 30, 118)
  for i = 1, 2 do
    local at, an, s = i == 1 and 0.3 or 0.66, i == 1 and 0.62 or 0.5, i == 1 and 0.8 or 0.95
    local q = EaseOut(Seg(u, at, at + 0.2))
    if q > 0 then
      Pen.Save(); Pen.Move(x0 + w * at / 0.86, y + 7 + 1.5 * sin(at * 9)); Pen.Turn(an + 0.06 * sin(P.t * 1.5 + at * 9)); Pen.Size(s * q)
      Pen.Pic("lookLeaf", 0, 0); Pen.Restore()
    end
  end
end }
-- a ribbon laid round the notice, then the wax pressed on it
L.bounty = { back = function(P, _, k)
  local W, H = 206, 21
  local x0, y = -W / 2, P.T + P.H0 - 32
  Pen.Clip(x0 - 12, y - 12, (W + 24) * EaseOut(Seg(k, 0, 0.5)), 60)
  Pen.Pic("lookRibbon", x0, y)
  OnCloth(x0 + 59, y + H / 2 + 4.8, 13.5)
  Pen.ClipEnd()
  local z = Seg(k, 0.5, 0.72)
  if z > 0 then
    local q, r = 1.3 - 0.3 * z * z, 0.05 * sin(Seg(k, 0.72, 1) * pi)
    Pen.Save(); Pen.Move(x0 + 30, y + H / 2); Pen.Size(q + r, q - r); Pen.Fade(z * 2.4)
    Hanger(P, 0, 0, 24, 1, -0.12)
    Pen.Restore()
  end
end }
-- a torn slip that was lying under the page is pulled out below it
L.journal = { more = 30, under = function(P, t, k)
  local w, H, B = min(P.W - 6, 172), 52, P.T + P.H
  local u, px = EaseOut(Seg(k, 0, 0.55)), Fit(15.5, w - 12)
  local y = B - H + 3 + 29 * u - 4 * (1 - u)
  Pen.Save(); Pen.Move(-P.W / 2, P.T + P.H / 2); Pen.Turn(-0.014); Pen.Move(P.W / 2, -P.T - P.H / 2)
  Pen.Move(0, y + H); Pen.Turn(0.024 * u); Pen.Move(0, -y - H)
  local s = w / 172
  Pen.Fit("lookSlip", -w / 2 - 12 * s, y - 12, 196 * s, 76)
  Pen.Fit("fadeD", -w / 2 + 3, B - 2, w - 6, 11, 0.6, C "#3c220a")
  Line(P, -Kit.LookWidth(px) / 2, y + H - 10, px, Seg(k, 0.32, 1), INK, true)
  Reveal("lookUnder", -Kit.LookWidth(px) / 2 + px * 2.2 - 1, y + H - 4.8, Width(TEXT, px) + 2, EaseInOut(Seg(t, LEN, LEN + 0.2)), 16, 107)
  Pen.Restore()
end }
-- a second, smaller flag drops out from behind the banner and is caught by its two cords
local CORD = { { 4, C "#14080c", 0.9 }, { 2.3, C "#c69a4a", 1 }, { 0.7, C "#fff0c8", 0.6 } }
L.banner = { more = 46, under = function(P, t)
  local W, D, tf = 166, 62, 0.27
  local len = Lerp(P.L0, P.L1, EaseOut(Seg(P.hv, 0, 0.8)) * P.keep) * Lerp(0.9, 1, EaseOut(Seg(P.n, 0, 0.7))) + 26
  local base, y, sw = P.ry + len, nil, 0
  if t < tf then y = -D * (1 - (t / tf) ^ 2)
  else
    local e = t - tf
    y, sw = -7.5 * abs(sin(e * 15)) * exp(-e * 9), 0.035 * sin(e * 6.4) * exp(-e * 1.7)
  end
  sw = sw + 0.01 * sin(P.t * 1.4 + 0.8)
  local x, top = sin(P.t * 1.5 - len * 0.016) * (0.35 + P.sway) * len / 130, base + 10 + y
  Pen.Save(); Pen.Fade(t / 0.1)
  for s = -1, 1, 2 do
    local ax, bx, by = x + s * (P.W / 2 - 6), x + s * (W / 2 - 7) + sw * 14, top + 3
    local ay = min(base - 6, by)
    local mx = (ax + bx) / 2 + s * max(0, -y) * 0.1
    for _, c in ipairs(CORD) do
      local px, py = ax, ay
      for i = 1, 5 do
        local u = i / 5
        local m = 1 - u
        local X, Y = m * m * ax + 2 * m * u * mx + u * u * bx, m * m * ay + 2 * m * u * by + u * u * by
        Pen.Line(px, py, X, Y, c[1], c[2], c[3])
        px, py = X, Y
      end
    end
  end
  Pen.Move(x, base); Pen.Turn(-sw); Pen.Move(0, -base)
  local q = max(2, P.q)
  Pen.Pic("lookPennon" .. q, 0, top)
  local px = 14.5
  while px > 9 and Width(TEXT, px) > W - 46 do px = px - 0.25 end
  local x0 = -(33 + Width(TEXT, px)) / 2
  Hanger(P, x0 + 14.5, top + 15.6, 24, 1)
  Say(TEXT, x0 + 33, top + 20, px, THREAD[q], "left") -- sewn in the banner's thread
  for s = -1, 1, 2 do Pen.Pic("lookRing", s * (W / 2 - 7), top + 3.4) end
  Pen.Restore()
end }
-- the lock's window: a drum behind it turns, and the lit side comes up
L.vault = { early = true, front = function(P, t)
  local w, h, a = 184, 23, Seg(P.n, 0, 0.3)
  local x, y, turn = -w / 2, P.py + 70.5 + (1 - EaseOut(a)) * 5, 0.42
  Pen.Save(); Pen.Fade(a)
  Pen.Pic("lookWin", x, y)
  local u = t < 0 and 0 or t < turn and EaseInOut(t / turn) * 1.06 or 1 + 0.06 * cos((t - turn) * 30) * exp(-(t - turn) * 13)
  Pen.Clip(x, y, w, h)
  if u < 1 then for i = 0, 11 do Pen.Rect(x + 8 + i * 15.3, y - h * u + 4, 1.4, h - 8, WHITE, 0.05) end end
  if u > 0 then
    local yy, px, e = y + h * (1 - u), 14.5, t - turn
    Pen.Fit("lookDrum", x, yy, w, h + 3)
    while px > 9 and Width(TEXT, px) > w - 40 do px = px - 0.25 end
    local x0 = -(29 + Width(TEXT, px)) / 2
    if e > 0 then Pen.Save(); Pen.Move(0, yy + h / 2); Pen.Size(1, 0.2); Pen.Glow(0, 0, w * 0.56, WARM, 0.3 + 0.55 * exp(-e * 3.2)); Pen.Restore() end
    Hanger(P, x0 + 11, yy + h / 2 + 1.4, 22, 1)
    Kit.Metal(TEXT, x0 + 29, yy + h / 2 + 5, px, BRIGHT)
    Kit.Sheen(e - 0.12, x0, 29 + Width(TEXT, px), yy + h / 2 + 5, px, x0 + 29)
  end
  Pen.Fit("lookWinIn", x, y, w, h)
  Pen.ClipEnd()
  Pen.Restore()
end }
-- a tab pushed up from behind the panel
L.bars = { over = 24, late = 0.3, under = function(P, t, k)
  local px = 14
  local w, u = Kit.LookWidth(px) + 20, EaseOut(Seg(k, 0, 0.5))
  local x, y = P.xr - 1 - w, P.py - 23 * u
  if u <= 0 then return end
  Pen.Clip(x - 8, P.py - 40, w + 16, 41)
  Pen.Nine("lookTab", x - 1.6, y - 1.6, w + 3.2, 37)
  Line(P, x + 10, y + 16.6, px, Seg(k, 0.08, 0.8), YELLOW)
  Kit.Sheen(t - LEN, x + 10, w - 20, y + 16.6, px, x + 10 + px * 2.22)
  Pen.Save(); Pen.Move(0, P.py + 1); Pen.Size(1, -1); Pen.Fit("fadeD", x, 0, w, 8, 0.55, BLACK); Pen.Restore()
  Pen.ClipEnd()
end }
-- a card slid into the case's brass label holder
L.velvet = { early = true, front = function(P, t)
  local w, h, px = 150, 22, 13.5
  local x, y = -w / 2, P.ib + 10.5
  Pen.Save(); Pen.Fade(Seg(P.n, 0, 0.3))
  Pen.Pic("lookHoldB", x, y)
  if t > 0 then
    local bump = t > 0.3 and 0.8 * sin((t - 0.3) * 40) * exp(-(t - 0.3) * 16) or 0
    local cx = x + (1 - Clamp(t / 0.42)) ^ 2.4 * (w + 4) + bump
    Pen.Clip(x, y, w, h)
    Pen.Pic("lookCard" .. max(2, P.q), cx, y)
    while px > 9 and Width(TEXT, px) > w - 36 do px = px - 0.25 end
    local x0 = cx + (w - 27 - Width(TEXT, px)) / 2
    Hanger(P, x0 + 10.5, y + h / 2 + 1.2, 21, 1)
    Kit.Metal(TEXT, x0 + 27, y + h / 2 + 4.8, px, BRIGHT)
    Kit.Sheen(t - 0.55, x0, 27 + Width(TEXT, px), y + h / 2 + 4.8, px, x0 + 27)
    Pen.ClipEnd()
  end
  Pen.Pic("lookHoldF", x, y)
  Pen.Restore()
end }
-- one coin of the heap is struck with the hanger: it is tossed up, turns over and stays on the strap
local function Toss(P, t)
  local g = 1000
  local xl = 4 - (37 + Width(TEXT, 14.5)) / 2
  local x0, y0, x1, y1, up = xl - 6, P.qy + 14, xl + 15 + (P.give or 0), P.qy + P.sh - 21.5, P.qy - 40
  local ta, tb = sqrt(2 * (y0 - up) / g), sqrt(2 * (y1 - up) / g)
  local T = ta + tb
  local u = Clamp(t / T)
  return Lerp(x0, x1, u), t < T and up + 0.5 * g * (t - ta) ^ 2 or y1, Lerp(26, 31, u), (1 - u) * pi * 2, t - T, t < ta, xl + 37
end
local function Struck(x, y, d, an, e)
  if e > 0 then an = an + 0.3 * exp(-e * 9) * sin(e * 24) end
  if e > -0.05 then Pen.Shade(x + 1, y + 3, d * 0.58, d * 0.56, 0.5 * Clamp((e + 0.05) * 12)) end
  Kit.Coin("Up", x, y, d, an, nil, 0, 1)
  local c = cos(an)
  if c > 0.08 then Pen.Save(); Pen.Move(x, y + 0.6); Pen.Size(d * 0.032, d * 0.032 * c); Pen.Pic("hangCoin", 0, 0); Pen.Restore() end
end
L.strap = { under = function(P, t)
  local x, y, d, an, e, up = Toss(P, t)
  if up then Struck(x, y, d, an, e) end
end, front = function(P, t)
  local x, y, d, an, e, up, tx = Toss(P, t)
  if not up then Struck(x, y, d, an, e) end
  if e <= 0 then return end
  local px, y, w = 14.5, P.qy + P.sh - 16.3, Width(TEXT, 14.5)
  tx = tx + (P.give or 0)
  Bands(tx, y, w, px, GOLD, function(c) Letters(tx, y, px, c, Seg(e, 0, 0.4)) end)
  Kit.Sheen(e - 0.45, tx, w, y, px, tx)
end }
-- a spark draws it, and the words burn in after it
L.embers = { more = 31, late = 0.3, front = function(P, t, k)
  local px, q = 18, max(2, P.q)
  local w, x, y = px * 1.72, -Kit.LookWidth(px) / 2, P.ib + 27
  local cold = Pen.Mix(FIRE[q], HOT[q], 0.4)
  local warm = 0.16 + 0.12 * Pen.Noise(P.t * 1.1, 77) + 0.25 * exp(-t * 3)
  Pen.Glow(x + w / 2, y - px * 0.3, w * 0.85, FIRE[q], warm * Clamp(k * 2))
  Hanger(P, x + w / 2, y - px * 0.3, w, EaseInOut(Seg(k, 0, 0.55)))
  local n = #TEXT
  for pass = 1, 2 do
    for i = 1, n do
      local at, ch = 0.42 + (i - 1) / n * 0.4, TEXT:sub(i, i)
      local a = Seg(k, at, at + 0.08)
      if a > 0 and ch ~= " " then
        local cx = x + px * 2.22 + (i > 1 and Width(TEXT:sub(1, i - 1), px) or 0)
        local heat = Clamp(0.35 + 0.3 * Pen.Noise((i - 1) * 2.1, P.t * 1.3) + 1.2 * exp(-(t - at * LEN) * 10))
        if pass == 1 then Pen.Glow(cx + 4, y - 5, px * 0.8, FIRE[q], 0.14 + 0.26 * heat)
        else Say(ch, cx, y, px, Pen.Mix(cold, HOT[q], 0.06 + 0.7 * heat), "left", a) end
      end
    end
  end
end }

---------------------------------------------------------------------------
-- Putting it on the styles
---------------------------------------------------------------------------
-- hangers that hang free give one swing when you point at the popup
local function Swing(P)
  local dt = min(0.05, P.t - (P.swingT or P.t))
  P.swingT, P.swing, P.swingV = P.t, P.swing or 0, P.swingV or 0
  local on = P.ho > 0 and P.out == 0
  if on and not P.swingOn then P.swingV = P.swingV + (math.random() < 0.5 and 4.2 or -4.2) end
  P.swingOn = on
  while dt > 0 do
    local h = min(0.004, dt)
    P.swingV = P.swingV + (-100 * sin(P.swing) - 2.4 * P.swingV) * h
    P.swing = P.swing + P.swingV * h
    dt = dt - h
  end
  if abs(P.swing) < 0.002 and abs(P.swingV) < 0.02 then P.swing, P.swingV = 0, 0 end
end
-- when it starts: a little after the name, or once a Legendary's has burnt in
local function Since(P, l)
  return P.n - (P.q == 5 and P.dur + (P.fd or 0) + 0.1 or 0.75) - (l.late or 0)
end
for key, l in pairs(L) do
  local S = ns.POPUP_STYLE[key]
  local back, front, hit = S.back, S.front, S.hit
  function S.back(P)
    local t = P.look and Since(P, l) or -1
    if l.under and t > 0 then l.under(P, t, Seg(t, 0, LEN)) end
    back(P)
    if l.back and t > 0 then l.back(P, t, Seg(t, 0, LEN)) end
  end
  function S.front(P)
    front(P)
    if not P.look or not l.front then return end
    local t = Since(P, l)
    if l.swings then Swing(P) end
    if t > 0 or l.early and P.n > 0 then l.front(P, t, Seg(t, 0, LEN)) end
  end
  function S.hit(P)
    local x, y, w, h = hit(P)
    if not P.look then return x, y, w, h end
    local over = l.over or 0
    return x, y - over, w, h + (l.more or 0) + over
  end
end

-- On a one-line popup: x, y the middle of its place, left of the triangle
local SMALL = { bounty = 14.5, bars = 11.5, strap = 17 }
function Kit.StripMark(P, x, y)
  if not P.look then return end
  local key = P.S.key
  local w = SMALL[key] or 18
  if key == "bars" or key == "strap" then
    Pen.Save(); Pen.Move(x - (key == "bars" and 2 or 4), y); Pen.Size(w / 20); Pen.Pic(key == "bars" and "hangBadge" or "hangGroove", 0, 0); Pen.Restore()
  else Hanger(P, x - (key == "embers" and 0 or key == "bounty" and 2 or 4), y, w, 1, key == "journal" and -0.13 or nil) end
end
