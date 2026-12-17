-- Edit-mode economy model. Synthetic vertical square shafts, no admin, rig or bonus income.
-- Sell at each 4-stud step, purchase the cheapest outstanding item first.
-- One starter pet, all bags, coolers, speed ranks and tools. No individual gear enhancements.
-- No travel, downtime, edge wear, liquid flow or heat included. Times are idealized.
local rs=game.ReplicatedStorage
local shop=require(rs.ToolCatalog:Clone())
local ores=require(rs.OreCatalog:Clone())
local pets=require(rs.PetProgression:Clone())
local cash=shop.cash
local layout=game.ServerScriptService.DigServer.DepositLayout:Clone()
layout.Source=layout.Source:gsub("^local hud=[^\n]+","local hud={}"):gsub('game.ReplicatedStorage:WaitForChild%("MineDiscovery"%)','{}')
local deposits=require(layout)
local order={}
local function add(name,price,row)
 table.insert(order,{name=name,price=price,row=row})
end
for r,track in shop.tracks do
 for _,key in track do if key~="Spade" then add(key,shop.tools[key].cost,r) end end
end
for i,price in shop.bagPrices do add("Bag"..(i+1),price) end
for i,price in shop.speedPrices do add("Speed"..i,price,"speed") end
local prices=assert(game.ServerScriptService.HUDData.Source:match("local coolerCosts={(.-)}"))
local tier=1
for price in prices:gmatch("%d+") do tier+=1 add("Cooler"..tier,tonumber(price)) end
add("Pet",pets.machines[1].price)
table.sort(order,function(a,b)
 if cash.less(a.price,b.price) then return true end
 if cash.less(b.price,a.price) then return false end
 return a.name<b.name
end)
local geology=require(game.ServerScriptService.DigServer.Geology:Clone())
local bySlot={}
for name,value in require(rs.MineScale).Palette do bySlot[value]=name end
local runs={}
for seed=1,4 do
local veins={}
local mine={x=225,z=225,seed=53421*seed,layouts={}}
for i=0,312 do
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
 local carry={}
 local log={}
 local p={GetAttribute=function(_,k) return if k=="MiningSpeedTier" then speed else 0 end}
 for d=0,19996,4 do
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
  wallet=cash.add(wallet,ores.quote(goods))
  while order[index] and not cash.less(wallet,order[index].price) do
   local item=order[index]
   wallet=cash.sub(wallet,item.price)
   if item.row=="speed" then speed+=1 elseif item.row then owned[item.row]=item.name end
   log[item.name]=d+4
   index+=1
  end
 end
 log.minutes=math.floor(seconds/60)
 log.bought=index-1
 runs[seed..'/'..width]=log
end
end
layout:Destroy()
return runs
