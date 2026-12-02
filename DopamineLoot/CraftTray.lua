-- Dopamine Loot Create All pile: the market stall (docs/mockups/pile.html, locked 2026-12-01, docs/pile.md
-- "FINAL"; this replaces 1.3's H3 Tumble heap). During a Create All a strip slides out from under the
-- profession window: a striped awning in the profession's colour unrolls from the window's edge and a lantern
-- flickers on. Each item made drops out of the window's edge onto the awning (it gives like a trampoline),
-- tumbles down, hops off the scalloped edge and lands in its spot on a two-tier counter (13 spots a row, the
-- front row first, from the middle out). A spot's second item grows a corked glass jar around it (the goods
-- become minis inside); each further one pops the cork and drops in (a label shows the count past 8). A chalk
-- signpost on the bottom shelf counts. The end: the awning bellies and trembles while the goods jiggle, holds,
-- then snaps taut (a puff, a shower of glints), sending a ripple along its edge and a hop wave across the
-- goods; then the lantern is snuffed, the awning furls and the strip slides back. Sound: "Wooden market"
-- (Media/Pile*.ogg, rendered from the mockup), repeats stepping down after the 3rd and 8th item.
-- Sizes and times are the mockup's (strip-local px, y down from the strip's top); only for Create All (two
-- items or more); anchored to ProfessionsFrame (read only), or the screen's left side for the tests.
local _, ns = ...

local MEDIA = "Interface\\AddOns\\DopamineLoot\\Media\\"
local WHITE, ROUND, RIM, CIRCLE, GLOW = "Interface\\Buttons\\WHITE8X8", MEDIA .. "RoundRect", MEDIA .. "RoundRim", MEDIA .. "Circle", MEDIA .. "Glow"
local BORDER, STAR = "Interface\\COMMON\\WhiteIconFrame", "Interface\\Cooldown\\star4"
local DH, AWY, AWB = 150, 2, 40                 -- the strip's height; the awning's top and its resting bottom
local CT, BACKT = DH - 28, DH - 68              -- the front shelf's top, the back tier's top
local ICON, SPOTW, SPOTS = 24, 32, 26           -- goods' size, the spacing of spots, spots on the counter (2 x 13)
local E0 = 1.6                                  -- the end: the close starts here (the lantern, the furl)
local OPEN_T, CLOSE_T = 0.3, 0.3

-- the awning's stripes: the profession's colour (the mockup's bar colours) muted toward brown, and cream
local PROF_HEX = { Blacksmithing = "c0300a", Leatherworking = "6a3a14", Tailoring = "8a7a5a", Alchemy = "5a2a9a",
  Cooking = "8a5a10", Engineering = "4a5a6a", Enchanting = "4a3a9a", ["First Aid"] = "9a2a2a", Mining = "6a5a4a" }
local DEFAULT_HEX = "8a3a2a"
local CREAM = { 0.847, 0.784, 0.627 }
-- the landing notes (the mockup's note(i)): the scale's steps in this order
local SEQ = { 0, 2, 1, 3, 2, 4, 1, 3 }

local strip, content, edges, sign
local T = {}            -- every texture we made, by role
local state             -- the batch on screen: { b, t, W, cx, items, spots, made, dents, fx, finT, closeT, ... }

local function On() return not ns.settings.noCraft and not ns.settings.noCraftTray and ns.settings.enabled ~= false end
local function R(a, b) return a + math.random() * (b - a) end
local function clamp(v) return v < 0 and 0 or (v > 1 and 1 or v) end
local function lerp(a, b, u) return a + (b - a) * u end
local function eOut(u) return 1 - (1 - u) ^ 3 end
local function eIn(u) return u * u end
local function sstep(u) return u * u * (3 - 2 * u) end
local function rnd(i) local x = math.sin(i * 127.1 + 311.7) * 43758.5453; return x - math.floor(x) end -- (the mockup's seeded random)
local function Hex(h) return tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255 end
local function Mute(h, k) local r, g, b = Hex(h); return r * (1 - k) + 42 / 255 * k, g * (1 - k) + 30 / 255 * k, b * (1 - k) + 20 / 255 * k end
local function Step(i) return i < 3 and 1 or (i < 8 and 2 or 3) end -- the sound's loudness step (full, .6, .38)
local function Sound(name) ns:PlayGatherFx(name) end

-- ---------- textures ----------
local function Tex(layer, sub, file, r, g, b, a)
  local t = content:CreateTexture(nil, layer, nil, sub)
  t:SetTexture(file or WHITE)
  if r then t:SetVertexColor(r, g, b, a or 1) end
  return t
end
local function HexTex(layer, sub, file, h, a) local r, g, b = Hex(h); return Tex(layer, sub, file, r, g, b, a) end
-- a texture's box in strip px: left, top, width, height (y down)
local function Box(t, x, y, w, h)
  t:ClearAllPoints()
  t:SetPoint("TOPLEFT", content, "TOPLEFT", x, -y)
  t:SetSize(math.max(0.1, w), math.max(0.1, h))
end
local function At(t, x, y, w, h) Box(t, x - w / 2, y - h / 2, w, h) end -- (centered)
local function VGrad(t, top, bottom) -- top/bottom = { r, g, b, a }
  if not pcall(t.SetGradient, t, "VERTICAL", CreateColor(bottom[1], bottom[2], bottom[3], bottom[4] or 1), CreateColor(top[1], top[2], top[3], top[4] or 1)) then
    t:SetVertexColor(top[1], top[2], top[3], top[4] or 1)
  end
end
local function HGrad(t, l, r) if not pcall(t.SetGradient, t, "HORIZONTAL", CreateColor(l[1], l[2], l[3], 1), CreateColor(r[1], r[2], r[3], 1)) then t:SetVertexColor(l[1], l[2], l[3]) end end
local function C(h, a) local r, g, b = Hex(h); return { r, g, b, a or 1 } end

-- an item icon with its quality border (the mockup's icon(): a dark square, the glyph, a quality stroke)
local function NewIcon(layer, sub)
  local it = { tex = Tex(layer, sub), border = Tex(layer, sub + 1, BORDER) }
  it.border:SetAllPoints(it.tex)
  return it
end
local function ShowIcon(it, icon, q, x, y, size, rot, a)
  it.tex:SetTexture(icon or "Interface\\Icons\\INV_Misc_QuestionMark")
  it.tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
  At(it.tex, x, y, size, size)
  it.tex:SetRotation(rot or 0); it.border:SetRotation(rot or 0)
  local c = q and q >= 2 and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q]
  if c then it.border:SetVertexColor(c.r, c.g, c.b, 1) else it.border:SetVertexColor(0.92, 0.92, 0.92, 0.9) end
  it.tex:SetAlpha(a or 1); it.border:SetAlpha(a or 1)
  it.tex:Show(); it.border:Show()
end
local function HideIcon(it) it.tex:Hide(); it.border:Hide() end

-- a stroked rounded box: the stroke colour behind, the fill inset by the stroke's width
local function NewPlate(layer, sub, fill, stroke)
  return { o = HexTex(layer, sub, ROUND, stroke), i = HexTex(layer, sub + 1, ROUND, fill) }
end
local function PlaceBox(p, x, y, w, h, sw) Box(p.o, x - sw / 2, y - sw / 2, w + sw, h + sw); Box(p.i, x + sw / 2, y + sw / 2, w - sw, h - sw) end

local function Pool(list, make) for _, q in ipairs(list) do if not q.on then return q end end; local q = make(); list[#list + 1] = q; return q end

-- ---------- the stall's fixed parts ----------
local function Create()
  strip = CreateFrame("Frame", nil, UIParent)
  strip:SetClipsChildren(true)
  strip:Hide()
  content = CreateFrame("Frame", nil, strip)
  content:SetHeight(DH)
  -- the strip's frame (the mockup's 3 px #4a4036 stroke; the top edge sits under the window)
  edges = {}
  local ef = CreateFrame("Frame", nil, strip) -- (its own frame, above the content's)
  ef:SetAllPoints(strip)
  edges.frame = ef
  for k = 1, 3 do local e = ef:CreateTexture(nil, "OVERLAY", nil, 7); e:SetTexture(WHITE); e:SetVertexColor(Hex("4a4036")); edges[k] = e end
  edges[1]:SetPoint("TOPLEFT"); edges[1]:SetPoint("BOTTOMLEFT"); edges[1]:SetWidth(3)
  edges[2]:SetPoint("TOPRIGHT"); edges[2]:SetPoint("BOTTOMRIGHT"); edges[2]:SetWidth(3)
  edges[3]:SetPoint("BOTTOMLEFT"); edges[3]:SetPoint("BOTTOMRIGHT"); edges[3]:SetHeight(3)

  T.bg = Tex("BACKGROUND", 0); VGrad(T.bg, C("1c150e"), C("120d08"))
  T.glow = Tex("BACKGROUND", 1, GLOW, 1, 0.745, 0.353)
  T.postL = HexTex("BORDER", 0, WHITE, "4a3420"); T.postR = HexTex("BORDER", 0, WHITE, "4a3420")
  T.back = Tex("BORDER", 1); VGrad(T.back, C("6a4a2c"), C("4a3220"))
  T.backHi = Tex("BORDER", 2, WHITE, 1, 0.92, 0.745, 0.25)
  T.front = Tex("BORDER", 1); VGrad(T.front, C("8a6a44"), C("5a4028"))
  T.frontHi = Tex("BORDER", 2, WHITE, 1, 0.92, 0.745, 0.35)
  T.lantLine = HexTex("BORDER", 3, WHITE, "2a1c10")
  T.lant = NewPlate("BORDER", 4, "ffc860", "3a2818")
  -- the signpost: a pole, its shadow, a chalkboard and the count in chalk
  T.pole = HexTex("BORDER", 3, WHITE, "5a4028")
  T.poleShadow = Tex("BORDER", 2, CIRCLE, 0, 0, 0, 0.35)
  T.board = NewPlate("BORDER", 4, "1c2420", "6a4a2c")
  sign = content:CreateFontString(nil, "ARTWORK")
  sign:SetFont("Fonts\\FRIZQT__.TTF", 10, "")
  sign:SetTextColor(0.94, 0.94, 0.9, 0.85)
  -- the awning: stripes in 8 px slices (each follows the edge's ripple), a scallop under each stripe, the shade,
  -- the gold edge line, and the furled roll
  T.slices, T.scallops = {}, {}
  T.shadeTop = Tex("OVERLAY", 1); VGrad(T.shadeTop, { 0, 0, 0, 0.45 }, { 0, 0, 0, 0 })
  T.shadeBot = Tex("OVERLAY", 1); VGrad(T.shadeBot, { 0, 0, 0, 0 }, { 0, 0, 0, 0.15 })
  T.gold = HexTex("OVERLAY", 2, WHITE, "b08a3a")
  T.rollL = Tex("OVERLAY", 2); T.rollR = Tex("OVERLAY", 2)
  T.items, T.spots, T.fx, T.glints = {}, {}, {}, {}
  T.wisp = {}
  for k = 1, 11 do T.wisp[k] = Tex("OVERLAY", 3, MEDIA .. "Mote", 0.78, 0.78, 0.78) end
end

-- the awning's stripes for this width and profession
local function Stripes(W, prof)
  local r1, g1, b1 = Mute(PROF_HEX[prof or ""] or DEFAULT_HEX, 0.3)
  local n = math.ceil((W - 16) / 32)
  for s = 0, n - 1 do
    local cr, cg, cb = r1, g1, b1
    if s % 2 == 1 then cr, cg, cb = CREAM[1], CREAM[2], CREAM[3] end
    for q = 1, 4 do
      local k = s * 4 + q
      local t = T.slices[k] or Tex("OVERLAY", 0); T.slices[k] = t
      t:SetVertexColor(cr, cg, cb, 1); t:Show()
    end
    local sc = T.scallops[s + 1] or Tex("OVERLAY", 0, CIRCLE); T.scallops[s + 1] = sc
    sc:SetTexCoord(0, 1, 0.5, 1) -- (the circle's lower half)
    sc:SetVertexColor(cr, cg, cb, 1); sc:Show()
  end
  for k = n * 4 + 1, #T.slices do T.slices[k]:Hide() end
  for k = n + 1, #T.scallops do T.scallops[k]:Hide() end
  HGrad(T.rollL, { r1, g1, b1 }, CREAM); HGrad(T.rollR, CREAM, { r1, g1, b1 })
  return n
end

-- ---------- the end's helpers (the mockup's ENDS.combo) ----------
local function Belly(f)
  if f < 0 then return 0 end
  if f < 0.6 then return 7 * sstep(f / 0.6) + math.sin(state.t * 40) * 1.4 * (f / 0.6) end
  if f < 0.75 then return 7 end
  local k = f - 0.75
  if k < 0.05 then return lerp(7, -5, k / 0.05) end
  return -5 * math.exp(-(k - 0.05) * 10) * math.cos((k - 0.05) * 30)
end
local function GoodsOff(f, x) -- the goods: a jiggle while the awning bellies, then the hop wave left to right
  if f < 0 then return 0, 0 end
  if f < 0.6 then return math.sin(state.t * 45 + x) * 1.2 * (f / 0.6), 0 end
  local a = f - 0.78 - x / 700
  return 0, (a > 0 and a < 0.28) and -10 * math.sin(math.pi * a / 0.28) or 0
end
local function Edge(x) -- the awning edge's ripple at x (the dents: an item's bounce, the snap's ripple)
  local d = 0
  for _, dd in ipairs(state.dents) do
    local a = state.t - dd.t0
    if a > 0 and a < 1.2 then d = d + dd.a * math.exp(-((x - dd.x) / 40) ^ 2) * math.exp(-a * 6) * math.cos(a * 24) end
  end
  return d
end

-- the spot k's place on the counter: the front row first, from the middle out
local function SpotXY(k)
  local row, j = k < 13 and 0 or 1, k % 13
  local c = (j % 2 == 1 and -1 or 1) * math.ceil(j / 2)
  return state.cx + c * SPOTW, row == 1 and BACKT - 12 or CT - 12, row
end

-- ---------- a spot on the counter: the goods, then a jar ----------
local function Spot(k)
  local s = T.spots[k]
  if not s then
    local layer = "ARTWORK"
    s = { icon = NewIcon(layer, 0), minis = {} }
    for m = 1, 8 do s.minis[m] = NewIcon(layer, 2) end
    s.fill = Tex(layer, 4, ROUND, 0.784, 0.902, 0.941, 0.12)
    s.rim = Tex(layer, 5, RIM, 0.863, 0.941, 0.98, 0.7)
    s.hi = Tex(layer, 6, WHITE, 1, 1, 1, 0.3)
    s.cork = HexTex(layer, 6, ROUND, "a07a50")
    s.label = HexTex(layer, 6, ROUND, "e8dcc0")
    s.text = content:CreateFontString(nil, "ARTWORK")
    s.text:SetFont("Fonts\\FRIZQT__.TTF", 8, "")
    s.text:SetDrawLayer("ARTWORK", 7) -- (above the label plate)
    s.text:SetTextColor(Hex("3a2408"))
    T.spots[k] = s
  end
  return s
end
local function HideSpot(s)
  HideIcon(s.icon); for _, m in ipairs(s.minis) do HideIcon(m) end
  s.fill:Hide(); s.rim:Hide(); s.hi:Hide(); s.cork:Hide(); s.label:Hide(); s.text:Hide()
end

local function DrawSpot(k, d, f)
  local s = Spot(k)
  local x, y = SpotXY(k)
  local ox, oy = GoodsOff(f, x)
  x, y = x + ox, y + oy
  if d.n < 2 or not d.jarT then
    ShowIcon(s.icon, d.icon, d.q, x, y, ICON)
    for _, m in ipairs(s.minis) do HideIcon(m) end
    s.fill:Hide(); s.rim:Hide(); s.hi:Hide(); s.cork:Hide(); s.label:Hide(); s.text:Hide()
    return
  end
  local gr = eOut(clamp((state.t - d.jarT) / 0.3))
  local jw, jh, by = 26, 30, y + 12
  if gr < 1 then ShowIcon(s.icon, d.icon, d.q, x, y + 4 * gr, ICON * (1 - 0.5 * gr)) else HideIcon(s.icon) end
  local minis = gr >= 1 and math.min(8, d.n) or 0
  for m = 1, 8 do
    if m <= minis then
      local col, row = (m - 1) % 2, math.floor((m - 1) / 2)
      ShowIcon(s.minis[m], d.icon, d.q, x - 5 + col * 10, by - 6 - row * 6.5, 10, (rnd(m - 1 + k) - 0.5) * 0.5)
    else HideIcon(s.minis[m]) end
  end
  -- the glass grows up from the counter
  local h = jh * gr
  Box(s.fill, x - jw / 2, by - h, jw, h); Box(s.rim, x - jw / 2, by - h, jw, h)
  Box(s.hi, x - jw / 2 + 3, by - h + 5 * gr, 2, math.max(0.1, (jh - 10) * gr))
  s.fill:Show(); s.rim:Show(); s.hi:Show()
  if gr >= 1 then
    local a = state.t - d.t
    local pop = (a < 0.3 and d.n > 2) and math.sin(math.pi * a / 0.3) or 0
    Box(s.cork, x - 8, by - jh - 4 - 4 * pop, 16, 6); s.cork:Show()
    if d.n > 8 then
      Box(s.label, x - 9, by - 18, 18, 10); s.label:Show()
      s.text:ClearAllPoints(); s.text:SetPoint("CENTER", content, "TOPLEFT", x, -(by - 12.5))
      s.text:SetText(d.n); s.text:Show()
    else s.label:Hide(); s.text:Hide() end
  else s.cork:Hide(); s.label:Hide(); s.text:Hide() end
end

-- ---------- an item on its way down ----------
-- (the mockup's STALL.path) a = time since it was made: out of the window's edge onto the awning, a trampoline
-- bounce, a tumble down the canvas, off the scalloped edge and into its spot
local function Path(it, a)
  local ax, yA = it.ax, AWY + 14
  if a < 0.18 then return ax, lerp(-16, yA, eIn(a / 0.18)), 0 end
  if a < 0.4 then local u = (a - 0.18) / 0.22; return ax, yA - 14 * math.sin(math.pi * u), it.rot * 0.2 * u end
  if a < 0.62 then local u = (a - 0.4) / 0.22; return lerp(ax, it.x, u * 0.3), lerp(yA, AWB + 4, eIn(u)), it.rot * (0.2 + 0.5 * u) end
  local u = (a - 0.62) / 0.24
  local x0 = lerp(ax, it.x, 0.3)
  return lerp(x0, it.x, u), AWB + 4 + (it.y - AWB - 4) * eIn(u) - 10 * math.sin(math.pi * u) * (1 - u), it.rot * (0.7 + 0.3 * u)
end

local function Land(it)
  local s = state
  local d = s.spots[it.k] or { n = 0 }
  s.spots[it.k] = d
  d.n, d.t, d.icon, d.q, d.busyTo = it.n, s.t, it.icon, it.q, s.t + 0.35
  s.landed = s.landed + 1
  local step = Step(it.i)
  if it.n == 1 then Sound("PileLand" .. SEQ[it.i % 8 + 1] .. step)
  elseif it.n == 2 then
    d.jarT = s.t
    Sound("PileLand" .. SEQ[it.i % 8 + 1] .. step)
    C_Timer.After(0.3, function() Sound("PileCork" .. step) end)
  else Sound("PileCork" .. step) end
end

-- ---------- the end's particles: glints showering from the awning, a puff of dust ----------
local function Fx(kind, x, y, vy, size, delay)
  local p = Pool(T.fx, function() return { tex = Tex("OVERLAY", 4) } end)
  p.on, p.kind, p.x, p.y, p.vy, p.size, p.t0 = true, kind, x, y, vy, size, state.t + (delay or 0)
  if kind == "dust" then p.tex:SetTexture(GLOW); p.tex:SetVertexColor(0.863, 0.824, 0.745); p.tex:SetBlendMode("BLEND")
  else p.tex:SetTexture(STAR); p.tex:SetVertexColor(1, 0.965, 0.816); p.tex:SetBlendMode("ADD") end
  p.tex:Hide()
end

-- ---------- the frame ----------
local function Draw(dt)
  local s = state
  -- the window changed width mid-batch (a tab switch): lay the stall out again
  local sw = s.anchored and strip:GetWidth()
  if sw and sw > 300 and math.abs(sw - s.W) > 1 then s.Layout(sw) end
  local W = s.W
  local f = s.finT and (s.t - s.finT) or -1
  -- (only what moves is redrawn: the awning while it unrolls, ripples or ends; a spot for a moment after a landing)
  local awnBusy = s.relayout or s.t < 0.8 or f >= 0 or #s.dents > 0
  -- open / close: the strip slides out of the window's bottom edge (its content rises with it)
  local k
  if not (s.closeT or s.t < OPEN_T + 0.05 or s.relayout) then -- (open and still)
  elseif s.closeT then
    local u = clamp((s.t - s.closeT) / CLOSE_T); k = 1 - u * u
  else
    local u = clamp(s.t / OPEN_T); k = (1 - (1 - u) ^ 3) * (u < 1 and (1 + 0.05 * math.sin(math.pi * u)) or 1)
  end
  if k then
    strip:SetHeight(math.max(1, DH * math.min(1, k)))
    content:ClearAllPoints()
    content:SetPoint("TOPLEFT", strip, "TOPLEFT", 0, (1 - k) * DH)
    content:SetWidth(W)
  end
  if awnBusy then

  -- the lantern: flickers on after the awning starts to unroll, snuffed at the end (a wisp of smoke rises)
  local LV
  if f >= E0 + 0.1 then LV = math.max(0, 1 - (f - E0 - 0.1) / 0.15)
  else local u = clamp((s.t - 0.2) / 0.3); LV = u < 1 and u * (0.55 + 0.45 * math.abs(math.sin(s.t * 47))) or 1 end
  At(T.glow, 40, AWB + 24, 80, 80); T.glow:SetAlpha(0.25 * LV)
  local lh = LV > 0.5 and "ffc860" or (LV > 0 and "c89a50" or "4a3a28")
  T.lant.i:SetVertexColor(Hex(lh))
  for j = 1, 11 do
    local w = T.wisp[j]
    if f >= E0 + 0.15 and f < E0 + 1 then
      local u, tt = (f - E0 - 0.15) / 0.85, (j - 1) / 10
      At(w, 40 + math.sin(tt * 5 + u * 3) * 3 * tt, AWB + 12 - tt * 26 * (0.4 + u), 3, 3)
      w:SetAlpha(0.5 * (1 - u)); w:Show()
    else w:Hide() end
  end

  -- the awning: unrolls on open, bellies and snaps at the end, furls up after
  local furl = 0
  if f >= E0 then furl = sstep(clamp((f - E0) / 0.7))
  elseif f < 0 then furl = 1 - eOut(clamp((s.t - 0.15) / 0.45)) end
  local bot = lerp(AWB, AWY + 8, furl) + Belly(f)
  local right = W - 8
  for st = 0, s.nStripes - 1 do
    local x = 8 + st * 32
    local w = math.min(32, right - x)
    for q = 1, 4 do
      local sx = x + (q - 1) * w / 4
      Box(T.slices[st * 4 + q], sx, AWY, w / 4, bot + Edge(sx + w / 8) - AWY)
    end
    local e = Edge(x + w / 2)
    local sc = T.scallops[st + 1]
    if furl < 1 then Box(sc, x, bot + e, w, 7 * (1 - furl)); sc:Show() else sc:Hide() end
  end
  local mid = (AWY + bot + 4) / 2
  Box(T.shadeTop, 8, AWY, W - 16, mid - AWY); Box(T.shadeBot, 8, mid, W - 16, bot + 4 - mid)
  if furl < 1 then Box(T.gold, 8, bot - 1, W - 16, 1.2); T.gold:SetAlpha(1 - furl); T.gold:Show() else T.gold:Hide() end
  if furl > 0 then
    local rh = 6 + 8 * furl
    Box(T.rollL, 6, AWY + 2, (W - 12) / 2, rh); Box(T.rollR, W / 2, AWY + 2, (W - 12) / 2, rh)
    T.rollL:Show(); T.rollR:Show()
  else T.rollL:Hide(); T.rollR:Hide() end
  end -- (awnBusy)

  -- the goods on the counter
  for kk, d in pairs(s.spots) do if f >= 0 or s.relayout or s.t < d.busyTo then DrawSpot(kk, d, f) end end
  s.relayout = false
  -- the items on their way down
  for _, it in ipairs(T.items) do
    if it.on then
      local a = s.t - it.t0
      if a >= 0.18 and not it.dent then
        it.dent = true
        s.dents[#s.dents + 1] = { x = it.ax, t0 = s.t, a = 6 }
        Sound("PileAwn" .. Step(it.i))
      end
      if a >= 0.86 then
        it.on = false; HideIcon(it.ic); Land(it)
      else
        local x, y, rot = Path(it, a)
        ShowIcon(it.ic, it.icon, it.q, x, y, ICON, -rot)
      end
    end
  end
  -- the end's shower and dust
  for _, p in ipairs(T.fx) do
    if p.on then
      local a = s.t - p.t0
      if a > 0.9 then p.on = false; p.tex:Hide()
      elseif a >= 0 then
        local u = 1 - a / 0.9
        if p.kind == "dust" then
          local r = 2 + 5 * a
          At(p.tex, p.x, p.y + p.vy * a, r * 2.4, r * 2.4); p.tex:SetAlpha(0.35 * u / 0.9)
        else
          local sz = p.size * u * 2
          At(p.tex, p.x, p.y + p.vy * a + 60 * a * a, sz, sz); p.tex:SetAlpha(u)
        end
        p.tex:Show()
      end
    end
  end
  -- (old dents go)
  for i = #s.dents, 1, -1 do if s.t - s.dents[i].t0 > 1.2 then table.remove(s.dents, i) end end
end

local function SetSign()
  local s = state
  sign:SetText(s.total and ("%d/%d"):format(s.made, math.max(s.total, s.made)) or s.made) -- (the mockup counts an item as it is made)
end

local function Close()
  for _, it in ipairs(T.items) do it.on = false; HideIcon(it.ic) end
  for _, sp in pairs(T.spots) do HideSpot(sp) end
  for _, p in ipairs(T.fx) do p.on = false; p.tex:Hide() end
  strip:Hide()
  state = nil
end

local function Finale()
  local s = state
  s.finT = s.t
  Sound("PileEnd")
  -- the snap's ripple along the edge
  for k = 0, 11 do s.dents[#s.dents + 1] = { x = 30 + k * (s.W - 70) / 11, t0 = s.t + 0.76 + k * 0.045, a = 4 } end
  -- the snap: a shower of glints from the awning's edge and a puff of dust
  for _ = 1, 20 do Fx("glint", R(40, s.W - 40), AWB + R(0, 6), R(25, 70), R(5, 9), 0.75 + R(0, 0.15)) end
  for k = 0, 13 do Fx("dust", 20 + k * (s.W - 40) / 13, AWB, -R(5, 20), 0, 0.75) end
end

local function OnUpdate(_, dt)
  local s = state
  if not s then strip:SetScript("OnUpdate", nil); return end
  s.t = s.t + dt
  -- the profession window closed mid-batch: the stall goes with it
  if s.anchored and not s.closeT and not (_G.ProfessionsFrame and _G.ProfessionsFrame:IsShown()) then s.closeT = s.t end
  -- the end begins once the last item made is on the counter (the mockup: 1 s after it was made)
  if s.ending and not s.finT and not s.closeT and s.t >= s.lastMade + 1.0 then Finale() end
  if s.finT and not s.closeT and s.t - s.finT >= E0 + 1.1 then s.closeT = s.t end
  if s.closeT and s.t - s.closeT >= CLOSE_T then Close(); return end
  Draw(dt)
end

-- the fixed parts for this width
local function Layout(W)
  local s = state
  s.W, s.cx, s.relayout = W, W / 2, true
  s.nStripes = Stripes(W, s.b.prof)
  content:SetWidth(W)
  Box(T.bg, 0, 0, W, DH)
  Box(T.postL, 12, AWY, 7, DH - 6); Box(T.postR, W - 19, AWY, 7, DH - 6)
  Box(T.back, s.cx - 218, BACKT, 436, CT - BACKT); Box(T.backHi, s.cx - 218, BACKT, 436, 1)
  Box(T.front, 22, CT, W - 44, DH - CT); Box(T.frontHi, 22, CT, W - 44, 1)
  Box(T.lantLine, 39.25, AWB, 1.5, 14); PlaceBox(T.lant, 34, AWB + 14, 12, 18, 2)
  local px = W - 44
  Box(T.pole, px - 2, CT - 26, 4, 26); At(T.poleShadow, px, CT, 16, 4)
  PlaceBox(T.board, px - 22, CT - 40, 44, 18, 2.5)
  sign:ClearAllPoints(); sign:SetPoint("CENTER", content, "TOPLEFT", px, -(CT - 30.5))
end

local function Open(b)
  local w = _G.ProfessionsFrame
  local anchored = w ~= nil and w:IsShown()
  if not anchored and not b.test then return end -- (real crafting with the window closed: no stall)
  if not strip then Create() end
  if state then Close() end
  strip:ClearAllPoints()
  local W
  if anchored then
    -- under the window, 12 px in from each side, its top 4 px up under the window's edge
    strip:SetPoint("TOPLEFT", w, "BOTTOMLEFT", 12, 4)
    strip:SetPoint("TOPRIGHT", w, "BOTTOMRIGHT", -12, 4)
    strip:SetFrameStrata(w:GetFrameStrata())
    strip:SetFrameLevel(math.max(0, w:GetFrameLevel() - 1))
    W = (w:GetWidth() or 600) - 24
    if W < 300 then W = 576 end
  else
    strip:SetPoint("TOPLEFT", UIParent, "LEFT", 40, -60) -- (a test from the settings window: above it)
    W = 576
    strip:SetWidth(W)
    strip:SetFrameStrata("FULLSCREEN_DIALOG")
  end
  content:SetFrameLevel(strip:GetFrameLevel() + 1); edges.frame:SetFrameLevel(strip:GetFrameLevel() + 2) -- (the frame's edges over the stall)
  state = { b = b, t = 0, spots = {}, dents = {}, made = 0, landed = 0, total = b.total, anchored = anchored, Layout = Layout }
  Layout(W)
  SetSign()
  strip:SetHeight(1)
  if not anchored then strip:SetWidth(W) end
  strip:Show()
  strip:SetScript("OnUpdate", OnUpdate)
  Sound("PileOpen")
  Draw(0)
end

local function Add(b, icon)
  local s = state
  if not s or s.b ~= b or s.closeT then return end
  local i = s.made
  s.made = i + 1
  s.lastMade = s.t
  if b.total and s.total ~= b.total then s.total = b.total end
  local k = i % SPOTS
  s.count = s.count or {}
  s.count[k] = (s.count[k] or 0) + 1
  local x, y = SpotXY(k)
  -- the made item's quality (its "You create" line may come later: then a plain border)
  local q
  for _, d in pairs(b.items or {}) do if d.icon == (icon or b.icon) then q = d.quality end end
  local it = Pool(T.items, function() return { ic = NewIcon("OVERLAY", 5) } end)
  it.on, it.t0, it.i, it.k, it.n, it.x, it.y = true, s.t, i, k, s.count[k], x, y
  it.ax = x + (x - s.cx) * -0.05
  it.rot = (rnd(i) - 0.5) * 4
  it.icon, it.q, it.dent = icon or b.icon, q, false
  SetSign()
end


-- Craft.lua's hooks
function ns.CraftBatchStart(b)
  if not On() then return end
  if (b.total or 1) > 1 then Open(b) end
end
function ns.CraftItemDone(b, icon)
  if not On() then return end
  if (not state or state.b ~= b) and b.n == 2 then Open(b); Add(b, icon) end -- (the count wasn't known: open at the 2nd)
  Add(b, icon)
end
function ns.CraftBatchDone(b)
  local s = state
  if not s or s.b ~= b then return end
  if s.made == 0 then s.closeT = s.t; return end -- (cancelled before anything was made)
  s.total = s.made -- (the final count, whatever the game said it would be)
  s.ending = true
  SetSign()
  -- how long Craft.lua's Crafted rows wait: until the stall has closed (the end starts 1 s after the last item)
  return math.max(0, s.lastMade + 1.0 - s.t) + E0 + 1.1 + CLOSE_T
end
