-- Studio server. Probe each buried model in isolation with player collision rules.
assert(game.RunService:IsStudio())
local layout=require(game.ServerScriptService.DigServer.DepositLayout)
local archive=require(game.ServerScriptService.MineArchive)
local folder=Instance.new("Folder")
folder.Name="RelicCollisionTest"
folder.Parent=workspace
local ok,result=pcall(function()
 local m={seed=147,x=2048,z=2048,archive=archive.new(147),layouts={},deposits=folder}
 local ray=RaycastParams.new()
 ray.FilterType=Enum.RaycastFilterType.Include
 ray.FilterDescendantsInstances={folder}
 ray.RespectCanCollide=true
 local n=0
 for k=1,10 do
  local i=math.floor(math.min(k*2000,19000)/64)
  local list=layout.generate(m,i)
  local e=list[#list]
  layout.restore(m,{e},i)
  for _,p in e.model:GetDescendants() do
   if p:IsA("BasePart") then
    assert(p.CanCollide and p.CanQuery and p.Anchored,p.Name)
    n+=1
   end
  end
  task.wait()
  for _,axis in {Vector3.yAxis,Vector3.xAxis,Vector3.zAxis} do
   local hit=false
   for a=-.9,.91,.1 do
    for b=-.9,.91,.1 do
     local size=e.box:VectorToWorldSpace(e.half):Abs()
     local offset=(if axis.Y==1 then Vector3.new(a,0,b) else Vector3.new(a,b,a))*size
     local h=workspace:Raycast(e.pos+offset+axis*160,-axis*320,ray)
     if h and h.Instance:IsDescendantOf(e.model) then hit=true break end
    end
    if hit then break end
   end
   assert(hit,e.artifact.." "..tostring(axis))
  end
 end
 return {models=10,parts=n}
end)
folder:Destroy()
assert(ok,result)
return result
