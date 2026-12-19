-- Cosmetic companions. Ownership, slots and bonuses remain server-authoritative.
local players=game:GetService("Players")
local http=game:GetService("HttpService")
local models=game.ReplicatedStorage:WaitForChild("PetModels")
local animate=require(game.ReplicatedStorage:WaitForChild("PetMotion"))
local groups={}
local function clear(group)
 for _,pet in group.pets do pet:Destroy() end
 table.clear(group.pets)
 group.root=nil
 group.key=nil
end
local function attach(player)
 if groups[player] then return end
 local group={pets={},connections={}}
 groups[player]=group
 local function refresh()
  local raw=player:GetAttribute("LobbyCompanions")
  if not raw then clear(group) return end
  local ok,data=pcall(http.JSONDecode,http,raw)
  if not ok or type(data.Equipped)~="table" then clear(group) return end
  local styles=data.PetStyles or {}
  local key=""
  for _,id in data.Equipped do key..=id..(styles[id] or "Original") end
  if group.key==key then return end
  clear(group)
  group.key=key
  for _,id in ipairs(data.Equipped) do
   local variants=models:FindFirstChild(styles[id] or "Original") or models.Original
   local template=variants:FindFirstChild(id)
   if template and #group.pets<3 then
    local copy=template:Clone()
    copy:SetAttribute("CompanionOwner",player.UserId)
    copy:SetAttribute("OriginalPetScale",copy:GetScale())
    for _,part in copy:GetDescendants() do
     if part:IsA("BasePart") then
      part.Anchored=true
      part.CanCollide=false
      part.CanTouch=false
      part.CanQuery=false
     end
    end
    table.insert(group.pets,copy)
    local slot=#group.pets
    local style=styles[id] or "Original"
    task.defer(function()
     if group.pets[slot]~=copy then return end
     local body=copy:FindFirstChild("Body")
     if not body then return end
     local provider=game:GetService("ContentProvider")
     local asset=body.MeshId
     pcall(provider.PreloadAsync,provider,{body})
     if group.pets[slot]~=copy or provider:GetAssetFetchStatus(asset)==Enum.AssetFetchStatus.Success then return end
     local pixel=require(script:WaitForChild("PetFallback"))(id,style)
     if not pixel then return end
     if group.pets[slot]~=copy then pixel:Destroy() return end
     pixel:SetAttribute("OriginalPetScale",pixel:GetScale())
     pixel:SetAttribute("CompanionOwner",player.UserId)
     group.pets[slot]=pixel
     copy:Destroy()
    end)
   end
  end
 end
 for _,attr in {"LobbyCompanions"} do
  table.insert(group.connections,player:GetAttributeChangedSignal(attr):Connect(refresh))
 end
 refresh()
end
players.PlayerRemoving:Connect(function(player)
 local group=groups[player]
 if group then
  for _,c in group.connections do c:Disconnect() end
  clear(group)
  groups[player]=nil
 end
end)
players.PlayerAdded:Connect(attach)
for _,player in players:GetPlayers() do attach(player) end
local function follow(group,root,dt,now,far)
 -- Interpolate the formation, so turning never pulls the side pets through the avatar.
 local look=root.CFrame.LookVector
 local flat=Vector3.new(look.X,0,look.Z)
 local heading=group.heading or 0
 local goal=flat.Magnitude>.01 and math.atan2(-flat.X,-flat.Z) or heading
 local snap=group.root~=root or not group.anchor or (group.anchor-root.Position).Magnitude>12
 local delta=math.atan2(math.sin(goal-heading),math.cos(goal-heading))
 heading=if snap then goal else heading+delta*(1-math.exp(-11*dt))
 local anchor=if snap then root.Position else group.anchor:Lerp(root.Position,1-math.exp(-10*dt))
 local lag=anchor-root.Position
 if lag.Magnitude>1.05 then anchor=root.Position+lag.Unit*1.05 end
 group.anchor,group.heading,group.root=anchor,heading,root
 local basis=CFrame.new(anchor)*CFrame.Angles(0,heading,0)
 local speed=math.clamp((root.AssemblyLinearVelocity*Vector3.new(1,0,1)).Magnitude/22,0,1)
 local n=#group.pets
 for i,pet in group.pets do
  local side=if n==1 or i==3 then 0 elseif i==1 then -1 else 1
  local phase=now*2.65+i*2.1
  local x=if side==0 then 1.68 else side*(3.48+.08*math.sin(phase))*(1+far*2.1)
  local z=((side==0 and 4.65 or .55)+speed*.65)*(1+far*1.7)
  local y=(side==0 and -.48 or .62)+.17*math.sin(phase)
  local base=pet:GetAttribute("OriginalPetScale")
  local factor=1.30*(1+far*1.35)
  if math.abs(pet:GetScale()-base*factor)>.015 then
   pet:ScaleTo(base*factor)
   if not pet:GetAttribute("PixelPet") then
    for _,part in pet:GetChildren() do
     for _,key in {"Joint","Rest"} do
      local original=part:GetAttribute("Base"..key)
      if not original then
       original=part:GetAttribute(key)
       if original then part:SetAttribute("Base"..key,original) end
      end
      if original then part:SetAttribute(key,original*factor) end
     end
    end
   end
  end
  local target=basis*CFrame.new(x,y,z)*CFrame.Angles(-.13*speed,side*.13,.035*math.cos(phase))
  if pet:GetAttribute("PixelPet") then
   local camera=workspace.CurrentCamera
   if camera then target=CFrame.new(target.Position)*camera.CFrame.Rotation*CFrame.Angles(0,math.pi,.035*math.cos(phase)) end
  end
  pet:PivotTo(target)
  if not pet:GetAttribute("PixelPet") then animate(pet,now+i*.81,group.start and now-group.start) end
  if not pet.Parent then pet.Parent=workspace end
 end
end
game:GetService("RunService").PreRender:Connect(function(dt)
 local now=os.clock()
 local cam=workspace.CurrentCamera
 for player,group in groups do
  if #group.pets==0 then continue end
  local char=player.Character
  local root=char and char:FindFirstChild("HumanoidRootPart")
  local hum=char and char:FindFirstChildOfClass("Humanoid")
  local visible=root and hum and hum.Health>0 and cam and (root.Position-cam.CFrame.Position).Magnitude<180
  if not visible then
   for _,pet in group.pets do pet.Parent=nil end
   group.root=nil
   continue
  end
  local far=0
  follow(group,root,dt,now,far)
 end
end)
