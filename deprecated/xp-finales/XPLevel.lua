-- Dopamine Loot: the bar's end (1.5.0, part 1h), on the XP bar module and the light kit. The lock:
-- docs/mockups/xp-levelend.html (Final tab, "In turns"), sounds docs/mockups/xp-levelend-snd.html (recipes in
-- docs/leveling.md). When the fill reaches the level's end, the bar itself heats in small stepped columns (the
-- slightly pixelated look is deliberate) through a 1.5 s build-up of seven rumbles, a held beat, then the finale; the
-- fill is emptied at the finale and the new level eases in after it. Three take turns, each level-up the next:
--   Forge strikes -> Final blow   (FB): hammer blows at the centre heat it out from the strike; one massive last blow
--   Lit fuse -> Detonation        (FD): two sparks race to the ends; the ends crack, two fronts meet in a blast
--   Boiling over -> Bubbles rise  (BR): it boils; big bubbles break free and float up the screen, popping
-- Everything is worked out in the page's px around the bar (x from the bar's left, y down from its top) and drawn
-- through PX/PY (times S, mirrored by the flip). The scene runs on real time (the page's lvDrive gets the real dt), so
-- the one sound file per finale stays in step; the kit's freezes only slow the fill and the other moments.
-- Deliberate differences: no screen shake (the game can't); the game's own level-up text and ding (no page text).
local _, ns = ...
local X = ns.XPBar
local K = ns.XPKit
local D = X.D
local clamp, lerp, rnd = K.clamp, K.lerp, K.rnd
local eOut, eIn = K.eOut, K.eIn
local L = {}
ns.XPLevel = L

local BIG = 1.35
local FRB = { 0, 0.36, 0.66, 0.92, 1.12, 1.28, 1.4 } -- the seven rumbles
local BU, HO = 1.5, 0.35
local PAY = BU + HO
local TURN = { "FB", "FD", "BR" }
local LGd = { 1, 214 / 255, 120 / 255 }
local ORG = { 1, 150 / 255, 70 / 255 }
local LW = { 252 / 255, 248 / 255, 1 }
local WARM = { 1, 236 / 255, 200 / 255 }

-- this frame's bar: b = the page's bar in px (x 0..w, y 0 top .. 12 bottom); PX/PY into game units
local g = {} ---@type table (X.Geo of this frame)
local S, b = 1, { x = 0, y = 0, w = 600, h = 12 }
local function PX(x) return g.L + x * S end
local function PY(y) return K.Y(y) end

---------------------------------------------------------------------------
-- The page's light, in px (lg, lsp, lst, lring)
---------------------------------------------------------------------------
local function lg(x, y, r, c, a) if a > 0.004 and r > 0.2 then K.Glow(PX(x), PY(y), r * S, c, a, 3) end end
local function lsp(x, y, s, a, c)
  if a <= 0.004 then return end
  K.Glow(PX(x), PY(y), s * 3.2 * S, c or LGd, a * 0.5, 3)
  K.Glow(PX(x), PY(y), s * 1.15 * S, LW, a, 4)
end
local function lst(x0, y0, x1, y1, w, a, c) K.Streak(PX(x0), PY(y0), PX(x1), PY(y1), w * S, a, c or LGd) end
-- a circle of light (the page's lring with rx = ry): a colored stroke and a warm inner line, as line segments
local function lring(x, y, R, w, a, c)
  if a <= 0.004 or R <= 0 then return end
  local cx, cy, r = PX(x), PY(y), R * S
  local n = math.floor(clamp(r / 7, 16, 72))
  for pass = 1, 2 do
    local rr, ww, col, aa = pass == 1 and r or r * 0.97, pass == 1 and w * S or w * 0.4 * S, pass == 1 and c or WARM, pass == 1 and a * 0.6 or a
    local px, py = cx + rr, cy
    for i = 1, n do
      local an = i / n * 2 * math.pi
      local qx, qy = cx + math.cos(an) * rr, cy + math.sin(an) * rr
      D.Line(px, py, qx, qy, ww, col[1], col[2], col[3], math.min(1, aa), nil, pass == 1 and 3 or 4)
      px, py = qx, qy
    end
  end
end
-- a flat flash over the bar (additive)
local function barFlash(r, gg, bb, a) if a > 0.004 then D.Rect("top", g.L, g.B, g.R, g.T, r, gg, bb, math.min(1, a), 4) end end

---------------------------------------------------------------------------
-- The heated bar: stepped columns (1.5 px) over the fill, each a top half and a slightly darker bottom half on the
-- page's dark backing, the notches burning faint, a gold glow band and a white-hot core where it's hottest. Its own
-- textures, made once per bar and recolored each frame (hundreds of slices: no per-frame pooling)
---------------------------------------------------------------------------
local HT = { [true] = { { 165, 90, 248 }, { 120, 38, 34 }, { 240, 130, 40 }, { 255, 244, 214 } },
  [false] = { { 93, 30, 149 }, { 70, 18, 22 }, { 190, 80, 20 }, { 240, 170, 80 } } }
local HAT = { 0, 0.3, 0.7, 1 }
local function heatCol(h, top)
  h = clamp(h)
  local st = HT[top]
  local i = 1
  while i < 3 and h > HAT[i + 1] do i = i + 1 end
  local u = (h - HAT[i]) / (HAT[i + 1] - HAT[i])
  local a, c = st[i], st[i + 1]
  return (a[1] + (c[1] - a[1]) * u) / 255, (a[2] + (c[2] - a[2]) * u) / 255, (a[3] + (c[3] - a[3]) * u) / 255
end

-- The textures, kept for the session (moved over if the bar's StatusBar changes) and made ahead of time, a few per
-- frame (L.Warm), so the level-up itself creates nothing. Each slice remembers what it shows: a frame only touches the
-- slices that changed (the heat is stepped to 1/64, the flex offset to a quarter unit)
local SL, GL, NT = {}, {}, {} -- slices { bg, tp, bt }, glow columns { a1, a2, c }, the 19 notches
local HS = { sb = nil, key = nil, n = 0, sw = 1, shown = false, owner = nil }
local glowFrame
local function NewTex(parent, layer, sub)
  local t = parent:CreateTexture(nil, layer, nil, sub)
  t:SetColorTexture(1, 1, 1, 1)
  t:Hide()
  return t
end
local function Hide(t) if t:IsShown() then t:Hide() end end
local function Show(t) if not t:IsShown() then t:Show() end end
local function NewSlice(sb, layer, sub)
  local q = { bg = NewTex(sb, layer, sub), tp = NewTex(sb, layer, math.min(7, sub + 1)), bt = NewTex(sb, layer, math.min(7, sub + 1)) }
  q.bg:SetVertexColor(11 / 255, 9 / 255, 16 / 255, 1)
  return q
end
local function NewGlow()
  if not glowFrame then
    glowFrame = CreateFrame("Frame", nil, UIParent)
    glowFrame:SetAllPoints(UIParent)
    glowFrame:SetFrameStrata("HIGH")
  end
  local a1, a2, c = NewTex(glowFrame, "ARTWORK", 0), NewTex(glowFrame, "ARTWORK", 0), NewTex(glowFrame, "ARTWORK", 1)
  a1:SetBlendMode("ADD"); a2:SetBlendMode("ADD"); c:SetBlendMode("ADD")
  a1:SetGradient("VERTICAL", CreateColor(1, 214 / 255, 120 / 255, 0.55), CreateColor(1, 214 / 255, 120 / 255, 0)) -- upper half: bright at the middle
  a2:SetGradient("VERTICAL", CreateColor(1, 214 / 255, 120 / 255, 0), CreateColor(1, 214 / 255, 120 / 255, 0.55))
  c:SetVertexColor(1, 253 / 255, 245 / 255, 0.9)
  return { a1 = a1, a2 = a2, c = c }
end

-- textures for this bar: makes at most `budget` new slices/columns; true when everything is there
local function Ensure(gg, budget)
  local sb = gg.sb
  local key = gg.W * 7 + gg.H * 131 + gg.L * 1009 + gg.B * 7919 -- (a number: no string built each frame)
  local layer, sub = X.Layer(sb, 3)
  if HS.sb ~= sb then -- (a new StatusBar: move the slices over)
    for _, q in ipairs(SL) do
      for _, t in ipairs({ q.bg, q.tp, q.bt }) do t:SetParent(sb); t:Hide() end
      q.bg:SetDrawLayer(layer, sub); q.tp:SetDrawLayer(layer, math.min(7, sub + 1)); q.bt:SetDrawLayer(layer, math.min(7, sub + 1))
    end
    for _, t in ipairs(NT) do t:SetParent(sb); t:SetDrawLayer(layer, math.min(7, sub + 2)); t:Hide() end
    HS.sb, HS.key = sb, nil
  end
  if HS.key ~= key then -- (resized or moved: every slice is placed again)
    HS.key = key
    HS.n = math.max(40, math.floor(gg.W / (1.5 * gg.S) + 0.5))
    HS.sw = gg.W / HS.n
    for _, q in ipairs(SL) do q.off, q.hq, q.aq = nil, nil, nil end
    for _, c in ipairs(GL) do c.x, c.aq = nil, nil end
    L.HideStrip()
  end
  while #NT < 19 do local t = NewTex(sb, layer, math.min(7, sub + 2)); t:SetVertexColor(10 / 255, 10 / 255, 10 / 255, 1); NT[#NT + 1] = t end
  local made = 0
  while #SL < HS.n and made < budget do SL[#SL + 1] = NewSlice(sb, layer, sub); made = made + 1 end
  local ng = math.ceil(HS.n / 2)
  while #GL < ng and made < budget do GL[#GL + 1] = NewGlow(); made = made + 1 end
  return #SL >= HS.n and #GL >= ng
end
function L.HideStrip()
  for _, q in ipairs(SL) do Hide(q.bg); Hide(q.tp); Hide(q.bt); q.vis = false end
  for _, c in ipairs(GL) do Hide(c.a1); Hide(c.a2); Hide(c.c); c.vis = false end
  for _, t in ipairs(NT) do Hide(t) end
  HS.shown, HS.owner = false, nil
end

-- the warm-up: a while after entering the world (and whenever the bar changes), the strip is made 40 a frame
local warm = CreateFrame("Frame")
warm:Hide()
warm:SetScript("OnUpdate", function(self)
  local gg = X.Geo()
  if not gg or ns.settings.noXP then self:Hide() return end
  if Ensure(gg, 40) then self:Hide() end
end)
function L.Warm() warm:Show() end

local ONE = function() return 1 end
-- hf(x px) -> heat 0..1, or < 0 to leave that slice as it is; yo(x px) -> the page's y offset (px, down) or nil;
-- A: fade; lv: the scene drawing it (an older scene ending doesn't hide a newer one's strip)
local function heatBar(lv, hf, yo, A)
  A = A or 1
  Ensure(g, 100000)
  HS.shown, HS.owner = true, lv
  local sb, k, V = g.sb, g.k, K.V
  local barH = g.H / k -- (the StatusBar's own units)
  local swU = HS.sw / k * 1.07
  local aq = math.floor(A * 64 + 0.5)
  for i = 1, HS.n do
    local q = SL[i]
    local xg = (i - 1) * HS.sw -- game units from the bar's left
    local xp = xg / S
    local h = hf(xp)
    if h < 0 then
      if q.vis then Hide(q.bg); Hide(q.tp); Hide(q.bt); q.vis = false end
    else
      local off = 0
      if yo then off = math.floor(-yo(xp) * S * V / k * 4 + 0.5) / 4 end -- (page px down = the game's down; the flip turns it up)
      if q.off ~= off then
        q.off = off
        local x0 = xg / k
        local lo, hi = math.min(0, off) - 2 * S / k, math.max(0, off) + 2 * S / k
        q.bg:ClearAllPoints(); q.bg:SetPoint("BOTTOMLEFT", sb, "BOTTOMLEFT", x0, lo); q.bg:SetSize(swU, barH + hi - lo)
        q.tp:ClearAllPoints(); q.tp:SetPoint("BOTTOMLEFT", sb, "BOTTOMLEFT", x0, off + barH / 2); q.tp:SetSize(swU, barH / 2)
        q.bt:ClearAllPoints(); q.bt:SetPoint("BOTTOMLEFT", sb, "BOTTOMLEFT", x0, off); q.bt:SetSize(swU, barH / 2)
      end
      local hq = math.floor(clamp(h) * 64 + 0.5)
      if q.hq ~= hq or q.aq ~= aq then
        q.hq, q.aq = hq, aq
        local a = aq / 64
        q.bg:SetAlpha(a)
        local r, gg, bb = heatCol(hq / 64, true)
        q.tp:SetVertexColor(r, gg, bb, a)
        r, gg, bb = heatCol(hq / 64 * 0.92, false)
        q.bt:SetVertexColor(r, gg, bb, a)
      end
      if not q.vis then Show(q.bg); Show(q.tp); Show(q.bt); q.vis = true end
    end
  end
  for i = HS.n + 1, #SL do local q = SL[i]; if q.vis then Hide(q.bg); Hide(q.tp); Hide(q.bt); q.vis = false end end
  for i = 1, 19 do
    local t = NT[i]
    local xp = b.w * i / 20
    local h = hf(xp)
    if h < 0 then Hide(t)
    else
      local off = yo and -yo(xp) * S * V / k or 0
      t:ClearAllPoints(); t:SetPoint("BOTTOMLEFT", sb, "BOTTOMLEFT", (xp - 0.5) * S / k, off); t:SetSize(S / k, barH)
      t:SetAlpha(A * (1 - 0.75 * clamp(h * 1.3))); Show(t)
    end
  end
  -- the glow band and the white-hot core (every 3 px), on top, additive
  local w, hh = 2 * HS.sw * 1.07, g.H * 1.4
  local ng = math.ceil(HS.n / 2)
  for j = 1, ng do
    local c = GL[j]
    local xg = (j - 1) * 2 * HS.sw
    local xp = xg / S
    local h0 = hf(xp)
    local h = h0 < 0 and 0 or clamp((h0 - 0.45) / 0.55)
    if h <= 0 then
      if c.vis then Hide(c.a1); Hide(c.a2); Hide(c.c); c.vis = false end
    else
      local cy = g.cy
      if yo then cy = cy + math.floor(-yo(xp) * S * V * 4 + 0.5) / 4 end
      local x = g.L + xg
      if c.x ~= x or c.cy ~= cy then
        c.x, c.cy = x, cy
        c.a1:ClearAllPoints(); c.a1:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x, cy); c.a1:SetSize(w, hh)
        c.a2:ClearAllPoints(); c.a2:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x, cy - hh); c.a2:SetSize(w, hh)
        c.c:ClearAllPoints(); c.c:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x, cy - g.H * 0.22); c.c:SetSize(w, g.H * 0.45)
      end
      local ga = math.floor(A * h * 64 + 0.5)
      if c.aq ~= ga then c.aq = ga; c.a1:SetAlpha(ga / 64); c.a2:SetAlpha(ga / 64); c.c:SetAlpha(ga / 64) end
      if not c.vis then Show(c.a1); Show(c.a2); Show(c.c); c.vis = true end
    end
  end
  for j = ng + 1, #GL do local c = GL[j]; if c.vis then Hide(c.a1); Hide(c.a2); Hide(c.c); c.vis = false end end
end
-- a scene done with the strip hides it, unless a newer scene has it
local function dropStrip(lv) if HS.shown and HS.owner == lv then L.HideStrip() end end
-- two values to loop over (one reused table: no garbage per frame; not nested)
local PAIR = { 0, 0 }
local function P2(a, c) PAIR[1], PAIR[2] = a, c; return PAIR end


---------------------------------------------------------------------------
-- The moment's particles, in px: chips (gravity 900, landing just above the bar with a small flash), motes (drag,
-- gravity, life) and landing flashes
---------------------------------------------------------------------------
local function chip(lv, x, y, v0, v1, o)
  local c = { x = x, y = y, vx = rnd(-40, 40), vy = -rnd(v0, v1) * BIG, s = rnd(3, 3.8), rgb = math.random() < 0.3 and ORG or LGd }
  if o then for k, v in pairs(o) do c[k] = v end end
  lv.ch[#lv.ch + 1] = c
end
local function fan(lv, n, x, y, spread, v0, v1, o)
  for _ = 1, n do
    local a, sp = -math.pi / 2 + rnd(-spread, spread), rnd(v0, v1) * BIG
    local c = { vx = math.cos(a) * sp, vy = math.sin(a) * sp, s = rnd(2.8, 4.2) }
    if o then for k, v in pairs(o) do c[k] = v end end
    chip(lv, x + rnd(-4, 4), y, 0, 0, c)
  end
end
local function spray(lv, n, x, y, a0, a1, v0, v1, o)
  for i = 1, n do
    local a, sp = rnd(a0, a1), rnd(v0, v1) * BIG
    local m = { x = x, y = y, vx = math.cos(a) * sp, vy = math.sin(a) * sp, g = 0, drag = 0, age = 0, life = 1.4,
      s = rnd(o.s0 or 3, o.s1 or 4.4), rgb = o.cols and o.cols[(i - 1) % #o.cols + 1] or LGd }
    if o.m then for k, v in pairs(o.m) do m[k] = v end end
    lv.p[#lv.p + 1] = m
  end
end
local function chips(lv, dt)
  local fy = -3 * BIG
  for i = #lv.ch, 1, -1 do
    local c = lv.ch[i]
    if not (c.at and lv.t - PAY < c.at) then
      c.vy = c.vy + 900 * dt; c.x = c.x + c.vx * dt; c.y = c.y + c.vy * dt
      if c.vy > 0 and c.y >= fy then
        table.remove(lv.ch, i)
        lv.fl[#lv.fl + 1] = { x = c.x, y = fy, t = 0, r = 6 * BIG, rgb = LGd }
      else
        lst(c.x - c.vx * 0.03, c.y - c.vy * 0.03, c.x, c.y, c.s * 0.9, 0.8, c.rgb)
        lsp(c.x, c.y, c.s, 1, c.rgb)
      end
    end
  end
end
local function motes(lv, dt)
  for i = #lv.p, 1, -1 do
    local m = lv.p[i]
    m.age = m.age + dt
    local d = math.exp(-m.drag * dt)
    m.vx, m.vy = m.vx * d, m.vy * d + m.g * dt
    m.x, m.y = m.x + m.vx * dt, m.y + m.vy * dt
    if m.age >= m.life then table.remove(lv.p, i)
    else
      local a = math.min(1, (m.life - m.age) / 0.25)
      local v = math.sqrt(m.vx * m.vx + m.vy * m.vy)
      if v > 160 then lst(m.x - m.vx * 0.03, m.y - m.vy * 0.03, m.x, m.y, m.s * 0.9, math.min(0.8, v / 900) * a, m.rgb) end
      lsp(m.x, m.y, m.s, a, m.rgb)
    end
  end
  for i = #lv.fl, 1, -1 do
    local f = lv.fl[i]
    f.t = f.t + dt
    local u = f.t / 0.22
    if u >= 1 then table.remove(lv.fl, i)
    else lg(f.x, f.y, f.r * (0.6 + 0.6 * u), f.rgb, 0.8 * (1 - u)); lg(f.x, f.y, f.r * 0.35, LW, 1 - u) end
  end
end

-- the seven rumbles: how many have come, the kick of the latest ones, and whether one came this frame
local function beat(lv, t)
  local k, kick = 0, 0
  for _, x in ipairs(FRB) do if t >= x then k = k + 1; kick = kick + math.exp(-(t - x) * 12) end end
  local nb = k > (lv.k or 0)
  if nb then lv.k = k end
  return k, kick, nb
end
-- a per-frame chance on the page (60 fps) as a chance for this frame
local function chance(p, dt) return math.random() < math.min(1, p * dt * 60) end

-- the finale lets the bar go: empty at the payoff, the new level easing in rd seconds later
local function reset(lv, rd) lv.ctl.empty = true; lv.rel = lv.t + rd end

---------------------------------------------------------------------------
-- Forge strikes -> Final blow
---------------------------------------------------------------------------
local FB = {}
function FB.build(lv, dt)
  local t, O, cy = lv.t, lv.o, 6
  local hot, half = clamp((t - BU) / HO), b.w / 2
  local k, _, nb = beat(lv, t)
  local s = t - FRB[math.max(1, k)]
  if nb then
    X.Freeze(0.04)
    for _ = 1, 8 + 2 * k do chip(lv, O + rnd(-6, 6), -2, 160, 300 + 20 * k, { vx = rnd(-120, 120) }) end
  end
  lv.R = lv.R + ((k / 7) * half * 1.6 - lv.R) * math.min(1, dt * 10)
  local R = math.max(1, lv.R)
  local bow = k > 0 and 4 * BIG * math.exp(-s * 9) * math.cos(s * 38) or 0
  local hk = clamp(R / 8)
  heatBar(lv, function(x) return clamp((1 - math.abs(x - O) / R) * 1.6 + hot * 0.25) * hk end,
    math.abs(bow) > 0.05 and function(x) return bow * math.sin(math.pi * x / b.w) end or nil)
  if k > 0 and s < 0.2 then
    local v = s / 0.2
    lg(O, cy, (24 + 30 * k / 7) * BIG, LW, 1 - v)
    lst(O, cy, O, cy - (40 + 50 * k / 7) * BIG * (0.4 + 0.6 * eOut(v)), (8 + 6 * k / 7) * BIG * (1 - v) + 1, 1 - v, LGd)
  end
  lg(O, cy, 20 + R * 0.6, LGd, 0.15 + 0.25 * k / 7 + 0.2 * hot)
end
function FB.pay(lv, dt)
  local t, O, cy = lv.t, lv.o, 6
  if not lv.boom then lv.boom = true; reset(lv, 1.1); X.Freeze(0.14); fan(lv, 80, O, -2, 1.05, 420, 1050) end
  local s = t - PAY
  local A = 1 - clamp((s - 0.15) / 0.6)
  if A > 0 then
    local bow = 9 * BIG * math.exp(-s * 8)
    heatBar(lv, ONE, math.abs(bow) > 0.05 and function(x) return bow * math.sin(math.pi * x / b.w) end or nil, A)
  else dropStrip(lv) end
  if s < 0.25 then
    local v = s / 0.25
    lg(O, cy, (60 + 160 * v) * BIG, LW, 1 - v)
    lst(O, cy, O, cy - (120 + 140 * v) * BIG, (16 * (1 - v) + 1) * BIG, 1 - v, LGd)
  end
  local sw = clamp(s / 0.3)
  if sw < 1 then
    local d = O * eOut(sw)
    for _, ex in ipairs(P2(O - d, O + d)) do lg(ex, cy, 34 * BIG, LW, 0.9); lst(ex, cy + 10 * BIG, ex, cy - 44 * BIG, 7 * BIG, 0.9, LGd) end
  elseif not lv.ends then
    lv.ends = true
    for _, ex in ipairs({ 4, b.w - 4 }) do
      lv.fl[#lv.fl + 1] = { x = ex, y = cy, t = 0, r = 60 * BIG, rgb = LW }
      fan(lv, 18, ex, -2, 0.9, 250, 600)
    end
  end
  return t > PAY + 2.4 and #lv.ch == 0
end

---------------------------------------------------------------------------
-- Lit fuse -> Detonation
---------------------------------------------------------------------------
local FD = {}
function FD.build(lv, dt)
  local t, O, cy, E = lv.t, lv.o, 6, b.w
  local hot, half = clamp((t - BU) / HO), math.max(O, E - O)
  local _, kick, nb = beat(lv, t)
  local p = half * clamp(t / BU) ^ 1.5
  local x0, x1 = math.max(0, O - p), math.min(E, O + p)
  heatBar(lv, function(x)
    if x >= x0 and x <= x1 then return clamp(0.75 + 0.25 * math.max(hot, 1 - math.min(x - x0, x1 - x) / 40)) end
    return 0
  end)
  for _, ex in ipairs(P2(x0, x1)) do
    if nb then for _ = 1, 7 do chip(lv, ex, -1, 160, 300, { vx = rnd(-90, 90) }) end end
    if kick > 0.2 then lst(ex, cy, ex, cy - 24 * BIG * kick, 6 * BIG * kick, kick, LGd) end
    lg(ex, cy, (16 + 16 * kick + 10 * hot) * BIG, LGd, 0.8)
    lg(ex, cy, (7 + 4 * hot) * BIG, LW, 1)
    if chance(0.7, dt) then chip(lv, ex, cy, 80, 200, { vx = (ex < O and -1 or 1) * rnd(-40, 120), s = rnd(2.4, 3.2) }) end
  end
end
function FD.pay(lv, dt)
  local t, O, cy, E = lv.t, lv.o, 6, b.w
  local half = O
  if not lv.boom then
    lv.boom = true; reset(lv, 1.3); X.Freeze(0.1)
    for _, ex in ipairs({ 4, E - 4 }) do fan(lv, 14, ex, -2, 0.9, 220, 520) end
  end
  local s = t - PAY
  local A = 1 - clamp((s - 0.3) / 0.25)
  if A > 0 then heatBar(lv, ONE, nil, A) else dropStrip(lv) end
  if s < 0.12 then
    barFlash(1, 250 / 255, 235 / 255, 0.9 * (1 - s / 0.12))
    for _, ex in ipairs(P2(0, E)) do lg(ex, cy, 95 * BIG, LW, 1 - s / 0.12) end
  end
  local v = clamp(s / 0.3)
  if v < 1 then
    local d = half * eIn(v)
    for _, ex in ipairs(P2(d, E - d)) do lg(ex, cy, (20 + 20 * v) * BIG, LW, 0.9); lst(ex, cy - 14 * BIG, ex, cy + 14 * BIG, 6 * BIG, 0.9, LGd) end
  elseif not lv.met then
    lv.met = true; X.Freeze(0.14)
    for _ = 1, 110 do
      local x = rnd(0, E)
      local a = -math.pi / 2 + rnd(-0.6, 0.6)
      local sp = rnd(300, 800) * BIG * (1 - 0.5 * math.abs(x - O) / half)
      chip(lv, x, -2, 0, 0, { vx = math.cos(a) * sp, vy = math.sin(a) * sp, s = rnd(3, 4.4), rgb = math.random() < 0.3 and ORG or LGd })
    end
  end
  if lv.met then
    local s2 = s - 0.3
    if s2 < 0.3 then local w = 1 - s2 / 0.3; lg(O, cy, (80 + 240 * (1 - w)) * BIG, LW, w) end
    local r = clamp(s2 / 0.6)
    if r < 1 then lring(O, cy, 20 + (b.w + 24) * 0.6 * eOut(r), 6 * BIG * (1 - r) + 0.5, 1 - r, LGd) end
  end
  return t > PAY + 2.6 and #lv.ch == 0
end

---------------------------------------------------------------------------
-- Boiling over -> Bubbles rise
---------------------------------------------------------------------------
-- The 13 bubbles, fixed so the sound (rendered with the same table) pops with them: x across the bar (+ a nudge), size
-- (px / BIG), speed (px/s / BIG), drift, how high they float (a share of a 600 px screen on the page), a delay
local BUB = {
  { -0.004, 9.1, 190, 5, 0.41, 0.02 }, { 0.006, 7.6, 214, -8, 0.33, 0.04 }, { -0.002, 11.2, 166, 3, 0.50, 0.01 },
  { 0.005, 8.4, 225, -4, 0.30, 0.03 }, { -0.006, 10.3, 178, 10, 0.46, 0.00 }, { 0.003, 7.2, 201, -11, 0.37, 0.05 },
  { 0.000, 12.0, 158, 2, 0.54, 0.02 }, { -0.005, 8.9, 187, -6, 0.29, 0.04 }, { 0.004, 10.8, 220, 7, 0.44, 0.01 },
  { -0.003, 7.9, 172, -2, 0.35, 0.03 }, { 0.006, 11.5, 196, 9, 0.52, 0.00 }, { -0.001, 9.6, 208, -9, 0.31, 0.05 },
  { 0.002, 8.1, 181, 4, 0.48, 0.02 },
}
L.BUB = BUB
local function makeBubbles(lv)
  -- on the page a bubble rises at vy until it reaches py (a share of the screen); here the time is kept (the sound
  -- pops on it) and the height is the same share of the game's screen
  local Hpx = UIParent:GetHeight() / S
  lv.bq = {}
  for i, q in ipairs(BUB) do
    local xf = (i - 0.5) / 13 + q[1]
    local r, v = q[2] * BIG, q[3] * BIG
    local tt = (q[5] * 600 - r * 0.6) / v -- (the page's travel time)
    local rise = q[5] * Hpx - r * 0.6
    lv.bq[i] = { x = xf * b.w, r = r, vy = -rise / tt, dx = q[4], py = -q[5] * Hpx, d = math.abs(xf - 0.5) * 2 * 0.35 + q[6] }
  end
end
local BR = {}
function BR.build(lv, dt)
  local t, O = lv.t, lv.o
  local hot, u = clamp((t - BU) / HO), clamp(t / BU)
  local k, kick = beat(lv, t)
  local heat = clamp(k / 7 * 0.9 + 0.1 * kick + hot * 0.3)
  local spread = (b.w / 2) * math.min(1, 0.25 + k / 7)
  heatBar(lv, function(x) return heat * clamp(1.4 - math.abs(x - O) / spread) end)
  local rate = (8 + 70 * u + 40 * hot) * dt
  for i = 0, 5 do
    if not (i < rate - 1 or math.random() < rate - i) then break end
    local x = O + rnd(-1, 1) * spread * 0.95
    if x >= 3 and x <= b.w - 3 then lv.bub[#lv.bub + 1] = { x = x, y = 11, r = rnd(2.6, 3.4 + 1.4 * u) * BIG, vy = -rnd(25, 45) * BIG } end
  end
  local cr, cg, cb = 1, (246 + 9 * hot) / 255, (225 + 30 * hot) / 255
  D.mode = "ADD"
  for i = #lv.bub, 1, -1 do
    local q = lv.bub[i]
    q.y = q.y + q.vy * dt
    if q.y - q.r <= 0 then
      table.remove(lv.bub, i)
      lv.fl[#lv.fl + 1] = { x = q.x, y = 0, t = 0, r = q.r * 2.4, rgb = LGd }
      lv.sp[#lv.sp + 1] = { x = q.x, t0 = t, h = (6 + 16 * u + 8 * hot) * BIG * rnd(0.6, 1) }
      if math.random() < 0.5 then chip(lv, q.x, -1, 60, 120 + 60 * u, { vx = rnd(-30, 30), s = rnd(2.4, 3) }) end
    else
      D.Tex("top", "Circle", PX(q.x), PY(q.y), q.r * 2 * S, q.r * 2 * S, cr, cg, cb, 1, 2)
    end
  end
  for i = #lv.sp, 1, -1 do
    local sp = lv.sp[i]
    local v = (t - sp.t0) / 0.22
    if v > 1 then table.remove(lv.sp, i)
    elseif v >= 0 then lst(sp.x, 0, sp.x, -sp.h * eOut(v), 2.6 * BIG * (1 - v) + 0.5, 1 - v, LGd) end
  end
end
function BR.pay(lv, dt)
  local t = lv.t
  if not lv.boom then lv.boom = true; reset(lv, 1.4); X.Freeze(0.12) end
  local s = t - PAY
  local A = 1 - clamp((s - 0.1) / 0.7)
  if A > 0 then heatBar(lv, ONE, nil, A) else dropStrip(lv) end
  if s < 0.14 then barFlash(1, 250 / 255, 235 / 255, 0.85 * (1 - s / 0.14)) end
  local all = true
  for _, q in ipairs(lv.bq) do
    if not q.gone then
      all = false
      local ss = s - q.d
      if ss >= 0 then
        local y, x = -q.r * 0.6 + q.vy * ss, q.x + q.dx * ss
        if y <= q.py then
          q.gone = true
          lv.fl[#lv.fl + 1] = { x = x, y = y, t = 0, r = q.r * 2.4, rgb = LGd }
          spray(lv, 10, x, y, 0, 7, 120, 260, { cols = { LGd, LW }, s0 = 2.8, s1 = 3.6, m = { drag = 3, life = 0.55 } })
          lv.rg[#lv.rg + 1] = { x = x, y = y, t0 = t, R = q.r * 2.6 }
        else
          if not q.out then
            q.out = true
            lv.fl[#lv.fl + 1] = { x = q.x, y = 0, t = 0, r = q.r * 2.2, rgb = LW }
            fan(lv, 5, q.x, -2, 0.9, 140, 300)
          end
          local wob = math.sin(t * 9 + q.x) * 0.07
          lg(x, y, q.r * 2.2, LGd, 0.45)
          D.mode = "ADD"
          D.Tex("top", "Circle", PX(x), PY(y), q.r * (1 + wob) * 2 * S, q.r * (1 - wob) * 2 * S, 1, 240 / 255, 205 / 255, 0.18, 2)
          D.Tex("top", "XPBubble", PX(x), PY(y), q.r * (1 + wob) * 2 * S, q.r * (1 - wob) * 2 * S, 1, 248 / 255, 230 / 255, 0.95, 3)
          lsp(x - q.r * 0.4, y - q.r * 0.4, 2.2 * BIG, 0.9, LW)
        end
      end
    end
  end
  for i = #lv.rg, 1, -1 do
    local r = lv.rg[i]
    local v = (t - r.t0) / 0.35
    if v > 1 then table.remove(lv.rg, i)
    elseif v >= 0 then lring(r.x, r.y, r.R * (0.4 + eOut(v)), 3 * BIG * (1 - v) + 0.5, 1 - v, LGd) end
  end
  return t > PAY + 2.6 and all and #lv.ch == 0
end

local KINDS = { FB = FB, FD = FD, BR = BR }
local SOUND = { FB = "XLFB", FD = "XLFD", BR = "XLBR" }

---------------------------------------------------------------------------
-- The scene
---------------------------------------------------------------------------
local function Update(lv, edt, dt)
  local gg = X.Geo()
  if not gg then return true end
  g, S = gg, gg.S
  K.Frame(gg)
  b.w = gg.W / S
  if not lv.o then
    lv.o = b.w / 2
    if lv.kind == "BR" then makeBubbles(lv) end
    if lv.sound then lv.snd = K.Play(SOUND[lv.kind]) end
  end
  lv.t = lv.t + dt -- (real time: the sound runs in step)
  local kind = KINDS[lv.kind]
  D.mode = "ADD"
  local done = false
  if lv.t < PAY then kind.build(lv, dt)
  else done = kind.pay(lv, dt) end
  D.mode = "ADD"
  chips(lv, dt)
  motes(lv, dt)
  D.mode = "BLEND"
  if lv.rel and lv.t >= lv.rel and not lv.ctl.release then lv.ctl.release = true end
  if lv.ctl.release and not lv.boom then -- (the bar let go early: a test cut short, the bar gone)
    dropStrip(lv); return true
  end
  return done and lv.ctl.release and #lv.p == 0 and #lv.fl == 0
end
local function OnEnd(lv)
  dropStrip(lv)
  if lv.snd and not (lv.boom and lv.t > PAY + 1.5) then StopSound(lv.snd, 200) end -- (cut short: the sound goes too)
  lv.ctl.release, lv.ctl.empty = true, false
end

-- which finale plays next: the setting's pick, or in turns (each level-up the next, kept between sessions)
local force
local function Next()
  if force then local f = force; force = nil; return f end
  local pick = ns.settings.xpFinale or "turns"
  if pick == "off" then return nil end
  if KINDS[pick] then return pick end
  local i = (ns.settings.xpFinaleTurn or 0) % 3 + 1
  if not X.InSim() then ns.settings.xpFinaleTurn = i end -- (a test plays the next one without using up its turn)
  return TURN[i]
end

-- the bar module asks at the level's end; nil = the plain rollover
X.onLevelEnd = function()
  if ns.settings.noXP then return nil end
  local kind = Next()
  if not kind then return nil end
  local ctl = { empty = false, release = false }
  local lv = { t = 0, kind = kind, ctl = ctl, ch = {}, p = {}, fl = {}, bub = {}, sp = {}, rg = {}, R = 0, sound = true,
    update = Update, onEnd = OnEnd }
  X.Run(lv)
  if ns.XPRest then ns.XPRest.LevelEnd(lv) end -- (rested: the marker is knocked loose and lands on the fresh bar)
  return ctl
end

-- tests (the XP bar page): a kill that levels you, with this finale
ns.AddAction("xplevel", function(arg)
  force = KINDS[arg] and arg or nil
  local my = arg
  C_Timer.After(5, function() if force == my then force = nil end end) -- (a test that never reached the end)
  ns.RunAction("xpkill", "level")
end)

ns.OnInit(function()
  if ns.settings.xpFinale == nil then ns.settings.xpFinale = "turns" end
  -- the heat strip is made a little after entering the world (40 textures a frame), not at the level-up
  local prev = ns.PLAYER_ENTERING_WORLD
  ns.PLAYER_ENTERING_WORLD = function(self, ...)
    if prev then prev(self, ...) end
    C_Timer.After(3, L.Warm)
  end
  ns:RegisterEvents("PLAYER_ENTERING_WORLD")
end)
