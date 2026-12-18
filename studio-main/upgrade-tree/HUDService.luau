local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local Teleport=game:GetService("TeleportService")
local api=require(script.Parent.HUDData)
local config=require(script.Parent.HUDConfig)
local pets=api.PetStats
local rules=require(script.Parent.PlotRules)
local remote=game.ReplicatedStorage:WaitForChild("HUD16Action")
local REGEN=4
local states,limits,travelling={},{},{}
local function get(pl)
 local s=states[pl]
 if not s or s.char~=pl.Character then
  s={char=pl.Character,heat=0}
  states[pl]=s
  pl:SetAttribute("Heat",0)
 end
 s.equipped=api.Equipped(pl)
 s.petPower=api.PetPower(pl)
 local _,percent=api.Cooler(pl)
 local site=workspace.Core52:FindFirstChild(pl:GetAttribute("Site") or "")
 s.cooling=if site and site:GetAttribute("CoolingOn")==false then 0 else percent
 s.ark=require(game.ReplicatedStorage.ToolCatalog).effects(pl).heat
 return s
end
local function fitHelmet(ch)
 local head=ch:FindFirstChild("Head")
 if not head or ch:FindFirstChild("MineHelmet") then return end
 local model=Instance.new("Model")
 model.Name="MineHelmet"
 local scale=math.clamp(head.Size.Y,.8,1.45)
 local function piece(name,shape,x,y,z,dy,dz,hex,rotate)
  local part=Instance.new("Part")
  part.Name=name
  part.Shape=shape
  part.Size=Vector3.new(x,y,z)*scale
  part.Color=Color3.fromHex(hex)
  part.Material=Enum.Material.SmoothPlastic
  part.CanCollide=false part.CanTouch=false part.CanQuery=false
  part.Massless=true part.CastShadow=false
  part.CFrame=head.CFrame*CFrame.new(0,dy*scale,dz*scale)*(rotate or CFrame.identity)
  local joint=Instance.new("WeldConstraint")
  joint.Part0=head joint.Part1=part joint.Parent=part
  part.Parent=model
  return part
 end
 local cyl=Enum.PartType.Cylinder
 local vertical=CFrame.Angles(0,0,math.pi/2)
 local forward=CFrame.Angles(0,math.pi/2,0)
 piece("Shell",Enum.PartType.Ball,1.42,1.07,1.44,.38,0,"FFAA24")
 piece("Brim",cyl,.1,1.62,1.62,.28,-.08,"FFBC37",vertical)
 piece("Strap",cyl,.16,1.46,1.46,.43,0,"253344",vertical)
 piece("Ridge",Enum.PartType.Ball,.23,1.14,1.44,.4,0,"FFCA48")
 piece("Housing",cyl,.24,.45,.45,.51,-.71,"243347",forward)
 piece("Ring",cyl,.07,.39,.39,.51,-.85,"A7B8C2",forward)
 piece("Lens",cyl,.04,.31,.31,.51,-.9,"FFF0C8",forward)
 model.Parent=ch
end
local function measure(pl)
  local site=workspace:FindFirstChild("Core52")
  local plot=site and site:FindFirstChild(pl:GetAttribute("Site") or "")
  local pad=plot and plot:FindFirstChild("DigSite")
  local ch=pl.Character
  local body=ch and ch:FindFirstChild("HumanoidRootPart")
  local hum=ch and ch:FindFirstChildOfClass("Humanoid")
  if not (pad and body and hum) then return 0 end
  local pos=pad.CFrame:PointToObjectSpace(body.Position)
  if math.abs(pos.X)>pad.Size.X/2 or math.abs(pos.Z)>pad.Size.Z/2 then return 0 end
  local feet=pos.Y-body.Size.Y/2-hum.HipHeight-(hum.RigType==Enum.HumanoidRigType.R6 and 2 or 0)
  return math.max(0,math.floor(pad.Size.Y/2-feet+.5))
 end
 local mineScale=require(game.ReplicatedStorage:WaitForChild('MineScale'))
local burnPerSecond=10

-- Read once around the avatar, then intersect individual body bounds with
-- the filled portion of each cell. Tools and accessories never count.
local function moltenContact(ch,d)
 if d<=0 then return nil end
 local root=ch:FindFirstChild("HumanoidRootPart")
 if not root then return nil end
 local depth=-root.Position.Y
 local band=mineScale.BlendWidth+10
 if not (depth>=mineScale.LavaStart-10 and depth<=mineScale.LavaEnd+10)
  and not (depth>=mineScale.Layers[2].bottom-band and depth<=mineScale.Layers[3].bottom+band) then return nil end
 local parts={}
 local lo,hi=root.Position,root.Position
 for _,part in ch:GetChildren() do
  if part:IsA("BasePart") and part~=root and (part.Position-root.Position).Magnitude<12 then
   local cf,h=part.CFrame,part.Size*.5
   local ext=cf.RightVector:Abs()*h.X+cf.UpVector:Abs()*h.Y+cf.LookVector:Abs()*h.Z
   local a,b=cf.Position-ext,cf.Position+ext
   lo,hi=lo:Min(a),hi:Max(b)
   table.insert(parts,{a,b})
  end
 end
 if #parts==0 then return nil end
 local region=Region3.new(lo-Vector3.one*.04,hi+Vector3.one*.04):ExpandToGrid(4)
 local origin=region.CFrame.Position-region.Size*.5
 local cells=workspace.Terrain:ReadVoxelChannels(region,4,{"LiquidOccupancy"}).LiquidOccupancy
 for x,plane in cells do
  for y,row in plane do
   for z,fill in row do
    if fill<=0 then continue end
    local v=origin+Vector3.new(x-1,y-1,z-1)*4
    for _,bounds in parts do
     local a,b=bounds[1],bounds[2]
     if b.X>v.X and a.X<v.X+4 and b.Z>v.Z and a.Z<v.Z+4
      and b.Y>v.Y and a.Y<=v.Y+4*fill+.04 then
      return if -v.Y<=mineScale.LavaEnd then "Lava" else "Liquid"
     end
    end
   end
  end
 end
end

local function setBurning(s,on)
 if not on then
  if s.flames then
   for _,fire in s.flames do fire:Destroy() end
   s.flames=nil
  end
  return
 end
 if s.flames then return end
 s.flames={}
 for _,names in {{"UpperTorso","Torso"},{"LeftUpperArm","Left Arm"},{"RightUpperArm","Right Arm"}} do
  local part=s.char:FindFirstChild(names[1]) or s.char:FindFirstChild(names[2])
  if part then
   local fire=Instance.new("Fire")
   fire.Name="MineOverheat"
   fire.Color=Color3.fromRGB(255,171,40)
   fire.SecondaryColor=Color3.fromRGB(255,61,12)
   fire.Size=if names[1]=="UpperTorso" then 5.4 else 2.4
   fire.Heat=6
   fire.Parent=part
   table.insert(s.flames,fire)
  end
 end
end

local function tickHeat(s,d,dt,contact)
 local slow,cool,resist=0,0,0
 for _,id in ipairs(s.equipped) do
  local stat=pets[id]
  local power=(s.petPower and s.petPower[id]) or stat[2]
  if stat[1]==1 then slow+=power
  elseif stat[1]==2 then cool+=power
  elseif stat[1]==3 then resist+=power end
 end
 local fraction=math.clamp(d/mineScale.Studs,0,1)
 -- Keep shallow heat close to the original curve. At full depth, fill in 4s.
 local ambient=.35+2.15*fraction+(100/4-2.5)*fraction^4
 local rate=if d<=0 then -18*(1+cool/100)
  else ambient*math.max(0,1-slow/100)
 local molten=contact=="Lava" or contact=="Liquid"
 local factor=1-(s.cooling or 0)/100
 if d>0 then rate*=factor*(s.ark or 1) end
 local before=if molten then 100 else s.heat
 s.heat=math.clamp(before+rate*dt,0,100)
 if s.heat<100 then return 0 end
 -- Only charge the fraction of this step spent at the cap.
 local burningTime=if before==100 then dt else math.max(0,dt-(100-before)/rate)
 return burnPerSecond*burningTime*math.max(0,1-resist/100)*(if contact=="Lava" or contact=="Liquid" then factor else 1)
end

local function fail(pl)
 travelling[pl]=nil
 if pl.Parent then remote:FireClient(pl,"이동하지 못했어요. 잠시 후 다시 시도하세요.") end
end
Teleport.TeleportInitFailed:Connect(function(pl,_,_,id)
 if id==config.LobbyPlaceId and travelling[pl] then fail(pl) end
end)
-- Appraiser interaction is separate from the Robux shop.
-- Preview meshes match studio-main/ApplyPlotCoolers.luau.
local templates=game.ServerStorage:FindFirstChild("PlotCoolers")
if templates then
 local folder=Instance.new("Folder")
 folder.Name="CoolerDisplays"
 for i=1,5 do
  local src=templates:FindFirstChild("DTC_Cooler"..i)
  if src then
   local m=Instance.new("Model")
   m.Name=src.Name
   for _,part in src:GetDescendants() do
    if part:IsA("MeshPart") then
     local copy=part:Clone()
     copy:ClearAllChildren()
     copy.Anchored=true
     copy.Parent=m
    end
   end
   m.Parent=folder
  end
 end
 folder.Parent=game.ReplicatedStorage
end
local function coolerQuote(pl)
 local tier,rate,price,after=api.Cooler(pl)
 pl:SetAttribute("WorkshopCooler",game.HttpService:JSONEncode({tier=tier,rate=rate,price=price,after=after,owner=api.Host(pl)==pl}))
end
local upgrades={}
local counters,workshops,nextSwitch={},{},{}
local function atCounter(pl,root)
 local character=pl.Character
 local body=character and character:FindFirstChild("HumanoidRootPart")
 local hum=character and character:FindFirstChildOfClass("Humanoid")
 return root and root:IsDescendantOf(workspace) and body and hum and hum.Health>0
  and (body.Position-root.Position).Magnitude<=12
end
for _,id in {"PlotA","PlotB","PlotC","PlotD"} do
 local plot=workspace.Core52[id]
 local station=plot:FindFirstChild("Upgrade Shop")
 local engineer=station and station:FindFirstChild("UpgradeEngineer")
 local anchor=engineer and engineer:FindFirstChild("HumanoidRootPart")
 if anchor then
  local p=Instance.new("ProximityPrompt")
  p.Name="UpgradeTree"
  p.Style=Enum.ProximityPromptStyle.Custom
  p.ObjectText="업그레이드 상점"
  p.ActionText="능력 강화"
  p.KeyboardKeyCode=Enum.KeyCode.E
  p.GamepadKeyCode=Enum.KeyCode.ButtonX
  p.MaxActivationDistance=12
  p.RequiresLineOfSight=false
  p.Triggered:Connect(function(pl)
   if pl:GetAttribute("Site")~=id or not pl:GetAttribute("HUD16State") or travelling[pl] or not atCounter(pl,anchor) then return end
   counters[pl],workshops[pl],upgrades[pl]=nil,nil,anchor
   remote:FireClient(pl,"openUpgradeTree",p)
  end)
  p.Parent=anchor
 end
 local smith=plot:FindFirstChild("Tool Works")
 local artisan=smith and smith:FindFirstChild("Toolsmith")
 local bench=artisan and artisan:FindFirstChild("HumanoidRootPart")
 if bench then
  local prompt=Instance.new("ProximityPrompt")
  prompt.Name="ToolWorkshop"
  prompt.Style=Enum.ProximityPromptStyle.Custom
  prompt.ObjectText="도구 상인"
  prompt.ActionText="강화 · 도구 구매"
  prompt.KeyboardKeyCode=Enum.KeyCode.E
  prompt.GamepadKeyCode=Enum.KeyCode.ButtonX
  prompt.MaxActivationDistance=12
  prompt.RequiresLineOfSight=false
  prompt.Triggered:Connect(function(pl)
   if not pl:GetAttribute("Site") or not pl:GetAttribute("HUD16State") or travelling[pl] or pl:GetAttribute("Site")~=id or not atCounter(pl,bench) then return end
   counters[pl]=nil
   upgrades[pl]=nil
   workshops[pl]=bench
   coolerQuote(pl)
   remote:FireClient(pl,"openWorkshop",prompt)
  end)
  prompt.Parent=bench
 end
 local exchange=plot:FindFirstChild("Ore Exchange")
 local npc=exchange and exchange:FindFirstChild("Appraiser")
 local root=npc and npc:FindFirstChild("HumanoidRootPart")
 if root then
  local prompt=Instance.new("ProximityPrompt")
  prompt.Name="AppraiseResources"
  prompt.Style=Enum.ProximityPromptStyle.Custom
  prompt.ObjectText="광물 감정사"
  prompt.ActionText="자원 판매"
  prompt.KeyboardKeyCode=Enum.KeyCode.E
  prompt.GamepadKeyCode=Enum.KeyCode.ButtonX
  prompt.HoldDuration=0
  prompt.MaxActivationDistance=12
  prompt.RequiresLineOfSight=false
  prompt.Triggered:Connect(function(pl)
   if not pl:GetAttribute("Site") or not pl:GetAttribute("HUD16State") or travelling[pl] or pl:GetAttribute("Site")~=id or not atCounter(pl,root) then return end
   workshops[pl]=nil
   upgrades[pl]=nil
   counters[pl]=root
   remote:FireClient(pl,"openExchange",prompt)
  end)
  prompt.Parent=root
 else
  warn("Missing appraiser at "..id)
 end
end
local function currentCounter(pl,part)
 local plot=workspace.Core52:FindFirstChild(pl:GetAttribute("Site") or "")
 return plot and part and part:IsDescendantOf(plot) and atCounter(pl,part)
end
remote.OnServerEvent:Connect(function(pl,op,id,expected)
 if not pl:GetAttribute("Site") or not pl:GetAttribute("HUD16State") or travelling[pl] then return end
 if pl.Character and pl.Character:GetAttribute("FocusUntil") then return end
 if op=="quickSlot" then
  if type(id)~="number" or id%1~=0 or id<1 or id>10 then return end
  local ch=pl.Character
  local hum=ch and ch:FindFirstChildOfClass("Humanoid")
  if not hum or hum.Health<=0 or os.clock()<(nextSwitch[pl] or 0) then return end
  nextSwitch[pl]=os.clock()+.05
  if not api.SelectSlot(pl,id) then return end
  local bag=pl:FindFirstChildOfClass("Backpack")
  if bag then
   for _,tool in bag:GetChildren() do
    if tool:IsA("Tool") and tool:GetAttribute("MasterDig") then hum:EquipTool(tool) break end
   end
  end
  return
 end
 if os.clock()<(limits[pl] or 0) then return end
 limits[pl]=os.clock()+.22
 if op=="equip" and type(id)=="string" and #id<=8 then
  api.Equip(pl,id,expected)
 elseif op=="coolerUpgrade" then
  local site=workspace.Core52:FindFirstChild(pl:GetAttribute("Site") or "")
  if not currentCounter(pl,workshops[pl]) or not site or not site:GetAttribute("CoolerMount")
   or id~=pl.UserId or api.Host(pl)~=pl or site:GetAttribute("Occupant")~=pl.Name
   or not pl:GetAttribute("MineReady") or not api.Mine(pl) then
   remote:FireClient(pl,"workshopResult","내 부지의 도구 상점에서 강화할 수 있어요.")
   return
  end
  local before=api.Cooler(pl)
  local message=api.BuyCooler(pl,expected)
  coolerQuote(pl)
  if api.Cooler(pl)>before then message="냉각기 강화 완료  ·  "..(before+1).."단계" end
  remote:FireClient(pl,"workshopResult",message or "냉각기 단계를 다시 확인해 주세요.")
 elseif op=="rigUpgrade" then
  local host=api.Host(pl)
  local site=workspace.Core52:FindFirstChild(pl:GetAttribute("Site") or "")
  if not currentCounter(pl,workshops[pl]) or not site or host.UserId~=id
    or host.Parent~=Players or host:GetAttribute("Site")~=site.Name or not host:GetAttribute("MineReady")
    or site:GetAttribute("Occupant")~=host.Name or not site:FindFirstChild("VerticalExcavator1") then
   remote:FireClient(pl,"workshopResult","현재 부지의 도구 상점을 다시 열어 주세요.")
   return
  end
  local result=api.UpgradeRig(pl,expected)
  remote:FireClient(pl,"workshopResult",result or "시추기 단계가 바뀌었어요. 다시 확인해 주세요.")
 elseif op=="moveUpgrade" or op=="rangeUpgrade" or ((op=="speedUpgrade" or op=="focusUpgrade") and upgrades[pl]) then
  if not currentCounter(pl,upgrades[pl]) then return end
  local message=api.ToolAction(pl,op,id,expected)
  remote:FireClient(pl,"workshopResult",message or "단계를 다시 확인해 주세요.")
 elseif op=="toolBuy" or op=="toolEquip" or op=="toolUpgrade" or op=="bagUpgrade" or op=="speedUpgrade" or op=="focusUpgrade" or op=="lampUpgrade" then
  if not currentCounter(pl,workshops[pl]) then return end
  local message=api.ToolAction(pl,op,id,expected)
  if message then remote:FireClient(pl,"workshopResult",message) end
 elseif op=="sellAll" then
  if not currentCounter(pl,counters[pl]) then return end
  local amount=api.SellAll(pl,id)
  if amount~=0 then remote:FireClient(pl,"exchangePaid",amount) end
 elseif op=="restore" and type(id)=="string" and #id<=32 then
  api.Restore(pl,id)
 elseif op=="focus" then
  local plot=rules.getOwnedSlot(api.Host(pl).UserId)
  local ch=pl.Character
  local root=ch and ch:FindFirstChild("HumanoidRootPart")
  local hum=ch and ch:FindFirstChildOfClass("Humanoid")
  if not plot or not root or not hum or hum.Health<=0 or plot.Name~=pl:GetAttribute("Site") then return end
  if root.Anchored or hum.SeatPart or ch:GetAttribute("FocusUntil") then return end
  local state=hum:GetState()
  if state==Enum.HumanoidStateType.Freefall or
   (hum.FloorMaterial==Enum.Material.Air and root.AssemblyLinearVelocity.Y<0
    and state~=Enum.HumanoidStateType.Swimming and state~=Enum.HumanoidStateType.Climbing) then return end
  local feet=root.Position.Y-root.Size.Y/2-hum.HipHeight-(hum.RigType==Enum.HumanoidRigType.R6 and 2 or 0)
  local seconds=require(game.ReplicatedStorage.ToolCatalog).focusSeconds((.25-feet)/mineScale.Studs,api.FocusTier(pl),pl)
  limits[pl]=os.clock()+seconds
  root.Anchored=true
  ch:SetAttribute("FocusDuration",seconds)
  ch:SetAttribute("FocusUntil",workspace:GetServerTimeNow()+seconds)
  local ok,err=pcall(function()
   while workspace:GetServerTimeNow()<ch:GetAttribute("FocusUntil") do
    Run.Heartbeat:Wait()
    if pl.Character~=ch or not root.Parent or hum.Health<=0 or pl:GetAttribute("Site")~=plot.Name then return end
   end
   if rules.getOwnedSlot(api.Host(pl).UserId)==plot then
    ch:PivotTo(rules.surfaceCFrame(plot))
   end
  end)
  ch:SetAttribute("FocusUntil",nil)
  ch:SetAttribute("FocusDuration",nil)
  if root.Parent then
   root.AssemblyAngularVelocity=Vector3.zero
   root.AssemblyLinearVelocity=Vector3.zero
   root.Anchored=false
  end
  if not ok then warn(err) end
 elseif op=="lobby" then
  if Run:IsStudio() then remote:FireClient(pl,"로비 이동은 게시된 게임에서만 가능해요.") return end
  if not config.LobbyPlaceId or config.LobbyPlaceId<=0 then fail(pl) return end
  travelling[pl]=true
  local host=api.Host(pl)
  if (host~=pl and not api.save(host,false)) or not api.save(pl,false) or not pcall(function() Teleport:TeleportAsync(config.LobbyPlaceId,{pl}) end) then fail(pl) end
 end
end)
local function startProfile(pl)
 local function watch(ch)
  local hum=ch:WaitForChild("Humanoid",10)
  if not hum or ch~=pl.Character then return end
  hum.Died:Once(function() api.TrackPosition(pl,ch) end)
 end
 pl.CharacterAdded:Connect(watch)
 pl.CharacterRemoving:Connect(function(ch) api.TrackPosition(pl,ch) end)
 if pl.Character then task.spawn(watch,pl.Character) end
 api.load(pl)
 task.spawn(api.CheckBatteryPass,pl)
end
local batteryPass=require(game.ReplicatedStorage.ToolCatalog).batteryPass
if batteryPass>0 then
 game:GetService("MarketplaceService").PromptGamePassPurchaseFinished:Connect(function(p,id,success)
  if success and id==batteryPass then api.CheckBatteryPass(p) end
 end)
 task.spawn(function()
  while task.wait(120) do
   for _,pl in Players:GetPlayers() do task.spawn(api.CheckBatteryPass,pl) end
  end
 end)
end
Players.PlayerAdded:Connect(startProfile)
for _,pl in Players:GetPlayers() do task.spawn(startProfile,pl) end
Players.PlayerRemoving:Connect(function(pl)
 upgrades[pl]=nil nextSwitch[pl]=nil workshops[pl]=nil counters[pl]=nil states[pl]=nil limits[pl]=nil travelling[pl]=nil api.save(pl,true)
end)
task.spawn(function()
 while task.wait(40) do for _,p in Players:GetPlayers() do task.spawn(api.save,p,false) end end
end)
game:BindToClose(api.Close)
local elapsed=0
 Run.Heartbeat:Connect(function(dt)
  elapsed=elapsed+dt
  if elapsed<.1 then return end
  local step=elapsed;elapsed=0
  for _,pl in ipairs(Players:GetPlayers()) do
   if pl:GetAttribute("Site") then
    api.TrackPosition(pl,pl.Character)
    local s=get(pl)
    local hum=s.char and s.char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health>0 then
     local d=measure(pl)
     api.TickLamp(pl,d,step)
     fitHelmet(s.char)
     local contact=moltenContact(s.char,d)
     if pl:GetAttribute("SfxContact")~=contact then pl:SetAttribute("SfxContact",contact) end
     local damage=tickHeat(s,d,step,contact)
     pl:SetAttribute("Heat",math.floor(s.heat))
     pl:SetAttribute("DTCDepth",d)
     if damage>0 then
      hum:TakeDamage(damage)
     elseif d==0 and s.heat<100 and hum.Health<hum.MaxHealth then
      hum.Health=math.min(hum.MaxHealth,hum.Health+REGEN*math.min(step,1))
     end
     setBurning(s,s.heat>=100 and hum.Health>0)
    else
     setBurning(s,false)
    end
   elseif states[pl] then
    setBurning(states[pl],false)
    states[pl]=nil
    pl:SetAttribute("Heat",0)
   end
  end
 end)


-- MineHelmetV1 installed
