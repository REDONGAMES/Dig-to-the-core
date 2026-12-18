-- Detached UI test using the actual HUD update and detail drawing functions.
assert(not game.RunService:IsRunning())
local s=game.StarterPlayer.StarterPlayerScripts.FirstHUD.Source
local function part(start,stop,from)
 local i=assert(s:find(start,from or 1,true),start)
 return s:sub(i,assert(s:find(stop,i+#start,true),stop)-1)
end
local live=assert(s:find("local function update()",1,true))
local test=[==[
local scaleDepth=require(game.ReplicatedStorage.MineScale:Clone())
local total=scaleDepth.Studs
local zones={}
for i,v in ipairs(scaleDepth.Layers) do zones[i]={v.bottom,v.name,v.hex} end
local function zone(m)return scaleDepth.layerAt(m).name end
local DARK,CYAN,GOLD,WHITE="101D27","83ECFF","FFCF62","FFFFFF"
]==]..part("local function obj(kind,","local function btn(")..[==[
local a=Instance.new("Frame")
local prev,refreshCore,progressFill,depthText,percentText,flag,layerText=nil,nil,{},{},{},{},{}
local trackLength=200
local me={record=18000,GetAttribute=function(self,k) assert(k=="BestDigDepth") return self.record end}
local currentDepth,best=0,0
local function update(value)
 local function distance()return value end
]==]..part(" local d=math.clamp(distance(),0,total)"," local hum=me.Character",live)..[==[
end
local function open()
]==]..part("  local percent=math.clamp(currentDepth/total,0,1)","  refreshCore(percent)")..[==[
  refreshCore(percent)
end
update(10000)
open()
assert(a.PlotRecord.Text=="최대 굴착  5,760 km")
local function check(d,percent,km)
 update(d)
 assert(percentText.Text==percent,percentText.Text)
 assert(depthText.Text==km,depthText.Text)
 local fraction=math.clamp(d/total,0,1)
 assert(math.abs(progressFill.Size.X.Offset-130*fraction)<=1)
 assert(progressFill.Visible==(fraction>0))
 assert(math.abs(flag.Position.Y.Offset+9-trackLength*fraction)<=1)
 local found=false
 for _,l in a:GetChildren() do
  if l:IsA("TextLabel") and l.Text=="현재 진행도  "..percent then found=true end
 end
 assert(found)
end
check(10000,"50.00%","3,200")
check(2500,"12.50%","800")
check(12000,"60.00%","3,840")
check(16000,"80.00%","5,120")
check(19999,"99.99%","6,399.68")
check(20000,"100%","6,400")
check(20002,"100%","6,400")
check(1,"<0.01%","0.32")
check(0,"0%","0")
me.record=20000
check(-3,"0%","0")
assert(a.PlotRecord.Text=="최대 굴착  6,400 km")
a:Destroy()
return "depth HUD passed"
]==]
return assert(loadstring(test))()
