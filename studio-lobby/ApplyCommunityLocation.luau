-- Lobby Edit, after ApplyDailyLocation. Keep the shared terrace and its floor collider intact.
assert(game.PlaceId==85006610134536 and not game:GetService("RunService"):IsRunning())
local a=workspace.Aurum
local model=a.Rewards.Vault
if model:GetAttribute("ClubEntry") then return "Already installed" end
local V=Vector3.new
local old=V(140,0,100)
local center=V(-42,0,89.5)
local front=(V(0,0,126)-center).Unit
local transform=CFrame.lookAt(center,center+front)*CFrame.lookAt(old,old+model.Vault_Base0.CFrame.LookVector):Inverse()
local function flat(p) return V(p.X,0,p.Z) end
assert((flat(model.Vault_Base0.Position)-old).Magnitude<.1)
local list={model}
for _,p in a.Collisions:GetChildren() do
 if (flat(p.Position)-old).Magnitude<.5 and p.Position.Y>.35 then table.insert(list,p) end
end
assert(#list==6)
for _,p in a.Luminaires:GetChildren() do
 if p.Name=="Accent" and (p.Position-V(136,9,111)).Magnitude<1 then table.insert(list,p) end
end
assert(#list==7)
local plants={}
for _,folder in {a.Botanical,a.PlantGuards} do
 for _,p in folder:GetChildren() do
  local pos=flat(p:GetPivot().Position)
  if (pos-center).Magnitude<19 and pos.Z<88 and pos.X< -25 then table.insert(plants,p) end
 end
end
local editor=game:GetService("ScriptEditorService")
editor:UpdateSourceAsync(game.StarterPlayer.StarterPlayerScripts.Aurum_client,function(s)
 local result,n=s:gsub("Club=V%(137,3,108%)",'Club=workspace.Aurum.Rewards.Vault:GetAttribute("ClubEntry")')
 assert(n==1)
 result,n=result:gsub("tag%(marker%(pos%+V%(", 'tag(marker((n=="Club" and V(-entries.Daily.X,entries.Daily.Y,entries.Daily.Z) or pos)+V(')
 assert(n==1)
 return result
end)
for _,p in list do
 p:SetAttribute("BeforeClubMove",p:GetPivot())
 p:PivotTo(transform*p:GetPivot())
end
for _,p in plants do
 p:SetAttribute("BeforeClubMove",p:GetPivot())
 p:PivotTo(p:GetPivot()+V(159,0,10))
end
local base=Instance.new("Part")
base.Name="ClubFoundation"
base.Shape=Enum.PartType.Cylinder
base.Size=V(.84,35,35)
base.CFrame=CFrame.new(center+V(0,.42,0))*CFrame.Angles(0,0,math.pi/2)
base.Material=Enum.Material.SmoothPlastic
base.Color=Color3.fromRGB(244,225,179)
base.Anchored=true
base.Parent=model
model:SetAttribute("ClubEntry",center+front*11+V(0,3,0))
local opening=Instance.new("LocalScript")
opening.Name="LobbyArrivalView"
opening.Source=[==[-- Frame both reward stands once, then leave zoom and rotation to PlayerModule.
local player=game:GetService("Players").LocalPlayer
local run=game:GetService("RunService")
if game:GetService("VRService").VREnabled then return end
local char=player.Character or player.CharacterAdded:Wait()
local root=char:WaitForChild("HumanoidRootPart",10)
if not root then return end
local start=os.clock()
repeat
 run.RenderStepped:Wait()
 local camera=workspace.CurrentCamera
 if camera and camera.CameraType==Enum.CameraType.Custom and camera.CameraSubject
  and camera.CameraSubject:IsDescendantOf(char) and camera.ViewportSize.Y>5
  and (root.Position-Vector3.new(0,4,126)).Magnitude<10 then
  local aspect=camera.ViewportSize.X/camera.ViewportSize.Y
  local distance=math.clamp(65/(aspect*math.tan(math.rad(camera.FieldOfView/2)))-25,29,52)
  local oldMin=player.CameraMinZoomDistance
  local zoom=math.clamp(distance,oldMin,player.CameraMaxZoomDistance)
  local focus=root.Position+Vector3.yAxis*1.5
  local direction=(Vector3.new(0,0,72)-Vector3.new(focus.X,0,focus.Z)).Unit
  camera.CFrame=CFrame.lookAt(focus,focus+direction)*CFrame.Angles(math.rad(-13),0,0)*CFrame.new(0,0,zoom)
  player.CameraMinZoomDistance=zoom
  run.RenderStepped:Wait()
  run.RenderStepped:Wait()
  if player.CameraMinZoomDistance==zoom then player.CameraMinZoomDistance=oldMin end
  break
 end
until os.clock()-start>5]==]
opening.Parent=game.StarterPlayer.StarterPlayerScripts
game:GetService("ChangeHistoryService"):SetWaypoint("Face community chest towards lobby spawn")
return {entry=tostring(model:GetAttribute("ClubEntry")),plants=#plants,alignment=model.Vault_Base0.CFrame.LookVector:Dot(front)}