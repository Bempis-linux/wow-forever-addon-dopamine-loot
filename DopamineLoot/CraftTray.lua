-- Dopamine Loot Create All pile: the framed growing workshop (docs/mockups/pile.html "growF", locked 2026-12-03 in
-- round 435, docs/pile.md; it replaces 1.4's market stall, which the user found "a little too high-key"). During a
-- Create All a small work corner slides out from under the profession window's bottom right (224 px wide), set in
-- a frame like the window's own with the profession's medallion at the bottom: a dark plank wall, a lamp hanging
-- in the corner (it flickers on), a workbench whose front is a cloth in the profession's colour, the count on a
-- paper note pinned to the wall. Each item made drops straight out of the window's edge onto its spot on the bench
-- (6 spots, from the middle out) with a small settle. It starts as just the bench (58 px tall); from the 7th item
-- the corner grows taller and a shelf comes down into view (100 px), from the 13th a second shelf (142 px, never
-- taller), a soft wooden knock each time; past 18 items a spot's repeat grows a corked glass jar (round 421), and
-- each further one pops the cork. The end (1.4 s): a gentle hop wave along the goods, then the lamp goes out; the
-- corner slides back in. Sound: "Wooden market" without the awning (Media/Pile*.ogg, rendered from the mockup),
-- repeats stepping down after the 3rd and 8th item. Sizes and times are the mockup's (px, y down from the corner's
-- top); only for Create All (two items or more); anchored to ProfessionsFrame (read only), or the screen's left
-- side for the tests.
local _, ns = ...
local UIParent = ns.Stage("craft") -- (the whole screen, or a preview box: Core.lua)

local MEDIA = "Interface\\AddOns\\DopamineLoot\\Media\\"
local WHITE, ROUND, RIM, CIRCLE, GLOW = "Interface\\Buttons\\WHITE8X8", MEDIA .. "RoundRect", MEDIA .. "RoundRim", MEDIA .. "Circle", MEDIA .. "Glow"
local BORDER = "Interface\\COMMON\\WhiteIconFrame"
local SW, H0, HSTEP, HMAX = 224, 58, 42, 142 -- the corner's width; its height with the bench, each shelf adds 42
local ICON, SPOTS = 24, 18                    -- goods' size; spots (6 on the bench, 6 on each shelf), then jars
local COL = { -0.5, 0.5, -1.5, 1.5, -2.5, 2.5 } -- a row's spots from the middle out (x 94 + c * 30)
local FD, OPEN_T, CLOSE_T = 1.4, 0.3, 0.3     -- the end; the slide out and back

-- the bench cloth: the profession's colour (the mockup's bar colours) muted toward brown
local PROF_HEX = { Blacksmithing = "c0300a", Leatherworking = "6a3a14", Tailoring = "8a7a5a", Alchemy = "5a2a9a",
  Cooking = "8a5a10", Engineering = "4a5a6a", Enchanting = "4a3a9a", ["First Aid"] = "9a2a2a", Mining = "6a5a4a" }
local DEFAULT_HEX = "8a3a2a"
-- the medallion's icon (the window's own portrait shows the same)
local PROF_ICON = { Blacksmithing = "Trade_BlackSmithing", Leatherworking = "Trade_LeatherWorking", Tailoring = "Trade_Tailoring",
  Alchemy = "Trade_Alchemy", Cooking = "INV_Misc_Food_15", Engineering = "Trade_Engineering", Enchanting = "Trade_Engraving",
  ["First Aid"] = "Spell_Holy_SealOfSacrifice", Mining = "Trade_Mining" }
-- the landing notes (the mockup's note(i)): the scale's steps in this order
local SEQ = { 0, 2, 1, 3, 2, 4, 1, 3 }

local strip, content, fr, sign
local T = {}            -- every texture we made, by role
local state             -- the batch on screen: { b, t, hh, made, lvP, items, spots, count, finT, closeT, ... }

local function On() return not ns.settings.noCraft and not ns.settings.noCraftTray and ns.settings.enabled ~= false end
local function clamp(v) return v < 0 and 0 or (v > 1 and 1 or v) end
local function eOut(u) return 1 - (1 - u) ^ 3 end
local function eIn(u) return u * u end
local function rnd(i) local x = math.sin(i * 127.1 + 311.7) * 43758.5453; return x - math.floor(x) end -- (the mockup's seeded random)
local function Hex(h) return tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255 end
local function Mute(h, k) local r, g, b = Hex(h); return r * (1 - k) + 42 / 255 * k, g * (1 - k) + 30 / 255 * k, b * (1 - k) + 20 / 255 * k end
local function Step(i) return i < 3 and 1 or (i < 8 and 2 or 3) end -- the sound's loudness step (full, .6, .38)
local function Sound(name) ns:PlayGatherFx(name) end

-- ---------- textures ----------
local function Tex(parent, layer, sub, file, r, g, b, a)
  local t = parent:CreateTexture(nil, layer, nil, sub)
  t:SetTexture(file or WHITE)
  if r then t:SetVertexColor(r, g, b, a or 1) end
  return t
end
local function HexTex(layer, sub, file, h, a) local r, g, b = Hex(h); return Tex(content, layer, sub, file, r, g, b, a) end
-- a texture's box in the corner's px: left, top, width, height (y down from the corner's top)
local function Box(t, x, y, w, h, rel)
  t:ClearAllPoints()
  t:SetPoint("TOPLEFT", rel or content, "TOPLEFT", x, -y)
  t:SetSize(math.max(0.1, w), math.max(0.1, h))
end
local function At(t, x, y, w, h) Box(t, x - w / 2, y - h / 2, w, h) end -- (centered)
local function VGrad(t, top, bottom) -- top/bottom = { r, g, b, a }
  if not pcall(t.SetGradient, t, "VERTICAL", CreateColor(bottom[1], bottom[2], bottom[3], bottom[4] or 1), CreateColor(top[1], top[2], top[3], top[4] or 1)) then
    t:SetVertexColor(top[1], top[2], top[3], top[4] or 1)
  end
end
local function C(h, a) local r, g, b = Hex(h); return { r, g, b, a or 1 } end

-- the frame: a 9-sliced rounded stroke (Media/PileFrame: 64 units, the corner's box from (6, 3) to (58, 58))
local function NineSlice(parent, file, layer)
  local s = {}
  for i = 1, 9 do s[i] = parent:CreateTexture(nil, layer); s[i]:SetTexture(file) end
  return s
end
local function PlaceNine(s, rel, x, y, w, h, m)
  local cuts = { { 0, m, 0, m }, { m, 64 - m, m, w - 2 * m }, { 64 - m, 64, w - m, m } }
  local i = 0
  for r = 1, 3 do
    local v0, v1 = cuts[r][1], cuts[r][2]
    local yy, hh = r == 1 and 0 or (r == 2 and m or h - m), r == 2 and h - 2 * m or m
    for c = 1, 3 do
      i = i + 1
      local t = s[i]
      t:SetTexCoord(cuts[c][1] / 64, cuts[c][2] / 64, v0 / 64, v1 / 64)
      Box(t, x + cuts[c][3], y + yy, c == 2 and w - 2 * m or m, hh, rel)
    end
  end
end

-- an item icon with its quality border (the mockup's icon(): a dark square, the glyph, a quality stroke)
local function NewIcon(layer, sub)
  local it = { tex = Tex(content, layer, sub), border = Tex(content, layer, sub + 1, BORDER) }
  it.border:SetAllPoints(it.tex)
  return it
end
local function ShowIcon(it, icon, q, x, y, size, rot)
  it.tex:SetTexture(icon or "Interface\\Icons\\INV_Misc_QuestionMark")
  it.tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
  At(it.tex, x, y, size, size)
  it.tex:SetRotation(rot or 0); it.border:SetRotation(rot or 0)
  local c = q and q >= 2 and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q]
  if c then it.border:SetVertexColor(c.r, c.g, c.b, 1) else it.border:SetVertexColor(0.92, 0.92, 0.92, 0.9) end
  it.tex:Show(); it.border:Show()
end
local function HideIcon(it) it.tex:Hide(); it.border:Hide() end

local function Pool(list, make) for _, q in ipairs(list) do if not q.on then return q end end; local q = make(); list[#list + 1] = q; return q end

-- ---------- the corner's fixed parts ----------
local function Create()
  strip = CreateFrame("Frame", nil, UIParent)
  strip:SetClipsChildren(true)
  strip:SetWidth(SW)
  strip:Hide()
  content = CreateFrame("Frame", nil, strip)
  content:SetSize(SW, HMAX)
  -- the frame around it and the medallion (outside the clip: the frame's stroke and the medallion stick out)
  fr = CreateFrame("Frame", nil, UIParent)
  fr:Hide()
  T.frame = NineSlice(fr, MEDIA .. "PileFrame", "ARTWORK")
  T.medal = Tex(fr, "OVERLAY", 0, MEDIA .. "PileMedal")
  T.medalIcon = Tex(fr, "OVERLAY", 1)
  T.medalIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

  -- the plank wall, the lamp's glow
  T.wall = Tex(content, "BACKGROUND", 0); VGrad(T.wall, C("231a12"), C("16100a"))
  T.planks = {}
  for x = 22, SW - 1, 24 do T.planks[#T.planks + 1] = Tex(content, "BACKGROUND", 1, WHITE, 0, 0, 0, 0.28) end
  T.glow = Tex(content, "BACKGROUND", 2, GLOW, 1, 0.745, 0.353)
  -- the lamp in the top right corner: its cord, the shade, the bulb
  T.cord = HexTex("BORDER", 0, WHITE, "2a1c10")
  T.shade = Tex(content, "BORDER", 1, MEDIA .. "PileShade")
  T.bulb = Tex(content, "BORDER", 2, CIRCLE)
  -- the two shelves (boards on two brackets)
  T.shelves = {}
  for r = 1, 2 do
    T.shelves[r] = { board = HexTex("BORDER", 0, WHITE, "7a5a38"), hi = Tex(content, "BORDER", 1, WHITE, 1, 0.922, 0.745, 0.3),
      br1 = Tex(content, "BORDER", 0, MEDIA .. "PileBracket"), br2 = Tex(content, "BORDER", 0, MEDIA .. "PileBracket") }
  end
  -- the note pinned to the wall with the count
  T.note = HexTex("BORDER", 3, ROUND, "e8dcc0")
  T.pin = HexTex("BORDER", 4, CIRCLE, "8a3a2a")
  sign = content:CreateFontString(nil, "ARTWORK")
  sign:SetFont("Fonts\\FRIZQT__.TTF", 10, "")
  sign:SetTextColor(Hex("3a2408"))
  -- the bench: its top board, the cloth in the profession's colour with a cream hem, two legs
  T.top = Tex(content, "BORDER", 2); VGrad(T.top, C("9a7a50"), C("6a4a2c"))
  T.topHi = Tex(content, "BORDER", 3, WHITE, 1, 0.922, 0.745, 0.35)
  T.cloth = Tex(content, "BORDER", 2)
  T.hem = HexTex("BORDER", 3, WHITE, "d8c8a0")
  T.legL = HexTex("BORDER", 2, WHITE, "4a3420"); T.legR = HexTex("BORDER", 2, WHITE, "4a3420")
  T.items, T.spots = {}, {}
end

-- the spot k's place: the bench first, then the shelves (6 a row, from the middle out); the bench's top is 20 px
-- above the corner's bottom, so everything moves down as the corner grows
local function SpotXY(k)
  local row, j = math.floor(k / 6), k % 6
  return 94 + COL[j + 1] * 30, state.hh - 32 - row * 42, row
end

local function Wave(f, x) -- the end's hop wave, left to right
  if f < 0 then return 0 end
  local a = f - 0.1 - x / 500
  return (a > 0 and a < 0.26) and -6 * math.sin(math.pi * a / 0.26) or 0
end

-- ---------- a spot: the goods, then a jar (round 421's glass jar) ----------
local function Spot(k)
  local s = T.spots[k]
  if not s then
    local layer = "ARTWORK"
    s = { icon = NewIcon(layer, 0), minis = {} }
    for m = 1, 8 do s.minis[m] = NewIcon(layer, 2) end
    s.fill = Tex(content, layer, 4, ROUND, 0.784, 0.902, 0.941, 0.12)
    s.rim = Tex(content, layer, 5, RIM, 0.863, 0.941, 0.98, 0.7)
    s.hi = Tex(content, layer, 6, WHITE, 1, 1, 1, 0.3)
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
  local a = state.t - d.t
  y = y + Wave(f, x) + ((d.n == 1 and a < 0.2) and -3 * math.sin(math.pi * a / 0.2) or 0) -- (a small settle as it lands)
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
  -- the glass grows up from the board
  local h = jh * gr
  Box(s.fill, x - jw / 2, by - h, jw, h); Box(s.rim, x - jw / 2, by - h, jw, h)
  Box(s.hi, x - jw / 2 + 3, by - h + 5 * gr, 2, math.max(0.1, (jh - 10) * gr))
  s.fill:Show(); s.rim:Show(); s.hi:Show()
  if gr >= 1 then
    local pop = (a < 0.3 and d.n > 2) and math.sin(math.pi * a / 0.3) or 0
    Box(s.cork, x - 8, by - jh - 4 - 4 * pop, 16, 6); s.cork:Show()
    if d.n > 8 then
      Box(s.label, x - 9, by - 18, 18, 10); s.label:Show()
      s.text:ClearAllPoints(); s.text:SetPoint("CENTER", content, "TOPLEFT", x, -(by - 12.5))
      s.text:SetText(d.n); s.text:Show()
    else s.label:Hide(); s.text:Hide() end
  else s.cork:Hide(); s.label:Hide(); s.text:Hide() end
end

local function Land(it)
  local s = state
  local d = s.spots[it.k] or { n = 0 }
  s.spots[it.k] = d
  d.n, d.t, d.icon, d.q = it.n, s.t, it.icon, it.q
  local step = Step(it.i)
  if it.n == 1 then Sound("PileLand" .. SEQ[it.i % 8 + 1] .. step)
  elseif it.n == 2 then
    d.jarT = s.t
    Sound("PileLand" .. SEQ[it.i % 8 + 1] .. step)
    C_Timer.After(0.3, function() Sound("PileCork" .. step) end)
  else Sound("PileCork" .. step) end
end

-- ---------- the frame ----------
local function Draw(dt)
  local s = state
  -- the corner grows a shelf from the 7th item, a second from the 13th (a soft wooden knock), never taller
  local L = s.made > 12 and 2 or (s.made > 6 and 1 or 0)
  if L ~= s.lvP then s.lvP = L; Sound("PileGrow") end
  s.hh = s.hh + (H0 + L * HSTEP - s.hh) * math.min(1, dt * 7)
  local hh = s.hh
  local f = s.finT and (s.t - s.finT) or -1
  -- open / close: it slides out of the window's bottom edge (its content rises with it)
  local k
  if s.closeT then local u = clamp((s.t - s.closeT) / CLOSE_T); k = 1 - u * u
  else local u = clamp(s.t / OPEN_T); k = (1 - (1 - u) ^ 3) * (u < 1 and (1 + 0.05 * math.sin(math.pi * u)) or 1) end
  local vis = math.max(1, hh * k)
  strip:SetHeight(vis)
  content:ClearAllPoints()
  content:SetPoint("TOPLEFT", strip, "TOPLEFT", 0, (1 - k) * hh)
  -- the frame (the window's dark edge, a little heavier, the thin warm inner line) and the medallion
  PlaceNine(T.frame, strip, -6, -3, SW + 12, vis + 9, math.min(12, (vis + 9) / 2))
  if vis > 30 then
    T.medal:ClearAllPoints(); T.medal:SetPoint("CENTER", strip, "TOPLEFT", SW / 2 - 12, -(vis + 3)); T.medal:SetSize(32, 32)
    T.medalIcon:ClearAllPoints(); T.medalIcon:SetPoint("CENTER", strip, "TOPLEFT", SW / 2 - 12, -(vis + 3)); T.medalIcon:SetSize(13, 13)
    T.medal:Show(); T.medalIcon:Show()
  else T.medal:Hide(); T.medalIcon:Hide() end

  local bt = hh - 20 -- the bench's top
  Box(T.wall, 0, 0, SW, hh)
  for i, t in ipairs(T.planks) do Box(t, 22 + (i - 1) * 24, 0, 1.5, hh) end
  -- the lamp: flickers on as it opens, goes out at the end
  local LV
  if f >= 0.75 then LV = math.max(0, 1 - (f - 0.75) / 0.15)
  else local u = clamp((s.t - 0.2) / 0.3); LV = u < 1 and u * (0.55 + 0.45 * math.abs(math.sin(s.t * 47))) or 1 end
  At(T.glow, 190, 40, 140, 140); T.glow:SetAlpha(0.2 * LV)
  Box(T.cord, 204.4, 0, 1.2, 16)
  Box(T.shade, 197, 16, 16, 16)
  At(T.bulb, 205, 24, 6, 6); T.bulb:SetVertexColor(Hex(LV > 0.5 and "ffc860" or (LV > 0 and "c89a50" or "4a3a28")))
  -- the shelves come down into view as it grows
  for r = 1, 2 do
    local sh, sy = T.shelves[r], bt - r * 42
    Box(sh.board, 6, sy, 186, 5); Box(sh.hi, 6, sy, 186, 1)
    Box(sh.br1, 22, sy + 5, 8, 16); Box(sh.br2, 172, sy + 5, 8, 16)
  end
  -- the note with the count
  Box(T.note, SW - 32, bt - 30, 34, 18); At(T.pin, SW - 15, bt - 27.5, 3.6, 3.6)
  sign:ClearAllPoints(); sign:SetPoint("CENTER", content, "TOPLEFT", SW - 15, -(bt - 19))
  -- the bench
  Box(T.top, 4, bt, 190, 6); Box(T.topHi, 4, bt, 190, 1)
  Box(T.cloth, 10, bt + 6, 178, 10); Box(T.hem, 10, bt + 15, 178, 1.5)
  Box(T.legL, 14, bt + 16, 6, hh - bt - 16); Box(T.legR, 178, bt + 16, 6, hh - bt - 16)

  -- the goods
  for kk, d in pairs(s.spots) do DrawSpot(kk, d, f) end
  -- the items dropping out of the window's edge onto their spot (.32 s)
  for _, it in ipairs(T.items) do
    if it.on then
      local a = s.t - it.t0
      if a >= 0.32 then
        it.on = false; HideIcon(it.ic); Land(it)
      else
        local x, y = SpotXY(it.k)
        ShowIcon(it.ic, it.icon, it.q, x, -14 + (y + 14) * eIn(a / 0.32), ICON)
      end
    end
  end
end

local function SetSign()
  local s = state
  sign:SetText(s.total and ("%d/%d"):format(s.made, math.max(s.total, s.made)) or s.made) -- (the mockup counts an item as it is made)
end

local function Close()
  for _, it in ipairs(T.items) do it.on = false; HideIcon(it.ic) end
  for _, sp in pairs(T.spots) do HideSpot(sp) end
  strip:Hide(); fr:Hide()
  state = nil
end

function ns.CloseCraftTray() if state then Close() end end

local function OnUpdate(_, dt)
  local s = state
  if not s then strip:SetScript("OnUpdate", nil); return end
  s.t = s.t + dt
  -- the profession window closed mid-batch: the corner goes with it
  if s.anchored and not s.closeT and not (_G.ProfessionsFrame and _G.ProfessionsFrame:IsShown()) then s.closeT = s.t end
  -- the end begins once the last item made is in its spot (the mockup: 1 s after it was made)
  if s.ending and not s.finT and not s.closeT and s.t >= s.lastMade + 1.0 then s.finT = s.t; Sound("PileCalm") end
  if s.finT and not s.closeT and s.t - s.finT >= FD then s.closeT = s.t end
  if s.closeT and s.t - s.closeT >= CLOSE_T then Close(); return end
  Draw(dt)
end

local function Open(b)
  local w = _G.ProfessionsFrame
  local small = ns.Hosted("craft")
  local anchored = not small and w ~= nil and w:IsShown()
  if not anchored and not b.test then return end -- (real crafting with the window closed: no corner)
  if not strip then Create() end
  if state then Close() end
  strip:ClearAllPoints()
  if anchored then
    -- under the window's bottom right, 12 px in from its side, its top 4 px up under the window's edge; drawn under
    -- the window (the frame too)
    strip:SetPoint("TOPRIGHT", w, "BOTTOMRIGHT", -12, 4)
    -- (Forever's ProfessionsFrame sits at level 1, so there's no room under it in its own strata: the corner goes one
    -- strata down, where any level is under the window)
    local lv, sa = w:GetFrameLevel(), w:GetFrameStrata()
    if lv >= 3 then
      ns.Layer(UIParent, strip, sa); ns.Layer(UIParent, fr, sa)
      strip:SetFrameLevel(lv - 3); fr:SetFrameLevel(lv - 1)
    else
      local below = ({ MEDIUM = "LOW", HIGH = "MEDIUM", DIALOG = "HIGH", FULLSCREEN = "DIALOG", FULLSCREEN_DIALOG = "FULLSCREEN", TOOLTIP = "FULLSCREEN_DIALOG" })[sa] or "BACKGROUND"
      ns.Layer(UIParent, strip, below); ns.Layer(UIParent, fr, below)
      strip:SetFrameLevel(10); fr:SetFrameLevel(14)
    end
  else
    if small then strip:SetPoint("TOP", UIParent, "TOP", UIParent:GetWidth() * 0.2, -12)
    else strip:SetPoint("TOPLEFT", UIParent, "LEFT", 40, -60) end -- (a test from the settings window: above it)
    ns.Layer(UIParent, strip, "FULLSCREEN_DIALOG"); ns.Layer(UIParent, fr, "FULLSCREEN_DIALOG")
    fr:SetFrameLevel(strip:GetFrameLevel() + 3)
  end
  content:SetFrameLevel(strip:GetFrameLevel() + 1)
  fr:ClearAllPoints(); fr:SetAllPoints(strip)
  state = { b = b, t = 0, hh = H0, made = 0, lvP = 0, spots = {}, count = {}, total = b.total, anchored = anchored }
  T.cloth:SetVertexColor(Mute(PROF_HEX[b.prof or ""] or DEFAULT_HEX, 0.3))
  T.medalIcon:SetTexture("Interface\\Icons\\" .. (PROF_ICON[b.prof or ""] or "INV_Misc_Gear_01"))
  SetSign()
  strip:SetHeight(1)
  strip:Show(); fr:Show()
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
  s.count[k] = (s.count[k] or 0) + 1
  -- the made item's quality (its "You create" line may come later: then a plain border)
  local q
  for _, d in pairs(b.items or {}) do if d.icon == (icon or b.icon) then q = d.quality end end
  local it = Pool(T.items, function() return { ic = NewIcon("OVERLAY", 5) } end)
  it.on, it.t0, it.i, it.k, it.n = true, s.t, i, k, s.count[k]
  it.icon, it.q = icon or b.icon, q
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
  -- how long Craft.lua's Crafted rows wait: until the corner has closed (the end starts 1 s after the last item)
  return math.max(0, s.lastMade + 1.0 - s.t) + FD + CLOSE_T
end
