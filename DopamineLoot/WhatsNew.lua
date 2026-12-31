-- What the What's new window says (NewsCase.lua shows it): one entry per release, newest first. Written right before the
-- release from what really ships; tools/check-release-notes.sh stops a release whose entry is missing. A feature: name, text,
-- icon (popup, looks, better, wardrobe, settings, xp), scene (land, looks, better, wardrobe, settings, xp: what the stage shows),
-- switches = true gives it the buttons that try and switch the popups. A release with nothing to show: nothing = "why".
local _, ns = ...

ns.WHATS_NEW = {
  { version = "1.7.0", features = {
    { name = "New loot popups", icon = "popup", scene = "land", switches = true,
      text = "Eight themes, and every rarity lands its own way. Pick a rarity below to see it." },
    { name = "New looks", icon = "looks", scene = "looks", switches = true,
      text = "Ten ways to show an item and its name. Flip through them below." },
    { name = "Better or worse", icon = "better", scene = "better",
      text = "A triangle shows if it beats what you wear. Point at a popup to see what you gain or lose." },
    { name = "New appearances", icon = "wardrobe", scene = "wardrobe",
      text = "Collect a new look and the popup says so. Looks you get without the item come in on a clothes rail." },
    { name = "Easier settings", icon = "settings", scene = "settings",
      text = "One page for each feature, a short line under every setting, and a live preview. Loot popups can be different for each character." },
    { name = "XP effects anywhere", icon = "xp", scene = "xp",
      text = "Using another XP bar? Move and size our effects to fit it." },
  } },
}
