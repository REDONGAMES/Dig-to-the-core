-- Cosmetic companions. Ownership, slots and bonuses remain server-authoritative.
local players=game:GetService("Players")
local http=game:GetService("HttpService")
local models=game.ReplicatedStorage:WaitForChild("PetModels")
local animate=require(game.ReplicatedStorage:WaitForChild("PetMotion"))
local groups={}
local function clear(group)
 for _,pet in group.pets do pet:Destroy() end
 table.clear(group.pets)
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
    table.insert(group.pets,copy)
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
game:GetService("RunService").Heartbeat:Connect(function(dt)
 local now=os.clock()
 local cam=workspace.CurrentCamera
 for player,group in groups do
  if #group.pets==0 then continue end
  local char=player.Character
  local root=char and char:FindFirstChild("HumanoidRootPart")
  local hum=char and char:FindFirstChildOfClass("Humanoid")
  local visible=root and hum and hum.Health>0 and cam and (root.Position-cam.CFrame.Position).Magnitude<180
  for i,pet in group.pets do
   if not visible then pet.Parent=nil continue end
   local x=if #group.pets==1 then 2.35 elseif i==1 then -2.35 elseif i==2 then 2.35 else 0
   local target=root.CFrame*CFrame.new(x,.45+.19*math.sin(now*2.8+i*2),if i==3 then 3.65 else 1.9)
   local current=pet:GetPivot()
   if pet.Parent and (current.Position-target.Position).Magnitude<12 then
    target=current:Lerp(target,1-math.exp(-10*dt))
   end
   pet:PivotTo(target)
   animate(pet,now+i*.81)
   if not pet.Parent then pet.Parent=workspace end
  end
 end
end)
