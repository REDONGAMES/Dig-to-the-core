local collection=game:GetService("CollectionService")
local fans={}
local function register(p)
 if p:IsA("MeshPart") or p:IsA("Model") then fans[p]=p:GetPivot() end
end
collection:GetInstanceAddedSignal("DTCPlotFan"):Connect(register)
collection:GetInstanceRemovedSignal("DTCPlotFan"):Connect(function(p) fans[p]=nil end)
for _,p in collection:GetTagged("DTCPlotFan") do register(p) end
game:GetService("RunService").PreRender:Connect(function()
 local camera=workspace.CurrentCamera
 if not camera then return end
 local time=workspace:GetServerTimeNow()%4
 for p,base in fans do
  local station=p:FindFirstAncestor("PlotCooler")
  if station and station.Parent:GetAttribute("CoolingOn")~=false and p:IsDescendantOf(workspace) and (camera.CFrame.Position-base.Position).Magnitude<220 then
   p:PivotTo(base*CFrame.Angles(0,0,-time*math.pi*2*p:GetAttribute("TurnsPerSecond")))
  end
 end
end)
