-- Dopamine Loot: the crafting Ring (docs/mockups/craft-compare.html, Final, Polish "3 for all"). While a
-- craft casts, our ring takes the game's cast bar's place (the bar is only made transparent, never hidden
-- or moved): a dark disk with the recipe's icon, a track filling in the profession's color with a white
-- head, the time left under it; a Create All adds an outer gold ring and "2 / 5". When the item is made
-- the ring closes with a white flash and a ring burst. Each profession is a kind drawn on the ring
-- (the beats "on the arc"); the first one built is Alchemy's "Boil over + bubbles, 3 beats".
-- Kinds: KIND[name] = { Start(st), Beats = { {at, fn(st, x, y)} } (at: a fraction of the cast),
-- Draw(st, now), Payoff(st, quiet) }. The rings are smooth textures (whole) and cooldown swipes (parts); the small
-- shapes are pooled textures, redrawn each frame.
local _, ns = ...

local MEDIA = "Interface\\AddOns\\DopamineLoot\\Media\\"
local WHITE = "Interface\\Buttons\\WHITE8X8"
local CIRCLE, GLOW = MEDIA .. "Circle.tga", MEDIA .. "Glow.tga"
local BORDER = "Interface\\COMMON\\WhiteIconFrame"
local RAD = 26          -- the ring's radius (the mockup's px at UI scale 1)
local HOLD = 0.9        -- the made ring stays this long after the batch's last item
local TAU = math.pi * 2
local GOLD = { 1, 0.83, 0.42 } -- (the style guide's accent #ffd36a)

local host, top, disk, icon, iconBorder, timeText, batchText
local texs, nTex = {}, 0
local st -- the ring now: { kind, t0, T, item, n, done, madeAt, ending, loud, label, x, y, ... }

local function clamp(v) return v < 0 and 0 or (v > 1 and 1 or v) end
local function R(a, b) return a + math.random() * (b - a) end
local function Lift(c, k) return math.min(1, c[1] + k), math.min(1, c[2] + k), math.min(1, c[3] + k) end
local function FxApi() return ns.CraftFx end

-- A point on the ring: f from the top, clockwise; rr its radius. Returns the offset from the center (y up)
-- and the mockup's canvas angle (for rotations)
local function At(f, rr)
  local a = -math.pi / 2 + TAU * f
  return math.cos(a) * rr, -math.sin(a) * rr, a
end

---------------------------------------------------------------------------
-- Pooled drawing, relative to the ring's center (host)
local function Tex(file, x, y, w, h, rot, r, g, b, a, sub, add, l, rr, tt, bb) -- (l..bb: a part of the texture)
  if a <= 0.004 then return end
  nTex = nTex + 1
  local t = texs[nTex]
  if not t then t = top:CreateTexture(nil, "ARTWORK"); texs[nTex] = t end
  t:SetTexture(file)
  if l then t:SetTexCoord(l, rr, tt, bb) else t:SetTexCoord(0, 1, 0, 1) end
  t:SetDrawLayer("ARTWORK", sub or 0)
  t:ClearAllPoints()
  t:SetPoint("CENTER", host, "CENTER", x, y)
  t:SetSize(math.max(0.1, w), math.max(0.1, h))
  t:SetRotation(rot or 0)
  t:SetVertexColor(r, g, b)
  t:SetAlpha(math.min(1, a))
  t:SetBlendMode(add and "ADD" or "BLEND")
  t:Show()
end
local function Begin() nTex = 0 end

-- The rings themselves are smooth textures (tools/gen_textures.lua, CR*: one per radius and width, all shown SIZE px):
-- a whole ring is the texture. A part of one, from the top clockwise, is two left-half rings (CR*H), each turned
-- inside a clip frame covering one half of the ring: up to half way, the right clip shows the half turned in by f;
-- past it, the right half is full and the left clip shows the second half turning in. (The game's cooldown swipe
-- would do this, but it drew nothing on Forever, 2026-12-02.) Each element has its own frame level (lvl), so they
-- stack as the mockup draws them.
local SIZE = 2 * (RAD + 15)
local EL, ELS = {}, {}
local Element = {}
Element.__index = Element
local function HalfClip(h, file, add, side)
  local clip = CreateFrame("Frame", nil, h)
  clip:SetSize(SIZE / 2, SIZE)
  clip:SetPoint(side == "right" and "LEFT" or "RIGHT", h, "CENTER")
  clip:SetClipsChildren(true)
  local inner = CreateFrame("Frame", nil, clip) -- (a frame clips its child frames, not its own textures)
  inner:SetSize(SIZE, SIZE)
  inner:SetPoint("CENTER", h, "CENTER")
  local t = inner:CreateTexture(nil, "ARTWORK")
  t:SetAllPoints()
  t:SetTexture(MEDIA .. file .. ".tga")
  t:SetBlendMode(add and "ADD" or "BLEND")
  clip:Hide()
  return { clip = clip, t = t, on = false }
end
local function NewElement(key, file, lvl, add, half)
  local h = CreateFrame("Frame", nil, host)
  h:SetSize(SIZE, SIZE)
  h:SetPoint("CENTER")
  h:SetFrameLevel(host:GetFrameLevel() + lvl * 3) -- (3 apart: its clip and the clip's child sit above it)
  local e = setmetatable({ h = h, used = false, shown = false }, Element)
  e.t = h:CreateTexture(nil, "ARTWORK")
  e.t:SetAllPoints()
  e.t:SetTexture(MEDIA .. file .. ".tga")
  e.t:SetBlendMode(add and "ADD" or "BLEND")
  e.t:Hide()
  if half then e.R, e.L = HalfClip(h, file .. "H", add, "right"), HalfClip(h, file .. "H", add, "left") end
  EL[key] = e
  ELS[#ELS + 1] = e
end
local function ShowHalf(hc, on, rot, r, g, b, a)
  if not on then
    if hc.on then hc.clip:Hide(); hc.on = false end
    return
  end
  hc.t:SetRotation(rot)
  hc.t:SetVertexColor(r, g, b)
  hc.t:SetAlpha(a)
  if not hc.on then hc.clip:Show(); hc.on = true end
end
-- Shows the ring from the top to f (0..1) in this color (a whole-only element shows it whole)
function Element:Part(f, r, g, b, a)
  if f <= 0.001 or a <= 0.004 then return end
  a = math.min(1, a)
  self.used = true
  local whole = f >= 0.999 or not self.R
  if whole then
    self.t:SetVertexColor(r, g, b)
    self.t:SetAlpha(a)
    if not self.shown then self.t:Show(); self.shown = true end
    if self.R then ShowHalf(self.R, false); ShowHalf(self.L, false) end
    return
  end
  if self.shown then self.t:Hide(); self.shown = false end
  -- (SetRotation turns counter-clockwise; the ring fills clockwise)
  if f <= 0.5 then
    ShowHalf(self.R, true, -TAU * f, r, g, b, a)
    ShowHalf(self.L, false)
  else
    ShowHalf(self.R, true, -math.pi, r, g, b, a)
    ShowHalf(self.L, true, -math.pi - TAU * (f - 0.5), r, g, b, a)
  end
end
local function Finish()
  for i = nTex + 1, #texs do texs[i]:Hide() end
  for _, e in ipairs(ELS) do
    if not e.used then
      if e.shown then e.t:Hide(); e.shown = false end
      if e.R then ShowHalf(e.R, false); ShowHalf(e.L, false) end
    end
    e.used = false
  end
end

---------------------------------------------------------------------------
-- The game's cast bar: made transparent while our ring shows (alpha only: hiding, moving or re-parenting a
-- Blizzard frame taints it). The game resets its alpha at each cast start, so the hook runs after it.
---------------------------------------------------------------------------
local hideBar = false
local hooked = {}
local Stop -- (below)
local function Bar() return _G.PlayerCastingBarFrame or _G.CastingBarFrame end
-- the bar inside the Professions window: the game moves the cast there while the player's bar is attached to
-- the player frame (the default look)
local function Overlay()
  local o, w = _G.OverlayPlayerCastingBarFrame, _G.ProfessionsFrame
  return o and w and w:IsShown() and o or nil
end
local function EditMode() local m = _G.EditModeManagerFrame; return m and m.IsEditModeActive and m:IsEditModeActive() end
local function KeepHidden(self, event)
  if not hideBar then return end
  -- another cast starting while the made ring still holds: the ring gives way at once and the game's bar shows it
  -- (our own next craft starts its ring again right after)
  if (event == "UNIT_SPELLCAST_START" or event == "UNIT_SPELLCAST_CHANNEL_START") and st and st.madeAt then Stop() return end
  if not EditMode() then self:SetAlpha(0) end
end
local function Hook(bar)
  if not bar or hooked[bar] then return end
  hooked[bar] = true
  bar:HookScript("OnEvent", KeepHidden)
  bar:HookScript("OnShow", KeepHidden)
end
local function HideBar(on)
  hideBar = on
  for _, bar in ipairs({ Bar(), _G.OverlayPlayerCastingBarFrame }) do
    Hook(bar)
    -- given back only while it shows a cast: the game fades a finished bar out only when it is visible (alpha
    -- above 0), so a bar we kept at 0 stays at 0 until the game resets it at the next cast's start
    if on then KeepHidden(bar) elseif bar.casting or bar.channeling then bar:SetAlpha(1) end
  end
end

-- Where the ring goes: the middle of the game's cast bar (the window's own bar when the game uses it; also when
-- moved in Edit Mode; read only)
local function Spot()
  local main = Bar()
  local attached = main and main.IsAttachedToPlayerFrame and main:IsAttachedToPlayerFrame()
  local bar = (attached and Overlay()) or main
  if bar and bar.GetCenter then
    local ok, x, y = pcall(bar.GetCenter, bar)
    if ok and type(x) == "number" and type(y) == "number" and not ns.Secret(x) and not ns.Secret(y) then
      local k = bar:GetEffectiveScale() / UIParent:GetEffectiveScale()
      return x * k, y * k
    end
  end
  return UIParent:GetWidth() / 2, UIParent:GetHeight() * 0.2
end

---------------------------------------------------------------------------
-- Alchemy: "Boil over + bubbles, 3 beats" (FINAL.Alchemy A in phase 2b = the first pass's E on D on the
-- locked mix: a glass tube filling with a purple potion, vapor wisps curling up, bubbles boiling harder each
-- beat; near the end the foam rises over the head and spills; made: magenta, a flash, the ring's glow and
-- the cork popping off the top; the foam settles)
---------------------------------------------------------------------------
local KIND = {}
local PURPLE, MAGENTA = { 0.62, 0.36, 0.92 }, { 1, 0.38, 0.82 }
local AL3 = { 0.2, 0.42, 0.64 }

local function AlchCol(s) return s.madeAt and MAGENTA or PURPLE end
local function AlchFade(s, now) return s.madeAt and clamp(1 - (now - s.madeAt - 0.5) / 0.5) or 1 end
local function Spawn(chance, dt) -- (the mockup rolls once a frame at 60 fps: the same rate at any frame rate)
  local n = chance * 60 * dt
  local k = math.floor(n)
  if math.random() < n - k then k = k + 1 end
  return k
end

KIND.Alchemy = {
  Start = function(s)
    s.level, s.pulses, s.glowAt, s.settleAt = 0, {}, nil, nil
    if s.loud then ns:PlayGatherFx("AlchClink" .. s.loud) end
  end,
  Beats = {},
  Draw = function(s, now, dt, f, t)
    local F = FxApi()
    local fd, col, lvl = AlchFade(s, now), AlchCol(s), s.level
    local made = s.madeAt ~= nil
    local cx, cy = s.x, s.y
    -- the glass tube (11 px, faint) and its two edges
    EL.tube:Part(1, 0.86, 0.92, 1, 0.18 * fd)
    EL.edges:Part(1, 1, 1, 1, 0.35 * fd)
    if fd > 0 then
      -- the liquid (8 px) glowing more on each beat, its highlight
      local pulse = 0
      for _, at in ipairs(s.pulses) do pulse = math.max(pulse, clamp(1 - (now - at) / 0.35)) end
      EL.liqGlow:Part(f, col[1], col[2], col[3], (0.3 + 0.35 * pulse) * fd)
      EL.liquid:Part(f, col[1], col[2], col[3], 0.9 * fd)
      EL.high:Part(f, 1, 1, 1, 0.5 * fd)
      if not made then -- the liquid's end sloshes
        local hx, hy, ha = At(f, RAD)
        local wob = math.sin(now * 14) * 1.5 + pulse * 3
        local r, g, b = Lift(col, 0.25)
        Tex(CIRCLE, hx, hy, 2 * (4.5 + wob * 0.4), 2 * (4.5 - wob * 0.2), -ha, r, g, b, fd, 2)
      end
      for k = 0, 6 do -- bubbles drifting along inside
        local sf = ((k * 0.143 + now * 0.12) % 1) * f
        local x, y = At(sf, RAD + math.sin(k * 2.1 + now * 3) * 2)
        local d = 2 * (1 + (k % 3) * 0.4)
        Tex(CIRCLE, x, y, d, d, 0, 1, 1, 1, 0.75 * fd, 3)
      end
      if not made then -- the boil: more and livelier bubbles each beat
        for k = 0, 2 + lvl * 4 do
          local sf = ((k * 0.618 + now * (0.2 + lvl * 0.08)) % 1) * f
          local x, y = At(sf, RAD + math.sin(k * 3.3 + now * (6 + lvl * 3)) * (1.5 + lvl * 0.6))
          local d = 2 * (0.8 + (k % 4) * 0.35 + lvl * 0.15)
          Tex(CIRCLE, x, y, d, d, 0, 1, 0.94, 1, 0.8 * fd, 3)
        end
      end
      -- the foam rising over the head near the end, settling back when it's made
      local rise = clamp((t / s.T - 0.82) / 0.14)
      local settle = (made and s.settleAt) and clamp((now - s.settleAt) / 0.5) or 0
      local amt = rise * (1 - settle)
      if amt > 0 then
        local r, g, b = Lift(col, 0.45)
        for k = 0, 8 do
          local side, j = (k % 2 == 1) and 1 or -1, math.floor(k / 2)
          local sp = clamp(amt * 1.4 - j * 0.12)
          local x, y = At(f + side * (0.05 + j * 0.09) * sp / TAU, RAD + 6 + math.sin(k * 2 + now * 5) * 1.2)
          local d = 2 * (3 + (k % 3)) * amt
          Tex(CIRCLE, x, y, d, d, 0, r, g, b, 0.85 * fd, 4)
        end
      end
    end
    -- the ring glowing in the potion's color when it's made
    if made and s.glowAt then
      local u = (now - s.glowAt) / 0.9
      if u < 1 then
        local a = math.sin(math.pi * math.min(1, u * 1.6)) * (1 - u * 0.5)
        local r, g, b = Lift(col, 0.2)
        EL.madeGlow:Part(1, col[1], col[2], col[3], 0.5 * a)
        EL.madeRing:Part(1, r, g, b, a)
      end
    end
    if not F then return end
    -- vapor wisps curling up off the ring (thicker after each beat), until just after it's made
    if not (made and now - s.madeAt > 0.3) then
      for _ = 1, Spawn(0.25 + lvl * 0.15, dt) do
        local x, y = At(math.random() * f, RAD)
        F.Dot({ file = GLOW, x = cx + x, y = cy + y, vx = R(-8, 8), vy = R(18, 34), g = -4, size = R(4, 6 + lvl), grow = 2.4,
          life = R(0.7, 1.1), r = col[1], gg = col[2], b = col[3], a = 0.22 + lvl * 0.05 })
      end
    end
    if not made then -- a few bubbles boiling up off the liquid's moving end
      for _ = 1, Spawn(0.12 + lvl * 0.07, dt) do
        local x, y = At(f, RAD)
        local r, g, b = Lift(col, 0.25)
        F.Dot({ x = cx + x + R(-3, 3), y = cy + y, vx = R(-6, 6), vy = R(25, 45 + lvl * 8), g = -15, size = R(2, 3 + lvl * 0.5),
          life = R(0.35, 0.5), r = r, gg = g, b = b, a = 0.75 })
      end
    end
  end,
  Payoff = function(s, quiet)
    local F = FxApi()
    s.glowAt, s.settleAt = GetTime(), GetTime()
    if F then
      local tx, ty = At(0, RAD)
      F.Dot({ file = GLOW, x = s.x, y = s.y, size = 40, grow = 2.2, life = 0.5, add = true, r = MAGENTA[1], gg = MAGENTA[2], b = MAGENTA[3], a = 0.8 })
      F.Glint(s.x + tx, s.y + ty, 18, 0.3)
      -- the cork pops off the top
      local x0, y0 = s.x + tx, s.y + ty
      F.Fx({ file = WHITE, x = x0, y = y0, w = 8, h = 10, life = 0.6, r = 0.63, gg = 0.44, b = 0.25,
        path = function(u) return 18 * u, 66 * math.sin(math.pi * u * 0.9), 1, 1 - u end })
    end
    ns:PlayGatherFx(quiet and "AlchCorkQ" or "AlchCork")
  end,
}
-- the beats (3 for all): a pulse, the boil a level livelier, a burst of bubbles off the head, a glug
for w, at in ipairs(AL3) do
  KIND.Alchemy.Beats[#KIND.Alchemy.Beats + 1] = { at = at, fn = function(s, x, y)
    s.level = w
    s.pulses[#s.pulses + 1] = GetTime()
    local F = FxApi()
    if F then
      local r, g, b = Lift(PURPLE, 0.2)
      for _ = 1, 2 * w do
        F.Dot({ x = x + R(-5, 5), y = y, vx = R(-8, 8), vy = R(15 + 15 * w, 40 + 20 * w), g = -20, size = R(3, 4 + w), life = R(0.4, 0.6),
          r = r, gg = g, b = b, a = 0.85 })
      end
    end
    if s.loud then ns:PlayGatherFx("AlchGlug" .. s.loud) end
  end }
end
KIND.Alchemy.Beats[#KIND.Alchemy.Beats + 1] = { at = 0.86, fn = function(s, x, y) -- the foam puffs off the head
  local F = FxApi()
  if F then
    for _ = 1, 6 do F.Dot({ x = x + R(-5, 5), y = y + R(-5, 5), vx = R(-20, 20), vy = R(10, 40), g = 30, size = R(5, 8), life = R(0.4, 0.6), a = 0.7 }) end
    local r, g, b = Lift(PURPLE, 0.45)
    for _ = 1, 8 do F.Dot({ x = x + R(-8, 8), y = y, vx = R(-40, 40), vy = R(20, 60), g = 60, size = R(7, 10), life = R(0.5, 0.8), r = r, gg = g, b = b, a = 0.75 }) end
    F.Ring(x, y, 36, 0.35, 0, PURPLE[1], PURPLE[2], PURPLE[3])
  end
  if s.loud then ns:PlayGatherFx("AlchFoam" .. s.loud) end
end }

---------------------------------------------------------------------------
-- Shared bits for the kinds below
---------------------------------------------------------------------------
local function eBack(u) local c = 1.7; return 1 + (c + 1) * (u - 1) ^ 3 + c * (u - 1) ^ 2 end
local function Fade(s, now) return s.madeAt and clamp(1 - (now - s.madeAt - 0.5) / 0.5) or 1 end
local function Tangent(a) return -a - math.pi / 2 end -- (a texture's rotation along the ring at canvas angle a)
-- a dash along the ring from s0 to s1 (fractions), w thick
local function Dash(s0, s1, w, r, g, b, a, sub, add)
  local x, y, ang = At((s0 + s1) / 2, RAD)
  Tex(WHITE, x, y, math.max(0.5, (s1 - s0) * TAU * RAD), w, Tangent(ang), r, g, b, a, sub, add)
end
-- A beat at fraction `at` of the cast, plus `sec` seconds (an action's own length, the same at any cast time:
-- only the gaps between actions stretch on a long recipe); `when(T)` gives its time in seconds outright
local function Beat(kind, at, fn, sec, when) kind.Beats[#kind.Beats + 1] = { at = at, fn = fn, sec = sec, when = when } end
local function Play(s, name) if s.loud then ns:PlayGatherFx(name .. s.loud) end end

---------------------------------------------------------------------------
-- Leatherworking: "Burnished, 3 punches" (phase 2b A = the first pass's D on the locked C, Polish "3 for all"):
-- the ring creeps and each punch slams the fill to its hole (1/6, 1/2, 5/6) with crumbs knocked off; near the end
-- a bright stitched thread whips once round through the holes; made: a warm gloss burnishes the ring a rich brown
-- with bright edges, the stitches sitting in it
---------------------------------------------------------------------------
local LW3 = { 1 / 6, 0.5, 5 / 6 }
local LW_STITCH = 0.33 -- (the stitch starts this long before the end: the mockup's .89 of its 3 s cast)
KIND.Leatherworking = {
  Elements = { { "lwBurn", "CRBurnish", 7, false, true }, { "lwEdges", "CRBurnEdges", 8, false, true } },
  Fill = function(u, T) -- (lwFill: a creep, each punch jumps to its hole with a little overshoot, then on to the end;
    local w = 0.3 / (T or 3) -- the jump takes .3 s at any cast time)
    local base = u < 5 / 6 and 0.4 * u or 1 / 3 + (u - 5 / 6)
    local prev, j = 0, 0
    for _, b in ipairs(LW3) do j = j + 0.6 * (b - prev) * eBack(clamp((u - b) / w)); prev = b end
    return math.min(1, base + j)
  end,
  Start = function(s) s.holes = {} end,
  Beats = {},
  Draw = function(s, now, dt, f, t)
    local fd = Fade(s, now)
    if fd <= 0 then return end
    if s.madeAt then -- the burnish runs round once, its gloss at the front
      local u = clamp((now - s.madeAt) / 0.5)
      EL.lwBurn:Part(u, 0.43, 0.26, 0.125, fd)
      EL.lwEdges:Part(u, 1, 0.84, 0.63, 0.75 * fd)
      if u < 1 then local x, y = At(u, RAD); Tex(GLOW, x, y, 24, 24, 0, 1, 0.94, 0.82, 0.9 * fd, 1, true) end
    end
    for _, h in ipairs(s.holes) do -- the punched holes: a warm glow, a cream ring, the hole
      local x, y = At(h, RAD)
      Tex(GLOW, x, y, 14.4, 14.4, 0, 1, 0.81, 0.54, 0.55 * fd, 2, true)
      Tex(CIRCLE, x, y, 8.3, 8.3, 0, 0.96, 0.86, 0.68, fd, 3)
      Tex(CIRCLE, x, y, 3.2, 3.2, 0, 0.23, 0.14, 0.07, fd, 4)
    end
    local th = clamp((t - (s.T - LW_STITCH)) / 0.3) -- the thread whipping round in .3 s: a stitched line (5 on, 4 off)
    if th > 0 then
      for k = 0, 17 do
        local s0 = k / 18
        if s0 >= th then break end
        Dash(s0, math.min(th, s0 + 5 / 9 / 18), 2.4, 1, 0.91, 0.75, 0.95 * fd, 5)
      end
      if th < 1 then
        local x, y = At(th, RAD)
        Tex(GLOW, x, y, 18, 18, 0, 1, 0.81, 0.54, 0.8 * fd, 5, true)
        Tex(CIRCLE, x, y, 6, 6, 0, 1, 1, 1, fd, 6)
      end
    end
  end,
  Payoff = function(s, quiet)
    local F = FxApi()
    if F then local x, y = At(0, RAD); F.Glint(s.x + x, s.y + y, 16, 0.3) end
    ns:PlayGatherFx(quiet and "LeatherTugQ" or "LeatherTug")
  end,
}
for _, at in ipairs(LW3) do
  Beat(KIND.Leatherworking, at, function(s, x, y)
    s.holes[#s.holes + 1] = at
    local F = FxApi()
    if F then
      F.Ring(x, y, 20, 0.3, 0, 1, 0.85, 0.63)
      local _, _, a = At(at, RAD)
      for _ = 1, 5 do -- leather crumbs knocked outward
        local b, v = a + R(-0.6, 0.6), R(60, 120)
        F.Dot({ x = x, y = y, vx = math.cos(b) * v, vy = -math.sin(b) * v, g = 400, size = R(2, 3), life = R(0.35, 0.5), r = 0.55, gg = 0.36, b = 0.2 })
      end
    end
    Play(s, "LeatherThok")
  end)
end
for _, d in ipairs({ 0, 0.09, 0.18 }) do
  Beat(KIND.Leatherworking, 0.89, function(s) Play(s, "LeatherZip") end, nil, function(T) return T - LW_STITCH + d end)
end

-- a straight piece from (x1, y1) to (x2, y2), w thick (offsets from the ring's center, y up)
local function Seg(x1, y1, x2, y2, w, r, g, b, a, sub, add)
  local dx, dy = x2 - x1, y2 - y1
  Tex(WHITE, (x1 + x2) / 2, (y1 + y2) / 2, math.max(0.5, math.sqrt(dx * dx + dy * dy) + 0.4), w, math.atan2(dy, dx), r, g, b, a, sub, add)
end
local function eOut(u) return 1 - (1 - u) ^ 3 end

---------------------------------------------------------------------------
-- Tailoring: "Plucked + runs down, 3 beats" (phase 2b A = the first pass's E on the locked D "Spool"): a spool above
-- the ring pays thread down and round it as it fills, spinning faster each beat; the thread wound on it gets thinner
-- (the spool is the progress too) and it hops when tugged; each beat plucks the taut thread like a string with a
-- bead of light running down it. Made: the scissors snip it, the cut end springs back up and curls round the
-- nearly empty spool as it spins down, the thread ring glints
---------------------------------------------------------------------------
local TL3 = { 0.22, 0.44, 0.66 }
local THREAD = { 1, 0.957, 0.847 }
KIND.Tailoring = {
  Elements = { { "tlThread", "CRThread", 7, false, true } },
  Start = function(s) s.beats, s.spin, s.cutAt = {}, 0, nil end,
  Beats = {},
  Draw = function(s, now, dt, f, t)
    local fd = Fade(s, now)
    if fd <= 0 then return end
    local cut, cutAge = s.cutAt ~= nil, s.cutAt and now - s.cutAt or 0
    s.spin = s.spin + (cut and math.max(0, 6 - cutAge * 10) or 4 + #s.beats * 4) * dt
    EL.tlThread:Part(f, THREAD[1], THREAD[2], THREAD[3], 0.95 * fd) -- the thread round the ring
    local sy = RAD + 22 -- the spool's center, above the ring
    local top = RAD
    if not cut then -- the taut thread from the spool, plucked on each beat
      local amp = 0
      for _, at in ipairs(s.beats) do
        local u = now - at
        if u >= 0 and u < 0.5 then amp = amp + 4 * math.exp(-u * 7) * math.sin(u * 60) end
      end
      local px, py = 0, sy - 6
      for k = 1, 10 do
        local u = k / 10
        local x, y = math.sin(math.pi * u) * amp, (sy - 6) + (top - (sy - 6)) * u
        Seg(px, py, x, y, 1.8, THREAD[1], THREAD[2], THREAD[3], 0.95 * fd, 0)
        px, py = x, y
      end
      for _, at in ipairs(s.beats) do -- a bead of light running down it
        local u = (now - at) / 0.3
        if u >= 0 and u < 1 then
          local y = (sy - 6) + (top - (sy - 6)) * u
          Tex(GLOW, 0, y, 12, 12, 0, 1, 0.98, 0.94, 0.8 * fd, 1, true)
          Tex(CIRCLE, 0, y, 4.4, 4.4, 0, 1, 0.98, 0.94, fd, 2)
        end
      end
    elseif cutAge < 0.6 then -- the cut end springs back up and curls
      local L = (sy - 6 - top) * (1 - eOut(clamp(cutAge / 0.25)))
      local curl = clamp(cutAge / 0.25)
      local px, py = 0, sy - 6
      for k = 1, 8 do
        local u = k / 8
        local x, y = math.sin(u * math.pi * 1.5) * 5 * curl * u, sy - 6 - L * u
        Seg(px, py, x, y, 1.8, THREAD[1], THREAD[2], THREAD[3], 0.95 * fd, 0)
        px, py = x, y
      end
    end
    -- the spool: flanges, the core, the thread wound on it (thinner as the ring fills), turning stripes; a hop when tugged
    local hop = 0
    for _, at in ipairs(s.beats) do
      local u = (now - at) / 0.2
      if u >= 0 and u < 1 then hop = math.sin(math.pi * u) * 3 end
    end
    local cy = sy + hop
    local band = 1 + (0.18 - 1) * f
    Tex(WHITE, 0, cy + 5.5, 18, 3, 0, 0.35, 0.27, 0.19, fd, 2)
    Tex(WHITE, 0, cy - 5.5, 18, 3, 0, 0.35, 0.27, 0.19, fd, 2)
    Tex(WHITE, 0, cy, 4, 8, 0, 0.23, 0.17, 0.11, fd, 2)
    local w = 14 * band + 2
    Tex(WHITE, 0, cy, w, 8, 0, 0.91, 0.86, 0.75, fd, 3)
    for k = 0, 3 do
      local x = -w / 2 + ((k * w / 4 + s.spin * 6) % w)
      Tex(WHITE, x, cy, 1, 8, 0, 0.47, 0.35, 0.2, 0.8 * fd, 4)
    end
    if cut and cutAge < 0.5 then -- the loose end whipping round the spool
      local a0 = s.spin * 3
      local px, py = math.cos(a0) * 10, cy - math.sin(a0) * 10
      for k = 1, 8 do
        local a = a0 + 2.4 * k / 8
        local x, y = math.cos(a) * 10, cy - math.sin(a) * 10
        Seg(px, py, x, y, 1.4, THREAD[1], THREAD[2], THREAD[3], (1 - cutAge * 2) * fd, 5)
        px, py = x, y
      end
    end
  end,
  Payoff = function(s, quiet)
    s.cutAt = GetTime()
    local F = FxApi()
    if F then
      local x0, y0 = s.x + 4, s.y + RAD + 9
      F.Fx({ file = MEDIA .. "FxScissors.tga", x = x0, y = y0, size = 18, life = 0.4,
        path = function(u) return 3 * u, 0, 1, 1 - u, -math.rad(-25 + 50 * math.min(1, u * 3)) end })
      F.Glint(s.x, s.y + RAD, 16, 0.3)
    end
    ns:PlayGatherFx(quiet and "TailorSnipQ" or "TailorSnip")
  end,
}
for _, at in ipairs(TL3) do
  Beat(KIND.Tailoring, at, function(s)
    s.beats[#s.beats + 1] = GetTime()
    local F = FxApi()
    if F then F.Glint(s.x, s.y + RAD + 22, 8, 0.2) end
    Play(s, "TailorFwip")
  end)
end


---------------------------------------------------------------------------
-- Engineering: "Wrench, 3 turns + it starts up" (Polish "3 for all"; phase 2b A = the first pass's D): the ring is
-- a wrench's ring end round the item, its handle sticking out; the handle swings three times, each swing turning the
-- bolt (the hex round the item) and stepping the ring a third with a solid click, then swinging back with a light
-- ratchet tick-tick (no smooth fill). Made: the machine starts: light races round the ring twice, faster the second
-- time, the bolt glows and gives one quick spin; the boing and the puff
---------------------------------------------------------------------------
-- (the swing and the swing back take fixed seconds: a quick crank at the start of each chunk, whatever the cast
-- time; the user, 2026-12-02: "cranks right when it needs to fill up a chunk at a normal crank speed")
local WR3, WR_FWD, WR_BACK = { 0.15, 0.42, 0.69 }, 0.25, 0.15
local WR_SWING, WR_REST = math.rad(50), math.rad(-25)
local function eIO(u) return u < 0.5 and 2 * u * u or 1 - (-2 * u + 2) ^ 2 / 2 end
local DARK = { 0.024, 0.031, 0.047 }
local function Hex(rot, rr, w, r, g, b, a, sub, add)
  for k = 0, 5 do
    local a1, a2 = rot + k * math.pi / 3, rot + (k + 1) * math.pi / 3
    Seg(math.cos(a1) * rr, -math.sin(a1) * rr, math.cos(a2) * rr, -math.sin(a2) * rr, w, r, g, b, a, sub, add)
  end
end
KIND.Engineering = {
  NoFill = true, Track = 0.06,
  Elements = { { "enWrench", "CRWrenchRing", 7, false } },
  Start = function() end,
  Beats = {},
  Draw = function(s, now, dt, f, t)
    local fd = Fade(s, now)
    if fd <= 0 then return end
    local tt = s.madeAt and s.T + 9 or t -- (seconds into the cast; made: every swing done)
    local fill, ang, bolt = 0, WR_REST, 0
    for _, b in ipairs(WR3) do
      local u, v = clamp((tt - b * s.T) / WR_FWD), clamp((tt - b * s.T - WR_FWD) / WR_BACK)
      fill = fill + eOut(u) / 3
      bolt = bolt + eIO(u) * WR_SWING
      if u > 0 and u < 1 then ang = WR_REST + WR_SWING * eIO(u)
      elseif u >= 1 and v < 1 then ang = WR_REST + WR_SWING * (1 - eIO(v)) end
    end
    local d = s.madeAt and now - s.madeAt or -1
    if d >= 0 then bolt = bolt + TAU * eOut(clamp(d / 0.5)) end
    -- the fill in three steps, steel-blue, its sections marked
    EL.fillGlow:Part(math.min(1, fill), 0.62, 0.82, 1, 0.45 * fd)
    EL.fill:Part(math.min(1, fill), 0.89, 0.94, 1, fd)
    for k = 0, 2 do
      local x1, y1 = At(k / 3, RAD - 4)
      local x2, y2 = At(k / 3, RAD + 4)
      Seg(x1, y1, x2, y2, 2, DARK[1], DARK[2], DARK[3], fd, 0)
    end
    Hex(bolt, 18.5, 2, 0.78, 0.83, 0.88, 0.75 * fd, 0) -- the bolt (Hex takes the canvas angle, clockwise)
    -- the wrench: its ring end round the track, the handle swinging about the centre
    EL.enWrench:Part(1, 0.43, 0.49, 0.54, fd)
    local ca, sa = math.cos(ang), -math.sin(ang)
    local hx, hy = ca * (RAD + 24.5), sa * (RAD + 24.5)
    Tex(WHITE, hx, hy, 39, 9, -ang, 0.66, 0.71, 0.77, fd, 1)
    Tex(WHITE, hx, hy + 0, 39, 3, -ang, 0.9, 0.93, 0.96, 0.45 * fd, 2) -- (its light top edge, the page's gradient)
    local ex, ey = ca * (RAD + 44), sa * (RAD + 44)
    Tex(CIRCLE, ex, ey, 9, 9, 0, 0.66, 0.71, 0.77, fd, 1)
    local x1, y1 = ca * (RAD + 12), sa * (RAD + 12)
    local x2, y2 = ca * (RAD + 40), sa * (RAD + 40)
    Seg(x1, y1, x2, y2, 1, 0.24, 0.27, 0.32, 0.6 * fd, 3)
    -- it starts up: light races round twice, faster the second time; the bolt glows
    if d >= 0 and d <= 0.8 then
      local u = d / 0.7
      if u < 1 then
        local pos = u < 0.55 and u / 0.55 or 1 + (u - 0.55) / 0.45
        local p = pos % 1
        for k = 0, 15 do -- (a quarter-turn tail, brightest at the front)
          local s0, s1 = p - 0.25 + k / 64, p - 0.25 + (k + 1) / 64
          Dash(s0, s1, 7, 0.9, 0.96, 1, (k + 1) / 16 * fd, 4, true)
        end
      end
      local glow = clamp(1 - d / 0.8)
      Hex(bolt, 18.5, 2.2, 0.78, 0.9, 1, 0.8 * glow * fd, 5, true)
    end
  end,
  Payoff = function(s, quiet)
    local F = FxApi()
    if F then
      local x, y = s.x, s.y + RAD
      F.Dot({ x = x, y = y + 4, vx = 6, vy = 30, g = -10, size = 14, grow = 2, life = 0.8, a = 0.4 })
      F.Glint(x, y, 12, 0.3)
    end
    ns:PlayGatherFx(quiet and "EngBoingQ" or "EngBoing")
  end,
}
for k, b in ipairs(WR3) do
  Beat(KIND.Engineering, b, function(s)
    local F = FxApi()
    if F then
      local x, y = At(k / 3, RAD)
      F.Glint(s.x + x, s.y + y, 12, 0.22, 0, 0.88, 0.94, 1)
      for _ = 1, 5 do F.Dot({ x = s.x + x, y = s.y + y, vx = R(-80, 80), vy = R(30, 110), g = 500, size = 2.2, life = 0.3, add = true, r = 1, gg = 0.85, b = 0.5 }) end
    end
    Play(s, "EngTick")
  end, WR_FWD) -- (the click lands as the swing ends)
  for _, q in ipairs({ 0.35, 0.85 }) do
    Beat(KIND.Engineering, b, function(s) if s.loud then ns:PlayGatherFx("EngTickQ") end end, WR_FWD + WR_BACK * q)
  end
end

---------------------------------------------------------------------------
-- Cooking: "Toss the pan + burner" (phase 2b A = the first pass's E on C): the ring is a frying pan with its handle
-- out; three times it jerks and tosses the food, which hops up out of the middle (bigger as it rises, its shadow
-- staying in the pan) and lands with a spatter, each landing a third of the ring; the ring heats as it steps (dull
-- red, orange, yellow-white); the third toss hangs longer and flips the food, landing at the end with a lick of
-- flame round the ring and a gold flare
---------------------------------------------------------------------------
-- (each toss takes fixed seconds, the mockup's at its 3 s cast: on a long recipe only the waits between them grow;
-- the third still lands right at the end)
local TS_SET, TS_DURS = { 0.2, 0.45, 0.7 }, { 0.48, 0.48, 0.9 }
local function CkToss(k, T)
  if k < 3 then return TS_SET[k] * T end
  return math.max(TS_SET[2] * T + TS_DURS[2] + 0.1, T - TS_DURS[3])
end
local function CkHeat(h)
  if h < 0.5 then return 0.55 + 0.45 * h * 2, 0.12 + 0.33 * h * 2, 0.08 end
  return 1, 0.45 + 0.47 * (h - 0.5) * 2, 0.08 + 0.52 * (h - 0.5) * 2
end
local function Spatter(x, y, n)
  local F = FxApi()
  if not F then return end
  for _ = 1, n do F.Dot({ x = x, y = y, vx = R(-70, 70), vy = R(40, 120), g = 520, size = R(1.6, 2.6), life = R(0.22, 0.34), add = true, r = 1, gg = 0.88, b = 0.55 }) end
end
KIND.Cooking = {
  NoFill = true, Track = 0.07,
  Start = function() end,
  Beats = {},
  Draw = function(s, now, dt, f, t)
    local fd = Fade(s, now)
    if fd <= 0 then return end
    local tt = s.madeAt and s.T + 9 or t -- (seconds into the cast; made: every toss landed)
    local fill, hop, flip, jerk = 0, 0, 0, 0
    for k = 1, 3 do
      local b = CkToss(k, s.T)
      local u = clamp((tt - b) / TS_DURS[k])
      if u >= 1 then fill = fill + 1 / 3 end
      if u > 0 and u < 1 then
        hop = math.sin(math.pi * u) * (k == 3 and 2.6 or 1)
        if k == 3 then flip = u end
      end
      local j = (tt - b) / 0.15
      if j > 0 and j < 1 then jerk = math.sin(math.pi * j) end
    end
    local jx, jy = -jerk * 2, jerk * 3
    -- the pan's handle (pointing down-left) and its dark inside
    local ha = math.pi * 0.85
    local ca, sa = math.cos(ha), -math.sin(ha)
    Tex(WHITE, jx + ca * (RAD + 22.5), jy + sa * (RAD + 22.5), 39, 8, -ha, 0.27, 0.21, 0.16, fd, -2)
    Tex(CIRCLE, jx + ca * (RAD + 42), jy + sa * (RAD + 42), 9, 9, 0, 0.27, 0.21, 0.16, fd, -2)
    Tex(CIRCLE, jx, jy, 2 * (RAD - 3), 2 * (RAD - 3), 0, 0.12, 0.1, 0.094, 0.9 * fd, -1)
    -- the ring in three steps, heating
    if fill > 0.001 then
      local r, g, b = CkHeat(math.min(1, fill))
      EL.fillGlow:Part(math.min(1, fill), r, g, b, (0.3 + 0.35 * fill) * fd)
      EL.fill:Part(math.min(1, fill), r, g, b, fd)
    end
    for k = 0, 2 do
      local x1, y1 = At(k / 3, RAD - 4)
      local x2, y2 = At(k / 3, RAD + 4)
      Seg(x1, y1, x2, y2, 2, DARK[1], DARK[2], DARK[3], fd, 0)
    end
    -- the food hopping (its shadow stays in the pan), flipping on the third toss
    if hop > 0 then Tex(CIRCLE, jx, jy - 3, 2 * (11 - hop * 2), 2 * math.max(1, 5 - hop), 0, 0, 0, 0, (0.45 - hop * 0.15) * fd, 0) end
    local sc = 1 + hop * 0.35
    s.iconDX, s.iconDY, s.iconSX, s.iconSY = jx, jy + hop * 22, sc, sc * math.abs(flip > 0 and math.cos(TAU * flip) or 1)
    -- landing at the end: a lick of flame round the ring, then the gold flare
    local age = t - (CkToss(3, s.T) + TS_DURS[3])
    if age > 0 and age < 0.45 then
      local lick = 1 - age / 0.45
      for k = 0, 15 do
        local h = (5 + 6 * math.sin(k * 2.3 + now * 20)) * lick
        local x1, y1 = At(k / 16, RAD + 3)
        local x2, y2 = At(k / 16, RAD + 3 + math.max(0.5, h))
        Seg(x1, y1, x2, y2, 3, 1, 0.6, 0.2, 0.6 * lick * fd, 4, true)
      end
    end
    local d = s.madeAt and now - s.madeAt or -1
    if d >= 0 and d < 0.6 then
      local g = clamp(1 - d / 0.6)
      EL.madeGlow:Part(1, 1, 0.83, 0.42, 0.6 * g * fd)
      EL.madeRing:Part(1, 1, 0.85, 0.45, 0.9 * g * fd)
    end
  end,
  Payoff = function(s, quiet)
    local F = FxApi()
    if F then F.Ring(s.x, s.y, RAD * 2.6, 0.4, 0, 1, 0.85, 0.45) end
    ns:PlayGatherFx(quiet and "CookTssQ" or "CookTss")
  end,
}
for k, b in ipairs(TS_SET) do
  Beat(KIND.Cooking, b, function(s) if s.loud then ns:PlayGatherFx("CookWhoosh" .. (k == 3 and s.loud or "Q")) end end, nil, function(T) return CkToss(k, T) end)
  Beat(KIND.Cooking, b, function(s)
    if s.loud and k < 3 then ns:PlayGatherFx("CookSizzleQ") end
    Spatter(s.x, s.y - 4, 6 + (k - 1) * 2)
    local x, y = At(k / 3, RAD)
    local F = FxApi()
    if F then -- the hot fat spitting off the end of the fill
      for _ = 1, 4 do F.Dot({ x = s.x + x + R(-6, 6), y = s.y + y, vx = R(-60, 60), vy = R(60, 120), g = 500, size = 3, life = 0.35, add = true, r = 1, gg = 0.88, b = 0.63 }) end
    end
  end, nil, function(T) return CkToss(k, T) + TS_DURS[k] end)
end

---------------------------------------------------------------------------
-- Enchanting: "Motes draw the rune" (phase 2b F = the first pass's E + C's payoff): on each of three beats a mote
-- draws one side of a triangle inside the ring, on rising chimes. Made: a second triangle draws over it (a star),
-- it turns a sixth while the lines flash, then the motes spiral into the item; a halo ring and twinkles round it,
-- then a glint and a ring from the center
---------------------------------------------------------------------------
local EC_F = { 0.3, 0.44, 0.58 }
local ARC, ARC_L = { 0.62, 0.5, 1 }, { 0.82, 0.74, 1 }
local function Corner(k, off, rot, rr)
  local a = -math.pi / 2 + k * TAU / 3 + off + rot
  return math.cos(a) * rr, -math.sin(a) * rr, a
end
local function Mote(x, y, now, a)
  Tex(GLOW, x, y, 16, 16, 0, ARC[1], ARC[2], ARC[3], (0.35 + 0.15 * math.sin(now * 6)) * a, 3, true)
  Tex(GLOW, x, y, 9, 9, 0, 1, 1, 1, 0.6 * a, 4, true)
  Tex(CIRCLE, x, y, 5.2, 5.2, 0, 1, 1, 1, a, 5)
end
KIND.Enchanting = {
  Start = function(s) s.beats = {} end,
  Beats = {},
  Draw = function(s, now, dt, f, t)
    local made = s.madeAt ~= nil
    local d = made and now - s.madeAt or -1
    if d > 1.2 then return end
    local R0 = RAD - 3
    local rot = made and eOut(clamp(d / 0.6)) * math.pi / 3 or 0
    local flash = made and clamp(1 - math.abs(d - 0.3) / 0.3) or 0
    local lineFade = made and clamp(1 - (d - 0.5) / 0.4) or 1
    local lr = ARC[1] + (ARC_L[1] - ARC[1]) * flash
    local lg = ARC[2] + (ARC_L[2] - ARC[2]) * flash
    local lb = ARC[3] + (ARC_L[3] - ARC[3]) * flash
    for k = 0, 2 do -- the first triangle: one side a beat
      local bt = s.beats[k + 1]
      if bt then
        local u = eOut(clamp((now - bt) / 0.3))
        local x1, y1 = Corner(k, 0, rot, R0)
        local x2, y2 = Corner(k + 1, 0, rot, R0)
        local ex, ey = x1 + (x2 - x1) * u, y1 + (y2 - y1) * u
        Seg(x1, y1, ex, ey, 1.6, lr, lg, lb, 0.9 * lineFade, 1, true)
        if not made then Mote(ex, ey, now, 1) end -- (the mote drawing it, at its tip)
      end
    end
    if made then -- the second triangle (a star)
      local u = eOut(clamp(d / 0.25))
      for k = 0, 2 do
        local x1, y1 = Corner(k, math.pi, rot, R0)
        local x2, y2 = Corner(k + 1, math.pi, rot, R0)
        Seg(x1, y1, x1 + (x2 - x1) * u, y1 + (y2 - y1) * u, 1.6, lr, lg, lb, 0.9 * lineFade, 1, true)
      end
      local sp0 = clamp((d - 0.25) / 0.25) -- the motes spiral into the item
      local ma = d < 1 and 1 or Fade(s, now)
      for k = 0, 2 do
        local sp = 1 - eOut(clamp(sp0 * 1.3 - k * 0.15))
        if sp > 0.02 then
          local _, _, a0 = Corner(k, 0, rot, R0)
          local a = a0 + (1 - sp) * 2.5
          Mote(math.cos(a) * R0 * sp, -math.sin(a) * R0 * sp, now, ma)
        end
      end
    end
  end,
  Payoff = function(s, quiet)
    local F = FxApi()
    if F then
      F.Ring(s.x, s.y, RAD * 2.4, 0.5, 0, 0.9, 0.88, 1)
      for j = 0, 5 do
        local a, rr = R(0, TAU), RAD + R(10, 22)
        F.Glint(s.x + math.cos(a) * rr, s.y + math.sin(a) * rr, R(6, 10), 0.5, j * 0.08, 1, 1, 1)
      end
      F.Glint(s.x, s.y, 24, 0.35, 0.5, ARC_L[1], ARC_L[2], ARC_L[3])
      F.Ring(s.x, s.y, RAD * 2.6, 0.4, 0.5, ARC[1], ARC[2], ARC[3])
    end
    ns:PlayGatherFx(quiet and "EnchPingQ" or "EnchPing")
  end,
}
for k, at in ipairs(EC_F) do
  Beat(KIND.Enchanting, at, function(s)
    s.beats[#s.beats + 1] = GetTime()
    if s.loud then ns:PlayGatherFx("EnchChime" .. k .. s.loud) end
  end)
end
---------------------------------------------------------------------------
-- Shared by the forge kinds: the mockup's heat colours (dark red, orange, yellow, white-hot)
local HEAT = { { 0, 0.35, 0.08, 0.04 }, { 0.35, 0.75, 0.2, 0.06 }, { 0.65, 1, 0.55, 0.15 }, { 0.85, 1, 0.82, 0.4 }, { 1, 1, 0.98, 0.9 } }
local function HeatCol(h)
  for i = 2, #HEAT do
    local b = HEAT[i]
    if h <= b[1] then
      local a = HEAT[i - 1]
      local u = (h - a[1]) / (b[1] - a[1])
      return a[2] + (b[2] - a[2]) * u, a[3] + (b[3] - a[3]) * u, a[4] + (b[4] - a[4]) * u
    end
  end
  return 1, 0.98, 0.9
end
local SPARK = { 1, 0.7, 0.25 }
local COLOR_BS = { 0.88, 0.48, 0.16, light = { 1, 0.69, 0.44 } } -- (Blacksmithing: the ring cools to it)
local function Sparks(x, y, n) -- (smithSpark: a fan of sparks thrown upward)
  local F = FxApi()
  if not F then return end
  for _ = 1, n do
    local a, v = R(-math.pi, 0), R(90, 200)
    F.Dot({ x = x, y = y, vx = math.cos(a) * v, vy = -math.sin(a) * v, g = 520, size = R(1.6, 3), life = R(0.3, 0.55), add = true, r = SPARK[1], gg = SPARK[2], b = SPARK[3], fade = false })
  end
end
local function Embers(x, y, n, spread) -- (bsEmbers: embers drifting up)
  local F = FxApi()
  if not F then return end
  for _ = 1, n do F.Dot({ x = x + R(-spread, spread), y = y + R(-3, 3), vx = R(-12, 12), vy = R(35, 75), g = -20, size = R(1.5, 2.5), life = R(0.5, 0.9), add = true, r = 1, gg = 0.6, b = 0.2 }) end
end
local function Flare(list, now) -- (bsFlare: each pump flares, fading fast)
  local fl = 0
  for _, at in ipairs(list) do fl = fl + math.exp(-(now - at) * 6) end
  return math.min(1, fl)
end
local function lerp(a, b, u) return a + (b - a) * u end

---------------------------------------------------------------------------
-- Blacksmithing: "Hammer + heat" (phase 2b F = B's hammer and anvil with A's effects): a hammer over the top of the
-- ring strikes three times, each blow forging a third of the ring white-hot (cooling to dark red behind), throwing
-- sparks off the top and a fan along the curve, the forged metal flaring with embers rising. Made: the fourth blow is
-- the CLANG, sparks burst all round with a shockwave, then a cooling wave runs round from the top with steam
---------------------------------------------------------------------------
local HM_SET = { 0.25, 0.5, 0.75 }
local BS_SEGS = {}
local HM_UP, HM_DOWN, HM_BACK = 0.27, 0.12, 0.18 -- (the hammer's lift, blow and return, in seconds: the same on any recipe)
local function HammerAngle(dt) -- (dt: seconds from the blow; the angle the mockup turns it by, clockwise)
  local up = (dt + HM_DOWN + HM_UP) / HM_UP
  local dn = (dt + HM_DOWN) / HM_DOWN
  local back = dt / HM_BACK
  if up > 0 and up < 1 then return lerp(0.95, 1.5, eOut(up)) end
  if dn > 0 and dn < 1 then return lerp(1.5, 0, dn * dn) end
  if back >= 0 and back < 1 then return lerp(0, 0.95, eOut(back)) end
end
KIND.Blacksmithing = {
  NoFill = true, Track = 0.07,
  Elements = { { "bsGlow", "CRGlow", 7, true, true }, { "bsSeg3", "CRTrack", 8, false, true }, { "bsSeg2", "CRTrack", 9, false, true },
    { "bsSeg1", "CRTrack", 10, false, true }, { "bsFlareGlow", "CRGlow", 11, true, true }, { "bsFlare", "CRTrack", 12, true, true } },
  Start = function(s) s.blows = {} end,
  Beats = {},
  Draw = function(s, now, dt, f, t)
    local fd = Fade(s, now)
    if fd <= 0 then return end
    local d = s.madeAt and now - s.madeAt or -1
    local c = COLOR_BS
    if d < 0 then -- each blow forges its third, white-hot and cooling behind
      local segs = BS_SEGS; segs[1], segs[2], segs[3] = EL.bsSeg1, EL.bsSeg2, EL.bsSeg3
      local hNew = 0
      for k, at in ipairs(s.blows) do
        local age = now - at
        local h = math.max(0.12, 0.98 - age / 1.4)
        local r, g, b = HeatCol(h)
        segs[k]:Part((k - 1 + eOut(clamp(age / 0.08))) / 3, r, g, b, fd)
        hNew = h
      end
      local n = #s.blows
      if n > 0 then
        local r, g, b = HeatCol(hNew)
        EL.bsGlow:Part(n / 3, r, g, b, 0.5 * hNew * fd)
        local fl = Flare(s.blows, now) -- (the bellows: the forged metal flares)
        if fl > 0.02 then
          r, g, b = HeatCol(0.85)
          EL.bsFlare:Part(n / 3, r, g, b, 0.5 * fl * fd)
          EL.bsFlareGlow:Part(n / 3, r, g, b, 0.35 * fl * fd)
        end
      end
    else -- the CLANG: white-hot, then the cooling wave runs round from the top, leaving the ring its colour
      local wave = clamp((d - 0.15) / 0.7)
      local r, g, b = HeatCol(0.98)
      EL.bsSeg3:Part(1, r, g, b, fd)
      EL.bsGlow:Part(1, r, g, b, 0.4 * (1 - wave) * fd)
      if wave > 0 then EL.bsSeg1:Part(wave, c[1], c[2], c[3], fd) end
      if wave > 0 and wave < 1 then
        local F = FxApi()
        local x, y = At(wave, RAD)
        if F then
          for _ = 1, Spawn(0.5, dt) do F.Dot({ file = GLOW, x = s.x + x, y = s.y + y, vx = R(-8, 8), vy = R(25, 45), g = -10, size = R(7, 10), grow = 2, life = R(0.6, 0.9), a = 0.3, r = 0.92, gg = 0.95, b = 1 }) end
        end
      end
    end
    for k = 0, 2 do -- the thirds marked
      local x1, y1 = At(k / 3, RAD - 4)
      local x2, y2 = At(k / 3, RAD + 4)
      Seg(x1, y1, x2, y2, 2, DARK[1], DARK[2], DARK[3], fd, 0)
    end
    -- the hammer, pivoting over the top right: lifts, comes down hard on the ring's top, swings back
    local ang = 0.95 ---@type number|false
    if d < 0 then
      for k = 1, 4 do
        local a = HammerAngle(t - (k < 4 and HM_SET[k] or 1) * s.T)
        if a then ang = a end
      end
    elseif d < 0.5 then
      ang = d < 0.1 and 0 or lerp(0, 0.95, eOut(clamp((d - 0.1) / 0.2)))
    else
      ang = false -- (gone: the CLANG is done)
    end
    if ang then
      local ca, sa = math.cos(ang), math.sin(ang)
      local px, py = 36, RAD + 10
      Tex(WHITE, px - 17 * ca, py + 17 * sa, 34, 3.6, -ang, 0.48, 0.35, 0.23, fd, 2)
      Tex(WHITE, px - 36.5 * ca, py + 36.5 * sa, 11, 12, -ang, 0.6, 0.65, 0.7, fd, 3)
      Tex(WHITE, px - 36.5 * ca - 4.75 * sa, py + 36.5 * sa - 4.75 * ca, 11, 2.5, -ang, 1, 1, 1, 0.35 * fd, 4)
    end
  end,
  Payoff = function(s, quiet)
    local F = FxApi()
    local tx, ty = s.x, s.y + RAD
    Sparks(tx, ty + 4, 14)
    if F then
      F.Glint(tx, ty, 24, 0.3, 0, 1, 0.82, 0.48)
      F.Ring(s.x, s.y, RAD * 4, 0.5, 0, 1, 0.82, 0.48)
      for i = 0, 25 do -- the burst outward from the whole ring
        local a, sp = i / 26 * TAU, R(120, 200)
        F.Dot({ x = s.x + math.cos(a) * RAD, y = s.y - math.sin(a) * RAD, vx = math.cos(a) * sp, vy = -math.sin(a) * sp, g = 200, size = R(2, 3), life = R(0.35, 0.6), add = true, r = SPARK[1], gg = SPARK[2], b = SPARK[3], fade = false })
      end
    end
    ns:PlayGatherFx(quiet and "SmithClangQ" or "SmithClang")
    if not quiet then C_Timer.After(0.08, function() ns:PlayGatherFx("SmithHiss") end) end
  end,
}
for k, b in ipairs(HM_SET) do
  Beat(KIND.Blacksmithing, b, function(s)
    s.blows[#s.blows + 1] = GetTime()
    if s.loud then ns:PlayGatherFx("SmithT" .. k .. s.loud) end
    local tx, ty = s.x, s.y + RAD + 4
    Sparks(tx, ty, 9 + (k - 1) * 2)
    local F = FxApi()
    if F then
      F.Glint(tx, ty, 16, 0.2, 0, 1, 0.95, 0.8)
      local x, y, a = At(k / 3, RAD) -- a fan of sparks off along the curve
      local ttx, tty = -math.sin(a), math.cos(a)
      for _ = 1, 8 do
        local sp, ox, oy = R(110, 220), math.cos(a) * R(0, 0.5), math.sin(a) * R(0, 0.5)
        F.Dot({ x = s.x + x, y = s.y + y, vx = (ttx + ox) * sp, vy = -(tty + oy) * sp, g = 260, size = R(2, 3.5), life = R(0.3, 0.5), add = true, r = SPARK[1], gg = SPARK[2], b = SPARK[3], fade = false })
      end
    end
    Embers(s.x, s.y, 6, 24)
  end)
end

---------------------------------------------------------------------------
-- First Aid: "Splint + heft + relief" (phase 2b E): two sticks are laid either side of the item, and on each beat a
-- linen strip wraps across them and cinches (a puff of dust off the sticks, the splint jolts); made: a double tug
-- knots the middle with a glint, then a warm glow breathes out once and soft motes drift up
---------------------------------------------------------------------------
local FA_F = { 0.3, 0.46, 0.62 }
local FA_TUGS, FA_SIDES = { 0, 0.2 }, { -1, 1 }
local LINEN, LINEN_D = { 0.91, 0.87, 0.78 }, { 0.47, 0.39, 0.27 }
local function Puff(x, y)
  local F = FxApi()
  if F then F.Dot({ file = GLOW, x = x + R(-6, 6), y = y + R(-4, 4), vx = R(-25, 25), vy = R(15, 45), g = -10, size = R(9, 14), grow = 2, life = R(0.6, 0.9), a = 0.35, r = 0.7, gg = 0.65, b = 0.55 }) end
end
KIND["First Aid"] = {
  Start = function(s) s.ties = {} end,
  Beats = {},
  Draw = function(s, now, dt, f, t)
    local fd = Fade(s, now)
    if fd <= 0 then return end
    local d = s.madeAt and now - s.madeAt or -1
    local j = 0 -- the jolt: each tie, and the knot's double tug
    for _, at in ipairs(s.ties) do
      local u = (now - at - 0.05) / 0.18
      if u >= 0 and u < 1 then j = math.max(j, math.sin(math.pi * u)) end
    end
    if d >= 0 then
      for _, t0 in ipairs(FA_TUGS) do
        local u = (d - t0) / 0.12
        if u >= 0 and u < 1 then j = math.max(j, math.sin(math.pi * u)) end
      end
    end
    local kx, ky = 1 + j * 0.06, 1 - j * 0.06
    -- the sticks, laid in at the start (in .45 s)
    local lay = eOut(clamp((t - 0.15) / 0.45))
    if s.madeAt then lay = 1 end
    for _, sd in ipairs(FA_SIDES) do
      local x = sd * (15 + (1 - lay) * 14) * kx
      Tex(WHITE, x, 0, 3.6 * kx, 32 * ky, 0, 0.54, 0.38, 0.22, lay * fd, 1)
      Tex(WHITE, x - 1.2 * kx, 0, 1.2 * kx, 32 * ky, 0, 1, 0.86, 0.67, 0.25 * lay * fd, 2)
    end
    -- the ties, top to bottom: each pulls across from the left and cinches with a squash
    for k, at in ipairs(s.ties) do
      local age = now - at
      local u = clamp((age + 0.08) / 0.14)
      local w = 38 * eOut(u)
      local sq = u >= 1 and 1 - 0.25 * math.sin(math.pi * clamp((age - 0.06) / 0.15)) or 1
      local y = (9 - (k - 1) * 9) * ky
      if w > 0.3 then
        Tex(WHITE, (-19 + w / 2) * kx, y, w * kx, 5 * sq * ky, 0, LINEN[1], LINEN[2], LINEN[3], fd, 3)
        for q = 0, math.floor(w / 5) - 1 do
          local x0 = (-19 + q * 5) * kx
          Seg(x0, y + 2.5 * sq * ky, x0 + 2 * kx, y - 2.5 * sq * ky, 0.8, LINEN_D[1], LINEN_D[2], LINEN_D[3], 0.7 * fd, 4)
        end
      end
    end
    if d >= 0 then -- the knot on the middle tie, right side
      local u = eBack(clamp(d / 0.2))
      local x = 20 * kx
      Tex(WHITE, x + 5 * u, 3.5 * u, 6 * u, 3.5 * u, 0.6, LINEN[1], LINEN[2], LINEN[3], fd, 5)
      Tex(WHITE, x + 5 * u, -3.5 * u, 6 * u, 3.5 * u, -0.6, LINEN[1], LINEN[2], LINEN[3], fd, 5)
      Tex(CIRCLE, x, 0, 4.4 * u, 4.4 * u, 0, LINEN[1] * 0.85, LINEN[2] * 0.85, LINEN[3] * 0.85, fd, 6)
    end
    if d >= 0.3 then -- the relief: a warm glow breathes out once
      local g = math.sin(math.pi * clamp((d - 0.3) / 0.9))
      if g > 0 then Tex(GLOW, 0, 0, 2 * (24 + 6 * g), 2 * (24 + 6 * g), 0, 1, 0.84, 0.59, 0.45 * g * fd, 7, true) end
    end
  end,
  Payoff = function(s, quiet)
    local F = FxApi()
    if F then
      F.Glint(s.x + 20, s.y, 12, 0.3, 0.22, 1, 0.95, 0.85)
      F.Ring(s.x, s.y, RAD * 2.4, 0.5, 0.35, 1, 0.85, 0.55)
      for _ = 1, 7 do F.Dot({ x = s.x + R(-12, 12), y = s.y + R(-8, 6), vx = R(-8, 8), vy = R(25, 45), g = -8, size = R(1.4, 2.4), life = R(0.7, 1.1), add = true, delay = 0.35, r = 1, gg = 0.88, b = 0.6 }) end
    end
    ns:PlayGatherFx(quiet and "AidDoneQ" or "AidDone")
  end,
}
local AID_TAP = { "AidTapA", "AidTapB", "AidTapC" }
for k, b in ipairs(FA_F) do
  Beat(KIND["First Aid"], b, function(s)
    s.ties[#s.ties + 1] = GetTime()
    if s.loud then ns:PlayGatherFx(AID_TAP[k] .. s.loud) end
    Puff(s.x + 18, s.y + 8 - (k - 1) * 8)
  end)
  Beat(KIND["First Aid"], b, function(s) -- (heft: dust puffs off both sticks as it cinches)
    local y = s.y + 9 - (k - 1) * 9
    Puff(s.x - 16, y); Puff(s.x + 16, y)
  end, 0.05)
end

---------------------------------------------------------------------------
-- Smelting (a cast in the Mining window): "Glug + clatter + tink" (phase 2b K): the ring is a mould turning
-- clockwise under a hopper; molten metal pours from its spout, white-hot where it lands and cooling along the ring.
-- On each beat ore drops into the hopper with a splash and sparks, the mould lurches forward a chunk and a bright
-- wave runs back along the new metal. Made: the mould cracks away in pieces and the cast cools to copper
---------------------------------------------------------------------------
local B3 = { 0.25, 0.5, 0.75 }
local SM_BANDEL = {}
local SM_BANDS = { 0.06, 0.15, 0.26, 0.38 } -- (the cooling along the ring, in bands)
local ORE = { 0.42, 0.4, 0.38 }
local COPPER = { 0.78, 0.46, 0.2 }
local function SmFill(t, T) -- (smChunkFill: a slow turn; each beat lurches a fifth in .3 s with an overshoot)
  local v = 0.4 * clamp((t / T - 0.04) / 0.92)
  for _, b in ipairs(B3) do v = v + 0.2 * eBack(clamp((t - b * T) / 0.3)) end
  return math.min(1, v)
end
KIND.Smelting = {
  NoFill = true, Track = 0,
  Elements = { { "smMould", "CRTube", 7, false }, { "smGlow", "CRGlow", 8, true, true }, { "smB5", "CRTrack", 9, false, true },
    { "smB4", "CRTrack", 10, false, true }, { "smB3", "CRTrack", 11, false, true }, { "smB2", "CRTrack", 12, false, true },
    { "smB1", "CRTrack", 13, false, true }, { "smFlare", "CRTrack", 14, true, true } },
  Start = function(s) s.flashes, s.waves, s.splash = {}, {}, nil end,
  Beats = {},
  Draw = function(s, now, dt, f, t)
    local fd = Fade(s, now)
    if fd <= 0 then return end
    local d = s.madeAt and now - s.madeAt or -1
    local fill = d >= 0 and 1 or SmFill(t, s.T)
    local fl = Flare(s.flashes, now)
    local bands = SM_BANDEL; bands[1], bands[2], bands[3], bands[4] = EL.smB1, EL.smB2, EL.smB3, EL.smB4
    if d < 0 then
      EL.smMould:Part(1, 0.24, 0.22, 0.2, fd) -- the dark mould
      if fill > 0.002 then -- white-hot at the spout (the top), cooling along the ring
        for i, e in ipairs(SM_BANDS) do
          local mid = (i == 1 and 0 or SM_BANDS[i - 1]) + e
          local r, g, b = HeatCol(0.5 + 0.48 * clamp(1 - mid / 2 / 0.45))
          bands[i]:Part(math.min(fill, e), r, g, b, fd)
        end
        local r, g, b = HeatCol(0.5)
        EL.smB5:Part(fill, r, g, b, fd)
        r, g, b = HeatCol(0.98)
        EL.smGlow:Part(math.min(fill, 0.08), r, g, b, 0.3 * fd)
        if fl > 0.02 then r, g, b = HeatCol(0.8); EL.smFlare:Part(fill, r, g, b, 0.5 * fl * fd) end
      end
      for _, at in ipairs(s.waves) do -- a bright wave runs back along the new metal
        local u = (now - at) / 0.4
        if u >= 0 and u < 1 and u * 0.22 < fill then
          Dash(u * 0.22 - 0.025, u * 0.22 + 0.025, 7, 1, 1, 0.88, 0.9 * (1 - u) * fd, 5, true)
        end
      end
    else -- cracked out: it cools to copper, a wave coming round from the far end
      local wave = clamp((d - 0.1) / 0.6)
      EL.smB5:Part(1, COPPER[1], COPPER[2], COPPER[3], fd)
      if wave < 1 then
        local r, g, b = HeatCol(0.97)
        EL.smB1:Part(1 - wave, r, g, b, fd)
        EL.smGlow:Part(1 - wave, r, g, b, 0.3 * fd)
      end
    end
    -- the hopper over the top, its molten metal, the stream down to the mould
    if d < 0.4 then
      local ha = fd * (d >= 0 and 1 - d / 0.4 or 1)
      local hy = RAD + 9
      Tex(GLOW, 0, hy + 10, 36, 36, 0, 1, 0.6, 0.25, (0.2 + 0.5 * fl) * ha, -2, true)
      Tex(WHITE, 0, hy + 8.5, 18, 9, 0, 0.31, 0.27, 0.25, ha, 1)
      Tex(WHITE, 0, hy + 2, 6, 5, 0, 0.31, 0.27, 0.25, ha, 1)
      Tex(WHITE, 0, hy + 13, 18, 1.2, 0, 0.78, 0.7, 0.63, 0.75 * ha, 2)
      local r, g, b = HeatCol(0.9 + 0.08 * fl)
      Tex(CIRCLE, 0, hy + 12, 14, 3.4, 0, r, g, b, ha, 3)
      Tex(GLOW, 0, hy + 12, 22, 10, 0, r, g, b, (0.3 + 0.5 * fl) * ha, 4, true)
      if d < 0 and t / s.T > 0.04 and t / s.T < 0.96 then
        r, g, b = HeatCol(0.92)
        Tex(WHITE, 0, (hy - 3 + RAD) / 2, 8, hy - 3 - RAD, 0, r, g, b, 0.3 * ha, 4, true)
        Tex(WHITE, 0, (hy - 3 + RAD) / 2, 2.4 + 1.8 * fl, hy - 3 - RAD + 1, 0, r, g, b, ha, 5)
      end
      local sp = s.splash and now - s.splash or -1
      if sp >= 0 and sp < 0.35 then Tex(GLOW, 0, RAD + 21, 36, 36, 0, 1, 0.94, 0.78, (1 - sp / 0.35) * ha, 6, true) end
    end
  end,
  Payoff = function(s, quiet)
    local F = FxApi()
    if F then
      for k = 0, 9 do -- the mould cracks away in pieces
        local a = k / 10 * TAU
        F.Fx({ file = WHITE, x = s.x + math.cos(a) * (RAD + 1), y = s.y - math.sin(a) * (RAD + 1), w = 12, h = 5, life = 0.6, r = 0.24, gg = 0.22, b = 0.2,
          path = function(u) return math.cos(a) * 40 * u, -(math.sin(a) * 30 * u + 60 * u * u), 1, 1 - u, -(a + u * 3) end })
      end
      F.Glint(s.x, s.y + RAD, 20, 0.3, 0, 1, 0.95, 0.8)
      F.Glint(s.x + 4, s.y + 4, 14, 0.35, 0.75, 1, 0.85, 0.6)
    end
    Sparks(s.x, s.y + RAD, 8)
    ns:PlayGatherFx(quiet and "SmeltClatterTinkQ" or "SmeltClatterTink")
  end,
}
for k, b in ipairs(B3) do
  Beat(KIND.Smelting, b, function(s) -- the bellows pump: the hopper flares, embers
    s.flashes[#s.flashes + 1] = GetTime()
    Embers(s.x, s.y + RAD + 21, 6, 6)
  end, -0.18)
  Beat(KIND.Smelting, b, function(s) -- the ore drops in
    local F = FxApi()
    if not F then return end
    for j = 0, 2 do
      F.Fx({ file = CIRCLE, x = s.x + (j - 1) * 3.5, y = s.y + RAD + 21, w = 7.2, h = 6, life = 0.2, delay = j * 0.02, r = ORE[1], gg = ORE[2], b = ORE[3],
        path = function(u) return 0, 44 * (1 - u * u), 1, 1, j end })
    end
  end, -0.22)
  Beat(KIND.Smelting, b, function(s) -- it splashes in: the glug, sparks off the spout, the mould lurches
    if s.loud then ns:PlayGatherFx("SmeltGlug" .. k .. s.loud) end
    local now = GetTime()
    s.flashes[#s.flashes + 1] = now; s.flashes[#s.flashes + 1] = now
    s.splash = now
    s.waves[#s.waves + 1] = now
    local F = FxApi()
    if not F then return end
    local hx, hy = s.x, s.y + RAD + 21
    F.Glint(hx, hy, 16, 0.25, 0, 1, 0.9, 0.6)
    F.Ring(hx, hy - 1, 20, 0.3, 0, 1, 0.8, 0.45)
    for _ = 1, 14 do F.Dot({ x = hx + R(-4, 4), y = hy, vx = R(-60, 60), vy = R(70, 160), g = 420, size = R(1.8, 3.2), life = R(0.35, 0.6), add = true, r = 1, gg = R(0.55, 0.85), b = 0.25, fade = false }) end
  end)
end

---------------------------------------------------------------------------
-- Disenchanting (spell 13262, no window): "Burn away + embers + storm into implosion" (phase 2b H): violet fire
-- eats the item from its edges (an 8 x 8 grid of slices of its icon, each flaring violet as the burn passes, then
-- gone), ash flaking up; on each beat it burns a big chunk with a crackle, and embers off the burning edge are drawn
-- into the ring. Made: the embers lift off the ring and spiral in while what's left collapses to a bright point;
-- they meet in a pop (a shockwave, sparks) and the dust appears
---------------------------------------------------------------------------
local DE_F = { 0.3, 0.5, 0.7 }
local DCOL, DCOL_L = { 0.62, 0.5, 1 }, { 0.85, 0.78, 1 }
local DUST = "Interface\\Icons\\INV_Enchant_DustStrange"
local IC0, IC1 = 0.08, 0.92 -- (the icon's crop, as the ring's icon)
local function DeChunk(t, T)
  local v = 0.1 * clamp(t / (0.95 * T))
  for _, b in ipairs(DE_F) do v = v + 0.3 * eBack(clamp((t - b * T) / 0.3)) end
  return math.min(1, v)
end
local function Ember(s, F, life, delay)
  local a = R(0, TAU)
  local x0, y0 = math.cos(a) * 8, math.sin(a) * 8
  local px, py = At(clamp((s.f or 0) - R(0, 0.3)), RAD)
  F.Fx({ file = CIRCLE, x = s.x + x0, y = s.y + y0, size = 3.2, life = life, delay = delay, add = true, r = 1, gg = 0.75, b = 1,
    path = function(u) local e = eOut(u); return (px - x0) * e, (py - y0) * e + math.sin(math.pi * u) * 6, 1, 1 - u * 0.3 end })
  F.Glint(s.x + px, s.y + py, 6, 0.15, delay + life, DCOL_L[1], DCOL_L[2], DCOL_L[3])
end
KIND.Disenchanting = {
  HideIcon = true,
  Start = function(s)
    s.cells = {}
    for j = 0, 63 do
      local cx, cy = j % 8, math.floor(j / 8)
      local dist = math.sqrt((cx - 3.5) ^ 2 + (cy - 3.5) ^ 2)
      s.cells[j + 1] = { cx = cx, cy = cy, th = math.random() * 0.85 * 0.55 + (1 - dist / 5) * 0.45 }
    end
  end,
  Beats = {},
  Draw = function(s, now, dt, f, t)
    local fd = Fade(s, now)
    if fd <= 0 then return end
    s.f = f
    local d = s.madeAt and now - s.madeAt - 0.1 or -1 -- (the mockup counts its finale from .1 s after it's made)
    local p = s.madeAt and 1 or DeChunk(t, s.T)
    local cs, cw = 22 / 8, (IC1 - IC0) / 8
    local F = FxApi()
    for _, cl in ipairs(s.cells) do -- the item, burning away from its edges
      local x, y = -11 + (cl.cx + 0.5) * cs, 11 - (cl.cy + 0.5) * cs
      if p < cl.th then
        local l, tp = IC0 + cl.cx * cw, IC0 + cl.cy * cw
        Tex(s.iconFile, x, y, cs + 0.3, cs + 0.3, 0, 1, 1, 1, fd, 1, false, l, l + cw, tp, tp + cw)
      elseif p < cl.th + 0.08 then
        Tex(WHITE, x, y, cs + 0.3, cs + 0.3, 0, 0.85, 0.55, 1, 0.95 * fd, 2)
        if F then for _ = 1, Spawn(0.04, dt) do F.Dot({ x = s.x + x, y = s.y + y, vx = R(-10, 10), vy = R(20, 45), g = -8, size = R(1, 1.8), life = R(0.5, 0.9), r = 0.35, gg = 0.3, b = 0.4 }) end end
      end
    end
    Tex(GLOW, 0, 0, 40, 40, 0, DCOL[1], DCOL[2], DCOL[3], 0.25 * p * fd, 3, true)
    if not s.madeAt and F then -- embers drifting from the burning item into the ring
      for _ = 1, Spawn(0.3, dt) do
        local a = R(0, TAU)
        local x0, y0 = math.cos(a) * 9, math.sin(a) * 9
        local px, py = At(clamp(f - R(0, 0.25)), RAD)
        F.Dot({ x = s.x + x0, y = s.y + y0, vx = (px - x0) / 0.5, vy = (py - y0) / 0.5, size = 2.6, life = 0.5, add = true, r = 1, gg = 0.7, b = 1 })
      end
    end
    if d >= 0.3 then -- the dust appears where it was
      local u = eBack(clamp((d - 0.3) / 0.25))
      Tex(DUST, 0, 0, 22 * u, 22 * u, 0, 1, 1, 1, fd, 4, false, IC0, IC1, IC0, IC1)
    end
  end,
  Payoff = function(s, quiet)
    local F = FxApi()
    if F then
      for i = 1, 26 do -- the embers lift off the ring and spiral in
        local a0, spin, life = R(0, TAU), R(1.2, 2.2), R(0.35, 0.5)
        local c = i % 2 == 1 and DCOL_L or { 1, 0.75, 1 }
        F.Fx({ file = CIRCLE, x = s.x, y = s.y, size = 3.4, life = life, delay = R(0, 0.08), add = true, r = c[1], gg = c[2], b = c[3],
          path = function(u) local a, rr = a0 + spin * u, RAD * (1 - eIO(u)); return math.cos(a) * rr, -math.sin(a) * rr, 1, 1 - u * 0.4 end })
      end
      -- what's left collapses to a bright point
      F.Fx({ file = GLOW, x = s.x, y = s.y, size = 45, life = 0.38, add = true, r = 1, gg = 0.96, b = 1,
        path = function(u) return 0, 0, (16 * (1 - eIO(u)) + 6.5) / 22.5, 1 end })
      F.Glint(s.x, s.y, 20, 0.35, 0.42, 1, 0.9, 1)
      -- they meet: the pop
      F.Ring(s.x, s.y, RAD * 2.8, 0.4, 0.4, DCOL_L[1], DCOL_L[2], DCOL_L[3])
      F.Glint(s.x, s.y, 24, 0.3, 0.4, 1, 0.9, 1)
      for i = 1, 16 do
        local a, v = R(0, TAU), R(60, 150)
        local c = i % 2 == 1 and DCOL_L or { 1, 0.75, 1 }
        F.Dot({ x = s.x, y = s.y, vx = math.cos(a) * v, vy = math.sin(a) * v, g = 60, size = R(1.4, 2.4), life = R(0.35, 0.6), delay = 0.4, add = true, r = c[1], gg = c[2], b = c[3] })
      end
    end
    ns:PlayGatherFx(quiet and "DisStormPopQ" or "DisStormPop")
  end,
}
for _, b in ipairs(DE_F) do
  Beat(KIND.Disenchanting, b, function(s)
    if s.loud then ns:PlayGatherFx("DisCrackle" .. s.loud) end
    local F = FxApi()
    if not F then return end
    for i = 1, 10 do -- it flares
      local c = i % 2 == 0 and DCOL_L or { 1, 0.7, 0.9 }
      F.Dot({ x = s.x + R(-10, 10), y = s.y + R(-10, 10), vx = R(-20, 20), vy = R(30, 70), g = -10, size = R(1.4, 2.6), life = R(0.5, 0.8), add = true, r = c[1], gg = c[2], b = c[3] })
    end
    for j = 0, 7 do Ember(s, F, R(0.35, 0.55), j * 0.03) end -- a stream of embers into the ring
  end)
end

local COLOR = { Alchemy ={ 0.6, 0.35, 0.88, light = { 0.82, 0.66, 1 } }, -- (the mockup's #9a5ae0, #d0a8ff)
  Leatherworking = { 0.69, 0.48, 0.27, light = { 0.91, 0.75, 0.54 } }, -- (#b07a46, #e8c08a)
  Tailoring = { 0.85, 0.78, 0.63, light = { 1, 0.96, 0.85 } }, -- (#d8c8a0, #fff4d8)
  Engineering = { 0.63, 0.71, 0.78, light = { 0.88, 0.93, 0.97 } }, -- (#a0b4c8, #e0ecf8)
  Cooking = { 0.88, 0.63, 0.31, light = { 1, 0.85, 0.56 } }, -- (#e0a050, #ffd890)
  Enchanting = { 0.54, 0.42, 1, light = { 0.78, 0.69, 1 } }, -- (#8a6aff, #c8b0ff)
  Blacksmithing = COLOR_BS, -- (#e07a2a, #ffb070)
  ["First Aid"] = { 0.88, 0.35, 0.35, light = { 1, 0.69, 0.69 } }, -- (#e05a5a, #ffb0b0)
  Smelting = { 0.78, 0.46, 0.2, light = { 1, 0.8, 0.55 } },
  Disenchanting = { 0.62, 0.5, 1, light = { 0.85, 0.78, 1 } },
  other = { 1, 0.83, 0.42, light = { 1, 1, 1 } } }

---------------------------------------------------------------------------
-- The ring itself (ringBatch in the mockup), then the kind on top
---------------------------------------------------------------------------
function Stop() -- (declared above)
  st = nil
  if host then host:Hide() end
  HideBar(false)
end

local function Update(_, dt)
  if not st then Stop() return end
  local now = GetTime()
  local s = st
  local t = now - s.t0
  local made = s.madeAt ~= nil
  local mt = made and now - s.madeAt or 0
  if made and ((s.ending and mt > HOLD) or mt > 8) then Stop() return end
  -- a cast that never ended by an event we heard (a loading screen): the batch's safety ended it, or it ran long
  if not made and (s.ending or t > s.T + 3) then Stop() return end
  local f = made and 1 or clamp(t / s.T)
  if not made and s.kind.Fill then f = s.kind.Fill(f, s.T) end -- (a punchy fill: the kind's own curve)
  -- the beats, each once, at their moment of the cast
  local kind = s.kind
  while not made and s.sched[s.beat] and t >= s.sched[s.beat].time do
    local b = s.sched[s.beat]
    local x, y = At(math.min(1, b.at), RAD)
    b.fn(s, s.x + x, s.y + y)
    s.beat = s.beat + 1
  end
  Begin()
  local c = COLOR[s.name] or COLOR.other
  -- a Create All: the outer gold ring and the count
  if s.n and s.n > 1 then
    local done = math.min(s.n, s.done)
    EL.batchTrack:Part(1, 1, 1, 1, 0.12)
    EL.batchGlow:Part(done / s.n, GOLD[1], GOLD[2], GOLD[3], 0.35)
    EL.batch:Part(done / s.n, GOLD[1], GOLD[2], GOLD[3], 1)
    batchText:SetFormattedText("%d / %d", done, s.n)
    batchText:Show()
  else
    batchText:Hide()
  end
  -- the track and the fill in the profession's color, with a white head
  EL.track:Part(1, 1, 1, 1, kind.Track or 0.12)
  if not kind.NoFill then -- (a kind that fills the ring its own way draws it itself)
    EL.fillGlow:Part(f, c[1], c[2], c[3], 0.4)
    EL.fill:Part(f, c[1], c[2], c[3], 1)
  end
  if not made then
    if not kind.NoFill then -- the white head
      local hx, hy = At(f, RAD)
      Tex(GLOW, hx, hy, 16, 16, 0, c.light[1], c.light[2], c.light[3], 0.7, -4, true)
      Tex(CIRCLE, hx, hy, 6, 6, 0, 1, 1, 1, 1, -4)
    end
    timeText:SetFormattedText("%.1f", math.max(0, s.T - t))
    timeText:SetTextColor(1, 1, 1)
  else
    timeText:SetText(s.label or "")
    timeText:SetTextColor(s.qr or 1, s.qg or 1, s.qb or 1)
    if mt < 0.3 then EL.flash:Part(1, 1, 1, 1, 1 - mt / 0.3) end -- (the ring closing: a white flash)
  end
  s.iconDX, s.iconDY, s.iconSX, s.iconSY = 0, 0, 1, 1
  kind.Draw(s, now, dt, f, t)
  -- (a kind may move the item: Cooking tosses it)
  if s.iconDX ~= s.lastDX or s.iconDY ~= s.lastDY or s.iconSX ~= s.lastSX or s.iconSY ~= s.lastSY then
    s.lastDX, s.lastDY, s.lastSX, s.lastSY = s.iconDX, s.iconDY, s.iconSX, s.iconSY
    icon:ClearAllPoints(); icon:SetPoint("CENTER", host, "CENTER", s.iconDX, s.iconDY)
    iconBorder:ClearAllPoints(); iconBorder:SetPoint("CENTER", host, "CENTER", s.iconDX, s.iconDY)
    icon:SetSize(22 * s.iconSX, math.max(0.5, 22 * s.iconSY)); iconBorder:SetSize(24 * s.iconSX, math.max(0.5, 24 * s.iconSY))
  end
  Finish()
end

local function Create()
  host = CreateFrame("Frame", nil, UIParent)
  host:SetSize(1, 1)
  host:SetFrameStrata("HIGH")
  host:Hide()
  disk = host:CreateTexture(nil, "BACKGROUND")
  disk:SetTexture(CIRCLE)
  disk:SetVertexColor(0.024, 0.031, 0.047)
  disk:SetAlpha(0.95)
  disk:SetSize(2 * (RAD + 15), 2 * (RAD + 15))
  disk:SetPoint("CENTER")
  -- the rings, bottom to top (file, level, additive, and whether it shows parts: then it has halves)
  NewElement("batchGlow", "CRBatchGlow", 1, true, true)
  NewElement("batchTrack", "CRBatch", 2, false)
  NewElement("batch", "CRBatch", 3, false, true)
  NewElement("track", "CRTrack", 4, false)
  NewElement("fillGlow", "CRGlow", 5, true, true)
  NewElement("fill", "CRTrack", 6, false, true)
  NewElement("tube", "CRTube", 7, false)          -- (Alchemy: the glass tube and its edges)
  NewElement("edges", "CRTubeEdges", 8, false)
  NewElement("liqGlow", "CRGlow", 9, true, true)
  NewElement("liquid", "CRLiquid", 10, false, true)
  NewElement("high", "CRHigh", 11, false, true)
  NewElement("flash", "CRFlash", 12, false)
  NewElement("madeGlow", "CRGlow", 13, true)
  NewElement("madeRing", "CRFlash", 14, false)
  for _, k in pairs(KIND) do -- (each profession's own rings)
    for _, e in ipairs(k.Elements or {}) do NewElement(e[1], e[2], e[3], e[4], e[5]) end
  end
  top = CreateFrame("Frame", nil, host) -- the icon, the texts, the small shapes: over every ring
  top:SetSize(1, 1)
  top:SetPoint("CENTER")
  top:SetFrameLevel(host:GetFrameLevel() + 50)
  icon = top:CreateTexture(nil, "OVERLAY")
  icon:SetSize(22, 22)
  icon:SetPoint("CENTER")
  icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  iconBorder = top:CreateTexture(nil, "OVERLAY", nil, 1)
  iconBorder:SetTexture(BORDER)
  iconBorder:SetSize(24, 24)
  iconBorder:SetPoint("CENTER")
  timeText = top:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  timeText:SetPoint("CENTER", host, "CENTER", 0, -(RAD + 22))
  batchText = top:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  batchText:SetPoint("CENTER", host, "CENTER", 0, -(RAD + 36))
  batchText:SetTextColor(GOLD[1], GOLD[2], GOLD[3])
  host:SetScript("OnUpdate", Update)
end

ns.CraftRing = {}
-- Does this profession play on the ring?
function ns.CraftRing.Has(name) return KIND[name] ~= nil end
-- A cast started: item i of n (n nil or 1: a single craft); loud: "" full, "Q" quiet, false silent
function ns.CraftRing.Start(name, T, iconFile, loud, i, n, label)
  if not KIND[name] then return false end
  if not host then Create() end
  local x, y = Spot()
  st = { name = name, kind = KIND[name], t0 = GetTime(), T = T, loud = loud, n = n, done = (i or 1) - 1, beat = 1,
    label = label, x = x, y = y, sched = {} }
  for _, b in ipairs(KIND[name].Beats) do -- (this cast's beat times, in seconds)
    st.sched[#st.sched + 1] = { at = b.at, fn = b.fn, time = b.when and b.when(T) or b.at * T + (b.sec or 0) }
  end
  table.sort(st.sched, function(a, b) return a.time < b.time end)
  host:ClearAllPoints()
  host:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x, y)
  icon:SetTexture(iconFile or 134400) -- (the question mark when the recipe's icon is unknown)
  icon:SetAlpha(KIND[name].HideIcon and 0 or 1) -- (Disenchanting burns the item away in pieces: its own slices)
  st.iconFile = iconFile or 134400
  KIND[name].Start(st)
  HideBar(true)
  host:Show()
  return true
end
-- The item was made: the ring closes (quiet: from the 4th item of a Create All)
-- Disenchanting: the item became known just after the cast started (its lock came second)
function ns.CraftRing.SetItem(iconFile, label)
  if not st or st.name ~= "Disenchanting" or st.madeAt or not iconFile then return end
  st.iconFile = iconFile
  icon:SetTexture(iconFile)
  if label then st.label = label end
end
function ns.CraftRing.Done(quiet, done, label)
  if not st or st.madeAt then return end
  -- (a beat due right at the cast's end, e.g. Cooking's last landing: the made event can come a frame before it)
  while st.sched[st.beat] and st.sched[st.beat].time <= st.T + 0.05 do
    local b = st.sched[st.beat]
    local x, y = At(math.min(1, b.at), RAD)
    b.fn(st, st.x + x, st.y + y)
    st.beat = st.beat + 1
  end
  st.madeAt = GetTime()
  st.done = done or st.done + 1
  if label then st.label = label end
  st.kind.Payoff(st, quiet)
  ns.CraftFx.Ring(st.x, st.y, 2 * RAD, 0.5, 0, 1, 1, 1)
end
-- The batch is over: the made ring stays its moment, then goes
function ns.CraftRing.Finish() if st then st.ending = true end end
-- The cast was cancelled: the ring goes now
function ns.CraftRing.Cancel() if st and not st.madeAt then Stop() end end
