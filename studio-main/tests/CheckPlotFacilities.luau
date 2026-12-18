-- Edit-mode test: no external writes, three full bags, a visitor and a separate plot.
assert(not game.RunService:IsRunning())
local data=game.ServerScriptService.HUDData.Source
local service=game.ServerScriptService.HUDService.Source
local function section(s,a,b)
 local i=assert(s:find(a,1,true),a)
 return s:sub(i,assert(s:find(b,i+1,true),b)-1)
end
local dig=game.ServerScriptService.DigServer.Source
assert(dig:find("prompt.Enabled=active~=nil\n",1,true))
assert(dig:find("active.rigDepth+4>maxDepth",1,true))
local menu=game.StarterPlayer.StarterPlayerScripts.FacilityMenu.Source
local reason=assert(loadstring(section(menu,"local function rigLimit","local function open").."return rigLimit"))()
local rig={RigDepth=796,MaxRigDepth=800,GetAttribute=function(self,key) return self[key] end}
assert(not reason(rig))
rig.RigDepth=800
assert(reason(rig):find("한도"))
rig.BlockedRelic="test"
assert(reason(rig):find("유물"))
local m=Instance.new("ModuleScript")
m.Source=[==[return function()
local P=game.Players
local oreCatalog=require(game.ReplicatedStorage.OreCatalog:Clone())
local shop=require(game.ReplicatedStorage.ToolCatalog:Clone())
local cash=shop.cash
local api,profiles={},{}
local function sync() end
local function trackCoins() end
local function get(p) return profiles[p].d end
function api.Host(p) return profiles[p].host or p end
local function user(id,host,site)
 local p={UserId=id,Parent=P,GetAttribute=function(self,key) if key=="PlotRelicMask" then return self.mask or 0 end return site or "PlotA" end}
 profiles[p]={host=host,d={Coins=0,Bag=1,Ores={Iron=10},Gems=0}}
 return p
end
local owner=user(10)
local a,b,other,away=user(11,owner),user(12,owner),user(13,nil,"PlotB"),user(14,owner,"PlotD")
]==]..section(data,"-- Facilities are stored","function api.BeginDig")..[==[
assert(not api.BeginRig(a,"PlotA"))
assert(not api.BeginRig(owner,"PlotB"))
local take,commit,sell=api.BeginRig(owner,"PlotA")
assert(take("Terrain_Soil",255*8,2)==255*8)
local total,n=commit()
assert(n==3 and total==0 and not commit())
take,commit,sell=api.BeginRig(owner,"PlotA")
take("Terrain_Soil",255*8,2)
local ore={name="Quartz",units=5}
assert(sell(ore) and not sell(ore) and not sell({name="SharedGem"}) and not sell({name="Relic"}))
total,n=commit()
assert(n==3 and total==oreCatalog.quote({Grade0=1,Quartz=5}))
local earned=0
for _,p in {owner,a,b} do
 local w=get(p)
 assert(w.Ores.Iron==10 and not w.Ores.Quartz and math.abs(w.Coins-total/3)<1)
 earned+=w.Coins
end
assert(earned==total and get(other).Coins==0 and get(away).Coins==0)
-- Only the guest has the 20% rig bonus. Preserve both other shares.
local before={get(owner).Coins,get(a).Coins,get(b).Coins}
a.mask=128
take,commit,sell=api.BeginRig(owner,"PlotA")
assert(sell({name="Quartz",units=300}))
local base=oreCatalog.quote({Quartz=300})/3
local paid,members=commit()
assert(members==3 and not commit())
assert(get(owner).Coins-before[1]==base and get(b).Coins-before[3]==base)
assert(get(a).Coins-before[2]==base+math.floor(base/5))
assert(paid==3*base+math.floor(base/5))
a.mask=0
local big="987654321012345678901"
local q,r=splitCoins(big,3)
assert(cash.add(cash.times(q,3),r)==big)
local d=get(owner)
d.Coins=0
api.BuyCooler(owner,1)
assert(not d.CoolerTier)
d.Coins="1000000000000000"
assert(not api.BuyCooler(a,1))
for tier=1,4 do
 local current,percent,price,nextRate=api.Cooler(a)
 assert(current==tier and nextRate>percent)
 local target=cash.sub(d.Coins,price)
 assert(api.BuyCooler(owner,tier) and not api.BuyCooler(owner,tier))
 assert(d.Coins==target and api.Cooler(b)==tier+1)
end
assert(not api.BuyCooler(owner,5) and api.Cooler(other)==1)
local pets,mineScale,burnPerSecond={},{Studs=20000},10
]==]..section(service,"local contactSeconds","local function fail")..[==[
local function sample(c,contact,heat)
 local state={equipped={},heat=heat or 0,cooling=c}
 local dmg=tickHeat(state,20000,1,contact)
 return state.heat,dmg
end
assert(math.abs(sample(70)/sample(0)-.3)<1e-6)
for _,key in {"Liquid","Lava"} do
 local _,damage=sample(70,key,100)
 assert(math.abs(damage-3)<1e-5)
end
-- A real 16 x 16 x 4 rig slice, bypassing the full manual inventory.
local V=Vector3.new
local HALF,DEPTH=75,20000
local hud=api
local tools=require(game.ReplicatedStorage.ToolCatalog:Clone())
local scale=require(game.ReplicatedStorage.MineScale:Clone())
local resourceBySlot={[1]="Terrain_Soil"}
local function extend() end
function api.BeginDig() error("rig tried to use personal inventory") end
function api.RecordDig() end
local archive={write=function() end}
local deposits={reveal=function(_,_,_,half,_,sale) assert(half==8 and sale) end}
local terrain={}
function terrain:ReadVoxelChannels()
 local function channel(v)
  local t={}
  for i=1,4 do t[i]={table.create(4,v)} end
  return t
 end
 return {SolidOccupancy=channel(1),SolidMaterialIndex=channel(1),LiquidOccupancy=channel(0)}
end
function terrain:WriteVoxelChannels() end
]==]..section(dig,"local function roundWeight","-- The rig cuts")..[==[
local mine={x=0,z=0,cx=0,cz=0,wear={},archive={volume=0},plot={Name="PlotA"}}
local region=Region3.new(V(-8,-8,-8),V(8,-4,8))
local volume,cleared=excavate(mine,{Position=V(0,-4,0),Normal=Vector3.yAxis},owner,{soil=8,rock=8,half=8},false,region)
assert(volume==1024 and cleared and mine.rigIncome==75 and mine.rigMembers==3)
return {members=n,paid=total,tiers=5,fullBag=true,rigVolume=volume}
end]==]
local ok,res=pcall(require(m))
m:Destroy()
assert(ok,res)
return res
