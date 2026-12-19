-- Run in Studio Edit. All players and balances are isolated.
assert(not game.RunService:IsRunning())
local ss,rs=game.ServerScriptService,game.ReplicatedStorage
local source=ss.HUDData.Source:gsub('Instance%.new%("RemoteEvent"%)','{OnServerEvent={Connect=function() end},FireClient=function() end}'):gsub('game%.ReplicatedStorage%.HUD16Action:FireClient','mockFire')
source='local function mockFire(...) end\n'..source
local first=assert(source:find("local Config=",1,true))
local last=assert(source:find("local profiles,loading",first,true))
local fake=[=[
local Config={MineAdmins={[-3]=true}}
local Archive=require(game.ServerScriptService.MineArchive:Clone())
local studio,persistent=true,false
local store=nil
]=]
local mod=ss.HUDData:Clone()
local ore=rs.OreCatalog:Clone()
ore.Parent=mod
source=source:sub(1,first-1)..fake..source:sub(last)
source=source:gsub('script.Parent.RewardBook','game.ServerScriptService.RewardBook')
source=source:gsub('game.ReplicatedStorage:WaitForChild%("OreCatalog"%)','script.OreCatalog')
source=source:gsub('WaitForChild%("ToolCatalog"%)','WaitForChild("ToolCatalog"):Clone()')
source=source:gsub("return api\n","api.testProfiles=profiles api.testValid=valid api.testSettle=settleInventory return api\n")
source=source:gsub('WaitForChild%("PetProgression"%)','WaitForChild("PetProgression"):Clone()')
mod.Source=source
local api=require(mod)
local cat=require(ore)
local function player(id)
 local p={UserId=id,Parent=game.Players,Name="Test"..id,Site="PlotA",MineReady=true}
 function p:GetAttribute(k)return self[k]end
 function p:SetAttribute(k,v)self[k]=v end
 function p:Kick(msg)error(msg)end
 function p:GetJoinData()return {}end
 api.load(p)
 return p
end
local p,g,a=player(-1),player(-2),player(-3)
local function data(pl)return api.testProfiles[pl].d end
local d=data(p)
assert(cat.volumePerUnit==256 and cat.byKey.Quartz.price==3875)
local function dig(n)
 local take,commit=api.BeginDig(p)
 assert(take("Terrain_Soil",n*255,0)==n*255)
 commit()
end
dig(3) assert(not d.Ores.Grade0)
dig(1) assert(d.Ores.Grade0==1)
assert(api.SellAll(p,19)==0 and api.SellAll(p,18)==18)
for i=1,3 do dig(4) assert(api.SellAll(p)==19) end
assert(d.Coins==75)
dig(4*100)
assert(not api.BeginDig(p))
local q={name="Quartz",units=5}
assert(api.Collect(p,q) and not api.Collect(p,q))
assert(q.gemPayout==20 and d.Gems==20)
assert(q.coinPayout==19375 and d.Coins==19450 and not d.Ores.Quartz)
assert(api.SellAll(p)==1875)
api.CollectLayer(a,{{name="Quartz"},{name="Quartz",units=3}})
assert(data(a).Coins==15500)
assert(api.Visit(g,p))
assert(api.Collect(g,{name="Quartz"}) and data(g).Coins==3875)
assert(d.Gems==24)
local prev=d.Gems
assert(api.Collect(g,{name="SharedGem"}) and d.Gems==prev+1)
local take,commit,sell=api.BeginRig(p,"PlotA")
take("Terrain_Stone",16*255,400)
assert(sell({name="Quartz"}))
local payout,members=commit()
assert(payout==3875 and members==2 and d.Gems==prev+5)
assert(d.Coins+data(g).Coins==19450+1875+3875*2)
assert(api.SellAll(g)==1250 and api.SellAll(p)==1250)
local old=data(a)
old.TerrainUnit=nil old.Coins=0 old.Ores={Quartz=2,Grade0=3}
old.TerrainRemainder={Grade0=12*255*64}
old.RigRemainder={Grade0=8*255*64}
assert(api.testValid(old))
api.testSettle(a,old) api.testSettle(a,old)
assert(api.testValid(old) and old.Coins==7750 and old.Ores.Grade0==15 and old.RigStock.Grade0==2)
assert(api.SellAll(a)==318 and old.QuarterCoin==3)
old.TerrainUnit=512 old.HalfCoin=1 old.QuarterCoin=nil
old.Ores={Grade0=1} old.RigStock={Grade300=1}
old.TerrainRemainder={Grade0=6*255*64}
assert(api.testValid(old))
api.testSettle(a,old) api.testSettle(a,old)
assert(old.Ores.Grade0==3 and old.RigStock.Grade300==2 and old.QuarterCoin==2)
assert(old.TerrainRemainder.Grade0==2*255*64 and api.testValid(old))
assert(api.SellAll(a)==1306 and old.QuarterCoin==3)
assert(cat.terrainSale({Quartz=2,Grade0=4},nil,nil,p)==75)
assert(cat.quote({Grade19000=160,Grade0=2})=="7200000000000037")
assert(#cat.list==100 and cat.byKey.RedStoneOfAja.price=="38750000000000000")
local solo=player(-4)
for _,item in ipairs(cat.list) do
 local e={name=item.key}
 local balance=data(solo).Gems
 assert(api.Collect(solo,e) and e.coinPayout==item.price,item.key)
 assert(e.gemPayout and e.gemPayout>0 and data(solo).Gems==balance+e.gemPayout,item.key)
 assert(not api.Collect(solo,e))
end
assert(data(solo).Gems>0)
mod:Destroy()
return "PASS: 100 payouts, dig, auto sale, capacity, carry, group, rig, migration, large totals"
