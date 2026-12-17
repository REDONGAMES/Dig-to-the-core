-- Edit mode: sample the production cut across a voxel, including edges and slopes.
assert(not game.RunService:IsRunning())
local catalog=require(game.ReplicatedStorage.ToolCatalog:Clone())
local server=game.ServerScriptService.DigServer.Source
local m=Instance.new("ModuleScript")
m.Source=assert(server:match("local function triangleCut.-\nend")).."\nreturn triangleCut"
local triangle=require(m)
m:Destroy()
local player={GetAttribute=function(_,name) if name=="PlotRelicMask" then return 64 end end}
local samples,misses=0,0
for row,track in catalog.tracks do
 for i,id in track do
  local spec=catalog.tools[id]
  local prev=catalog.tools[track[i-1]]
  local boosted=catalog.radius(spec,player)
  for _,key in {"soil","rock","liquid"} do
   if spec[key] then
    assert(not prev or spec[key]>prev[key])
    assert(math.abs(boosted[key]-spec[key]*1.1)<1e-6)
   end
  end
  local limit=catalog.cutLimit(spec)
  for _,n in {Vector3.yAxis,Vector3.xAxis,Vector3.new(1,1,1).Unit,Vector3.new(.7,.7,0).Unit} do
   local cut=triangle(n)
   for x=-2,2 do for y=-2,2 do for z=-2,2 do
    local center=Vector3.new(x,y,z)
    local found=false
    for a=-4,4,4 do for b=-4,4,4 do for c=-4,4,4 do
     local v=Vector3.new(a,b,c)-center
     if (not limit or v.Magnitude<=limit) and (row~=1 or math.abs(v:Dot(n))<=3.5) and cut(v,math.min(spec.soil,spec.rock))<1 then found=true end
    end end end
    samples+=1
    if not found then misses+=1 end
   end end end
  end
 end
end
assert(catalog.tools.Spade.soil==2.7 and catalog.tools.Pick.rock==2.2)
assert(catalog.tools.Eclipse.rock==6.16 and catalog.tools.Gravity.rock==6.57 and catalog.tools.Rift.liquid==9.23)
assert(misses==0,tostring(misses))
return {samples=samples,misses=misses}
