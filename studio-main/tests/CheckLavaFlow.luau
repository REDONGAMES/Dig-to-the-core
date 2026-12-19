-- Isolated Edit test. Keep a copy of the terrain and restore it on failure too.
assert(not game.RunService:IsRunning())
local server=game.ServerScriptService
local A=require(server.MineArchive:Clone())
local flow=require(server.DigServer.LavaFlow:Clone())
local scale=require(game.ReplicatedStorage.MineScale:Clone())
local V=Vector3.new
local t=workspace.Terrain
local m={cx=12076,cz=12076,archive=A.new(76),layouts={},wear={},ready=true,loaded=512}
local lo=V(12000,-416,12000)
local region=Region3.new(lo,lo+V(32,64,32))
local function read()
 local data=t:ReadVoxelChannels(region,4,{"LiquidOccupancy","SolidMaterialIndex","SolidOccupancy"})
 return {LiquidOccupancy=data.LiquidOccupancy,SolidMaterialIndex=data.SolidMaterialIndex,SolidOccupancy=data.SolidOccupancy}
end
local original=read()
local function run()
 local a=m.archive
 local f=flow.new(m,A,scale,t)
 local function pos(x,y,z) return V(m.cx-74+x*4,-y*4-2,m.cz-74+z*4) end
 t:FillBlock(region.CFrame,region.Size,Enum.Material.Rock)
 local function carve(x,y,z,water)
  t:FillBlock(CFrame.new(pos(x,y,z)),V(4,4,4),if water then Enum.Material.Water else Enum.Material.Air)
  if not water then A.write(a,x,y,z,0) f:cut(pos(x,y,z),0) end
 end
 local function register(x,y,z)
  local where=pos(x,y,z)
  local area=Region3.new(where-V(2,2,2),where+V(2,2,2))
  t:FillBlock(area.CFrame,area.Size,Enum.Material.Air)
  t:WriteVoxelChannels(area,4,{LiquidOccupancy={{{1}}}})
  local row=table.create(38,0)
  row[z+1]=1
  f:loadRow(x,y,row)
 end
 register(3,95,3)
 f:step()
 assert(f.water[V(3,95,3)]==255 and f.tail==0)
 for y=96,99 do carve(3,y,3,false) end
 carve(2,99,3,false)
 carve(4,99,3,false)
 A.mark(a,6,399,true,true)
 f:step()
 local d=read()
 assert(math.round(d.LiquidOccupancy[4][9][4]*255)==210 and math.round(d.LiquidOccupancy[4][8][4]*255)==45,"vertical flow across 64-stud sections")
 local copy=A.open(A.pack(a))
 local function restored(data,x,y,z)
  local row=table.create(38,5)
  local solid=table.create(38,1)
  local wet=table.create(38,0)
  A.apply(data,y*4,x,row,solid,wet)
  assert(row[z+1]==0 and solid[z+1]==0)
  return math.round(wet[z+1]*255)
 end
 assert(restored(copy,3,96,3)==45 and restored(copy,3,95,3)==210)
 for _=1,120 do f:step() end
 assert(f.tail==0,"did not settle")
 d=read()
 local sum=0
 local b=A.open(A.pack(a))
 for x=2,4 do
  local amount=math.round(d.LiquidOccupancy[x+1][5][4]*255)
  assert(amount>0 and restored(b,x,99,3)==amount)
  sum+=amount
 end
 assert(sum==255 and A.status(b,6,399)==3 and a.volume==0)
 assert(d.SolidOccupancy[4][4][4]==1 and d.SolidOccupancy[4][5][3]==1)
 local p=V(3,99,3)
 local remainder=f.water[p]-10
 A.write(a,3,99,3,remainder)
 f:cut(pos(3,99,3),remainder)
 assert(restored(A.open(A.pack(a)),3,99,3)==remainder)
 register(0,99,0)
 f:step()
 assert(f.water[V(0,99,0)]==255 and not f.water[V(-1,99,0)])
 local outer=table.create(38,1)
 f:loadRow(0,scale.LavaEnd/4,outer)
 assert(not f.water[V(0,scale.LavaEnd/4,0)])
 return "PASS vertical drop, lateral spread, conserved volume, solid walls, digging, reload, relic state and core exclusion"
end
local ok,result=pcall(run)
t:WriteVoxelChannels(region,4,original)
assert(ok,result)
return result
