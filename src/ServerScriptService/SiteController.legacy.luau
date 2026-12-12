
local players=game.Players
local site=workspace.Core52
local event=game.ReplicatedStorage.SelectPlot
local plotRules = require(script.Parent.PlotRules)
local plots,boost,belts={},{},{}
for _,p in ipairs(site:GetChildren()) do
 if p:FindFirstChild("DigSite") then
  plots[p.Name]=p
  p:SetAttribute("Occupant","")
  local a=p.Arm
  for _,b in ipairs(a:GetChildren()) do
   b.Anchored=false
   local w=Instance.new("WeldConstraint",b)
   w.Part0=a w.Part1=b
  end
  local rest=a.CFrame
  p:GetAttributeChangedSignal("Open"):Connect(function()
   local angle=p:GetAttribute("Open") and math.rad(88) or 0
   game.TweenService:Create(a,TweenInfo.new(.48),{CFrame=rest*CFrame.new(-13,0,0)*CFrame.Angles(0,0,angle)*CFrame.new(13,0,0)}):Play()
  end)
 elseif p:FindFirstChild("Median") then
  for _,s in ipairs({1,-1}) do
   local b=p["Belt"..s]
   b.AssemblyLinearVelocity=b.CFrame.LookVector*s*22
   belts[b]=true
  end
 end
end
local function enter(player)
 local p=plotRules.getOwnedSlot(player.UserId)
 local ch=player.Character
 if ch and p then ch:PivotTo(p.Owner.CFrame*CFrame.new(0,-15,-21)*CFrame.Angles(0,math.pi,0)) end
end
event.OnServerEvent:Connect(function(player,id)
 if typeof(id) ~= "string" or player.Parent ~= players then return end
 local p=plots[id]
 if not p or not plotRules.claim(player.UserId, p) then return end
 p:SetAttribute("Occupant",player.Name)
 p.Owner.Display.Caption.Text=player.DisplayName
 player:SetAttribute("Site",id)
 player.CharacterAdded:Connect(function(ch) ch:WaitForChild("HumanoidRootPart") task.wait(.1) enter(player) end)
 enter(player)
end)
players.PlayerRemoving:Connect(function(player)
 local p=plotRules.release(player.UserId)
 if p then
  p:SetAttribute("Occupant","") p.Owner.Display.Caption.Text="PLOT  "..p.Name:sub(-1)
 end
 boost[player]=nil
end)
while task.wait(.1) do
 local open={}
 for _,pl in ipairs(players:GetPlayers()) do
  local ch=pl.Character
  local root=ch and ch:FindFirstChild("HumanoidRootPart")
  local hum=ch and ch:FindFirstChildOfClass("Humanoid")
  if root and hum then
   local pos=root.Position
   local riding=false
   for b in pairs(belts) do
    local v=b.CFrame:PointToObjectSpace(pos)
    if math.abs(v.X)<5.5 and math.abs(v.Z)<131.25 and v.Y<5 and hum.FloorMaterial~=Enum.Material.Air then riding=true break end
   end
   if riding and not boost[pl] then boost[pl]=hum.WalkSpeed hum.WalkSpeed+=8
   elseif not riding and boost[pl] then hum.WalkSpeed=boost[pl] boost[pl]=nil end
   local ownedPlot=plotRules.getOwnedSlot(pl.UserId)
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
