-- Main Studio Edit. In-memory archive, no live terrain or player changes.
assert(not game.RunService:IsRunning())
local server=game.ServerScriptService
local archive=require(server.MineArchive:Clone())
local geology=require(server.DigServer.Geology:Clone())
local grid=workspace.Core52
local plots={grid.PlotA,grid.PlotB,grid.PlotD,grid.PlotC}
local function rotate(x,z,t)
 for _=1,t do x,z=-z,x end
 return x,z
end
local function index(x,z,t)
 local u,v=rotate(x-18.5,z-18.5,t)
 return u+18.5,v+18.5
end
local function row(data,x,y,width)
 local ids=table.create(width,1)
 local solid,water=table.create(width,1),table.create(width,0)
 archive.apply(data,y*4,x,ids,solid,water)
 return solid,water
end
local checks=0
for i,origin in plots do
 local legacy=archive.new(123456)
 legacy.rigDepth=608
 legacy.volume=1499
 archive.mark(legacy,31,399,true,true)
 for x=0,37 do
  for z=0,37 do
   archive.write(legacy,x,0,z,(17*x+53*z)%254)
   archive.write(legacy,x,155,z,(29*x+11*z)%254)
  end
 end
 local saved=archive.pack(legacy)
 assert(saved.originFacing==nil)
 local before=saved.pages["0"]["9"]
 local data=archive.open(saved)
 assert(archive.bindPlot(data,origin)==0)
 for j,plot in plots do
  data=archive.open(archive.pack(data))
  local t=archive.bindPlot(data,plot)
  assert(t==(j-i)%4)
  local dir=origin.DigSite.Position-origin.Owner.Position
  local target=plot.DigSite.Position-plot.Owner.Position
  local dx,dz=rotate(dir.X,dir.Z,t)
  assert(math.abs(dx-target.X)<.01 and math.abs(dz-target.Z)<.01)
  assert(data.rigDepth==608 and data.volume==1499 and archive.status(data,31,399)==3)
  assert(archive.pack(data).pages["0"]["9"]==before)
  for x=0,37 do
   local top=row(data,x,0,40)
   local deep=row(data,x,155,38)
   assert(top[1]==1 and top[40]==1)
   for z=0,37 do
    local u,v=index(x,z,(4-t)%4)
    assert(math.abs(top[z+2]*255-(17*u+53*v)%254)<.001)
    assert(math.abs(deep[z+1]*255-(29*u+11*v)%254)<.001)
    checks+=2
   end
  end
  local wx,wz=index(6,25,t)
  archive.write(data,wx,250,wz,0)
  assert(archive.empty(data,wx,250,wz))
  archive.flow(data,wx,250,wz,178)
  local nextData=archive.open(archive.pack(data))
  archive.bindPlot(nextData,origin)
  local solid,water=row(nextData,6,250,38)
  assert(solid[26]==0 and math.abs(water[26]*255-178)<.001)
  for _,depth in {30,150,354,2498,7250,12002,15998} do
   local _,sample=geology.slice(data.seed,depth)
   if sample then
    for x=-74,74,4 do
     local xx,zz=rotate(x,22,t)
     assert(sample(x,22)==sample(archive.offset(t,xx,zz)))
    end
   end
  end
 end
end
return {pairs=16,voxels=checks}
