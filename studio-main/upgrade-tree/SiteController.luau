local players=game.Players
-- Server owns the root until SiteController has placed the character and confirmed Site.
local function guardSelection(pl)
 local held
 local function sync(ch)
  if not ch then return end
  local root=ch:WaitForChild("HumanoidRootPart",10)
  if not root or pl.Character~=ch or pl.Parent~=players then return end
  if not pl:GetAttribute("Site") then
   if not root.Anchored then
    held=root
    root.AssemblyLinearVelocity=Vector3.zero
    root.AssemblyAngularVelocity=Vector3.zero
    root.Anchored=true
   end
  elseif held==root then
   held=nil
   root.AssemblyLinearVelocity=Vector3.zero
   root.AssemblyAngularVelocity=Vector3.zero
   root.Anchored=false
  end
 end
 pl.CharacterAdded:Connect(sync)
 pl:GetAttributeChangedSignal("Site"):Connect(function() sync(pl.Character) end)
 if pl.Character then task.spawn(sync,pl.Character) end
end
players.PlayerAdded:Connect(guardSelection)
for _,pl in players:GetPlayers() do guardSelection(pl) end

local site=workspace.Core52
local event=game.ReplicatedStorage.SelectPlot
local plotRules = require(script.Parent.PlotRules)
local plots,boost,belts={},{},{}
-- Match lobby sprint and compose it with the mine's belt bonus.
local sprint=Instance.new("RemoteEvent")
sprint.Name="MineSprint"
local movementCatalog=require(game.ReplicatedStorage:WaitForChild("ToolCatalog"))
local function applySpeed(player,hum)
 local base=hum:GetAttribute("MineSprinting") and 50 or 16
 local mask=player:GetAttribute("PlotRelicMask") or 0
 hum:SetAttribute("MovementRelics",mask)
 local rank=player:GetAttribute("MiningMoveTier") or 0
 hum:SetAttribute("AppliedMoveTier",rank)
 local petMove=player:GetAttribute("PetMove") or 0
 hum:SetAttribute("AppliedPetMove",petMove)
 hum.WalkSpeed=base*(1+petMove/100)*(1+movementCatalog.movePercent(rank)/100)*(if bit32.btest(mask,1) then 1.1 else 1)+(boost[player] and 8 or 0)
end
sprint.OnServerEvent:Connect(function(player,held)
 if typeof(held)~="boolean" or not player:GetAttribute("Site") then return end
 local ch=player.Character
 local hum=ch and ch:FindFirstChildOfClass("Humanoid")
 if not hum or hum.Health<=0 or (hum:GetAttribute("MineSprinting")==true)==held then return end
 hum:SetAttribute("MineSprinting",held)
 applySpeed(player,hum)
end)
sprint.Parent=game.ReplicatedStorage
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
  -- Tween only the angle so the hinge never leaves the left post.
  local arm=p.Arm
  local rest=arm.CFrame
  local half=arm.Size.X/2
  local hinge=rest*CFrame.new(-half,0,0)
  local offset=CFrame.new(half,0,0)
  local angle=Instance.new("NumberValue")
  local motion
  for _,part in arm:GetChildren() do
   if part:IsA("BasePart") then
    local weld=Instance.new("WeldConstraint")
    weld.Part0=arm
    weld.Part1=part
    weld.Parent=part
    part.Anchored=false
   end
  end
  angle.Changed:Connect(function(value)
   arm.CFrame=if value==0 then rest else hinge*CFrame.Angles(0,0,math.rad(value))*offset
  end)
  p:SetAttribute("Open",false)
  p:GetAttributeChangedSignal("Open"):Connect(function()
   if motion then motion:Cancel() end
   local opening=p:GetAttribute("Open")
   local target=if opening then 88 else 0
   local remaining=math.abs(target-angle.Value)/88
   if remaining==0 then return end
   local duration=math.max(.16,(if opening then .8 else 1.05)*remaining)
   motion=game.TweenService:Create(angle,TweenInfo.new(duration,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{Value=target})
   motion:Play()
  end)
 elseif p:FindFirstChild("Median") then
  for _,s in ipairs({1,-1}) do
   local b=p["Belt"..s]
   b.AssemblyLinearVelocity=b.CFrame.LookVector*s*38.5
   belts[b]=true
  end
 end
end

local hud=require(script.Parent.HUDData)
local visits=Instance.new("RemoteEvent")
visits.Name="MineVisits"
visits:SetAttribute("InviteRange",10)
local function livingRoot(pl)
 local ch=pl.Character
 local hum=ch and ch:FindFirstChildOfClass("Humanoid")
 return hum and hum.Health>0 and ch:FindFirstChild("HumanoidRootPart")
end
local function withinInviteRange(pl,other)
 local a,b=livingRoot(pl),livingRoot(other)
 return a and b and (a.Position-b.Position).Magnitude<=visits:GetAttribute("InviteRange")
end
local invited,last={},{}
local function activeSlot(pl)
 return plotRules.getOwnedSlot(hud.Host(pl).UserId)
end
local function ready(pl)
 return pl and pl.Parent==players and pl:GetAttribute("MineReady") and hud.Mine(pl) and plotRules.getOwnedSlot(pl.UserId)
end
local function move(pl,plot,outside)
 pl:SetAttribute("Site",plot.Name)
 local ch=pl.Character
 local root=ch and ch:FindFirstChild("HumanoidRootPart")
 if not root then return end
 ch:PivotTo(if outside then outside.Owner.CFrame*CFrame.new(0,-15,21) else plotRules.surfaceCFrame(plot))
 root.AssemblyLinearVelocity=Vector3.zero
 root.AssemblyAngularVelocity=Vector3.zero
end
local function home(pl,outside)
 local host=hud.ReturnHome(pl)
 if not host then return end
 pl:SetAttribute("VisitingUserId",nil)
 local plot=plotRules.getOwnedSlot(pl.UserId)
 if plot then move(pl,plot,outside) end
 if not outside then task.spawn(hud.save,host,false) end
end
local function withdraw(pl)
 invited[pl]=nil
 for other,offer in invited do
  if offer.host==pl then invited[other]=nil end
 end
end
local function hasGuests(pl)
 for _,other in players:GetPlayers() do
  if other~=pl and hud.Host(other)==pl then return true end
 end
 return false
end
visits.OnServerEvent:Connect(function(pl,op,id)
 if not ready(pl) or os.clock()<(last[pl] or 0) then return end
 last[pl]=os.clock()+.35
 if op=="home" then home(pl) return end
 if hud.Host(pl)~=pl or type(id)~="number" or id~=id or math.abs(id)>9007199254740991 or id%1~=0 then return end
 local other=players:GetPlayerByUserId(id)
 if other==pl or not ready(other) then return end
 if op=="remove" and hud.Host(other)==pl then home(other) return end
 if hud.Host(other)~=other then return end
 if op=="invite" and not hasGuests(other) then
  if not withinInviteRange(pl,other) then visits:FireClient(pl,"far") return end
  local old=invited[other]
  if old and old.expires>os.clock() then visits:FireClient(pl,"busy") return end
  invited[other]={host=pl,expires=os.clock()+30}
  visits:FireClient(other,"offer",pl)
  visits:FireClient(pl,"sent")
 elseif op=="decline" or op=="accept" then
  local offer=invited[pl]
  if not offer or offer.host~=other then return end
  invited[pl]=nil
  if op=="decline" then return end
  if offer.expires<=os.clock() or hasGuests(pl) or not hud.Visit(pl,other) then
   visits:FireClient(pl,"expired")
   return
  end
  withdraw(pl)
  pl:SetAttribute("VisitingUserId",other.UserId)
  move(pl,activeSlot(pl))
 end
end)
visits.Parent=game.ReplicatedStorage

local function enter(player, ch)
 local p = activeSlot(player)
 if not p or not ch then return end
 local root = ch:WaitForChild("HumanoidRootPart",10)
 if not root or ch~=player.Character or activeSlot(player)~=p then return end
 -- CharacterAdded may precede the engine's default spawn placement.
 local deadline=os.clock()+10
 while not ch:IsDescendantOf(workspace) do
  if player.Character~=ch or os.clock()>deadline then return end
  task.wait()
 end
 game:GetService("RunService").Heartbeat:Wait()
 if player.Character~=ch or not root:IsDescendantOf(workspace) or activeSlot(player)~=p then return end
 ch:PivotTo(plotRules.surfaceCFrame(p))
 root.AssemblyAngularVelocity=Vector3.zero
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
 withdraw(player)
 last[player]=nil
 local slot=plotRules.getOwnedSlot(player.UserId)
 for _,other in players:GetPlayers() do
  if other~=player and hud.Host(other)==player then home(other,slot) end
 end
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
local lastNear={}
while task.wait(.05) do
 local open={}
 for _,pl in ipairs(players:GetPlayers()) do
  local ch=pl.Character
  local root=ch and ch:FindFirstChild("HumanoidRootPart")
  local hum=ch and ch:FindFirstChildOfClass("Humanoid")
  if root and hum and hum.Health>0 then
   local pos=root.Position
   if not pl:GetAttribute("Site") then continue end
   local ownedPlot=activeSlot(pl)
   local riding=false
   for b in pairs(belts) do
    local v=b.CFrame:PointToObjectSpace(pos)
    if math.abs(v.X)<b.Size.X*.5 and math.abs(v.Z)<b.Size.Z*.5 and v.Y>.4 and v.Y<13 then
     if ownedPlot then transit(ch,root,b,v) end
     riding=v.Y<5 and hum.FloorMaterial~=Enum.Material.Air
     break
    end
   end
   if hum:GetAttribute("AppliedPetMove")~=(pl:GetAttribute("PetMove") or 0) or hum:GetAttribute("AppliedMoveTier")~=(pl:GetAttribute("MiningMoveTier") or 0) or riding~=(boost[pl]==true) or hum:GetAttribute("MovementRelics")~=(pl:GetAttribute("PlotRelicMask") or 0) then
    boost[pl]=riding or nil
    applySpeed(pl,hum)
   end
   for _,p in pairs(plots) do
    if ownedPlot==p then
     -- Use the fixed entrance, not the moving arm or elevated nameplate.
     local delta=pos-p.Owner.Position
     local radius=if p:GetAttribute("Open") then 43 else 38
     if math.abs(pos.Y-p.DigSite.Position.Y)<16 and delta.X^2+delta.Z^2<radius^2 then
      lastNear[p]=os.clock()
      open[p]=true
     end
    elseif plotRules.areaAt(p.DigSite, pos) ~= nil then
     ch:PivotTo(p.Owner.CFrame*CFrame.new(0,-15,21))
    end
   end
  end
 end
 for _,p in pairs(plots) do
  local keepOpen=open[p] or os.clock()-(lastNear[p] or -math.huge)<.55
  if p:GetAttribute("Open")~=keepOpen then p:SetAttribute("Open",keepOpen) end
 end
end
