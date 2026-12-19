-- Edit mode, no map or character changes. Real server tick, cutter, assemblies,
-- deterministic clock, detached plot and synthetic voxel channels.
assert(not game.RunService:IsRunning())
local scriptSource=game.ServerScriptService.DigServer.Source
local function slice(a,b)
 local i=assert(scriptSource:find(a,1,true),a)
 return scriptSource:sub(i,assert(scriptSource:find(b,i+1,true),b)-1)
end
local run=assert(loadstring([==[
local V=Vector3.new
local STEP,DEPTH,HALF=64,20000,75
local tools=require(game.ReplicatedStorage.ToolCatalog:Clone())
local scale=require(game.ReplicatedStorage.MineScale:Clone())
local original=...
local plot=Instance.new("Model")
plot.Name=original.Name
local site=Instance.new("Part",plot)
site.Name="DigSite"
site.Position=original.DigSite.Position
local model=Instance.new("Model",plot)
model.Name="VerticalExcavator1"
local foot=Instance.new("Part",model)
foot.Name="Skid"
local Players={}
local function member(name)
 local p={Name=name,Parent=Players,Character=Instance.new("Model")}
 local root=Instance.new("Part",p.Character)
 root.Name="HumanoidRootPart"
 Instance.new("Humanoid",p.Character)
 function p:GetAttribute(k) if k=="Site" then return plot.Name end end
 return p
end
local owner,guest=member("Owner"),member("Guest")
Players.GetPlayers=function()return {owner,guest} end
plot:SetAttribute("Occupant",owner.Name)
local storage=game.ServerStorage
local notes,impacts={},0
local game={ServerStorage=storage,ReplicatedStorage={HUD16Action={FireClient=function(_,pl,text) table.insert(notes,{pl,text}) end}}}
local now=10
local os={clock=function()return now end}
local data={rigDepth=0,volume=0}
local chosen=1
local m={ready=true,owner=owner,plot=plot,archive=data,wear={},relics={},x=site.Position.X,z=site.Position.Z}
m.cx,m.cz=math.round(m.x/4)*4,math.round(m.z/4)*4
local function noop() end
local hud={RigLevel=function()return chosen end,Host=function()return owner end,Mine=function()return data end,
 RigRate=function()return "0" end,RecordDig=noop}
local paid,commits,writes=0,0,0
function hud.BeginRig()
 return function(_,ticks) paid+=ticks return ticks end,function()commits+=1 return 0,2 end,noop
end
local rigImpact={FireAllClients=function()impacts+=1 end}
local resourceBySlot={[1]="Terrain_Stone"}
local archive={write=noop}
local deposits={reveal=function(_,center)
 local p=model:GetAttribute("BitOrigin")
 assert(center.X==p.X and center.Z==p.Z and center.Y==-data.rigDepth-2,"ore center")
end}
local terrain={}
local function extend(_,d) m.loaded=math.min(DEPTH,d+STEP) end
function terrain:ReadVoxelChannels(region)
 local values={}
 for i=1,region.Size.X/4 do
  values[i]={table.create(region.Size.Z/4,if region.CFrame.Y==-2 then 128/255 else 1)}
 end
 local function field(v)
  local t={}
  for i=1,#values do t[i]={table.create(region.Size.Z/4,v)} end
  return t
 end
 return {SolidOccupancy=values,SolidMaterialIndex=field(1),LiquidOccupancy=field(0)}
end
local worst=0
function terrain:WriteVoxelChannels(region,_,ch)
 local p=model:GetAttribute("BitOrigin")
 local n,x,z=0,0,0
 for i,row in ipairs(ch.SolidOccupancy) do for j,b in ipairs(row[1]) do
 local h=(if region.CFrame.Y==-2 then 128/255 else 1)-b
 n+=h
 x+=h*(region.CFrame.X-region.Size.X/2+4*i-2-p.X)
 z+=h*(region.CFrame.Z-region.Size.Z/2+4*j-2-p.Z)
 end end
 worst=math.max(worst,math.sqrt(x*x+z*z)/n)
 assert(region.Size.Y==4 and region.CFrame.Y>=-DEPTH+2,"past floor")
 writes+=1
end
]==]..slice("local function roundWeight","    while model.Parent do")..[==[
    return tickRig,operate
end
local tick,toggle=installRig(m)
local offsets={}
local function running()return model:GetAttribute("Drilling")end
for i,spec in ipairs(tools.rigs) do
 chosen=i data.rigDepth=0
 tick()
 local head=model.Assembly.Head
 local hull=head:FindFirstChild("CutterHull")
 local home=model:GetAttribute("BitOrigin")
 local low=math.huge
 for _,p in head:GetDescendants() do
  if p:IsA("BasePart") and p.Transparency<1 then
   local cf=p.CFrame
   local size=p.Size
   local h=math.abs(cf.RightVector.Y)*size.X+math.abs(cf.UpVector.Y)*size.Y+math.abs(cf.LookVector.Y)*size.Z
   low=math.min(low,p.Position.Y-h/2)
  end
 end
 offsets[i]={visible=if low==math.huge then "none" else math.round(low*100)/100,
 hull=hull and math.round((hull.Position.Y-hull.Size.X/2)*100)/100}
 local root=owner.Character.HumanoidRootPart
 root.Position=foot.RigConsole.WorldPosition
 guest.Character.HumanoidRootPart.Position=root.Position
 toggle(guest,true,false)
 assert(not running(),"guest switched rig")
 toggle(owner,true,false)
 assert(running(),"start "..i)
 now+=spec.stepTime*.7
 tick()
 assert(data.rigDepth==0,"early cut")
 toggle(owner,false,false)
 toggle(owner,true,false)
 now+=spec.stepTime*.5
 tick()
 assert(data.rigDepth==0,"premature restart")
 local prev=paid
 now+=spec.stepTime*.6
 tick()
 assert(data.rigDepth==4 and paid>prev and running(),"first cut "..i)
 local relic={label="QA",artifact="QA",pos=V(home.X,-7,home.Z),half=V(1,1,1)}
 relic.box=CFrame.new(relic.pos)*CFrame.Angles(0,math.pi/2,0)
 m.relics={relic}
 local count=#notes
 now+=spec.stepTime+.001
 tick()
 assert(not running() and data.rigDepth==4 and #notes==count+2 and model:GetAttribute("BlockedRelic")=="QA","relic "..i)
 toggle(owner,true,false)
 assert(not running())
 relic.collected=true
 tick()
 assert(not running() and not model:GetAttribute("BlockedRelic"))
 root.Position=head.Chuck.BitConsole.WorldPosition
 toggle(owner,true,true)
 assert(running(),"bit restart "..i)
 now+=spec.stepTime+.001
 tick()
 assert(data.rigDepth==8,"resumed "..i)
 m.owner=nil
 tick()
 now+=100
 m.owner=owner
 tick()
 assert(not running() and data.rigDepth==8,"offline cut")
 data.rigDepth=spec.maxDepth-4
 root.Position=foot.RigConsole.WorldPosition
 toggle(owner,true,false)
 now+=spec.stepTime+.001
 tick()
 assert(not running() and data.rigDepth==spec.maxDepth,"limit "..i)
 toggle(owner,true,false)
 assert(not running(),"restarted at cap")
end
assert(commits==24 and writes==24 and impacts==24)
plot:Destroy() owner.Character:Destroy() guest.Character:Destroy()
assert(worst<.02,"bore off axis")
return {tiers=#tools.rigs,cuts=commits,worst=worst}
]==]))
local results={}
for _,key in {'PlotA','PlotB','PlotC','PlotD'} do results[key]=run(workspace.Core52[key]) end
return results
