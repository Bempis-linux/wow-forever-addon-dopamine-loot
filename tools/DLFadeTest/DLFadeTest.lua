-- A one-time check for the remade settings pages (docs/settings-pages.md): can the game's Options panel
-- fade out while a test plays, with only our bar left on the screen, and come back without errors?
-- Its own addon with its own page (Options > AddOns > DL Fade Test). No saved variables, nothing of
-- Dopamine Loot's is read or changed. Not part of a release.
--
-- The rule it tests: only SetAlpha on SettingsPanel, called from our own frames. No Hide/Show of the
-- panel, no fields written on it, no hooks on it.

local FADE = 0.16 -- seconds
local STAY = 4    -- how long a "test" keeps the panel away

local page = CreateFrame("Frame")
page:Hide()

local blocked, faded, held = 0, 0, 0 -- blocked actions named to us, fades by button, fades by slider
local combatBack = 0                 -- times a fight brought the panel back
local lastBlocked

local function Text(parent, font, text)
  local fs = parent:CreateFontString(nil, "OVERLAY", font)
  fs:SetJustifyH("LEFT")
  fs:SetText(text or "")
  return fs
end

---------------------------------------------------------------------------
-- The fade: one driver frame of ours moves the panel's alpha to its goal
---------------------------------------------------------------------------
local driver = CreateFrame("Frame")
local alpha, goal, timeLeft, home = 1, 1, nil, nil -- home = puts the bar or the slider back in the page
local dragging = false
driver:Hide()

local function Restore(now)
  goal, timeLeft, dragging = 1, nil, false
  if now then alpha = 1; SettingsPanel:SetAlpha(1) end
  if home then home(); home = nil end
  driver:Show()
end

driver:SetScript("OnUpdate", function(self, dt)
  if alpha ~= goal then
    local step = dt / FADE
    if alpha < goal then alpha = math.min(goal, alpha + step) else alpha = math.max(goal, alpha - step) end
    SettingsPanel:SetAlpha(alpha)
  end
  -- let go of the slider: watched here, in case moving it mid-drag swallows its own mouse-up
  if dragging and not IsMouseButtonDown("LeftButton") then dragging, timeLeft = false, 1 end
  if timeLeft then
    timeLeft = timeLeft - dt
    if timeLeft <= 0 then Restore() end
  elseif goal == 1 and alpha == 1 then
    self:Hide()
  end
end)

-- Takes a frame of ours out of the panel to the top edge of the screen, and fades the panel
local function ClearTheWay(frame, seconds)
  if not home then
    local parent, strata = frame:GetParent(), frame:GetFrameStrata()
    local point, to, toPoint, x, y = frame:GetPoint(1)
    frame:SetParent(UIParent)
    frame:SetFrameStrata("FULLSCREEN_DIALOG")
    frame:ClearAllPoints()
    frame:SetPoint("TOP", UIParent, "TOP", 0, -12)
    home = function()
      frame:SetParent(parent)
      frame:SetFrameStrata(strata)
      frame:ClearAllPoints()
      frame:SetPoint(point, to, toPoint, x, y)
    end
  end
  goal, timeLeft = 0, seconds
  driver:Show()
end

---------------------------------------------------------------------------
-- The page
---------------------------------------------------------------------------
local title = Text(page, "GameFontHighlightLarge", "DL Fade Test")
title:SetPoint("TOPLEFT", 16, -16)
local intro = Text(page, "GameFontHighlight",
  "1. Press Fade a few times.  2. Drag the slider for a few seconds.\n"
  .. "3. Press Fade, then press Escape while the panel is away.\n"
  .. "4. Open some of the game's own pages in the Game tab, then come back here.\n"
  .. "5. Press Fade right as a fight starts. The panel should come straight back.")
intro:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -10)
intro:SetSpacing(4)

local function Strip(height)
  local f = CreateFrame("Frame", nil, page)
  f:SetSize(560, height)
  local bg = f:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints()
  bg:SetColorTexture(0.11, 0.09, 0.07, 1)
  return f
end

local bar = Strip(42)
bar:SetPoint("TOPLEFT", intro, "BOTTOMLEFT", 0, -20)
local barText = Text(bar, "GameFontNormal", "The test bar")
barText:SetPoint("LEFT", 12, 0)
local fade = CreateFrame("Button", nil, bar, "UIPanelButtonTemplate")
fade:SetSize(110, 24)
fade:SetPoint("RIGHT", -10, 0)
fade:SetText("Fade")
fade:SetScript("OnClick", function()
  faded = faded + 1
  ClearTheWay(bar, STAY)
end)

local row = Strip(42)
row:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 0, -12)
local rowText = Text(row, "GameFontNormal", "A size slider")
rowText:SetPoint("LEFT", 12, 0)
local slider = CreateFrame("Slider", nil, row, "BackdropTemplate")
slider:SetOrientation("HORIZONTAL")
slider:SetSize(200, 16)
slider:SetPoint("RIGHT", -70, 0)
slider:SetBackdrop({
  bgFile = "Interface\\Buttons\\UI-SliderBar-Background",
  edgeFile = "Interface\\Buttons\\UI-SliderBar-Border",
  tile = true, tileSize = 8, edgeSize = 8, insets = { left = 3, right = 3, top = 6, bottom = 6 },
})
slider:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
slider:SetMinMaxValues(50, 160)
slider:SetValueStep(5)
slider:SetObeyStepOnDrag(true)
local value = Text(row, "GameFontHighlight", "80%")
value:SetPoint("LEFT", slider, "RIGHT", 12, 0)
slider:SetScript("OnValueChanged", function(_, v) value:SetText(math.floor(v + 0.5) .. "%") end)
slider:SetValue(80)
slider:HookScript("OnMouseDown", function() held = held + 1; ClearTheWay(row, nil); dragging = true end)

local report = Text(page, "GameFontHighlight")
report:SetPoint("TOPLEFT", row, "BOTTOMLEFT", 0, -20)
report:SetSpacing(5)

local function Size(f) return ("%d x %d"):format(f:GetWidth() + 0.5, f:GetHeight() + 0.5) end

local function Report()
  local clean = blocked == 0
  report:SetText(table.concat({
    clean and "|cff40ff40No blocked actions so far.|r"
      or ("|cffff4040%d blocked: %s|r"):format(blocked, tostring(lastBlocked)),
    ("Fades by button: %d    by slider: %d    brought back by a fight: %d"):format(faded, held, combatBack),
    ("Panel %s, this page %s, screen %s"):format(Size(SettingsPanel), Size(page), Size(UIParent)),
    ("Panel layer %s, protected: %s"):format(SettingsPanel:GetFrameStrata(), tostring((SettingsPanel:IsProtected()))),
  }, "\n"))
end

local since = 0
page:SetScript("OnUpdate", function(_, dt)
  since = since + dt
  if since > 0.3 then since = 0; Report() end
end)
page:SetScript("OnShow", Report)
-- Escape or Close while it's away, or another page opened: never leave the panel invisible
page:SetScript("OnHide", function() if home or alpha < 1 then Restore(true) end end)

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_REGEN_DISABLED")
events:RegisterEvent("ADDON_ACTION_BLOCKED")
events:RegisterEvent("ADDON_ACTION_FORBIDDEN")
events:SetScript("OnEvent", function(_, event, addon, action)
  if event == "PLAYER_REGEN_DISABLED" then
    if home then combatBack = combatBack + 1; Restore(true) end
  elseif addon == "DLFadeTest" then
    blocked = blocked + 1
    lastBlocked = action
  end
end)

local category = Settings.RegisterCanvasLayoutCategory(page, "DL Fade Test")
Settings.RegisterAddOnCategory(category)
