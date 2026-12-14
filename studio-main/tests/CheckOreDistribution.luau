-- Run on the Studio server during Play after installing both mine scripts.
assert(game:GetService("RunService"):IsStudio())
local d=require(game.ServerScriptService.DigServer.DepositLayout)
local cat=require(game.ReplicatedStorage.OreCatalog)
local seen,mix={},{}
local total=0
for seed=1,4 do
 local m={seed=seed*53421,x=225,z=225,layouts={}}
 for i=0,312 do
  local list=d.generate(m,i,i==312 and 32 or 64)
  local expectedOres=if i<4 then 0 elseif i==4 then 50 elseif i==312 then 80 else 160
  local relics=0
  assert(#list==expectedOres+(if i==312 then 1 else 2))
  for _,entry in ipairs(list) do
   if entry.name=="Relic" then
    relics+=1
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
  assert(relics==(if i==312 then 1 else 2))
  m.layouts[i]=nil
 end
end
for _,ore in ipairs(cat.list) do assert(seen[ore.key],ore.key) end
assert(total==197000 and #cat.list==100)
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
