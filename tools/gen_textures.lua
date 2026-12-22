-- Generates Dopamine Loot's popup art into DopamineLoot/Media/ as uncompressed 32-bit TGAs: white with
-- alpha, tinted in game with SetVertexColor (the item's quality color). Original, deterministic art.
-- Run with the language server's Lua (wow-preflight finds it):
--   lua-language-server.exe tools/gen_textures.lua      (writes into DopamineLoot/Media/)
--   Glow      soft round light (style A "Relic")
--   Banner    a band fading to nothing at both ends, bright edge lines (style D "Banner")
--   Cone, Disc   beam v2: a light cone and the glowing floor disc
--   Mote      a small soft spark (rising motes, sparkle bursts)
--   Wave      a thin glowing ring that expands (legendary shockwave)
--   Diamond, DiamondEdge, Shine   banner v2: the emblem behind the item and the shine sweep
--   Pillar, Vignette   loot rain: the light pillar over resting Rare+, the Epic screen-edge pulse
--   Circle, Ring, Pill, PillRim   Achievement (the Capsule); Runes   Rune decode
--   SlantBlock, SlantRim   Splash: the item-level block, leaning like the banner's slash
--   Chest*, Pouch*, Rays   deprecated chest show (written to deprecated/chest-show/Media/)
local root = (arg and arg[0] or ""):match("^(.-)tools[/\\]") or ""
local DIR = root .. "DopamineLoot/Media/"

local function Canvas(w, h) return { w = w, h = h, a = {} } end

-- fn(u, v) -> alpha, with u, v in 0..1 and v = 0 at the BOTTOM
local function Fill(c, fn)
  for y = 0, c.h - 1 do
    for x = 0, c.w - 1 do
      local u, v = (x + 0.5) / c.w, 1 - (y + 0.5) / c.h
      c.a[y * c.w + x] = math.max(0, math.min(1, fn(u, v)))
    end
  end
  return c
end

local function Write(name, c)
  local f = assert(io.open(DIR .. name .. ".tga", "wb"))
  f:write(string.char(0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    c.w % 256, math.floor(c.w / 256), c.h % 256, math.floor(c.h / 256), 32, 0x28)) -- top-left origin
  for y = 0, c.h - 1 do
    local row = {}
    for x = 0, c.w - 1 do
      row[x + 1] = string.char(255, 255, 255, math.floor(c.a[y * c.w + x] * 255 + 0.5))
    end
    f:write(table.concat(row))
  end
  f:close()
  print(("wrote %s%s.tga (%dx%d)"):format(DIR, name, c.w, c.h))
end

local function Bump(x, center, width) return math.exp(-((x - center) / width) ^ 2) end
local function R(u, v) return math.sqrt((u - 0.5) ^ 2 + (v - 0.5) ^ 2) * 2 end -- 0 center, 1 edge

Write("Glow", Fill(Canvas(128, 128), function(u, v)
  local r = R(u, v)
  return r >= 1 and 0 or 0.9 * (1 - r) ^ 1.3
end))

-- Beam v2: a cone of light, wide and bright at the floor, narrowing and fading as it rises
Write("Cone", Fill(Canvas(128, 256), function(u, v)
  local half = 0.46 - 0.3 * v                     -- half-width shrinks going up
  local x = math.abs(u - 0.5) / half
  local across = x >= 1 and 0 or (1 - x * x) ^ 1.5 -- soft sides
  local core = 0.6 * Bump(u, 0.5, 0.05 + 0.04 * (1 - v))
  local foot = math.min(1, v / 0.14) ^ 1.5           -- fades in from the bottom edge: no hard line
  return (0.75 * across + core * across) * (1 - v) ^ 1.3 * foot
end))

-- Beam v2: the glowing floor disc (squashed into an ellipse in game)
Write("Disc", Fill(Canvas(128, 128), function(u, v)
  local r = R(u, v)
  return r >= 1 and 0 or 0.9 * Bump(r, 0, 0.32) + 0.45 * (1 - r) ^ 1.5
end))

-- A small soft spark (rising motes, sparkle bursts)
Write("Mote", Fill(Canvas(16, 16), function(u, v)
  local r = R(u, v)
  return r >= 1 and 0 or Bump(r, 0, 0.35) + 0.3 * (1 - r)
end))

Write("Banner", Fill(Canvas(256, 64), function(u, v)
  local ends = math.sin(math.pi * u) ^ 1.6           -- fades to nothing at both ends
  local body = 0.8 * (v > 0.12 and v < 0.88 and 1 or 0)
  local lines = Bump(v, 0.1, 0.025) + Bump(v, 0.9, 0.025)
  return ends * (body + lines)
end))

Write("Wave", Fill(Canvas(128, 128), function(u, v)
  local r = R(u, v)
  return r >= 1 and 0 or Bump(r, 0.88, 0.03) + 0.35 * Bump(r, 0.85, 0.1)
end))


-- Banner v2: a diamond emblem behind the item (a dark fill and a bright edge, tinted separately)
local function D(u, v) return math.abs(u - 0.5) + math.abs(v - 0.5) end -- 0.5 = the diamond's edge
Write("Diamond", Fill(Canvas(128, 128), function(u, v)
  local d = D(u, v)
  return d < 0.44 and 0.92 or (d < 0.47 and 0.92 * (0.47 - d) / 0.03 or 0)
end))
Write("DiamondEdge", Fill(Canvas(128, 128), function(u, v)
  local d = D(u, v)
  return Bump(d, 0.455, 0.007) + 0.3 * Bump(d, 0.455, 0.03)
end))

-- Banner v2: a soft streak of light, drawn tilted (square, so it needs no rotation in game)
local SHINE_TILT = 0.35
Write("Shine", Fill(Canvas(128, 128), function(u, v)
  local du, dv = u - 0.5, v - 0.5
  local c, s = math.cos(SHINE_TILT), math.sin(SHINE_TILT)
  local across, along = du * c - dv * s, du * s + dv * c
  return 0.8 * Bump(across, 0, 0.07) * math.cos(math.pi * math.min(0.5, math.abs(along) * 1.1))
end))

-- Loot rain: a pillar of light over resting Rare+ (bright at its foot, fading up; tinted in game)
Write("Pillar", Fill(Canvas(64, 256), function(u, v)
  return 0.7 * Bump(u, 0.5, 0.2) * (1 - v) ^ 1.4 + 0.6 * Bump(u, 0.5, 0.05) * (1 - v) ^ 0.8
end))

-- Loot rain: the screen-edge pulse when an Epic+ lands (clear middle, soft glow at the edges)
-- Splash style: a slanted band rising to the right (the banner behind the name), soft at both ends,
-- with faint diagonal stripes; SplashEdge is only its two bright edge lines (tinted white or gold).
-- Flipped top to bottom (SetTexCoord) it slants the other way: the crossing banner.
local SLOPE, HALF = 0.2, 0.26 -- the band's center rises SLOPE across the width; its half-height
local function BandAt(u, v) -- distance from the band's center line, in half-heights (0 center, 1 edge)
  return math.abs(v - (0.5 + SLOPE * (u - 0.5))) / HALF
end
local function Ends(u) return math.min(1, u / 0.1, (1 - u) / 0.1) end
Write("SplashBand", Fill(Canvas(512, 128), function(u, v)
  local d = BandAt(u, v)
  if d >= 1 then return 0 end
  local stripe = 0.88 + 0.12 * (((u * 512 + v * 128 * 0.9) % 22) < 4 and 1 or 0)
  return (0.9 - 0.25 * d * d) * stripe * Ends(u) * math.min(1, (1 - d) / 0.06)
end))
Write("SplashEdge", Fill(Canvas(512, 128), function(u, v)
  local d = BandAt(u, v)
  return (Bump(d, 1, 0.045) + 0.5 * Bump(d, 1, 0.12)) * Ends(u)
end))
-- Splash's item-level block (picked in docs/mockups/info-line.html, round 4): a parallelogram whose
-- sides lean right like the banner's slash, shown at 52x44; SlantRim is its 1.5 px outline
local function SlantDist(u, v) -- how far inside the block, in shown pixels (negative outside)
  local vb = (v - 0.05) / 0.9
  local x0, x1 = 0.04 + 0.16 * vb, 0.8 + 0.16 * vb
  return math.min(math.min(u - x0, x1 - u) * 52 * 0.98, math.min(v - 0.05, 0.95 - v) * 44)
end
Write("SlantBlock", Fill(Canvas(64, 64), function(u, v) return SlantDist(u, v) + 0.5 end))
Write("SlantRim", Fill(Canvas(64, 64), function(u, v)
  local d = SlantDist(u, v)
  return math.max(0, math.min(1, d + 0.5)) * math.max(0, math.min(1, 2 - d))
end))

Write("Vignette", Fill(Canvas(256, 256), function(u, v)
  local t = math.max(0, math.min(1, (R(u, v) - 0.55) / 0.75))
  return t * t * (3 - 2 * t)
end))

-- Achievement style (the Capsule, picked in docs/mockups/achievement.html): crisp shapes, a one-pixel
-- soft edge. Circle and Ring: the emblem and the item-level badge. Pill and PillRim: the bar, in three
-- slices in game: the left half is a straight band (a one-pixel column of it is stretched for the
-- middle), the right half the round end
local function Edge(d, at, soft) local t = math.max(0, math.min(1, (at - d) / soft + 0.5)); return t end
Write("Circle", Fill(Canvas(128, 128), function(u, v) return Edge(R(u, v), 0.97, 0.025) end))
Write("Ring", Fill(Canvas(128, 128), function(u, v)
  local r = R(u, v)
  return Edge(math.abs(r - 0.945), 0.022, 0.025)
end))
local function PillDist(u, v) -- 0 at the middle line, 1 at the edge (straight left half, round right half)
  if u < 0.5 then return math.abs(v - 0.5) * 2 end
  return math.sqrt((u - 0.5) ^ 2 + (v - 0.5) ^ 2) * 2
end
Write("Pill", Fill(Canvas(128, 128), function(u, v) return Edge(PillDist(u, v), 0.97, 0.02) end))
Write("PillRim", Fill(Canvas(128, 128), function(u, v) return Edge(math.abs(PillDist(u, v) - 0.945), 0.024, 0.02) end))

-- Rune decode style: 16 runes (Elder Futhark shapes, drawn as strokes) on a 4 x 4 sheet, a soft glow
-- around each stroke; the game picks one with SetTexCoord
local RUNES = {
  { { .35, .1, .35, .9 }, { .35, .6, .7, .85 }, { .35, .4, .7, .65 } },                         -- fehu
  { { .3, .1, .3, .9 }, { .3, .9, .7, .62 }, { .7, .62, .7, .1 } },                             -- uruz
  { { .35, .1, .35, .9 }, { .35, .72, .68, .5 }, { .68, .5, .35, .28 } },                       -- thurisaz
  { { .35, .1, .35, .9 }, { .35, .9, .7, .7 }, { .35, .66, .7, .46 } },                         -- ansuz
  { { .35, .1, .35, .9 }, { .35, .9, .68, .72 }, { .68, .72, .35, .52 }, { .35, .52, .7, .1 } }, -- raidho
  { { .66, .86, .34, .5 }, { .34, .5, .66, .14 } },                                             -- kenaz
  { { .3, .1, .7, .9 }, { .3, .9, .7, .1 } },                                                   -- gebo
  { { .35, .1, .35, .9 }, { .35, .9, .68, .7 }, { .68, .7, .35, .5 } },                         -- wunjo
  { { .3, .1, .3, .9 }, { .7, .1, .7, .9 }, { .3, .62, .7, .38 } },                             -- hagalaz
  { { .5, .1, .5, .9 }, { .3, .64, .7, .4 } },                                                  -- naudiz
  { { .5, .1, .5, .9 } },                                                                       -- isa
  { { .44, .84, .24, .58 }, { .24, .58, .44, .32 }, { .56, .68, .76, .42 }, { .76, .42, .56, .16 } }, -- jera
  { { .5, .1, .5, .9 }, { .5, .9, .26, .64 }, { .5, .9, .74, .64 } },                           -- tiwaz
  { { .36, .1, .36, .9 }, { .36, .9, .66, .7 }, { .66, .7, .36, .5 }, { .36, .5, .66, .3 }, { .66, .3, .36, .1 } }, -- berkano
  { { .3, .1, .3, .9 }, { .7, .1, .7, .9 }, { .3, .9, .5, .62 }, { .5, .62, .7, .9 } },         -- ehwaz
  { { .5, .1, .5, .9 }, { .5, .56, .26, .86 }, { .5, .56, .74, .86 } },                         -- algiz
}
local function SegDist(px, py, x1, y1, x2, y2)
  local dx, dy = x2 - x1, y2 - y1
  local t = math.max(0, math.min(1, ((px - x1) * dx + (py - y1) * dy) / (dx * dx + dy * dy)))
  return math.sqrt((px - x1 - t * dx) ^ 2 + (py - y1 - t * dy) ^ 2)
end
Write("Runes", Fill(Canvas(256, 256), function(u, v)
  local col, row = math.floor(u * 4), math.floor((1 - v) * 4) -- row 0 at the top
  local cu, cv = u * 4 - col, 1 - ((1 - v) * 4 - row)        -- inside the cell, v up
  local rune = RUNES[row * 4 + col + 1]
  local d = 1
  for _, s in ipairs(rune) do d = math.min(d, SegDist(cu, cv, s[1], s[2], s[3], s[4])) end
  return Edge(d, 0.045, 0.02) + 0.35 * Bump(d, 0, 0.11)
end))

-- Deprecated (the chest show was set aside 2026-10-14): these go to deprecated/chest-show/Media/,
-- not into the addon. See deprecated/chest-show/README.md.
DIR = root .. "deprecated/chest-show/Media/"

-- The treasure chest and the loot pouch (chest show). Every layer is a 128 x 128 square sharing the
-- same center, so in game they stack exactly, tint separately (wood, iron, gold) and can all turn
-- together. The chest's seam (where the lid meets the body) is at v = 0.6; the pouch's mouth at 0.72.
local function Smooth(e0, e1, x) local t = math.max(0, math.min(1, (x - e0) / (e1 - e0))); return t * t * (3 - 2 * t) end
local AA = 0.008 -- soft edge, about one pixel
local function InRect(u, v, x0, x1, y0, y1) -- 1 inside, soft at the edges
  return Smooth(x0 - AA, x0 + AA, u) * (1 - Smooth(x1 - AA, x1 + AA, u)) * Smooth(y0 - AA, y0 + AA, v) * (1 - Smooth(y1 - AA, y1 + AA, v))
end
local function InEllipse(u, v, cx, cy, rx, ry) -- 1 inside, soft at the edge
  local d = math.sqrt(((u - cx) / rx) ^ 2 + ((v - cy) / ry) ^ 2)
  return 1 - Smooth(1 - AA / math.min(rx, ry), 1 + AA / math.min(rx, ry), d)
end
local L, Rr, B0, SEAM, LT = 0.1, 0.9, 0.25, 0.6, 0.72 -- body left/right/bottom, seam, lid shoulder
local function Body(u, v) return InRect(u, v, L, Rr, B0, SEAM) end
local function Lid(u, v) return math.max(InRect(u, v, L, Rr, SEAM, LT), InEllipse(u, v, 0.5, LT, 0.4, 0.085) * (v >= LT - 0.01 and 1 or 0)) end
local function Rim(inside, u, v, fn) -- a band just inside a shape's edge: inside minus a shrunk copy
  return math.max(0, inside - fn(u, v))
end
local function Bands(u, v) return math.max(InRect(u, v, 0.255, 0.305, 0, 1), InRect(u, v, 0.695, 0.745, 0, 1)) end

Write("ChestBody", Fill(Canvas(128, 128), Body))
Write("ChestPlanks", Fill(Canvas(128, 128), function(u, v)
  return InRect(u, v, L, Rr, B0, SEAM) * math.max(Bump(v, B0 + 0.35 / 3, 0.006), Bump(v, B0 + 0.7 / 3, 0.006))
end))
Write("ChestBands", Fill(Canvas(128, 128), function(u, v)
  local body = Body(u, v)
  local inner = InRect(u, v, L + 0.018, Rr - 0.018, B0 + 0.018, SEAM - 0.012)
  return math.max(body * Bands(u, v), Rim(body, u, v, function() return inner end))
end))
Write("ChestLid", Fill(Canvas(128, 128), Lid))
Write("ChestLidBands", Fill(Canvas(128, 128), function(u, v)
  local lid = Lid(u, v)
  local inner = math.max(InRect(u, v, L + 0.018, Rr - 0.018, SEAM + 0.012, LT), InEllipse(u, v, 0.5, LT, 0.382, 0.067) * (v >= LT - 0.01 and 1 or 0))
  return math.max(lid * Bands(u, v), math.max(0, lid - inner))
end))
Write("ChestLock", Fill(Canvas(128, 128), function(u, v)
  local plate = InRect(u, v, 0.45, 0.55, 0.54, 0.665)
  local hole = math.max(InEllipse(u, v, 0.5, 0.615, 0.014, 0.014), InRect(u, v, 0.494, 0.506, 0.57, 0.615))
  return math.max(0, plate - hole)
end))
Write("ChestSeam", Fill(Canvas(128, 128), function(u, v)
  local across = Smooth(L - 0.02, L + 0.06, u) * (1 - Smooth(Rr - 0.06, Rr + 0.02, u))
  return across * (Bump(v, SEAM, 0.01) + 0.45 * Bump(v, SEAM, 0.045))
end))

local PCX, PCY, PRX, PRY, MOUTH = 0.5, 0.36, 0.3, 0.27, 0.72
local function Sack(u, v)
  return math.max(InEllipse(u, v, PCX, PCY, PRX, PRY), InRect(u, v, 0.43, 0.57, 0.55, MOUTH), InEllipse(u, v, 0.5, MOUTH, 0.1, 0.035))
end
Write("PouchBody", Fill(Canvas(128, 128), Sack))
Write("PouchShade", Fill(Canvas(128, 128), function(u, v) -- darker toward the bottom and the left
  return Sack(u, v) * (0.75 * (1 - Smooth(0.12, 0.5, v)) + 0.35 * (1 - Smooth(0.2, 0.55, u)))
end))
Write("PouchString", Fill(Canvas(128, 128), function(u, v) return InRect(u, v, 0.4, 0.6, 0.615, 0.645) end))
Write("PouchMouth", Fill(Canvas(128, 128), function(u, v) return InEllipse(u, v, 0.5, MOUTH, 0.085, 0.028) end))

-- Chest show: soft light spokes from the center (the rays out of a chest bursting open)
Write("Rays", Fill(Canvas(256, 256), function(u, v)
  local r = R(u, v)
  if r >= 1 then return 0 end
  local ang = math.atan(u - 0.5, v - 0.5)
  local spokes = math.max(0, math.cos(6 * ang)) ^ 10 + 0.5 * math.max(0, math.cos(6 * ang + math.pi)) ^ 16
  return spokes * (1 - r) ^ 0.9 * math.min(1, r / 0.12)
end))

DIR = root .. "DopamineLoot/Media/" -- (back from the chest show's folder above)
-- Gathering (docs/mockups/gather-themes.html): square textures so SetRotation turns the shape itself.
-- Petal: a teardrop, round end up (herb petals and the rare bloom). Streak: a thin bright line across
-- the middle with a soft glow, fading at both ends (the skinning knife glint, rotated).
Write("Petal", Fill(Canvas(64, 64), function(u, v)
  local rx = 0.3 * (0.3 + 0.7 * math.min(1, v / 0.6))
  local d = math.sqrt(((u - 0.5) / rx) ^ 2 + ((v - 0.58) / 0.38) ^ 2)
  return math.max(0, math.min(1, (1 - d) / 0.12)) * (0.75 + 0.25 * v)
end))
Write("Streak", Fill(Canvas(128, 128), function(u, v)
  local along = 1 - math.abs(2 * u - 1) ^ 2
  return math.max(0, along) * (Bump(v, 0.5, 0.018) + 0.35 * Bump(v, 0.5, 0.07))
end))

-- The bulging bag's padlock (docs/mockups/bag-final.html, "Padlock clunk"): a shackle over a body with a
-- keyhole cut out; tinted gold in game
Write("Lock", Fill(Canvas(64, 64), function(u, v)
  local body = InRect(u, v, 0.18, 0.82, 0.08, 0.56)
  local r = math.sqrt((u - 0.5) ^ 2 + (v - 0.56) ^ 2)
  local shackle = (v > 0.5) and math.max(0, math.min(1, (0.055 - math.abs(r - 0.2)) / 0.02 + 0.5)) or 0
  local hole = math.max(InEllipse(u, v, 0.5, 0.34, 0.065, 0.065), InRect(u, v, 0.475, 0.525, 0.17, 0.34))
  return math.max(body * (1 - hole), shackle)
end))


-- The Create All pile (docs/mockups/pile.html, the market stall): a rounded rectangle and its rim, stretched
-- in game to the jar (26 x 30), the cork, the lantern and the signpost board
local function RoundDist(u, v, rad) -- signed distance to a rounded square's edge (negative inside), in u units
  local dx, dy = math.max(math.abs(u - 0.5) - (0.5 - rad), 0), math.max(math.abs(v - 0.5) - (0.5 - rad), 0)
  local inside = math.min(math.max(math.abs(u - 0.5) - (0.5 - rad), math.abs(v - 0.5) - (0.5 - rad)), 0)
  return math.sqrt(dx * dx + dy * dy) + inside - rad
end
Write("RoundRect", Fill(Canvas(64, 64), function(u, v) return math.max(0, math.min(1, 0.5 - (RoundDist(u, v, 0.2) + 0.01) / 0.02)) end))
Write("RoundRim", Fill(Canvas(64, 64), function(u, v)
  local d = RoundDist(u, v, 0.2) + 0.035 -- a rim 0.05 wide just inside the edge
  return math.max(0, math.min(1, 0.5 - (math.abs(d) - 0.025) / 0.02))
end))

-- The herb moment (docs/mockups/gathering-p2.html, Herbalism): the sprout's leaf, the page's leaf() 1:1: two
-- quadratic curves from the base (left edge, u = 0) to the tip (right edge), half as wide as .38 x its length
Write("Leaf", Fill(Canvas(64, 64), function(u, v)
  local half = 0.76 * u * (1 - u) -- the curves' half-width at u (a quadratic with its control at .5, +-.38)
  return math.max(0, math.min(1, (half - math.abs(v - 0.5)) / 0.016 + 0.5))
end))

-- The crafting Ring (CraftRing.lua; docs/mockups/craft-compare.html's ringBatch and Alchemy's tube): smooth rings in
-- place of line segments (the user, 2026-12-02: the lined ring looked "pixely"). Every one is shown 82 x 82 px (the
-- ring's dark disk, radius 26 + 15), so a ring's radius and width are given in shown px; 256 texels for a clean edge.
-- The partial arcs use the same textures through a cooldown swipe.
local CR_SIZE = 82
local function RingPx(u, v) return R(u, v) * CR_SIZE / 2 end -- the distance from the center in shown px
local function CrRing(rr, w) -- a hard-edged ring, anti-aliased over about one shown px
  return function(u, v) return math.max(0, math.min(1, (w / 2 - math.abs(RingPx(u, v) - rr)) / 0.9 + 0.5)) end
end
local function CrGlow(rr, w) return function(u, v) return Bump(RingPx(u, v), rr, w / 2) end end -- a soft glow band
Write("CRTrack", Fill(Canvas(256, 256), CrRing(26, 5)))    -- the track and the fill (5 px)
Write("CRFlash", Fill(Canvas(256, 256), CrRing(26, 7)))    -- the closing flash (7 px)
Write("CRBatch", Fill(Canvas(256, 256), CrRing(35, 2.5)))  -- the Create All ring (r + 9, 2.5 px)
Write("CRGlow", Fill(Canvas(256, 256), CrGlow(26, 14)))    -- the glow round the fill (the page's shadowBlur)
Write("CRBatchGlow", Fill(Canvas(256, 256), CrGlow(35, 7)))
Write("CRTube", Fill(Canvas(256, 256), CrRing(26, 11)))    -- Alchemy: the glass tube (11 px)
Write("CRTubeEdges", Fill(Canvas(256, 256), function(u, v) return math.max(CrRing(20.5, 1)(u, v), CrRing(31.5, 1)(u, v)) end))
Write("CRLiquid", Fill(Canvas(256, 256), CrRing(26, 8)))   -- the potion (8 px)
Write("CRHigh", Fill(Canvas(256, 256), CrRing(23.5, 1.2))) -- its highlight
-- The parts: the cooldown swipe didn't draw on Forever (2026-12-02), so a part is two left-half rings, each turned
-- inside a clip frame covering one half of the ring (CraftRing.lua's Element:Part); the left half only (u < .5)
local function LeftHalf(fn) return function(u, v) return u < 0.5 and fn(u, v) or 0 end end
Write("CRTrackH", Fill(Canvas(256, 256), LeftHalf(CrRing(26, 5))))
Write("CRBatchH", Fill(Canvas(256, 256), LeftHalf(CrRing(35, 2.5))))
Write("CRGlowH", Fill(Canvas(256, 256), LeftHalf(CrGlow(26, 14))))
Write("CRBatchGlowH", Fill(Canvas(256, 256), LeftHalf(CrGlow(35, 7))))
Write("CRLiquidH", Fill(Canvas(256, 256), LeftHalf(CrRing(26, 8))))
Write("CRHighH", Fill(Canvas(256, 256), LeftHalf(CrRing(23.5, 1.2))))
-- Leatherworking's burnish (r 26, 6 px) and its two bright edges (r +- 2.6, 1 px), whole and halves
local function CrPair(name, fn) Write(name, Fill(Canvas(256, 256), fn)); Write(name .. "H", Fill(Canvas(256, 256), LeftHalf(fn))) end
CrPair("CRBurnish", CrRing(26, 6))
CrPair("CRBurnEdges", function(u, v) return math.max(CrRing(23.4, 1)(u, v), CrRing(28.6, 1)(u, v)) end)
CrPair("CRThread", CrRing(26, 1.8)) -- Tailoring's thread round the ring
Write("CRWrenchRing", Fill(Canvas(256, 256), CrRing(31, 2))) -- Engineering: the wrench's ring end round the track

-- 1.5.0 XP on kills (docs/mockups/xp-kills-p2.html, D Shooting star): the streak's tail, drawn along a Line from the
-- tail (u 0, nothing) to the star's head (u 1, full), soft across like the page's round-capped gradient stroke
Write("XPTail", Fill(Canvas(128, 16), function(u, v)
  return u * math.exp(-((v - 0.5) / 0.26) ^ 2)
end))

-- 1.5.0 the XP light kit's glint (docs/mockups/xp-quests-r17.html lglint): two thin diamonds crossed, the arms 0.08 of
-- their length wide at the centre, tapering to points (a white star turned and tinted in game)
Write("XPGlint", Fill(Canvas(128, 128), function(u, v)
  local x, y = math.abs(u - 0.5) * 2, math.abs(v - 0.5) * 2
  local m = math.max(1 - (x / 0.08 + y), 1 - (y / 0.08 + x))
  return math.max(0, math.min(1, m * 5))
end))

-- XP level-up (1h, Bubbles rise): a bubble's outline, its stroke about a fifth of the radius (xp-levelend.html: a
-- 2.2*BIG px stroke on a 7-12*BIG px bubble)
DIR = root .. "deprecated/xp-finales/Media/" -- (set aside 2026-12-17)
Write("XPBubble", Fill(Canvas(128, 128), function(u, v)
  local r = R(u, v)
  return Edge(math.abs(r - 0.885), 0.095, 0.03)
end))
DIR = root .. "DopamineLoot/Media/"

-- XP polish (2026-12-17, the user: glows pixelated, tiny white squares, square notch lines). Small and soft versions for
-- the XP effects' small sizes (a 128 px texture drawn at a few pixels turned blocky), a smoother glow (no kink at the
-- centre, no banding at the rim), soft-edged bands for light inside the bar and for the resting halo.
local function Gauss(r, k) return (math.exp(-k * r * r) - math.exp(-k)) / (1 - math.exp(-k)) end
Write("XPGlow", Fill(Canvas(128, 128), function(u, v) local r = R(u, v); return r >= 1 and 0 or 0.9 * Gauss(r, 3.5) end))
Write("XPGlowS", Fill(Canvas(16, 16), function(u, v) local r = R(u, v); return r >= 1 and 0 or 0.9 * Gauss(r, 3.5) end))
-- a small round dot with a soft rim (a few pixels: never a hard-edged square)
Write("XPDotS", Fill(Canvas(16, 16), function(u, v) local r = R(u, v); return r >= 1 and 0 or math.min(1, Gauss(r, 2.2) * 1.6) end))
-- light inside the bar: full in the middle, soft at the top and bottom (follows the bar's rounded channel)
local function S01(a, b, x) local t = math.max(0, math.min(1, (x - a) / (b - a))); return t * t * (3 - 2 * t) end
Write("XPBand", Fill(Canvas(8, 32), function(u, v) return S01(0, 0.24, v) * S01(0, 0.24, 1 - v) end))
-- the resting halo: light fading away from the bar (FadeUp: full at the bottom edge; FadeDn: full at the top edge)
Write("XPFadeUp", Fill(Canvas(8, 64), function(u, v) return (1 - v) ^ 2 end))
Write("XPFadeDn", Fill(Canvas(8, 64), function(u, v) return v ^ 2 end))
-- a lit notch: a soft vertical line, tapered at both ends
Write("XPNotch", Fill(Canvas(16, 64), function(u, v)
  return math.exp(-((u - 0.5) / 0.2) ^ 2) * S01(0, 0.25, v) * S01(0, 0.25, 1 - v)
end))

-- 1.6.0 the level-up (docs/mockups/levelup-2b-stats-final.html, A): LULine a soft stroke for Lines (u along, soft
-- across: the shockwave band's soft gold), LUCorner / LUCornerRim the stat sheet's bottom-left corner (a quarter disc
-- of radius 1 with its centre at the top right; the other corner by texcoords) and its 1 px gold hairline at radius 8,
-- LUArrow the gains' up arrow (the page's arrowUp: 1.6 wide, 1 high)
Write("LULine", Fill(Canvas(8, 32), function(u, v) return math.exp(-((v - 0.5) / 0.22) ^ 2) end))
local function CornerD(u, v) return math.sqrt((1 - u) ^ 2 + (1 - v) ^ 2) end
Write("LUCorner", Fill(Canvas(32, 32), function(u, v) return Edge(CornerD(u, v), 1, 1 / 32) end))
Write("LUCornerRim", Fill(Canvas(32, 32), function(u, v) return Edge(math.abs(CornerD(u, v) - 0.9375), 0.0625, 1 / 32) end))
Write("LUArrow", Fill(Canvas(32, 20), function(u, v) return Edge(math.abs(u - 0.5) * 2 - (1 - v), 0, 0.06) end))

-- 1.7.0 our own settings window (docs/mockups/settings-window-r8.html): its icons, drawn as round-capped strokes on the
-- page's 16-unit grid (x right, y down), 1.7 units wide. WinDot: a crisp round dot (switch knobs and ends)
local function Icon(name, lines, width)
  local half = (width or 1.7) / 2
  Write(name, Fill(Canvas(64, 64), function(u, v)
    local x, y, best = u * 16, (1 - v) * 16, 99
    for _, l in ipairs(lines) do
      for i = 1, #l - 3, 2 do
        local ax, ay, bx, by = l[i], l[i + 1], l[i + 2], l[i + 3]
        local dx, dy = bx - ax, by - ay
        local len = dx * dx + dy * dy
        local t = len > 0 and math.max(0, math.min(1, ((x - ax) * dx + (y - ay) * dy) / len)) or 0
        best = math.min(best, math.sqrt((x - ax - t * dx) ^ 2 + (y - ay - t * dy) ^ 2))
      end
    end
    return (half + 0.14 - best) / 0.28 -- (about one pixel of soft edge)
  end))
end
local function Arc(cx, cy, r, a0, a1, n) -- degrees, clockwise on the page
  local l = {}
  for i = 0, n do local a = math.rad(a0 + (a1 - a0) * i / n); l[#l + 1] = cx + r * math.cos(a); l[#l + 1] = cy + r * math.sin(a) end
  return l
end
Icon("WinMove", { { 8, 1.8, 8, 14.2 }, { 1.8, 8, 14.2, 8 }, { 6, 3.6, 8, 1.6, 10, 3.6 }, { 6, 12.4, 8, 14.4, 10, 12.4 },
  { 3.6, 6, 1.6, 8, 3.6, 10 }, { 12.4, 6, 14.4, 8, 12.4, 10 } })
Icon("WinCompact", { { 2, 2.5, 6.5, 2.5, 6.5, 13.5, 2, 13.5, 2, 2.5 }, { 9.5, 4, 14, 4 }, { 9.5, 8, 14, 8 }, { 9.5, 12, 14, 12 } })
Icon("WinFull", { { 2, 2.5, 7, 2.5, 7, 7.5, 2, 7.5, 2, 2.5 }, { 9.5, 2.5, 14, 2.5, 14, 7.5, 9.5, 7.5, 9.5, 2.5 },
  { 2, 10, 7, 10, 7, 13.5, 2, 13.5, 2, 10 }, { 9.5, 10, 14, 10, 14, 13.5, 9.5, 13.5, 9.5, 10 } })
Icon("WinClose", { { 3.6, 3.6, 12.4, 12.4 }, { 12.4, 3.6, 3.6, 12.4 } })
Icon("WinPrev", { { 10, 3.4, 5.6, 8, 10, 12.6 } })
Icon("WinNext", { { 6, 3.4, 10.4, 8, 6, 12.6 } })
Icon("WinUp", { { 3, 10.2, 8, 5.4, 13, 10.2 } })
Icon("WinDown", { { 3, 5.8, 8, 10.6, 13, 5.8 } })
Icon("WinUndo", { Arc(8.2, 8.6, 5, -150, 120, 24), { 3.2, 2.6, 3.6, 6.4, 7.4, 6 } })
do
  local lid = {}
  for i = 0, 16 do local t = i / 16; lid[#lid + 1] = 1.5 + 13 * t; lid[#lid + 1] = 8 - 4.2 * math.sin(math.pi * t) end
  local low = {}
  for i = 0, 16 do local t = i / 16; low[#low + 1] = 1.5 + 13 * t; low[#low + 1] = 8 + 4.2 * math.sin(math.pi * t) end
  Icon("WinEye", { lid, low, Arc(8, 8, 1.7, 0, 360, 16) }, 1.5)
  Icon("WinEyeOff", { lid, low, Arc(8, 8, 1.7, 0, 360, 16), { 3, 13.5, 13, 2.5 } }, 1.5)
end
Write("WinPlay", Fill(Canvas(64, 64), function(u, v) -- a filled triangle pointing right
  local x = (u - 0.24) / 0.6
  return math.min(1 + x * 38, ((1 - x) / 2 * 0.72 - math.abs(v - 0.5)) * 64 + 0.5)
end))
Write("WinDot", Fill(Canvas(64, 64), function(u, v) return (1 - R(u, v)) * 31 end))
Write("WinGrip", Fill(Canvas(32, 32), function(u, v) return (u - v) * 22 end)) -- the resize corner (bottom right)
