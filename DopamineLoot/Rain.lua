-- Dopamine Loot loot rain: a burst of loot sprays up (from the ground by default; setting rainFrom), falls, and
-- bounces on an invisible trampoline. Items launch worst first; the best waits a beat, flies
-- higher and lands in the middle. When it settles, the good stuff (Rare+ by default) becomes
-- popups and the rest is pulled into your bag. Money rains as coins with a rolling total.
-- Every flourish is a switch on the "Loot rain effects" page (ns.RAIN_FX); how the loot comes out
-- (Fountain, Big bang, Quick burst) is setting rainStyle (ns.RAIN_STYLES).
-- The physics, launch timing, spacing and order are pure functions in RainCore.lua (ns.RainCore,
-- tested offline by tools/test_rain.lua); this file drives plain textures from one OnUpdate.
local _, ns = ...
local UIParent = ns.Stage("rain") -- (the whole screen, or a preview box: Core.lua)
local Core = ns.RainCore

local MEDIA = "Interface\\AddOns\\DopamineLoot\\Media\\"
local WHITE = "Interface\\Buttons\\WHITE8X8"
local BORDER = "Interface\\COMMON\\WhiteIconFrame" -- the game's bag-slot border, tinted by quality
local STAR = "Interface\\Cooldown\\star4"          -- the game's four-point sparkle (coin glints)
local TWINKLE_T = 0.4
-- the game's own coin icons (the money frame's), bigger for better metal
local COIN = {
  gold = { file = "Interface\\MoneyFrame\\UI-GoldIcon", size = 24 },
  silver = { file = "Interface\\MoneyFrame\\UI-SilverIcon", size = 21 },
  copper = { file = "Interface\\MoneyFrame\\UI-CopperIcon", size = 19 },
}
local SIZE, MAX_SPRITES = 40, 40
local FADE_T, SQUASH_T, SETTLE_HOLD = 0.6, 0.18, 0.7 -- (the squash: squashed on landing, a little stretch back, settled)
local GHOSTS, GHOST_EVERY, DUST = 6, 0.035, 7
local BEST_PAUSE, STOP_T, SHAKE_T, PULSE_T = 0.55, 0.22, 0.3, 0.6
local GATHER_T, JOIN_T, FLASH_T = 0.65, 0.32, 0.4 -- (the gather: each item's flight into the bag)
-- The Vacuum gather (setting rainGather; docs/mockups/rain-variants.html, round 6): a short inhale, then
-- everything is sucked into the bag in a wave rolling toward it (the nearest go first), each on its own
-- arc, speed, spin and lift, and the bag gulps it all in one pop
local INHALE_T, VAC_T, VAC_FAR, VAC_WAVE = 0.28, 0.32, 0.12, 0.2
local WIND_T = 0.38 -- the wind-up before the burst
-- The best item's drop by rarity (setting Hang): the rarer, the longer it hangs at the top, the harder
-- it falls (a comet trail from Rare, longer for Epic and Legendary) and the bigger its landing.
-- Gray and white items land like everything else.
local DROP = {
  [2] = { hang = 0.25, pull = 0, dome = 0.6, sparks = 10, shake = 0.7, trail = 0 },
  [3] = { hang = 0.4, pull = 900, dome = 1, sparks = 22, shake = 1.2, trail = 0.6 },
  [4] = { hang = 0.45, pull = 1900, dome = 1.3, sparks = 32, shake = 1.6, trail = 1 },
  [5] = { hang = 0.55, pull = 3200, dome = 1.7, sparks = 46, shake = 2.2, trail = 1.5 },
}
local function Drop(q) return DROP[math.max(2, math.min(q or 2, 5))] end
local CALM_WINDOW = 120 -- junk-only rains within this many seconds get calmer, one step each
local TALLY_HOLD = 1.6 -- seconds the tally holds its final total before the rain fades

-- The effects, each a switch (setting "noRain" .. key; all on by default)
ns.RAIN_FX = {
  { key = "Best", label = "Best item last", tip = "The best item waits a beat, flies higher and lands in the middle, then becomes its popup." },
  { key = "Windup", label = "Wind-up and burst", tip = "Before the loot comes out, a glow swells where it starts, then it bursts out with a shockwave in the color of the best item." },
  { key = "Hang", label = "Finale for the best", tip = "The best item (Uncommon or better) gets a finale in every animation. Fountain and Quick burst: it hangs in the air at the top of its flight with a glint, then slams down. Big bang: it stays held in the glowing core, which collapses into it, then it drops and slams. The rarer it is, the longer it hangs, the harder it falls (with a comet trail from Rare) and the bigger the shockwave, sparks and shake. Off: it just lands, without the hang or the core." },
  { key = "Landings", label = "Landings by rarity", tip = "Rare and better items land with a shockwave and sparks in their color; grays and whites land quietly." },
  { key = "Calm", label = "Calm when repeated", tip = "When you loot rain after rain with nothing Rare or better in it, each one within two minutes of the last comes out quicker and with fewer sounds, so grinding doesn't get noisy. Anything Rare or better always gets the full show." },
  { key = "Escalate", label = "Build-up", tip = "Items start coming out slowly and then faster and faster, and their landing sounds move along a gentle tune instead of one repeated tick." },
  { key = "Pulse", label = "Screen-edge glow", tip = "The edges of the screen glow in the item's color when an Epic or better item lands." },
  { key = "Spacing", label = "Spread out", tip = "Items that have landed slide apart side by side instead of piling up on each other." },
  { key = "Dust", label = "Dust puff", tip = "A small puff of dust where an item first hits the ground." },
  { key = "Gather", label = "Gather into the bag", tip = "When the rain is over, the items that don't become popups fly into your backpack." },
  { key = "Trails", label = "Trails", tip = "Rare and better items leave a fading trail in their color as they fly." },
  { key = "Coins", label = "Coins", tip = "Money you loot rains as gold, silver and copper coins, with a total that counts up as they land." },
  { key = "Merge", label = "Coins merge up", tip = "Gold first rains as a pile of silver coins (and silver as copper) that then joins up into the bigger coin with a chime. Change that can't make a whole coin stays as it is." },
  { key = "Shadows", label = "Shadows", tip = "A soft shadow on the ground under each item, smaller the higher it flies." },
  { key = "Beam", label = "Loot beam", tip = "A pillar of light rises over Rare and better items once they land, taller for the best one." },
  { key = "Hitstop", label = "Slow-motion hit", tip = "A split second of slow motion and a small screen shake when the best item lands. (With the finale on, the slam does this instead.)" },
  { key = "Names", label = "Item names", tip = "Rare and better items show their name above them once they land." },
  { key = "Escape", label = "Skip with Escape", tip = "Pressing Escape ends the rain at once; the good items still become popups." },
  { key = "Twinkle", label = "Coins twinkle", tip = "Gold coins on the ground glint now and then; silver ones too, less often." },
  { key = "Ground", label = "Ground line", tip = "A faint warm line along the ground where the loot lands, with a shimmer sliding along it." },
  { key = "Poor", label = "Dull gray items", tip = "Gray (Poor) items come out dull and a little smaller, fly lower and barely bounce, so the good stuff stands out." },
}
-- The switches, read once per frame (RefreshFx) rather than per sprite
local fxOn = {}
local function RefreshFx()
  for _, fx in ipairs(ns.RAIN_FX) do fxOn[fx.key] = not ns.settings["noRain" .. fx.key] end
end
local function On(key) return fxOn[key] end

-- How the loot comes out (setting rainStyle; picked in docs/mockups/rain-variants.html, round 5).
-- pace scales the gaps between launches, bestPause the beat before the best (0: everything at once);
-- wind: the ground wind-up plays (the Big bang has its own). The best item (Uncommon or better) gets
-- a finale (setting Hang).
ns.RAIN_STYLES = {
  { key = "fountain", label = "Fountain (default)", tip = "The loot sprays up one piece after another from where it comes from (below). The best goes last and highest, hangs at the top, then slams down." },
  { key = "burst", label = "Quick burst", tip = "A short Fountain: everything blows up at once in one wide fan and lands within a second or two. The best rises highest with it, hangs at the top, then slams down." },
  { key = "bang", label = "Big bang", tip = "A point of light swells in the middle of the screen, pulling sparks in, then bursts: everything flies out, bounces off all four edges and settles at the bottom. The best stays held in the glowing core, which then collapses into it, and it drops onto the middle of the ground with a slam." },
}
local STYLE = {
  fountain = { pace = 1, bestPause = 1, wind = true },
  burst = { pace = 0, bestPause = 0, wind = true },
  bang = { pace = 0, bestPause = 0 },
}
local BANG_T = 0.75 -- the Big bang's wind-up
local BURST_SPARKS = { [0] = 6, 8, 14, 24, 36, 52 } -- the Big bang's sparks by rarity
-- The polish round (docs/mockups/rain-variants.html, round 8): how fast a piece flies by what it is
-- (coins lightest, grays heaviest), so the Big bang's ring and the Quick burst's fan come apart in layers
local GOLDEN = 2.39996323 -- the golden angle: the Big bang's loot spreads evenly around the core
local function Weight(s) return s.coin and 1.3 or s.q >= 2 and 1.05 or s.q == 1 and 0.92 or 0.76 end
-- the animations taken out 2026-11-08 (Firework, Vortex, Meteor shower, Geyser and the old Waterfall)
local GONE = { firework = true, vortex = true, meteor = true, geyser = true, fall = true }
function ns.RainStyle()
  local s = ns.settings.rainStyle
  if GONE[s or ""] then s = "burst"; ns.settings.rainStyle = s end -- (the nearest one left)
  return STYLE[s or ""] and s or "fountain"
end

ns.FROM_NAMES = {
  ground = "the middle of the ground, like a fountain", spread = "anywhere along the ground",
  below = "below the bottom of the screen", middle = "the middle of the screen",
}

local layer, top, driver, escFrame
local sprites, pool, dust = {}, {}, {}
local bounds = {}
local state -- nil | the running rain (see ns:Rain)
local lastTick = 0
local Skip

local function Tex(parent, layerName, file, blend)
  local t = parent:CreateTexture(nil, layerName)
  t:SetTexture(file)
  if blend then t:SetBlendMode(blend) end
  t:Hide()
  return t
end

local function Layer()
  if layer then return layer end
  layer = CreateFrame("Frame", nil, UIParent)
  layer:SetAllPoints(UIParent)
  ns.Layer(UIParent, layer, "FULLSCREEN_DIALOG")
  layer:EnableMouse(false)
  -- in front of the sprites: names, the counter, the money total, the bag glow, the edge pulse
  top = CreateFrame("Frame", nil, layer)
  top:SetAllPoints()
  top:SetFrameLevel(layer:GetFrameLevel() + 20)
  -- the tally (picked in docs/mockups/money-counter.html): the money and "+N" items right above the
  -- bag, counting as things go in; it pops on each one and ends with a punch, a shimmer across it,
  -- a gold glow from 1 gold and a burst of sparks from 10 gold
  local tally = CreateFrame("Frame", nil, top)
  tally:SetSize(1, 1)
  layer.tally = tally
  layer.count = tally:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
  layer.count:SetPoint("BOTTOMRIGHT", tally, "BOTTOMRIGHT", 0, 0)
  layer.money = tally:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
  layer.money:SetTextColor(1, 0.93, 0.72)
  layer.money:SetPoint("BOTTOMRIGHT", layer.count, "BOTTOMLEFT", -8, 0)
  layer.tallyGlow = tally:CreateTexture(nil, "BACKGROUND")
  layer.tallyGlow:SetTexture(MEDIA .. "Glow")
  layer.tallyGlow:SetBlendMode("ADD")
  layer.tallyGlow:SetVertexColor(1, 0.8, 0.3)
  layer.tallyGlow:SetPoint("CENTER", layer.money, "CENTER", 0, 0)
  layer.tallyGlow:Hide()
  layer.tallyClip = CreateFrame("Frame", nil, tally) -- the shimmer, clipped to the text
  if layer.tallyClip.SetClipsChildren then layer.tallyClip:SetClipsChildren(true) end
  layer.tallyClip:SetPoint("TOPLEFT", layer.money, "TOPLEFT", -4, 4)
  layer.tallyClip:SetPoint("BOTTOMRIGHT", layer.count, "BOTTOMRIGHT", 4, -4)
  layer.tallyShine = layer.tallyClip:CreateTexture(nil, "OVERLAY")
  layer.tallyShine:SetTexture(MEDIA .. "Shine")
  layer.tallyShine:SetBlendMode("ADD")
  layer.tallyShine:SetVertexColor(1, 0.95, 0.75, 0.9)
  layer.tallyShine:Hide()
  layer.pulse = top:CreateTexture(nil, "BACKGROUND")
  layer.pulse:SetTexture(MEDIA .. "Vignette")
  layer.pulse:SetAllPoints()
  layer.pulse:Hide()
  layer.bagGlow = top:CreateTexture(nil, "ARTWORK")
  layer.bagGlow:SetTexture(MEDIA .. "Glow")
  layer.bagGlow:SetBlendMode("ADD")
  layer.bagGlow:SetVertexColor(1, 0.85, 0.4)
  layer.bagGlow:Hide()
  layer.flashTex = {} -- merge flashes, made as needed
  -- the wind-up (setting Windup): a glow swelling where the loot comes out, a short column of light
  layer.windGlow = Tex(layer, "BORDER", MEDIA .. "Glow", "ADD")
  layer.windCol = Tex(layer, "BORDER", MEDIA .. "Pillar", "ADD")
  -- the Big bang: the screen dims as its core swells, then a flash (Quick burst flashes too)
  layer.dim = Tex(layer, "BACKGROUND", WHITE)
  layer.dim:SetAllPoints()
  layer.dim:SetVertexColor(0, 0, 0, 1)
  layer.bangCore = Tex(top, "BACKGROUND", MEDIA .. "Glow", "ADD")
  layer.bangFlash = Tex(top, "BACKGROUND", WHITE, "ADD")
  layer.bangFlash:SetAllPoints()
  layer.bangFlash:SetVertexColor(1, 0.97, 0.88, 1)
  -- shockwaves rise from the ground line as half circles: drawn in a frame clipped to above it
  layer.domeClip = CreateFrame("Frame", nil, layer)
  if layer.domeClip.SetClipsChildren then layer.domeClip:SetClipsChildren(true) end
  layer.domeClip:SetFrameLevel(layer:GetFrameLevel() + 3) -- behind the sprites
  -- the ground line (setting Ground), behind the sprites: a soft glow, the line, a sliding shimmer
  layer.groundGlow = Tex(layer, "BACKGROUND", MEDIA .. "Glow", "ADD")
  layer.groundLine = Tex(layer, "BORDER", MEDIA .. "Glow", "ADD")
  layer.groundShine = Tex(layer, "BORDER", MEDIA .. "Glow", "ADD")
  for _, t in ipairs({ layer.groundGlow, layer.groundLine, layer.groundShine }) do t:SetVertexColor(1, 0.84, 0.5) end
  layer.groundShine:SetVertexColor(1, 0.96, 0.82)
  driver = CreateFrame("Frame")
  -- Escape: a named frame in UISpecialFrames, shown while it rains; Escape hides it, which skips
  escFrame = CreateFrame("Frame", "DopamineLootRainSkip", UIParent)
  escFrame:SetSize(1, 1)
  escFrame:Hide()
  -- (hidden with the UI too, on Alt+Z or a cinematic: only a real Escape skips)
  escFrame:SetScript("OnHide", function() if state and UIParent:IsVisible() then Skip() end end)
  if UISpecialFrames then table.insert(UISpecialFrames, "DopamineLootRainSkip") end
  return layer
end

local function Sprite()
  local s = table.remove(pool)
  if s then return s end
  local f = CreateFrame("Frame", nil, Layer())
  f:SetFrameLevel(layer:GetFrameLevel() + 5)
  -- the layers hang off the frame's edges, so the squash stretches them together, and each gets
  -- the same rotation (a plain color texture wouldn't rotate, so the rim is a file). An item is
  -- its icon on a black rim under the game's bag-slot border, as in your bags.
  f.edge = f:CreateTexture(nil, "BACKGROUND")
  f.edge:SetTexture(WHITE)
  f.edge:SetAllPoints()
  f.icon = f:CreateTexture(nil, "ARTWORK")
  f.icon:SetPoint("TOPLEFT", 1, -1)
  f.icon:SetPoint("BOTTOMRIGHT", -1, 1)
  f.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
  f.border = f:CreateTexture(nil, "ARTWORK", nil, 2)
  f.border:SetTexture(BORDER)
  f.border:SetAllPoints()
  f.star = f:CreateTexture(nil, "OVERLAY", nil, 2)
  f.star:SetTexture(STAR)
  f.star:SetBlendMode("ADD")
  f.star:Hide()
  f.glow = f:CreateTexture(nil, "OVERLAY")
  f.glow:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
  f.glow:SetBlendMode("ADD")
  f.glow:SetPoint("TOPLEFT", -SIZE * 0.4, SIZE * 0.4)
  f.glow:SetPoint("BOTTOMRIGHT", SIZE * 0.4, -SIZE * 0.4)
  -- behind the sprites (on the layer): its shadow, its beam and its trail
  s = { f = f, ghosts = {} }
  s.shadow = Tex(layer, "BACKGROUND", MEDIA .. "Disc")
  s.shadow:SetVertexColor(0, 0, 0, 1)
  s.beam = Tex(layer, "BORDER", MEDIA .. "Pillar", "ADD")
  s.comet = Tex(layer, "BORDER", MEDIA .. "Pillar", "ADD") -- the trail of a best item slamming down
  for i = 1, GHOSTS do s.ghosts[i] = Tex(layer, "ARTWORK", WHITE, "ADD") end
  s.name = top:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  s.name:SetShadowColor(0, 0, 0, 1)
  s.name:SetShadowOffset(1, -1)
  s.name:Hide()
  return s
end

local function Release(s)
  s.f:Hide()
  s.f.star:Hide()
  s.shadow:Hide()
  s.beam:Hide()
  s.comet:Hide()
  s.name:Hide()
  for _, g in ipairs(s.ghosts) do g:Hide() end
  s.ghostsShown = false
  pool[#pool + 1] = s
end

-- Sparks and rings (the burst, landings by rarity, the slam, the bag): pooled textures that live
-- a moment. Positions in the layer's coordinates (from its bottom left, y up); speeds per second.
local sparkPool, ringPool, live = {}, {}, {}
local function Light(r, g, b) return math.min(1, r + 0.3), math.min(1, g + 0.3), math.min(1, b + 0.3) end
-- n sparks from x, y; o.up throws them upward in a fan (o.spread: how wide, radians); o.grav,
-- o.drag, o.size, o.life adjust them
local function Spark(x, y, r, g, b, n, speed, o)
  o = o or {}
  for _ = 1, n do
    local t = table.remove(sparkPool) or Tex(top, "ARTWORK", MEDIA .. "Mote", "ADD")
    t:SetVertexColor(r, g, b, 1)
    local ang = o.up and (math.pi / 2 + (math.random() - 0.5) * (o.spread or 2.2)) or math.random() * 2 * math.pi
    local sp = (0.4 + 0.6 * math.random()) * speed
    live[#live + 1] = { t = t, spark = true, x = x, y = y, vx = math.cos(ang) * sp, vy = math.sin(ang) * sp, age = 0,
      life = (0.35 + math.random() * 0.35) * (o.life or 1), size = (o.size or 6) * (0.7 + math.random() * 0.6),
      grav = o.grav or 500, drag = o.drag or 3 }
  end
end
-- a spark that zips from (x0, y0) to (x1, y1) in a small hop (a coin's glint from the bag into the tally)
local function Zip(x0, y0, x1, y1, r, g, b)
  local t = table.remove(sparkPool) or Tex(top, "ARTWORK", MEDIA .. "Mote", "ADD")
  t:SetVertexColor(r, g, b, 1)
  live[#live + 1] = { t = t, spark = true, zip = true, x = x0, y = y0, x0 = x0, y0 = y0, x1 = x1, y1 = y1, age = 0, life = 0.25, size = 8 }
end
-- a ring that ripples out to radius; o.flat squashes it (1: round); o.dome draws it in the dome
-- clip (only above the ground line shows: a half circle rising from it), o.glow as a soft filled
-- glow instead of a thin ring, o.a its brightness
local domeRingPool, domeGlowPool = {}, {}
local function Ring(x, y, r, g, b, radius, o)
  o = o or {}
  local pool = o.dome and (o.glow and domeGlowPool or domeRingPool) or ringPool
  local t = table.remove(pool) or Tex(o.dome and layer.domeClip or layer, "BORDER", MEDIA .. (o.glow and "Glow" or "Wave"), "ADD")
  t:SetVertexColor(r, g, b, 1)
  live[#live + 1] = { t = t, pool = pool, x = x, y = y, radius = radius, age = -(o.delay or 0), life = o.life or 0.45,
    flat = o.flat or 1, a = o.a or 0.9 }
end
-- a shockwave as a half circle rising from the ground line at x: a bright ring and a soft glow inside it
local function Dome(x, y, r, g, b, radius, o)
  o = o or {}
  Ring(x, y, r, g, b, radius, { dome = true, life = o.life, delay = o.delay, a = 1 })
  Ring(x, y, r, g, b, radius * 0.85, { dome = true, glow = true, life = o.life, delay = o.delay, a = o.glowA or 0.4 })
end
-- a line of light along the ground: a soft band shooting out left and right from x (under the slam
-- and the burst, with their half circles);
-- h: its height, a: its brightness
local streakPool = {}
local function Streak(x, y, r, g, b, reach, h, a, o)
  o = o or {}
  local t = table.remove(streakPool) or Tex(layer, "BORDER", MEDIA .. "Glow", "ADD")
  t:SetVertexColor(r, g, b, 1)
  live[#live + 1] = { t = t, streak = true, x = x, y = y, radius = reach, h = h, a = a, age = -(o.delay or 0), life = o.life or 0.45 }
end
local function UpdateLive(dt)
  for i = #live, 1, -1 do
    local p = live[i]
    p.age = p.age + dt
    if p.age >= p.life then
      p.t:Hide()
      table.remove(live, i)
      local into = p.pool or (p.spark and sparkPool or p.streak and streakPool or ringPool)
      into[#into + 1] = p.t
    elseif p.age >= 0 then
      local u = p.age / p.life
      if p.streak then
        local rad = 10 + (p.radius - 10) * (1 - (1 - u) ^ 3)
        p.t:SetSize(rad * 2, p.h * (1 - 0.5 * u))
        p.t:SetAlpha((1 - u) * p.a)
      elseif p.spiral then -- a mote spiralling into the Big bang's core
        p.a, p.d = p.a + 5 * dt, p.d * math.exp(-4.2 * dt)
        p.x, p.y = p.cx + math.cos(p.a) * p.d, p.cy + math.sin(p.a) * p.d * 0.85
        p.t:SetSize(p.size, p.size)
        p.t:SetAlpha(math.min(1, 3 * (1 - u)))
      elseif p.pull then -- a mote pulled toward a point (the Vacuum's air rushing to the bag)
        local f = math.min(1, dt * 9)
        p.x, p.y = p.x + (p.x1 - p.x) * f, p.y + (p.y1 - p.y) * f
        p.t:SetSize(p.size, p.size)
        p.t:SetAlpha(1 - u)
      elseif p.zip then
        p.x = p.x0 + (p.x1 - p.x0) * u
        p.y = p.y0 + (p.y1 - p.y0) * u + math.sin(math.pi * u) * 16
        p.t:SetSize(p.size, p.size)
        p.t:SetAlpha(1 - 0.3 * u)
      elseif p.spark then
        local d = math.exp(-p.drag * dt)
        p.vx, p.vy = p.vx * d, p.vy * d - p.grav * dt
        p.x, p.y = p.x + p.vx * dt, p.y + p.vy * dt
        p.t:SetSize(p.size, p.size)
        p.t:SetAlpha(1 - u)
      else
        local rad = 8 + (p.radius - 8) * (1 - (1 - u) ^ 3) -- fast, then slowing
        p.t:SetSize(rad * 2, rad * 2 * p.flat)
        p.t:SetAlpha((1 - u) * p.a)
      end
      p.t:ClearAllPoints()
      p.t:SetPoint("CENTER", layer, "BOTTOMLEFT", p.x, p.y)
      p.t:Show()
    end
  end
end
local function ClearLive()
  for i = #live, 1, -1 do
    local p = live[i]
    p.t:Hide()
    local into = p.pool or (p.spark and sparkPool or p.streak and streakPool or ringPool)
    into[#into + 1] = p.t
    live[i] = nil
  end
end

-- Calm when repeated: how many rains with nothing Rare+ (and under 1g) came in the last two
-- minutes, 0-3; this one counts toward the next
local junkTimes = {}
local function CalmLevel(bestQ, copper)
  local now = GetTime()
  for i = #junkTimes, 1, -1 do if now - junkTimes[i] > CALM_WINDOW then table.remove(junkTimes, i) end end
  if bestQ >= 3 or copper >= 10000 then return 0 end
  local level = On("Calm") and math.min(3, #junkTimes) or 0
  junkTimes[#junkTimes + 1] = now
  return level
end

local function Tick(quality)
  local now = GetTime()
  if now - lastTick < 0.07 then return end -- many bounces at once would be a buzz
  lastTick = now
  if quality >= 3 then ns:PlayTierSound(quality) else ns:PlayBounceSound() end
end

local function MoneyText(copper)
  return ns.MoneyName(copper) -- (LootFeed.lua: the game's coins)
end

-- The backpack button's middle in the layer's coordinates (bottom right if it's hidden)
local function BagPoint()
  local b = not ns.Hosted("rain") and _G.MainMenuBarBackpackButton
  if b and b:IsVisible() then
    local x, y = b:GetCenter()
    if x then
      local r = b:GetEffectiveScale() / layer:GetEffectiveScale()
      return x * r, y * r
    end
  end
  return layer:GetWidth() - 60, 40
end

local function Finish()
  local st = state
  state = nil -- first: hiding the Escape frame below must not skip again
  for _, s in ipairs(sprites) do Release(s) end
  wipe(sprites)
  for _, d in ipairs(dust) do d:Hide() end
  ClearLive()
  if layer then
    layer.windGlow:Hide()
    layer.windCol:Hide()
    layer.dim:Hide()
    layer.bangCore:Hide()
    layer.bangFlash:Hide()
    layer.dim:SetVertexColor(0, 0, 0, 1)
    layer.count:SetAlpha(0)
    layer.money:SetAlpha(0)
    layer.tallyGlow:Hide()
    layer.tallyShine:Hide()
    layer.tally:SetScale(1)
    layer.pulse:Hide()
    layer.bagGlow:Hide()
    layer.groundGlow:Hide()
    layer.groundLine:Hide()
    layer.groundShine:Hide()
    for _, t in ipairs(layer.flashTex) do t:Hide() end
    layer:ClearAllPoints()
    layer:SetAllPoints(UIParent)
  end
  if escFrame and escFrame:IsShown() then escFrame:Hide() end
  if driver then driver:SetScript("OnUpdate", nil) end
  return st
end

-- Escape: end now; what would have stayed still becomes popups, one after another
function Skip()
  local st = Finish()
  if not st then return end
  local keep = {}
  for _, item in ipairs(st.small and {} or st.all) do
    if not st.handedOff[item] and Core.Stays(item, st.stayQuality) then keep[#keep + 1] = item end
  end
  for i, item in ipairs(keep) do
    item.burstBest = st.bestQ -- the best of the haul: an Uncommon beside a Rare goes compact
    C_Timer.After((i - 1) * 0.15, function() ns:ShowLoot(item) end)
  end
end

-- A preview ended: its rain goes, with nothing left to pop up
function ns.StopRain() if state then Finish() end end
function ns.Raining() return state ~= nil end

local Puff -- (defined below; the animations' dust)
-- The animations' motion (picked in docs/mockups/rain-variants.html, round 5). A controller (s.ctl)
-- runs every frame before the physics; it returns true while it moves (or holds) the sprite itself,
-- false to let the physics move it this frame. The best item (Uncommon or better) gets a finale
-- (setting Hang); each ends on the slam (s.slam, OnLand), falling on into the ground under its pull.
local function LaunchSound(st, s)
  if s.coin then st.coinsOut = st.coinsOut + 1 else st.itemsOut = st.itemsOut + 1 end
  local n = s.coin and st.coinsOut or st.itemsOut
  -- calmer repeats (setting Calm): from the second step only every other launch makes a sound
  if st.calm < 2 or n % 2 == 1 then ns:PlayLaunchSound(s.coin, n) end
end
local function Slam(s) s.slam, s.e, s.ctl = true, 0.18, nil end
local function Finale(s) return s.best and not s.coin and s.q >= 2 end

-- Big bang's best (Collapse): held in the core while everything else scatters; the core collapses
-- into it, it trembles, then it drops straight down onto the middle of the ground
local function BangBestCtl(st, s, dt, W, H, k)
  local left = st.collapseAt - st.age
  local tremble = left < 0.3 and (0.3 - left) / 0.3 * 4 * k or 0
  s.x = W / 2 + (math.random() - 0.5) * 2 * tremble
  s.y = st.bangY - s.size / 2 + math.sin(st.age * 3) * 3 * k
  s.vx, s.vy, s.rot = 0, 0, 0
  if left <= 0 then
    Slam(s)
    s.vy = 0
    st.flashA = math.max(st.flashA or 0, 0.7)
    local r, g, b = Light(s.r, s.g, s.b)
    Ring(W / 2, st.bangY, r, g, b, 70 * k, { life = 0.35 })
    return false
  end
  return true
end

-- Where each animation starts a sprite and how it flies (after Launch set it up as a fountain)
local function StyleLaunch(st, s, isBest, W, H, k)
  local style = st.style
  st.t0 = st.t0 or st.age -- (the animation's clock starts with its first launch)
  local fin = Finale(s) and On("Hang")
  if style == "bang" then
    s.hangPending = nil -- (its finale is the core, not the fountain's hang)
    s.x, s.y = W / 2, st.bangY - s.size / 2
    if fin then -- (the core collapses once most of the loot is down: StyleFrame decides when)
      st.collapseAt, st.bangHold = math.huge, s
      s.ctl, s.spin = BangBestCtl, 0
    else -- an even ring, speed by weight; soft walls and a little air so it settles; slow spin
      st.bangN = (st.bangN or 0) + 1
      local ang = st.bangN * GOLDEN + (math.random() - 0.5) * 0.24
      local sp = 1150 * Weight(s) * (0.92 + math.random() * 0.16) * k
      s.vx, s.vy, s.e, s.spin = math.cos(ang) * sp, math.sin(ang) * sp, 0.35, (math.random() - 0.5) * 6
      s.we, s.air = 0.5, 0.9
    end
  elseif style == "burst" then -- the fountain's flight, all at once in a wider fan
    if not st.flashed then
      st.flashed = true
      if st.calm == 0 then st.flashA, st.shake = 0.45, math.max(st.shake, SHAKE_T * 0.4) end -- (calmer repeats: no flash)
      if st.openSize == "small" then LaunchSound(st, s) end -- (no burst sound for a small haul: one whoosh instead)
    end
    if not isBest or not s.hangPending then
      -- an even fan (each piece its own slot across it, in a shuffled order so rarities mix), speed
      -- by weight, slow spin, a low bounce
      if not st.fan then
        st.fan = {}
        local n = math.max(1, st.total)
        for i = 1, n do st.fan[i] = -1 + 2 * (i - 0.5) / n end
        for i = n, 2, -1 do local j = math.random(i); st.fan[i], st.fan[j] = st.fan[j], st.fan[i] end
      end
      local a = (table.remove(st.fan) or (math.random() * 2 - 1)) + (math.random() - 0.5) * 0.08
      local v0 = 800 * (0.8 + 0.2 * Weight(s)) * (0.95 + math.random() * 0.1) * (1 - 0.25 * math.abs(a)) * k
      local from = ns.settings.rainFrom or "ground"
      s.vy = from == "middle" and v0 or Core.LaunchSpeed(v0, s.y, math.max(H * 0.38, bounds.floor + H * 0.13), k)
      s.vx, s.spin, s.e = a * 430 * k, (math.random() - 0.5) * 6, 0.3
      if from == "spread" then s.vx = s.vx * 0.5 end
    end
  end
  -- everything comes out at once: no whoosh per item (the burst's sound covers it)
  s.deferSound = true
end

-- Each frame: the animation's own scenery (the Big bang's core; the flash)
local function Hide(t) if t:IsShown() then t:Hide() end end
local function StyleFrame(st, W, H, k, dt)
  local style = st.style
  local r, g, b = Light(ns.QualityColor(st.bestQ))
  if style == "bang" then
    local cx, cy = W / 2, st.bangY
    if not st.burst then -- the wind-up: a point of light swells and trembles, pulling motes in; the screen dims
      if st.age >= st.bangT then
        -- one crisp ring in the best item's color and a beat of stillness instead of a flash; the
        -- dim fades out (below); half the sparks; a small shake
        st.burst, st.dimFrom = true, st.age
        Ring(cx, cy, r, g, b, 300 * k, { life = 0.6 })
        Spark(cx, cy, r, g, b, math.floor(BURST_SPARKS[math.min(5, st.bestQ)] * 0.7), 420 * k, { grav = 240 * k, drag = 2.2, life = 1.8, size = 7 })
        st.stopT, st.shake = On("Hitstop") and 0.07 or 0, SHAKE_T * 0.35
        if st.openSize == "big" then ns:PlayBurstSound() elseif st.openSize == "medium" then ns:PlayChestPop() end
      else
        local u = st.age / st.bangT
        local pinch = u > 0.85 and 1 - (u - 0.85) / 0.15 * 0.85 or 1 -- (it pinches in, then lets go)
        st.coreSize = (20 + 170 * u * u) * pinch * k
        st.coreJitter = 2.5 * u * k
        layer.dim:SetAlpha(0.25 * u)
        layer.dim:Show()
        st.pull = true
      end
    elseif st.bangHold and st.bangHold.ctl then -- the core holds the best item, pulsing; it collapses into it
      if st.collapseAt == math.huge then -- a quiet moment first: most of the loot down, then it collapses
        local n, down = 0, 0
        for _, o in ipairs(sprites) do
          if o ~= st.bangHold then
            n = n + 1
            if o.resting or (o.bounces > 0 and math.abs(o.vy) < 200 * k) then down = down + 1 end
          end
        end
        if down >= n * 0.8 or st.age > st.t0 + 2.6 then st.collapseAt = math.max(st.age + 0.45, st.t0 + 1) end
      end
      local left = st.collapseAt - st.age
      st.coreSize = (left < 0.3 and 90 * left / 0.3 or 90 + 14 * math.sin(st.age * 6)) * k
      st.coreJitter, st.pull = 0, left < 0.3
    else
      st.coreSize, st.pull = nil, false
    end
    if st.dimFrom then
      local u = (st.age - st.dimFrom) / 0.3
      if u >= 1 then st.dimFrom = nil; layer.dim:Hide() else layer.dim:SetAlpha(0.25 * (1 - u)) end
    end
    if st.coreSize then
      layer.bangCore:SetVertexColor(r, g, b, 1)
      layer.bangCore:SetSize(st.coreSize, st.coreSize)
      layer.bangCore:ClearAllPoints()
      local j = st.coreJitter or 0
      layer.bangCore:SetPoint("CENTER", layer, "BOTTOMLEFT", cx + (math.random() - 0.5) * 2 * j, cy + (math.random() - 0.5) * 2 * j)
      layer.bangCore:SetAlpha(0.9)
      layer.bangCore:Show()
    else Hide(layer.bangCore) end
    if st.pull then
      st.moteT = (st.moteT or 0) - dt
      while st.moteT <= 0 do -- motes pulled in from all around
        st.moteT = st.moteT + 0.02
        local t = table.remove(sparkPool) or Tex(top, "ARTWORK", MEDIA .. "Mote", "ADD")
        t:SetVertexColor(r, g, b, 1)
        -- (they spiral in: the angle turns while the distance shrinks)
        local a, d = math.random() * 2 * math.pi, (130 + math.random() * 110) * k
        live[#live + 1] = { t = t, spark = true, spiral = true, cx = cx, cy = cy, a = a, d = d,
          x = cx + math.cos(a) * d, y = cy + math.sin(a) * d * 0.85, age = 0, life = 0.5, size = 3 + math.random() * 3 }
      end
    end
  end
  if st.flashA then
    st.flashA = st.flashA - dt * 2.2
    if st.flashA <= 0 then st.flashA = nil; layer.bangFlash:Hide()
    else layer.bangFlash:SetAlpha(st.flashA * 0.5); layer.bangFlash:Show() end
  end
end

local function Launch(st, item, isBest, W, H, k)
  local s = Sprite()
  s.item, s.coin, s.best = item, item.coin, isBest
  s.q = item.coin and 0 or (item.quality or 1)
  s.size = item.coin and COIN[item.coin].size or SIZE
  local mid = math.max(H * 0.38, bounds.floor + H * 0.13) -- the middle of the screen
  s.x, s.y = W / 2 + math.random(-20, 20), mid
  s.vx = math.random(-320, 320) * k
  s.vy = (math.random(650, 950) + (s.q >= 3 and 150 or 0)) * k -- the good stuff flies higher
  s.e = 0.45 + math.random() * 0.2
  s.spin = (math.random() - 0.5) * 8
  if s.coin then s.vy, s.e = math.random(500, 850) * k, 0.5 end
  -- junk looks it: dull, smaller, a lower arc and a dead bounce (setting Poor)
  s.dull = not s.coin and s.q == 0 and not isBest and On("Poor") -- the best keeps its moment
  if s.dull then s.size, s.vy, s.e = SIZE * 0.8, s.vy * 0.78, 0.3 end
  if isBest then -- (a gray or white best flies like the rest, only from the middle)
    s.x, s.vx, s.vy, s.e, s.spin = W / 2, 0, s.q >= 2 and Core.BEST_VY * k or s.vy, 0.5, 0
  end
  -- from lower down (setting rainFrom), faster, so everything peaks as high as from the middle
  local from = ns.settings.rainFrom or "ground"
  if from ~= "middle" then
    local y0 = from == "below" and -s.size or bounds.floor
    s.y, s.vy = y0, Core.LaunchSpeed(s.vy, y0, mid, k)
    if from == "spread" and not isBest then s.x = W * (0.25 + math.random() * 0.5) end
  end
  s.rot, s.bounces, s.resting, s.squash = 0, 0, false, 0
  s.tx, s.leaving, s.leaveAt, s.handed, s.inBag, s.alpha, s.shrink = nil, nil, nil, nil, nil, 1, 1
  s.restAge, s.trailT, s.trail = 0, 0, {}
  s.joining, s.mx, s.my, s.delay = nil, nil, nil, nil
  s.ctl, s.deferSound, s.we, s.air = nil, nil, nil, nil
  -- the best hangs at the top of its flight, then slams down (setting Hang: the finale)
  s.hangPending, s.hang, s.slam, s.glintAt = isBest and not item.coin and s.q >= 2 and On("Hang") or nil, nil, nil, nil
  local r, g, b = ns.QualityColor(s.q)
  s.r, s.g, s.b = r, g, b
  s.f.edge:SetVertexColor(0, 0, 0, 1)
  -- a coin is just the game's coin icon, round, no box; an item is its icon in a quality frame
  local icon = s.f.icon
  icon:ClearAllPoints()
  icon:SetDesaturated(false)
  icon:SetVertexColor(1, 1, 1)
  s.f.star:Hide()
  s.twAt, s.twNext = nil, nil
  if s.coin then
    s.f.edge:Hide()
    s.f.border:Hide()
    icon:SetAllPoints()
    icon:SetTexCoord(0, 1, 0, 1)
    icon:SetTexture(COIN[item.coin].file)
  else
    s.f.edge:Show()
    icon:SetPoint("TOPLEFT", 1, -1)
    icon:SetPoint("BOTTOMRIGHT", -1, 1)
    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    icon:SetTexture(item.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
    -- the border: the quality color from Uncommon up, a faint gray below (as in bags)
    if s.q >= 2 then s.f.border:SetVertexColor(r, g, b, 1) else s.f.border:SetVertexColor(0.45, 0.45, 0.45, 0.55) end
    s.f.border:Show()
    if s.dull then
      icon:SetDesaturated(true)
      icon:SetVertexColor(0.6, 0.6, 0.6)
    end
  end
  s.f.glow:SetVertexColor(r, g, b)
  s.f.glow:SetShown(s.q >= 3)
  s.shadow:SetShown(On("Shadows"))
  s.beam:SetVertexColor(r, g, b, 1)
  s.comet:SetVertexColor(math.min(1, r + 0.2), math.min(1, g + 0.2), math.min(1, b + 0.2), 1)
  for _, gh in ipairs(s.ghosts) do gh:SetVertexColor(r, g, b, 1) end
  s.name:SetText(not s.coin and item.name or "")
  s.name:SetTextColor(r, g, b)
  s.f:SetAlpha(1)
  s.f:Show()
  if st.style ~= "fountain" and not item.merged then StyleLaunch(st, s, isBest, W, H, k) end
  sprites[#sprites + 1] = s
  -- launched: a whoosh that climbs through the burst (the best has its moment
  -- on landing; a coin made by a merge has its chime)
  -- (an animation that times the loot itself plays each one's sound at its moment)
  if not isBest and not item.merged and not s.deferSound then LaunchSound(st, s) end
  return s
end

function Puff(x, y, n) -- (the local declared above the animations)
  for _ = 1, n or DUST do
    local d
    for _, c in ipairs(dust) do if not c:IsShown() then d = c; break end end
    if not d then
      d = Tex(layer, "ARTWORK", MEDIA .. "Mote")
      d:SetVertexColor(0.75, 0.68, 0.58, 1)
      dust[#dust + 1] = d
    end
    d.x, d.y = x + (math.random() - 0.5) * SIZE, y
    d.vx, d.vy, d.age = (math.random() - 0.5) * 140, 20 + math.random() * 50, 0
    d:Show()
  end
end

local function OnLand(st, s)
  local k = bounds.k
  if s.coin then
    if s.item.merged then return end -- its chime already rang
    st.coinsLanded = st.coinsLanded + 1
    if s.item.batch then s.item.batch.coinsLanded = s.item.batch.coinsLanded + 1 end
    ns:PlayClink(st.coinsLanded) -- a clink a step higher per coin down
    return
  end
  st.landed = st.landed + 1
  local D = s.slam and Drop(s.q)
  if s.slam then -- the hang was its slow motion; the slam shakes by rarity, with its own boom from Rare
    st.shake = SHAKE_T * D.shake
    if s.q >= 3 then ns:PlaySlamSound() end
  elseif s.best and s.q >= 2 and On("Hitstop") then st.stopT, st.shake = STOP_T, SHAKE_T end -- (not for a gray or white best)
  -- its sound: a Rare+ slam has its own; Rare and better a thud with their touch (always); a gray
  -- the lowest thud; the rest walk the notes (setting Escalate) or tick
  if not (s.slam and s.q >= 3) then
    if s.q >= 3 then ns:PlayStepTick(st.landed, s.q)
    elseif s.dull then ns:PlayStepTick(st.landed, nil, true)
    elseif not (st.calm >= 2 and st.landed % 2 == 0) then -- calmer repeats: every other tick
      if On("Escalate") then ns:PlayStepTick(st.landed) else Tick(0) end
    end
  end
  local x, y = s.x, bounds.floor
  local r, g, b = Light(s.r, s.g, s.b)
  if s.slam then -- by rarity: a shockwave, a white flash in it, a bright line along the ground, sparks
    local m = D.dome
    Dome(x, y, r, g, b, 170 * m * k, { life = 0.5 + 0.1 * m, glowA = 0.5 })
    Dome(x, y, 1, 1, 1, 105 * m * k, { life = 0.4, delay = 0.06, glowA = 0.25 })
    Streak(x, y, r, g, b, 300 * m * k, 6 * k, 1, { life = 0.55 })
    Spark(x, y, r, g, b, D.sparks, 520 * math.sqrt(m) * k, { up = true, grav = 900 * k, size = 7 })
    if s.q >= 4 then -- Epic and up: a second, wider wave a beat later and white sparks
      Dome(x, y, r, g, b, 260 * m * k, { life = 0.8, delay = 0.12, glowA = 0.3 })
      Spark(x, y, 1, 1, 1, math.floor(D.sparks / 3), 640 * k, { up = true, grav = 900 * k, size = 6 })
    end
    if s.q >= 5 then -- Legendary: a third wave and a long line of light across the ground
      Dome(x, y, 1, 0.9, 0.6, 360 * k, { life = 1, delay = 0.24, glowA = 0.2 })
      Streak(x, y, 1, 0.95, 0.8, 700 * k, 10 * k, 1, { life = 0.9 })
    end
    if On("Dust") then Puff(x, y) end
  elseif On("Landings") then -- by rarity: Rare+ a shockwave and sparks, the rest a little dust or none
    if s.q >= 3 then
      Dome(x, y, r, g, b, (42 + 14 * (s.q - 3)) * k, { life = 0.45 })
      Spark(x, y, r, g, b, 5 + 4 * (s.q - 3), 300 * k, { up = true, grav = 800 * k })
      if On("Dust") then Puff(x, y, 4) end
    elseif On("Dust") then
      Puff(x, y, s.q == 2 and 4 or 2)
    end
  elseif On("Dust") then
    Puff(x, y)
  end
  if On("Pulse") and s.q >= 4 then
    st.pulseAge = 0
    layer.pulse:SetVertexColor(s.r, s.g, s.b, 1)
  end
end

-- Everything down, coins that merge up first: each pile gathers on its middle, one after another
local function StartMerge(st)
  st.mergeStarted, st.hold = true, 0
  local i = 0
  for _, m in ipairs(st.merges) do
    if not m.at and not m.done then -- (a topped-up rain: only the new piles; the earlier ones are done)
      i = i + 1
      m.members = {}
      local sum = 0
      for _, s in ipairs(sprites) do
        if s.coin and s.item.group == m.group and not s.leaving then
          m.members[#m.members + 1] = s
          sum = sum + s.x
        end
      end
      if m.members[1] then
        m.x = sum / #m.members
        m.at = st.age + (i - 1) * 0.28
        for j, s in ipairs(m.members) do
          s.joining, s.mx, s.my, s.delay, s.tx = m, s.x, s.y, (j - 1) * 0.02, nil
        end
      else
        m.done = true
      end
    end
  end
end

-- Everything down: the good stuff becomes popups (left to right), the rest gathers or fades
local function Settle(st)
  st.settleAt = st.age
  local order = {}
  for _, s in ipairs(sprites) do if not s.leaving then order[#order + 1] = s end end -- (topped up: what is already leaving carries on)
  table.sort(order, function(a, b) return a.x < b.x end)
  local pd, gd = 0, 0
  local before = st.toGather
  st.vacuum = ns.settings.rainGather == "vacuum"
  local W = layer:GetWidth()
  local bx = BagPoint()
  for _, s in ipairs(order) do
    if not s.coin and Core.Stays(s.item, st.stayQuality) then
      s.leaving, s.leaveAt, pd = "popup", st.age + pd, pd + 0.15
    elseif On("Gather") then
      if st.vacuum then -- after the inhale, in a wave from the bag outward; each its own way
        local far = math.min(1, math.abs(bx - s.x) / W)
        s.inhaleT = INHALE_T + VAC_WAVE * far + math.random() * 0.06
        s.leaving, s.leaveAt = "gather", st.age + s.inhaleT
        s.gatherT = (VAC_T + VAC_FAR * far) * (0.85 + math.random() * 0.35) * (s.coin and 0.85 or 1)
        s.vacArc, s.vacBend = 40 + math.random() * 110, (math.random() - 0.5) * 120 -- (how high it arcs; a sideways bulge)
        s.vacLift, s.vacShake = 6 + math.random() * 12, 2 + math.random() * 4
        s.vacSpin = (8 + math.random() * 12) * (math.random() < 0.5 and -1 or 1)
      else
        s.leaving, s.leaveAt, gd = "gather", st.age + 0.35 + gd, gd + math.min(0.11, 2.8 / #order) * (1 - 0.2 * st.calm) -- one after another (big hauls closer)
        s.gatherT = GATHER_T
      end
      s.sx, s.sy, s.vac = s.x, s.y, st.vacuum -- (its own: a later settle may gather the other way)
      st.toGather = st.toGather + 1
      if s.coin then
        st.coinsToBag = st.coinsToBag + 1
        if s.item.batch then s.item.batch.coinsToBag = s.item.batch.coinsToBag + 1 end
      end
    else
      s.leaving, s.leaveAt = "fade", st.age + 0.35
      -- (Gather switched off during a rain that counts at the bag: it counts as it fades)
      if st.countBag then
        if s.coin then
          st.coinsToBag, st.coinsIn = st.coinsToBag + 1, st.coinsIn + 1
          local b = s.item.batch
          if b then b.coinsToBag, b.coinsIn = b.coinsToBag + 1, b.coinsIn + 1 end
        else
          st.itemsIn = st.itemsIn + 1
        end
      end
    end
  end
  if st.vacuum and st.toGather > before and st.calm < 2 then ns:PlayGatherSound() end -- (the inhale; quiet on calm repeats)
  -- nothing gathers into the bag: the rain resolves on its chord now
  if st.toGather == 0 and st.landed >= 3 and st.calm < 2 and On("Escalate") then ns:PlayRainChord() end
  -- topped up, and this last settle gathers nothing new while the earlier gather is already in: the chord now
  if st.toGather > 0 and st.toGather == before and st.gathered == st.toGather and st.toGather >= 3 and st.calm < 2 then
    ns:PlayRainChord()
  end
end

local function Update(_, dt)
  local st = state
  if not st then return Finish() end
  RefreshFx()
  -- hit-stop: time crawls for a moment while the screen shakes (the layer only moves while shaking)
  if st.stopT > 0 then st.stopT = st.stopT - dt; dt = dt * 0.2 end
  if st.shake > 0 or st.shaken then
    local ox, oy = 0, 0
    if st.shake > 0 then
      st.shake = math.max(0, st.shake - dt * (st.stopT > 0 and 5 or 1))
      local a = 4 * st.shake / SHAKE_T
      ox, oy = (math.random() - 0.5) * 2 * a, (math.random() - 0.5) * 2 * a
    end
    st.shaken = st.shake > 0 -- one last frame puts it back at (0, 0)
    layer:ClearAllPoints()
    layer:SetPoint("TOPLEFT", UIParent, "TOPLEFT", ox, oy)
    layer:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", ox, oy)
  end

  st.age = st.age + dt
  local W, H = layer:GetWidth(), layer:GetHeight()
  local k = H / 768 -- physics constants are tuned for a 768-unit-tall UI
  bounds.left, bounds.right, bounds.k = SIZE, W - SIZE, k
  bounds.floor = 2 + H * (ns.settings.rainFloor or 0) / 100
  bounds.top = st.style == "bang" and H - SIZE or nil -- (the Big bang bounces off the top edge too)
  st.bangY = H * 0.55
  -- the dome clip: everything above the ground line, so shockwaves rise from it as half circles
  if layer.domeFloor ~= bounds.floor then
    layer.domeFloor = bounds.floor
    layer.domeClip:ClearAllPoints()
    layer.domeClip:SetPoint("BOTTOMLEFT", layer, "BOTTOMLEFT", 0, bounds.floor)
    layer.domeClip:SetPoint("TOPRIGHT", layer, "TOPRIGHT", 0, 0)
  end

  if st.style ~= "fountain" then StyleFrame(st, W, H, k, dt) end

  -- the wind-up (setting Windup): a glow swells where the loot comes out, then it bursts
  if st.wind and not st.burst then
    local from = ns.settings.rainFrom or "ground"
    local x = W / 2
    local y = from == "below" and 12 * k or from == "middle" and math.max(H * 0.38, bounds.floor + H * 0.13) or bounds.floor
    local r, g, b = Light(ns.QualityColor(st.bestQ))
    if st.age >= WIND_T then
      st.burst = true
      layer.windGlow:Hide()
      layer.windCol:Hide()
      Dome(x, y, r, g, b, 120 * k, { life = 0.5 })
      Streak(x, y, r, g, b, 200 * k, 5 * k, 0.9, { life = 0.45 })
      Spark(x, y, r, g, b, 14, 420 * k, { up = true, grav = 700 * k, size = 7 })
      if st.openSize == "big" then ns:PlayBurstSound() elseif st.openSize == "medium" then ns:PlayChestPop() end
    else
      local u = st.age / WIND_T
      for _, t in ipairs({ layer.windGlow, layer.windCol }) do t:SetVertexColor(r, g, b, 1) end
      layer.windGlow:SetSize((40 + 140 * u) * k, (14 + 50 * u) * k)
      layer.windGlow:ClearAllPoints()
      layer.windGlow:SetPoint("CENTER", layer, "BOTTOMLEFT", x, y)
      layer.windGlow:SetAlpha(0.85 * u)
      layer.windGlow:Show()
      layer.windCol:SetSize(16, 90 * k * u)
      layer.windCol:ClearAllPoints()
      layer.windCol:SetPoint("BOTTOM", layer, "BOTTOMLEFT", x, y)
      layer.windCol:SetAlpha(0.6 * u)
      layer.windCol:Show()
    end
  end

  -- the sprites launch on schedule (the best a beat after the rest); calmer repeats go quicker
  while st.queue[1] and st.age >= st.nextLaunch do
    Launch(st, table.remove(st.queue, 1), false, W, H, k)
    st.launched = st.launched + 1
    st.nextLaunch = st.nextLaunch + Core.Interval(st.launched, st.total, On("Escalate")) * (1 - 0.15 * st.calm) * STYLE[st.style].pace
    if not st.queue[1] then st.lastLaunch = st.age end
  end
  if st.best and not st.queue[1] then
    st.bestAt = st.bestAt or st.age + BEST_PAUSE * STYLE[st.style].bestPause
    if st.age >= st.bestAt then
      -- (the newest best owns the middle; an earlier one, topped up past, rests like the rest)
      st.bestSprite = Launch(st, st.best, true, W, H, k)
      st.best, st.lastLaunch = nil, st.age
    end
  end

  local allResting = not st.queue[1] and not st.best
  -- coins joining up: each pile hops together, and when its last coin arrives the bigger coin
  -- pops out of a flash with its chime (one pile after another)
  local merging = false
  for _, m in ipairs(st.merges) do
    if m.at and not m.done then merging = true end
    if m.at and not m.done and st.age >= m.at then
      allResting = false
      if not m.started then m.started = true; ns:PlayGatherSound() end
      local arrived = true
      for _, s in ipairs(m.members) do
        local u = math.min(1, math.max(0, (st.age - m.at - s.delay) / JOIN_T))
        local e = u * u
        s.x = s.mx + (m.x - s.mx) * e
        s.y = s.my + math.sin(math.pi * u) * 46 * k
        s.shrink = 1 - 0.35 * e
        if u < 1 then arrived = false end
      end
      if arrived then
        m.done = true
        for i = #sprites, 1, -1 do
          if sprites[i].joining == m then Release(table.remove(sprites, i)) end
        end
        local c = Launch(st, { coin = m.into, merged = true, batch = m.batch }, false, W, H, k)
        c.x, c.y, c.vx, c.vy, c.e, c.spin = m.x, bounds.floor, 0, 430 * k, 0.35, 0
        st.mergesDone = st.mergesDone + 1
        ns:PlayMergeSound(m.into, st.mergesDone)
        st.flashes[#st.flashes + 1] = { x = m.x, y = bounds.floor + c.size / 2, age = 0 }
      end
    elseif m.at and not m.done then
      allResting = false
    end
  end
  local taken
  for _, s in ipairs(sprites) do
    if not s.leaving and not s.joining then
      -- the best's hang: time nearly stops for it at the top, then it drops fast and low-bouncing
      local sdt = dt
      if s.hang then
        s.hang, sdt = s.hang - dt, dt * 0.1
        if s.hang <= 0 then s.hang, s.e, s.slam = nil, 0.18, true end
      end
      -- the slam: it falls on from the top of its hang under gravity and an extra pull (stronger the
      -- rarer), speeding up smoothly into the ground instead of jumping to full speed
      if s.slam and s.bounces == 0 then s.vy = s.vy - Drop(s.q).pull * k * sdt end
      -- an animation moving it itself (the Big bang's core holding the best)
      if s.ctl and s.ctl(st, s, sdt, W, H, k) then
        -- (it moved; the physics waits)
      elseif Core.Advance(s, sdt, bounds) then
        s.squash = SQUASH_T
        if s.bounces == 1 then OnLand(st, s) elseif s.bounces == 2 and not s.coin then Tick(0) end
      end
      if s.hangPending and s.vy <= 0 and not s.resting then -- just past the top of its flight
        s.hangPending, s.hang, s.glintAt = nil, Drop(s.q).hang, st.age
        local r, g, b = Light(s.r, s.g, s.b)
        Spark(s.x, s.y + s.size / 2, r, g, b, 8, 120 * k, { grav = 0, drag = 2, life = 1.2 })
      end
      if not s.resting then
        allResting = false
        s.rot = s.rot + s.spin * sdt
      else
        s.rot = s.rot * (1 - math.min(1, dt * 10)) -- settle upright
        s.restAge = s.restAge + dt
        if not s.tx then
          if s == st.bestSprite then
            s.tx = W / 2 -- the best owns the middle: whatever rests there makes room
            if On("Spacing") then
              for _, o in ipairs(sprites) do if o ~= s and o.tx and math.abs(o.tx - s.tx) < 150 then o.tx = nil end end
            end
          elseif On("Spacing") then
            taken = taken or {}
            wipe(taken)
            for _, o in ipairs(sprites) do
              if o ~= s and o.tx and not o.leaving then
                taken[#taken + 1] = { x = o.tx, half = o.size / 2, wide = On("Names") and o.q >= 3 and not o.coin }
              end
            end
            s.tx = Core.Slot(s.x, { half = s.size / 2, wide = On("Names") and s.q >= 3 and not s.coin },
              taken, bounds.left, bounds.right)
          end
        end
        if s.tx then s.x = s.x + (s.tx - s.x) * math.min(1, dt * 8) end
        -- a resting coin glints now and then: gold often, silver less, copper never
        if s.coin and s.coin ~= "copper" and On("Twinkle") then
          local gold = s.coin == "gold"
          s.twNext = s.twNext or s.restAge + (gold and 0.1 + math.random() * 0.6 or 0.4 + math.random() * 1.6)
          if s.restAge >= s.twNext then
            s.twAt, s.twX, s.twY = s.restAge, (math.random() - 0.5) * 0.6, (math.random() - 0.5) * 0.6
            s.twNext = s.restAge + (gold and 0.7 + math.random() * 1.1 or 2 + math.random() * 2.5)
          end
        end
      end
    end
    if s.squash > 0 then s.squash = s.squash - dt end
    -- a ghost every few frames, so they spread out along the arc instead of hiding under it
    s.trailT = s.trailT + dt
    if s.trailT >= GHOST_EVERY then
      s.trailT = 0
      if ((On("Trails") and s.q >= 3 and not s.coin)) and not s.resting and not s.leaving and s.alpha > 0 then -- (not while held, unseen)
        table.insert(s.trail, 1, { x = s.x, y = s.y, rot = s.rot })
        if #s.trail > GHOSTS then table.remove(s.trail) end
      elseif s.trail[1] then
        table.remove(s.trail)
      end
    end
  end

  -- settle once everything rests (or it's been going long enough), after a moment to look
  if st.lastLaunch and not st.settleAt and (allResting or (not merging and st.age > st.lastLaunch + 4.5)) then
    st.hold = st.hold + dt
    if st.hold >= SETTLE_HOLD * (1 - 0.25 * st.calm) then
      if st.merges[1] and not st.mergeStarted then StartMerge(st) else Settle(st) end
    end
  end

  -- what is leaving (popups, the gather, fading) moves on even while a top-up rains (settleAt cleared);
  -- the rain ends only once it has settled and nothing is left
  local bx, by
  do
    local busy = not st.settleAt
    for _, s in ipairs(sprites) do
      if not s.leaving then
        busy = true
      elseif st.age < s.leaveAt then
        busy = true
        if s.leaving == "gather" and s.vac then -- the inhale: it lifts a little and trembles; air rushes to the bag
          local u = 1 - (s.leaveAt - st.age) / s.inhaleT
          s.x, s.y = s.sx + (math.random() - 0.5) * 2 * s.vacShake * u * k, s.sy + s.vacLift * k * u * u
          if math.random() < dt * 14 then
            if not bx then bx, by = BagPoint() end
            local t = table.remove(sparkPool) or Tex(top, "ARTWORK", MEDIA .. "Mote", "ADD")
            if s.coin then t:SetVertexColor(1, 0.85, 0.4, 1) else t:SetVertexColor(0.9, 0.94, 1, 1) end
            live[#live + 1] = { t = t, spark = true, pull = true, x = s.x, y = s.y, x1 = bx, y1 = by, age = 0, life = 0.3, size = 3 + math.random() * 2 }
          end
        end
      else
        local t = st.age - s.leaveAt
        if s.leaving == "popup" then
          if not s.handed then
            s.handed, st.handedOff[s.item] = true, true
            st.itemsIn = st.itemsIn + 1 -- it counts in the tally as it becomes a popup
            local item = s.item
            item.burstBest = st.bestQ
            if not st.small then ns:ShowLoot(item) end
          end
          s.y = s.y + dt * 500 -- rises toward the popups as it fades
          s.alpha = math.max(0, 1 - t / 0.5)
          if t < 0.5 then busy = true end
        elseif s.leaving == "gather" then
          if not bx then bx, by = BagPoint() end
          local u = math.min(1, t / s.gatherT)
          local vac = s.vac
          local e = vac and u * u * u or u * u -- (the vacuum: slow off the ground, then a rush)
          local y0 = vac and s.sy + s.vacLift * k or s.sy
          local cx, cy = (s.sx + bx) / 2 + (vac and s.vacBend * k or 0), math.max(y0, by) + (vac and s.vacArc or 220) * k
          s.x = (1 - e) * (1 - e) * s.sx + 2 * (1 - e) * e * cx + e * e * bx
          s.y = (1 - e) * (1 - e) * y0 + 2 * (1 - e) * e * cy + e * e * by - s.size / 2
          s.shrink = 1 - (vac and 0.7 or 0.6) * e
          if vac then s.rot = s.rot + s.vacSpin * dt end
          if u >= 1 and not s.inBag then
            s.inBag = true
            st.gathered = st.gathered + 1
            if not s.vac then
              -- the bag takes it in: a small ring and a few sparks in its color
              st.bagBump = 1
              local r, g, b = Light(s.r, s.g, s.b)
              Ring(bx, by, r, g, b, 34 * k, { flat = 1, life = 0.3 })
              Spark(bx, by, r, g, b, 3, 140 * k, { up = true, grav = 400 * k })
            elseif st.gathered == st.toGather then -- the gulp: one pop for everything
              st.bagBump = 2
              Ring(bx, by, 1, 0.9, 0.62, 90 * k, { life = 0.45 })
              Ring(bx, by, 1, 1, 1, 50 * k, { life = 0.35, delay = 0.06 })
              Spark(bx, by + 8, 1, 0.85, 0.3, 16, 300 * k, { up = true, grav = 500 * k, size = 5 })
              Spark(bx, by + 8, 1, 1, 1, 6, 260 * k, { up = true, grav = 500 * k, size = 4 })
              if st.calm < 2 then ns:PlayChestPop() end
            end
            -- the tally counts it; a coin's glint zips up from the bag into the money
            if s.coin then
              st.coinsIn = st.coinsIn + 1
              if s.item.batch then s.item.batch.coinsIn = s.item.batch.coinsIn + 1 end
              Zip(bx, by + 6, bx - 40, by + 36, 1, 0.85, 0.4)
            else
              st.itemsIn = st.itemsIn + 1
            end
            if s.vac then -- (one gulp, not a note each)
            elseif On("Escalate") then ns:PlayBagNote(st.gathered) elseif st.gathered % 3 == 1 then Tick(0) end
            -- the last one in: the rain resolves on a chord (not for calmer repeats)
            -- (topped up while gathering: the chord waits for the last of the new loot)
            if st.gathered == st.toGather and st.settleAt and st.calm < 2 and st.toGather >= 3 then ns:PlayRainChord() end
          end
          if not s.inBag then busy = true end
        else
          s.alpha = math.max(0, 1 - t / FADE_T)
          if t < FADE_T then busy = true end
        end
      end
    end
    if not busy then
      -- everything is in: the tally's final flourish, held a moment before the rain fades
      local total = st.baseCopper
      for _, b in ipairs(st.batches) do total = total + b.copper end
      if not st.flourishAt and (total > 0 or st.itemsIn + st.landed > 0) then
        st.flourishAt, st.richTally = st.age, total >= 10000
        if total >= 100000 then -- 10 gold and up: a burst of sparks from the counter
          if not bx then bx, by = BagPoint() end
          Spark(bx - 40, by + 40, 1, 0.82, 0.3, 30, 320 * k, { up = true, grav = 500 * k, size = 6 })
          Spark(bx - 40, by + 40, 1, 1, 0.9, 10, 260 * k, { up = true, grav = 500 * k, size = 5 })
        end
      end
      if not st.flourishAt or st.age - st.flourishAt >= (st.calm >= 2 and 0.8 or TALLY_HOLD) then
        st.fadeOut = st.fadeOut + dt
        if st.fadeOut >= FADE_T then return Finish() end
      end
    end
  end

  -- what has finished leaving (in the bag, faded, risen into its popup) goes back to the pool, so a long
  -- topped-up chain doesn't keep it all around
  for i = #sprites, 1, -1 do
    local s = sprites[i]
    local t = s.leaving and st.age - s.leaveAt
    if t and (s.inBag or (s.leaving == "popup" and t >= 0.5) or (s.leaving == "fade" and t >= FADE_T)) then
      if s == st.bestSprite then st.bestSprite = nil end
      Release(table.remove(sprites, i))
    end
  end

  -- draw the sprites and what hangs off them
  local floor = bounds.floor
  for _, s in ipairs(sprites) do
    local f = s.f
    if s.inBag then
      f:Hide()
      s.shadow:Hide()
    else
      local size = s.size * s.shrink
      local w, h = size, size
      if s.squash > 0 then -- squashed flat as it hits, springing back a little tall, then settled
        local p = 1 - s.squash / SQUASH_T
        local k2 = math.cos(p * math.pi * 1.5) * (1 - p)
        w, h = size * (1 + 0.35 * k2), size * (1 - 0.3 * k2)
      end
      f:SetSize(w, h)
      f.edge:SetRotation(s.rot)
      f.icon:SetRotation(s.rot)
      f.border:SetRotation(s.rot)
      f.glow:SetRotation(s.rot)
      local tw = s.twAt and not s.leaving and not s.joining and (s.restAge - s.twAt) / TWINKLE_T
      local gl = s.glintAt and (st.age - s.glintAt) / 0.5
      if gl and gl < 1 then -- the best's glint at the top of its hang
        local gs = s.size * 2.6 * math.sin(math.pi * gl)
        f.star:SetSize(gs, gs)
        f.star:SetRotation(gl * 0.8)
        f.star:SetVertexColor(1, 1, 1, 1)
        f.star:ClearAllPoints()
        f.star:SetPoint("CENTER", f, "CENTER", 0, 0)
        f.star:Show()
      elseif tw and tw < 1 then -- the glint swells and fades, turning a little
        local gs = s.size * (s.coin == "gold" and 0.8 or 0.55) * math.sin(math.pi * tw) * 2.2 -- star4 has room around the star
        f.star:SetSize(gs, gs)
        f.star:SetRotation(tw * 0.6)
        f.star:SetVertexColor(1, s.coin == "gold" and 0.94 or 0.97, s.coin == "gold" and 0.7 or 1, 1)
        f.star:ClearAllPoints()
        f.star:SetPoint("CENTER", f, "CENTER", s.twX * s.size, s.twY * s.size)
        f.star:Show()
      elseif f.star:IsShown() then
        f.star:Hide()
      end
      f:SetAlpha(s.alpha)
      f:ClearAllPoints()
      f:SetPoint("BOTTOM", layer, "BOTTOMLEFT", s.x, s.y)
      if s.shadow:IsShown() then
        local near = math.max(0, 1 - (s.y - floor) / (400 * k))
        s.shadow:SetSize(s.size * (0.6 + 0.7 * near), 8 + 6 * near)
        s.shadow:SetAlpha(0.45 * near * s.alpha)
        s.shadow:ClearAllPoints()
        s.shadow:SetPoint("CENTER", layer, "BOTTOMLEFT", s.x, floor - 2)
      end
    end
    -- the comet trail behind a Rare+ best item slamming down (longer the rarer), until it lands
    local D = s.slam and s.q >= 3 and Drop(s.q)
    if D and s.bounces == 0 and not s.resting then
      s.comet:SetSize(s.size * 0.9, math.min(560 * k, -s.vy * 0.22 * D.trail))
      s.comet:ClearAllPoints()
      s.comet:SetPoint("BOTTOM", layer, "BOTTOMLEFT", s.x, s.y + s.size * 0.4)
      s.comet:SetAlpha(0.95)
      s.comet:Show()
    elseif s.comet:IsShown() then
      s.comet:Hide()
    end
    -- the beam and the name: Rare+ at rest, until it leaves
    local good = s.q >= 3 and not s.coin and s.resting and (not s.leaving or s.leaving == "popup")
    local fadeIn = math.min(1, s.restAge / 0.3) * s.alpha
    if good and On("Beam") then
      local bh = (s.best and 260 or 170) * k
      s.beam:SetSize(30, bh)
      s.beam:ClearAllPoints()
      s.beam:SetPoint("BOTTOM", layer, "BOTTOMLEFT", s.x, s.y + 4)
      s.beam:SetAlpha(fadeIn * 0.9)
      s.beam:Show()
    elseif s.beam:IsShown() then
      s.beam:Hide()
    end
    if good and On("Names") and not s.leaving then
      s.name:ClearAllPoints()
      s.name:SetPoint("BOTTOM", layer, "BOTTOMLEFT", s.x, s.y + SIZE + 8)
      s.name:SetAlpha(fadeIn)
      s.name:Show()
    elseif s.name:IsShown() then
      s.name:Hide()
    end
    if s.trail[1] or s.ghostsShown then -- most sprites (all coins) never trail: skip them cheaply
      for i, gh in ipairs(s.ghosts) do
        local p = s.trail[i]
        if p then
          local u = i / (#s.trail + 1)
          local gs = s.size * (1 - 0.45 * u)
          gh:SetSize(gs, gs)
          gh:SetRotation(p.rot)
          gh:SetAlpha(0.45 * (1 - u))
          gh:ClearAllPoints()
          gh:SetPoint("CENTER", layer, "BOTTOMLEFT", p.x, p.y + s.size / 2)
          gh:Show()
        elseif gh:IsShown() then
          gh:Hide()
        end
      end
      s.ghostsShown = s.trail[1] ~= nil
    end
  end

  for _, d in ipairs(dust) do
    if d:IsShown() then
      d.age = d.age + dt
      if d.age >= 0.45 then
        d:Hide()
      else
        d.x, d.y, d.vy = d.x + d.vx * dt, d.y + d.vy * dt, d.vy - 60 * dt
        local u = d.age / 0.45
        d:SetSize(6 + 14 * u, 6 + 14 * u)
        d:SetAlpha(0.5 * (1 - u))
        d:ClearAllPoints()
        d:SetPoint("CENTER", layer, "BOTTOMLEFT", d.x, d.y)
      end
    end
  end

  -- the ground line: fades in at the first landing and out with the rain
  if On("Ground") and (st.landed > 0 or st.coinsLanded > 0) then
    st.lineA = math.min(1, (st.lineA or 0) + dt * 3)
    local a = st.lineA * (st.fadeOut > 0 and math.max(0, 1 - st.fadeOut / FADE_T) or 1)
    local lw = W * 0.8
    layer.groundGlow:SetSize(lw, 70 * k)
    layer.groundGlow:ClearAllPoints()
    layer.groundGlow:SetPoint("CENTER", layer, "BOTTOMLEFT", W / 2, floor)
    layer.groundGlow:SetAlpha(0.22 * a)
    layer.groundLine:SetSize(lw, 4)
    layer.groundLine:ClearAllPoints()
    layer.groundLine:SetPoint("CENTER", layer, "BOTTOMLEFT", W / 2, floor)
    layer.groundLine:SetAlpha(0.75 * a)
    local u = (st.age * 0.3) % 1 -- the shimmer crosses in a bit over 3 s, brightest mid-way
    layer.groundShine:SetSize(110, 10)
    layer.groundShine:ClearAllPoints()
    layer.groundShine:SetPoint("CENTER", layer, "BOTTOMLEFT", W * 0.1 + u * lw, floor)
    layer.groundShine:SetAlpha(0.8 * a * math.sin(math.pi * u))
    layer.groundGlow:Show()
    layer.groundLine:Show()
    layer.groundShine:Show()
  elseif layer.groundLine:IsShown() then
    layer.groundGlow:Hide()
    layer.groundLine:Hide()
    layer.groundShine:Hide()
  end

  UpdateLive(dt)

  -- the edge glow, the bag's flash, the counter and the money total
  if st.pulseAge then
    st.pulseAge = st.pulseAge + dt
    if st.pulseAge >= PULSE_T then
      st.pulseAge = nil
      layer.pulse:Hide()
    else
      layer.pulse:SetAlpha(math.sin(math.pi * st.pulseAge / PULSE_T) * 0.55)
      layer.pulse:Show()
    end
  end
  -- a burst of light where a pile of coins joined up
  for i, fl in ipairs(st.flashes) do
    local t = layer.flashTex[i]
    if not t then
      t = Tex(top, "ARTWORK", MEDIA .. "Glow", "ADD")
      t:SetVertexColor(1, 0.95, 0.75)
      layer.flashTex[i] = t
    end
    fl.age = fl.age + dt
    local u = fl.age / FLASH_T
    if u >= 1 then
      t:Hide()
    else
      local size = 30 + 90 * u
      t:SetSize(size, size)
      t:ClearAllPoints()
      t:SetPoint("CENTER", layer, "BOTTOMLEFT", fl.x, fl.y)
      t:SetAlpha(1 - u)
      t:Show()
    end
  end
  if st.bagBump > 0 then
    if not bx then bx, by = BagPoint() end
    st.bagBump = math.max(0, st.bagBump - dt * 4)
    layer.bagGlow:SetSize(70 + 50 * st.bagBump, 70 + 50 * st.bagBump)
    layer.bagGlow:ClearAllPoints()
    layer.bagGlow:SetPoint("CENTER", layer, "BOTTOMLEFT", bx, by)
    layer.bagGlow:SetAlpha(math.min(1, st.bagBump))
    layer.bagGlow:Show()
  elseif layer.bagGlow:IsShown() then
    layer.bagGlow:Hide()
  end
  -- the tally, right above the bag: what has gone in so far (with Gather off: what has landed);
  -- once everything is in (the flourish) it shows the full amount
  local textAlpha = st.fadeOut > 0 and math.max(0, 1 - st.fadeOut / FADE_T) or 1
  if not bx then bx, by = BagPoint() end
  -- (each burst's money by its own coins: a topped-up rain keeps counting up)
  local items = st.countBag and st.itemsIn or st.landed
  local shown = 0
  for _, b in ipairs(st.batches) do
    local coinFrac
    if b.full then
      coinFrac = 1
    elseif st.countBag then
      coinFrac = b.coinsToBag > 0 and b.coinsIn / b.coinsToBag or (st.flourishAt and 1 or 0)
    else
      coinFrac = st.flourishAt and 1 or (b.coins > 0 and b.coinsLanded / b.coins or 0)
    end
    shown = shown + math.floor(b.copper * math.min(1, coinFrac) + 0.5)
  end
  st.shownCopper = shown
  local copperShown = st.baseCopper + st.shownCopper
  local itemsShown = items > 0 and items + st.extra or 0
  -- the text changes only when a number goes up, and then it pops
  local key = copperShown * 1000 + itemsShown
  if key ~= st.tallyKey then
    if st.tallyKey then st.tallyPop = 1 end
    st.tallyKey = key
    layer.count:SetText(itemsShown > 0 and ("+%d"):format(itemsShown) or "")
    layer.money:SetText(copperShown > 0 and MoneyText(copperShown) or "")
    -- the shimmer's clip covers what's showing: the money and the count, or just the count
    layer.tallyClip:ClearAllPoints()
    layer.tallyClip:SetPoint("TOPLEFT", copperShown > 0 and layer.money or layer.count, "TOPLEFT", -4, 4)
    layer.tallyClip:SetPoint("BOTTOMRIGHT", layer.count, "BOTTOMRIGHT", 4, -4)
    if copperShown > 0 and itemsShown == 0 then
      layer.tallyClip:SetPoint("BOTTOMRIGHT", layer.money, "BOTTOMRIGHT", 4, -4)
    end
  end
  layer.count:SetAlpha(textAlpha)
  layer.money:SetAlpha(textAlpha)
  st.tallyPop = math.max(0, st.tallyPop - dt * 6)
  local scale = 1 + 0.28 * st.tallyPop * st.tallyPop
  -- the final flourish: a punch, a shimmer across it, a gold glow from 1 gold
  local f = st.flourishAt and st.age - st.flourishAt
  if f and f < 0.45 then scale = scale + 0.4 * math.sin(math.pi * f / 0.45) end
  local su = f and (f - 0.1) / 0.6
  if su and su >= 0 and su < 1 then
    local cw, ch = layer.tallyClip:GetWidth(), layer.tallyClip:GetHeight()
    layer.tallyShine:SetSize(40, ch * 2.5)
    layer.tallyShine:ClearAllPoints()
    layer.tallyShine:SetPoint("CENTER", layer.tallyClip, "LEFT", -20 + (cw + 40) * su, 0)
    layer.tallyShine:Show()
  elseif layer.tallyShine:IsShown() then
    layer.tallyShine:Hide()
  end
  if f and st.richTally then
    if not layer.tallyGlow:IsShown() then layer.tallyGlow:SetSize(layer.money:GetStringWidth() + 90, 64) end
    layer.tallyGlow:SetAlpha(math.min(1, f / 0.3) * 0.7 * textAlpha)
    layer.tallyGlow:Show()
  end
  -- above the bag, kept on screen (a bar addon may move the bag button to an edge)
  local tw = layer.money:GetStringWidth() + layer.count:GetStringWidth() + 16
  local tx = math.min(math.max(bx + 24, tw * scale + 12), W - 8)
  local ty = math.min(by + 26, H - 40 * scale)
  if scale ~= st.tallyScale or tx ~= st.tallyX or ty ~= st.tallyY then
    st.tallyScale, st.tallyX, st.tallyY = scale, tx, ty
    layer.tally:SetScale(scale)
    layer.tally:ClearAllPoints()
    layer.tally:SetPoint("BOTTOMRIGHT", layer, "BOTTOMLEFT", tx / scale, ty / scale)
  end
end

-- One burst's money: its coins and piles carry it, so the tally counts each burst's coins toward its
-- own amount (a rain topped up mid-way keeps counting up instead of jumping)
local function NewBatch(plan, merges, copper)
  local b = { copper = copper, coins = #plan, coinsLanded = 0, coinsIn = 0, coinsToBag = 0 }
  for i, c in ipairs(plan) do
    if type(c) ~= "table" then c = { coin = c }; plan[i] = c end
    c.batch = b
  end
  for _, m in ipairs(merges) do m.batch = b end
  return b
end

-- Top up (GitHub #3, docs/rain-chain.md): a new burst while a rain is going joins it. Its loot goes
-- into the launch line and comes out at once (no wind-up); what is down stays, running merges finish,
-- what is leaving carries on; once the new loot is down it merges and settles; the tally keeps counting
-- and its ending plays once, after the last
local function TopUp(st, items, copper)
  local list = Core.LaunchOrder(items)
  -- room: items on screen still to come down or settle (coins and what is leaving don't count)
  local busy = st.best and 1 or 0
  for _, s in ipairs(sprites) do if not s.coin and not s.leaving then busy = busy + 1 end end
  for _, it in ipairs(st.queue) do if not it.coin then busy = busy + 1 end end
  local room = math.max(0, MAX_SPRITES - busy)
  if #list > room then -- keep the best; the rest only count (good ones still get their popup)
    local cut, pops = #list - room, 0
    for i = 1, cut do
      local it = list[i]
      if Core.Stays(it, st.stayQuality) then
        st.handedOff[it], it.burstBest, pops = true, st.bestQ, pops + 1
        C_Timer.After((pops - 1) * 0.15, function() ns:ShowLoot(it) end)
      else
        st.extra = st.extra + 1
      end
    end
    local trimmed = {}
    for i = cut + 1, #list do trimmed[#trimmed + 1] = list[i] end
    list = trimmed
  end
  for _, it in ipairs(items) do
    st.all[#st.all + 1] = it
    st.bestQ = math.max(st.bestQ, it.quality or 0)
  end
  local plan, merges = {}, {}
  if On("Coins") then
    if On("Merge") then plan, merges = Core.MergePlan(copper) else plan = Core.CoinPlan(copper) end
  end
  if not list[1] and not plan[1] then return end -- (nothing to show: the rain carries on as it was)
  local b = NewBatch(plan, merges, #plan > 0 and copper or 0)
  st.batches[#st.batches + 1] = b
  -- its piles join the rain's (numbered on from them)
  for _, c in ipairs(plan) do if c.group then c.group = c.group + st.groups end end
  for _, m in ipairs(merges) do
    m.group = m.group + st.groups
    st.merges[#st.merges + 1] = m
  end
  st.groups = st.groups + #merges
  if merges[1] then st.mergeStarted = false end
  -- its best gets the show unless a better one is still waiting to fly (then it flies with the rest),
  -- or the Big bang's core still holds one (one core at a time)
  local held = st.bangHold and st.bangHold.ctl
  if On("Best") and not held and (#list > 1 or (#list == 1 and (#plan > 0 or (list[1].quality or 0) >= 2))) then
    local top = list[#list]
    if not st.best then
      st.best = table.remove(list)
    elseif (top.quality or 0) > (st.best.quality or 0) then
      list[#list] = st.best
      st.best = top
    end
    st.bestAt = nil
    if st.style == "bang" then st.t0 = nil end -- (the new core's quiet moment counts from its own loot)
  end
  for _, it in ipairs(Core.Mix(list, plan)) do st.queue[#st.queue + 1] = it end
  -- Quick burst and Big bang launch without a whoosh per item (their burst has the sound): one for this
  if st.style ~= "fountain" and st.calm < 2 then ns:PlayChestPop() end
  st.total = st.total + #list + #plan
  if st.nextLaunch < st.age then st.nextLaunch = st.age end
  -- back to raining: the settle and the tally's ending wait for the new loot (money already counted in
  -- full stays in full)
  if st.flourishAt then
    for _, ob in ipairs(st.batches) do if ob ~= b then ob.full = true end end
  end
  st.settleAt, st.lastLaunch, st.hold = nil, nil, 0
  st.flourishAt, st.fadeOut, st.richTally = nil, 0, nil
  layer.tallyGlow:Hide()
  layer.tallyShine:Hide()
end

-- items: list of item data (ns.ItemData); copper: money looted with them (optional).
-- Plays the rain; Rare+ (setting) end as popups.
function ns:Rain(items, copper, test)
  copper = copper or 0
  RefreshFx()
  local baseCopper = 0
  -- a test (the settings' Test buttons) replaces a rain that's still running instead of joining it,
  -- so each test shows only its own items
  if state and test then Finish() end
  -- a new burst while one is going (GitHub #3, docs/rain-chain.md: Top up): it joins it, whatever the
  -- rain is doing; nothing restarts, vanishes or waits
  if state then return TopUp(state, items, copper) end
  Layer()
  local list = Core.LaunchOrder(items)
  local extra = 0
  if #list > MAX_SPRITES then -- keep the best MAX_SPRITES; the rest only count
    local cut = #list - MAX_SPRITES
    extra = extra + cut
    local trimmed = {}
    for i = cut + 1, #list do trimmed[#trimmed + 1] = list[i] end
    list = trimmed
  end
  local all = {}
  for i, it in ipairs(list) do all[i] = it end
  local best
  local plan, merges = {}, {}
  if On("Coins") then
    if On("Merge") then plan, merges = Core.MergePlan(copper) else plan = Core.CoinPlan(copper) end
  end
  local coins = #plan
  local batch = NewBatch(plan, merges, coins > 0 and copper or 0)
  -- the best flies last; a lone item (a quest reward) does too when coins rain with it
  -- (a lone green or better also does: it rains alone through Always rain for, and gets its show)
  if On("Best") and (#list > 1 or (#list == 1 and (coins > 0 or (list[1].quality or 0) >= 2))) then best = table.remove(list) end
  if not list[1] and not best and coins == 0 then return end
  local queue = Core.Mix(list, plan)
  local bestQ = 0
  for _, it in ipairs(all) do bestQ = math.max(bestQ, it.quality or 0) end
  -- test rains (the settings' Test buttons) neither count toward the calm nor get calmed
  local calm = test and 0 or CalmLevel(bestQ, copper)
  local style = ns.RainStyle()
  local wind = On("Windup") and calm == 0 and STYLE[style].wind
  local bang = style == "bang"
  local bangT = (calm == 0 and On("Windup")) and BANG_T or 0 -- (its wind-up: not for calmer repeats, or with Wind-up off)
  state = {
    style = style,
    age = 0, nextLaunch = 0, queue = queue, launched = 0, total = #queue, best = best, extra = extra,
    all = all, handedOff = {}, stayQuality = ns.settings.stayQuality or 3,
    landed = 0, copper = coins > 0 and copper or 0, coins = coins, coinsLanded = 0, shownCopper = 0,
    baseCopper = On("Coins") and baseCopper or 0,
    hold = 0, fadeOut = 0, gathered = 0, bagBump = 0, stopT = 0, shake = 0,
    merges = merges, mergesDone = 0, flashes = {}, coinsOut = 0, itemsOut = 0, bestQ = bestQ,
    calm = calm, wind = wind, burst = false,
    coinsIn = 0, itemsIn = 0, coinsToBag = 0, tallyPop = 0, countBag = On("Gather"),
    small = ns.Hosted("rain"), -- (in a settings page's preview: nothing becomes a popup)
    batches = { batch }, groups = #merges, toGather = 0,
  }
  if wind then state.nextLaunch = WIND_T end -- the loot comes out with the burst
  if bang then state.nextLaunch, state.bangT = bangT, bangT elseif style == "bang" then state.burst = true end
  layer.count:SetText("")
  layer.money:SetText("")
  layer.money:SetAlpha(1)
  if On("Escape") then escFrame:Show() end
  -- the burst's sound, as big as the haul (setting openSound); with the wind-up it plays at the
  -- burst; calmer repeats skip it
  local open = ns.settings.openSound or "size"
  local size = open == "always" and "big" or open == "never" and "small" or Core.HaulSize(all, copper)
  if calm > 0 then size = "small" end
  state.openSize = size
  if not wind and not bang then
    if size == "big" then ns:PlayBurstSound() elseif size == "medium" then ns:PlayChestPop() end
  end
  driver:SetScript("OnUpdate", Update)
end
