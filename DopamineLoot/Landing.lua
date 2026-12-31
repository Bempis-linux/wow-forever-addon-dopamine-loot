-- Dopamine Loot landings: plays a landing (the animation that brings an item in) from its data file in Landings/.
-- Those files are made from the locked mockups by tools/landings: for every frame, the list of pictures to draw,
-- each with its corners, color and "slot". A slot is one draw layer; pictures in the same slot never cover each other,
-- so the game may draw them in any order. Everything here is measured in mockup pixels from the landing's spot
-- (the item's middle), y down, times the player's scale.
local _, ns = ...

local byte, floor = string.byte, math.floor
local LINES = "Interface\\AddOns\\DopamineLoot\\Media\\Lines"
local DIR = "Interface\\AddOns\\DopamineLoot\\Landings\\"
local FPS = 60
local WIDE = 4000 -- further than any screen reaches from the spot
local PAGE_W = 2048
local SPOT_X, SPOT_Y = 860, 300 -- the spot in the mockup's screen
local LAYERS = { "BACKGROUND", "BORDER", "ARTWORK", "OVERLAY" }
local PER_FRAME = 64 -- slots a frame can hold: 4 layers of 16 steps
-- the line strips in Media/Lines.tga (16 x 256): top and height of each width, then the white square (tools/landings/lines.py)
local STRIPS = { { 2, 9 }, { 14, 12 }, { 29, 16 }, { 48, 24 }, { 75, 24 }, { 102, 40 }, { 145, 68 }, { 218, 4 } }

-- the corners as SetVertexOffset numbers them
local UL, LL, UR, LR = 1, 2, 3, 4

local Player = {}
Player.__index = Player

-- parent: the frame the landing lives in; its CENTER is the spot
function ns.CreateLanding(parent)
  local p = setmetatable({ parent = parent, k = 1, sides = {} }, Player)
  for i = 1, 2 do p.sides[i] = { frames = {}, pool = {}, used = {}, was = {}, spare = {} } end -- behind the item, in front of it
  return p
end

-- Frame levels: the drawing behind the item sits right over the parent, the drawing in front from `front` up
function Player:SetLevels(behind, front)
  self.levels = { behind, front }
  for i, side in ipairs(self.sides) do
    for n, f in pairs(side.frames) do f:SetFrameLevel(self.levels[i] + n) end
  end
end

local function NewTexture(self, side, i, slot)
  local n = floor(slot / PER_FRAME)
  local f = side.frames[n]
  if not f then
    f = CreateFrame("Frame", nil, self.parent)
    f:SetSize(2, 2)
    f:SetPoint("CENTER")
    f:EnableMouse(false)
    if self.levels then f:SetFrameLevel(self.levels[i] + n) end
    f:SetAlpha(self.fade or 1)
    side.frames[n] = f
  end
  local s = slot % PER_FRAME
  local layer, step = LAYERS[floor(s / 16) + 1], s % 16 - 8
  local spare = side.spare[n]
  local t = spare and table.remove(spare)
  if t then t:SetDrawLayer(layer, step); return t end -- (one an earlier landing left)
  t = f:CreateTexture(nil, layer, nil, step)
  -- a 1 x 1 texture at the spot; its corners are then moved to where the picture goes
  t:SetSize(1, 1)
  t:SetPoint("TOPLEFT", f, "CENTER")
  if t.SetSnapToPixelGrid then t:SetSnapToPixelGrid(false); t:SetTexelSnappingBias(0) end
  return t
end

-- The next free texture of a slot
local function Take(self, i, slot)
  local side = self.sides[i]
  local list = side.pool[slot]
  if not list then list = {}; side.pool[slot] = list end
  local n = (side.used[slot] or 0) + 1
  side.used[slot] = n
  local t = list[n]
  if not t then t = NewTexture(self, side, i, slot); list[n] = t end
  if n > (side.was[slot] or 0) then t:Show() end
  return t
end

local function SetLook(t, page, add)
  if t.page ~= page then t.page = page; t:SetTexture(page) end
  if t.add ~= add then t.add = add; t:SetBlendMode(add and "ADD" or "BLEND") end
end

-- One picture made of cells: squares cut from the landing's pages
local function DrawPicture(self, i, slot, pic, add, alpha)
  local L, k, C = self.L, self.k, self.L.cell
  local unit, gx, gy = L.pics[pic * 3 + 1], L.pics[pic * 3 + 2], L.pics[pic * 3 + 3]
  local size, row = C + 2, floor(PAGE_W / (C + 2))
  local cells, pageH, files = L.cells, L.pages, self.files
  for o = L.picOff[pic + 1] + 1, L.picOff[pic + 2], 6 do
    local t = Take(self, i, slot)
    if t.cell ~= o or t.land ~= L or t.k ~= k then
      local pg, n1, n2, x, y, lv = byte(cells, o, o + 5)
      local n, h = n1 * 256 + n2, pageH[pg + 1]
      local tx, ty = (n % row) * size + 1, floor(n / row) * size + 1
      SetLook(t, files[pg + 1], add)
      t:SetTexCoord(tx / PAGE_W, (tx + C) / PAGE_W, ty / h, (ty + C) / h)
      local s = unit * 2 ^ lv * k
      local px, py = ((gx + x) * unit - SPOT_X) * k, (SPOT_Y - (gy + y) * unit) * k
      t:SetVertexOffset(UL, px, py)
      t:SetVertexOffset(UR, px + s - 1, py)
      t:SetVertexOffset(LL, px, py - s + 1)
      t:SetVertexOffset(LR, px + s - 1, py - s + 1)
      t.cell, t.land, t.k = o, L, k
      t.sprite, t.white = nil, nil
    end
    if t.white ~= alpha then t.white = alpha; t:SetVertexColor(1, 1, 1, alpha) end
  end
end

-- How much higher the top of the screen is over the spot than it was in the mockup (a preview: the top of its box)
local function SkyLift(self)
  local sky = self.sky or UIParent
  local top, _, y = sky and sky:GetTop(), self.parent:GetCenter()
  if not top or not y then return 0 end
  return top * sky:GetEffectiveScale() / self.parent:GetEffectiveScale() - y - SPOT_Y * self.k
end

local function DrawFrame(self, f, alpha)
  local L, ops = self.L, self.L.ops
  local k, lift = self.k / 16, nil
  local o = L.off[f] + 1
  for i = 1, 2 do
    local a, b = byte(ops, o, o + 1)
    o = o + 2
    for _ = 1, a * 256 + b do
      local kind, slot = byte(ops, o, o + 1)
      if kind == 255 then
        local p1, p2, add = byte(ops, o + 2, o + 4)
        -- (light is stored brightened, so that its colors survive; add says how bright it really is)
        DrawPicture(self, i, slot, p1 * 256 + p2, add > 0, add > 0 and alpha * add / 255 or alpha)
        o = o + 5
      else
        local r1, r2, x1, x2, y1, y2, a1, a2, b1, b2, c1, c2, d1, d2, r, g, bl, al = byte(ops, o + 2, o + 19)
        o = o + 20
        local id = r1 * 256 + r2
        local t = Take(self, i, slot)
        if t.sprite ~= id or t.land ~= L then
          t.sprite, t.land, t.cell = id, L, nil
          if id < L.nSprites then
            local pg, x1, x2, y1, y2, w1, w2, h1, h2 = byte(L.sprites, id * 9 + 1, id * 9 + 9)
            local x, y, w, h = x1 * 256 + x2, y1 * 256 + y2, w1 * 256 + w2, h1 * 256 + h2
            SetLook(t, self.files[pg], kind % 2 == 1)
            t:SetTexCoord(x / PAGE_W, (x + w) / PAGE_W, y / L.pages[pg], (y + h) / L.pages[pg])
          else
            local s = STRIPS[id - L.nSprites + 1]
            SetLook(t, LINES, kind % 2 == 1)
            t:SetTexCoord(0.25, 0.75, s[1] / 256, (s[1] + s[2]) / 256)
          end
        else
          SetLook(t, t.page, kind % 2 == 1)
        end
        if kind == 2 then -- a shade over the whole screen
          t:SetVertexOffset(UL, -WIDE, WIDE)
          t:SetVertexOffset(UR, WIDE, WIDE)
          t:SetVertexOffset(LL, -WIDE, -WIDE)
          t:SetVertexOffset(LR, WIDE, -WIDE)
        else
          -- the top left corner, then the way to the top right one (a, b) and to the bottom left one (c, d)
          local x, y = (x1 * 256 + x2 - 32768) * k, (32768 - y1 * 256 - y2) * k
          if kind == 3 then lift = lift or SkyLift(self); y = y + lift end -- hangs at the top of the screen
          local ax, ay = (a1 * 256 + a2 - 32768) * k, (32768 - b1 * 256 - b2) * k
          local cx, cy = (c1 * 256 + c2 - 32768) * k, (32768 - d1 * 256 - d2) * k
          t:SetVertexOffset(UL, x, y)
          t:SetVertexOffset(UR, x + ax - 1, y + ay)
          t:SetVertexOffset(LL, x + cx, y + cy + 1)
          t:SetVertexOffset(LR, x + ax + cx - 1, y + ay + cy + 1)
        end
        t:SetVertexColor(r / 255, g / 255, bl / 255, al / 255 * alpha)
        t.white = nil
      end
    end
  end
end

local function Begin(self)
  for i = 1, 2 do local s = self.sides[i]; s.used, s.was = s.was, s.used; wipe(s.used) end
end
local function Finish(self)
  for i = 1, 2 do
    local s = self.sides[i]
    for slot, n in pairs(s.was) do
      local list = s.pool[slot]
      for j = (s.used[slot] or 0) + 1, n do list[j]:Hide() end
    end
  end
end

-- A landing's file holds its long lists and its drawing in one compressed string; this takes them out, once.
-- They stay until another landing is loaded.
local open
local function Numbers(line)
  local list, n = {}, 0
  for v in line:gmatch("%S+") do n = n + 1; list[n] = tonumber(v) end
  return list
end
local function Unpack(L)
  if open == L then return true end
  if open then open.off, open.pics, open.picOff, open.items, open.sprites, open.ops, open.cells = nil, nil, nil, nil, nil, nil, nil end
  open = nil
  local s = C_EncodingUtil.DecompressString(L.data, Enum.CompressionMethod.Zlib)
  if not s then return false end
  local at, lines = 1, {}
  for i = 1, 5 do
    local e = s:find("\n", at, true)
    lines[i] = Numbers(s:sub(at, e - 1))
    at = e + 1
  end
  L.off, L.pics, L.picOff, L.items = lines[1], lines[2], lines[3], lines[4]
  local a, b, c = unpack(lines[5])
  L.sprites, L.ops, L.cells = s:sub(at, at + a - 1), s:sub(at + a, at + a + b - 1), s:sub(at + a + b, at + a + b + c - 1)
  open = L
  return true
end

-- What stays on the item goes round once the landing is over: the last LOOP frames, with the end of one round
-- fading into the start of the next
local LOOP, FADE = 90, 30

-- Choose the landing. scale: UI units per mockup pixel. Returns false if we don't have it.
function Player:Load(id, scale)
  local L = ns.LANDINGS and ns.LANDINGS[id]
  if not L or not Unpack(L) then return false end
  self.L, self.k, self.f, self.count = L, scale or 1, nil, nil
  self.files = {}
  -- load its pages now, on 1 x 1 textures nobody can see, so nothing is missing when it plays
  self.warm = self.warm or {}
  for i in ipairs(L.pages) do
    self.files[i] = DIR .. id .. i
    local t = self.warm[i]
    if not t then
      t = self.parent:CreateTexture(nil, "BACKGROUND")
      t:SetSize(1, 1)
      t:SetPoint("CENTER")
      t:SetAlpha(0.01)
      self.warm[i] = t
    end
    t:SetTexture(self.files[i])
    t:Show()
  end
  for i = #L.pages + 1, #self.warm do self.warm[i]:SetTexture(nil); self.warm[i]:Hide() end
  return true
end

-- Make the textures the busiest moment needs before it plays, a part of them each call: made all at once in the
-- middle of an impact, thousands of them stop the game for a moment. Returns true when there is nothing left to make
local AT_ONCE = 250
function Player:Prepare()
  local left = AT_ONCE
  for i = 1, 2 do
    local side = self.sides[i]
    for n, most in ipairs(self.L.slots[i]) do
      local slot = n - 1
      local list = side.pool[slot]
      if not list then list = {}; side.pool[slot] = list end
      for j = #list + 1, most do
        if left == 0 then return false end
        left = left - 1
        local t = NewTexture(self, side, i, slot)
        t:Hide()
        list[j] = t
      end
    end
  end
  return true
end

-- Are all its pages in memory?
function Player:Ready()
  for i = 1, #self.L.pages do
    local t = self.warm[i]
    if t.IsObjectLoaded and not t:IsObjectLoaded() then return false end
  end
  return true
end

-- Seconds until the item is there, and until its name shows
function Player:ItemTime() return (self.L.itemAt - 1) / FPS end
function Player:NameTime() local n = self.L.name; return n > 0 and n / FPS or self:ItemTime() + 0.25 end

-- The recorded frame for a frame counted from the start, and the one it fades into (with how far) as a round ends
local function FrameAt(L, f)
  local last = L.frames
  if f <= last - FADE then return f, nil, 0 end
  local start = last - FADE - LOOP -- the round starts here
  if f > last then f = start + FADE + (f - start - FADE - 1) % LOOP + 1 end
  if f > last - FADE then return f, f - LOOP, (f - (last - FADE)) / (FADE + 1) end
  return f, nil, 0
end

-- How much of it shows, 0 to 1: what it leaves behind goes while you read the stats
function Player:SetFade(a)
  if a == (self.fade or 1) then return end
  self.fade = a
  for _, side in ipairs(self.sides) do for _, f in pairs(side.frames) do f:SetAlpha(a) end end
end

-- Show the moment t (seconds from the start)
function Player:Draw(t)
  local L = self.L
  self.count = t * FPS + 1
  local f, other, mix = FrameAt(L, floor(self.count))
  if f == self.f then return end
  self.f, self.other, self.mix = f, other, mix
  Begin(self)
  DrawFrame(self, f, 1 - mix)
  if other then DrawFrame(self, other, mix) end
  Finish(self)
end

-- Where the item is at the moment drawn last, in UI units from the spot (y up), or nil before it shows:
-- x, y (its middle), h (height), turn, tilt (radians), light, alpha, glow (0-1), and the glow's color
-- The item glides between the recorded frames: at more than 60 frames a second it would step otherwise.
local out, after = {}, {}
local function ReadItem(L, count, to)
  local f, other, mix = FrameAt(L, count)
  local n = (f - L.itemAt) * 11
  if n < 0 or not L.items[n + 11] then return false end
  for i = 1, 11 do to[i] = L.items[n + i] end
  if other and other >= L.itemAt then
    local m = (other - L.itemAt) * 11
    for i = 1, 8 do to[i] = to[i] + (L.items[m + i] - to[i]) * mix end
  end
  return true
end

function Player:Item()
  local L = self.L
  if not self.count or L.itemAt == 0 then return end
  local count = floor(self.count)
  if not ReadItem(L, count, out) then return end
  local part = self.count - count
  if part > 0 and ReadItem(L, count + 1, after) then
    for i = 1, 8 do out[i] = out[i] + (after[i] - out[i]) * part end
  end
  local k = self.k
  return (out[1] - SPOT_X) * k, (SPOT_Y - out[2]) * k, out[3] * k, out[4], out[5], out[6], out[7], out[8],
    out[9] / 255, out[10] / 255, out[11] / 255
end

-- Where the item ends up, in mockup pixels from the spot: x, y (its middle, y down), height
function Player:RestItem()
  local I = self.L.items
  local n = #I - 11
  if n < 0 then return 0, 0, 104 end
  return I[n + 1] - SPOT_X, I[n + 2] - SPOT_Y, I[n + 3]
end

function Player:Clear()
  if not self.L then return end
  Begin(self)
  Finish(self)
  for _, t in ipairs(self.warm) do t:SetTexture(nil); t:Hide() end
  -- let go of the big pages (a texture that still names one keeps it in memory), and keep the textures for the next
  -- landing, whatever its slots: frames keep theirs, only the draw layer changes
  for i = 1, 2 do
    local side = self.sides[i]
    for slot, list in pairs(side.pool) do
      local n = floor(slot / PER_FRAME)
      local spare = side.spare[n]
      if not spare then spare = {}; side.spare[n] = spare end
      for _, t in ipairs(list) do
        if t.page ~= LINES then t:SetTexture(nil); t.page = nil end
        t.sprite, t.cell, t.land = nil, nil, nil
        t:Hide()
        spare[#spare + 1] = t
      end
    end
    wipe(side.pool)
    wipe(side.used)
    wipe(side.was)
  end
  self.L, self.f, self.other = nil, nil, nil
end
