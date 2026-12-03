-- Dopamine Loot skill-up scenes (1.4.0, docs/mockups/skillup-p2.html; docs/skillup.md "Done"): the skill-up bar as a
-- scene of the profession's own, one "kind" per profession (like CraftRing.lua). Skill.lua shows the banner (title,
-- note, the next unlock's icon); a scene draws the bar itself over the plain one (hidden meanwhile) and plays its own
-- sounds. Professions without a scene keep SkillBar.lua's bar.
--   kind = { Start(s), Draw(s, t, dt) }; s: { f0, f1 (the fill before and after, 0..1), n (points in the span),
--   reached (the bar fills: the finale), t = seconds since the banner showed }
-- Times follow Skill.lua: the skill-up lands at .3 s; the mockup's hit (HIT .15 later) at .45 s.
local _, ns = ...

local MEDIA = "Interface\\AddOns\\DopamineLoot\\Media\\"
local WHITE = "Interface\\Buttons\\WHITE8X8"
local GLOW = MEDIA .. "Glow.tga"
local W, H = 260, 12        -- (SkillBar.lua's track)
local HIT_AT = 0.45         -- the blast: the skill-up (.3 s) + the mockup's HIT
local CLOSE_AT = HIT_AT + 0.4 -- reaching the unlock: the finale starts (the mockup's closeAt)
local UX = W + 16           -- the unlock icon's center, from the track's left (Skill.lua: 6 px right, 20 px)

local host, clip, top, unlockTex
local texs, nTex, ctexs, ncTex = {}, 0, {}, 0
local st -- the scene now
local KIND = {}

local function clamp(v) return v < 0 and 0 or (v > 1 and 1 or v) end
local function lerp(a, b, u) return a + (b - a) * u end
local function eOut(u) return 1 - (1 - u) ^ 3 end
local function eBack(u) local c = 1.7; return 1 + (c + 1) * (u - 1) ^ 3 + c * (u - 1) ^ 2 end
local function R(a, b) return a + math.random() * (b - a) end
local function Hash(x) local s = math.sin(x * 12.9898) * 43758.5453; return s - math.floor(s) end
local function Fx() return ns.CraftFx end

-- Pooled textures: Tex on the top layer (unclipped), CTex inside the bar (clipped); x from the track's left, y up
-- from its middle
local function Pool(list, n, parent, file, x, y, w, h, rot, r, g, b, a, add, sub)
  local t = list[n]
  if not t then t = parent:CreateTexture(nil, "ARTWORK"); list[n] = t end
  -- (hundreds a frame for the water and magma: only what changed is set)
  if t._f ~= file then t:SetTexture(file); t._f = file end
  sub = sub or 0
  if t._s ~= sub then t:SetDrawLayer("ARTWORK", sub); t._s = sub end
  if t._tc then t:SetTexCoord(0, 1, 0, 1); t._tc = nil end
  t:ClearAllPoints()
  t:SetPoint("CENTER", host, "LEFT", x, y)
  t:SetSize(math.max(0.1, w), math.max(0.1, h))
  rot = rot or 0
  if t._r ~= rot then t:SetRotation(rot); t._r = rot end
  t:SetVertexColor(r, g, b)
  t:SetAlpha(math.min(1, a))
  local bm = add and "ADD" or "BLEND"
  if t._b ~= bm then t:SetBlendMode(bm); t._b = bm end
  t:Show()
  return t
end
local function Tex(file, x, y, w, h, rot, r, g, b, a, add, sub)
  if a <= 0.004 then return end
  nTex = nTex + 1
  Pool(texs, nTex, top, file, x, y, w, h, rot, r, g, b, a, add, sub)
end
local function CTex(file, x, y, w, h, r, g, b, a, sub)
  if a <= 0.004 then return end
  ncTex = ncTex + 1
  Pool(ctexs, ncTex, clip, file, x, y, w, h, 0, r, g, b, a, false, sub)
end
local lines, nLine = {}, 0
local function Ln(x1, y1, x2, y2, th, r, g, b, a, sub) -- (a line on the top layer: stems, trails)
  if a <= 0.004 then return end
  nLine = nLine + 1
  local l = lines[nLine]
  if not l then l = top:CreateLine(nil, "ARTWORK"); lines[nLine] = l end
  l:SetDrawLayer("ARTWORK", sub or 0)
  l:SetColorTexture(r, g, b, math.min(1, a))
  l:SetThickness(th)
  -- (each end a half pixel longer: the game softens a line's ends, so chained segments showed dark spots at joints)
  local dx, dy = x2 - x1, y2 - y1
  local d = math.sqrt(dx * dx + dy * dy)
  if d > 0 then dx, dy = dx / d * 0.5, dy / d * 0.5; x1, y1, x2, y2 = x1 - dx, y1 - dy, x2 + dx, y2 + dy end
  l:SetStartPoint("LEFT", host, x1, y1)
  l:SetEndPoint("LEFT", host, x2, y2)
  l:Show()
end
-- A smooth stroke along y = fy(x): a chain of small overlapping soft dots (textures are smoothed by the game, its
-- lines aren't: a 2-3 px vine or crest drawn with lines looked speckled)
local DOT = MEDIA .. "Circle.tga"
local function Strand(fy, xa, xb, size, r, g, b, sub)
  if xb <= xa then return end
  local step = size * 0.45
  local x = xa
  while x < xb do
    Tex(DOT, x, fy(x), size, size, 0, r, g, b, 1, false, sub)
    x = x + step
  end
  Tex(DOT, xb, fy(xb), size, size, 0, r, g, b, 1, false, sub)
end
local function Finish()
  for i = nTex + 1, #texs do texs[i]:Hide() end
  for i = ncTex + 1, #ctexs do ctexs[i]:Hide() end
  for i = nLine + 1, #lines do lines[i]:Hide() end
end

-- The screen point of a scene point (for the shared particles, ns.CraftFx)
local function Scr(x, y)
  local l, b = host:GetLeft(), host:GetBottom()
  if not l then return 0, 0 end
  local k = host:GetEffectiveScale() / UIParent:GetEffectiveScale()
  return (l + x) * k, (b + H / 2 + y) * k
end

-- A tumbling square bit (chunks, sparks): canvas-style velocity turned to y up, spinning
local function Bit(x, y, vx, vy, g, size, life, r, gg, b, vr)
  local F = Fx()
  if not F then return end
  local sx, sy = Scr(x, y)
  F.Fx({ file = WHITE, x = sx, y = sy, size = size, life = life, r = r, gg = gg, b = b,
    path = function(u) local t = u * life; return vx * t, vy * t - 0.5 * g * t * t, 1, math.min(1, (1 - u) * 4), -(vr or 0) * t end })
end
local function Puff(x, y, n, size)
  local F = Fx()
  if not F then return end
  for _ = 1, n do
    local sx, sy = Scr(x + R(-4, 4), y + 2)
    F.Dot({ file = GLOW, x = sx, y = sy, vx = R(-10, 10), vy = R(12, 22), size = size, grow = 1.6, life = 0.8, a = 0.5, r = 0.67, gg = 0.59, b = 0.51 })
  end
end

-- Shared by the scenes after Mining: how many skill-ups in a row (8 s apart at most: the sounds step down after two),
-- the payoff when the next unlock is reached (the icon pops and lights, a ring, a white flash over the bar), and
-- the slim track (a 6 px dark rail with a gold hairline and the notches: skillup-p2.html's mode B)
local runs = {}
local function Run(name)
  local r = runs[name] or { n = 0, last = 0 }
  runs[name] = r
  local now = GetTime()
  r.n = now - r.last < 8 and r.n + 1 or 1
  r.last = now
  return r.n
end
local function Hit(s, name, i) -- (the skill-up's sound: variant i, a quieter copy after two in a row)
  ns:PlayGatherFx(name .. i .. (s.run > 2 and "Q" or ""))
end
local function Payoff(s, pay, h)
  if pay < 0 then return end
  if not s.paid then
    s.paid = true
    local F = Fx()
    if F then local sx, sy = Scr(UX, 0); F.Ring(sx, sy, 72, 0.7, 0, 1, 1, 1) end
  end
  local fl = clamp(1 - pay / 0.5)
  if fl > 0 then Tex(WHITE, W / 2, 0, W, h or H, 0, 1, 1, 1, fl * 0.8, true, 3) end
  s.iconSize, s.iconLit = 20 + 6 * eBack(clamp(pay / 0.3)), true
end
local K = W / 230 -- (the mockup's bars are 230 px long)
local SLIM = 6 * K
local function Slim(s)
  Tex(WHITE, W / 2, 0, W + 4 * K, SLIM, 0, 0.03, 0.03, 0.05, 0.82, false, -8)
  local gx, gy = W / 2 + 2 * K, SLIM / 2
  Tex(WHITE, W / 2, gy, W + 4 * K, 1, 0, 1, 0.83, 0.42, 0.55, false, -7)
  Tex(WHITE, W / 2, -gy, W + 4 * K, 1, 0, 1, 0.83, 0.42, 0.55, false, -7)
  Tex(WHITE, W / 2 - gx, 0, 1, SLIM, 0, 1, 0.83, 0.42, 0.55, false, -7)
  Tex(WHITE, W / 2 + gx, 0, 1, SLIM, 0, 1, 0.83, 0.42, 0.55, false, -7)
  local N = math.min(math.max(1, s.n), 15)
  for j = 1, N - 1 do Tex(WHITE, j / N * W, 0, 1, SLIM - 2, 0, 0, 0, 0, 0.35, false, -6) end
end
-- A flying leaf (the shared particles): canvas-style velocity turned to y up, spinning, fading at the end
local function FlyLeaf(x, y, vx, vy, g, size, life, c, vr)
  local F = Fx()
  if not F then return end
  local sx, sy = Scr(x, y)
  F.Fx({ file = MEDIA .. "SkEllipse.tga", x = sx, y = sy, size = size, life = life, r = c[1], gg = c[2], b = c[3],
    path = function(u) local tt = u * life; return vx * tt, vy * tt - 0.5 * g * tt * tt, 1, math.min(1, (1 - u) * 3), -(vr or 0) * tt end })
end

---------------------------------------------------------------------------
-- Mining: "the Blast" (rounds 48-52; MIN48.A + MIX51.A + SET52.A): the mined part of the bar is a dug-out channel,
-- the rock ahead solid. Each skill-up a charge goes off at the front: a flash, a muffled thump, rock chunks blown out
-- in a puff of dust, the bar kicks, the blasted part glows hot and cools. Reaching the next ore: a chain of blasts
-- runs down the bar, every blast throwing ore nuggets that land, bounce and roll into the icon, which the last blast
-- bursts open. Sound: a thump + a pebble patter (stepping down after two in a row); the finale's blasts and clinks
---------------------------------------------------------------------------
local ORECOL = { { 0.78, 0.48, 0.23 }, { 0.85, 0.56, 0.29 }, { 0.72, 0.41, 0.18 }, { 0.88, 0.63, 0.38 } }
local function Jolt(t, a) return (t >= 0 and t < 0.3) and a * math.exp(-t * 14) * math.cos(t * 60) or 0 end
local function Flash(x, t, s) -- (the white-hot flash of a blast)
  if t < 0 or t > 0.15 then return end
  local r = s * (1 + t * 4)
  Tex(GLOW, x, 0, 2.6 * r, 2.6 * r, 0, 1, 0.85, 0.6, 1 - t / 0.15, true, 5)
end
local function Blast(x, big) -- (MIN48's blast: a ring, chunks in every direction, dust)
  local F = Fx()
  -- (bolder than the mockup after the first test, 2026-12-02: the blast was hard to tell from the hot glow)
  if F then
    local sx, sy = Scr(x, 0)
    F.Ring(sx, sy, big and 72 or 50, 0.32, 0, 1, 0.85, 0.63)
    for i = 1, 3 do -- a quick fireball: white-yellow puffs swelling out and gone in a third of a second
      F.Dot({ file = GLOW, x = sx + R(-3, 3), y = sy + R(-2, 4), vx = R(-14, 14), vy = R(8, 26), size = (big and 30 or 22) - i * 3, grow = 2.2, life = 0.34, a = 0.95, add = true,
        r = 1, gg = i == 1 and 0.95 or 0.72, b = i == 1 and 0.75 or 0.32 })
    end
  end
  for q = 1, big and 14 or 11 do -- (chunks50: up 40)
    local an, sp = R(0, math.pi * 2), (big and 130 or 105) * R(0.5, 1.2)
    local c = q % 3 ~= 0 and 0.54 or 0.78
    Bit(x, 0, math.cos(an) * sp, -(math.sin(an) * sp - 45), 380, R(2.4, 4.2), 0.95, c, c * 0.91, c * 0.83, 10)
  end
  Puff(x, 0, 4, 11)
end
local function Nugget(x, y, rot, j)
  local c = ORECOL[j % 4 + 1]
  Tex(WHITE, x, y, 4.6, 3.8, rot, c[1], c[2], c[3], 1, false, 6)
  Tex(WHITE, x - 0.6, y + 0.8, 2, 1, rot, 1, 0.9, 0.7, 0.6, false, 7)
end
local mineRun, mineLast = 0, 0 -- (sounds step down after two in a row)
KIND.Mining = {
  Start = function(s)
    s.blasted, s.boomed = false, {}
    local now = GetTime()
    mineRun = now - mineLast < 8 and mineRun + 1 or 1
    mineLast = now
  end,
  Draw = function(s, t)
    local f = lerp(s.f0, s.f1, eOut(clamp((t - HIT_AT) / 0.45)))
    local tipX = f * W
    local ha = t - HIT_AT
    local done = s.reached and t >= CLOSE_AT
    local ts = t - CLOSE_AT
    -- the bar kicks (the finale: a long rumble)
    local dx, dy = 0, 0
    if done then dy = math.sin(ts * 55) * 1.4 * math.max(0, 1 - ts / 1.2)
    else dx, dy = Jolt(ha, 1.2) * 0.5, Jolt(ha, 2) end
    s.dx, s.dy = dx, -dy
    -- inside the bar: the dug channel behind the tip, the rock ahead, specks in both
    CTex(WHITE, W / 2, 0, W, H, 0.03, 0.03, 0.05, 0.82, -8)
    if tipX > 0.5 then
      CTex(WHITE, tipX / 2, 3, tipX, 6, 0.27, 0.19, 0.12, 1, -7) -- (#2a1e16 -> #5a402a -> #3a2a1c, in two bands)
      CTex(WHITE, tipX / 2, -3, tipX, 6, 0.29, 0.21, 0.14, 1, -7)
      CTex(WHITE, tipX / 2, 0, tipX, 2, 0.35, 0.25, 0.16, 1, -6)
      for k = 0, math.floor(tipX / 6) do
        local x = k * 6 + Hash(k + 2) * 5
        if x < tipX then CTex(WHITE, x, -(2 + Hash(k) * 3), 1.2, 1, 0.78, 0.63, 0.43, 0.35, -5) end
      end
    end
    if tipX < W then
      CTex(WHITE, (tipX + W) / 2, 2, W - tipX, 8, 0.6, 0.56, 0.51, 1, -7) -- (#9a8e82 -> #5a5048)
      CTex(WHITE, (tipX + W) / 2, -4, W - tipX, 4, 0.42, 0.38, 0.34, 1, -7)
      for k = math.floor(tipX / 5), math.floor(W / 5) do
        local x = k * 5 + Hash(k + 9) * 4
        if x > tipX and x < W then CTex(WHITE, x, 4 - Hash(k + 5) * 8, 1.4, 1.2, 0.12, 0.09, 0.08, 0.5, -5) end
      end
    end
    if not done and ha >= 0 and ha < 1.2 then -- the blasted part glows hot, then cools
      local xa = s.f0 * W
      local a = 1 - ha / 1.2
      local seg = 6
      for q = 0, seg - 1 do
        local u0, u1 = q / seg, (q + 1) / seg
        CTex(WHITE, lerp(xa, tipX, (u0 + u1) / 2), 0, (tipX - xa) / seg + 0.5, H, 1, lerp(0.47, 0.67, u1), lerp(0.16, 0.27, u1), 0.8 * a * u1, -4)
      end
    end
    local N = math.min(math.max(1, s.n), 15) -- the notches
    for j = 1, N - 1 do CTex(WHITE, j / N * W, 0, 1, H - 2, 0, 0, 0, 0.35, -3) end
    -- the border
    Tex(WHITE, W / 2, H / 2, W + 2, 1, 0, 1, 0.83, 0.42, 0.55, false, 0)
    Tex(WHITE, W / 2, -H / 2, W + 2, 1, 0, 1, 0.83, 0.42, 0.55, false, 0)
    Tex(WHITE, 0, 0, 1, H, 0, 1, 0.83, 0.42, 0.55, false, 0)
    Tex(WHITE, W, 0, 1, H, 0, 1, 0.83, 0.42, 0.55, false, 0)
    -- the skill-up's blast at the front
    if ha >= 0 and not s.blasted then
      s.blasted = true
      ns:PlayGatherFx("SkMineHit" .. (mineRun % 3 + 1) .. (mineRun > 2 and "Q" or ""))
      Blast(tipX, false)
      for i = 1, 8 do -- (the profession's hit: stone bits and orange flecks)
        local c = i % 3 ~= 0 and { 0.54, 0.49, 0.45 } or { 1, 0.69, 0.44 }
        Bit(tipX, 0, R(-70, 70), R(50, 130), 420, 1.5, 0.6, c[1], c[2], c[3], 9)
      end
    end
    if not done then Flash(tipX, ha, 13) end
    -- the finale: the chain of blasts down the bar, each throwing ore into the icon
    if done then
      if not s.finaled then s.finaled = true; ns:PlayGatherFx("SkMineFinale") end
      for k = 0, 4 do
        local x = k == 4 and UX or lerp(20, W - 10, k / 3)
        local tk = k * 0.12
        Flash(x, ts - tk, k == 4 and 16 or 10)
        if ts >= tk and not s.boomed[k] then s.boomed[k] = true; Blast(x, k == 4) end
        if k < 4 then
          for q = 0, 2 do
            local j = k * 3 + q
            local tt = ts - tk
            if tt >= 0 then
              local xa, xb, d, h = x, math.min(UX - 8, x + 14 + q * 9), 0.36, 20 + q * 6
              local nx, ny
              if tt < d then local u = tt / d; nx, ny = lerp(xa, xb, u), lerp(0, 8.5, u) + math.sin(math.pi * u) * h
              elseif tt < d + 0.16 then local u = (tt - d) / 0.16; nx, ny = lerp(xb, xb + 4, u), 8.5 + math.sin(math.pi * u) * 4
              else
                local w = clamp((tt - d - 0.16) / 0.35)
                if w < 1 then nx, ny = lerp(xb + 4, UX - 3, w * w), 8.5 end
              end
              if nx then Nugget(nx, ny, -tt * 8, j) end
            end
          end
        end
      end
      local pay = ts - 1.2 -- (the payoff: the icon bursts open, lit; a white flash over the bar)
      if pay >= 0 then
        if not s.paid then
          s.paid = true
          local F = Fx()
          if F then local sx, sy = Scr(UX, 0); F.Ring(sx, sy, 72, 0.7, 0, 1, 1, 1) end
        end
        local fl = clamp(1 - pay / 0.5)
        if fl > 0 then Tex(WHITE, W / 2, 0, W, H, 0, 1, 1, 1, fl * 0.8, true, 3) end
        s.iconSize, s.iconLit = 20 + 6 * eBack(clamp(pay / 0.3)), true
      end
    end
  end,
}

---------------------------------------------------------------------------
-- Herbalism: "the Vine" + "Sickle sweep" (VAR29.Herbalism.B on the slim bar, sound SET45.D): a green stem grows
-- along the bar with a wave, leaves unfurling behind a pink bud at the tip. Reaching the next herb: a gold sickle
-- slash sweeps the bar from start to end; every leaf it passes shears off and scatters up, leaving the cut stem and
-- stubs, and the herb's icon lights as the slash reaches it. Sound: a thumb-piano note + a soft fifth (climbing,
-- stepping down after two in a row); the finale a quick run up and a chord with a soft echo
---------------------------------------------------------------------------
local HL = { { 0.35, 0.78, 0.23 }, { 0.49, 0.88, 0.29 } } -- (#5ac83a, #7ee04a)
KIND.Herbalism = {
  payAt = CLOSE_AT + 0.55,
  Start = function(s)
    s.run = Run("herb")
    s.leafGone = {}
  end,
  Draw = function(s, t)
    local f = lerp(s.f0, s.f1, eOut(clamp((t - HIT_AT) / 0.45)))
    local len = f * W
    local ha = t - HIT_AT
    local done = s.reached and t >= CLOSE_AT
    local ts = t - CLOSE_AT
    local sx = done and lerp(-10 * K, W + 12 * K, clamp(ts / 0.45)) or -1e9 -- (the slash)
    local function wy(x) return math.sin(x / K * 0.22 - t * 1.5) * 1.6 * K end
    Slim(s)
    Ln(0, 0, W, 0, 2 * K, 1, 1, 1, 0.1, -5) -- (the faint rail line)
    -- the stem: cut and dark left of the slash
    local cut = math.max(0, math.min(sx, len))
    Strand(wy, 0, cut, 2.2 * K, 0.18, 0.48, 0.16, 0)
    Strand(wy, cut, len, 2.6 * K, 0.25, 0.66, 0.23, 0)
    -- the leaves (sheared as the slash passes: a stub stays, the leaf flies up)
    local i = 0
    local x = 7 * K
    while x < len do
      local side = i % 2 == 1 and 1 or -1
      local c = HL[i % 3 ~= 0 and 1 or 2]
      local g = clamp((len - x) / (12 * K))
      local y = wy(x)
      if x <= sx then
        Ln(x, y, x + K, y - side * 2 * K, K, 0.29, 0.6, 0.23, 1, 1)
        if not s.leafGone[i] then
          s.leafGone[i] = true
          FlyLeaf(x + 1.5 * K, y - side * 4 * K, R(50, 120) * K, R(50, 100) * K, 120 * K, 9 * K, 1, c, 10)
        end
      elseif g > 0 then
        Tex(MEDIA .. "SkEllipse.tga", x + 1.5 * g * K, y - side * 4 * g * K, 8.96 * g * K, 8.96 * g * K, -side * 0.6, c[1], c[2], c[3], 1, false, 1)
      end
      i, x = i + 1, x + 9 * K
    end
    -- the bud at the tip
    if len > 0.5 and len > sx then
      Tex(MEDIA .. "Circle.tga", len, wy(len), 4.8 * K, 4.8 * K, 0, 1, 0.6, 0.82, 1, false, 2)
      Tex(MEDIA .. "Circle.tga", len, wy(len), 1.8 * K, 1.8 * K, 0, 1, 0.95, 0.48, 1, false, 3)
    end
    if ha >= 0 and not s.hit then
      s.hit = true
      Hit(s, "SkHerbUp", (s.run - 1 + math.floor(Hash(s.run * 7 + GetTime()) * 3)) % 5 + 1)
    end
    if done then
      if not s.finaled then s.finaled = true; ns:PlayGatherFx("SkHerbFinale") end
      if ts < 0.6 then -- the slash: a gold trail behind a sickle arc
        local a = 1 - clamp((ts - 0.45) / 0.15)
        for q = 0, 6 do
          local u = (q + 1) / 7
          Ln(sx - 70 * K + q * 10 * K, K, sx - 70 * K + (q + 1) * 10 * K, K, 2 * K, 1, lerp(0.83, 0.93, u), lerp(0.42, 0.67, u), 0.7 * a * u, 4)
        end
        Tex(MEDIA .. "SkSickle.tga", sx, 0, 64 * K, 64 * K, 0, 1, 1, 1, a, false, 5)
      end
      Payoff(s, ts - 0.55, SLIM)
    end
  end,
}

-- Droplets (round, with gravity): canvas-style velocity turned to y up
local function Spray(x, y, vx, vy, g, size, life, r, gg, b)
  local F = Fx()
  if not F then return end
  local sx, sy = Scr(x, y)
  F.Fx({ file = MEDIA .. "Circle.tga", x = sx, y = sy, size = size, life = life, r = r, gg = gg, b = b,
    path = function(u) local tt = u * life; return vx * tt, vy * tt - 0.5 * g * tt * tt, 1, math.min(1, (1 - u) * 3), 0 end })
end
local function Splash(x, y, n, sp) -- (the page's splash: light blue drops up and out)
  sp = sp or 1
  for k = 1, n do
    local c = k % 2 == 0 and 0.85 or 0.6
    Spray(x, y, R(-40, 40) * sp * K, R(40, 100) * sp * K, 360 * K, 2.6 * K, 0.5, c, lerp(0.85, 0.94, c), 1)
  end
end
-- (frame-rate independent chance per frame for the page's per-frame spray: p at 60 fps)
local function Chance(s, t, p) local dt = t - (s.lastT or t); return math.random() < p * dt * 60 end

---------------------------------------------------------------------------
-- Fishing (r44 D on mode F, the Water drops set): the whole bar is water with an open top: deep water ahead, the
-- filled part bright with two depth bands sliding in it; a wavy surface with a bright crest over the filled part;
-- the reel at the start pays out line to the bobber at the front. Each skill-up the line snaps taut and twangs, the
-- bobber dips with a splash, and a swell rolls out from the reel along the filled water, heaving the bobber.
-- Reaching the next waters: one big swell rolls the bar with a big fish surfing its crest, small fish hopping out
-- alongside; it crashes over the icon and the fish is flung up into it
---------------------------------------------------------------------------
local bclip, bobTex -- (the bobber's own clip: the part under the surface is hidden)
local FTOP, FBOT = 5 * K, -6 * K -- (the water's surface line and bottom, from the bar's middle)
KIND.Fishing = {
  payAt = CLOSE_AT + 0.95,
  Start = function(s)
    s.run = Run("fish")
    if not bclip then
      bclip = CreateFrame("Frame", nil, top)
      bclip:SetClipsChildren(true)
      bobTex = bclip:CreateTexture(nil, "ARTWORK")
      bobTex:SetTexture(MEDIA .. "SkBobber.tga")
    end
    bclip:SetFrameLevel(top:GetFrameLevel() + 1)
  end,
  Draw = function(s, t)
    local f = lerp(s.f0, s.f1, eOut(clamp((t - HIT_AT) / 0.45)))
    local tipX = f * W
    local ha = t - HIT_AT
    local done = s.reached and t >= CLOSE_AT
    local ts = t - CLOSE_AT
    local Lm = W / K
    -- the surface: two waves, the skill-up's swell, or the finale's big one
    local sw
    local wu = done and ts / 0.65 or -1
    if wu >= 0 and wu <= 1.05 then
      local sxm = lerp(-22, Lm + 18, math.min(1, wu))
      local k = 1 - clamp((wu - 1) / 0.05)
      sw = function(xm) return -5.8 * math.exp(-((xm - sxm) ^ 2) / 900) * k end
    elseif ha >= 0 and ha <= 0.75 then
      local sxm = lerp(-10, math.max(20, tipX / K) + 20, ha / 0.7)
      local k = 1 - clamp((ha - 0.6) / 0.15)
      sw = function(xm) return -5.5 * math.exp(-((xm - sxm) ^ 2) / 420) * k end
    end
    local function surf(x)
      local xm = x / K
      local w = math.sin(xm * 0.16 + t * 2.4) * 0.9 + math.sin(xm * 0.07 - t * 1.3) * 0.5
      return (5 - w - (sw and sw(xm) or 0)) * K
    end
    -- the water: columns from the bottom to the surface; deep ahead, bright where filled (a light top strip)
    local cw = 2 * K -- (columns meet exactly: overlaps showed as lines while the banner fades)
    local x = -2 * K
    while x < W + 2 * K do
      local xc = x + cw / 2
      local sy = surf(xc)
      if xc < tipX then
        Tex(WHITE, xc, (FBOT + sy - 3.5 * K) / 2, cw, sy - 3.5 * K - FBOT, 0, 0.17, 0.45, 0.71, 1, false, -8)
        Tex(WHITE, xc, sy - 1.75 * K, cw, 3.5 * K, 0, 0.42, 0.77, 0.96, 1, false, -8)
      else
        Tex(WHITE, xc, (FBOT + sy) / 2, cw, sy - FBOT, 0, 0.036, 0.108, 0.18, 1, false, -8)
      end
      x = x + cw
    end
    -- the depth bands sliding in the filled water
    if tipX > 0 then
      local bw = 6 * K
      x = -2 * K
      while x < tipX do
        local xc = math.min(x + bw / 2, tipX)
        local w = math.min(bw, tipX - x)
        local xm = xc / K
        local y1 = (0.5 - math.sin(xm * 0.11 + t * 1.1) * 1.2) * K
        local y2 = (-2.5 - math.sin(xm * 0.11 - t * 1.6)) * K
        Tex(WHITE, x + w / 2, (FBOT + y1) / 2, w, y1 - FBOT, 0, 0.16, 0.47, 0.75, 0.45, false, -7)
        Tex(WHITE, x + w / 2, (FBOT + y2) / 2, w, y2 - FBOT, 0, 0.08, 0.27, 0.51, 0.55, false, -6)
        x = x + bw
      end
    end
    -- the crest: faint over the whole bar, bright over the filled part
    local step = 4 * K
    local px, py = -K, surf(-K)
    x = -K + step
    while px < W + K do
      local xe = math.min(x, W + K)
      local y = surf(xe)
      Ln(px, py, xe, y, K, 0.47, 0.67, 0.82, 0.35, -5)
      px, py, x = xe, y, x + step
    end
    Strand(surf, -K, math.min(tipX, W + K), 2.4 * K, 0.91, 0.97, 1, -4)
    -- the frame: open at the top (sides from just above the middle, the bottom)
    Tex(WHITE, -2 * K, -2 * K, 1, 8 * K, 0, 1, 0.83, 0.42, 0.55, false, -3)
    Tex(WHITE, W + 2 * K, -2 * K, 1, 8 * K, 0, 1, 0.83, 0.42, 0.55, false, -3)
    Tex(WHITE, W / 2, FBOT, W + 4 * K, 1, 0, 1, 0.83, 0.42, 0.55, false, -3)
    -- the reel at the start: it turns as the bar fills
    local rx, ry = -14 * K, 8 * K
    local ang = -(f * s.n) * 6
    Tex(MEDIA .. "Circle.tga", rx, ry, 15.5 * K, 15.5 * K, 0, 0.08, 0.09, 0.12, 0.9, false, -2)
    local sr = math.max(1.4, 5 - 3.2 * f) * K
    Tex(MEDIA .. "Circle.tga", rx, ry, 2 * sr / 0.97, 2 * sr / 0.97, 0, 0.92, 0.92, 0.92, 0.85, false, -1)
    Tex(MEDIA .. "SkRing.tga", rx, ry, 14.9 * K, 14.9 * K, 0, 0.78, 0.72, 0.54, 1, false, 0)
    for i = 0, 2 do
      local a = -(ang + i * 2.094)
      Ln(rx, ry, rx + math.cos(a) * 6.5 * K, ry + math.sin(a) * 6.5 * K, 2.2 * K, 0.78, 0.72, 0.54, 0.3, -1)
      Ln(rx, ry, rx + math.cos(a) * 6.5 * K, ry + math.sin(a) * 6.5 * K, 1.2 * K, 0.78, 0.72, 0.54, 1, 0)
    end
    Tex(MEDIA .. "Circle.tga", rx + math.cos(-ang) * 6.5 * K, ry + math.sin(-ang) * 6.5 * K, 3.7 * K, 3.7 * K, 0, 0.54, 0.42, 0.23, 1, false, 1)
    -- the bobber at the front (dips on the skill-up) and the line to it (taut, then slack; it twangs)
    local dip = (ha >= 0 and ha < 0.45) and math.sin(math.pi * ha / 0.45) * 4 or 0
    local bx = math.max(4 * K, tipX)
    local by = surf(bx) + K - math.sin(t * 3) * 0.6 * K - dip * K
    local br = 4.4 * K
    local ax, ay = rx, ry + 6.5 * K
    local slack = ha < 0 and 1 or clamp((ha - 0.1) / 1.2)
    local vib = (ha >= 0 and ha < 0.5) and math.sin(ha * 70) * 2.2 * (1 - ha / 0.5) or 0
    local mx = (ax + bx) / 2
    local mid = (ay + by + br) / 2
    local my = lerp(mid, math.min(surf(mx) + K, mid), slack) - vib * K
    local qx, qy = ax, ay
    for i = 1, 10 do
      local u = i / 10
      local x2 = (1 - u) ^ 2 * ax + 2 * (1 - u) * u * mx + u * u * bx
      local y2 = (1 - u) ^ 2 * ay + 2 * (1 - u) * u * my + u * u * (by + br)
      Ln(qx, qy, x2, y2, 1.3 * K, 1, 0.96, 0.86, 1, 2)
      qx, qy = x2, y2
    end
    local sb = surf(bx) - 1.5 * K
    bclip:ClearAllPoints()
    bclip:SetPoint("BOTTOMLEFT", host, "LEFT", bx - 10 * K, sb)
    bclip:SetPoint("TOPRIGHT", host, "LEFT", bx + 10 * K, math.max(sb + 1, by + 12 * K))
    bobTex:ClearAllPoints()
    bobTex:SetPoint("CENTER", host, "LEFT", bx, by + 0.88 * K)
    bobTex:SetSize(14.08 * K, 14.08 * K)
    -- (the bobber sits in its own frame above the rest: gone once the finale's swell reaches it)
    if not (wu >= 0 and lerp(-22, Lm + 18, math.min(1, wu)) * K > bx) then bclip:Show() end
    -- the skill-up: the splash at the bobber, the swell's foam and spray, its splash as it passes the bobber
    if ha >= 0 and not s.hit then
      s.hit = true
      Hit(s, "SkFishUp", (s.run - 1) % 5 + 1)
      for k = 1, 9 do
        local c = k % 2 == 0 and 0.85 or 0.6
        Spray(bx, FTOP, R(-45, 45) * K, R(50, 110) * K, 360 * K, 2.6 * K, 0.55, c, lerp(0.85, 0.94, c), 1)
      end
    end
    if ha >= 0 and ha < 0.7 and not done then
      local sxm = lerp(-10, bx / K + 20, ha / 0.7)
      for k = -3, 3 do
        local xm = sxm + k * 4
        if xm >= 0 and xm <= Lm then
          local e = math.exp(-((xm - sxm) ^ 2) / 420)
          Tex(WHITE, xm * K, (5.5 + 5.6 * e) * K, 3 * K, 2 * K, 0, 1, 1, 1, 0.9 * (1 - math.abs(k) * 0.22), false, 3)
        end
      end
      if sxm > 0 and sxm < Lm and Chance(s, t, 0.5) then Spray((sxm + 3) * K, 11 * K, R(30, 70) * K, R(20, 50) * K, 200 * K, 2.2 * K, 0.35, 0.91, 0.97, 1) end
    end
    if ha >= 0.55 and not s.hitSplash then s.hitSplash = true; Splash(bx, FTOP, 8, 0.9) end
    -- the finale
    if done then
      if not s.finaled then s.finaled = true; ns:PlayGatherFx("SkFishFinale") end
      if wu < 1.03 then -- the big swell's curling crest and foam
        local sxm = lerp(-22, Lm + 18, math.min(1, wu))
        local a = 1 - clamp((wu - 1) / 0.03)
        Tex(MEDIA .. "SkCurl.tga", (sxm + 4) * K, 9 * K, 32 * K, 32 * K, 0, 1, 1, 1, a, false, 4)
        for k = -6, 2 do
          local xm = sxm + k * 4
          if xm >= 0 and xm <= Lm then
            local e = math.exp(-((xm - sxm) ^ 2) / 900)
            Tex(WHITE, xm * K, (5.5 + 6 * e) * K, 3 * K, 2 * K, 0, 1, 1, 1, 0.9 * a * (1 - math.abs(k) * 0.12), false, 3)
          end
        end
        if wu < 1 and Chance(s, t, 0.8) then Spray((sxm + 4) * K, 13 * K, R(40, 90) * K, R(30, 70) * K, 220 * K, 2.4 * K, 0.4, 0.91, 0.97, 1) end
      end
      if wu >= 1 and not s.crashed then s.crashed = true; Splash(UX, 4 * K, 26, 1.5) end
      local fishF = MEDIA .. "SkFish.tga"
      if ts < 0.65 then -- the big fish surfing the crest
        local sxm = lerp(-22, Lm + 18, ts / 0.65)
        local sz = 25.6 * 1.5 * K
        Tex(fishF, (sxm - 2) * K, (12 - math.sin(ts * 18) * 1.2) * K, sz, sz, 0.25 - math.sin(ts * 12) * 0.12, 1, 1, 1, 1, false, 5)
      elseif ts < 0.95 then -- flung up out of the spray into the icon
        local u = (ts - 0.65) / 0.3
        local sz = 25.6 * lerp(1.5, 1.1, u) * K
        Tex(fishF, lerp(UX - 2 * K, UX, u), lerp(12 * K, 0, u) + math.sin(math.pi * u) * 28 * K, sz, sz, 1.2 - u * 2.6, 1, 1, 1, 1, false, 5)
      end
      for k = 0, 2 do -- small fish hopping out alongside, back toward the reel
        local t0 = 0.1 + k * 0.17
        local u = (ts - t0) / 0.3
        local xa = lerp(-22, Lm + 18, t0 / 0.65) * K - 14 * K
        local xb = xa - 22 * K
        if u >= 0 then
          s.leap = s.leap or {}
          if not s.leap[k] then s.leap[k] = true; Splash(xa, FTOP, 5, 0.7) end
          if u < 1 then
            local sz = 25.6 * 0.8 * K
            local an = math.atan2(-math.cos(math.pi * u) * 12 * math.pi, -22)
            Tex(fishF, lerp(xa, xb, u), (4 + math.sin(math.pi * u) * 12) * K, sz, sz, -an, 1, 1, 1, 1, false, 5)
          elseif not s.leap[k + 10] then s.leap[k + 10] = true; Splash(xb, FTOP, 5, 0.6) end
        end
      end
      Payoff(s, ts - 0.95, 12 * K)
    end
    s.lastT = t
  end,
}

---------------------------------------------------------------------------
-- Skinning (VAR36.Skinning.A on mode A): a strip of hide with its fur; a clean knife cut runs along it toward the
-- next beasts. Each skill-up one quick slash: the new piece of the cut flashes bright, the blade glints at the tip,
-- fur flies up off the new piece. Reaching the next beasts: the reticle slides in and locks on the icon; the hide
-- is chopped notch by notch, fast, each piece dropping out of the bar; with every chop the reticle closes a step
-- tighter and turns a step, a quarter turn in all; the icon lights. Sound: its rasp + whoosh (stepping down after
-- two in a row); the lock, a click and a climbing note per chop
---------------------------------------------------------------------------
local FUR = { { 0.54, 0.35, 0.2 }, { 0.78, 0.6, 0.42 }, { 0.66, 0.45, 0.27 } }
local SKH = 6 * K -- (half the hide's height)
local function Retic(x, r, rot, locked, a)
  if a <= 0.004 then return end
  local cr, cg, cb, w = 0.94, 0.92, 0.85, 1.4 * K
  if locked then
    cr, cg, cb, w = 1, 0.83, 0.42, 2 * K
    Tex(GLOW, x, 0, 4 * r, 4 * r, 0, 1, 0.83, 0.42, 0.3 * a, true, 2)
  end
  local S = r * 64 / 28
  Tex(MEDIA .. "SkRing.tga", x, 0, S, S, 0, cr, cg, cb, a, false, 3)
  for q = 0, 3 do
    local an = q * math.pi / 2 + rot
    local c, s2 = math.cos(an), math.sin(an)
    Ln(x + c * (r - 4 * K), s2 * (r - 4 * K), x + c * (r + 5 * K), s2 * (r + 5 * K), w, cr, cg, cb, a, 3)
  end
end
KIND.Skinning = {
  payAt = function(s) local N = math.min(math.max(1, s.n), 15); return CLOSE_AT + 0.55 + ((N >= 4 and N or 6) - 1) * 0.07 + 0.2 end,
  Start = function(s)
    s.run = Run("skin")
    local N = math.min(math.max(1, s.n), 15)
    s.nch = N >= 4 and N or 6
    s.chopped = {}
  end,
  Draw = function(s, t)
    local f = lerp(s.f0, s.f1, eOut(clamp((t - HIT_AT) / 0.45)))
    local g = f * W
    local ha = t - HIT_AT
    local done = s.reached and t >= CLOSE_AT
    local ts = t - CLOSE_AT
    local nch, sl = s.nch, W / s.nch
    local function at(j) return 0.55 + j * 0.07 end
    local lo = 0 -- (the hide left of lo is chopped away)
    if done then for j = 0, nch - 1 do if ts >= at(j) then lo = (j + 1) * sl end end end
    -- the track, the hide and its fur
    Tex(WHITE, W / 2, 0, W + 4 * K, 2 * SKH, 0, 0.03, 0.03, 0.05, 0.82, false, -8)
    if lo < W + 2 * K then
      local xa = lo > 0 and lo or -2 * K
      Tex(WHITE, (xa + W + 2 * K) / 2, 0, W + 2 * K - xa, 2 * SKH, 0, 0.48, 0.31, 0.16, 1, false, -7)
      local i, xs = 0, 0
      while xs < W do
        if xs >= lo then
          local yy = SKH - K - ((i * 5) % 9) * K
          Ln(xs, yy, xs + 1.5 * K, yy - 2.5 * K, K, 0.78, 0.6, 0.42, 0.55, -6)
        end
        i, xs = i + 1, xs + 4 * K
      end
      -- the cut: light edges along the dark line, closing in just behind the tip (first test: closing in over the
      -- whole cut, they slipped under the dark line halfway and looked like an outline that stopped short)
      if g > lo then
        local e0, xc = 1.6 * K, math.max(lo, g - 14 * K)
        if xc > lo then
          Ln(lo, e0, xc, e0, K, 0.94, 0.82, 0.67, 0.7, -5)
          Ln(lo, -e0, xc, -e0, K, 0.94, 0.82, 0.67, 0.7, -5)
        end
        Ln(xc, e0, g, 0, K, 0.94, 0.82, 0.67, 0.7, -5)
        Ln(xc, -e0, g, 0, K, 0.94, 0.82, 0.67, 0.7, -5)
        Ln(lo, 0, g, 0, 1.6 * K, 0.12, 0.05, 0.02, 1, -4)
      end
    end
    local N = math.min(math.max(1, s.n), 15)
    for j = 1, N - 1 do if j / N * W > lo then Tex(WHITE, j / N * W, 0, 1, 2 * SKH - 2, 0, 0, 0, 0, 0.35, false, -3) end end
    Tex(WHITE, W / 2, SKH, W + 4 * K, 1, 0, 1, 0.83, 0.42, 0.55, false, -2)
    Tex(WHITE, W / 2, -SKH, W + 4 * K, 1, 0, 1, 0.83, 0.42, 0.55, false, -2)
    Tex(WHITE, -2 * K, 0, 1, 2 * SKH, 0, 1, 0.83, 0.42, 0.55, false, -2)
    Tex(WHITE, W + 2 * K, 0, 1, 2 * SKH, 0, 1, 0.83, 0.42, 0.55, false, -2)
    -- the skill-up: the stroke flashes along the new piece, the blade glints, fur flies
    local x0 = s.f0 * W
    if ha >= 0 and ha < 0.5 then
      local e = 1 - ha / 0.5
      Ln(x0, 0, g, 0, 6 * K, 1, 1, 1, 0.25 * e, 4)
      Ln(x0, 0, g, 0, 2.4 * K, 1, 0.98, 0.92, e, 5)
      local sz = 2 * (2 + e * 6) * K * 64 / 60
      Tex(MEDIA .. "SkStar.tga", g + K, 2 * K, sz, sz, -ha * 3, 1, 1, 1, e, true, 6)
    end
    if ha >= 0 and not s.hit then
      s.hit = true
      Hit(s, "SkSkinUp", (s.run - 1) % 5 + 1)
      for q = 0, 13 do
        local c = FUR[q % 3 + 1]
        FlyLeaf(lerp(x0, g, math.random()), 3 * K, R(-25, 25) * K, R(40, 85) * K, 45 * K, R(1.6, 2.6) * 4.5 * K, 1.5, c, R(-3, 3))
      end
      for q = 1, 6 do
        local c = FUR[q % 2 + 1]
        Spray(g, 0, R(-30, 30) * K, R(20, 50) * K, 120 * K, 2.6 * K, 0.7, c[1], c[2], c[3])
      end
    end
    if not done then return end
    -- the chops: each piece drops out of the bar and falls away
    for j = 0, nch - 1 do
      local u = ts - at(j)
      if u >= 0 then
        if not s.chopped[j] then s.chopped[j] = true; ns:PlayGatherFx("SkSkinChop" .. math.min(15, j + 1)) end
        local sx = j * sl
        if u < 0.12 then Ln(sx + sl, 10 * K, sx + sl, -10 * K, 2 * K, 1, 0.96, 0.9, 1 - u / 0.12, 6) end
        if u < 0.6 then
          local cx = sx + sl / 2 + (j % 2 == 1 and 5 or -3) * u * 3 * K
          local cy = -(90 * u * u + (u < 0.1 and -u * 20 or -2)) * K
          local rot = -(Hash(j + 1) - 0.5) * 3 * u
          local a = 1 - clamp((u - 0.3) / 0.3)
          local hx, hy = math.cos(rot) * sl / 2, math.sin(rot) * sl / 2
          Ln(cx - hx, cy - hy, cx + hx, cy + hy, 2 * SKH, 0.48, 0.31, 0.16, a, 0)
          Ln(cx - hx, cy - hy, cx + hx, cy + hy, 1.6 * K, 0.12, 0.05, 0.02, a, 1)
        end
      end
    end
    -- the reticle: slides in and locks on the icon, then tightens and turns a step per chop
    local fin = at(nch - 1)
    local a = clamp(ts / 0.1) * (1 - clamp((ts - fin - 1) / 0.4))
    if ts < 0.45 then
      if not s.lockS then s.lockS = true; ns:PlayGatherFx("SkSkinLock") end
      local e = eOut(ts / 0.45)
      Retic(lerp(0, UX, e), lerp(22, 15, e) * K, -(1 - e) * 1.6, false, a)
    else
      if not s.locked then s.locked = true; ns:PlayGatherFx("SkSkinLocked") end
      local m, last = 0, -9
      for j = 0, nch - 1 do if ts >= at(j) then m, last = m + 1, at(j) end end
      local since = ts - last
      local Q = math.pi / 2
      local rot = m > 0 and lerp(Q * math.max(0, m - 1) / nch, Q * m / nch, eOut(clamp(since / 0.06))) or 0
      Retic(UX, (lerp(16, 10.5, m / nch) + 1.5 * math.exp(-since * 18)) * K, rot, true, a)
      if m == nch and not s.doneS then
        s.doneS = true
        ns:PlayGatherFx("SkSkinDone")
        local F = Fx()
        if F then local x, y = Scr(UX, 0); F.Ring(x, y, 50, 0.35, 0, 1, 0.83, 0.42) end
      end
    end
    Payoff(s, ts - (fin + 0.2), 2 * SKH)
  end,
}

---------------------------------------------------------------------------
-- Blacksmithing (r82 A: Scurry, on r80 D, r77 C): an open-top magma bar, glowing depth bands where filled, dark
-- ahead; a small anvil left of it; heat bubbles swell and pop near the head. Each skill-up the anvil flashes and
-- clanks and flings sparks along the bar; where they land the magma ripples, and the head moves on as the last land.
-- Reaching the next unlock: the magma sinks and molten beads rise out of it; left to right each is struck into an
-- iron ingot (a flash, a squash, sparks and scale, the bar jolts); a crate drops in by the icon, the ingots fly in
-- and stack, the lid drops on, a little peon runs in, hoists the crate and runs off with it; the icon lights and
-- fresh magma flows back. Sound: the anvil's clank (stepping down after two in a row); the finale on one track
---------------------------------------------------------------------------
local MAGMA = MEDIA .. "SkMagma.tga"
local function rnd53(n) local s = math.sin(n * 127.1 + 311.7) * 43758.5453; return s - math.floor(s) end
local N72 = 7
local function seg72(k) local w = 230 / N72; return (k * w + 1.2) * K, ((k + 1) * w - 1.2) * K end
local function fly72(k) return 1.15 + (N72 - 1 - k) * 0.13 end
local function Ingot(xa, xb, y, cool, sc) -- (ing72: a trapezoid, glowing orange cooling to iron)
  sc = sc or 1
  local w, h, cx = (xb - xa) * sc, 9 * sc * K, (xa + xb) / 2
  if cool < 1 then
    Tex(GLOW, cx, y, w * 1.4, h * 2.6, 0, 1, 0.54, 0.19, 0.6 * (1 - cool), true, 1)
    Tex(MEDIA .. "SkIngotHot.tga", cx, y, w, h, 0, 1, 1, 1, 1, false, 2)
  end
  if cool > 0 then Tex(MEDIA .. "SkIngotCool.tga", cx, y, w, h, 0, 1, 1, 1, cool, false, 3) end
end
local function Crate(x, y, lid)
  Tex(MEDIA .. "SkCrate.tga", x, y, 32 * K, 32 * K, 0, 1, 1, 1, 1, false, 4)
  if lid > 0 then Tex(WHITE, x, y + (8.5 + (1 - lid) * 14) * K, 30 * K, 3 * K, 0, 0.6, 0.42, 0.22, 1, false, 5) end
end
local function stackPos72(j, cx, cy)
  local row = j < 4 and 0 or 1
  local col, n = row == 1 and j - 4 or j, row == 1 and 3 or 4
  return cx + (col - (n - 1) / 2) * 6.2 * K, cy + (8 + row * 3.4) * K
end
local function crSt72(s, ts) -- (X-time) the crate: drops in, dips as each ingot lands
  local drop = clamp((ts - 0.95) / 0.22)
  local dip = 0
  for k = 0, N72 - 1 do
    local a = ts - fly72(k) - 0.3
    if a >= 0 and a < 0.18 then dip = math.max(dip, math.sin(math.pi * a / 0.18) * 2) end
  end
  return UX, (1 + (1 - eBack(drop)) * 16 - dip) * K, drop
end
local function Peon(x, y, run, carry, face) -- (peon80: legs, body, arms, head; face 1 right, -1 left)
  local sw = math.sin(run * 22) * (carry and 0.7 or 1)
  local function P(px, py) return x + px * face * K, y - py * K end
  local function L(ax, ay, bx, by, w, r, g, b)
    local x1, y1 = P(ax, ay)
    local x2, y2 = P(bx, by)
    Ln(x1, y1, x2, y2, w * K, r, g, b, 1, 6)
  end
  L(-1, -5, -1 - sw * 3, 0, 1.8, 0.29, 0.48, 0.16)
  L(1, -5, 1 + sw * 3, 0, 1.8, 0.29, 0.48, 0.16)
  local bx, by = P(0, -8)
  Tex(WHITE, bx, by, 7 * K, 8 * K, 0, 0.48, 0.32, 0.19, 1, false, 6)
  local lx, ly = P(0, -5.9)
  Tex(WHITE, lx, ly, 7 * K, 1.2 * K, 0, 0.35, 0.23, 0.13, 1, false, 7)
  if carry then L(-2.5, -11, -4, -17, 1.6, 0.42, 0.63, 0.25); L(2.5, -11, 4, -17, 1.6, 0.42, 0.63, 0.25)
  else L(-3, -11, -4 - sw * 2, -6, 1.6, 0.42, 0.63, 0.25); L(3, -11, 4 + sw * 2, -6, 1.6, 0.42, 0.63, 0.25) end
  local hx, hy = P(1, -15)
  Tex(MEDIA .. "Circle.tga", hx, hy, 7.4 * K, 7.4 * K, 0, 0.48, 0.69, 0.29, 1, false, 7)
  local ex, ey = P(2.9, -15.7)
  Tex(WHITE, ex, ey, K, K, 0, 0.1, 0.1, 0.06, 1, false, 7)
  local tx, ty = P(3.4, -12.9)
  Tex(WHITE, tx, ty, 0.8 * K, 1.4 * K, 0, 0.96, 0.93, 0.85, 1, false, 7)
end
local HB = { n = 5, per = 2.2, spread = 1.6, seed = 1700, rise = 0.78 }
local function slot65(k, t)
  local per = HB.per + rnd53(k + HB.seed) * HB.spread
  local s = t + rnd53(k + HB.seed + 1) * per
  return math.floor(s / per), (s % per) / per, per
end
KIND.Blacksmithing = {
  payAt = CLOSE_AT + 3.25,
  Start = function(s)
    s.run = Run("smith")
    s.popped, s.struck, s.landed, s.dust = {}, {}, {}, {}
  end,
  Draw = function(s, t)
    local ha = t - HIT_AT
    local done = s.reached and t >= CLOSE_AT
    local ts = done and t - CLOSE_AT or -1
    local Lm = 230
    -- the head moves on as the sparks land (.42 s after the hit, over .3 s)
    local tipX = lerp(s.f0, s.f1, eOut(clamp((ha - 0.42) / 0.3))) * W
    if ts >= 1 and ts < 3.25 then tipX = 0
    elseif ts >= 3.25 then tipX = lerp(0, W, eOut(clamp((ts - 3.25) / 0.5))) end
    local sink = ts >= 0 and 9 * eOut(clamp(ts / 1)) or 0
    local kick = (ha >= 0 and ha < 0.6 and not done) and math.sin(math.pi * ha / 0.6) or 0
    -- what lifts the surface: the bubbles' pops, the sparks' ripples
    local pops = {}
    if tipX > 20 * K then
      for k = 0, HB.n - 1 do
        local c, ph, per = slot65(k, t)
        for j = 0, 1 do
          local age, cc = (ph - HB.rise) * per + j * per, c - j
          if age >= 0 and age < 1.4 then
            pops[#pops + 1] = { x = (tipX / K - 5 - rnd53(k * 11 + cc * 5 + 1702) * 24), age = age, k = k, c = cc, s = 0.7 + rnd53(k + cc * 3 + 1703) * 0.5 }
          end
        end
      end
    end
    local tx = s.f1 * Lm -- (where this skill-up's sparks land, in page units)
    local function lift(xm)
      local l = 0
      for _, p in ipairs(pops) do
        local dx = xm - p.x
        local d = math.abs(dx) - p.age * 26
        l = l - 3.2 * p.s * math.exp(-p.age * 7) * math.exp(-dx * dx / 9) + 1.2 * p.s * math.exp(-p.age * 2.6) * math.cos(d * 0.7) * math.exp(-d * d / 30)
      end
      if ha >= 0 and ha < 1.3 and not done then
        for q = 0, 15 do
          local age = ha - (0.22 + q / 15 * 0.2)
          if age >= 0 and age < 0.8 then
            local lx = q >= 13 and tx + (q - 14) * 2 or lerp(6, tx - 6, rnd53(q * 3 + s.run))
            local d = math.abs(xm - lx) - age * 30
            l = l + 0.35 * math.exp(-age * 2.4) * math.cos(d * 0.6) * math.exp(-d * d / 40)
          end
        end
      end
      return l
    end
    local endm = tipX / K
    local function surf(x)
      local xm = x / K
      local w = (math.sin(xm * 0.16 - t * 1.8) * 0.8 + math.sin(xm * 0.07 + t * 1.1) * 0.5) * (xm <= endm and 1 or 0.45)
      return (5 + w + 1.6 * kick * math.exp(-((xm - endm) / 10) ^ 2) + lift(xm) - sink) * K
    end
    local BOT = -6 * K
    -- the magma: columns from the bottom to the surface; glowing bands where filled, dark ahead
    local cw = 2 * K
    local x = -2 * K
    while x < W + 2 * K do
      local xc = x + cw / 2
      local sy = surf(xc)
      local h = sy - BOT
      if h > 0.2 then
        if xc < tipX then
          nTex = nTex + 1
          local tx2 = Pool(texs, nTex, top, MAGMA, xc, (sy + BOT) / 2, cw, h, 0, 1, 1, 1, 1, false, -8)
          tx2:SetTexCoord(0, 1, 0, math.min(1, h / K / 16))
          tx2._tc = true
        else
          Tex(WHITE, xc, (sy + BOT) / 2, cw, h, 0, 0.19, 0.08, 0.04, 1, false, -8)
        end
      end
      x = x + cw
    end
    if tipX > 0 then
      Tex(GLOW, tipX - 8 * K, 3 * K, 44 * K, 30 * K, 0, 1, 0.96, 0.8, 0.4, true, -6)
      Tex(GLOW, tipX - 3 * K, surf(tipX) - 3 * K, 20 * K, 10 * K, 0, 1, 0.9, 0.63, 0.45, true, -6)
    end
    -- the crust: dull ahead, bright and glowing over the filled part
    local step = 4 * K
    local px, py = -K, surf(-K)
    x = -K + step
    while px < W + K do
      local xe = math.min(x, W + K)
      local y = surf(xe)
      if xe > tipX then Ln(math.max(px, tipX), px < tipX and surf(tipX) or py, xe, y, K, 0.47, 0.27, 0.2, 0.5, -5) end
      if px < tipX then
        local xb = math.min(xe, tipX)
        local yb = xb == xe and y or surf(xb)
        Ln(px, py, xb, yb, 3.5 * K, 1, 0.54, 0.19, 0.35, -5)
      end
      px, py, x = xe, y, x + step
    end
    Strand(surf, -K, math.min(tipX, W + K), 2 * K, 1, 0.95, 0.69, -4)
    Tex(WHITE, -2 * K, -2 * K, 1, 8 * K, 0, 1, 0.83, 0.42, 0.55, false, -3)
    Tex(WHITE, W + 2 * K, -2 * K, 1, 8 * K, 0, 1, 0.83, 0.42, 0.55, false, -3)
    Tex(WHITE, W / 2, BOT, W + 4 * K, 1, 0, 1, 0.83, 0.42, 0.55, false, -3)
    -- the heat bubbles: domes swell near the head and pop (a ring flicks out, a splat)
    if tipX > 20 * K then
      for k = 0, HB.n - 1 do
        local c, ph = slot65(k, t)
        local xm = tipX / K - 5 - rnd53(k * 11 + c * 5 + 1702) * 24
        local sc = 0.7 + rnd53(k + c * 3 + 1703) * 0.5
        if xm > 4 and ph < HB.rise then
          local r = (1.6 + eOut(ph / HB.rise) * 4.4) * sc * K
          -- (the dome's base sits .6 r below the texture's middle, just under the surface)
          Tex(MEDIA .. "SkDome.tga", xm * K, surf(xm * K) - 0.4 * K + 0.6 * r, 3.2 * r, 3.2 * r, 0, 1, 1, 1, 1, false, 0)
        end
      end
      for _, p in ipairs(pops) do
        local y = surf(p.x * K)
        local key = p.k * 1000 + p.c
        if not s.popped[key] then
          s.popped[key] = true
          for q = 1, 4 do Spray(p.x * K, y, R(-22, 22) * K, R(32, 58) * K, 200 * K, R(2.8, 4) * K, 0.55, 1, q % 2 == 0 and 0.39 or 0.66, q % 2 == 0 and 0.16 or 0.31) end
          for _ = 1, 2 do Spray(p.x * K, y, R(-11, 11) * K, R(22, 34) * K, 220 * K, R(1.6, 2.4) * K, 0.35, 1, 0.8, 0.45) end
        end
        if p.age < 0.22 then
          local u = p.age / 0.22
          local rr = (4 * p.s + u * 12) * 2 * K
          Tex(MEDIA .. "SkRing.tga", p.x * K, y - 0.3 * K, rr * 64 / 56, rr * 0.28 * 64 / 56, 0, 1, 0.94, 0.78, 0.9 * (1 - u), false, 1)
        end
      end
    end
    -- the anvil: it flashes and clanks on the skill-up
    local ax = -26 * K
    local fl = (ha >= 0 and ha < 0.3 and not done) and 1 - ha / 0.3 or 0
    Tex(GLOW, ax + 2 * K, 2 * K, 32 * K, 32 * K, 0, 1, 0.67, 0.27, 0.22 + fl * 0.5, true, 0)
    Tex(MEDIA .. "SkAnvil.tga", ax, 0, 32 * K, 32 * K, 0, 1 + fl, 1 + fl, 1 + fl, 1, false, 1)
    if fl > 0 then Tex(GLOW, ax + 4.2 * K, 7 * K, 25 * K, 25 * K, 0, 1, 0.67, 0.27, fl * 0.8, true, 2) end
    if ha >= 0 and not s.hit then
      s.hit = true
      Hit(s, "SkSmithUp", (s.run - 1) % 5 + 1)
    end
    -- the sparks: flung from the anvil in arcs along the bar; they land on the magma and twinkle out
    if ha >= 0 and ha < 2.1 and not done then
      for q = 0, 15 do
        local last = q >= 13
        local d = 0.22 + q / 15 * 0.2
        local lx = (last and tx + (q - 14) * 2 or lerp(6, tx - 6, rnd53(q * 3 + s.run))) * K
        local hh = (9 + rnd53(q + s.run * 5) * 6) * K
        local u = ha / d
        local function P(w) return lerp(ax + 4 * K, lx, w), lerp(7 * K, 5 * K, w) + math.sin(math.pi * w) * hh end
        if u < 1 then
          local x1, y1 = P(math.max(0, u - 0.07))
          local x2, y2 = P(u)
          if q % 3 ~= 0 then Ln(x1, y1, x2, y2, 1.2 * K, 1, 0.69, 0.25, 1, 5) else Ln(x1, y1, x2, y2, 1.2 * K, 1, 0.94, 0.75, 1, 5) end
        else
          local age = ha - d
          local a = 1 - age / 1.6
          if a > 0 then
            local tw = 0.6 + 0.4 * math.sin(age * 14 + q * 2)
            local m = math.min(1, a * tw)
            local y = (3 - rnd53(q + 3) * 6) * K
            local rr = (last and 1.6 or 1.1) * 2 * K
            Tex(GLOW, lx, y, rr * 3, rr * 3, 0, 1, 0.54, 0.19, a * 0.5, true, 4)
            Tex(MEDIA .. "Circle.tga", lx, y, rr, rr, 0, 1, lerp(0.42, 0.94, m), lerp(0.13, 0.75, m), math.min(1, a), false, 5)
            if age < 0.2 then
              local sz = (1.5 + (1 - age / 0.2) * (last and 5 or 2.5)) * 2 * K * 64 / 60
              Tex(MEDIA .. "SkStar.tga", lx, 4 * K, sz, sz, 0, 1, 0.94, 0.75, 1 - age / 0.2, true, 6)
            end
          end
        end
      end
    end
    if not done then return end
    -- the finale
    if not s.finaled then s.finaled = true; ns:PlayGatherFx("SkSmithFinale") end
    local order = { 2, 5, 0, 4, 6, 1, 3 }
    local shake = 0
    if ts < 1.65 then -- beads rise out of the sinking magma; left to right each is struck into an ingot
      for n, k in ipairs(order) do
        local xa, xb = seg72(k)
        local cx = (xa + xb) / 2
        local a = ts - (1.05 + k * 0.085)
        if a < 0 then
          local u = eOut(clamp((ts - (0.05 + (n - 1) * 0.1)) / 0.35))
          if u > 0 then
            local wv = 1 + 0.12 * math.sin(ts * 22 + k * 1.7)
            local bw, bh = (xb - xa) * 0.82 / wv, 10 * wv * K
            local yc = lerp(-12 * K, -0.5 * K, u)
            local top2, bot2 = yc + bh / 2, yc - bh / 2
            if ts < 1 then bot2 = math.max(bot2, surf(cx)) end
            if top2 > bot2 then
              Tex(GLOW, cx, (top2 + bot2) / 2, bw * 1.6, (top2 - bot2) * 2.2, 0, 1, 0.54, 0.19, 0.5, true, 1)
              Tex(MEDIA .. "RoundRect.tga", cx, (top2 + bot2) / 2, bw, top2 - bot2, 0, 1, 0.6, 0.2, 1, false, 2)
              Tex(MEDIA .. "SkEllipse.tga", cx - bw * 0.2, top2 - bh * 0.25, bw * 0.4, bw * 0.4, 0, 1, 0.98, 0.86, 0.6, false, 3)
            end
          end
        else
          if not s.struck[k] then
            s.struck[k] = true
            for _ = 1, 8 do Bit(cx, 4 * K, R(-55, 55) * K, R(50, 120) * K, 360 * K, 1.8 * K, 0.35, 1, 0.82, 0.44, 0) end
            for q = 1, 6 do local c = q % 2 == 0 and 0.18 or 0.26; Bit(cx + R(-8, 8) * K, 2 * K, R(-25, 25) * K, R(20, 50) * K, 300 * K, R(2.4, 4.4) * K, 0.6, c, c * 0.9, c * 0.85, 12) end
          end
          local sq = a < 0.14 and math.sin(math.pi * a / 0.14) * 1.5 or 0
          local hw = (xb - xa) / 2 * (1 + 0.15 * sq)
          Ingot(cx - hw, cx + hw, -0.5 * K - 0.3 * sq * 4.5 * K, clamp(a / 0.1), 1)
          if a < 0.09 then Tex(MEDIA .. "RoundRect.tga", cx, 0, xb - xa + 2 * K, 11 * K, 0, 1, 0.98, 0.92, 1 - a / 0.09, true, 6) end
          if a < 0.1 then shake = math.max(shake, 1 - a / 0.1) end
        end
      end
    end
    s.dx, s.dy = R(-0.6, 0.6) * shake, -1.6 * shake
    local X = ts - 0.5 -- (the ingots' and the crate's time)
    local cx, cy, drop = crSt72(s, math.min(X, 2.2))
    local tPeonIn, tGrab, tOff = 1.85, 2.15, 2.3
    local carried = X >= tGrab
    if ts >= 1.65 then -- the ingots fly from the end, one by one, into the crate
      for k = 0, N72 - 1 do
        local xa, xb = seg72(k)
        local u = (X - fly72(k)) / 0.3
        if u < 0 then Ingot(xa, xb, -0.5 * K, 1, 1)
        elseif u < 1 then
          local sx, sy = stackPos72(N72 - 1 - k, cx, cy)
          local e = u * u * (3 - 2 * u)
          Ingot(lerp(xa, sx - 3 * K, e), lerp(xb, sx + 3 * K, e), lerp(-0.5 * K, sy, e) + math.sin(math.pi * u) * 10 * K, 1, 1 - 0.45 * e)
        end
      end
    end
    -- the crate: drops in, the ingots stacked in it, the lid; the peon runs in, hoists it, runs off
    if drop > 0 and X < 2.95 then
      local px2, ccx, ccy = UX + 70 * K, cx, cy
      local gy = -9 * K
      if X >= tPeonIn then
        if X < tGrab then px2 = lerp(UX + 70 * K, UX + 9 * K, eOut((X - tPeonIn) / (tGrab - tPeonIn)))
        elseif X < tOff then
          px2 = UX + 9 * K
          local u = (X - tGrab) / (tOff - tGrab)
          ccy, ccx = lerp(cy, gy + 26 * K, eOut(u)), lerp(cx, px2 + K, u)
        else
          local u = (X - tOff) / 0.6
          px2 = UX + 9 * K + u * u * 90 * K
          ccy, ccx = gy + 26 * K + math.abs(math.sin(X * 22)) * 1.2 * K, px2 + K
          local kd = math.floor(X / 0.09)
          if X < 2.74 and not s.dust[kd] then
            s.dust[kd] = true
            local F = Fx()
            if F then local sx, sy = Scr(px2 - 4 * K, gy + K); F.Dot({ file = GLOW, x = sx, y = sy, vx = R(-30, -20), vy = 8, size = 7, grow = 1.6, life = 0.4, a = 0.5, r = 0.67, gg = 0.59, b = 0.51 }) end
          end
        end
      end
      local fade = X >= tPeonIn and clamp((2.95 - X) / 0.2) or 1
      if fade > 0 then
        local lid = X > 2.1 and (X < tPeonIn and eOut(clamp((X - 2.1) / 0.12)) or 1) or 0
        Crate(ccx, ccy, lid)
        if not carried then
          for j = 0, N72 - 1 do
            local k = N72 - 1 - j
            if X >= fly72(k) + 0.3 and X < 2.12 then
              local sx, sy = stackPos72(j, ccx, ccy)
              Ingot(sx - 3 * K, sx + 3 * K, sy, 1, 0.55)
            end
          end
        end
        if X >= tPeonIn then Peon(px2, gy, X, carried, X < tGrab and -1 or 1) end
      end
    end
    if X >= 2.3 then -- (blaze69: the icon catches the glow as the crate goes)
      local a = math.min(1, (X - 2.35) / 0.2) * math.max(0, 1 - math.max(0, X - 2.7) / 0.4)
      if a > 0 then
        Tex(GLOW, UX, 0, (18 + a * 8) * 2 * K, (18 + a * 8) * 2 * K, 0, 1, 0.67, 0.27, 0.8 * a, true, 6)
        local sz = (6 + a * 6) * 2 * K * 64 / 60
        Tex(MEDIA .. "SkStar.tga", UX, 0, sz, sz, -t * 2, 1, 0.96, 0.85, a, true, 7)
      end
    end
    Payoff(s, ts - 3.25, 12 * K)
  end,
}

---------------------------------------------------------------------------
-- Leatherworking (r97 C: r96 B on LWB92): the hide is stretched along the bar, pegged at its top and bottom edge, a
-- pair per point (VAR21.Skinning.B). Each skill-up the loose hide at the front pulls taut, a bright swing streak and an
-- impact ring set the top peg, then the bottom one, the bar jolting with each, and the trimmed scraps drop away (LW94.C
-- + ADD93.D). Reaching the next recipe (One sweep, FIN96.B): the hide rolls up from the start while a strike knocks out
-- each peg pair just ahead of the roll (a knock climbing the scale, the pegs flying off); the roll hops into the icon
-- as one big streak lands on it, and the icon lights. Sound: Wooden mallet + creak (SET97.C)
---------------------------------------------------------------------------
local HIDE = { 0.6, 0.42, 0.24 }
local SC91 = { { 0.78, 0.6, 0.42 }, { 0.66, 0.45, 0.27 }, { 0.88, 0.71, 0.5 } }
local SCRAPS = { { -1, 0.9 }, { 1, 1 }, { 1, 0.7 }, { -1, 0.6 }, { 1, 0.5 } }
local LWH = 6 * K -- (half the bar's height: the mockup's 12 px track)
local RING = MEDIA .. "SkRing.tga"
local function Streak(x, y, sy, u, k, al) -- (streak95: a swing arcing down onto a peg; sy -1 the top one; y up)
  if u <= 0 or u >= 1.6 then return end
  local a = al * clamp(1.6 - u) / 1.6
  local cx, cy, r = x + 16 * k * K, sy * 12 * k * K, 17 * k * K -- (cy as on the canvas: down)
  local a1 = math.pi + sy * 0.95
  local a0 = math.pi + sy * 0.95 * (1 - clamp(u))
  local px, py
  for q = 0, 6 do
    local an = lerp(a0, a1, q / 6)
    local xx, yy = cx + math.cos(an) * r, y - (cy + math.sin(an) * r)
    if px then Ln(px, py, xx, yy, 2 * k * K, 1, 0.94, 0.82, a, 6) end
    px, py = xx, yy
  end
end
local function PegRing(x, y, u) -- (hit94 and the white ring: two rings out from a struck peg)
  if u < 0 then return end
  if u < 0.25 then
    local e = 1 - u / 0.25
    local d = (1.5 + (1 - e) * 7) * K * 64 / 28
    Tex(RING, x, y, d, d, 0, 1, 0.93, 0.78, 0.9 * e, true, 7)
  end
  if u < 0.35 then
    local e = 1 - u / 0.35
    local d = (1 + (1 - e) * 12) * K * 64 / 28
    Tex(RING, x, y, d, d, 0, 1, 1, 1, e, true, 7)
  end
end
local LW_R0 = 0.8 -- (the roll starts, after the bar closes)
local function lwStrikeAt(x) return LW_R0 + clamp((x - 5 * K) / (W + 6 * K)) * 0.7 end
KIND.Leatherworking = {
  payAt = CLOSE_AT + 2,
  Start = function(s)
    s.run = Run("leather")
    s.P = s.n <= 30 and math.max(1, s.n) or 15 -- (a peg pair per point; on a long span, one per notch)
    s.toked, s.pegs = {}, {}
  end,
  Draw = function(s, t)
    local f = lerp(s.f0, s.f1, eOut(clamp((t - HIT_AT) / 0.45)))
    local g = f * W
    local ha = t - HIT_AT
    local ts = t - CLOSE_AT
    local sweep = s.reached and ts >= LW_R0
    local gx = s.f1 * W
    local taut = clamp((ha - 0.1) / 0.25)
    -- the pegs so far (o: how far each one has set, -1 not yet); the new pair at the front, top at .42, bottom at .6
    local pegs, n = s.pegs, 0
    local function add(x, ot, ob)
      n = n + 1
      local p = pegs[n] or {}
      pegs[n] = p
      p.x, p.ot, p.ob = x, ot, ob
    end
    for j = 1, s.P do
      local x = j / s.P * W
      if sweep or x < gx - 0.5 then add(x, 1, 1) end
    end
    if not sweep then
      local function o(t0) return ha < t0 and -1 or clamp((ha - t0) / 0.12) end
      add(gx, o(0.42), o(0.6))
    end
    for i = n + 1, #pegs do pegs[i] = nil end
    -- the finale's roll: the hide left of it is rolled up, the pegs just ahead of it knocked out
    local rx, cut = nil, -2 * K
    if sweep then
      rx = lerp(-3 * K, W + 3 * K, clamp((ts - LW_R0) / 0.7))
      cut = rx
      for i = 1, n do
        local x = pegs[i].x
        if ts >= lwStrikeAt(x) and x + 3 * K > cut then cut = x + 3 * K end
      end
    end
    -- the track and the hide: columns of exact widths, the edges dipping between pegs, the loose front pinched in
    Tex(WHITE, W / 2, 0, W + 4 * K, 2 * LWH, 0, 0.03, 0.03, 0.05, 0.82, false, -8)
    if rx and cut > rx + 0.5 then -- (the strip between the roll and the knocked-out pegs lies flat)
      local xb = math.min(cut, W + 2 * K)
      Tex(WHITE, (rx + xb) / 2, 2.25 * K, xb - rx, 4.5 * K, 0, 0.69, 0.47, 0.29, 1, false, -7)
      Tex(WHITE, (rx + xb) / 2, -2.25 * K, xb - rx, 4.5 * K, 0, 0.48, 0.31, 0.16, 1, false, -7)
    end
    local xa = math.max(cut, -2 * K)
    if g > xa then
      local k, px = 1, -2 * K
      local x = xa
      while x < g - 0.01 do
        local w = math.min(2 * K, g - x)
        local xc = x + w / 2
        while k <= n and pegs[k].x <= xc and pegs[k].x <= g + K do px = pegs[k].x; k = k + 1 end
        local b, yb, c
        if k <= n and pegs[k].x <= g + K then b, yb, c = pegs[k].x, 5 * K, 3.5 * K
        else b, yb, c = g, (3.5 - 2 * (1 - taut)) * K, (3 - 1.5 * (1 - taut)) * K end
        local u = b > px and clamp((xc - px) / (b - px)) or 1
        local e = (1 - u) ^ 2 * 5 * K + 2 * u * (1 - u) * c + u * u * yb
        Tex(WHITE, xc, 0, w, 2 * e, 0, HIDE[1], HIDE[2], HIDE[3], 1, false, -7)
        x = x + w
      end
      local la = math.max(xa, 0)
      if g > la then Tex(WHITE, (la + g) / 2, K, g - la, 1, 0, 0.91, 0.78, 0.59, 0.35, false, -6) end
    end
    for i = 1, n do
      local p = pegs[i]
      if p.x <= g + K and p.x >= cut then
        for sy = -1, 1, 2 do
          local o = sy < 0 and p.ot or p.ob
          if o >= 0 then
            local sc = 1 + (1 - o) * 0.8
            local y = -sy * 5 * K
            Tex(DOT, p.x, y, 3.8 * sc * K, 3.8 * sc * K, 0, 0.35, 0.23, 0.12, 1, false, -5)
            Tex(DOT, p.x - 0.4 * K, y + 0.4 * K, 1.6 * sc * K, 1.6 * sc * K, 0, 0.91, 0.78, 0.6, 1, false, -4)
          end
        end
      end
    end
    local N = math.min(math.max(1, s.n), 15)
    for j = 1, N - 1 do if j / N * W > cut then Tex(WHITE, j / N * W, 0, 1, 2 * LWH - 2, 0, 0, 0, 0, 0.35, false, -3) end end
    Tex(WHITE, W / 2, LWH, W + 4 * K, 1, 0, 1, 0.83, 0.42, 0.55, false, -2)
    Tex(WHITE, W / 2, -LWH, W + 4 * K, 1, 0, 1, 0.83, 0.42, 0.55, false, -2)
    Tex(WHITE, -2 * K, 0, 1, 2 * LWH, 0, 1, 0.83, 0.42, 0.55, false, -2)
    Tex(WHITE, W + 2 * K, 0, 1, 2 * LWH, 0, 1, 0.83, 0.42, 0.55, false, -2)
    -- the skill-up: a streak and rings on each new peg, the bar jolting; the scraps drop away
    if ha >= 0 and not s.hit then s.hit = true; Hit(s, "SkLeatherUp", (s.run - 1) % 5 + 1) end
    local jolt = 0
    for q = 1, 2 do
      local tc, sy = q == 1 and 0.42 or 0.6, q == 1 and -1 or 1
      Streak(gx, 0, sy, (ha - tc + 0.06) / 0.06, 1, 0.7)
      PegRing(gx, -sy * 6.5 * K, ha - tc)
      if ha >= tc and ha < tc + 0.1 then jolt = jolt + 1 - (ha - tc) / 0.1 end
    end
    s.dy = -1.2 * K * jolt
    if ha >= 0.72 and not s.scraps then
      s.scraps = true
      for q, o in ipairs(SCRAPS) do
        local c = SC91[(q - 1) % 3 + 1]
        Bit(gx + (1 + q) * K, -o[1] * 5 * K, R(8, 33) * K, o[1] < 0 and 30 * K or -R(10, 30) * K, 260 * K, 3.2 * o[2] * K, 0.85, c[1], c[2], c[3], R(-7, 7))
      end
    end
    if not sweep then return end
    -- the sweep: each peg pair struck out just ahead of the roll
    for i = 1, n do
      local x = pegs[i].x
      local t0 = lwStrikeAt(x)
      local u = (ts - t0 + 0.06) / 0.06
      Streak(x, 6.5 * K, -1, u, 1, 0.75)
      Streak(x, -6.5 * K, 1, u, 1, 0.75)
      PegRing(x, 6.5 * K, ts - t0)
      PegRing(x, -6.5 * K, ts - t0)
      if ts >= t0 and not s.toked[i] then
        s.toked[i] = true
        ns:PlayGatherFx("SkLeatherTok" .. ((i - 1) % 10 + 1))
        for sy = -1, 1, 2 do
          Bit(x, -sy * 5 * K, R(10, 40) * K, -(sy * R(40, 70) - 20) * K, 300 * K, 2.8 * K, 0.7, 0.35, 0.23, 0.12, 10)
        end
      end
    end
    -- the big strike on the icon, the roll hopping into it
    local tb = LW_R0 + 1.1
    Streak(UX, 0, -1, (ts - tb + 0.08) / 0.08, 1.6, 0.75)
    if ts >= tb then
      if not s.big then s.big = true; ns:PlayGatherFx("SkLeatherBig") end
      local u = ts - tb
      if u < 0.45 then
        local e = 1 - u / 0.45
        local d = (3 + (1 - e) * 18) * K * 64 / 28
        Tex(RING, UX, 0, d, d, 0, 1, 1, 1, e, true, 7)
      end
    end
    local hop = clamp((ts - LW_R0 - 0.75) / 0.4)
    if hop < 1 then
      local rolled = rx / K
      local r = math.min(8, 2.5 + rolled * 0.028) * K
      local cx = lerp(rx, UX, eOut(hop))
      local cy = -(lerp(5 * K - r, 0, hop) - math.sin(math.pi * hop) * 14 * K)
      local sc = 1 - hop * 0.6
      Tex(DOT, cx + K * sc, cy - (r + 0.5 * K) * sc, 1.8 * r * sc, 2.8 * K * sc, 0, 0, 0, 0, 0.3, false, 4)
      local d = 2 * r * sc * 64 / 60
      Tex(MEDIA .. "SkRollBase.tga", cx, cy, d, d, 0, 1, 1, 1, 1, false, 5)
      Tex(MEDIA .. "SkRollSpiral.tga", cx, cy, d, d, -(rolled / 5 + hop * 8), 1, 1, 1, 1, false, 6)
    end
    if ts >= 2 and not s.payS then s.payS = true; ns:PlayGatherFx("SkLeatherPay") end
    Payoff(s, ts - 2, 2 * LWH)
  end,
}

---------------------------------------------------------------------------
local function Create(parent)
  host = CreateFrame("Frame", nil, parent)
  host:SetSize(W, H)
  clip = CreateFrame("Frame", nil, host)
  clip:SetAllPoints(host)
  clip:SetClipsChildren(true)
  top = CreateFrame("Frame", nil, host)
  top:SetAllPoints(host)
  top:SetFrameLevel(clip:GetFrameLevel() + 5)
end

ns.SkillScene = {}
function ns.SkillScene.Has(name) return KIND[name] ~= nil end
-- A skill-up on a scene: track = the bar's track texture (where to sit), unlock = the next unlock's icon texture
function ns.SkillScene.Start(name, parent, track, unlock, f0, f1, n, reached)
  if not KIND[name] then return false end
  if not host then Create(parent) end
  host:SetFrameLevel(parent:GetFrameLevel() + 20)
  st = { name = name, kind = KIND[name], track = track, f0 = f0, f1 = f1, n = n or 1, reached = reached }
  unlockTex = unlock
  KIND[name].Start(st)
  host:Show()
  return true
end
-- Each frame of the banner: t = seconds since it showed, a = its own fade
function ns.SkillScene.Update(t, a)
  if not st then return end
  nTex, ncTex, nLine = 0, 0, 0
  if bclip then bclip:Hide() end
  st.dx, st.dy, st.iconSize, st.iconLit = 0, 0, 20, false
  st.kind.Draw(st, t)
  Finish()
  host:ClearAllPoints()
  host:SetPoint("TOPLEFT", st.track, "TOPLEFT", st.dx, st.dy)
  host:SetAlpha(a)
  if unlockTex then -- (the next unlock waits dimmed until it's reached)
    unlockTex:SetSize(st.iconSize, st.iconSize)
    unlockTex:SetAlpha(a * (st.iconLit and 1 or 0.5))
  end
end
function ns.SkillScene.Stop()
  st = nil
  if host then host:Hide() end
  if unlockTex then unlockTex:SetSize(20, 20) end
end
function ns.SkillScene.Active() return st ~= nil end
-- When the scene's payoff lights the next unlock (Skill.lua reveals what's new then)
function ns.SkillScene.PayAt(name)
  local p = KIND[name] and KIND[name].payAt
  if type(p) == "function" then p = st and p(st) end
  return p or 1.5
end
