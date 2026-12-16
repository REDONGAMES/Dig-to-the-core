assert(not game.RunService:IsRunning())
local rs=game.ReplicatedStorage
local play=require(rs.PetMotion:Clone())
local count=0
for _,folder in rs.PetModels:GetChildren() do
 assert(#folder:GetChildren()==30)
 for _,source in folder:GetChildren() do
  local model=source:Clone()
  for _,p in model:GetChildren() do
   assert(p:IsA("MeshPart") and not p.CanCollide and not p.CanQuery and not p.CanTouch)
   assert(p.MeshId:match("^rbxassetid://%d+$"))
  end
  local origin=CFrame.new(5,-300,8)*CFrame.Angles(0,.7,0)
  model:PivotTo(origin)
  local rest=model.Tool.CFrame
  play(model,.01,.5)
  assert(model.Eyes.Transparency==1 and model.Blink.Transparency==0)
  assert(math.abs((origin:PointToObjectSpace(model.Eyes.Position)-origin:PointToObjectSpace(model.Blink.Position)).Z)<.12)
  assert((model.Tool.Position-rest.Position).Magnitude>.03,model.Name)
  play(model,.5,2)
  assert(model.Eyes.Transparency==0 and model.Blink.Transparency==1)
  assert((model.Tool.Position-rest.Position).Magnitude<.001)
  model:Destroy()
  count+=1
 end
end
assert(count==120)
return count
