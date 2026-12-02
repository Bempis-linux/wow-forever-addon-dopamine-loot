-- Dopamine Loot: the fish moment (docs/mockups/gathering-p2.html, Fishing final, rounds 334-345, 364-366, 372-373; the
-- inventory and the build notes in docs/gathering.md). Drawn with GatherDraw.lua (the page's coordinates, y down from
-- the bobber; the water line wy = 2).
--   Entrance (Drop + spring): a little rod falls in beside the bobber, dips under and springs upright, its line to the
--   bobber.
--   The catch (Thrash + little rod): the bobber is dragged under; the fish thrashes half out of the water flinging water,
--   each thrash tugs the rod tip; pulled back down and held, the rod bent deep and trembling; the rod springs back and
--   yanks it out in a splash, still hooked a moment; the hook comes free with a glint; the fish spins to its row.
--   Several (Juggle): the others hop out of the water onto the rod tip and get flicked up to their rows (the tip dips
--   under each landing, a jolt and a flash on each flick).
--   Rare (Bent double + Pulled under): two rounds of thrashing bend the rod further (the view shaking harder); the fish
--   drags the rod tip under, bubbles rising; still; the rod and the fish burst out in a water column, a flash,
--   shockwaves, the fish launched high.
local _, ns = ...
local D = ns.GDraw
local MEDIA = D.MEDIA
local clamp, lerp, eOut, eIn, eIO, rnd, R = D.clamp, D.lerp, D.eOut, D.eIn, D.eIO, D.rnd, D.R
local Tex, Ln, Dot, Star, Glow, Stroke, Icon = D.Tex, D.Ln, D.Dot, D.Star, D.Glow, D.Stroke, D.Icon
local PI = math.pi

local E, P0, R0, HOP = 0.6, 1.25, 1.75, 0.2 -- the entrance (Drop + spring), the catch's yank, the rare's burst, the hop
local WY = 2                                  -- the water line
local BOBW, BOBR = D.C("e8e4da"), D.C("c83a2a")
local RIP, DROPC, FLING = D.RGB(190, 225, 255), D.RGB(200, 230, 255), D.RGB(215, 238, 255)
local WATERW, STRAIN, STREAK, BUBBLE = D.RGB(230, 245, 255), D.RGB(200, 230, 255), D.RGB(210, 238, 255), D.RGB(210, 235, 255)
local LINE, ROD, GRIP, REEL = D.RGB(235, 235, 225), D.C("7a5a34"), D.C("3a2a1a"), D.C("c9a24a")
local GLINT, SHOCK, FLASH, TRAIL = D.RGB(255, 250, 225), D.RGB(220, 240, 255), D.RGB(240, 250, 255), D.RGB(200, 235, 255)
local LANDGLINT, RING_GOLD, POPC, FLICK, FLICKGLOW = D.RGB(255, 240, 190), D.RGB(255, 226, 138), D.RGB(255, 245, 220),
  D.RGB(255, 255, 240), D.RGB(255, 250, 230)
local WHITE3 = { 1, 1, 1 }

---------------------------------------------------------------------------
-- The page's water bits, the rod, the line
---------------------------------------------------------------------------
local function Ripple(x, y, t, dur, r1, a, w)
  local u = t / dur
  if u <= 0 or u >= 1 then return end
  local r = r1 * eOut(u)
  Stroke(x, y, r, r * 0.3, w or 1.6, RIP, (a or 0.8) * (1 - u), -4, 20)
end
local function Drops(x, y, t, seed, n, spd, up)
  spd, up = spd or 1, up or 1
  for i = 0, n - 1 do
    local vx, vy, g = R(seed + i, -90, 90) * spd, R(seed + i + 5, 90, 200) * spd * up, 620
    local life = 2 * vy / g
    if t >= 0 and t <= life then Dot(x + vx * t, y - (vy * t - g * t * t / 2), R(seed + i + 9, 1.2, 2.2), DROPC, 1 - t / life * 0.5, 2) end
  end
end
local function Quad(ax, ay, cx, cy, bx, by, w, c, a, n, sub) -- a quadratic curve in straight segments
  local px, py = ax, ay
  for i = 1, n do
    local e = i / n
    local qx, qy = D.qpt(ax, ay, cx, cy, bx, by, e)
    Ln(px, py, qx, qy, w, c, a, sub)
    px, py = qx, qy
  end
end
local function FishLine(ax, ay, bx, by, sag, quiv, a)
  local mx, my, dx, dy = (ax + bx) / 2, (ay + by) / 2, bx - ax, by - ay
  local L = math.sqrt(dx * dx + dy * dy); if L == 0 then L = 1 end
  Quad(ax, ay, mx + (-dy / L) * quiv, my + sag + (dx / L) * quiv, bx, by, 1, LINE, a or 0.8, 6, 1)
end
local function MiniRod(bx, by, tx, ty, bend, a)
  if a <= 0 then return end
  local mx, my, dx, dy = (bx + tx) / 2, (by + ty) / 2, tx - bx, ty - by
  local L = math.sqrt(dx * dx + dy * dy); if L == 0 then L = 1 end
  local cx, cy = mx + dy / L * bend, my - dx / L * bend
  Quad(bx, by, cx, cy, tx, ty, 2, ROD, a, 8, 2)                                      -- the rod
  Ln(bx, by, lerp(bx, cx, 0.35), lerp(by, cy, 0.35), 3.4, GRIP, a, 3)                -- the grip
  Dot(lerp(bx, cx, 0.3) + 2.5, lerp(by, cy, 0.3), 2.2, REEL, a, 4)                   -- the reel
end
local function Bob(x) -- the bobber (a stand-in for the game's, gone when you click it): red over white
  D.HalfTop(x, WY - 1, 3.2, 3.2, BOBR, 1, 0)
  D.HalfBottom(x, WY - 1, 3.2, 3.2, BOBW, 1, 0)
end
local function BobUnder(x, lt) -- the bobber dragged under
  local u = clamp(lt / 0.2)
  Dot(x, WY - 1 + 6 * eIn(u), 3.2, BOBW, 1 - u, 0)
  Ripple(x, WY, lt, 0.25, 16, 0.7, 1.2)
end
local function HalfFish(m, x, yy, s, rot) -- only the part above the water (the clip box's bottom is the water line)
  D.Clip(m)
  Icon(m.main, x, yy, s, 1, rot)
  D.Use(D.Under())
end
local function ShockRings(x, y, t)
  for j = 0, 2 do
    local u = (t - j * 0.1) / 0.75
    if u > 0 and u < 1 then local r = 170 * eOut(u); Stroke(x, y, r, r * 0.3, 2.4, SHOCK, 0.85 * (1 - u), -8, 20) end
  end
end
local function Flings(x, lt, s0, count, nPer, amp, seed, stride) -- water flung left and right on each thrash
  for i = 0, count - 1 do
    local td = lt - (s0 + i * 0.075)
    if td >= 0 and td <= 0.3 then
      local dir = i % 2 == 1 and 1 or -1
      for j = 0, nPer - 1 do
        local vx, vy = dir * R(seed + i * stride + j, 50, 90 + 30 * amp), R(seed + i * stride + j + 1, 70, 110 + 40 * amp)
        Dot(x + dir * 8 + vx * td, WY - 4 - (vy * td - 500 * td * td), 1.5, FLING, 1 - td / 0.3, 2)
      end
    end
  end
end

---------------------------------------------------------------------------
-- The entrance: Drop + spring (u 0..1 over E)
---------------------------------------------------------------------------
local RXo, RYo = -28, WY - 40                         -- the rod tip, upright (x offset from the bobber)
local BXo, BY = -40, WY + 4                           -- its base
local RL = math.sqrt((RXo - BXo) ^ 2 + (RYo - BY) ^ 2)
local A1 = math.atan2(RYo - BY, RXo - BXo)
local function Entry(m, u)
  local x, seed = m.x, m.seed
  local bx, rx = x + BXo, x + RXo
  D.Use(D.Under()); Bob(x)
  if u < 0.4 then -- it falls in from above, leaning
    local p, ang = eIn(u / 0.4), A1 + 0.3 * (1 - u / 0.4)
    local py = lerp(BY - 90, BY, p)
    D.Use(D.Over()); MiniRod(bx, py, bx + math.cos(ang) * RL, py + math.sin(ang) * RL, 3, 1); D.Use(D.Under())
    return
  end
  local s = (u - 0.4) / 0.6 * 0.5 -- then dips under and springs upright, the tip whipping side to side
  local hf
  if s < 0.08 then hf = 1.3 * eOut(s / 0.08) elseif s < 0.18 then hf = lerp(1.3, 0.9, eIO((s - 0.08) / 0.1)) else hf = lerp(0.9, 1, clamp((s - 0.18) / 0.12)) end
  local s6 = math.max(0, s - 0.06)
  local sw = 8 * math.exp(-7 * s6) * math.sin(24 * s6)
  local tx, ty = bx + (rx - bx) * hf + sw, BY + (RYo - BY) * hf
  Ripple(bx, WY, s, 0.4, 18, 0.7, 1.3)
  Drops(bx, WY - 2, s, seed, 6, 0.5)
  D.Use(D.Over())
  FishLine(tx, ty, x, WY - 3, 6, 0, 0.7)
  MiniRod(bx, BY, tx, ty, 3 - sw * 0.8, 1)
  D.Use(D.Under())
end

---------------------------------------------------------------------------
-- Juggle: the extra fish hop onto the rod tip and get flicked up (lt after the entrance)
---------------------------------------------------------------------------
local function JDip(m, lt)
  local dip = 0
  for _, q in ipairs(m.extras) do
    local u = (lt - q.L) / 0.09
    if u >= 0 and u < 1 then dip = dip + math.sin(PI * u) end
    u = (lt - q.flick) / 0.1
    if u >= 0 and u < 1 then dip = dip - 0.6 * math.sin(PI * u) end
  end
  return dip
end
local function Juggle(m, lt, dip)
  local x = m.x
  local tipX, tipY = x + RXo + 5 * dip, RYo + 10 * dip
  D.Use(D.Over())
  for _, q in ipairs(m.extras) do
    if lt >= q.flick then
      if lt < q.flick + 0.1 then Star(tipX, tipY - 4, 11, 0.3, FLICK, 0.95); Glow(tipX, tipY - 4, 16, FLICKGLOW, 0.5) end -- the flick flash
    elseif lt >= q.h0 then
      if lt < q.L then -- hops out of the water onto the tip
        local u = clamp((lt - q.h0) / 0.2)
        local hx, hy = D.qpt(x, WY - 2, (x + tipX) / 2, tipY - 40, tipX, tipY - 4, eOut(u))
        if lt - q.h0 < 0.06 then D.Use(D.Under()); Ripple(x, WY, lt - q.h0, 0.4, 16, 0.7, 1.2); D.Use(D.Over()) end
        Icon(q, hx, hy, 16, 1, u * 4)
      else -- sitting on the tip (squashed as it lands)
        local d = math.max(0, dip)
        Icon(q, tipX, tipY - 4, 16, 1, 0, 1 + 0.25 * d, 1 - 0.25 * d)
      end
    end
  end
  D.Use(D.Under())
end

---------------------------------------------------------------------------
-- The pieces' flights (t after the yank)
---------------------------------------------------------------------------
local function Pieces(m, t)
  D.Use(D.Over())
  for _, p in ipairs(m.paths) do
    local tk = t - p.t0
    if tk >= 0 then
      local tx, ty = D.Target(m, p)
      if p.extra then -- flicked off the rod tip
        if tk < 0.12 then Star(p.sx, p.sy, 7, 0.3, POPC, 1 - tk / 0.12) end
        if tk < p.dur then
          local px, py, rot, u = D.FlightPos(m, p, t)
          Icon(p, px, py, 18 + 6 * math.sin(PI * u), 1, rot)
        elseif tk < p.dur + HOP then
          local h = (tk - p.dur) / HOP
          local sq = h < 0.2 and 1 - h / 0.2 or 0
          Icon(p, tx, ty - 8 * math.sin(PI * clamp((h - 0.1) / 0.9)), 20, 1, 0, 1 + 0.3 * sq, 1 - 0.3 * sq)
        end
      elseif p.rare then -- the rare fish: a sparkle trail, bigger, a gold ring as it lands
        if tk < p.dur then
          for g = 1, 4 do
            local tg = t - g * 0.03
            if tg - p.t0 >= 0 then
              local gx, gy = D.FlightPos(m, p, tg)
              Star(gx + R(m.seed + g, -4, 4), gy + R(m.seed + g + 7, -4, 4), 4 * (1 - g / 5) + 1, g, TRAIL, 0.6 * (1 - g / 5))
            end
          end
          local px, py, rot, u = D.FlightPos(m, p, t)
          Icon(p, px, py, 24 + 10 * math.sin(PI * u), 1, rot)
        elseif tk < p.dur + HOP then
          local h = (tk - p.dur) / HOP
          local sq = h < 0.2 and 1 - h / 0.2 or 0
          Icon(p, tx, ty - 9 * math.sin(PI * clamp((h - 0.1) / 0.9)), 20, 1, 0, 1 + 0.3 * sq, 1 - 0.3 * sq)
          local r = lerp(10, 30, eOut(h))
          Stroke(tx, ty, r, r, 2, RING_GOLD, 1 - h, 6, 20)
        elseif tk < p.dur + HOP + 0.3 then
          local u = (tk - p.dur - HOP) / 0.3
          Star(tx + 12, ty - 10, 10 * math.sin(PI * u), 0.3, LANDGLINT, 1 - u)
        end
      else -- the catch: ghosts behind it, drips off it
        if tk < p.dur then
          for g = 3, 0, -1 do
            local tg = t - g * 0.035 * p.dur
            if tg - p.t0 >= 0 then
              local px, py, rot, ug = D.FlightPos(m, p, tg)
              Icon(p, px, py, 20 + 8 * math.sin(PI * ug), g > 0 and 0.15 * (4 - g) / 4 or 1, rot, 1, 1, g > 0)
              if g == 0 and ug < 0.5 then Drops(px, py, 0.05, m.seed, 2, 0.3) end
            end
          end
        elseif tk < p.dur + HOP then
          local h = (tk - p.dur) / HOP
          local sq = h < 0.2 and 1 - h / 0.2 or 0
          Icon(p, tx, ty - 9 * math.sin(PI * clamp((h - 0.1) / 0.9)), 20, 1, 0, 1 + 0.3 * sq, 1 - 0.3 * sq)
        elseif tk < p.dur + HOP + 0.25 then
          local u = (tk - p.dur - HOP) / 0.25
          Star(tx + 12, ty - 10, 6 * math.sin(PI * u), 0.3, LANDGLINT, 1 - u)
        end
      end
    end
  end
  D.Use(D.Under())
end

---------------------------------------------------------------------------
-- The catch: Thrash + little rod (lt after the entrance)
---------------------------------------------------------------------------
local function Catch(m, lt)
  local x, seed, t = m.x, m.seed, lt - P0
  local dip = JDip(m, lt)
  local sinkOut = t > 0.45 + m.hold and clamp((t - 0.45 - m.hold) / 0.3) or 0
  local ra = 1 - sinkOut -- the rod sinks back after
  local bx, by = x + BXo, BY + 6 * sinkOut
  local tx, ty, bend, fy, sw = x + RXo, RYo, 3, WY + 4, 0
  D.Use(D.Under())
  if lt < 0.25 then -- the bobber dragged under; the rod dips
    local u = lt / 0.25
    fy = WY + 6 * eIn(u); tx = tx + 6 * u; ty = ty + 6 * u; bend = 3 + 5 * u
    BobUnder(x, lt)
  elseif lt < 0.95 then -- the fish thrashes half out of the water; each thrash tugs the rod tip down
    local tt = lt - 0.25
    sw = math.sin(tt * 26)
    fy = WY + 4 - 8 * eOut(clamp(tt / 0.15))
    local pull = 0.6 + 0.4 * math.abs(sw)
    tx = tx + 4 + 6 * pull + 2 * sw; ty = ty + 4 + 8 * pull; bend = 6 + 8 * pull
    D.Ellipse(x, WY, 18 + 4 * math.abs(sw), 4, WATERW, 0.35, -3)
    Flings(x, lt, 0.25, 9, 3, 1, seed, 3)
    Ripple(x, WY, lt % 0.2, 0.2, 22, 0.5, 1)
  elseif lt < P0 then -- pulled down, the rod bent deep and trembling: the held beat
    local u, q = eOut((lt - 0.95) / (P0 - 0.95)), math.sin(lt * 90) * 0.8
    fy = WY + 4 + 5 * u; tx = tx + 14 + 4 * u + q; ty = ty + 14 + 4 * u; bend = 14 + 6 * u
    D.Ellipse(x, WY, 12, 3, STRAIN, 0.25, -3)
  else -- the rod springs back past straight and settles; torn free: a splash and a streak
    local s = math.exp(-6 * t) * math.cos(t * 26)
    tx = x + RXo - 10 * s + 5 * dip; ty = RYo - 8 * s + 10 * dip; bend = 3 - 10 * s + 8 * dip
    Ripple(x, WY, t, 0.6, 44); Ripple(x, WY, t - 0.1, 0.6, 28, 0.5)
    Drops(x, WY - 6, t, seed, 16, 1.2)
    for i = 0, 11 do
      local tt = t - i * 0.012
      if tt >= 0 and tt <= 0.45 then Dot(x - 30 * tt + R(seed + i, -4, 4), WY - 6 - 140 * tt + 320 * tt * tt, 1.6, STREAK, 1 - tt / 0.45, 2) end
    end
  end
  if lt < P0 and lt >= 0.25 then HalfFish(m, x, fy, 20, lt < 0.95 and sw * 0.6 or 0.15 * math.sin(lt * 80)) end
  if ra > 0 then
    ty = ty + 6 * sinkOut
    D.Use(D.Over())
    if lt < P0 then FishLine(tx, ty, x, lt < 0.25 and fy - 4 or fy - 2, lt < 0.25 and 4 or 0, lt > 0.95 and math.sin(lt * 140) or 0, 0.7 * ra) -- taut
    elseif t < 0.12 then local px, py = D.FlightPos(m, m.main, t); FishLine(tx, ty, px, py, 0, 0, 0.7) -- still hooked as it is yanked out
    elseif t < 0.45 then -- the hook comes free with a glint; the line drops slack
      local u = (t - 0.12) / 0.33
      FishLine(tx, ty, tx + 3, ty + 22 * eOut(u), 4, 0, 0.6 * (1 - u))
      if t < 0.2 then local px, py = D.FlightPos(m, m.main, 0.12); Star(px, py, 7, 0.3, GLINT, 1 - (t - 0.12) / 0.08) end
    end
    MiniRod(bx, by, tx, ty, bend, ra)
    D.Use(D.Under())
  end
  if #m.extras > 0 then Juggle(m, lt, dip) end
  if t >= 0 then Pieces(m, t) end
end

---------------------------------------------------------------------------
-- The rare: Bent double (two thrash rounds) + Pulled under (lt after the entrance)
---------------------------------------------------------------------------
local STG = { 0.25, 0.65, 1.05 } -- the stages' starts (0.4 s each), then the still beat 1.45-1.75
local function RodPose(x, p) return x + RXo + 24 * p, RYo + 36 * p, 3 + 34 * p end -- p: 0 upright .. 1 bent double, tip at the water
local function RareRod(m, lt, p, fx, fy, quiv, lineOn, dip, alpha)
  local t = lt - R0
  local sink = t > 0.7 + m.hold and clamp((t - 0.7 - m.hold) / 0.3) or 0
  if sink >= 1 then return end
  local tx, ty, bend = RodPose(m.x, p)
  tx, ty, bend = tx + 5 * dip, ty + 6 * sink + 10 * dip, bend + 8 * dip
  local a = (1 - sink) * (alpha or 1)
  if lineOn ~= false then FishLine(tx, ty, fx, fy, 0, quiv, 0.7 * a) end
  MiniRod(m.x + BXo, BY + 6 * sink, tx, ty, bend, a)
end
local function ThrashAt(m, px, lt, s0, dur, amp, seed, fy)
  local sw = math.sin((lt - s0) * 26)
  D.Ellipse(px, WY, (16 + 5 * math.abs(sw)) * (0.8 + 0.25 * amp), 4 + amp, WATERW, 0.3 + 0.1 * amp, -3) -- white water, bigger each stage
  HalfFish(m, px, fy, 20, sw * 0.6)
  Flings(px, lt, s0, math.floor(dur / 0.075 + 0.5), 3 + 2 * amp, amp, seed, 7)
  Ripple(px, WY, lt % 0.2, 0.2, 20 + 6 * amp, 0.5, 1)
  return sw
end
local function Rare(m, lt)
  local x, seed, t = m.x, m.seed, lt - R0
  local dip = JDip(m, lt)
  D.Use(D.Under())
  if lt < 0.25 then
    BobUnder(x, lt)
    D.Use(D.Over()); RareRod(m, lt, 0.3 * eOut(lt / 0.25), x, WY + 2, 0, true, dip)
  elseif lt < 1.05 then -- two rounds of thrashing, each bending the rod further
    local stage = math.min(1, math.floor((lt - 0.25) / 0.4))
    local fy = WY + 4 - 8 * eOut(clamp((lt - STG[stage + 1]) / 0.12))
    local sw = ThrashAt(m, x, lt, STG[stage + 1], 0.4, stage, seed + stage * 50, fy)
    D.Use(D.Over()); RareRod(m, lt, 0.35 + 0.2 * stage + 0.15 * math.abs(sw), x, fy - 2, 0, true, dip)
  elseif lt < R0 then -- the fish drags the tip right under (bubbles); still and silent
    local u = eIn(clamp((lt - 1.0) / 0.4))
    local held = lt >= 1.4
    local p = 0.75 + 0.55 * u + (held and 0.01 * math.sin(lt * 90) or 0)
    local tipx = RodPose(x, p)
    RareRod(m, lt, p, x, WY + 10, 0, false, dip, 0.25) -- (the tip under the water: only a faint shape below the surface)
    D.Clip(m); RareRod(m, lt, p, x, WY + 10, 0, false, dip); D.Use(D.Under())
    if not held then
      for i = 0, 7 do
        local ph = (lt * 2.5 + rnd(seed + i)) % 1
        local r = 1 + 1.5 * rnd(i)
        Stroke(tipx + R(seed + i, -6, 6), WY - 1 - 10 * ph, r, r, 1, BUBBLE, 0.8 * (1 - ph), 1, 8)
      end
    end
    Ripple(tipx, WY, (lt - 1.0) % 0.4, 0.4, 14, held and 0.2 or 0.5, 1)
  else -- the rod and the fish burst out in one clean column: a flash, shockwaves
    local colH = 95 * math.sin(PI * clamp(t / 0.7))
    local cx0 = x - 6
    if colH > 1 then Tex(MEDIA .. "FishColumn.tga", cx0, WY - (colH + 8) / 2, 32, colH + 8, 0, WHITE3, 1, -2) end
    ShockRings(x, WY, t)
    Drops(x, WY - 6, t, seed, 14, 1.2)
    local spring = math.max(-0.5, math.exp(-5 * t) * math.cos(t * 24))
    local p = m.main
    local fx, fy = D.FlightPos(m, p, math.max(p.t0, math.min(t, 0.2)))
    D.Use(D.Over())
    RareRod(m, lt, spring * 1.2, fx, fy, 0, t < 0.2, dip)
    if t < 0.15 then Star(cx0, WY - 20, 26, 0.3, FLASH, 1 - t / 0.15) end
  end
  D.Use(D.Under())
  if #m.extras > 0 then Juggle(m, lt, dip) end
  if t >= 0 then Pieces(m, t) end
end

---------------------------------------------------------------------------
-- The kind
---------------------------------------------------------------------------
local K = { name = "fish", E = E, HOP = HOP, clipRect = { -80, 80, -200, WY } } -- (the clip box's bottom: the water line)
function K.Pop(m) return m.rare and R0 or P0 end
function K.Hold(m) return (m.rare and 1.0 or 0.75) + m.hold end -- (the rod sinks back, the rings fade)
function K.Paths(m, chosen, rareP)
  local x = m.x
  local mainI = rareP and #chosen or 1 -- (by position: a stack comes as the same entry several times; the rare is last)
  local paths, extras = {}, {}
  local p0 = rareP and { t0 = 0.1, dur = 1.0, sx = x - 6, sy = WY - 80, q = { x + 10, WY - 360 }, spin = 4 * PI } -- launched off the column
    or { t0 = 0, dur = 0.8, sx = x, sy = WY - 8, q = { x - 20, WY - 240 }, spin = 4 * PI }                        -- yanked up and back over the rod
  local pop = rareP and R0 or P0
  for i in ipairs(chosen) do
    if i == mainI then paths[i] = p0; m.mainIndex = i
    else
      local j = #extras -- (Juggle: hops onto the tip at h0, lands at L, flicked at flick; times after the entrance)
      local h0 = pop + p0.t0 + 0.22 * j
      local q = { t0 = p0.t0 + 0.28 + 0.22 * j, dur = 0.65, sx = x + RXo, sy = RYo - 4, q = { x + RXo + (j == 0 and 40 or -20), RYo - 170 },
        spin = (j == 0 and 2 or -2) * PI, extra = true, j = j, h0 = h0, L = h0 + 0.2, flick = h0 + 0.28 }
      paths[i] = q; extras[#extras + 1] = q
    end
  end
  m.extras = extras
  m.hold = #extras > 0 and 0.28 + 0.22 * (#extras - 1) + 0.15 or 0 -- (the rod stays for the juggle)
  return paths
end
function K.Init(m) m.main = m.paths[m.mainIndex] end
function K.Draw(m, lt)
  if lt < E then Entry(m, lt / E) elseif m.rare then Rare(m, lt - E) else Catch(m, lt - E) end
end
function K.Shake(m, lt)
  lt = lt - E
  if lt < 0 then return 0 end
  local a = 0
  for _, q in ipairs(m.extras) do local u = (lt - q.flick) / 0.08; if u >= 0 and u < 1 then a = a + 1.2 * (1 - u) end end -- a jolt on each flick
  if m.rare then
    if lt > 0.25 and lt < 0.65 then a = a + 1 elseif lt >= 0.65 and lt < 1.05 then a = a + 2 elseif lt >= 1.05 and lt < 1.45 then a = a + 3.2 end
    if lt >= R0 and lt < R0 + 0.4 then a = a + 6.5 * (1 - (lt - R0) / 0.4) end
  else
    if lt > 0.95 and lt < P0 then a = a + 0.5 end
    if lt >= P0 and lt < P0 + 0.2 then a = a + 2.4 * (1 - (lt - P0) / 0.2) end
  end
  return a
end
function K.Sound(m)
  ns:PlayGatherFx(m.rare and "FishRare" or (m.calm and "FishOneCalm" or "FishOne"))
  if m.calm then return end
  for _, q in ipairs(m.extras) do -- each extra: a tap as it lands on the tip, a small pop as it is flicked
    C_Timer.After(E + q.L, function() ns:PlayGatherFx("FishTap") end)
    C_Timer.After(E + q.flick, function() ns:PlayGatherFx("FishPop" .. (q.j % 2)) end)
  end
end

local F = {}
ns.Fish = F
function F.Start(id, x, y, list, calm, test) return D.Start(K, id, x, y, list, calm, test) end
function F.Attach(d, id, x, y, test, calm) D.Attach(K, d, id, x, y, test, calm) end
function F.RareDelay() return E + R0 + 0.25 end
