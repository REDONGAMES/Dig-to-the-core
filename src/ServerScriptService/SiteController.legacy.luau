
local players=game.Players
local site=workspace.Core52
local event=game.ReplicatedStorage.SelectPlot
local plotRules = require(script.Parent.PlotRules)
local plots,boost,belts={},{},{}
local function setOwner(plot, player)
 local account = player and player.Name or ""
 local label = player and player.DisplayName or "빈 부지"
 if label == "" then label = account end
 for _,face in ipairs(plot.NamePlate:GetChildren()) do
  if face:IsA("SurfaceGui") then
   face.Caption.Text = label
   face.Caption.TextScaled = true
   face.Enabled = true
  end
 end
 plot:SetAttribute("Occupant", account)
end
for _,p in ipairs(site:GetChildren()) do
 if p:FindFirstChild("DigSite") then
  plots[p.Name]=p
  setOwner(p, nil)
  local a=p.Arm
  for _,b in ipairs(a:GetChildren()) do
   b.Anchored=false
   local w=Instance.new("WeldConstraint",b)
   w.Part0=a w.Part1=b
  end
  local rest=a.CFrame
  p:GetAttributeChangedSignal("Open"):Connect(function()
   local angle=p:GetAttribute("Open") and math.rad(88) or 0
   game.TweenService:Create(a,TweenInfo.new(.48),{CFrame=rest*CFrame.new(-9.62,0,0)*CFrame.Angles(0,0,angle)*CFrame.new(9.62,0,0)}):Play()
  end)
 elseif p:FindFirstChild("Median") then
  for _,s in ipairs({1,-1}) do
   local b=p["Belt"..s]
   b.AssemblyLinearVelocity=b.CFrame.LookVector*s*22
   belts[b]=true
  end
 end
end

local function enter(player, ch)
 local p = plotRules.getOwnedSlot(player.UserId)
 if not p or not ch then return end
 local root = ch:WaitForChild("HumanoidRootPart",10)
 if not root or ch~=player.Character or plotRules.getOwnedSlot(player.UserId)~=p then return end
 ch:PivotTo(p.Owner.CFrame*CFrame.new(0,-15,-21)*CFrame.Angles(0,math.pi,0))
 root.AssemblyLinearVelocity = Vector3.zero
end

event.OnServerEvent:Connect(function(player,id)
 if typeof(id)~="string" or player.Parent~=players then return end
 local p=plots[id]
 if not p or not plotRules.claim(player.UserId, p) then return end
 setOwner(p, player)
 player.CharacterAdded:Connect(function(ch)
  boost[player]=nil
  enter(player,ch)
 end)
 enter(player,player.Character)
 if player.Parent==players and plotRules.getOwnedSlot(player.UserId)==p then
  player:SetAttribute("Site",id)
 end
end)

players.PlayerRemoving:Connect(function(player)
 local p=plotRules.release(player.UserId)
 if p then
  setOwner(p, nil)
 end
 boost[player]=nil
end)

-- Belt1 travels out. Its continuation on the opposite shore is Belt-1.
-- The seam lies inside the original boundary. Translate without rotating the rig.
local links={}
for n=0,3 do
 local entry=site["Route"..n].Belt1
 local exit=site["Route"..((n+2)%4)]["Belt-1"]
 links[entry]=exit
end
local function transit(ch,root,belt,localPos)
 local dest=links[belt]
 if not dest or localPos.Z > -(belt.Size.Z/2-8) or localPos.Z < -belt.Size.Z/2 then return end
 local target=dest.CFrame:PointToWorldSpace(Vector3.new(-math.clamp(localPos.X,-4,4),localPos.Y,-dest.Size.Z/2+13))
 local v=root.AssemblyLinearVelocity
 ch:PivotTo(ch:GetPivot() + (target-root.Position))
 root.AssemblyLinearVelocity=v
end
while task.wait(.05) do
 local open={}
 for _,pl in ipairs(players:GetPlayers()) do
  local ch=pl.Character
  local root=ch and ch:FindFirstChild("HumanoidRootPart")
  local hum=ch and ch:FindFirstChildOfClass("Humanoid")
  if root and hum and hum.Health>0 then
   local pos=root.Position
   local ownedPlot=plotRules.getOwnedSlot(pl.UserId)
   local riding=false
   for b in pairs(belts) do
    local v=b.CFrame:PointToObjectSpace(pos)
    if math.abs(v.X)<b.Size.X*.5 and math.abs(v.Z)<b.Size.Z*.5 and v.Y>.4 and v.Y<13 then
     if ownedPlot then transit(ch,root,b,v) end
     riding=v.Y<5 and hum.FloorMaterial~=Enum.Material.Air
     break
    end
   end
   if riding and not boost[pl] then boost[pl]=hum.WalkSpeed hum.WalkSpeed+=8
   elseif not riding and boost[pl] then hum.WalkSpeed=boost[pl] boost[pl]=nil end
   for _,p in pairs(plots) do
    if ownedPlot==p then
     if (pos-p.Owner.Position).Magnitude<28 then open[p]=true end
    elseif plotRules.areaAt(p.DigSite, pos) ~= nil then
     ch:PivotTo(p.Owner.CFrame*CFrame.new(0,-15,21))
    end
   end
  end
 end
 for _,p in pairs(plots) do p:SetAttribute("Open",open[p] or false) end
end
