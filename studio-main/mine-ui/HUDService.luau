-- DTC automatic terrain sales only v1
-- DTC terrain sale zone v1
-- DTC ore auto sale and terrain 512 v1
local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local Teleport=game:GetService("TeleportService")
local api=require(script.Parent.HUDData)
local config=require(script.Parent.HUDConfig)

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
 local count=pl:GetAttribute("RebirthCount")
 if s.rebirth~=count then s.heat=0 s.rebirth=count s.suitSite=nil end
 s.petHeat=pl:GetAttribute("PetHeat") or 0
 s.petCool=pl:GetAttribute("PetCool") or 0
 s.petResist=pl:GetAttribute("PetResist") or 0
 local coolerTier,percent=api.Cooler(pl)
 s.coolerTier=coolerTier
 local site=workspace.Core52:FindFirstChild(pl:GetAttribute("Site") or "")
 s.cooling=if site and site:GetAttribute("CoolingOn")==false then 0 else percent
 s.ark=require(game.ReplicatedStorage.ToolCatalog).effects(pl).heat
 return s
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

local contactSeconds={Liquid=2}
local function tickHeat(s,d,dt,contact,shielded)
 local slow,cool,resist=s.petHeat or 0,s.petCool or 0,s.petResist or 0
 local fraction=math.clamp(d/mineScale.Studs,0,1)
 -- Base heat before equipment and environmental adjustments.
 local ambient=.35+2.15*fraction+(100/4-2.5)*fraction^4
 -- Suppress only the extra liquid heat. Retain physical contact for damage mitigation.
 local exposure=contact
 if shielded and contact=="Liquid" then exposure=nil end
 local seconds=contactSeconds[exposure]
 if seconds then ambient=math.max(ambient,100/seconds) end
 local rate=if d<=0 then -18*(1+cool/100)
  else ambient*math.max(0,1-slow/100)
 local factor=1-(s.cooling or 0)/100
 if d>0 then rate*=factor*(s.ark or 1) end
 -- Tier 5: use avatar depth only. The budget already includes cooling.
 if s.coolerTier==5 and (s.cooling or 0)>0 and d>0 and not exposure then
  local bonus=1-math.clamp(1-slow/100,0,1)*(s.ark or 1)
  local extraSeconds=30*math.clamp(bonus/.5,0,1)
  -- Preserve shallow heat and blend through the outer core to five minutes.
  local shallowRate=math.min(rate,100/(510+extraSeconds))
  local innerRate=100/(300+extraSeconds)
  local blend=math.clamp((fraction-.6)/.2,0,1)
  blend=blend*blend*(3-2*blend)
  rate=shallowRate*(1-blend)+innerRate*blend
  -- Approach the local equilibrium without resetting heat on depth changes.
  if fraction<.5 then
   local floor=200*fraction
   local coolingSpeed=2*(1-2*fraction)*(1+cool/100)
   if s.heat>=floor then s.heat=math.max(floor,s.heat-coolingSpeed*dt)
   else s.heat=math.min(floor,s.heat+rate*dt) end
   return 0
  end
 end
 local before=if contact=="Lava" then 100 else s.heat
 s.heat=math.clamp(before+rate*dt,0,100)
 if s.heat<100 then return 0 end
 -- Only charge the fraction of this step spent at the cap.
 local burningTime=if before==100 then dt else math.max(0,dt-(100-before)/rate)
 return burnPerSecond*burningTime*math.max(0,1-resist/100)*(if contact=="Lava" or contact=="Liquid" then factor else 1)
end

local suitTools=require(game.ReplicatedStorage.ToolCatalog).tracks[4]
local function holdingRailgun(pl,ch)
 local key,level=api.ActiveTool(pl)
 if not key or not level or level<1 or not table.find(suitTools,key) then return false end
 local tool=ch:FindFirstChildOfClass("Tool")
 return tool~=nil and tool:GetAttribute("MasterDig")==true and tool:GetAttribute("GearId")==key
end
local function removeSuit(ch)
 ch:SetAttribute("DiveCooling",false)
 ch:SetAttribute("DiveShield",false)
 ch:SetAttribute("DiveSuit",false)
end
local function checkSuitSelection(pl)
 local ch=pl.Character
 if ch and ch:GetAttribute("DiveSuit") and not table.find(suitTools,api.ActiveTool(pl) or "") then
  removeSuit(ch)
 end
end
local function setDiveSuit(pl,wanted)
 if typeof(wanted)~="boolean" or not pl:GetAttribute("MineReady") then return end
 local ch=pl.Character
 local hum=ch and ch:FindFirstChildOfClass("Humanoid")
 if not hum or hum.Health<=0 then return end
 local s=get(pl)
 if os.clock()<(s.nextSuit or 0) then return end
 if wanted then
  if not holdingRailgun(pl,ch) then return end
  s.suitSite=pl:GetAttribute("Site")
 end
 s.nextSuit=os.clock()+.35
 if wanted then ch:SetAttribute("DiveSuit",true) else removeSuit(ch) end
end
local function suitHeat(pl,s,d,dt,contact)
 local ch=s.char
 if ch:GetAttribute("DiveSuit") and (s.suitSite~=pl:GetAttribute("Site") or not pl:GetAttribute("MineReady")
  or not holdingRailgun(pl,ch)) then
  removeSuit(ch)
 end
 local outer=mineScale.layerAt(d).liquid==true
 local protected=ch:GetAttribute("DiveSuit")==true and contact~="Lava"
  and (outer or contact=="Liquid")
 local finale=api.InFinale(pl)
 local cooling=protected and outer and not finale
 if ch:GetAttribute("DiveShield")~=protected then ch:SetAttribute("DiveShield",protected) end
 if ch:GetAttribute("DiveCooling")~=cooling then ch:SetAttribute("DiveCooling",cooling) end
 if finale then return 0 end
 if cooling then
  -- Fixed net cooling in the outer core, independent of other equipment.
  s.heat=math.max(0,s.heat-dt)
  return 0
 end
 return tickHeat(s,d,dt,contact,protected)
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
    if part:IsA("BasePart") and part.Transparency<1 then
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
local function ensureSaleZone(plot)
 local exchange=plot:FindFirstChild("Ore Exchange")
 local pad=exchange and exchange:FindFirstChild("Counter pad")
 if not pad then return end
 -- Keep the inner edge fixed when expanding from 8 to 12 studs.
 if not exchange:GetAttribute("SaleShift4") then
  local parts,frames={},{}
  local delta=pad.CFrame.LookVector*4
  for _,part in exchange:GetDescendants() do
   if part:IsA("BasePart") then
    table.insert(parts,part)
    table.insert(frames,part.CFrame+delta)
   end
  end
  workspace:BulkMoveTo(parts,frames,Enum.BulkMoveMode.FireCFrameChanged)
  exchange:SetAttribute("SaleShift4",true)
 end
 local existing=exchange:FindFirstChild("TerrainSaleZone")
 if existing and existing:GetAttribute("MintSale") then return existing end
 local zone=Instance.new("Part")
 zone.Name="TerrainSaleZone"
 zone.Size=Vector3.new(12,.04,12)
 zone.Anchored=true
 zone.CanCollide=false
 zone.CanTouch=false
 zone.CanQuery=false
 zone.CastShadow=false
 zone.Transparency=1
 local offset=pad.Size.Z*.5+6.35
 local sand=plot:FindFirstChild("Dune sand")
 local ground=if sand then sand.Position.Y+sand.Size.Y*.5 else .05
 zone.CFrame=pad.CFrame*CFrame.new(0,ground+.025-pad.Position.Y,offset)
 local surface=Instance.new("SurfaceGui")
 surface.Name="AutoSale"
 surface.Face=Enum.NormalId.Top
 surface.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize
 surface.CanvasSize=Vector2.new(512,512)
 surface.LightInfluence=0
 surface.MaxDistance=125
 surface.Parent=zone
 local disk=Instance.new("Frame")
 disk.Size=UDim2.fromOffset(500,500)
 disk.Position=UDim2.fromOffset(6,6)
 disk.BackgroundColor3=Color3.fromHex("087965")
 disk.BackgroundTransparency=.34
 disk.BorderSizePixel=0
 disk.Parent=surface
 local corner=Instance.new("UICorner")
 corner.CornerRadius=UDim.new(.5,0)
 corner.Parent=disk
 local stroke=Instance.new("UIStroke")
 stroke.Color=Color3.fromHex("62FFDA")
 stroke.Thickness=11
 stroke.Parent=disk
 local function ring(parent,scale,width,color,alpha)
  local f=Instance.new("Frame")
  f.AnchorPoint=Vector2.new(.5,.5)
  f.Position=UDim2.fromScale(.5,.5)
  f.Size=UDim2.fromScale(scale,scale)
  f.BackgroundTransparency=1
  f.Parent=parent
  local c=Instance.new("UICorner",f)
  c.CornerRadius=UDim.new(.5,0)
  local line=Instance.new("UIStroke",f)
  line.Color=Color3.fromHex(color)
  line.Thickness=width
  line.Transparency=alpha
 end
 disk.BackgroundTransparency=.47
 disk.BackgroundColor3=Color3.fromHex("00AB80")
 stroke.Thickness=7
 ring(disk,.90,34,"36FFBD",.72)
 ring(disk,.84,4,"CEFFF1",.16)
 ring(disk,.68,2,"64FFCC",.4)
 local light=Instance.new("PointLight",zone)
 light.Color=Color3.fromHex("45FFBB")
 light.Range=9
 light.Brightness=1.35
 local aura=Instance.new("ParticleEmitter")
 aura.Name="MintRise"
 aura.Texture="rbxasset://textures/particles/sparkles_main.dds"
 aura.Color=ColorSequence.new(Color3.fromHex("50FFB1"),Color3.fromHex("DDFFF6"))
 aura.LightEmission=.85
 aura.Size=NumberSequence.new(.48,.12)
 aura.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.18,.12),NumberSequenceKeypoint.new(1,1)})
 aura.Speed=NumberRange.new(1.4,2.6)
 aura.Lifetime=NumberRange.new(.9,1.6)
 aura.Rate=4
 for i=1,12 do
  local a=math.pi*i/6
  local node=Instance.new("Attachment",zone)
  node.Position=Vector3.new(math.cos(a)*5.4,.08,math.sin(a)*5.4)
  aura:Clone().Parent=node
 end
 aura:Destroy()
 local sign=Instance.new("BillboardGui")
 sign.Name="SaleSign"
 sign.Size=UDim2.fromScale(8,2.6)
 sign.StudsOffsetWorldSpace=Vector3.new(0,7.5,0)
 sign.MaxDistance=105
 sign.LightInfluence=0
 sign.Parent=zone
 local panel=Instance.new("Frame",sign)
 panel.Size=UDim2.fromScale(.95,.73)
 panel.Position=UDim2.fromScale(.025,.06)
 panel.BackgroundColor3=Color3.new(1,1,1)
 panel.BorderSizePixel=0
 Instance.new("UICorner",panel).CornerRadius=UDim.new(.45,0)
 local border=Instance.new("UIStroke",panel)
 border.Color=Color3.fromHex("83FFCC")
 border.Thickness=2
 local grad=Instance.new("UIGradient",panel)
 grad.Color=ColorSequence.new(Color3.fromHex("12655B"),Color3.fromHex("062336"))
 grad.Rotation=90
 local function caption(parent,str,x,y,w,h,color)
  local label=Instance.new("TextLabel",parent)
  label.Position=UDim2.fromScale(x,y)
  label.Size=UDim2.fromScale(w,h)
  label.BackgroundTransparency=1
  label.Text=str
  label.Font=Enum.Font.BuilderSansExtraBold
  label.TextScaled=true
  label.TextColor3=Color3.fromHex(color)
  label.TextStrokeColor3=Color3.fromHex("053332")
  label.TextStrokeTransparency=.28
  return label
 end
 caption(panel,"자동판매",.22,.12,.70,.76,"F1FFFA")
 local coin=caption(panel,"$",.045,.15,.175,.70,"FFDF77")
 coin.BackgroundTransparency=0
 coin.BackgroundColor3=Color3.fromHex("86501B")
 Instance.new("UICorner",coin).CornerRadius=UDim.new(.5,0)
 Instance.new("UIStroke",coin).ApplyStrokeMode=Enum.ApplyStrokeMode.Border
 coin.UIStroke.Color=Color3.fromHex("FFDC73")
 caption(sign,"▼",.39,.76,.22,.24,"88FFCF")
 zone:SetAttribute("MintSale",true)
 if existing then existing:Destroy() end
 zone.Parent=exchange
 return zone
end

local saleZones={}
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
 saleZones[id]=ensureSaleZone(plot)
end
local function currentCounter(pl,part)
 local plot=workspace.Core52:FindFirstChild(pl:GetAttribute("Site") or "")
 return plot and part and part:IsDescendantOf(plot) and atCounter(pl,part)
end
local cancelledFocus={}
remote.OnServerEvent:Connect(function(pl,op,id,expected)
 local active=pl.Character
 if op=="cancelFocus" or op=="focus" then
  if active and active:GetAttribute("FocusUntil") then
   if op=="focus" or id==active:GetAttribute("FocusUntil") then cancelledFocus[active]=true end
   return
  end
  if op=="cancelFocus" then return end
 end
 if not pl:GetAttribute("Site") or not pl:GetAttribute("HUD16State") or travelling[pl] then return end
 if pl.Character and pl.Character:GetAttribute("FocusUntil") then return end
 if op=="diveSuit" then setDiveSuit(pl,id) return end
 if op=="quickSlot" then
  if type(id)~="number" or id%1~=0 or id<1 or id>10 then return end
  local ch=pl.Character
  local hum=ch and ch:FindFirstChildOfClass("Humanoid")
  if not hum or hum.Health<=0 or os.clock()<(nextSwitch[pl] or 0) then return end
  nextSwitch[pl]=os.clock()+.05
  if not api.SelectSlot(pl,id) then return end
  checkSuitSelection(pl)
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
 elseif op=="rigUpgrade" or op=="rigEquip" then
  local host=api.Host(pl)
  local site=workspace.Core52:FindFirstChild(pl:GetAttribute("Site") or "")
  if not currentCounter(pl,workshops[pl]) or not site or host.UserId~=id
    or host.Parent~=Players or host:GetAttribute("Site")~=site.Name or not host:GetAttribute("MineReady")
    or site:GetAttribute("Occupant")~=host.Name or not site:FindFirstChild("VerticalExcavator1") then
   remote:FireClient(pl,"workshopResult","현재 부지의 도구 상점을 다시 열어 주세요.")
   return
  end
  local result=if op=="rigEquip" then api.EquipRig(pl,expected) else api.UpgradeRig(pl,expected)
  remote:FireClient(pl,"workshopResult",result or "시추기 단계가 바뀌었어요. 다시 확인해 주세요.")
 elseif op=="moveUpgrade" or op=="rangeUpgrade" or ((op=="speedUpgrade" or op=="focusUpgrade") and upgrades[pl]) then
  if not currentCounter(pl,upgrades[pl]) then return end
  local message=api.ToolAction(pl,op,id,expected)
  remote:FireClient(pl,"workshopResult",message or "단계를 다시 확인해 주세요.")
 elseif op=="toolBuy" or op=="toolEquip" or op=="toolUpgrade" or op=="bagUpgrade" or op=="speedUpgrade" or op=="lampUpgrade" then
  if not currentCounter(pl,workshops[pl]) then return end
  local message=api.ToolAction(pl,op,id,expected)
  if op=="toolEquip" or op=="toolBuy" then checkSuitSelection(pl) end
  if message then remote:FireClient(pl,"workshopResult",message) end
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
  local seconds,base=require(game.ReplicatedStorage.ToolCatalog).focusSeconds((.25-feet)/mineScale.Studs,api.FocusTier(pl),pl)
  ch:SetAttribute("ReturnBase",base)
  local lockUntil=os.clock()+seconds
  limits[pl]=lockUntil
  root.Anchored=true
  ch:SetAttribute("FocusDuration",seconds)
  ch:SetAttribute("FocusUntil",workspace:GetServerTimeNow()+seconds)
  local ok,err=pcall(function()
   while workspace:GetServerTimeNow()<ch:GetAttribute("FocusUntil") do
    Run.Heartbeat:Wait()
    if cancelledFocus[ch] then return end
    if pl.Character~=ch or not root.Parent or hum.Health<=0 or pl:GetAttribute("Site")~=plot.Name then return end
   end
   if rules.getOwnedSlot(api.Host(pl).UserId)==plot then
    ch:PivotTo(rules.surfaceCFrame(plot))
    ch:SetAttribute("ReturnCompleted",ch:GetAttribute("FocusUntil"))
   end
  end)
  cancelledFocus[ch]=nil
  if limits[pl]==lockUntil then limits[pl]=nil end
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
  if (host~=pl and not api.save(host,false)) or not api.save(pl,false) or not pcall(function() local options=Instance.new("TeleportOptions") options:SetTeleportData({DTCLang=pl:GetAttribute("DTCTransferLanguage")}) Teleport:TeleportAsync(config.LobbyPlaceId,{pl},options) end) then fail(pl) end
 end
end)
-- MineExposureResetV1
local function clearExposure(pl,s)
 if s.char and s.char:GetAttribute("DiveSuit") then
  s.char:SetAttribute("DiveSuit",false)
  s.char:SetAttribute("DiveShield",false)
  s.char:SetAttribute("DiveCooling",false)
 end
 setBurning(s,false)
 s.heat=0
 if pl:GetAttribute("Heat")~=0 then pl:SetAttribute("Heat",0) end
 if pl:GetAttribute("DTCDepth")~=0 then pl:SetAttribute("DTCDepth",0) end
 if pl:GetAttribute("SfxContact")~=nil then pl:SetAttribute("SfxContact",nil) end
end
local function startProfile(pl)
 local function watch(ch)
  local hum=ch:WaitForChild("Humanoid",10)
  if not hum or ch~=pl.Character then return end
  ch.ChildRemoved:Connect(function(item)
   if item:IsA("Tool") and item:GetAttribute("MasterDig") and ch:GetAttribute("DiveSuit") and not holdingRailgun(pl,ch) then
    removeSuit(ch)
   end
  end)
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
    local prior=states[pl]
    if prior and prior.char~=pl.Character then setBurning(prior,false) end
    local s=get(pl)
    local hum=s.char and s.char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health>0 then
     local zone=saleZones[pl:GetAttribute("Site")]
     if zone then
      local root=s.char:FindFirstChild("HumanoidRootPart")
      local inside=false
      if root and pl:GetAttribute("MineReady") and pl:GetAttribute("HUD16State") and not travelling[pl] then
       local pos=zone.CFrame:PointToObjectSpace(root.Position)
       inside=pos.X^2+pos.Z^2<=(zone.Size.X*.5)^2 and pos.Y>=0 and pos.Y<=6
      end
      -- GroundedSalePadV1
      if not inside then
       s.onSalePad=nil
      elseif s.onSalePad~=zone and hum.FloorMaterial~=Enum.Material.Air and not hum.Sit then
       s.onSalePad=zone
       local amount,samples=api.SellAll(pl)
       if amount~=0 then remote:FireClient(pl,"terrainPaid",amount,zone.Position)
        game.ReplicatedStorage.CoreBurst:FireAllClients(pl,zone.Parent.Parent.Name,samples,root.Position) end
      end
     end
     local d=measure(pl)
     api.CheckCore(pl,s.char,hum)
     api.TickLamp(pl,d,step)
     local contact=moltenContact(s.char,d)
     if pl:GetAttribute("SfxContact")~=contact then pl:SetAttribute("SfxContact",contact) end
     local damage=suitHeat(pl,s,d,step,contact)
     pl:SetAttribute("Heat",math.max(math.sign(s.heat),math.floor(s.heat)))
     pl:SetAttribute("DTCDepth",d)
     if damage>0 then
      local struck=s.char
      hum:TakeDamage(damage)
      -- Resolve a lethal heat or molten hit before deferred death events or respawn.
      if hum.Health<=0 and struck==pl.Character then
       api.TrackPosition(pl,struck)
      end
     elseif d==0 and s.heat==0 and hum.Health<hum.MaxHealth then
      hum.Health=math.min(hum.MaxHealth,hum.Health+REGEN*math.min(step,1))
     end
     if hum.Health<=0 then clearExposure(pl,s)
     else setBurning(s,s.heat>=100 and hum.Health>0) end
    else
     clearExposure(pl,s)
    end
   elseif states[pl] then
    clearExposure(pl,states[pl])
    states[pl]=nil
   end
  end
 end)


-- MineHelmetV1 installed
