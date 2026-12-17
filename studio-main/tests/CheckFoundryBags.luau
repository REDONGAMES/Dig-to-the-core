local kit=game.ReplicatedStorage.FoundryBags
local render=require(kit.Display)
local parent=Instance.new("Frame")
local torso=Instance.new("Part")
torso.Size=Vector3.new(2,1,1)
torso.CFrame=CFrame.new(1,4,6)*CFrame.Angles(0,.62,0)
local parts=0
for i=1,25 do
 assert(render.icon(parent,i))
 assert(render.icon(parent,i) and #parent:GetChildren()==1)
 local v=parent.BagPreview
 assert(v.CurrentCamera and v:FindFirstChild(tostring(i)))
 for _,p in v[tostring(i)]:GetChildren() do
  for x=-1,1,2 do for y=-1,1,2 do for z=-1,1,2 do
   local q=v.CurrentCamera.CFrame:PointToObjectSpace(p.CFrame:PointToWorldSpace(p.Size*Vector3.new(x,y,z)*.5))
   assert(-q.Z*math.tan(math.rad(13.5))>math.max(math.abs(q.X),math.abs(q.Y)))
  end end end
 end
 v:Destroy()
 local bag=render.wear(torso,i)
 assert(bag and #torso:GetChildren()==1 and bag==render.wear(torso,i))
 assert(torso.CFrame:PointToObjectSpace(bag:GetPivot().Position).Z>.5)
 for _,p in bag:GetChildren() do
  assert(not p.Anchored and not p.CanCollide and not p.CanQuery and not p.CanTouch and p.Massless)
  assert(p.WeldConstraint.Part0==torso and p.WeldConstraint.Part1==p)
  assert(p.RenderFidelity==Enum.RenderFidelity.Precise)
  parts+=1
 end
end
parent:Destroy()
torso:Destroy()
assert(parts==123)
return parts
