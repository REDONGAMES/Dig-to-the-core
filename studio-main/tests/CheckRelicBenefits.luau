-- Isolated archive, switch, economy and tool tests in Edit mode.
assert(not game.RunService:IsRunning())
local shop=require(game.ReplicatedStorage.ToolCatalog:Clone())
local archive=require(game.ServerScriptService.MineArchive:Clone())
local data=game.ServerScriptService.HUDData.Source
local function slice(a,b)
 local i=assert(data:find(a,1,true))
 return data:sub(i,assert(data:find(b,i+1,true))-1)
end
local m=Instance.new("ModuleScript")
m.Source=[==[return function(shop,Archive)
local api={IsMineAdmin=function() return false end}
local profiles={}
local H=game.HttpService
local P=game.Players
local function user(id)
 local p={UserId=id,SetAttribute=function(s,k,v) s[k]=v end,GetAttribute=function(s,k) return s[k] end}
 local home={Bag=1,Gems=0,Relics={DieselCar=true},BestDepth=0,Coins=0,Ores={Grade0=1}}
 profiles[p]={home=home,d=home,mine=Archive.new(id)}
 return p
end
local owner,guest=user(10),user(20)
local mine=profiles[owner].mine
local function get(p) return profiles[p].d end
local cash=shop.cash
local oreCatalog=require(game.ReplicatedStorage.OreCatalog:Clone())
]==]..slice("local function lampState(s)","local function loseBag(")..slice("local function trackCoins(","local function settleInventory(")..slice("function api.SellAll","local function collect(pl")..[==[
local function manual(i)
 Archive.mark(mine,math.floor(shop.relics[i][2]/64),399,true,true)
end
Archive.mark(mine,31,399,true)
sync(owner)
assert(shop.effects(owner).count==0 and shop.effects(owner).move==1)
for i,r in ipairs(shop.relics) do
 manual(i)
 api.RefreshRelics(owner,r[1])
 assert(shop.effects(owner).count==i and shop.effects(owner)[r[5]]==r[6])
end
profiles[owner].mine=Archive.open(Archive.pack(mine))
sync(owner)
local personal=profiles[guest].d
profiles[guest].host=owner
-- Four 256-stud soil units total 75 coins before the 10% relic bonus.
profiles[guest].d={Bag=1,Gems=0,RigStock={},Ores={Grade0=4},Coins=0}
sync(guest)
assert(shop.effects(guest).mask==1023 and shop.capacity(1,guest)==12)
assert(shop.capacity(25,guest)==4200)
assert(shop.saleValue("1000000000000000001",guest,true)=="1300000000000000001")
assert(api.SellAll(guest,75)==0 and api.SellAll(guest,82)==82)
assert(get(guest).Ores.Grade0==0 and get(guest).QuarterCoin==0)
assert(get(guest).Coins==82 and personal.Coins==0 and get(owner).Coins==0)
local normal=shop.tools.Drill
local buff=shop.radius(normal,guest)
assert(buff~=normal and buff.rock==normal.rock*1.1)
assert(shop.interval("Drill",1,guest)<shop.interval("Drill",1))
assert(shop.interval("Master",1,guest)==shop.interval("Master",1))
profiles[guest].host=nil
profiles[guest].d=personal
sync(guest)
assert(shop.effects(guest).mask==0 and shop.capacity(1,guest)==10)
assert(shop.effects(owner).count==10)
return "10 direct recoveries, legacy flag, save/load, guest switch, payouts, capacity and tools OK"
end]==]
local ok,res=pcall(require(m),shop,archive)
m:Destroy()
assert(ok,res)
return res
