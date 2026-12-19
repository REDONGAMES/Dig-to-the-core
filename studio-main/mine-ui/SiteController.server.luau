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
 -- Studio test sessions may leave an unowned movement lock after placement.
 if game:GetService("RunService"):IsStudio() then
  task.spawn(function()
   local stale
   while pl.Parent==players do
    task.wait(1)
    local ch=pl.Character
    local hrp=ch and ch:FindFirstChild("HumanoidRootPart")
    local hum=ch and ch:FindFirstChildOfClass("Humanoid")
    if hrp and hrp.Anchored and hum and hum.Health>0 and not hum.SeatPart
     and pl:GetAttribute("Site") and pl:GetAttribute("MineReady")
     and not ch:GetAttribute("FocusUntil") and not ch:GetAttribute("KeepMovementLocked") then
     if stale==hrp then
      hrp.AssemblyLinearVelocity=Vector3.zero
      hrp.AssemblyAngularVelocity=Vector3.zero
      hrp.Anchored=false
      held=nil
     end
     stale=hrp
    else stale=nil end
   end
  end)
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
local movementCatalog=require(game.ReplicatedStorage:WaitForChild("ToolCatalog"))
local function applySpeed(player,hum)
 local base=16
 local mask=player:GetAttribute("PlotRelicMask") or 0
 hum:SetAttribute("MovementRelics",mask)
 local rank=player:GetAttribute("MiningMoveTier") or 0
 hum:SetAttribute("AppliedMoveTier",rank)
 local petMove=player:GetAttribute("PetMove") or 0
 hum:SetAttribute("AppliedPetMove",petMove)
 hum.WalkSpeed=base*(1+petMove/100)*(1+movementCatalog.movePercent(rank)/100)*(if bit32.btest(mask,1) then 1.1 else 1)+(boost[player] and 8 or 0)
end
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
local last={}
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
 ch:PivotTo(if outside then outside.Owner.CFrame*CFrame.new(0,-15,21) else plotRules.entranceCFrame(plot,ch))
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
local function hasGuests(pl)
 for _,other in players:GetPlayers() do
  if other~=pl and hud.Host(other)==pl then return true end
 end
 return false
end
local modes={private=true,friends=true,list=true,public=true}
local revisions,saving={},{}
local function allowed(owner,guest)
 local a=hud.PlotAccess(owner)
 if not a then return false end
 if a.mode=="public" then return true end
 if a.mode=="list" then return a.ids[tostring(guest.UserId)]~=nil end
 if a.mode=="friends" then
  local ok,yes=pcall(function()return owner:IsFriendsWithAsync(guest.UserId)end)
  return ok and yes==true
 end
 return false
end
local nextEntryNotice=setmetatable({}, {__mode="k"})
local function explainEntry(pl,plot)
 local owner=players:FindFirstChild(plot:GetAttribute("Occupant") or "")
 if not owner or owner==pl or not owner:IsA("Player") then return end
 local now=os.clock()
 if now<(nextEntryNotice[pl] or 0) then return end
 nextEntryNotice[pl]=now+4
 -- Friendship lookup can yield. Never block the gate loop.
 task.spawn(function()
  local rev=revisions[owner]
  local access=allowed(owner,pl)
  if pl.Parent==players and owner.Parent==players and revisions[owner]==rev
   and plot:GetAttribute("Occupant")==owner.Name and activeSlot(pl)~=plot then
   visits:FireClient(pl,"entry",access and "visit" or "denied")
  end
 end)
end
-- Friendship lookups can yield. Keep permission changes and evictions independent
-- of the roster, and never replace a newer response with an older one.
local pendingRoster={}
local function sendRoster(pl,request)
 local members=players:GetPlayers()
 local permissions={}
 for _,other in members do
  if pl==other then continue end
  local revision=revisions[other]
  if ready(other) and hud.Host(other)==other and allowed(other,pl) then
   permissions[other]=revision or 0
  end
  if pendingRoster[pl]~=request or pl.Parent~=players then return end
 end
 local roster={}
 for _,other in members do
  if pl==other or other.Parent~=players then continue end
  local owner=hud.Host(other)
  local their=hud.PlotAccess(other)
  local available=not not ready(other) and owner==other and other:GetAttribute("MineReady")==true
  local canVisit=available and permissions[other]==(revisions[other] or 0)
  table.insert(roster,{id=other.UserId,name=other.Name,display=other.DisplayName,
   guest=owner==pl,available=available,
   visit=canVisit,friend=canVisit and their~=nil and their.mode=="friends"})
 end
 pendingRoster[pl]=nil
 local a,persistent=hud.PlotAccess(pl)
 if not a then return end
 visits:FireClient(pl,"state",{mode=a.mode,ids=a.ids,roster=roster,host=pl:GetAttribute("VisitingUserId"),
  persistent=persistent,saving=saving[pl]~=nil,message=request.message})
end
local function send(pl,msg)
 if pl.Parent~=players then return end
 local pending=pendingRoster[pl]
 local request={message=msg or (pending and pending.message)}
 pendingRoster[pl]=request
 task.spawn(sendRoster,pl,request)
end
local function changed(pl,msg)
 local rev=(revisions[pl] or 0)+1
 revisions[pl]=rev
 local a,persistent=hud.PlotAccess(pl)
 if persistent and not saving[pl] then
  local token={}
  saving[pl]=token
  task.spawn(function()
   while saving[pl]==token and pl.Parent==players do
    task.wait(1)
    if saving[pl]~=token or pl.Parent~=players then return end
    local version=revisions[pl]
    local ok=hud.save(pl,false)
    if saving[pl]~=token then return end
    if version==revisions[pl] then
     saving[pl]=nil
     send(pl,ok and "권한 설정을 저장했어요." or "저장 실패 · 설정을 다시 확인해 주세요.")
     return
    end
   end
  end)
 end
 send(pl,msg)
 for _,guest in players:GetPlayers() do
  if guest==pl or hud.Host(guest)~=pl then continue end
  local permitted=allowed(pl,guest)
  if revisions[pl]~=rev then return end
  if not permitted and hud.Host(guest)==pl then
   home(guest)
   send(guest,"방문 권한이 변경되어 내 부지로 돌아왔어요.")
  end
 end
 if revisions[pl]==rev then send(pl) end
end
local function validId(id)
 return type(id)=="number" and id==id and math.abs(id)<=9007199254740991 and id%1==0
end
local lastRead={}
visits.OnServerEvent:Connect(function(pl,op,id)
 if not ready(pl) then return end
 local now=os.clock()
 if op=="list" then
  if now>=(lastRead[pl] or 0) then lastRead[pl]=now+.5 send(pl) end
  return
 end
 if now<(last[pl] or 0) then return end
 last[pl]=now+.3
 if op=="home" then
  local host=hud.Host(pl)
  if host~=pl then home(pl) send(pl,"내 부지로 돌아왔어요.") send(host) end
  return
 end
 if hud.Host(pl)~=pl then send(pl,"내 부지로 돌아간 뒤 변경해 주세요.") return end
 local a=hud.PlotAccess(pl)
 if not a then return end
 if op=="mode" then
  if type(id)~="string" or not modes[id] then return end
  if a.mode==id then send(pl) return end
  a.mode=id
  changed(pl,"공개 범위를 변경했어요.")
  return
 end
 if not validId(id) or id==pl.UserId then return end
 local key=tostring(id)
 if op=="delete" then
  if a.ids[key] then
   a.ids[key]=nil
   changed(pl,"화이트리스트에서 삭제했어요.")
  else send(pl) end
  return
 end
 local other=players:GetPlayerByUserId(id)
 if not other or other.Parent~=players then send(pl,"이미 서버를 떠난 플레이어예요.") return end
 if op=="add" then
  if a.ids[key] then send(pl,"이미 등록된 플레이어예요.") return end
  a.ids[key]=other.Name
  if a.mode=="private" then a.mode="list" end
  changed(pl,"화이트리스트에 등록했어요.")
  if a.mode=="list" and a.ids[key] and other.Parent==players then
   visits:FireClient(other,"notice",pl.DisplayName.."님의 부지에 방문할 수 있어요.")
  end
 elseif op=="remove" and hud.Host(other)==pl then
  home(other)
  send(other,"내 부지로 돌아왔어요.")
  send(pl,"방문자를 내보냈어요.")
 elseif op=="visit" then
  local rev=revisions[other]
  if not ready(other) or hud.Host(other)~=other then send(pl) return end
  local permitted=allowed(other,pl)
  if rev~=revisions[other] then send(pl) return end
  if not permitted then
   if pl.Parent==players then visits:FireClient(pl,"entry","denied") end
   send(pl) return
  end
  if not ready(pl) or not ready(other) or hud.Host(pl)~=pl or hud.Host(other)~=other or hasGuests(pl) or not hud.Visit(pl,other) then
   send(pl,"내 부지에 방문자가 있거나 지금은 이동할 수 없어요.") return
  end
  pl:SetAttribute("VisitingUserId",other.UserId)
  move(pl,activeSlot(pl))
  send(pl,"방문 중 · 설정에서 내 부지로 돌아갈 수 있어요.")
  send(other,"새 방문자가 입장했어요.")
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
 ch:PivotTo(plotRules.entranceCFrame(p,ch))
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
 pendingRoster[player]=nil
 revisions[player]=nil saving[player]=nil lastRead[player]=nil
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
     explainEntry(pl,p)
    end
   end
  end
 end
 for _,p in pairs(plots) do
  local keepOpen=open[p] or os.clock()-(lastNear[p] or -math.huge)<.55
  if p:GetAttribute("Open")~=keepOpen then p:SetAttribute("Open",keepOpen) end
 end
end
