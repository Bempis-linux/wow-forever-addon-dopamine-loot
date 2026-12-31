-- Dopamine Loot: the ore moment (docs/mockups/gathering-p2.html, Mining final, rounds 324-375; the inventory and the
-- build notes in docs/gathering.md). Drawn with GatherDraw.lua (the page's coordinates, y down from the node).
--   Entrance (Burrow + Hop): a bump burrows in under the ground and the mound swells; the stone pops out, flips once
--   and lands back in its mound with a thunk and a little dust.
--   The Stone shell: three strikes knock a flake off each (the ore inside, in the mined ore's color, shows), the cork
--   wiggle grows each strike, the cork POP; one ore arcs to its row. Several: the Sky burst (the stone launches up and
--   bursts like a firework, the ores rain out). Rare: Gaps + Burst, dramatic (light spills from the gaps, the inhale,
--   a big flash, shockwaves, the gem bursts into sparkles that stream to its row).
local _, ns = ...
local UIParent = ns.Stage("loot") -- (the whole screen, or a preview box: Core.lua)
local D = ns.GDraw
local MEDIA = D.MEDIA
local clamp, lerp, eOut, eIn, eIO, eBack, rnd, R = D.clamp, D.lerp, D.eOut, D.eIn, D.eIO, D.eBack, D.rnd, D.R
local Tex, Ln, Dot, Star, Glow, Stroke, Icon = D.Tex, D.Ln, D.Dot, D.Star, D.Glow, D.Stroke, D.Icon
local PI = math.pi

local E, A_BURROW = 0.8, 0.45          -- the entrance (Burrow + Hop), its burrow part
local P0, R0 = 0.78, 0.98              -- the POP: the shell, the rare
local S = { 0.24, 0.42, 0.6 }          -- the strikes (both)
local SHELL = 1.25                     -- the shell's scale
local SPRITE = 25.6                    -- a sprite's width in shell units (64 px at 2.5 per unit)
local GEMC = D.RGB(255, 206, 120)

-- the ore's color: the core sprite per ore (render-media.html CART), by item
local CORE_OF = { [2770] = "Copper", [2771] = "Tin", [2772] = "Iron", [2775] = "Silver", [2776] = "Gold", [3858] = "Mithril",
  [7911] = "Truesilver", [10620] = "Thorium",
  [3340] = "Copper", [4278] = "Copper", [5833] = "Iron", [11370] = "Iron", [18562] = "Mithril" } -- (Incendicite, Lesser Bloodstone, Indurium, Dark Iron, Elementium: the nearest core)
local ORE_C = { Copper = "c8783a", Tin = "b8b4a0", Silver = "c8ced8", Iron = "8a7466", Gold = "e8b830", Mithril = "7ab8c8",
  Truesilver = "dce6f5", Thorium = "6ab88a" }
for k, hex in pairs(ORE_C) do ORE_C[k] = D.C(hex) end

-- the shell's flakes (top, left, right: the order they come off), their centroids, where they fly
local FLAKES = { { { -4, -11 }, { 3, -12 }, { 9, -7 }, { 1, -4 } }, { { -10, 3 }, { -9, -5 }, { -4, -11 }, { 1, -4 }, { -3, 6 } },
  { { 9, -7 }, { 11, 0 }, { 7, 5 }, { -3, 6 }, { 1, -4 } } }
local CEN = {}
for i, f in ipairs(FLAKES) do
  local cx, cy = 0, 0
  for _, p in ipairs(f) do cx, cy = cx + p[1] / #f, cy + p[2] / #f end
  CEN[i] = { cx, cy }
end
local FDIR, FSPIN = { { 0.2, -1 }, { -1, -0.5 }, { 1, -0.4 } }, { 6, -8, 7 }
local WHITE3 = { 1, 1, 1 }

local function Rot(x, y, r) local c, s = math.cos(r), math.sin(r); return x * c - y * s, x * s + y * c end

-- the stone shell at (x, y) (its origin), scale s, turned rot; chips: flakes already off; sq: the landing squash
local function Shell(m, x, y, s, rot, chips, sq, a)
  sq, a = sq or 0, a or 1
  local kx, ky = 1 + 0.15 * sq, 1 - 0.2 * sq
  local w = SPRITE * s
  Tex(MEDIA .. "MineCore" .. m.ore .. ".tga", x, y, w * kx, w * ky, rot, WHITE3, a, 0)
  for i = chips + 1, 3 do
    local ox, oy = Rot(CEN[i][1] * s * kx, CEN[i][2] * s * ky, rot)
    Tex(MEDIA .. "MineFlake" .. i .. ".tga", x + ox, y + oy, w * kx, w * ky, rot, WHITE3, a, i)
  end
  if chips == 0 then Tex(MEDIA .. "MineChip.tga", x, y, w * kx, w * ky, rot, m.oreC, a, 4) end
end
local function Flake(i, x, y, s, rot, a, sub) -- one flake, placed as in the shell at origin (x, y)
  local ox, oy = Rot(CEN[i][1] * s, CEN[i][2] * s, rot)
  Tex(MEDIA .. "MineFlake" .. i .. ".tga", x + ox, y + oy, SPRITE * s, SPRITE * s, rot, WHITE3, a or 1, sub or 1)
end
local function FlyingFlake(x, y, s, i, tt) -- the page's flyingFlake
  local c, dir, v, g = CEN[i], FDIR[i], 95, 520
  local px = x + (c[1] + dir[1] * v * tt) * s
  local py = y + (c[2] - (-dir[2] * v * tt - g * tt * tt / 2)) * s
  local a = 1 - clamp((tt - 0.35) / 0.25)
  if a <= 0 then return end
  Tex(MEDIA .. "MineFlake" .. i .. ".tga", px, py, SPRITE * s, SPRITE * s, tt * FSPIN[i], WHITE3, a, 2)
end
local function Gem(x, y, s, rot, a)
  a = a or 1
  Glow(x, y, 16 * s, GEMC, 0.55 * a)
  Tex(MEDIA .. "MineGem.tga", x, y, 20.48 * s, 20.48 * s, rot, WHITE3, a, 3)
end

-- a strike: a glint where the pick lands, a ring, sparks and stone chips (no drawn pick)
local STRIKE_STAR, STRIKE_RING = D.RGB(255, 246, 214), D.RGB(255, 230, 170)
local CHIPS = { D.C("8a8580"), D.C("a8a29c"), D.C("c8783a") }
local SPARKC = { 1, 1, 120 / 255 } -- (a scratch color, read at once by Tex)
local function StrikeFx(x, y, t, k, big, seed) -- k 0..2
  if t < 0 or t > 0.6 then return end
  local sx, sy = x - 10 + k * 7, y - 16 + (k % 2) * 3
  if t < 0.12 then Star(sx, sy, (12 + 4 * k) * big * (1 - t / 0.12) + 3, 0.3 + k, STRIKE_STAR, 1 - t / 0.12) end
  if t < 0.2 then local r = lerp(4, (14 + 6 * k) * big, eOut(t / 0.2)); Stroke(sx, sy, r, r, 2, STRIKE_RING, 1 - t / 0.2, 6, 16) end
  for i = 0, math.floor((5 + 2 * k) * big + 0.5) - 1 do
    local vx, vy, life = R(seed + i + k * 13, -170, 170) * big, R(seed + i + k * 13 + 5, 60, 220) * big, R(seed + i + 9, 0.25, 0.45)
    if t <= life then SPARKC[2] = (200 + 40 * rnd(i)) / 255; Dot(sx + vx * t, sy - (vy * t - 500 * t * t), 1.5, SPARKC, 1 - t / life, 3) end
  end
  for i = 0, 3 do
    local vx, vy, life = R(seed + i + k * 17 + 30, -100, 100), R(seed + i + k * 17 + 40, 40, 140), 0.55
    if t <= life then Tex(D.WHITE, sx + vx * t, sy - (vy * t - 600 * t * t), 4, 3.5, t * 12 + i, CHIPS[i % 3 + 1], 1 - t / life, 3) end
  end
end
-- rock chunks blasting out (the page's chunks())
local CHUNK = D.C("7a736b")
local function Chunks(x, y, t, seed, n, spd)
  local alpha = 1 - clamp((t - 0.9) / 0.3)
  if alpha <= 0 or t < 0 then return end
  for i = 0, n - 1 do
    local a, v = R(seed + i, PI * 1.05, PI * 1.95), R(seed + i + 3, 90, 200) * spd
    local vx, vy, g = math.cos(a) * v, -math.sin(a) * v, 620
    local t1 = 2 * vy / g
    local px = x + vx * math.min(t, t1 + 0.08)
    local up
    if t < t1 then up = vy * t - g * t * t / 2 else local tt = t - t1; up = math.max(0, vy * 0.25 * tt - g * tt * tt / 2) end
    local s = R(seed + i + 7, 3, 6)
    Tex(MEDIA .. "MineChunk.tga", px, y - up, SPRITE * s / 10, SPRITE * s / 10, (t < t1 and t or t1) * R(seed + i + 8, -9, 9), CHUNK, alpha, 2)
  end
end

---------------------------------------------------------------------------
-- The entrance: Burrow + Hop (u 0..1 over E)
---------------------------------------------------------------------------
local RIDGE = D.RGB(74, 54, 36)
local function ShellPose(m, x, gy, dy, sq) -- the resting pose: half sunk in its mound, the front lip over it
  D.Mound(x, gy, 14, 4.5, 0, 1, 0)
  D.Clip(m)
  Shell(m, x, gy - 1 + dy, SHELL, 0, 0, sq)
  D.Use(D.Under())
  D.HalfBottom(x, gy, 9, 2.5, D.SOIL, 1, -2)
end
local function Entry(m, u)
  local x, gy, seed = m.x, 4, m.seed
  if u < A_BURROW then -- a bump travels in under the ground from the side, a ridge settling behind it
    local v = u / A_BURROW * 0.55
    local w = eIO(clamp(v / 0.45))
    local bx, ms = lerp(x + 85, x, w), eOut(clamp((v - 0.4) / 0.15))
    for i = 1, 9 do
      local tx = bx + i * 7
      if tx > x + 88 then break end
      D.HalfTop(tx, gy, 4.5, 1.6 * (1 - i / 12), RIDGE, 0.7 * (1 - i / 10), -4)
    end
    D.HalfTop(bx, gy, 7, 3.2 + math.sin(v * 60) * 0.4, D.SOIL, 1, -3)
    D.HalfTop(bx - 1, gy - 1.5, 4, 1.4, D.SOIL_TOP, 1, -2)
    D.Dirt(bx + 4, gy, (v * 0.75) % 0.2, seed + math.floor(v * 8), 2, 0.25)
    if ms > 0 then D.Mound(x, gy, 14 * ms, 4.5 * ms, 0, 1, 0) end
    return
  end
  local v = (u - A_BURROW) / (1 - A_BURROW) -- it pops up out of the ground, flips once, lands back with a thunk
  local air = v < 0.65
  local dy = v < 0.3 and lerp(10, -42, eOut(v / 0.3)) or (v < 0.65 and lerp(-42, 0, eIn((v - 0.3) / 0.35)) or 0)
  if air then
    D.Mound(x, gy, 14, 4.5, 0, 1, 0.9 * (1 - clamp((v - 0.4) / 0.25)))
    if v < 0.12 or (v > 0.3 and dy > -16) then D.Clip(m) else D.Use(D.Over()) end -- (clipped near the ground)
    Shell(m, x, gy - 1 + dy, SHELL, 2 * PI * eIO(clamp(v / 0.65)), 0)
    D.Use(D.Under())
    if v < 0.2 then D.Dirt(x, gy, v * 0.8 * 0.6, seed + 13, 6, 0.5) end
  else
    local land = clamp((v - 0.65) / 0.35)
    ShellPose(m, x, gy, 0, (land > 0 and land < 0.5) and math.sin(PI * land / 0.5) or 0)
    D.Dust(x, gy, land * 0.35 * 0.6 * 2.4, seed + 17, 6, 20)
  end
end

---------------------------------------------------------------------------
-- The pieces: their flights (a stretch at the cork's launch), the hop in the row, a glint
---------------------------------------------------------------------------
local GLINT, SPARK, RING_GOLD = D.RGB(255, 240, 190), D.RGB(255, 250, 225), D.RGB(255, 226, 138)
local function Pieces(m, t)
  D.Use(D.Over())
  for _, p in ipairs(m.paths) do
    local tk = t - p.t0
    if tk >= 0 then
      if p.burst then -- the gem: up, bursts into sparkles that stream to its row and reform there
        local tx, ty = D.Target(m, p)
        if tk < 0.3 then
          local e = eOut(tk / 0.3)
          Gem(p.sx, p.sy - 150 * e, 1.1 + 0.2 * e, tk * 6)
        elseif tk < p.dur then
          local u, ax, ay = (tk - 0.3) / (p.dur - 0.3), p.sx, p.sy - 150
          if u < 0.15 then Star(ax, ay, 22, 0.2, SPARK, 1 - u / 0.15) end
          for k = 0, 13 do
            local uk = clamp((u - k * 0.025) / 0.75)
            if uk > 0 and uk < 1 then
              local ang, sp = k / 14 * 2 * PI, 26 * math.sin(PI * uk)
              Star(lerp(ax, tx, eIO(uk)) + math.cos(ang) * sp, lerp(ay, ty, eIO(uk)) + math.sin(ang) * sp - 40 * math.sin(PI * uk),
                4 + 2 * rnd(k), uk * 6, GEMC, 0.9)
            end
          end
        elseif tk < p.dur + 0.2 then
          local h = (tk - p.dur) / 0.2
          local r = lerp(26, 10, h)
          Stroke(tx, ty, r, r, 2, RING_GOLD, 1 - h, 6, 20)
          Icon(p, tx, ty, 20 * eBack(h), 1, 0)
        end
      elseif tk < p.dur then
        for g = 3, 0, -1 do
          local tg = t - g * 0.035 * p.dur
          if tg - p.t0 >= 0 then
            local px, py, rot, ug = D.FlightPos(m, p, tg)
            local st = (not m.rare and ug < 0.15) and 1 - ug / 0.15 or 0 -- (the cork pop: it leaves stretched tall)
            local size = m.rare and 20 + 8 * math.sin(PI * ug) or 18 + 10 * math.sin(PI * ug) + 4 * ug
            Icon(p, px, py, size, g > 0 and 0.15 * (4 - g) / 4 or 1, rot * (1 - st), 1 - 0.3 * st, 1 + 0.45 * st, g > 0)
          end
        end
      elseif tk < p.dur + 0.2 then
        local h = (tk - p.dur) / 0.2
        local sq, hop = h < 0.2 and 1 - h / 0.2 or 0, 9 * math.sin(PI * clamp((h - 0.1) / 0.9))
        local tx, ty = D.Target(m, p)
        Icon(p, tx, ty - hop, 20, 1, 0, 1 + 0.3 * sq, 1 - 0.3 * sq)
      else
        local dur = m.rare and 0.3 or 0.25
        if tk < p.dur + 0.2 + dur then
          local u = (tk - p.dur - 0.2) / dur
          local tx, ty = D.Target(m, p)
          Star(tx + 12, ty - 10, 6 * math.sin(PI * u), 0.3, GLINT, 1 - u)
        end
      end
    end
  end
  D.Use(D.Under())
end

---------------------------------------------------------------------------
-- The Stone shell (one ore, or the Sky burst): lt after the entrance
---------------------------------------------------------------------------
local RING_W, SKY_GLOW, BURST_GLOW, BURST_STAR = D.RGB(255, 236, 190), D.RGB(255, 210, 140), D.RGB(255, 230, 170), D.RGB(255, 250, 230)
local AMP = { [0] = 0, 0.18, 0.32, 0.48 }
local function Nub(m, lt)
  local x, gy, seed, t = m.x, 4, m.seed, lt - P0
  local hits = 0
  for _, s in ipairs(S) do if lt > s then hits = hits + 1 end end
  local holeA = lt < P0 + 0.8 and 1 or 1 - clamp((lt - P0 - 0.8) / 0.4)
  local rot = 0
  for _, s in ipairs(S) do if lt > s and lt < s + 0.3 then rot = rot + math.sin((lt - s) * 22) * math.exp(-(lt - s) * 6) end end
  rot = rot * AMP[hits]
  local sink = (lt > P0 - 0.1 and lt < P0) and 2.5 * math.sin(PI * (lt - (P0 - 0.1)) / 0.1) or 0
  D.Mound(x, gy, 14, 4.5, 0, holeA, lt >= P0 and 0.9 or 0)
  if lt < P0 then
    local sy2 = gy - 2 + sink + 1 - 1.5 * hits
    D.Clip(m)
    Shell(m, x, sy2, SHELL, rot, math.min(3, hits))
    D.Use(D.Over())
    for k, s in ipairs(S) do local tt = lt - s; if tt > 0 and tt < 0.6 then FlyingFlake(x, sy2, SHELL, k, tt) end end
    D.Use(D.Under())
    D.HalfBottom(x, gy, 9, 2.5, D.SOIL, 1, -2)
  elseif t < 0.3 then
    Stroke(x, gy - 3, lerp(5, 34, eOut(t / 0.3)), lerp(2, 11, eOut(t / 0.3)), 2, RING_W, 1 - t / 0.3, 6)
    D.Dirt(x, gy, t, seed, 9, 0.8)
  end
  D.Use(D.Over())
  for k, s in ipairs(S) do StrikeFx(x + 8, 12, lt - s, k - 1, 0.7, seed) end
  if lt < P0 then D.Use(D.Under()); return end
  if m.several then -- the Sky burst: the stone launches up spinning and bursts like a firework, shards flying
    if t < 0.36 then
      local u = t / 0.36
      local sy = lerp(gy - 6, gy - 150, eOut(u))
      Shell(m, x, sy, SHELL, u * 8, 3)
      Glow(x, sy, 18, SKY_GLOW, 0.3 * u)
    elseif t < 0.66 then
      local u = (t - 0.36) / 0.3
      Glow(x, gy - 150, 70, BURST_GLOW, 0.7 * (1 - u))
      Star(x, gy - 150, 30 * (1 - u) + 6, 0.2, BURST_STAR, 1 - u)
      local r = 8 + 60 * eOut(u)
      Stroke(x, gy - 150, r, r, 2, RING_W, 1 - u, 6)
      for i = 0, 5 do
        local a, r0 = i / 6 * 2 * PI + 0.4, 10 + 50 * eOut(u)
        Flake(i % 3 + 1, x + math.cos(a) * r0, gy - 150 + math.sin(a) * r0 + 40 * u * u, 0.9, u * 6 + i, 1 - u, 2)
      end
    end
  end
  local p0 = m.paths[1] -- (the cork: a sparkle at the top of the first piece's flight)
  local tk = t - p0.t0
  if tk > p0.dur * 0.42 and tk < p0.dur * 0.62 then
    local px, py = D.FlightPos(m, p0, t)
    Star(px + 12, py - 12, 9, 0.3, SPARK, math.sin(PI * (tk / p0.dur - 0.42) / 0.2))
  end
  D.Use(D.Under())
  Pieces(m, t)
end

---------------------------------------------------------------------------
-- The rare: Gaps + Burst, dramatic (lt after the entrance)
---------------------------------------------------------------------------
local TRICKLE, INHALE, FLASH, FLASH_GLOW = D.RGB(150, 140, 128), D.RGB(255, 250, 230), D.RGB(255, 250, 235), D.RGB(255, 245, 220)
local function Rare(m, lt)
  local x, gy, seed, t = m.x, 4, m.seed, lt - R0
  local sy = gy - 7
  if lt > 0.3 and lt < 0.7 then -- dust trickles off the stone as it shakes
    for i = 0, 7 do
      local ph = ((lt - 0.3) * 2.2 + rnd(seed + i)) % 1
      local side = i % 2 == 1 and 1 or -1
      Dot(x + side * (10 + 4 * rnd(i)) + side * 6 * ph, sy - 6 + 20 * ph * ph, 1.2, TRICKLE, 0.8 * (1 - ph), 2)
    end
  end
  local holeA = lt < R0 + 0.8 and 1 or 1 - clamp((lt - R0 - 0.8) / 0.4)
  D.Mound(x, gy, 15, 4.5, 0, holeA, lt >= R0 and 1 or 0)
  local sy2 = gy - 1
  local loose = 0
  for _, s in ipairs(S) do loose = loose + eOut(clamp((lt - s) / 0.15)) end
  loose = loose / 3
  if lt < R0 then -- each strike loosens the flakes; gem-colored light spills out between them; a pulsing held beat
    local light = loose + ((lt > 0.7) and 0.15 * math.sin((lt - 0.7) * 30) or 0)
    for i = 0, 8 do
      local a, len = -PI * (0.1 + 0.8 * i / 8), 18 + 40 * light
      Tex(MEDIA .. "MineRay.tga", x, sy2 - 6, 2 * len, 2 * len, a, GEMC, math.min(1, 0.85 * light), -4, true)
    end
    Glow(x, sy2 - 6, 18 + 14 * light, GEMC, 0.5 * light)
    D.Clip(m)
    Tex(MEDIA .. "MineFill.tga", x, sy2, SPRITE * SHELL, SPRITE * SHELL, 0, GEMC, 0.9 * light, 0)
    local d = 1.6 * loose
    for i = 1, 3 do
      local c = CEN[i]
      Flake(i, x + SHELL * (c[1] * d * 0.12), sy2 + SHELL * (c[2] * d * 0.12 - d * 0.3), SHELL, 0, 1, i)
    end
    D.Use(D.Under())
  else -- the flakes blow outward and the gem rises in the glow
    D.Use(D.Over())
    for i = 1, 3 do FlyingFlake(x, sy2, SHELL * 1.2, i, t * 1.6) end
    local r = eOut(clamp(t / 0.25))
    Glow(x, sy2 - 6 - 30 * r, 30, GEMC, 0.6 * (1 - clamp((t - 0.3) / 0.4)))
    if t < 0.12 then Gem(x, sy2 - 6 - 30 * r, 1.1) end
    D.Use(D.Under())
  end
  D.Use(D.Over())
  for k, s in ipairs(S) do StrikeFx(x + 8, 10, lt - s, k - 1, 0.7, seed) end
  if lt > 0.7 and lt < R0 then -- the inhale: specks of light pulled into the stone, a bright point growing
    local u = (lt - 0.7) / (R0 - 0.7)
    for i = 0, 13 do
      local a = i / 14 * 2 * PI + rnd(i) * 0.4
      local rr = 70 * (1 - eIn(clamp(u * 1.1 - rnd(i + 3) * 0.1)))
      if rr > 2 then Dot(x + math.cos(a) * rr, sy - 6 + math.sin(a) * rr * 0.6, 1.6, GEMC, 0.9 * u, 3) end
    end
    Glow(x, sy - 6, 6 + 10 * u, INHALE, 0.8 * u)
  end
  if t >= 0 then
    if t < 0.3 then
      Stroke(x, gy - 3, lerp(5, 40, eOut(t / 0.3)), lerp(2, 13, eOut(t / 0.3)), 2, RING_W, 1 - t / 0.3, 6)
      D.Use(D.Under()); D.Dirt(x, gy, t, seed, 9, 0.8); D.Use(D.Over())
    end
    if t < 0.25 then
      Star(x, sy - 6, 44 * (1 - t / 0.25) + 6, 0.2, FLASH, 1 - t / 0.25)
      Glow(x, sy - 6, 70, FLASH_GLOW, 0.7 * (1 - t / 0.25))
    end
    D.Use(D.Under())
    for j = 0, 2 do -- three crisp shockwaves across the ground
      local u = (t - j * 0.1) / 0.7
      if u > 0 and u < 1 then
        local rr = 180 * eOut(u)
        Stroke(x, gy, rr, rr * 0.3, 2.6, RING_W, 0.85 * (1 - u), -8, 20)
        Stroke(x, gy, rr * 0.94, rr * 0.28, 1.2, GEMC, 0.5 * (1 - u), -8, 20)
      end
    end
    D.Use(D.Over())
    Chunks(x, gy - 6, t, seed + 90, 10, 1.7)
    local gp = m.gemPath
    local tb = gp and t - gp.t0 - 0.3 or -1
    if tb > 0 and tb < 0.35 then -- a bigger burst at the top
      local u = tb / 0.35
      local rr = lerp(8, 46, eOut(u))
      Stroke(gp.sx, gp.sy - 150, rr, rr, 2.5, GEMC, 1 - u, 6)
      for k = 0, 9 do
        local a = k / 10 * 2 * PI
        Star(gp.sx + math.cos(a) * 40 * eOut(u), gp.sy - 150 + math.sin(a) * 40 * eOut(u), 4, a, GEMC, 1 - u)
      end
    end
    local va = 0.32 * (1 - clamp(t / 0.7)) -- a gem-colored glow at the screen's edges
    if va > 0 then
      local w, h = UIParent:GetWidth(), UIParent:GetHeight()
      Tex(MEDIA .. "Vignette.tga", w / 2, m.y - h / 2, w + 40, h + 40, 0, GEMC, va, -8, true) -- (a margin: the shake)
    end
    D.Use(D.Under())
    Pieces(m, t)
  end
  D.Use(D.Under())
end

---------------------------------------------------------------------------
-- The kind
---------------------------------------------------------------------------
local K = { name = "ore", E = E, HOP = 0.2, clipRect = { -40, 40, -76, 3.5 } } -- (the clip box: x-40..x+40, gy-80..gy-.5)
function K.Pop(m) return m.rare and R0 or P0 end
function K.Hold(m) return 1.25 end -- (the hole fades out by POP + 1.2)
function K.Init(m)
  m.ore = "Copper"
  for _, s in ipairs(m.list) do if CORE_OF[s.key] then m.ore = CORE_OF[s.key]; break end end
  m.oreC = ORE_C[m.ore]
end
function K.Paths(m, chosen, rareP)
  local x, gy = m.x, 4
  local paths = {}
  for i, s in ipairs(chosen) do
    local p
    if rareP then
      if s == rareP then p = { t0 = 0.1, dur = 1.0, sx = x, sy = gy - 6 - 30, burst = true, spin = 0 }; m.gemPath = p
      elseif i == 1 then p = { t0 = 0, dur = 0.72, sx = x - 5, sy = gy - 6, q = { x - 80, gy - 170 }, spin = 3 * PI }
      else p = { t0 = 0.06, dur = 0.78, sx = x + 5, sy = gy - 6, q = { x + 120, gy - 110 }, spin = -3 * PI } end
    elseif #chosen == 1 then p = { t0 = 0, dur = 0.72, sx = x - 4, sy = gy - 6, hgt = 170, spin = 3 * PI }
    else
      local k = i - 1
      p = { t0 = 0.36 + 0.04 * k, dur = 0.7, sx = x + ({ -4, 4, 0 })[i], sy = gy - 150, q = { x + ({ -70, 20, 90 })[i], gy - 200 + 20 * k },
        spin = (k % 2 == 1 and -3 or 3) * PI }
    end
    paths[i] = p
  end
  return paths
end
function K.Draw(m, lt)
  if lt < E then Entry(m, lt / E) elseif m.rare then Rare(m, lt - E) else Nub(m, lt - E) end
end
function K.Shake(m, lt)
  lt = lt - E
  if lt < 0 then return 0 end
  if m.rare then
    if lt > S[1] and lt < 0.7 then return lt < S[2] and 0.7 or (lt < S[3] and 1.5 or 2.6) end
    if lt >= R0 and lt < R0 + 0.4 then return 7 * (1 - (lt - R0) / 0.4) end
    return 0
  end
  local t = lt - P0
  if m.several and t > 0.36 and t < 0.5 then return 2.2 * (1 - (t - 0.36) / 0.14) end
  return 0
end
function K.Sound(m)
  ns:PlayGatherFx(m.rare and "OreRare" or ((m.several and "OreSky" or "OreOne") .. (m.calm and "Calm" or "")))
end

local O = {}
ns.Ore = O
function O.Start(id, x, y, list, calm, test) return D.Start(K, id, x, y, list, calm, test) end
function O.Attach(d, id, x, y, test, calm) D.Attach(K, d, id, x, y, test, calm) end
function O.RareDelay() return E + R0 + 0.25 end
