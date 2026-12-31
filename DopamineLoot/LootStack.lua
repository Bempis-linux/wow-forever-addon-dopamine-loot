-- Dopamine Loot, the new popups' older ones (1.7.0): a popup that has had its moment folds into one line in its style's
-- material (PopupStyles/Strips.lua) when the next one lands, and lies under it. Small finds and loot in a fight come as a
-- line from the start. Pointing at one opens it with its stats and keeps it. LootShow.lua runs Step every frame.
local _, ns = ...
local Pen, Kit = ns.Pen, ns.StyleKit
local max, min, exp = math.max, math.min, math.exp

local Stack = { list = {} } -- newest first
ns.LootStack = Stack
local MOST, STAY, HOVER_MAX = 4, 4, 10 -- lines at once; seconds one stays at least once folded; how long pointing at it keeps it
local FIRST = 12                       -- room under the whole popup
local IN_T, OUT_T, PUSHED_T = 0.42, 0.6, 0.25
local pool = {}
local base                             -- where the lines start: the edge of the whole popup (mockup pixels from the spot)

local function Release(s)
  Pen.Clear(s.cv)
  if ns.Tooltip():IsOwned(s) then ns.Tooltip():Hide() end
  s:Hide()
  s.item, s.P = nil, nil
  pool[#pool + 1] = s
end

-- item: what it shows; style; g: its numbers if they're known; hold: seconds; y: where it starts from, if it was a whole popup
function Stack.Add(item, style, g, hold, y)
  if #Stack.list == 0 and not y then base = nil end
  local s = table.remove(pool)
  if not s then
    s = CreateFrame("Frame", nil, UIParent)
    s:SetSize(2, 2)
    s:EnableMouse(false)
    s.cv = ns.NewPenCanvas(s)
  end
  s.item, s.style, s.hold, s.held, s.c, s.out, s.hover, s.y = item, style, max(hold or 0, STAY), 0, 0, nil, false, y
  s.P = Kit.MakeStrip(style, item, g)
  s:SetFrameStrata(item.test and "DIALOG" or "HIGH") -- (a test shows above the settings window)
  s:SetFrameLevel(2)
  Pen.SetLevel(s.cv, 3)
  s:SetAlpha(1)
  s:Show()
  table.insert(Stack.list, 1, s)
  local n = 0
  for _, o in ipairs(Stack.list) do
    if not o.out then
      n = n + 1
      if n > MOST then o.out, o.outT = 0, PUSHED_T end
    end
  end
end

function Stack.Mark(id) -- this one's look is new
  for _, s in ipairs(Stack.list) do
    if s.item.id == id and not s.item.test and not s.out then
      s.item.look = true
      s.P = Kit.MakeStrip(s.style, s.item, s.P.g)
      return true
    end
  end
  return false
end
function Stack.Busy() return #Stack.list > 0 end
function Stack.Clear()
  for i = #Stack.list, 1, -1 do Release(table.remove(Stack.list, i)) end
  base = nil
end

-- edge: where the whole popup ends now (nil: there is none, or it isn't there yet); up: lines pile up instead of down;
-- place(frame, style): puts a frame on the popups' spot; k: units per mockup pixel; cx, cy: the cursor, nil while it turns the camera
function Stack.Step(dt, edge, up, k, place, cx, cy)
  local list = Stack.list
  if #list == 0 then base = edge; return end
  if edge then base = edge
  elseif not base then base = up and 20 or -20 - FIRST end
  local dir = up and -1 or 1
  local y, first = base, true
  for i = 1, #list do
    local s = list[i]
    local P = s.P
    s.c = min(1, s.c + dt / IN_T)
    P.t = P.t + dt
    local h = Kit.StripHeight(P)
    -- each lies past the one before it, and slides there
    y = y + dir * (first and FIRST or P.T.gap)
    first = false
    local goal = up and y - h or y
    if not s.y then s.y = goal - dir * 8 end
    s.y = s.y + (goal - s.y) * (1 - exp(-11 * dt))
    y = y + dir * h
    place(s, s.style)
    local over = false
    if cx and s.c > 0.5 and not s.out and s.held <= HOVER_MAX then
      local e = s:GetEffectiveScale()
      local px, py = s:GetCenter()
      if px then
        local dx, dy = (cx / e - px) / k - P.T.x, (py - cy / e) / k - s.y
        over = dx > 0 and dx < P.T.w and dy > 0 and dy < h
      end
    end
    local stats = #P.g.stats > 0
    P.sh = Pen.Clamp(P.sh + (over and stats and dt / 0.24 or -dt / 0.42))
    if over ~= s.hover then
      s.hover = over
      if over and not stats and s.item.link then -- nothing to open: the game's own tooltip
        ns.Tooltip():SetOwner(s, "ANCHOR_NONE")
        ns.Tooltip():SetPoint("TOPLEFT", s, "CENTER", (P.T.x + P.T.w + 8) * k, -s.y * k)
        ns.Tooltip():SetHyperlink(s.item.link)
        ns.Tooltip():Show()
      elseif ns.Tooltip():IsOwned(s) then ns.Tooltip():Hide() end
    end
    if over then s.held = s.held + dt
    elseif not s.out then
      s.hold = s.hold - dt
      if s.hold <= 0 and P.sh <= 0 then s.out, s.outT = 0, OUT_T end
    end
    if s.out then s.out = s.out + dt end
    s:SetAlpha(s.out and max(0, 1 - s.out / s.outT) or 1)
    Pen.Begin(s.cv, k)
    Pen.Fade(Pen.Seg(s.c, 0.15, 0.7))
    Kit.DrawStrip(P, s.y)
    Pen.Finish()
  end
  for i = #list, 1, -1 do
    if list[i].out and list[i].out >= list[i].outT then Release(table.remove(list, i)) end
  end
end

-- The settings page: one line in the middle of its preview box; point at it to open it
local show
function Stack.StopPreview() if show then show:Hide() end end
function Stack.Preview(item, box, style)
  if not show then
    show = CreateFrame("Frame", nil, box)
    show:SetSize(2, 2)
    show:EnableMouse(false)
    show.cv = ns.NewPenCanvas(show)
    show:SetScript("OnUpdate", function(self, dt)
      local P, k, T = self.P, self.k, self.P.T
      dt = min(dt, 0.1)
      P.t, self.c = P.t + dt, min(1, self.c + dt / IN_T)
      local h = Kit.StripHeight(P)
      local cx, cy = GetCursorPosition()
      local e = self:GetEffectiveScale()
      local px, py = self:GetCenter()
      local x, y = px and (cx / e - px) / k - T.x or -1, px and (py - cy / e) / k + h / 2 or -1
      local over = x > 0 and x < T.w and y > 0 and y < h and #P.g.stats > 0
      P.sh = Pen.Clamp(P.sh + (over and dt / 0.24 or -dt / 0.42))
      Pen.Begin(self.cv, k)
      Pen.Fade(Pen.Seg(self.c, 0.15, 0.7))
      Kit.DrawStrip(P, -h / 2)
      Pen.Finish()
    end)
  end
  ns.Pen.Measure(0.9)
  show.P, show.k, show.c = Kit.MakeStrip(style or ns.PopupStyleNow(), item), 0.9, 0
  show:SetPoint("CENTER", box, "CENTER", -(show.P.T.x + show.P.T.w / 2) * show.k, 0)
  show:SetFrameLevel(box:GetFrameLevel() + 2)
  Pen.SetLevel(show.cv, box:GetFrameLevel() + 3)
  show:Show()
end
