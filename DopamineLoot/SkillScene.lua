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
  t:SetTexture(file)
  t:SetDrawLayer("ARTWORK", sub or 0)
  t:ClearAllPoints()
  t:SetPoint("CENTER", host, "LEFT", x, y)
  t:SetSize(math.max(0.1, w), math.max(0.1, h))
  t:SetRotation(rot or 0)
  t:SetVertexColor(r, g, b)
  t:SetAlpha(math.min(1, a))
  t:SetBlendMode(add and "ADD" or "BLEND")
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
local function Finish()
  for i = nTex + 1, #texs do texs[i]:Hide() end
  for i = ncTex + 1, #ctexs do ctexs[i]:Hide() end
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
  nTex, ncTex = 0, 0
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
