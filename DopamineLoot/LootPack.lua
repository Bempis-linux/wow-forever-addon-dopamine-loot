-- Dopamine Loot loot window: the backpack (docs/mockups/loot-window.html, the locked design; notes in
-- docs/gathering.md "The loot window remaster" and plan.md 1.4.0 item 5). It replaces the harvest window.
--   The pack shows the now: one stitched pocket per profession (at most 3), each with its total and its top
--   items; a patch with what the haul is worth and how long you've been out; a flap with the title and pins.
--   A gather lands in its pocket: the pocket's flap flips open, catches it and snaps shut with a puff of dust,
--   the total rolls up (Pocket catch). While two or more of a pocket's items are in the air its flap stays
--   open, the number hidden; it snaps shut when the last one is in (Held-open flap). Catches make no sound.
--   The session rule: 5 gathers within 10 minutes make a session real and the pack appears holding them;
--   before that (and while you've hidden the pack) gathers go to the "Picked up" rows, silently, and are
--   still counted. The session ends after some minutes without gathering (or shift-right-click the
--   minimap button). The minimap button: left click settings, right click show/hide, shift-right end.
-- Built in increments: this one is the pack, its catches, the session and the minimap button. Still to
-- come: the minimized little pack + strap, the motions (flap and buckle, the hop out of the minimap
-- button), the tools and the night lantern, the sounds (leather + wood), the field ledger (recap).
local _, ns = ...

local MEDIA = "Interface\\AddOns\\DopamineLoot\\Media\\"
local WHITE = "Interface\\Buttons\\WHITE8X8"
local GLOW = MEDIA .. "Glow.tga"
local FRIZ = "Fonts\\FRIZQT__.TTF"
local GetInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local floor, max, min, sin, pi = math.floor, math.max, math.min, math.sin, math.pi

-- the mockup's numbers (BP.draw): the frame is 290 wide, the pack's body 230 from x 30 (room for the tools)
local W, PX, PW = 290, 30, 230
local TOP, FLAP_H = 18, 32
local PATCH_Y, PATCH_H = TOP + FLAP_H + 8, 28
local POCKET_Y = PATCH_Y + PATCH_H + 6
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

local function Prof(p)
  local s = profs[p]
  if not s then s = { seen = {}, total = 0, puff = -9, lastIn = -9, roll = -9, rollFrom = 0, fT = -9, fCur = 0, fPrev = 0, hl = 0 }; profs[p] = s end
  return s
end

-- What an item is worth: the auction price (Auctionator or TSM) when set and known, else the vendor price
local function Price(d)
  local id = d.id
  if id and S().packWorth ~= "vendor" then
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
  return select(11, GetInfo(d.link or id or 0)) or 0
end

local function Worth()
  local v = 0
  for _, it in ipairs(itemList) do v = v + it.n * it.price end
  return v
end

local function Item(d, k)
  local key = d.id or d.name
  local it = items[key]
  if it then return it end
  it = { key = key, d = d, prof = PROF[k] and k or "herb", n = 0, test = 0, price = Price(d), catchT = -9, q = d.quality or 1 }
  items[key] = it
  itemList[#itemList + 1] = it
  Prof(it.prof)
  return it
end

local function Reset()
  wipe(items); wipe(itemList); wipe(profs); wipe(begun)
  ses.valid, ses.hidden, ses.start, ses.last, ses.testOnly = false, false, nil, 0, nil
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
local function Shown() return pack and pack:IsShown() and not pack.closing end
-- a gather with no pack: a quiet Picked up row (or, with the side column off, its compact popup)
local function Quiet(f)
  if ns.PickedUp and ns.PickedUp(f) then return end
  if ns.ShowLoot and not S().noPopup then ns:ShowLoot(f) end
end

---------------------------------------------------------------------------
-- Drawing helpers: sliced leather pieces (the art is 64 units on a 128 px canvas, tools/render-media.html PART)
---------------------------------------------------------------------------
local function Slice(parent, file, layer, sub, rw, rh, m, mv)
  local s = { p = parent, t = {}, rw = rw, rh = rh, m = m, mv = mv }
  for i = 1, (mv and 9 or 3) do
    local t = parent:CreateTexture(nil, layer, nil, sub)
    t:SetTexture(file)
    s.t[i] = t
  end
  return s
end
local function Cell(t, parent, u0, u1, v0, v1, x, y, w, h)
  t:SetTexCoord(u0 / 64, u1 / 64, v0 / 64, v1 / 64)
  t:ClearAllPoints()
  t:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
  t:SetSize(w > 0.01 and w or 0.01, h > 0.01 and h or 0.01)
end
-- x, y: top-left in the pack's units (y down)
local function Place(s, x, y, w, h)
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
      Cell(s.t[i], s.p, u0, u1, v0, v1, xx, yy, ww, hh)
    end
  end
end
local function Tint(s, r, g, b, a)
  for _, t in ipairs(s.t) do t:SetVertexColor(r, g, b); t:SetAlpha(a or 1) end
end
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
  if GetCoinTextureString then return GetCoinTextureString(c) end
  return ns.MoneyName and ns.MoneyName(c) or tostring(c)
end
local function TimeText(m) return m < 60 and ("%d min"):format(m) or ("%d h %d min"):format(floor(m / 60), m % 60) end

---------------------------------------------------------------------------
-- The pack
---------------------------------------------------------------------------
local body, shadow, roll, patch, flap, strap, buckle, title, worth, clock, timeText, pins
local pockets = {}  -- 3 slots, each bound to a profession each frame
local dust = {}     -- { p, t, x, vx, vy, tex }
local bulgeAt = -9
local hh = 120      -- the drawn height (eases to its target as pockets grow)

local function NewPocket(i)
  local q = { i = i, cells = {} }
  q.bg = Slice(pack, MEDIA .. "PackPocket.tga", "ARTWORK", 0, 64, 64, 10, 10)
  q.mouth = Box(pack, "ARTWORK", 1, 0.08, 0.05, 0.02)
  q.flap = Slice(pack, MEDIA .. "PackPFlap.tga", "ARTWORK", 3, 64, 17, 10)
  q.line = Box(pack, "ARTWORK", 4, 1, 1, 1)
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
  for _, t in ipairs(q.bg.t) do t:Hide() end
  for _, t in ipairs(q.flap.t) do t:Hide() end
  q.mouth:Hide(); q.line:Hide(); q.label:Hide(); q.total:Hide(); q.more:Hide(); q.rollClip:Hide(); q.target:Hide()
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
  local r = s.run
  local fly = Flyers(s, now)
  if r and not r.ended and fly == 0 and now - r.last >= 0.12 then
    r.ended = true
    if r.hold then
      bulgeAt = now - 0.25; s.puff = now; s.rollFrom = r.from; s.roll = now
      for _ = 1, 12 do dust[#dust + 1] = { p = p, t = now, x = 0.1 + math.random() * 0.8, vx = math.random() * 2 - 1, vy = -math.random() * 0.9 - 0.2 } end
    end
  end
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
  Place(q.bg, bx, by, bw, bh)
  for _, t in ipairs(q.bg.t) do t:Show() end
  -- the flap: flips up (its back side, darker) as items come in, snaps down on them
  local fs = 1 - 1.45 * hl
  if hl > 0.02 then At(q.mouth, pack, qx + 4, qy + 1, qw - 8, 7); q.mouth:Show() else q.mouth:Hide() end
  local fh = 17 * math.abs(fs)
  if fs >= 0 then Place(q.flap, qx, qy, qw, max(0.5, fh)) else Place(q.flap, qx, qy - fh, qw, max(0.5, fh)) end
  if fs < 0 then Tint(q.flap, 0.243, 0.157, 0.078) else Tint(q.flap, 0.353, 0.235, 0.133) end
  for _, t in ipairs(q.flap.t) do t:Show() end
  local c = PROF[p][2]
  q.line:SetVertexColor(c[1], c[2], c[3])
  if fs >= 0 then At(q.line, pack, qx + 1, qy + 15 * fs, qw - 2, 2 * fs) else At(q.line, pack, qx + 1, qy + 17 * fs, qw - 2, -2 * fs) end
  q.line:Show()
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

function Draw(_, dt)
  local sc = S().packScale or 1
  if pack.scaleV ~= sc then pack.scaleV = sc; pack:SetScale(sc) end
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
  -- the bedroll on top and its two straps
  Place(roll, PX + 14, 0, PW - 28, 19)
  At(strap[1], pack, PX + 46, -1, 6, 20); At(strap[2], pack, PX + PW - 52, -1, 6, 20)
  At(strap[3], pack, PX + 46, 12, 6, 2); At(strap[4], pack, PX + PW - 52, 12, 6, 2)
  -- the patch: the worth and the time
  Place(patch, PX + 9, PATCH_Y, PW - 18, PATCH_H)
  local v = Worth(); if worth._t ~= v then worth._t = v; worth:SetText(Money(v)) end
  local mins = ses.start and max(1, floor((now - ses.start) / 60 + 0.5)) or 1
  if timeText._t ~= mins then timeText._t = mins; timeText:SetText(TimeText(mins)) end
  clock:ClearAllPoints(); clock:SetPoint("RIGHT", timeText, "LEFT", -3, 0)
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
  -- the strap down the middle, from under the flap to the patch, and its buckle
  local sx = PX + PW / 2
  At(buckle.strap, pack, sx - 5, TOP + FLAP_H - 6, 10, PATCH_Y + 4 - (TOP + FLAP_H - 6))
  At(buckle, pack, sx - 8, PATCH_Y - 7.5, 16, 16)
  -- the flap over the mouth with the title and the pins
  Place(flap, PX - 2, TOP - 2, PW + 4, 36)
  -- hovering a pin lightens it and wobbles it (the gem glints)
  for _, b in ipairs(pins) do
    local over = b:IsMouseOver()
    if over and not b.overT then b.overT = now elseif not over then b.overT = nil end
    local file = over and b.fileH or b.file; if b._f ~= file then b._f = file; b.tex:SetTexture(file) end
    local wt = min(b.overT and now - b.overT or 9, now - (b.pressT or -9))
    b.tex:SetRotation(sin(wt * 20) * math.exp(-wt * 6) * 0.22)
    local pr = (now - (b.pressT or -9)) < 0.15 and 0.88 or 1
    b.tex:SetSize(24 * pr, 24 * pr)
  end
  -- combat: tucked away
  local a = pack.away or 0
  if pack.fade then
    local u = clamp((now - pack.fade.t) / pack.fade.d)
    local v = pack.fade.from + (pack.fade.to - pack.fade.from) * eOut(u)
    pack:SetAlpha(v)
    if u >= 1 then
      local done = pack.fade.done
      pack.fade = nil
      if done then done() end
    end
  elseif a then pack:SetAlpha(1 - a) end
end

local function Fade(to, d, done)
  pack.fade = { t = GetTime(), d = d, from = pack:GetAlpha(), to = to, done = done }
end

function Appear()
  if Shown() or not pack then return end
  pack.closing = nil
  if not ses.start then ses.start = GetTime() end
  pack:SetAlpha(0)
  pack:Show()
  Draw(pack, 0)
  Fade(1, 0.25)
end

function Close(after)
  if not Shown() then if after then after() end return end
  pack.closing = true
  Fade(0, 0.3, function() pack:Hide(); pack.closing = nil; if after then after() end end)
end

---------------------------------------------------------------------------
-- Gathers: a gather starts (Expect), its pieces fly (RowFor), each lands (CountIn)
---------------------------------------------------------------------------
-- A gather began (Gather.lua ns.Gathered, once per item): it counts toward the session; its pocket exists
-- from now on so the pieces have somewhere to fly
function Pack.Expect(d, k, id, test)
  if not Pack.On() or not d or not d.name then return end
  if not test then ClearTests() end
  local now = GetTime()
  if not begun[id] then
    begun[id] = true
    ses.last = now
    if test then
      if not ses.valid then ses.valid, ses.testOnly = true, true end -- (a test shows the pack at once, above the settings window)
      pack:SetFrameStrata("FULLSCREEN_DIALOG")
    else
      pack:SetFrameStrata("MEDIUM")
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
  if not it or not Shown() or (pack.away or 0) > 0.5 then return nil end
  local s = Prof(it.prof)
  local now = GetTime()
  if s.fT ~= now then s.fPrev = s.fCur; s.fCur = 0; s.fT = now; wipe(s.seen) end
  if not piece then s.fCur = s.fCur + 1 elseif not s.seen[piece] then s.seen[piece] = true; s.fCur = s.fCur + 1 end -- (a piece asks several times a frame: count it once)
  for _, q in ipairs(pockets) do if q.p == it.prof then return q.target end end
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
  if Shown() then
    if (pack.away or 0) < 0.5 then Arrive(it, add) end
  elseif ns.PickedUp then -- (not a session yet, or hidden by you): a quiet Picked up row
    local f = {}
    for key, v in pairs(d) do f[key] = v end
    f.count, f.silent = add, true
    Quiet(f)
  end
end

-- the moments (GatherHerb.lua, GatherDraw.lua) fly their pieces through this
ns.GatherApi = { RowFor = RowFor, CountIn = CountIn }

---------------------------------------------------------------------------
-- Showing, hiding, ending (the X pin, the minimap button, the addon menu)
---------------------------------------------------------------------------
function Pack.ShowHide()
  if not Pack.On() then return end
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
  local idle = ses.last > 0 and GetTime() - ses.last or 0
  if ses.valid and idle > (S().packEnd or 15) * 60 then Pack.End()
  elseif not ses.valid and not Shown() and idle > (S().packMins or 10) * 60 then Reset() end -- (a few gathers long ago: not a session)
end

---------------------------------------------------------------------------
-- The minimap button: the addon's own icon on the minimap's rim (drag to move it around)
---------------------------------------------------------------------------
local mm
local function MinimapPos()
  local a = math.rad(S().mmAngle or 200)
  local r = (Minimap:GetWidth() / 2) + 10
  mm:ClearAllPoints()
  mm:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * r, math.sin(a) * r)
end
local function Click(button)
  if button == "RightButton" and IsShiftKeyDown() then Pack.End()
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
  icon:SetSize(17, 17); icon:SetPoint("TOPLEFT", 7, -6)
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
    tip:Show()
  end)
  mm:SetScript("OnLeave", function(self) if ns.Tooltip():IsOwned(self) then ns.Tooltip():Hide() end end)
  MinimapPos()
end
function Pack.SyncMinimap()
  if S().noMinimap then if mm then mm:Hide() end return end
  CreateMinimapButton()
  if mm then mm:Show() end
end

---------------------------------------------------------------------------
-- Setup
---------------------------------------------------------------------------
local function Anchor(feedH)
  local col = ns.LootColumn
  if not (pack and col) then return end
  pack:ClearAllPoints()
  -- the body's right edge on the loot column's right (the frame keeps 30 on each side for the tools)
  pack:SetPoint("TOPRIGHT", col, "TOPRIGHT", PX, -((feedH or 0) > 0 and feedH + 8 or 0))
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
  body = Slice(pack, MEDIA .. "PackBody.tga", "BACKGROUND", 1, 64, 64, 22, 22)
  roll = Slice(pack, MEDIA .. "PackRoll.tga", "BORDER", 0, 64, 19, 14)
  strap = { Box(pack, "BORDER", 1, Hex("3a2414")), Box(pack, "BORDER", 1, Hex("3a2414")), Box(pack, "BORDER", 2, 0.6, 0.6, 0.6), Box(pack, "BORDER", 2, 0.6, 0.6, 0.6) }
  patch = Slice(pack, MEDIA .. "PackPatch.tga", "BORDER", 3, 64, 28, 10)
  worth = Font(pack, 14, "", 1, 0.957, 0.878)
  worth:SetPoint("LEFT", pack, "TOPLEFT", PX + 20, -(PATCH_Y + PATCH_H / 2 + 0.5))
  timeText = Font(pack, 11, "", 1, 0.925, 0.784)
  timeText:SetAlpha(0.8)
  timeText:SetPoint("RIGHT", pack, "TOPLEFT", PX + PW - 20, -(PATCH_Y + PATCH_H / 2 + 0.5))
  clock = pack:CreateTexture(nil, "ARTWORK")
  clock:SetTexture(MEDIA .. "PackClock.tga")
  clock:SetSize(12, 12)
  -- the flap and its parts sit over the pockets (their own frame level: above the pocket flaps)
  local top = CreateFrame("Frame", nil, pack)
  top:SetAllPoints(pack)
  top:SetFrameLevel(pack:GetFrameLevel() + 4)
  flap = Slice(top, MEDIA .. "PackFlap.tga", "ARTWORK", 0, 64, 36, 18)
  buckle = top:CreateTexture(nil, "OVERLAY", nil, 1)
  buckle:SetTexture(MEDIA .. "PackBuckle.tga")
  buckle.strap = Box(top, "OVERLAY", 0, Hex("3a2414"))
  title = Font(top, 14, "", 1, 0.941, 0.847)
  title:SetText("Harvest")
  title:SetPoint("LEFT", pack, "TOPLEFT", PX + 12, -(TOP + 13))
  -- the pins, right of the title: only the close pin for now (minimize and the recap come with their parts)
  pins = {}
  local function Pin(kind, cx, onClick)
    local b = CreateFrame("Button", nil, top)
    b:SetSize(20, 20)
    b:SetPoint("CENTER", pack, "TOPLEFT", cx, -(TOP + 13))
    b.kind = kind
    b.file, b.fileH = MEDIA .. "PackPin" .. kind .. ".tga", MEDIA .. "PackPin" .. kind .. "H.tga"
    b.tex = b:CreateTexture(nil, "ARTWORK")
    b.tex:SetPoint("CENTER")
    b.tex:SetSize(24, 24)
    b:SetScript("OnClick", function(self) self.pressT = GetTime(); onClick() end)
    pins[#pins + 1] = b
  end
  Pin("Close", PX + PW - 4 - 10, function() Pack.ShowHide() end)
  -- drag the pack by its flap or body to move the loot column (saved like "Move frames")
  pack:EnableMouse(true)
  pack:SetMovable(true)
  pack:RegisterForDrag("LeftButton")
  pack:SetScript("OnDragStart", function()
    local col = ns.LootColumn
    if col and not InCombatLockdown() then col:SetMovable(true); col:StartMoving() end
  end)
  pack:SetScript("OnDragStop", function()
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
  pack:SetScript("OnUpdate", Draw)
  Anchor(0)
end

-- The loot column's Picked up list tells its height (Feed.lua): the pack hangs under it
local feedHeight = ns.SetFeedHeight
function ns.SetFeedHeight(h)
  if feedHeight then feedHeight(h) end
  Anchor(h)
end

function Pack.SetScale(v) if pack then pack:SetScale(v or 1) end end

ns.OnInit(function()
  Create()
  Pack.SyncMinimap()
  C_Timer.NewTicker(10, Tick)
  -- a fight: the pack tucks away (back after); the setting can keep it up
  local dis, en = ns.PLAYER_REGEN_DISABLED, ns.PLAYER_REGEN_ENABLED
  ns.PLAYER_REGEN_DISABLED = function(self, ...)
    if dis then dis(self, ...) end
    if pack and Shown() and not S().noPackCombat then pack.away = 1; pack:EnableMouse(false); for _, b in ipairs(pins) do b:EnableMouse(false) end; Fade(0, 0.4) end
  end
  ns.PLAYER_REGEN_ENABLED = function(self, ...)
    if en then en(self, ...) end
    if pack and pack.away then pack.away = nil; pack:EnableMouse(true); for _, b in ipairs(pins) do b:EnableMouse(true) end; if Shown() then Fade(1, 0.6) end end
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
  N.Header(layout, "Look")
  N.Choice(cat, "packWorth", "Worth from", {
    { "auction", "Auction price (Auctionator or TSM), else vendor (default)" }, { "vendor", "Vendor price" },
  }, "auction", "What the haul's worth is counted from. The auction price needs Auctionator or TradeSkillMaster; without one the vendor price is used.")
  N.Slider(cat, "packScale", "Size", 0.6, 1.6, 0.05, 1,
    "The loot window's size (default 100%).",
    function(v) return math.floor(v * 100 + 0.5) .. "%" end)
  N.Header(layout, "Extras")
  N.Toggle(cat, "noMinimap", "Minimap button",
    "Dopamine Loot's button on the minimap: left-click opens these settings, right-click shows or hides the loot window, shift-right-click ends the gathering session. The addon menu entry stays either way.", true,
    function() Pack.SyncMinimap() end)
end

function ns:OpenPack()
  if not sub then CreatePage() end
  Settings.OpenToCategory(sub:GetID())
end

ns.OnInit(function() C_Timer.After(0, function() if not sub then CreatePage() end end) end) -- (after Settings.lua made the main page: this one goes under it)
