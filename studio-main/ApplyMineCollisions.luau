-- Run in mine Edit after the relic gallery, excavators and landscaping.
assert(game.PlaceId==101836088541822 and not game:GetService("RunService"):IsRunning())
local core=workspace.Core52
local assets=game:GetService("AssetService")
local previous=core:FindFirstChild("SolidScenery")
local guards=Instance.new("Folder")
guards.Name="SolidScenery"
local direct,templates,counts={},{},{}
local function count(key)
 counts[key]=(counts[key] or 0)+1
end
local function solid(p,key)
 table.insert(direct,p)
 count(key)
end
-- Box collision would span both tunnels, the open arch or the gaps between rocks.
local function precise(p,key)
 local template=templates[p.MeshId]
 if not template then
  template=assets:CreateMeshPartAsync(p.MeshContent,{
   CollisionFidelity=Enum.CollisionFidelity.PreciseConvexDecomposition
  })
  assert(template.CollisionFidelity==Enum.CollisionFidelity.PreciseConvexDecomposition)
  templates[p.MeshId]=template
 end
 local q=template:Clone()
 q.Name=key
 q.Size=p.Size
 q.CFrame=p.CFrame
 q.Anchored=true
 q.CanCollide=true
 q.CanTouch=false
 q.CanQuery=true
 q.Transparency=1
 q.CastShadow=false
 q.Parent=guards
 count(key)
end
for _,p in core:GetDescendants() do
 if not p:IsA("BasePart") or p.Transparency>=1 or not p.Anchored then continue end
 local name=p.Name
 if p:IsA("MeshPart") then
  if name:match("^R%d%d[ABC]$") and p.Parent.Name:match("^%d%d_") then
   solid(p,"Relic")
  elseif name:match("^Titan_") and p:FindFirstAncestor("VerticalExcavator1") then
   solid(p,"Excavator")
  elseif name=="Sandstone" and p:IsDescendantOf(core["Oasis Transit"]) then
   precise(p,"TunnelRock")
  elseif name:match("^Gate[ab][ab]$") and p.Parent.Name=="Entrance" then
   precise(p,"GateStone")
  elseif p.Parent.Name=="Perimeter" and name:match("End$") then
   solid(p,"FenceEnd")
  elseif name=="Pebble" and p.Parent.Name=="Desert planting" then
   precise(p,"Stone")
  elseif name=="Hedge" then
   precise(p,"Hedge")
  end
 elseif p.Parent.Name=="Crystal Garden" and (name=="Aquamarine" or name=="Point") then
  solid(p,"Crystal")
 elseif p.Parent.Name:match("^FloodTower") and (name=="Brace" or name=="Tie" or name=="Handrail" or name=="Guard") then
  solid(p,"Tower")
 end
end
for _,q in templates do q:Destroy() end
assert(counts.Relic==72 and counts.Excavator==32 and counts.TunnelRock==4 and counts.GateStone==16,
 "Check current mine assets before installing")
if previous then previous:Destroy() end
for _,p in direct do
 p.CanQuery=true
 p.CanCollide=true
end
guards.Parent=core
game:GetService("ChangeHistoryService"):SetWaypoint("Fit mine scenery collision")
return counts
