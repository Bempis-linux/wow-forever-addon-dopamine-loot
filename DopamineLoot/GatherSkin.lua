-- Dopamine Loot: the skin moment (docs/mockups/gathering-p2.html, Skinning final, rounds 346-354, 367-373; the inventory
-- and the build notes in docs/gathering.md). Drawn with GatherDraw.lua (the page's coordinates, y down from the node;
-- the ground gy = 4).
--   Entrance (Skid in): the leather tarp is tossed in from the right and slides to a stop with a little dust.
--   Normal (Combo cuts): three quick slashes, each with a jolt and a puff of fur tufts, the third longer; the leather
--   pushes up out of the tarp and POPs to its row.
--   Several (Flip): the tarp flips up like a pancake and the pieces fall out of it to their rows.
--   Rare (Omnislash): three bursts of dashing cuts from every angle (3, 5, 8, faster each), each freezing on contact and
--   leaving a glowing scar; the screen dims in a still beat, one bright point waiting high above; then the drop slash:
--   every scar flares, a white flash, shockwaves, the rare hide launched high with a golden trail.
local _, ns = ...
local UIParent = ns.Stage("loot") -- (the whole screen, or a preview box: Core.lua)
local D = ns.GDraw
local MEDIA = D.MEDIA
local clamp, lerp, eOut, rnd, R = D.clamp, D.lerp, D.eOut, D.rnd, D.R
local Tex, Ln, Star, Glow, Stroke, Icon = D.Tex, D.Ln, D.Star, D.Glow, D.Stroke, D.Icon
local PI = math.pi

local E, P0, R0, HOP = 0.28, 0.82, 1.75, 0.2 -- the entrance; the normal POP (after the entrance); the rare POP (from the start)
local GY = 4
local TARP, TARPB = MEDIA .. "SkinTarp.tga", MEDIA .. "SkinTarpBack.tga"
local TW = 25.6                                -- the tarp sprite's width in page units
local SHADOW = { 0, 0, 0 }
local STREAK, TIP, TUFT1, TUFT2 = D.RGB(255, 250, 225), D.RGB(255, 255, 255), D.C("8a6a4a"), D.C("b89a78")
local POPSTAR, POPRING, WARM, SCAR, SCARFLARE = D.RGB(255, 240, 210), D.RGB(255, 230, 190), D.RGB(255, 214, 140), D.RGB(255, 205, 130), D.RGB(255, 240, 200)
local DASHC, PATHC, WHITE, WAIT = D.RGB(255, 250, 225), D.RGB(255, 240, 200), { 1, 1, 1 }, D.RGB(255, 245, 220)
local FLASHG, SHOCK, GOLD, GOLDGLOW, LANDGLINT = D.RGB(255, 240, 200), D.RGB(220, 240, 255), D.RGB(255, 226, 138), D.RGB(255, 214, 110), D.RGB(255, 240, 190)
local POPC = D.RGB(255, 245, 220)

---------------------------------------------------------------------------
-- The tarp, the cuts, the tufts
---------------------------------------------------------------------------
-- the tarp lying on the ground at (x, gy) (seen from above: x1.1, y.55), turned rot; split: the halves pulled apart
-- across the cut (the cut is near level, so the halves are its top and bottom half)
local TOP_HALF, BOT_HALF = { 0, 1, 0, 0.5 }, { 0, 1, 0.5, 1 } -- (the split tarp's texture halves)
local SIDES = { -4, 4 }                                       -- (a dash's two speed lines)
local CUT_KICKS = { { 0.18, 0.8 }, { 0.38, 1.2 }, { 0.62, 1.6 } } -- (the normal cuts' camera kicks: when, how hard)
local function Pelt(x, gy, a, split, jx, rot)
  if a <= 0 then return end
  x = x + (jx or 0)
  D.Ellipse(x, gy + 3, 16, 4, SHADOW, 0.3 * a, -4)
  local w, h = TW * 1.1, TW * 0.55
  if (split or 0) <= 0 then Tex(TARP, x, gy - 1, w, h, rot or 0, WHITE, a, 0); return end
  Tex(TARP, x, gy - 1 - h / 4 - split * 0.5, w, h / 2, nil, WHITE, a, 0, false, TOP_HALF)
  Tex(TARP, x, gy - 1 + h / 4 + split * 0.5, w, h / 2, nil, WHITE, a, 0, false, BOT_HALF)
end
-- a glint streak along a cut, its head running ahead, fading in from its tail; a bright tip while it cuts
local function SlashFX(cx, cy, len, ang, t, dur, life, wid)
  if t < 0 or t > dur + life then return end
  local p = clamp(t / dur)
  local fade = t > dur and 1 - (t - dur) / life or 1
  local dx, dy = math.cos(ang), math.sin(ang)
  local x0, y0 = cx - dx * len / 2, cy - dy * len / 2
  local x1, y1 = x0 + dx * len * p, y0 + dy * len * p
  local s0 = t > dur and clamp((t - dur) / life) or 0
  local xs, ys = x0 + dx * len * s0 * p, y0 + dy * len * s0 * p
  local w = wid * (t > dur and fade or 1)
  for k = 1, 5 do -- (the gradient, in five steps)
    local a0, a1 = (k - 1) / 5, k / 5
    Ln(lerp(xs, x1, a0), lerp(ys, y1, a0), lerp(xs, x1, a1), lerp(ys, y1, a1), w, STREAK, 0.95 * fade * a1, 5)
  end
  if t < dur + 0.05 then Star(x1, y1, 5 + wid, 0.3, TIP, fade) end
end
local function Tufts(x, y, t, seed, n, spd) -- little fur tufts that float down, turning
  if t < 0 or t > 0.9 then return end
  for i = 0, n - 1 do
    local a, v = -PI / 2 + R(seed + i, -1.4, 1.4), R(seed + i + 3, 40, 90) * (spd or 1)
    local px = x + math.cos(a) * v * t + 8 * math.sin(t * 6 + i) * t
    local py = y + math.sin(a) * v * t * (1 - t) + 40 * t * t
    local rot = t * 5 * (i % 2 == 1 and 1 or -1) + i
    local c, s = math.cos(rot) * 2.5, math.sin(rot) * 2.5
    Ln(px - c, py - s, px + c, py + s, 1.8, i % 2 == 1 and TUFT1 or TUFT2, 1 - t / 0.9, 3)
  end
end
local function PopAt(x, y, t)
  if t < 0 or t > 0.2 then return end
  Star(x, y, 14 * (1 - t / 0.2) + 4, 0.3, POPSTAR, 1 - t / 0.2)
  local r = 6 + 40 * t
  Stroke(x, y, r, r, 1.4, POPRING, 0.8 * (1 - t / 0.2), 6, 20)
end
local function ScreenFill(m, c, a, over)
  if a <= 0.004 then return end
  local w, h = UIParent:GetWidth(), UIParent:GetHeight()
  D.Use(over and D.Over() or D.Under())
  Tex(D.WHITE, w / 2, m.y - h / 2, w + 40, h + 40, 0, c, a, over and 7 or -8) -- (a margin: the shake moves it)
end
local function ShockRings(x, y, t)
  for j = 0, 2 do
    local u = (t - j * 0.1) / 0.75
    if u > 0 and u < 1 then local r = 170 * eOut(u); Stroke(x, y, r, r * 0.3, 2.4, SHOCK, 0.85 * (1 - u), -8, 20) end
  end
end

---------------------------------------------------------------------------
-- The entrance: Skid in (u 0..1 over E)
---------------------------------------------------------------------------
local function Entry(m, u)
  local x, gy = m.x, GY
  local air, slide = clamp(u / 0.35), clamp((u - 0.35) / 0.65)
  local px, py, tilt
  if u < 0.35 then px = lerp(x + 70, x + 26, air); py = lerp(gy - 16, gy, air * air) - 10 * math.sin(PI * air) * (1 - air); tilt = -0.4 * (1 - air)
  else px = lerp(x + 26, x, eOut(slide)); py = gy; tilt = 0.08 * (1 - slide) end
  Pelt(px, py, clamp(u / 0.12), 0, 0, tilt)
  if u > 0.35 then D.Dust(px + 14, gy, (u - 0.35) * E * 1.6, m.seed + 90, 5, 14) end
end

---------------------------------------------------------------------------
-- Several: Flip (t after the POP): the tarp flipped up like a pancake
---------------------------------------------------------------------------
local function Flip(m, t)
  if #m.extras == 0 or t < 0 or t >= 0.25 then return end
  local u = t / 0.25
  local ty = lerp(GY - 2, GY - 55, eOut(u))
  local c = math.cos(2 * PI * u)
  local sy = 0.55 * (math.abs(c) < 0.05 and 0.05 or math.abs(c))
  D.Use(D.Over())
  Tex(c < 0 and TARPB or TARP, m.x, ty, TW * 1.1, TW * sy, 0.6 * math.sin(PI * u), WHITE, 1, 0)
  D.Use(D.Under())
end

---------------------------------------------------------------------------
-- The pieces' flights (t after the POP)
---------------------------------------------------------------------------
local function Pieces(m, t)
  D.Use(D.Over())
  for _, p in ipairs(m.paths) do
    local tk = t - p.t0
    if tk >= 0 then
      local tx, ty = D.Target(m, p)
      local hopN = p.extra and 8 or 9
      if tk < p.dur then
        local px, py, rot, u = D.FlightPos(m, p, t)
        if p.extra then
          if tk < 0.12 then Star(p.sx, p.sy, 7, 0.3, POPC, 1 - tk / 0.12) end
          Icon(p, px, py, 18 + 6 * math.sin(PI * u), 1, rot)
        elseif p.rare then -- a golden trail, a glow
          for g = 1, 5 do
            local tg = t - g * 0.03
            if tg - p.t0 >= 0 then local gx, gy2 = D.FlightPos(m, p, tg); Star(gx, gy2, 4 * (1 - g / 6) + 1, g, GOLD, 0.6 * (1 - g / 6)) end
          end
          Glow(px, py, 22, GOLDGLOW, 0.5)
          Icon(p, px, py, 24 + 10 * math.sin(PI * u), 1, rot)
        else
          Icon(p, px, py, 20 + 8 * math.sin(PI * u), 1, rot)
        end
      elseif tk < p.dur + HOP then
        local h = (tk - p.dur) / HOP
        local sq = h < 0.2 and 1 - h / 0.2 or 0
        Icon(p, tx, ty - hopN * math.sin(PI * clamp((h - 0.1) / 0.9)), 20, 1, 0, 1 + 0.3 * sq, 1 - 0.3 * sq)
        if p.rare then local r = lerp(10, 30, eOut(h)); Stroke(tx, ty, r, r, 2, GOLD, 1 - h, 6, 20) end
      elseif not p.extra then
        local dur = p.rare and 0.3 or 0.25
        if tk < p.dur + HOP + dur then
          local u = (tk - p.dur - HOP) / dur
          Star(tx + 12, ty - 10, (p.rare and 10 or 6) * math.sin(PI * u), 0.3, LANDGLINT, 1 - u)
        end
      end
    end
  end
  D.Use(D.Under())
end

---------------------------------------------------------------------------
-- Normal: Combo cuts (lt after the entrance)
---------------------------------------------------------------------------
local CUTS = { { 0.12, 0.4, 36, 0.1 }, { 0.32, -0.5, 36, 0.1 }, { 0.56, 0.12, 64, 0.12 } } -- start, angle, length, duration
local HITS = { 1.2, 1.6, 2.4 }
local function Combo(m, lt)
  local x, gy, seed, t = m.x, GY, m.seed, lt - P0
  D.Use(D.Under())
  if lt < P0 then
    local hit = 0
    for i, s in ipairs(CUTS) do if lt > s[1] and lt < s[1] + 0.1 then hit = hit + (1 - (lt - s[1]) / 0.1) * HITS[i] end end
    Pelt(x, gy, 1, lt > 0.6 and 3 * eOut(clamp((lt - 0.6) / 0.1)) or 0, math.sin(lt * 90) * hit * 0.4)
    if lt > 0.68 then -- the leather pushing up, stretched, before the POP
      local u = (lt - 0.68) / (P0 - 0.68)
      local s = lerp(0.4, 1, eOut(u))
      local st = u < 0.7 and 1 + 0.25 * u or 1.18 - 0.18 * (u - 0.7) / 0.3
      Tex(TARP, x, gy - 4 - 16 * eOut(u), TW * s / st, TW * s * st, 0, WHITE, 1, 2)
    end
  else
    Pelt(x, gy, 1 - clamp(t / 0.25), 3)
  end
  D.Use(D.Over())
  for i, s in ipairs(CUTS) do
    SlashFX(x, gy - 3, s[3], s[2], lt - s[1], s[4] * 0.8, i == 3 and 0.35 or 0.22, i == 3 and 2.8 or 2.2)
    Tufts(x, gy - 5, lt - s[1] - 0.04, seed + (i - 1) * 20, i == 3 and 6 or 4, i == 3 and 1.2 or 1)
  end
  PopAt(x, gy - 20, t)
  D.Use(D.Under())
  if t >= 0 then Flip(m, t); Pieces(m, t) end
end

---------------------------------------------------------------------------
-- Rare: Omnislash (lt from the start: the page's own times)
---------------------------------------------------------------------------
local OMNI = {}
do
  local k = 0
  for bi, b in ipairs({ { 0.3, 3, 0.1 }, { 0.68, 5, 0.07 }, { 1.06, 8, 0.045 } }) do
    for i = 0, b[2] - 1 do -- golden-angle steps: every slash from a new angle
      local a = (k * 2.39996) % PI - PI / 2
      OMNI[#OMNI + 1] = { t = b[1] + i * b[3], a = a, len = 44 + 14 * (bi - 1) + 10 * rnd(k + 5), w = 1.8 + 0.5 * (bi - 1), b = bi - 1 }
      k = k + 1
    end
  end
end
local A2 = 1.33 -- the drop slash, steep from high above
local function Scars(x, gy, lt, flare)
  for _, s in ipairs(OMNI) do
    local dt = lt - s.t
    if dt >= 0 then
      local a
      if flare then a = flare
      elseif dt < 0.15 then a = 1 - dt / 0.15 * 0.5
      elseif lt >= 1.45 and lt < R0 then a = 0.5 + 0.3 * math.sin(lt * 30 + s.a * 4)
      else a = 0.5 end
      local c, sn = math.cos(s.a), math.sin(s.a) * 0.55
      Ln(x - c * 13, gy - 2 - sn * 13, x + c * 13, gy - 2 + sn * 13, flare and 2.2 or 1.2, flare and SCARFLARE or SCAR, a, 4)
    end
  end
end
local IN, HOLD, OUT = 0.03, 0.035, 0.03
local function Dash(x, gy, s, lt) -- a blur dashing through the tarp, frozen a beat on contact
  local dt = lt - s.t
  if dt < -IN or dt > HOLD + OUT + 0.12 then return end
  local c, sn, cy = math.cos(s.a), math.sin(s.a), gy - 2
  local d
  if dt < 0 then d = -60 * (-dt / IN) elseif dt < HOLD then d = 0 else d = 60 * clamp((dt - HOLD) / OUT) end
  local fade = dt > HOLD + OUT and 1 - (dt - HOLD - OUT) / 0.12 or 1
  if dt <= HOLD + OUT then
    local hx, hy = x + c * d, cy + sn * d
    for k = 1, 4 do -- the blur's head
      local a0, a1 = 22 * (1 - (k - 1) / 4), 22 * (1 - k / 4)
      Ln(hx - c * a0, hy - sn * a0, hx - c * a1, hy - sn * a1, s.w + 0.6, DASHC, 0.95 * k / 4, 5)
    end
    for _, o in ipairs(SIDES) do -- two speed lines beside it
      local px, py = -sn * o, c * o
      Ln(hx + px - c * 30, hy + py - sn * 30, hx + px - c * 8, hy + py - sn * 8, 1, DASHC, 0.45, 4)
    end
  end
  local tl = math.min(d, 60) -- the path it cut, fading
  for k = 1, 4 do
    local a0, a1 = (k - 1) / 4, k / 4
    Ln(lerp(x - c * 60, x + c * tl, a0), lerp(cy - sn * 60, cy + sn * tl, a0), lerp(x - c * 60, x + c * tl, a1), lerp(cy - sn * 60, cy + sn * tl, a1),
      1.2, PATHC, 0.5 * fade * a1, 4)
  end
  if dt >= 0 and dt < HOLD then Star(x, cy, 7 + 2 * s.b, s.a, WHITE, 0.95); Glow(x, cy, 18, WHITE, 0.5) end -- the hit-stop
end
local function Rare(m, lt)
  local x, gy, seed, t = m.x, GY, m.seed, lt - R0
  if lt < R0 then
    if lt >= 1.45 then ScreenFill(m, SHADOW, 0.5 * eOut((lt - 1.45) / (R0 - 1.45))) end -- the screen dims in the still beat
    local jolt, ja = 0, nil
    for _, s in ipairs(OMNI) do
      if lt > s.t and lt < s.t + 0.05 then jolt = jolt + (1 - (lt - s.t) / 0.05) * (1 + s.b); ja = ja or s end
    end
    local pull = clamp((lt - 0.3) / 1.15)
    D.Use(D.Under())
    Glow(x, gy - 2, 16 + 10 * pull, WARM, 0.12 + 0.3 * pull)
    Pelt(x, gy, 1, 0, ja and math.cos(ja.a) * jolt * 0.8 or 0)
    D.Use(D.Over())
    Scars(x, gy, lt)
    for _, s in ipairs(OMNI) do Dash(x, gy, s, lt) end
    if lt >= 1.45 then -- one bright point waits high above, where the drop slash starts
      local u = (lt - 1.45) / (R0 - 1.45)
      Star(x - 14, gy - 80, 4 + 3 * u, 0, WHITE, 0.6 + 0.4 * math.sin(lt * 50))
      Glow(x - 14, gy - 80, 14, WAIT, 0.4)
    end
    D.Use(D.Under())
    return
  end
  if t < 0.25 then ScreenFill(m, SHADOW, 0.5 * (1 - t / 0.25)) end -- light snaps back
  D.Use(D.Over())
  if t < 0.18 then Scars(x, gy, lt, 1 - t / 0.18) end -- every scar flares at once
  SlashFX(x, gy - 2, 210, A2, t, 0.05, 0.55, 6.5)
  if t < 0.2 then
    Glow(x, gy - 4, 80, FLASHG, 0.7 * (1 - t / 0.2))
    Star(x, gy - 6, 34 * (1 - t / 0.2) + 6, 0.2, TIP, 1 - t / 0.2)
  end
  D.Use(D.Under())
  ShockRings(x, gy, t)
  D.Dust(x, gy, t, seed, 12, 55)
  if t < m.main.t0 then Pelt(x, gy, 1) end
  Flip(m, t)
  Pieces(m, t)
  if t < 0.1 then ScreenFill(m, WHITE, 0.45 * (1 - t / 0.1), true) end -- a white flash over everything
end

---------------------------------------------------------------------------
-- The kind
---------------------------------------------------------------------------
local K = { name = "skin", E = E, HOP = HOP }
function K.Pop(m) return m.rare and R0 - E or P0 end
function K.Hold(m) return m.rare and 1.0 or 0.5 end -- (the tarp fades by .25, the rare's rings by .95)
function K.Paths(m, chosen, rareP)
  local x, gy = m.x, GY
  local mainI = rareP and #chosen or 1 -- (by position: a stack comes as the same entry several times; the rare is last)
  local several = #chosen > 1
  local paths, extras = {}, {}
  for i in ipairs(chosen) do
    local p
    if i == mainI then
      if rareP then p = { t0 = 0.06, dur = 1.0, sx = x, sy = gy - 12, q = { x - 30, gy - 344 }, spin = 4 * PI } -- launched high
      else p = { t0 = 0, dur = 0.75, sx = x, sy = gy - 22, q = { x + 25, gy - 210 }, spin = 2 * PI } end
      if several then p.t0, p.sx, p.sy, p.q = p.t0 + 0.25, x, gy - 55, { x + 20, gy - 234 } end -- (from the top of the flip)
      m.mainIndex = i
    else
      local j = #extras
      p = { t0 = 0.12 + 0.06 * j, dur = 0.7, sx = x + (j == 0 and -8 or 8), sy = gy - 45, q = { x + (j == 0 and -55 or 60), gy - 150 },
        spin = (j == 0 and 2 or -2) * PI, extra = true, j = j }
      extras[#extras + 1] = p
    end
    paths[i] = p
  end
  m.extras = extras
  return paths
end
function K.Init(m) m.main = m.paths[m.mainIndex] end
function K.Draw(m, lt)
  if lt < E then Entry(m, lt / E) elseif m.rare then Rare(m, lt) else Combo(m, lt - E) end
end
function K.Shake(m, lt)
  local a = 0
  if m.rare then
    if lt > 0.3 and lt < 0.68 then a = 1 elseif lt >= 0.68 and lt < 1.06 then a = 2 elseif lt >= 1.06 and lt < 1.45 then a = 3.2 end
    for _, s in ipairs(OMNI) do if lt > s.t and lt < s.t + 0.05 then a = a + 0.6 + 0.5 * s.b end end -- a jolt on every cut
    if lt >= R0 and lt < R0 + 0.4 then a = a + 6.5 * (1 - (lt - R0) / 0.4) end
    if lt >= R0 and lt < R0 + 0.12 then a = a + 1 end
    return a
  end
  lt = lt - E
  if lt < 0 then return 0 end
  for _, s in ipairs(CUT_KICKS) do
    if lt > s[1] and lt < s[1] + 0.1 then a = a + s[2] * (1 - (lt - s[1]) / 0.1) end
  end
  if lt >= P0 and lt < P0 + 0.12 then a = a + 1 end
  return a
end
function K.Sound(m)
  ns:PlayGatherFx(m.rare and "SkinRare" or (m.calm and "SkinOneCalm" or "SkinOne"))
  if m.calm then return end
  local base = E + K.Pop(m)
  for _, q in ipairs(m.extras) do -- each extra: a small POP as it falls out of the flip
    C_Timer.After(base + q.t0, function() ns:PlayGatherFx("SkinPop" .. (q.j % 2)) end)
  end
end

local S = {}
ns.Skin = S
function S.Start(id, x, y, list, calm, test) return D.Start(K, id, x, y, list, calm, test) end
function S.Attach(d, id, x, y, test, calm) D.Attach(K, d, id, x, y, test, calm) end
function S.RareDelay() return R0 + 0.25 end
