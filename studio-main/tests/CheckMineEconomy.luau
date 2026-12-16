-- Verify all terrain prices across the full mine.
local ores=require(game.ReplicatedStorage.OreCatalog)
local fixed={Soil=75,Stone=2500,Upper=400000,Lower=260000000,Liquid=200000000000,Iron="180000000000000",Lava=9000}
for kind,price in fixed do
 local material="Terrain_"..kind
 for depth=0,20000,4 do
  local key=ores.harvestKey(material,depth)
  assert(tostring(ores.goodsByKey[key].price)==tostring(price),key)
 end
end
assert(ores.quote({Grade0=1,Grade40=1,Grade260=1})==225)
assert(ores.quote({Grade320=1,Grade550=1,Grade2250=1})==7500)
assert(ores.quote({Melt320=1,Melt10800=1})==18000)
assert(#ores.list==100)
assert(ores.quote({Grade19000=160,Grade0=1})=="28800000000000075")
return "Fixed material prices and legacy sales passed"
