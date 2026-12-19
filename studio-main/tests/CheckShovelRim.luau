-- Main place, Studio Edit. Exercise the installed excavation code without writing Terrain.
assert(not game.RunService:IsRunning())
local s=game.ServerScriptService.DigServer.Source
local body=s:sub(assert(s:find("local function roundWeight",1,true)),assert(s:find("-- The rig cuts",1,true))-1)
local run=assert(loadstring([==[
local V=Vector3.new
local HALF,DEPTH=75,20000
local tools=require(game.ReplicatedStorage.ToolCatalog:Clone())
local scale=require(game.ReplicatedStorage.MineScale:Clone())
local resourceBySlot={[1]="Terrain_Soil",[2]="Terrain_Stone"}
local function extend() end
local archive={write=function() end}
local deposits={reveal=function() end}
local paid,block=0,false
local hud={RecordDig=function() end}
function hud.BeginDig()
 if block then return end
 return function(_,ticks) paid+=ticks return ticks end,function() end
end
local bagNotice={}
local terrain={}
local points={}
local function cell(p,ticks,slot)
 points[p]={ticks,slot or 1}
end
function terrain:ReadVoxelChannels(region)
 local origin=region.CFrame.Position-region.Size/2
 local function channel(field)
  local a={}
  for x=1,region.Size.X/4 do
   a[x]={}
   for y=1,region.Size.Y/4 do
    local row={}
    a[x][y]=row
    for z=1,region.Size.Z/4 do
     local v=points[origin+V(x-.5,y-.5,z-.5)*4]
     row[z]=if not v then 0 elseif field==1 then v[1]/255 else v[field] or 0
    end
   end
  end
  return a
 end
 return {SolidOccupancy=channel(1),SolidMaterialIndex=channel(2),LiquidOccupancy=channel(3)}
end
function terrain:WriteVoxelChannels(region,_,cells)
 local origin=region.CFrame.Position-region.Size/2
 for p,v in points do
  local q=(p-origin)/4+V(.5,.5,.5)
  v[1]=math.round(cells.SolidOccupancy[q.X][q.Y][q.Z]*255)
  v[3]=cells.LiquidOccupancy[q.X][q.Y][q.Z]
 end
end
]==]..body..[==[
local mine={x=0,z=0,cx=0,cz=0,wear={},archive={volume=0}}
local hit={Position=V(4.1,-6,3.7),Normal=Vector3.yAxis,Material=scale.Palette.Soil.material}
local p=V(2,-6,2)
local user={GetAttribute=function() end}
local function swing()
 return excavate(mine,hit,user,tools.tools.Spade,false,nil,1)
end
cell(p,140)
for i=1,20 do swing() end
assert(points[p][1]==0,"stuck rim after 20 hits: "..points[p][1])
assert(paid==140)
local far=V(-2,-6,2)
cell(far,255)
for i=1,12 do swing() end
assert(paid==140 and points[far][1]==255)
points={} paid=0
local stone=V(6,-6,2)
cell(p,140)
cell(stone,255,2)
for i=1,12 do swing() end
assert(points[stone][1]==255 and not mine.wear[stone],"shovel damaged adjacent stone")
for _,id in {"Spade","LargeSpade","PowerSpade","Pick"} do
 for _,d in {6,146,150,298,302} do
  local target=V(2,-d,2)
  local tool=tools.tools[id]
  local shovel=tool.row==1
  local key=if shovel then "Terrain_Soil" else "Terrain_Stone"
  local hits=tools.hits(tool,key,d,1)
  if not shovel then assert(hits==(if d<300 then 2 else 3)) end
  if shovel and d<300 then
   assert(hits==(if d<150 or id=="PowerSpade" then 2 elseif id=="Spade" then 4 else 3))
  end
  hit.Position=target+V(0,1.8,0)
  hit.Material=if shovel then scale.Palette.Soil.material else scale.Palette.Stone.material
  points={} paid=0 mine.wear={}
  cell(target,255,if shovel then 1 else 2)
  for i=1,hits do
   excavate(mine,hit,user,tool,false,nil,1)
   assert(paid==(if i==hits then 255 else 0),id.." at "..d.." hit "..i)
  end
  if shovel then
   cell(target,255,2)
   for _=1,12 do excavate(mine,hit,user,tool,false,nil,1) end
   assert(paid==255 and points[target][1]==255 and not mine.wear[target])
  end
 end
end
hit.Material=scale.Palette.Soil.material
hit.Position=p+V(0,1.8,0)
points={} paid=0 mine.wear={}
cell(p,255)
block=true
for i=1,10 do swing() end
assert(paid==0 and not mine.wear[p])
-- Put the candidate just inside each tier's rounded rim, with no other material in range.
block=false
local cases=0
for id,tool in tools.tools do
 if tool.row~=2 and tool.row~=3 and tool.row~=4 then continue end
 for slot,key in {"Terrain_Soil","Terrain_Stone"} do
  local radius=if slot==1 then tool.soil else tool.rock
  hit.Position=p+V(radius+.6,1.8,0)
  points={} paid=0 mine.wear={}
  cell(p,140,slot)
  local function strike() excavate(mine,hit,user,tool,false,nil,1) end
  local required=math.ceil(140*tools.hits(tool,key,6,1)/255)
  for i=1,required-1 do strike() end
  assert(paid==0,id.." cleared too soon")
  strike()
  assert(paid==140 and points[p][1]==0 and not mine.wear[p],id.." stuck on "..key)
  strike()
  assert(paid==140,id.." paid twice")
  cell(p,140,slot)
  hit.Position=p+V(radius+3,1.8,0)
  strike()
  assert(not mine.wear[p] and paid==140,id.." reached outside its footprint")
  cases+=1
 end
end
assert(cases>0)
-- Contact at a four-cell seam observed on a sloping Studio terrain surface.
hit.Position=V(0,-15.985467,0)
hit.Normal=V(-.3090467,.6749035,-.6700712)
for _,id in {"Pick","Drill","Pulse"} do
 points={} paid=0 mine.wear={}
 cell(V(2,-18,-2),74)
 cell(V(-2,-14,2),62)
 local tool=tools.tools[id]
 for i=1,tools.hits(tool,"Terrain_Soil",18,1) do
  excavate(mine,hit,user,tool,false,nil,1)
  if paid>0 then break end
 end
 assert(paid==74 and points[V(-2,-14,2)][1]==62,id.." slope contact")
end
-- Railgun suction uses liquid occupancy, not the rounded solid rim cap.
local liquids=0
for id,tool in tools.tools do
 if tool.row~=4 then continue end
 for _,depth in {502,13002} do
  local key=if depth<scale.LavaEnd then "Terrain_Lava" else "Terrain_Liquid"
  local point=V(2,-depth,2)
  points={[point]={0,0,140/255}} paid=0 mine.wear={}
  hit.Normal=Vector3.yAxis
  hit.Position=point+hit.Normal*1.8
  hit.Material=Enum.Material.Water
  local function fire() excavate(mine,hit,user,tool,false,nil,1) end
  local count=math.ceil(140*tools.hits(tool,key,depth,1)/255)
  for i=1,count-1 do fire() end
  assert(paid==0,id.." liquid cleared too soon")
  fire()
  assert(paid==140 and points[point][3]==0 and not mine.wear[point],id.." stuck on "..key)
  fire()
  assert(paid==140,id.." duplicated liquid")
  liquids+=1
 end
end
return "PASS: shovel, "..cases.." solid cases, "..liquids.." liquid cases, range, payout, priority, full bag"
]==]))
return run()
