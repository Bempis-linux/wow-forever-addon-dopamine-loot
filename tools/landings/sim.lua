-- runs the real player on a stand-in for the game and writes what would be on screen at the given moments
local addon, id, dt = arg[1], arg[2], {}
for i = 3, #arg do dt[#dt + 1] = tonumber(arg[i]) end
wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
local ORD = { BACKGROUND = 0, BORDER = 1, ARTWORK = 2, OVERLAY = 3 }
local all, calls = {}, 0
local TM = {}; TM.__index = function(t, k) return rawget(TM, k) or function() end end
function TM:SetTexture(f) calls = calls + 1; self.file = f end
function TM:SetTexCoord(l, r, t, b) calls = calls + 1; self.tc = { l, r, t, b } end
function TM:SetBlendMode(m) calls = calls + 1; self.mode = m end
function TM:SetVertexOffset(i, x, y) calls = calls + 1; self.v[i] = { x, y } end
function TM:SetVertexColor(r, g, b, a) calls = calls + 1; self.col = { r, g, b, a } end
function TM:Show() self.on = true end
function TM:Hide() self.on = false end
local FM = {}; FM.__index = function(t, k) return rawget(FM, k) or function() end end
function FM:CreateTexture(_, layer, _, sub) local t = setmetatable({ v = {}, col = { 1, 1, 1, 1 }, mode = "BLEND", on = true, f = self, z = ORD[layer] * 16 + (sub or 0) + 8 }, TM); all[#all + 1] = t; t.n = #all; return t end
function FM:SetFrameLevel(n) self.lv = n end
CreateFrame = function() return setmetatable({ lv = 0 }, FM) end
dofile("unzip.lua")
local ns = {}
assert(loadfile(addon .. "/Landing.lua"))("DopamineLoot", ns)
assert(loadfile(addon .. "/Landings/" .. id .. ".lua"))("DopamineLoot", ns)
local p = ns.CreateLanding(CreateFrame()); p:SetLevels(10, 100); assert(p:Load(id, 1))
io.write("[")
for q, t in ipairs(dt) do
  p:Draw(t); local L = {}
  for _, x in ipairs(all) do if x.on and x.tc and x.v[1] then L[#L + 1] = x end end
  table.sort(L, function(a, b) local x, y = a.f.lv * 64 + a.z, b.f.lv * 64 + b.z; if x ~= y then return x < y end return a.n > b.n end) -- (order inside a slot turned round on purpose)
  local it = { p:Item() }
  io.write(q > 1 and "," or "", '{"t":', t, ',"item":[', table.concat(it, ","), '],"q":[')
  for i, x in ipairs(L) do local v, c = x.v, x.col
    io.write(i > 1 and "," or "", string.format('["%s",%d,%d,%.6f,%.6f,%.6f,%.6f,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.3f,%.3f,%.3f,%.3f]', x.file:match("[^\\]+$"), x.mode == "ADD" and 1 or 0, x.f.lv >= 100 and 1 or 0, x.tc[1], x.tc[2], x.tc[3], x.tc[4], v[1][1], v[1][2], v[3][1] + 1, v[3][2], v[2][1], v[2][2] - 1, v[4][1] + 1, v[4][2] - 1, c[1], c[2], c[3], c[4])) end
  io.write("]}")
end
io.write("]")
-- the whole run: how many calls into the game, and how long the Lua takes
local n0, c0 = calls, os.clock(); local F = ns.LANDINGS[id].frames; local worst = 0
for f = 0, F + 200 do local a = calls; p:Draw(f / 60); worst = math.max(worst, calls - a) end
io.stderr:write(string.format("%s: %d textures, %.0f calls a frame, at most %d, %.2f ms Lua a frame\n", id, #all, (calls - n0) / F, worst, (os.clock() - c0) * 1000 / F))
