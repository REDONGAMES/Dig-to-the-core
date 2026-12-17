-- Run on the Studio server during Play after installing both mine scripts.
assert(game:GetService("RunService"):IsStudio())
local d=require(game.ServerScriptService.DigServer.DepositLayout)
local cat=require(game.ReplicatedStorage.OreCatalog)
local seen,mix={},{}
local total=0
local order={"DieselCar","PharaohTomb","DavyJonesShip","PoseidonTrident","TrojanHorse","NoahsArk","Tyrannosaurus","Megalodon","UFO","TimeMachine"}
local previous={}
for seed=1,4 do
 local m={seed=seed*53421,x=225,z=225,layouts={}}
 local number,gemTotal=0,0
 for i=0,312 do
  local list=d.generate(m,i,i==312 and 32 or 64)
  local expectedOres=if i<4 then 0 elseif i==4 then 75 elseif i==312 then 120 else 240
  local relics,gems=0,0
  local cells={}

  for _,entry in ipairs(list) do
   assert(not cells[entry.cell])
   cells[entry.cell]=true
   if entry.name=="SharedGem" then
    assert(not entry.units)
    gems+=1
    assert(-entry.pos.Y>=300 and -entry.pos.Y<20000)
    for _,other in list do
     if other~=entry and not other.template then assert((other.pos-entry.pos).Magnitude>=8) end
    end
   elseif entry.name=="Relic" then
    assert(not entry.units)
    relics+=1
    number+=1
    assert(entry.artifact==order[number] and -entry.pos.Y==math.min(2000*number,19000))
    assert(math.floor(-entry.pos.Y/64)==i and entry.cell==399)
    assert(not previous[number] or previous[number]~=entry.pos)
    previous[number]=entry.pos
    local size=entry.template:GetExtentsSize()
    for _,x in {-1,1} do for _,z in {-1,1} do
     local p=entry.box*Vector3.new(x*size.X/2,0,z*size.Z/2)
     assert(math.abs(p.X-m.x)<=71.001 and math.abs(p.Z-m.z)<=71.001)
    end end
    if number==8 then assert(math.abs(size.X-138)<.01) end
   else
    local ore=cat.byKey[entry.name]
    local depth=-entry.pos.Y
    assert(depth>=300 and ore and ore.depth<=depth and depth<20000)
    local function zone(v) return v<2500 and 1 or v<7250 and 2 or v<12000 and 3 or v<16000 and 4 or 5 end
    local key=zone(depth).."/"..zone(ore.depth)
    mix[key]=(mix[key] or 0)+1
    seen[entry.name]=true
    total+=1
   end
  end
  assert(gems<=(if i<4 then 0 elseif i==4 then 1 elseif i==312 then 2 else 4))
  gemTotal+=gems
  assert(relics<=1 and #list==expectedOres+relics+gems)
  m.layouts[i]=nil
 end
 assert(number==10 and gemTotal>360 and gemTotal<600)
end
for _,ore in ipairs(cat.list) do assert(seen[ore.key],ore.key) end
assert(total==295500 and #cat.list==100)
assert(cat.byKey.Lapis.mesh=="LapisLazuli")
local expected={{1},{.15,.85},{.15,.15,.70},{.02,.06,.12,.80},{.01,0,0,.19,.80}}
for zone,weights in ipairs(expected) do
 local count=0
 for origin=1,5 do count+=mix[zone.."/"..origin] or 0 end
 assert(count>0)
 for origin=1,5 do
  local key=zone.."/"..origin
  local ratio=(mix[key] or 0)/count
  local target=weights[origin] or 0
  assert(if target==0 then ratio==0 else ratio>0 and math.abs(ratio-target)<.02,key)
 end
end
return {total=total,types=#cat.list,mix=mix}
