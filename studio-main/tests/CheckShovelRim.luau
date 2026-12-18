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
local count=tools.hits(tools.tools.Spade,"Terrain_Stone",6,1)
for i=1,count-1 do swing() end
assert(paid==0 and points[p][1]==140 and points[stone][1]==255)
swing()
assert(paid==255 and points[p][1]==140 and points[stone][1]==0)
block=true
for i=1,10 do swing() end
assert(paid==255 and not mine.wear[p])
return "PASS: rim, exact payout, limited reach, stone resistance, normal cut priority, full bag"
]==]))
return run()
