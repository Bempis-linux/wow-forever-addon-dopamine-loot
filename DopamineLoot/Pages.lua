-- Dopamine Loot "Sounds" settings page (a plain page built with ns.Native in Settings.lua): the switch, the volume
-- slider our sounds follow, and the rain's burst sound. What each popup sounds like is on the Loot popups page.
local _, ns = ...

local sounds

local function CreateSounds()
  local N = ns.Native
  local cat, layout = N.Page("Sounds", ns.settingsCategory)
  sounds = cat

  N.Header(layout, "General")
  N.Toggle(cat, "noSound", "Sounds", "Turns every Dopamine Loot sound on or off at once (the same switch as on the first page). The game's own sounds are not affected.", true)
  N.Choice(cat, "soundChannel", "Volume slider", {
    { "SFX", "Sound effects (default)" }, { "Master", "Master (plays even with effects muted)" },
  }, "SFX", "Which of the game's volume sliders (System > Audio) controls Dopamine Loot's sounds.")

  N.Header(layout, "Loot rain")
  N.Choice(cat, "openSound", "Burst sound", {
    { "size", "By haul size (default)" }, { "always", "Always the big sound" }, { "never", "Never" },
  }, "size", "The sound as the loot bursts out at the start of a rain. By haul size: a few grays, whites or greens make no sound, 6 or more items or 1 gold a soft pop, anything Rare or better a big burst.")
end

ns.OnInit(function()
  if not sounds then CreateSounds() end
end)
