-- Dopamine Loot's own settings window: the full window (docs/mockups/settings-window-r8.html). A wall of tiles, one per
-- feature with its switch; a tile grows into that feature's page: a scene with its tests, then a line per setting. You can
-- drag it by its title bar, size it from its edges, search it, and fold it into the small panel (WindowCompact.lua).
-- What is in it: WindowData.lua. The controls: WindowKit.lua. Unprotected frames only, so it opens in combat too.
local _, ns = ...
local Win = ns.Win
local K = Win.K
local COL = K.COL
local floor, max, min, ceil = math.floor, math.max, math.min, math.ceil

local NAME = "DopamineLootWindow"
local BAR, GAP = 40, 8

---------------------------------------------------------------------------
-- A window of ours: placed, dragged, sized and remembered (settings.win[form]: x, y from the screen's top left, w, h)
---------------------------------------------------------------------------
function Win.Saved(form)
  ns.settings.win = ns.settings.win or {}
  ns.settings.win[form] = ns.settings.win[form] or {}
  return ns.settings.win[form]
end

-- size: { w, h, minW, minH, maxW, maxH }; f:Fit(w, h) lays the inside out; f.Snap (optional) decides the height
function Win.Panel(name, form, size)
  local f = CreateFrame("Frame", name, UIParent)
  f:Hide()
  f:SetFrameStrata("HIGH")
  f:SetToplevel(true)
  f:EnableMouse(true)
  f.shade = f:CreateTexture(nil, "BACKGROUND", nil, -8) -- a soft shadow, so it lifts off the world
  f.shade:SetTexture(K.MEDIA .. "Glow"); f.shade:SetVertexColor(0, 0, 0, 0.7)
  f.shade:SetPoint("TOPLEFT", -60, 40); f.shade:SetPoint("BOTTOMRIGHT", 60, -70)
  K.Rect(f, "BACKGROUND", COL.bg, 1, -7):SetAllPoints()
  K.Border(f, { 0, 0, 0 }, 1)
  K.Border(f, COL.edge, 2)
  f.form, f.size = form, size

  function f:Place()
    local b, W, H = self.box, UIParent:GetWidth(), UIParent:GetHeight()
    b.w = K.Clamp(b.w, size[3], min(size[5], W)); b.h = K.Clamp(b.h, size[4], min(size[6], H))
    self:SetWidth(b.w)
    if self.Snap then b.h = self:Snap(b.w) end
    b.x = K.Clamp(b.x, 0, max(0, W - b.w)); b.y = K.Clamp(b.y, 0, max(0, H - b.h))
    self:ClearAllPoints()
    self:SetPoint("TOPLEFT", UIParent, "TOPLEFT", b.x, -b.y)
    self:SetSize(b.w, b.h)
    self:Fit(b.w, b.h)
  end
  function f:Load()
    local s, W, H = Win.Saved(form), UIParent:GetWidth(), UIParent:GetHeight()
    local w, h = s.w or size[1], s.h or size[2]
    self.box = { w = w, h = h, x = s.x or (self.Home and self:Home(W, H)) or (W - w) / 2 - 60, y = s.y or self.homeY or max(12, (H - h) / 2 - 24) }
  end
  function f:Save()
    local s, b = Win.Saved(form), self.box
    s.x, s.y, s.w, s.h = floor(b.x + 0.5), floor(b.y + 0.5), floor(b.w + 0.5), floor(b.h + 0.5)
  end
  -- drag the window by this frame
  function f:Mover(m)
    m:EnableMouse(true)
    m:SetScript("OnMouseDown", function(_, button)
      if button ~= "LeftButton" then return end
      K.CloseList(); self:Raise()
      local x, y = self.box.x, self.box.y
      K.Drag(UIParent, function(dx, dy)
        self.box.x, self.box.y = x + dx, y + dy
        local b, W, H = self.box, UIParent:GetWidth(), UIParent:GetHeight()
        b.x = K.Clamp(b.x, 0, max(0, W - b.w)); b.y = K.Clamp(b.y, 0, max(0, H - b.h))
        self:SetPoint("TOPLEFT", UIParent, "TOPLEFT", b.x, -b.y)
      end, function() if self.Drop then self:Drop() end; self:Save() end)
    end)
  end
  -- size it from an edge: a gold line shows where you can take hold
  function f:Grip(edge)
    local g = CreateFrame("Frame", nil, self)
    g:SetFrameLevel(self:GetFrameLevel() + 90)
    g:EnableMouse(true)
    local line
    if edge == "corner" then
      g:SetSize(22, 22); g:SetPoint("BOTTOMRIGHT", 3, -3)
      g.art = K.Art(g, "OVERLAY", "WinGrip", 11, { 0.43, 0.38, 0.28 }); g.art:SetPoint("BOTTOMRIGHT", -6, 6)
    else
      line = K.Rect(g, "OVERLAY", COL.gold, 0.8); line:Hide()
      if edge == "bottom" then
        g:SetHeight(9); g:SetPoint("BOTTOMLEFT", 10, -5); g:SetPoint("BOTTOMRIGHT", -22, -5)
        line:SetHeight(2); line:SetPoint("LEFT"); line:SetPoint("RIGHT")
      else
        local side = edge == "left" and "LEFT" or "RIGHT"
        local out = edge == "left" and -5 or 5
        g:SetWidth(9); g:SetPoint("TOP" .. side, out, -10); g:SetPoint("BOTTOM" .. side, out, 20)
        line:SetWidth(2); line:SetPoint("TOP"); line:SetPoint("BOTTOM")
      end
    end
    local function Light(on) if line then line:SetShown(on) else K.Tint(g.art, on and COL.gold or { 0.43, 0.38, 0.28 }) end end
    g:SetScript("OnEnter", function() Light(true) end)
    g:SetScript("OnLeave", function() if not g.held then Light(false) end end)
    g:SetScript("OnMouseDown", function(_, button)
      if button ~= "LeftButton" then return end
      K.CloseList()
      g.held = true
      local x, y, w, h = self.box.x, self.box.y, self.box.w, self.box.h
      K.Drag(UIParent, function(dx, dy)
        local b, W, H = self.box, UIParent:GetWidth(), UIParent:GetHeight()
        if edge == "left" then
          b.w = K.Clamp(w - dx, size[3], min(size[5], x + w)); b.x = x + w - b.w
        elseif edge ~= "bottom" then b.w = min(w + dx, W - x) end
        if edge == "bottom" or edge == "corner" then b.h = min(h + dy, H - y) end
        self:Place()
      end, function() g.held = false; if not g:IsMouseOver() then Light(false) end; self:Save() end)
    end)
    self.grips = self.grips or {}
    self.grips[edge] = g
    return g
  end
  return f
end

---------------------------------------------------------------------------
-- A scene, on a tile or at the top of a page: the feature's color and icon; the popups' page shows the real popup
---------------------------------------------------------------------------
local function Scene(parent, f)
  local s = CreateFrame("Frame", nil, parent)
  s:SetAllPoints()
  s:EnableMouse(false)
  if s.SetClipsChildren then s:SetClipsChildren(true) end
  K.Rect(s, "BACKGROUND", { 0.03, 0.03, 0.045 }, 1, -2):SetAllPoints()
  s.wash = s:CreateTexture(nil, "BACKGROUND", nil, -1); s.wash:SetAllPoints()
  K.Fade(s.wash, f.color, 0.3, 0.03)
  s.glow = K.Art(s, "BORDER", "XPGlow", 10, f.color, 0.75); s.glow:SetBlendMode("ADD")
  s.halo = K.Art(s, "BORDER", "Ring", 10, f.color, 0.35, 1); s.halo:SetBlendMode("ADD")
  s.rim = K.Rect(s, "ARTWORK", { 0, 0, 0 }, 1, -1)
  s.icon = K.GameIcon(s, f.icon, 40)
  s.rim:SetPoint("TOPLEFT", s.icon, -1, 1); s.rim:SetPoint("BOTTOMRIGHT", s.icon, 1, -1)
  -- pad, top: room kept free for the words at the bottom and top
  function s:Fit(w, h, pad, top)
    local room = max(20, h - (pad or 0) - (top or 0))
    local size = K.Clamp(room * 0.62, 22, 84)
    local y = (top or 0) + room / 2
    self.icon:SetSize(size, size); self.icon:SetPoint("CENTER", self, "TOP", 0, -y)
    self.glow:SetSize(max(w, h) * 1.15, max(room * 2.4, 120)); self.glow:SetPoint("CENTER", self.icon)
    self.halo:SetSize(size * 1.95, size * 1.95); self.halo:SetPoint("CENTER", self.icon)
  end
  -- off: the color drains away; on: it comes back. hot: the mouse is over its tile
  function s:Light(still)
    local on, hot = Win.IsOn(f) and 1 or 0, self.hot and 1 or 0
    if self.on == on and self.wasHot == hot then return end
    local a, b = self.lit or on, self.warm or hot
    self.on, self.wasHot = on, hot
    self.icon:SetDesaturated(on == 0)
    local function Draw(u)
      local lit, warm = a + (on - a) * u, b + (hot - b) * u
      self.lit, self.warm = lit, warm
      self.glow:SetAlpha(lit * (0.62 + 0.38 * warm)); self.halo:SetAlpha(lit * (0.25 + 0.45 * warm)); self.wash:SetAlpha(lit)
      local g = 0.45 + 0.55 * lit
      self.icon:SetVertexColor(g, g, g)
    end
    if still or not self:IsVisible() then K.Stop(self); Draw(1) else K.Move(self, on == 1 and 0.2 or 0.4, Draw) end
  end
  s:Light(true)
  return s
end

-- The real popup, live (as on the old Popups page): style, size, the 3D item and the rarity picked for the tests
local PREVIEW_ITEM = 12784 -- Arcanite Reaper
local function LivePopup(scene)
  local box = CreateFrame("Frame", nil, scene)
  box:SetAllPoints()
  local view = CreateFrame("Frame", nil, box)
  ns.CreateView(view)
  view:SetPoint("CENTER")
  local data
  local function Scale()
    if not view.item then return end
    local room = max(30, box:GetHeight() - (box.pad or 0) - (box.top or 0))
    view:SetScale(max(0.2, min(ns.PopupScale(), (box:GetWidth() - 12) / view:GetWidth(), room / view:GetHeight())))
    view:ClearAllPoints()
    view:SetPoint("CENTER", box, "TOP", 0, -((box.top or 0) + room / 2) / view:GetScale())
  end
  function box:Redraw(what)
    if not self:IsVisible() then return end
    if not data then
      if self.asked then return end
      self.asked = true
      ns.ItemData(PREVIEW_ITEM, 1, "loot", function(d) data = d; box:Redraw() end)
      return
    end
    if what == "frame" then if view.mode == "model" then view:Frame() end return end
    if what ~= "size" then
      local shown = {}
      for k, v in pairs(data) do shown[k] = v end
      shown.quality, shown.test = Win.TestRarity(), true
      view:SetItem(shown)
      self:Cover()
    end
    Scale()
  end
  -- the feature's icon stands in until the item has loaded, and while popups are off
  function box:Cover()
    local plain = not view.item or not self:IsShown()
    scene.icon:SetShown(plain); scene.rim:SetShown(plain); scene.halo:SetShown(plain)
  end
  function box:Fit(pad, top) self.pad, self.top = pad, top; Scale() end
  box:SetScript("OnShow", function(self) self.asked = data ~= nil; self:Redraw() end)
  box:SetScript("OnUpdate", function(_, dt) view:Tick(min(dt, 0.1)) end)
  return box
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
local W -- the frame, made when it is first opened

-- the tiles' columns and spans at a width: the first ones are wider, so every row is full
local function Columns(w)
  if w >= 980 then return 5, 0 elseif w >= 700 then return 4, 2 elseif w >= 520 then return 3, 1 end
  return 2, 0
end

local function Tile(parent, f)
  local t = CreateFrame("Button", nil, parent)
  t.f = f
  t.scene = Scene(t, f)
  t.over = CreateFrame("Frame", nil, t); t.over:SetAllPoints(); t.over:SetFrameLevel(t.scene:GetFrameLevel() + 3)
  local fade = t.over:CreateTexture(nil, "BACKGROUND"); fade:SetPoint("BOTTOMLEFT"); fade:SetPoint("BOTTOMRIGHT"); fade:SetHeight(64)
  K.Fade(fade, { 0, 0, 0 }, 0.9, 0)
  t.sum = K.Text(t.over, 12, COL.link)
  t.name = K.Text(t.over, 14, COL.text); t.name:SetText(f.name)
  t.ring = K.Border(t.over, f.color, 0, 1, "OVERLAY")
  if f.key then
    t.switch = K.Switch(t.over, function() return Win.IsOn(f) end, function(on) Win.SetOn(f, on) end)
    t.switch:SetPoint("BOTTOMRIGHT", -11, 12)
    K.Tip(t.switch, function() return Win.IsOn(f) and "Turn off" or "Turn on" end)
  end
  local function Hot(on)
    t.scene.hot = on; t.scene:Light()
    for _, r in ipairs(t.ring) do r:SetShown(on) end
  end
  Hot(false)
  t:SetScript("OnEnter", function() Hot(true) end)
  t:SetScript("OnLeave", function(self) if not self:IsMouseOver() then Hot(false) end end)
  if t.switch then
    t.switch:HookScript("OnLeave", function() if not t:IsMouseOver() then Hot(false) end end)
  end
  t:SetScript("OnHide", function() Hot(false) end)
  t:SetScript("OnClick", function() W:Open(f.k) end)
  function t:Sync()
    local on = Win.IsOn(f)
    self.sum:SetText(f.sum())
    K.Color(self.name, on and COL.text or COL.dim); K.Color(self.sum, on and COL.link or COL.dim)
    if self.switch then self.switch:Sync() end
    self.scene:Light()
  end
  function t:Fit(w, h)
    self:SetSize(w, h)
    local tiny = h < 100
    self.sum:SetShown(not tiny)
    self.sum:SetWidth(max(1, w - 22 - (self.switch and 42 or 0)))
    self.sum:SetPoint("BOTTOMLEFT", 11, 10)
    self.name:SetPoint("BOTTOMLEFT", 11, tiny and 13 or 26)
    self.scene:Fit(w, h, tiny and 34 or 48, 5)
  end
  return t
end

---------------------------------------------------------------- a page's lines
local function Heading(parent, s, mine) -- mine: the switches under it ("3 of 6 on", Turn all on)
  local h = CreateFrame("Frame", nil, parent)
  h:SetHeight(26)
  h.name = K.Text(h, 13, COL.gold); h.name:SetPoint("BOTTOMLEFT", 2, 7); h.name:SetText(s.name)
  if mine then
    h.count = K.Text(h, 12, COL.muted); h.count:SetPoint("BOTTOMLEFT", h.name, "BOTTOMRIGHT", 10, 0)
    h.all = K.Link(h, "", function()
      local on = false
      for _, q in ipairs(mine) do on = on or not Win.Get(q) end
      for _, q in ipairs(mine) do Win.Set(q, on) end
      K.Snd(on and "On" or "Off")
    end, COL.link, 12)
    h.all:SetPoint("BOTTOMRIGHT", -10, 1)
  end
  function h:Sync()
    if not mine then return end
    local n = 0
    for _, q in ipairs(mine) do if Win.Get(q) then n = n + 1 end end
    self.count:SetText(n .. " of " .. #mine .. " on")
    self.all:SetLabel(n < #mine and "Turn all on" or "Turn all off")
  end
  function h:Fit(w) self:SetWidth(w); return 26 end
  return h
end

-- everything a rarity does, on one line
local function RarityLine(parent, q)
  local r = CreateFrame("Frame", nil, parent)
  local arr, snd, chime = Win.Setting("arr" .. q), Win.Setting("snd" .. q), Win.Setting("ch" .. q)
  r.name = K.Text(r, 13, Win.LIGHT[q]); r.name:SetText(Win.RARITY[q])
  r.about = K.Text(r, 12, COL.muted); r.about:SetWordWrap(true)
  r.arr, r.snd = K.Control(r, arr, NAME), K.Control(r, snd, NAME)
  local labels = {}
  for i, n in ipairs({ "Arrival", "Sound", "Extra chime" }) do labels[i] = K.Text(r, 12, COL.muted); labels[i]:SetText(n) end
  if chime then
    r.chime = K.Switch(r, function() return Win.Get(chime) end, function(on) Win.Set(chime, on) end)
    K.Tip(r.chime, "Extra chime|" .. chime.tip)
  end
  r.play = CreateFrame("Button", nil, r)
  r.play:SetSize(32, 28)
  r.play.bg = K.Rect(r.play, "BACKGROUND", COL.key); r.play.bg:SetAllPoints(); K.Border(r.play, COL.line)
  local art = K.Art(r.play, "ARTWORK", "WinPlay", 13, COL.gold); art:SetPoint("CENTER", 1, 0)
  r.play:SetScript("OnEnter", function(self) K.Tint(self.bg, COL.keyHot) end)
  r.play:SetScript("OnLeave", function(self) K.Tint(self.bg, COL.key) end)
  r.play:SetScript("OnClick", function() ns.RunAction("arrivaltest", tostring(q)) end)
  K.Tip(r.play, (q % 2 == 1 and "Show a " or "Show an ") .. Win.RARITY[q] .. " popup")
  function r:Sync(quiet)
    local sig = tostring(Win.Get(arr)) .. tostring(Win.Get(snd)) .. tostring(chime and Win.Get(chime))
    if self.sig and self.sig ~= sig and not quiet and self:IsVisible() then K.Flash(self) end
    self.sig = sig
    self.arr:Sync(); self.snd:Sync()
    if self.chime then self.chime:Sync() end
    self.about:SetText(Win.About(arr))
  end
  function r:Fit(w, narrow)
    local h
    self.arr:ClearAllPoints(); self.snd:ClearAllPoints(); self.play:ClearAllPoints()
    if self.chime then self.chime:ClearAllPoints() end
    for i, l in ipairs(labels) do l:SetShown(narrow and (i < 3 or chime ~= nil)) end
    if narrow then
      local y = 8
      self.name:SetPoint("TOPLEFT", 14, -(y + 6)); self.play:SetPoint("TOPRIGHT", -12, -y)
      self.about:SetPoint("TOPLEFT", 14, -(y + 26)); self.about:SetWidth(w - 28 - 40)
      y = y + 32 + self.about:GetStringHeight()
      labels[1]:SetPoint("TOPLEFT", 14, -(y + 8)); self.arr:SetPoint("TOPLEFT", 96, -y); self.arr:SetWidth(w - 108)
      y = y + 34
      labels[2]:SetPoint("TOPLEFT", 14, -(y + 8)); self.snd:SetPoint("TOPLEFT", 96, -y); self.snd:SetWidth(w - 108)
      y = y + 34
      if chime then
        labels[3]:SetPoint("TOPLEFT", 14, -(y + 4)); self.chime:SetPoint("TOPRIGHT", -12, -y)
        y = y + 24
      end
      h = y + 8
    else
      local col = (w - 14 - 12 - 96 - 78 - 34 - 48) / 2
      self.name:SetPoint("TOPLEFT", 14, -14)
      self.arr:SetPoint("TOPLEFT", 14 + 96 + 12, -7); self.arr:SetWidth(col)
      self.snd:SetPoint("TOPLEFT", 14 + 96 + 24 + col, -7); self.snd:SetWidth(col)
      if chime then self.chime:SetPoint("CENTER", self, "TOPRIGHT", -12 - 34 - 12 - 39, -21) end
      self.play:SetPoint("TOPRIGHT", -12, -7)
      self.about:SetPoint("TOPLEFT", 14 + 108, -38); self.about:SetWidth(w - 14 - 108 - 12)
      h = 38 + self.about:GetStringHeight() + 8
    end
    self:SetSize(w, h)
    return h
  end
  return r
end
local function RarityHead(parent)
  local h = CreateFrame("Frame", nil, parent)
  local t = {}
  for i, n in ipairs({ "Arrival", "Sound", "Extra chime" }) do t[i] = K.Text(h, 12, COL.muted, i == 3 and "CENTER" or "LEFT"); t[i]:SetText(n) end
  function h:Sync() end
  function h:Fit(w, narrow)
    if narrow then self:Hide(); return 0 end
    self:Show()
    local col = (w - 14 - 12 - 96 - 78 - 34 - 48) / 2
    t[1]:SetPoint("TOPLEFT", 14 + 108, -8); t[2]:SetPoint("TOPLEFT", 14 + 96 + 24 + col, -8)
    t[3]:SetPoint("TOP", self, "TOPRIGHT", -12 - 34 - 12 - 39, -8)
    self:SetSize(w, 26)
    return 26
  end
  return h
end

-- A page's list of lines, in panels. kind "grid": two across where there's room; "rarity": the table
local function Cards(parent, list, kind)
  local c = CreateFrame("Frame", nil, parent)
  c.parts, c.lines = {}, {}
  local panel
  local function Panel(two)
    local p = CreateFrame("Frame", nil, c)
    p.bg = K.Rect(p, "BACKGROUND", COL.panel); p.bg:SetAllPoints()
    p.lines, p.two = {}, two
    c.parts[#c.parts + 1] = p
    return p
  end
  local function Add(line) panel.lines[#panel.lines + 1] = line; c.lines[#c.lines + 1] = line end
  if kind == "rarity" then
    panel = Panel()
    Add(RarityHead(panel))
    for q = 2, 5 do Add(RarityLine(panel, q)) end
  else
    for i, s in ipairs(list) do
      if s.k == "h" then
        local mine
        if kind == "grid" then
          mine = {}
          for j = i + 1, #list do if list[j].k == "h" then break end; mine[#mine + 1] = list[j] end
        end
        local h = Heading(c, s, mine)
        c.parts[#c.parts + 1] = h; c.lines[#c.lines + 1] = h
        panel = nil
      else
        panel = panel or Panel(kind == "grid")
        Add(K.Row(panel, s, NAME))
      end
    end
  end
  function c:Sync(quiet) for _, l in ipairs(self.lines) do l:Sync(quiet) end end
  function c:SetTint(color) for _, p in ipairs(self.parts) do if p.bg then K.Tint(p.bg, K.Mix({ 0.094, 0.082, 0.106 }, color, 0.09)) end end end
  function c:Fit(w, narrow)
    local y = 0
    for i, p in ipairs(self.parts) do
      if not p.lines then -- a heading
        if i > 1 then y = y + 12 end
        p:SetPoint("TOPLEFT", 0, -y); y = y + p:Fit(w)
      else
        local cols = p.two and w >= 644 and 2 or 1
        local cw, py, rowH = cols == 2 and (w - 12) / 2 or w, 3, 0
        for n, l in ipairs(p.lines) do
          local col = (n - 1) % cols
          l:SetPoint("TOPLEFT", col * (cw + 12), -py)
          rowH = max(rowH, l:Fit(cw, narrow))
          if col == cols - 1 or n == #p.lines then py = py + rowH; rowH = 0 end
        end
        p:SetPoint("TOPLEFT", 0, -y); p:SetSize(w, py + 3)
        y = y + py + 3
      end
    end
    self:SetSize(w, max(1, y))
    return y
  end
  -- the lines come in one after another
  function c:EaseIn(wait)
    for i, l in ipairs(self.lines) do
      if i <= 12 then l:SetAlpha(0); K.Move(l, 0.17, function(u) l:SetAlpha(u) end, nil, wait + (i - 1) * 0.016) else l:SetAlpha(1) end
    end
  end
  return c
end

-- "Loot rain is off, so none of this shows in the game."  [Turn on]
local function Strip(parent, button, onClick)
  local s = CreateFrame("Frame", nil, parent)
  s:SetHeight(38)
  K.Rect(s, "BACKGROUND", { 0.165, 0.133, 0.094 }):SetAllPoints()
  s.go = K.Button(s, button, onClick); s.go:SetHeight(24); s.go:SetPoint("RIGHT", -8, 0)
  s.text = K.Text(s, 13, { 0.91, 0.85, 0.69 }); s.text:SetPoint("LEFT", 14, 0); s.text:SetPoint("RIGHT", s.go, "LEFT", -10, 0)
  return s
end

---------------------------------------------------------------- the top of a page: the scene, what to test with, the tests
local function Tests(parent, f)
  local t = CreateFrame("Frame", nil, parent)
  t.buttons, t.with = {}, {}
  if f.rarity or f.with then
    t.label = K.Text(t, 12, COL.link); t.label:SetText("Test with")
    if f.rarity then
      t.rarity = {}
      for q = 2, 5 do
        local b = CreateFrame("Button", nil, t)
        b:SetSize(22, 22); b.q = q
        local r, g, bl = ns.QualityColor(q)
        b.ring = K.Rect(b, "BACKGROUND", COL.white); b.ring:SetPoint("TOPLEFT", -2, 2); b.ring:SetPoint("BOTTOMRIGHT", 2, -2)
        b.gap = K.Rect(b, "BORDER", { r, g, bl }); b.gap:SetAllPoints()
        b:SetScript("OnClick", function() Win.SetTestRarity(q); K.Snd("Tick"); Win.Changed(nil) end)
        K.Tip(b, "Test with " .. Win.RARITY[q])
        t.rarity[#t.rarity + 1] = b
      end
      t.rname = K.Text(t, 12, COL.text)
    end
    for i, s in ipairs(f.with or {}) do t.with[i] = K.Control(t, s, NAME) end
  end
  for i, x in ipairs(f.tests) do t.buttons[i] = K.Button(t, x[1], function() x[2]() end) end
  function t:Sync()
    if self.rarity then
      local now = Win.TestRarity()
      for _, b in ipairs(self.rarity) do b.ring:SetShown(b.q == now); b:SetAlpha(b.q == now and 1 or 0.8) end
      self.rname:SetText(Win.RARITY[now]); K.Color(self.rname, Win.LIGHT[now])
    end
    for _, c in ipairs(self.with) do c:Sync() end
  end
  -- lines of things, from the bottom up, to the right (or from the left in a small window); returns its height
  function t:Fit(w, left)
    local rows = {}
    local function Lines(items, gap)
      local row, x = {}, 0
      for _, it in ipairs(items) do
        local iw = it.w or it.f:GetWidth()
        if x > 0 and x + iw > w then rows[#rows + 1] = row; row, x = {}, 0 end
        row[#row + 1] = { f = it.f, x = x, w = iw }; row.w = x + iw
        x = x + iw + (it.gap or gap)
      end
      if #row > 0 then rows[#rows + 1] = row end
    end
    local first = {}
    if self.label then
      local tight = #self.with > 1
      local label = w > 400
      self.label:SetShown(label)
      if label then first[#first + 1] = { f = self.label, w = K.Wide(self.label), gap = 10 } end
      if self.rarity then
        for _, b in ipairs(self.rarity) do first[#first + 1] = { f = b, w = 22, gap = 7 } end
        self.rname:SetShown(not tight)
        if not tight then first[#first + 1] = { f = self.rname, w = K.Wide(self.rname) } end
      end
      for _, c in ipairs(self.with) do
        local cw = min(tight and 128 or 172, w)
        c:SetWidth(cw); first[#first + 1] = { f = c, w = cw, gap = 6 }
      end
      Lines(first, 6)
    end
    local list = {}
    for _, b in ipairs(self.buttons) do list[#list + 1] = { f = b } end
    Lines(list, 6)
    local y = 0
    for _, row in ipairs(rows) do
      local dx = left and 0 or w - row.w
      for _, it in ipairs(row) do
        it.f:ClearAllPoints()
        it.f:SetPoint("LEFT", self, "TOPLEFT", dx + it.x, -(y + 14))
      end
      y = y + 34
    end
    self:SetSize(w, max(1, y - 6))
    return max(0, y - 6)
  end
  return t
end

local function Hero(parent, f)
  local h = CreateFrame("Frame", nil, parent)
  h.scene = Scene(h, f)
  local over = CreateFrame("Frame", nil, h); over:SetAllPoints(); over:SetFrameLevel(h.scene:GetFrameLevel() + 20)
  over:EnableMouse(false)
  local fade = over:CreateTexture(nil, "BACKGROUND"); fade:SetPoint("BOTTOMLEFT"); fade:SetPoint("BOTTOMRIGHT"); fade:SetHeight(70)
  h.fade = fade
  h.title = K.Text(over, 24, COL.text); h.title:SetText(f.name)
  h.title:SetShadowColor(0, 0, 0, 0.9); h.title:SetShadowOffset(1, -1)
  h.tests = Tests(over, f)
  function h:Sync()
    self.scene:Light()
    self.tests:Sync()
    if self.live then self.live:SetShown(Win.IsOn(f)); self.live:Cover() end
  end
  function h:Layout(w, height, small)
    self:SetHeight(height)
    self.title:SetFont("Fonts\\FRIZQT__.TTF", small and 19 or 24, "")
    self.title:ClearAllPoints(); self.tests:ClearAllPoints()
    local th = self.tests:Fit(small and w - 28 or max(200, w * 0.7 - 16), small)
    if small then self.title:SetPoint("TOPLEFT", 14, -9); self.tests:SetPoint("BOTTOMLEFT", 14, 8)
    else self.title:SetPoint("BOTTOMLEFT", 20, 9); self.tests:SetPoint("BOTTOMRIGHT", -16, 8) end
    local pad, top = (th > 0 and th or 30) + 14, small and 30 or 8
    self.scene:Fit(w, height, pad, top)
    if self.live then self.live:Fit(pad, top) end
  end
  return h
end

---------------------------------------------------------------- building it
local function Build()
  W = Win.Panel(NAME, "full", { 800, 590, 360, 360, 1180, 690 })
  K.Escape(NAME)
  Win.frame = W

  local bar = CreateFrame("Frame", nil, W)
  bar:SetPoint("TOPLEFT"); bar:SetPoint("TOPRIGHT"); bar:SetHeight(BAR)
  W:Mover(bar)
  local title = K.Text(bar, 15, COL.text); title:SetPoint("LEFT", 16, 0); title:SetText(ns.TITLE)
  local count = K.Text(bar, 13, COL.dim); count:SetPoint("LEFT", title, "RIGHT", 14, 0)
  local close = K.IconButton(bar, "WinClose", "Close", function() W:Hide() end); close:SetPoint("RIGHT", -8, 0)
  local fold = K.IconButton(bar, "WinCompact", "Compact|A small panel for testing on your own screen", function() Win.Swap("compact") end, COL.gold)
  fold:SetPoint("RIGHT", close, "LEFT", -4, 0)
  local move = K.IconButton(bar, "WinMove", "Move frames|Drag popups, bars and windows where you want them", function() K.Snd("On"); Win.MoveFrames() end)
  move:SetPoint("RIGHT", fold, "LEFT", -4, 0)
  local find = CreateFrame("EditBox", nil, bar)
  find:SetSize(150, 26); find:SetPoint("RIGHT", move, "LEFT", -8, 0)
  find:SetAutoFocus(false); find:SetFont("Fonts\\FRIZQT__.TTF", 13, ""); find:SetTextInsets(9, 9, 0, 0); find:SetMaxLetters(40)
  find:SetTextColor(COL.text[1], COL.text[2], COL.text[3])
  K.Rect(find, "BACKGROUND", COL.well):SetAllPoints()
  local ring = K.Border(find, COL.line)
  local function Ring(on) for _, t in ipairs(ring) do t:SetShown(on) end end
  Ring(false)
  find.ghost = K.Text(find, 13, COL.dim); find.ghost:SetPoint("LEFT", 9, 0); find.ghost:SetText("Find a setting")
  find:SetScript("OnEditFocusGained", function() Ring(true) end)
  find:SetScript("OnEditFocusLost", function() Ring(false) end)
  find:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
  find:SetScript("OnEscapePressed", function(self) if self:GetText() ~= "" then self:SetText("") else self:ClearFocus() end end)
  find:SetScript("OnTextChanged", function(self) self.ghost:SetShown(self:GetText() == ""); W:Search(self:GetText()) end)

  ---------------------------------------------------------------- the wall
  local wall = K.Scroll(W, COL.bg)
  wall:SetPoint("TOPLEFT", 10, -(BAR + 2)); wall:SetPoint("BOTTOMRIGHT", -10, 0)
  local tiles = {}
  for i, f in ipairs(Win.FEATURES) do tiles[i] = Tile(wall.child, f) end

  ---------------------------------------------------------------- an opened feature
  local op = CreateFrame("Frame", nil, W)
  op:SetFrameLevel(W:GetFrameLevel() + 40)
  op:EnableMouse(true)
  if op.SetClipsChildren then op:SetClipsChildren(true) end
  op:Hide()
  local inside = CreateFrame("Frame", nil, op) -- laid out at full size at once; the growing box uncovers it
  inside:SetPoint("TOPLEFT")
  op.bg = K.Rect(op, "BACKGROUND", COL.page); op.bg:SetAllPoints()
  op.line = K.Rect(op, "OVERLAY", COL.gold); op.line:SetPoint("TOPLEFT"); op.line:SetPoint("TOPRIGHT"); op.line:SetHeight(1)
  local jump = CreateFrame("Frame", nil, inside)
  jump:SetPoint("TOPLEFT"); jump:SetPoint("TOPRIGHT"); jump:SetHeight(38)
  local back = K.Link(jump, "All features", function() W:Shut() end); back:SetPoint("LEFT", 26, 0)
  back:SetHitRectInsets(-20, -4, 0, 0)
  local chev = K.Art(jump, "ARTWORK", "WinPrev", 11, COL.gold); chev:SetPoint("LEFT", 12, 0)
  local icons, ink = {}, nil
  local state = K.Text(jump, 12, COL.link)
  local cur -- the open feature
  local power = K.Switch(jump, function() return cur ~= nil and Win.IsOn(cur) end, function(on) if cur then Win.SetOn(cur, on) end end)
  power:SetPoint("RIGHT", -12, 0); state:SetPoint("RIGHT", power, "LEFT", -8, 0)
  local row = CreateFrame("Frame", nil, jump); row:SetHeight(30); row:SetPoint("CENTER", 0, 0)
  ink = K.Ink(row, { 0.2, 0.18, 0.22 }, true)
  for i, f in ipairs(Win.FEATURES) do
    local b = CreateFrame("Button", nil, row)
    b:SetFrameLevel(row:GetFrameLevel() + 3)
    b.f = f
    b.art = K.GameIcon(b, f.icon, 24); b.art:SetPoint("CENTER")
    b:SetScript("OnEnter", function(self) self:SetAlpha(1) end)
    b:SetScript("OnLeave", function(self) self:SetAlpha(cur == f and 1 or 0.62) end)
    b:SetScript("OnClick", function() if cur ~= f then K.Snd("Jump" .. math.random(5)); W:Fill(f.k) end end)
    K.Tip(b, f.name)
    icons[i] = b
  end

  local tabs = CreateFrame("Frame", nil, inside)
  local tabInk = K.Ink(tabs, { 0.2, 0.18, 0.22 })
  local tabPool = {}
  local undo = {} -- feature -> the settings its Reset changed, until something is changed again
  local reset = K.Link(tabs, "", function()
    K.Snd("Tick")
    local was = undo[cur.k]
    if was then
      undo[cur.k] = nil
      for _, w in ipairs(was) do Win.Set(w[1], w[2]) end
      return W:Sync()
    end
    was = {}
    for _, s in ipairs(Win.ChangedIn(cur.all)) do was[#was + 1] = { s, Win.Get(s) } end
    W.resetting = true
    for _, w in ipairs(was) do Win.Set(w[1], Win.Default(w[1])) end
    W.resetting = false
    undo[cur.k] = was
    W:Sync()
  end)

  local cards = K.Scroll(inside)
  local offStrip = Strip(cards.child, "Turn on", function() Win.SetOn(cur, true); K.Snd("On") end)
  local muteStrip = Strip(cards.child, "Turn sounds on", function() Win.Set("sound", true); K.Snd("On") end)
  muteStrip.text:SetText("All sounds are off, so you won't hear these.")
  local heroes, pages, tabAt = {}, {}, {}
  local hero, page

  local function FitPage(w, h)
    if not cur then return end
    local small, narrow = w < 560, w < 620
    inside:SetSize(w, h)
    -- the icons stand in the middle of what the two ends leave free
    local bw = w < 500 and 23 or 33
    back:SetLabel(small and "All" or "All features")
    state:SetShown(cur.key ~= nil and w >= 500)
    row:SetWidth(bw * #icons)
    local l, r = 26 + back:GetWidth() + 8, cur.key and (w >= 500 and 78 or 54) or 12
    row:ClearAllPoints(); row:SetPoint("LEFT", l + max(0, (w - l - r - bw * #icons) / 2), 0)
    for i, b in ipairs(icons) do
      b:SetSize(bw, 30); b:SetPoint("LEFT", (i - 1) * bw, 0); b.art:SetSize(w < 500 and 20 or 24, w < 500 and 20 or 24)
      if b.f == cur then ink:To((i - 1) * bw + (w < 500 and 0 or 1.5), 0, w < 500 and bw or 30, 30, W.sizing) end
    end
    -- the tabs
    local solo = #cur.groups < 2
    local th = solo and 26 or 38
    tabs:SetHeight(th)
    local x = narrow and 8 or 12
    for i, b in ipairs(tabPool) do
      local g = cur.groups[i]
      b:SetShown(g ~= nil and not solo)
      if g and not solo then
        local pad = narrow and 8 or 11
        b.label:SetPoint("LEFT", pad, 0)
        local bwid = K.Wide(b.label) + pad * 2 + (b.dot:IsShown() and 9 or 0)
        b:SetPoint("LEFT", x, 1); b:SetSize(bwid, 26)
        if tabAt[cur.k] == i then tabInk:To(x, (th - 26) / 2 - 1, bwid, 26, W.sizing) end
        x = x + bwid + (narrow and 0 or 4)
      end
    end
    if solo then tabInk:Hide() end
    local n = #Win.ChangedIn(cur.all)
    if n > 0 then undo[cur.k] = nil end
    reset:SetShown(n > 0 or undo[cur.k] ~= nil)
    reset:SetLabel(undo[cur.k] and n == 0 and "Undo reset" or (narrow and "Reset" or "Reset " .. n .. (n == 1 and " change" or " changes")))
    reset:SetPoint("RIGHT", -16, 0)
    -- the lines, then the scene: with a short page the scene takes the room left
    local cw, y = w - 32, 0
    local function Put(s, on) s:SetShown(on); if on then s:SetPoint("TOPLEFT", 0, -y); s:SetWidth(cw); y = y + 46 end end
    local on = Win.IsOn(cur)
    offStrip.text:SetText(small and cur.name .. " is off." or cur.name .. " is off, so none of this shows in the game.")
    Put(offStrip, not on)
    Put(muteStrip, on and page.kind == "rarity" and not Win.Get("sound"))
    page:SetPoint("TOPLEFT", 0, -y)
    y = y + page:Fit(cw, narrow)
    page:SetAlpha(on and 1 or 0.65)
    local hh = floor(K.Clamp(h * 0.3, 130, 210) + 0.5) + (hero.tests.label and 12 or 0)
    if solo then hh = max(hh, min(h - 38 - th - y - 20, floor(h * 0.56))) end
    if small then hh = max(hh, 150 + (hero.tests.label and 14 or 0)) end
    hero:SetPoint("TOPLEFT", 0, -38); hero:SetPoint("TOPRIGHT", 0, -38)
    hero:Layout(w, hh, small)
    tabs:SetPoint("TOPLEFT", 0, -(38 + hh)); tabs:SetPoint("TOPRIGHT", 0, -(38 + hh))
    cards:SetPoint("TOPLEFT", 16, -(38 + hh + th)); cards:SetPoint("BOTTOMRIGHT", -16, 0)
    cards:SetHeight(max(1, h - 38 - hh - th))
    cards:SetContent(cw, y + 16)
  end

  local function Tab(i, wait)
    K.CloseList()
    tabAt[cur.k] = i
    local key = cur.k .. i
    if page then page:Hide() end
    if not pages[key] then
      pages[key] = Cards(cards.child, cur.groups[i][2], cur.groups[i][3])
      pages[key].kind = cur.groups[i][3]
      pages[key]:SetTint(cur.color)
    end
    page = pages[key]
    page:Show(); page:Sync(true)
    page:EaseIn(wait or 0)
    cards.at = 0
  end
  local function TabButton(i)
    if tabPool[i] then return tabPool[i] end
    local b = CreateFrame("Button", nil, tabs)
    b.label = K.Text(b, 13, COL.link)
    b.dot = K.Art(b, "ARTWORK", "WinDot", 5, COL.gold); b.dot:SetPoint("LEFT", b.label, "RIGHT", 6, 0)
    b:SetScript("OnEnter", function(self) K.Color(self.label, COL.white) end)
    b:SetScript("OnLeave", function(self) K.Color(self.label, cur and tabAt[cur.k] == i and COL.white or COL.link) end)
    b:SetScript("OnClick", function() if tabAt[cur.k] ~= i then K.Snd("Tick"); Tab(i); W:Sync(true) end end)
    tabPool[i] = b
    return b
  end

  -- shows a feature in the opened page
  function W:Fill(k)
    cur = Win.Feature(k)
    self.openK = k
    Win.Saved("last").feature = k
    K.CloseList()
    local pg = K.Mix({ 0.055, 0.047, 0.063 }, cur.color, 0.07)
    K.Tint(op.bg, pg); K.Tint(op.line, cur.color); cards:SetFade(pg)
    K.Tint(ink.bg, K.Mix({ 0.137, 0.125, 0.153 }, cur.color, 0.26)); K.Tint(tabInk.bg, K.Mix({ 0.137, 0.125, 0.153 }, cur.color, 0.26))
    if hero then hero:Hide() end
    if not heroes[k] then
      heroes[k] = Hero(inside, cur)
      heroes[k]:SetPoint("TOPLEFT", 0, -38); heroes[k]:SetPoint("TOPRIGHT", 0, -38)
      self:Mover(heroes[k])
      if k == "popup" then heroes[k].live = LivePopup(heroes[k].scene) end
    end
    hero = heroes[k]
    K.Fade(hero.fade, pg, 1, 0)
    hero:Show()
    power:SetShown(cur.key ~= nil)
    power.on = nil; power:Sync()
    for i, g in ipairs(cur.groups) do TabButton(i).label:SetText(g[1]) end
    tabInk:Hide(); tabInk.px = nil
    Tab(min(tabAt[k] or 1, #cur.groups), 0.03)
    self:Sync(true)
  end

  -- the tile grows into the page
  local function TileBox(k)
    for _, t in ipairs(tiles) do
      if t.f.k == k and t:GetLeft() and W:GetLeft() then
        return t:GetLeft() - W:GetLeft(), W:GetTop() - t:GetTop(), t:GetWidth(), t:GetHeight()
      end
    end
    return 0, BAR, W:GetWidth(), W:GetHeight() - BAR
  end
  local function Grow(k, from, to, dur, done)
    local x, y, w, h = TileBox(k)
    K.Move(op, dur, function(u)
      local v = from + (to - from) * u -- 0 the tile, 1 the whole window
      local fw, fh = W:GetWidth(), W:GetHeight() - BAR
      op:ClearAllPoints()
      op:SetPoint("TOPLEFT", x * (1 - v), -(y + (BAR - y) * v))
      op:SetSize(w + (fw - w) * v, h + (fh - h) * v)
      if to == 0 then op:SetAlpha(1 - 0.7 * u) else op:SetAlpha(1) end
    end, done)
  end
  local function Fill() -- the page over the whole window
    op:ClearAllPoints(); op:SetPoint("TOPLEFT", 0, -BAR); op:SetPoint("BOTTOMRIGHT"); op:SetAlpha(1)
    wall:Hide()
  end
  function W:Open(k, still)
    op:Show()
    self:Fill(k)
    if still then K.Stop(op); Fill() else K.Snd("Grow"); Grow(k, 0, 1, 0.3, Fill) end
  end
  function W:Shut(still)
    if not cur then return end
    local k = cur.k
    cur, self.openK = nil, nil
    K.CloseList(); wall:Show(); self:Sync()
    if still then K.Stop(op); op:Hide() else K.Snd("Back"); Grow(k, 1, 0, 0.26, function() op:Hide() end) end
  end

  ---------------------------------------------------------------- finding a setting
  local res = CreateFrame("Frame", nil, W)
  res:SetPoint("TOPLEFT", 0, -BAR); res:SetPoint("BOTTOMRIGHT")
  res:SetFrameLevel(W:GetFrameLevel() + 80); res:EnableMouse(true)
  K.Rect(res, "BACKGROUND", COL.page):SetAllPoints()
  local rs = K.Scroll(res)
  rs:SetPoint("TOPLEFT", 16, 0); rs:SetPoint("BOTTOMRIGHT", -16, 0)
  local none = K.Text(rs.child, 13, COL.muted); none:SetPoint("TOPLEFT", 0, -18)
  local groups, hits = {}, {} -- feature -> its heading, panel and lines (made once, shown as they match)
  res:Hide()
  local function Group(f)
    if groups[f.k] then return groups[f.k] end
    local g = { rows = {} }
    local h = CreateFrame("Button", nil, rs.child); h:SetHeight(40)
    local ic = K.GameIcon(h, f.icon, 22); ic:SetPoint("BOTTOMLEFT", 0, 7)
    local n = K.Text(h, 13, COL.text); n:SetPoint("LEFT", ic, "RIGHT", 9, 0); n:SetText(f.name)
    local o = K.Text(h, 13, COL.dim); o:SetPoint("LEFT", n, "RIGHT", 9, 0); o:SetText("Open")
    h:SetScript("OnEnter", function() K.Color(o, COL.gold) end)
    h:SetScript("OnLeave", function() K.Color(o, COL.dim) end)
    h:SetScript("OnClick", function() find:SetText(""); find:ClearFocus(); K.Snd("Jump" .. math.random(5)); if cur then W:Fill(f.k) else W:Open(f.k, true) end end)
    g.head = h
    g.panel = CreateFrame("Frame", nil, rs.child)
    K.Rect(g.panel, "BACKGROUND", COL.panel):SetAllPoints()
    groups[f.k] = g
    return g
  end
  local function FitResults(w)
    local cw, y = w - 32, 0
    for _, g in pairs(groups) do g.head:Hide(); g.panel:Hide() end
    for _, hit in ipairs(hits) do
      local g = Group(hit[1])
      g.head:SetPoint("TOPLEFT", 0, -y); g.head:SetWidth(cw); g.head:Show()
      y = y + 40
      local py = 3
      for _, r in pairs(g.rows) do r:Hide() end
      for _, s in ipairs(hit[2]) do
        local r = g.rows[s.id]
        if not r then r = K.Row(g.panel, s, NAME); r:Sync(true); g.rows[s.id] = r end
        r:SetPoint("TOPLEFT", 0, -py); py = py + r:Fit(cw, w < 620); r:Show()
      end
      g.panel:SetPoint("TOPLEFT", 0, -y); g.panel:SetSize(cw, py + 3); g.panel:Show()
      y = y + py + 3
    end
    rs:SetContent(cw, y + 20)
  end
  function W:Search(text)
    K.CloseList()
    text = strtrim(text)
    if text == "" then
      if res:IsShown() then res:Hide(); self:Sync(true) end
      return
    end
    hits = Win.Find(text)
    none:SetText("No setting matches \"" .. text .. "\"."); none:SetShown(#hits == 0)
    res:Show()
    rs.at = 0
    self:Sync(true)
  end

  ---------------------------------------------------------------- keeping it all up to date
  function W:Sync(quiet)
    if not self:IsShown() then return end
    local on = 0
    for _, f in ipairs(Win.FEATURES) do if f.key and Win.IsOn(f) then on = on + 1 end end
    count:SetText(on .. " of 9 on")
    if res:IsShown() then
      for _, hit in ipairs(hits) do for _, r in pairs(Group(hit[1]).rows) do r:Sync(quiet) end end
      FitResults(self:GetWidth())
      return
    end
    for _, t in ipairs(tiles) do t:Sync() end
    if not cur then return end
    power:Sync()
    state:SetText(Win.IsOn(cur) and "On" or "Off")
    for i, b in ipairs(icons) do
      local lit = Win.IsOn(Win.FEATURES[i])
      b.art:SetDesaturated(not lit); local g = lit and 1 or 0.5; b.art:SetVertexColor(g, g, g)
      b:SetAlpha((b.f == cur or b:IsMouseOver()) and 1 or 0.62)
    end
    for i, g in ipairs(cur.groups) do
      local b = tabPool[i]
      b.dot:SetShown(#Win.ChangedIn(g[2]) > 0)
      K.Color(b.label, tabAt[cur.k] == i and COL.white or COL.link)
    end
    hero:Sync()
    page:Sync(quiet)
    FitPage(self:GetWidth(), self:GetHeight() - BAR)
  end

  function W:Fit(w, h)
    local n, wide = Columns(w)
    local slots = #tiles + wide * (n == 3 and 2 or 1)
    local rows = ceil(slots / n)
    local tw = (w - 20 - (n - 1) * GAP) / n
    local th = max(88, floor((h - 54 - (rows - 1) * GAP) / rows))
    local x, y = 0, 0
    for i, t in ipairs(tiles) do
      local span = i <= wide and (n == 3 and 3 or 2) or 1
      if x + span > n then x, y = 0, y + 1 end
      t:SetPoint("TOPLEFT", x * (tw + GAP), -y * (th + GAP))
      t:Fit(tw * span + GAP * (span - 1), th)
      x = x + span
    end
    local full = rows * (th + GAP) - GAP + 2
    wall:SetHeight(h - BAR - 2)
    wall:SetContent(w - 20, full > h - BAR - 2 and full + 14 or full)
    count:SetShown(w >= 620)
    find:SetWidth(w < 620 and max(70, min(118, w - 290)) or w > 980 and 210 or 150)
    find.ghost:SetText(w < 420 and "Find" or "Find a setting")
    self.sizing = true
    if res:IsShown() then FitResults(w) elseif cur then FitPage(w, h - BAR) end
    self.sizing = false
  end
  for _, e in ipairs({ "left", "right", "bottom", "corner" }) do W:Grip(e) end

  Win.OnChange(function(s)
    if not W:IsShown() then return end
    if W.resetting then return end
    if s and s.redraw and heroes.popup and heroes.popup.live then heroes.popup.live:Redraw(s.id == "pscale" and "size" or s.redraw) end
    if not s and heroes.popup and heroes.popup.live and Win.TestRarity() ~= W.rarity then W.rarity = Win.TestRarity(); heroes.popup.live:Redraw() end
    W:Sync()
  end)

  W:SetScript("OnShow", function(self)
    self.rarity = Win.TestRarity()
    self:Load(); self:Place(); self:Sync(true)
  end)
  W:SetScript("OnHide", function(self)
    K.CloseList(); K.HideHint(); find:ClearFocus()
    if not self.quiet then K.Snd("Close") end
  end)
  function W:Clear() if find:GetText() ~= "" then find:SetText("") end end
end

---------------------------------------------------------------------------
-- Opening, closing, folding between the two forms
---------------------------------------------------------------------------
function Win.Full() if not W then Build() end return W end

function Win.Open(form, feature, quiet)
  form = form or Win.Saved("last").form or "full"
  local f = form == "compact" and Win.Compact() or Win.Full()
  local other = form == "compact" and W or Win.compact
  if other and other:IsShown() then other.quiet = true; other:Hide(); other.quiet = nil end
  Win.Saved("last").form = form
  if not f:IsShown() then
    f:Show()
    if not quiet then
      K.Snd("Open")
      K.Move(f, 0.2, function(u) f:SetAlpha(u) end)
    end
  end
  f:Raise()
  if form == "full" then
    f:Clear()
    if feature then f:Open(feature, true) end
  elseif feature then f:List(feature) end
  return f
end
function Win.Close()
  if W and W:IsShown() then W:Hide() end
  if Win.compact and Win.compact:IsShown() then Win.compact:Hide() end
end
function Win.Shown() return (W and W:IsShown()) or (Win.compact and Win.compact:IsShown()) or false end

-- the panel folds from one shape into the other, with the same feature still open
local ghost
function Win.Swap(to)
  local from = to == "compact" and W or Win.compact
  local a = from.box
  local x, y, w, h, k = a.x, a.y, a.w, a.h, from.openK
  if not ghost then
    ghost = CreateFrame("Frame", nil, UIParent)
    ghost:SetFrameStrata("HIGH"); ghost:EnableMouse(false)
    K.Rect(ghost, "BACKGROUND", COL.bg):SetAllPoints(); K.Border(ghost, COL.edge, 1)
    ghost.t = K.Text(ghost, 15, COL.text); ghost.t:SetPoint("TOPLEFT", 14, -11); ghost.t:SetText(ns.TITLE)
  end
  if to == "compact" and not Win.Saved("compact").x then -- the first time: at the side of the screen the window is on
    Win.Saved("compact").side = x + w / 2 > UIParent:GetWidth() / 2 + 40 and "right" or "left"
  end
  local f = Win.Open(to, k, true)
  if to == "full" and not k then f:Shut(true) end
  K.Snd(to == "compact" and "Fold" or "Unfold")
  local b = f.box
  f:SetAlpha(0)
  ghost:Show(); ghost:SetAlpha(1)
  K.Move(ghost, 0.3, function(u)
    ghost:ClearAllPoints()
    ghost:SetPoint("TOPLEFT", UIParent, "TOPLEFT", x + (b.x - x) * u, -(y + (b.y - y) * u))
    ghost:SetSize(w + (b.w - w) * u, h + (b.h - h) * u)
    f:SetAlpha(max(0, (u - 0.6) / 0.4))
  end, function() ghost:Hide(); f:SetAlpha(1) end)
end

-- Move frames: the window steps aside, every movable frame gets a box, Done brings the window back
function Win.MoveFrames()
  local f = W and W:IsShown() and W or Win.compact and Win.compact:IsShown() and Win.compact or nil
  if f then f.quiet = true; f:Hide(); f.quiet = nil end
  ns.Mover.Unlock(function() if f then Win.Open(f.form, nil, true) end end)
end

-- /dl, the minimap button and the addon menu: open it, or close it when it's open
function ns:ToggleUI()
  if ns.Mover.IsUnlocked() then return ns.Mover.Lock() end
  if Win.Shown() then Win.Close() else Win.Open() end
end
