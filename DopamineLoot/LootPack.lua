-- Dopamine Loot loot window: the backpack (docs/mockups/loot-window.html, the locked design; notes in
-- docs/gathering.md "The loot window remaster" and plan.md 1.4.0 item 5). It replaces the harvest window.
--   The pack shows the now: one stitched pocket per profession (at most 3), each with its total and its top
--   items; a long flap with the title, the pins and a sewn-on label (the purse + worth, the watch + time).
--   A gather lands in its pocket: the pocket's flap flips open, catches it and snaps shut with a puff of dust,
--   the total rolls up (Pocket catch). While two or more of a pocket's items are in the air its flap stays
--   open, the number hidden; it snaps shut when the last one is in (Held-open flap). Catches make no sound.
--   The session rule: 5 gathers within 10 minutes make a session real and the pack appears holding them;
--   before that (and while you've hidden the pack) gathers go to the "Picked up" rows, silently, and are
--   still counted. The session ends after some minutes without gathering (or shift-right-click the
--   minimap button). The minimap button: left click settings, right click show/hide, shift-right end.
--   Minimized (the chevron pin): the little pack with its shoulder strap: a tag per pocket (its total), the coin
--   purse and the worth, the pocket watch and the time. A gather lands in its tag (Tag catch + Swinging tag +
--   Purse clink: the tag's flap flips open, it swings on the strap, a coin flips into the purse); hover the
--   little pack (or click it) for all your loot, one row per pocket.
--   The motions: minimize = the big flap swings down over the pockets, the buckle fastens, the pack shrinks into
--   the little pack and the strap unrolls (opening plays it backwards); the pack appears as the little pack hopping
--   out of the minimap button and turning into the pack (closing plays it backwards). Items gathered while the pack
--   moves rise and wait in the air. Leather + wood sounds on those rarer moments only (catches are silent).
-- Built in increments: the pack, the little pack and the motions, the tools and lantern, the field ledger.
local _, ns = ...

local MEDIA = "Interface\\AddOns\\DopamineLoot\\Media\\"
local WHITE = "Interface\\Buttons\\WHITE8X8"
local GLOW = MEDIA .. "Glow.tga"
local FRIZ = "Fonts\\FRIZQT__.TTF"
local GetInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local floor, max, min, sin, cos, pi = math.floor, math.max, math.min, math.sin, math.cos, math.pi

-- the mockup's numbers (BP.draw): the frame is 290 wide, the pack's body 230 from x 30 (room for the tools)
local W, PX, PW = 290, 30, 230
local TOP, FLAP_H = 18, 50 -- (the locked open pack, rounds 428-431: the long flap with the label sewn on; no patch)
local POCKET_Y = TOP + FLAP_H + 16
local QW = (PW - 24) / 2
local MAX_CELLS = 4

local PROF = {
  herb = { "HERBS", { 0.31, 0.75, 0.29 } },
  ore = { "ORE", { 0.82, 0.48, 0.23 } },
  fish = { "FISH", { 0.23, 0.55, 1 } },
  skin = { "LEATHER", { 0.69, 0.48, 0.27 } },
}
local ORDER = { "herb", "ore", "fish", "skin" }

local Pack = {}
ns.Pack = Pack

local function S() return ns.settings end
local function clamp(v) return v < 0 and 0 or (v > 1 and 1 or v) end
local function eOut(u) return 1 - (1 - u) ^ 3 end
local function eBack(u) local c = 1.70158; return 1 + (c + 1) * (u - 1) ^ 3 + c * (u - 1) ^ 2 end

---------------------------------------------------------------------------
-- The session: the haul (items by key), per profession totals, the session rule
---------------------------------------------------------------------------
local items, itemList = {}, {}           -- key -> item; items in the order they came
local profs = {}                          -- prof -> { total, run, puff, lastIn, roll, rollFrom, fT, fCur, fPrev, hl }
local ses = { valid = false, hidden = false, times = {}, start = nil, last = 0 }
local testN = 0                           -- test gathers in the haul (the next real gather takes them out)
local begun = {}                          -- gather ids already counted toward the session rule
local pack, Draw, Appear, Close
local mini, DrawMini, mot          -- the minimized pack; the motion playing (nil at rest)
local closing = false              -- a close is playing: gathers go to Picked up rows
local awayV, awayOn = 0, false     -- a fight: the pack tucks away
local mm                           -- the minimap button
local L = {}                       -- the field ledger (the recap): its frame and parts, L.min (it minimized the pack)

local function Prof(p)
  local s = profs[p]
  if not s then s = { seen = {}, total = 0, puff = -9, lastIn = -9, roll = -9, rollFrom = 0, fT = -9, fCur = 0, fPrev = 0, hl = 0 }; profs[p] = s end
  return s
end

-- An item's prices: the auction price (Auctionator or TSM; nil when unknown) and the vendor price. Asked again on
-- the 10-second tick while one is missing (an addon's prices or the item's data may come later).
local function AucPrice(d)
  local id = d.id
  if not id then return nil end
  local auc, tsm = _G.Auctionator, _G.TSM_API
  local a = auc and auc.API and auc.API.v1
  if a and a.GetAuctionPriceByItemID then
    local ok, v = pcall(a.GetAuctionPriceByItemID, "Dopamine Loot", id)
    if ok and type(v) == "number" and v > 0 then return v end
  end
  if tsm and tsm.GetCustomPriceValue then
    local ok, v = pcall(tsm.GetCustomPriceValue, "DBMarket", "i:" .. id)
    if ok and type(v) == "number" and v > 0 then return v end
  end
end
local function VendorPrice(d) return select(11, GetInfo(d.link or d.id or 0)) or 0 end
local function RefreshPrices(it)
  if not it.aprice then it.aprice = AucPrice(it.d) end
  if it.vprice == 0 then it.vprice = VendorPrice(it.d) end
end
-- what it counts at: the auction price when "Worth from" says so and it's known, else the vendor price
local function ItemPrice(it) return (S().packWorth ~= "vendor" and it.aprice) or it.vprice end

local function Worth()
  local v = 0
  for _, it in ipairs(itemList) do v = v + it.n * ItemPrice(it) end
  return v
end

local function Item(d, k)
  local key = d.id or d.name
  local it = items[key]
  if it then return it end
  it = { key = key, d = d, prof = PROF[k] and k or "herb", n = 0, test = 0, catchT = -9, q = d.quality or 1,
    aprice = AucPrice(d), vprice = VendorPrice(d) }
  items[key] = it
  itemList[#itemList + 1] = it
  Prof(it.prof)
  return it
end

local function Reset()
  wipe(items); wipe(itemList); wipe(profs); wipe(begun)
  ses.valid, ses.hidden, ses.start, ses.last, ses.testOnly, ses.min = false, false, nil, 0, nil, nil
  ses.bestBeaten, ses.bestFirst = nil, nil
  wipe(ses.times)
  testN = 0
end

-- The first real gather after tests: the test amounts come back out
local function ClearTests()
  if testN == 0 then return end
  for i = #itemList, 1, -1 do
    local it = itemList[i]
    if it.test > 0 then
      it.n = it.n - it.test
      Prof(it.prof).total = Prof(it.prof).total - it.test
      it.test = 0
      if it.n <= 0 then items[it.key] = nil; table.remove(itemList, i) end
    end
  end
  for p, s in pairs(profs) do
    local any = false
    for _, it in ipairs(itemList) do if it.prof == p then any = true end end
    if not any then profs[p] = nil end
  end
  testN = 0
  if ses.testOnly then -- (the tests opened it: real gathers follow the session rule again)
    ses.testOnly, ses.valid, ses.start = nil, false, nil
    if Close then Close() end
  end
end

function Pack.On() return not S().noPack and S().enabled ~= false end
local function Shown() return pack and (pack:IsShown() or (mini and mini:IsShown())) and not closing end
-- a gather with no pack: a quiet Picked up row (or, with the side column off, its compact popup)
local function Quiet(f)
  if ns.PickedUp and ns.PickedUp(f) then return end
  if ns.ShowLoot and not S().noPopup then ns:ShowLoot(f) end
end

---------------------------------------------------------------------------
-- Drawing helpers: sliced leather pieces (the art is 64 units on a 128 px canvas, tools/render-media.html PART)
---------------------------------------------------------------------------
-- (tw, th: the texture's size in units, 64 unless given; rw, rh: the drawn part of it from its top left)
local function Slice(parent, file, layer, sub, rw, rh, m, mv, tw, th)
  local s = { p = parent, t = {}, rw = rw, rh = rh, m = m, mv = mv, tw = tw or 64, th = th or 64 }
  for i = 1, (mv and 9 or 3) do
    local t = parent:CreateTexture(nil, layer, nil, sub)
    t:SetTexture(file)
    s.t[i] = t
  end
  return s
end
local function Cell(s, t, u0, u1, v0, v1, x, y, w, h)
  if s.flip then v0, v1 = v1, v0 end
  t:SetTexCoord(u0 / s.tw, u1 / s.tw, v0 / s.th, v1 / s.th)
  t:ClearAllPoints()
  t:SetPoint("TOPLEFT", s.p, "TOPLEFT", x, -y)
  t:SetSize(w > 0.01 and w or 0.01, h > 0.01 and h or 0.01)
end
-- x, y: top-left in the pack's units (y down); flip: upside down (a 3-slice only)
local function Place(s, x, y, w, h, flip)
  s.flip = flip
  local m, rw, rh, mv = s.m, s.rw, s.rh, s.mv
  local i = 0
  for r = 1, (mv and 3 or 1) do
    local v0, v1, yy, hh
    if not mv then v0, v1, yy, hh = 0, rh, y, h
    elseif r == 1 then v0, v1, yy, hh = 0, mv, y, mv
    elseif r == 2 then v0, v1, yy, hh = mv, rh - mv, y + mv, h - 2 * mv
    else v0, v1, yy, hh = rh - mv, rh, y + h - mv, mv end
    for c = 1, 3 do
      local u0, u1, xx, ww
      if c == 1 then u0, u1, xx, ww = 0, m, x, m
      elseif c == 2 then u0, u1, xx, ww = m, rw - m, x + m, w - 2 * m
      else u0, u1, xx, ww = rw - m, rw, x + w - m, m end
      i = i + 1
      Cell(s, s.t[i], u0, u1, v0, v1, xx, yy, ww, hh)
    end
  end
end
local function Tint(s, r, g, b, a)
  for _, t in ipairs(s.t) do t:SetVertexColor(r, g, b); t:SetAlpha(a or 1) end
end
local function Vis(s, on) for _, t in ipairs(s.t) do if on then t:Show() else t:Hide() end end end
local function Box(parent, layer, sub, r, g, b, a)
  local t = parent:CreateTexture(nil, layer, nil, sub)
  t:SetTexture(WHITE)
  t:SetVertexColor(r, g, b)
  t:SetAlpha(a or 1)
  return t
end
local function At(t, parent, x, y, w, h)
  t:ClearAllPoints()
  t:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
  t:SetSize(max(0.01, w), max(0.01, h))
end
local function Font(parent, size, flags, r, g, b)
  local f = parent:CreateFontString(nil, "OVERLAY")
  f:SetFont(FRIZ, size, flags or "")
  f:SetTextColor(r, g, b)
  f:SetShadowColor(0, 0, 0, 0.8)
  f:SetShadowOffset(1, -1)
  return f
end
local function Hex(h) return tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255 end

local function Money(c)
  return ns.MoneyName(c) -- (LootFeed.lua: the game's coins)
end
local function TimeText(m) return m < 60 and ("%d min"):format(m) or ("%d h %d min"):format(floor(m / 60), m % 60) end

---------------------------------------------------------------------------
-- The pack
---------------------------------------------------------------------------
local body, shadow, roll, flap, title, worth, timeText, pins, cover, cbk
local bits = { wrap = {} } -- the roll's straps, the label, the middle strap, the purse and the watch on their rings
local pockets = {}  -- 3 slots, each bound to a profession each frame
local dust = {}     -- { p, t, x, vx, vy, tex }
local bulgeAt = -9
local hh = 120      -- the drawn height (eases to its target as pockets grow)

local function NewPocket(i)
  local q = { i = i, cells = {} }
  -- (each piece drawn at the two widths: two side by side, or full width)
  q.bg2 = Slice(pack, MEDIA .. "PackNPocket2.tga", "ARTWORK", 0, 105, 64, 16, 22, 128, 64)
  q.bg4 = Slice(pack, MEDIA .. "PackNPocket4.tga", "ARTWORK", 0, 214, 64, 16, 22, 256, 64)
  q.mouth = Box(pack, "ARTWORK", 1, 0.08, 0.05, 0.02)
  q.fl2 = Slice(pack, MEDIA .. "PackNPFlap2.tga", "ARTWORK", 3, 104, 25, 10, nil, 128, 32)
  q.fl4 = Slice(pack, MEDIA .. "PackNPFlap4.tga", "ARTWORK", 3, 213, 25, 10, nil, 256, 32)
  q.ln2 = Slice(pack, MEDIA .. "PackNPLine2.tga", "ARTWORK", 4, 104, 25, 10, nil, 128, 32)
  q.ln4 = Slice(pack, MEDIA .. "PackNPLine4.tga", "ARTWORK", 4, 213, 25, 10, nil, 256, 32)
  q.stud = pack:CreateTexture(nil, "ARTWORK", nil, 5); q.stud:SetTexture(MEDIA .. "PackNStud.tga")
  q.label = Font(pack, 9, "", 1, 0.925, 0.784)
  q.total = Font(pack, 11, "", 1, 0.827, 0.416)
  q.more = Font(pack, 9, "", 1, 0.925, 0.784)
  q.more:SetAlpha(0.55)
  q.rollClip = CreateFrame("Frame", nil, pack)
  q.rollClip:SetClipsChildren(true)
  q.rollClip:SetFrameLevel(pack:GetFrameLevel() + 2)
  q.rollOld = Font(q.rollClip, 11, "", 1, 0.827, 0.416)
  q.rollNew = Font(q.rollClip, 11, "", 1, 0.902, 0.627)
  for c = 1, MAX_CELLS do
    local icon = pack:CreateTexture(nil, "ARTWORK", nil, 2)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    q.cells[c] = { icon = icon, count = Font(pack, 11, "", 1, 0.957, 0.878) }
  end
  -- where the pieces fly (the moments ask for a "row" with an icon: this is the pocket's mouth)
  q.target = CreateFrame("Frame", nil, pack)
  q.target:SetSize(1, 1)
  q.target.icon = q.target
  pockets[i] = q
  return q
end

local function HidePocket(q)
  Vis(q.bg2, false); Vis(q.bg4, false); Vis(q.fl2, false); Vis(q.fl4, false); Vis(q.ln2, false); Vis(q.ln4, false)
  q.mouth:Hide(); q.stud:Hide(); q.label:Hide(); q.total:Hide(); q.more:Hide(); q.rollClip:Hide(); q.target:Hide()
  for _, c in ipairs(q.cells) do c.icon:Hide(); c.count:Hide() end
  q.p = nil
end

-- A profession's items for its pocket: by quality, then count; the first MAX_CELLS shown
local cellBuf = {}
local function ByCell(a, b) if a.q ~= b.q then return a.q > b.q end return a.n > b.n end
local function CellsOf(p)
  wipe(cellBuf)
  for _, it in ipairs(itemList) do if it.prof == p and it.n > 0 then cellBuf[#cellBuf + 1] = it end end
  table.sort(cellBuf, ByCell)
  return cellBuf, max(0, #cellBuf - MAX_CELLS)
end

-- pieces in the air toward a pocket: the moments ask RowFor every frame while a piece flies
local function Flyers(s, now)
  if now - s.fT > 0.06 then return 0 end
  return max(s.fPrev, s.fCur)
end

-- a run (held-open flap) ends once nothing of this pocket is in the air and its last catch is .12 s old: returns
-- the run when it was held open (its catches then land all at once: dust, the count rolls up)
local function RunEnd(s, now)
  local r = s.run
  if r and not r.ended and Flyers(s, now) == 0 and now - r.last >= 0.12 then
    r.ended = true
    if r.hold then return r end
  end
end

local activeBuf = {}
local function Active()
  wipe(activeBuf)
  for _, p in ipairs(ORDER) do
    if profs[p] then
      for _, it in ipairs(itemList) do if it.prof == p then activeBuf[#activeBuf + 1] = p; break end end
    end
    if #activeBuf == 3 then break end
  end
  return activeBuf
end

local function DrawPocket(q, p, now, dt, qx, qy, qw, qh, per)
  local s = Prof(p)
  q.p = p
  -- a run (held-open flap): ends once nothing of this pocket is in the air and its last catch is .12 s old
  local fly = Flyers(s, now)
  local held = RunEnd(s, now)
  if held then
    bulgeAt = now - 0.25; s.puff = now; s.rollFrom = held.from; s.roll = now
    for _ = 1, 12 do dust[#dust + 1] = { p = p, t = now, x = 0.1 + math.random() * 0.8, vx = math.random() * 2 - 1, vy = -math.random() * 0.9 - 0.2 } end
  end
  local r = s.run
  local incoming = now - s.fT < 0.06
  local holdOpen = (r and r.hold and not r.ended) or (fly >= 2 and incoming)
  local holdN = (r and r.hold and not r.ended) and (s.total - r.from) or 0
  local want = (incoming or holdOpen) and (holdOpen or now - s.lastIn >= 0.14) and 1 or 0
  s.hl = s.hl + (want - s.hl) * min(1, dt * 16)
  local nip = (holdOpen and r and not r.ended) and sin(clamp((now - r.last) / 0.2) * pi) or 0
  local hl = s.hl * (1 - 0.18 * nip)
  -- the pocket swells a little as it catches
  local pt = now - s.puff
  local pf = (pt >= 0 and pt < 0.35) and sin(pt / 0.35 * pi) or 0
  local k = 1 + 0.05 * pf
  local bx, by, bw, bh = qx + qw / 2 - qw * k / 2, qy + qh / 2 - qh * k / 2, qw * k, qh * k
  local full = per == 4
  local bg, fl, ln = full and q.bg4 or q.bg2, full and q.fl4 or q.fl2, full and q.ln4 or q.ln2
  Vis(full and q.bg2 or q.bg4, false); Vis(full and q.fl2 or q.fl4, false); Vis(full and q.ln2 or q.ln4, false)
  Place(bg, bx - 0.5, by - 0.5, bw + 2, bh + 6) -- (the art: the bulging bottom and the drop shadow below the pocket's box)
  Vis(bg, true)
  -- the flap curving down to its press stud: flips up (its back side, darker) as items come in, snaps down on them
  local fs = 1 - 1.45 * hl
  if hl > 0.02 then At(q.mouth, pack, qx + 4, qy + 1, qw - 8, 7); q.mouth:Show() else q.mouth:Hide() end
  local fh = max(0.5, 25 * math.abs(fs))
  if fs >= 0 then Place(fl, qx - 0.5, qy - 0.5, qw + 1, fh); Place(ln, qx - 0.5, qy - 0.5, qw + 1, fh)
  else Place(fl, qx - 0.5, qy + 0.5 - fh, qw + 1, fh, true); Place(ln, qx - 0.5, qy + 0.5 - fh, qw + 1, fh, true) end
  if fs < 0 then Tint(fl, 0.243, 0.157, 0.078) else Tint(fl, 0.431, 0.306, 0.188) end
  Vis(fl, true)
  local c = PROF[p][2]
  Tint(ln, c[1], c[2], c[3])
  Vis(ln, true)
  if fs > 0.3 then At(q.stud, pack, qx + qw / 2 - 4, qy + 16 * fs - 4, 8, 8); q.stud:Show() else q.stud:Hide() end
  -- the label and the total (hidden while the flap is up); the total rolls up after a catch
  local ta = clamp(1 - hl * 2.5)
  if q.label._t ~= p then q.label._t = p; q.label:SetText(PROF[p][1]) end
  q.label:ClearAllPoints(); q.label:SetPoint("LEFT", pack, "TOPLEFT", qx + 9, -(qy + 8.5)); q.label:SetAlpha(ta); q.label:Show()
  local tot = tostring(s.total - holdN)
  local rt = now - s.roll
  if rt >= 0 and rt < 0.35 then
    local u = eOut(rt / 0.35)
    q.total:Hide()
    q.rollClip:ClearAllPoints(); q.rollClip:SetPoint("TOPLEFT", pack, "TOPLEFT", qx + qw - 46, -(qy + 1)); q.rollClip:SetSize(40, 14); q.rollClip:Show()
    q.rollOld:SetText(s.rollFrom); q.rollOld:ClearAllPoints(); q.rollOld:SetPoint("RIGHT", q.rollClip, "TOPRIGHT", -3, -7.5 + 12 * u)
    q.rollNew:SetText(tot); q.rollNew:ClearAllPoints(); q.rollNew:SetPoint("RIGHT", q.rollClip, "TOPRIGHT", -3, -7.5 - 12 * (1 - u))
  else
    q.rollClip:Hide()
    if q.total._t ~= tot then q.total._t = tot; q.total:SetText(tot) end; q.total:ClearAllPoints(); q.total:SetPoint("RIGHT", pack, "TOPLEFT", qx + qw - 9, -(qy + 8.5)); q.total:SetAlpha(ta); q.total:Show()
  end
  -- the items: icon + count, up to 4; "+N" more beside the total
  local list, more = CellsOf(p)
  if more > 0 then
    if q.more._t ~= more then q.more._t = more; q.more:SetText("+" .. more) end; q.more:ClearAllPoints()
    q.more:SetPoint("RIGHT", pack, "TOPLEFT", qx + qw - 15 - (q.total:GetStringWidth() or 10), -(qy + 8.5)); q.more:SetAlpha(0.55 * ta); q.more:Show()
  else q.more:Hide() end
  local colW = (qw - 8) / per
  for ci, cell in ipairs(q.cells) do
    local it = list[ci]
    if it then
      local ct = now - it.catchT
      local dip = ct < 0 and 0 or ct < 0.1 and 3 * ct / 0.1 or ct < 0.45 and 3 * (1 - eBack((ct - 0.1) / 0.35)) or 0
      local ix, iy = qx + 15 + ((ci - 1) % per) * colW, qy + 29 + floor((ci - 1) / per) * 19
      cell.icon:SetTexture(it.d.icon)
      At(cell.icon, pack, ix - 7.5, iy - 7.5 + dip, 15, 15); cell.icon:Show()
      cell.count:SetText(it.n)
      if ct >= 0 and ct < 0.5 then cell.count:SetTextColor(1, 0.902, 0.627) else cell.count:SetTextColor(1, 0.957, 0.878) end
      cell.count:ClearAllPoints(); cell.count:SetPoint("LEFT", pack, "TOPLEFT", ix + 12, -iy); cell.count:Show()
    else cell.icon:Hide(); cell.count:Hide() end
  end
  q.target:ClearAllPoints(); q.target:SetPoint("CENTER", pack, "TOPLEFT", qx + qw / 2, -(qy + 3)); q.target:Show()
  q.x, q.y, q.w = qx, qy, qw
end

local dustTex = {}
local function DrawDust(now)
  local n = 0
  for i = #dust, 1, -1 do
    local d = dust[i]
    local u = (now - d.t) / 0.5
    if u >= 1 then table.remove(dust, i)
    elseif u >= 0 then
      local q
      for _, pq in ipairs(pockets) do if pq.p == d.p then q = pq end end
      if q and q.x then
        n = n + 1
        local t = dustTex[n]
        if not t then t = pack:CreateTexture(nil, "OVERLAY", nil, 2); t:SetTexture(GLOW); t:SetVertexColor(0.82, 0.75, 0.59); dustTex[n] = t end
        local r = 1.5 + u * 3
        At(t, pack, q.x + q.w * d.x + d.vx * u * 14 - r * 1.6, q.y + 2 + d.vy * u * 10 - r * 1.6, r * 3.2, r * 3.2)
        t:SetAlpha(0.45 * (1 - u) * 1.6)
        t:Show()
      end
    end
  end
  for i = n + 1, #dustTex do dustTex[i]:Hide() end
end

-- hovering a pin lightens it and wobbles it (the gem glints); a press sinks it
local function PinsHover(list, now)
  for _, b in ipairs(list) do
    local over = b:IsMouseOver()
    if over and not b.overT then b.overT = now elseif not over then b.overT = nil end
    local file = over and b.fileH or b.file; if b._f ~= file then b._f = file; b.tex:SetTexture(file) end
    local wt = min(b.overT and now - b.overT or 9, now - (b.pressT or -9))
    b.tex:SetRotation(sin(wt * 20) * math.exp(-wt * 6) * 0.22)
    local pr = (now - (b.pressT or -9)) < 0.15 and 0.88 or 1
    b.tex:SetSize(24 * pr, 24 * pr)
  end
end

-- The label sewn on the flap (loot-window.html worthTime, MT 'label'): the coin purse hanging from its ring on a cord,
-- swaying (it jigs when a catch bulges the pack, the worth flashes), the worth; the time, and left of it the pocket
-- watch hanging from its ring, its minute hand going round
local function DrawLabel(now)
  local ly = TOP + 23
  local ringY, my = ly + 1, ly + 10.5
  local jt = now - bulgeAt
  local jig = (jt >= 0 and jt < 0.5) and sin(jt * 30) * (1 - jt / 0.5) * 0.22 or 0
  local a = sin(now * 1.4) * 0.04 + jig
  local p0, d = PX + 24, my - ringY + 2
  local sa, ca = sin(a), cos(a)
  At(bits.ring1, pack, p0 - 4, ringY - 4, 8, 8)
  local cl = bits.cord
  cl:SetStartPoint("TOPLEFT", pack, p0, -(ringY + 1.5)); cl:SetEndPoint("TOPLEFT", pack, p0 - (d - 8) * sa, -(ringY + (d - 8) * ca))
  local ps = 32 * 0.85
  At(bits.purse, pack, p0 - d * sa - ps / 2, ringY + d * ca - ps / 2, ps, ps); bits.purse:SetRotation(-a)
  local v = Worth(); if worth._t ~= v then worth._t = v; worth:SetText(Money(v)) end
  if jt >= 0 and jt < 0.5 then worth:SetTextColor(1, 0.902, 0.502) else worth:SetTextColor(1, 0.957, 0.878) end
  local mins = ses.start and max(1, floor((now - ses.start) / 60 + 0.5)) or 1
  if timeText._t ~= mins then timeText._t = mins; timeText:SetText(TimeText(mins)) end
  local wx = PX + PW - 16 - (timeText:GetStringWidth() or 40) - 12
  local wa = sin(now * 1.1 + 1) * 0.05
  local wcx, wcy = wx - 9.5 * sin(wa), ringY + 9.5 * cos(wa)
  At(bits.ring2, pack, wx - 4, ringY - 4, 8, 8)
  At(bits.watch, pack, wcx - 16, wcy - 16, 32, 32); bits.watch:SetRotation(-wa)
  local ma = now * 0.5
  local hl = bits.hand
  hl:SetStartPoint("TOPLEFT", pack, wcx, -wcy); hl:SetEndPoint("TOPLEFT", pack, wcx + sin(ma) * 5, -(wcy - cos(ma) * 5))
end

---------------------------------------------------------------------------
-- The tools on the pack (loot-window.html bpTools, 'hangR', the Classic set, art rendered from the page) and the
-- night lantern: the rod lashed on the left side, standing past the top, its bobber dangling from the tip; up to two
-- of pick / trowel / knife hanging head-down on the right, half behind, in leather loops; a catch into a profession
-- kicks its tool. At night (game time) a lantern hangs under the pack, its warm light on it; it sways and swings
-- when the pack bulges. Only the character's professions. Units as the page's (TS: the tools' scale).
---------------------------------------------------------------------------
local TS = 1.15
local SKILL_ID = { [182] = "herb", [186] = "ore", [356] = "fish", [393] = "skin" }
local SKILL_NAME = { Herbalism = "herb", Mining = "ore", Fishing = "fish", Skinning = "skin" }
local HANG = { "ore", "herb", "skin" }
local tl = { loop = {}, known = {}, knownT = -99, lampV = 0 }

local function Known(now)
  local k = tl.known
  if now - tl.knownT < 5 then return k end
  tl.knownT = now
  wipe(k)
  if GetProfessions and GetProfessionInfo then
    local ok, a, b, c, d, e, f = pcall(GetProfessions)
    if ok then
      for j = 1, 6 do -- (not ipairs: the list has holes)
        local i = select(j, a, b, c, d, e, f)
        if i then
          local ok2, name, _, _, _, _, _, line = pcall(GetProfessionInfo, i)
          if ok2 then
            local p = (type(line) == "number" and not ns.Secret(line) and SKILL_ID[line])
              or (type(name) == "string" and not ns.Secret(name) and SKILL_NAME[name])
            if p then k[p] = true end
          end
        end
      end
    end
  elseif GetNumSkillLines and GetSkillLineInfo then
    for i = 1, GetNumSkillLines() do
      local name = GetSkillLineInfo(i)
      if type(name) == "string" and SKILL_NAME[name] then k[SKILL_NAME[name]] = true end
    end
  end
  for p, s in pairs(profs) do if s.total > 0 then k[p] = true end end -- (gathered this session: surely yours)
  return k
end

local function Kick(p, now)
  local s = profs[p]
  local st = now - (s and s.lastIn or -9)
  return (st >= 0 and st < 1.4) and sin(st * 14) * math.exp(-st * 4) or 0
end

local function DrawTools(now, dt, H, bottom)
  local on = not S().noPackTools
  local k = on and Known(now) or tl.known
  -- the rod: its butt low on the left side, the tip past the top; it rocks about the lashing on a catch
  if on and k.fish then
    local kk = Kick("fish", now)
    local ox, oy = PX - 9, TOP + H * 0.58
    local len = max(52, (oy - (TOP - 18)) / TS)
    local s, c = sin(kk * 0.14), cos(kk * 0.14)
    local pvy = oy - 16 * TS
    local bx, by = ox - 16 * TS * s, pvy + 16 * TS * c
    local tx, ty = ox + (len - 16) * TS * s, pvy - (len - 16) * TS * c
    local rod = tl.rod
    rod:SetStartPoint("TOPLEFT", pack, bx, -by); rod:SetEndPoint("TOPLEFT", pack, tx, -ty)
    rod:SetThickness(32 * TS); rod:SetTexCoord(0, min(1, len / 128), 0, 1); rod:Show()
    local sw = sin(now * 1.6) * 1.5 + kk * 4
    local ln = tl.line
    ln:SetStartPoint("TOPLEFT", pack, tx, -ty); ln:SetEndPoint("TOPLEFT", pack, tx + sw, -(ty + 11)); ln:SetThickness(1); ln:Show()
    At(tl.bob, pack, tx + sw - 4, ty + 10, 8, 8); tl.bob:Show()
    At(tl.rstrap, pack, ox + 3 - 16, oy - 16 * TS - 16, 32, 32); tl.rstrap:Show()
  else
    tl.rod:Hide(); tl.line:Hide(); tl.bob:Hide(); tl.rstrap:Hide()
  end
  -- the others hang head-down on the right side from loops, swaying; a catch kicks them
  local n = 0
  for _, p in ipairs(HANG) do
    local t = tl[p]
    if on and k[p] and n < 2 then
      local x, y = PX + PW + 2, TOP + H * (0.14 + n * 0.38)
      local a = -0.12 + sin(now * 1.1 + n * 2) * 0.03 + Kick(p, now) * 0.35
      local side = 160 * TS
      At(t, pack, x - side / 2, y - side / 2, side, side); t:SetRotation(-a); t:Show()
      n = n + 1
      At(tl.loop[n], pack, x - 8, y - 8, 16, 16); tl.loop[n]:Show()
    else t:Hide() end
  end
  for i = n + 1, 2 do tl.loop[i]:Hide() end
  -- the lantern at night: the pack dims a little, the lamp's warm glow on it
  local night = false
  if on and GetGameTime then local h = GetGameTime(); night = h >= 20 or h < 6 end
  if on and now < (tl.nightUntil or 0) then night = true end -- (the Test night button)
  tl.lampV = tl.lampV + ((night and 1 or 0) - tl.lampV) * min(1, dt * 3)
  local lv = tl.lampV
  if lv > 0.01 then
    local lx = PX + PW - 52
    local fl = 0.85 + 0.1 * sin(now * 9) + 0.05 * sin(now * 23)
    local bt = now - bulgeAt
    local la = sin(now * 1.3) * 0.06 + ((bt >= 0 and bt < 0.6) and sin(bt * 16) * 0.12 * (1 - bt / 0.6) or 0)
    Place(tl.dark, PX, TOP - 2, PW, bottom - TOP + 2)
    Tint(tl.dark, 4 / 255, 6 / 255, 22 / 255, 0.28 * lv)
    for _, t in ipairs(tl.dark.t) do t:Show() end
    At(tl.glow, pack, lx - 200, bottom + 24 - 200, 400, 400); tl.glow:SetAlpha(0.34 * fl * lv); tl.glow:Show()
    At(tl.ring, pack, lx - 4, bottom + 1 - 4, 8, 8); tl.ring:SetAlpha(lv); tl.ring:Show()
    At(tl.lamp, pack, lx - 64, bottom - 64, 128, 128); tl.lamp:SetRotation(-la); tl.lamp:SetAlpha(lv); tl.lamp:Show()
  else
    for _, t in ipairs(tl.dark.t) do t:Hide() end
    tl.glow:Hide(); tl.ring:Hide(); tl.lamp:Hide()
  end
end

local function CreateTools()
  for _, p in ipairs(HANG) do
    local t = pack:CreateTexture(nil, "BACKGROUND", nil, -4)
    t:SetTexture(MEDIA .. "PackT" .. (p == "ore" and "Ore" or p == "herb" and "Herb" or "Skin") .. ".tga")
    tl[p] = t
  end
  tl.rod = pack:CreateLine(nil, "BACKGROUND", nil, -4); tl.rod:SetTexture(MEDIA .. "PackTRod.tga")
  tl.line = pack:CreateLine(nil, "BACKGROUND", nil, -3); tl.line:SetColorTexture(0.9, 0.9, 0.9, 0.55)
  tl.bob = pack:CreateTexture(nil, "BACKGROUND", nil, -3); tl.bob:SetTexture(MEDIA .. "PackTBobber.tga")
  -- in front of the pack: the straps and loops, the night's dimming and the lantern
  local f = CreateFrame("Frame", nil, pack)
  f:SetAllPoints(pack)
  f:SetFrameLevel(pack:GetFrameLevel() + 5)
  tl.rstrap = f:CreateTexture(nil, "ARTWORK"); tl.rstrap:SetTexture(MEDIA .. "PackTStrap.tga")
  for i = 1, 2 do tl.loop[i] = f:CreateTexture(nil, "ARTWORK"); tl.loop[i]:SetTexture(MEDIA .. "PackTLoop.tga") end
  tl.dark = Slice(f, MEDIA .. "PackShape.tga", "BACKGROUND", 0, 64, 64, 22, 22)
  for _, t in ipairs(tl.dark.t) do t:Hide() end
  tl.glow = f:CreateTexture(nil, "ARTWORK", nil, 1); tl.glow:SetTexture(GLOW); tl.glow:SetBlendMode("ADD")
  tl.glow:SetVertexColor(1, 0.745, 0.353)
  tl.ring = f:CreateTexture(nil, "OVERLAY"); tl.ring:SetTexture(MEDIA .. "PackTRing.tga")
  tl.lamp = f:CreateTexture(nil, "OVERLAY", nil, 1); tl.lamp:SetTexture(MEDIA .. "PackTLamp.tga")
  for _, t in ipairs({ tl.rod, tl.line, tl.bob, tl.rstrap, tl.loop[1], tl.loop[2], tl.glow, tl.ring, tl.lamp }) do t:Hide() end
end

function Draw(_, dt)
  local sc = S().packScale or 1
  if not mot and pack.scaleV ~= sc then pack.scaleV = sc; pack:SetScale(sc) end
  local now = GetTime()
  local ps = Active()
  -- the pockets' sizes: two side by side, a third full width (4 across); one alone full width
  local hs = 0
  local h1, h2, h3 = 0, 0, 0
  for i, p in ipairs(ps) do
    local full = (#ps == 3 and i == 3) or #ps == 1
    local per = full and 4 or 2
    local list = CellsOf(p)
    local h = 24 + math.ceil(max(1, min(#list, MAX_CELLS)) / per) * 19 + 5
    if i == 1 then h1 = h elseif i == 2 then h2 = h else h3 = h end
  end
  local rowH0 = #ps >= 2 and max(h1, h2) or h1
  local rowsH = #ps >= 2 and (rowH0 + 6 + (h3 > 0 and h3 + 6 or 0)) or rowH0 + 6
  local want = POCKET_Y + rowsH + 6
  hs = hh + (want - hh) * min(1, (dt or 0) * 12)
  hh = hs
  local bottom = hh
  local H = bottom - TOP
  pack:SetHeight(bottom + 8)
  -- the body (a small bulge as something lands: wider, a touch lower)
  local bt = now - bulgeAt
  local bul = (bt >= 0 and bt < 0.45) and sin(bt / 0.45 * pi) * (1 - bt / 0.45) or 0
  local bw, bh = PW * (1 + 0.05 * bul), H * (1 - 0.035 * bul)
  Place(shadow, PX + 4 - (bw - PW) / 2, bottom - bh + 6, bw, bh)
  Place(body, PX - (bw - PW) / 2, bottom - bh, bw, bh)
  -- the red wool bedroll on top (its straps run down onto the flap and buckle there)
  Place(roll, PX - 10.5, -1, PW + 21, 24)
  -- the pockets
  local qx2 = PX + 15 + QW
  for i = 1, 3 do
    local q = pockets[i] or NewPocket(i)
    local p = ps[i]
    if not p then HidePocket(q)
    elseif #ps == 1 then DrawPocket(q, p, now, dt or 0, PX + 9, POCKET_Y, PW - 18, h1, 4)
    elseif i == 1 then DrawPocket(q, p, now, dt or 0, PX + 9, POCKET_Y, QW, rowH0, 2)
    elseif i == 2 then DrawPocket(q, p, now, dt or 0, qx2, POCKET_Y, QW, rowH0, 2)
    else DrawPocket(q, p, now, dt or 0, PX + 9, POCKET_Y + rowH0 + 6, PW - 18, h3, 4) end
  end
  DrawDust(now)
  -- the strap down the middle, from under the flap through its buckle
  At(bits.cstrap, pack, PX + PW / 2 - 8, TOP + FLAP_H - 6, 16, 32)
  -- the long flap over the mouth with the title and the pins, the roll's straps buckled on it, the sewn-on label
  Place(flap, PX - 3, TOP - 3, PW + 6, 56)
  At(bits.wrap[1], pack, PX + 88 - 4, -3, 16, 64); At(bits.wrap[2], pack, PX + 136 - 4, -3, 16, 64)
  Place(bits.label, PX + 7, TOP + 22, PW - 13, 24)
  DrawLabel(now)
  PinsHover(pins, now)
  -- minimizing: the big flap swings down over the pockets and the buckle fastens (drawMotU 'flap')
  local cv = pack.cover
  if cv and cv.f > 0 then
    local y0 = TOP + FLAP_H - 6
    local ch = (H + 2 - FLAP_H + 8) * cv.f
    Place(cover, PX + 2, y0, PW - 4, max(1, ch))
    for _, t in ipairs(cover.t) do t:Show() end
    local bx, by = PX + PW / 2, y0 + ch - 12
    if cv.f > 0.7 then
      At(cbk.strap, pack, bx - 6, by - 14, 12, 14)
      At(cbk[1], pack, bx - 10, by - 2, 20, 2.2); At(cbk[2], pack, bx - 10, by + 7.8, 20, 2.2)
      At(cbk[3], pack, bx - 10, by - 2, 2.2, 12); At(cbk[4], pack, bx + 7.8, by - 2, 2.2, 12)
      At(cbk[5], pack, bx - 0.9, by - 2, 1.8, 4 + 8 * cv.bk)
      cbk.strap:Show(); for i = 1, 5 do cbk[i]:Show() end
    else cbk.strap:Hide(); for i = 1, 5 do cbk[i]:Hide() end end
  else
    for _, t in ipairs(cover.t) do t:Hide() end
    cbk.strap:Hide(); for i = 1, 5 do cbk[i]:Hide() end
  end
  DrawTools(now, dt or 0, H, bottom)
  -- a fight tucks it away; a motion sets how much of it shows
  awayV =awayV + ((awayOn and 1 or 0) - awayV) * min(1, (dt or 0) / 0.4 * 3)
  pack:SetAlpha((pack.motA or 1) * (1 - awayV))
end

---------------------------------------------------------------------------
-- The minimized pack (loot-window.html miniPack + strapLine, 3c, with round 399's 1+2+4 mix): the little pack,
-- the shoulder strap out of its side with a tag per pocket, the coin purse and the worth, the pocket watch and
-- the time, the pins. Units as the page's; y down from the frame's top; the strap's middle line at LY.
---------------------------------------------------------------------------
local LY = 30
local TAGW = { 22, 29, 36, 43, 50 } -- a tag's width by its total's digits (the page: the text + 14)
local strapClip, mTop, mBag, mBagHit, mStrap, mStitch, mPurse, mWorth, mWatch, mHand, mTime, mPins, peek
local mTags, mCoins, mDust, mCoinTex, mDustTex = {}, {}, {}, {}, {}
local MiniFx
local purseT = -9                   -- the last coin into the purse: it jingles, the worth flashes
local peekOn, peekA = false, 0

local function bump(t0, d, now) local t = now - t0; return (t >= 0 and t < d) and sin(t / d * pi) * (1 - t / d) or 0 end
local function MLine(l, x1, y1, x2, y2, th)
  l:SetStartPoint("TOPLEFT", mini, x1, -y1); l:SetEndPoint("TOPLEFT", mini, x2, -y2); l:SetThickness(max(0.1, th)); l:Show()
end
local function Digits(n) return min(5, max(1, #tostring(n))) end

local function NewTag(i)
  local g = {}
  g.f1 = CreateFrame("Frame", nil, strapClip); g.f1:SetAllPoints(mini); g.f1:SetFrameLevel(strapClip:GetFrameLevel() + 1)
  g.f2 = CreateFrame("Frame", nil, strapClip); g.f2:SetAllPoints(mini); g.f2:SetFrameLevel(strapClip:GetFrameLevel() + 3)
  g.tex = g.f1:CreateTexture(nil, "ARTWORK", nil, 0)
  g.mouth = g.f1:CreateLine(nil, "ARTWORK", nil, 1); g.mouth:SetColorTexture(0.08, 0.05, 0.02)
  g.clip = CreateFrame("Frame", nil, g.f1); g.clip:SetClipsChildren(true); g.clip:SetFrameLevel(g.f1:GetFrameLevel() + 1)
  g.num = Font(g.clip, 12, "", 1, 0.957, 0.878)
  g.old = Font(g.clip, 12, "", 1, 0.827, 0.416)
  g.flap = g.f2:CreateLine(nil, "ARTWORK", nil, 0)
  g.stripe = g.f2:CreateLine(nil, "ARTWORK", nil, 1)
  g.rivet = g.f2:CreateTexture(nil, "ARTWORK", nil, 2); g.rivet:SetTexture(MEDIA .. "Circle.tga"); g.rivet:SetVertexColor(0.72, 0.69, 0.63)
  g.target = CreateFrame("Frame", nil, strapClip); g.target:SetSize(1, 1); g.target.icon = g.target
  mTags[i] = g
  return g
end
-- a point on the swinging tag, y down its middle line from the pivot (DrawTag sets TR)
local TR = {}
local function TagPt(y) y = y + TR.dy; return TR.px - y * TR.sn, TR.ty + y * TR.c end

local function HideTag(g)
  g.tex:Hide(); g.mouth:Hide(); g.clip:Hide(); g.flap:Hide(); g.stripe:Hide(); g.rivet:Hide(); g.target:Hide(); g.p = nil
end

-- A pocket's tag: its total; the flap lifts while its items come in (held open for several), the count rolls up;
-- a catch swings it on the strap (the page rotates it about its top middle)
local function DrawTag(g, p, now, dt, cx)
  local s = Prof(p)
  g.p = p
  local held = RunEnd(s, now)
  if held then -- the held-open flap snaps shut: a full swing, coins into the purse, dust
    s.sw = { t = now, dir = s.sw and -s.sw.dir or 1, a = 1 }
    for c = 1, min(held.n, 3) do mCoins[#mCoins + 1] = { p = p, t = now + 0.15 + (c - 1) * 0.1 } end
    for _ = 1, 9 do mDust[#mDust + 1] = { x = (s.tagX or cx) + (s.tagW or 22) * (0.15 + math.random() * 0.7), y = LY - 9, t = now, vx = math.random() * 2 - 1, vy = -math.random() * 0.9 - 0.2 } end
  end
  local r = s.run
  local tot = s.total
  local digits = Digits(tot)
  local qw = TAGW[digits]
  local ty = LY - 11
  local fly = Flyers(s, now)
  local inc = now - s.fT < 0.06
  local holding = r and r.hold and not r.ended
  local hold = holding or (fly >= 2 and inc)
  local target = holding and r.from or tot
  local md = s.md
  if not md then md = { v = target, from = target, t = -9 }; s.md = md end
  if md.v ~= target then md.from = md.v; md.v = target; md.t = now end
  local want = (inc or hold) and (hold or now - s.lastIn >= 0.14) and 1 or 0
  s.hl = s.hl + (want - s.hl) * min(1, dt * 16)
  local lift = s.hl
  local sw = s.sw
  local st = sw and now - sw.t or 9
  local rot = (st >= 0 and st < 1.6) and sin(st * 13) * math.exp(-st * 3.2) * 0.34 * sw.dir * (sw.a or 1) or 0
  local dy = (st >= 0 and st < 0.45) and sin(st / 0.45 * pi) * 4 or 0
  TR.px, TR.ty, TR.c, TR.sn, TR.dy = cx + qw / 2, ty, cos(rot), sin(rot), dy
  local R = TagPt
  s.tagX, s.tagW, s.tagY = cx, qw, ty
  -- the tag (square art, its pivot in the middle, so it can swing)
  local ox, oy = R(0)
  if g.tex._d ~= digits then g.tex._d = digits; g.tex:SetTexture(MEDIA .. "PackMTag" .. digits .. ".tga") end
  At(g.tex, mini, ox - 32, oy - 32, 64, 64); g.tex:SetRotation(-rot); g.tex:Show()
  if lift > 0.02 then local a1, b1 = R(1); local a2, b2 = R(8); MLine(g.mouth, a1, b1, a2, b2, qw - 4) else g.mouth:Hide() end
  -- the count (hidden while the flap is up), rolling up when it changes (the number stays upright as the tag swings)
  local ta = clamp(1 - lift * 2.5)
  local nx, ny = R(15)
  g.clip:ClearAllPoints(); g.clip:SetPoint("CENTER", mini, "TOPLEFT", nx, -ny); g.clip:SetSize(qw - 2, 15); g.clip:Show()
  local rt = now - md.t
  g.num:ClearAllPoints()
  if rt >= 0 and rt < 0.3 then
    local u = eOut(rt / 0.3)
    g.old:SetText(md.from); g.old:ClearAllPoints(); g.old:SetPoint("CENTER", g.clip, "CENTER", 0, 12 * u); g.old:SetAlpha(ta); g.old:Show()
    g.num:SetText(md.v); g.num:SetTextColor(1, 0.902, 0.627); g.num:SetPoint("CENTER", g.clip, "CENTER", 0, -12 * (1 - u))
  else
    g.old:Hide()
    g.num:SetText(md.v); g.num:SetTextColor(1, 0.957, 0.878); g.num:SetPoint("CENTER", g.clip, "CENTER", 0, 0)
  end
  g.num:SetAlpha(ta)
  -- the flap: flips up (its back side, darker) as items come in, snaps down on them; its profession stripe, the rivet
  local fs = 1 - 1.45 * lift
  if math.abs(fs) < 0.05 then fs = fs < 0 and -0.05 or 0.05 end
  local a1, b1 = R(-fs)
  local a2, b2 = R(7 * fs)
  if g.flap._d ~= digits then g.flap._d = digits; g.flap:SetTexture(MEDIA .. "PackMFlap" .. digits .. ".tga") end
  if fs < 0 then g.flap:SetVertexColor(0.69, 0.67, 0.59) else g.flap:SetVertexColor(1, 1, 1) end
  MLine(g.flap, a1, b1, a2, b2, qw + 2)
  if g.stripe._p ~= p then g.stripe._p = p; local col = PROF[p][2]; g.stripe:SetColorTexture(col[1], col[2], col[3]) end
  a1, b1 = R(5 * fs); a2, b2 = R(7 * fs)
  MLine(g.stripe, a1, b1, a2, b2, qw)
  local rx, ry = R(4 * fs)
  At(g.rivet, mini, rx - 1.5, ry - 1.5, 3, 3); g.rivet:Show()
  local gx, gy = R(4)
  g.target:ClearAllPoints(); g.target:SetPoint("CENTER", mini, "TOPLEFT", gx, -gy); g.target:Show()
  return qw
end

-- The peek (hover the little pack, or click it): all your loot, one row per pocket (its total, then its items)
local function DrawPeek(ps, xr)
  local rw, rh = 210, 10 + #ps * 22
  peek:ClearAllPoints(); peek:SetPoint("TOPLEFT", mini, "TOPLEFT", xr - rw, -(LY + 16 - (1 - peekA) * 6)); peek:SetSize(rw, rh)
  Place(peek.bg, 0, 0, rw, rh)
  for i = 1, 3 do
    local row, p = peek.rows[i], ps[i]
    if not p then
      row.bar:Hide(); row.tot:Hide(); for _, c in ipairs(row.cells) do c.icon:Hide(); c.n:Hide() end
    else
      local yy = 16 + (i - 1) * 22
      local col = PROF[p][2]
      row.bar:SetVertexColor(col[1], col[2], col[3]); At(row.bar, peek, 8, yy - 7, 2, 14); row.bar:Show()
      row.tot:SetText(Prof(p).total); row.tot:ClearAllPoints(); row.tot:SetPoint("LEFT", peek, "TOPLEFT", 16, -yy); row.tot:Show()
      local list = CellsOf(p)
      local ix = 48
      for ci, cell in ipairs(row.cells) do
        local it = list[ci]
        if it and ix < rw - 24 then
          cell.icon:SetTexture(it.d.icon); At(cell.icon, peek, ix - 7, yy - 7, 14, 14); cell.icon:Show()
          cell.n:SetText(it.n); cell.n:ClearAllPoints(); cell.n:SetPoint("LEFT", peek, "TOPLEFT", ix + 10, -yy); cell.n:Show()
          ix = ix + 20 + (cell.n:GetStringWidth() or 8) + 6
        else cell.icon:Hide(); cell.n:Hide() end
      end
    end
  end
end

function DrawMini(_, dt)
  dt = dt or 0
  local now = GetTime()
  local sc = S().packScale or 1
  if not mot and mini.scaleV ~= sc then mini.scaleV = sc; mini:SetScale(sc) end
  local ps = Active()
  -- the little pack grows a little as the haul grows
  local n = 0
  for _, it in ipairs(itemList) do n = n + it.n end
  local f = min(1, math.log(1 + n) / math.log(300))
  local bw, bh = 28 + 9 * f, 30 + 4 * f
  local v = Worth(); if mWorth._t ~= v then mWorth._t = v; mWorth:SetText(Money(v)) end
  local mins = ses.start and max(1, floor((now - ses.start) / 60 + 0.5)) or 1
  if mTime._t ~= mins then mTime._t = mins; mTime:SetText(TimeText(mins)) end
  local tagsW = 0
  for _, p in ipairs(ps) do tagsW = tagsW + TAGW[Digits(Prof(p).total)] + 6 end
  local cw, tw = mWorth:GetStringWidth() or 40, mTime:GetStringWidth() or 30
  local lw = 19 + tagsW + 8 + 22 + cw + 14 + 22 + tw + 12 + 56 -- (three pins: recap, open, close)
  local MW = lw + bw + 14
  mini:SetWidth(MW)
  local lx, xr = MW - lw, MW
  local pcx = lx - bw / 2 + 4
  local top = LY - bh / 2 - 2
  local MB = mini.MB or {}; mini.MB = MB
  MB.x, MB.y, MB.w, MB.h = pcx - bw / 2 - 6, top - 12, bw + 12, bh + 20
  mini.bagW = 64 * bw / 32
  -- the strap, out of the little pack's side (a motion unrolls it: the clip widens)
  local x0 = pcx + bw / 2 + 3
  strapClip:ClearAllPoints(); strapClip:SetPoint("TOPLEFT", mini, "TOPLEFT", x0, 24)
  strapClip:SetSize(max(0.01, (xr + 6 - x0) * clamp(mini.strapK or 1)), LY + 64)
  Place(mStrap, lx - 14, LY - 10, xr - lx + 16, 22)
  local sl = xr - 6 - (lx - 8)
  for i, st in ipairs(mStitch) do At(st, mini, lx - 8, LY + (i == 1 and -6.5 or 5.5), sl, 1); st:SetTexCoord(0, sl / 16, 0.25, 0.75) end
  -- the pocket tags
  local cx = lx + 7
  for i = 1, 3 do
    local g = mTags[i] or NewTag(i)
    if ps[i] then cx = cx + DrawTag(g, ps[i], now, dt, cx) + 6 else HideTag(g) end
  end
  cx = cx + 8
  -- the coin purse (it jingles as a coin drops in), then the worth (it flashes)
  local pcx2 = cx + 9
  local pj = now - purseT
  local pk = 1 + 0.12 * bump(purseT, 0.45, now)
  At(mPurse, mini, pcx2 - 16 * pk, LY + 2 - 16 * pk, 32 * pk, 32 * pk)
  mPurse:SetRotation((pj >= 0 and pj < 0.5) and -sin(pj * 30) * (1 - pj / 0.5) * 0.2 or 0)
  cx = cx + 22
  mWorth:ClearAllPoints(); mWorth:SetPoint("LEFT", mini, "TOPLEFT", cx, -LY)
  if pj >= 0 and pj < 0.4 then mWorth:SetTextColor(1, 0.902, 0.502) else mWorth:SetTextColor(1, 0.957, 0.878) end
  cx = cx + cw + 14
  -- the pocket watch on its chain, its hand going round, then the time
  local wcx = cx + 9
  At(mWatch, mini, wcx - 18, LY - 16, 32, 32)
  local ma = now * 0.5
  MLine(mHand, wcx, LY, wcx + sin(ma) * 5.5, LY - cos(ma) * 5.5, 1.1)
  cx = cx + 22
  mTime:ClearAllPoints(); mTime:SetPoint("LEFT", mini, "TOPLEFT", cx, -LY)
  -- the pins at the strap's end: open the pack, close it
  local pinA = clamp(((mini.strapK or 1) - 0.85) / 0.15) -- (they come out with the strap's end)
  for i, b in ipairs(mPins) do b:ClearAllPoints(); b:SetPoint("CENTER", mini, "TOPLEFT", xr - 12 - (#mPins - i) * 19, -LY); b:SetAlpha(pinA) end
  PinsHover(mPins, now)
  MiniFx(now, pcx2)
  -- the little pack (lighter on hover)
  local over = mBagHit:IsMouseOver()
  local file = over and "PackMBagH" or "PackMBag"
  if mBag._f ~= file then mBag._f = file; mBag:SetTexture(MEDIA .. file .. ".tga") end
  local tw2, th2 = 64 * bw / 32, 64 * bh / 32
  At(mBag, mini, pcx - tw2 / 2, LY - 2 - 2 * bh / 32 - th2 / 2, tw2, th2)
  mBag:SetAlpha(mini.bagA or 1)
  mBagHit:ClearAllPoints(); mBagHit:SetPoint("TOPLEFT", mini, "TOPLEFT", pcx - bw / 2 - 4, -(top - 8)); mBagHit:SetSize(bw + 8, bh + 14)
  -- the peek
  peekA = peekA + (((over or peekOn) and not mot and not (L.f and L.f:IsShown()) and 1 or 0) - peekA) * min(1, dt * 12)
  if peekA > 0.02 and #ps > 0 then DrawPeek(ps, xr); peek:SetAlpha(peekA); peek:Show() else peek:Hide() end
  awayV = awayV + ((awayOn and 1 or 0) - awayV) * min(1, dt / 0.4 * 3)
  mini:SetAlpha(1 - awayV)
end

-- coins flipping from a tag into the purse (the purse jingles as each drops in), dust off a tag as its flap snaps shut
function MiniFx(now, pcx2)
  local nC = 0
  for i = #mCoins, 1, -1 do
    local m = mCoins[i]
    local u = (now - m.t) / 0.45
    local s = Prof(m.p)
    if u >= 1 then purseT = now; table.remove(mCoins, i)
    elseif u >= 0 and s.tagX then
      nC = nC + 1
      local t = mCoinTex[nC]
      if not t then t = mTop:CreateTexture(nil, "OVERLAY", nil, 3); t:SetTexture(MEDIA .. "PackMCoin.tga"); mCoinTex[nC] = t end
      local sx, sy = s.tagX + s.tagW / 2, s.tagY - 2
      local x, y = sx + (pcx2 - sx) * u, sy + (LY - 8 - sy) * u - sin(u * pi) * 16
      local k = math.abs(cos(u * 9)) * 0.8 + 0.2
      At(t, mini, x - 4 * k, y - 4, 8 * k, 8); t:Show()
    end
  end
  for i = nC + 1, #mCoinTex do mCoinTex[i]:Hide() end
  -- dust off a tag as its flap snaps shut
  local nD = 0
  for i = #mDust, 1, -1 do
    local d = mDust[i]
    local u = (now - d.t) / 0.5
    if u >= 1 then table.remove(mDust, i)
    elseif u >= 0 then
      nD = nD + 1
      local t = mDustTex[nD]
      if not t then t = mTop:CreateTexture(nil, "OVERLAY", nil, 2); t:SetTexture(GLOW); t:SetVertexColor(0.82, 0.75, 0.59); mDustTex[nD] = t end
      local r = 1.3 + u * 2.5
      At(t, mini, d.x + d.vx * u * 12 - r * 1.6, d.y + d.vy * u * 9 - r * 1.6, r * 3.2, r * 3.2); t:SetAlpha(0.8 * (1 - u)); t:Show()
    end
  end
  for i = nD + 1, #mDustTex do mDustTex[i]:Hide() end
end

---------------------------------------------------------------------------
-- The motions (the page's drawMotU 'flap' and drawMmBag): minimize / open (.8 s), appear / close (1.3 s, the little
-- pack hopping out of the minimap button). The page animates pictures of both forms; here the pack itself is
-- scaled and moved (uniformly: the page's small squash at the buckle is left out), the strap unrolls in its clip.
---------------------------------------------------------------------------
local MOTD = { min = 0.8, open = 0.8, appear = 1.3, close = 1.3 }
local motF, hopF, hopTex, Anchor
local function sstep(u) return u * u * (3 - 2 * u) end
local function Snd(name, at, m) -- (not if its motion was cut short)
  C_Timer.After(at, function() if mot == m and not S().noPackSound then ns:PlayGatherFx("PackSnd" .. name) end end)
end
-- the forms take clicks only at rest and out of a fight (a motion shows both, one of them invisible)
local function Mouse(on)
  pack:EnableMouse(on); mini:EnableMouse(on); mBagHit:EnableMouse(on)
  for _, b in ipairs(pins) do b:EnableMouse(on) end
  for _, b in ipairs(mPins) do b:EnableMouse(on) end
end
local function Natural() -- the pack and the little pack back on their anchors at the set size
  local sc = S().packScale or 1
  pack:SetScale(sc); pack.scaleV = sc; mini:SetScale(sc); mini.scaleV = sc
  Anchor()
end
-- the full pack's body and the little pack's box: centres and sizes in UIParent units
local function Geo()
  local sc = S().packScale or 1
  local L, T, ML, MT = pack:GetLeft(), pack:GetTop(), mini:GetLeft(), mini:GetTop()
  if not (L and T and ML and MT and mini.MB) then return nil end
  local g = { sc = sc, fcx = PX + PW / 2, fcy = (TOP - 2 + hh) / 2 }
  g.fw, g.fh = PW * sc, (hh - TOP + 2) * sc
  g.fx, g.fy = (L + g.fcx) * sc, (T - g.fcy) * sc
  local B = mini.MB
  g.mw, g.mh = B.w * sc, B.h * sc
  g.mx, g.my = (ML + B.x + B.w / 2) * sc, (MT - B.y - B.h / 2) * sc
  g.bag = mini.bagW
  local k = UIParent:GetEffectiveScale()
  if mm and mm:IsVisible() and mm:GetCenter() then
    local x, y = mm:GetCenter()
    local s = mm:GetEffectiveScale() / k
    g.sx, g.sy = x * s, y * s
  else g.sx, g.sy = g.fx + 140, g.fy + 90 end -- (no minimap button: from up and to the right)
  return g
end
local function PlacePack(x, y, k, g)
  local s = g.sc * k
  pack:SetScale(s)
  pack:ClearAllPoints()
  pack:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x / s - g.fcx, y / s + g.fcy)
end

local function MotEnd()
  local m = mot
  mot = nil
  motF:Hide(); hopF:Hide()
  if mm and mm.icon then mm.icon:SetSize(17, 17) end
  pack.motA, mini.bagA, mini.strapK = 1, 1, 1
  pack.cover.f = 0
  Natural()
  Mouse(not awayOn)
  if not m then return end
  if m.to == "min" then ses.min = true; pack:Hide(); mini:Show()
  elseif m.to == "open" then ses.min = false; mini:Hide(); pack:Show()
  elseif m.to == "appear" then if m.mini then pack:Hide(); mini:Show() else mini:Hide(); pack:Show() end
  else
    pack:Hide(); mini:Hide(); closing = false
    if m.after then m.after() end
  end
end

local function MotStep()
  local m = mot
  if not m then motF:Hide() return end
  local pr = clamp((GetTime() - m.t0) / m.d)
  local g = m.g
  if m.to == "min" or m.to == "open" then
    -- the flap swings down (0-.34), the buckle fastens (.30-.36), the pack shrinks into the little pack (.46-.84),
    -- the strap unrolls (.70-.92), the little pack takes over (.84-1); opening plays it backwards
    local u = m.to == "min" and pr or 1 - pr
    local p1 = sstep(clamp((u - 0.46) / 0.38))
    local fin = sstep(clamp((u - 0.84) / 0.16))
    local k = 1 + (min(g.mw / g.fw, g.mh / g.fh) - 1) * p1
    PlacePack(g.fx + (g.mx - g.fx) * p1, g.fy + (g.my - g.fy) * p1, k, g)
    pack.motA = 1 - fin
    pack.cover.f, pack.cover.bk = eOut(clamp(u / 0.34)), clamp((u - 0.3) / 0.06)
    mini.bagA = fin
    mini.strapK = clamp((u - 0.7) / 0.22)
  else
    -- the minimap button pulses, the little pack hops out of it and flies in an arc with a wobble, growing; then it
    -- swells and fades as the pack grows out of it (an overshoot); closing plays it backwards. Minimized: it lands
    -- as the little pack and the strap unrolls.
    local u = m.to == "appear" and pr or 1 - pr
    if mm and mm.icon then local q = u < 0.14 and sin(u / 0.14 * pi) or 0; mm.icon:SetSize(17 * (1 + 0.35 * q), 17 * (1 + 0.35 * q)) end
    local tx, ty, b1 = g.fx, g.fy, 1.8
    if m.mini then tx, ty, b1 = g.mx, g.my, 1 end
    local f = clamp((u - 0.06) / (m.mini and 0.6 or 0.54))
    local e = sstep(f)
    local cpx, cpy = (g.sx + tx) / 2, max(g.sy, ty) + 60
    local x = (1 - e) * (1 - e) * g.sx + 2 * (1 - e) * e * cpx + e * e * tx
    local y = (1 - e) * (1 - e) * g.sy + 2 * (1 - e) * e * cpy + e * e * ty
    local bs = 0.35 + (b1 - 0.35) * e
    local hop = f < 0.2 and sin(f / 0.2 * pi) or 0
    local rot = sin(f * 2 * pi) * 0.18 * (1 - f)
    local gg = m.mini and 0 or clamp((u - 0.6) / 0.4)
    local ga
    if u < 0.06 then ga = 0 elseif m.mini then ga = f < 1 and 1 or 0 else ga = 1 - clamp(gg / 0.25) end
    if ga > 0 then
      local side = g.bag * g.sc * bs * (1 + 0.15 * hop) * (1 + 0.5 * gg)
      hopTex:SetSize(side, side)
      hopTex:ClearAllPoints(); hopTex:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x, y)
      hopTex:SetRotation(-rot); hopTex:SetAlpha(ga); hopF:Show()
    else hopF:Hide() end
    if m.mini then
      mini.bagA = f >= 1 and 1 or 0
      mini.strapK = eOut(clamp((u - 0.7) / 0.3))
    elseif gg > 0 then
      local k0 = min(g.mw * 1.8 * 1.6 / g.fw, g.mh * 1.8 * 1.6 / g.fh)
      PlacePack(g.fx, g.fy, k0 + (1 - k0) * eBack(gg), g)
      pack.motA = clamp(gg / 0.2)
    else pack.motA = 0 end
  end
  if pr >= 1 then MotEnd() end
end

local function StartMot(to, toMini, after)
  if mot then MotEnd() end
  if (to == "open" or to == "close") and L.f then L.f:Hide(); L.min = false end -- (opening or closing the pack puts the ledger away)
  Natural()
  -- both forms laid out at their spots (shown; what isn't in the motion yet is invisible), so they can be measured
  pack.motA = (to == "appear" or to == "open" or (to == "close" and toMini)) and 0 or 1
  pack.cover.f = 0
  mini.bagA, mini.strapK = 0, 0
  if to == "close" and toMini then mini.bagA, mini.strapK = 1, 1 end
  peekOn = false
  pack:Show(); mini:Show()
  Mouse(false)
  Draw(pack, 0); DrawMini(mini, 0)
  local g = Geo()
  local m = { to = to, mini = toMini, t0 = GetTime(), d = MOTD[to], g = g, after = after }
  mot = m
  if to == "close" then closing = true end
  if not g then MotEnd() return end -- (nothing to measure: straight to the end)
  if to == "min" then Snd("Min", 0.34 * MOTD.min, m)
  elseif to == "open" then Snd("Open", 0.5 * MOTD.open, m)
  elseif to == "appear" then Snd("Appear", 0.55 * MOTD.appear, m)
  else Snd("Close", 0.25 * MOTD.close, m) end
  motF:Show()
  MotStep()
end

-- a motion still playing ends at once (its close's after runs) before anything reads the session
local function Settle() if mot then MotEnd() end end

function Appear()
  if not pack then return end
  Settle()
  if Shown() then return end
  if not ses.start then ses.start = GetTime() end
  if ses.min == nil then ses.min = S().packStartMin and true or false end
  StartMot("appear", ses.min)
end

function Close(after)
  if pack then Settle() end
  if not Shown() then if after then after() end return end
  StartMot("close", ses.min, after)
end

local function Minimize() if Shown() and not mot and not ses.min then StartMot("min", true) end end
local function Maximize() if Shown() and not mot and ses.min then StartMot("open", false) end end

---------------------------------------------------------------------------
-- The field ledger, the recap (loot-window.html drawLedger, round 408): the chart pin opens it. The open pack tucks
-- away first (the minimize motion), then a leather notebook drops out under the strap and its cover opens; the left
-- page holds the numbers in ink (gold per hour and your best, the worth, the pace: those two after 10 minutes), the
-- right page the finds and the most gathered as an inked skyline whose columns rise as it opens. End session as a
-- red ink stamp. Closing it brings the pack back if it tucked it away. Units as the page's (344 x 224), y down.
---------------------------------------------------------------------------
local LW, LH = 344, 224
local INK = { 0.18, 0.133, 0.078 }
local RED = { 0.659, 0.157, 0.11 }
local function LRY(k) return 27 + 15 * k end
local function ByQ(a, b) return a.q > b.q end
local function ByN(a, b) return a.n > b.n end
-- a line's look (size, faded or not), set only when it changes
local function Look(f, size, faded)
  if f._s == size and f._f == faded then return end
  f._s, f._f = size, faded
  f:SetFont(FRIZ, size, ""); f:SetTextColor(INK[1], INK[2], INK[3], faded and 0.6 or 1)
end

local function SndNow(name) if not S().noPackSound then ns:PlayGatherFx("PackSnd" .. name) end end

-- the session's numbers (the page's rStats)
local function Stats(now)
  local st = L.st or {}; L.st = st
  local mins = ses.start and max(1, floor((now - ses.start) / 60 + 0.5)) or 1
  -- (per hour over at least 5 minutes: a session's first minutes would swing wildly; after that it moves slowly)
  local hours = max(5 / 60, ses.start and (now - ses.start) / 3600 or 0)
  local auc, ven, total = 0, 0, 0
  for _, it in ipairs(itemList) do auc = auc + it.n * ItemPrice(it); ven = ven + it.n * it.vprice; total = total + it.n end
  st.mins, st.auc, st.ven = mins, auc, ven
  st.g, st.pace = floor(auc / hours + 0.5), floor(total / hours + 0.5)
  st.early = not ses.start or now - ses.start < 600
  local a = _G.Auctionator
  st.ah = S().packWorth ~= "vendor" and ((a and a.API and a.API.v1) or _G.TSM_API) and true or false
  return st
end

-- a gather counted: past 10 minutes, a gold per hour above your best is the new best ("New best!" once a session)
function L.CheckBest()
  local now = GetTime()
  if not (ses.valid and ses.start) or now - ses.start < 600 then return end
  local g = Stats(now).g
  if not ns.db.packBest or ses.bestFirst then -- (the first session sets it: nothing to beat yet)
    ses.bestFirst = true; ns.db.packBest = max(ns.db.packBest or 0, g) return
  end
  if g > ns.db.packBest then
    ns.db.packBest = g
    if not ses.bestBeaten then ses.bestBeaten = true; SndNow("Best") end
  end
end

-- ink on the page: no shadow
local function Ink(parent, size, c, a)
  local f = parent:CreateFontString(nil, "OVERLAY")
  f:SetFont(FRIZ, size, "")
  f:SetTextColor(c[1], c[2], c[3], a or 1)
  f:SetJustifyH("LEFT")
  return f
end
local function Put(f, x, y, text, point)
  if f._t ~= text then f._t = text; f:SetText(text) end
  f:ClearAllPoints(); f:SetPoint(point or "LEFT", L.f, "TOPLEFT", x, -y); f:Show()
end
-- a 1-unit outline of four boxes
local function Frame4(parent, layer, sub, r, g, b, a)
  local o = {}
  for i = 1, 4 do o[i] = Box(parent, layer, sub, r, g, b, a) end
  return o
end
local function Outline(o, parent, x, y, w, h, t)
  At(o[1], parent, x, y, w, t); At(o[2], parent, x, y + h - t, w, t)
  At(o[3], parent, x, y, t, h); At(o[4], parent, x + w - t, y, t, h)
  for i = 1, 4 do o[i]:Show() end
end

local function LedgerDraw(f, dt)
  local now = GetTime()
  local tt = now - L.t0
  local live = tt >= 0 and not awayOn and not mot -- (clicks only while it's seen: not while the pack tucks away, nor in a fight)
  if L.live ~= live then L.live = live; f:EnableMouse(live); L.endB:EnableMouse(live); L.xB:EnableMouse(live) end
  if tt < 0 then f:SetAlpha(0) return end
  local st = Stats(now)
  local sx = LW / 2
  local drop, open, ca = eOut(clamp(tt / 0.28)), sstep(clamp((tt - 0.22) / 0.34)), clamp((tt - 0.52) / 0.3)
  f:ClearAllPoints(); f:SetPoint("TOPRIGHT", mini, "TOPRIGHT", -4, -(LY + 16) + (1 - drop) * 26) -- (under the strap, its right end)
  f:SetAlpha(clamp(tt / 0.12))
  -- the back cover and the right page (ruled), the ribbon
  Place(L.shR, sx - 4 + 3, 5, LW / 2 + 4, LH); Place(L.coverR, sx - 4, 0, LW / 2 + 4, LH)
  local RPx, RPw = sx + 2, LW / 2 - 10
  Place(L.pageR, RPx, 6, RPw, LH - 12)
  for i, b in ipairs(L.rulesR) do At(b, f, RPx + 8, 36 + (i - 1) * 15, RPw - 16, 1) end
  At(L.ribbon, f, RPx + RPw - 44, -3, 7, 30 * max(0.2, open))
  -- the cover: the front folds back to the spine, then the left cover and page unfold from it
  if open < 0.5 then
    local k = 1 - 2 * open
    At(L.front, f, sx - 2, 0, max(0.01, (LW / 2 + 2) * k), LH); L.front:Show()
    L.frontT:SetAlpha(k); Put(L.frontT, sx + LW / 4 * k, LH / 2, "Harvest", "CENTER")
    for _, t in ipairs(L.coverL.t) do t:Hide() end
    for _, t in ipairs(L.shL.t) do t:Hide() end
    for _, t in ipairs(L.pageL.t) do t:Hide() end
    for _, b in ipairs(L.rulesL) do b:Hide() end
  else
    local k = 2 * open - 1
    L.front:Hide(); L.frontT:Hide()
    local cw = (LW / 2 + 4) * k
    Place(L.shL, sx - (LW / 2) * k + 3, 5, max(1, cw), LH); Place(L.coverL, sx - (LW / 2) * k, 0, max(1, cw), LH)
    local pw = (LW / 2 - 10) * k
    Place(L.pageL, sx - (LW / 2 - 8) * k, 6, max(1, pw), LH - 12)
    for i, b in ipairs(L.rulesL) do At(b, f, sx - (LW / 2 - 8) * k + 8 * k, 36 + (i - 1) * 15, max(0.01, pw - 16 * k), 1); b:Show() end
    for _, t in ipairs(L.coverL.t) do t:Show() end
    for _, t in ipairs(L.shL.t) do t:Show() end
    for _, t in ipairs(L.pageL.t) do t:Show() end
  end
  At(L.spine, f, sx - 1, 6, 2, LH - 12)
  -- the ink, once it's open
  L.ink:SetAlpha(ca)
  if ca <= 0 then return end
  local lx = 20
  Put(L.title, lx, 18, "Harvest · " .. TimeText(st.mins))
  Put(L.gphL, lx, LRY(1), "Gold per hour")
  -- (from the start, the user 2026-12-03; only the best waits for 10 minutes, so a lucky first minute sets no record)
  -- (the shown numbers ease toward the rates, so a gather or a pause never makes them jump)
  local e = min(1, (dt or 0) * 3)
  L.gV = L.gV and L.gV + (st.g - L.gV) * e or st.g
  L.pV = L.pV and L.pV + (st.pace - L.pV) * e or st.pace
  Put(L.gph, lx, LRY(2), Money(floor(L.gV / 100 + 0.5) * 100)); Look(L.gph, 13, false)
  if ses.bestBeaten then
    Put(L.best, lx, LRY(3), "New best!"); L.best:SetTextColor(RED[1], RED[2], RED[3])
  elseif (ns.db.packBest or 0) > 0 then
    Put(L.best, lx, LRY(3), "best  " .. Money(ns.db.packBest)); L.best:SetTextColor(INK[1], INK[2], INK[3], 0.6)
  else L.best:Hide() end
  Put(L.worthL, lx, LRY(4), "Worth")
  Put(L.worth, lx, LRY(5), Money(st.auc))
  if st.ah then Put(L.ven, lx, LRY(6), "vendor  " .. Money(st.ven)) else L.ven:Hide() end
  Put(L.paceL, lx, LRY(7), "Pace")
  Put(L.pace, lx, LRY(8), floor(L.pV + 0.5) .. " gathers / hour"); Look(L.pace, 11, false)
  local eb = L.endB
  eb:ClearAllPoints(); eb:SetPoint("TOPLEFT", f, "TOPLEFT", lx, -(LH - 36))
  eb.fill:SetAlpha(eb:IsMouseOver() and 0.12 or 0)
  -- the right page: the finds, then the most gathered
  local rx = RPx + 12
  Put(L.findsL, rx, 18, "Finds")
  wipe(L.finds); wipe(L.top)
  for _, it in ipairs(itemList) do if it.n > 0 then if it.q >= 2 then L.finds[#L.finds + 1] = it else L.top[#L.top + 1] = it end end end
  table.sort(L.finds, ByQ)
  if #L.finds == 0 then Put(L.none, rx, LRY(1), "none yet") else L.none:Hide() end
  for i = 1, 2 do
    local r, it = L.findRows[i], L.finds[i]
    if it then
      At(r.icon, f, rx + 7 - 6.5, LRY(i) - 6.5, 13, 13); r.icon:SetTexture(it.d.icon); r.icon:Show()
      Outline(r.frame, f, rx + 7 - 8, LRY(i) - 8, 16, 16, 1.6)
      Put(r.name, rx + 19, LRY(i), (it.d.name or "?") .. (it.n > 1 and (" ×" .. it.n) or ""))
    else r.icon:Hide(); r.name:Hide(); for k = 1, 4 do r.frame[k]:Hide() end end
  end
  if #L.finds > 2 then Put(L.more, rx + RPw - 26, LRY(2), "+" .. (#L.finds - 2) .. " more", "RIGHT") else L.more:Hide() end
  Put(L.mostL, rx, LRY(3.4), "Most gathered")
  -- the skyline: a column per item (top 7, grouped by profession), the count above, the icon under the ground line
  table.sort(L.top, ByN)
  wipe(L.cols)
  for _, p in ipairs(ORDER) do for _, it in ipairs(L.top) do if it.prof == p and #L.cols < 7 then L.cols[#L.cols + 1] = it end end end
  local gy, top = LH - 34, LRY(4.6)
  local cw, gap, pg = 14, 5, 9
  local np, lastP, maxN = 0, nil, 1
  for _, it in ipairs(L.cols) do if it.prof ~= lastP then np = np + 1; lastP = it.prof end; maxN = max(maxN, it.n) end
  local tot = #L.cols * (cw + gap) - gap + max(0, np - 1) * pg
  At(L.ground, f, rx, gy - 0.1, RPw - 24, 1.2)
  local cx = rx + (RPw - 24 - tot) / 2
  lastP = nil
  for i = 1, 7 do
    local c, it = L.colW[i], L.cols[i]
    if it then
      if lastP and it.prof ~= lastP then cx = cx + pg end
      lastP = it.prof
      local u = clamp(ca * 1.6 - (i - 1) * 0.08)
      local hg = max(2, (gy - top - 12) * it.n / maxN * eOut(u))
      At(c.fill, f, cx, gy - hg, cw, hg); c.fill:Show()
      Outline(c.line, f, cx, gy - hg, cw, hg, 1)
      local col = PROF[it.prof][2]
      c.cap:SetVertexColor(col[1], col[2], col[3]); At(c.cap, f, cx + 1, gy - hg + 1, cw - 2, 2); c.cap:Show()
      c.n:SetAlpha(u); Put(c.n, cx + cw / 2, gy - hg - 6, tostring(it.n), "CENTER")
      c.icon:SetTexture(it.d.icon); c.icon:SetAlpha(u); At(c.icon, f, cx + cw / 2 - 6, gy + 10 - 6, 12, 12); c.icon:Show()
      cx = cx + cw + gap
    else
      c.fill:Hide(); c.cap:Hide(); c.n:Hide(); c.icon:Hide(); for k = 1, 4 do c.line[k]:Hide() end
    end
  end
  -- the close mark: ink on the page, red on hover
  local xb = L.xB
  local hc = xb:IsMouseOver() and RED or INK
  for _, l in ipairs(xb.l) do l:SetColorTexture(hc[1], hc[2], hc[3], xb:IsMouseOver() and 1 or 0.6) end
end

function L.Close()
  if not L.f:IsShown() then return end
  L.f:Hide()
  if L.min then L.min = false; if ses.min then Maximize() end end
end

function L.Toggle()
  if L.f:IsShown() then L.Close() return end
  if #itemList == 0 then return end
  local d = 0
  if not ses.min and Shown() and not mot then Minimize(); L.min = true; d = 0.85 end
  L.t0 = GetTime() + d
  L.gV, L.pV = nil, nil -- (opening shows the rates as they are)
  L.f:SetAlpha(0); L.f:Show()
  local my = L.t0
  C_Timer.After(d + 0.3, function() if L.f:IsShown() and L.t0 == my then SndNow("Ledger") end end)
end

local function EndFromLedger()
  L.min = false; L.f:Hide()
  SndNow("End")
  Pack.End()
end

function L.Create()
  local f = CreateFrame("Frame", nil, mini)
  f:SetSize(LW, LH)
  f:SetFrameLevel(mini:GetFrameLevel() + 12)
  f:EnableMouse(true) -- (the book takes its clicks)
  f:Hide()
  L.f, L.finds, L.top, L.cols = f, {}, {}, {}
  L.shR = Slice(f, MEDIA .. "PackLCover.tga", "BACKGROUND", 0, 64, 64, 10, 10); Tint(L.shR, 0, 0, 0, 0.4)
  L.coverR = Slice(f, MEDIA .. "PackLCover.tga", "BACKGROUND", 1, 64, 64, 10, 10)
  L.pageR = Slice(f, MEDIA .. "PackLPaper.tga", "BORDER", 0, 64, 64, 4, 4)
  L.shL = Slice(f, MEDIA .. "PackLCover.tga", "BACKGROUND", 2, 64, 64, 10, 10); Tint(L.shL, 0, 0, 0, 0.4)
  L.coverL = Slice(f, MEDIA .. "PackLCover.tga", "BACKGROUND", 3, 64, 64, 10, 10)
  L.pageL = Slice(f, MEDIA .. "PackLPaper.tga", "BORDER", 1, 64, 64, 4, 4)
  L.rulesR, L.rulesL = {}, {}
  for _ = 36, LH - 13, 15 do -- (the ruled lines: from 30 down the page, which starts 6 down)
    L.rulesR[#L.rulesR + 1] = Box(f, "BORDER", 2, 120 / 255, 90 / 255, 50 / 255, 0.13)
    L.rulesL[#L.rulesL + 1] = Box(f, "BORDER", 2, 120 / 255, 90 / 255, 50 / 255, 0.13)
  end
  L.ribbon = Box(f, "ARTWORK", 0, RED[1], RED[2], RED[3])
  L.spine = Box(f, "ARTWORK", 1, 40 / 255, 26 / 255, 12 / 255, 0.5)
  L.front = f:CreateTexture(nil, "ARTWORK", nil, 2); L.front:SetTexture(MEDIA .. "PackLFront.tga"); L.front:SetTexCoord(0, 176 / 226, 0, 1)
  L.frontT = Ink(f, 17, { 1, 0.925, 0.784 }, 0.75)
  -- the ink: its own frame, so it fades in as one
  local k = CreateFrame("Frame", nil, f)
  k:SetAllPoints(f); k:SetFrameLevel(f:GetFrameLevel() + 1)
  L.ink = k
  L.title = Ink(k, 12, INK)
  L.gphL = Ink(k, 10, INK, 0.6); L.gph = Ink(k, 13, INK); L.best = Ink(k, 10, INK)
  L.worthL = Ink(k, 10, INK, 0.6); L.worth = Ink(k, 12, INK); L.ven = Ink(k, 10, INK, 0.6)
  L.paceL = Ink(k, 10, INK, 0.6); L.pace = Ink(k, 11, INK)
  L.findsL = Ink(k, 12, INK); L.none = Ink(k, 10, INK, 0.6); L.more = Ink(k, 10, INK, 0.6); L.mostL = Ink(k, 11, INK)
  L.findRows = {}
  for i = 1, 2 do
    local r = { icon = k:CreateTexture(nil, "ARTWORK"), frame = Frame4(k, "ARTWORK", 1, 1, 0.82, 0), name = Ink(k, 10, INK) }
    r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    r.name:SetWidth(LW / 2 - 50); r.name:SetWordWrap(false)
    L.findRows[i] = r
  end
  L.ground = Box(k, "ARTWORK", 0, INK[1], INK[2], INK[3])
  L.colW = {}
  for i = 1, 7 do
    local c = { fill = Box(k, "ARTWORK", 0, 46 / 255, 34 / 255, 20 / 255, 0.14), line = Frame4(k, "ARTWORK", 1, INK[1], INK[2], INK[3]),
      cap = Box(k, "ARTWORK", 2, 1, 1, 1), n = Ink(k, 9, INK), icon = k:CreateTexture(nil, "ARTWORK", nil, 3) }
    c.n:SetJustifyH("CENTER")
    c.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    L.colW[i] = c
  end
  -- End session: a red ink stamp
  local eb = CreateFrame("Button", nil, k)
  eb:SetSize(92, 21)
  eb.fill = eb:CreateTexture(nil, "BACKGROUND"); eb.fill:SetAllPoints(); eb.fill:SetColorTexture(RED[1], RED[2], RED[3]); eb.fill:SetAlpha(0)
  local o = Frame4(eb, "ARTWORK", 0, RED[1], RED[2], RED[3])
  At(o[1], eb, 0, 0, 92, 1.4); At(o[2], eb, 0, 21 - 1.4, 92, 1.4); At(o[3], eb, 0, 0, 1.4, 21); At(o[4], eb, 92 - 1.4, 0, 1.4, 21)
  local lb = Ink(eb, 11, RED); lb:SetPoint("CENTER", 0, 0.5); lb:SetText("End session")
  eb:SetScript("OnClick", EndFromLedger)
  L.endB = eb
  -- the close mark
  local xb = CreateFrame("Button", nil, k)
  xb:SetSize(20, 20); xb:SetPoint("CENTER", f, "TOPLEFT", LW - 18, -16)
  xb.l = { xb:CreateLine(nil, "ARTWORK"), xb:CreateLine(nil, "ARTWORK") }
  xb.l[1]:SetStartPoint("CENTER", xb, -3.5, 3.5); xb.l[1]:SetEndPoint("CENTER", xb, 3.5, -3.5)
  xb.l[2]:SetStartPoint("CENTER", xb, 3.5, 3.5); xb.l[2]:SetEndPoint("CENTER", xb, -3.5, -3.5)
  for _, l in ipairs(xb.l) do l:SetThickness(1.6) end
  xb:SetScript("OnClick", function() L.Close() end)
  L.xB = xb
  f:SetScript("OnUpdate", LedgerDraw)
end

---------------------------------------------------------------------------
-- Gathers: a gather starts (Expect), its pieces fly (RowFor), each lands (CountIn)
---------------------------------------------------------------------------
-- A gather began (Gather.lua ns.Gathered, once per item): it counts toward the session; its pocket exists
-- from now on so the pieces have somewhere to fly
function Pack.Expect(d, k, id, test)
  if not Pack.On() or not d or not d.name then return end
  if closing then Settle() end -- (a gather during a close: the close finishes first, then the gather counts)
  if not test then ClearTests() end
  local now = GetTime()
  if not begun[id] then
    begun[id] = true
    ses.last = now
    if test then
      if not ses.valid then ses.valid, ses.testOnly = true, true end -- (a test shows the pack at once, above the settings window)
      ses.hidden = false -- (even after you closed it)
      pack:SetFrameStrata("FULLSCREEN_DIALOG"); mini:SetFrameStrata("FULLSCREEN_DIALOG")
    else
      pack:SetFrameStrata("MEDIUM"); mini:SetFrameStrata("MEDIUM")
      local win = (S().packMins or 10) * 60
      ses.times[#ses.times + 1] = now
      while ses.times[1] and now - ses.times[1] > win do table.remove(ses.times, 1) end
      if not ses.valid and not S().noPackAuto and #ses.times >= (S().packN or 5) then ses.valid = true; ses.start = ses.times[1] end
    end
  end
  Item(d, k)
  if ses.valid and not ses.hidden and not Shown() then Appear() end
end

-- Where a piece flies: its pocket's mouth (only while the pack is up)
local function RowFor(key, piece)
  local it = items[key]
  if not it or not Shown() or awayV > 0.5 then return nil end
  local s = Prof(it.prof)
  local now = GetTime()
  if s.fT ~= now then s.fPrev = s.fCur; s.fCur = 0; s.fT = now; wipe(s.seen) end
  if not piece then s.fCur = s.fCur + 1 elseif not s.seen[piece] then s.seen[piece] = true; s.fCur = s.fCur + 1 end -- (a piece asks several times a frame: count it once)
  if ses.min and not (mot and mot.to == "open") then
    for _, g in ipairs(mTags) do if g.p == it.prof then return g.target end end
  else
    for _, q in ipairs(pockets) do if q.p == it.prof then return q.target end end
  end
  return nil
end

-- A piece landed: the item counts; in the pack it's caught, else it shows as a silent Picked up row
local function Arrive(it, add)
  local s = Prof(it.prof)
  local now = GetTime()
  it.catchT = now
  s.lastIn = now
  local r = s.run
  if not r or r.ended then r = { n = 0 }; s.run = r end
  r.n = r.n + 1; r.last = now; r.ended = false
  local others = max(s.fPrev, s.fT == now and s.fCur or 0) - 1
  if not r.hold and others > 0 and now - s.fT < 0.1 then r.hold = true; r.from = s.total - add end
  if ses.min then -- the little pack (1+2+4 mix): the tag swings (a small swing while it's held open), a coin flips into the purse
    s.sw = { t = now, dir = s.sw and -s.sw.dir or 1, a = r.hold and 0.4 or 1 }
    if not r.hold then
      mCoins[#mCoins + 1] = { p = it.prof, t = now + 0.25 }
      for _ = 1, 6 do mDust[#mDust + 1] = { x = (s.tagX or 0) + (s.tagW or 22) * (0.15 + math.random() * 0.7), y = (s.tagY or LY - 11) + 2, t = now + 0.1, vx = math.random() * 2 - 1, vy = -math.random() * 0.9 - 0.2 } end
    end
    return
  end
  bulgeAt = now - 0.25
  if r.hold then s.puff = now + 0.04
  else
    s.puff = now + 0.08; s.rollFrom = s.total - add; s.roll = now + 0.06
    for _ = 1, 7 do dust[#dust + 1] = { p = it.prof, t = now + 0.06, x = 0.2 + math.random() * 0.6, vx = math.random() * 2 - 1, vy = -math.random() * 0.8 - 0.2 } end
  end
end

local function CountIn(d, add, test, k)
  if not d or not d.name or add <= 0 then return end
  if not Pack.On() then -- (the loot window is off: gathers list as quiet Picked up rows)
    if ns.PickedUp then local f = {}; for key, v in pairs(d) do f[key] = v end; f.count, f.silent = add, true; Quiet(f) end
    return
  end
  local it = Item(d, k)
  it.n = it.n + add
  Prof(it.prof).total = Prof(it.prof).total + add
  if test then it.test = it.test + add; testN = testN + add end
  ses.last = GetTime()
  if not test then L.CheckBest() end
  if Shown() then
    if awayV < 0.5 then Arrive(it, add) end
  elseif ns.PickedUp then -- (not a session yet, or hidden by you): a quiet Picked up row
    local f = {}
    for key, v in pairs(d) do f[key] = v end
    f.count, f.silent = add, true
    Quiet(f)
  end
end

-- the moments (GatherHerb.lua, GatherDraw.lua) fly their pieces through this
ns.GatherApi = { RowFor = RowFor, CountIn = CountIn, Held = function() return mot ~= nil and mot.to ~= "close" end } -- (Held: the pack is moving, pieces wait in the air)

---------------------------------------------------------------------------
-- Showing, hiding, ending (the X pin, the minimap button, the addon menu)
---------------------------------------------------------------------------
function Pack.ShowHide()
  if not Pack.On() or not pack then return end
  Settle()
  if Shown() then ses.hidden = true; Close()
  else
    ses.hidden, ses.valid = false, true -- (shown by you: before the session rule too)
    Appear()
  end
end

function Pack.End()
  Close(Reset)
end

-- the session ends after some minutes without gathering
local function Tick()
  for _, it in ipairs(itemList) do RefreshPrices(it) end
  local idle = ses.last > 0 and GetTime() - ses.last or 0
  if ses.valid and idle > (S().packEnd or 15) * 60 then Pack.End()
  elseif not ses.valid and not Shown() and idle > (S().packMins or 10) * 60 then Reset() end -- (a few gathers long ago: not a session)
end

---------------------------------------------------------------------------
-- The minimap button: the addon's own icon on the minimap's rim (drag to move it around)
---------------------------------------------------------------------------
local function MinimapPos()
  local a = math.rad(S().mmAngle or 200)
  local r = (Minimap:GetWidth() / 2) + 10
  mm:ClearAllPoints()
  mm:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * r, math.sin(a) * r)
end
local function Click(button)
  if IsControlKeyDown() and ns.News then ns.News.Reopen()
  elseif button == "RightButton" and IsShiftKeyDown() then Pack.End()
  elseif button == "RightButton" then Pack.ShowHide()
  else ns:OpenSettings() end
end
Pack.Click = Click
local function CreateMinimapButton()
  if mm or not Minimap then return end
  mm = CreateFrame("Button", nil, Minimap)
  mm:SetSize(31, 31)
  mm:SetFrameStrata("MEDIUM")
  mm:SetFrameLevel(8)
  mm:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  mm:RegisterForDrag("LeftButton")
  mm:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
  local bg = mm:CreateTexture(nil, "BACKGROUND")
  bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
  bg:SetSize(20, 20); bg:SetPoint("TOPLEFT", 7, -5)
  local icon = mm:CreateTexture(nil, "ARTWORK")
  icon:SetTexture("Interface\\Icons\\INV_Misc_Bag_10_Green")
  icon:SetSize(17, 17); icon:SetPoint("CENTER", mm, "TOPLEFT", 15.5, -14.5); mm.icon = icon -- (centred: it pulses as the little pack hops out)
  icon:SetTexCoord(0.05, 0.95, 0.05, 0.95)
  local border = mm:CreateTexture(nil, "OVERLAY")
  border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
  border:SetSize(53, 53); border:SetPoint("TOPLEFT")
  mm:SetScript("OnClick", function(_, button) Click(button) end)
  mm:SetScript("OnDragStart", function(self)
    self:SetScript("OnUpdate", function()
      local cx, cy = Minimap:GetCenter()
      local x, y = GetCursorPosition()
      local s = Minimap:GetEffectiveScale()
      S().mmAngle = math.deg(math.atan2(y / s - cy, x / s - cx))
      MinimapPos()
    end)
  end)
  mm:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
  mm:SetScript("OnEnter", function(self)
    local tip = ns.Tooltip()
    tip:SetOwner(self, "ANCHOR_LEFT")
    tip:AddLine("Dopamine Loot", 1, 0.83, 0.42)
    tip:AddLine("Left-click: settings", 1, 1, 1)
    tip:AddLine("Right-click: show or hide the loot window", 1, 1, 1)
    tip:AddLine("Shift-right-click: end the gathering session", 1, 1, 1)
    if ns.WHATS_NEW then
      local new = mm.news and mm.news:IsShown()
      tip:AddLine("Ctrl-click: what's new in " .. ns.WHATS_NEW[1].version, 1, new and 0.88 or 1, new and 0.54 or 1)
    end
    tip:Show()
  end)
  mm:SetScript("OnLeave", function(self) if ns.Tooltip():IsOwned(self) then ns.Tooltip():Hide() end end)
  MinimapPos()
end
function Pack.MinimapButton() return mm and mm:IsVisible() and mm or nil end
-- It glows a little until the What's new window has been closed once
local glowing
local function Glow()
  if not mm then return end
  if glowing and not mm.news then
    local f = CreateFrame("Frame", nil, mm)
    f:SetAllPoints()
    local t = f:CreateTexture(nil, "OVERLAY", nil, 7)
    t:SetTexture("Interface\\AddOns\\DopamineLoot\\Media\\Glow")
    t:SetBlendMode("ADD")
    t:SetVertexColor(1, 0.8, 0.4)
    t:SetSize(62, 62)
    t:SetPoint("CENTER", mm, "TOPLEFT", 15.5, -14.5)
    f:SetScript("OnUpdate", function() t:SetAlpha(0.5 + 0.3 * math.sin(GetTime() * 2.1)) end)
    mm.news = f
  end
  if mm.news then mm.news:SetShown(glowing) end
end
function Pack.GlowButton(on) glowing = on and true or false; Glow() end
function Pack.SyncMinimap()
  if S().noMinimap then if mm then mm:Hide() end return end
  CreateMinimapButton()
  Glow()
  if mm then mm:Show() end
end

---------------------------------------------------------------------------
-- Setup
---------------------------------------------------------------------------
local feedH = 0
function Anchor(h) -- (a motion places the pack itself; it comes back here when the motion ends)
  if h then feedH = h end
  local col = ns.LootColumn
  if not (pack and col) or mot then return end
  local y = -(feedH > 0 and feedH + 8 or 0)
  pack:ClearAllPoints()
  -- the body's right edge on the loot column's right (the frame keeps 30 on each side for the tools)
  pack:SetPoint("TOPRIGHT", col, "TOPRIGHT", PX, y)
  if mini then mini:ClearAllPoints(); mini:SetPoint("TOPRIGHT", col, "TOPRIGHT", 0, y) end
end

-- the pewter pins (round 395): the symbol carved in, a gem that glints on hover
local function Pin(list, parent, kind, onClick)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(20, 20)
  b.kind = kind
  b.file, b.fileH = MEDIA .. "PackPin" .. kind .. ".tga", MEDIA .. "PackPin" .. kind .. "H.tga"
  b.tex = b:CreateTexture(nil, "ARTWORK")
  b.tex:SetPoint("CENTER")
  b.tex:SetSize(24, 24)
  b:SetScript("OnClick", function(self) self.pressT = GetTime(); onClick() end)
  list[#list + 1] = b
  return b
end

-- dragging either form moves the loot column (saved like "Move frames")
local function Draggable(f)
  f:EnableMouse(true)
  f:SetMovable(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", function()
    local col = ns.LootColumn
    if col and not InCombatLockdown() and not mot then col:SetMovable(true); col:StartMoving() end
  end)
  f:SetScript("OnDragStop", function()
    local col = ns.LootColumn
    if not col then return end
    col:StopMovingOrSizing()
    local x, y = col:GetRight(), col:GetTop()
    if x then
      local k = col:GetEffectiveScale() / UIParent:GetEffectiveScale()
      ns.settings.pos = ns.settings.pos or {}
      ns.settings.pos.tally = { "TOPRIGHT", floor(x * k - UIParent:GetRight() + 0.5), floor(y * k - UIParent:GetTop() + 0.5) }
    end
    ns.Mover.Apply("tally")
  end)
end

local function CreateMini()
  mini = CreateFrame("Frame", "DopamineLootPackMini", UIParent)
  mini:SetFrameStrata("MEDIUM")
  mini:SetSize(200, LY + 30)
  mini:SetClampedToScreen(true)
  mini:Hide()
  mini.scaleV = S().packScale or 1
  mini:SetScale(mini.scaleV)
  mBag = mini:CreateTexture(nil, "ARTWORK", nil, 0)
  mBag:SetTexture(MEDIA .. "PackMBag.tga"); mBag._f = "PackMBag"
  -- the strap and everything on it, in a clip (the minimize unrolls it)
  strapClip = CreateFrame("Frame", nil, mini)
  strapClip:SetClipsChildren(true)
  strapClip:SetFrameLevel(mini:GetFrameLevel() + 1)
  mStrap = Slice(strapClip, MEDIA .. "PackMStrap.tga", "BACKGROUND", 0, 64, 22, 8)
  mStrap.p = mini -- (clipped by strapClip, placed in the little pack's units like the rest)
  mStitch = {}
  for i = 1, 2 do
    local t = strapClip:CreateTexture(nil, "BACKGROUND", nil, 1)
    t:SetTexture(MEDIA .. "PackMStitch.tga", "REPEAT", "CLAMP")
    t:SetAlpha(0.3)
    mStitch[i] = t
  end
  mPurse = strapClip:CreateTexture(nil, "ARTWORK", nil, 0); mPurse:SetTexture(MEDIA .. "PackMPurse.tga")
  mWatch = strapClip:CreateTexture(nil, "ARTWORK", nil, 0); mWatch:SetTexture(MEDIA .. "PackMWatch.tga")
  mHand = strapClip:CreateLine(nil, "ARTWORK", nil, 1); mHand:SetColorTexture(0.165, 0.118, 0.063)
  mWorth = Font(strapClip, 13, "", 1, 0.957, 0.878)
  mTime = Font(strapClip, 11, "", 1, 0.957, 0.878)
  mTop = CreateFrame("Frame", nil, mini); mTop:SetAllPoints(mini); mTop:SetFrameLevel(mini:GetFrameLevel() + 7) -- (the pins: not in the clip, so nothing clips their clicks; they show once the strap is out)
  mPins = {}
  Pin(mPins, mTop, "Recap", function() L.Toggle() end)
  Pin(mPins, mTop, "Max", function() Maximize() end)
  Pin(mPins, mTop, "Close", function() Pack.ShowHide() end)
  -- the little pack: hover it (or click it) for all your loot
  mBagHit = CreateFrame("Button", nil, mini)
  mBagHit:SetFrameLevel(mini:GetFrameLevel() + 8)
  mBagHit:RegisterForDrag("LeftButton")
  mBagHit:SetScript("OnClick", function() peekOn = not peekOn end)
  mBagHit:SetScript("OnDragStart", function() local f = mini:GetScript("OnDragStart"); if f then f(mini) end end)
  mBagHit:SetScript("OnDragStop", function() local f = mini:GetScript("OnDragStop"); if f then f(mini) end end)
  peek = CreateFrame("Frame", nil, mini)
  peek:SetFrameLevel(mini:GetFrameLevel() + 10)
  peek:Hide()
  peek.bg = Slice(peek, MEDIA .. "PackMPanel.tga", "BACKGROUND", 0, 64, 64, 10, 10)
  peek.rows = {}
  for i = 1, 3 do
    local row = { cells = {} }
    row.bar = Box(peek, "ARTWORK", 0, 1, 1, 1)
    row.tot = Font(peek, 11, "", 1, 0.827, 0.416)
    for c = 1, 5 do
      local icon = peek:CreateTexture(nil, "ARTWORK", nil, 1)
      icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
      row.cells[c] = { icon = icon, n = Font(peek, 10, "", 1, 0.957, 0.878) }
    end
    peek.rows[i] = row
  end
  Draggable(mini)
  mini:SetScript("OnUpdate", DrawMini)
  -- the little pack hopping in and out of the minimap button (above everything while it flies)
  hopF = CreateFrame("Frame", nil, UIParent)
  hopF:SetFrameStrata("FULLSCREEN_DIALOG")
  hopF:SetAllPoints(UIParent)
  hopF:Hide()
  hopTex = hopF:CreateTexture(nil, "ARTWORK")
  hopTex:SetTexture(MEDIA .. "PackMBag.tga")
  motF = CreateFrame("Frame")
  motF:Hide()
  motF:SetScript("OnUpdate", MotStep)
end

local function Create()
  pack = CreateFrame("Frame", "DopamineLootPack", UIParent)
  pack:SetFrameStrata("MEDIUM")
  pack:SetSize(W, 160)
  pack:SetClampedToScreen(true)
  pack:SetHitRectInsets(PX, PX, 0, 0) -- (the side margins are room for the tools: they take no clicks)
  pack:Hide()
  pack.scaleV = S().packScale or 1
  pack:SetScale(pack.scaleV)
  shadow = Slice(pack, MEDIA .. "PackShape.tga", "BACKGROUND", 0, 64, 64, 22, 22)
  Tint(shadow, 0, 0, 0, 0.45)
  body = Slice(pack, MEDIA .. "PackNBody.tga", "BACKGROUND", 1, 64, 64, 22, 22)
  roll = Slice(pack, MEDIA .. "PackNRoll.tga", "BORDER", 0, 128, 24, 35, nil, 128, 32)
  -- the flap and its parts sit over the pockets (their own frame level: above the pocket flaps)
  local top = CreateFrame("Frame", nil, pack)
  top:SetAllPoints(pack)
  top:SetFrameLevel(pack:GetFrameLevel() + 4)
  bits.cstrap = top:CreateTexture(nil, "BORDER"); bits.cstrap:SetTexture(MEDIA .. "PackNCStrap.tga"); bits.cstrap:SetTexCoord(0, 1, 0, 1)
  flap = Slice(top, MEDIA .. "PackNFlap.tga", "ARTWORK", 0, 236, 56, 18, nil, 256, 64)
  bits.label = Slice(top, MEDIA .. "PackNLabel.tga", "ARTWORK", 1, 217, 24, 8, nil, 256, 32)
  for i = 1, 2 do bits.wrap[i] = top:CreateTexture(nil, "ARTWORK", nil, 2); bits.wrap[i]:SetTexture(MEDIA .. "PackNWrap.tga") end
  bits.ring1 = top:CreateTexture(nil, "OVERLAY", nil, 0); bits.ring1:SetTexture(MEDIA .. "PackNRing.tga")
  bits.ring2 = top:CreateTexture(nil, "OVERLAY", nil, 0); bits.ring2:SetTexture(MEDIA .. "PackNRing.tga")
  bits.cord = top:CreateLine(nil, "OVERLAY", nil, 1); bits.cord:SetColorTexture(0.784, 0.659, 0.471); bits.cord:SetThickness(1.2)
  bits.purse = top:CreateTexture(nil, "OVERLAY", nil, 2); bits.purse:SetTexture(MEDIA .. "PackMPurse.tga")
  bits.watch = top:CreateTexture(nil, "OVERLAY", nil, 2); bits.watch:SetTexture(MEDIA .. "PackNWatch.tga")
  bits.hand = top:CreateLine(nil, "OVERLAY", nil, 3); bits.hand:SetColorTexture(0.165, 0.118, 0.063); bits.hand:SetThickness(1)
  worth = Font(top, 14, "", 1, 0.957, 0.878)
  worth:SetPoint("LEFT", pack, "TOPLEFT", PX + 38, -(TOP + 33.5)) -- (on the label's middle line; DrawLabel's my)
  timeText = Font(top, 11, "", 1, 0.925, 0.784)
  timeText:SetAlpha(0.8)
  timeText:SetPoint("RIGHT", pack, "TOPLEFT", PX + PW - 16, -(TOP + 33.5))
  title = Font(top, 14, "", 1, 0.941, 0.847)
  title:SetText("Harvest")
  title:SetPoint("LEFT", pack, "TOPLEFT", PX + 12, -(TOP + 13))
  -- the pins, right of the title: minimize, close (the recap pin comes with the ledger)
  pins = {}
  Pin(pins, top, "Recap", function() L.Toggle() end):SetPoint("CENTER", pack, "TOPLEFT", PX + PW - 4 - 10 - 38, -(TOP + 13))
  Pin(pins, top, "Min", function() Minimize() end):SetPoint("CENTER", pack, "TOPLEFT", PX + PW - 4 - 10 - 19, -(TOP + 13))
  Pin(pins, top, "Close", function() Pack.ShowHide() end):SetPoint("CENTER", pack, "TOPLEFT", PX + PW - 4 - 10, -(TOP + 13))
  -- the big flap that swings down over the pockets as the pack minimizes, and its buckle (between the pockets and the flap)
  local cf = CreateFrame("Frame", nil, pack)
  cf:SetAllPoints(pack)
  cf:SetFrameLevel(pack:GetFrameLevel() + 3)
  cover = Slice(cf, MEDIA .. "PackMCover.tga", "ARTWORK", 0, 64, 64, 18, 18)
  pack.cover = { f = 0, bk = 0 }
  CreateTools()
  for _, t in ipairs(cover.t) do t:Hide() end
  cbk = { strap = Box(cf, "OVERLAY", 0, Hex("3a2414")) }
  for i = 1, 5 do cbk[i] = Box(cf, "OVERLAY", 1, Hex("c8c0b0")) end
  -- drag the pack by its flap or body to move the loot column
  Draggable(pack)
  pack:SetScript("OnUpdate", Draw)
  CreateMini()
  L.Create()
  Anchor(0)
end

-- The loot column's Picked up list tells its height (Feed.lua): the pack hangs under it
local feedHeight = ns.SetFeedHeight
function ns.SetFeedHeight(h)
  if feedHeight then feedHeight(h) end
  Anchor(h)
end

function Pack.SetScale(v) if pack and not mot then pack:SetScale(v or 1); mini:SetScale(v or 1) end end

-- a fight: the pack tucks away (back after); the setting can keep it up
local function SetAway(on)
  awayOn = on
  if not mot then Mouse(not on) end
end

ns.OnInit(function()
  Create()
  Pack.SyncMinimap()
  C_Timer.NewTicker(10, Tick)
  -- a fight: the pack tucks away (back after); the setting can keep it up
  local dis, en = ns.PLAYER_REGEN_DISABLED, ns.PLAYER_REGEN_ENABLED
  ns.PLAYER_REGEN_DISABLED = function(self, ...)
    if dis then dis(self, ...) end
    if pack and Shown() and not S().noPackCombat then SetAway(true) end
  end
  ns.PLAYER_REGEN_ENABLED = function(self, ...)
    if en then en(self, ...) end
    if pack and awayOn then SetAway(false) end
  end
  ns:RegisterEvents("PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED")
end)

---------------------------------------------------------------------------
-- The "Loot window" settings page (native)
---------------------------------------------------------------------------
local sub
local function CreatePage()
  local N = ns.Native
  local cat, layout = N.Page("Loot window", ns.settingsCategory)
  sub = cat
  N.Header(layout, "When")
  N.Toggle(cat, "noPackAuto", "Opens by itself",
    "The loot window opens on its own once you're really gathering (a session): after the number of gathers set below within the minutes set below. Before that, gathers show as Picked up rows. Off: it opens only from the minimap button (right-click).", true)
  N.Slider(cat, "packN", "Gathers for a session", 2, 15, 1, 5,
    "How many gathers within the minutes below make a gathering session (default 5).",
    function(v) return math.floor(v + 0.5) .. " gathers" end)
  N.Slider(cat, "packMins", "Within", 2, 30, 1, 10,
    "The minutes those gathers have to fall within (default 10).",
    function(v) return math.floor(v + 0.5) .. " min" end)
  N.Slider(cat, "packEnd", "Session ends after", 5, 60, 5, 15,
    "Minutes without gathering after which the session ends and the loot window closes (default 15). Shift-right-click the minimap button to end it yourself.",
    function(v) return math.floor(v + 0.5) .. " min" end)
  N.Toggle(cat, "noPackCombat", "Hide in combat",
    "The loot window tucks away when a fight starts and comes back after it.", true)
  N.Toggle(cat, "packStartMin", "Start minimized",
    "A new session's loot window opens as the little pack with its shoulder strap (a tag per pocket, the purse, the watch). The chevron pin switches between the two any time.")
  N.Header(layout, "Look")
  N.Toggle(cat, "noPackSound", "Window sounds",
    "Soft leather and wood taps when the loot window opens, closes, minimizes or opens up again. Items landing in it are always silent (the gather already played its sound).", true)
  N.Toggle(cat, "noPackTools", "Tools on the pack",
    "Your gathering tools hang on the open pack: the fishing rod lashed to its side, the pick, trowel or skinning knife on the other, each kicking when a catch of its profession lands. At night (game time) a lantern hangs under it. Only the professions you have.", true)
  N.Choice(cat, "packWorth", "Worth from", {
    { "auction", "Auction price (default)" }, { "vendor", "Vendor price" },
  }, "auction", "What the haul's worth is counted from. The auction price needs Auctionator or TradeSkillMaster; without one the vendor price is used.")
  N.Slider(cat, "packScale", "Size", 0.6, 1.6, 0.05, 1,
    "The loot window's size (default 100%).",
    function(v) return math.floor(v * 100 + 0.5) .. "%" end)
  N.Header(layout, "Extras")
  N.Button(layout, "Your best gold per hour", "Reset your best", function() ns.db.packBest = nil end,
    "Forgets this character's best gold per hour (the field ledger's \"best\", kept from your sessions of 10 minutes or more), so the next good session sets it anew.")
  N.Toggle(cat, "noMinimap", "Minimap button",
    "Dopamine Loot's button on the minimap: left-click opens these settings, right-click shows or hides the loot window, shift-right-click ends the gathering session. The addon menu entry stays either way.", true,
    function() Pack.SyncMinimap() end)
  N.Header(layout, "Try it")
  N.Button(layout, "The night lantern", "Test night", function()
    tl.nightUntil = GetTime() + 30
    ns.RunAction("testgather", ns.settings.testGather or "herb")
  end, "Opens the loot window with a test gather and lights the night lantern under it for 30 seconds, whatever the game time.")
end

function ns:OpenPack()
  if not sub then CreatePage() end
  Settings.OpenToCategory(sub:GetID())
end

ns.OnInit(function() C_Timer.After(0, function() if not sub then CreatePage() end end) end) -- (after Settings.lua made the main page: this one goes under it)
