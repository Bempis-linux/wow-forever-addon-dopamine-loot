-- Dopamine Loot movable frames: any of our frames can be dragged into place. A feature registers its
-- anchor frame once:
--   ns.Mover.Register({ key = "tally", frame = f, label = "Harvest tally", point = "TOPRIGHT",
--     x = -16, y = -200, w = 210, h = 120, preview = function(on) ... end })
-- and the frame is placed from the saved spot (ns.settings.pos[key]), else the default (point on
-- UIParent's same point, offset x, y). "Move frames" (a settings button: ns.Mover.Unlock) shows a
-- labeled box over every registered frame: drag to move, right-click to put it back; "Undo" and "Done" on
-- the bar at the top. preview(on) lets a frame show sample content while it's being placed.
-- Only our own frames are moved; the game's Edit Mode is left alone (no hooks into Blizzard's UI).
local _, ns = ...

local Mover = {}
ns.Mover = Mover

local list = {}   -- key -> def, in registration order in `order`
local order = {}
local unlocked = false
local onDone      -- runs once after Done (the settings window comes back)
local before      -- the saved spots when moving began (Undo)
local bar         -- the "Done" bar shown while moving
local MIN_W, MIN_H = 80, 24

local function Saved() ns.settings.pos = ns.settings.pos or {}; return ns.settings.pos end

-- Puts a registered frame where it belongs (its saved spot, else the default)
function Mover.Apply(key)
  local d = list[key]
  if not d then return end
  local s = ns.settings and ns.settings.pos and ns.settings.pos[key]
  local p = s and s[1] or d.point
  d.frame:ClearAllPoints()
  d.frame:SetPoint(p, UIParent, p, s and s[2] or d.x or 0, s and s[3] or d.y or 0)
end

-- The x, y of a point ("TOPRIGHT", "CENTER", ...) on a frame's rectangle
local function PointXY(frame, p)
  local l, r, t, b = frame:GetLeft(), frame:GetRight(), frame:GetTop(), frame:GetBottom()
  if not l then return nil end
  local x = p:find("LEFT") and l or p:find("RIGHT") and r or (l + r) / 2
  local y = p:find("TOP") and t or p:find("BOTTOM") and b or (t + b) / 2
  return x, y
end

local function Size(d)
  local w, h = d.frame:GetWidth(), d.frame:GetHeight()
  return math.max(MIN_W, (w and w > 1) and w or d.w or MIN_W), math.max(MIN_H, (h and h > 1) and h or d.h or MIN_H)
end

-- The box over a frame while moving: drag it, right-click it to reset
local function Handle(d)
  if d.handle then return d.handle end
  local h = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
  h:SetFrameStrata("DIALOG")
  h:SetClampedToScreen(true)
  h:SetMovable(true)
  h:EnableMouse(true)
  h:RegisterForDrag("LeftButton")
  h:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
  h:SetBackdropColor(1, 0.83, 0.42, 0.12)
  h:SetBackdropBorderColor(1, 0.83, 0.42, 0.95)
  local tag = h:CreateTexture(nil, "ARTWORK")
  tag:SetTexture("Interface\\Buttons\\WHITE8X8")
  tag:SetVertexColor(0.043, 0.039, 0.047, 0.92)
  local label = h:CreateFontString(nil, "OVERLAY")
  label:SetFont("Fonts\\FRIZQT__.TTF", 13, "")
  label:SetTextColor(1, 0.83, 0.42)
  label:SetPoint("TOPLEFT", 8, -4)
  label:SetText(d.label)
  tag:SetPoint("TOPLEFT", 1, -1); tag:SetPoint("BOTTOMRIGHT", label, 7, -3)
  h:SetScript("OnDragStart", function(self) self:StartMoving() end)
  h:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local p = d.point
    local x, y = PointXY(self, p)
    local ux, uy = PointXY(UIParent, p)
    if x and ux then
      local k = self:GetEffectiveScale() / UIParent:GetEffectiveScale()
      Saved()[d.key] = { p, math.floor((x * k - ux) + 0.5), math.floor((y * k - uy) + 0.5) }
    end
    Mover.Apply(d.key)
    Mover.Fit(d.key)
    if d.moved then pcall(d.moved) end
  end)
  h:SetScript("OnMouseUp", function(_, button)
    if button == "RightButton" then Mover.Reset(d.key) end
  end)
  h:SetScript("OnEnter", function(self)
    ns.Tooltip():SetOwner(self, "ANCHOR_TOP")
    ns.Tooltip():SetText(d.label, 1, 0.82, 0)
    ns.Tooltip():AddLine("Drag to move. Right-click: back to where it started.", 1, 1, 1, true)
    ns.Tooltip():Show()
  end)
  h:SetScript("OnLeave", function(self) if ns.Tooltip():IsOwned(self) then ns.Tooltip():Hide() end end)
  d.handle = h
  return h
end

-- Lays the box over its frame
function Mover.Fit(key)
  local d = list[key]
  if not (d and d.handle) then return end
  local w, h = Size(d)
  local x, y = PointXY(d.frame, d.point)
  d.handle:ClearAllPoints()
  d.handle:SetSize(w, h)
  if x then d.handle:SetPoint(d.point, UIParent, "BOTTOMLEFT", x, y) else d.handle:SetPoint("CENTER") end
end

local function Bar()
  if bar then return bar end
  local K = ns.Win.K
  bar = CreateFrame("Frame", nil, UIParent)
  bar:SetFrameStrata("DIALOG")
  bar:SetFrameLevel(50)
  bar:SetHeight(44)
  bar:SetPoint("TOP", 0, -60)
  bar:EnableMouse(true)
  K.Rect(bar, "BACKGROUND", K.COL.bg):SetAllPoints()
  K.Border(bar, K.COL.edge)
  local t = K.Text(bar, 13, K.COL.text)
  t:SetPoint("LEFT", 16, 0)
  t:SetText("Drag the boxes where you want them. Right-click one to put it back.")
  local done = K.Button(bar, "Done", function() Mover.Lock() end)
  done:SetPoint("RIGHT", -10, 0)
  local undo = K.Link(bar, "Undo", function() Mover.Undo() end, K.COL.text)
  undo:SetPoint("RIGHT", done, "LEFT", -14, 0)
  bar:SetWidth(16 + t:GetStringWidth() + 20 + undo:GetWidth() + 14 + done:GetWidth() + 10)
  return bar
end

function Mover.IsUnlocked() return unlocked end

-- Shows the boxes over every registered frame that is in use (def.when). done: runs once when moving ends
function Mover.Unlock(done)
  onDone = done or onDone
  if unlocked then return end
  unlocked = true
  before = { popupPos = ns.settings.popupPos }
  for key, p in pairs(Saved()) do before[key] = { p[1], p[2], p[3] } end
  for _, key in ipairs(order) do
    local d = list[key]
    if not d.when or d.when() then
      if d.preview then pcall(d.preview, true) end
      Handle(d):Show()
      Mover.Fit(key)
    end
  end
  Bar():Show()
end

-- Everything back to where it was when moving began
function Mover.Undo()
  if not before then return end
  local pos = Saved()
  wipe(pos)
  for key, p in pairs(before) do if type(p) == "table" then pos[key] = { p[1], p[2], p[3] } end end
  ns.settings.popupPos = before.popupPos
  for _, key in ipairs(order) do
    local d = list[key]
    Mover.Apply(key)
    if d.handle and d.handle:IsShown() then
      if d.preview then pcall(d.preview, true) end -- (the popups' box stands at a preset)
      Mover.Fit(key)
    end
  end
end

function Mover.Lock()
  unlocked = false
  for _, key in ipairs(order) do
    local d = list[key]
    if d.handle then d.handle:Hide() end
    if d.preview then pcall(d.preview, false) end
  end
  if bar then bar:Hide() end
  before = nil
  local done = onDone
  onDone = nil
  if done then done() end
end

-- Back to the default spot (one frame, or all of them with no key)
function Mover.Reset(key)
  local pos = Saved()
  for _, k in ipairs(order) do
    if not key or k == key then
      pos[k] = nil
      Mover.Apply(k)
      if list[k].reset then pcall(list[k].reset) end
      if unlocked then Mover.Fit(k) end
    end
  end
end

-- def: key, frame, label, point (default "CENTER"), x, y, w, h (the box's size when the frame has
-- none yet), when() (false: no box, nothing plays there now), preview(on), moved() (after a drag), reset() (put back)
function Mover.Register(def)
  def.point = def.point or "CENTER"
  if not list[def.key] then order[#order + 1] = def.key end
  list[def.key] = def
  if ns.settings then Mover.Apply(def.key) end
  if unlocked then Handle(def):Show(); Mover.Fit(def.key) end
end

ns.OnInit(function() for _, key in ipairs(order) do Mover.Apply(key) end end)
