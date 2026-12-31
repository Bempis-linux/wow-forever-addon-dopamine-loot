-- Dopamine Loot settings pages, the 1.7.0 look (docs/settings-pages.md): a page inside the game's Options panel with
-- its feature's switch, a bar of tests that stays put, a live preview, tabs, and rows that say what they do right now.
-- Everything is our own plain frames: no shared game lists (they were "tainted by DopamineLoot"), nothing protected.
-- While a test plays on the screen the panel fades and only the test bar stays, at the top edge: only SetAlpha on the
-- panel, never Hide or fields on it (tested in game 2026-12-23: no blocked actions).
--
-- ns.Kit.Page{ name, intro, switch, bar, preview, tabs } -> page. A row is a table:
--   kind "check" | "choice" | "slider" | "item" | "button" | "title", name, about (text or function), get, set,
--   choices ({ { value, name, about, emblem } } or a function), min, max, step, text(v), when() (is it shown), tint(v), stay,
--   need() (why it does nothing right now, or nil: the row goes dim), off() (a "feature" row's name and icon go dim)
-- One tab: its name is a heading. No bar: a page without tests or a preview (the first page; main = true).
local _, ns = ...

local K = {}
ns.Kit = K

local MEDIA = "Interface\\AddOns\\DopamineLoot\\Media\\"
local WHITE = "Interface\\Buttons\\WHITE8X8"
local floor, max, min = math.floor, math.max, math.min

local function Hex(s) return { tonumber(s:sub(1, 2), 16) / 255, tonumber(s:sub(3, 4), 16) / 255, tonumber(s:sub(5, 6), 16) / 255 } end
local COL = {
  text = Hex("f1ecdf"), muted = Hex("a79e89"), dim = Hex("8b8372"), gold = Hex("ffd36a"), white = { 1, 1, 1 },
  bg = Hex("0b0a0c"), panel = Hex("15110f"), warn = Hex("e0a050"), edge = Hex("433a2c"), line = Hex("b08a3a"), key = Hex("15110c"), keyHot = Hex("2b2010"),
  keyDown = Hex("46340f"), hover = Hex("2b2630"), pick = Hex("3a2c10"), fill = Hex("a87e2c"), handle = Hex("e9e2d2"),
}
K.COL = COL

local function Clamp(v, a, b) return max(a, min(b, v)) end
local function Color(f, c, a) f:SetTextColor(c[1], c[2], c[3], a or 1) end
local function Tint(t, c, a) t:SetVertexColor(c[1], c[2], c[3], a or 1) end

---------------------------------------------------------------------------
-- Drawing
---------------------------------------------------------------------------
local function Rect(parent, layer, c, a, sub)
  local t = parent:CreateTexture(nil, layer, nil, sub or 0)
  t:SetTexture(WHITE)
  Tint(t, c, a)
  return t
end
local function Text(parent, size, c, align)
  local f = parent:CreateFontString(nil, "OVERLAY")
  f:SetFont(STANDARD_TEXT_FONT, size, "")
  Color(f, c)
  f:SetJustifyH(align or "LEFT")
  f:SetJustifyV("TOP")
  f:SetWordWrap(false)
  return f
end
local function Border(f, c, a)
  local b = {}
  for i = 1, 4 do b[i] = Rect(f, "BORDER", c, a, 2) end
  b[1]:SetPoint("TOPLEFT"); b[1]:SetPoint("TOPRIGHT"); b[1]:SetHeight(1)
  b[2]:SetPoint("BOTTOMLEFT"); b[2]:SetPoint("BOTTOMRIGHT"); b[2]:SetHeight(1)
  b[3]:SetPoint("TOPLEFT"); b[3]:SetPoint("BOTTOMLEFT"); b[3]:SetWidth(1)
  b[4]:SetPoint("TOPRIGHT"); b[4]:SetPoint("BOTTOMRIGHT"); b[4]:SetWidth(1)
  return b
end
local function Art(parent, name, size, c)
  local t = parent:CreateTexture(nil, "ARTWORK")
  t:SetTexture(MEDIA .. name)
  t:SetSize(size, size)
  Tint(t, c)
  return t
end
-- An emblem of a landing or theme (Emblems.lua), in its own colors
local function Emblem(parent, size)
  local t = parent:CreateTexture(nil, "ARTWORK")
  t:SetSize(size, size)
  function t:Set(id)
    local at = id and ns.EMBLEMS[id]
    self:SetShown(at ~= nil)
    if not at then return false end
    self:SetTexture(MEDIA .. "Emblems", nil, nil, "TRILINEAR")
    local x, y = at % 8, floor(at / 8)
    self:SetTexCoord(x / 8, (x + 1) / 8, y / 8, (y + 1) / 8)
    return true
  end
  return t
end
K.Rect, K.Text, K.Border = Rect, Text, Border

-- Follows the mouse until the left button is let go
local dragger = CreateFrame("Frame")
dragger:Hide()
local function Drag(fn, done)
  dragger:SetScript("OnUpdate", function(self)
    fn()
    if not IsMouseButtonDown("LeftButton") then
      self:Hide()
      self:SetScript("OnUpdate", nil)
      if done then done() end
    end
  end)
  dragger:Show()
end
-- Where the mouse is across f, from 0 to 1
local function Across(f)
  local x = GetCursorPosition()
  return Clamp((x / f:GetEffectiveScale() - (f:GetLeft() or 0)) / f:GetWidth(), 0, 1)
end

---------------------------------------------------------------------------
-- Buttons
---------------------------------------------------------------------------
-- The slim outlined button; art: a small icon before the text
function K.Button(parent, text, onClick, art)
  local b = CreateFrame("Button", nil, parent)
  b:SetHeight(26)
  b.bg = Rect(b, "BACKGROUND", COL.key, 0.92)
  b.bg:SetAllPoints()
  Border(b, COL.line)
  b.label = Text(b, 13, COL.gold, "CENTER")
  b.label:SetPoint("CENTER", art and 7 or 0, 0)
  if art then
    b.art = Art(b, art, 9, COL.gold)
    b.art:SetPoint("RIGHT", b.label, "LEFT", -6, 0)
  end
  function b:SetLabel(t) self.label:SetText(t); self:SetWidth(self.label:GetStringWidth() + (art and 40 or 26)) end
  b:SetLabel(text)
  b:SetScript("OnEnter", function(self) Tint(self.bg, COL.keyHot, 0.96) end)
  b:SetScript("OnLeave", function(self) Tint(self.bg, COL.key, 0.92) end)
  b:SetScript("OnMouseDown", function(self) Tint(self.bg, COL.keyDown) end)
  b:SetScript("OnMouseUp", function(self) Tint(self.bg, self:IsMouseOver() and COL.keyHot or COL.key, 0.94) end)
  b:SetScript("OnClick", onClick)
  return b
end

function K.Check(parent, get, set)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(24, 24)
  Rect(b, "BACKGROUND", COL.bg):SetAllPoints()
  local ring = Border(b, COL.line, 0.7)
  b.mark = b:CreateTexture(nil, "ARTWORK")
  b.mark:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
  b.mark:SetPoint("CENTER")
  b.mark:SetSize(30, 30)
  function b:Sync() self.mark:SetShown(get() and true or false) end
  b:SetScript("OnClick", function(self) set(not get()); self:Sync() end)
  b:SetScript("OnEnter", function() for _, t in ipairs(ring) do t:SetAlpha(1) end end)
  b:SetScript("OnLeave", function() for _, t in ipairs(ring) do t:SetAlpha(0.7) end end)
  return b
end

-- A few choices side by side, the picked one lit. choices: { { value, name, nil, emblem } }; tint(value) -> r, g, b
function K.Segments(parent, choices, get, set, tint, width)
  local f = CreateFrame("Frame", nil, parent)
  f:SetHeight(26)
  Rect(f, "BACKGROUND", COL.bg):SetAllPoints()
  Border(f, COL.edge)
  f.b = {}
  local sum = 0
  for i, o in ipairs(choices) do
    local b = CreateFrame("Button", nil, f)
    b.v = o[1]
    b.bg = Rect(b, "BORDER", COL.pick)
    b.bg:SetAllPoints()
    b.ring = Border(b, COL.line, 0.8)
    b.label = Text(b, width and 13 or 12.5, COL.muted, "CENTER")
    b.label:SetPoint("CENTER", o[4] and 11 or 0, 0)
    b.label:SetText(o[2])
    b.wide = b.label:GetStringWidth()
    if o[4] then
      local e = Emblem(b, 18)
      e:SetPoint("RIGHT", b.label, "LEFT", -4, 0)
      e:Set(o[4])
      b.wide = b.wide + 22
    end
    sum = sum + b.wide
    function b:Draw()
      local on = get() == self.v
      self.bg:SetShown(on)
      for _, t in ipairs(self.ring) do t:SetShown(on) end
      if tint then
        local r, g, bl = tint(self.v)
        local m = on and 0.45 or self.hot and 0.25 or 0
        self.label:SetTextColor(r + (1 - r) * m, g + (1 - g) * m, bl + (1 - bl) * m)
      else Color(self.label, on and COL.gold or self.hot and COL.white or COL.muted) end
    end
    b:SetScript("OnClick", function(self) set(self.v); f:Sync() end)
    b:SetScript("OnEnter", function(self) self.hot = true; self:Draw() end)
    b:SetScript("OnLeave", function(self) self.hot = false; self:Draw() end)
    f.b[i] = b
  end
  local pad = width and max(8, (width - 4 - sum) / #choices) or 11
  local x = 2
  for _, b in ipairs(f.b) do
    b:SetPoint("TOPLEFT", x, -2)
    b:SetSize(b.wide + pad, 22)
    x = x + b.wide + pad
  end
  f:SetWidth(x + 2)
  function f:Sync() for _, b in ipairs(self.b) do b:Draw() end end
  return f
end

---------------------------------------------------------------------------
-- Scrolling: the wheel and a slim bar
---------------------------------------------------------------------------
function K.Scroll(parent)
  local s = CreateFrame("ScrollFrame", nil, parent)
  local child = CreateFrame("Frame", nil, s)
  child:SetSize(10, 10)
  s:SetScrollChild(child)
  s.child, s.at, s.full = child, 0, 0
  local bar = CreateFrame("Button", nil, s)
  bar:SetWidth(10)
  bar:SetFrameLevel(s:GetFrameLevel() + 30)
  bar.t = Rect(bar, "OVERLAY", COL.line, 0.6)
  bar.t:SetPoint("TOPRIGHT", -2, 0)
  bar.t:SetPoint("BOTTOMRIGHT", -2, 0)
  bar.t:SetWidth(3)
  function s:To(v)
    local h = self:GetHeight()
    local range = max(0, self.full - h)
    self.at = Clamp(v, 0, range)
    self:SetVerticalScroll(self.at)
    bar:SetShown(range > 1)
    if range > 1 then
      local bh = max(24, h * h / self.full)
      bar:SetHeight(bh)
      bar:SetPoint("TOPRIGHT", 0, -(h - bh) * self.at / range)
    end
  end
  function s:SetContent(w, h) child:SetSize(max(1, w), max(1, h)); self.full = h; self:To(self.at) end
  s:EnableMouseWheel(true)
  s:SetScript("OnMouseWheel", function(self, d) if not self.keep then K.CloseList() end; self:To(self.at - d * 48) end)
  bar:SetScript("OnMouseDown", function(self)
    local from, _, y0 = s.at, GetCursorPosition()
    Drag(function()
      local _, y = GetCursorPosition()
      s:To(from + (y0 - y) / s:GetEffectiveScale() * (s.full - s:GetHeight()) / max(1, s:GetHeight() - self:GetHeight()))
    end)
  end)
  bar:SetScript("OnEnter", function(self) self.t:SetWidth(5) end)
  bar:SetScript("OnLeave", function(self) self.t:SetWidth(3) end)
  return s
end

---------------------------------------------------------------------------
-- The open list of a choice: every option with a line about it. One for all pages
---------------------------------------------------------------------------
local list
local function Choices(row) return type(row.choices) == "function" and row.choices() or row.choices end
function K.CloseList() if list and list:IsShown() then list:Hide() end end

local function ListRow(i)
  local r = list.rows[i]
  if r then return r end
  r = CreateFrame("Button", nil, list.scroll.child)
  r.bg = Rect(r, "BACKGROUND", COL.hover)
  r.bg:SetAllPoints()
  r.emblem = Emblem(r, 26)
  r.emblem:SetPoint("LEFT", 8, 0)
  r.name = Text(r, 13, COL.text)
  r.line = Text(r, 11.5, COL.muted)
  r.line:SetWordWrap(true)
  function r:Draw()
    Tint(self.bg, self.on and COL.pick or COL.hover)
    self.bg:SetAlpha((self.on or self.hot) and 1 or 0)
    Color(self.name, self.on and COL.gold or self.hot and COL.white or COL.text)
  end
  r:SetScript("OnEnter", function(self) self.hot = true; self:Draw(); list.over, list.overT = self.v, 0 end)
  r:SetScript("OnLeave", function(self) self.hot = false; self:Draw(); list.over = nil end)
  r:SetScript("OnClick", function(self)
    local row = list.row
    list.over, list.tried = nil, nil
    list.pick(self.v)
    if row.stay then for _, o in ipairs(list.rows) do o.on = o.v == row.get(); o:Draw() end else K.CloseList() end
  end)
  list.rows[i] = r
  return r
end

local function OpenList(row, at, pick)
  if not list then
    list = CreateFrame("Frame", nil, UIParent)
    list:SetFrameStrata("FULLSCREEN_DIALOG")
    list:SetFrameLevel(500) -- (over a preview that plays in the same layer)
    list:EnableMouse(true)
    Rect(list, "BACKGROUND", COL.panel):SetAllPoints()
    Border(list, COL.line, 0.8)
    list.rows = {}
    list.scroll = K.Scroll(list)
    list.scroll.keep = true
    list.scroll:SetPoint("TOPLEFT", 4, -4)
    list.scroll:SetPoint("BOTTOMRIGHT", -4, 4)
    list:Hide()
    -- a click anywhere else closes it (looked at, not caught, so the click still does its job)
    list:SetScript("OnUpdate", function(self)
      if not self.at:IsVisible() then return self:Hide() end
      local down = IsMouseButtonDown("LeftButton") or IsMouseButtonDown("RightButton")
      if down and not self.down and not self:IsMouseOver() and not self.at:IsMouseOver() then self:Hide() end
      self.down = down
    end)
    list:HookScript("OnUpdate", function(self, dt) -- resting on an option tries it (row.try), without picking it
      if self.over == nil or not self.row.try then return end
      self.overT = self.overT + dt
      if self.overT > 0.3 and self.tried ~= self.over then self.tried = self.over; self.row.try(self.over) end
    end)
    list:SetScript("OnHide", function(self) -- closed without picking: back to what you have
      local tried = self.tried
      self.over, self.tried = nil, nil
      if tried ~= nil and self.at:IsVisible() then self.row.try(nil) end
    end)
  end
  if list:IsShown() and list.row == row then return list:Hide() end
  list.row, list.at, list.pick, list.down = row, at, pick, true
  list.over, list.tried = nil, nil
  local now, y, onY, w = row.get(), 0, 0, max(at:GetWidth(), row.wide or 300)
  local options = Choices(row)
  for i, o in ipairs(options) do
    local r = ListRow(i)
    r.v, r.on, r.hot = o[1], o[1] == now, false
    r.name:SetText(o[2])
    local x = r.emblem:Set(o[4]) and 44 or 10
    r.name:SetPoint("TOPLEFT", x, o[4] and not o[3] and -13 or -5)
    r.line:SetPoint("TOPLEFT", x, -21)
    r.line:SetWidth(w - 24 - x)
    r.line:SetText(o[3] or "")
    local h = o[3] and 28 + r.line:GetStringHeight() or o[4] and 40 or 25
    r:SetPoint("TOPLEFT", 0, -y)
    r:SetSize(w - 14, h)
    r:Draw()
    r:Show()
    if r.on then onY = y end
    y = y + h
  end
  for i = #options + 1, #list.rows do list.rows[i]:Hide(); list.rows[i].v = nil end
  local k = at:GetEffectiveScale() / UIParent:GetEffectiveScale()
  local below, above = (at:GetBottom() or 300) - 12, UIParent:GetHeight() / k - (at:GetTop() or 300) - 12
  local up = y + 8 > below and above > below and not (row.try and below > 200) -- (one that tries things leaves the preview in sight)
  list:SetScale(k)
  list:SetSize(w, min(y + 8, max(110, up and above or below), 380))
  list:ClearAllPoints()
  if up then list:SetPoint("BOTTOMRIGHT", at, "TOPRIGHT", 0, 4) else list:SetPoint("TOPRIGHT", at, "BOTTOMRIGHT", 0, -4) end
  list:Show()
  list.scroll:SetContent(w - 14, y)
  list.scroll:To(onY - 40)
end

---------------------------------------------------------------------------
-- The controls of a row. Each has Sync(): show what the setting is now
---------------------------------------------------------------------------
local CONTROL_W = 300

local function Arrow(parent, art, onClick)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(22, 26)
  b.art = Art(b, art, 11, COL.gold)
  b.art:SetPoint("CENTER")
  b:SetScript("OnEnter", function(self) Tint(self.art, COL.white) end)
  b:SetScript("OnLeave", function(self) Tint(self.art, COL.gold) end)
  b:SetScript("OnClick", onClick)
  return b
end

-- What is picked, and a click opens the list of all: also a small dropdown for the test bar
function K.Drop(parent, row, set)
  local v = CreateFrame("Button", nil, parent)
  v:SetSize(row.width or 130, 26)
  v.bg = Rect(v, "BACKGROUND", COL.bg)
  v.bg:SetAllPoints()
  Border(v, COL.edge)
  v.label = Text(v, 13, COL.text)
  v.label:SetPoint("RIGHT", -26, 0)
  v.emblem = Emblem(v, 20)
  v.emblem:SetPoint("LEFT", 7, 0)
  local down = Art(v, "WinDown", 10, COL.gold)
  down:SetPoint("RIGHT", -9, 0)
  v:SetScript("OnEnter", function(self) Tint(self.bg, COL.hover) end)
  v:SetScript("OnLeave", function(self) Tint(self.bg, COL.bg) end)
  v:SetScript("OnClick", function(self) OpenList(row, self, set) end)
  function v:Sync()
    local text, emblem = "", nil
    for _, o in ipairs(Choices(row)) do if o[1] == row.get() then text, emblem = o[2], o[4] end end
    self.label:SetPoint("LEFT", self.emblem:Set(emblem) and 34 or 10, 0)
    self.label:SetText(text)
  end
  return v
end

-- arrows to step through, and the value opens the list of all
local function Stepper(parent, row, set)
  local f = CreateFrame("Frame", nil, parent)
  f:SetSize(CONTROL_W, 28)
  local function Step(d)
    K.CloseList()
    local options, at = Choices(row), 0
    for i, o in ipairs(options) do if o[1] == row.get() then at = i end end
    set(options[(at - 1 + d) % #options + 1][1])
  end
  local prev, nxt = Arrow(f, "WinPrev", function() Step(-1) end), Arrow(f, "WinNext", function() Step(1) end)
  prev:SetPoint("LEFT")
  nxt:SetPoint("RIGHT")
  local v = K.Drop(f, row, set)
  v:ClearAllPoints()
  v:SetPoint("TOPLEFT", 24, 0)
  v:SetPoint("BOTTOMRIGHT", -24, 0)
  function f:Sync() v:Sync() end
  return f
end

-- A number field: Enter or clicking away keeps it, Escape undoes
local function Field(parent, w, show, take)
  local e = CreateFrame("EditBox", nil, parent)
  e:SetSize(w, 26)
  e:SetAutoFocus(false)
  e:SetFont(STANDARD_TEXT_FONT, 13, "")
  Color(e, COL.text)
  e:SetJustifyH("CENTER")
  e:SetMaxLetters(8)
  Rect(e, "BACKGROUND", COL.bg):SetAllPoints()
  Border(e, COL.edge)
  e:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
  e:SetScript("OnEditFocusLost", function(self)
    self:HighlightText(0, 0)
    local n = not self.undo and tonumber((self:GetText():gsub(",", "."):match("%-?[%d%.]+"))) -- "0,5" where a comma is the decimal mark
    self.undo = nil
    if n then take(n) end
    self:SetText(show())
  end)
  e:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
  e:SetScript("OnEscapePressed", function(self) self.undo = true; self:ClearFocus() end)
  function e:Sync() if not self:HasFocus() then self:SetText(show()); self:SetCursorPosition(0) end end
  return e
end

-- row.held(on): told when its bar is held and let go
local function Slider(parent, row, set)
  local f = CreateFrame("Frame", nil, parent)
  f:SetSize(CONTROL_W, 26)
  local function Take(v)
    v = Clamp(floor((v - row.min) / row.step + 0.5) * row.step + row.min, row.min, row.max)
    v = floor(v * 1000 + 0.5) / 1000
    if v ~= row.get() then set(v) end
  end
  local prev, nxt = Arrow(f, "WinPrev", function() Take(row.get() - row.step) end), Arrow(f, "WinNext", function() Take(row.get() + row.step) end)
  prev:SetPoint("LEFT")
  local num = Field(f, 72, function() return row.text and row.text(row.get()) or tostring(row.get()) end,
    function(n) Take(n / (row.per or 1)) end)
  num:SetPoint("RIGHT")
  nxt:SetPoint("RIGHT", num, "LEFT", -4, 0)
  local bar = CreateFrame("Button", nil, f)
  bar:SetPoint("LEFT", prev, "RIGHT", 2, 0)
  bar:SetPoint("RIGHT", nxt, "LEFT", -2, 0)
  bar:SetHeight(24)
  local groove = Rect(bar, "BACKGROUND", COL.bg)
  groove:SetPoint("LEFT")
  groove:SetPoint("RIGHT")
  groove:SetHeight(6)
  local fill = Rect(bar, "BORDER", COL.fill)
  fill:SetPoint("LEFT")
  fill:SetHeight(4)
  local handle = Rect(bar, "ARTWORK", COL.handle)
  handle:SetSize(9, 18)
  function f:Sync()
    local w = bar:GetWidth()
    local u = Clamp((row.get() - row.min) / (row.max - row.min), 0, 1)
    fill:SetWidth(max(1, w * u))
    handle:SetPoint("CENTER", bar, "LEFT", 5 + (w - 10) * u, 0)
    num:Sync()
  end
  bar:SetScript("OnSizeChanged", function() f:Sync() end)
  bar:SetScript("OnMouseDown", function(self, button)
    if button ~= "LeftButton" then return end
    K.CloseList()
    if row.held then row.held(true) end
    Drag(function() Take(row.min + Across(self) * (row.max - row.min)) end, row.held and function() row.held(false) end)
  end)
  bar:SetScript("OnEnter", function() Tint(handle, COL.white) end)
  bar:SetScript("OnLeave", function() Tint(handle, COL.handle) end)
  return f
end

local function ItemField(parent, row, set)
  local f = CreateFrame("Frame", nil, parent)
  f:SetSize(CONTROL_W, 26)
  local num
  local go = K.Button(f, row.button, function() num:ClearFocus(); row.run() end)
  go:SetPoint("RIGHT")
  num = Field(f, 84, function() return tostring(row.get()) end, function(n) set(floor(Clamp(n, 1, 9999999))) end)
  num:SetPoint("RIGHT", go, "LEFT", -6, 0)
  function f:Sync() num:Sync() end
  return f
end

-- A few named options that change with another setting: all of them in sight, or just the name when there is one
local function Options(parent, row, set)
  local f = CreateFrame("Frame", nil, parent)
  f:SetSize(CONTROL_W, 26)
  f.sets = {}
  local only = Text(f, 13, COL.text, "RIGHT")
  only:SetPoint("RIGHT", -11, 0)
  local mark = Emblem(f, 18)
  mark:SetPoint("RIGHT", only, "LEFT", -4, 0)
  function f:Sync()
    local options, key = Choices(row), ""
    for _, o in ipairs(options) do key = key .. o[1] .. " " end
    for k, s in pairs(self.sets) do s:SetShown(k == key) end
    only:SetText(#options == 1 and options[1][2] or "")
    local marked = mark:Set(#options == 1 and options[1][4] or nil)
    if #options < 2 then self:SetWidth(only:GetStringWidth() + (marked and 34 or 12)); return end
    local s = self.sets[key]
    if not s then
      s = K.Segments(self, options, row.get, set)
      s:SetPoint("RIGHT")
      self.sets[key] = s
    end
    self:SetWidth(s:GetWidth())
    s:Sync()
  end
  return f
end

local function Control(parent, row, set)
  if row.kind == "options" then return Options(parent, row, set) end
  if row.kind == "check" or row.kind == "feature" then return K.Check(parent, row.get, set) end
  if row.kind == "slider" then return Slider(parent, row, set) end
  if row.kind == "item" then return ItemField(parent, row, set) end
  if row.kind == "choice" then
    if type(row.choices) == "table" and #row.choices <= 3 then return K.Segments(parent, row.choices, row.get, set, nil, CONTROL_W) end
    return Stepper(parent, row, set)
  end
  local b = K.Button(parent, row.button, row.run)
  function b:Sync() end
  return b
end

---------------------------------------------------------------------------
-- A page
---------------------------------------------------------------------------
local pages = {}
K.pages = pages

-- One frame moves the game's panel out of the way and back
local away = { alpha = 1, goal = 1 }
local fader = CreateFrame("Frame")
fader:Hide()
local function ComeBack(now)
  away.goal, away.busy = 1, nil
  if now then away.alpha = 1; SettingsPanel:SetAlpha(1) end
  if away.page then away.page:BarHome(); away.page = nil end
  if not now then fader:Show() end
end
fader:SetScript("OnUpdate", function(self, dt)
  if away.alpha ~= away.goal then
    local step = dt / 0.16
    away.alpha = away.alpha < away.goal and min(away.goal, away.alpha + step) or max(away.goal, away.alpha - step)
    SettingsPanel:SetAlpha(away.alpha)
  end
  if away.busy then
    away.t = away.t + dt
    if away.t > 1.2 and not away.busy() or away.t > 40 then ComeBack() end -- (an item may take a moment to load)
  elseif away.goal == 1 and away.alpha == 1 then
    self:Hide()
  end
end)
local fight = CreateFrame("Frame")
fight:RegisterEvent("PLAYER_REGEN_DISABLED")
fight:SetScript("OnEvent", function() if ns.EndPreviews then ns.EndPreviews() end; if away.page or away.alpha < 1 then ComeBack(true) end end)

local Page = {}
Page.__index = Page

-- The panel fades, the test bar goes to the top edge; both come back when busy() says it's over
function Page:ClearTheWay(busy)
  if InCombatLockdown() then return end
  K.CloseList()
  away.t, away.goal, away.busy = 0, 0, busy
  if away.page ~= self then
    away.page = self
    local b = self.bar
    b:SetParent(UIParent)
    b:SetFrameStrata("FULLSCREEN_DIALOG")
    b:ClearAllPoints()
    b:SetPoint("TOP", UIParent, "TOP", 0, -12)
    b:SetWidth(self.w)
    b.back:Show()
  end
  fader:Show()
end
-- The panel turns to glass while a size is dragged, so the popup behind it shows
function Page:Glass(on)
  if on and InCombatLockdown() then return end
  away.goal = on and 0.12 or 1
  fader:Show()
end
function Page:BarHome()
  local b = self.bar
  b:SetParent(self.panel)
  b:SetFrameStrata(self.panel:GetFrameStrata())
  b:ClearAllPoints()
  b:SetPoint("TOPLEFT", 14, -54)
  b:SetWidth(self.w)
  b.back:Hide()
end

-- What waits for a later moment on this page (a preview that plays once a slider rests)
function Page:Later(secs, fn)
  self.later = (self.later or 0) + 1
  local my = self.later
  C_Timer.After(secs, function() if my == self.later then fn() end end)
end
function Page:Pause() self.later = (self.later or 0) + 1 end

-- Every row and control shows its setting again; rows that don't apply now go away
function Page:Sync()
  if self.introText then self.intro:SetText(self.introText()) end
  if self.switch then self.switch:Sync() end
  for _, c in ipairs(self.bar and self.bar.controls or {}) do c:Sync() end
  for _, t in ipairs(self.tabs) do t.button:Draw() end
  self:Layout()
end

local function RowFrame(self, tab, row)
  local r = CreateFrame("Frame", nil, tab.scroll.child)
  if row.kind == "title" then
    r.name = Text(r, 13, COL.gold)
    r.name:SetPoint("BOTTOMLEFT", 2, 5)
    r.name:SetText(row.name)
    return r
  end
  local x = row.kind == "feature" and 52 or 6
  r.name = Text(r, 13.5, COL.white)
  r.name:SetPoint("TOPLEFT", x, -8)
  r.about = Text(r, 11.5, COL.muted)
  r.about:SetPoint("TOPLEFT", x, -25)
  r.about:SetWordWrap(true)
  r.about:SetSpacing(2)
  if row.kind == "feature" then -- a feature on the first page: its icon and name open its page, the check is its switch
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetTexture(MEDIA .. "Features", nil, nil, "TRILINEAR")
    r.icon:SetSize(34, 34)
    r.icon:SetPoint("LEFT", 8, 0)
    local ix, iy = row.icon % 4, floor(row.icon / 4)
    r.icon:SetTexCoord(ix / 4, (ix + 1) / 4, iy / 4, (iy + 1) / 4)
    local go = Art(r, "WinNext", 9, COL.gold)
    go:SetPoint("LEFT", r.name, "RIGHT", 7, 0)
    local b = CreateFrame("Button", nil, r)
    b:SetPoint("TOPLEFT")
    b:SetPoint("BOTTOMRIGHT", -52, 0)
    local hot = Rect(b, "BACKGROUND", COL.hover, 0.55)
    hot:SetAllPoints()
    hot:Hide()
    b:SetScript("OnEnter", function() hot:Show(); Color(r.name, COL.gold) end)
    b:SetScript("OnLeave", function() hot:Hide(); Color(r.name, COL.white) end)
    b:SetScript("OnClick", row.open)
  end
  r.c = Control(r, row, function(v) row.set(v); self:Sync(); if self.changed then self.changed(row, v) end end)
  if row.kind == "feature" then r.c:SetPoint("RIGHT", -16, 0)
  elseif row.kind == "check" then r.c:SetPoint("TOPRIGHT", -CONTROL_W - 8 + 24 + 24, -8) else r.c:SetPoint("TOPRIGHT", -14, -8) end
  return r
end

function Page:Layout()
  local tab = self.tab
  if not tab or not self.w then return end
  local w = self.w
  local y = 6
  for i, row in ipairs(tab.rows) do
    local r = tab.frames[i]
    local on = not row.when or row.when()
    if on and not r then r = RowFrame(self, tab, row); tab.frames[i] = r end
    if r then r:SetShown(on) end
    if on then
      local h = 30
      if row.kind ~= "title" then
        r.name:SetText(type(row.name) == "function" and row.name() or row.name)
        if row.kind == "options" then r.c:Sync() end -- (as wide as its names)
        r.about:SetWidth(w - (row.kind == "options" and r.c:GetWidth() or row.kind == "feature" and 90 or CONTROL_W) - 42)
        local need = row.need and row.need()
        r.about:SetText(need or type(row.about) == "function" and row.about() or row.about or "")
        if row.need then
          Color(r.about, need and COL.warn or COL.muted)
          Color(r.name, need and COL.dim or COL.white)
          r.c:SetAlpha(need and 0.35 or 1)
          if need and not r.cover then -- (nothing to click there)
            r.cover = CreateFrame("Frame", nil, r)
            r.cover:SetAllPoints(r.c)
            r.cover:SetFrameLevel(r.c:GetFrameLevel() + 20)
            r.cover:EnableMouse(true)
          end
          if r.cover then r.cover:SetShown(need ~= nil) end
        end
        if row.off then
          local off = row.off()
          r.icon:SetDesaturated(off)
          r.icon:SetAlpha(off and 0.5 or 1)
          r.name:SetAlpha(off and 0.6 or 1)
          r.about:SetAlpha(off and 0.6 or 1)
        end
        h = r.about:GetText() == "" and row.kind == "options" and 32 or max(44, 34 + r.about:GetStringHeight())
      end
      r:SetPoint("TOPLEFT", 0, -y)
      r:SetSize(w, h)
      if r.c then r.c:Sync() end
      y = y + h
    end
  end
  tab.scroll:SetContent(w, y + 8)
end

function Page:Pick(tab)
  K.CloseList()
  self.tab = tab
  for _, t in ipairs(self.tabs) do t.scroll:SetShown(t == tab); t.button:Draw() end
  self:Layout()
end

-- spec: name, intro (text, or a function that says it anew), switch = { get, set }, bar(page, bar) -> controls (they have Sync) after placing them,
-- preview = height, corner (a button's text and what it does, top right in place of the switch), tabs = { { name, rows } }, shown(page), hidden(page), changed(row, value)
function K.Page(spec)
  local panel = CreateFrame("Frame")
  panel:Hide() -- the Options panel shows it, so OnShow fills it on every open
  panel.name = spec.name
  local page = setmetatable({ panel = panel, tabs = {}, changed = spec.changed, introText = type(spec.intro) == "function" and spec.intro or nil }, Page)

  local title = Text(panel, 20, COL.white)
  title:SetPoint("TOPLEFT", 14, -10)
  title:SetText(spec.name)
  local intro = Text(panel, 12, COL.muted)
  intro:SetPoint("TOPLEFT", 14, -34)
  page.intro = intro
  intro:SetText(type(spec.intro) == "function" and "" or spec.intro)
  if spec.switch then
    page.switch = K.Check(panel, spec.switch.get, function(v) spec.switch.set(v); page:Sync() end)
    page.switch:SetPoint("TOPRIGHT", -18, -14)
    local on = Text(panel, 13, COL.gold)
    on:SetPoint("RIGHT", page.switch, "LEFT", -8, 0)
    on:SetText("On")
  end

  if spec.corner then
    local b = K.Button(panel, spec.corner[1], spec.corner[2])
    b:SetPoint("TOPRIGHT", -18, -14)
  end

  local bar, box
  if spec.bar then
  bar = CreateFrame("Frame", nil, panel)
  bar:SetHeight(40)
  bar:EnableMouse(true)
  Rect(bar, "BACKGROUND", COL.panel):SetAllPoints()
  Border(bar, COL.edge)
  page.bar = bar
  bar.back = K.Button(bar, "Back to settings", function() ComeBack() end)
  bar.back:SetPoint("TOP", bar, "BOTTOM", 0, -6)
  bar.controls = spec.bar(page, bar)

  box = CreateFrame("Frame", nil, panel)
  box:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 0, 1)
  box:SetPoint("TOPRIGHT", bar, "BOTTOMRIGHT", 0, 1)
  box:SetHeight(spec.preview)
  box:SetClipsChildren(true)
  Rect(box, "BACKGROUND", COL.bg):SetAllPoints()
  Border(box, COL.edge)
  page.box = box
  local say = CreateFrame("Frame", nil, box) -- (over the preview)
  say:SetAllPoints()
  say:SetFrameLevel(box:GetFrameLevel() + 90)
  page.say = Text(say, 12, COL.dim)
  page.say:SetPoint("TOPLEFT", 10, -8)
  else -- (nothing to test: the rows start right under the title)
    box = CreateFrame("Frame", nil, panel)
    box:SetPoint("TOPLEFT", 14, -52)
    box:SetPoint("TOPRIGHT", -14, -52)
    box:SetHeight(1)
  end

  local x = 0
  for i, t in ipairs(spec.tabs) do
    local tab = { rows = t[2], frames = {} }
    tab.button = CreateFrame("Button", nil, panel)
    tab.button.label = Text(tab.button, 13.5, COL.muted, "CENTER")
    tab.button.label:SetPoint("CENTER")
    tab.button.label:SetText(t[1])
    local w = tab.button.label:GetStringWidth() + 26
    tab.button:SetSize(w, 30)
    tab.button:SetPoint("TOPLEFT", box, "BOTTOMLEFT", x, -6)
    local one = #spec.tabs == 1
    if one then tab.button:EnableMouse(false); tab.button.label:SetPoint("CENTER", -11, 0) end
    x = x + w
    local under = Rect(tab.button, "ARTWORK", COL.gold)
    under:SetPoint("BOTTOMLEFT")
    under:SetPoint("BOTTOMRIGHT")
    under:SetHeight(2)
    function tab.button:Draw()
      under:SetShown(page.tab == tab and not one)
      Color(self.label, page.tab == tab and COL.gold or self.hot and COL.white or COL.muted)
    end
    tab.button:SetScript("OnEnter", function(self) self.hot = true; self:Draw() end)
    tab.button:SetScript("OnLeave", function(self) self.hot = false; self:Draw() end)
    tab.button:SetScript("OnClick", function() page:Pick(tab) end)
    tab.scroll = K.Scroll(panel)
    tab.scroll:SetPoint("TOPLEFT", box, "BOTTOMLEFT", 0, bar and -40 or -2)
    if not bar then tab.button:Hide() end
    tab.scroll:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -10, 8)
    page.tabs[i] = tab
  end
  local rule = Rect(panel, "BORDER", COL.edge)
  rule:SetPoint("TOPLEFT", box, "BOTTOMLEFT", 0, -36)
  rule:SetPoint("TOPRIGHT", box, "BOTTOMRIGHT", 0, -36)
  rule:SetHeight(1)
  if not bar then rule:Hide() end

  local function Fit()
    page.w = max(560, (panel:GetWidth() or 665) - 28)
    if bar then bar:SetWidth(page.w) end
  end
  panel:SetScript("OnShow", function()
    Fit()
    if bar and away.page ~= page then page:BarHome() end
    if page.tab then page:Sync() else page:Pick(page.tabs[1]); page:Sync() end
    if spec.shown then spec.shown(page) end
  end)
  panel:SetScript("OnSizeChanged", function() Fit(); page:Layout() end)
  -- (Escape, Close or another page while the panel is away: never leave it invisible)
  panel:SetScript("OnHide", function()
    K.CloseList()
    page:Pause()
    if away.page or away.alpha < 1 then ComeBack(true) end
    if spec.hidden then spec.hidden(page) end
  end)

  if spec.main then
    page.category = Settings.RegisterCanvasLayoutCategory(panel, spec.name)
    ns.settingsCategory = page.category
    Settings.RegisterAddOnCategory(page.category)
  else page.category = Settings.RegisterCanvasLayoutSubcategory(ns.settingsCategory, panel, spec.name) end
  pages[#pages + 1] = page
  return page
end
