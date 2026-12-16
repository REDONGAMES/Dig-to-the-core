-- Reference route. Depth affects the goods, never eligibility to purchase.
local tools=require(game.ReplicatedStorage.ToolCatalog)
local ores=require(game.ReplicatedStorage.OreCatalog)
local cash=tools.cash
local balance=0
local function trade(depth,qty,id)
 local key=ores.harvestKey("Terrain_Soil",depth)
 balance=cash.add(balance,ores.quote({[key]=qty}))
 local price=tools.tools[id].cost
 assert(not cash.less(balance,price),id)
 balance=cash.sub(balance,price)
end
trade(0,4,"LargeSpade")
trade(40,12,"PowerSpade")
trade(150,16,"Pick")
trade(260,8,"Pulse")
assert(balance==960)
assert(ores.goodsByKey[ores.harvestKey("Terrain_Lava",320)].price==9000)
for _,ore in ores.list do
 local key=ores.harvestKey("Terrain_Stone",math.max(300,ore.depth))
 assert(cash.times(ore.price,2)==cash.times(ores.goodsByKey[key].price,7))
end
local amount=ores.quote({Grade19000=160,Grade0=1})
assert(amount=="4000000000000000075")
assert(cash.sub(amount,tools.tools.Gravity.cost)==75)
return "Reference route, all ore prices and mixed Qi sale passed"
