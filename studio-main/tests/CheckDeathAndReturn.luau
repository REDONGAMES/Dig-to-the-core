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
data=data:gsub('WaitForChild%("OreCatalog"%)','WaitForChild("OreCatalog"):Clone()')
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
local grid=require(server.MineArchive:Clone())
local a=workspace.Core52.PlotA
local b=workspace.Core52.PlotB
local model=Instance.new("Model")
model.Name="ReturnSpotTest"
local root=Instance.new("Part",model)
root.Name="HumanoidRootPart"
root.Anchored=true
root.CanCollide=false
root.Transparency=1
model.PrimaryPart=root
local hum=Instance.new("Humanoid",model)
hum.RequiresNeck=false
hum.BreakJointsOnDeath=false
local function run()
 local uid=-712891
 local p=player(uid)
 p.Character=model
 assert(grid.bindPlot(api.Mine(p),a)==0)
 local src=CFrame.new(-228,-135,-216)*CFrame.Angles(0,.61,0)
 root.CFrame=src
 model.Parent=workspace
 assert(not api.ResumePosition(p,a,192))
 api.ChangeCurrency(p,"Coins",450)
 api.ChangeCurrency(p,"Gems",33)
 local ticks=require(game.ReplicatedStorage.OreCatalog:Clone()).volumePerUnit*255/64
 local function fill(pl)
  local take,commit=api.BeginDig(pl)
  take("Terrain_Soil",ticks,2) commit()
 end
 local take,commit=api.BeginDig(p)
 take("Terrain_Soil",ticks,2) commit()
 api.TrackPosition(p,model)
 assert(api.save(p,true))
 p=player(uid)
 p.Site="PlotB" p.Character=model
 assert(grid.bindPlot(api.Mine(p),b)==1)
 root.CFrame=CFrame.new(0,30,0)
 assert(api.ResumePosition(p,b,192),"no return")
 assert((root.Position-Vector3.new(216,-135,-228)).Magnitude<.01 and root.CFrame.LookVector:Dot((CFrame.Angles(0,-math.pi/2,0)*src).LookVector)>.999)
 assert(not api.ResumePosition(p,b,192))
 assert(state(p).Ores.Grade0==1 and not state(p).ReturnSpot)
 api.TrackPosition(p,model)
 assert(api.save(p,true))
 p=player(uid)
 p.Character=model
 assert(grid.bindPlot(api.Mine(p),a)==0)
 assert(api.ResumePosition(p,a,192))
 assert((root.Position-src.Position).Magnitude<.01 and root.CFrame.LookVector:Dot(src.LookVector)>.999)
 local t2,c2=api.BeginDig(p)
 t2("Terrain_Soil",ticks+1,2)
 hum.Health=0
 api.TrackPosition(p,model)
 c2()
 local d=state(p)
 for _,n in d.Ores do assert(n==0) end
 assert(next(d.TerrainRemainder)==nil and d.Coins==450 and d.Gems==33)
 assert(api.save(p,true))
 p=player(uid)
 assert(not api.ResumePosition(p,a,192))
 assert(state(p).Ores.Grade0==0)
 local guest=player(-712892)
 fill(guest)
 assert(api.Visit(guest,p))
 fill(guest)
 guest.Character=model
 api.TrackPosition(guest,model)
 assert(state(guest).Ores.Grade0==0)
 api.ReturnHome(guest)
 assert(state(guest).Ores.Grade0==1)
 return "OK: resume, death, late reward, guest separation"
end
local ok,result=pcall(run)
model:Destroy()
assert(ok,result)
return result
