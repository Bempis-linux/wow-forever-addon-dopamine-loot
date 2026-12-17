-- Dopamine Loot: a kill crossing a 10% mark (1.5.0, part 1e), on the XP bar module and the light kit. The lock:
-- docs/mockups/xp-tenth.html, D Spark curtain (plain), sound Ember, ripple line Raised soft (recipe in docs/leveling.md):
-- the crossing lands with a thud and a flash at the mark, a wall of sparks shoots up off the whole finished part rippling
-- from the mark back to the bar's start (tallest at the mark), a soft line of light riding the ripple's front just above
-- the bar; the sparks hang and patter back down onto the bar (~8 soft landing drops). Kills only: a quest's turn-in is its
-- own reward, a discovery is quiet. It starts when the fill passes the mark (after the kill's star lands).
-- Sizes are the page's px times S; BIG is the page's own enlargement (as the user saw it), kept.
local _, ns = ...
local X = ns.XPBar
local K = ns.XPKit
local D = X.D
local clamp, lerp, rnd = K.clamp, K.lerp, K.rnd
local T = {}
ns.XPTenth = T

local BIG = 1.35
local chord = 0 -- the hit's chord alternates G and F

-- colors 0-255 for the gradients (purple, or rested blue)
local COL = {
  normal = { line0 = { 245, 238, 255 }, line1 = { 222, 200, 255 }, line2 = { 208, 169, 255 }, sheet0 = { 222, 200, 255 }, sheet1 = { 208, 169, 255 }, halo = { 243 / 255, 235 / 255, 1 }, xpl = { 208 / 255, 169 / 255, 1 } },
  rested = { line0 = { 238, 244, 255 }, line1 = { 200, 218, 255 }, line2 = { 169, 200, 255 }, sheet0 = { 200, 218, 255 }, sheet1 = { 169, 200, 255 }, halo = { 235, 242, 255 }, xpl = { 169 / 255, 200 / 255, 1 } },
}
COL.rested.halo = { 235 / 255, 242 / 255, 1 }
local function Stops(c)
  c.LINE = { 0, c.line0[1], c.line0[2], c.line0[3], 0.9, 0.25, c.line1[1], c.line1[2], c.line1[3], 0.5, 1, c.line2[1], c.line2[2], c.line2[3], 0 }
  c.UP = { 0, c.sheet0[1], c.sheet0[2], c.sheet0[3], 1, 1, c.sheet1[1], c.sheet1[2], c.sheet1[3], 0 }   -- bright at the bar, fading up
  c.DOWN = { 0, c.sheet1[1], c.sheet1[2], c.sheet1[3], 0, 1, c.sheet0[1], c.sheet0[2], c.sheet0[3], 1 } -- (flipped: the bar is above)
end
Stops(COL.normal); Stops(COL.rested)
local PROF = { 0.15, 0.4, 0.8, 1, 0.8, 0.4, 0.15 }

local function Update(tk, edt, dt)
  local g = X.Geo()
  if not g then return true end
  K.Frame(g)
  local S = K.S
  if not tk.go then -- waiting for the fill to pass the mark
    tk.wait = tk.wait + dt
    if tk.wait > 6 then return true end
    local sh = X.Shown()
    if not sh or sh < tk.mark - 1e-6 then return end
    tk.go = true
  end
  local C = X.Pal() == X.PALS.rested and COL.rested or COL.normal
  tk.t = tk.t + edt
  local t = tk.t
  local mx, top, cy = g.L + g.W * tk.frac, K.Y(0), K.Y(6)
  local span = mx - g.L - 4 * S
  local rip = 0.5
  if not tk.cols then
    local n = math.floor(clamp(span / (6 * S), 20, 100) + 0.5)
    tk.cols, tk.cw = {}, span / n
    for i = 0, n - 1 do
      local d = i / (n - 1)
      local x0 = mx - 2 * S - d * span
      tk.cols[#tk.cols + 1] = { x0 = x0, x = x0 + rnd(-1.2, 1.2) * S, at = 0.04 + (mx - 2 * S - x0) / span * rip, h = lerp(1, 0.4, d) * rnd(0.8, 1.1), y = K.Y(-1), st = 0 }
    end
    tk.li, tk.lands = 0, 0
  end
  -- the hit at the mark
  if not tk.hit then
    tk.hit = true
    X.Freeze(0.05)
    K.Play("X10H" .. chord); chord = 1 - chord
    if ns.XPRest then ns.XPRest.TenthEmbers(mx) end -- (rested: blue embers rise off the curtain)
  end
  D.mode = "ADD"
  if t < 0.12 then K.Glow(mx, cy, 22 * BIG * S, C.halo, 0.8 * (1 - t / 0.12), 4) end
  -- the ripple's front: a soft line of light lifted just above the bar, trailing back toward the mark
  local rf = clamp((t - 0.04) / rip)
  local fx = lerp(mx, g.L + 3 * S, rf)
  if rf < 1 then
    local fade = rf > 0.85 and (1 - rf) / 0.15 or 1
    local len, y0 = 70 * BIG * S, K.Y(-4 * BIG)
    for k = 1, 7 do
      local ya, yb = K.Y(-4 * BIG + (k - 4) * BIG * 0.8), K.Y(-4 * BIG + (k - 3) * BIG * 0.8)
      D.HGrad("top", fx, fx + len, math.min(ya, yb), math.max(ya, yb), C.LINE, nil, nil, PROF[k] * fade, 3)
    end
    K.Glow(fx, y0, 8 * BIG * S, C.halo, 0.45 * fade, 4)
  end
  -- the curtain: a sheet of light rising off the finished part behind the sparks
  for _, c in ipairs(tk.cols) do
    local s = t - c.at
    if s >= 0 and s <= 0.55 then
      local up = K.eOut(clamp(s / 0.18))
      local a = (s < 0.18 and 1 or 1 - (s - 0.18) / 0.37) * 0.5 * math.min(1, c.h)
      local hh, w = 22 * BIG * c.h * up, tk.cw + 0.6 * S
      local ya, yb = K.Y(-hh), top
      if K.V == 1 then D.VGrad("top", yb, ya, c.x0 - w / 2, c.x0 + w / 2, C.UP, a, 2)
      else D.VGrad("top", ya, yb, c.x0 - w / 2, c.x0 + w / 2, C.DOWN, a, 2) end
    end
  end
  -- the sparks: shot up, hanging, falling back onto the bar
  local alive = rf < 1
  local land = K.Y(-1)
  local grav = 560 * S
  for _, c in ipairs(tk.cols) do
    if t < c.at then alive = true
    elseif c.st ~= 3 then
      alive = true
      if c.st == 0 then c.st = 1; c.vy = math.sqrt(2 * 560 * 24 * BIG * c.h) * S; c.vx = rnd(-12, 12) * S end -- (up, toward the screen's top: c.vy > 0 away from the bar)
      if c.st == 1 then
        c.vy = c.vy - grav * dt
        c.x = c.x + c.vx * dt
        c.y = c.y + c.vy * dt * K.V
        if c.vy < 0 and (c.y - land) * K.V <= 0 then
          c.y, c.st, c.la = land, 2, 0
          c.tick = tk.li % math.max(1, math.floor(#tk.cols / 8 + 0.5)) == 0
          tk.li = tk.li + 1
          if c.tick then K.Play("X10L" .. (tk.lands % 8)); tk.lands = tk.lands + 1 end
        end
      end
      if c.st == 1 and c.vy > 60 * S then
        local L = math.min(14 * BIG * S, c.vy * 0.045)
        local tx, ty = c.x - c.vx * 0.02, c.y - L * K.V
        D.Line(tx, ty, c.x, c.y, 2.2 * S * 2.4, C.xpl[1], C.xpl[2], C.xpl[3], 0.4, "XPTail", 3)
        D.Line(tx, ty, c.x, c.y, 2.2 * S, 1, 1, 1, 0.95, "XPTail", 4)
      elseif c.st == 1 then
        local tw = 0.6 + 0.4 * math.sin(t * 40 + c.x)
        K.Glow(c.x, c.y, (1.6 * BIG * tw + 7) * S, C.xpl, 0.5, 3)
        D.Dot("top", c.x, c.y, 1.6 * BIG * tw * S, 1, 1, 1, 1, 5)
      else
        c.la = c.la + dt
        local a = 1 - c.la / 0.25
        if a <= 0 then c.st = 3
        elseif c.tick then
          K.Glow(c.x, top, 7 * BIG * a * S, C.halo, 0.6 * a, 4)
          local y1 = K.Y(-2)
          D.Rect("top", c.x - 6 * a * S, math.min(top, y1), c.x + 6 * a * S, math.max(top, y1), 1, 1, 1, a, 5)
        else
          local y1 = K.Y(-1.5)
          D.Rect("top", c.x - 2 * a * S, math.min(top, y1), c.x + 2 * a * S, math.max(top, y1), 1, 1, 1, a * 0.6, 5)
        end
      end
    end
  end
  D.mode = "BLEND"
  return not alive and t > 0.3
end

-- A kill's gain from -> to (positions: level + fraction): one 10% scene at the furthest mark it crosses. A kill that
-- crosses several (a low level: one kill can be 20%+) plays it once; a kill that ends the level plays none (the
-- level-up is its own moment)
local lastMark
function T.Watch(from, to)
  if ns.settings.noXP10 then return end
  local i0, i1 = math.floor(from * 10 + 1e-6) + 1, math.floor(to * 10 + 1e-6)
  if i1 < i0 then return end
  if math.floor(to + 1e-6) > math.floor(from + 1e-6) then return end -- crosses the level's end
  if i1 % 10 == 0 then i1 = i1 - 1 end
  if i1 < i0 then return end
  local now = GetTime()
  if lastMark and lastMark[1] == i1 and now - lastMark[2] < 3 then return end -- (the same mark twice: once)
  lastMark = { i1, now }
  local mark = i1 / 10
  X.Run({ t = 0, wait = 0, mark = mark - 1e-6, frac = mark - math.floor(mark + 1e-6), update = Update })
end
