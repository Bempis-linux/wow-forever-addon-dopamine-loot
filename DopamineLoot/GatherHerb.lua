-- Dopamine Loot: the herb moment (docs/mockups/gathering-p2.html, Herbalism final, rounds 315-366; build
-- notes in docs/gathering.md). The mockup's drawing ported 1:1: every frame redraws the moment from its
-- elapsed time with pooled textures and lines, in the page's own coordinates (y down from the node).
--   Entrance (Push up + Boing): the mound grows and swells, the sprout bursts out on a bendy stem and sways.
--   Pluck: the sprout strains, POP (a hit-stop, a jolt, a ring, a glint, dirt), the herb spins in an arc
--   into its row, squashes, hops, glints. Several herbs: the Root chain (each out of the hole in turn,
--   tied root to root until the roots snap). Rare (1+2 Mix, no roots): two failed yanks while the ground
--   heaves, a held third, POP with shockwaves, the Fountain throw (the rare highest, with a star trail).
--   Calm: the short pluck and its quieter sounds.
-- The moment starts at LOOT_READY from the loot slots (it knows the pieces and the rare up front); the
-- chat lines (Gather.lua) make the rows, and each row counts when its piece lands.
local _, ns = ...
local UIParent = ns.Stage("loot") -- (the whole screen, or a preview box: Core.lua)

local MEDIA = "Interface\\AddOns\\DopamineLoot\\Media\\"
local BORDER = "Interface\\COMMON\\WhiteIconFrame"
local STAR = "Interface\\Cooldown\\star4"
local WHITE = "Interface\\Buttons\\WHITE8X8"
local CIRCLE, GLOW, LEAF = MEDIA .. "Circle.tga", MEDIA .. "Glow.tga", MEDIA .. "Leaf.tga"
local PI = math.pi

local HE, M_BOING = 0.85, 0.45                 -- the entrance, its mound part
local POP, CALM_POP, RARE_POP = 0.62, 0.3, 1.75
local HS, HOP = 0.07, 0.2                      -- the hit-stop (weight on the POP), the hop in the row
local HWANDER = { 0, 2, -3, 4, 0, -1, 2, 5 }   -- the landing notes, semitones (HerbLand<s+3><piece>)

local H = {}
ns.Herb = H

---------------------------------------------------------------------------
-- The page's helpers
---------------------------------------------------------------------------
local function clamp(v) return v < 0 and 0 or (v > 1 and 1 or v) end
local function lerp(a, b, t) return a + (b - a) * t end
local function eOut(t) return 1 - (1 - t) ^ 3 end
local function eIO(t) if t < 0.5 then return 4 * t * t * t end return 1 - (-2 * t + 2) ^ 3 / 2 end
local function eBack(t) return math.max(0, 1 + 2.7 * (t - 1) ^ 3 + 1.7 * (t - 1) ^ 2) end
local function eIn(t) return t * t * t end
local function rnd(i) local s = math.sin(i * 127.1 + 311.7) * 43758.5453; return s - math.floor(s) end
local function R(seed, a, b) return a + rnd(seed) * (b - a) end
local function qpt(sx, sy, qx, qy, tx, ty, e)
  return (1 - e) * (1 - e) * sx + 2 * (1 - e) * e * qx + e * e * tx, (1 - e) * (1 - e) * sy + 2 * (1 - e) * e * qy + e * e * ty
end
local function C(hex) return { tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255, tonumber(hex:sub(5, 6), 16) / 255 } end
local function RGB(r, g, b) return { r / 255, g / 255, b / 255 } end

local SOIL, SOIL_TOP, HOLE, BUMP = C("4a3624"), C("5c442c"), C("1a1209"), C("7a5c3a")
local STEM, LEAF1, LEAF2, BUD, BUD_IN, BUD_PALE = C("5cb83d"), C("6fbf3f"), C("8fd85a"), C("f3efd6"), C("ffd36a"), C("e4ece8")
local G_STEM, G_LEAF1, G_LEAF2, G_BUD, G_BUD_IN = C("9ccf3a"), C("a8c840"), C("d8e060"), C("ffe28a"), C("fff6d0")
local DIRT, CRUMB, ROOT = RGB(96, 70, 44), RGB(110, 84, 56), RGB(214, 190, 140)
local SPRING, CREAM, WARM, GOLD = RGB(230, 255, 200), RGB(255, 250, 220), RGB(255, 240, 190), RGB(255, 226, 138)
local SHOCK1, SHOCK2, SNAP, GOLD_GLOW, SHINE = RGB(255, 236, 190), RGB(255, 180, 90), RGB(255, 245, 210), RGB(255, 220, 120), RGB(255, 230, 190)
local WHITE3, YANKS = { 1, 1, 1 }, { 0.3, 0.66 }

---------------------------------------------------------------------------
-- Drawing: pooled textures and lines, redrawn every frame (y down from the moment's node, as on the page)
---------------------------------------------------------------------------
local stage, driver
local texs, lines = {}, {}
local nT, nL, shownT, shownL = 0, 0, 0, 0
local OX, OY = 0, 0 -- the camera shake

local function Tex(file, x, y, w, h, rot, c, a, layer, sub, add, tc)
  if a <= 0.004 or w <= 0.1 or h <= 0.1 then return end
  nT = nT + 1
  local t = texs[nT]
  if not t then t = stage:CreateTexture(nil, "ARTWORK"); texs[nT] = t end
  if t.file ~= file then t:SetTexture(file); t.file = file end
  if tc then t:SetRotation(0); t:SetTexCoord(tc[1], tc[2], tc[3], tc[4]) -- (cut shapes never turn)
  else t:SetTexCoord(0, 1, 0, 1); t:SetRotation(rot and -rot or 0) end -- (the page turns clockwise: y points down there)
  t:SetDrawLayer(layer or "ARTWORK", sub or 0)
  t:SetBlendMode(add and "ADD" or "BLEND")
  t:SetVertexColor(c[1], c[2], c[3])
  t:SetAlpha(math.min(1, a))
  t:ClearAllPoints()
  t:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x + OX, -y + OY)
  t:SetSize(w, h)
  t:Show()
end

local function Ln(x1, y1, x2, y2, w, c, a, sub)
  if a <= 0.004 then return end
  nL = nL + 1
  local l = lines[nL]
  if not l then l = stage:CreateLine(nil, "ARTWORK"); l:SetTexture(WHITE); lines[nL] = l end
  l:SetDrawLayer("ARTWORK", sub or 1)
  l:SetVertexColor(c[1], c[2], c[3])
  l:SetAlpha(math.min(1, a))
  l:SetThickness(math.max(0.5, w))
  l:ClearAllPoints()
  l:SetStartPoint("BOTTOMLEFT", UIParent, x1 + OX, -y1 + OY)
  l:SetEndPoint("BOTTOMLEFT", UIParent, x2 + OX, -y2 + OY)
  l:Show()
end

-- y in these helpers is the page's y for the current moment: Y0 - (game y). Set per moment.
local Y0 = 0
local function Y(y) return y - Y0 end -- (page y -> the negative game y that Tex/Ln flip back)

local function Ellipse(x, y, rx, ry, c, a, sub, layer)
  Tex(CIRCLE, x, Y(y), 2 * rx, 2 * ry, nil, c, a, layer or "ARTWORK", sub)
end
local function HalfTop(x, y, rx, ry, c, a, sub) -- the upper half of an ellipse centered at (x, y)
  Tex(CIRCLE, x, Y(y - ry / 2), 2 * rx, ry, nil, c, a, "ARTWORK", sub, false, { 0, 1, 0, 0.5 })
end
local function Stroke(x, y, rx, ry, w, c, a, sub, n) -- an ellipse's outline, in straight segments
  if a <= 0.004 or rx <= 0 then return end
  n = n or 24
  local px, py = x + rx, y
  for i = 1, n do
    local ang = i / n * 2 * PI
    local qx, qy = x + math.cos(ang) * rx, y + math.sin(ang) * ry
    Ln(px, Y(py), qx, Y(qy), w, c, a, sub)
    px, py = qx, qy
  end
end
local function Star(x, y, s, rot, c, a)
  if s <= 0 then return end
  Tex(STAR, x, Y(y), 2.4 * s, 2.4 * s, rot, c, a, "OVERLAY", 5, true)
end
local function Glow(x, y, r, c, a) Tex(GLOW, x, Y(y), 2 * r, 2 * r, nil, c, a, "ARTWORK", -7, true) end
local function Leaf(x, y, len, rot, c, a) -- from its base at (x, y), pointing along rot
  if len <= 0 then return end
  Tex(LEAF, x + math.cos(rot) * len / 2, Y(y + math.sin(rot) * len / 2), len, len, rot, c, a or 1, "ARTWORK", 2)
end
local function Dot(x, y, r, c, a, sub) Ellipse(x, y, r, r, c, a, sub or 0) end

-- a piece in flight: the real item icon with its quality border (sx, sy: squash and stretch)
local function Icon(p, x, y, s, a, rot, sx, sy, ghost)
  local w, h = s * (sx or 1), s * (sy or 1)
  Tex(p.icon, x, Y(y), w, h, rot, WHITE3, a, "OVERLAY", ghost and 1 or 2)
  Tex(BORDER, x, Y(y), w, h, rot, p.qc, a, "OVERLAY", ghost and 1 or 3)
end

---------------------------------------------------------------------------
-- Where each piece goes: its row's icon (in the page's y), else the top of the loot column
---------------------------------------------------------------------------
local function Target(m, p)
  local row = ns.GatherApi and ns.GatherApi.RowFor(p.key, p)
  local k = UIParent:GetEffectiveScale()
  if row and row:IsShown() and row.icon:GetCenter() then
    local x, y = row.icon:GetCenter()
    local s = row:GetEffectiveScale() / k
    return x * s - UIParent:GetLeft(), Y0 - y * s + UIParent:GetBottom()
  end
  local col = ns.LootColumn
  if col and col:GetLeft() then
    local s = col:GetEffectiveScale() / k
    return (col:GetLeft() + 15) * s - UIParent:GetLeft(), Y0 - (col:GetTop() - 60) * s + UIParent:GetBottom()
  end
  return m.x + 300, -200
end

local function FlightPos(m, p, t)
  local tx, ty = Target(m, p)
  local u = clamp((t - p.t0) / p.dur)
  if u > 0 then p.flying = true end -- (in the air: a moving loot window holds it)
  local sy = p.held and p.sy - 34 * eOut(math.min(1, p.held / 0.4)) or p.sy -- (held while the loot window moved)
  if p.q then
    local e = 1 - (1 - u) ^ 1.6
    local px, py = qpt(p.sx, sy, p.q[1], p.q[2], tx, ty, e)
    return px, py, p.spin * eOut(u), u
  end
  return lerp(p.sx, tx, u), lerp(sy, ty, u) - p.hgt * 4 * u * (1 - u), p.spin * eOut(u), u
end

-- dirt thrown out and bouncing once (the pluck's own: spread 120, up 90-230, fading at .9; dirt(): 130, 100-250, at 1)
local function Dirt(x, gy, t, seed, n, big, pluck)
  local sp, v0, v1, s1, fade = 130, 100, 250, 3.8, 1
  if pluck then sp, v0, v1, s1, fade = 120, 90, 230, 3.6, 0.9 end
  local a = 1 - clamp((t - fade) / 0.3)
  if a <= 0 or t < 0 then return end
  for i = 0, n - 1 do
    local vx, vy, g = R(seed + i + 20, -sp, sp) * big, R(seed + i + 30, v0, v1) * big, 600
    local t1, s = 2 * vy / g, R(seed + i + 40, 1.8, s1)
    local px = x + vx * math.min(t, t1 + 0.1)
    local up
    if t < t1 then up = vy * t - g * t * t / 2 else local v2, tt = vy * 0.3, t - t1; up = math.max(0, v2 * tt - g * tt * tt / 2) end
    Dot(px, gy + R(seed + i + 50, -3, 4) - up, s, DIRT, a)
  end
end

local function Mound(x, gy, rx, ry, dome, a, hole)
  if a <= 0 then return end
  Ellipse(x, gy, rx, ry, SOIL, a, -6)
  HalfTop(x, gy - 1.5, rx * 0.72, ry * 0.58 + dome, SOIL_TOP, a, -5)
  if hole > 0 then Ellipse(x, gy - 1, 10 * hole, 3.6 * hole, HOLE, a, -3) end
end

local function Buds(px, py, up, several, gold, rot, sx, sy)
  local bs = several and { { -4, 0, BUD }, { 4, -1, BUD }, { 0, -5, BUD_PALE } } or { { 0, -2, BUD } }
  local ca, sa = math.cos(rot or 0), math.sin(rot or 0)
  for i, b in ipairs(bs) do
    local g = gold and i == #bs
    local dx, dy = b[1] * up * (sx or 1), (b[2] * up - 1) * (sy or 1)
    local bx, by = px + dx * ca - dy * sa, py + dx * sa + dy * ca
    local r = (g and 4.2 or 3.4) * up
    Ellipse(bx, by, r * (sx or 1), r * (sy or 1), g and G_BUD or (gold and BUD or b[3]), 1, 3)
    Dot(bx, by, (gold and 1.4 or 1.3) * up, g and G_BUD_IN or BUD_IN, 1, 4)
  end
end

local function Sprout(x, by, h, shake, wig, up, gold, buds) -- the page's sprout()
  local px, py = x + shake, by - h
  if gold then Glow(px, py - 2, 18 * up, GOLD_GLOW, 0.45 * up) end
  Ln(x, Y(by), px, Y(py), 2.6, gold and G_STEM or STEM, 1, 1)
  Leaf(px, py, 12 * up, -2.6 + wig - shake * 0.05, gold and G_LEAF1 or LEAF1)
  Leaf(px, py, 12 * up, -0.55 + wig - shake * 0.05, gold and G_LEAF2 or LEAF2)
  Buds(px, py, up, buds > 1, gold)
  return px, py
end

-- the stem as a curve (its middle trailing the tip), the head tilting with it, squash and stretch on it
local function BendySprout(x, by, h, top, mid, flop, up, fold, buds, hsq, thin)
  local tx, ty, cx, cy = x + top, by - h, x + mid, by - h * 0.55
  local ang = math.atan2(ty - cy, tx - cx) + PI / 2
  local px, py = x, by
  for i = 1, 5 do
    local e = i / 5
    local qx, qy = qpt(x, by, cx, cy, tx, ty, e)
    Ln(px, Y(py), qx, Y(qy), 2.6 / thin, STEM, 1, 1)
    px, py = qx, qy
  end
  local r = ang * 0.8
  Leaf(tx, ty, 12 * up, r - 2.6 + fold - flop * 0.1, LEAF1)
  Leaf(tx, ty, 12 * up, r - 0.55 - fold * 0.6 - flop * 0.1, LEAF2)
  Buds(tx, ty, up, buds > 1, false, r, 1 + 0.25 * hsq, 1 - 0.25 * hsq)
end

---------------------------------------------------------------------------
-- The entrance: Push up + Boing (u: 0..1 over HE)
---------------------------------------------------------------------------
local function Entry(m, u)
  local x, gy = m.x, 4
  local several = m.multi == "chain"
  if u < M_BOING then -- the mound grows from a point, swells into a dome and trembles harder as it nears bursting
    local ms, bu = eOut(clamp(u / 0.2)), eIn(clamp((u - 0.16) / (M_BOING - 0.16)))
    local jx, K = math.sin(u * 140) * 0.9 * bu, 1 + 0.5 * bu
    if ms > 0 then
      Ellipse(x + jx, gy, 18 * ms, 6 * ms * K, SOIL, 1, -6)
      HalfTop(x + jx, gy - 1.5 * K, 13 * ms, 3.5 * ms * K, SOIL_TOP, 1, -5)
    end
    if bu > 0 then
      HalfTop(x + jx, gy - 1.5 * K, 4 + 6 * bu, (1 + 7 * bu) * K, BUMP, 1, -4)
      Ellipse(x - 2 * bu + jx, gy + (-1.5 - 5 * bu) * K, 2.5 * bu, 1.6 * bu * K, SHINE, 0.18, -3)
    end
    if u > 0.2 then -- crumbs rolling down its sides
      for i = 0, 4 do
        local ph = ((u - 0.2) * HE * 2.2 + rnd(i + 30)) % 1
        local a = (i % 2 == 1 and 1 or -1) * (0.5 + 0.4 * rnd(i + 31))
        Dot(x + (a > 0 and 1 or -1) * (4 + 14 * ph), gy - 4 - 2 * bu + 7 * ph * ph, 1.2, CRUMB, 0.9 * (1 - ph), 0)
      end
    end
    return
  end
  -- a Pikmin pop with a bendy stem: up fast, then a loose whip of a sway
  local v, D = (u - M_BOING) / (1 - M_BOING), (1 - M_BOING) * HE
  local s = math.max(0, (v - 0.14) * D)
  local hf
  if v < 0.14 then hf = 1.35 * eOut(v / 0.14)
  elseif v < 0.28 then hf = lerp(1.35, 0.82, eIO((v - 0.14) / 0.14))
  elseif v < 0.44 then hf = lerp(0.82, 1.07, eIO((v - 0.28) / 0.16))
  else hf = lerp(1.07, 1, clamp((v - 0.44) / 0.2)) end
  local function SW(d) local q = math.max(0, s - d); return 11 * math.exp(-5 * q) * math.sin(20 * q) end
  local top, mid, flop, open = SW(0), SW(0.05) * 0.55, SW(0.08), clamp((v - 0.12) / 0.14)
  local sq = (v > 0.14 and v < 0.28) and math.sin(PI * (v - 0.14) / 0.14) or 0
  Ellipse(x, gy, 18 * (1 + 0.12 * sq), 6 * (1 - 0.18 * sq), SOIL, 1, -6) -- the mound gives as the stem squashes
  HalfTop(x, gy - 1.5 * (1 - 0.18 * sq), 13 * (1 + 0.12 * sq), 3.5 * (1 - 0.18 * sq), SOIL_TOP, 1, -5)
  BendySprout(x, gy - 2, 18 * hf, top, mid, flop, 0.35 + 0.65 * open, (1 - open) * 0.9, several and 3 or 1,
    v < 0.14 and -(1 - v / 0.14) or sq, v < 0.14 and 1.5 or 1)
  local tt = v * (1 - M_BOING) * HE
  if tt <= 0.25 then -- dirt crumbs thrown out at the launch
    for i = 0, 5 do
      local a = -PI / 2 + (i - 2.5) * 0.45
      Dot(x + math.cos(a) * 70 * tt, gy - 4 + math.sin(a) * 90 * tt + 300 * tt * tt, 1.4, CRUMB, 1 - tt / 0.25, 0)
    end
  end
end

---------------------------------------------------------------------------
-- The pluck (one herb, or the Root chain): lt after the entrance
---------------------------------------------------------------------------
local function Pieces(m, t, big)
  for k, p in ipairs(m.paths) do
    local tk = t - p.t0
    if tk >= 0 then
      if tk < p.dur then
        if p.rare then -- a trail of gold stars
          for g = 1, 6 do
            local tg = t - g * 0.03
            if tg - p.t0 >= 0 then
              local gx, gy2 = FlightPos(m, p, tg)
              Star(gx + R(m.seed + g, -4, 4), gy2 + R(m.seed + g + 7, -4, 4), 4 * (1 - g / 7) + 1, g, GOLD, 0.6 * (1 - g / 7))
            end
          end
        end
        for g = 3, 0, -1 do -- a short trail of ghosts, then the piece
          local tg = t - g * 0.035 * p.dur
          if tg - p.t0 >= 0 then
            local px, py, rot, ug = FlightPos(m, p, tg)
            local st = (m.weight and ug < 0.15) and 1 - ug / 0.15 or 0 -- (weight: it leaves the ground stretched tall)
            Icon(p, px, py, (p.rare and 26 or 22) + 10 * math.sin(PI * ug), g > 0 and 0.15 * (4 - g) / 4 or 1,
              rot * (1 - st), 1 - 0.25 * st, 1 + 0.35 * st, g > 0)
          end
        end
      elseif tk < p.dur + HOP then -- a squash and a hop in its row
        local h = (tk - p.dur) / HOP
        local sq, hop = h < 0.2 and 1 - h / 0.2 or 0, 10 * math.sin(PI * clamp((h - 0.1) / 0.9))
        local tx, ty = Target(m, p)
        Icon(p, tx, ty - hop, 20, 1, 0, 1 + 0.3 * sq, 1 - 0.3 * sq)
        if p.rare then Stroke(tx, ty, lerp(10, 30, eOut(h)), lerp(10, 30, eOut(h)), 2, GOLD, 1 - h, 6, 20) end
      elseif tk < p.dur + HOP + (m.rare and 0.3 or 0.25) then -- a glint
        local u = (tk - p.dur - HOP) / (m.rare and 0.3 or 0.25)
        local tx, ty = Target(m, p)
        Star(tx + 12, ty - 10, (p.rare and 10 or 6) * math.sin(PI * u), 0.3, WARM, 1 - u)
      end
    end
  end
end

local function Pluck(m, ltRaw)
  local x, gy, seed = m.x, 4, m.seed
  local several = m.multi == "chain"
  local P0, hs = m.pop, HS
  local lt = ltRaw < P0 and ltRaw or (ltRaw < P0 + hs and P0 or ltRaw - hs) -- (the freeze holds the POP's first frame)
  local s0 = math.max(0.1, P0 - 0.34)
  local strain = clamp((lt - s0) / (P0 - s0))
  local bulge = lt < P0 and (several and 5.5 or 4) * strain * strain or 0
  local holeA = lt < 1.7 and 1 or 1 - clamp((lt - 1.7) / 0.4)
  if holeA > 0 then
    Ellipse(x, gy - bulge / 2, 18 + bulge, 6 + bulge, SOIL, holeA, -6)
    HalfTop(x, gy - 1.5 - bulge / 2, 13 + bulge * 0.6, 3.5 + bulge * 0.7, SOIL_TOP, holeA, -5)
    if lt >= P0 then Ellipse(x, gy - 1, several and 10 or 8, several and 3.6 or 3, HOLE, holeA, -3) end
  end
  if lt < P0 then -- the sprout (more buds when the node holds more): wiggles, strains
    local stretch = 1 + 0.9 * strain * strain
    local shake = math.sin(lt * 70) * 2.2 * strain
    local wig = lt < 0.3 and math.sin(lt * 28) * 0.35 * (1 - lt / 0.3) or 0
    local by = gy - 2 - bulge
    local px, py = x + shake, by - 18 * stretch
    Ln(x, Y(by), px, Y(py), 2.6 / math.sqrt(stretch), STEM, 1, 1)
    Leaf(px, py, 12, -2.6 + wig - shake * 0.05, LEAF1)
    Leaf(px, py, 12, -0.55 + wig - shake * 0.05, LEAF2)
    Buds(px, py, 1, several, false)
    return
  end
  local t = lt - P0
  if t < 0.3 then
    local e = eOut(t / 0.3)
    Stroke(x, gy - 4, lerp(6, 42, e), lerp(3, 15, e), 3 * (1 - t / 0.3) + 0.5, SPRING, 1 - t / 0.3, 6)
  end
  if t < 0.18 then Star(x, gy - 14, 18 * (1 - t / 0.18) + 4, 0.2, CREAM, 1 - t / 0.18) end
  Dirt(x, gy, t, seed, 12, 1, true)
  local P = m.paths
  if several then -- the pieces after the first pop out of the hole in turn, tied root to root until they snap
    for k = 2, #P do
      local tk = t - P[k].t0
      if tk >= 0 and tk < 0.2 then
        Stroke(x, gy - 4, lerp(5, 24, eOut(tk / 0.2)), lerp(2, 9, eOut(tk / 0.2)), 2, SPRING, 1 - tk / 0.2, 6)
      end
    end
    for k = 2, #P do
      local snap = 0.36 + 0.07 * (k - 1)
      local a0x, a0y = FlightPos(m, P[k - 1], t)
      local tk = t - P[k].t0
      local a1x, a1y
      if tk >= 0 then a1x, a1y = FlightPos(m, P[k], t) else a1x, a1y = x, gy - 2 end
      if t < snap then
        Ln(a0x, Y(a0y + 10), a1x, Y(a1y - (tk >= 0 and 10 or 0)), 1.4, ROOT, 0.95, 5)
      else
        local kk = 1 - clamp((t - snap) / 0.15)
        if kk > 0 then
          Ln(a0x, Y(a0y + 10), a0x - 6 * kk, Y(a0y + 10 + 8 * kk), 1.4, ROOT, 0.95, 5)
          Ln(a1x, Y(a1y - 10), a1x + 4 * kk, Y(a1y - 10 - 8 * kk), 1.4, ROOT, 0.95, 5)
        end
        if t - snap < 0.15 then Star((a0x + a1x) / 2, (a0y + a1y) / 2, 6, 0.4, SNAP, 1 - (t - snap) / 0.15) end
      end
    end
  end
  Pieces(m, t)
end

---------------------------------------------------------------------------
-- The rare: 1+2 Mix, no roots (lt after the entrance)
---------------------------------------------------------------------------
local function Rare(m, lt)
  local x, gy, seed, PT = m.x, 4, m.seed, RARE_POP
  local t = lt - PT
  local function yank(t0, dur, amp)
    local u = (lt - t0) / dur
    if u <= 0 or u >= 1 then return 0 end
    if u < 0.5 then return amp * eOut(u / 0.5) end
    local v = (u - 0.5) / 0.5
    return lerp(amp, -7, eOut(math.min(1, v * 1.6))) + 7 * eOut(math.max(0, (v - 0.6) / 0.4))
  end
  local third = lt >= 1 and 24 * eOut(clamp((lt - 1) / 0.3)) or 0
  local ext = lt < 1 and yank(0.3, 0.32, 11) + yank(0.66, 0.32, 17) or third
  local shake = (lt > 1 and lt < 1.45) and math.sin(lt * 80) * 3.2 * clamp((lt - 1) / 0.3) or 0
  local hv = 0.4 * eBack(clamp((lt - 0.3) / 0.2)) + 0.3 * eBack(clamp((lt - 0.66) / 0.2)) + 0.3 * eOut(clamp((lt - 1) / 0.3))
  local rx, ry, dome = 18 + 22 * hv, 6 + 6 * hv, 9 * hv
  local holeA = lt < PT and 1 or 1 - clamp((t - 0.9) / 0.4)
  for i, d in ipairs(YANKS) do -- each failed yank kicks up a little dirt
    if lt > d and lt - d < 0.35 then Dirt(x, gy, lt - d, seed + 90 + (i - 1) * 17, 4, 0.4) end
  end
  Mound(x, gy, rx, ry, lt < PT and dome + ext * 0.1 or dome * (1 - clamp(t / 0.15)), holeA, lt >= PT and 1.3 or 0)
  if lt < PT then
    local px, py = Sprout(x, gy - 2 - dome - ext * 0.1, 18 + math.max(0, ext), shake,
      lt < 0.3 and math.sin(lt * 28) * 0.35 * (1 - lt / 0.3) or 0, 1, true, 3)
    if lt > 1.55 then Star(px, py - 3, 9, 0.3, CREAM, math.sin(PI * clamp((lt - 1.55) / 0.16))) end
    return
  end
  for j = 0, 2 do -- crisp shockwaves rolling across the ground
    local u = (t - j * 0.1) / 0.7
    if u > 0 and u < 1 then
      local r = 170 * eOut(u)
      Stroke(x, gy, r, r * 0.3, 2.6, SHOCK1, 0.85 * (1 - u), -8, 20)
      Stroke(x, gy, r * 0.94, r * 0.28, 1.2, SHOCK2, 0.5 * (1 - u), -8, 20)
    end
  end
  -- the payoff: a big POP and the Fountain's throw
  local py0 = gy - 14
  if t < 0.35 then
    local e = eOut(t / 0.35)
    Stroke(x, gy - 4, lerp(8, 60, e), lerp(3, 20, e), 3.5 * (1 - t / 0.35) + 0.5, WARM, 1 - t / 0.35, 6)
  end
  if t < 0.2 then
    Star(x, py0, 26 * (1 - t / 0.2) + 5, 0.2, CREAM, 1 - t / 0.2)
    Glow(x, py0, 40, WARM, 0.5 * (1 - t / 0.2))
  end
  Dirt(x, gy, t, seed, 18, 1.3)
  Pieces(m, t)
end

---------------------------------------------------------------------------
-- Moments: start, update, the pieces landing (each counts into its row)
---------------------------------------------------------------------------
local moments, byId = {}, {}
local gatherN = 0

local function Sound(name) ns:PlayGatherFx(name) end

local function Shake(m, lt) -- the camera shake's strength from this moment (lt after the entrance)
  if lt < 0 then return 0 end
  if m.rare then
    local a = 0
    if lt > 0.3 and lt < 0.66 then a = 1 elseif lt >= 0.66 and lt < 1 then a = 2 elseif lt >= 1 and lt < 1.45 then a = 3.2 end
    if lt >= RARE_POP and lt < RARE_POP + 0.35 then a = a + 6 * (1 - (lt - RARE_POP) / 0.35) end
    return a
  end
  if lt >= m.pop and lt < m.pop + HS + 0.1 then return 1.2 end -- weight: a jolt through the freeze
  return 0
end

-- A piece landed: its row counts (the last piece of an item brings the rest of its count)
local function Credit(m, key, last)
  local it = m.items[key]
  if not it then m.owed[key] = (m.owed[key] or 0) + 1; return end
  local left = it.n - it.counted
  local add = last and left or math.min(1, left)
  if add > 0 then
    it.counted = it.counted + add
    ns.GatherApi.CountIn(it.d, add, it.test, "herb")
  end
end

local function Land(m, i)
  local p = m.paths[i]
  m.landed[p.key] = (m.landed[p.key] or 0) + 1
  Credit(m, p.key, m.landed[p.key] >= m.perKey[p.key])
  if not m.quiet then
    local s = HWANDER[(m.n + (i - 1) * 3) % 8 + 1]
    Sound(("HerbLand%d%d"):format(s + 3, math.min(2, i - 1)))
    if p.rare then Sound("HerbLandRare") end
  end
end

local function Finish(m)
  m.finished = true
  for key, it in pairs(m.items) do
    if it.n > it.counted then local add = it.n - it.counted; it.counted = it.n; ns.GatherApi.CountIn(it.d, add, it.test, "herb") end
  end
end

-- the loot window is moving (it opens, minimizes): pieces not yet in wait where they are, raised 34 (FlightPos)
local lastUp
local function Hold(m, dt)
  local any = false
  for k = m.done + 1, #m.arrive do
    local p = m.paths[k]
    if p.flying then p.t0 = p.t0 + dt; p.held = (p.held or 0) + dt; m.arrive[k] = m.arrive[k] + dt; any = true end
  end
  if not any then return end
  for k = m.done + 2, #m.arrive do -- (pieces land in order: one not yet launched lands after the held ones)
    if m.arrive[k] < m.arrive[k - 1] then m.arrive[k] = m.arrive[k - 1] end
  end
  m.endT = m.endT + dt
end
local function Update()
  local now = GetTime()
  local dt = lastUp and now - lastUp or 0
  lastUp = now
  if dt > 0 and ns.GatherApi and ns.GatherApi.Held and ns.GatherApi.Held() then for _, m in ipairs(moments) do Hold(m, dt) end end
  local a = 0
  for _, m in ipairs(moments) do a = a + Shake(m, now - m.t0 - HE) end
  OX, OY = 0, 0
  if a > 0 then OX, OY = math.sin(now * 83) * a, -math.cos(now * 71) * a * 0.6 end
  nT, nL = 0, 0
  for i = #moments, 1, -1 do
    local m = moments[i]
    local lt = now - m.t0
    Y0 = m.y -- (the node: page y 0 is this game y)
    -- the Root chain: each piece after the first pops out of the hole with its own pop, so the pops match the
    -- herbs (GitHub #6: the chain sound had two pops baked in); the sound's own timing, before the hit-stop
    while m.popped < #m.paths and lt - HE >= m.pop + m.paths[m.popped + 1].t0 do
      m.popped = m.popped + 1
      Sound(("HerbPop%d%s"):format(math.min(3, m.popped - 2), m.calm and "Calm" or ""))
    end
    while m.done < #m.arrive and lt >= m.arrive[m.done + 1] do m.done = m.done + 1; Land(m, m.done) end
    if lt >= m.endT then Finish(m); table.remove(moments, i) -- (not drawn: the hide pass below clears it)
    elseif lt < HE then Entry(m, lt / HE) elseif m.rare then Rare(m, lt - HE) else Pluck(m, lt - HE) end
  end
  for j = nT + 1, shownT do texs[j]:Hide() end
  for j = nL + 1, shownL do lines[j]:Hide() end
  shownT, shownL = nT, nL
  if #moments == 0 then driver:Hide(); lastUp = nil end
end

local function Create()
  stage = CreateFrame("Frame", nil, UIParent)
  stage:SetAllPoints(UIParent)
  ns.Layer(UIParent, stage, "FULLSCREEN_DIALOG") -- (above the settings window for tests, as the other bursts)
  stage:SetFrameLevel(99)
  driver = CreateFrame("Frame", nil, UIParent)
  driver:Hide()
  driver:SetScript("OnUpdate", Update)
end

-- A preview ended: its gathers go without counting
function H.StopTests()
  for i = #moments, 1, -1 do
    local m = moments[i]
    if m.test then
      m.finished = true
      table.remove(moments, i)
    end
  end
  if driver then Update() end
end

-- Starts a herb moment at (x, y) (screen, UIParent units). list: the loot, { key, icon, quality, count }
-- each; calm: the short pluck with its quieter sounds. Returns false when there's nothing to show.
function H.Start(id, x, y, list, calm, test)
  if not stage then Create() end
  local now = GetTime()
  for k, m in pairs(byId) do if now - m.t0 > 30 then byId[k] = nil end end
  local normals, rareP = {}, nil
  for _, s in ipairs(list) do
    if (s.quality or 1) >= 2 then rareP = rareP or s
    else for _ = 1, math.max(1, s.count or 1) do normals[#normals + 1] = s end end
  end
  local rare = rareP ~= nil
  local chosen = {}
  -- one piece per herb, however many (GitHub #6: was up to 3); a rare node keeps its 2 + the rare layout
  for i = 1, rare and math.min(#normals, 2) or #normals do chosen[#chosen + 1] = normals[i] end
  if rare then chosen[#chosen + 1] = rareP end
  if #chosen == 0 then return false end
  gatherN = gatherN + 1
  local m = {
    id = id, x = x, y = y, t0 = now, seed = math.floor(now * 1000) % 100000, n = gatherN,
    rare = rare, multi = (not rare and #chosen >= 2) and "chain" or "one", calm = calm and not rare, quiet = calm and not rare,
    weight = not rare, items = {}, owed = {}, landed = {}, perKey = {}, done = 0, test = test,
    popped = rare and math.huge or 1, -- (the first piece's pop is in HerbOne; Update pops the rest)
  }
  m.pop = rare and RARE_POP or (m.calm and CALM_POP or POP)
  local sx, sy = x, -10
  local paths = {}
  for k, s in ipairs(chosen) do
    local p
    if rare then
      if s == rareP then p = { t0 = 0.02, dur = 1.0, q = { sx + 10, sy - 300 }, spin = 6 * PI, rare = true }
      elseif k == 1 then p = { t0 = 0, dur = 0.7, q = { sx - 110, sy - 170 }, spin = -4 * PI }
      else p = { t0 = 0.04, dur = 0.8, q = { sx + 150, sy - 90 }, spin = 4 * PI } end
    elseif m.multi == "one" then p = { t0 = 0, dur = 0.75, hgt = 130, spin = 4 * PI }
    else p = { t0 = (k - 1) * (m.calm and 0.08 or 0.13), dur = 0.75, hgt = math.max(40, 130 - 12 * (k - 1)), spin = 4 * PI } end -- (a long chain keeps arcing up)
    p.sx, p.sy, p.key, p.icon = sx, sy, s.key, s.icon
    local qc = ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[s.quality or 1]
    p.qc = qc and { qc.r, qc.g, qc.b } or { 1, 1, 1 }
    paths[k] = p
    m.perKey[s.key] = (m.perKey[s.key] or 0) + 1
  end
  m.paths = paths
  m.arrive = {}
  local hs = rare and 0 or HS
  for k, p in ipairs(paths) do m.arrive[k] = HE + m.pop + hs + p.t0 + p.dur + HOP end
  table.sort(m.arrive) -- (the page lands them in path order; its times rise the same way)
  -- the end: after the last glint and after the hole has faded (normal: from 1.7 to 2.1 after the freeze;
  -- rare: .9 to 1.3 after its POP)
  m.endT = math.max(m.arrive[#m.arrive] + 0.4, HE + hs + (rare and RARE_POP + 1.35 or 2.15))
  moments[#moments + 1] = m
  byId[id] = m
  Sound(rare and "HerbRare" or ("HerbOne" .. (m.calm and "Calm" or "")))
  driver:Show()
  return true
end

-- A gathered herb's chat line (Gather.lua): its count lands with its piece; anything without a piece
-- (or arriving after the moment) counts when the moment ends, or at once if it has ended
function H.Attach(d, id, x, y, test, calm)
  local m = byId[id]
  if not m then
    if not H.Start(id, x, y, { { key = d.id or d.name, icon = d.icon, quality = d.quality, count = d.count } }, calm, test) then return end
    m = byId[id]
  end
  local key = d.id or d.name
  local it = m.items[key]
  if it then it.n = it.n + (d.count or 1) else it = { d = d, n = d.count or 1, counted = 0, test = test }; m.items[key] = it end
  if m.finished or not m.perKey[key] then
    if m.finished then Credit(m, key, true) end
    return
  end
  local owed = m.owed[key]
  if owed then
    m.owed[key] = nil
    for j = 1, owed do Credit(m, key, j == owed and m.landed[key] >= m.perKey[key]) end
  end
end

-- How long a rare find's popup waits: until just after the rare POP
function H.RareDelay() return HE + RARE_POP + 0.25 end
