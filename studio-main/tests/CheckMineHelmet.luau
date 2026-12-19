-- Run in Studio Edit. Isolated player profiles and an in-memory save adapter.
assert(not game.RunService:IsRunning())
local server=game.ServerScriptService
local function loadModule(source)
 local module=Instance.new("ModuleScript")
 module.Source=source
 local value=require(module)
 module:Destroy()
 return value
end
local data=server.HUDData.Source:gsub('Instance%.new%("RemoteEvent"%)','{OnServerEvent={Connect=function() end},FireClient=function() end}')
data=data:gsub('WaitForChild%("ToolCatalog"%)','WaitForChild("ToolCatalog"):Clone()')
data=data:gsub("script%.Parent%.RewardBook","game.ServerScriptService.RewardBook")
local first=assert(data:find("local Config=",1,true))
local last=assert(data:find("local profiles,loading",first,true))
local fake=[==[
local Config={MineAdmins={}}
local Archive=require(game.ServerScriptService.MineArchive:Clone())
local studio,persistent=true,true
local store={}
function store:UpdateAsync(k,fn)
 local v=fn(self[k])
 if v then self[k]=v end
 return v
end
]==]
local api=loadModule(data:sub(1,first-1)..fake..data:sub(last))
local function player(id)
 local p={UserId=id,Parent=game.Players,Name="Test"..id,Site="PlotA",MineReady=true}
 function p:GetAttribute(k)return self[k]end
 function p:SetAttribute(k,v)self[k]=v end
 function p:GetJoinData()return {} end
 function p:Kick(msg)error(msg)end
 api.load(p)
 return p
end
local function state(p)return game.HttpService:JSONDecode(p.HUD16State)end
local p=player(-78041)
assert(p.LampTier==1 and p.LampPercent==100)
api.TickLamp(p,40,90)
assert(p.LampPercent==50)
p.LampOff=true
api.TickLamp(p,40,90)
assert(p.LampPercent==50)
api.TickLamp(p,0,15)
assert(p.LampPercent==100)
p.LampOff=false
api.TickLamp(p,12,181)
assert(p.LampPercent==0)
api.ToolAction(p,"lampUpgrade",p.UserId,1)
assert(p.LampTier==1)
local fee=require(game.ReplicatedStorage.ToolCatalog:Clone()).lampPrices[1]
api.ChangeCurrency(p,"Coins",fee+500)
api.ToolAction(p,"lampUpgrade",p.UserId,1)
assert(p.LampTier==2 and p.LampPercent==0)
assert(tonumber(state(p).Coins)==500)
api.ToolAction(p,"lampUpgrade",p.UserId,1)
assert(p.LampTier==2)
api.TickLamp(p,0,30)
api.TickLamp(p,12,60)
assert(p.LampPercent==80)
assert(api.save(p,true))
p=player(-78041)
assert(p.LampTier==2 and p.LampPercent==80)
local host=player(-78042)
assert(api.Visit(p,host))
api.TickLamp(p,12,60)
api.ReturnHome(p)
assert(p.LampPercent==60 and host.LampPercent==100)
do
local p=player(-7894)
local src=game.StarterPlayer.StarterPlayerScripts.FirstHUD.ShopFront.Source
src=src:gsub("game.Players.LocalPlayer","mockPlayer")
src=src:gsub("storage.MiningToolPreviews","mockPlayer")
src=src:gsub('WaitForChild%("ToolCatalog"%)','WaitForChild("ToolCatalog"):Clone()')
local mod=loadModule('local mockPlayer=Instance.new("Folder")\n'..src)
local noop=function() end
local results={}
for _,size in {{1440,900},{390,844}} do
 local canvas=Instance.new("Frame")
 mod.render({w=size[1],h=size[2],canvas=canvas,sale=false,tab=1,row=1,gear=state(p).Tools,admin=false,
 tier=1,speedTier=0,focusTier=0,coin="",gem="",level=1,gems=0,coins=0,bag=noop,close=noop,send=noop,selectTab=noop,selectRow=noop})
 local lamp=assert(canvas:FindFirstChild("UpgradeLamp",true))
 local focus=assert(canvas:FindFirstChild("UpgradeFocus",true))
 assert(not canvas:FindFirstChild("InfiniteBattery",true))
 assert(focus.Position.Y.Offset>=lamp.Position.Y.Offset+lamp.Size.Y.Offset)
 table.insert(results,lamp.Position.Y.Offset)
 canvas:Destroy()
end
end
local model=Instance.new("Model")
local helmet=game.ServerStorage.DTC_MinerHelmet:Clone()
helmet.Parent=model
local hum=Instance.new("Humanoid",model)
local beam=helmet.Lens.Emitter.Headlamp
assert(not beam.Enabled)
local pos=helmet.Lens.Emitter.Position
local head=Instance.new("Part",model)
head.Name="Head"
local me={Character=model,Site="PlotB",DTCDepth=35,LampPercent=1,GetAttribute=function(self,k) return self[k] end}
local light=game.StarterPlayer.StarterPlayerScripts.MineHelmetLight.Source
local a=assert(light:find("-- EquipmentShadowV1",1,true))
local b=assert(light:find("local elapsed",a,true))
local owner=Instance.new("LocalScript")
local update=assert(loadstring("local me,script=... "..light:sub(a,b-1).."return helmet"))(me,owner)
local tool=Instance.new("Tool",model)
local handle=Instance.new("Part",tool)
local bag=Instance.new("Model",model)
bag.Name="DTCMiningBag"
local buckle=Instance.new("Part",bag)
local trim=Instance.new("Part",bag)
trim.CastShadow=false
update(me)
assert(math.abs(beam.Brightness-5.6)<.001 and beam.Shadows)
assert(not handle.CastShadow and not buckle.CastShadow and head.CastShadow)
local blade=Instance.new("Part",tool)
task.wait()
assert(not blade.CastShadow)
tool.Parent=nil
task.wait()
assert(blade.CastShadow and handle.CastShadow)
tool.Parent=model
task.wait()
assert(not handle.CastShadow)
assert(beam.Enabled and helmet.Lens.Material==Enum.Material.Neon)
assert((helmet.Lens.Emitter.Position-pos).Magnitude<.0001)
for _,yaw in {0,1.4,math.pi,-1.8} do
 head.CFrame=CFrame.fromOrientation(.25,yaw,.1)
 update(me)
 assert(beam.Face==Enum.NormalId.Front)
 assert(helmet.Lens.Emitter.WorldCFrame.LookVector:Dot(head.CFrame.LookVector)>.99999)
 assert((helmet.Lens.Emitter.Position-pos).Magnitude<.0001)
end
me.LampPercent=0 update(me)
assert(not beam.Enabled and helmet.Lens.Material==Enum.Material.SmoothPlastic)
me.InfiniteBattery=true update(me) assert(beam.Enabled)
me.LampOff=true update(me) assert(not beam.Enabled)
assert(handle.CastShadow and buckle.CastShadow and not trim.CastShadow)
me.LampOff=false update(me) assert(beam.Enabled)
me.DTCDepth=0 update(me) assert(not beam.Enabled)
owner:Destroy()
model:Destroy()

local day=game.StarterPlayer.StarterPlayerScripts.MineDayNight.Source
day="local function updateStadium() end "..day:sub(day:find("local Lighting",1,true),day:find("local function refresh",1,true)-1)
day=day:gsub('local Lighting = game:GetService%("Lighting"%)','local Lighting, miner = ...'):gsub('local miner=game.Players.LocalPlayer','')
local sun={OutdoorAmbient=Color3.new(.5,.5,.5),Brightness=3,Ambient=Color3.new(.4,.4,.4),ColorShift_Top=Color3.new(),GetSunDirection=function() return Vector3.yAxis end}
local tickDay=assert(loadstring(day.."return update"))(sun,p)
tickDay(600)
local init=sun.Brightness
p.DTCDepth=30 for i=1,60 do tickDay(600) end
assert(sun.Brightness<.15)
p.DTCDepth=0 for i=1,60 do tickDay(600) end
assert(sun.Brightness==init)
return "PASS: helmet, lens, depletion, unlimited, surface lighting restored"
