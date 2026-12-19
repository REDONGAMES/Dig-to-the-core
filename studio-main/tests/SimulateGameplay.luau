-- Output keyed by seed/width. Values are mining minutes, focus minutes, sale count,
-- depths at first sale, large shovel, pick, lava, pulse, drill and rebirth eligibility,
-- purchases, catalog entries in plan and gross income.
-- Edit-mode economy model. Synthetic vertical square shafts, no admin, rig or bonus income.
-- Return when full or when the next purchase is affordable, then sell.
-- One starter pet, all bags, coolers, speed ranks and tools. No individual gear enhancements.
-- Focus time reported separately. No travel, downtime, edge wear, liquid flow or heat included. Times are idealized.
local rs=game.ReplicatedStorage
local shop=require(rs.ToolCatalog:Clone())
local ores=require(rs.OreCatalog:Clone())
local pet=rs.PetProgression:Clone()
pet.Source=pet.Source:gsub("game.ReplicatedStorage.ToolCatalog","game.ReplicatedStorage.ToolCatalog:Clone()")
local pets=require(pet)
pet:Destroy()
local cash=shop.cash
local layout=game.ServerScriptService.DigServer.DepositLayout:Clone()
layout.Source=layout.Source:gsub("local hud=[^\n]+","local hud={}"):gsub('game.ReplicatedStorage:WaitForChild%("MineDiscovery"%)','{}')
local deposits=require(layout)
local order={}
local function add(name,price,row)
 table.insert(order,{name=name,price=price,row=row})
end
for r,track in shop.tracks do
 for _,key in track do if key~="Spade" then add(key,shop.tools[key].cost,r) end end
end
for i,price in shop.bagPrices do add("Bag"..(i+1),price,"bag") end
for i,price in shop.lampPrices do add("Lamp"..(i+1),price) end
for i,price in shop.focusPrices do add("Focus"..i,price,"focus") end
for i,price in shop.speedPrices do add("Speed"..i,price,"speed") end
local prices=assert(game.ServerScriptService.HUDData.Source:match("local coolerCosts={(.-)}"))
local tier=1
for price in prices:gmatch("%d+") do tier+=1 add("Cooler"..tier,cash.purchasePrice(tonumber(price))) end
add("Pet",pets.machines[1].price)
table.sort(order,function(a,b)
 if cash.less(a.price,b.price) then return true end
 if cash.less(b.price,a.price) then return false end
 return a.name<b.name
end)
local geology=require(game.ServerScriptService.DigServer.Geology:Clone())
local bySlot={}
for name,value in require(rs.MineScale).Palette do bySlot[value]=name end
local R=require(rs.CoreRebirth:Clone())
local runs={}
for seed=1,4 do
local veins={}
local mine={x=225,z=225,seed=53421*seed,layouts={}}
for i=0,312 do
 if i%10==0 then task.wait() end
 for _,e in deposits.generate(mine,i,i==312 and 32 or 64) do
  if not e.template and e.name~="SharedGem" and math.max(math.abs(e.pos.X-225),math.abs(e.pos.Z-225))<=12 then
   local d=math.floor(-e.pos.Y/4)*4
   veins[d]=veins[d] or {}
   table.insert(veins[d],e)
  end
 end
end
for _,width in {8,12,16} do
 local wallet,index,seconds,speed=0,1,0,0
 local owned={"Spade"}
 local bagTier,focus,used,trips,focusTime=1,0,0,0,0
 local stored,earned,quarters=0,0,0
 local function bank()
  wallet=cash.add(wallet,stored) earned=cash.add(earned,stored)
  stored=0 used=0
 end
 local carry={}
 local log={}
 local p={GetAttribute=function(_,k) return if k=="MiningSpeedTier" then speed else 0 end}
 for d=0,19996,4 do
  if d%1024==0 then task.wait() end
  local base,sample=geology.slice(mine.seed,d+2)
  local cells,goods={},{}
  local start=-math.floor(width/8)*4+2
  for x=start,start+width-4,4 do for z=start,start+width-4,4 do
   local kind=assert(bySlot[if sample then sample(x,z) else base])
   cells[kind]=(cells[kind] or 0)+1
   if kind=="Lava" and not log.firstLava then log.firstLava=d end
  end end
  for kind,count in cells do
   local key="Terrain_"..kind
   local best=math.huge
   for _,id in owned do
    local item=shop.tools[id]
    local radius=if kind=="Soil" then item.soil elseif kind=="Liquid" or kind=="Lava" then item.liquid or item.rock else item.rock
    local area=math.min(width^2,math.pi*radius^2)
    local swings=math.ceil(count*16/area)*shop.hits(item,key,d+2,1)
    best=math.min(best,swings*shop.interval(id,1,p))
   end
   seconds+=best
   local slot=ores.harvestKey(key,d+2)
   local units=(carry[slot] or 0)+count*(if d==0 then 32 else 64)/ores.volumePerUnit
   carry[slot]=units%1
   goods[slot]=(goods[slot] or 0)+math.floor(units)
  end
  for _,e in veins[d] or {} do
   if math.max(math.abs(e.pos.X-224-(start+width/2-2)),math.abs(e.pos.Z-224-(start+width/2-2)))<=width/2 then goods[e.name]=(goods[e.name] or 0)+(e.units or 1) end
  end
  for key,qty in goods do
   local item=assert(ores.goodsByKey[key],key)
   if item.terrain then
    local income
    income,quarters=ores.amount(item,qty,quarters)
    stored=cash.add(stored,income)
    used+=qty
   else
    local income=ores.amount(item,qty)
    wallet=cash.add(wallet,income) earned=cash.add(earned,income)
   end
  end
  if used>=shop.capacity(bagTier,p) or d==19996 or (order[index] and not cash.less(cash.add(wallet,stored),order[index].price)) then
   trips+=1 focusTime+=shop.focusSeconds((d+4)/20000,focus,p)
   bank()
   if not log.firstSale then log.firstSale=d+4 end
  end
  if not log.rebirth and d+4>=R.goal(0) and not cash.less(earned,R.coinGoal(0)) then log.rebirth=d+4 end
  while order[index] and not cash.less(wallet,order[index].price) do
   local item=order[index]
   wallet=cash.sub(wallet,item.price)
   if item.row=="speed" then speed+=1 elseif item.row=="bag" then bagTier+=1 elseif item.row=="focus" then focus+=1 elseif item.row then owned[item.row]=item.name end
   log[item.name]=d+4
   index+=1
  end
 end
 log.minutes=math.floor(seconds/60)
 log.bought=index-1
 runs[seed..'/'..width]={log.minutes,math.floor(focusTime/60),trips,log.firstSale,log.LargeSpade,log.Pick,log.firstLava,log.Pulse,log.Drill,log.rebirth,log.bought,#order,tostring(earned)}
end
end
layout:Destroy()
return game.HttpService:JSONEncode(runs)
