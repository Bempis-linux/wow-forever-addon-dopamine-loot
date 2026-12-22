-- Dopamine Loot's own settings window: the small panel (docs/mockups/settings-window-r8.html, "Compact"). One feature at a
-- time: its switch, up to three tests, and the few options worth judging on your own screen. It is only as tall as what is
-- in it, sticks to the side of the screen, and rolls up to its icons. A change plays the real effect (the eye turns
-- that off). "More settings" opens the same feature in the full window.
local _, ns = ...
local Win = ns.Win
local K = Win.K
local COL = K.COL
local max, min = math.max, math.min

local NAME = "DopamineLootCompact"
local P -- the panel, made when it is first opened

local function Live() return not Win.Saved("last").still end

-- After a change the real effect plays, once you stop changing it
local playGen = 0
local REPLAY = { tray = 2 } -- which of the feature's tests shows it (1 unless said)
local QUIET = { sound = true, move = true, gk = true, ck = true, sk = true }
local function Replay(s)
  if not (P and P:IsShown()) or not Live() or K.dragging or not s or QUIET[s.id] or not Win.IsOn(s.f) then return end
  local test = s.f.tests[REPLAY[s.id] or 1]
  if not test then return end
  playGen = playGen + 1
  local my = playGen
  C_Timer.After(0.26, function() if my == playGen and P:IsShown() then test[2]() end end)
end
function Win.Released(s) Replay(s) end -- (a slider let go of)

local function Line(parent, h)
  local r = CreateFrame("Button", nil, parent)
  r:SetHeight(h)
  r.bg = K.Rect(r, "BACKGROUND", { 0.102, 0.09, 0.118 }); r.bg:SetAllPoints()
  r:SetScript("OnEnter", function(self) K.Tint(self.bg, { 0.141, 0.125, 0.161 }) end)
  r:SetScript("OnLeave", function(self) K.Tint(self.bg, { 0.102, 0.09, 0.118 }) end)
  return r
end
-- what a line does, beside the panel (on the side with room)
local function Beside(f, s)
  f:HookScript("OnEnter", function() if not K.dragging and Win.About(s) ~= "" then K.ShowHint(P.anchorFor(f), nil, Win.About(s), P.onLeft and "right" or "left") end end)
  f:HookScript("OnLeave", K.HideHint)
end

local function Row(parent, s, name)
  local r
  if s.k == "s" then
    r = K.Bar(parent, s, 29)
    r.fill:SetAlpha(0.8)
    r.name = K.Text(r, 13, COL.text); r.name:SetPoint("LEFT", 8, 0); r.name:SetText(name or s.name); r.name:SetDrawLayer("OVERLAY", 3)
    r.value = K.Text(r, 13, COL.text, "RIGHT"); r.value:SetPoint("RIGHT", -9, 0); r.value:SetDrawLayer("OVERLAY", 3)
    r.name:SetShadowColor(0, 0, 0, 1); r.name:SetShadowOffset(1, -1); r.value:SetShadowColor(0, 0, 0, 1); r.value:SetShadowOffset(1, -1)
    local sync = r.Sync
    function r:Sync(still) sync(self, still); self.value:SetText(Win.Text(s)) end
  else
    r = Line(parent, 29)
    r.name = K.Text(r, 13, COL.soft); r.name:SetPoint("LEFT", 8, 0); r.name:SetText(name or s.name)
    r.c = K.Control(r, s, NAME)
    if s.k == "t" then
      r.c:SetPoint("RIGHT", -8, 0)
      r:SetScript("OnClick", function() if not Win.Blocked(s) then Win.Set(s, not Win.Get(s)); K.Snd(Win.Get(s) and "On" or "Off") end end)
    elseif s.k == "b" then r.c:SetHeight(23); r.c:SetPoint("RIGHT", -3, 0)
    else
      r.c:SetHeight(25); r.c:SetPoint("RIGHT", -2, 0)
      function r:Fit(w) self.c:SetWidth(max(110, w - self.name:GetStringWidth() - 20)) end
    end
    function r:Sync(still) self.c:Sync(still) end
  end
  r.s = s
  if s.id then Beside(r, s) end
  return r
end

-- one feature's part of the panel, made when it is first shown
local function Body(parent, f)
  local b = CreateFrame("Frame", nil, parent)
  b.list = {} -- { frame, gap after it, only when }
  local function Add(frame, gap, when) b.list[#b.list + 1] = { frame, gap, when } end

  local head = CreateFrame("Frame", nil, b); head:SetHeight(32)
  K.Rect(head, "BACKGROUND", { 0.082, 0.07, 0.098 }):SetAllPoints()
  local light = head:CreateTexture(nil, "BORDER"); light:SetTexture(K.WHITE); light:SetPoint("TOPLEFT"); light:SetPoint("BOTTOMLEFT"); light:SetWidth(150)
  if not pcall(light.SetGradient, light, "HORIZONTAL", CreateColor(f.color[1], f.color[2], f.color[3], 0.75), CreateColor(f.color[1], f.color[2], f.color[3], 0)) then light:SetAlpha(0) end
  local name = K.Text(head, 14, COL.text); name:SetPoint("LEFT", 9, 0); name:SetText(f.name)
  name:SetShadowColor(0, 0, 0, 1); name:SetShadowOffset(1, -1)
  local power
  if f.key then
    power = K.Switch(head, function() return Win.IsOn(f) end, function(on) Win.SetOn(f, on) end); power:SetPoint("RIGHT", -8, 0)
    K.Tip(power, function() return Win.IsOn(f) and "Turn off" or "Turn on" end)
  end
  local was
  function head:Sync(still)
    local on = Win.IsOn(f)
    if power then power:Sync() end
    K.Color(name, on and COL.text or COL.muted)
    local to = on and 1 or 0
    if was == to then return end
    local from = was or to
    was = to
    if still then light:SetAlpha(to) else K.Move(light, 0.3, function(u) light:SetAlpha(from + (to - from) * u) end) end
  end
  Add(head, 5)

  if #f.tests > 0 then
    local t = CreateFrame("Frame", nil, b); t:SetHeight(27)
    local n = min(3, #f.tests)
    for i = 1, n do
      local x = K.Button(t, f.tests[i][1], f.tests[i][2], 12)
      x:SetHeight(27)
      x.art = K.Art(x, "ARTWORK", "WinPlay", 9, COL.gold)
      x.label:ClearAllPoints(); x.label:SetPoint("CENTER", 6, 0); x.art:SetPoint("RIGHT", x.label, "LEFT", -3, 0)
      t[i] = x
    end
    function t:Sync() end
    function t:Fit(w)
      local sum = 0
      for i = 1, n do sum = sum + self[i].label:GetStringWidth() end
      local spare, x = (w - 3 * (n - 1) - sum) / n, 0
      for i = 1, n do
        local bw = self[i].label:GetStringWidth() + spare
        self[i]:SetPoint("LEFT", x, 0); self[i]:SetWidth(max(20, bw)); self[i].art:SetShown(spare > 18); self[i].label:SetPoint("CENTER", spare > 18 and 6 or 0, 0)
        x = x + bw + 3
      end
    end
    Add(t, 6)
  end
  if f.rarity then
    local r = CreateFrame("Frame", nil, b); r:SetHeight(22)
    local l = K.Text(r, 13, COL.muted); l:SetPoint("LEFT", 8, 0); l:SetText("Test with")
    local word, sw = K.Text(r, 13, COL.text), {}
    for i, q in ipairs({ 5, 4, 3, 2 }) do
      local s = CreateFrame("Button", nil, r); s:SetSize(26, 18); s:SetPoint("RIGHT", -4 - (i - 1) * 32, 0)
      s.ring = K.Rect(s, "BACKGROUND", COL.white); s.ring:SetPoint("TOPLEFT", -2, 2); s.ring:SetPoint("BOTTOMRIGHT", 2, -2)
      local cr, cg, cb = ns.QualityColor(q)
      K.Rect(s, "BORDER", { cr, cg, cb }):SetAllPoints()
      s:SetScript("OnClick", function() Win.SetTestRarity(q); Win.Changed(nil); f.tests[1][2]() end)
      K.Tip(s, "Test with " .. Win.RARITY[q])
      s.q = q; sw[i] = s
    end
    word:SetPoint("RIGHT", sw[4], "LEFT", -8, 0)
    function r:Sync()
      local now = Win.TestRarity()
      for _, s in ipairs(sw) do s.ring:SetShown(s.q == now); s:SetAlpha(s.q == now and 1 or 0.8) end
      word:SetText(Win.RARITY[now]); K.Color(word, Win.LIGHT[now])
    end
    function r:Fit(w) word:SetShown(w > 250) end
    Add(r, 7)
  elseif f.tester then Add(Row(b, Win.Setting(f.tester), "Test with"), 3) end
  for _, id in ipairs(f.quick) do
    local s = Win.Setting(id)
    Add(Row(b, s), 3, s.needs and function() return Win.Get(s.needs) end)
  end
  local quick = {}
  for _, id in ipairs(f.quick) do quick[id] = true end
  local left = #f.tests > 3
  for _, s in ipairs(f.all) do if not quick[s.id] then left = true end end
  local more = CreateFrame("Button", nil, b); more:SetHeight(28)
  local ml = K.Text(more, 13, COL.gold); more.label = ml; ml:SetPoint("LEFT", 8, 0); ml:SetText(left and "More settings" or "Open in the full window")
  local ma = K.Art(more, "ARTWORK", "WinNext", 11, COL.gold); ma:SetPoint("RIGHT", -8, 0)
  more:SetScript("OnEnter", function() K.Color(ml, COL.white); K.Tint(ma, COL.white) end)
  more:SetScript("OnLeave", function() K.Color(ml, COL.gold); K.Tint(ma, COL.gold) end)
  more:SetScript("OnClick", function() Win.Swap("full") end)
  function more:Sync() end
  Add(more, 4)

  function b:Sync(still) for _, e in ipairs(self.list) do e[1]:Sync(still) end end
  function b:Fit(w)
    local y = 0
    for _, e in ipairs(self.list) do
      local r, on = e[1], not e[3] or e[3]()
      r:SetShown(on and true or false)
      if on then
        r:ClearAllPoints(); r:SetPoint("TOPLEFT", 0, -y); r:SetWidth(w)
        if r.Fit then r:Fit(w) end
        y = y + r:GetHeight() + e[2]
      end
    end
    self:SetSize(w, y)
    return y
  end
  function b:EaseIn() for i, e in ipairs(self.list) do e[1]:SetAlpha(0); K.Move(e[1], 0.17, function(u) e[1]:SetAlpha(u) end, nil, (i - 1) * 0.016) end end
  return b
end

local function Build()
  P = Win.Panel(NAME, "compact", { 306, 300, 240, 40, 380, 700 })
  Win.compact = P
  K.Escape(NAME)
  P.anchorFor = function(f) return f end
  local bar = CreateFrame("Frame", nil, P); bar:SetPoint("TOPLEFT"); bar:SetPoint("TOPRIGHT"); bar:SetHeight(36)
  P:Mover(bar)
  local function Icon(art, tip, fn, c, to)
    local b = K.IconButton(bar, art, tip, fn, c); b:SetSize(25, 26)
    if to then b:SetPoint("RIGHT", to, "LEFT", 0, 0) else b:SetPoint("RIGHT", -4, 0) end
    return b
  end
  local close = Icon("WinClose", "Close", function() P:Hide() end)
  local full = Icon("WinFull", "Full window|Every setting", function() Win.Swap("full") end, COL.gold, close)
  local rolled = false
  local roll, eye
  local function Roll(v)
    rolled = v
    roll:SetArt(v and "WinDown" or "WinUp")
    K.Snd("Roll"); K.CloseList()
    P:Place()
  end
  roll = Icon("WinUp", function() return rolled and "Unroll" or "Roll up to the icons" end, function() Roll(not rolled) end, nil, full)
  local function Eye() eye:SetArt(Live() and "WinEye" or "WinEyeOff", Live() and COL.gold or { 0.43, 0.4, 0.35 }) end
  eye = Icon("WinEye", function() return (Live() and "Live changes: on" or "Live changes: off") .. "|Plays the effect when you change something" end,
    function() local s = Win.Saved("last"); s.still = Live() or nil; Eye(); K.Snd(Live() and "On" or "Off") end, COL.gold, roll)
  local move = Icon("WinMove", "Move frames|Drag popups, bars and windows where you want them", function() K.Snd("On"); Win.MoveFrames() end, nil, eye)
  local title = K.Text(bar, 14, COL.text); title:SetPoint("LEFT", 11, 0); title:SetPoint("RIGHT", move, "LEFT", -4, 0); title:SetText(ns.TITLE)

  local strip = CreateFrame("Frame", nil, P); strip:SetPoint("TOPLEFT", 0, -36); strip:SetPoint("TOPRIGHT", 0, -36); strip:SetHeight(34)
  K.Rect(strip, "BACKGROUND", { 0.082, 0.07, 0.102 }):SetAllPoints()
  local ink = K.Ink(strip, { 0.18, 0.16, 0.21 }, true)
  local icons, bodies, body = {}, {}, nil
  for i, f in ipairs(Win.FEATURES) do
    local b = CreateFrame("Button", nil, strip)
    b:SetFrameLevel(strip:GetFrameLevel() + 3)
    b.f = f
    b.art = K.GameIcon(b, f.icon, 21); b.art:SetPoint("CENTER")
    b:SetScript("OnEnter", function(self) self:SetAlpha(1) end)
    b:SetScript("OnLeave", function(self) self:SetAlpha(P.openK == f.k and 1 or 0.62) end)
    b:SetScript("OnClick", function() K.Snd("Tick"); P:List(f.k); if rolled then Roll(false) end end)
    K.Tip(b, f.name)
    icons[i] = b
  end

  -- one feature's part
  function P:List(k)
    if not Win.Feature(k) then k = "popup" end
    self.openK = k
    Win.Saved("last").feature = k
    K.CloseList()
    if body then body:Hide() end
    if not bodies[k] then bodies[k] = Body(self, Win.Feature(k)); bodies[k]:SetPoint("TOPLEFT", 8, -77) end
    body = bodies[k]
    body:Sync(true); body:EaseIn()
    self:Place(); self:Sync(true)
  end
  function P:Snap(w) -- as tall as what is in it
    local bw = (w - 14) / #icons
    for i, b in ipairs(icons) do
      b:SetPoint("LEFT", 7 + (i - 1) * bw, 1); b:SetSize(bw, 28)
      if b.f.k == self.openK then ink:To(7 + (i - 1) * bw + max(0, (bw - 30) / 2), 2, min(bw, 30), 28) end
    end
    if not body then return 80 end
    body:SetShown(not rolled)
    local bh = body:Fit(w - 16)
    self.grips.corner:SetShown(false)
    return rolled and 70 or 77 + bh + 2
  end
  function P:Fit(w)
    title:SetShown(w >= 250)
    self.onLeft = self.box.x + w / 2 < UIParent:GetWidth() / 2
    self.grips.left:SetShown(not self.onLeft and not rolled); self.grips.right:SetShown(self.onLeft and not rolled)
  end
  function P:Home(w, h)
    local right = Win.Saved("compact").side == "right"
    self.homeY = right and 150 or 96
    return right and w - 318 or 12
  end
  function P:Drop() -- near the side of the screen it goes all the way
    local b, w = self.box, UIParent:GetWidth()
    if b.x < 40 then b.x = 0 elseif b.x + b.w > w - 40 then b.x = w - b.w end
    self:Place()
  end
  function P:Sync(still)
    if not self:IsShown() or not body then return end
    for _, b in ipairs(icons) do
      local on = Win.IsOn(b.f)
      b.art:SetDesaturated(not on); local g = on and 1 or 0.5; b.art:SetVertexColor(g, g, g)
      b:SetAlpha((b.f.k == self.openK or b:IsMouseOver()) and 1 or 0.62)
    end
    body:Sync(still)
  end
  for _, e in ipairs({ "left", "right", "corner" }) do P:Grip(e) end

  Win.OnChange(function(s)
    if not P:IsShown() then return end
    P:Sync(); P:Place()
    Replay(s)
  end)
  P:SetScript("OnShow", function(self) self:Load(); Eye(); self:List(self.openK or Win.Saved("last").feature or "popup") end)
  P:SetScript("OnHide", function(self) K.CloseList(); K.HideHint(); if not self.quiet then K.Snd("Close") end end)
end

function Win.Compact() if not P then Build() end return P end
