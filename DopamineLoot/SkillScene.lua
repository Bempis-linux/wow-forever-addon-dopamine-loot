-- Dopamine Loot skill-up scenes (1.4.0, docs/mockups/skillup-p2.html; docs/skillup.md "Done"): the skill-up bar as a
-- scene of the profession's own, one "kind" per profession (like CraftRing.lua). Skill.lua shows the banner (title,
-- note, the next unlock's icon); a scene draws the bar itself over the plain one (hidden meanwhile) and plays its own
-- sounds. Professions without a scene keep SkillBar.lua's bar.
--   kind = { Start(s), Draw(s, t, dt) }; s: { f0, f1 (the fill before and after, 0..1), n (points in the span),
--   reached (the bar fills: the finale), t = seconds since the banner showed }
-- Times follow Skill.lua: the skill-up lands at .3 s; the mockup's hit (HIT .15 later) at .45 s.
local _, ns = ...
local UIParent = ns.Stage("craft") -- (the whole screen, or a preview box: Core.lua)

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
-- A textured line: a picture stretched from one point to another, th thick (a rotated rectangle of any shape;
-- a rotated texture must be square)
local tlines, nTLine = {}, 0
local function TLn(file, x1, y1, x2, y2, th, r, g, b, a, sub, add, tc) -- (tc: texture coords, to flip it)
  if a <= 0.004 then return end
  nTLine = nTLine + 1
  local l = tlines[nTLine]
  if not l then l = top:CreateLine(nil, "ARTWORK"); tlines[nTLine] = l end
  if l._f ~= file then l:SetTexture(file); l._f = file end
  if tc then l:SetTexCoord(tc[1], tc[2], tc[3], tc[4]); l._tc = true
  elseif l._tc then l:SetTexCoord(0, 1, 0, 1); l._tc = nil end
  l:SetDrawLayer("ARTWORK", sub or 0)
  l:SetVertexColor(r, g, b)
  l:SetAlpha(math.min(1, a))
  local bm = add and "ADD" or "BLEND"
  if l._b ~= bm then l:SetBlendMode(bm); l._b = bm end
  l:SetThickness(math.max(0.1, th))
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
  for i = nTLine + 1, #tlines do tlines[i]:Hide() end
end

-- The screen point of a scene point (for the shared particles, ns.CraftFx)
local function Scr(x, y)
  local l, b = host:GetLeft(), host:GetBottom()
  if not l then return 0, 0 end
  local k = host:GetEffectiveScale() / UIParent:GetEffectiveScale()
  return (l + x) * k - UIParent:GetLeft(), (b + H / 2 + y) * k - UIParent:GetBottom()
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
    if F then local sx, sy = Scr(UX, s.kind.iconY or 0); F.Ring(sx, sy, 72, 0.7, 0, 1, 1, 1) end
  end
  local fl = clamp(1 - pay / 0.5)
  if fl > 0 and h ~= 0 then Tex(WHITE, W / 2, 0, W, h or H, 0, 1, 1, 1, fl * 0.8, true, 3) end -- (h 0: no flash)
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
-- Mining: "Blast + cart" (docs/mockups/mining-cart.html C, round 436, locked 2026-12-03; it replaces 1.4.0's Blast):
-- the mined part of the bar is a dug-out channel with a rail along its floor, the rock ahead solid; a little bundle of
-- red dynamite stands at the front with its fuse fizzing, and a mine cart waits a few steps behind. Each skill-up the
-- spark runs down the fuse (.22 s) and the bundle blows (the Blast's flash, thump, chunks and hot glow); the cart rolls
-- up behind and catches the three nuggets the blast throws back (a clink each, notes from a scale), then a fresh
-- bundle drops in at the front. The heap in the cart grows as you near the next ore. Reaching it: a chain of six
-- blasts runs down the bar while the full cart races to the end, tips and dumps its ore into the icon, which pops.
-- Sound: the thump + a pebble patter, the clinks and the cart's wooden roll (stepping down after two in a row); the
-- finale's blasts, wooden rattle and a marimba chord as the icon pops. The mockup's bar is 340 x 14: positions along
-- it scale by SX, sizes by KC.
---------------------------------------------------------------------------
local ORECOL = { { 0.78, 0.48, 0.23 }, { 0.85, 0.56, 0.29 }, { 0.72, 0.41, 0.18 }, { 0.88, 0.63, 0.38 } } -- (#c87a3a #d88e4a #b8682e #e0a060)
local SX, KC = W / 340, H / 14
local SKU = 0.3                 -- the skill-up (Skill.lua): the fuse is lit
local FIN = SKU + 0.9           -- reaching the next ore: the finale (the mockup's finAfter)
local function Flash(x, t, s) -- (the white-hot flash of a blast)
  if t < 0 or t > 0.15 then return end
  local r = s * (1 + t * 4)
  Tex(GLOW, x, 0, 2.6 * r, 2.6 * r, 0, 1, 0.85, 0.6, 1 - t / 0.15, true, 5)
end
local function Blast(x, big) -- (the Blast's blast: a ring, a quick fireball, chunks in every direction, dust)
  local F = Fx()
  -- (bolder than the mockup after the first test, 2026-12-02: the blast was hard to tell from the hot glow)
  if F then
    local sx, sy = Scr(x, 0)
    F.Ring(sx, sy, big and 72 or 50, 0.32, 0, 1, 0.85, 0.63)
    for i = 1, 3 do
      F.Dot({ file = GLOW, x = sx + R(-3, 3), y = sy + R(-2, 4), vx = R(-14, 14), vy = R(8, 26), size = (big and 30 or 22) - i * 3, grow = 2.2, life = 0.34, a = 0.95, add = true,
        r = 1, gg = i == 1 and 0.95 or 0.72, b = i == 1 and 0.75 or 0.32 })
    end
  end
  for q = 1, big and 14 or 11 do
    local an, sp = R(0, math.pi * 2), (big and 130 or 105) * R(0.5, 1.2)
    local c = q % 3 ~= 0 and 0.54 or 0.78
    Bit(x, 0, math.cos(an) * sp, -(math.sin(an) * sp - 45), 380, R(2.4, 4.2), 0.95, c, c * 0.91, c * 0.83, 10)
  end
  Puff(x, 0, 4, 11)
end
local function Nugget(x, y, rot, j, k, sub)
  local c = ORECOL[j % 4 + 1]
  k, sub = k or 1, sub or 6
  Tex(WHITE, x, y, 4.6 * k, 3.8 * k, rot, c[1], c[2], c[3], 1, false, sub)
  Tex(WHITE, x - 0.6 * k, y + 0.8 * k, 2 * k, 1 * k, rot, 1, 0.9, 0.7, 0.6, false, sub + 1)
end
-- a flight in an arc (the mockup's 'fly'): from (x0, y0) to (x1, y1) over d, h high; game units, y up
local function Fly(x0, y0, x1, y1, h, d, a, j)
  if a < 0 or a > d then return end
  local u = a / d
  Nugget(lerp(x0, x1, u), lerp(y0, y1, u) + math.sin(math.pi * u) * h, u * 8, j, 2.4 * (1 - u * 0.4) / 2.3)
end
-- the mine cart (the mockup's cart(); its body one picture, Media/SkCart: 64 units about the front pivot): x = its
-- left reference on the bar, the rail at y 1 (mockup px), load 0..1 heaps ore over the rim, tilt turns it about the
-- pivot 8 px right of x
local function Cart(x, load, tilt)
  local px, py = x + 8 * KC, KC
  local cs, sn = math.cos(tilt), math.sin(tilt)
  local function P(lx, ly) local u, v = lx - 8, ly; return px + (u * cs - v * sn) * KC, py - (u * sn + v * cs) * KC end
  Tex(MEDIA .. "SkCart.tga", px, py, 64 * KC, 64 * KC, -tilt, 1, 1, 1, 1, false, 4)
  local wa = x / (3 * KC) -- (the wheels turn as it rolls: the mockup's x / 3)
  for _, wx in ipairs({ -6, 6 }) do
    local ax, ay = P(wx + math.cos(wa) * 2.6, -2.5 + math.sin(wa) * 2.6)
    local bx, by = P(wx - math.cos(wa) * 2.6, -2.5 - math.sin(wa) * 2.6)
    Ln(ax, ay, bx, by, 1, 0.42, 0.39, 0.35, 1, 5)
  end
  local n = math.floor(load * 8 + 0.5)
  for j = 0, n - 1 do
    local nx, ny = P(-7 + (j % 4) * 4.5 + (j > 3 and 2 or 0), -17 - (j > 3 and 3 or 0) + (j % 2))
    Nugget(nx, ny, j, j, 2.6 / 2.3 * KC, 2) -- (behind the cart's body, as the page draws it)
  end
end
-- the dynamite bundle at x (its base on the rail, by: mockup px above it as it drops in), the fuse, its spark (fu:
-- how far down the fuse it has burnt)
local function Dynamite(x, by, fu, now)
  local y = KC * (1 + by) -- (the mockup's y = BY - 1 + by, turned to y up)
  local cols = { { 0.72, 0.16, 0.16 }, { 0.78, 0.23, 0.19 }, { 0.66, 0.13, 0.14 } } -- (#b8282a #c83a30 #a82224)
  for j = 0, 2 do local c = cols[j + 1]; Tex(WHITE, x + (-3 + j * 3) * KC, y + 6 * KC, 3 * KC, 10 * KC, 0, c[1], c[2], c[3], 1, false, 4) end
  Tex(WHITE, x, y + 6.25 * KC, 9 * KC, 1.5 * KC, 0, 0.85, 0.78, 0.63, 1, false, 5)
  -- the fuse: a curve from the top over to the right (two segments)
  local function F(fx, fy) return x + fx * KC, y + fy * KC end
  local ax, ay = F(0, 11); local mx, my = F(1.6, 15.8); local bx, by2 = F(6, 17)
  Ln(ax, ay, mx, my, 1, 0.23, 0.19, 0.16, 1, 5); Ln(mx, my, bx, by2, 1, 0.23, 0.19, 0.16, 1, 5)
  local ex, ey = F(1 + 5 * (1 - fu), 11 + 6 * (1 - fu))
  Tex(GLOW, ex, ey, 9 * KC, 9 * KC, 0, 1, 0.9, 0.59, 0.7 + 0.3 * math.sin(now * 50), true, 6)
end
local mineRun, mineLast = 0, 0 -- (sounds step down after two in a row)
KIND.Mining = {
  lift = 22, -- (the cart's heap, the bundle's fuse and the nuggets thrown back into the cart rise above the bar)
  payAt = FIN + 1.35,
  Start = function(s)
    s.blasted, s.boomed, s.fin = false, {}, nil
    local now = GetTime()
    mineRun = now - mineLast < 8 and mineRun + 1 or 1
    mineLast = now
    s.i = math.floor(s.f0 * math.max(1, s.n) + 0.5) -- (the point's place in the span: the clinks' notes)
  end,
  Draw = function(s, t)
    local now = GetTime()
    local a = t - SKU
    local from, to = s.f0 * W, s.f1 * W
    local tipX = lerp(from, to, eOut(clamp((a - 0.22) / 0.15)))
    local fin = s.reached and t >= FIN
    local b = t - FIN
    -- the bar kicks as the fuse is lit (the mockup's kick)
    s.dx, s.dy = 0, -((a >= 0 and a < 0.3) and 2.2 * math.exp(-a * 14) * math.cos(a * 60) or 0) * KC
    -- inside the bar: the rock ahead, the dug channel behind the tip with its rail, the hot glow
    CTex(WHITE, W / 2, 0, W, H, 0.03, 0.03, 0.05, 0.82, -8)
    if tipX < W then
      CTex(WHITE, (tipX + W) / 2, 0, W - tipX, H, 0.29, 0.27, 0.25, 1, -7) -- (#4a4440)
      for i = 0, 89 do
        local x = Hash(i + 0.37) * W
        if x > tipX then
          local y = (6 - Hash(i + 50.37) * 11) * KC
          if i % 3 ~= 0 then CTex(WHITE, x, y, 2 * KC, 1.5 * KC, 0, 0, 0, 0.25, -6) else CTex(WHITE, x, y, 2 * KC, 1.5 * KC, 1, 0.94, 0.86, 0.12, -6) end
        end
      end
    end
    if tipX > 0.5 then
      CTex(WHITE, tipX / 2, H / 2 - 2, tipX, 4, 0.09, 0.06, 0.04, 1, -7) -- (#120c08 -> #2a1c12 -> #1a120c)
      CTex(WHITE, tipX / 2, 0, tipX, 4, 0.16, 0.11, 0.07, 1, -7)
      CTex(WHITE, tipX / 2, -H / 2 + 2, tipX, 4, 0.12, 0.08, 0.05, 1, -7)
      CTex(WHITE, tipX / 2, H / 2 - 0.5, tipX, 1, 0.42, 0.35, 0.29, 1, -6) -- (the rim, #6a5a4a)
      CTex(WHITE, tipX / 2, -H / 2 + 0.5, tipX, 1, 0.42, 0.35, 0.29, 1, -6)
      CTex(WHITE, tipX / 2, -3.5 * KC, tipX, 1, 0.85, 0.82, 0.78, 0.8, -5) -- (the rail)
    end
    if a >= 0 and a < 1.4 then
      local k = 1 - a / 1.4
      for q = 0, 7 do
        local x = tipX - 40 * SX + (q + 0.5) * 5 * SX
        if x > 0 then CTex(WHITE, x, 0, 5 * SX + 0.3, H - 2 * KC, 1, 0.59, 0.24, 0.55 * k * (q + 0.5) / 8, -4) end
      end
    end
    local N = math.min(math.max(1, s.n), 15) -- the notches
    for j = 1, N - 1 do CTex(WHITE, j / N * W, 0, 1, H - 2, 0, 0, 0, 0.35, -3) end
    -- the border
    Tex(WHITE, W / 2, H / 2, W + 2, 1, 0, 1, 0.83, 0.42, 0.55, false, 0)
    Tex(WHITE, W / 2, -H / 2, W + 2, 1, 0, 1, 0.83, 0.42, 0.55, false, 0)
    Tex(WHITE, 0, 0, 1, H, 0, 1, 0.83, 0.42, 0.55, false, 0)
    Tex(WHITE, W, 0, 1, H, 0, 1, 0.83, 0.42, 0.55, false, 0)
    -- the skill-up: the bundle blows at the new front (.22 s after the fuse is lit), three nuggets fly back into the cart
    local ba = a - 0.22
    if ba >= 0 and not s.blasted then
      s.blasted = true
      local step = mineRun < 3 and 1 or (mineRun < 6 and 2 or 3)
      ns:PlayGatherFx("SkCartHit" .. (s.i % 8 + 1) .. step)
      Blast(to - 4 * SX, false)
    end
    if not fin then
      Flash(to - 4 * SX, ba, 12 * KC)
      for q = 0, 2 do Fly(to, 4 * KC, to - 24 * SX + q * 3 * SX, 18 * KC, 22 * KC, 0.32, ba - 0.05 - q * 0.05, q) end
    end
    -- the cart: rolls up behind the new front; at the finale it races to the end, tips and dumps its load
    local load = 0.2 + 0.8 * s.f1
    if fin then
      local cx = lerp(math.max(12 * KC, tipX - 24 * SX), W - 4 * SX, clamp((b - 0.3) / 0.6) ^ 2)
      local tilt = b > 0.9 and 0.9 * eOut(clamp((b - 0.9) / 0.2)) * (1 - clamp((b - 1.7) / 0.3)) or 0
      Cart(cx, b > 1.05 and 0 or load, tilt)
    else
      Cart(math.max(12 * KC, lerp(from - 24 * SX, to - 24 * SX, eOut(clamp((a - 0.3) / 0.3)))), load, 0) -- (kept on the bar at a span's start)
      -- the bundle at the front: gone from the blast until a fresh one drops in (.6-.8 s)
      local by = 0
      if a >= 0.6 and a < 0.8 then by = 30 * (1 - eOut((a - 0.6) / 0.2)) end
      if not (a >= 0.22 and a < 0.6) then Dynamite(tipX + 3 * KC, by, (a >= 0 and a < 0.22) and a / 0.22 or 0, now) end
    end
    -- the finale: six blasts down the bar, the load flies into the icon, which pops
    if fin then
      if not s.fin then s.fin = true; ns:PlayGatherFx("SkCartFinale") end
      for k = 0, 5 do
        local x = lerp(40 * SX, W - 5 * SX, k / 5)
        local tk = k * 0.12
        Flash(x, b - tk, (k == 5 and 16 or 12) * KC)
        if b >= tk and not s.boomed[k] then s.boomed[k] = true; Blast(x, k == 5) end
      end
      for q = 0, 7 do Fly(W + 6 * SX, 18 * KC, UX + (Hash(q + 3.1) - 0.5) * 8, (Hash(q + 7.7) - 0.5) * 8, 14 * KC, 0.35, b - 0.95 - q * 0.03, q) end
      local pa = b - 1.35
      if pa >= 0 then
        if not s.paid then
          s.paid = true
          local F = Fx()
          if F then local sx, sy = Scr(UX, 0); F.Ring(sx, sy, 52, 0.32, 0, 1, 0.85, 0.63) end
        end
        if pa < 0.6 then Tex(GLOW, UX, 0, 60, 60, 0, 1, 0.82, 0.47, 0.6 * (1 - pa / 0.6), true, 3) end
        s.iconSize, s.iconLit = 20 * (pa < 0.4 and 1 + 0.35 * math.sin(math.pi * pa / 0.4) or 1), true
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
-- Alchemy (alchemy.html, the locked whole: drawH 'react' + 'boom3-roll'): an apothecary cabinet under the title, its
-- two glass doors open past square on brass hinges; each point a potion (its own shape and color) rises into its slot
-- from the front, squashes and rocks; the doors swing in a little and the cabinet bobs; the neighbors hop outward in
-- a wave (Ripple hop) and a glint sweeps the open doors (Glass glint). Reaching the next recipe: the bottles shake
-- harder and harder with the doors rattling; the doors slam (a held beat, light at the seams, a crack); a breath in,
-- then the doors are blown off, a white core, a small shockwave at each potion rolling out from the middle (each
-- bursts as its ring goes: glass, a little dark spray), two big rings, the camera kicking with each, debris falls and
-- settles; the crest flies and lands; the inside chars and cools; the potion rises out and arcs into the recipe.
-- Sound: the skill-up D4 (SkAlchUp1-2), the finale A on one track, a pop per potion
---------------------------------------------------------------------------
local eIn = function(u) return u * u * u end
local BCOL = { { 0.88, 0.28, 0.28 }, { 0.28, 0.47, 0.91 }, { 0.28, 0.75, 0.38 }, { 0.69, 0.35, 0.88 }, { 0.91, 0.63, 0.19 }, { 0.25, 0.78, 0.78 } }
-- (page px: x from the bar's left, y down from the cabinet's top; the page puts the top 4 px above the bar's middle,
-- here it hangs from the track's bottom edge and Skill.lua moves the note down by `drop`)
local AL_CT = -6
local AL = { cl = 4, cr = 232, il = 10, ir = 226, mid = 118, it = 5, ib = 45, cb = 50, iy = 25 }
local AL_BT = 1.95 -- the blast, after the bar closes
local AL_CLOSE = HIT_AT + 0.5
local AL_RINGS = { 0, 0.08, 0.17, 0.27, 0.38 }
local AL_RW = { 0.02, 0.05, 0.1, 0.2 } -- (SkRingW1-4: the stroke as a share of the radius)
local CRACK = { { -6, -7 }, { 7, -3 }, { -2, 8 } }
local cab = { sx = 1, sy = 1, dx = 0, dy = 0 } -- the cabinet's squash (around its base middle) and shake
local function CX(mx) return (AL.mid + (mx - AL.mid) * cab.sx) * K + cab.dx end
local function CY(my) return AL_CT - (AL.cb + (my - AL.cb) * cab.sy) * K + cab.dy end
local function Rect(mx, my, mw, mh, r, g, b, a, sub, file, add) -- (a page rect: top-left, size)
  if mw <= 0 or mh <= 0 then return end
  Tex(file or WHITE, CX(mx + mw / 2), CY(my + mh / 2), mw * cab.sx * K, mh * cab.sy * K, 0, r, g, b, a, add, sub)
end
local function GlassLine(xa, ya, xb, yb, L, Rr, th, a) -- (a page line, cut to L..Rr: the sheen and glint on a door's glass)
  if a <= 0.004 or Rr <= L then return end
  local dx, dy = xb - xa, yb - ya
  local t0, t1 = 0, 1
  if dx ~= 0 then
    local ta, tb = (L - xa) / dx, (Rr - xa) / dx
    if ta > tb then ta, tb = tb, ta end
    t0, t1 = math.max(0, ta), math.min(1, tb)
  elseif xa < L or xa > Rr then return end
  if t1 <= t0 then return end
  Ln(CX(xa + dx * t0), CY(ya + dy * t0), CX(xa + dx * t1), CY(ya + dy * t1), th * K, 1, 1, 1, a, 5)
end
local function RingTex(x, y, rw, rh, w, r, g, b, a, sub) -- (game px: a ring of radii rw x rh, its stroke about w)
  if a <= 0.004 or rw <= 0 then return end
  local want, best = w / math.max(rw, 0.5), 1
  for i = 2, 4 do if math.abs(math.log(AL_RW[i] / want)) < math.abs(math.log(AL_RW[best] / want)) then best = i end end
  local rt = 60 / (1 + AL_RW[best] / 2)
  Tex(MEDIA .. "SkRingW" .. best .. ".tga", x, y, 2 * rw * 64 / rt, 2 * rh * 64 / rt, 0, r, g, b, a, false, sub)
end
local function ARing(mx, my, r, w, a) -- (the page's ring: white, a warm inner line, its ripple along the floor)
  if a <= 0 or r <= 0 then return end
  local x, y = mx * K, AL_CT - my * K
  RingTex(x, y, r * K, r * K, w * K, 1, 1, 1, a, 6)
  if r > w then local ri = math.max(1, r - w * 0.9) * K; RingTex(x, y, ri, ri, math.max(0.6, w * 0.5) * K, 1, 0.84, 0.55, a * 0.6, 6) end
  RingTex(x, AL_CT - (AL.cb + 4) * K, r * 1.25 * K, math.max(1, r * 0.1) * K, math.max(0.6, w * 0.6) * K, 1, 0.9, 0.75, a * 0.7, 6)
end
local function Bottle(kind, bx, by, w, h, col, lvl, al, k) -- (game px: its base point, width, height; k its scale)
  if al <= 0.004 then return end
  local lift = 2 * h / 124 -- (the art's base sits 2 px above its bottom edge; 64 x 128, the bottle 60 x 124)
  local Ht, Wt = h * 128 / 124, w * 64 / 60
  local vt = (126 - 86.8 * lvl) / 128 -- (the liquid: its rows from the level down)
  if vt < 1 then
    local r, g, b = col[1] + (1 - col[1]) * 0.35, col[2] + (1 - col[2]) * 0.35, col[3] + (1 - col[3]) * 0.35
    local hh = (1 - vt) * Ht
    nTex = nTex + 1
    local lt = Pool(texs, nTex, top, MEDIA .. "SkLiquid" .. kind .. ".tga", bx, by - lift + hh / 2, Wt, hh, 0, r, g, b, al, false, 1)
    lt:SetTexCoord(0, 1, vt, 1)
    lt._tc = true
  end
  Tex(MEDIA .. "SkBottle" .. kind .. ".tga", bx, by - lift + Ht / 2, Wt, Ht, 0, 1, 1, 1, al, false, 2)
  local tp = kind == 2 and 0.72 or kind == 3 and 0.9 or 1
  Tex(DOT, bx, by + h * tp, w * (kind == 2 and 0.64 or 0.4), 4.4 * K * k, 0, col[1] * 0.75, col[2] * 0.75, col[3] * 0.75, al, false, 3)
  Tex(DOT, bx, by + h * tp + 0.5 * K * k, 2.2 * K * k, 2.2 * K * k, 0, 1, 0.83, 0.42, al, false, 3)
end
local function Debris(file, x, y, vx, vy, g, size, life, r, gg, b, a, rot, vr, floor) -- (game px; floor: how far below it settles)
  local F = Fx()
  if not F then return end
  local sx, sy = Scr(x, y)
  local px, py, pvx, pvy, prot, pvr, last = 0, 0, vx, vy, rot, vr, 0
  F.Fx({ file = file, x = sx, y = sy, size = size, life = life, r = r, gg = gg, b = b, a = a,
    path = function(u)
      local tt = u * life
      while last < tt do
        local dt = math.min(1 / 60, tt - last)
        last = last + dt
        pvy = pvy - g * dt
        px, py, prot = px + pvx * dt, py + pvy * dt, prot + pvr * dt
        if floor and py < -floor and pvy < 0 then -- (lands, bounces a little, settles)
          py, pvy, pvx, pvr = -floor, -pvy * 0.32, pvx * 0.55, pvr * 0.4
          if math.abs(pvy) < 12 then pvy, pvx = 0, pvx * 0.5 end
        end
      end
      return px, py, 1, math.min(1, (1 - u) * 1.6), -prot
    end })
end
local SHARD, SPLINTER = MEDIA .. "SkShard.tga", MEDIA .. "SkSplinter.tga"
KIND.Alchemy = {
  payAt = AL_CLOSE + AL_BT + 1.15,
  drop = 64, -- (the cabinet hangs below the track: the note sits under it)
  iconY = AL_CT - AL.iy * K, -- (the recipe beside the cabinet's middle)
  Start = function(s)
    s.run = Run("alch")
    s.N = math.min(math.max(1, s.n), 15)
    s.p0, s.p1 = math.floor(s.f0 * s.n + 0.5), math.floor(s.f1 * s.n + 0.5)
    s.popped = {}
  end,
  Draw = function(s, t)
    local n, N = math.max(1, s.n), s.N
    local function slotOf(p) return p <= 0 and -1 or math.min(N - 1, math.floor((p - 1) * N / n)) end
    local function level(i, p) local a, b = i * n / N, (i + 1) * n / N; return clamp((p - a) / (b - a)) end
    local sw = (AL.ir - AL.il) / N
    local bw = math.min(18, sw * 0.72)
    local bh = math.min(32, AL.ib - AL.it - 6, bw * 2.2)
    local ha = t - HIT_AT
    local v = ha >= 0 and s.p1 or s.p0
    local since = ha >= 0 and ha or 9
    local sN = slotOf(s.p1)
    local isNew = s.p0 <= 0 or slotOf(s.p0) ~= sN
    local ft = s.reached and t - AL_CLOSE or -1 -- (the page closes .5 s after the last point)
    local bu = (ft >= 0 and ft < 1.5) and eIn(ft / 1.5) or 0
    local hold = ft >= 1.62 and ft < AL_BT
    local burst = ft >= AL_BT
    local u = ft - AL_BT
    local seamI = hold and 0.6 + 0.4 * math.sin(t * 30) or 0
    local half = (N - 1) / 2
    local function tbOf(i) return half > 0 and math.abs(i - half) / half * 0.26 or 0 end
    if ha >= 0 and not s.hit then s.hit = true; Hit(s, "SkAlchUp", s.p0 % 2 + 1) end
    if ft >= 0 and not s.finS then s.finS = true; ns:PlayGatherFx("SkAlchFinale") end
    -- the camera: a hard downward kick with each ring that springs back, and a decaying rumble
    if burst and u < 0.9 then
      local kick = 0
      for i, r0 in ipairs(AL_RINGS) do if u >= r0 then kick = kick + 7 * 0.72 ^ (i - 1) * math.exp(-12 * (u - r0)) * math.cos((u - r0) * 28) end end
      local sh = (1 - u / 0.9) * 3
      s.dx, s.dy = R(-0.5, 0.5) * sh * K, -(kick + R(-0.5, 0.5) * sh) * K
    end
    -- the doors: open past square, jostled by each new potion; in the finale rattling, slammed, then blown off
    local oL, oR = 1, 1
    if ha >= 0 and ha <= 1 then
      local d = 0.3 * math.exp(-5 * ha) * math.abs(math.sin(ha * 13))
      if AL.il + sw * (sN + 0.5) < AL.mid then oL, oR = oL - d, oR - d * 0.4 else oL, oR = oL - d * 0.4, oR - d end
    end
    if ft >= 0 then
      if ft < 1.5 then oL, oR = 1 - 0.1 * bu * math.abs(math.sin(t * 41)), 1 - 0.1 * bu * math.abs(math.sin(t * 37 + 1))
      elseif ft < 1.62 then oL = 1 - eIn((ft - 1.5) / 0.12); oR = oL
      elseif ft < AL_BT then oL, oR = 0, 0
      else oL, oR = -1, -1 end
    end
    -- the cabinet: a bob on each skill-up; in the finale a rattle, swollen in the held beat, a breath in, the recoil
    local shk = hold and 0 or 1.2 * bu
    local bob = since < 0.3 and math.sin(since / 0.3 * math.pi) * 0.8 or 0
    local inf = hold and 0.5 or 0
    local rec = (burst and u < 0.5) and math.exp(-u * 7) * math.cos(u * 22) or 0
    cab.sx, cab.sy = 1 + 0.05 * inf + 0.06 * rec, 1 + 0.08 * inf - 0.16 * rec
    if ft >= AL_BT - 0.12 and ft < AL_BT then local q = eIn((ft - (AL_BT - 0.12)) / 0.12); cab.sx, cab.sy = cab.sx * (1 - 0.09 * q), cab.sy * (1 + 0.05 * q) end
    cab.dx, cab.dy = R(-0.5, 0.5) * shk * K, -(R(-0.5, 0.5) * shk + bob) * K
    local W2, IW, IH = AL.cr - AL.cl, AL.ir - AL.il, AL.ib - AL.it
    Tex(GLOW, CX(AL.mid), CY(AL.cb + 6), 2 * 137 * K * cab.sx, 2 * 16.4 * K, 0, 0, 0, 0, 0.5, false, -8)
    if hold and seamI > 0 then
      local c = BCOL[math.floor(t * 6) % 6 + 1]
      Tex(GLOW, CX(AL.mid), CY(AL.cb + 6), 180 * K, 30 * K, 0, c[1], c[2], c[3], 0.35 * seamI, true, -8)
    end
    Rect(AL.cl + 3.75, AL.cb, 6.5, 6, 0.23, 0.14, 0.07, 1, -8)
    Rect(AL.cr - 10.25, AL.cb, 6.5, 6, 0.23, 0.14, 0.07, 1, -8)
    Rect(AL.cl, 0, W2, AL.cb, 0.29, 0.16, 0.07, 1, -7)
    Rect(AL.cl, 0, W2, AL.cb, 0.43, 0.26, 0.13, 1, -6, MEDIA .. "SkFadeV.tga")
    Rect(AL.cl - 5, -8, W2 + 10, 9, 0.49, 0.3, 0.15, 1, -5)
    Rect(AL.cl - 5, -1.6, W2 + 10, 1.2, 0.78, 0.63, 0.31, 1, -4)
    Rect(AL.cl - 5, -8, W2 + 10, 1.5, 1, 0.86, 0.67, 0.15, -4)
    -- the brass crest: blown up in the blast, it lands back on top with a few little bounces
    local cdy, crot = 0, 0
    if burst then
      local cu = u / 1.1
      if cu < 1 then cdy, crot = -300 * cu * (1 - cu), cu * math.pi * 4
      else local b = u - 1.1; cdy = -math.abs(math.sin(b * 12)) * 5 * math.exp(-b * 6) end
    end
    local cs = 64 / 3.5 * K
    Tex(MEDIA .. "SkCrest.tga", CX(AL.mid), CY(-8 + cdy - 8 / 3.5), cs, cs, -crot, 1, 1, 1, 1, false, -6)
    Rect(AL.cl, AL.cb - 2, W2, 2, 0.35, 0.2, 0.09, 1, -4)
    -- the inside: dark boards, a soft light from above, the shelf; charred after the blast, embers and small flames
    Rect(AL.il, AL.it, IW, IH, 0.18, 0.1, 0.05, 1, -3)
    Rect(AL.il, AL.it, IW, IH, 0.1, 0.055, 0.024, 1, -2, MEDIA .. "SkFadeV.tga")
    for x = AL.il + 9, AL.ir - 1, 11 do Rect(x - 0.5, AL.it, 1, IH, 0.47, 0.27, 0.12, 0.18, -2) end
    Tex(GLOW, CX(AL.mid), CY(AL.it + 8), IW * 1.1 * K * cab.sx, 30 * K * cab.sy, 0, 1, 0.86, 0.63, 0.1, true, -2)
    Rect(AL.il, AL.ib - 1, IW, 3, 0.54, 0.35, 0.19, 1, -1)
    Rect(AL.il, AL.ib - 1, IW, 0.8, 0.78, 0.63, 0.31, 1, -1)
    if burst then
      local ch = clamp(1 - (u - 1.2) / 1.2)
      if ch > 0 then
        Rect(AL.il, AL.it, IW, IH, 0.03, 0.016, 0.008, 0.85 * ch, 0)
        for j = 0, 13 do
          local ex, ey = AL.il + 6 + rnd53(j + 40) * (IW - 12), AL.it + 4 + rnd53(j + 60) * (IH - 8)
          local fl = 0.5 + 0.5 * math.sin(t * (4 + rnd53(j) * 5) + j)
          local d = (0.9 + rnd53(j + 7) * 0.9) * 2 * K
          Tex(DOT, CX(ex), CY(ey), d, d, 0, 1, (120 + 80 * fl) / 255, 0.16, ch * (0.3 + 0.6 * fl), false, 1)
        end
        if u < 1.2 then
          for j = 0, 4 do
            local fx = lerp(AL.il + 14, AL.ir - 14, j / 4)
            local h = (5 + 3 * math.sin(t * 11 + j * 2)) * (1 - u / 1.2)
            Tex(DOT, CX(fx), CY(AL.ib - 1.5 - h), 5 * K, (2 * h + 1) * K, 0, 1, j % 2 == 1 and 0.69 or 0.42, j % 2 == 1 and 0.25 or 0.13, 1, false, 1)
          end
        end
      end
    end
    -- the potions: a new one rises into its slot from the front, squashes and rocks; the neighbors hop outward; in
    -- the finale they all shake harder and harder, each bursting as its ring rolls past
    for i = 0, N - 1 do
      if not (burst and u >= tbOf(i)) then
        local x = AL.il + sw * (i + 0.5)
        local kind = math.floor(rnd53(i * 3 + 1) * 4)
        local col = BCOL[math.floor(rnd53(i * 5 + 2) * 6) + 1]
        local firstP = math.floor(i * n / N) + 1
        local j = firstP - s.p0 - 1
        local lvl = level(i, v)
        local dy, xo, al, sc, rock, slosh = 0, 0, 1, 1, 0, 0
        local show = true
        if isNew and i ~= sN and ha >= 0 and ha <= 1.2 then
          local d = math.abs(i - sN)
          if d <= 7 then
            local uu = ha - (d - 1) * 0.07
            if uu >= 0 and uu < 0.28 then dy = dy - 6 * 0.72 ^ (d - 1) * math.sin(uu / 0.28 * math.pi) end
          end
        end
        if j == 0 and ha < 0 then
          local uu = clamp((ha + 0.45) / 0.45)
          if uu <= 0 then show = false end
          sc, dy, al, lvl = lerp(1.6, 1, eIn(uu)), lerp(34, 0, eOut(uu)), clamp(uu * 4), level(i, firstP)
        elseif lvl <= 0 then show = false end
        if show then
          if j == 0 and ha >= 0 then rock = 0.16 * math.exp(-6 * ha) * math.sin(ha * 16) end
          if ft >= 0 then
            local A = burst and 1 or ft < 1.5 and bu ^ 1.2 or hold and 0.12 or 1
            xo = math.sin(t * (53 + i * 3.1) + i) * 3.6 * A
            dy = dy - math.abs(math.sin(t * (29 + i * 1.7) + i * 2)) * 5 * A
            rock = rock + math.sin(t * (47 + i * 2.3)) * 0.3 * A
            slosh = math.sin(t * 25 + i) * 0.1 * A
          end
          local sq = (j == 0 and ha >= 0 and ha < 0.15) and math.sin(ha / 0.15 * math.pi) * 0.12 or 0
          local lv = lvl
          if ha >= 0 and sN == i and since < 0.4 and j ~= 0 then lv = lerp(level(i, s.p1 - 1), lvl, eOut(since / 0.4)) end
          -- (the game turns a texture only when it's square: the rock and the twist sway the bottle instead)
          xo = xo + rock * bh * 0.45
          Bottle(kind, CX(x + xo), CY(AL.ib + dy), bw * K * cab.sx * sc * (1 + sq), bh * K * cab.sy * sc * (1 - sq), col,
            clamp(math.max(0.15, lv) + slosh), al, sc)
        end
      end
    end
    if ha >= 0 and not s.placed then -- (a sparkle on the new potion, a little dust off the shelf)
      s.placed = true
      local x = AL.il + sw * (sN + 0.5)
      local F = Fx()
      if F then local gx, gy = Scr(CX(x + bw * 0.3), CY(AL.ib - bh * 0.6)); F.Glint(gx, gy, 16, 0.4, 0, 1, 1, 1) end
      Puff(CX(x), CY(AL.ib), 4, 6)
    end
    -- the doors (a glint sweeps their glass as a potion lands), the light at the seams, the crack
    local gl = (ha >= 0 and since < 0.55 and ft < 0) and since / 0.55 or -1
    local function Door(hx, W0, o, dir)
      local ang = o * 1.85
      local w = W0 * math.cos(ang)
      local x0 = dir > 0 and (w >= 0 and hx or hx + w) or (w >= 0 and hx - w or hx)
      local aw = math.abs(w)
      local it, ib = AL.it, AL.ib
      if aw < 0.6 then Rect(hx - (dir > 0 and 0 or 2), it - 1, 2, ib - it + 2, 0.23, 0.13, 0.06, 1, 4); return end
      local sh = 1 - 0.45 * math.abs(math.sin(ang))
      local r, g, b = lerp(0.23, 0.43, sh), lerp(0.13, 0.26, sh), lerp(0.06, 0.125, sh)
      local e = math.min(3, aw)
      Rect(x0, it - 1, aw, 3, r, g, b, 1, 4)
      Rect(x0, ib - 2, aw, 3, r, g, b, 1, 4)
      Rect(x0, it - 1, e, ib - it + 2, r, g, b, 1, 4)
      Rect(x0 + aw - e, it - 1, e, ib - it + 2, r, g, b, 1, 4)
      if aw > 6 then
        Rect(x0 + 3, it + 2, aw - 6, ib - it - 4, 0.78, 0.88, 1, 0.07 + 0.18 * (1 - sh), 4)
        local s0 = ((t * 0.15 + (dir > 0 and 0 or 0.5)) % 1.6) - 0.3
        GlassLine(x0 + aw * s0, ib, x0 + aw * (s0 + 0.3), it, x0 + 3, x0 + aw - 3, 2, 0.2)
        if gl >= 0 and gl < 1 then
          local gx = x0 + lerp(-10, aw + 10, dir > 0 and gl or 1 - gl)
          local hh = (ib - it) / 2 * 0.45
          GlassLine(gx + hh, it, gx - hh, ib, x0 + 3, x0 + aw - 3, 9, 0.45 * math.sin(gl * math.pi))
        end
      end
      if aw > 8 then
        local kx = dir > 0 and (w >= 0 and x0 + aw - 6 or x0 + 3) or (w >= 0 and x0 + 4 or x0 + aw - 5)
        Rect(kx, AL.iy - 5, 2, 10, 0.78, 0.63, 0.31, 1, 5)
      end
      Rect(hx - 1, it + 4, 2, 3, 0.78, 0.63, 0.31, 1, 5)
      Rect(hx - 1, ib - 6, 2, 3, 0.78, 0.63, 0.31, 1, 5)
    end
    if oL >= 0 then Door(AL.il, AL.mid - AL.il, math.min(1.08, math.max(0, oL)), 1)
    else
      for _, hx in ipairs({ AL.il, AL.ir }) do
        Rect(hx - 1, AL.it + 4, 2, 3, 0.78, 0.63, 0.31, 1, 5)
        Rect(hx - 1, AL.ib - 6, 2, 3, 0.78, 0.63, 0.31, 1, 5)
      end
    end
    if oR >= 0 then Door(AL.ir, AL.ir - AL.mid, math.min(1.08, math.max(0, oR)), -1) end
    if hold and seamI > 0 then
      local c = BCOL[math.floor(t * 9) % 6 + 1]
      for _, x in ipairs({ AL.mid - 0.7, AL.il - 0.5, AL.ir - 1 }) do
        Rect(x, AL.it, 1.4, IH, c[1], c[2], c[3], 0.95 * math.min(1, seamI), 5)
        Tex(GLOW, CX(x + 0.7), CY(AL.iy), 10 * K, IH * 1.3 * K, 0, c[1], c[2], c[3], 0.5 * seamI, true, 5)
      end
    end
    if hold and ft >= 1.85 then
      local c0, c1 = AL.mid - 22, AL.iy - 4
      for _, d in ipairs(CRACK) do Ln(CX(c0), CY(c1), CX(c0 + d[1]), CY(c1 + d[2]), K, 1, 1, 1, 0.85, 6) end
    end
    cab.sx, cab.sy, cab.dx, cab.dy = 1, 1, 0, 0
    if burst then
      -- the blast: debris (glass and wood fall to the floor and settle), embers
      if not s.boom then
        s.boom = true
        for _ = 1, 22 do
          local my = lerp(AL.it, AL.ib, math.random())
          local sz = R(2, 4.5) * 2 * K * 64 / 56
          Debris(SHARD, lerp(AL.il, AL.ir, math.random()) * K, AL_CT - my * K, R(-160, 160) * K, R(80, 250) * K, 430 * K, sz,
            R(2.2, 2.7), 0.9, 0.94, 1, 0.85, R(0, 6), R(-13, 13), (AL.cb + 3 + R(0, 4) - my) * K)
        end
        for q = 1, 14 do
          local my = lerp(0, AL.cb, math.random())
          local c = q % 2 == 0 and 0.49 or 0.35
          Debris(SPLINTER, lerp(AL.cl, AL.cr, math.random()) * K, AL_CT - my * K, R(-130, 130) * K, R(60, 210) * K, 420 * K,
            R(2, 4) * 3.6 * K * 64 / 60, R(2.2, 2.7), c, c * 0.6, c * 0.3, 1, R(0, 6), R(-10, 10), (AL.cb + 3 + R(0, 4) - my) * K)
        end
        for q = 1, 8 do
          local d = R(1, 2) * 2 * K
          Debris(DOT, (AL.mid + R(-45, 45)) * K, AL_CT - (AL.iy + R(-10, 10)) * K, R(-60, 60) * K, R(50, 160) * K, 70 * K, d,
            R(1.4, 2.2), 1, q % 2 == 0 and 0.69 or 0.91, q % 2 == 0 and 0.25 or 0.63, 1, 0, 0)
        end
      end
      local ccx, ccy = AL.mid * K, AL_CT - AL.iy * K
      if u < 0.14 then local d = 2 * (30 * (1 - u / 0.14) + 6) * K; Tex(DOT, ccx, ccy, d, d, 0, 1, 0.99, 0.94, 1 - u / 0.14, false, 7) end
      -- a quick ring at each potion, rolling out from the middle to both ends; each potion bursts with its ring
      for i = 0, N - 1 do
        if level(i, v) > 0 then
          local ui = u - tbOf(i)
          local x, y0 = AL.il + sw * (i + 0.5), AL.ib - bh * 0.45
          if ui >= 0 and not s.popped[i] then
            s.popped[i] = true
            ns:PlayGatherFx("SkAlchPop" .. (i % 6 + 1))
            local c = BCOL[math.floor(rnd53(i * 5 + 2) * 6) + 1]
            for _ = 1, 5 do
              local an, sp, dk = -math.pi / 2 + R(-1.3, 1.3), R(70, 300), 1 - R(0, 0.3)
              Spray((x + R(-1.5, 1.5)) * K, AL_CT - (y0 + R(-3, 3)) * K, math.cos(an) * sp * K, -math.sin(an) * sp * K, 520 * K,
                R(0.55, 1.45) * 2 * K, R(0.45, 0.95), c[1] * dk, c[2] * dk, c[3] * dk)
            end
            for _ = 1, 4 do
              Debris(SHARD, x * K, AL_CT - y0 * K, R(-90, 90) * K, R(40, 170) * K, 500 * K, R(1.2, 2.4) * 2 * K * 64 / 56, 0.6,
                0.9, 0.94, 1, 0.85, R(0, 6), R(-13, 13))
            end
          end
          if ui >= 0 and ui < 0.3 then local e = eOut(ui / 0.3); ARing(x, y0, 30 * e + 3, 3.2 * (1 - e) + 0.6, 0.9 * (1 - e)) end
        end
      end
      for q = 1, 2 do -- then two big rings
        local ui = u - (q == 1 and 0.3 or 0.4)
        if ui >= 0 and ui < 0.5 then
          local e = eOut(ui / 0.5)
          ARing(AL.mid, AL.iy, (q == 1 and 200 or 260) * e + 10, (q == 1 and 7 or 5) * (1 - e) + 0.8, 1 - e)
        end
      end
      -- the doors blown off and gone
      if u <= 1.3 then
        local W0, hl = (AL.ir - AL.il) / 2, (AL.ib - AL.it) / 2 * K
        for q = 1, 2 do
          local hx, dir = q == 1 and AL.il or AL.ir, q == 1 and 1 or -1
          local x, y, rot = hx + dir * W0 / 2 - dir * 340 * u, AL.iy - 200 * u + 300 * u * u, -dir * 16 * u
          local gx, gy, ux, uy = x * K, AL_CT - y * K, math.sin(rot), math.cos(rot)
          Ln(gx - ux * hl, gy - uy * hl, gx + ux * hl, gy + uy * hl, W0 * K, 0.43, 0.26, 0.125, 1, 6)
          local h2 = hl - 3 * K
          Ln(gx - ux * h2, gy - uy * h2, gx + ux * h2, gy + uy * h2, (W0 - 6) * K, 0.78, 0.88, 1, 0.2, 7)
        end
      end
      -- the finished potion rises out of the smoke, right of the title, and drops into the recipe
      local pu = u - 0.4
      if pu >= 0 and pu < 0.75 then
        local x0, top0 = AL.mid + 72, -44
        local ix, iy = UX / K, AL.iy
        local x, y
        if pu < 0.3 then x, y = x0, lerp(AL.iy - 20, top0, eOut(pu / 0.3))
        else
          local e = eIn((pu - 0.3) / 0.45)
          local qx, qy = (x0 + ix) / 2, top0 - 20
          x = (1 - e) ^ 2 * x0 + 2 * (1 - e) * e * qx + e * e * ix
          y = (1 - e) ^ 2 * top0 + 2 * (1 - e) * e * qy + e * e * iy
        end
        local gx, gy = x * K, AL_CT - y * K
        Tex(GLOW, gx, gy, 48 * K, 48 * K, 0, 1, 0.91, 0.63, 0.5, true, 6)
        local d = 11 * K * 64 / 28
        Tex(MEDIA .. "SkFlask.tga", gx, gy, d, d, -pu * 12, 1, 1, 1, 1, false, 7)
        if Chance(s, t, 0.8) then Puff(gx, gy - 8 * K, 1, 6) end
      end
      if u >= 1.15 and not s.closeFx then -- (the page's closeIt: a gold ring and stars from the recipe)
        s.closeFx = true
        local F = Fx()
        if F then local sx, sy = Scr(UX, KIND.Alchemy.iconY); F.Ring(sx, sy, 70, 0.6, 0, 1, 0.83, 0.42) end
        for q = 1, 12 do
          Debris(MEDIA .. "SkStar.tga", UX, KIND.Alchemy.iconY, R(-45, 45) * K, R(40, 100) * K, 120 * K, 5 * K, 0.8,
            1, q % 2 == 0 and 0.83 or 0.91, q % 2 == 0 and 0.42 or 0.63, 1, R(0, 6), 0)
        end
      end
      Payoff(s, u - 1.15, 0.01)
    end
    s.lastT = t
  end,
}

---------------------------------------------------------------------------
-- Tailoring (tailoring.html, the locked design: drawK 'frame mark add', the clacking pair, finale G 'quick' with the
-- frame light run, garment reveal and markers reset): a red and cream scarf knits into a dark trough with the gold
-- hairline; a brass stitch marker a point sits on the rim ahead, the next one lit. Each point the clacking pair makes a
-- real knit stitch (the right needle stabs in behind the left, wraps, pulls the loop out, the left tips the stitch
-- off); the knit tugs, a pulse runs back, the fresh stitch glows; the marker pops. A chunky yarn ball above the bar's
-- end, its strand to the right hand, hops and turns with each tug. Reaching the next recipe: a held beat, the cast-off
-- edge zips right to left with a ring at every marker, the needles flick up; the scarf slides off the end into the
-- recipe, which gulps it; the garment pops up; a light runs the frame; the markers drop back; a fresh ball drops in.
-- Sound: upKM (SkTailUp1-8) and finG (SkTailFinale)
---------------------------------------------------------------------------
local eIO = function(u) return u < 0.5 and 4 * u * u * u or 1 - (-2 * u + 2) ^ 3 / 2 end
local TL_L = 266                -- the page's knit length (page px; x from its start, y down from the bar's middle)
local KT = W / TL_L
local TL_CLOSE = HIT_AT + 0.7   -- (the page closes .7 s after the last point)
local SCARF, SLOTS, FADEH, MARK = MEDIA .. "SkScarf.tga", MEDIA .. "SkSlots.tga", MEDIA .. "SkFadeH.tga", MEDIA .. "SkMarker.tga"
local CREAM = { 0.94, 0.9, 0.82 }
local P_SC = 38.4 -- (one period of the strip: 6 red and 6 cream columns)
local function TX(mx) return mx * KT end
local function TY(my) return -my * KT end
local function ScarfSpan(file, xa, xb, x0, yoff, sy, a, sub) -- the strip from xa to xb, its pattern starting at x0
  if xb <= xa + 0.01 or a <= 0.004 then return end
  local k = math.floor((xa - x0) / P_SC)
  while true do
    local ts = x0 + k * P_SC
    if ts >= xb then break end
    local ta, tb = math.max(xa, ts), math.min(xb, ts + P_SC)
    if tb > ta then
      nTex = nTex + 1
      local tx = Pool(texs, nTex, top, file, TX((ta + tb) / 2), TY(yoff), (tb - ta) * KT, 14 * sy * KT, 0, 1, 1, 1, a, false, sub)
      tx:SetTexCoord((ta - ts) / P_SC, (tb - ts) / P_SC, 0, 1)
      tx._tc = true
    end
    k = k + 1
  end
end
local function Needle(x1, y1, x2, y2, sub) -- a wooden needle, its knob at (x1, y1)
  Ln(TX(x1), TY(y1), TX(x2), TY(y2), 2.2 * KT, 0.69, 0.47, 0.25, 1, sub)
  Ln(TX(x1), TY(y1 - 0.6), TX(x2), TY(y2 - 0.6), 0.6 * KT, 1, 0.86, 0.67, 0.5, sub + 1)
  Tex(DOT, TX(x2), TY(y2), 2.2 * KT, 2.2 * KT, 0, 0.69, 0.47, 0.25, 1, false, sub)
  Tex(DOT, TX(x1), TY(y1), 5.2 * KT, 5.2 * KT, 0, 0.48, 0.29, 0.14, 1, false, sub + 1)
end
local function Marker(x, y, a, rr, glow)
  if glow > 0 then Tex(GLOW, TX(x), TY(y), rr * 6.4 * KT, rr * 6.4 * KT, 0, 1, 0.83, 0.42, 0.55 * glow, true, 2) end
  local d = rr * 64 / 22 * KT
  if glow > 0 then Tex(MARK, TX(x), TY(y), d, d, 0, 1, 0.83, 0.42, a, false, 3)
  else Tex(MARK, TX(x), TY(y), d, d, 0, 0.88, 0.72, 0.38, a, false, 3) end
  Tex(DOT, TX(x - 0.6), TY(y - 0.7), 0.9 * KT, 0.9 * KT, 0, 1, 0.91, 0.63, a, false, 3)
end
local RTK = { { 0, 12, -5 }, { 0.18, -4, -8 }, { 0.26, -4, -8 }, { 0.42, 10, -15 }, { 0.6, 13, -9 }, { 1, 12, -5 } } -- the right tip
local LTK = { { 0, 4, -1 }, { 0.16, 3, -4 }, { 0.42, 3, -3 }, { 0.54, 8, 1 }, { 0.7, 4, -1 }, { 1, 4, -1 } }      -- the left tip
local function KeyPath(keys, uu)
  local i = 1
  while i < #keys - 1 and uu >= keys[i + 1][1] do i = i + 1 end
  local a, b = keys[i], keys[i + 1]
  local e = eIO(clamp((uu - a[1]) / (b[1] - a[1])))
  return lerp(a[2], b[2], e), lerp(a[3], b[3], e)
end
local function TGlint(x, y, size)
  local F = Fx()
  if F then local sx, sy = Scr(TX(x), TY(y)); F.Glint(sx, sy, size * 4 * KT, 0.25, 0, 1, 1, 1) end
end
local function Kick(s, mag) s.kicks[#s.kicks + 1] = { s.now, mag } end
local function RingFx(s, x, y, size, grow, life, r, g, b) s.rings[#s.rings + 1] = { s.now, x, y, size, grow, life, r, g, b } end
-- The clacking pair (needlePose 'clack'): uu 0..1 through a stitch, 1 = at rest; fx the knit's front; sets the right
-- hand (where the yarn strand runs to)
local function Pose(s, uu, fx, dy, stars)
  local R = uu >= 1
  if R then uu = 0 end
  local rx, ry, lx, ly = 12, -5, 4, -1
  if not R then
    rx, ry = KeyPath(RTK, uu)
    lx, ly = KeyPath(LTK, uu)
    if uu >= 0.18 and uu < 0.3 then local wr = (uu - 0.18) / 0.12 * math.pi * 2; rx, ry = rx + math.sin(wr) * 2.2, ry - (1 - math.cos(wr)) * 1.4 end
  end
  local k1x, k1y = fx - 12 + (lx - 4) * 0.3, -28 + (ly + 1) * 0.3
  local k2x, k2y = fx + 28 + (rx - 12) * 0.4, -28 + (ry + 5) * 0.4
  local Lx, Ly, Rx, Ry = fx + lx, ly, fx + rx, ry
  if not R and uu < 0.3 then -- (the right needle goes in behind the left, and comes back out in front)
    Needle(k2x, k2y + dy, Rx, Ry + dy, 3); Needle(k1x, k1y + dy, Lx, Ly + dy, 5)
  else
    Needle(k1x, k1y + dy, Lx, Ly + dy, 3); Needle(k2x, k2y + dy, Rx, Ry + dy, 5)
  end
  s.hx, s.hy = lerp(Rx, k2x, 0.55), lerp(Ry, k2y, 0.55) + dy
  if not R and uu >= 0.28 and uu < 0.56 then -- the new loop rides out on the right tip
    Tex(MARK, TX(Rx - 0.5), TY(Ry + 2 + dy), 1.5 * 64 / 22 * KT, 2.4 * 64 / 22 * KT, 0, CREAM[1], CREAM[2], CREAM[3], clamp((0.56 - uu) / 0.06), false, 6)
  end
  if stars and not R then
    local Xx, Xy = (Lx + Rx) / 2, (Ly + Ry) / 2 - 4 + dy
    if uu >= 0.12 and not s.ck1 then s.ck1 = true; TGlint(Xx, Xy, 3) end
    if uu >= 0.4 and not s.ck2 then s.ck2 = true; Kick(s, 0.5); TGlint(Xx, Xy, 4) end
  end
end
local function QStrand(ax, ay, qx, qy, ex, ey, size, r, g, b, sub) -- (page px: dots along a quadratic curve)
  local len = math.sqrt((ex - ax) ^ 2 + (ey - ay) ^ 2) + math.abs(qy - (ay + ey) / 2)
  local steps = math.max(2, math.floor(len * KT / (size * 0.45)))
  for i = 0, steps do
    local e = i / steps
    local x = (1 - e) ^ 2 * ax + 2 * (1 - e) * e * qx + e * e * ex
    local y = (1 - e) ^ 2 * ay + 2 * (1 - e) * e * qy + e * e * ey
    Tex(DOT, TX(x), TY(y), size, size, 0, r, g, b, 1, false, sub)
  end
end
KIND.Tailoring = {
  payAt = TL_CLOSE + 1.5,
  lift = 30, -- (the needles and the yarn ball stand above the bar: it sits lower under the title)
  drop = 6,
  Start = function(s)
    s.run = Run("tail")
    s.kicks, s.rings, s.qr, s.rs = {}, {}, {}, {}
    s.p0 = math.floor(s.f0 * s.n + 0.5)
  end,
  Draw = function(s, t)
    s.now = t
    local n, L = math.max(1, s.n), TL_L
    local ha = t - HIT_AT
    local u = ha >= 0 and ha / 0.8 or 9
    local ft = s.reached and t - TL_CLOSE or -1
    local fS = ft >= 0 and 1 or ha < 0 and s.f0 or lerp(s.f0, s.f1, eIO(clamp((clamp(u) - 0.5) / 0.18)))
    local fx = L * fS
    local bu = (ft >= 0 and ft < 1.5) and eIn(ft / 1.5) or 0
    local sparse = n > 25
    local function mPos(v) return L * v / n - 1 end
    local function mShown(v) return not sparse or v % 5 == 0 end
    if ha >= 0 and not s.hit then s.hit = true; Hit(s, "SkTailUp", s.p0 % 8 + 1) end
    if ft >= 0 and not s.finS then s.finS = true; ns:PlayGatherFx("SkTailFinale") end
    if ha >= 0.8 * 0.66 and not s.mpop then -- the marker pops
      s.mpop = true
      local v = math.floor(s.f1 * n + 0.5)
      if mShown(v) then
        local x = mPos(v)
        Kick(s, 0.7)
        RingFx(s, x, 0, 5, 9, 0.32, 1, 0.95, 0.82)
        Spray(TX(x), TY(-9), 14 * KT, 50 * KT, 160 * KT, 3.2 * KT, 0.45, 0.88, 0.72, 0.38)
      end
    end
    -- the trough: dark, an empty stitch slot pattern, the gold hairline (brighter in the build-up, flashing)
    local fl = ft >= 1.85 and clamp(1 - (ft - 1.85) / 0.4) or 0
    Tex(WHITE, TX(L / 2), 0, (L + 8) * KT, 20 * KT, 0, 0.03, 0.024, 0.02, 0.85, false, -8)
    ScarfSpan(SLOTS, 0, L, 0, 0, 1, 0.035, -7)
    local ga, gw = 0.45 + 0.4 * bu + 0.55 * fl, (1 + fl) * KT
    Tex(WHITE, TX(L / 2), TY(-10), (L + 8) * KT, gw, 0, 1, 0.83, 0.42, ga, false, -2)
    Tex(WHITE, TX(L / 2), TY(10), (L + 8) * KT, gw, 0, 1, 0.83, 0.42, ga, false, -2)
    Tex(WHITE, TX(-4), 0, gw, 20 * KT, 0, 1, 0.83, 0.42, ga, false, -2)
    Tex(WHITE, TX(L + 4), 0, gw, 20 * KT, 0, 1, 0.83, 0.42, ga, false, -2)
    if ft < 0 then
      -- the scarf, and how it reacts to the stitch: the fresh stitch glows, a pulse runs back, the front tugs
      ScarfSpan(SCARF, 0, fx, 0, 0, 1, 1, -6)
      if ha >= 0 and u >= 0.5 and u < 1.2 then
        local a0 = L * s.f0
        local al = clamp(1 - (u - 0.55) / 0.6) * clamp((u - 0.5) / 0.05) * 0.6
        if fx > a0 then Tex(WHITE, TX((a0 + fx) / 2), 0, (fx - a0) * KT, 14 * KT, 0, 1, 0.96, 0.84, al, false, -3) end
        if u < 1 and fx > 20 then
          local q = (u - 0.5) / 0.5
          local px, amp = lerp(fx - 6, 4, eIO(q)), 1.8 * (1 - q * 0.6)
          Tex(WHITE, TX(px), 0, 14 * KT, 16 * KT, 0, 0.03, 0.024, 0.02, 1, false, -5)
          ScarfSpan(SCARF, math.max(0, px - 7), math.min(fx, px + 7), 0, -amp, 1, 1, -4)
        end
      end
      if u < 1 and fx > 10 then
        local tug = u < 0.28 and 0 or u < 0.44 and eOut((u - 0.28) / 0.16) or u < 0.5 and 1
          or u < 0.56 and lerp(1, -0.3, eIn((u - 0.5) / 0.06)) or u < 0.68 and lerp(-0.3, 0, eOut((u - 0.56) / 0.12)) or 0
        if tug ~= 0 then
          Tex(WHITE, TX(fx - 4.25), 0, 9.5 * KT, 16 * KT, 0, 0.03, 0.024, 0.02, 1, false, -5)
          ScarfSpan(SCARF, fx - 9, fx, 0, -tug * 2.6, 1 + tug * 0.14, 1, -4)
        end
      end
      if fx > 1 then Tex(FADEH, TX(fx - 4), 0, 8 * KT, 14 * KT, 0, 1, 0.94, 0.78, 0.45, true, -2) end
      -- the markers still ahead, one a point (the next one lit; past 25 points every 5th)
      local nxt = true
      for v = 1, n do
        local x = mPos(v)
        if x > fx + 0.5 and mShown(v) then
          Marker(x, -9, nxt and 1 or 0.4, sparse and 2.6 or 1.9, nxt and 0.8 + 0.2 * math.sin(t * 6) or 0)
          nxt = false
        end
      end
    end
    -- the yarn ball above the bar's end: each tug it hops, turns and lands with a squash; it rises over the last stretch;
    -- in the finale it spins up, unspools during the zip, and a fresh one drops in
    local act = ft < 0 and u < 1
    local pull = act and (u < 0.14 and 0 or u < 0.26 and eOut((u - 0.14) / 0.12) or u < 0.42 and 1 - eIO((u - 0.26) / 0.16) or 0) or 0
    local br = 8.5 - 1.5 * (ft >= 0 and 1 or fS)
    local BX = L + 11 - pull * 1.2
    local BYb = -16 - br - 20 * eIO(clamp((fx - (L + 6 - 75)) / 50))
    local spin = (ha >= 0 and 1.4 or 0) - (act and (1 - eIO(clamp((u - 0.14) / 0.28))) * 1.4 or 0)
    local by, r = BYb - pull * 3, br
    local sq = (act and u >= 0.42 and u < 0.56) and math.sin((u - 0.42) / 0.14 * math.pi) * 0.16 or 0
    local U0, U1 = 0.35, 1.55
    if ft >= 0 and ft < U0 then spin = spin + ft * ft * 40 end
    if ft >= U0 and ft < U1 then
      local q = clamp((ft - U0) / 0.3)
      r, spin = br * (1 - eIn(q)), spin + 20.25 + q * 14
      if not s.unspool then
        s.unspool = true
        RingFx(s, BX, by, 3, 9, 0.3, 1, 0.82, 0.75)
        for k = 0, 6 do
          local a, sp = -math.pi / 2 - 0.9 + k * 0.3, 60 + k * 6
          Bit(TX(BX), TY(by), math.cos(a) * sp * KT, -math.sin(a) * sp * KT, 110 * KT, R(2, 3) * KT, 0.55, 0.78, 0.29, 0.23, 9)
        end
      end
    end
    if ft >= U1 then
      local q = clamp((ft - U1) / 0.35)
      r, spin = 8.5, (1 - q) * 4
      by = BYb + br - r - (1 - eIn(q)) * 40
      sq = (ft >= U1 + 0.35 and ft < U1 + 0.5) and math.sin((ft - U1 - 0.35) / 0.15 * math.pi) * 0.18 or 0
    end
    if r > 0.3 then
      Tex(DOT, TX(BX), TY(by + r + 1.5), 1.8 * r * KT, 3.2 * KT, 0, 0, 0, 0, 0.3, false, 0)
      local cy = by + r - r * (1 - sq)
      local w2, h2 = 2 * r * (1 + sq) * KT * 64 / 60, 2 * r * (1 - sq) * KT * 64 / 60
      Tex(MEDIA .. "SkYarn.tga", TX(BX), TY(cy), 2 * r * KT * 64 / 60, 2 * r * KT * 64 / 60, -spin, 1, 1, 1, 1, false, 1)
      Tex(MEDIA .. "SkYarnShade.tga", TX(BX), TY(cy), w2, h2, 0, 1, 1, 1, 1, false, 2)
    end
    if ft < 0 then
      -- the needles, then the yarn strand from the ball to the right hand
      Pose(s, u < 1 and u or 1, fx, 0, ha >= 0)
      local ax, ay = BX - br * 0.85, BYb + br * 0.2 - pull * 3
      QStrand(ax, ay, (ax + s.hx) / 2, math.max(ay, s.hy) + lerp(3.5, 0.6, pull), s.hx, s.hy, 2 * KT, 0.54, 0.16, 0.13, 6)
    else
      -- the quick finish: a held beat, the zip (a ring at each marker), the scarf slides into the recipe, the gulp
      local Z0, Z1, D0, D1 = 0.3, 0.65, 0.8, 1.45
      local ex = L - L * eIn(clamp((ft - Z0) / (Z1 - Z0)))
      local edge = UX / KT - 12
      if ft >= Z0 and ft < Z1 + 0.05 then
        for v = 1, n do
          if mShown(v) and ex <= mPos(v) and not s.qr[v] then s.qr[v] = true; Kick(s, 0.4); RingFx(s, mPos(v), 0, 4.5, 8, 0.28, 1, 0.95, 0.82) end
        end
      end
      if ft < D0 then
        ScarfSpan(SCARF, 0, L, 0, 0, 1, 1, -6)
        Tex(WHITE, TX(L - 0.4), 0, 1.6 * KT, 14 * KT, 0, CREAM[1], CREAM[2], CREAM[3], 1, false, -5)
        if L > ex then Tex(WHITE, TX((ex + L) / 2), TY(-6.9), (L - ex) * KT, 1.4 * KT, 0, CREAM[1], CREAM[2], CREAM[3], 1, false, -4) end
      elseif ft < D1 + 0.05 then
        local sl = eIn(clamp((ft - D0) / (D1 - D0))) * (edge + 2)
        local xb = math.min(L + sl, edge)
        ScarfSpan(SCARF, sl, xb, sl, 0, 1, 1, -6)
        if xb > sl then Tex(WHITE, TX((sl + xb) / 2), TY(-6.9), (xb - sl) * KT, 1.4 * KT, 0, CREAM[1], CREAM[2], CREAM[3], 1, false, -4) end
        Tex(DOT, UX, 0, 30 * KT, 30 * KT, 0, 1, 0.94, 0.8, 0.4 * clamp((ft - D0) / 0.25), false, 7)
      end
      local gq = ft - 1.0 -- the gulp: the icon swells wide, rebounds tall, settles
      if gq >= 0 and gq < 0.7 then
        local a = gq < 0.45 and math.sin(gq / 0.45 * math.pi) or 0
        local b = gq >= 0.45 and math.sin((gq - 0.45) / 0.25 * math.pi) or 0
        s.iconSx, s.iconSy = 1 + 0.2 * a + 0.04 * b, 1 + 0.05 * a + 0.16 * b
      end
      local G = D1 + 0.05
      if ft >= G and not s.gulp then
        s.gulp = true
        Kick(s, 2.2)
        local ix = UX / KT
        RingFx(s, ix, 0, 14, 12, 0.32, 1, 0.95, 0.82)
        RingFx(s, ix, 0, 8, 30, 0.55, 1, 0.83, 0.42)
        RingFx(s, ix, 0, 4, 48, 0.7, 1, 1, 1)
        for q = 0, 7 do
          local a = q / 8 * math.pi * 2 + 0.3
          Bit(UX, 0, math.cos(a) * 70 * KT, (-math.sin(a) * 70 + 20) * KT, 0, 3 * KT, 0.6, 1, 0.83, 0.42, 3)
        end
      end
      -- the garment pops up big above the icon with a spin and a sparkle, then settles back into it
      local since = ft - G
      if since >= 0 and since <= 0.9 and unlockTex then
        local up = since < 0.25 and eOut(since / 0.25) or since < 0.6 and 1 or 1 - eIO((since - 0.6) / 0.3)
        local sz = (18 + 18 * up) * KT
        local sp = since < 0.4 and math.cos(since / 0.4 * math.pi * 2) or 1
        if since >= 0.25 and not s.grs then s.grs = true; TGlint(UX / KT + 10, -40, 5) end
        local file = unlockTex:GetTexture()
        if file then Tex(file, UX, TY(-4 - 32 * up), sz * math.max(0.05, math.abs(sp)), sz, 0, 1, 1, 1, since > 0.75 and clamp(1 - (since - 0.75) / 0.15) or 1, false, 7) end
      end
      -- a light runs along the gold hairline after the scarf, then the whole frame flashes
      if ft >= D0 and ft < D1 + 0.45 then
        local q = clamp((ft - D0) / (D1 - D0 + 0.05))
        local x = lerp(-4, L + 4, eIn(q))
        local f2 = ft > D1 and clamp(1 - (ft - D1) / 0.4) or 0
        if q < 1 then
          local xa = math.max(-4, x - 30)
          for _, y in ipairs({ -10, 10 }) do Tex(FADEH, TX((xa + x) / 2), TY(y), (x - xa) * KT, 2 * KT, 0, 1, 0.94, 0.75, 0.95, true, -1) end
        end
        if f2 > 0 then
          Tex(WHITE, TX(L / 2), TY(-10), (L + 8) * KT, 1.6 * KT, 0, 1, 0.88, 0.55, 0.8 * f2, false, -1)
          Tex(WHITE, TX(L / 2), TY(10), (L + 8) * KT, 1.6 * KT, 0, 1, 0.88, 0.55, 0.8 * f2, false, -1)
          Tex(WHITE, TX(-4), 0, 1.6 * KT, 20 * KT, 0, 1, 0.88, 0.55, 0.8 * f2, false, -1)
          Tex(WHITE, TX(L + 4), 0, 1.6 * KT, 20 * KT, 0, 1, 0.88, 0.55, 0.8 * f2, false, -1)
        end
      end
      -- the next recipe's markers drop back onto the rim one by one
      if ft >= D1 + 0.25 then
        local R0, k = D1 + 0.25, 0
        local cnt = n / (sparse and 5 or 1)
        for v = 1, n do
          if mShown(v) then
            local at = R0 + k * math.min(0.06, 0.5 / math.max(1, cnt))
            local d = clamp((ft - at) / 0.12)
            k = k + 1
            if d > 0 then
              if d >= 1 and not s.rs[v] then s.rs[v] = true; RingFx(s, mPos(v), -9, 1.5, 4, 0.18, 1, 0.91, 0.63) end
              Marker(mPos(v), -9 - (1 - eIn(d)) * 10, d * (k == 1 and 1 or 0.4), sparse and 2.6 or 1.9, k == 1 and 0.8 or 0)
            end
          end
        end
      end
      -- the needles: pulled back and frozen (a glint), riding the zip, flicked up, coming back at the start
      if ft < Z0 then
        local pb = eOut(clamp(ft / 0.2))
        if ft >= 0.15 and not s.qg then s.qg = true; TGlint(L + 6, -6, 4) end
        Pose(s, 1, L + pb * 5, -pb * 3)
      else
        local back = ft >= 1.6 and eOut(clamp((ft - 1.6) / 0.35)) or -1
        if back >= 0 then Pose(s, 1, 0, -(1 - back) * 110)
        elseif ft < Z1 then Pose(s, 1, ex, 0)
        elseif ft < Z1 + 0.25 then Pose(s, 1, 0, -eIn((ft - Z1) / 0.25) * 110) end
      end
      Payoff(s, ft - G, 0.01)
    end
    -- the rings and the kicks (each shakes the whole scene a little)
    for i = #s.rings, 1, -1 do
      local o = s.rings[i]
      local age = t - o[1]
      if age >= o[6] then table.remove(s.rings, i)
      elseif age >= 0 then
        local a = 1 - age / o[6]
        local rr = (o[4] + (1 - a) * o[5]) * KT
        RingTex(TX(o[2]), TY(o[3]), rr, rr, 2 * a * KT, o[7], o[8], o[9], a, 7)
      end
    end
    local kx, ky = 0, 0
    for _, kk in ipairs(s.kicks) do
      local q = (t - kk[1]) / 0.3
      if q >= 0 and q < 1 then local m = kk[2] * (1 - q); kx, ky = kx + math.sin(q * 40) * m, ky + math.cos(q * 33) * m * 0.6 end
    end
    s.dx, s.dy = kx * KT, -ky * KT
    s.lastT = t
  end,
}

---------------------------------------------------------------------------
-- Engineering (skillup-p2-old-rounds.js r126('A') = E150('E2'): the Revolver drum gear train A142, finale FX145
-- Overheat and blow-out with WB149's warning beacon and VF149's victory fountain, sound SS150.E2): a blueprint housing,
-- rounded left with the revolver drum in the curve; blueprint drawings of the cogs in the empty slots; a trolley on the
-- top rail with a jointed arm. Each point the arm sets the next cog into its drawing (the row turns two teeth), then
-- fetches the next one from the drum (it turns one chamber); past 16 slots each point inks a wedge of the next drawing
-- and the arm waits by the drum. Reaching the unlock: the drum overheats, heat creeps along the frame, the row blurs,
-- steam, the beacon sweeps; BANG: every cog thrown up and the recipe launched; they rain back, the row spins up and
-- the recipe throws golden sparks.
---------------------------------------------------------------------------
do
  local B145 = 1.5
  local GOLD, STEEL = { 0.784, 0.627, 0.314 }, { 0.604, 0.643, 0.69 }
  local function EX(px) return px * K end
  local function EY(py) return -py * K end
  local function io(u) return u < 0.5 and 2 * u * u or 1 - 2 * (1 - u) * (1 - u) end
  local function hash(x) local v = math.sin(x * 12.9898) * 43758.5453; return v - math.floor(v) end
  local function Glow(px, py, r, cr, cg, cb, a, sub) -- (the page's radial glow of radius r)
    if a > 0.004 then Tex(GLOW, EX(px), EY(py), 2.6 * r * K, 2.6 * r * K, 0, cr, cg, cb, a, true, sub or 3) end
  end
  local function Cog(px, py, r, rot, nt, col, a, sx, sy, sub) -- (gear130: the tinted cog, its highlight bar, the gold pin)
    local d = (r + 1.2) * 64 / 30 * K
    Tex(MEDIA .. "SkGear" .. math.max(6, math.min(12, nt)) .. ".tga", EX(px), EY(py), d * (sx or 1), d * (sy or 1), -rot, col[1], col[2], col[3], a, false, sub)
    local c, s = math.cos(rot) * r * 0.5, math.sin(rot) * r * 0.5
    Ln(EX(px - c), EY(py - s), EX(px + c), EY(py + s), 1 * K, 1, 1, 1, 0.3 * a, sub + 1)
    Tex(DOT, EX(px), EY(py), 2.4 * K, 2.4 * K, 0, 0.91, 0.78, 0.44, a, false, sub + 1)
  end
  local function HalfRingL(px, py, r, lw, cr, cg, cb, a, sub) -- (the left half of a ring: the housing's rounded end)
    if a <= 0.004 then return end
    local want, best = lw / math.max(r, 0.5), 1
    for i = 2, 4 do if math.abs(math.log(AL_RW[i] / want)) < math.abs(math.log(AL_RW[best] / want)) then best = i end end
    local full = 2 * r * K * 64 / (60 / (1 + AL_RW[best] / 2))
    nTex = nTex + 1
    local tx = Pool(texs, nTex, top, MEDIA .. "SkRingW" .. best .. ".tga", EX(px) - full / 4, EY(py), full / 2, full, 0, cr, cg, cb, a, false, sub)
    tx:SetTexCoord(0, 0.5, 0, 1)
    tx._tc = true
  end
  local function ERing(s, px, py, size, grow, life, cr, cg, cb, a, vx, vy)
    s.rings[#s.rings + 1] = { s.now, px, py, size, grow, life, cr, cg, cb, a, vx or 0, vy or 0 }
  end
  local function Arm(ax, ay, px, py) -- (arm133: two 9 px links, the elbow out to the side)
    local dx, dy = px - ax, py - ay
    local hy = math.sqrt(dx * dx + dy * dy)
    local d = math.min(hy, 9 * 1.98)
    local m = math.sqrt(math.max(0, 81 - d * d / 4))
    local ux, uy = dx / (hy > 0 and hy or 1), dy / (hy > 0 and hy or 1)
    local ex, ey = ax + ux * d / 2 - uy * m, ay + uy * d / 2 + ux * m
    Ln(EX(ax), EY(ay), EX(ex), EY(ey), 1.6 * K, 0.541, 0.565, 0.596, 1, 5)
    Ln(EX(ex), EY(ey), EX(px), EY(py), 1.6 * K, 0.541, 0.565, 0.596, 1, 5)
    Tex(DOT, EX(ax), EY(ay), 2 * K, 2 * K, 0, 0.91, 0.78, 0.44, 1, false, 6)
    Tex(DOT, EX(ex), EY(ey), 2 * K, 2 * K, 0, 0.91, 0.78, 0.44, 1, false, 6)
  end
  local function Fly(i, tt) -- (fly145: up and out, a hover, back down into the slot one after another)
    local vx, Hh, out, back = (hash(i * 7 + 1) - 0.45) * 90, 34 + hash(i * 3 + 2) * 30, 0.42, 0.62 + i * 0.045
    if tt < out then local e = eOut(tt / out); return vx * e, -Hh * math.sin(e * math.pi / 2), tt * 20, false end
    if tt < back then return vx, -Hh + math.sin((tt - out) * 6) * 1.5, out * 20 + (tt - out) * 6, false end
    local u = clamp((tt - back) / 0.32)
    if u >= 1 then return 0, 0, 0, true end
    return vx * (1 - u), -Hh * (1 - u * u), out * 20 + (back - out) * 6 + u * 8, false
  end
  KIND.Engineering = {
    payAt = CLOSE_AT + 2.45,
    lift = 12, drop = 10, -- (the housing is taller than the bar; the beacon above it)
    Start = function(s)
      s.run = Run("eng")
      s.rings = {}
      s.p0, s.p1 = math.floor(s.f0 * s.n + 0.5), math.floor(s.f1 * s.n + 0.5)
    end,
    Draw = function(s, t)
      s.now = t
      local n = math.max(1, s.n)
      local M = math.min(n, 16)
      local per = n / M
      local x0, x1 = 20, 230
      local sw = (x1 - x0) / M
      local rB, rS = math.min(sw * 0.58, 10), math.min(sw * 0.42, 7.3)
      local nB = math.max(8, math.floor(rB * 1.15 + 0.5))
      local nS = math.max(6, math.floor(nB * rS / rB + 0.5))
      local h = rB * 2 + 9
      local ha = t - HIT_AT
      local ts = s.reached and t - CLOSE_AT or -1
      local fA = lerp(s.f0, s.f1, eOut(clamp(ha / 0.45)))
      local f = fA * n / per
      local th = eBack(clamp((ha - 0.08) / 0.55))
      local jy = (ha >= 0 and ha < 0.2) and math.sin(ha / 0.2 * math.pi * 3) * 1.1 * (1 - ha / 0.2) or 0
      local d0 = s.p0 / per
      local ink = per > 1.01
      local heat = ts < 0 and 0 or ts < B145 and clamp(ts / 1.25) or math.max(0, 1 - (ts - B145 - 0.6) / 1.6)
      local X0, XR = -4, x1 + 5
      local dxm = X0 + 12 -- the drum
      -- the sounds: a cog seated (the last one without the drum's turn) or a wedge inked; the finale's build and blast
      if ha >= 0 and not s.hitS then
        s.hitS = true
        local done = math.floor(s.p1 / per + 1e-6) > math.floor((s.p1 - 1) / per + 1e-6)
        if done then Hit(s, s.reached and "SkEngLast" or "SkEngUp", s.p1 % 5 + 1)
        else ns:PlayGatherFx("SkEngInk" .. (s.p1 % 5 + 1)) end
      end
      if ts >= 0 and not s.buildS then s.buildS = true; ns:PlayGatherFx("SkEngBuild") end
      -- the cogs (gt132): big and small in turn, done ones turn two teeth with each point
      local G = {}
      for k = 0, M - 1 do
        local big = k % 2 == 0
        local g = { k = k, big = big, r = big and rB or rS, nt = big and nB or nS, x = x0 + (k + 0.5) * sw, col = big and GOLD or STEEL }
        g.rot = (big and 1 or -1) * th * 2 * 2 * math.pi / g.nt + (big and 0 or math.pi / g.nt)
        g.pre = d0 + 1e-6 >= k + 1
        local hit = math.floor(s.p1 / per + 1e-6) >= k + 1 and not g.pre
        g.a = hit and ha or -99
        g.on = g.pre or g.a >= 0
        g.part = clamp(f - k)
        g.ox, g.oy = 0, 0
        G[#G + 1] = g
      end
      -- the finale's motion (FX145.prep, VF149.prep2): the row spins up and rattles, every cog thrown and back
      if ts >= 0 then
        local sp = ts < 1.25 and 7 * ts * ts or ts < B145 and 11 - (ts - 1.25) * 8 or 0
        local u = ts - B145 - 0.95
        local ex = (u >= 0 and u <= 1.6) and 5 * (1 - math.exp(-u * 2.5)) or 0
        for i, g in ipairs(G) do
          local sgn = g.big and 1 or -1
          g.rot = g.rot + sgn * (sp + ex) * 2 * 2 * math.pi / g.nt
          if ts > 0.5 and ts < B145 then g.oy = (math.random() - 0.5) * 1.6 * heat end
          if ts >= B145 then
            local fx, fy, fr, back = Fly(i - 1, ts - B145)
            g.ox, g.oy, g.rot = fx, fy, g.rot + fr * ((i - 1) % 2 == 1 and -1 or 1)
            if back and not s["cl" .. i] then s["cl" .. i] = true; ns:PlayGatherFx("SkEngClink" .. math.min(16, i)) end
          end
        end
      end
      -- the housing: blueprint blue with a faint grid, rounded left around the drum
      local hh = h / 2
      Tex(DOT, EX(X0 + hh), 0, h * K, h * K, 0, 0.086, 0.188, 0.353, 1, false, -8)
      Tex(WHITE, EX((X0 + hh + XR) / 2), 0, (XR - X0 - hh) * K, h * K, 0, 0.086, 0.188, 0.353, 1, false, -8)
      for gx = X0 + 5, XR - 1, 5 do
        local half = gx < X0 + hh and math.sqrt(math.max(0, hh * hh - (X0 + hh - gx) ^ 2)) or hh
        Tex(WHITE, EX(gx), 0, 0.6 * K, 2 * half * K, 0, 0.78, 0.88, 1, 0.06, false, -7)
      end
      for gy = -hh + 5, hh - 1, 5 do
        local xa = X0 + hh - math.sqrt(math.max(0, hh * hh - gy * gy))
        Tex(WHITE, EX((xa + XR) / 2), EY(gy), (XR - xa) * K, 0.6 * K, 0, 0.78, 0.88, 1, 0.06, false, -7)
      end
      -- the drawings still empty (BP136.ghost + INK141's wedge ticks and the inked part)
      for _, g in ipairs(G) do
        if not g.on then
          local d = (g.r + 1.2) * 64 / 30 * K
          Tex(MEDIA .. "SkGearO" .. math.max(6, math.min(12, g.nt)) .. ".tga", EX(g.x), 0, d, d, -g.rot, 0.81, 0.89, 1, 0.6, false, -6)
          if ink then
            for q = 0, math.ceil(per) - 1 do
              local an = -1.57 + 6.283 * q / per
              local c, sn = math.cos(an), math.sin(an)
              Ln(EX(g.x + c * g.r * 0.45), EY(sn * g.r * 0.45), EX(g.x + c * (g.r + 1.2)), EY(sn * (g.r + 1.2)), 0.6 * K, 0.81, 0.89, 1, 0.35, -5)
            end
            if g.part > 0 then -- (the page reveals the cog in a growing wedge: here it inks in as a whole, the pen at the wedge's edge)
              Cog(g.x, 0, g.r, g.rot, g.nt, g.col, 0.25 + 0.6 * g.part, 1, 1, -4)
              local an = -1.57 + 6.283 * g.part
              Ln(EX(g.x), 0, EX(g.x + math.cos(an) * (g.r + 2)), EY(math.sin(an) * (g.r + 2)), 1 * K, 0.91, 0.96, 1, 0.8, -3)
              local st = math.floor(g.part * per + 1e-6)
              if st > 0 and ha >= 0 and not s["ik" .. g.k .. "_" .. st] then
                s["ik" .. g.k .. "_" .. st] = true
                local an2 = -1.57 + 6.283 * st / per
                for _ = 1, 4 do Spray(EX(g.x + math.cos(an2) * g.r), EY(math.sin(an2) * g.r), R(-20, 20) * K, R(15, 35) * K, 200 * K, 1.6 * K, 0.3, 0.91, 0.96, 1) end
              end
            end
          end
        end
      end
      -- the cogs in place (put132): a squash as one seats, a glow on the seam, sparks and a ring
      for _, g in ipairs(G) do
        if g.on then
          local a, dy, sx, sy = g.a, jy + g.oy, 1, 1
          if not g.pre and a >= 0 and a < 0.16 then local q = math.sin(a / 0.16 * math.pi); sx, sy, dy = 1 + 0.1 * q, 1 + 0.1 * q, dy + g.r * 0.16 * q end
          Cog(g.x + g.ox, dy, g.r, g.rot, g.nt, g.col, 1, sx, sy, -4)
          if not g.pre and a >= 0 then
            if a < 0.3 and g.k > 0 then Glow(g.x - sw / 2, 0, 6 + 6 * (1 - a / 0.3), 1, 0.9, 0.63, 0.8 * (1 - a / 0.3), -2) end
            if not s["sk" .. g.k] then
              s["sk" .. g.k] = true
              local cx = g.k > 0 and g.x - sw / 2 or g.x
              for q = 1, 6 do local c = q % 2 == 0 and 1 or 0.88; Spray(EX(cx), EY(-2), R(-35, 35) * K, R(25, 65) * K, 280 * K, 2 * K, 0.35, 1, lerp(1, 0.88, c), lerp(1, 0.63, c)) end
              ERing(s, g.x, g.r * 0.9, 2, g.r * 1.2, 0.35, 0.78, 0.75, 0.67, 0.6)
            end
          end
        end
      end
      -- the frame (A142.frame), the heat creeping along it from the drum, the red lamp (FX145.frame)
      local gw = 1.5 * K
      Tex(WHITE, EX((X0 + hh + XR) / 2), EY(-hh), (XR - X0 - hh) * K, gw, 0, GOLD[1], GOLD[2], GOLD[3], 1, false, -1)
      Tex(WHITE, EX((X0 + hh + XR) / 2), EY(hh), (XR - X0 - hh) * K, gw, 0, GOLD[1], GOLD[2], GOLD[3], 1, false, -1)
      Tex(WHITE, EX(XR), 0, gw, h * K, 0, GOLD[1], GOLD[2], GOLD[3], 1, false, -1)
      HalfRingL(X0 + hh, 0, hh, 1.5, GOLD[1], GOLD[2], GOLD[3], 1, -1)
      Tex(WHITE, EX((X0 + hh + 12 + x1 + 1) / 2), EY(-hh + 3), (x1 + 1 - X0 - hh - 12) * K, 1 * K, 0, GOLD[1], GOLD[2], GOLD[3], 0.55, false, -1)
      HalfRingL(X0 + hh, 0, hh - 1.2, 1, GOLD[1], GOLD[2], GOLD[3], 0.7, -1)
      if heat > 0 then
        local reach = clamp(heat * 1.1)
        local W2 = XR - X0
        for j = 0, 9 do
          local q0, q1 = j / 10 * reach, (j + 1) / 10 * reach
          local xa, xb = math.max(X0 + hh, X0 + W2 * q0), X0 + W2 * q1
          if xb > xa then
            local m = (q0 + q1) / 2 / math.max(reach, 0.01)
            local cg2, cb2, ca = lerp((120 + 100 * heat) / 255, 90 / 255, m), lerp(60 / 255, 40 / 255, m), lerp(0.9, 0.6, m) * heat
            Tex(WHITE, EX((xa + xb) / 2), EY(-hh), (xb - xa) * K, 2.2 * K, 0, 1, cg2, cb2, ca, false, 0)
            Tex(WHITE, EX((xa + xb) / 2), EY(hh), (xb - xa) * K, 2.2 * K, 0, 1, cg2, cb2, ca, false, 0)
          end
        end
        HalfRingL(X0 + hh, 0, hh, 2.2, 1, (120 + 100 * heat) / 255, 60 / 255, 0.9 * heat, 0)
        if reach >= 0.99 then Tex(WHITE, EX(XR), 0, 2.2 * K, h * K, 0, 1, 90 / 255, 40 / 255, 0.6 * heat, false, 0) end
      end
      if ts >= 0 and ts < B145 then
        local on = math.sin(ts * 26) > 0
        local lx, ly = x1 - 4, -hh - 2.2
        if on then Tex(DOT, EX(lx), EY(ly), 3.6 * K, 3.6 * K, 0, 1, 0.23, 0.16, 1, false, 6); Glow(lx, ly, 7, 1, 0.24, 0.16, 0.7, 5)
        else Tex(DOT, EX(lx), EY(ly), 3.6 * K, 3.6 * K, 0, 0.29, 0.08, 0.06, 1, false, 6) end
      end
      -- the revolver drum (RV138.cap): it turns one chamber when a cog leaves it, spins up in the finale
      local la = 99
      for _, g in ipairs(G) do if not g.pre and g.a >= 0 and g.a < la then la = g.a end end
      local rem = 0
      for _, g in ipairs(G) do if not g.on then rem = rem + 1 end end
      local shown = math.max(0, math.min(6, rem - ((rem > 0 and la >= 0.5) and 1 or 0)))
      local e = (la >= 0.62 and la < 0.8) and eBack(clamp((la - 0.62) / 0.16)) or ((la >= 0.5 and la < 0.62) and 0 or 1)
      local spin = ts < 0 and 0 or ts < B145 and 10 * ts * ts or 22 + (ts - B145) * 4 * math.max(0, 1 - (ts - B145) / 1.5)
      local drot = math.pi / 3 * (1 - e) + spin
      Tex(MEDIA .. "SkDrum.tga", EX(dxm), 0, 22.4 * K, 22.4 * K, 0, 1, 1, 1, 1, false, 0)
      for j = 0, 5 do
        local an = drot + j * math.pi / 3
        local cx, cy = dxm + math.cos(an) * 6.2, math.sin(an) * 6.2
        Tex(DOT, EX(cx), EY(cy), 6.6 * K, 6.6 * K, 0, 0.1, 0.08, 0.05, 1, false, 1)
        if j < shown and not (j == 0 and la >= 0.5 and la < 0.62) then
          Tex(MEDIA .. "SkGear6.tga", EX(cx), EY(cy), 3.6 * 64 / 30 * K, 3.6 * 64 / 30 * K, -an, (j % 2 == 1 and STEEL or GOLD)[1], (j % 2 == 1 and STEEL or GOLD)[2], (j % 2 == 1 and STEEL or GOLD)[3], 1, false, 2)
        end
      end
      Tex(DOT, EX(dxm), 0, 3.2 * K, 3.2 * K, 0, 0.91, 0.78, 0.44, 1, false, 2)
      Tex(WHITE, EX(dxm + 10.75), 0, 2.5 * K, 2 * K, 0, 0.23, 0.16, 0.06, 1, false, 2)
      if la >= 0.78 and la < 0.82 and not s.drumR then s.drumR = true; ERing(s, dxm + 10, 0, 1.5, 5, 0.25, 1, 0.91, 0.63, 1) end
      -- the heat on the drum (FX145.cap): it glows to white-hot, embers drip, steam puffs off the frame, the blast
      if heat > 0 then
        Tex(DOT, EX(dxm), 0, 21 * K, 21 * K, 0, 1, (90 + 140 * clamp(heat * 1.4 - 0.4)) / 255, (40 + 160 * clamp(heat * 2 - 1)) / 255, 0.55 * heat, false, 3)
        Glow(dxm, 0, 10 + 22 * heat, 1, (110 + 120 * heat) / 255, 60 / 255, 0.55 * heat, 3)
        if Chance(s, t, heat * 0.6) then Spray(EX(dxm + R(-7, 7)), EY(8), R(-5, 5) * K, -R(10, 30) * K, 60 * K, 1.8 * K, 0.6, 1, 0.69, 0.25) end
      end
      if ts >= 0 and ts < B145 then
        if ts < 1.25 and Chance(s, t, 0.25 + ts * 0.9) then
          local up = math.random() < 0.5
          ERing(s, X0 + 14 + math.random() * (XR - X0 - 20), up and -hh or hh, 1.8, 6, 0.8, 0.92, 0.94, 0.96, 0.6, R(-6, 6), up and -R(16, 32) or 12)
        end
        if ts >= 1.25 then Glow(dxm, 0, 14, 1, 1, 0.94, 0.9, 4) end
        -- the warning beacon (WB149): pops up on the frame, two red beams sweep round, faster and faster
        local bx, by = x1 - 30, -hh - 4
        local sc = eBack(clamp(ts / 0.15))
        local an = ts * (4 + 14 * ts)
        for q = 0, 1 do Tex(MEDIA .. "SkBeam.tga", EX(bx), EY(by), 260 * K, 260 * K, -(an + q * math.pi), 1, 0.24, 0.16, 0.35, true, 4) end
        Tex(WHITE, EX(bx), EY(by + 2.25 * sc), 8 * sc * K, 2.5 * sc * K, 0, 0.23, 0.21, 0.2, 1, false, 6)
        Tex(DOT, EX(bx), EY(by + 1 * sc), 7.2 * sc * K, 7.2 * sc * K, 0, 1, 0.23, 0.16, 1, false, 5)
        Tex(WHITE, EX(bx), EY(by - 1 * sc), 2 * sc * K, 2 * sc * K, 0, 1, 0.86, 0.78, 0.8, false, 6)
        Glow(bx, by, 7, 1, 0.24, 0.16, 0.6, 6)
      elseif ts >= B145 then
        local u = ts - B145
        local mx = (X0 + x1) / 2
        if not s.bang then
          s.bang = true
          ns:PlayGatherFx("SkEngBang")
          ERing(s, mx, 0, 6, 90, 0.55, 1, 0.96, 0.86, 1)
          s.ring2, s.ring3 = true, true
          local cols = { { 1, 0.88, 0.63 }, { 1, 1, 1 }, { 1, 0.6, 0.25 }, { 0.72, 0.56, 0.23 } }
          for q = 0, 25 do
            local c = cols[q % 4 + 1]
            local px, py = X0 + math.random() * (XR - X0), (math.random() - 0.5) * h
            local sz = (1 + math.random()) * 2 * K
            if q % 3 == 0 then Bit(EX(px), EY(py), R(-80, 80) * K, R(40, 160) * K, 280 * K, sz, R(0.9, 1.4), c[1], c[2], c[3], 12)
            else Spray(EX(px), EY(py), R(-80, 80) * K, R(40, 160) * K, 280 * K, sz, R(0.9, 1.4), c[1], c[2], c[3]) end
          end
        end
        if u >= 0.08 and s.ring2 then s.ring2 = false; ERing(s, mx, 0, 6, 130, 0.55, 1, 0.86, 0.63, 0.7) end
        if u >= 0.18 and s.ring3 then s.ring3 = false; ERing(s, mx, 0, 6, 170, 0.55, 1, 0.86, 0.63, 0.7) end
        if u < 0.35 then
          local a = 1 - u / 0.35
          Glow(mx, 0, 190 * (1 - 0.4 * a), 1, 0.98, 0.91, 0.9 * a, 7)
          Glow(mx, 0, 70, 1, 1, 0.98, a, 7)
        end
        -- the victory fountain (VF149): golden sparks out of the recipe as the row spins back up
        local v = u - 0.95
        if v >= 0 and v <= 1.2 then
          local ux = UX / K
          if v < 0.8 and Chance(s, t, 0.9) then
            local cols = { { 1, 0.83, 0.42 }, { 1, 0.94, 0.69 }, { 1, 0.69, 0.25 } }
            for q = 0, 1 do
              local c = cols[math.random(3)]
              if q == 1 then Bit(EX(ux + R(-4, 4)), EY(-8), R(-35, 35) * K, R(90, 160) * K, 220 * K, 2.8 * K, R(0.9, 1.3), c[1], c[2], c[3], 6)
              else Spray(EX(ux + R(-4, 4)), EY(-8), R(-35, 35) * K, R(90, 160) * K, 220 * K, 2.8 * K, R(0.9, 1.3), c[1], c[2], c[3]) end
            end
          end
          Glow(ux, 0, 24 * (1 - v / 1.2) + 6, 1, 0.86, 0.47, 0.6 * (1 - v / 1.2), 6)
        end
      end
      -- the glint running along the row after a point (glint132)
      if ha >= 0.1 and ha < 0.7 then
        local last = -1
        for _, g in ipairs(G) do if g.on then last = g.k end end
        if last >= 0 then local gl = (ha - 0.1) / 0.6; Glow(lerp(x0, x0 + (last + 1) * sw, gl), -rB * 0.6, 7, 1, 0.98, 0.9, 0.7 * (1 - gl), 3) end
      end
      -- the trolley and its arm (fetch136): it carries the cog from the drum to its drawing and seats it, goes back to the
      -- drum, pulls the next one out and rests there with it (the page carried it on to its drawing: in game each banner
      -- is one point, so it always starts from the drum); gone after the blast
      if ts < B145 then
        local yt = -hh
        local kN
        for _, g in ipairs(G) do if not g.on then kN = g; break end end
        local L
        for i = #G, 1, -1 do local g = G[i]; if g.on and not g.pre and g.a < 0.96 then L = g; break end end
        local px0, py0 = x0 - 1, -7
        local tx, hy = nil, -3 + math.sin(t * 3) * 0.7
        local carry, sc, turn, sway, wob, fx, armTo, sxF, spinC, clipped = kN, 1.15, 0.82, 0, math.sin(t * 1.7) * 0.18, nil, nil, 1, 0, false
        if L then
          local a, nx = L.a, G[L.k + 2]
          carry = (nx and not nx.on) and nx or nil
          if a < 0.12 then tx, hy, carry = L.x, 0, nil
          elseif a < 0.22 then tx, hy, carry = L.x, lerp(0, -6, (a - 0.12) / 0.1), nil
          elseif a < 0.7 then
            local px = x0 - 3
            if a < 0.42 then tx = lerp(L.x, px, io(clamp((a - 0.22) / 0.2))); armTo = { tx, -6 }; carry = nil
            elseif a < 0.5 then tx = px; armTo = { px, -6 + 5 * math.sin((a - 0.42) / 0.08 * math.pi / 2) }; carry = nil
            else
              local u = clamp((a - 0.5) / 0.12)
              tx = lerp(px, x0 + 1, u)
              if carry then fx, hy, turn, sc, wob = lerp(px, x0 + 1, eOut(u)), lerp(0, -3, u), 1, lerp(0.35, 1.15, eOut(u)), 0 end
            end
          else -- (back to its rest by the drum with the next cog, where every banner starts: the same in both modes)
            local u = io(clamp((a - 0.7) / 0.26))
            tx, hy = lerp(x0 + 1, px0, u), lerp(-3, py0, u)
          end
        elseif carry then tx, hy = px0, py0 + math.sin(t * 3) * 0.5
        else tx = px0 end
        local lineUp = 0
        -- (every banner starts with the arm resting by the drum: the point that finishes a cog carries it over to its
        -- drawing and lowers it in by the hit; one that only inks a wedge leaves it resting)
        if carry and not (L and L.a < 0.96) then
          local a = carry.a
          if a >= -0.42 and a < -0.17 then local u = (a + 0.42) / 0.25; tx, hy, sway = lerp(px0, carry.x, io(u)), lerp(py0, -5, u), math.sin(u * math.pi) * 0.4
          elseif a >= -0.17 and a < 0 then
            local u = (a + 0.17) / 0.17
            local e3 = u * u * u
            tx, hy, sc, turn, wob, lineUp = carry.x, lerp(-5, 0, e3), lerp(1.15, 1, e3), lerp(0.82, 1, e3), wob * (1 - u), u
          end
        end
        if lineUp > 0 and carry then Glow(carry.x, 0, carry.r + 4, 0.81, 0.89, 1, 0.7 * lineUp, 2) end
        local cx, cy = (fx or tx) - math.sin(sway) * 7, hy + (1 - math.cos(sway)) * 7
        if carry then
          if lineUp > 0 then Tex(DOT, EX(cx + (sc - 1) * 20), EY((sc - 1) * 20), 2 * carry.r * sc * K, 2 * carry.r * sc * K, 0, 0, 0, 0, 0.35, false, 2) end
          Cog(cx, cy, carry.r * sc, carry.rot + wob + sway + spinC, carry.nt, carry.col, 1, sxF, 1, 3)
        end
        local tipX, tipY = tx, hy
        if armTo then tipX, tipY = armTo[1], armTo[2] elseif carry then tipX, tipY = cx, cy end
        Arm(tx, yt + 3.5, tipX, tipY)
        Tex(WHITE, EX(tx), EY(yt + 3.1), 7 * K, 3.2 * K, 0, GOLD[1], GOLD[2], GOLD[3], 1, false, 6)
      end
      -- the rings (steam puffs drift)
      for i = #s.rings, 1, -1 do
        local o = s.rings[i]
        local age = t - o[1]
        if age >= o[6] then table.remove(s.rings, i)
        elseif age >= 0 then
          local a = 1 - age / o[6]
          local rr = (o[4] + (1 - a) * o[5]) * K
          RingTex(EX(o[2] + o[11] * age), EY(o[3] + o[12] * age), rr, rr, 1.6 * a * K, o[7], o[8], o[9], a * o[10], 7)
        end
      end
      -- the recipe thrown up by the blast and landing back (V.unlockY), the shake (V.shake)
      local u = ts - B145
      s.iconDy = (ts >= B145 and u < 0.95) and 72 * math.sin(math.pi * u / 0.95) * K or (u >= 0.95 and u < 1.15) and 4 * math.sin((u - 0.95) / 0.2 * math.pi) * K or 0
      local sh = ts < 0 and 0 or ts < 1.25 and 2.5 * ts / 1.25 or ts < B145 and 0 or math.max(0, 1 - (ts - B145) / 0.6) * 7
      s.dx, s.dy = (math.random() - 0.5) * sh * K, (math.random() - 0.5) * sh * 0.7 * K
      if s.reached then Payoff(s, t - (CLOSE_AT + 2.45), H) end
      if s.reached and t >= CLOSE_AT + 2.45 and not s.payS then s.payS = true; ns:PlayGatherFx("SkEngPay") end
      s.lastT = t
    end,
  }
end

---------------------------------------------------------------------------
-- Cooking (skillup-p2-old-rounds.js r167('B', K183): the angled board cleaver, chop v3 (chopV174), the slice ripple with
-- the salt shaker, the apex shing, the board shockwave + chunk spray, finale v2 fin179, sound v3 SX183): a board seen from
-- about 30 degrees with the ingredient along it (carrot, cucumber or sausage links; another one after each finale); at
-- most 15 slices to the next recipe, a long gap scores the notch deeper each point. Each point the cleaver glides to the
-- cut, rises on an elbow arc, hangs with a glint, swings down and bites; the slice pops out, flips and lands. Reaching
-- the recipe: slam, the slices jump, one slash halves them, they mince finer; the cleaver flips, hangs and sticks; the
-- mince clouds up into a wooden bowl, the shaker sprinkles, the bowl hops into the recipe.
---------------------------------------------------------------------------
do
  local FB, FP = 1.3, 1.65
  local L0 = FP + 0.07
  local UP = 0.85
  local E, CY, BT = 224, -2, 2.5
  local REST = CY - 6.5
  local CKCOL = { { 0.97, 0.63, 0.25 }, { 0.72, 0.88, 0.56 }, { 0.78, 0.42, 0.29 } }   -- ingCol170
  local MC = { { { 0.88, 0.44, 0.1 }, { 1, 0.69, 0.38 } }, { { 0.18, 0.42, 0.16 }, { 0.85, 0.93, 0.69 } }, { { 0.54, 0.19, 0.09 }, { 0.82, 0.48, 0.32 } } }
  local ckIng, ckNext = math.random(0, 2), nil
  local function EX(px) return px * K end
  local function EY(py) return -py * K end
  local function hash(x) local v = math.sin(x * 12.9898) * 43758.5453; return v - math.floor(v) end
  local function Rot(x, y, px, py, a) -- (page coords, y down: turn (x, y) round (px, py) like the canvas)
    local c, s = math.cos(a), math.sin(a)
    return px + (x - px) * c - (y - py) * s, py + (x - px) * s + (y - py) * c
  end
  local function Span(file, xa, xb, ua, ub, yc, hh, va, vb, cxa, cxb, r, g, b, a, sub) -- (a horizontal strip: page x xa..xb
    -- shows u ua..ub, clipped to cxa..cxb; yc, hh its middle and height in page px, v va..vb)
    local la, lb = math.max(xa, cxa or xa), math.min(xb, cxb or xb)
    if lb <= la + 0.01 or a <= 0.004 then return end
    local ka, kb = (la - xa) / (xb - xa), (lb - xa) / (xb - xa)
    nTex = nTex + 1
    local tx = Pool(texs, nTex, top, file, EX((la + lb) / 2), EY(yc), (lb - la) * K, hh * K, 0, r or 1, g or 1, b or 1, a, false, sub)
    tx:SetTexCoord(lerp(ua, ub, ka), lerp(ua, ub, kb), va or 0, vb or 1)
    tx._tc = true
  end
  local function CR(x) return lerp(4.8, 2.4, clamp(1 - (E - x) / 230)) end -- (the carrot's radius along it)
  local function Link(l, r, sq, cxa, cxb, va, sub) -- (link172 sliced: rounded ends kept, the middle stretched)
    local R, hh = 3.9, 8 * sq
    local yc = CY + 4.5 + (CY - (CY + 4.5)) * sq + (va and (va * 8 * sq) / 2 or 0)
    local h2 = hh * (1 - (va or 0))
    local file = MEDIA .. "SkLink.tga"
    if r - l < 2 * R then Span(file, l, r, 0, 1, yc, h2, va or 0, 1, cxa, cxb, 1, 1, 1, 1, sub); return end
    Span(file, l, l + R, 0, R / 16, yc, h2, va or 0, 1, cxa, cxb, 1, 1, 1, 1, sub)
    Span(file, l + R, r - R, R / 16, 1 - R / 16, yc, h2, va or 0, 1, cxa, cxb, 1, 1, 1, 1, sub)
    Span(file, r - R, r, 1 - R / 16, 1, yc, h2, va or 0, 1, cxa, cxb, 1, 1, 1, 1, sub)
  end
  -- the ingredient from a to its end (squashed to sq about its foot; with cxa..cxb only its near half there: the part
  -- the page draws over the blade)
  local function Food(ii, a, sw, notchX, depth, sq, cxa, cxb, dx, dy)
    dx, dy = dx or 0, dy or 0
    local near = cxa ~= nil
    if ii < 2 then
      if not near and E > a + 1 then Tex(DOT, EX((a + E) / 2 + 1 + dx), EY(CY + 5 + dy), ((E - a) + 6) * K, 4.4 * K, 0, 0.16, 0.08, 0.03, 0.35, false, -7) end
      local yc = CY + 4.5 + (CY - (CY + 4.5)) * sq + dy
      local va = near and (15.2 / 32) or 0
      local vb = near and (25.2 / 32) or 1
      local hh = 32 * sq * (vb - va)
      local ycc = yc - 16 * sq + (va + vb) / 2 * 32 * sq
      Span(MEDIA .. "SkFood" .. ii .. ".tga", -8 + dx, 248 + dx, 0, 1, ycc, hh, va, vb, math.max(cxa or a, a) + dx, (cxb or 248) + dx, 1, 1, 1, 1, near and 3 or -6)
      if not near and E > a + 1 then
        local rr = (ii == 0 and CR(a) or 4.3) - 0.4
        if ii == 0 then Tex(DOT, EX(a + 0.6 + dx), EY(CY + dy), 3 * K, 2 * rr * K * sq, 0, 1, 0.82, 0.54, 1, false, -5)
        else Tex(DOT, EX(a + 0.6 + dx), EY(CY + dy), 3 * K, 2 * rr * K * sq, 0, 0.85, 0.93, 0.69, 1, false, -5) end
        if depth > 0 and notchX < E then
          local rn = ii == 0 and CR(notchX) or 4.3
          Ln(EX(notchX + dx), EY(CY - rn + dy), EX(notchX + dx), EY(CY - rn + 2 * rn * depth + dy), 1.1 * K, 0.16, 0.06, 0.02, 0.9, -5)
        end
      end
      return
    end
    -- the sausage: links of the slot width, twisted between
    if not near and E > a + 1 then Tex(DOT, EX((a + E) / 2 + 1 + dx), EY(CY + 5 + dy), ((E - a) + 4) * K, 4 * K, 0, 0.16, 0.08, 0.03, 0.35, false, -7) end
    local l = 0
    while l < E - 0.5 do
      local la, ra = math.max(a, l), math.min(E, l + sw)
      if ra > la + 1.5 then Link(la + 0.7 + dx, ra - 0.7 + dx, sq, cxa and cxa + dx, cxb and cxb + dx, near and 0.4 or nil, near and 3 or -6) end
      l = l + sw
    end
    if not near then
      l = sw
      while l < E - 1 do
        if l > a + 1 then
          Tex(DOT, EX(l + dx), EY(CY + dy), 2 * K, 4 * K * sq, 0, 0.42, 0.14, 0.07, 1, false, -5)
          if depth > 0 and math.abs(l - notchX) < 0.6 then Ln(EX(l + dx), EY(CY - 3.9 + dy), EX(l + dx), EY(CY - 3.9 + 7.8 * depth + dy), 1 * K, 0.12, 0.03, 0.02, 0.9, -5) end
        end
        l = l + sw
      end
    end
  end
  local function Piece(ii, x, y, sx, sy, rot, a, ps, lp, half, sub) -- (a slice: coin or sausage piece, whole or a half)
    local file, d
    if ii < 2 then file, d = MEDIA .. "SkCoin" .. (half or "") .. ii .. ".tga", 64 / 4.5 * ps
    else file, d = MEDIA .. "SkSaus" .. (half or "") .. ".tga", 64 / 3.5 * lp / 14 end
    if math.abs(sx - sy) > 0.01 then rot = 0 end
    Tex(file, EX(x), EY(y), d * sx * K, d * sy * K, -(rot or 0), 1, 1, 1, a or 1, false, sub or 4)
  end
  local function CleaverTex(qx, qy, ang, s, a, sub) Tex(MEDIA .. "SkCleaver.tga", EX(qx), EY(qy), 32 * s * K, 32 * s * K, -ang, 1, 1, 1, a or 1, false, sub or 1) end
  local function Cleaver(x, e, rot, s, A, Px, Py, a, sub) -- (cleaver169, turned on the page's elbow by A)
    local qx, qy = Rot(x + 7 * s, e - 5 * s, x + 20 * s, e - 7.5 * s, rot or 0)
    if A and A ~= 0 then qx, qy = Rot(qx, qy, Px, Py, A) end
    CleaverTex(qx, qy, (rot or 0) + (A or 0), s, a, sub)
  end
  local function ArcCleaver(c, t, a, sub) -- (drawArc174: the cleaver on the elbow arc, its glint while it hangs)
    local s = c.s
    local Px, Py = c.x + 40, c.e - 6
    Cleaver(c.x, c.e, c.w or 0, s, c.A or 0, Px, Py, a, sub)
    if c.glint then
      local gx, gy = Rot(c.x - 5 * s, c.e - 9.5 * s, c.x + 20 * s, c.e - 7.5 * s, c.w or 0)
      gx, gy = Rot(gx, gy, Px, Py, c.A or 0)
      Tex(MEDIA .. "SkStar.tga", EX(gx), EY(gy), 7.2 * 1.6 * K, 7.2 * 1.6 * K, -t * 4, 1, 1, 1, 1, true, 2)
    end
  end
  local function Spin(X, Y, a, glint, t) -- (fin179's spin: the cleaver turned about (X, Y))
    local ox, oy = Rot(-5.5 + 7 * 1.1, 6.6 - 5 * 1.1, 0, 0, a)
    CleaverTex(X + ox, Y + oy, a, 1.1)
    if glint then local gx, gy = Rot(-10, -3, 0, 0, a); Tex(MEDIA .. "SkStar.tga", EX(X + gx), EY(Y + gy), 16 * K, 16 * K, -t * 4, 1, 1, 1, 1, true, 2) end
  end
  local function Shaker(x, y, rot, h) -- (shaker175: its base at (x, y))
    local cx, cy = Rot(x, y - 6, x, y, rot or 0)
    Tex(MEDIA .. "SkShaker.tga", EX(cx), EY(cy), 16 * K, 16 * K, -(rot or 0), 1, 1, 1, 1, false, -6)
  end
  local function Chop(o, a, b, rest, low) -- (chopV174: glide, rise on the elbow, hang, swing, bite, lift back)
    if not o or o < -0.72 or o > 0.5 then return nil end
    local te = math.max(0, o - 0.05)
    if o < -0.47 then local u = eOut(clamp((o + 0.72) / 0.25)); return { x = lerp(a, b, u), e = rest - 2 * math.sin(math.pi * u), A = 0, w = 0, s = 1.1 } end
    if o < -0.18 then local u = eOut(clamp((o + 0.47) / 0.29)); return { x = b, e = lerp(rest, low, u), A = UP * u, w = 0.3 * u, s = 1.1 - 0.15 * u } end
    if o < -0.09 then local u = clamp((o + 0.18) / 0.09); return { x = b, e = low, A = UP, w = 0.3 + 0.04 * math.sin(math.pi * u), s = 0.95, glint = true } end
    if o < 0 then local u = clamp((o + 0.09) / 0.09); local q = u * u; return { x = b, e = low, A = lerp(UP, -0.03, q), w = lerp(0.3, 0, q), s = lerp(0.95, 1.2, q), smear = u } end
    if te < 0.06 then return { x = b, e = low, A = -0.03 * (1 - te / 0.06), w = 0, s = lerp(1.2, 1.1, te / 0.06), bite = true } end
    if te < 0.16 then return { x = b, e = low, A = 0, w = 0, s = 1.1, bite = true } end
    local u = clamp((te - 0.16) / 0.29)
    return { x = b, e = lerp(low, rest, eOut(u)), A = 0, w = 0.12 * math.sin(u * 15) * (1 - u), s = 1.1, bite = u < 0.5 }
  end
  local function Wave(s, ot, c) -- (FX176.wave: the board shockwave out from the cut)
    if ot < 0 or ot > 0.4 then return end
    local u = ot / 0.4
    local d, al = 4 + 70 * eOut(u), 1 - u
    Tex(WHITE, EX(c), EY(BT + 0.75), 2 * d * K, 2.5 * K, 0, 1, 0.86, 0.63, 0.14 * al, true, 6)
    for _, sg in ipairs({ -1, 1 }) do
      Ln(EX(c + sg * d), EY(BT + 0.6), EX(c + sg * math.max(2, d - 3 - 12 * al)), EY(BT + 0.6), (0.5 + 1.6 * al) * K, 1, 0.94, 0.78, 0.95 * al, 6)
    end
    if ot < 0.1 then Ln(EX(c - 0.5), EY(CY - 6), EX(c - 0.5), EY(BT + 1), 1.6 * K, 1, 1, 1, 1 - ot / 0.1, 6) end
  end
  local function ERing(s, px, py, size, grow, life, r, g, b, a) s.rings[#s.rings + 1] = { s.now, px, py, size, grow, life, r, g, b, a } end
  local function Flash(s, px, py, r, a, life) s.flashes[#s.flashes + 1] = { s.now, px, py, r, a, life or 0.15 } end
  local function Bits(px, py, n, vxa, vxb, vya, vyb, g, life, size, cols, sq)
    for q = 0, n - 1 do
      local c = cols[q % #cols + 1]
      if sq then Bit(EX(px), EY(py), R(vxa, vxb) * K, R(vya, vyb) * K, g * K, size * 2 * K, life, c[1], c[2], c[3], R(-11, 11))
      else Spray(EX(px), EY(py), R(vxa, vxb) * K, R(vya, vyb) * K, g * K, size * 2 * K, life, c[1], c[2], c[3]) end
    end
  end
  KIND.Cooking = {
    payAt = CLOSE_AT + 2.95,
    lift = 30, drop = 9, -- (the cleaver rises well above the bar; the board's edge below it)
    Start = function(s)
      s.run = Run("cook")
      s.rings, s.flashes = {}, {}
      if ckNext then ckIng, ckNext = ckNext, nil end
      s.ii = ckIng
      s.p0, s.p1 = math.floor(s.f0 * s.n + 0.5), math.floor(s.f1 * s.n + 0.5)
    end,
    Draw = function(s, t)
      s.now = t
      local ii = s.ii
      local n = math.max(1, s.n)
      local N = math.min(n, 15)
      local per, x0, x1 = n / N, 0, 230
      local sw = (x1 - x0) / N
      local ps = clamp((sw / 10.5 - 1) / 0.5) * 0.5 + 1
      local lp = math.min(sw - 1.4, 18)
      local function sx(k) return x0 + (k + 0.5) * sw end
      local function restAt(k) return sx(k) - 2.5, CY + (ii == 2 and 4 or 4.5) end
      local ot = t - HIT_AT
      local o = (ot > -0.9 and ot < 1.3) and ot or nil
      local ts = s.reached and t - CLOSE_AT or -1
      local sdx, sdy = 0, 0
      local cutA, cutB = math.floor(s.p0 / per + 1e-6), math.floor(s.p1 / per + 1e-6)
      local cutBy = cutB > cutA and math.min(N - 1, cutB - 1) or -1
      -- the board (its whole width, the shaker's corner too)
      Tex(MEDIA .. "SkBoard.tga", EX(-28 + 132), EY(-8 + 16.5), 264 * K, 33 * K, 0, 1, 1, 1, 1, false, -8)
      if ts < 0 then
        -- the chop: the sounds, the cut so far, the cleaver's path
        if ot >= 0.05 and not s.chopS then s.chopS = true; Hit(s, ii == 2 and "SkCookChopS" or "SkCookChopV", s.p1 % 5 + 1) end
        if ot >= 0.6 and cutBy >= 0 and not s.landS then s.landS = true; Hit(s, ii == 2 and "SkCookLandS" or "SkCookLandV", s.p1 % 5 + 1) end
        local vD = ot >= 0 and s.p1 or s.p0
        local done = math.min(N, math.floor(vD / per + 1e-6))
        local part = done >= N and 0 or clamp(vD / per - done)
        local function bx(k) return math.min(E - 2, x0 + (k + 1) * sw) end
        local a = math.min(E, x0 + done * sw)
        local anim, te = -1, 0
        if o and o >= 0 and o < 0.95 then anim = cutBy; te = math.max(0, o - 0.05) end
        local jolt, sq = 0, 1
        if o and o >= 0 and o < 0.55 then
          local k = anim >= 0 and 1.8 or 0.8
          jolt = o < 0.05 and k or k * math.exp(-te * 11) * math.cos(te * 40)
          if te < 0.12 then sq = 1 - (anim >= 0 and 0.14 or 0.07) * (1 - te / 0.12) end
          if o >= 0.05 and o < 0.15 then local m = 1.2 * (1 - (o - 0.05) / 0.1); sdx, sdy = (math.random() - 0.5) * 2 * m, (math.random() - 0.5) * 2 * m end
        end
        sdy = sdy + jolt
        local tgt = bx(math.min(N - 1, math.floor(s.p1 / per - 1e-6)))
        local c = o and Chop(o, math.min(E - 2, a), tgt, REST, BT) or nil
        if not c then c = { x = math.min(E - 2, math.max(x0, a)), e = REST, A = 0, w = 0, s = 1.1 } end
        -- the ripple: a hop wave back through the slices, the shaker last
        local function ripple(k)
          if not o or o < 0.05 or o > 1.3 then return 0 end
          local sI, amp = cutBy >= 0 and cutBy - 1 or done - 1, cutBy >= 0 and 3.4 or 1.8
          if k > sI then return 0 end
          local tj = o - 0.1 - (sI - k) * 0.035
          return (tj > 0 and tj < 0.16) and amp * math.sin(math.pi * tj / 0.16) or 0
        end
        for k = 0, done - 1 do
          local nx = x0 + (k + 1) * sw + (hash(k + 3) - 0.5) * 1.4
          Ln(EX(nx - 0.6), EY(CY + 3.6), EX(nx + 0.4), EY(CY + 5.4), 0.7 * K, 0.27, 0.16, 0.06, 0.5, -7)
        end
        local hs = ripple(-1) * 1.3
        if o then
          local s1 = (cutBy >= 0 and cutBy - 1 or done - 1) + 1
          if o - 0.1 - s1 * 0.035 >= 0.08 and not s.salt then s.salt = true; Bits(x0 - 15, CY - 1 - 12, 5, -9, 9, 14, 28, 90, 0.45, 0.8, { { 0.97, 0.96, 0.93 }, { 0.42, 0.38, 0.35 } }) end
        end
        Tex(DOT, EX(x0 - 14), EY(CY), (8 - hs * 0.6) * K, 2.8 * K, 0, 0.16, 0.08, 0.03, 0.3, false, -7)
        Shaker(x0 - 15, CY - 1 - hs, 0.06 * hs * math.sin(t * 40))
        Food(ii, a, sw, bx(done), part, sq)
        -- the cleaver (a smear on the swing), then the near half of the food over its edge while it is in the cut
        if c.smear then
          for g = 3, 1, -1 do
            local q = math.max(0, c.smear - g * 0.2)
            if q > 0 then local qq = q * q; ArcCleaver({ x = c.x, e = c.e, A = lerp(UP, -0.03, qq), w = lerp(0.3, 0, qq), s = lerp(0.95, 1.2, qq) }, t, 0.24 / g, 0) end
          end
        end
        ArcCleaver(c, t, 1, 1)
        if c.bite or (c.smear and c.smear > 0.85) then Food(ii, a, sw, 0, 0, sq, c.x - 8, c.x + 32) end
        -- the slices, in front of the cleaver; the one cut pops out, flips and lands
        for k = 0, done - 1 do
          local rx, ry = restAt(k)
          ry = ry - ripple(k)
          if anim >= 0 and k == anim - 1 and te > 0.55 and te < 0.7 then rx = rx - 1.2 * math.sin(math.pi * (te - 0.55) / 0.15) end
          if k ~= anim then Piece(ii, rx, ry, 1, 1, ii == 2 and 0 or -0.15, 1, ps, lp)
          else
            local cutX = x0 + (k + 1) * sw
            if te < 0.05 then
              local p = te / 0.05
              if ii == 2 then Piece(ii, sx(k) - 1.5 * p, CY + 0.5, 1, 1, 0, 1, ps, lp, nil, 5)
              else Piece(ii, cutX - 3 - p, CY + 1, 0.35, 1.73, 0, 1, ps, lp, nil, 5) end
            else
              local u = clamp((te - 0.05) / 0.5)
              local e = eOut(u)
              local land = (te > 0.55 and te < 0.63) and math.sin(math.pi * (te - 0.55) / 0.08) or 0
              local b2 = (te >= 0.63 and te < 0.78) and 2.5 * math.sin(math.pi * (te - 0.63) / 0.15) or 0
              local x0p, y0p = ii == 2 and sx(k) - 1.5 or cutX - 4, ii == 2 and CY + 0.5 or CY + 1
              local x, yy = lerp(x0p, rx, e), lerp(y0p, ry, u) - 13 * math.sin(math.pi * u) ^ 0.7 - b2
              if ii == 2 then
                if land > 0 then Piece(ii, x, yy, 1 + 0.12 * land, 1 - 0.22 * land, 0, 1, ps, lp, nil, 5)
                else Piece(ii, x, yy, 1, 1, 2 * math.pi * eOut(math.min(1, u / 0.85)), 1, ps, lp, nil, 5) end
              else
                local fsx, fsy = lerp(0.35, 1, e), lerp(1.73, 1, e)
                fsy = fsy * math.max(0.12, math.abs(math.cos(2 * math.pi * eOut(math.min(1, u / 0.85))))) * (1 - 0.28 * land)
                fsx = fsx * (1 + 0.14 * land)
                Piece(ii, x, yy, fsx, fsy, -0.15 * e, 1, ps, lp, nil, 5)
              end
              -- the shing as it peaks (FX176.shing)
              if te >= 0.24 and te <= 0.48 then
                local hu = (te - 0.24) / 0.24
                local hx, hy = x, yy + b2
                local st = 8 * math.sin(math.pi * hu)
                Tex(MEDIA .. "SkStar.tga", EX(hx + 2), EY(hy - 2), 2.4 * st * K, 2.4 * st * K, -(0.4 + hu), 1, 0.96, 0.82, 1, true, 6)
                Ln(EX(hx - 9 * hu - 2), EY(hy - 2), EX(hx + 9 * hu + 6), EY(hy - 2), 1 * K, 1, 0.98, 0.86, 0.8 * math.sin(math.pi * hu), 6)
                if te > 0.3 and not s.shg then s.shg = true; for _ = 1, 3 do local F = Fx(); if F then local gx, gy = Scr(EX(hx + R(-4, 4)), EY(hy - 2 + R(-3, 3))); F.Glint(gx, gy, 7 * K, 0.4, 0, 1, 0.97, 0.88) end end end
              end
            end
          end
        end
        -- the cut's flash, the board shockwave, the chunks and their stain (FX176.wave, .chunks), crumbs and a ring
        if anim >= 0 and o > -0.02 and te < 0.1 then local cutX = x0 + (anim + 1) * sw; Ln(EX(cutX - 0.5), EY(CY - 5), EX(cutX - 0.5), EY(CY + 5), 1.2 * K, 1, 1, 1, 1 - te / 0.1, 6) end
        if o then Wave(s, o, c.x) end
        if o and o >= 0.03 and o <= 0.6 then
          local col = CKCOL[ii + 1]
          if not s.chunks then
            s.chunks = true
            Bits(c.x - 1, CY + 1, 12, -59, 36, 40, 105, 420, 0.6, 1.2, { col, col, { 1, 0.94, 0.85 } }, true)
            Bits(c.x - 2, BT, 4, -20, 20, 10, 25, 200, 0.3, 0.7, { { 1, 1, 1 } })
            Bits(c.x - 2, CY, 6, -55, -10, 15, 45, 260, 0.3, 0.8, { { 0.96, 0.93, 0.85 }, col })
            ERing(s, c.x, BT, 1.5, 12, 0.22, 1, 1, 1, 1)
          end
          local u = (o - 0.03) / 0.57
          Tex(DOT, EX(c.x - 3), EY(BT + 1.6), 2 * (3 + 2 * eOut(math.min(1, u * 4))) * K, 2.4 * K, 0, col[1], col[2], col[3], 0.65 * (1 - u), false, 4)
          for _, d in ipairs({ { -7, 0.8 }, { 2, 1.4 }, { -11, 2 } }) do Tex(DOT, EX(c.x + d[1]), EY(BT + d[2]), 1.4 * K, 1.4 * K, 0, col[1], col[2], col[3], 0.65 * (1 - u), false, 4) end
        end
      else
        -- the finale (fin179)
        local H2 = E - 18
        local SX, IX, BX, MM = (x0 + H2) / 2, H2 + 8, H2 - 19, 48
        local ux = UX / K
        local c = MC[ii + 1]
        local mv = ts - 0.8
        local mph = 2 * math.pi * (2.6 * mv + 3.4 * mv * mv)
        local mch = (mv > 0 and ts < FB) and math.floor(mph / (2 * math.pi) + 0.5) or (ts >= FB and 6 or 0)
        local lv = math.min(6, mch) / 6
        local function hitS(a0, d, m) if ts >= a0 and ts < a0 + d then local k = m * (1 - (ts - a0) / d); sdx, sdy = sdx + (math.random() - 0.5) * k, sdy + (math.random() - 0.5) * k end end
        hitS(0.14, 0.2, 2.4); hitS(L0, 0.3, 3)
        local va = ts < FB and 1.4 * ts / FB or (ts >= FP and ts < FP + 0.4) and 3 * (1 - (ts - FP) / 0.4) or 0
        sdx, sdy = sdx + (math.random() - 0.5) * 2 * va, sdy + (math.random() - 0.5) * 2 * va
        -- the sounds, one a beat
        if ts >= 0.14 and not s.f1S then s.f1S = true; ns:PlayGatherFx("SkCookSlam") end
        if ts >= 0.3 and not s.f2S then s.f2S = true; ns:PlayGatherFx("SkCookShhk") end
        if ts >= L0 and not s.f3S then s.f3S = true; ns:PlayGatherFx("SkCookThunk") end
        if ts >= 2.0 and not s.f4S then s.f4S = true; ns:PlayGatherFx("SkCookPour") end
        -- the bowl slides on, fills with the falling mince, hops into the recipe
        local bIn, bHop = clamp((ts - L0) / 0.3), clamp((ts - 2.6) / 0.35)
        local bxx = lerp(x0 - 22, BX, eOut(bIn))
        local byy = BT + 3 + ((ts > 2 and ts < 2.55) and 0.8 * math.abs(math.sin(ts * 30)) * (1 - (ts - 2) / 0.55) or 0)
        if bIn >= 1 and not s.bp then s.bp = true; Bits(BX, BT + 3, 6, -20, 20, 0, 8, 30, 0.7, 1.3, { { 0.9, 0.84, 0.75 } }) end
        local bsc = 1 - 0.3 * bHop
        if bHop > 0 then bxx = lerp(BX, ux, eOut(bHop)); byy = lerp(BT + 3, 4, bHop) - 24 * math.sin(math.pi * bHop) end
        local fill = clamp((ts - 2.0) / 0.5)
        if ts >= L0 and bHop < 1 then
          Tex(MEDIA .. "SkBowl.tga", EX(bxx), EY(byy - 4 * bsc), 32 * bsc * K, 32 * bsc * K, 0, 1, 1, 1, 1, false, 4)
          if fill > 0 then
            local fw = math.min(1, fill * 1.6)
            Tex(DOT, EX(bxx), EY(byy - 8 * bsc), 25.2 * fw * bsc * K, 5 * fw * bsc * K, 0, c[1][1], c[1][2], c[1][3], 1, false, 5)
            nTex = nTex + 1
            local mh = (2 + 2.5 * fill) * bsc
            local mt = Pool(texs, nTex, top, DOT, EX(bxx), EY(byy + (-8 - 2.5 * fill) * bsc - mh / 2), 23 * fw * bsc * K, mh * K, 0, c[1][1], c[1][2], c[1][3], 1, false, 5)
            mt:SetTexCoord(0, 1, 0, 0.5); mt._tc = true
            for q = 0, math.floor(9 * fill) - 1 do Tex(WHITE, EX(bxx + (-8 + hash(q + 3) * 16) * bsc), EY(byy + (-9 - 3.5 * fill * hash(q + 5)) * bsc), 1.3 * K, 1 * K, 0, c[2][1], c[2][2], c[2][3], 1, false, 6) end
          end
        end
        -- the shaker: home; a quick sprinkle over the full bowl, then home
        do
          local sx0, sy0, tpx, tpy = x0 - 15, CY - 1, BX - 10, BT - 16
          local px, py, sr = sx0, sy0, 0
          if ts >= 2.3 and ts < 2.45 then local p = (ts - 2.3) / 0.15; px, py, sr = lerp(sx0, tpx, p), lerp(sy0, tpy, p) - 12 * math.sin(math.pi * p), 2.3 * p
          elseif ts >= 2.45 and ts < 2.58 then
            px, py, sr = tpx, tpy, 2.3 + 0.3 * math.sin(ts * 55)
            local st = math.floor(ts * 45)
            if s.sb ~= st then
              s.sb = st
              Bits(tpx + 8, tpy + 4, 3, 15, 35, -25, -10, 160, 0.3, 0.9, { { 0.97, 0.96, 0.93 }, { 0.42, 0.38, 0.35 } })
              if st % 2 == 1 then local F = Fx(); if F then local gx, gy = Scr(EX(BX + R(-7, 7)), EY(BT - 7)); F.Glint(gx, gy, 9 * K, 0.35, 0, 1, 0.97, 0.88) end end
            end
          elseif ts >= 2.58 and ts < 2.85 then local p = (ts - 2.58) / 0.27; px, py, sr = lerp(tpx, sx0, p), lerp(tpy, sy0, p) - 12 * math.sin(math.pi * p), 2.3 * (1 - p) end
          if py >= sy0 - 0.01 then Tex(DOT, EX(sx0 + 1), EY(sy0 + 1), 8 * K, 2.8 * K, 0, 0.16, 0.08, 0.03, 0.3, false, -7) end
          Shaker(px, py, sr)
        end
        -- the slices: launched by the slam, halved by the slash, rain into a heap; the heap minces finer chop by chop,
        -- clouds up and pours into the bowl
        local slx = lerp(x0 - 12, E + 4, clamp((ts - 0.3) / 0.12))
        local function heapAt(j) local dx = (hash(j * 3 + 1) - 0.5) * 18; return H2 + dx, CY + 4.6 - math.max(0, (1 - math.abs(dx) / 10) * 8 * hash(j + 7)) end
        local function cloudAt(k) return BX - 16 + hash(k + 11) * 32, CY - 13 - hash(k + 13) * 7 end
        if mch <= 0 then
          for k = 0, N - 1 do
            local rx, ry = restAt(k)
            local up = eOut(clamp((ts - 0.14) / 0.18))
            local ay, r0 = ry - (13 + 4 * hash(k + 2)) * up, up * 5 * (hash(k) - 0.5)
            if ts < 0.3 or slx < rx then Piece(ii, rx, ay, 1, 1, r0 - 0.15, 1, ps, lp)
            else
              local cut = clamp((ts - 0.3 - (rx - x0) / (E - x0) * 0.12) / 0.1)
              for h, sg in ipairs({ -1, 1 }) do
                local j = k * 2 + h - 1
                local v = clamp((ts - 0.42 - k * 0.012) / 0.33)
                local hx, hy = heapAt(j)
                local x, yy = lerp(rx + sg * 2.5 * cut, hx, eOut(v)), lerp(ay, hy, v * v)
                Piece(ii, x, yy, 1, 1, r0 * (1 - v) - 0.15 + sg * 0.3 * v, 1, ps, lp, sg < 0 and "L" or "R")
                if cut > 0 then Tex(WHITE, EX(x), EY(yy - 0.7 * ps), 1.2 * K, 5 * ps * K, 0, c[2][1], c[2][2], c[2][3], 1, false, 5) end
              end
            end
          end
        elseif ts < L0 + 1.5 then
          local cnt = math.floor(lerp(2 * N, MM, lv) + 0.5)
          local sz = lerp(3.6, 1.4, lv)
          for k = 0, cnt - 1 do
            local hx, hy = heapAt(k)
            local rr = k
            local skip = false
            if ts >= L0 then
              local v = ts - L0 - (k % 7) * 0.01
              local p = eOut(clamp(v / 0.3))
              local cx2, cy2 = cloudAt(k)
              hx, hy = lerp(hx, cx2, p), lerp(hy, cy2, p) + math.sin(t * 6 + k) * p
              rr = rr + v * 6
              local w = clamp((ts - 2.0 - k * 0.004) / 0.3)
              if w >= 1 then skip = true elseif w > 0 then hx, hy = lerp(hx, BX + (hash(k + 4) - 0.5) * 14, w), lerp(hy, BT - 7, w * w) end
            end
            if not skip then
              Tex(DOT, EX(hx + 0.3), EY(hy + 0.4), 1.12 * sz * K, 1.12 * sz * K, 0, 0.16, 0.06, 0.02, 0.55, false, 4)
              Tex(DOT, EX(hx), EY(hy), sz * K, 0.88 * sz * K, 0, c[1][1], c[1][2], c[1][3], 1, false, 5)
              local ox, oy = Rot(-0.12 * sz, -0.12 * sz, 0, 0, rr)
              Tex(DOT, EX(hx + ox), EY(hy + oy), 0.56 * sz * K, 0.4 * sz * K, 0, c[2][1], c[2][2], c[2][3], 1, false, 6)
            end
          end
          if ts >= L0 then
            for j = 0, 7 do
              if ts >= L0 + 0.22 + j * 0.03 and not s["cs" .. j] then
                s["cs" .. j] = true
                local F = Fx()
                if F then local cx2, cy2 = cloudAt(j * 5); local gx, gy = Scr(EX(cx2), EY(cy2)); F.Glint(gx, gy, 12 * K, 0.35, 0, 1, 0.96, 0.82) end
              end
            end
          end
        end
        -- the ingredient's end (the carrot's greens, the cucumber's cap) flies into the bowl too
        local w = clamp((ts - 2.15) / 0.3)
        if w < 1 and ii < 2 then
          local ddx, ddy = 0, 0
          if ts >= L0 then local p = eOut(clamp((ts - L0) / 0.3)); ddx, ddy = lerp(0, BX + 6 - E, math.max(p * 0.3, w)), -16 * p * (1 - w) + lerp(0, BT - 6 - CY, w) end
          Food(ii, E, sw, 0, 0, 1, nil, nil, ddx, ddy)
        end
        -- the next ingredient slides on
        if ckNext and ts >= 3.3 then local si = clamp((ts - 3.3) / 0.5); Food(ckNext, x0, sw, 0, 0, 1, nil, nil, lerp(-80, 0, eOut(si)), 0) end
        if ts >= 0.14 and ts < 0.5 then Wave(s, ts - 0.14, SX) end
        if ts >= L0 and ts < L0 + 0.4 then Wave(s, ts - L0, IX) end
        -- the cleaver: lift, slam, the slash across, mince, flip and hang, stuck, pull free, home
        if ts < 0.14 then local p = ts / 0.14; Cleaver(lerp(E - 2, SX, p), lerp(REST, REST - 12, math.sin(math.pi * p * 0.8)) + (p > 0.8 and (p - 0.8) * 5 * (BT - REST + 12) or 0), 0.5 * math.sin(math.pi * p), 1.1)
        elseif ts < 0.3 then local p = (ts - 0.14) / 0.16; Cleaver(SX, lerp(BT, CY - 20, eOut(p)), 0, 1.1)
        elseif ts < 0.42 then
          Spin(slx, CY - 13, -math.pi / 2, false, t)
          Ln(EX(x0 - 12), EY(CY - 13), EX(slx), EY(CY - 13), 1.6 * K, 1, 0.98, 0.9, 0.9, 6)
        elseif ts < 0.8 then
          local p = clamp((ts - 0.42) / 0.3)
          Ln(EX(x0 - 12), EY(CY - 13), EX(E + 4), EY(CY - 13), 1.2 * K, 1, 1, 1, 1 - clamp((ts - 0.42) / 0.12), 6)
          Spin(lerp(E + 4, H2 - 4, eOut(p)), lerp(CY - 13, REST - 6, p), lerp(-math.pi / 2, 0, eOut(p)), false, t)
        elseif ts < FB then
          local cc = (1 + math.cos(mph)) / 2
          Cleaver(H2 - 4 + 5 * math.sin(mch * 2.3), lerp(BT, REST - 2, cc), 0.3 * cc, 1.1)
          if mch > 0 and s.fm ~= mch then
            s.fm = mch
            ns:PlayGatherFx((ii == 2 and "SkCookMinceS" or "SkCookMinceV") .. math.min(6, mch))
            Bits(H2, CY + 1, 5, -30, 30, 20, 60, 380, 0.35, 0.8, { c[1], c[2] }, true)
          end
        elseif ts < FP then local p = clamp((ts - FB) / 0.2); Spin(lerp(H2, H2 + 4, eOut(p)), lerp(CY - 6, CY - 34, eOut(p)), 4 * math.pi * eOut(p), p >= 1, t)
        elseif ts < L0 then local p = (ts - FP) / (L0 - FP); Spin(lerp(H2 + 4, IX + 5, p), lerp(CY - 34, BT - 6, p * p), 0, false, t)
        elseif ts < 2.9 then local v = ts - L0; Cleaver(IX, BT + 3, 0.12 * math.sin(v * 40) * math.exp(-v * 5), 1.1)
        else local p = clamp((ts - 2.9) / 0.55); Cleaver(lerp(IX, x0, eOut(p)), lerp(BT + 3, REST, math.min(1, p * 3)) - 6 * math.sin(math.pi * p), 0, 1.1) end
        if ts >= 0.14 and not s.slam then s.slam = true; Flash(s, SX, BT, 70, 0.45); ERing(s, SX, BT, 5, 70, 0.5, 1, 1, 1, 1) end
        if ts >= L0 and not s.stuck then
          s.stuck = true
          ckNext = (ii + 1 + math.random(0, 1)) % 3
          Flash(s, IX, BT, 110, 0.6)
          ERing(s, IX, BT, 6, 90, 0.6, 1, 1, 1, 1)
          ERing(s, IX, BT, 10, 140, 0.8, 1, 0.82, 0.44, 1)
          Bits(IX, CY, 12, -55, 55, 40, 100, 420, 0.5, 1, { c[1], c[2] }, true)
        end
        if s.reached and t >= CLOSE_AT + 2.95 and not s.payS then s.payS = true; ns:PlayGatherFx("SkCookPay") end
        Payoff(s, t - (CLOSE_AT + 2.95), 0.01)
      end
      -- the rings and the quick flashes
      for i = #s.rings, 1, -1 do
        local q = s.rings[i]
        local age = t - q[1]
        if age >= q[6] then table.remove(s.rings, i)
        elseif age >= 0 then
          local a = 1 - age / q[6]
          local rr = (q[4] + (1 - a) * q[5]) * K
          RingTex(EX(q[2]), EY(q[3]), rr, rr, 1.6 * a * K, q[7], q[8], q[9], a * q[10], 7)
        end
      end
      for i = #s.flashes, 1, -1 do
        local q = s.flashes[i]
        local age = t - q[1]
        if age >= q[6] then table.remove(s.flashes, i)
        else Tex(GLOW, EX(q[2]), EY(q[3]), 2.6 * q[4] * K, 2.6 * q[4] * K, 0, 1, 0.94, 0.86, q[5] * (1 - age / q[6]), true, 7) end
      end
      s.dx, s.dy = sdx * K, -sdy * K
      s.lastT = t
    end,
  }
end

---------------------------------------------------------------------------
-- Enchanting (enchant.html, the rotating whole, round 238; se192 'clean' + LOCK205 + FIN205): the dark runeblade is the
-- bar (the hilt left of it, the point at the recipe); a rune band charges, snaps forward and burns each point's rune
-- into the blade. Each finished sword takes an element with its own band, skill-up add-ons, finale and sounds: Fire
-- (the flame band; heat, a fire wave, a flare; finale the spear thrust with the big plume), Lightning (the crackling
-- band; charge, an arc burst, a chain back to the gem, crawling arcs; finale Thunderstrike v2), Arcane (the woven
-- band; a surge, the rune's echo, a stream to the gem, three missiles, a prism split; finale Starfall). The next
-- sword after a finale takes another element at random, never the same twice in a row (kept for the session only)
do
  local EN_HIT = 0.8            -- the hit (the band charges for .75 s before it)
  local EN_CLOSE = EN_HIT + 0.4 -- the bar fills: the finale starts (the page's closeAt)
  local GX, LEN = -1, 235       -- the blade: from page x -1 (the bar's start), 235 long (the point at 234)
  local TIP = GX + LEN
  local SW = { x0 = -28, w = 269.47, h = 33.68 } -- (the sword textures' frame: page x from the blade's start, its size)
  local EN = {
    fire = { fb = 1.3, fp = 1.65, snd = "Fire", ring = { 1, 0.72, 0.41 }, ringB = { 0.94, 0.47, 0.2 }, rune = { 1, 0.42, 0.1 },
      sh = { 1, 0.6, 0.25 }, auraS = { 1, 0.59, 0.27 }, glow = { 1, 0.51, 0.2 }, sheen = { 1, 0.86, 0.63 },
      spark = { { 1, 0.94, 0.75 }, { 1, 0.69, 0.25 }, { 1, 0.42, 0.1 } } },
    storm = { fb = 2.4, fp = 2.75, snd = "Storm", ring = { 0.72, 0.91, 1 }, ringB = { 0.35, 0.67, 0.94 }, rune = { 0.23, 0.66, 1 },
      sh = { 0.54, 0.83, 1 }, auraS = { 0.59, 0.84, 1 }, glow = { 0.43, 0.75, 1 }, sheen = { 0.82, 0.94, 1 },
      spark = { { 1, 1, 1 }, { 0.78, 0.93, 1 }, { 0.42, 0.77, 1 } } },
    arcane = { fb = 2, fp = 2.4, payD = 0.12, snd = "Arc", ring = { 0.78, 0.66, 1 }, ringB = { 0.59, 0.43, 0.94 }, rune = { 0.54, 0.35, 0.91 },
      sh = { 0.72, 0.56, 1 }, auraS = { 0.75, 0.63, 1 }, glow = { 0.67, 0.51, 1 }, sheen = { 0.88, 0.8, 1 },
      spark = { { 1, 1, 1 }, { 0.85, 0.75, 1 }, { 0.72, 0.56, 1 } } },
    order = { "fire", "storm", "arcane" }, i = math.random(1, 3),
  }
  local WH = { 1, 1, 1 }
  local RUNES = { { { 0, -1, 0, 1 }, { 0, -1, 0.7, -0.3 } }, { { 0, -1, 0, 1 }, { 0, -1, 0.7, -0.5 }, { 0, -0.2, 0.7, 0.3 } },
    { { -0.6, -1, 0.6, 1 }, { 0.6, -1, -0.6, 1 } }, { { 0, 1, 0, -1 }, { -0.6, -0.4, 0, -1 }, { 0, -1, 0.6, -0.4 } },
    { { 0, -1, 0.6, 0 }, { 0.6, 0, 0, 1 }, { 0, 1, -0.6, 0 }, { -0.6, 0, 0, -1 } }, { { -0.5, -1, -0.5, 1 }, { 0.5, -1, 0.5, 1 }, { -0.5, -0.6, 0.5, 0.2 } } }
  for _, r in ipairs(RUNES) do
    r.tot = 0
    for _, g in ipairs(r) do g.len = math.sqrt((g[3] - g[1]) ^ 2 + (g[4] - g[2]) ^ 2); r.tot = r.tot + g.len end
  end
  local O = { x = 0, y = 0 } -- (the thrust and the hit's jolt: the sword, the band and the effects move, not the frame)
  local function EX(mx) return (mx + O.x) * K end
  local function EY(my) return -(my + O.y) * K end
  local function h184(k) local v = math.sin(k * 127.1 + 311.7) * 43758.5453; return v - math.floor(v) end
  local function L2(x1, y1, x2, y2, th, c, a, sub) Ln(EX(x1), EY(y1), EX(x2), EY(y2), math.max(1, th * K), c[1], c[2], c[3], a, sub or 3) end
  local function G184(x, y, r, a, c, sub, rh) -- (glow184: a soft light; rh an ellipse's height)
    if a <= 0.004 then return end
    Tex(GLOW, EX(x), EY(y), 2 * r * K, 2 * (rh or r) * K, 0, c[1], c[2], c[3], math.min(1, a), true, sub or 2)
  end
  local function Veil(x, y, rx, ry, c, a, add, sub) -- (veil209: dark or light over a wide oval)
    if a <= 0.004 then return end
    Tex(GLOW, EX(x), EY(y), 2.6 * rx * K, 2.6 * ry * K, 0, c[1], c[2], c[3], math.min(1, a), add, sub or -8)
  end
  local function Star(x, y, r, a, rot, c, sub) -- (star4: a four-point star, r its reach)
    if a <= 0.004 or r <= 0 then return end
    Tex(MEDIA .. "SkStar.tga", EX(x), EY(y), 2 * r * K * 32 / 30, 2 * r * K * 32 / 30, -(rot or 0), (c or WH)[1], (c or WH)[2], (c or WH)[3], a, true, sub or 5)
  end
  local function ERing(x, y, rw, rh, w, c, a, add, sub) -- (an ellipse's stroke: RingTex in page px, additive or not)
    if a <= 0.004 or rw <= 0 then return end
    local want, best = w / math.max(rw, 0.5), 1
    for i = 2, 4 do if math.abs(math.log(AL_RW[i] / want)) < math.abs(math.log(AL_RW[best] / want)) then best = i end end
    local rt = 60 / (1 + AL_RW[best] / 2)
    Tex(MEDIA .. "SkRingW" .. best .. ".tga", EX(x), EY(y), 2 * rw * K * 64 / rt, 2 * rh * K * 64 / rt, 0, c[1], c[2], c[3], math.min(1, a), add, sub or 3)
  end
  -- the blade's columns xa..xb (page x from the bar's start): fills clipped to the blade (heat, pulses, sheens, flashes)
  local function BladeSpan(xa, xb, r, g, b, a, add, sub)
    xa, xb = math.max(xa, GX), math.min(xb, TIP + 0.5)
    if xb <= xa + 0.05 or a <= 0.004 then return end
    nTex = nTex + 1
    local tx = Pool(texs, nTex, top, MEDIA .. "SkEnBlade.tga", EX((xa + xb) / 2), EY(0), (xb - xa) * K, SW.h * K, 0, r, g, b, math.min(1, a), add, sub or -3)
    tx:SetTexCoord((xa - GX - SW.x0) / SW.w, (xb - GX - SW.x0) / SW.w, 0, 1)
    tx._tc = true
  end
  local function BladeGrad(xa, xb, c0, a0, c1, a1, n, add, sub) -- (a gradient along the blade, n strips)
    if xb <= xa then return end
    for i = 0, n - 1 do
      local u = (i + 0.5) / n
      BladeSpan(lerp(xa, xb, i / n), lerp(xa, xb, (i + 1) / n), lerp(c0[1], c1[1], u), lerp(c0[2], c1[2], u), lerp(c0[3], c1[3], u), lerp(a0, a1, u), add, sub)
    end
  end
  local function BladeGlow(cx, r, a, c0, c1, sub) -- (a radial light squeezed into the blade: strips fading out from cx)
    if a <= 0.004 or r <= 0 then return end
    for i = -4, 3 do
      local u = math.abs(i + 0.5) / 4
      BladeSpan(cx + i / 4 * r, cx + (i + 1) / 4 * r, lerp(c0[1], c1[1], u), lerp(c0[2], c1[2], u), lerp(c0[3], c1[3], u), a * (1 - u) ^ 1.2, true, sub or -2)
    end
  end
  local function Rune(r, x, y, s, q, c, a, lw, sub)
    local rr = RUNES[r % 6 + 1]
    local left = q * rr.tot
    for _, g in ipairs(rr) do
      if left <= 1e-6 or a <= 0.004 then return end
      local u = math.min(1, left / g.len)
      left = left - g.len
      L2(x + g[1] * s, y + g[2] * s, x + (g[1] + (g[3] - g[1]) * u) * s, y + (g[2] + (g[4] - g[2]) * u) * s, lw, c, a, sub or 0)
    end
  end
  local function rk(k) return (k * 5 + 2) % 6 end
  -- a lightning bolt (bolt202): a jagged line re-rolled rate times a second, grown to grow, three strokes
  local function Bolt(x0, y0, x1, y1, amp, w, E, seed, grow, rate, t, alpha)
    grow = grow == nil and 1 or clamp(grow)
    local dx, dy = x1 - x0, y1 - y0
    local L = math.sqrt(dx * dx + dy * dy)
    if L < 1 or grow <= 0 then return end
    local fr = math.floor(t * (rate or 22))
    local nx, ny = -dy / L, dx / L
    local n = math.max(3, math.min(7, math.floor(L / 7 + 0.5)))
    local fl = (0.65 + 0.35 * (h184(seed + fr * 7) > 0.2 and 1 or 0)) * (alpha or 1)
    local upto = grow * n
    local qx, qy = x0, y0
    for i = 1, math.ceil(upto) do
      local u = i / n
      local off = i < n and (h184(seed * 97 + fr * 13 + i) - 0.5) * amp * 2 * math.sin(u * math.pi) or 0
      local px, py = x0 + dx * u + nx * off, y0 + dy * u + ny * off
      local f = math.min(1, upto - (i - 1))
      if f < 1 then px, py = lerp(qx, px, f), lerp(qy, py, f) end
      L2(qx, qy, px, py, w * 2.4, E.glow, 0.22 * fl, 4)
      L2(qx, qy, px, py, w * 1.1, E.sh, fl, 5)
      L2(qx, qy, px, py, w * 0.5, WH, 0.95 * fl, 6)
      qx, qy = px, py
    end
  end
  local function Spark(x, y, vx, vy, g, size, life, c, file, vr) -- (spawn: page px and px/s, vy up)
    local F = Fx()
    if not F then return end
    local sx, sy = Scr(EX(x), EY(y))
    F.Fx({ file = file or DOT, x = sx, y = sy, size = 2 * size * K, life = life, r = c[1], gg = c[2], b = c[3], add = true,
      path = function(u) local tt = u * life; return vx * K * tt, (vy * tt - 0.5 * g * tt * tt) * K, 1, 1 - u, -(vr or 0) * tt end })
  end
  local function SRing(x, y, r0, r1, life, c) -- (spawn 'ring': a ring growing out and fading)
    local F = Fx()
    if not F then return end
    local sx, sy = Scr(EX(x), EY(y))
    F.Fx({ file = MEDIA .. "Ring.tga", x = sx, y = sy, size = 2 * r1 * K, life = life, add = true, r = c[1], gg = c[2], b = c[3],
      path = function(u) return 0, 0, lerp(r0 / r1, 1, eOut(u)), 1 - u end })
  end
  local function HitR(s, key, E, y) -- (hitR205: the recipe's rings and a spray of sparks, once)
    if s[key] then return end
    s[key] = true
    local ux = UX / K
    SRing(ux, y, 8, 34, 0.6, E.ring)
    SRing(ux, y, 4, 20, 0.45, WH)
    for q = 1, 18 do Spark(ux, y, (math.random() - 0.5) * 140, 10 + math.random() * 100, 140, 0.9 + math.random() * 0.7, 0.45 + math.random() * 0.3, E.spark[q % 3 + 1]) end
  end
  local function Flame(x, by, h, ang, sub) -- (flame197: a tongue of h page px from its base, pointing at ang; up = -pi/2)
    if h <= 0.3 then return end
    local S = h * 20 / 18
    local d = 9.5 / 20 * S
    Tex(MEDIA .. "SkEnFlame.tga", EX(x + math.cos(ang) * d), EY(by + math.sin(ang) * d), S * K, S * K, -(ang + math.pi / 2), 1, 1, 1, 1, true, sub or 4)
  end
  -- the band (bandFlame199 / bandStorm202 / bandWeave203): the back half behind the sword, the front over it
  local PX, PY = {}, {}
  local function Stroke(n, gw, gc, ga, w1, c1, a1, w2, c2, a2, sub)
    for i = 0, n, 2 do G184(PX[i], PY[i], gw, ga, gc, sub) end
    for i = 1, n do
      L2(PX[i - 1], PY[i - 1], PX[i], PY[i], w1, c1, a1, sub)
      if w2 then L2(PX[i - 1], PY[i - 1], PX[i], PY[i], w2, c2, a2, sub) end
    end
  end
  local function Band(el, rx, y, ry, back, alpha, sq, T)
    if alpha <= 0.004 then return end
    local E = EN[el]
    local rxx = ry * 0.3 * sq
    local a0 = back and math.pi * 0.5 or -math.pi * 0.5
    local sub = back and -6 or 1
    local n = 14
    if el == "fire" then
      local amp = 0.7
      for i = 0, n do
        local th = a0 + math.pi * i / n
        local w = 1 + amp * (0.12 * math.sin(3 * th - T * 8) + 0.08 * math.sin(5 * th + T * 13))
        local tp = math.max(0, -math.sin(th))
        PX[i] = rx + math.cos(th) * rxx * w
        PY[i] = y + math.sin(th) * ry * w - tp * tp * amp * (1.6 + 1.2 * math.sin(T * 11 + th * 3))
      end
      local al = alpha * (back and 0.5 or 1)
      Stroke(n, back and 2.6 or 4, { 1, 0.24, 0.04 }, 0.5 * al, back and 1.6 or 2.3, { 1, 0.54, 0.19 }, al, not back and 0.9, { 1, 0.95, 0.78 }, 0.95 * al, sub)
      if not back and math.random() < 0.06 * amp then Spark(rx + (math.random() - 0.5) * 3, y - ry - 2, (math.random() - 0.5) * 8, 14 + math.random() * 12, 0, 0.8, 0.5, math.random() < 0.5 and E.spark[2] or E.spark[3]) end
    elseif el == "storm" then
      local fr = math.floor(T * 20)
      for i = 0, n do
        local th = a0 + math.pi * i / n
        local w = 1 + 0.06 * math.sin(3 * th + T * 37) + 0.04 * math.sin(7 * th - T * 53)
        PX[i], PY[i] = rx + math.cos(th) * rxx * w, y + math.sin(th) * ry * w
      end
      local al = alpha * (back and 0.5 or (0.7 + 0.3 * (h184(fr) > 0.25 and 1 or 0.4)))
      Stroke(n, back and 2.4 or 3.6, { 0.35, 0.67, 1 }, 0.45 * al, back and 1.3 or 1.8, E.sh, al, not back and 0.7, { 0.94, 0.98, 1 }, 0.95 * al, sub)
      if back then return end
      local function at(th) return rx + math.cos(th) * rxx, y + math.sin(th) * ry end
      for j = 0, 1 do
        local s0 = h184(fr * 3 + j * 17) * math.pi - math.pi / 2
        local s1 = s0 + (0.5 + h184(fr + j * 5) * 0.7) * (h184(j + fr * 2) < 0.5 and -1 or 1)
        local px, py = at(s0)
        local qx, qy = at(math.max(-math.pi / 2, math.min(math.pi / 2, s1)))
        Bolt(px, py, qx, qy, 1.6, 0.55, E, fr * 4 + j, 1, 20, T, alpha)
        local th = h184(fr * 5 + j * 3) * math.pi - math.pi / 2
        if h184(fr * 9 + j) > 0.4 then local gx2, gy2 = at(th); G184(gx2, gy2, 4, 0.9 * alpha, { 0.86, 0.94, 1 }, 4) end
      end
      local nd = math.floor(T * 9)
      local life = (T * 9) % 1
      for j = 0, 1 do
        if h184(nd * 3 + j) <= 0.5 and life <= 0.55 then
          local th = -math.pi / 2 + (h184(nd + j * 9) - 0.5) * 2.4
          local px, py = at(th)
          local d = 6 + h184(nd * 7 + j) * 7
          Bolt(px, py, px + math.cos(th) * d + 2, math.max(y - 16, py + math.sin(th) * d - 1), 2.4, 0.7, E, nd * 2 + j, life / 0.08, 18, T, alpha)
        end
      end
    else
      local br = 1 + 0.04 * math.sin(T * 2.6)
      local R2 = ry * br
      local al = alpha * (back and 0.5 or 1)
      for _, ph in ipairs({ 0, math.pi }) do
        for i = 0, n do
          local th = a0 + math.pi * i / n
          local w = 1 + 0.32 * math.sin(th * 2 + T * 3.2 + ph)
          PX[i] = rx + math.cos(th) * rxx * br * w
          PY[i] = y + math.sin(th) * R2 * (1 + 0.05 * math.sin(th * 2 + T * 3.2 + ph))
        end
        Stroke(n, back and 2.2 or 3.2, { 0.63, 0.43, 1 }, 0.45 * al, back and 1 or 1.3, back and E.ringB or { 0.85, 0.77, 1 }, back and 0.45 * al or al, nil, nil, nil, sub)
      end
      if back then return end
      for j = 0, 2 do
        local th = -math.pi / 2 + ((T * 0.55 + j / 3) % 1) * math.pi
        local tw = 0.5 + 0.5 * math.sin(T * 9 + j * 2.1)
        local px, py = rx + math.cos(th) * rxx * br, y + math.sin(th) * R2
        G184(px, py, 4, alpha * (0.4 + 0.6 * tw) * 0.5, E.sh, 4)
        Star(px, py, 1.8 + tw * 1.8, alpha * (0.4 + 0.6 * tw), T * 3 + j, WH, 5)
      end
    end
  end
  -- the sword (swordClean194): the aura's outline, the runeblade, the enchanted stretch's edges, the gem, sheens
  local function EdgeY(x) -- (the edge line's offset from the blade's middle, page px; x along the blade)
    if x < LEN - 14 then return 6 - 0.72 * x / (LEN - 14) - 0.8 end
    return (6 * 0.88 - 0.8) * (LEN - x) / 14
  end
  local function Edge(xa, xb, c, a)
    if xb <= xa or a <= 0.004 then return end
    local m = LEN - 14
    if xa < m and xb > m then
      Edge(xa, m, c, a); Edge(m, xb, c, a); return
    end
    for _, sgn in ipairs({ -1, 1 }) do
      L2(GX + xa, sgn * EdgeY(xa), GX + xb, sgn * EdgeY(xb), 3, c, 0.2 * a, -2)
      L2(GX + xa, sgn * EdgeY(xa), GX + xb, sgn * EdgeY(xb), 1.1, c, a, -2)
    end
  end
  local function Sword(E, aura, gem, ench, pulse, powered, pf, t)
    local cx = GX + SW.x0 + SW.w / 2
    if aura > 0 then Tex(MEDIA .. "SkEnAura.tga", EX(cx), EY(0), SW.w * K, SW.h * K, 0, E.auraS[1], E.auraS[2], E.auraS[3], math.min(0.9, aura * 0.8) * (0.7 + 0.3 * math.min(1, aura)), true, -5) end
    Tex(MEDIA .. "SkEnSword.tga", EX(cx), EY(0), SW.w * K, SW.h * K, 0, 1, 1, 1, 1, false, -4)
    if pulse >= 0 then
      BladeSpan(GX + pulse - 16, GX + pulse - 6, E.sheen[1], E.sheen[2], E.sheen[3], 0.2, true, -3)
      BladeSpan(GX + pulse - 6, GX + pulse + 4, E.sheen[1], E.sheen[2], E.sheen[3], 0.42, true, -3)
    end
    if powered then
      local sh = (t * 0.9) % 1.6 - 0.3
      if sh > -0.3 then
        local sx = GX + sh * LEN
        BladeSpan(sx - 24, sx - 8, E.sheen[1], E.sheen[2], E.sheen[3], 0.15, true, -3)
        BladeSpan(sx - 8, sx + 8, E.sheen[1], E.sheen[2], E.sheen[3], 0.35, true, -3)
        BladeSpan(sx + 8, sx + 24, E.sheen[1], E.sheen[2], E.sheen[3], 0.15, true, -3)
      end
    end
    if pf > 0 then BladeSpan(GX, TIP, 1, 1, 1, pf * 0.85, false, -1) end
    local en = math.max(0, math.min(LEN, ench))
    if en > 1 then
      local c = { E.rune[1] + (1 - E.rune[1]) * 0.25, E.rune[2] + (1 - E.rune[2]) * 0.25, E.rune[3] + (1 - E.rune[3]) * 0.25 }
      local fe = math.min(18, en)
      Edge(0, en - fe, c, 1)
      for i = 0, 2 do Edge(en - fe + i * fe / 3, en - fe + (i + 1) * fe / 3, c, 0.8 - i * 0.3) end
    end
    local gb = clamp(0.15 + gem * 0.5)
    G184(GX - 2, 0, 3 + gem * 9, 0.7, E.sh, -2)
    Tex(DOT, EX(GX - 2), EY(0), 4.2 * K, 4.2 * K, 0, E.rune[1] + (1 - E.rune[1]) * gb, E.rune[2] + (1 - E.rune[2]) * gb, E.rune[3] + (1 - E.rune[3]) * gb, 1, false, -1)
    Tex(DOT, EX(GX - 2.45), EY(-0.75), 0.9 * K, 0.9 * K, 0, 1, 1, 1, 0.75, false, -1)
  end
  -- the locked add-ons per element (LOCK205), on the skill-up: ht seconds since the hit, x the band's spot, cx the rune's
  local function AddFire(s, t, ts, ht, x, cx, rx, y)
    local fx = ts >= 0 and TIP - 10 or rx
    BladeGlow(fx - 14, 46, 0.2, { 1, 0.31, 0.08 }, { 1, 0.24, 0.06 })
    if ht < 0 then return end
    if ht < 1.6 then -- (heat: the rune's spot glows white-hot, cooling to red)
      local u = ht / 1.6
      local m = clamp(u * 2.2)
      BladeGlow(cx, 7 + eOut(math.min(1, u * 1.6)) * 24, (1 - u) * (1 - u), { 1, lerp(0.96, 0.23, m), lerp(0.75, 0.03, m) }, { 1, 0.35, 0.08 })
    end
    if ht < 0.55 then -- (the fire wave: a wobbling ring of flame out from the band)
      local u = ht / 0.55
      local a = (1 - u) ^ 1.4
      local wx, wy = 3 + eOut(u) * 16, 10 + eOut(u) * 9
      for j = 0, 16 do
        local th = j / 16 * 2 * math.pi
        local w = 1 + 0.1 * math.sin(th * 5 + t * 14)
        PX[j], PY[j] = x + math.cos(th) * wx * w, y + math.sin(th) * wy * w - math.max(0, -math.sin(th)) * 3 * (1 - u)
      end
      Stroke(16, 4 * (1 - u) + 1, { 1, 0.24, 0.04 }, 0.6 * a, 1.6 * (1 - u) + 0.5, { 1, 0.69, 0.25 }, a, nil, nil, nil, 3)
      for j = 0, 4 do
        local th = -math.pi / 2 + (j - 2) * 0.45
        Flame(x + math.cos(th) * wx, y + math.sin(th) * wy, 6 * a, -math.pi / 2, 4)
      end
    end
    if ht < 0.45 then -- (the flare: tongues fanned up from the band, a white core)
      local u = ht / 0.45
      local g = math.sin(math.min(1, u * 3.5) * math.pi / 2) * (1 - u)
      G184(x, y, 22, g * 1.1, { 1, 0.59, 0.2 }, 3)
      for j = 0, 8 do
        local an = -math.pi / 2 + (j - 4) * 0.36 + (j % 2 == 1 and 0.05 or -0.05)
        Flame(x, y, (11 + 7 * h184(j)) * g * (1 + 0.12 * math.sin(t * 19 + j * 5)), an, 4)
      end
      G184(x, y, 4 * g + 1, g, { 1, 0.97, 0.86 }, 5)
    end
  end
  local function AddStorm(s, t, ts, ht, x, cx, k, N, sx, y, E, rx)
    local fx = ts >= 0 and TIP - 10 or rx
    BladeGlow(fx - 12, 40, 0.2, { 0.35, 0.67, 1 }, { 0.35, 0.67, 1 })
    if ht < 0 then return end
    if ht < 1.2 then -- (charge: the spot glows, two arcs crackle out of it)
      local u = ht / 1.2
      local r = 7 + eOut(math.min(1, u * 2)) * 20
      BladeGlow(cx, r, (1 - u) * (1 - u), { 0.92, 0.97, 1 }, { 0.35, 0.7, 1 })
      if u < 0.4 then
        for j = 0, 1 do
          local a = h184(math.floor(t * 20) + j * 5) * 2 * math.pi
          Bolt(cx, y, cx + math.cos(a) * r * 0.8, y + math.sin(a) * 4, 3, 0.6, E, j, 1, 22, t)
        end
      end
    end
    if ht < 0.45 then -- (the arc burst: four bolts strike out from the band, restriking)
      local u = ht / 0.45
      local strike = math.floor(ht / 0.12)
      local sl = (ht % 0.12) / 0.04
      local fade = (1 - u) ^ 1.1
      local tg = { { x + 16, y - 6 }, { x + 22, y + 4 }, { sx(math.max(0, k - 1)), y - 3 }, { sx(math.max(0, k - 2)), y + 3 } }
      for j, p in ipairs(tg) do
        if not (strike > 0 and h184(j - 1 + strike * 3) < 0.2) then
          Bolt(x, y, p[1], p[2], 4.5, 1.05, E, j - 1 + strike * 31, sl, 20, t, fade)
          if sl >= 1 then G184(p[1], p[2], 5, 0.8 * fade, { 0.82, 0.92, 1 }, 4) end
        end
      end
      G184(x, y, 16, (1 - u) * 0.9, E.glow, 3)
      if ht < 0.05 then G184(x, y, 9, 1, { 0.94, 0.98, 1 }, 4) end
    end
    if ht < 0.55 then -- (the chain: arcs hop back rune by rune to the gem)
      local u = ht / 0.55
      PX[0] = x
      local m = 0
      for j = k, 0, -1 do m = m + 1; PX[m] = sx(j) end
      m = m + 1; PX[m] = GX - 3
      local head = u * 1.25 * m
      for j = 0, m - 1 do
        local age = head - j
        if age >= 0 and age <= 1.6 then Bolt(PX[j], y - 1, PX[j + 1], y - 1, 3, 0.9, E, 31 + j, age / 0.25, 22, t, clamp(1 - age / 1.6)) end
      end
      if head >= m and head < m + 1.6 then G184(GX - 3, y, 14, clamp(1 - (head - m) / 1.6), E.glow, 3) end
    end
    if ht < 1.1 then -- (crawling arcs along the blade's edges, up to the band)
      local life = (t * 14) % 1
      for j = 0, 2 do
        local sd = math.floor(t * 14) * 5 + j * 3
        local x0 = lerp(GX + 4, x - 6, h184(sd))
        local side = h184(sd + 1) < 0.5 and -1 or 1
        Bolt(x0, y + side * 5, x0 + 7 + h184(sd + 2) * 9, y + side * 5.6, 1.4, 0.55, E, sd, life / 0.15, 22, t, clamp(1 - ht / 1.1) * 0.9)
      end
    end
  end
  local function AddArc(s, t, ts, ht, x, a, cx, k, rs, y, E, rx)
    local fx = ts >= 0 and TIP - 10 or rx
    BladeGlow(fx - 12, 40, 0.2, { 0.63, 0.43, 1 }, { 0.63, 0.43, 1 })
    for j = 0, 2 do -- (three missiles from the gem to the band's spot as it charges)
      local L = -0.75 + j * 0.14
      local u = (ht - L) / 0.24
      if u >= 0 and u <= 1.25 then
        if u <= 1 then
          for q = 3, 0, -1 do
            local qq = clamp(u - q * 0.06)
            local px, py = lerp(GX - 3, a, eOut(qq)), y - math.sin(qq * math.pi) * (4 + j * 2) * (j % 2 == 1 and -1 or 1)
            local c = q > 0 and E.sh or WH
            G184(px, py, 3, (1 - q / 4) * 0.5, E.sh, 4)
            Tex(DOT, EX(px), EY(py), 2 * (q > 0 and 1.6 - q * 0.3 or 2) * K, 2 * (q > 0 and 1.6 - q * 0.3 or 2) * K, 0, c[1], c[2], c[3], (1 - q / 4) * 0.8, true, 5)
          end
        else G184(a, y, 10, (1.25 - u) * 4 * 0.8, E.glow, 3) end
      end
    end
    if ht < 0 then return end
    if ht < 1.3 then
      local u = ht / 1.3
      BladeGlow(cx, 7 + eOut(math.min(1, u * 2)) * 20, (1 - u) * (1 - u), { 0.94, 0.9, 1 }, { 0.67, 0.47, 1 })
    end
    if ht < 0.9 then -- (a glint at the new rune)
      local u = ht / 0.9
      local sz = math.sin(math.min(1, u * 2.5) * math.pi / 2) * (1 - u) * 7
      G184(cx, y - 1, sz * 1.6, 0.6, { 0.78, 0.66, 1 }, 5)
      Star(cx, y - 1, sz, 1, ht * 4, WH, 6)
    end
    if ht < 0.7 then -- (the echo: the rune rises and grows, fading)
      local u = ht / 0.7
      Rune(rk(k), cx, y - eOut(u) * 12, rs * (1 + eOut(u) * 0.9), 1, { 0.91, 0.86, 1 }, (1 - u) ^ 1.3, 1.3, 5)
    end
    if ht < 0.6 then -- (the stream back to the gem; the prism split)
      local u = ht / 0.6
      local head = lerp(cx, GX - 3, eOut(math.min(1, u * 1.6)))
      local tail = lerp(cx, GX - 3, math.max(0, (u - 0.25) / 0.75) ^ 1.2)
      if head < tail - 0.5 then
        local mid = (head + tail) / 2
        L2(tail, y, mid, y, 1.8, { 0.67, 0.47, 1 }, 0.35, 4)
        L2(mid, y, head, y, 1.8, { 0.92, 0.88, 1 }, 0.95, 4)
        G184(head, y, 7, 0.8, E.glow, 4)
      end
      if u > 0.6 then G184(GX - 3, y, 13, (1 - u) * 2, E.glow, 3) end
      local d = math.sin(u * math.pi) * 4.5
      local pa = 0.85 * (1 - u * 0.5)
      Rune(rk(k), cx - d, y - d * 0.4, rs, 1, { 1, 0.48, 0.85 }, pa, 1.3, 4)
      Rune(rk(k), cx + d, y + d * 0.4, rs, 1, { 0.48, 0.85, 1 }, pa, 1.3, 4)
      Rune(rk(k), cx, y - d * 0.9, rs, 1, { 0.78, 0.66, 1 }, pa, 1.3, 4)
    end
  end
  -- the finales
  local function FinFire(s, t, ts, FP, E, y) -- (FIN205.spear, big: Molten core's heating, then the spear thrust and plume)
    local P = ts - FP
    if P < 0 then
      local FB = E.fb
      local xh = ts < FB and lerp(GX, TIP, eOut(math.min(1, ts / 1.2))) or TIP
      local white = ts >= FB and 1 or 0
      BladeGrad(GX, GX + (xh - GX) * 0.7, { 0.78, 0.16, 0.04 }, 0.5, { 1, 0.55, 0.16 }, 0.6, 5, true, -2)
      BladeGrad(GX + (xh - GX) * 0.7, xh, { 1, 0.55, 0.16 }, 0.6, { 1, 0.96, 0.82 }, 0.85, 3, true, -2)
      if white > 0 then local jx = (math.random() - 0.5) * 1.2; O.x = O.x + jx; BladeSpan(GX, TIP, 1, 0.98, 0.92, 0.6 * white, true, -1); O.x = O.x - jx end
      local lc = white > 0 and { 1, 0.96, 0.82 } or { 1, 0.69, 0.25 }
      if xh - 4 > GX + 6 then
        L2(GX + 6, y, xh - 4, y, (2.4 + white) * 3, { 1, 0.5, 0.19 }, 0.25, 0)
        L2(GX + 6, y, xh - 4, y, 2.4 + white, lc, 1, 0)
      end
      return
    end
    -- the plume (plume206): the cone tearing back off the blade past the hilt, flames and smoke streaming back, embers
    local I0 = P < 0.1 and P / 0.1 or (P < 0.5 and 1 or math.max(0, 1 - (P - 0.5) / 1.1))
    if I0 > 0 then
      local tail = GX - 110
      local v = I0 * (1 + 0.06 * math.sin(t * 13))
      Tex(MEDIA .. "SkEnPlume.tga", EX(56), EY(-4.65 * v), 364 * K, 45.7 * v * K, 0, 1, 1, 1, I0, true, 2)
      for j = 0, 79, 2 do
        local ph = (t * 2.6 + j / 80) % 1
        local px = lerp(TIP - 6, tail, ph)
        local w = lerp(5, 40, ph) * (0.6 + 0.4 * I0)
        local py = y + (h184(j * 3) - 0.5) * w * 1.1 + math.sin(t * 9 + j) * 2 - ph * 4
        local r = (4 + ph * 24) * (0.55 + 0.45 * I0)
        local a = math.min(1, (1 - ph) * I0 * 1.3)
        if ph >= 0.55 then Tex(GLOW, EX(px), EY(py), 2.6 * r * K, 1.6 * r * K, 0, 0.16, 0.07, 0.03, a * 0.3, false, 1) end
        local c = ph < 0.18 and { 1, 0.96, 0.84 } or (ph < 0.4 and { 1, 0.75, 0.27 } or (ph < 0.7 and { 1, 0.43, 0.12 } or { 0.78, 0.2, 0.06 }))
        Tex(GLOW, EX(px), EY(py), 3.2 * r * K, 1.5 * r * K, 0, c[1], c[2], c[3], 0.8 * a, true, 3)
      end
      for j = 0, 13 do
        local ph = (t * 3.4 + j / 14) % 1
        local px = lerp(TIP - 4, tail + 10, ph)
        local py = y + (h184(j * 5 + 1) - 0.5) * lerp(4, 48, ph)
        L2(px, py, px - (10 + 18 * (1 - ph)), py - 1, 1.2, ph < 0.3 and { 1, 0.96, 0.82 } or { 1, 0.69, 0.25 }, (1 - ph) * I0, 4)
      end
      BladeGrad(GX, TIP, { 1, 0.47, 0.16 }, 0.3 * I0, { 1, 0.94, 0.78 }, 0.6 * I0, 4, true, -1)
      G184(TIP - 4, y, 24, I0 * 0.9, { 1, 0.86, 0.59 }, 4)
      if I0 > 0.3 and math.random() < 0.7 then Spark(lerp(GX, TIP, math.random()), y + (math.random() - 0.5) * 8, -140 - math.random() * 140, -((math.random() - 0.5) * 30 - 10), 0, 0.8 + math.random() * 0.6, 0.5 + math.random() * 0.3, math.random() < 0.5 and E.spark[2] or E.spark[1]) end
    end
    local cool = clamp(P / 1.4)
    if cool < 1 then BladeSpan(GX, TIP, 1, (240 - 150 * cool) / 255, (200 - 170 * cool) / 255, 0.32 * (1 - cool), true, -1) end
    if P >= 0.1 then HitR(s, "enHitR", E, y) end
    if not s.enTipRing then s.enTipRing = true; SRing(TIP, y, 8, 34, 0.45, WH) end
  end
  local PUL = { 0, 0.65, 1.18, 1.56, 1.84, 2.04, 2.18, 2.28, 2.36, 2.42, 2.47, 2.51, 2.54 }
  local FLK = { { 0, 1 }, { 0.06, 0.3 }, { 0.1, 1 }, { 0.15, 0.4 }, { 0.2, 0.85 }, { 0.27, 0.55 }, { 0.5, 0 } }
  local CH -- (the strike's channel and its three branches: fixed shapes, made once; chan214)
  local function Chan(x0, y0, x1, y1, seed, n, amp)
    local dx, dy = x1 - x0, y1 - y0
    local L = math.sqrt(dx * dx + dy * dy)
    local nx, ny = -dy / L, dx / L
    local pts, off = {}, 0
    for i = 0, n do
      local u = i / n
      off = (i > 0 and i < n) and off * 0.45 + (h184(seed * 31 + i) - 0.5) * amp or 0
      pts[i + 1] = { x0 + dx * u + nx * off, y0 + dy * u + ny * off }
    end
    return pts
  end
  local function DrawChan(pts, f, I, w, E) -- (the first f of the channel, three strokes)
    if I <= 0.004 then return end
    local n = #pts - 1
    local upto = f * n
    for i = 1, math.ceil(upto) do
      local p, q = pts[i], pts[i + 1]
      local g = math.min(1, upto - (i - 1))
      local ex, ey = lerp(p[1], q[1], g), lerp(p[2], q[2], g)
      L2(p[1], p[2], ex, ey, w * 3.4, E.glow, 0.13 * I, 4)
      L2(p[1], p[2], ex, ey, w * 1.3, { 0.59, 0.84, 1 }, 0.85 * I, 5)
      L2(p[1], p[2], ex, ey, w * 0.55, WH, I, 6)
    end
  end
  local function FinStorm(s, t, ts, FP, E, y) -- (FIN205.thunder2)
    local P = ts - FP
    local cx = (GX + TIP) / 2
    local held = ts >= FP - 0.2 and P < 0
    if not CH then
      CH = { Chan(TIP + 34, y - 150, TIP, y, 7, 12, 16) }
      local ang = math.atan2(150, -34)
      for j, b in ipairs({ { 4, -0.7, 34 }, { 7, 0.8, 28 }, { 9, -0.9, 20 } }) do
        local p = CH[1][b[1]]
        CH[j + 1] = Chan(p[1], p[2], p[1] + math.cos(ang + b[2]) * b[3], p[2] + math.sin(ang + b[2]) * b[3], 20 + j - 1, 5, 8)
      end
    end
    local k = -1
    for i, p0 in ipairs(PUL) do if ts >= p0 and p0 < FP - 0.2 then k = i - 1 end end
    local c = (k + 1) / #PUL
    Veil(cx, y - 10, 340, 90, { 0.012, 0.02, 0.055 }, P < 0 and 0.3 + c * 0.55 or math.max(0, 0.85 - P / 1.4 * 0.85))
    local function strike()
      if P < -0.1 or P > 0.5 then return end
      if P < 0 then
        local f = (P + 0.1) / 0.1
        DrawChan(CH[1], f, 0.55, 0.7, E)
        for j, at in ipairs({ 3, 6, 8 }) do local f2 = (f * 12 - at) / 4; if f2 > 0 then DrawChan(CH[j + 1], math.min(1, f2), 0.4, 0.5, E) end end
        return
      end
      local I = 0
      for i = 1, #FLK - 1 do
        if P >= FLK[i][1] and P < FLK[i + 1][1] then I = i == #FLK - 1 and lerp(FLK[i][2], 0, (P - FLK[i][1]) / (FLK[i + 1][1] - FLK[i][1])) or FLK[i][2] end
      end
      DrawChan(CH[1], 1, I, 2.4, E)
      for j = 2, 4 do DrawChan(CH[j], 1, I * 0.8, 1.2, E) end
      if P < 0.1 then G184(TIP, y - 40, 60, (1 - P / 0.1) * 0.5, { 0.86, 0.94, 1 }, 6) end
    end
    if P < 0 then
      local nn = math.floor(ts * 6)
      if h184(nn) < 0.3 + c * 0.5 then -- (sheet lightning in the storm)
        local life = (ts * 6) % 1
        local fl = life < 0.08 and 1 or (life < 0.14 and 0.3 or (life < 0.22 and 0.8 or math.max(0, 1 - (life - 0.22) / 0.3) * 0.5))
        local sx0, sy0 = cx + (h184(nn * 3) - 0.5) * 460, y - 20 + (h184(nn * 7) - 0.5) * 40
        Veil(sx0, sy0, 70 + 40 * h184(nn), 34, { 0.51, 0.69, 1 }, fl * (0.18 + c * 0.22), true, -7)
        Veil(sx0, sy0, 26, 14, { 0.78, 0.88, 1 }, fl * (0.15 + c * 0.2), true, -7)
      end
      BladeGrad(GX, TIP, { 0.67, 0.86, 1 }, c * 0.12, { 0.78, 0.92, 1 }, c * 0.3, 4, true, -2)
      for i, p0 in ipairs(PUL) do -- (each whum: a wave of light down the blade, a ring at the point)
        local a2 = ts - p0
        if a2 >= 0 and a2 <= 0.5 and p0 < FP - 0.2 then
          local d = math.max(0.08, math.min(0.3, ((PUL[i + 1] or p0 + 0.03) - p0) * 0.8))
          local wa = clamp(1 - a2 / (d + 0.15))
          BladeGlow(lerp(GX, TIP, clamp(a2 / d)), 30, wa, { 0.96, 0.99, 1 }, { 0.55, 0.78, 1 }, -1)
          local ra = clamp(1 - a2 / 0.35)
          ERing(TIP, y, 4 + (1 - ra) * 30, 5 + (1 - ra) * 26, 2, { 0.78, 0.93, 1 }, ra * (0.5 + 0.5 * (i - 1) / #PUL), true, 4)
        end
      end
      G184(TIP, y, 6 + c * 16 + (held and 10 or 0), 0.6 + c * 0.4, { 0.82, 0.94, 1 }, 4)
      for j = 0, math.floor(4 + c * 9 + 0.5) - 1 do -- (energy spiralling into the point)
        local ph = (ts * (0.9 + c * 0.7) + h184(j * 7)) % 1
        local a0 = h184(j * 3) * 2 * math.pi + ph * 1.6
        local r = (1 - ph) * (44 + 30 * h184(j))
        local px, py = TIP + math.cos(a0) * r, y + math.sin(a0) * r * 0.6
        local qx, qy = TIP + math.cos(a0 - 0.25) * (r + 10), y + math.sin(a0 - 0.25) * (r + 10) * 0.6
        local al = 0.85 * math.min(1, ph * 3)
        L2(qx, qy, (px + qx) / 2, (py + qy) / 2, 1.2, { 0.59, 0.82, 1 }, al * 0.3, 4)
        L2((px + qx) / 2, (py + qy) / 2, px, py, 1.2, { 0.92, 0.97, 1 }, al, 4)
      end
      strike()
      if held then -- (tendrils curl into the point)
        local h = clamp((ts - FP + 0.2) / 0.2)
        for j = 0, 5 do
          local a0 = j / 6 * 2 * math.pi + 0.3
          local R0 = (52 + 10 * h184(j)) * (1 - 0.55 * h)
          local fl = h184(math.floor(t * 20) + j * 7) > 0.25 and 1 or 0.5
          local qx, qy
          for i = 0, 10 do
            local u = i / 10
            local r = R0 * (1 - u)
            local th = a0 + u * 1.5
            local jit = (i > 0 and i < 10) and (h184(j * 23 + i + math.floor(t * 14) * 5) - 0.5) * 3.5 * (1 - u) or 0
            local px, py = TIP + math.cos(th) * (r + jit), y + math.sin(th) * (r + jit) * 0.6
            if qx then
              L2(qx, qy, px, py, 2.4, { 0.67, 0.86, 1 }, 0.3 * fl * u, 4)
              L2(qx, qy, px, py, 0.8, { 0.96, 0.99, 1 }, 0.95 * fl * u, 5)
            end
            qx, qy = px, py
          end
        end
      end
      return
    end
    -- the strike, spark pops, wisps, the flash, the blast's core and shock rings, streaks, sparks flying out
    strike()
    for j = 0, 25 do
      local u = (P - 0.04 - h184(j * 3) * 1.15) / 0.35
      if u >= 0 and u < 1 then
        local an = h184(j * 5) * 2 * math.pi
        local d = 26 + h184(j * 7) * 170
        local px, py = TIP + math.cos(an) * d, y + math.sin(an) * d * 0.78
        local fl = (1 - u) * (1 - u)
        G184(px, py, 5 + 9 * math.sqrt(u), fl * 0.8, { 0.78, 0.92, 1 }, 4)
        Tex(DOT, EX(px), EY(py), 2 * (0.8 + 1.4 * (1 - u)) * K, 2 * (0.8 + 1.4 * (1 - u)) * K, 0, 1, 1, 1, fl, true, 6)
        for q = 0, 3 do
          local a = h184(j * 11 + q) * 2 * math.pi
          local r1 = 2 + eOut(u) * (7 + 5 * h184(j + q))
          local r0 = math.max(1, r1 - 4)
          L2(px + math.cos(a) * r0, py + math.sin(a) * r0, px + math.cos(a) * r1, py + math.sin(a) * r1, 1, { 0.94, 0.98, 1 }, fl, 5)
        end
      end
    end
    for j = 0, 13 do
      local u = (P - 0.12 - h184(j * 13) * 0.45) / 1.1
      if u >= 0 and u < 1 then
        local a = h184(j * 3 + 1) * 2 * math.pi
        local d = 50 + h184(j * 9) * 130 + eOut(u) * 26
        local hx, hy = TIP + math.cos(a) * d, y + math.sin(a) * d * 0.78 - u * 14
        local cv = (h184(j) - 0.5) * 1.6
        local al = math.sin(math.min(1, u * 4) * math.pi / 2) * (1 - u)
        local back = 14 + 10 * h184(j * 5)
        local qx, qy = hx, hy
        for i = 1, 6 do
          local kk = i / 6
          local px = hx - math.cos(a) * back * kk - math.sin(a) * cv * kk * kk * 10
          local py = hy - math.sin(a) * back * kk * 0.78 + math.cos(a) * cv * kk * kk * 10 + kk * 3
          L2(qx, qy, px, py, 1.3, { 0.92, 0.97, 1 }, al * 0.9 * (1 - (i - 0.5) / 6), 4)
          qx, qy = px, py
        end
        G184(hx, hy, 5, al * 0.7, { 0.78, 0.92, 1 }, 4)
      end
    end
    if P < 0.4 then Veil(TIP, y, 300, 220, { 0.92, 0.96, 1 }, (1 - P / 0.4) * 0.9, true, 6) end
    local pr = P < 0.16 and 52 * eOut(P / 0.16) or 52 * math.max(0, 1 - (P - 0.16) / 0.5) ^ 0.7
    if pr > 1 then G184(TIP, y, pr, 0.9, { 0.55, 0.8, 1 }, 5, pr * 0.78); G184(TIP, y, pr * 0.5, 1, WH, 6, pr * 0.39) end
    for _, b in ipairs({ { 0, 230, 22, 1 }, { 0.12, 170, 12, 0.7 } }) do
      local v = (P - b[1]) / 0.75
      if v > 0 and v < 1 then
        local R2 = eOut(v) * b[2]
        local a = (1 - v) ^ 1.3 * b[4]
        ERing(TIP, y, R2, R2 * 0.78, b[3] * 0.6, { 0.59, 0.84, 1 }, a * 0.55, true, 4)
        ERing(TIP, y, R2, R2 * 0.78, 2, { 0.96, 0.99, 1 }, a, true, 5)
      end
    end
    if P < 0.3 then
      local u = P / 0.3
      for j = 0, 13 do
        local a = (j + h184(j * 3) * 0.6) / 14 * 2 * math.pi
        local r0 = 20 + u * 60
        local r1 = r0 + 30 + 60 * h184(j)
        local rm = (r0 + r1) / 2
        L2(TIP + math.cos(a) * r0, y + math.sin(a) * r0 * 0.78, TIP + math.cos(a) * rm, y + math.sin(a) * rm * 0.78, 1.6 * (1 - u) + 0.4, { 0.9, 0.96, 1 }, (1 - u) * 0.7, 5)
        L2(TIP + math.cos(a) * rm, y + math.sin(a) * rm * 0.78, TIP + math.cos(a) * r1, y + math.sin(a) * r1 * 0.78, 1.6 * (1 - u) + 0.4, { 0.59, 0.82, 1 }, (1 - u) * 0.25, 5)
      end
    end
    HitR(s, "enHitR", E, y)
    if P < 1 then
      for q = 0, 29 do
        local a = h184(q * 11) * 2 * math.pi
        local D = 80 + 160 * h184(q * 5)
        local u = P / (0.55 + 0.4 * h184(q * 2))
        if u < 1 then
          local d = D * (1 - math.exp(-P * 7))
          local L = math.min(26, D * 7 * math.exp(-P * 7) * 0.045) + 2
          local px, py = TIP + math.cos(a) * d, y + math.sin(a) * d * 0.78
          L2(px - math.cos(a) * L, py - math.sin(a) * L * 0.78, px, py, 1.5 * (1 - u) + 0.4, q % 3 == 0 and WH or { 0.82, 0.94, 1 }, 1 - u, 5)
        end
      end
    end
  end
  local function FinArc(s, t, ts, FP, E, y, sx, N, rs) -- (FIN205.starfall)
    local FB = E.fb
    local P = ts - FP
    local held = ts >= FB and P < 0
    local b = ts < FB and ts / FB or 1
    local bx0, by0 = TIP - 14, y - 70
    Veil((GX + TIP) / 2, y - 20, 340, 120, { 0.024, 0.016, 0.08 }, P < 0 and 0.25 + b * 0.5 or math.max(0, 0.75 - P / 1.3 * 0.75))
    local function star(x, yy, r, a, rot) G184(x, yy, r * 3, a * 0.8, { 0.75, 0.59, 1 }, 4); Star(x, yy, r, a, rot, WH, 5) end
    if P < 0.3 then
      for j = 0, 25 do -- (falling stars: a few, then a downpour, each lighting its rune)
        local u = (ts - FB * 0.95 * math.sqrt(j / 26)) / 0.32
        local k = (j * 7) % N
        local tx = sx(k)
        if u >= 0 and u < 1 then
          local sx0, sy0 = tx + 70 + h184(j) * 50, y - 150
          local x, yy = lerp(sx0, tx, u * u), lerp(sy0, y, u * u)
          local dx, dy = tx - sx0, y - sy0
          local L = math.sqrt(dx * dx + dy * dy)
          local x2, y2 = x - dx / L * 34, yy - dy / L * 34
          L2(x2, y2, (x + x2) / 2, (yy + y2) / 2, 2, { 0.59, 0.39, 1 }, 0.3, 4)
          L2((x + x2) / 2, (yy + y2) / 2, x, yy, 2, { 0.94, 0.88, 1 }, 0.9, 4)
          star(x, yy, 3.5, 1, u * 4)
        elseif u >= 1 then
          local v = (u - 1) * 0.32 / 0.4
          if v < 1 then
            G184(tx, y, 8 + 10 * v, (1 - v) * 0.9, { 0.86, 0.75, 1 }, 3)
            Rune(rk(k), tx, y, rs, 1, WH, 1 - v, 1.5, 5)
            if not s["enStar" .. j] then
              s["enStar" .. j] = true
              for _ = 1, 4 do Spark(tx, y - 3, (math.random() - 0.5) * 50, 20 + math.random() * 40, 120, 1.6, 0.45, { 0.91, 0.86, 1 }, MEDIA .. "SkStar.tga", 6) end
            end
          end
        end
      end
    end
    if held then -- (the big star gathers above the point, pulsing, its rays turning)
      local h = clamp((ts - FB) / (FP - FB))
      local r = 5 + 11 * h + math.sin(ts * 28) * 1.2
      star(bx0, by0, r, 1, ts * 2)
      for j = 0, 7 do
        local a = j / 8 * 2 * math.pi + ts
        L2(bx0, by0, bx0 + math.cos(a) * r * 1.5, by0 + math.sin(a) * r * 1.5, 2, { 0.9, 0.82, 1 }, 0.45, 4)
        L2(bx0 + math.cos(a) * r * 1.5, by0 + math.sin(a) * r * 1.5, bx0 + math.cos(a) * r * 3, by0 + math.sin(a) * r * 3, 2, { 0.63, 0.43, 1 }, 0.15, 4)
      end
    end
    if P >= 0 and P < 0.12 then -- (it crashes onto the point)
      local u = P / 0.12
      local x, yy = lerp(bx0, TIP, u * u), lerp(by0, y, u * u)
      L2(bx0, by0, x, yy, 8, { 0.9, 0.82, 1 }, 0.7, 4)
      star(x, yy, 16, 1, 0)
    end
    if P >= 0.12 then -- (the nova: a flash, soft bands, a crater ring, a spray of starlight)
      local Q = P - 0.12
      if Q < 0.35 then Veil(TIP, y, 320, 230, { 0.96, 0.9, 1 }, (1 - Q / 0.35) * 0.85, true, 6) end
      for _, bd in ipairs({ { 0, 240, 24, 1 }, { 0.12, 240 * 0.72, 14, 0.7 } }) do
        local v = (Q - bd[1]) / 0.8
        if v > 0 and v < 1 then
          local R2 = eOut(v) * bd[2]
          local a = (1 - v) ^ 1.3 * bd[4]
          ERing(TIP, y, R2, R2 * 0.78, bd[3] * 0.6, { 0.71, 0.51, 1 }, a * 0.5, true, 4)
          ERing(TIP, y, R2, R2 * 0.78, 2, { 1, 0.94, 1 }, a, true, 5)
        end
      end
      local c = clamp(Q / 0.7)
      if c < 1 then ERing(TIP, y + 8, 20 + eOut(c) * 120, 6 + eOut(c) * 26, 6, { 0.78, 0.63, 1 }, (1 - c) * 0.7, true, 3) end
      if not s.enBurst then
        s.enBurst = true
        for q = 1, 26 do
          local a = -math.pi * math.random()
          local sp = 90 + math.random() * 160
          Spark(TIP, y, math.cos(a) * sp, -math.sin(a) * sp, 200, 1.8 + math.random() * 1.4, 0.9 + math.random() * 0.4, q % 3 == 0 and WH or { 0.88, 0.8, 1 }, MEDIA .. "SkStar.tga", (math.random() - 0.5) * 8)
        end
      end
      for j = 0, 17 do -- (flecks219)
        local u = (Q - h184(j * 3) * 0.5) / 1
        if u >= 0 and u < 1 then
          local a = h184(j * 7) * 2 * math.pi
          local d = 10 + eOut(u) * 150 * (0.5 + h184(j))
          local px, py = TIP + math.cos(a) * d, y + math.sin(a) * d * 0.78 - u * 10
          G184(px, py, 5, (1 - u) * 0.8, { 0.82, 0.67, 1 }, 4)
          Tex(DOT, EX(px), EY(py), 2.2 * K, 2.2 * K, 0, 1, 0.96, 1, 1 - u, true, 5)
        end
      end
      HitR(s, "enHitR", E, y)
    end
  end

  KIND.Enchanting = {
    payAt = function(s) return EN_CLOSE + EN[s.el].fp + 0.25 end,
    lift = 12, drop = 8, -- (the band and the flare reach above the bar; finales break far out of it on purpose)
    Start = function(s)
      s.run = Run("ench")
      if EN.nxt then EN.i, EN.nxt = EN.nxt, nil end
      s.el = EN.order[EN.i]
      if s.reached then EN.nxt = (EN.i + math.random(0, 1)) % 3 + 1 end -- (the next sword: another element)
    end,
    Draw = function(s, t)
      local el = s.el
      local E = EN[el]
      local FB, FP = E.fb, E.fp
      local n = math.max(1, s.n)
      local N = math.min(n, 15)
      local per, sw = n / N, 230 / N
      local function sx(k) return (k + 0.5) * sw end
      local rs = math.min(4.2, sw * 0.3)
      local y = 0
      local ot = t - EN_HIT
      local ts = s.reached and t - EN_CLOSE or -1
      local a, b = s.f0 * 230, s.f1 * 230
      local kHit = math.max(0, math.min(N - 1, math.floor(s.f0 * n / per + 1e-6)))
      local held = ts >= FB and ts < FP
      local powered = ts >= FP
      local build = (ts >= 0 and ts < FB) and ts / FB or 0
      local pf = powered and clamp(1 - (ts - FP) / 0.5) or 0
      O.x, O.y = 0, 0
      -- the module's shake (shk184), the thrust (Fire's finale), the hit's jolt
      local sa = (ts >= 0 and ts < FB) and 1.3 * ts / FB or ((ts >= FP and ts < FP + 0.4) and 3 * (1 - (ts - FP) / 0.4) or 0)
      if sa > 0 then s.dx, s.dy = (math.random() - 0.5) * 2 * sa * K, (math.random() - 0.5) * 2 * sa * K end
      if el == "fire" and ts >= FP then
        local P = ts - FP
        local u = clamp((P - 0.5) / 0.6)
        O.x = P < 0.1 and 24 * eOut(P / 0.1) or (P < 0.5 and 24 or 24 * (1 - u * u * (3 - 2 * u)))
      end
      -- the band's beat: charge, pull back, snap forward with a smear, clamp; on the hit a squash that rings out
      local rx, ry, sq, glowA, charge, smear, hitT = b, 10, 1, 0.35, 0, 0, -1
      if ot < 0 then
        local over = b + math.min(3, (b - a) * 0.25)
        if ot < -0.35 then charge = clamp((ot + 0.75) / 0.4); rx = a; ry = 10 - 1.6 * charge; glowA = 0.35 + charge * 0.5
        elseif ot < -0.3 then rx = a - 1.6 * math.sin((ot + 0.35) / 0.05 * math.pi / 2); ry = 8.4; glowA = 0.85
        elseif ot < -0.1 then local u = eOut((ot + 0.3) / 0.2); rx = lerp(a - 1.6, over, u); smear = 1 - u; ry = 8.4; glowA = 0.9
        else local u = (ot + 0.1) / 0.1; u = u * u * (3 - 2 * u); rx = lerp(over, b, u); ry = lerp(8.4, 10, u) end
      elseif ot < 0.6 then
        hitT = ot
        local e = math.exp(-ot * 9)
        sq = ot < 0.05 and 0.62 or 1 - 0.38 * e * math.cos((ot - 0.05) * 26)
        ry = 10 * (ot < 0.05 and 1.22 or 1 + 0.22 * e * math.cos((ot - 0.05) * 26))
        glowA = 0.35 + 0.65 * e
      end
      local burst = powered and clamp((ts - FP) / 0.35) or 0
      if ts >= 0 then local u = clamp(ts / FB); u = u * u * (3 - 2 * u); rx = lerp(230, TIP - 4, u); ry = lerp(10, 5, u); sq = 1 end
      if hitT >= 0 and hitT < 0.12 then local j = (1 - hitT / 0.12) * 1.2; O.x, O.y = O.x + (math.random() - 0.5) * 2 * j, (math.random() - 0.5) * 2 * j end
      -- sounds: the skill-up on the hit; the finale's build from its start and its payoff
      if ot >= 0 and not s.hitS then s.hitS = true; Hit(s, "SkEn" .. E.snd, math.floor(s.f1 * n + 0.5) % 5 + 1) end
      if ts >= 0 and not s.buildS then s.buildS = true; ns:PlayGatherFx("SkEn" .. E.snd .. "Build") end
      if ts >= FP + (E.payD or 0) and not s.payS then s.payS = true; ns:PlayGatherFx("SkEn" .. E.snd .. "Pay") end
      -- the band's back, the sword, the runes, the band's front
      Band(el, rx, y, ry * (1 + burst * 2.5), true, 1 - burst, sq, t)
      local gemB = (hitT >= 0.3 and hitT < 0.8) and 1 - (hitT - 0.3) / 0.5 or 0
      Sword(E, powered and 0.5 + pf * 0.6 or build * 0.5 + (held and 0.15 or 0), powered and 0.6 + pf or math.max(build, gemB) + 0.25,
        (ts >= 0 and TIP or math.min(rx, b)) - GX, (hitT >= 0 and hitT < 0.4) and lerp(b - GX, 0, eOut(hitT / 0.4)) or -1, powered, pf, t)
      for k = 0, N - 1 do
        local x = sx(k)
        local q = clamp((rx - (x - sw * 0.3)) / (sw * 0.6))
        if q > 0 then
          local bb = 0.4
          if hitT >= 0 and kHit == k then bb = 1.4 * clamp(1 - hitT / 0.5) + 0.15 end
          if build > 0 then local ig = ts - k / N * 1.1; if ig >= 0 then bb = math.max(bb, clamp(1 - ig / 0.3) * 0.6 + 0.55) end end
          if powered then bb = math.max(bb, pf + 0.45) end
          local al = held and 0.4 or 1
          local m = clamp(bb * 0.7)
          G184(x, y, rs * 1.8, 0.3 * al, E.sh, -1)
          Rune(rk(k), x, y, rs, q, { E.ring[1] + (1 - E.ring[1]) * m, E.ring[2] + (1 - E.ring[2]) * m, E.ring[3] + (1 - E.ring[3]) * m }, al, 1.3, 0)
          if bb > 0.9 then G184(x, y, 7, math.min(1, bb) * 0.5, E.glow, 1) end
        end
      end
      if charge > 0 then
        for j = 0, 4 do
          local an = j * 1.257 + t * 3
          local d = 16 * (1 - ((charge * 2 + j * 0.2) % 1))
          Tex(DOT, EX(rx + math.cos(an) * d * 0.6), EY(y + math.sin(an) * d), 1.8 * K, 1.8 * K, 0, E.spark[2][1], E.spark[2][2], E.spark[2][3], 0.8, false, 3)
        end
      end
      if smear > 0 then for j = 1, 3 do Band(el, rx - j * 4 * smear - 1, y, ry, false, smear * 0.35 / j, 1, t) end end
      if hitT >= 0 and hitT < 0.35 then
        local u = hitT / 0.35
        ERing(b, y, 3 + u * 12, 10 + u * 7, 2 * (1 - u) + 0.5, E.ring, 1 - u, false, 3)
        G184(b, y, 18, (1 - u) * 0.45, E.glow, 2)
      end
      if ot >= 0 and not s.hitSp then
        s.hitSp = true
        for q = 0, 8 do
          local an = -math.pi / 2 + (math.random() - 0.5) * 2.2
          Spark(b, y, math.cos(an) * (40 + math.random() * 50) + 15, -math.sin(an) * (40 + math.random() * 40), 160, 0.9 + math.random() * 0.5, 0.45 + math.random() * 0.25, E.spark[q % 3 + 1])
        end
      end
      Band(el, rx, y, ry * (1 + burst * 2.5), false, 1 - burst, sq, t)
      G184(rx, y, 13, (glowA + ((ts >= 0 and ts < FP) and 0.4 or 0)) * 0.45, E.glow, 2)
      if el == "fire" and (build > 0.2 or powered) and Chance(s, t, 0.2) then
        Spark(lerp(GX + 8, TIP - 6, math.random()), y - 5, (math.random() - 0.5) * 10, 15 + math.random() * 20, 0, 0.9, 0.7, math.random() < 0.5 and E.spark[2] or E.spark[3])
      end
      if el == "storm" and (build > 0 or (powered and math.floor(t * 3) % 2 == 0)) then
        local nb = build > 0 and 1 + math.floor(build * 3) or 1
        local f8 = math.floor(t * 8)
        for j = 0, nb - 1 do
          local k1 = math.floor(h184(j + f8 * 3) * N)
          local k2 = math.min(N - 1, k1 + 1 + math.floor(h184(j * 5 + f8) * 3))
          if k2 > k1 then Bolt(sx(k1), y - 1, sx(k2), y - 1, 6, 0.9, E, j + 1, 1, 30, t) end
        end
      end
      if held then
        local gl = math.sin(clamp((ts - FB) / (FP - FB)) * math.pi)
        G184(TIP - 1, y - 2, 6 + gl * 6, gl * 0.6, E.sh, 5)
        Star(TIP - 1, y - 2, 3 + gl * 4, gl, ts * 2, WH, 6)
      end
      -- the element's add-ons, then its finale
      local cx = sx(kHit)
      if el == "fire" then AddFire(s, t, ts, ot, b, cx, rx, y)
      elseif el == "storm" then AddStorm(s, t, ts, ot, b, cx, kHit, N, sx, y, E, rx)
      else AddArc(s, t, ts, ot, b, a, cx, kHit, rs, y, E, rx) end
      if ts >= 0 then
        if el == "fire" then FinFire(s, t, ts, FP, E, y)
        elseif el == "storm" then FinStorm(s, t, ts, FP, E, y)
        else FinArc(s, t, ts, FP, E, y, sx, N, rs) end
        Payoff(s, ts - (FP + 0.25), 0)
      end
      s.lastT = t
    end,
  }
end

-- First Aid (docs/mockups/firstaid.html key 1: FA239.F1, the locked iron-bound supply wagon, rounds 239-264): supply
-- crates ride a wagon bed (one per point up to 15, a share of the points each above that; two rows past 8). The
-- bandage just crafted drops in from above with its ribbon tail and lands in the straw (the crate rocks, straw
-- bursts); a full crate's lid slams (the others jump), nails pop, the stamp rises from behind it, turns, thumps the
-- front and sinks back: the green plus pops on with a shine. Finale (Roll out): the handles lift, the wheels burn out
-- spraying dirt as the crates rattle, it squats back and freezes, then blasts off into a wheelie with a flash, three
-- rings, a dust cloud and speed streaks, and is gone as the recipe unlocks. Everything goes through one transform (the
-- wagon's squash and wheelie, a crate's rock and squash) in the page's px (x from the bar's left, y down from its
-- middle); a turned piece is a textured line (a turned texture must be square).
do
  local FA_HIT, FB, FP = 0.6, 1.2, 1.6 -- (the landing: the roll falls .55 s first; FB239 / FP239)
  local FA_CLOSE = FA_HIT + 0.4
  local G = { x0 = 36, x1 = 220, cx = 128, D = 7, fb = 8, top = 3, bot = 15, rb = { 0.55, 0.8, 1.02 } } -- (bed251: the bed, its floor, the sideboard; RB256 the burnout beats)
  local A = {}
  for _, n in ipairs({ "Crate", "Side", "Tri", "Roll", "End", "Flag", "Board", "Back", "Plus", "StampS", "StampF" }) do A[n] = MEDIA .. "SkFa" .. n .. ".tga" end
  A.Fade = MEDIA .. "SkFadeH.tga"
  local HX = setmetatable({}, { __index = function(t, k)
    local v = { tonumber(k:sub(1, 2), 16) / 255, tonumber(k:sub(3, 4), 16) / 255, tonumber(k:sub(5, 6), 16) / 255 }
    t[k] = v
    return v
  end })
  local function damp(t, f, k) return t < 0 and 0 or math.sin(t * f) * math.exp(-t * k) end
  local function sm(u) return u * u * (3 - 2 * u) end
  local function h244(n) local v = math.sin(n * 127.1 + 311.7) * 43758.5453; return v - math.floor(v) end

  -- the transform (the canvas's, page px, y down) and a stack for it; GA = the wagon's fade
  local M = { 1, 0, 0, 1, 0, 0, n = 0, ga = 1, ox = 0, oy = 0 }
  local stk = {}
  local function mI() M[1], M[2], M[3], M[4], M[5], M[6] = 1, 0, 0, 1, 0, 0 end
  local function mT(x, y) M[5] = M[1] * x + M[3] * y + M[5]; M[6] = M[2] * x + M[4] * y + M[6] end
  local function mS(sx, sy) M[1], M[2], M[3], M[4] = M[1] * sx, M[2] * sx, M[3] * sy, M[4] * sy end
  local function mR(r)
    local c, s = math.cos(r), math.sin(r)
    local a, b, cc, d = M[1], M[2], M[3], M[4]
    M[1], M[2], M[3], M[4] = a * c + cc * s, b * c + d * s, cc * c - a * s, d * c - b * s
  end
  local function Push() local i = M.n * 6; for j = 1, 6 do stk[i + j] = M[j] end; M.n = M.n + 1 end
  local function Pop() M.n = M.n - 1; local i = M.n * 6; for j = 1, 6 do M[j] = stk[i + j] end end
  local function P(x, y) return M[1] * x + M[3] * y + M[5], M[2] * x + M[4] * y + M[6] end
  local function Col(col) return type(col) == "table" and col or HX[col] end

  -- A page rect by its middle (a textured line once turned)
  local function Q(file, cx, cy, w, h, col, a, sub, add)
    a = a * M.ga
    if a <= 0.004 or w <= 0 or h <= 0 then return end
    local c = Col(col)
    local X, Y = P(cx, cy)
    local lw, lh = math.sqrt(M[1] * M[1] + M[2] * M[2]) * w, math.sqrt(M[3] * M[3] + M[4] * M[4]) * h
    if math.abs(M[2]) < 0.002 * math.abs(M[1]) then Tex(file, X * K, -Y * K, lw * K, lh * K, 0, c[1], c[2], c[3], a, add, sub); return end
    local an = math.atan2(M[2], M[1])
    local dx, dy = math.cos(an) * lw / 2, math.sin(an) * lw / 2
    TLn(file, (X - dx) * K, -(Y - dy) * K, (X + dx) * K, -(Y + dy) * K, lh * K, c[1], c[2], c[3], a, sub, add)
  end
  -- A page line th thick (also a turned rect: the grip, the shine)
  local function Seg(x1, y1, x2, y2, th, col, a, sub)
    a = a * M.ga
    if a <= 0.004 then return end
    local c = Col(col)
    local X1, Y1 = P(x1, y1)
    local X2, Y2 = P(x2, y2)
    Ln(X1 * K, -Y1 * K, X2 * K, -Y2 * K, th * math.sqrt(math.abs(M[1] * M[4] - M[2] * M[3])) * K, c[1], c[2], c[3], a, sub)
  end
  -- A corner triangle filling the box x0..x1, y0..y1 but for one corner (miss); SkFaTri leaves out the top left
  local TC = { TL = { 0, 1, 0, 1 }, TR = { 1, 0, 0, 1 }, BL = { 0, 1, 1, 0 }, BR = { 1, 0, 1, 0 } }
  local function Tri(x0, y0, x1, y1, miss, col, a, sub)
    a = a * M.ga
    if a <= 0.004 or x1 - x0 < 0.05 or y1 - y0 < 0.05 then return end
    local c = Col(col)
    local X, Y = P((x0 + x1) / 2, (y0 + y1) / 2)
    local w = math.sqrt(M[1] * M[1] + M[2] * M[2]) * (x1 - x0) * K
    local h = math.sqrt(M[3] * M[3] + M[4] * M[4]) * (y1 - y0) * K
    if math.abs(M[2]) < 0.002 * math.abs(M[1]) then
      nTex = nTex + 1
      local tx = Pool(texs, nTex, top, A.Tri, X * K, -Y * K, w, h, 0, c[1], c[2], c[3], a, false, sub)
      local q = TC[miss]
      tx:SetTexCoord(q[1], q[2], q[3], q[4])
      tx._tc = true
      return
    end
    local an = math.atan2(M[2], M[1]) -- (turned: a textured line along the box's width, flipped by its coords)
    local dx, dy = math.cos(an) * w / 2, math.sin(an) * w / 2
    TLn(A.Tri, X * K - dx, -Y * K + dy, X * K + dx, -Y * K - dy, h, c[1], c[2], c[3], a, sub, false, TC[miss])
  end
  -- A picture about its middle, turned by rot more (square ones only)
  local function Img(file, cx, cy, w, h, rot, a, sub)
    a = a * M.ga
    if a <= 0.004 then return end
    local X, Y = P(cx, cy)
    local sc = math.sqrt(math.abs(M[1] * M[4] - M[2] * M[3])) -- (one scale: a turned texture must stay square)
    Tex(file, X * K, -Y * K, w * sc * K, h * sc * K, -(math.atan2(M[2], M[1]) + rot), 1, 1, 1, a, false, sub)
  end
  -- A parallelogram: its top or bottom edge from (bx, by) w long, its slanted side (fx <= 0, fy)
  local function Para(bx, by, w, fx, fy, col, a, sub)
    if math.abs(fy) < 0.05 then return end
    local y0, y1 = math.min(by, by + fy), math.max(by, by + fy)
    Q(WHITE, bx + (w + fx) / 2, (y0 + y1) / 2, w + fx, y1 - y0, col, a, sub)
    Tri(bx + fx, y0, bx, y1, fy > 0 and "TL" or "BL", col, a, sub)
    Tri(bx + w + fx, y0, bx + w, y1, fy > 0 and "BR" or "TR", col, a, sub)
  end

  -- wheel252 (iron-rimmed, eight spokes), turned by an
  local function Wheel(x, y, r, an)
    for i = 0, 7 do
      local a = an + i * math.pi / 4
      Seg(x, y, x + math.cos(a) * (r - 1.5), y + math.sin(a) * (r - 1.5), 1.2, "8a5a30", 1, -8)
    end
    local X, Y = P(x, y)
    local sx, sy = math.sqrt(M[1] * M[1] + M[2] * M[2]) * K, math.sqrt(M[3] * M[3] + M[4] * M[4]) * K
    local c = HX["8a5a30"]
    RingTex(X * K, -Y * K, (r - 1.6) * sx, (r - 1.6) * sy, 2 * sx, c[1], c[2], c[3], M.ga, -8)
    c = HX["3a3e46"]
    RingTex(X * K, -Y * K, r * sx, r * sy, 1.8 * sx, c[1], c[2], c[3], M.ga, -8)
    Q(DOT, x, y, 4.6, 4.6, "5a5e66", 1, -7)
    Q(DOT, x - 0.6, y - 0.6, 1.8, 1.8, "ffffff", 0.4, -6)
  end
  -- The wagon's back: the far handle (behind the bed), the pennant, the floor, back wall and left end (handles252, wagon252)
  local function Back(lift, pf, t)
    local D = G.D
    local ax, ay = G.x0 + 2 + D, G.top + 5 - D
    local ex, ey = ax - 40, ay - 9 - lift * 9
    Seg(ax, ay, ex, ey, 3, "6a4426", 1, -8)
    local k = (ax - 37) / (ax - ex) -- (its light edge only left of the wagon's end)
    Seg(ax + (ex - ax) * k, ay - 0.5 + (ey - ay) * k, ex, ey - 0.5, 1.6, "a87444", 1, -7)
    local cx, cy = ex - D - 1, ey + D + 0.5 -- the crossbar with its grip
    Seg(cx, cy, cx + D, cy - D, 2.6, "6a4426", 1, -8)
    Seg(cx + D * 0.25, cy - D * 0.25, cx + D * 0.75, cy - D * 0.75, 3, "3a2414", 1, -7)
    local px, py = G.x1 + D - 3, G.top - D
    Q(WHITE, px, py - 12, 1.6, 24, "6a4426", 1, -8)
    Q(DOT, px, py - 25, 2.8, 2.8, "5a5e66", 1, -7)
    local fl = math.sin(t * 3 * pf) * 1.2 * math.min(1, pf)
    local X1, Y1 = P(px + 0.8, py - 19.5)
    local X2, Y2 = P(px + 13, py - 19.5 + fl * 0.5)
    local c = HX["46d060"]
    TLn(A.Flag, X1 * K, -Y1 * K, X2 * K, -Y2 * K, 7 * math.sqrt(M[3] * M[3] + M[4] * M[4]) * K, c[1], c[2], c[3], M.ga, -8)
    Q(WHITE, px + 3.3, py - 22.6, 5, 0.8, "ffffff", 0.25, -7)
    Q(A.Back, (G.x0 + G.x1 + D) / 2, (G.top - D + G.bot) / 2, G.x1 + D - G.x0, G.bot - G.top + D, "ffffff", 1, -7)
  end
  -- The front: the right end's outer face, the iron-bound sideboard (its crosses), the near handle and grip
  local function Front(lift)
    local D = G.D
    Q(A.End, G.x1 + D / 2, (G.top - D + G.bot) / 2, D, G.bot - G.top + D, "6a4426", 1, 3)
    Seg(G.x1, G.top + 0.7, G.x1 + D, G.top - D + 0.7, 1, "c8945a", 1, 4)
    Q(A.Board, (G.x0 + G.x1) / 2, (G.top + G.bot) / 2, G.x1 - G.x0, G.bot - G.top, "ffffff", 1, 3)
    local ax, ay = G.x0 + 2, G.top + 5
    local ex, ey = ax - 40, ay - 9 - lift * 9
    Seg(ax, ay, ex, ey, 3, "6a4426", 1, 4)
    Seg(ax, ay - 0.5, ex, ey - 0.5, 1.6, "a87444", 1, 5)
    local an = math.atan2(ay - ey, ax - ex)
    Seg(ex + 3, ey + 0.6, ex + 3 + math.cos(an) * 7, ey + 0.6 + math.sin(an) * 7, 3.6, "3a2414", 1, 6)
  end

  -- The crates (crate246, lid246): c = x, base, w, hh, d, u (lid 0 open .. 1 shut), mark, markAge, sq, jig, count, m,
  -- landJ / land (the roll landing now), rs (roll size), straw, n1 / n2 (nails), shine, glow; L = the row's first layer
  local function Lid(x, base, w, hh, d, u, L)
    local l, top = x - w / 2, base - hh
    if u >= 0.98 then -- (shut: the face, the lip with its light edge)
      Para(l + d, top - d, w, -(d - 1.6), d - 1.6, "c8935a", 1, L)
      Q(WHITE, x, top - 1.3, w + 1, 0.6, "b89272", 1, L)
      Q(WHITE, x, top - 0.4, w + 1, 1.2, "9a6436", 1, L)
      return
    end
    local a = (1 - clamp(u)) * math.pi * 0.38
    local p, q, v = HX["5e3c20"], HX["c8935a"], clamp(u)
    M.lc = M.lc or {}
    M.lc[1], M.lc[2], M.lc[3] = lerp(p[1], q[1], v), lerp(p[2], q[2], v), lerp(p[3], q[3], v)
    Para(l + d, top - d, w, -math.cos(a) * d, -math.sin(a) * (d + 2) + math.cos(a) * d, M.lc, 1, L)
  end
  local function Crate(c, L)
    local x, base, w, hh, d, u = c.x, c.base, c.w, c.hh, c.d, c.u
    local l, r, top = x - w / 2, x + w / 2, base - hh
    Push()
    mT(x + c.jig, base); mS(1 + c.sq * 0.1, 1 - c.sq * 0.1); mT(-x, -base)
    Q(DOT, x + d / 2, base + 0.5, w + 4, 4, "000000", 0.35, L)
    if u < 0.5 then Lid(x, base, w, hh, d, u, L) end
    if u < 1 then -- the opening, straw on top
      Para(l + d, top - d, w, -d, d, "1e1208", 1, L)
      for i = 0, math.min(10, math.floor(w / 2.5 + 0.5)) - 1 do
        local sx = l + 1 + h244(i + x) * (w - 2) + h244(i + 3) * d * 0.6
        local sy = top - h244(i + 7) * d * 0.8
        Seg(sx, sy, sx + 1.6 - h244(i) * 3.2, sy - 0.8 - h244(i + 1), 0.6, "dcb45a", 0.75, L + 1)
      end
    end
    if u < 0.55 then -- the rolls inside (the front boards hide all but their tops), a straw sticking out
      for j = 0, c.count - 1 do
        local land = j == c.landJ and c.land or 9
        local sp = c.m > 1 and (j + 0.5) / c.m or 0.5
        local up = 2.4 + (land < 0.45 and math.max(0, damp(land, 18, 7)) * 6 or 0)
        Img(A.Roll, l + 3 + sp * (w - 6) + d * 0.4, top - up, 2.5 * c.rs, 2.5 * c.rs, ((j * 1.7) % 1 - 0.5) * 0.6, 1, L + 1)
      end
      if c.straw ~= 0 then
        Seg(x + c.straw, top + 1, x + c.straw + 2.5, top - 6.5, 0.9, "e8c860", 1, L + 1)
        Seg(x + c.straw - 3, top + 1, x + c.straw - 5.5, top - 4, 0.9, "c8a040", 1, L + 1)
      end
    end
    Q(A.Side, r + d / 2, (top - d + base) / 2, d, hh + d, "ffffff", 1, L + 2)
    Q(A.Crate, x, top + hh / 2, w, hh, "ffffff", 1, L + 2)
    if c.mark > 0 then
      local pop = (c.markAge and c.markAge < 0.25) and 1 + damp(c.markAge, 22, 9) * 0.5 or 1
      local sz = math.min(10, w * 0.42) * pop * 1.2
      Img(A.Plus, x, top + hh * 0.5, sz, sz, 0, clamp(c.mark), L + 3)
    end
    if c.glow > 0 then Q(GLOW, x, top + hh * 0.5, w * 0.9, math.min(hh, w * 0.9), "78ff8c", 0.55 * c.glow, L + 3, true) end
    if c.shine > 0 and c.shine < 1 then -- a slanted light band sweeping across the front
      local sx = lerp(l - 12, r + 12, c.shine)
      Seg(sx, base, sx + 6, top, 6 * hh / math.sqrt(hh * hh + 36), "fffae6", 0.55 * clamp((sx - l) / 4) * clamp((r - sx - 6) / 4), L + 3)
    end
    if u >= 0.5 then Lid(x, base, w, hh, d, u, L + 2) end
    if c.n1 >= 0 then Q(DOT, l + 2.5, top - 0.7, 2, 2, "2a2e34", 1, L + 3) end
    if c.n2 >= 0 then Q(DOT, r - 2.5, top - 0.7, 2, 2, "2a2e34", 1, L + 3) end
    Pop()
  end
  -- The stamp, turning from side-on (handle up) to face-on (stampMorph247: the two pictures cross over)
  local function Stamp(x, y, th, sc, sq, W1, H1, sub)
    local kx, ky = sc * (1 + sq * 0.08), sc * (1 - sq * 0.08)
    Q(A.StampS, x, y - 4.6 * ky, 16 * kx, 16 * ky, "ffffff", clamp((1 - th) * 1.6), sub)
    Q(A.StampF, x, y, 16 * W1 / 12.4 * kx, 16 * H1 / 7.4 * ky, "ffffff", clamp(th * 1.6), sub)
  end
  -- sPose251: it rises from behind the crate, swings over its top toward us, turns, thumps the front, swings back and
  -- sinks (t from the thump): behind, x, y, th, sc, sq
  local function SPose(t, x, topY, hh, d)
    if t < -0.55 or t > 0.5 then return nil end
    local fy, bx, over = topY + hh * 0.5, x + d + 1, topY - 13
    if t < -0.32 then return true, bx, lerp(topY + 8, over, eOut((t + 0.55) / 0.23)), 0, 1, 0 end
    if t < -0.2 then local u = sm((t + 0.32) / 0.12); return false, lerp(bx, x, u), lerp(over, fy - 2, u) - math.sin(u * math.pi) * 4, u, lerp(1, 1.6, u), 0 end
    if t < -0.1 then return false, x, fy - 2, 1, 1.6 + math.sin((t + 0.2) / 0.1 * math.pi) * 0.04, 0 end
    if t < 0 then local u = (t + 0.1) / 0.1; return false, x, fy, 1, lerp(1.6, 1, u * u), 0 end
    if t < 0.07 then return false, x, fy, 1, 1, 1 end
    if t < 0.2 then local u = eOut((t - 0.07) / 0.13); return false, x, fy - u * 3, 1, lerp(1, 1.5, u), 0 end
    if t < 0.32 then local u = sm((t - 0.2) / 0.12); return u > 0.6, lerp(x, bx, u), lerp(fy - 3, over, u) - math.sin(u * math.pi) * 4, 1 - u, lerp(1.5, 1, u), 0 end
    return true, bx, lerp(over, topY + 8, sm((t - 0.32) / 0.18)), 0, 1, 0
  end
  local function Pos(s, k) -- (wpos251: one row, or two from 9 crates: the back row raised 4 and shifted)
    if not s.two then return G.x0 + 3 + (k + 0.5) * s.cell, G.fb end
    if k < s.nb then return G.x0 + 3 + (k + 0.5) * s.cell + 4, G.fb - 4 end
    return G.x0 + 3 + (k - s.nb + 0.5) * s.cell + (s.nb - (s.N - s.nb)) * s.cell / 2, G.fb
  end

  -- Particles at page points (moved by the wagon's offset M.ox, M.oy), page velocities (y down), radii
  local function PBit(x, y, vx, vy, g, size, life, col, vr)
    local c = HX[col]
    Bit((x + M.ox) * K, -(y + M.oy) * K, vx * K, -vy * K, g * K, size * 2 * K, life, c[1], c[2], c[3], vr)
  end
  local function PDot(x, y, vx, vy, g, size, life, col, a)
    local F = Fx()
    if not F then return end
    local c = HX[col]
    local sx, sy = Scr((x + M.ox) * K, -(y + M.oy) * K)
    F.Dot({ x = sx, y = sy, vx = vx * K, vy = -vy * K, g = g * K, size = size * 2 * K, life = life, a = a, r = c[1], gg = c[2], b = c[3] })
  end
  local function PRing(x, y, size, grow, life, col)
    local F = Fx()
    if not F then return end
    local c = HX[col]
    local sx, sy = Scr((x + M.ox) * K, -(y + M.oy) * K)
    F.Ring(sx, sy, 2 * (size + grow) * K, life, 0, c[1], c[2], c[3])
  end
  local function Spark(x, y, n, sp)
    for _ = 1, n do PBit(x - 5, y + 1, -40 - math.random() * sp, -20 - math.random() * sp * 0.5, 260, 0.8, 0.35, math.random() < 0.5 and "ffb040" or "ffe080", 0) end
  end

  -- draw246 with the F1 hooks: the stamp behind, every crate (its lid, rolls, plus, add-ons), the stamp in front
  local CR = {}
  local function Crates(s, t, ts, fin, rattle, cb, cl)
    local ev, N, w, hh, d = s.ev, s.N, s.w, s.hh, s.d
    local T, lidT, stT = FA_HIT, FA_HIT + 0.45, FA_HIT + 1
    local W1, H1 = math.min(14, w * 0.62), math.min(12, hh * 0.62)
    local sb, sx, sy, sth, ssc, ssq
    if ev.full then
      local ex, eb = Pos(s, ev.k)
      sb, sx, sy, sth, ssc, ssq = SPose(t - stT, ex, eb - hh, hh, d)
    end
    if sx and sb then Stamp(sx, sy, sth, ssc, ssq, W1, H1, -6) end
    for k = 0, N - 1 do
      local x, base = Pos(s, k)
      local topY = base - hh
      local m, bef, mine = s.tot[k], s.bef[k], ev.k == k
      local fe = mine and ev.full
      local tl = t - T
      local exi = 1
      if s.two and k >= s.nb and bef == 0 then exi = mine and clamp((t - 0.05) / 0.3) or 0 end -- (a second-row crate pops in for its first roll)
      if exi > 0 then
        CR.x, CR.base, CR.w, CR.hh, CR.d, CR.rs, CR.m = x, base, w, hh, d, s.s, m
        CR.count, CR.sq, CR.u, CR.mark, CR.markAge, CR.jig, CR.landJ, CR.land = bef, 0, 0, 0, nil, 0, -1, 9
        if mine and tl >= 0 then
          CR.count, CR.landJ, CR.land = bef + 1, ev.j, tl
          if tl < 0.3 then CR.sq = damp(tl, 30, 9) * 0.45 end
        end
        if ev.full and math.abs(ev.k - k) == 1 then
          local q = t - lidT
          if q >= 0 and q < 0.4 then CR.jig = damp(q, 50, 10) * 1.2 * (k > ev.k and 1 or -1) end
        end
        if bef >= m then CR.u, CR.mark = 1, 1
        elseif fe then
          local q = t - lidT
          CR.u = q < -0.2 and 0 or (q < 0 and ((q + 0.2) / 0.2) ^ 2 or 1 - damp(q, 26, 8) * 0.12)
          if q >= 0 and q < 0.25 then CR.sq = math.max(CR.sq, damp(q, 36, 10) * 0.8) end
          local qs = t - stT
          if qs >= 0.07 then CR.mark, CR.markAge = 1, qs - 0.07 end
          if qs >= 0 and qs < 0.2 then CR.sq = math.max(CR.sq, damp(qs, 40, 12) * 0.9) end
        end
        if fin and ts >= FP and k == N - 1 then CR.mark = 1 end
        -- the add-ons (ADD253): crate rock, the others jump on a seal, nail pops, shine and glow, a straw that stays
        local rock, jy = 0, 0
        if mine and tl >= 0 and tl < 0.8 then rock = damp(tl, 19, 5.5) * 0.11 * (s.p1 % 2 == 1 and 1 or -1) end
        if ev.full and not mine then
          for i = 1, 2 do
            local dt = t - (i == 1 and lidT or stT) - math.abs(k - ev.k) * 0.045
            if dt >= 0 and dt < 0.24 then jy = jy + math.sin(dt / 0.24 * math.pi) * (i == 1 and 2.6 or 2) end
          end
        end
        CR.n1, CR.n2 = -1, -1
        if bef >= m then CR.n1, CR.n2 = 9, 9
        elseif fe and t >= lidT then CR.n1, CR.n2 = t - lidT - 0.12, t - lidT - 0.24 end
        CR.shine = fe and (t - stT - 0.12) / 0.35 or -1
        CR.glow = (fe and t >= stT + 0.07) and clamp(1 - (t - stT - 0.07) / 0.9) or 0
        CR.straw = CR.count > 0 and ((k * 7) % 5) - 2 + 0.01 or 0
        jy = jy + math.sin(t * 57 + k * 1.9) * rattle + cb * (1 + (k % 3) * 0.25)
        Push()
        if exi < 1 then local sc = math.max(0.05, eBack(exi)); mT(x, base); mS(sc, sc); mT(-x, -base) end
        if cl ~= 0 then mT(cl * (1 + k * 0.06), 0) end
        if rock ~= 0 then local px = x + (rock > 0 and 1 or -1) * w / 2; mT(px, base); mR(rock); mT(-px, -base) end
        if jy ~= 0 then mT(0, -jy) end
        Crate(CR, (s.two and k < s.nb) and -5 or -1)
        Pop()
        -- its moments' bits (straw burst, lid dust, nail pops, stamp ink, the pop-in's dust)
        if exi < 1 and not s.exP then s.exP = true; for _ = 1, 5 do PDot(x + R(-0.5, 0.5) * w, base - 1, R(-20, 20), -8 - math.random() * 10, -10, 1.2, 0.4, "c8aa78", 0.5) end end
        if mine and tl >= 0 and not s.landP then
          s.landP = true
          for i = 0, 11 do PBit(x + R(-0.25, 0.25) * w, topY - 2, R(-45, 45), -45 - math.random() * 45, 260, 0.9, 0.6, i % 3 ~= 0 and "e8c860" or "c8a040", 14) end
          for i = 0, 5 do PBit(x + (math.random() - 0.3) * w * 0.6, topY - 2, R(-25, 25), -25 - math.random() * 30, 200, 0.8, 0.45, i % 2 == 1 and "e8c860" or "c8a040", 10) end
        end
        if fe and t >= lidT and not s.lidP then
          s.lidP = true
          for _ = 1, 5 do PDot(x + R(-0.5, 0.5) * w, topY - 1, R(-20, 20), -8 - math.random() * 14, -10, 1.2 + math.random(), 0.5, "c8aa78", 0.5) end
        end
        for j = 1, 2 do
          if fe and t >= lidT + 0.12 * j and not s.nailP[j] then
            s.nailP[j] = true
            local nx = x + (j == 2 and w / 2 - 2.5 or -w / 2 + 2.5)
            PRing(nx, topY - 1, 1, 5, 0.2, "ffffff")
            local F = Fx()
            if F then local gx, gy = Scr((nx + M.ox) * K, -(topY - 0.7 + M.oy) * K); F.Glint(gx, gy, 10 * K, 0.25, 0, 1, 1, 1) end
          end
        end
        if fe and t >= stT and not s.stP then
          s.stP = true
          for _ = 1, 7 do
            local a = math.random() * 6.28
            PBit(x + math.cos(a) * w * 0.35, topY + hh * 0.5 + math.sin(a) * hh * 0.3, math.cos(a) * 50, math.sin(a) * 30 - 10, 150, 0.8, 0.35, "46d060", 0)
          end
        end
      end
    end
    if sx and not sb then Stamp(sx, sy, sth, ssc, ssq, W1, H1, 7) end
  end
  -- The roll in flight: it falls level from above, spinning, its ribbon unwinding off its top (rewinds as it lands)
  local function Drop(s, t)
    local tt = t - FA_HIT
    if tt < -0.55 or tt >= 0 then return end
    local u = (tt + 0.55) / 0.55
    local x, base = Pos(s, s.ev.k)
    local L = (s.two and s.ev.k < s.nb) and -5 or -1
    local px, py, rs = x + s.d * 0.4, lerp(-75, base - s.hh - 1, u * u), s.s
    local al = clamp(u / 0.2)
    local len = u < 0.8 and 5 + u * 20 or 21 * (1 - (u - 0.8) / 0.2)
    if len > 0.5 then
      local y0, sway = py - rs * 0.75, math.sin(u * 9) * 1.2
      Seg(px, y0, px + sway, y0 - len, rs * 1.7, "f4ecda", 0.92 * al, L)
      Seg(px - rs * 0.9, y0, px - rs * 0.8 + sway, y0 - len, 0.6, "96886e", 0.7 * al, L + 1)
      Seg(px + rs * 0.9, y0, px + rs * 0.8 + sway, y0 - len, 0.6, "96886e", 0.7 * al, L + 1)
    end
    Img(A.Roll, px, py, 2.5 * rs, 2.5 * rs, math.sin(u * 7) * 0.08, al, L + 1)
  end
  -- rollFx256 (the exaggerated Roll out): the burnout's dirt, gravel and sparks; the blast (scorch marks, a flash, three
  -- rings, a cone of dust and grit, a billowing cloud), the front's landing, speed streaks
  local function FinFx(s, t, ts, wx)
    M.ox, M.oy = 0, 0
    local gy, rear, front = 23, G.x0 + 20 + wx, G.x1 - 18 + wx
    local bt = clamp((ts - 0.35) / (FB - 0.35))
    if ts >= 0.35 and ts < FB then
      for i = 1, 2 do
        local x = i == 1 and rear or front
        if Chance(s, t, bt * 1.8) then
          for _ = 1, math.random() < bt and 2 or 1 do
            local vx, vy = -60 - math.random() * 170 * (0.4 + bt), -15 - math.random() * 80 * (0.4 + bt)
            if math.random() < 0.5 then PBit(x - 7, gy - 1, vx, vy, 320, 0.9 + math.random(), 0.5, math.random() < 0.5 and "6a4a2a" or "8a6a44", 12)
            else PDot(x - 7, gy - 1, vx, vy, -10, 2 + math.random() * 2.5, 0.8, "aa8c64", 0.4) end
          end
        end
        if Chance(s, t, bt * 0.7) then Spark(x, gy, 1, 120) end
      end
    end
    for i = 1, 3 do
      if ts >= G.rb[i] and ts < FB and not s.rb[i] then
        s.rb[i] = true
        for j = 1, 2 do
          local x = j == 1 and rear or front
          Spark(x, gy, 3 + 2 * (i - 1), 160)
          for _ = 1, 6 + 3 * (i - 1) do PDot(x - 4 + R(-4, 4), gy, -20 - math.random() * 70, -6 - math.random() * 18, -8, 2 + math.random() * 2.5, 0.7, "aa8c64", 0.45) end
        end
      end
    end
    if ts < FP then return end
    local q = ts - FP
    local fa = clamp(1 - (q - 1) / 0.8)
    if fa > 0 then
      for _, x0 in ipairs({ G.x0 + 8, G.x1 - 30 }) do Seg(x0, gy + 1.5, math.min(x0 + wx + 12, x0 + 220), gy + 1.5, 2.4, "1a120a", fa * 0.55, -8) end
    end
    if not s.rgo then
      s.rgo = true
      PRing(rear - 10, gy - 8, 6, 90, 0.5, "fff4e0"); PRing(rear - 10, gy - 8, 12, 140, 0.7, "e8d8b0"); PRing(rear - 10, gy - 8, 18, 190, 0.9, "c8b890")
      for j = 0, 59 do
        local a, v = math.pi + (math.random() - 0.5) * 1.3, 140 + math.random() * 320
        local vx, vy = math.cos(a) * v, math.sin(a) * v * 0.6 - 25
        if j % 3 == 0 then PBit(rear - 8, gy - 4, vx, vy, 300, 1 + math.random(), 0.6, "6a4a2a", 10)
        else PDot(rear - 8, gy - 4, vx, vy, -6, 2.6 + math.random() * 3.5, 1, "bea078", 0.5) end
      end
      for _ = 1, 18 do PDot(rear - 14 + R(-10, 10), gy - 4, -20 - math.random() * 50, -18 - math.random() * 45, -14, 6 + math.random() * 6, R(1.3, 1.8), "c8af8c", 0.28) end
      Spark(rear, gy, 16, 260); Spark(front, gy, 10, 220)
    end
    if q < 0.22 then Q(GLOW, rear - 16, gy - 8, 220, 100, "fff0d2", 0.95 * (1 - q / 0.22), 7, true) end
    if q >= 0.5 and not s.rland then
      s.rland = true
      Spark(front, gy, 8, 180)
      for _ = 1, 12 do PDot(front + R(-6, 6), gy, R(-45, 45), -10 - math.random() * 24, -6, 2 + math.random() * 2, 0.6, "aa8c64", 0.45) end
    end
    if q < 0.7 and Chance(s, t, 0.9) then Spark(rear, gy, 1, 200) end
    local SK = s.sk -- the streaks: born near the wagon at random heights, shooting back, stretching then fading
    if q < 0.75 and t - (s.skT or 0) > 0.012 then
      s.skT = t
      for _ = 1, q < 0.25 and 3 or 2 do
        SK[#SK + 1] = { t = t, x = G.x0 + wx - 10 + math.random() * (G.x1 - G.x0) * 0.6, y = -18 + math.random() * 40, v = 400 + math.random() * 500, L = 18 + math.random() * 50, w = 0.8 + math.random() * 1.6, life = 0.25 + math.random() * 0.25 }
      end
    end
    for j = #SK, 1, -1 do
      local k2 = SK[j]
      local a = t - k2.t
      if a > k2.life then table.remove(SK, j)
      else
        local u = a / k2.life
        local hx = k2.x - k2.v * a * 0.35
        local len = k2.L * math.sin(math.min(1, u * 1.6) * math.pi * 0.5) * (1 - u * 0.4)
        Q(A.Fade, hx - len / 2, k2.y, len, k2.w, "fff4dc", 0.75 * (1 - u), 7)
      end
    end
    if ts >= FP + 0.95 and not s.fi then s.fi = true; PRing(UX / K, 0, 8, 26, 0.5, "c8ffd0") end
  end

  KIND["First Aid"] = {
    payAt = FA_CLOSE + FP + 0.25,
    lift = 28, drop = 9, -- (the pennant above the bar, the wheels and their dust below)
    Start = function(s)
      s.run = Run("aid")
      local n = math.max(1, s.n)
      local N = math.min(n, 15)
      local per = n / N
      local function kOf(L) return math.min(N - 1, math.floor(L / per + 1e-6)) end
      s.p1 = math.floor(s.f1 * n + 0.5)
      local L = math.max(0, math.min(n - 1, s.p1 - 1)) -- (the point just made: one roll per skill-up)
      s.tot, s.bef = {}, {}
      for k = 0, N - 1 do s.tot[k], s.bef[k] = 0, 0 end
      for q = 0, n - 1 do
        local k = kOf(q)
        s.tot[k] = s.tot[k] + 1
        if q < L then s.bef[k] = s.bef[k] + 1 end
      end
      local k = kOf(L)
      s.ev = { k = k, j = s.bef[k], full = s.bef[k] + 1 >= s.tot[k] }
      s.N = N
      -- wsize251: the crates fill the bed, two rows past 8
      s.two = N > 8
      s.nb = s.two and math.ceil(N / 2) or N
      s.cell = (G.x1 - G.x0 - 6 - (s.two and 4 or 0)) / s.nb
      s.w = s.cell - 3.5
      s.hh = math.min(s.two and 12 or 16, math.max(9, s.w * 0.7))
      s.d = math.min(5, math.max(3, s.w * 0.2))
      s.s = math.min(4.8, math.max(2.6, s.w * 0.22))
      s.sk, s.rb, s.nailP = {}, {}, {}
    end,
    Draw = function(s, t)
      local ts = s.reached and t - FA_CLOSE or -1
      local fin = s.reached and ts >= 0
      local ev, T = s.ev, FA_HIT
      local lidT, stT = T + 0.45, T + 1
      if t >= T and not s.landS then s.landS = true; Hit(s, "SkFaLand", s.p1 % 5 + 1) end
      if ev.full and t >= lidT and not s.lidS then s.lidS = true; Hit(s, "SkFaLid", 1) end
      if ev.full and t >= stT and not s.stS then s.stS = true; Hit(s, "SkFaStamp", s.p1 % 5 + 1) end
      if fin and not s.buildS then s.buildS = true; ns:PlayGatherFx("SkFaBuild") end
      if fin and ts >= FP and not s.payS then s.payS = true; ns:PlayGatherFx("SkFaPay") end
      -- the wagon's motion: a thump per landing, lid slam and stamp; the finale's burnout, squat and launch (roll256)
      local a = t - T
      local wx, wy, al, lift, pf, ws, rot, rattle, cb, cl, sx, sy = 0, 0, 1, 0, 1, 0, 0, 0, 0, 0, 1, 1
      if a >= 0 then wy = damp(a, 30, 8) * 0.7 end
      if ev.full then wy = wy + damp(a - 0.45, 32, 8) * 1.4 + damp(a - 1, 36, 10) * 0.9 end
      if fin then
        lift = clamp((ts - 0.4) / 0.4)
        local ws0 = 3 * (8 * (FB - 0.35) + 16 * (FB - 0.35) ^ 2)
        if ts < FB then
          local bt = clamp((ts - 0.35) / (FB - 0.35))
          ws = ts > 0.35 and 3 * (8 * (ts - 0.35) + 16 * (ts - 0.35) ^ 2) or 0
          wx, wy = math.sin(t * 71) * bt * 2.2, wy + math.cos(t * 63) * bt * 1.5
          wy = wy + damp(ts - 0.55, 30, 8) * 1.4 + damp(ts - 0.8, 30, 8) * 1.4 + damp(ts - 1.02, 30, 8) * 1.4
          rattle, pf = bt * 1.5, 1 + bt * 3
        elseif ts < FP then
          local h = eOut(clamp((ts - FB) / 0.16))
          ws, wx = ws0, -12 * h + math.sin(t * 90) * 0.5 * h
          sx, sy, rot, pf, lift = 1 + 0.12 * h, 1 - 0.16 * h, -0.04 * h, 0, 1
        else
          local q = ts - FP
          ws, wx = ws0 + q * 40, -12 + 1500 * q * q + 180 * q
          local st = q < 0.14 and 1 - q / 0.14 or 0
          sx = 1 + 0.55 * st + (q >= 0.14 and damp(q - 0.14, 26, 8) * 0.12 or 0)
          sy = 1 - 0.28 * st
          rot = -0.62 * math.sin(clamp(q / 0.5) * math.pi) ^ 0.8
          cl = q < 0.32 and -16 * math.sin(q / 0.32 * math.pi) or 0
          cb = math.max(0, math.sin(clamp(q / 0.34) * math.pi)) * 8 + (q > 0.5 and damp(q - 0.5, 30, 8) * 3 or 0)
          wy = wy + (q > 0.5 and damp(q - 0.5, 32, 8) * 2.5 or 0)
          lift, pf, al = 1, 4, 1 - clamp((wx - 140) / 80)
        end
      end
      M.ga, M.n = 1, 0
      mI()
      if fin then FinFx(s, t, ts, wx) end
      -- the wagon: squashed and turned about its back wheel (wr256), wheels, then everything on it moved by (wx, wy)
      M.ga = al
      if sx ~= 1 or sy ~= 1 then mT(G.cx + wx, 24); mS(sx, sy); mT(-(G.cx + wx), -24) end
      if rot ~= 0 then mT(G.x0 + 20 + wx, 24); mR(rot); mT(-(G.x0 + 20 + wx), -24) end
      Wheel(G.x0 + 20 + wx, 16, 8, wx / 8 + ws)
      Wheel(G.x1 - 18 + wx, 16, 8, wx / 8 + ws)
      mT(wx, wy)
      M.ox, M.oy = wx, wy
      Back(lift, pf, t)
      Crates(s, t, ts, fin, rattle, cb, cl)
      Front(lift)
      Drop(s, t)
      M.ga = 1
      -- the module shakes (sh239), jolts on the slam and the thump (A2), hard at the launch (F1)
      local jx, jy = 0, 0
      if ts >= 0 and ts < FB then local k = ts / FB * 1.4; jx, jy = math.sin(t * 70) * k, math.cos(t * 53) * k * 0.6
      elseif ts >= FP and ts < FP + 0.25 then local k = (1 - (ts - FP) / 0.25) * 3; jx, jy = math.sin(t * 90) * k, math.cos(t * 77) * k end
      if fin and ts >= FP and ts < FP + 0.45 then
        local k = (1 - (ts - FP) / 0.45) * 6
        jx, jy = jx + math.sin(t * 95) * k, jy + math.cos(t * 83) * k
      elseif ev.full then
        if a >= 0.45 and a < 0.51 then jy = jy + 1.4 elseif a >= 1 and a < 1.06 then jy = jy - 1.2 end
      end
      s.dx, s.dy = jx * K, -jy * K
      if s.reached then Payoff(s, ts - (FP + 0.25), 0) end
      s.lastT = t
    end,
  }
end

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
  nTex, ncTex, nLine, nTLine = 0, 0, 0, 0
  if bclip then bclip:Hide() end
  st.dx, st.dy, st.iconSize, st.iconLit, st.iconSx, st.iconSy = 0, 0, 20, false, 1, 1
  st.kind.Draw(st, t)
  Finish()
  host:ClearAllPoints()
  host:SetPoint("TOPLEFT", st.track, "TOPLEFT", st.dx, st.dy)
  host:SetAlpha(a)
  if unlockTex then -- (the next unlock waits dimmed until it's reached)
    unlockTex:SetSize(st.iconSize * st.iconSx, st.iconSize * st.iconSy)
    unlockTex:SetAlpha(a * (st.iconLit and 1 or 0.5))
    if st.kind.iconY or st.movedIcon or (st.iconDy or 0) ~= 0 then -- (a scene taller than the bar puts the next unlock beside its middle; one can throw it)
      unlockTex:ClearAllPoints()
      unlockTex:SetPoint("CENTER", host, "LEFT", UX, (st.kind.iconY or 0) + (st.iconDy or 0))
      st.movedIcon = true
    end
  end
end
function ns.SkillScene.Stop()
  if st and st.movedIcon and unlockTex then
    unlockTex:ClearAllPoints()
    unlockTex:SetPoint("LEFT", st.track, "RIGHT", 6, 0) -- (Skill.lua's place for it)
  end
  st = nil
  if host then host:Hide() end
  if unlockTex then unlockTex:SetSize(20, 20) end
end
function ns.SkillScene.Active() return st ~= nil end
-- How far below the bar a scene reaches (Skill.lua moves the note and the banner's bottom down by it)
function ns.SkillScene.Drop(name) return KIND[name] and KIND[name].drop or 0 end
-- How far above the bar a scene reaches (Skill.lua moves the bar down under the title by it)
function ns.SkillScene.Lift(name) return KIND[name] and KIND[name].lift or 0 end
-- When the scene's payoff lights the next unlock (Skill.lua reveals what's new then)
function ns.SkillScene.PayAt(name)
  local p = KIND[name] and KIND[name].payAt
  if type(p) == "function" then p = st and p(st) end
  return p or 1.5
end
