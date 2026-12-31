-- Dopamine Loot: shared drawing and bookkeeping for the gathering moments ported from
-- docs/mockups/gathering-p2.html (Mining; Fishing and Skinning next; GatherHerb.lua has its own copy, tested first).
-- Every frame redraws each moment from its elapsed time with pooled textures and lines, in the page's coordinates:
-- x as the screen's, y DOWN from the node (the game's y = the node's y - page y). Three canvases on the effects
-- strata: under (ground), one clipping frame per moment (a stone half sunk in its mound), over (sparks, flying pieces).
local _, ns = ...
local UIParent = ns.Stage("loot") -- (the whole screen, or a preview box: Core.lua)

local D = {}
ns.GDraw = D

local WHITE = "Interface\\Buttons\\WHITE8X8"
D.MEDIA = "Interface\\AddOns\\DopamineLoot\\Media\\"
D.BORDER = "Interface\\COMMON\\WhiteIconFrame"
D.STAR = "Interface\\Cooldown\\star4"
D.WHITE = WHITE
local CIRCLE, GLOW = D.MEDIA .. "Circle.tga", D.MEDIA .. "Glow.tga"
local PI = math.pi

---------------------------------------------------------------------------
-- The page's helpers
---------------------------------------------------------------------------
function D.clamp(v) return v < 0 and 0 or (v > 1 and 1 or v) end
function D.lerp(a, b, t) return a + (b - a) * t end
function D.eOut(t) return 1 - (1 - t) ^ 3 end
function D.eIn(t) return t * t * t end
function D.eIO(t) if t < 0.5 then return 4 * t * t * t end return 1 - (-2 * t + 2) ^ 3 / 2 end
function D.eBack(t) return math.max(0, 1 + 2.7 * (t - 1) ^ 3 + 1.7 * (t - 1) ^ 2) end
function D.rnd(i) local s = math.sin(i * 127.1 + 311.7) * 43758.5453; return s - math.floor(s) end
function D.R(seed, a, b) return a + D.rnd(seed) * (b - a) end
function D.qpt(sx, sy, qx, qy, tx, ty, e)
  return (1 - e) * (1 - e) * sx + 2 * (1 - e) * e * qx + e * e * tx, (1 - e) * (1 - e) * sy + 2 * (1 - e) * e * qy + e * e * ty
end
function D.C(hex) return { tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255, tonumber(hex:sub(5, 6), 16) / 255 } end
function D.RGB(r, g, b) return { r / 255, g / 255, b / 255 } end
local clamp, lerp, eOut = D.clamp, D.lerp, D.eOut

---------------------------------------------------------------------------
-- Canvases and primitives
---------------------------------------------------------------------------
local Y0, OX, OY = 0, 0, 0 -- the current moment's node (game y), the camera shake
local cv                   -- the canvas being drawn on

local function NewCanvas(level, clip)
  local f = CreateFrame("Frame", nil, UIParent)
  ns.Layer(UIParent, f, "FULLSCREEN_DIALOG")
  f:SetFrameLevel(level)
  local host = f
  if clip then -- (a frame clips its child frames, not its own textures: the pieces go on a child)
    f:SetClipsChildren(true); host = CreateFrame("Frame", nil, f); host:SetAllPoints(UIParent)
  else f:SetAllPoints(UIParent) end
  return { frame = f, host = host, texs = {}, lines = {}, nT = 0, nL = 0, shownT = 0, shownL = 0 }
end
local function Flush(c)
  for j = c.nT + 1, c.shownT do c.texs[j]:Hide() end
  for j = c.nL + 1, c.shownL do c.lines[j]:Hide() end
  c.shownT, c.shownL, c.nT, c.nL = c.nT, c.nL, 0, 0
end

local under, over
local clips, freeClips = {}, {}
function D.Use(c) cv = c end
function D.Under() return under end
function D.Over() return over end

-- A texture centered at page (x, y); rot clockwise as on the page; c = {r, g, b}
function D.Tex(file, x, y, w, h, rot, c, a, sub, add, tc, layer)
  if a <= 0.004 or w <= 0.1 or h <= 0.1 then return end
  cv.nT = cv.nT + 1
  local t = cv.texs[cv.nT]
  if not t then t = cv.host:CreateTexture(nil, "ARTWORK"); cv.texs[cv.nT] = t end
  if t.file ~= file then t:SetTexture(file); t.file = file end
  if tc then t:SetRotation(0); t:SetTexCoord(tc[1], tc[2], tc[3], tc[4])
  else t:SetTexCoord(0, 1, 0, 1); t:SetRotation(rot and -rot or 0) end
  t:SetDrawLayer(layer or "ARTWORK", sub or 0)
  t:SetBlendMode(add and "ADD" or "BLEND")
  t:SetVertexColor(c[1], c[2], c[3])
  t:SetAlpha(math.min(1, a))
  t:ClearAllPoints()
  t:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x + OX, Y0 - y + OY)
  t:SetSize(w, h)
  t:Show()
end
function D.Ln(x1, y1, x2, y2, w, c, a, sub)
  if a <= 0.004 then return end
  cv.nL = cv.nL + 1
  local l = cv.lines[cv.nL]
  if not l then l = cv.host:CreateLine(nil, "ARTWORK"); l:SetTexture(WHITE); cv.lines[cv.nL] = l end
  l:SetDrawLayer("ARTWORK", sub or 1)
  l:SetVertexColor(c[1], c[2], c[3])
  l:SetAlpha(math.min(1, a))
  l:SetThickness(math.max(0.5, w))
  l:ClearAllPoints()
  l:SetStartPoint("BOTTOMLEFT", UIParent, x1 + OX, Y0 - y1 + OY)
  l:SetEndPoint("BOTTOMLEFT", UIParent, x2 + OX, Y0 - y2 + OY)
  l:Show()
end
local Tex, Ln = D.Tex, D.Ln

function D.Ellipse(x, y, rx, ry, c, a, sub) Tex(CIRCLE, x, y, 2 * rx, 2 * ry, nil, c, a, sub) end
function D.HalfTop(x, y, rx, ry, c, a, sub) Tex(CIRCLE, x, y - ry / 2, 2 * rx, ry, nil, c, a, sub, false, { 0, 1, 0, 0.5 }) end
function D.HalfBottom(x, y, rx, ry, c, a, sub) Tex(CIRCLE, x, y + ry / 2, 2 * rx, ry, nil, c, a, sub, false, { 0, 1, 0.5, 1 }) end
function D.Dot(x, y, r, c, a, sub) Tex(CIRCLE, x, y, 2 * r, 2 * r, nil, c, a, sub or 0) end
function D.Stroke(x, y, rx, ry, w, c, a, sub, n) -- an ellipse's outline in straight segments
  if a <= 0.004 or rx <= 0 then return end
  n = n or 24
  local px, py = x + rx, y
  for i = 1, n do
    local ang = i / n * 2 * PI
    local qx, qy = x + math.cos(ang) * rx, y + math.sin(ang) * ry
    Ln(px, py, qx, qy, w, c, a, sub)
    px, py = qx, qy
  end
end
function D.Star(x, y, s, rot, c, a, sub) if s > 0 then Tex(D.STAR, x, y, 2.4 * s, 2.4 * s, rot, c, a, sub or 5, true, nil, "OVERLAY") end end
function D.Glow(x, y, r, c, a, sub) Tex(GLOW, x, y, 2 * r, 2 * r, nil, c, a, sub or -7, true) end
-- a flying piece: the real item icon with its quality border (sx, sy: squash and stretch; ghost: a trail copy)
local WHITE3 = { 1, 1, 1 }
function D.Icon(p, x, y, s, a, rot, sx, sy, ghost)
  local w, h = s * (sx or 1), s * (sy or 1)
  Tex(p.icon, x, y, w, h, rot, WHITE3, a, ghost and 1 or 2, false, nil, "OVERLAY")
  Tex(D.BORDER, x, y, w, h, rot, p.qc, a, ghost and 1 or 3, false, nil, "OVERLAY")
end

-- the page's mound(): soil, its lit top, a hole
local SOIL, SOIL_TOP, HOLE = D.C("4a3624"), D.C("5c442c"), D.C("1a1209")
D.SOIL, D.SOIL_TOP, D.HOLE = SOIL, SOIL_TOP, HOLE
function D.Mound(x, gy, rx, ry, dome, a, hole)
  if a <= 0 or rx <= 0 then return end
  D.Ellipse(x, gy, rx, ry, SOIL, a, -6)
  D.HalfTop(x, gy - 1.5, rx * 0.72, ry * 0.58 + dome, SOIL_TOP, a, -5)
  if hole and hole > 0 then D.Ellipse(x, gy - 1, 10 * hole, 3.6 * hole, HOLE, a, -3) end
end
-- the page's dirt(): thrown out, bouncing once
local DIRT = D.RGB(96, 70, 44)
function D.Dirt(x, gy, t, seed, n, big)
  local a = 1 - clamp((t - 1) / 0.3)
  if a <= 0 or t < 0 then return end
  for i = 0, n - 1 do
    local vx, vy, g = D.R(seed + i + 20, -130, 130) * big, D.R(seed + i + 30, 100, 250) * big, 600
    local t1, s = 2 * vy / g, D.R(seed + i + 40, 1.8, 3.8)
    local px = x + vx * math.min(t, t1 + 0.1)
    local up
    if t < t1 then up = vy * t - g * t * t / 2 else local v2, tt = vy * 0.3, t - t1; up = math.max(0, v2 * tt - g * tt * tt / 2) end
    D.Dot(px, gy + D.R(seed + i + 50, -3, 4) - up, s, DIRT, a)
  end
end
-- the page's dust(): a soft puff that fades fast
local DUST = D.RGB(150, 130, 105)
function D.Dust(x, y, t, seed, n, spread)
  local u = t / 0.55
  if u <= 0 or u >= 1 then return end
  for i = 0, (n or 8) - 1 do
    local a, d = D.rnd(seed + i) * 2 * PI, (spread or 30) * eOut(u) * (0.5 + 0.5 * D.rnd(seed + i + 3))
    D.Dot(x + math.cos(a) * d, y + math.sin(a) * d * 0.4 - 8 * u, 2 + 3 * u, DUST, 0.45 * (1 - u))
  end
end

---------------------------------------------------------------------------
-- Moments: a kind (one profession) supplies its paths, drawing, shake and sounds; the runner keeps time, lands
-- the pieces (each counts into its row: ns.GatherApi) and cleans up
---------------------------------------------------------------------------
local moments, byId = {}, {}
local driver
local HWANDER = { 0, 2, -3, 4, 0, -1, 2, 5 } -- the landing notes (the herb's: HerbLand<note+3><piece>)

function D.Target(m, p) -- the piece's row icon in page coordinates, else the top of the loot column
  local row = ns.GatherApi and ns.GatherApi.RowFor(p.key, p)
  local k = UIParent:GetEffectiveScale()
  if row and row:IsShown() and row.icon:GetCenter() then
    local x, y = row.icon:GetCenter()
    local s = row:GetEffectiveScale() / k
    return x * s - UIParent:GetLeft(), m.y - y * s + UIParent:GetBottom()
  end
  local col = ns.LootColumn
  if col and col:GetLeft() then
    local s = col:GetEffectiveScale() / k
    return (col:GetLeft() + 15) * s - UIParent:GetLeft(), m.y - (col:GetTop() - 60) * s + UIParent:GetBottom()
  end
  return m.x + 300, -200
end
function D.FlightPos(m, p, t) -- the page's flightPos: a q arc, or a lob of height hgt
  local tx, ty = D.Target(m, p)
  local u = clamp((t - p.t0) / p.dur)
  if u > 0 then p.flying = true end -- (in the air: a moving loot window holds it)
  local sy = p.held and p.sy - 34 * eOut(math.min(1, p.held / 0.4)) or p.sy -- (held while the loot window moved)
  if p.q then
    local e = 1 - (1 - u) ^ 1.6
    local px, py = D.qpt(p.sx, sy, p.q[1], p.q[2], tx, ty, e)
    return px, py, p.spin * eOut(u), u
  end
  return lerp(p.sx, tx, u), lerp(sy, ty, u) - p.hgt * 4 * u * (1 - u), p.spin * eOut(u), u
end

local function CountIn(m, it, add) ns.GatherApi.CountIn(it.d, add, it.test, m.kind.name) end
local function Credit(m, key, last)
  local it = m.items[key]
  if not it then m.owed[key] = (m.owed[key] or 0) + 1; return end
  local left = it.n - it.counted
  local add = last and left or math.min(1, left)
  if add > 0 then it.counted = it.counted + add; CountIn(m, it, add) end
end
local function Land(m, i)
  local p = m.paths[i]
  m.landed[p.key] = (m.landed[p.key] or 0) + 1
  Credit(m, p.key, m.landed[p.key] >= m.perKey[p.key])
  if not m.calm then
    local s = HWANDER[(m.n + (i - 1) * 3) % 8 + 1]
    ns:PlayGatherFx(("HerbLand%d%d"):format(s + 3, math.min(2, i - 1)))
    if p.rare then ns:PlayGatherFx("HerbLandRare") end
  end
end
local function Finish(m)
  m.finished = true
  for _, it in pairs(m.items) do
    if it.n > it.counted then local add = it.n - it.counted; it.counted = it.n; CountIn(m, it, add) end
  end
  if m.clip then m.clip.frame:Hide(); freeClips[#freeClips + 1] = m.clip; m.clip = nil end
end

-- the loot window is moving (it opens, minimizes): pieces not yet in wait where they are, raised 34 (FlightPos)
local lastUp
local function Hold(m, dt)
  local any = false
  for k = m.done + 1, #m.arrive do
    local p = m.paths[m.arrive[k]]
    if p.flying then p.t0 = p.t0 + dt; p.arriveT = p.arriveT + dt; p.held = (p.held or 0) + dt; any = true end
  end
  if not any then return end
  for k = m.done + 2, #m.arrive do -- (the landing order stays: a piece not yet launched lands after the held ones)
    local a, b = m.paths[m.arrive[k - 1]], m.paths[m.arrive[k]]
    if b.arriveT < a.arriveT then b.arriveT = a.arriveT end
  end
  m.endT = m.endT + dt
end
local function Update()
  local now = GetTime()
  local dt = lastUp and now - lastUp or 0
  lastUp = now
  if dt > 0 and ns.GatherApi and ns.GatherApi.Held and ns.GatherApi.Held() then for _, m in ipairs(moments) do Hold(m, dt) end end
  local a = 0
  for _, m in ipairs(moments) do a = a + (m.kind.Shake and m.kind.Shake(m, now - m.t0) or 0) end
  OX, OY = 0, 0
  if a > 0 then OX, OY = math.sin(now * 83) * a, -math.cos(now * 71) * a * 0.6 end
  for i = #moments, 1, -1 do
    local m = moments[i]
    local lt = now - m.t0
    while m.done < #m.arrive and lt >= m.paths[m.arrive[m.done + 1]].arriveT do m.done = m.done + 1; Land(m, m.arrive[m.done]) end
    if lt >= m.endT then
      Finish(m); table.remove(moments, i)
    else
      Y0 = m.y
      if m.clip then -- the clipping frame: a box over the node, its bottom on the ground line
        local r = m.clipRect
        m.clip.frame:ClearAllPoints()
        m.clip.frame:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", m.x + r[1] + OX, m.y - r[4] + OY)
        m.clip.frame:SetSize(r[2] - r[1], r[4] - r[3])
      end
      cv = under
      m.kind.Draw(m, lt)
    end
  end
  Flush(under); Flush(over)
  for _, c in ipairs(clips) do Flush(c) end
  if #moments == 0 then driver:Hide(); lastUp = nil end
end

local function Create()
  under, over = NewCanvas(98), NewCanvas(102)
  driver = CreateFrame("Frame", nil, UIParent)
  driver:Hide()
  driver:SetScript("OnUpdate", Update)
end
-- A preview ended: its gathers go without counting
function D.StopTests()
  for i = #moments, 1, -1 do
    local m = moments[i]
    if m.test then
      m.finished = true
      if m.clip then m.clip.frame:Hide(); freeClips[#freeClips + 1] = m.clip; m.clip = nil end
      table.remove(moments, i)
    end
  end
  if driver then Update() end
end
function D.Clip(m) cv = m.clip or under end -- draw into this moment's clipping box

-- kind: { Paths(m, chosen, rareP) -> paths (t0, dur, sx, sy, q or hgt, spin), Draw(m, lt), Shake(m, lt), Sound(m),
--   E (the entrance), Pop(m) (its POP after the entrance), Hold(m) (how long the ground stays after the POP),
--   clipRect = { x0, x1, y0, y1 } in page units around the node (optional) }
function D.Start(kind, id, x, y, list, calm, test)
  if not driver then Create() end
  local now = GetTime()
  for k, m in pairs(byId) do if now - m.t0 > 30 then byId[k] = nil end end
  local normals, rareP = {}, nil
  for _, s in ipairs(list) do
    if (s.quality or 1) >= 2 then rareP = rareP or s
    else for _ = 1, math.max(1, s.count or 1) do normals[#normals + 1] = s end end
  end
  local chosen = {}
  for i = 1, math.min(#normals, rareP and 2 or 3) do chosen[#chosen + 1] = normals[i] end
  if rareP then chosen[#chosen + 1] = rareP end
  if #chosen == 0 then return false end
  D.gatherN = (D.gatherN or 0) + 1
  local m = {
    kind = kind, id = id, x = x, y = y, t0 = now, seed = math.floor(now * 1000) % 100000, n = D.gatherN,
    rare = rareP ~= nil, several = not rareP and #chosen >= 2, calm = calm and not rareP, test = test, list = list,
    items = {}, owed = {}, landed = {}, perKey = {}, done = 0,
  }
  m.paths = kind.Paths(m, chosen, rareP)
  for k, p in ipairs(m.paths) do
    local s = chosen[k]
    p.key, p.icon, p.rare = s.key, s.icon, s == rareP
    local qc = ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[s.quality or 1]
    p.qc = qc and { qc.r, qc.g, qc.b } or { 1, 1, 1 }
    m.perKey[s.key] = (m.perKey[s.key] or 0) + 1
  end
  m.arrive = {}
  local base = kind.E + kind.Pop(m)
  for k, p in ipairs(m.paths) do p.arriveT = base + p.t0 + p.dur + (kind.HOP or 0.2); m.arrive[k] = k end
  table.sort(m.arrive, function(a, b) return m.paths[a].arriveT < m.paths[b].arriveT end)
  m.endT = math.max(m.paths[m.arrive[#m.arrive]].arriveT + 0.4, base + kind.Hold(m))
  if kind.clipRect then
    local c = table.remove(freeClips) or NewCanvas(100, true)
    if not c.added then clips[#clips + 1] = c; c.added = true end
    c.frame:Show()
    m.clip, m.clipRect = c, kind.clipRect
  end
  if kind.Init then kind.Init(m) end
  moments[#moments + 1] = m
  byId[id] = m
  kind.Sound(m)
  driver:Show()
  return true
end

function D.Attach(kind, d, id, x, y, test, calm)
  local m = byId[id]
  if not m then
    if not D.Start(kind, id, x, y, { { key = d.id or d.name, icon = d.icon, quality = d.quality, count = d.count } }, calm, test) then return end
    m = byId[id]
  end
  local key = d.id or d.name
  local it = m.items[key]
  if it then it.n = it.n + (d.count or 1) else it = { d = d, n = d.count or 1, counted = 0, test = test }; m.items[key] = it end
  if m.finished or not m.perKey[key] then
    if m.finished then Credit(m, key, true) end
    return
  end
  local owed = m.owed[key]
  if owed then
    m.owed[key] = nil
    for j = 1, owed do Credit(m, key, j == owed and m.landed[key] >= m.perKey[key]) end
  end
end
