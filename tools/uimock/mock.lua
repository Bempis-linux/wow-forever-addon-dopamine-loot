-- A stand-in for the game's frames that keeps positions, so a settings page can be drawn outside the game:
--   lua5.1 tools/uimock/page.lua > /tmp/page.json; node tools/uimock/draw.js /tmp/page.json /tmp/page.png
-- It resolves points and sizes, guesses text widths, and records rectangles, icons and text in drawing order.
-- What it can't tell: real text widths, clipping of rotated art, 3D models.
local M, all = {}, {}
ALL = all
local STRATA = { BACKGROUND = 1, LOW = 2, MEDIUM = 3, HIGH = 4, DIALOG = 5, FULLSCREEN = 6, FULLSCREEN_DIALOG = 7, TOOLTIP = 8 }
local LAYER = { BACKGROUND = 1, BORDER = 2, ARTWORK = 3, OVERLAY = 4 }
local AT = { TOPLEFT = { 0, 1 }, TOP = { .5, 1 }, TOPRIGHT = { 1, 1 }, LEFT = { 0, .5 }, CENTER = { .5, .5 }, RIGHT = { 1, .5 }, BOTTOMLEFT = { 0, 0 }, BOTTOM = { .5, 0 }, BOTTOMRIGHT = { 1, 0 } }
local missing = {}
local mt = { __index = function(_, k)
  if M[k] then return M[k] end
  if type(k) == "string" and k:match("^%u%l") and (k:match("^Set") or k:match("^Enable") or k:match("^Register") or k:match("^Clear") or k:match("^Highlight") or k:match("^Unregister") or k:match("^Hook")) then missing[k] = true; return function() end end
end }
local function New(kind, parent)
  local o = setmetatable({ kind = kind, parent = parent, shown = true, pts = {}, scripts = {}, alpha = 1, scale = 1, level = parent and (parent.level or 0) + (kind == "tex" and 0 or kind == "fs" and 0 or 1) or 0, n = #all + 1 }, mt)
  all[#all + 1] = o
  return o
end
function CreateFrame(kind, name, parent) local f = New(kind, parent); if name then _G[name] = f end; return f end
function M:CreateTexture(_, layer, _, sub) local t = New("tex", self); t.layer, t.sub = layer or "ARTWORK", sub or 0; return t end
function M:CreateFontString(_, layer, font) local t = New("fs", self); t.font = font; t.layer, t.sub, t.size, t.c = layer or "OVERLAY", 0, 12, { 1, 1, 1, 1 }; return t end
function M:SetDrawLayer(l, s) self.layer, self.sub = l, s or 0 end
local function Shift(o, d) for _, c in ipairs(all) do if c.parent == o then c.level = c.level + d; Shift(c, d) end end end
function M:SetParent(p) self.parent = p; self:SetFrameLevel((p.level or 0) + 1) end
function M:GetParent() return self.parent end
function M:SetFrameStrata(s) self.strata = s end
function M:GetFrameStrata() return self.strata or self.parent and self.parent.GetFrameStrata and self.parent:GetFrameStrata() or "MEDIUM" end
function M:SetFrameLevel(n) local d = n - self.level; self.level = n; if d ~= 0 then Shift(self, d) end end -- (children move along)
function M:GetFrameLevel() return self.level end
function M:SetPoint(p, a, b, c, d)
  local to, tp, x, y = self.parent, p, 0, 0
  if type(a) == "table" then to = a; if type(b) == "string" then tp, x, y = b, c or 0, d or 0 else x, y = b or 0, c or 0 end
  elseif type(a) == "string" then tp, x, y = a, b or 0, c or 0
  elseif type(a) == "number" then x, y = a, b or 0 end
  assert(AT[p] and AT[tp], "point " .. tostring(p) .. " " .. tostring(tp)); assert(x == x and y == y)
  for i, q in ipairs(self.pts) do if q[1] == p then self.pts[i] = { p, to, tp, x, y }; return end end
  self.pts[#self.pts + 1] = { p, to, tp, x, y }
end
function M:SetAllPoints(t) self.pts = {}; self:SetPoint("TOPLEFT", t or self.parent, "TOPLEFT"); self:SetPoint("BOTTOMRIGHT", t or self.parent, "BOTTOMRIGHT") end
function M:ClearAllPoints() self.pts = {} end
function M:SetSize(w, h) assert(w == w and h == h); self.w, self.h = w, h end
function M:SetWidth(w) assert(w == w); self.w = w; if self.scripts.OnSizeChanged and not self.sizing then self.sizing = true; self.scripts.OnSizeChanged(self); self.sizing = false end end
function M:SetHeight(h) assert(h == h); self.h = h end
function M:SetScale(s) assert(s > 0); self.scale = s end
function M:GetScale() return self.scale end
function M:GetEffectiveScale() return (self.parent and self.parent:GetEffectiveScale() or 1) * self.scale end
local function Lines(t)
  local per = t.size * 0.5
  local plain = (t.text or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
  if not t.wrap or not t.w or t.w <= 0 then return { plain }, #plain * per end
  local out, line = {}, ""
  for word in plain:gmatch("%S+") do
    if line ~= "" and (#line + 1 + #word) * per > t.w then out[#out + 1] = line; line = word else line = line == "" and word or line .. " " .. word end
  end
  out[#out + 1] = line
  return out, t.w
end
function M:SetFont(f, s) assert(f and s > 0); self.font, self.size = f, s; return true end
function M:SetText(t) assert(self.kind ~= "fs" or self.font, "Font not set"); assert(type(t) == "string" or type(t) == "number", "text " .. type(t)); self.text = tostring(t) end
function M:GetText() return self.text or "" end
function M:SetTextColor(r, g, b, a) assert(b); self.c = { r, g, b, a or 1 } end
function M:GetTextColor() local c = self.c or { 1, 1, 1, 1 }; return c[1], c[2], c[3], c[4] end
function M:SetWordWrap(v) self.wrap = v end
function M:SetJustifyH(v) self.jh = v end
function M:GetStringWidth() local plain = (self.text or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""); return #plain * self.size * (CHARW or 0.5) end
function M:GetUnboundedStringWidth() return self:GetStringWidth() end
function M:GetStringHeight() return #Lines(self) * self.size * 1.2 end
-- left, bottom, width, height in screen units
local function Rect(o)
  if o == UIParent then return 0, 0, UIParent.w, UIParent.h end
  local s = o:GetEffectiveScale()
  local w, h = o.w, o.h
  if o.kind == "fs" then w = w and w > 0 and w or o:GetStringWidth(); h = h and h > 0 and h or o:GetStringHeight() end
  local X, Y = {}, {}
  for _, p in ipairs(o.pts) do
    local tx, ty, tw, th = Rect(p[2] or UIParent)
    if not tx then return end
    local a, b = AT[p[1]], AT[p[3]]
    X[#X + 1] = { a[1], tx + tw * b[1] + p[4] * s }
    Y[#Y + 1] = { a[2], ty + th * b[2] + p[5] * s }
  end
  if not X[1] then return end
  local function Span(P, size)
    for i = 1, #P do for j = 1, #P do if P[i][1] < P[j][1] then
      local len = (P[j][2] - P[i][2]) / (P[j][1] - P[i][1]); return P[i][2] - P[i][1] * len, len end end end
    size = (size or 0) * s
    return P[1][2] - P[1][1] * size, size
  end
  local l, fw = Span(X, w)
  local b, fh = Span(Y, h)
  local p = o.parent
  if p and p.child == o then local _, pb, _, ph = Rect(p); b = pb + ph - fh + (p.vs or 0) * s; l = Rect(p) end
  return l, b, fw, fh
end
M.Rect = Rect
function M:GetLeft() local l = Rect(self); return l and l / self:GetEffectiveScale() end
function M:GetBottom() local _, b = Rect(self); return b and b / self:GetEffectiveScale() end
function M:GetTop() local _, b, _, h = Rect(self); return b and (b + h) / self:GetEffectiveScale() end
function M:GetRight() local l, _, w = Rect(self); return l and (l + w) / self:GetEffectiveScale() end
function M:GetRect() local l, b, w, h = Rect(self); if l then local s = self:GetEffectiveScale(); return l / s, b / s, w / s, h / s end end
function M:IsMouseEnabled() return true end
function M:GetWidth() local _, _, w = Rect(self); return (w or (self.w or 0) * self:GetEffectiveScale()) / self:GetEffectiveScale() end
function M:GetHeight() local _, _, _, h = Rect(self); return (h or (self.h or 0) * self:GetEffectiveScale()) / self:GetEffectiveScale() end
function M:GetCenter() local l, b, w, h = Rect(self); if l then local s = self:GetEffectiveScale(); return (l + w / 2) / s, (b + h / 2) / s end end
function M:SetScrollChild(c) self.child = c; c.pts = { { "TOPLEFT", self, "TOPLEFT", 0, 0 } } end
function M:SetVerticalScroll(v) self.vs = v end
function M:SetClipsChildren(v) self.clips = v end
function M:Show() if not self.shown then self.shown = true; if self.scripts.OnShow then self.scripts.OnShow(self) end end end
function M:Hide() if self.shown then self.shown = false; if self.scripts.OnHide then self.scripts.OnHide(self) end end end
function M:SetShown(v) if v then self:Show() else self:Hide() end end
function M:IsShown() return self.shown end
function M:IsVisible() local o = self; while o do if not o.shown then return false end; o = o.parent end; return true end
function M:IsMouseOver() return false end
function M:HasFocus() return false end
function M:ClearFocus() end
function M:SetScript(n, f) self.scripts[n] = f end
function M:HookScript(n, f) local old = self.scripts[n]; self.scripts[n] = function(...) if old then old(...) end; f(...) end end
function M:GetScript(n) return self.scripts[n] end
function M:Click(b) self.scripts.OnClick(self, b or "LeftButton") end
function M:SetAlpha(a) assert(a >= 0 and a <= 1.001, a); self.alpha = a end
function M:GetAlpha() return self.alpha end
function M:SetTexture(t) self.tex = t end
function M:SetTexCoord(l, r, t, b) self.tc = b and { l, r, t, b } or nil end
function M:SetColorTexture(r, g, b, a) self.tex = "Interface\\Buttons\\WHITE8X8"; self.v = { r, g, b, a or 1 } end
function M:SetVertexColor(r, g, b, a) assert(b); self.v = { r, g, b, a or 1 } end
function M:GetVertexColor() local v = self.v or { 1, 1, 1, 1 }; return v[1], v[2], v[3], v[4] end
function M:GetTexCoord() local t = self.tc or { 0, 1, 0, 1 }; return t[1], t[3], t[1], t[4], t[2], t[3], t[2], t[4] end
function M:GetTexture() return self.tex end
function M:GetFont() return self.font or "f", self.size or 12, "" end
function M:SetStatusBarTexture(t) self.bar = self.bar or self:CreateTexture(nil, "ARTWORK"); self.bar.tex = t; self.bar:SetAllPoints(self) end
function M:SetStatusBarColor(r, g, b, a) if self.bar then self.bar:SetVertexColor(r, g, b, a) end end
function M:GetStatusBarTexture() return self.bar end
local function Kin(o, tex) local out = {}; for _, c in ipairs(all) do if c.parent == o and (c.kind == "tex" or c.kind == "fs") == tex then out[#out + 1] = c end end; return unpack(out) end
function M:GetChildren() return Kin(self, false) end
function M:GetRegions() return Kin(self, true) end
function M:IsOwned() return false end
UIParent = New("Frame"); UIParent.w, UIParent.h = 1920, 1080

-- Everything visible, in drawing order, as JSON
function Dump()
  local list = {}
  for _, o in ipairs(all) do
    if (o.kind == "tex" and o.tex or o.kind == "fs" and (o.text or "") ~= "" or o.kind == "EditBox" and o.text) and o:IsVisible() then
      local l, b, w, h = Rect(o)
      if l and w > 0 and h > 0 then
        local a, clip, p = 1, nil, o
        while p do
          a = a * p.alpha
          if (p.clips or p.child) and p ~= o then
            local x, y, cw, ch = Rect(p)
            if x then clip = clip or { -1e5, -1e5, 1e5, 1e5 }; clip = { math.max(clip[1], x), math.max(clip[2], y), math.min(clip[3], x + cw), math.min(clip[4], y + ch) } end
          end
          p = p.parent
        end
        local host = o.kind == "EditBox" and o or o.parent
        list[#list + 1] = { o = o, l = l, b = b, w = w, h = h, a = a, clip = clip, key = STRATA[host:GetFrameStrata()] * 1e9 + host.level * 1e5 + (LAYER[o.layer or "OVERLAY"]) * 1e3 + ((o.sub or 0) + 8) * 10 + (o.kind == "fs" and 5 or 0), n = o.n }
      end
    end
  end
  table.sort(list, function(x, y) if x.key ~= y.key then return x.key < y.key end; return x.n < y.n end)
  local out = {}
  for _, e in ipairs(list) do
    local o = e.o
    local c = o.kind == "tex" and (o.v or { 1, 1, 1, 1 }) or o.c or { 1, 1, 1, 1 }
    local t = ""
    if o.kind ~= "tex" then
      local lines = Lines(o)
      if not o.wrap then lines = { o.text } end
      for i, s in ipairs(lines) do lines[i] = ("%q"):format(s):gsub("\\\n", "\\n") end
      t = (',"lines":[%s],"size":%g,"jh":"%s"'):format(table.concat(lines, ","), o.size * o:GetEffectiveScale(), o.jh or (o.kind == "EditBox" and "CENTER" or "LEFT"))
    else t = (',"tex":%q'):format((o.tex and tostring(o.tex) or ""):gsub("\\", "/")); if o.tc then t = t .. (',"tc":[%g,%g,%g,%g]'):format(unpack(o.tc)) end end
    out[#out + 1] = ('{"x":%.1f,"y":%.1f,"w":%.1f,"h":%.1f,"c":[%.3f,%.3f,%.3f,%.3f]%s%s}'):format(e.l, UIParent.h - e.b - e.h, e.w, e.h, c[1], c[2], c[3], (c[4] or 1) * e.a, t,
      e.clip and (',"clip":[%.1f,%.1f,%.1f,%.1f]'):format(e.clip[1], UIParent.h - e.clip[4], e.clip[3] - e.clip[1], e.clip[4] - e.clip[2]) or "")
  end
  return "[" .. table.concat(out, ",\n") .. "]"
end
