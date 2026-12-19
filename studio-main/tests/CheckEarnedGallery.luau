-- Studio server, isolated copy of an exhibit with a legacy automatic reward.
assert(game.RunService:IsStudio())
local d=require(game.ServerScriptService.DigServer.DepositLayout)
local archive=require(game.ServerScriptService.MineArchive)
local plot=Instance.new("Folder")
local gallery=Instance.new("Folder")
gallery.Name="RelicDisplays"
gallery.Parent=plot
local car=Instance.new("Model")
car.Name="04_DieselCar"
car.Parent=gallery
local m={plot=plot,x=2048,z=2048,cx=2048,cz=2048,archive=archive.new(123)}
d.init(m)
assert(car.Parent==nil)
m.owner={GetAttribute=function() return '{"Relics":{"DieselCar":true}}' end}
d.reset(m)
local i=31
archive.mark(m.archive,i,399,true)
-- Bonus gems and ores may follow the relic. Identify the reserved save cell.
local function restoreCar()
 for _,entry in d.generate(m,i) do
  if entry.cell==399 then
   assert(entry.template and entry.artifact=="DieselCar")
   d.restore(m,{entry},i)
   return entry
  end
 end
 error("DieselCar missing from section 31")
end
local e=restoreCar()
assert(car.Parent==nil and e.model and e.previouslyGranted and not e.collected)
archive.mark(m.archive,i,399,true,true)
d.reset(m)
local recovered=restoreCar()
assert(recovered.collected and not recovered.model)
assert(car.Parent==gallery)
m.owner=nil
d.reset(m)
assert(car.Parent==nil)
car:Destroy()
plot:Destroy()
return "Gallery verified"
