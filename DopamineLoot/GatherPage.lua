-- Dopamine Loot "Professions" settings page (a plain page built with ns.Native in Settings.lua): the details
-- of gathering (Gather.lua), crafting (Craft.lua, CraftTray.lua) and skill-ups (Skill.lua, SkillBar.lua),
-- and their tests. The main switches (Gathering effects, Crafting effects, Skill-up banner) are on the
-- first page with the other features; moving frames is there too.
local _, ns = ...

local sub
local KINDS = { { "herb", "Herbalism" }, { "ore", "Mining" }, { "fish", "Fishing" }, { "skin", "Skinning" } }
local CRAFTS = {
  { "Leatherworking", "Leatherworking" }, { "Alchemy", "Alchemy" }, { "Tailoring", "Tailoring" }, { "Engineering", "Engineering" },
  { "Cooking", "Cooking" }, { "Blacksmithing", "Blacksmithing" }, { "Enchanting", "Enchanting" }, { "First Aid", "First Aid" },
  { "Smelting", "Smelting" }, { "Disenchanting", "Disenchanting" },
}
local function Kind() return ns.settings.testGather or "herb" end
local function Craft() return ns.settings.testCraft or "Tailoring" end

local function Create()
  local N = ns.Native
  local cat, layout = N.Page("Professions", ns.settingsCategory)
  sub = cat

  N.Header(layout, "Gathering")
  N.Toggle(cat, "noGatherTally", "Harvest window",
    "A list in the side column of what you gathered this session, by profession, with the pace and what it's worth. It fades a while after you stop gathering, hides when a fight starts, and right-click closes it; it comes back on your next gather.", true)
  N.Slider(cat, "gatherCalm", "Calm after", 0, 100, 5, 40,
    "When you gather a lot (a farming run), the gathering effects get shorter and quieter after this many gathers within 10 minutes. The harvest window and rare finds stay. 0: never calm down.",
    function(v) return math.floor(v + 0.5) .. " gathers" end)

  N.Header(layout, "Crafting")
  N.Toggle(cat, "noCraftTray", "Create All pile",
    "During a Create All, a little market stall slides out under the profession window: every item made drops onto its awning, bounces and lands on the counter (a second one of a spot fills a glass jar), with a count on a signpost. At the end the awning snaps taut and the goods hop.", true)

  N.Header(layout, "Skill-ups")
  N.Choice(cat, "skillBarLook", "Bar look", {
    { "crafted", "Crafted (default)" }, { "simple", "Simple" },
  }, "crafted", "Crafted: the bar is made of the profession's material (stitched cloth, punched leather, a glass tube, glowing runes...), a small tool at its end moves on each skill-up, and the next herb or ore you can gather shows at its end. Simple: a plain bar in the profession's color with your new skill and what's next.")

  N.Header(layout, "Try it")
  N.Choice(cat, "testGather", "Gathering to test", KINDS, "herb", "Which gathering profession the gathering tests show.")
  N.Button(layout, "Gather once", "Test gather", function() ns.RunAction("testgather", Kind()) end,
    "A gather of the profession picked above, from the middle of the screen into the harvest window.")
  N.Button(layout, "Gather five in a row", "Test run", function() ns.RunAction("testgather", Kind() .. " run") end,
    "Five quick gathers: see the +N add up.")
  N.Button(layout, "Find something rare", "Test rare", function() ns.RunAction("testgather", Kind() .. " rare") end,
    "A gather with an Uncommon find: the bigger burst and its popup.")
  N.Button(layout, "Complete a stack", "Fill a stack", function() ns.RunAction("testgather", Kind() .. " stack") end,
    "Tops an item up to just under a full stack and gathers into it: the gold stack badge, the shine and the chime.")
  N.Button(layout, "Reach something new", "Test unlock", function() ns.RunAction("testskill", Kind() .. " unlock") end,
    "A skill-up that reaches the next unlock: the new herb or ore to gather (or, for Fishing and Skinning, the rank to train next).")
  N.Choice(cat, "testCraft", "Crafting to test", CRAFTS, "Tailoring", "Which crafting profession the crafting tests show.")
  N.Button(layout, "Craft one", "Test craft", function() ns.RunAction("testcraft", Craft() .. " 1") end,
    "One craft of the profession picked above, with a pretend cast.")
  N.Button(layout, "Create All", "Test Create All", function() ns.RunAction("testcraft", Craft() .. " 6") end,
    "Six crafts in a row, the way Create All plays: the sounds step down after the first, and the items drop into the pile.")
  N.Button(layout, "A long Create All", "Test 60 quickly", function() ns.RunAction("testcraft", Craft() .. " 60") end,
    "Sixty quick crafts: watch the pile grow into a mound, then sink as it fills so it never overflows.")
  N.Button(layout, "Skill up", "Test skill-up", function() ns.RunAction("testcraftskill", Craft()) end,
    "A skill-up for the crafting profession picked above. Every other press also shows a recipe changing color.")
  N.Button(layout, "Every crafting ring", "Show all", function() ns.RunAction("testcraftall") end,
    "One craft of each crafting profession in turn, 4.5 seconds apart, so you can see every ring without the professions.")
  N.Button(layout, "Every skill bar", "Show all", function() ns.RunAction("testcraftskill", "all") end,
    "A skill-up for each profession in turn (crafting, then gathering), about 3 seconds apart, so you can compare the bars.")
  local SKILLS = {}
  for _, n in ipairs({ "Mining", "Herbalism", "Fishing", "Skinning", "Alchemy", "Blacksmithing", "Cooking", "Enchanting",
    "Engineering", "First Aid", "Leatherworking", "Tailoring" }) do SKILLS[#SKILLS + 1] = { n, n .. (n == "Mining" and " (has its scene)" or "") } end
  local function Skill() return ns.settings.testSkill or "Mining" end
  N.Choice(cat, "testSkill", "Skill-up to test", SKILLS, "Mining", "Which profession the skill-up tests below show.")
  N.Button(layout, "One skill-up", "Test skill-up", function() ns.RunAction("testskillup", Skill() .. " one") end,
    "A skill-up of the profession picked above.")
  N.Button(layout, "Five in a row", "Test five", function() ns.RunAction("testskillup", Skill() .. " five") end,
    "Five quick skill-ups in a row: the sounds step down after the second.")
  N.Button(layout, "Up to the next unlock", "Fill the bar", function() ns.RunAction("testskillup", Skill() .. " fill") end,
    "Skill-ups that fill the bar from the last unlock to the next (up to 10 steps); the last one reaches it.")
  N.Button(layout, "Reach the next unlock", "Test unlock", function() ns.RunAction("testskillup", Skill() .. " unlock") end,
    "One skill-up that reaches the next unlock: the finale, then what's new.")
end

ns.OnInit(function() if not sub then Create() end end)
