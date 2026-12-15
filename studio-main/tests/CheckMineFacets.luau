-- Studio Play client, after selecting a plot. Use local Terrain only, outside
-- the server mining system. Restore all voxel channels even if a check fails.
local run=game:GetService("RunService")
assert(run:IsStudio() and run:IsClient())
local pl=game.Players.LocalPlayer
assert(pl:GetAttribute("MineReady"))
local plot=workspace.Core52[pl:GetAttribute("Site")]
local site=plot.DigSite.Position
local t=workspace.Terrain
local folder=assert(workspace:FindFirstChild("MineFacets"))
local V=Vector3.new
local params=RaycastParams.new()
params.FilterType=Enum.RaycastFilterType.Include
params.FilterDescendantsInstances={t}
local pos
for _,dx in {-50,-35,35,50} do
 for _,dz in {-50,-35,35,50} do
  local hit=workspace:Raycast(site+V(dx,6,dz),V(0,-7,0),params)
  if hit and hit.Position.Y>-.25 then pos=hit.Position break end
 end
 if pos then break end
end
assert(pos,"No flat sample available")
local function count()
 local n=0
 for _,p in folder:GetDescendants() do
  if p:IsA("WedgePart") then
   assert(not p.CanCollide and not p.CanTouch and not p.CanQuery)
   if (p.Position-pos).Magnitude<10 and p.Position.Y < -1 then n+=1 end
  end
 end
 return n
end
local region=Region3.new(pos-V(16,16,16),pos+V(16,16,16)):ExpandToGrid(4)
local old=t:ReadVoxelChannels(region,4,{"SolidOccupancy","LiquidOccupancy","SolidMaterialIndex"})
local before=count()
local ok,after=pcall(function()
 t:FillBall(pos,7,Enum.Material.Air)
 task.wait(1.3)
 return count()
end)
t:WriteVoxelChannels(region,4,{SolidOccupancy=old.SolidOccupancy,LiquidOccupancy=old.LiquidOccupancy,SolidMaterialIndex=old.SolidMaterialIndex})
task.wait(1.3)
local restored=count()
assert(ok,after)
assert(after~=before and restored==before,"Expected local surface to update and revert")
return {before=before,excavated=after,restored=restored}
