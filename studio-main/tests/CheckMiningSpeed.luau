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
local data=server.HUDData.Source
data=data:gsub('WaitForChild%("ToolCatalog"%)','WaitForChild("ToolCatalog"):Clone()')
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
 function p:Kick(msg)error(msg)end
 api.load(p)
 return p
end
local function state(p)return game.HttpService:JSONDecode(p.HUD16State)end
local shop=require(game.ReplicatedStorage.ToolCatalog:Clone())
local p=player(-6101)
local host=player(-6102)
local function upgrade(n,owner)
 return api.ToolAction(p,"speedUpgrade",owner or p.UserId,n)
end
assert(not api.IsMineAdmin(p) and state(p).Bag==1 and state(p).Tools.active=="Spade")
assert(upgrade(0):find("부족") or p.MiningSpeedTier==0)
local take,commit=api.BeginDig(p)
take("Terrain_Soil",255*16*10,2)
commit()
assert(not api.BeginDig(p))
assert(api.SellAll(p)==750)
assert(api.ToolAction(p,"toolBuy","LargeSpade",0) and state(p).Coins==450)
take,commit=api.BeginDig(p)
take("Terrain_Soil",255*16,2)
commit()
assert(api.SellAll(p)==75)
api.ToolAction(p,"bagUpgrade","LargeSpade",1)
assert(state(p).Bag==2 and state(p).Coins==25)
for tier,cost in ipairs(shop.speedPrices) do
 api.ChangeCurrency(p,"Coins",cost)
 upgrade(tier-1,host.UserId)
 assert(state(p).Coins==cost+25)
 assert(upgrade(tier-1):find("완료"))
 upgrade(tier-1)
 assert(state(p).Coins==25 and p.MiningSpeedTier==tier)
 for _,id in shop.order do
  for lv=1,5 do
   local ratio=shop.interval(id,lv)/shop.interval(id,lv,p)
   assert(math.abs(ratio-(if id=="Master" then 1 else 1+.02*tier))<1e-6,id)
  end
 end
end
upgrade(5)
assert(state(p).Coins==25 and state(p).SpeedTier==5)
assert(api.Visit(p,host) and p.MiningSpeedTier==0)
upgrade(0)
assert(state(host).Coins==0 and p.MiningSpeedTier==0)
api.ReturnHome(p)
assert(p.MiningSpeedTier==5 and api.save(p,true))
p=player(-6101)
assert(state(p).SpeedTier==5 and p.MiningSpeedTier==5 and state(p).Bag==2 and state(p).Coins==25)
return "PASS: 10 soil, sale, large shovel, bag, 700 speed comparisons, stale purchase, guest, reload"
