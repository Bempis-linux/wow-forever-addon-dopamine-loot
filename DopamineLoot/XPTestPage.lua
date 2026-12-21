-- TEMPORARY (1.7.0 dev, #5 testing): remove from DopamineLoot.toc and delete this copy before release.
-- The XP bar settings page (1.5.0 testing), taken out for 1.5.1: only test buttons, no settings (the user, 2026-12-17).
-- To bring it back while developing: add this file after XPKill.lua in DopamineLoot.toc (the ns.RunAction actions still exist).
local _, ns = ...
---------------------------------------------------------------------------
-- The page: tests (the main switch is on the first page)
---------------------------------------------------------------------------
local page
ns.OnInit(function()
  if page then return end
  local N = ns.Native
  local cat, layout = N.Page("XP bar", ns.settingsCategory)
  page = cat
  N.Header(layout, "Try it (your real XP comes back afterwards)")
  N.Choice(cat, "testXPLook", "Test colors", {
    { "auto", "As your bar is now" }, { "rested", "Rested (blue)" }, { "normal", "Not rested (purple)" },
  }, "auto", "The look the tests below play in: your bar as it is, or rested (blue) or not rested (purple). Real kills always follow your bar.")
  N.Button(layout, "One kill", "Test kill", function() ns.RunAction("xpkill", "kill") end,
    "A shooting star strikes the end of your XP and the bar fills on, as for one kill.")
  N.Button(layout, "Five kills at once", "Test pull", function() ns.RunAction("xpkill", "pull") end,
    "An AoE pull: two small stars, then a big one with the rest of the XP.")
  N.Button(layout, "Grinding", "Test grind", function() ns.RunAction("xpkill", "grind") end,
    "Eight kills, one every 1.2 seconds: the sound gets a little darker and quieter on each repeat.")
  N.Button(layout, "Three pulls in a row", "Test pulls", function() ns.RunAction("xpkill", "pulls") end,
    "Three pulls of five, two seconds apart.")
  N.Button(layout, "A kill that levels you", "Test level", function() ns.RunAction("xpkill", "level") end,
    "Pretends you are a kill away from the next level: the bar fills to the end, a shine runs over it and it rewinds to empty, then your new level fills in.")
  N.Button(layout, "A kill crossing 70%", "Test 10%", function() ns.RunAction("xpkill", "c70") end,
    "The kill's star lands, then a wall of sparks shoots up off the finished part and patters back down.")
  N.Button(layout, "Grinding across 60%", "Test grind 10%", function() ns.RunAction("xpkill", "grind60") end,
    "Eight kills in a row; one of them crosses the 60% mark.")
  N.Button(layout, "A quest turn-in", "Test quest", function() ns.RunAction("xpquest", "quest") end,
    "A blast at the end of your XP throws motes over the bar; they are sucked back in, ticking up a scale, and snap in.")
  N.Button(layout, "A big quest (10-25% of a level)", "Test big", function() ns.RunAction("xpquest", "big") end,
    "The three notches behind the end burst one after another first.")
  N.Button(layout, "A huge quest (25%+ of a level)", "Test huge", function() ns.RunAction("xpquest", "huge") end,
    "Six notches burst in a chain before the gulp.")
  N.Button(layout, "A quest hub run", "Test hub", function() ns.RunAction("xpquest", "hub") end,
    "Two quick turn-ins (the second feeds the first one's motes), then two more after the snap (short repeats).")
  N.Button(layout, "Discovering an area", "Test discovery", function() ns.RunAction("xpdiscover") end,
    "The whole bar takes one soft breath of light as the new XP eases in.")
  N.Button(layout, "A rested kill", "Test rested kill", function() ns.RunAction("xprest", "kill") end,
    "On the kill's hit the rested part of the bar flares and a band of light runs to the rested marker.")
  N.Button(layout, "Grinding while rested", "Test rested grind", function() ns.RunAction("xprest", "grind") end,
    "Eight rested kills in a row: the rested blip gets darker and quieter on each repeat.")
  N.Button(layout, "Rested runs out", "Test runs out", function() ns.RunAction("xprest", "out") end,
    "A kill uses up the last rested XP: a blue ghost of the bar lifts off and fades, the purple underneath.")
  N.Button(layout, "The bar turns blue", "Test turns blue", function() ns.RunAction("xprest", "blue") end,
    "Resting in an inn or a city gives you your first rested XP: a breath of light turns the bar blue.")
  N.Button(layout, "Resting in an inn (already rested)", "Test resting", function() ns.RunAction("xprest", "area") end,
    "Walking in: the frame lights up from the rested marker; then the slow resting breath (every 7 seconds); then walking out.")
  N.Button(layout, "Walking into an inn, not rested", "Test inn", function() ns.RunAction("xprest", "inn") end,
    "The bar turns blue, the resting breath fades in, then walking out.")
end)
