-- The pen's item icons: the same icon keeps its texture when the drawing order shifts; another icon never takes it before it rested
local now=0; function GetTime() return now end
local made=0
local function Obj() made=made+1; return setmetatable({sets={}},{__index=function(_,k) if k=="SetTexture" then return function(s,p) s.sets[#s.sets+1]=p end end; if k=="CreateTexture" or k=="CreateFontString" or k=="CreateMaskTexture" then return function(s) local o=Obj(); s.kids=rawget(s,"kids") or {}; s.kids[#s.kids+1]=o; return o end end; if type(k)=="string" and k:match("^[A-Z]") then return function() end end end}) end
function CreateFrame() return Obj() end
UPPER_LEFT_VERTEX,LOWER_LEFT_VERTEX,UPPER_RIGHT_VERTEX,LOWER_RIGHT_VERTEX=1,2,3,4
local ns={}; assert(loadfile("DopamineLoot/PopupStyles/Pieces.lua"))("x",ns); assert(loadfile("DopamineLoot/PopupStyles/Pen.lua"))("x",ns)
local P,cv=ns.Pen,ns.NewPenCanvas(CreateFrame())
local function F(...) P.Begin(cv,1); for _,i in ipairs{...} do if i=="r" then P.Rect(0,0,5,5,{1,1,1}) else P.Icon(i,0,0,9,9,i%2==0) end end; P.Finish() end
F(1,2); F("r",2,1); F(2); F(3); F(3,3)
local ic=cv.sheets[1].ico; assert(#ic==4,#ic); for _,t in ipairs(ic) do assert(#t.sets==1) end
now=20; F(9); assert(#ic==4); print("icons: all passed")
