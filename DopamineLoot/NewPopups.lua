-- Dopamine Loot "New popups" page (native): turns the new popups on for your own loot, picks the theme, and plays
-- any of the 42 landings. A working page while 1.7.0 is built; the Popups page takes over in the redesign.
local _, ns = ...

ns.OnInit(function()
  local N = ns.Native
  local cat, layout = N.Page("New popups", ns.settingsCategory)

  N.Header(layout, "Your loot")
  N.Toggle(cat, "newPopup", "Use the new popups", "Your Uncommon and better loot arrives with the new animations. Off, you keep the popups you have.")
  N.Choice(cat, "popupTheme", "Theme", function()
    local list = {}
    for _, t in ipairs(ns.THEMES) do list[#list + 1] = { t.key, t.name } end
    list[#list + 1] = { "shuffle", "Shuffle", "A different animation every time, from every theme." }
    return list
  end, "sky", "Which set of animations your loot uses.")

  for _, t in ipairs(ns.THEMES) do
    N.Header(layout, t.name)
    for q = 2, 5 do
      local r, g, b = ns.QualityColor(q)
      local color = ("|cff%02x%02x%02x"):format(r * 255 + 0.5, g * 255 + 0.5, b * 255 + 0.5)
      for _, id in ipairs(t[q]) do
        N.Button(layout, color .. ns.LANDING_NAMES[id] .. "|r", "Play", function() ns.RunAction("newpopup", id) end,
          "Plays this animation with an item of yours of that rarity, or a well-known one.")
      end
    end
  end
end)
