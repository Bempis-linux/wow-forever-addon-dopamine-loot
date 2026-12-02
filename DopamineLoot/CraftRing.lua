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
local SEG = 48          -- segments in a full circle
local HOLD = 0.9        -- the made ring stays this long after the batch's last item
local TAU = math.pi * 2
local GOLD = { 1, 0.83, 0.42 } -- (the style guide's accent #ffd36a)

local host, top, disk, icon, iconBorder, timeText, batchText
local lines, nLine = {}, 0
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
---------------------------------------------------------------------------
local function Line()
  nLine = nLine + 1
  local l = lines[nLine]
  if not l then l = top:CreateLine(nil, "ARTWORK"); l:SetTexture(WHITE); lines[nLine] = l end
  return l
end
-- An arc from f0 to f1 (fractions of the circle) at radius rr, w thick
local function Arc(rr, f0, f1, w, r, g, b, a, sub, add)
  if f1 <= f0 or a <= 0.004 then return end
  local n = math.max(1, math.ceil((f1 - f0) * SEG))
  local px, py = At(f0, rr)
  for i = 1, n do
    local x, y = At(f0 + (f1 - f0) * i / n, rr)
    local l = Line()
    l:SetDrawLayer("ARTWORK", sub or 0)
    l:SetThickness(w)
    l:SetStartPoint("CENTER", host, px, py)
    l:SetEndPoint("CENTER", host, x, y)
    l:SetVertexColor(r, g, b)
    l:SetAlpha(math.min(1, a))
    l:SetBlendMode(add and "ADD" or "BLEND")
    l:Show()
    px, py = x, y
  end
end
local function Tex(file, x, y, w, h, rot, r, g, b, a, sub, add)
  if a <= 0.004 then return end
  nTex = nTex + 1
  local t = texs[nTex]
  if not t then t = top:CreateTexture(nil, "ARTWORK"); texs[nTex] = t end
  t:SetTexture(file)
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
local function Begin() nLine, nTex = 0, 0 end

-- The rings themselves are smooth textures (tools/gen_textures.lua, CR*: one per radius and width, all shown SIZE px):
-- a whole ring is the texture; a part of one, from the top clockwise, is the same texture through a cooldown swipe
-- (reversed: it covers the elapsed part). If this client can't do the swipe, the parts fall back to line segments.
-- Each element has its own frame level (lvl), so they stack as the mockup draws them.
local SIZE = 2 * (RAD + 15)
local BIG = 100000 -- (a swipe's duration: set back by f * BIG it shows f, and doesn't move noticeably)
local EL, ELS = {}, {}
local swipeOK = true
local Element = {}
Element.__index = Element
local function NewElement(key, file, lvl, add, rr, w)
  local h = CreateFrame("Frame", nil, host)
  h:SetSize(SIZE, SIZE)
  h:SetPoint("CENTER")
  h:SetFrameLevel(host:GetFrameLevel() + lvl)
  local e = setmetatable({ h = h, rr = rr, w = w, add = add, used = false, shown = false, cdOn = false }, Element)
  e.t = h:CreateTexture(nil, "ARTWORK")
  e.t:SetAllPoints()
  e.t:SetTexture(MEDIA .. file .. ".tga")
  e.t:SetBlendMode(add and "ADD" or "BLEND")
  e.t:Hide()
  if swipeOK then
    local ok, cd = pcall(function()
      local c = CreateFrame("Cooldown", nil, h)
      c:SetAllPoints()
      c:SetSwipeTexture(MEDIA .. file .. ".tga", 1, 1, 1, 1)
      c:SetDrawEdge(false)
      c:SetDrawBling(false)
      c:SetReverse(true)
      c:SetHideCountdownNumbers(true)
      c.noCooldownCount = true -- (OmniCC and the like: no numbers on it)
      c:Hide()
      return c
    end)
    if ok then e.cd = cd else swipeOK = false end
  end
  EL[key] = e
  ELS[#ELS + 1] = e
end
-- Shows the ring from the top to f (0..1) in this color
function Element:Part(f, r, g, b, a)
  if f <= 0.001 or a <= 0.004 then return end
  a = math.min(1, a)
  self.used = true
  if f >= 0.999 then
    self.t:SetVertexColor(r, g, b)
    self.t:SetAlpha(a)
    if not self.shown then self.t:Show(); self.shown = true end
    if self.cdOn then self.cd:Hide(); self.cdOn = false end
    return
  end
  if self.shown then self.t:Hide(); self.shown = false end
  if self.cd and swipeOK then
    self.cd:SetSwipeColor(r, g, b, a)
    self.cd:SetCooldown(GetTime() - f * BIG, BIG)
    if not self.cdOn then self.cd:Show(); self.cdOn = true end
  else
    Arc(self.rr, 0, f, self.w, r, g, b, a, 0, self.add)
  end
end
local function Finish()
  for i = nLine + 1, #lines do lines[i]:Hide() end
  for i = nTex + 1, #texs do texs[i]:Hide() end
  for _, e in ipairs(ELS) do
    if not e.used then
      if e.shown then e.t:Hide(); e.shown = false end
      if e.cdOn then e.cd:Hide(); e.cdOn = false end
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

local COLOR = { Alchemy = { 0.6, 0.35, 0.88, light = { 0.82, 0.66, 1 } }, -- (the mockup's #9a5ae0, #d0a8ff)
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
  -- the beats, each once, at their moment of the cast
  local kind = s.kind
  while not made and kind.Beats[s.beat] and t >= kind.Beats[s.beat].at * s.T do
    local x, y = At(kind.Beats[s.beat].at, RAD)
    kind.Beats[s.beat].fn(s, s.x + x, s.y + y)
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
  EL.track:Part(1, 1, 1, 1, 0.12)
  EL.fillGlow:Part(f, c[1], c[2], c[3], 0.4)
  EL.fill:Part(f, c[1], c[2], c[3], 1)
  if not made then
    local hx, hy = At(f, RAD)
    Tex(GLOW, hx, hy, 16, 16, 0, c.light[1], c.light[2], c.light[3], 0.7, -4, true)
    Tex(CIRCLE, hx, hy, 6, 6, 0, 1, 1, 1, 1, -4)
    timeText:SetFormattedText("%.1f", math.max(0, s.T - t))
    timeText:SetTextColor(1, 1, 1)
  else
    timeText:SetText(s.label or "")
    timeText:SetTextColor(s.qr or 1, s.qg or 1, s.qb or 1)
    if mt < 0.3 then EL.flash:Part(1, 1, 1, 1, 1 - mt / 0.3) end -- (the ring closing: a white flash)
  end
  kind.Draw(s, now, dt, f, t)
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
  -- the rings, bottom to top (file, level, additive, then the radius and width for the line fallback)
  NewElement("batchGlow", "CRBatchGlow", 1, true, RAD + 9, 6)
  NewElement("batchTrack", "CRBatch", 2, false, RAD + 9, 2.5)
  NewElement("batch", "CRBatch", 3, false, RAD + 9, 2.5)
  NewElement("track", "CRTrack", 4, false, RAD, 5)
  NewElement("fillGlow", "CRGlow", 5, true, RAD, 11)
  NewElement("fill", "CRTrack", 6, false, RAD, 5)
  NewElement("tube", "CRTube", 7, false, RAD, 11)          -- (Alchemy: the glass tube and its edges)
  NewElement("edges", "CRTubeEdges", 8, false, RAD, 1)
  NewElement("liqGlow", "CRGlow", 9, true, RAD, 14)
  NewElement("liquid", "CRLiquid", 10, false, RAD, 8)
  NewElement("high", "CRHigh", 11, false, RAD - 2.5, 1.2)
  NewElement("flash", "CRFlash", 12, false, RAD, 7)
  NewElement("madeGlow", "CRGlow", 13, true, RAD, 16)
  NewElement("madeRing", "CRFlash", 14, false, RAD, 6)
  top = CreateFrame("Frame", nil, host) -- the icon, the texts, the small shapes: over every ring
  top:SetSize(1, 1)
  top:SetPoint("CENTER")
  top:SetFrameLevel(host:GetFrameLevel() + 16)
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
    label = label, x = x, y = y }
  host:ClearAllPoints()
  host:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x, y)
  icon:SetTexture(iconFile or 134400) -- (the question mark when the recipe's icon is unknown)
  KIND[name].Start(st)
  HideBar(true)
  host:Show()
  return true
end
-- The item was made: the ring closes (quiet: from the 4th item of a Create All)
function ns.CraftRing.Done(quiet, done, label)
  if not st or st.madeAt then return end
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
