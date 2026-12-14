-- Run on a Studio Play server with StudioPersistence disabled.
local server=game.ServerScriptService
local run=game:GetService("RunService")
assert(run:IsStudio() and run:IsServer() and not require(server.HUDConfig).StudioPersistence)
local api=require(server.HUDData)
local catalog=require(game.ReplicatedStorage.ToolCatalog)
local p={UserId=-452,Parent=game.Players}
function p:SetAttribute(key,value) self[key]=value end
local function state() return game.HttpService:JSONDecode(p.HUD16State) end
api.load(p)
assert(api.ActiveTool(p)=="Master")
api.ToolAction(p,"toolBuy","Spade")
assert(not state().Tools.levels.Spade and state().Coins==0)
api.ChangeCurrency(p,"Coins",500)
local balance=500
for _,id in catalog.order do
 if id~="Master" then
  api.ToolAction(p,"toolBuy",id)
  balance-=catalog.tools[id].cost
  api.ToolAction(p,"toolBuy",id)
 end
 assert(state().Coins==balance and api.ActiveTool(p)==id)
 for lv,cost in catalog.upgrades do
  api.ToolAction(p,"toolUpgrade",id,lv)
  api.ToolAction(p,"toolUpgrade",id,lv)
  balance-=cost
  assert(state().Tools.levels[id]==lv+1 and state().Coins==balance)
  assert(catalog.interval(id,lv+1)<catalog.interval(id,lv))
 end
 api.ToolAction(p,"toolUpgrade",id,#catalog.upgrades+1)
 assert(state().Coins==balance)
end
for tier,cost in catalog.bagPrices do
 api.ToolAction(p,"bagUpgrade","Steel",tier)
 api.ToolAction(p,"bagUpgrade","Steel",tier)
 balance-=cost
 assert(state().Bag==tier+1 and state().Coins==balance)
end
api.ToolAction(p,"toolEquip","Master")
assert(state().Tools.active=="Master" and state().Coins==balance)
api.save(p,true)
return "Workshop checks passed"
