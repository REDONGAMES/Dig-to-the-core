-- Studio Play server only. Fake profile, no DataStore writes or player changes.
local server=game.ServerScriptService
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsServer())
assert(not require(server.HUDConfig).StudioPersistence)
local hud=require(server.HUDData)
local catalog=require(game.ReplicatedStorage.OreCatalog)
local p={UserId=-999,Parent=game.Players}
function p:SetAttribute(key,value) self[key]=value end
local function state() return game.HttpService:JSONDecode(p.HUD16State) end
hud.load(p)
local voxel=255
local take,commit=hud.BeginDig(p)
for _,item in catalog.goods do
 if item.key:match("^Terrain_") then assert(take(item.key,voxel*16)==voxel*16) end
end
take("Terrain_Soil",voxel*8)
commit()
assert(hud.Collect(p,{name="Quartz"}))
assert(hud.Collect(p,{name="Relic"}))
local d=state()
assert(d.Ores.Terrain_Soil==1 and d.Ores.Quartz==1 and next(d.Relics))
local first=catalog.quote(d.Ores)
assert(hud.SellAll(p)==first and hud.SellAll(p)==0)
assert(state().Coins==first and next(state().Relics))
local collect,finish=hud.BeginDig(p)
assert(collect("Terrain_Soil",voxel*8)==voxel*8)
assert(collect("Terrain_Stone",voxel*160)==voxel*144)
assert(collect("Terrain_Lower",voxel)==0)
finish()
assert(not hud.BeginDig(p))
local ore={name="Quartz"}
assert(not hud.Collect(p,ore) and not ore.collected)
local second=catalog.quote(state().Ores)
assert(hud.SellAll(p)==second and hud.Collect(p,ore))
assert(not hud.Collect(p,ore))
local cash=require(game.ReplicatedStorage.ToolCatalog).cash
local third=catalog.goodsByKey.Quartz.price
assert(hud.SellAll(p)==third and state().Coins==cash.add(cash.add(first,second),third))
assert(catalog.harvestKey("Terrain_Lava",320)=="Melt320")
assert(catalog.goodsByKey.Melt320.price==9000)
local cut,save=hud.BeginDig(p)
cut("Terrain_Soil",16*255,20)
cut("Terrain_Soil",16*255,260)
save()
assert(hud.SellAll(p)==2575)
hud.save(p,true)
return "Terrain, mixed sales, carry, capacity and retries passed"
