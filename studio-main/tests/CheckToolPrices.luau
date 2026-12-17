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
local cash=shop.cash
assert(shop.tools.Pick.cost==1200 and shop.tools.Pulse.cost==2800 and shop.tools.Steel.cost==45000)
assert(cash.format(shop.tools.Gravity.cost)=="11Qa")
local function purchase(op,id,level,cost)
 local function buy() return api.ToolAction(p,op,id,level) end
 assert(state(p).Coins==0)
 -- Fund to one coin short, including string-valued prices.
 local left=cost
 local step=100000000000000
 while cash.less(step,left) do
  assert(api.ChangeCurrency(p,"Coins",step))
  left=cash.sub(left,step)
 end
 assert(api.ChangeCurrency(p,"Coins",tonumber(left)-1))
 local before=state(p).Coins
 assert(buy():find("필요") and state(p).Coins==before)
 assert(api.ChangeCurrency(p,"Coins",1))
 assert(buy() and state(p).Coins==0)
 assert(not buy() and state(p).Coins==0)
end
for row,track in ipairs(shop.tracks) do
 for i,id in ipairs(track) do
  if id=="Spade" then continue end
  local item=shop.tools[id]
  if i>1 then assert(cash.less(shop.tools[track[i-1]].cost,item.cost)) end
  purchase("toolBuy",id,0,item.cost)
  assert(state(p).Tools.active==id)
 end
end
for i,price in ipairs(shop.bagPrices) do
 purchase("bagUpgrade","Gravity",i,price)
 assert(state(p).Bag==i+1)
end
assert(api.save(p,true))
p=player(-6101)
assert(state(p).Bag==25 and state(p).Tools.active=="Rift" and state(p).Coins==0)
return "PASS: 26 tool purchases, 24 bags, shortfalls, repeated requests and reload"
