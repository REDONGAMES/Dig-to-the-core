-- Edit mode. Run actual purchase/validation code on an isolated profile.
assert(not game.RunService:IsRunning())
local data=game.ServerScriptService.HUDData.Source:gsub('Instance%.new%("RemoteEvent"%)','{OnServerEvent={Connect=function() end},FireClient=function() end}')
local ui=game.StarterPlayer.StarterPlayerScripts.FirstHUD.Source
local function part(source,a,b)
 local start=assert(source:find(a,1,true))
 return source:sub(start,assert(source:find(b,start+1,true))-1)
end
local m=Instance.new("ModuleScript")
local catalog=game.ReplicatedStorage.ToolCatalog:Clone()
catalog.Parent=m
m.Source=[===[return function()
local shop=require(script.ToolCatalog)
local cash=shop.cash
local oreCatalog={capacity=shop.bags}
local api={IsMineAdmin=function(p) return p.admin end}
local p={admin=false}
local d={Bag=1,Coins=0,Gems=0,Surface=false,Ores={},Pets={},Equipped={},Relics={},
 Tools={active="Spade",levels={Master=1,Spade=1}}}
local function get() return d end
local function sync() end
local function integer(n) return type(n)=="number" and n>=0 and n==math.floor(n) end
]===]..part(data,"local function validTools","function api.IsMineAdmin")
 ..part(data,"function api.ToolAction","function api.SelectSlot")
 ..part(data,"function api.UpgradeBag","function api.RemoveOre")
 ..part(data,"local function available","function api.BeginDig")
 ..[===[
local workshop=shop
]===]..part(ui,"local packs=","local workshop=require")
 ..part(ui,"for i=4,#workshop.bags","local function pouch")
 ..[===[
assert(#shop.bags==#shop.bagPrices+1)
assert(shop.bags[1]==10 and shop.bags[2]==20 and shop.bags[3]==40)
local h=game.HttpService
for i,price in ipairs(shop.bagPrices) do
 assert(valid(d) and d.Bag==i and packs[i] and shop.bags[i]<shop.bags[i+1])
 assert(cash.valid(price) and (i==1 or cash.less(shop.bagPrices[i-1],price)))
 d.Ores={Iron=shop.bags[i]}
 assert(available(d,p)==0)
 d.Coins=cash.sub(price,1)
 assert(not api.UpgradeBag(p,i+1) and d.Bag==i)
 d.Coins=cash.add(price,7)
 assert(not api.UpgradeBag(p,i+2))
 api.ToolAction(p,"bagUpgrade","Spade",i)
 api.ToolAction(p,"bagUpgrade","Spade",i)
 d=h:JSONDecode(h:JSONEncode(d))
 assert(valid(d) and d.Bag==i+1 and d.Coins==7)
 assert(available(d,p)==shop.bags[i+1]-shop.bags[i])
end
local last=d.Bag
api.ToolAction(p,"bagUpgrade","Spade",last)
assert(packs[last] and d.Bag==last and d.Coins==7)
d.Bag=last+1 assert(not valid(d))
d.Bag=1 p.admin=true d.Coins=10000
assert(not api.UpgradeBag(p,2) and available(d,p)==math.huge and d.Coins==10000)
return {tiers=last,max=shop.bags[last],first=shop.bagPrices[1],admin=true}
end]===]
local ok,result=pcall(require(m))
m:Destroy()
assert(ok,result)
return result
