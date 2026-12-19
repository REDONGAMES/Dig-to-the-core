-- Main Studio Edit. All instances are clones, no save writes.
assert(not game.RunService:IsRunning())
local server=game.ServerScriptService
local scale=require(game.ReplicatedStorage.MineScale)
local p=scale.Palette
local geology=require(server.DigServer.Geology:Clone())
local soil,rock,lava=0,0,0
for _,seed in {1,123,84501,770000} do
 for d=2,2602,4 do
  local base,sample=geology.slice(seed,d)
  for x=-70,70,10 do
   local v=sample and sample(x,0) or base
   if d<16 then assert(v==p.Soil) end
   if d>=300 then assert(v~=p.Soil,"deep soil "..d) end
   if d<300 and v==p.Soil then soil+=1 end
   if d<300 and v==p.Stone then rock+=1 end
   if v==p.Lava then lava+=1 end
  end
 end
end
assert(soil>0 and rock>0 and lava>0)
local src=server.HUDService.Source
local first=assert(src:find("local contactSeconds",1,true))
local last=assert(src:find("local function fail",first,true))
local tickHeat=assert(loadstring("local mineScale,burnPerSecond,pets=... "..src:sub(first,last-1).."return tickHeat"))(scale,10,{})
for _,initial in {0,50,99} do
 local lava={heat=initial,equipped={}}
 local cooled={heat=initial,equipped={},cooling=50}
 assert(tickHeat(lava,600,.1,"Lava")==1 and lava.heat==100)
 assert(tickHeat(cooled,600,.1,"Lava")==.5 and cooled.heat==100)
 assert(tickHeat(lava,0,1)==0 and lava.heat==82)
end
for kind,sec in {Liquid=2} do
 local depth=kind=="Lava" and 600 or 13500
 local s={heat=0,equipped={}}
 local cool={heat=0,equipped={},cooling=50}
 for i=1,sec*10 do
  assert(tickHeat(s,depth,.1,kind)<.00001)
  tickHeat(cool,depth,.1,kind)
 end
 assert(math.abs(s.heat-100)<.0001 and math.abs(cool.heat-50)<.0001)
 assert(math.abs(tickHeat(s,depth,.1,kind)-1)<.0001)
 assert(tickHeat(s,0,1)==0 and s.heat==82)
 local partial={heat=90,equipped={}}
 assert(math.abs(tickHeat(partial,depth,1,kind)-(1-sec*.1)*10)<.00001)
end
assert(not src:find("fitHelmet",1,true))
local model=Instance.new("Model")
local helmet=game.ServerStorage.DTC_MinerHelmet:Clone()
helmet.Parent=model
local hum=Instance.new("Humanoid",model)
local beam=helmet.Lens.Emitter.Headlamp
assert(not beam.Enabled)
local head=Instance.new("Part",model) head.Name="Head"
local pos=helmet.Lens.Emitter.Position
local me={Character=model,Site="PlotB",DTCDepth=35,LampPercent=1,GetAttribute=function(self,k) return self[k] end}
local light=game.StarterPlayer.StarterPlayerScripts.MineHelmetLight.Source
local a=assert(light:find("-- EquipmentShadowV1",1,true))
local b=assert(light:find("local elapsed",a,true))
local update=assert(loadstring("local me,script=... "..light:sub(a,b-1).."return helmet"))(me,model)
update(me)
assert(beam.Enabled and helmet.Lens.Material==Enum.Material.Neon)
assert((helmet.Lens.Emitter.Position-pos).Magnitude<.0001)
me.LampPercent=0 update(me)
assert(not beam.Enabled and helmet.Lens.Material==Enum.Material.SmoothPlastic)
me.InfiniteBattery=true update(me) assert(beam.Enabled)
me.DTCDepth=0 update(me) assert(not beam.Enabled)
model:Destroy()
return {soil=soil,rock=rock,lava=lava,heat="pass",helmet="pass"}
