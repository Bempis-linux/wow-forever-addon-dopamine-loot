-- Dopamine Loot popup styles: what they share. The item's numbers against what you wear, the box every name gets, the one
-- line under it, how a name burns in on a Legendary, and the clockwork of a popup: when its style comes in after the
-- landing, how a hover opens it, and how calmly it closes. The styles themselves have a file each.
local _, ns = ...
local Pen = ns.Pen
local C, Clamp, Seg, EaseInOut, Lerp, Width, Say = Pen.C, Pen.Clamp, Pen.Seg, Pen.EaseInOut, Pen.Lerp, Pen.Width, Pen.Say
local max, min, abs, floor = math.max, math.min, math.abs, math.floor

ns.POPUP_STYLES = {} -- in the order of the files: { key, label, about, and its functions }
ns.POPUP_STYLE = {}
function ns.NewPopupStyle(s) ns.POPUP_STYLES[#ns.POPUP_STYLES + 1] = s; ns.POPUP_STYLE[s.key] = s; return s end
function ns.PopupStyleNow() return ns.POPUP_STYLE[ns.settings.newStyle or ""] or ns.POPUP_STYLES[1] end

local Kit = {}
ns.StyleKit = Kit
Kit.GAIN, Kit.LOSS, Kit.WARM, Kit.CREAM, Kit.WORD = C "#58e06c", C "#ff5a4c", C "#e8e2d0", C "#fff6e0", C "#f1ead8"
Kit.INKUP, Kit.INKDN = C "#17702a", C "#b01c14"
Kit.NAME = { [2] = C "#1eff00", [3] = C "#4c9dff", [4] = C "#a335ee", [5] = C "#ff8000" }    -- on the open screen
Kit.ENAMEL = { [2] = C "#62ee50", [3] = C "#62acff", [4] = C "#c98bff", [5] = C "#ff9a34" }  -- let into metal and leather
Kit.LIT = { [2] = { 0.376, 0.922, 0.337 }, [3] = { 0.251, 0.588, 1 }, [4] = { 0.729, 0.376, 1 }, [5] = { 1, 0.588, 0.196 } }
local FUSE, HEART, FLARE, EMBER = { 1, 0.627, 0.235 }, { 1, 0.98, 0.902 }, { 1, 0.92, 0.68 }, { 0.92, 0.38, 0.06 }

function Kit.Num(v) -- "+7", "-4.1" with a real minus sign
  local a = abs(v)
  return (v > 0 and "+" or "\226\136\146") .. (a == floor(a) and "%d" or "%.1f"):format(a)
end
local Num = Kit.Num

---------------------------------------------------------------------------
-- The item against what you wear
---------------------------------------------------------------------------
local SLOTS = {
  INVTYPE_HEAD = { 1 }, INVTYPE_NECK = { 2 }, INVTYPE_SHOULDER = { 3 }, INVTYPE_CHEST = { 5 }, INVTYPE_ROBE = { 5 },
  INVTYPE_WAIST = { 6 }, INVTYPE_LEGS = { 7 }, INVTYPE_FEET = { 8 }, INVTYPE_WRIST = { 9 }, INVTYPE_HAND = { 10 },
  INVTYPE_FINGER = { 11, 12 }, INVTYPE_TRINKET = { 13, 14 }, INVTYPE_CLOAK = { 15 }, INVTYPE_WEAPON = { 16 },
  INVTYPE_2HWEAPON = { 16 }, INVTYPE_WEAPONMAINHAND = { 16 }, INVTYPE_WEAPONOFFHAND = { 17 }, INVTYPE_SHIELD = { 17 },
  INVTYPE_HOLDABLE = { 17 }, INVTYPE_RANGED = { 18 }, INVTYPE_RANGEDRIGHT = { 18 }, INVTYPE_THROWN = { 18 },
}
local DPS, ARMOR = "ITEM_MOD_DAMAGE_PER_SECOND_SHORT", "RESISTANCE0_NAME"
local MOST = 5 -- stats a hover shows
-- The game can list a resistance twice, under two keys; one of them has no name of its own
local SCHOOL = { HOLY = 1, FIRE = 2, NATURE = 3, FROST = 4, SHADOW = 5, ARCANE = 6 }
local function SameStat(key)
  local n = SCHOOL[key:match("^ITEM_MOD_(%u+)_RESISTANCE_SHORT$") or ""]
  return n and "RESISTANCE" .. n .. "_NAME" or key
end
-- A stat's name, short enough for a popup. A key the game has no words for is read out: "ITEM_MOD_BIG_LUCK_SHORT", Big Luck
local function StatName(key)
  local s = _G[key]
  if type(s) ~= "string" or s == "" then
    s = key:gsub("^ITEM_MOD_", ""):gsub("_SHORT$", ""):gsub("_NAME$", ""):gsub("_", " "):lower():gsub("%f[%a]%a", string.upper)
  end
  s = s:gsub(" Regeneration per 5 ", " per 5 ")
  return s
end
local function Stats(link)
  local fn = C_Item.GetItemStats or GetItemStats
  if not fn or not link then return {} end
  local ok, t = pcall(fn, link)
  local out = {}
  if ok and type(t) == "table" then
    for key, v in pairs(t) do
      if type(v) == "number" and type(key) == "string" and not key:find("SOCKET") then
        key, v = SameStat(key), floor(v * 10 + 0.5) / 10
        if not out[key] or abs(v) > abs(out[key]) then out[key] = v end
      end
    end
  end
  return out
end
local function ItemLevel(link)
  local ok, _, _, _, level = pcall(C_Item.GetItemInfo or GetItemInfo, link)
  return ok and type(level) == "number" and level or 0
end

-- name; kind of item; num with its unit, or nil; dir: 1 better, -1 worse, 0 nothing to say; stats { change, label, yours }
local SAMPLE = { 0.82, 0.6, 0.74, 1.35 } -- (what a test compares with, as shares of the item)
function Kit.Gear(item)
  local g = { name = (item.name or "") .. ((item.count or 1) > 1 and " x" .. item.count or ""), type = item.typeText or "", stats = {}, dir = 0 }
  if g.name == "" then g.name = " " end
  local slots = SLOTS[item.equipLoc or ""]
  if not slots or not item.link then return g end
  local new = item.stats or Stats(item.link)
  local worn, level
  for _, s in ipairs(slots) do -- two rings or trinkets: against the weaker one
    local link = GetInventoryItemLink("player", s)
    if link then
      local l = ItemLevel(link)
      if not worn or l < level then worn, level = link, l end
    end
  end
  local old = item.worn or Stats(worn)
  local head = new[DPS] and DPS or new[ARMOR] and ARMOR
  if head then
    g.num, g.unit = new[head], head == DPS and "dps" or (_G[ARMOR] or "Armor"):lower()
    g.numS = head == DPS and ("%.1f"):format(g.num) or ("%d"):format(g.num)
  end
  -- a test often shows something you wear, which changes nothing: then against a made-up piece
  if item.test and not item.stats then
    local same = true
    for key, v in pairs(new) do if not item.compare and abs((old[key] or 0) - v) >= 0.1 then same = false end end
    if same then
      local keys = {}
      for key in pairs(new) do keys[#keys + 1] = key end
      table.sort(keys)
      old, worn = {}, worn or item.link
      for i, key in ipairs(keys) do
        local k = SAMPLE[key == head and 1 or i % #SAMPLE + 1]
        if item.compare == "worse" then k = 1.9 - k end
        old[key] = key == DPS and floor(new[key] * k * 10 + 0.5) / 10 or max(1, floor(new[key] * k + 0.5))
      end
    end
  end
  local all, seen = {}, {}
  local function Add(key)
    if seen[key] or key == DPS and not (new[DPS] and (old[DPS] or not worn)) then return end
    seen[key] = true
    local d = floor(((new[key] or 0) - (old[key] or 0)) * 10 + 0.5) / 10
    if abs(d) < 0.1 then return end
    all[#all + 1] = { d, key == DPS and "DPS" or StatName(key), old[key] or 0, key == head and 1e6 or abs(d), head = key == head }
  end
  for key in pairs(new) do Add(key) end
  for key in pairs(old) do Add(key) end
  table.sort(all, function(a, b) if a[4] ~= b[4] then return a[4] > b[4] end return a[2] < b[2] end)
  for i = 1, min(MOST, #all) do g.stats[i] = all[i] end
  -- the gains first, what you lose after them; the head number always leads
  table.sort(g.stats, function(a, b)
    if (a.head or false) ~= (b.head or false) then return a.head or false end
    if (a[1] > 0) ~= (b[1] > 0) then return a[1] > 0 end
    if a[4] ~= b[4] then return a[4] > b[4] end
    return a[2] < b[2]
  end)
  if g.stats[1] and g.stats[1].head then g.dir = g.stats[1][1] > 0 and 1 or -1 end
  return g
end

---------------------------------------------------------------------------
-- Names: always the same box, one or two lines, smaller letters for a long one
---------------------------------------------------------------------------
-- a name in two lines, split where they come out most even
local function Break(name)
  local a, b, best
  for at in name:gmatch("()%s") do
    local l, r = name:sub(1, at - 1), name:sub(at + 1)
    if l ~= "" and r ~= "" then
      local w = max(Width(l, 100, "M"), Width(r, 100, "M"))
      if not best or w < best then a, b, best = l, r, w end
    end
  end
  return a, b, best
end
Kit.Break = Break
-- A stat's name for a narrow place: words on one or two lines, split where they come out most even
function Kit.Lines(label)
  local a, b, best
  for at in label:gmatch("()%s") do
    local l, r = label:sub(1, at - 1), label:sub(at + 1)
    if l ~= "" and r ~= "" then
      local w = max(Width(l, 100), Width(r, 100))
      if not best or w < best then a, b, best = l, r, w end
    end
  end
  return a and { a, b } or { label }
end
-- under a dial or a coin there is room for one word: the long ones the way players write them
local SHORT = { { " Resistance$", " Resist" }, { " Penetration$", " Pen" }, { " Rating$", "" }, { "^Critical ", "Crit " }, { " per 5 sec%.?$", " per 5s" } }
function Kit.Narrow(label)
  for _, r in ipairs(SHORT) do label = label:gsub(r[1], r[2]) end
  return Kit.Lines(label)
end
-- The biggest size up to px at which every one of these texts is at most `room` wide
function Kit.FitPx(list, px, room, least)
  local function Widest() local w = 0; for _, s in ipairs(list) do w = max(w, Width(s, px)) end return w end
  while px > (least or 8) and Widest() > room do px = px - 0.25 end
  return px
end
function Kit.FitBox(name, px, width, height)
  local w = Width(name, 100, "M")
  local p = min(px, width / w * 100, height / 1.1)
  local f = { name, px = p }
  local a, b, two = Break(name)
  if a then
    local p2 = min(px, width / two * 100, height / 2 / 1.1)
    if p2 > p * 1.06 then f = { a, b, px = p2 } end
  end
  f.lh = f.px * 1.1
  f.y = (height - #f * f.lh) / 2 + f.px * 0.86
  f.w = 0
  for _, s in ipairs(f) do f.w = max(f.w, Width(s, f.px, "M")) end
  return f
end
Kit.TOP = { [2] = 21, [3] = 22, [4] = 23, [5] = 24 }
function Kit.NameBox(name, width, top, height)
  local one = min(top, width / Width(name, 1, "M"))
  local a, b, two = Break(name)
  if one >= 17.5 or not a then return { name, px = one, ys = { height / 2 + one * 0.33 } } end
  local px = min(18, width / two * 100)
  return { a, b, px = px, ys = { height / 2 - px * 0.26, height / 2 + px * 0.8 } }
end
-- lines as parts { s, x (left), y, px, w } for the drawing below; f from FitBox, its first line at y
function Kit.Parts(f, x, y)
  local list = {}
  for i, s in ipairs(f) do
    local w = Width(s, f.px, "M")
    list[i] = { s = s, x = x - w / 2, y = f.ys and y + f.ys[i] or y + (i - 1) * f.lh, px = f.px, w = w }
  end
  return list
end
function Kit.BurnTime(parts, low, high)
  local w = 0
  for _, p in ipairs(parts) do w = w + p.w end
  return min(high or 1.1, max(low or 0.6, w / 420))
end

-- A Legendary's name burns in along its letters. n: seconds since it began
local hot = {}
function Kit.Burn(parts, n, dur, col, flat)
  local t = Clamp(n / dur)
  local total = 0
  for _, p in ipairs(parts) do total = total + p.w end
  local at = total * t
  local heat = t < 1 and 1 or max(0, 1 - (n - dur) / 0.4)
  local to = flat and EMBER or FLARE
  for i = 1, 3 do hot[i] = col[i] + (to[i] - col[i]) * heat * 0.85 end
  for _, p in ipairs(parts) do
    if at > 0 then
      if at < p.w then Pen.Clip(p.x - 8, p.y - p.px * 1.3, 8 + at, p.px * 1.9) end
      Say(p.s, p.x, p.y, p.px, hot, "left", 1, "M", flat)
      if at < p.w then
        Pen.ClipEnd()
        local s = flat and 0.6 or 1
        Pen.Glow(p.x + at, p.y - p.px * 0.3, 22 * s, FUSE, 0.6 * s)
        Pen.Glow(p.x + at, p.y - p.px * 0.3, 8 * s, HEART, s)
      end
    end
    at = at - p.w
  end
end

-- The one short line: the number, its unit and a triangle, or what kind of item it is
function Kit.ShortWidth(g, px)
  if not g.num then return Width(g.type, px) end
  return Width(g.numS, px + 1) + 4 + Width(g.unit, px) + (g.dir ~= 0 and px * 1.25 or 0)
end
function Kit.Short(g, x, y, px, a, soft, bright, flat)
  if a <= 0 then return end
  local c = x - Kit.ShortWidth(g, px) / 2
  if not g.num then Say(g.type, c, y, px, soft, "left", a, "F", flat); return end
  Say(g.numS, c, y, px + 1, bright, "left", a, "F", flat)
  c = c + Width(g.numS, px + 1) + 4
  Say(g.unit, c, y, px, soft, "left", a, "F", flat)
  Pen.Tri(c + Width(g.unit, px) + px * 0.8, y - px * 0.36, px * 0.46, g.dir, a, flat)
end

-- A name cut into metal or leather: a lit lower lip, the dark cut, then the enamel (a Legendary's is poured in along it)
local LIP, CUT = { 0.886, 0.91, 0.965 }, { 0.047, 0.047, 0.059 }
function Kit.CutName(P, parts, col)
  for _, p in ipairs(parts) do
    Say(p.s, p.x + 0.3, p.y + 1.6, p.px, LIP, "left", 0.34, "M", true)
    Say(p.s, p.x, p.y, p.px, CUT, "left", 1, "M")
  end
  if P.q == 5 then
    Kit.Burn(parts, P.n - (P.fd or 0), P.dur, col)
  else
    local a = Seg(P.n, 0.1, 0.46)
    for _, p in ipairs(parts) do Say(p.s, p.x, p.y, p.px, col, "left", a, "M") end
  end
end

---------------------------------------------------------------------------
-- What a landing leaves lying under the item, below the line it stands on (mockup pixels, from tools/styles/rest.py).
-- Names start below it, so Flambé's bowl or the coals never run through them.
---------------------------------------------------------------------------
-- landings that leave something standing half behind the item, half in front (Flambé's bowl): they stay over the style whole
ns.LANDING_OVER = { SP2 = true }
ns.LANDING_LEAVES = {
  SP2 = 72, MC = 45, CB = 37, CW2 = 37, NB7 = 22, FS2 = 17, PJ = 16, RT = 16, UO = 15, E2 = 11, PC = 10, UN4 = 9, LS = 9,
  YC = 9, JW = 8, UH5 = 7,
}

---------------------------------------------------------------------------
-- A popup's style. o: q, id (landing), foot (the line the item stands on), tall, half (its height and half its width), h (the
-- landing's own item height), model (a 3D item; false: its icon), slim (a weapon), wide (an axe). All in mockup pixels.
---------------------------------------------------------------------------
local CALM = { [2] = 0.16, [3] = 0.34, [4] = 0.42, [5] = 0.3 } -- a calm style lets the burst clear first
local CLOSE = 0.7                                             -- seconds to close from fully open

function Kit.Make(style, item, o)
  local P = { S = style, q = o.q, x = 0, h = o.h, hw = o.half, foot = o.foot, top = o.foot - o.tall, slim = o.slim, wide = o.wide, model = o.model,
    n = -1, t = 0, hv = 0, ho = 0, keep = 1, say = 1, out = 0, sway = 0, open = 0, len = 0, dx = 0, dur = 0.6 }
  P.g = Kit.Gear(item)
  P.under = max(0, (ns.LANDING_LEAVES[o.id] or 0) - (style.gap or 5)) -- how much lower the words start
  P.bot = P.foot + P.under
  P.iconItem = item.icon
  local w = style.wait and style.wait[P.q]
  P.wait = w or style.calm and CALM[P.q] or 0
  Kit.Relay(P, item)
  return P
end
function Kit.Relay(P, item) -- lay it out (again, when the game says late that its look is new)
  local style = P.S
  P.look = item.look and not ns.settings.noLookMark or false -- (NewLook.lua)
  style.lay(P)
  if style.beats then
    P.beats = {}
    style.beats(P, function(t, name) P.beats[#P.beats + 1] = { t, name } end)
  end
end

-- The sounds of opening: files of their own (tools/styles/sounds.js), so each plays when its stat lands. A style's beats(P, add)
-- says which and when: o opening, g a gain, l a loss, t a tick, e the end
function Kit.Play(key, name)
  if ns.settings.noSound then return end
  PlaySoundFile("Interface\\AddOns\\DopamineLoot\\PopupStyles\\" .. key .. "-" .. name .. ".ogg", ns.settings.soundChannel or "SFX")
end

-- One step. began: the landing has reached its name's moment
function Kit.Step(P, dt, began, hover)
  local S = P.S
  P.t = P.t + dt
  if P.n >= 0 then P.n = P.n + dt
  elseif began then P.wait = P.wait - dt; if P.wait <= 0 then P.n = 0 end end
  local ready = P.n > (P.q == 5 and P.dur + (P.fd or 0) + 0.3 or max(0.6, S.settle or 0))
  local on = hover and ready and #P.g.stats > 0
  -- The sounds run on a clock of their own (P.so): every time you point at it they play, also when it hadn't closed yet
  if on and (P.ho <= 0 or P.out > 0.3) then P.so = 0 end
  local before = P.so or 0
  -- Opening plays along ho. Leaving never rewinds it: what is out stays while the words fade (say), then it folds back (keep)
  if on then
    P.ho, P.so = P.ho + dt, (P.so or 0) + dt
    P.out = max(0, P.out - dt / 0.3)
  elseif P.ho > 0 then
    P.out = P.out + dt / Lerp(0.3, CLOSE, Clamp(P.ho / 0.5))
    P.ho = P.ho + dt * max(0, 1 - P.out / 0.14)
    if P.out >= 1 then P.ho, P.hv, P.out, P.nib, P.pen = 0, 0, 0, nil, nil end
  end
  P.say, P.keep = 1 - EaseInOut(Seg(P.out, 0, 0.5)), 1 - EaseInOut(Seg(P.out, 0.22, 1))
  if on and P.beats and not P.mute then
    for _, b in ipairs(P.beats) do if before < b[1] and P.so >= b[1] then Kit.Play(S.key, b[2]) end end
  end
  local was = P.open
  if on then P.hv = Clamp(P.hv + dt / 0.5) end
  P.open = P.hv * P.keep
  if S.step and P.n >= 0 then S.step(P, dt) end
  P.sway = max(0, P.sway - dt * 3.2) + abs(P.open - was) * 3
end

