-- Lobby Edit, after garden layout. Keep the shared terrace and its floor collider intact.
assert(game.PlaceId==85006610134536 and not game:GetService("RunService"):IsRunning())
local a=workspace.Aurum
local model=a.Rewards.Calendar
if model:GetAttribute("DailyEntry") then return "Already installed" end
local V=Vector3.new
local old=V(78,0,100)
local center=V(42,0,89.5)
local front=(V(0,0,126)-center).Unit
local transform=CFrame.lookAt(center,center+front)*CFrame.lookAt(old,old+model.Daily3.CFrame.LookVector):Inverse()
local function flat(p) return V(p.X,0,p.Z) end
assert((flat(model.Daily0.Position)-old).Magnitude<.1)
local list={model}
for _,p in a.Collisions:GetChildren() do
 if (flat(p.Position)-old).Magnitude<.5 and p.Position.Y>.35 then table.insert(list,p) end
end
assert(#list==6)
for _,p in a.Luminaires:GetChildren() do
 if p.Name=="Accent" and (p.Position-V(74,9,111)).Magnitude<1 then table.insert(list,p) end
end
assert(#list==7)
local plants={}
for _,folder in {a.Botanical,a.PlantGuards} do
 for _,p in folder:GetChildren() do
  local pos=flat(p:GetPivot().Position)
  if (pos-center).Magnitude<19 and pos.Z<88 and pos.X>25 then table.insert(plants,p) end
 end
end
local editor=game:GetService("ScriptEditorService")
editor:UpdateSourceAsync(game.StarterPlayer.StarterPlayerScripts.Aurum_client,function(s)
 local result,n=s:gsub("Daily=V%(76,3,106%)",'Daily=workspace.Aurum.Rewards.Calendar:GetAttribute("DailyEntry")')
 assert(n==1)
 return result
end)
for _,p in list do
 p:SetAttribute("BeforeDailyMove",p:GetPivot())
 p:PivotTo(transform*p:GetPivot())
end
for _,p in plants do
 p:SetAttribute("BeforeDailyMove",p:GetPivot())
 p:PivotTo(p:GetPivot()+V(35,0,10))
end
local base=Instance.new("Part")
base.Name="DailyFoundation"
base.Shape=Enum.PartType.Cylinder
base.Size=V(.84,35,35)
base.CFrame=CFrame.new(center+V(0,.42,0))*CFrame.Angles(0,0,math.pi/2)
base.Material=Enum.Material.SmoothPlastic
base.Color=Color3.fromRGB(244,225,179)
base.Anchored=true
base.Parent=model
model:SetAttribute("DailyEntry",center+front*8+V(0,3,0))
game:GetService("ChangeHistoryService"):SetWaypoint("Face daily rewards towards lobby spawn")
return {entry=tostring(model:GetAttribute("DailyEntry")),plants=#plants,alignment=model.Daily3.CFrame.LookVector:Dot(front)}