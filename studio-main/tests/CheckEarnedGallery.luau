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
local m={plot=plot,x=2048,z=2048,archive=archive.new(123)}
d.init(m)
assert(car.Parent==nil)
m.owner={GetAttribute=function() return '{"Relics":{"DieselCar":true}}' end}
d.reset(m)
local i=31
archive.mark(m.archive,i,399,true)
local list=d.generate(m,i)
d.restore(m,list,i)
local e=list[#list]
assert(car.Parent==nil and e.model and e.previouslyGranted and not e.collected)
archive.mark(m.archive,i,399,true,true)
d.reset(m)
d.restore(m,d.generate(m,i),i)
assert(car.Parent==gallery)
m.owner=nil
d.reset(m)
assert(car.Parent==nil)
car:Destroy()
plot:Destroy()
return "Gallery verified"
