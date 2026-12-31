-- Dopamine Loot: the XP light kit (1.5.0), shared by every XP effect after the kill's star: the mockups' additive light
-- (lglow, lspark, lstreak, lglint) and their particles (lp: spark, flash, glint, ember), drawn each frame through
-- XPBar.D. Pages: docs/mockups/xp-quests-r17.html and the later XP pages (same kit).
-- Coordinates: the scenes work in game units (UIParent, y up); mockup px are times S (the bar's height / 12). The
-- mockups' y runs down from the bar's top (b.y); K.Y(rel) turns "rel px below the bar's top" into a game y, mirrored
-- when the XP bar sits in the top half of the screen (the flip: what went up goes down; the user, 2026-12-10).
local _, ns = ...
local PlaySoundFile = ns.PlayFile
local UIParent = ns.Stage("xp") -- (the whole screen, or a preview box: Core.lua)
local X = ns.XPBar
local D = X.D
local K = {}
ns.XPKit = K

local function clamp(v, a, b) a = a or 0; b = b or 1; return v < a and a or (v > b and b or v) end
local function lerp(a, b, u) return a + (b - a) * u end
local function rnd(a, b) return a + math.random() * (b - a) end
K.clamp, K.lerp, K.rnd = clamp, lerp, rnd
function K.eOut(t) return 1 - (1 - t) ^ 3 end
function K.eIn(t) return t * t * t end
function K.eInOut(t) return t < 0.5 and 4 * t * t * t or 1 - (-2 * t + 2) ^ 3 / 2 end
function K.eBack(t) return 1 + 2.7 * (t - 1) ^ 3 + 1.7 * (t - 1) ^ 2 end
function K.semi(n) return 2 ^ (n / 12) end

-- the light colors (0-1): CB the soft color, CL the pale one, CW white; purple, or rested blue (XPBar.Pal)
K.CW = { 1, 1, 1 }
local PURPLE = { CB = { 191 / 255, 140 / 255, 1 }, CL = { 226 / 255, 205 / 255, 1 } }
local BLUE = { CB = { 140 / 255, 180 / 255, 1 }, CL = { 205 / 255, 222 / 255, 1 } }

-- once per frame, before drawing: the bar, the scale, the flip, the colors
function K.Frame(g)
  K.g, K.S = g, g.S
  K.V = (g.cy > UIParent:GetHeight() / 2) and -1 or 1
  local c = X.Pal() == X.PALS.rested and BLUE or PURPLE
  K.CB, K.CL = c.CB, c.CL
end
-- the mockup's y (px below the bar's top; negative = above it) as a game y
function K.Y(rel) local g = K.g; if K.V == 1 then return g.T - rel * K.S end return g.B + rel * K.S end
-- the bar's outer edge (where "above the bar" starts) and the far one
function K.Top() return K.V == 1 and K.g.T or K.g.B end

---------------------------------------------------------------------------
-- The light helpers (additive)
---------------------------------------------------------------------------
local function Glow(x, y, r, c, a, sub)
  if a <= 0.004 or r <= 0.2 then return end
  D.SoftGlow("top", x, y, r, c[1], c[2], c[3], math.min(1, a / 0.9), sub or 3) -- (small ones: small soft art)
end
K.Glow = Glow
function K.Spark(x, y, s, a, c) Glow(x, y, s * 3.4, c or K.CB, a * 0.5, 3); Glow(x, y, s * 1.2, K.CW, a, 4) end
function K.Streak(x0, y0, x1, y1, w, a, c)
  if a <= 0.004 then return end
  c = c or K.CB
  D.Line(x0, y0, x1, y1, w, c[1], c[2], c[3], math.min(1, a * 0.55), "XPTail", 2)
  D.Line(x0, y0, x1, y1, w * 0.38, 1, 1, 1, math.min(1, a), "XPTail", 3)
end
-- a streak no longer than L (game units), ending at x, y
function K.Cap(x0, y0, x, y, w, a, L)
  local dx, dy = x0 - x, y0 - y
  local d = math.sqrt(dx * dx + dy * dy)
  if d > L then x0, y0 = x + dx * L / d, y + dy * L / d end
  K.Streak(x0, y0, x, y, w, a)
end
function K.Glint(x, y, s, rot, a)
  if a <= 0.004 or s <= 0.5 then return end
  Glow(x, y, s * 0.7, K.CB, a * 0.6, 4)
  D.TexRot("top", "XPGlint", x, y, s * 2, rot, 1, 1, 1, math.min(1, a), 5)
end

---------------------------------------------------------------------------
-- Particles (the mockups' lp): o = { kind, x, y, vx, vy, g, drag, s, life, delay, maxL, land, rgb, a, rot, tw };
-- K.P takes mockup units (px, px/s, y down) and turns them into game units here
---------------------------------------------------------------------------
local LP, spare = {}, {}
function K.P(kind, x, y, o)
  local S, V = K.S, K.V
  local p = table.remove(spare) or {}
  p.kind, p.x, p.y = kind, x, y
  p.vx, p.vy = (o.vx or 0) * S, -(o.vy or 0) * S * V
  p.g = -(o.g or 0) * S * V
  p.drag, p.s, p.life, p.delay = o.drag or 0, (o.s or 2) * S, o.life or 0.6, o.delay or 0
  p.maxL = (o.maxL or 26) * S
  p.land = o.land and K.Y(o.land) or nil -- (mockup rel px below the bar's top)
  p.V = V
  p.rgb, p.a, p.age = o.rgb, o.a or 1, 0
  p.rot, p.tw = o.rot or rnd(-0.4, 0.4), rnd(0, 6.28)
  LP[#LP + 1] = p
  X.Wake()
  return p
end
function K.Alive() return #LP > 0 end
function K.Clear() for i = #LP, 1, -1 do spare[#spare + 1] = LP[i]; LP[i] = nil end end

local function DrawLP(dt)
  if #LP == 0 or not K.g then return end
  D.mode = "ADD"
  for i = #LP, 1, -1 do
    local p = LP[i]
    local dead
    if p.delay > 0 then p.delay = p.delay - dt
    else
      p.age = p.age + dt
      local d = math.exp(-p.drag * dt)
      p.vx = p.vx * d; p.vy = p.vy * d + p.g * dt
      p.x = p.x + p.vx * dt; p.y = p.y + p.vy * dt
      -- landing: falling back onto the bar (toward it, past the line)
      if p.land and p.vy * p.V < 0 and (p.y - p.land) * p.V <= 0 then dead = true end
      if p.age >= p.life then dead = true end
      if not dead then
        local k = clamp(p.age / p.life)
        local c = p.rgb or K.CB
        if p.kind == "spark" then
          local sp = math.sqrt(p.vx * p.vx + p.vy * p.vy)
          local L, a = math.min(p.maxL, sp * 0.04), 1 - k * k
          if L > 1.5 * K.S then K.Streak(p.x - p.vx / sp * L, p.y - p.vy / sp * L, p.x, p.y, p.s * 1.5, a * 0.8, c) end
          K.Spark(p.x, p.y, p.s * (1 - k * 0.5), a, c)
        elseif p.kind == "ember" then
          K.Spark(p.x, p.y, p.s, (1 - k) * (0.55 + 0.45 * math.sin(p.age * 34 + p.tw)), c)
        elseif p.kind == "glint" then
          local u = clamp(p.age / (p.life * 0.3))
          local sc = u < 1 and math.max(0, K.eBack(u)) or 1
          K.Glint(p.x, p.y, p.s * sc * (1 - clamp((k - 0.55) / 0.45)), p.rot + p.age * 1.6, 1 - clamp((k - 0.5) / 0.5))
        elseif p.kind == "flash" then
          Glow(p.x, p.y, p.s * (0.35 + 0.65 * K.eOut(clamp(k * 3))), p.rgb or K.CW, (1 - k) ^ 2 * p.a, 3)
        end
      end
    end
    if dead then table.remove(LP, i); spare[#spare + 1] = p end
  end
  D.mode = "BLEND"
end

-- the kit draws after the scenes each frame and keeps the driver awake while particles fly
X.extras = X.extras or {}
X.extras[#X.extras + 1] = { draw = function(dt, g) K.Frame(g); DrawLP(dt) end, alive = K.Alive, stop = K.Clear }

---------------------------------------------------------------------------
-- Sound: one file per level and pitch (the game can't set a sound's volume or pitch)
---------------------------------------------------------------------------
local MEDIA = "Interface\\AddOns\\DopamineLoot\\Media\\"
function K.Play(name)
  if ns.settings.noSound then return end
  local _, h = PlaySoundFile(MEDIA .. name .. ".ogg", ns.settings.soundChannel or "SFX")
  return h -- (the handle, for StopSound)
end
