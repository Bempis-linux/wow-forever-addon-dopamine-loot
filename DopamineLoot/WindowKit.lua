-- Dopamine Loot's own settings window: the parts (docs/mockups/settings-window-r8.html). Text, icons, small motion, hover
-- labels, and one control per kind of setting. Everything is our own plain frames: no game templates (their looks and
-- sounds don't fit), no shared game frames (nothing to taint), nothing protected (it works in combat).
-- A control shows its setting (WindowData.lua) through :Sync() and changes it through ns.Win.Set.
local _, ns = ...
local Win = ns.Win

local K = {}
Win.K = K

local MEDIA = "Interface\\AddOns\\DopamineLoot\\Media\\"
local WHITE = "Interface\\Buttons\\WHITE8X8"
local FONT = "Fonts\\FRIZQT__.TTF"
local floor, max, min = math.floor, math.max, math.min

local function Hex(s) return { tonumber(s:sub(1, 2), 16) / 255, tonumber(s:sub(3, 4), 16) / 255, tonumber(s:sub(5, 6), 16) / 255 } end
local COL = {
  text = Hex("e8e2d0"), soft = Hex("d6cfbd"), muted = Hex("a79e89"), dim = Hex("8b8372"), link = Hex("b5ab96"), gold = Hex("ffd36a"), white = { 1, 1, 1 },
  bg = Hex("0b0a0c"), page = Hex("100e12"), panel = Hex("19161c"), edge = Hex("433a2c"), well = Hex("050406"),
  line = Hex("b08a3a"), key = Hex("15110c"), keyHot = Hex("2b2010"), keyDown = Hex("46340f"), hover = Hex("221f26"), pick = Hex("3a2c10"),
  track = Hex("3a3541"), trackOn = Hex("b98d36"), knob = Hex("a79e89"), knobOn = Hex("fff6de"),
}
K.COL, K.WHITE, K.MEDIA = COL, WHITE, MEDIA

local function Clamp(v, a, b) return max(a, min(b, v)) end
local function Mix(a, b, t) return { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t } end
K.Clamp, K.Mix = Clamp, Mix
local function EaseOut(t) return 1 - (1 - t) ^ 3 end
K.EaseOut = EaseOut

function K.Snd(name) ns:PlayGatherFx("Win" .. name) end

---------------------------------------------------------------------------
-- Motion: one driver for every small move; it sleeps when nothing moves
---------------------------------------------------------------------------
local moves = {} -- key -> { t, dur, fn, done }
local now = {}
local driver = CreateFrame("Frame")
driver:Hide()
driver:SetScript("OnUpdate", function(self, dt)
  dt = min(dt, 0.05) -- (a hitch doesn't skip a move)
  local n = 0
  for key in pairs(moves) do n = n + 1; now[n] = key end -- (a copy: a move may start or stop others)
  for i = 1, n do
    local key = now[i]
    local m = moves[key]
    now[i] = nil
    if m then
      m.t = m.t + dt
      if m.t >= 0 then
        local u = min(1, m.t / m.dur)
        m.fn(EaseOut(u))
        if u >= 1 and moves[key] == m then moves[key] = nil; if m.done then m.done() end end
      end
    end
  end
  if not next(moves) then self:Hide() end
end)
-- fn(u) with u from 0 to 1, eased out; the same key replaces a move under way; wait: seconds before it starts
function K.Move(key, dur, fn, done, wait)
  moves[key] = { t = -(wait or 0), dur = dur, fn = fn, done = done }
  if not wait then fn(0) end
  driver:Show()
end
function K.Stop(key) moves[key] = nil end

---------------------------------------------------------------------------
-- Drawing
---------------------------------------------------------------------------
function K.Rect(parent, layer, c, a, sub)
  local t = parent:CreateTexture(nil, layer or "BACKGROUND", nil, sub or 0)
  t:SetTexture(WHITE)
  t:SetVertexColor(c[1], c[2], c[3], a or 1)
  return t
end
function K.Text(parent, size, c, align)
  local f = parent:CreateFontString(nil, "OVERLAY")
  f:SetFont(FONT, size, "")
  f:SetTextColor(c[1], c[2], c[3])
  f:SetJustifyH(align or "LEFT")
  f:SetJustifyV("TOP")
  f:SetWordWrap(false)
  return f
end
-- how wide the text is on one line (its width is left free)
function K.Wide(f) f:SetWidth(0); return f:GetStringWidth() end
function K.Color(f, c, a) f:SetTextColor(c[1], c[2], c[3], a or 1) end
function K.Tint(t, c, a) t:SetVertexColor(c[1], c[2], c[3], a or 1) end
function K.Art(parent, layer, name, size, c, a, sub)
  local t = parent:CreateTexture(nil, layer or "ARTWORK", nil, sub or 0)
  t:SetTexture(MEDIA .. name)
  t:SetSize(size, size)
  if c then K.Tint(t, c, a) end
  return t
end
-- A one-pixel frame line around f (out: that far outside its edge)
function K.Border(f, c, out, a, layer)
  out = out or 0
  local b = {}
  for i = 1, 4 do b[i] = K.Rect(f, layer or "BORDER", c, a, 2) end
  b[1]:SetPoint("TOPLEFT", -out, out); b[1]:SetPoint("TOPRIGHT", out, out); b[1]:SetHeight(1)
  b[2]:SetPoint("BOTTOMLEFT", -out, -out); b[2]:SetPoint("BOTTOMRIGHT", out, -out); b[2]:SetHeight(1)
  b[3]:SetPoint("TOPLEFT", -out, out); b[3]:SetPoint("BOTTOMLEFT", -out, -out); b[3]:SetWidth(1)
  b[4]:SetPoint("TOPRIGHT", out, out); b[4]:SetPoint("BOTTOMRIGHT", out, -out); b[4]:SetWidth(1)
  return b
end
-- A fade from c (alpha a0 at the bottom) to alpha a1 at the top
function K.Fade(t, c, a0, a1)
  t:SetTexture(WHITE)
  if not pcall(t.SetGradient, t, "VERTICAL", CreateColor(c[1], c[2], c[3], a0), CreateColor(c[1], c[2], c[3], a1)) then
    K.Tint(t, c, max(a0, a1) * 0.5)
  end
end
function K.GameIcon(parent, name, size)
  local t = parent:CreateTexture(nil, "ARTWORK")
  t:SetTexture("Interface\\Icons\\" .. name)
  t:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  t:SetSize(size, size)
  return t
end
-- Where the mouse is, in f's own units, from its top left (y down)
function K.Cursor(f)
  local s = f:GetEffectiveScale()
  local x, y = GetCursorPosition()
  return x / s - (f:GetLeft() or 0), (f:GetTop() or 0) - y / s
end
-- Follows the mouse until the left button is let go: fn(dx, dy) in f's units
local dragger = CreateFrame("Frame")
dragger:Hide()
function K.Drag(f, fn, done)
  local s = f:GetEffectiveScale()
  local x0, y0 = GetCursorPosition()
  K.dragging = true
  dragger:SetScript("OnUpdate", function(self)
    local x, y = GetCursorPosition()
    fn((x - x0) / s, (y0 - y) / s)
    if not IsMouseButtonDown("LeftButton") then
      self:Hide(); self:SetScript("OnUpdate", nil)
      K.dragging = false
      if done then done() end
    end
  end)
  dragger:Show()
end

---------------------------------------------------------------------------
-- Hover labels: a name, and a line under it where the name isn't enough
---------------------------------------------------------------------------
local hint
local hintGen, hintAt = 0, 0
local function Hint()
  if hint then return hint end
  hint = CreateFrame("Frame", nil, UIParent)
  hint:SetFrameStrata("TOOLTIP")
  hint:SetClampedToScreen(true)
  hint:EnableMouse(false)
  K.Rect(hint, "BACKGROUND", COL.bg):SetAllPoints()
  K.Border(hint, COL.edge)
  hint.name = K.Text(hint, 12.5, COL.text); hint.name:SetPoint("TOPLEFT", 9, -6)
  hint.line = K.Text(hint, 12, COL.link); hint.line:SetPoint("TOPLEFT", hint.name, "BOTTOMLEFT", 0, -2)
  hint.line:SetWordWrap(true)
  hint:Hide()
  return hint
end
function K.HideHint()
  hintGen = hintGen + 1
  if hint and hint:IsShown() then hintAt = GetTime(); hint:Hide() end
end
function K.ShowHint(f, name, line, side)
  local h = Hint()
  h.name:SetText(name or "")
  h.line:SetText(line or "")
  h.line:SetWidth(line and min(230, K.Wide(h.line) + 2) or 1)
  h.name:SetWidth(0)
  local w = max(h.name:GetStringWidth(), line and h.line:GetWidth() or 0)
  h:SetSize(w + 18, 12 + (name and h.name:GetStringHeight() or 0) + (line and h.line:GetStringHeight() + (name and 2 or 0) or 0))
  h.line:SetPoint("TOPLEFT", h.name, "BOTTOMLEFT", 0, name and -2 or 0)
  h:ClearAllPoints()
  if side == "left" then h:SetPoint("TOPRIGHT", f, "TOPLEFT", -8, 0)
  elseif side == "right" then h:SetPoint("TOPLEFT", f, "TOPRIGHT", 8, 0)
  elseif (f:GetBottom() or 100) * f:GetEffectiveScale() / UIParent:GetEffectiveScale() < 70 then h:SetPoint("BOTTOM", f, "TOP", 0, 6)
  else h:SetPoint("TOP", f, "BOTTOM", 0, -6) end
  h:Show()
end
-- text: "Name|line", or a function returning it
function K.Tip(f, text)
  f:HookScript("OnEnter", function(self)
    K.HideHint()
    local my, wait = hintGen, GetTime() - hintAt < 0.3 and 0 or 0.25 -- (moving from one to the next: at once)
    C_Timer.After(wait, function()
      if my ~= hintGen or K.dragging or not self:IsVisible() or not self:IsMouseOver() then return end
      local s = type(text) == "function" and text() or text
      local name, line = s:match("^(.-)|(.*)$")
      K.ShowHint(self, name or s, line)
    end)
  end)
  f:HookScript("OnLeave", K.HideHint)
  f:HookScript("OnMouseDown", K.HideHint)
  f:HookScript("OnHide", K.HideHint)
end

---------------------------------------------------------------------------
-- Buttons
---------------------------------------------------------------------------
-- The outlined gold button (tests, actions)
function K.Button(parent, text, onClick, size)
  local b = CreateFrame("Button", nil, parent)
  b.bg = K.Rect(b, "BACKGROUND", COL.key, 0.92); b.bg:SetAllPoints()
  K.Border(b, COL.line)
  b.label = K.Text(b, size or 13, COL.gold, "CENTER")
  b.label:SetPoint("CENTER", 0, 0)
  function b:SetLabel(t) self.label:SetText(t); self:SetWidth(self.label:GetStringWidth() + 24) end
  b:SetHeight(26)
  b:SetLabel(text)
  b:SetScript("OnEnter", function(self) K.Tint(self.bg, COL.keyHot, 0.96) end)
  b:SetScript("OnLeave", function(self) K.Tint(self.bg, COL.key, 0.92) end)
  b:SetScript("OnMouseDown", function(self) K.Tint(self.bg, COL.keyDown, 1) end)
  b:SetScript("OnMouseUp", function(self) K.Tint(self.bg, self:IsMouseOver() and COL.keyHot or COL.key, 0.94) end)
  b:SetScript("OnClick", onClick)
  return b
end
-- An icon on the title bar
function K.IconButton(parent, art, tip, onClick, c)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(28, 28)
  b.c = c or COL.link
  b.bg = K.Rect(b, "BACKGROUND", COL.hover, 0); b.bg:SetAllPoints()
  b.art = K.Art(b, "ARTWORK", art, 16, b.c); b.art:SetPoint("CENTER")
  function b:SetArt(name, col) self.art:SetTexture(MEDIA .. name); if col then self.c = col end; K.Tint(self.art, self:IsMouseOver() and COL.white or self.c) end
  b:SetScript("OnEnter", function(self) self.bg:SetAlpha(1); K.Tint(self.bg, COL.hover); K.Tint(self.art, COL.white) end)
  b:SetScript("OnLeave", function(self) self.bg:SetAlpha(0); K.Tint(self.art, self.c) end)
  b:SetScript("OnClick", onClick)
  K.Tip(b, tip)
  return b
end
-- Text you can click (gold; white under the mouse)
function K.Link(parent, text, onClick, c, size)
  local b = CreateFrame("Button", nil, parent)
  b.c = c or COL.gold
  b.label = K.Text(b, size or 13, b.c); b.label:SetPoint("LEFT")
  function b:SetLabel(t) self.label:SetText(t); self:SetSize(self.label:GetStringWidth() + 1, 24) end
  b:SetLabel(text)
  b:SetScript("OnEnter", function(self) K.Color(self.label, COL.white) end)
  b:SetScript("OnLeave", function(self) K.Color(self.label, self.c) end)
  b:SetScript("OnClick", onClick)
  return b
end

-- The switch: a flat pill whose knob slides. get() -> on; set(on) (nil: only shows, its row takes the click)
function K.Switch(parent, get, set)
  local b = CreateFrame(set and "Button" or "Frame", nil, parent)
  b:SetSize(34, 18)
  b.l = K.Art(b, "BACKGROUND", "WinDot", 18); b.l:SetPoint("LEFT")
  b.r = K.Art(b, "BACKGROUND", "WinDot", 18); b.r:SetPoint("RIGHT")
  b.m = K.Rect(b, "BACKGROUND", COL.track); b.m:SetPoint("TOPLEFT", 9, 0); b.m:SetPoint("BOTTOMRIGHT", -9, 0)
  b.l:SetWidth(9); b.l:SetTexCoord(0, 0.5, 0, 1)
  b.r:SetWidth(9); b.r:SetTexCoord(0.5, 1, 0, 1)
  b.knob = K.Art(b, "ARTWORK", "WinDot", 12)
  local function Draw(u) -- 0 off, 1 on
    local track, knob = Mix(COL.track, COL.trackOn, u), b.hot and COL.white or Mix(COL.knob, COL.knobOn, u)
    K.Tint(b.l, track); K.Tint(b.m, track); K.Tint(b.r, track); K.Tint(b.knob, knob)
    b.knob:SetPoint("LEFT", 3 + 16 * u, 0)
    b.u = u
  end
  function b:Sync()
    local on = get() and 1 or 0
    if self.on == on then return end
    local from = self.u
    self.on = on
    if from and self:IsVisible() then K.Move(self, 0.14, function(u) Draw(from + (on - from) * u) end)
    else K.Stop(self); Draw(on) end
  end
  if set then
    b:SetHitRectInsets(-9, -9, -9, -9)
    b:SetScript("OnClick", function() local on = not get(); set(on); K.Snd(on and "On" or "Off") end)
    b:SetScript("OnEnter", function(self) self.hot = true; Draw(self.u or 0) end)
    b:SetScript("OnLeave", function(self) self.hot = false; Draw(self.u or 0) end)
  end
  b:Sync()
  return b
end

-- One highlight that slides to what is picked. to: the frame it sits behind
function K.Ink(parent, c, line)
  local i = CreateFrame("Frame", nil, parent)
  i:SetFrameLevel(parent:GetFrameLevel())
  i.bg = K.Rect(i, "BORDER", c); i.bg:SetAllPoints()
  if line then
    i.glow = K.Art(i, "BORDER", "XPGlow", 10, COL.gold, 0.45, 1); i.glow:SetBlendMode("ADD")
    i.glow:SetPoint("BOTTOMLEFT", 0, -7); i.glow:SetPoint("BOTTOMRIGHT", 0, -7); i.glow:SetHeight(12)
    i.line = K.Rect(i, "ARTWORK", COL.gold); i.line:SetHeight(2); i.line:SetPoint("BOTTOMLEFT", 4, -3); i.line:SetPoint("BOTTOMRIGHT", -4, -3)
  end
  function i:To(x, y, w, h, still)
    if self.x == x and self.y == y and self.w == w and self.h == h and self:IsShown() then return end
    local ax, ay, aw, ah = self.px, self.py, self.pw, self.ph
    self.x, self.y, self.w, self.h = x, y, w, h
    local function Put(px, py, pw, ph)
      self.px, self.py, self.pw, self.ph = px, py, pw, ph
      self:SetSize(max(1, pw), max(1, ph)); self:SetPoint("TOPLEFT", px, -py)
    end
    if not ax or still or not self:IsVisible() then K.Stop(self); Put(x, y, w, h)
    else K.Move(self, 0.18, function(u) Put(ax + (x - ax) * u, ay + (y - ay) * u, aw + (w - aw) * u, ah + (h - ah) * u) end) end
    self:Show()
  end
  i:Hide()
  return i
end

---------------------------------------------------------------------------
-- Scrolling: the wheel, a slim bar, and a fade where more waits below
---------------------------------------------------------------------------
function K.Scroll(parent, fade)
  local s = CreateFrame("ScrollFrame", nil, parent)
  local child = CreateFrame("Frame", nil, s)
  child:SetSize(10, 10)
  s:SetScrollChild(child)
  s.child = child
  local over = CreateFrame("Frame", nil, s)
  over:SetAllPoints(); over:SetFrameLevel(s:GetFrameLevel() + 30); over:EnableMouse(false)
  s.fade = over:CreateTexture(nil, "OVERLAY")
  s.fade:SetPoint("BOTTOMLEFT"); s.fade:SetPoint("BOTTOMRIGHT"); s.fade:SetHeight(24)
  K.Fade(s.fade, fade or COL.page, 1, 0)
  local bar = CreateFrame("Button", nil, over)
  bar:SetWidth(8)
  bar.t = K.Rect(bar, "OVERLAY", Hex("5a4c30"), 0.9); bar.t:SetPoint("TOPRIGHT", -2, 0); bar.t:SetPoint("BOTTOMRIGHT", -2, 0); bar.t:SetWidth(3)
  s.bar, s.at, s.full = bar, 0, 0
  function s:SetFade(c) K.Fade(self.fade, c, 1, 0) end
  function s:Range() return max(0, self.full - self:GetHeight()) end
  function s:To(v)
    local range, h = self:Range(), self:GetHeight()
    v = Clamp(v, 0, range)
    self.at = v
    self:SetVerticalScroll(v)
    self.fade:SetShown(range > 1 and v < range - 6)
    self.bar:SetShown(range > 1)
    if range > 1 then
      local bh = max(24, h * h / self.full)
      self.bar:SetHeight(bh)
      self.bar:SetPoint("TOPRIGHT", 0, -(h - bh) * v / range)
    end
  end
  function s:SetContent(w, h) self.child:SetSize(max(1, w), max(1, h)); self.full = h; self:To(self.at) end
  s:EnableMouseWheel(true)
  s:SetScript("OnMouseWheel", function(self, d)
    K.CloseList(); K.HideHint()
    self:To(self.at - d * 48)
  end)
  bar:SetScript("OnMouseDown", function()
    local from = s.at
    K.CloseList()
    K.Drag(s, function(_, dy) s:To(from + dy * s:Range() / max(1, s:GetHeight() - bar:GetHeight())) end)
  end)
  bar:SetScript("OnEnter", function(self) self.t:SetWidth(5) end)
  bar:SetScript("OnLeave", function(self) self.t:SetWidth(3) end)
  return s
end

---------------------------------------------------------------------------
-- The list of every choice, with what each one does
---------------------------------------------------------------------------
local list
local function List()
  if list then return list end
  -- a click anywhere else closes it
  local catch = CreateFrame("Button", nil, UIParent)
  catch:SetFrameStrata("DIALOG"); catch:SetAllPoints(UIParent)
  catch:RegisterForClicks("AnyDown")
  catch:SetScript("OnClick", function() K.CloseList() end)
  list = CreateFrame("Frame", "DopamineLootWindowList", catch)
  list:SetFrameLevel(catch:GetFrameLevel() + 10)
  list:EnableMouse(true)
  K.Rect(list, "BACKGROUND", Hex("17141b")):SetAllPoints()
  K.Border(list, Hex("5a4c30"))
  list.catch, list.rows = catch, {}
  list.scroll = K.Scroll(list, Hex("17141b"))
  list.scroll:SetPoint("TOPLEFT", 4, -4); list.scroll:SetPoint("BOTTOMRIGHT", -4, 4)
  list:SetScript("OnHide", function() K.CloseList() end) -- (Escape)
  catch:Hide(); list:Hide()
  return list
end
local special = {} -- Escape closes the open list first, then the window: the game hides the frames named in UISpecialFrames
function K.Escape(name) special.name = name; if UISpecialFrames then table.insert(UISpecialFrames, name) end end
local function EscapeTo(from, to)
  for i, n in ipairs(UISpecialFrames or {}) do if n == from then UISpecialFrames[i] = to; return end end
end
function K.CloseList()
  if not (list and list.of) then return end
  EscapeTo("DopamineLootWindowList", list.owner)
  list.of = nil
  list:Hide(); list.catch:Hide()
end
local function ListRow(i)
  local r = list.rows[i]
  if r then return r end
  r = CreateFrame("Button", nil, list.scroll.child)
  r.bg = K.Rect(r, "BACKGROUND", COL.hover, 0); r.bg:SetAllPoints()
  r.name = K.Text(r, 13, COL.soft); r.name:SetPoint("TOPLEFT", 10, -5)
  r.line = K.Text(r, 11.5, COL.muted); r.line:SetPoint("TOPLEFT", 10, -21); r.line:SetWordWrap(true)
  r.def = K.Text(r, 11.5, COL.muted, "RIGHT"); r.def:SetPoint("TOPRIGHT", -10, -6); r.def:SetText("Default")
  function r:Draw()
    local on = self.on
    K.Tint(self.bg, on and COL.pick or Hex("2b2630")); self.bg:SetAlpha((on or self.hot) and 1 or 0)
    K.Color(self.name, on and COL.gold or self.tint or (self.hot and COL.white) or COL.soft)
  end
  r:SetScript("OnEnter", function(self) self.hot = true; self:Draw() end)
  r:SetScript("OnLeave", function(self) self.hot = false; self:Draw() end)
  r:SetScript("OnClick", function(self)
    local s = list.of
    list.pick(self.v)
    if s and s.stay then -- (sounds: the list stays open so you can listen through them)
      for _, o in ipairs(list.rows) do o.on = o.v == Win.Get(s); o:Draw() end
    else K.CloseList() end
  end)
  list.rows[i] = r
  return r
end
function K.OpenList(s, at, pick, owner)
  local l = List()
  if l.of == s then return K.CloseList() end
  K.CloseList(); K.HideHint(); K.Snd("Tick")
  l.of, l.pick, l.owner = s, pick, owner
  EscapeTo(owner, "DopamineLootWindowList")
  local k = at:GetEffectiveScale() / UIParent:GetEffectiveScale()
  local choices, now, def = Win.Choices(s), Win.Get(s), Win.Default(s)
  local lines = false
  for _, o in ipairs(choices) do lines = lines or o[3] ~= nil end
  local w = max(at:GetWidth(), lines and 330 or 190)
  local y, onY = 0, 0
  for i, o in ipairs(choices) do
    local r = ListRow(i)
    r.v, r.on, r.hot, r.tint = o[1], o[1] == now, false, s.tint and o[4] and Win.LIGHT[o[4]] or nil
    r.name:SetText(o[2]); r.line:SetText(o[3] or ""); r.line:SetWidth(w - 34)
    r.def:SetShown(o[1] == def and not s.test)
    local h = o[3] and 27 + r.line:GetStringHeight() or 26
    r:SetPoint("TOPLEFT", 0, -y); r:SetSize(w - 14, h); r:Draw(); r:Show()
    if r.on then onY = y end
    y = y + h
  end
  for i = #choices + 1, #l.rows do l.rows[i]:Hide() end
  local top, bottom = at:GetTop() * k, at:GetBottom() * k
  local below, above = bottom - 12, UIParent:GetHeight() - top - 12
  local up = y + 8 > below and above > below
  local h = min(y + 8, max(110, up and above or below), 420)
  l:SetScale(k)
  l:SetSize(w, h)
  l:ClearAllPoints()
  if up then l:SetPoint("BOTTOMRIGHT", at, "TOPRIGHT", 0, 4) else l:SetPoint("TOPRIGHT", at, "BOTTOMRIGHT", 0, -4) end
  l.catch:Show(); l:Show()
  l.scroll.at = 0
  l.scroll:SetContent(w - 14, y)
  l.scroll:To(onY - 40)
  K.Move(l, 0.11, function(u) l:SetAlpha(u) end)
end

---------------------------------------------------------------------------
-- One control per kind of setting. All: :Sync() shows the value now; the width is the row's to give
---------------------------------------------------------------------------
local function Pick(s) -- the setter behind a choice, with its small sound
  return function(v) Win.Set(s, v); if not s.stay then K.Snd("Tick") end end
end

-- up to three choices, side by side
local function Segments(parent, s)
  local f = CreateFrame("Frame", nil, parent)
  f:SetHeight(28)
  K.Rect(f, "BACKGROUND", COL.bg):SetAllPoints()
  f.ink = K.Ink(f, COL.pick)
  f.b = {}
  local set = Pick(s)
  for i, o in ipairs(Win.Choices(s)) do
    local b = CreateFrame("Button", nil, f)
    b.v, b.q = o[1], s.tint and o[4]
    b.label = K.Text(b, 12.5, COL.link, "CENTER"); b.label:SetPoint("LEFT", 2, 0); b.label:SetPoint("RIGHT", -2, 0)
    b.label:SetText(o[2])
    b.natural = b.label:GetStringWidth()
    b:SetScript("OnClick", function(self) set(self.v) end)
    b:SetScript("OnEnter", function(self) if not self.on then K.Color(self.label, COL.white) end end)
    b:SetScript("OnLeave", function() f:Sync() end)
    f.b[i] = b
  end
  local function Place()
    local w, sum = f:GetWidth() - 4, 0
    for _, b in ipairs(f.b) do sum = sum + b.natural end
    local spare, x = (w - sum) / #f.b, 2
    for _, b in ipairs(f.b) do
      b.w = b.natural + spare; b.x = x
      b:SetPoint("TOPLEFT", x, -2); b:SetSize(max(1, b.w), f:GetHeight() - 4)
      x = x + b.w
    end
  end
  function f:Sync(still)
    local v = Win.Get(s)
    for _, b in ipairs(self.b) do
      b.on = b.v == v
      K.Color(b.label, b.on and COL.gold or b.q and Win.LIGHT[b.q] or COL.link)
      if b.on and b.x then self.ink:To(b.x, 2, b.w, self:GetHeight() - 4, still) end
    end
  end
  f:SetScript("OnSizeChanged", function(self) Place(); self:Sync(true) end)
  return f
end

-- more: a stepper, and the value opens the list of all of them
local function Stepper(parent, s, owner)
  local f = CreateFrame("Frame", nil, parent)
  f:SetHeight(28)
  f.bg = K.Rect(f, "BACKGROUND", COL.bg); f.bg:SetAllPoints()
  local set = Pick(s)
  local function Step(d)
    K.CloseList()
    local l, at = Win.Choices(s), nil
    for i, o in ipairs(l) do if o[1] == Win.Get(s) then at = i end end
    set(l[at and (at - 1 + d) % #l + 1 or (d > 0 and 1 or #l)][1])
  end
  local function Arrow(art, d, side)
    local b = CreateFrame("Button", nil, f)
    b:SetPoint("TOP" .. side); b:SetPoint("BOTTOM" .. side); b:SetWidth(26)
    b.bg = K.Rect(b, "BORDER", COL.hover, 0); b.bg:SetAllPoints()
    b.art = K.Art(b, "ARTWORK", art, 11, COL.gold); b.art:SetPoint("CENTER")
    b:SetScript("OnEnter", function(self) self.bg:SetAlpha(1); K.Tint(self.bg, COL.hover); K.Tint(self.art, COL.white) end)
    b:SetScript("OnLeave", function(self) self.bg:SetAlpha(0); K.Tint(self.art, COL.gold) end)
    b:SetScript("OnClick", function() Step(d) end)
    return b
  end
  f.prev, f.next = Arrow("WinPrev", -1, "LEFT"), Arrow("WinNext", 1, "RIGHT")
  local v = CreateFrame("Button", nil, f)
  v:SetPoint("TOPLEFT", f.prev, "TOPRIGHT"); v:SetPoint("BOTTOMRIGHT", f.next, "BOTTOMLEFT")
  v.bg = K.Rect(v, "BORDER", COL.hover, 0); v.bg:SetAllPoints()
  v.label = K.Text(v, 13, COL.gold, "CENTER"); v.label:SetPoint("CENTER", -6, 0)
  v.arrow = K.Art(v, "ARTWORK", "WinDown", 9, COL.gold, 0.7); v.arrow:SetPoint("LEFT", v.label, "RIGHT", 6, -1)
  v:SetScript("OnEnter", function(self) self.bg:SetAlpha(1); K.Tint(self.bg, COL.hover); K.Color(self.label, COL.white) end)
  v:SetScript("OnLeave", function(self) self.bg:SetAlpha(0); K.Color(self.label, self.c or COL.gold) end)
  v:SetScript("OnClick", function() K.OpenList(s, f, set, owner) end)
  f.value = v
  function f:Fit()
    v.label:SetWidth(min(max(10, self:GetWidth() - 52 - 22), K.Wide(v.label) + 1))
  end
  function f:Sync()
    local text, o = Win.Text(s)
    v.label:SetText(text)
    v.c = s.tint and o and o[4] and Win.LIGHT[o[4]] or COL.gold
    K.Color(v.label, v:IsMouseOver() and COL.white or v.c)
    self:Fit()
  end
  f:SetScript("OnSizeChanged", f.Fit)
  return f
end

-- A number field: Enter or clicking away keeps it, Escape undoes
local function Field(parent, w, show, take)
  local e = CreateFrame("EditBox", nil, parent)
  e:SetSize(w, 26)
  e:SetAutoFocus(false)
  e:SetFont(FONT, 13, "")
  e:SetTextColor(COL.text[1], COL.text[2], COL.text[3])
  e:SetJustifyH("CENTER")
  e:SetMaxLetters(12)
  e.bg = K.Rect(e, "BACKGROUND", COL.bg); e.bg:SetAllPoints()
  e.ring = K.Border(e, COL.line)
  local function Ring(on) for _, t in ipairs(e.ring) do t:SetShown(on) end end
  Ring(false)
  e:SetScript("OnEditFocusGained", function(self) Ring(true); self:SetText(show(true)); self:HighlightText() end)
  e:SetScript("OnEditFocusLost", function(self)
    Ring(false); self:HighlightText(0, 0)
    if not self.undo then local n = tonumber((self:GetText():gsub(",", "."):match("%-?[%d%.]+"))); if n then take(n) end end
    self.undo = nil
    self:SetText(show())
  end)
  e:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
  e:SetScript("OnEscapePressed", function(self) self.undo = true; self:ClearFocus() end)
  e:SetScript("OnEnter", function(self) K.Tint(self.bg, COL.hover) end)
  e:SetScript("OnLeave", function(self) K.Tint(self.bg, COL.bg) end)
  function e:Sync() if not self:HasFocus() then self:SetText(show()); self:SetCursorPosition(0) end end
  return e
end
K.Field = Field

-- The bar of a slider: drag it, or click where you want it
function K.Bar(parent, s, h)
  local f = CreateFrame("Button", nil, parent)
  f:SetHeight(h or 26)
  K.Rect(f, "BACKGROUND", COL.well):SetAllPoints()
  f.fill = K.Rect(f, "BORDER", COL.white); f.fill:SetPoint("TOPLEFT"); f.fill:SetPoint("BOTTOMLEFT")
  if not pcall(f.fill.SetGradient, f.fill, "HORIZONTAL", CreateColor(0.23, 0.17, 0.06, 1), CreateColor(0.54, 0.42, 0.15, 1)) then K.Tint(f.fill, Hex("8a6a26")) end
  f.tick = K.Rect(f, "ARTWORK", COL.text, 0.4); f.tick:SetWidth(1); f.tick:SetPoint("TOP"); f.tick:SetPoint("BOTTOM")
  f.handle = K.Rect(f, "ARTWORK", Hex("fff3cf"), 1, 1); f.handle:SetWidth(3); f.handle:SetPoint("TOP"); f.handle:SetPoint("BOTTOM")
  local function Draw(u)
    f.u = u
    local w = f:GetWidth()
    f.fill:SetWidth(max(1, w * u))
    f.handle:SetPoint("LEFT", Clamp(w * u - 2, 0, w - 3), 0)
    f.tick:SetPoint("LEFT", Clamp(w * (Win.Default(s) - s.min) / (s.max - s.min), 0, w - 1), 0)
  end
  function f:Sync(still)
    local to = Clamp((Win.Get(s) - s.min) / (s.max - s.min), 0, 1)
    if still or not self.u or K.dragging or not self:IsVisible() then K.Stop(self.fill); return Draw(to) end
    if math.abs(to - self.u) < 0.0005 then return end
    local from = self.u
    K.Move(self.fill, 0.18, function(u) Draw(from + (to - from) * u) end) -- (the bar itself may be fading in)
  end
  f:SetScript("OnSizeChanged", function(self) self:Sync(true) end)
  f:SetScript("OnMouseDown", function(self, button)
    if button ~= "LeftButton" then return end
    local function Take()
      local x = K.Cursor(self)
      local v = s.min + Clamp(x / self:GetWidth(), 0, 1) * (s.max - s.min)
      v = Clamp(floor(v / s.step + 0.5) * s.step, s.min, s.max)
      v = floor(v * 100 + 0.5) / 100
      if v ~= Win.Get(s) then
        Win.Set(s, v)
        if GetTime() - (self.ticked or 0) > 0.05 then self.ticked = GetTime(); K.Snd("Tick") end
      end
    end
    K.Drag(self, Take, function() Win.Released(s) end)
    Take()
  end)
  f:SetScript("OnEnter", function(self) self.fill:SetAlpha(1) end)
  f:SetScript("OnLeave", function(self) self.fill:SetAlpha(0.88) end)
  f.fill:SetAlpha(0.88)
  return f
end
function Win.Released() end -- (WindowCompact.lua: a change let go of plays the effect)

local function Slider(parent, s)
  local f = CreateFrame("Frame", nil, parent)
  f:SetHeight(26)
  f.bar = K.Bar(f, s)
  f.num = Field(f, 84, function(bare)
    if bare then return (("%.2f"):format(Win.Get(s)):gsub("%.?0+$", "")) end
    return Win.Text(s)
  end, function(n) Win.Set(s, Clamp(floor(n / s.step + 0.5) * s.step, s.min, s.max)) end)
  f.num:SetPoint("RIGHT")
  f.bar:SetPoint("LEFT"); f.bar:SetPoint("RIGHT", f.num, "LEFT", -6, 0)
  K.Tip(f.num, "Type a number")
  function f:Sync() self.bar:Sync(); self.num:Sync() end
  return f
end

local function ItemField(parent, s)
  local f = CreateFrame("Frame", nil, parent)
  f:SetHeight(26)
  f.go = K.Button(f, s.bt, function() f.num:ClearFocus(); s.run() end)
  f.go:SetPoint("RIGHT")
  f.num = Field(f, 84, function() return tostring(s.get()) end, function(n) s.set(floor(Clamp(n, 1, 999999))) end)
  f.num:SetPoint("RIGHT", f.go, "LEFT", -6, 0)
  function f:Sync() self.num:Sync() end
  return f
end

-- owner: the window's name (Escape closes an open list before it)
function K.Control(parent, s, owner)
  local c
  if s.k == "t" then c = K.Switch(parent, function() return Win.Get(s) end)
  elseif s.k == "s" then c = Slider(parent, s)
  elseif s.k == "c" then
    if #Win.Choices(s) < 4 and not s.test and not s.extra and type(s.o) == "table" then c = Segments(parent, s) else c = Stepper(parent, s, owner) end
  elseif s.k == "i" then c = ItemField(parent, s)
  else
    c = K.Button(parent, s.bt, function() K.Snd("On"); s.run() end)
    c.Sync = function() end
    c.fixed = true
  end
  return c
end

---------------------------------------------------------------------------
-- A setting on a page: its name, what it does right now, its control; a changed one offers its default back
---------------------------------------------------------------------------
function K.Flash(f)
  if not f.flashT then f.flashT = K.Rect(f, "BORDER", COL.gold, 1, 1); f.flashT:SetAllPoints() end
  if K.dragging then f.flashT:SetAlpha(0); return end
  K.Move(f.flashT, 0.42, function(u) f.flashT:SetAlpha(0.16 * (1 - u)) end)
end

function K.Row(parent, s, owner)
  local toggle = s.k == "t"
  local r = CreateFrame("Button", nil, parent)
  r.s = s
  r.hot = K.Rect(r, "BACKGROUND", COL.white, 0.03); r.hot:SetAllPoints(); r.hot:Hide()
  r.name = K.Text(r, 13, COL.text); r.name:SetText(s.name)
  r.about = K.Text(r, 12, COL.muted); r.about:SetWordWrap(true)
  r.c = K.Control(r, s, owner)
  local back = CreateFrame("Button", nil, r)
  back:SetHeight(16)
  back.art = K.Art(back, "ARTWORK", "WinUndo", 11, COL.link); back.art:SetPoint("LEFT")
  back.label = K.Text(back, 11.5, COL.link); back.label:SetPoint("LEFT", 14, 0)
  back:SetScript("OnEnter", function() K.Tint(back.art, COL.gold); K.Color(back.label, COL.gold) end)
  back:SetScript("OnLeave", function() K.Tint(back.art, COL.link); K.Color(back.label, COL.link) end)
  back:SetScript("OnClick", function() Win.Set(s, Win.Default(s)); K.Snd("Tick") end)
  K.Tip(back, "Back to the default")
  r.back = back
  -- the row's own hover: only where a click does something
  r:SetScript("OnEnter", function(self) if not self.off then self.hot:Show() end end)
  r:SetScript("OnLeave", function(self) self.hot:Hide() end)
  if toggle then
    r:SetScript("OnClick", function(self)
      if self.off then return end
      Win.Set(s, not Win.Get(s)); K.Snd(Win.Get(s) and "On" or "Off")
    end)
  end

  function r:Sync(quiet)
    local v = s.key and Win.Get(s)
    if self.last ~= nil and self.last ~= v and not quiet and self:IsVisible() then K.Flash(self) end
    self.last = v
    self.c:Sync(quiet)
    local why = Win.Blocked(s)
    self.off = why ~= nil
    self.about:SetText(Win.About(s))
    self.name:SetAlpha(why and 0.38 or 1); self.c:SetAlpha(why and 0.38 or 1)
    if self.off ~= self.wasOff then -- (nothing on a row that does nothing takes a click)
      self.wasOff = self.off
      if self.off and not self.cover then
        self.cover = CreateFrame("Frame", nil, self); self.cover:SetAllPoints(self.c); self.cover:SetFrameLevel(self.c:GetFrameLevel() + 20); self.cover:EnableMouse(true)
      end
      if self.cover then self.cover:SetShown(self.off and not toggle) end
    end
    local changed = Win.IsChanged(s)
    self.back:SetShown(changed)
    if changed then self.back.label:SetText((Win.Text(s, Win.Default(s)))); self.back:SetWidth(16 + self.back.label:GetStringWidth()) end
  end
  -- lays itself out at this width; returns its height. narrow: the control goes under the text
  function r:Fit(w, narrow)
    local pad, right = 16, toggle and 34 or self.c.fixed and self.c:GetWidth() or 310
    narrow = narrow and not toggle and not self.c.fixed
    local tw = w - pad * 2 - (narrow and 0 or right + 20)
    self.about:SetWidth(tw)
    local ah = self.about:GetText() ~= "" and self.about:GetStringHeight() + 2 or 0
    local block = 15 + ah
    local h = narrow and 7 + block + 7 + 28 + 9 or max(50, block + 16)
    local top = narrow and 8 or (h - block) / 2
    self.name:SetPoint("TOPLEFT", pad, -top)
    self.about:SetPoint("TOPLEFT", pad, -(top + 17))
    self.back:SetPoint("TOPLEFT", pad + self.name:GetStringWidth() + 9, -(top - 1))
    self.back.label:SetWidth(min(K.Wide(self.back.label) + 1, max(1, tw - self.name:GetStringWidth() - 26)))
    self.c:ClearAllPoints()
    if narrow then self.c:SetPoint("BOTTOMLEFT", pad, 9); self.c:SetWidth(max(20, w - pad * 2))
    else self.c:SetPoint("RIGHT", -pad, 0); if not toggle and not self.c.fixed then self.c:SetWidth(right) end end
    self:SetSize(w, h)
    return h
  end
  return r
end
