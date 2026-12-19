-- Audio-only bindings. Never grant a reward or trigger an action from this module.
local S={}
local V=Vector3.new
local ss=game.SoundService
local rs=game.ReplicatedStorage
local ground={Sand=75,Grass=76,LeafyGrass=76,Ground=77,Mud=77,Rock=79,Slate=79,Asphalt=70,Metal=71,DiamondPlate=72,CorrodedMetal=71,Wood=74,WoodPlanks=74,Marble=68,Concrete=70,Brick=69,Pebble=78,Sandstone=69}
local names={Progress=523,Depth=523,Marker=523,DrawPet=418,FusePet=447,Inventory=437,UpgradeCooler=388,UpgradeBag=388,UpgradeLamp=388,UpgradeFocus=388,UpgradeSpeed=388,PetEffects=438,Restore=339,InviteNearby=145,Rebirth=505,OpenAncientRelics=333}
local toggles={Wallet=true,Slots=true,OwnPet=true,OtherPet=true,Aura=true,Muted=true,LayerShake=true,LayerLight=true}
function S.attach(pl,pg,mine,cue,loop,zone,watch,connect,at,engine)
 local api={}
 local function blocked() return pg:FindFirstChild("DTCStartup") or pg:FindFirstChild("CoreArrival") or pg:FindFirstChild("TrueEnding30") or pg:FindFirstChild("RebirthCinema") end
 local core=mine and workspace:WaitForChild("Core52")
 local function pos()
  local a=pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
  return a and a.Position
 end
 local function plot() return core and core:FindFirstChild(pl:GetAttribute("Site") or "") end
 function api.origin(rig)
  if not rig then return end
  local a=at(rig)
  local char=pos()
  local skin=rig:FindFirstChild("Assembly")
  local head=skin and skin:FindFirstChild("Head")
  local chuck=head and head:FindFirstChild("Chuck")
  local node=chuck and chuck:FindFirstChild("BitConsole")
  local b=node and node:IsA("Attachment") and node.WorldPosition or at(head)
  if node and char and node:GetAttribute("MinY") and node:GetAttribute("MaxY") and chuck:IsA("BasePart") then
   b=chuck.Position+V(0,math.clamp(char.Y-chuck.Position.Y,node:GetAttribute("MinY"),node:GetAttribute("MaxY")),0)
  end
  if b and char and (not a or (char-b).Magnitude<(char-a).Magnitude) then return b end
  return a
 end
 local gear=mine and require(rs:WaitForChild("ToolCatalog"))
 local traits=mine and require(rs:WaitForChild("CoreRebirth"))
 local prefs
 local lastButton=0
 function api.button(b,label)
  local name=b.Name
  if name=="Dialog" or name=="Backdrop" or name=="Up" or name=="FocusCountdown" or label:find("취소   %[" ) then return true end
  local now=os.clock()
  if now-lastButton<.045 then return true end
  lastButton=now
  if toggles[name] then
   task.defer(function()
    local m=pl.PlayerScripts:FindFirstChild("DTCMineSettings")
    if not m then return end
    prefs=prefs or require(m)
    cue(516,.11,nil,nil,prefs.enabled and prefs.enabled(name) and "On" or "Off")
   end)
   return true
  end
  if name:match("^Language_") then cue(522,.13,nil,nil,nil,.35) return true end
  if name=="ConfirmSwitch" or name=="KeepRailgun" then cue(name=="KeepRailgun" and 504 or 502,.11) return true end
  if b:FindFirstAncestor("PlotAccessMenu") then
   if name=="닫기" or name=="×" then cue(504,.12)
   elseif name=="목록 삭제" or name=="내보내기" then cue(520,.11)
   elseif name:match("^서버 인원") or name:match("^화이트리스트") or name:match("^방문자") then cue(512,.105)
   else cue(501,.085) end
   return true
  end
  local id=names[name]
  if name:match("^Tab%d") or name:match("^Branch") then id=767
  elseif name:match("^Grade") or name:match("^Fuse_") then cue(443,.12,nil,nil,"Slot"..math.clamp(tonumber(name:match("^Grade(%d+)")) or 1,1,5)) return true
  elseif name:match("^Rank%d") or name:match("^Style_") then id=512
  elseif name:match("^Equip_") or name:match("^Remove_pet") then return true
  elseif name:match("^Remove_") then cue(335,.15,nil,nil,"Off") return true
  elseif name:find("Auto") then id=337
  elseif name:find("Sort") or name:find("Filter") then id=512
  elseif label:find("초기화하고") then id=495
  elseif label:find("미리보기") then id=381
  elseif label:find("가입") then id=468
  elseif label:find("참가") then id=104
  elseif label:find("새로고침") then id=95
  elseif label:find("복사") then id=100
  elseif label:find("수락") or label:find("거절") then cue(147,.13,nil,nil,label:find("수락") and "On" or "Off") return true
  elseif label:find("전체 공개") or label:find("친구만") then id=99
  elseif name=="Pet" then id=437 end
  if id then cue(id,.135,nil,nil,id==333 and "On" or nil,.16) return true end
  return false
 end
 local lastStep,lastAt,lastTake=nil,0,0
 function api.steps(ch,hum,v,hit)
  local now=os.clock()
  if blocked() or not hit or hum.FloorMaterial==Enum.Material.Air or hum.MoveDirection.Magnitude<.12
    or hum:GetState()==Enum.HumanoidStateType.Swimming or hum.Sit then lastStep=nil return end
  local flat=V(v.X,0,v.Z)
  if not lastStep or (flat-lastStep).Magnitude>15 then lastStep=flat return end
  if (flat-lastStep).Magnitude<math.clamp(hum.WalkSpeed*.31,3.7,7.6) or now-lastAt<.23 then return end
  local depth=pl:GetAttribute("DTCDepth") or 0
  local tile=ground[hit.Material.Name] or 69
  if hit.Instance.Name:match("^Belt") then tile=73
  elseif mine and hit.Instance==workspace.Terrain then
   tile=depth>=16000 and 82 or depth>=7250 and 81 or depth>=2500 and 80 or depth>=300 and 79 or 77
  end
  local take=(lastTake+math.random(1,3)-1)%4+1
  cue(tile,.067,nil,nil,"Take"..take,.18)
  if now-lastAt>1.1 then cue(58,.035,nil,nil,nil,1.1) end
  lastStep,lastAt,lastTake=flat,now,take
 end
 local lastWin,award,charge,lastHp=0,0,false,nil
 local ready=nil
 local function threshold()
  if not traits or not traits.coinGoal or not gear.cash or not gear.cash.less or not pl:GetAttribute("MineReady") or pl:GetAttribute("VisitingUserId") then ready=nil return end
  local n=pl:GetAttribute("RebirthCount")
  if not n then return end
  local ok=n<traits.limit and (pl:GetAttribute("BestDigDepth") or 0)>=traits.goal(n)
    and not gear.cash.less(pl:GetAttribute("RunCoins") or 0,traits.coinGoal(n))
  if ready==false and ok and not blocked() then cue("DTC_AscendReady",.31) end
  ready=ok
 end
 function api.wallet(d,prev)
  if not mine or blocked() then return end
  if (prev.Rebirth or 0)~=(d.Rebirth or 0) then return end
  local old=d.Tools and d.Tools.levels and prev.Tools and prev.Tools.levels
  if old then for id in d.Tools.levels do if not old[id] then cue(385,.16) break end end end
  local newCount=0
  for id,n in d.Ores or {} do if n>0 and (prev.Ores[id] or 0)==0 then newCount+=1 end end
  if newCount>1 then cue(319,.095,nil,nil,nil,.65) end
  local changed=0
  for id in d.Relics or {} do if not prev.Relics[id] then changed+=1 end end
  if changed>0 then
   local total=0
   for _,v in d.Relics do if v then total+=1 end end
   if total>=31 and total-changed<31 then cue(343,.2) end
  end
 end
 if mine then
  for _,attr in {"RunCoins","BestDigDepth","MineReady","VisitingUserId","RebirthCount"} do watch(pl,attr,threshold) end
  threshold()
  watch(pl,"LampOff",function(v) if not blocked() then cue(v and "DTC_LampOff" or "DTC_LampOn",.26) end end)
  watch(pl,"LampPercent",function(v,old)
   if not old or not v or pl:GetAttribute("InfiniteBattery") or blocked() then return end
   if v==0 and old>0 then cue("DTC_LampEmpty",.28)
   elseif v<=12 and old>12 then cue("DTC_LampLow",.27,nil,nil,nil,8)
   elseif v>old and v>=100 then cue("DTC_ChargeDone",.16) charge=false
   elseif v>old and not charge and old<=95 then cue("DTC_ChargeStart",.17) charge=true
   elseif v<old then charge=false end
  end)
  watch(pl,"RigCashAudio",function()
   if not blocked() and pl:GetAttribute("MineReady") then
    local p=plot()
    local rig=p and p:FindFirstChild("VerticalExcavator1")
    cue(rig and (rig:GetAttribute("RigMembers") or 1)>1 and 310 or 309,.115,nil,nil,nil,3.5)
   end
  end)
  watch(pl,"SaveMode",function(v,old) if old and v=="Temporary" then cue("DTC_SaveAlert",.18) end end)
  watch(pl,"PlotRelicMask",function(v,old) if old and v and v>old and pl:GetAttribute("MineReady") then cue(331,.13) end end)
  connect("PetStationAction",function(op,id,grade,reason,kind)
   award+=1
   local serial=award
   if op=="open" then cue(413,.17) if type(id)=="number" and id>0 and id<=3 then cue(413+id,.085) end return end
   if op~="result" then return end
   if not id or reason then cue(kind=="fuse" and 445 or 386,.18) return end
   local function after(delay,id,vol)
    task.delay(delay,function()
     local hud=pg:FindFirstChild("FirstPlay16")
     local modal=hud and hud:GetAttribute("Modal")
     if serial==award and not blocked() and (modal=="펫 뽑기" or modal=="펫 합성") then cue(id,vol) end
    end)
   end
   if kind=="fuse" then cue(448,.27) after(.37,grade==6 and 449 or 427,.16)
   else
    cue(422,.14,nil,nil,nil,.35) after(.12,423,.14) after(.27,426,.18)
    after(.42,427+math.clamp(grade or 1,1,6),.26)
   end
  end)
  connect("CoreRebirthRequest",function(ok) if not ok then cue(521,.16) end end)
  local function bindPlot(p)
   local function near() local c=p:FindFirstChild("PlotCooler") return at(c) end
   watch(p,"CoolingOn",function(v,old)
    local origin=near()
    if old==nil or not origin then return end
    cue(v and "DTC_CoolerStart" or "DTC_CoolerStop",.32,origin,52)
    if v then cue("DTC_CoolerMist",.13,origin,32,nil,2) end
   end)
   watch(p,"CoolerTier",function(v,old)
    if old and v and v>old and near() then cue(301,.19,near(),36) end
   end)
   local function rig(r)
    if r.Name~="VerticalExcavator1" then return end
    watch(r,"Drilling",function(v)
     if not v then return end
     local depth=r:GetAttribute("RigDepth") or 0
     cue(depth>0 and 300 or 286,.14,api.origin(r),52)
     task.delay(.28,function() if r.Parent and r:GetAttribute("Drilling") then cue(287,.065,api.origin(r),52,"Loop",3) end end)
    end)
    watch(r,"RigDepth",function(v,old)
     if old and v and v==old+4 and math.floor(v/80)>math.floor(old/80) then cue(288,.11,api.origin(r),52,nil,3) end
    end)
   end
   for _,r in p:GetChildren() do rig(r) end
   p.ChildAdded:Connect(rig)
  end
  for _,p in core:GetChildren() do if p.Name:match("^Plot[ABCD]$") then bindPlot(p) end end
 else
  connect("JettyCast",function(action)
   if blocked() then return end
   if action=="ready" then cue("DTC_PondRod",.16)
   elseif action=="cast" then cue("DTC_PondCast",.245,nil,nil,nil,.5)
   elseif action=="fish" then cue("DTC_PondCatch",.26,nil,nil,nil,.6)
   elseif action=="miss" then cue(521,.09,nil,nil,nil,.75) end
  end)
  connect("RewardAction",function(msg)
   if msg=="daily" and (pl:GetAttribute("GiftDays") or 1)%7==0 then cue(459,.2)
   elseif msg=="club" then cue(471,.22)
   elseif msg=="error" then cue(469,.17)
   elseif msg=="join" then cue(468,.14) end
  end)
  connect("AurumAction",function(kind,data)
   if kind=="Notice" and tostring(data):find("가득") then cue(97,.18) end
  end)
  local function champion(m)
   if not m:IsA("Model") or not m.Name:match("^Winner_%d+") or not m:FindFirstAncestor("RankChampions") then return end
   local p=at(m)
   if m.Name=="Winner_"..pl.UserId and os.clock()-lastWin>8 then
    lastWin=os.clock() cue(493,.21)
   elseif p then cue(39,.11,p,36,nil,4) end
  end
  workspace.DescendantAdded:Connect(champion)
 end
 local function inspect(o)
  if o.Name=="RailgunWarning" and o:IsA("GuiButton") then cue(520,.22,nil,nil,nil,1) return end
  if o:IsA("ScreenGui") then
   if o.Name=="PlotAccessMenu" or o.Name=="DTCLanguage" then cue(505,.11,nil,nil,nil,.32)
   elseif o.Name=="RebirthCinema" then cue(496,.14)
   elseif o.Name=="PartyTransfer" then cue(pl:GetAttribute("MineArrival")=="Failed" and 521 or 109,.15) end
  elseif o.Name=="RigPanel" or o.Name=="CoolerPanel" then
   cue(505,.12)
   o.Destroying:Once(function() cue(506,.10) end)
  elseif o:IsA("TextLabel") and o:FindFirstAncestor("CoreRebirthUI") and (o.Text:find("되돌릴") or o.Text:find("cannot be undone",1,true) or o.Text:find("无法撤销",1,true)) then cue(520,.16,nil,nil,nil,1.2)
  end
 end
 pg.DescendantAdded:Connect(inspect)
 watch(pl,"SaveAudioAlert",function() cue("DTC_SaveAlert",.23,nil,nil,nil,30) end)
 local travel=false
 local nextAir=0
 local world=not mine and workspace:WaitForChild("Aurum")
 local function nearest(folder,p)
  if not folder then return nil end
  local pt,dist=nil,90
  for _,o in folder:GetChildren() do
   local v=at(o)
   if v and (v-p).Magnitude<dist then pt=v dist=(v-p).Magnitude end
  end
  return pt
 end
 local nextGarden=0
 local function hush()
  for _,key in {"PulseRisk","DeepShaft","LobbyHall","Chasm","PalmBreeze","Garden","Canal","LayerBed"} do loop(key) end
 end
 function api.tick(p,ch,hum,moving)
  if not hum or hum.Health<=0 or moving or blocked() then
   if not travel then hush() for _,key in {"FanA","FanB","FanC","FanD"} do loop(key) end end
   travel=true
   return
  end
  travel=false
  local now=os.clock()
  if mine then
   local d=pl:GetAttribute("DTCDepth") or 0
   local back=ch:GetAttribute("FocusUntil")
   local layer=d>=16000 and 4 or d>=12000 and 3 or d>=2500 and 2 or 1
   local gain=ss:GetAttribute("MineGainMusic") or 1
   zone("LayerBed",not back and d>=20 and gain>0 and 713+layer,.048*gain)
   local falling=ch:FindFirstChild("HumanoidRootPart")
   local rate=falling and -falling.AssemblyLinearVelocity.Y or 0
   zone("DeepShaft",not back and rate>46 and d>125 and "DTC_DeepFall",.17)
   local low=hum.MaxHealth>0 and hum.Health/hum.MaxHealth<.23
   loop("PulseRisk",low and not back and "DTC_Pulse",.13)
   if lastHp and hum.Health>lastHp and hum.Health<hum.MaxHealth and d==0 and lastHp>0 then cue(743,.09,nil,nil,nil,8) end
   lastHp=hum.Health
   for _,letter in {"A","B","C","D"} do
    local site=core:FindFirstChild("Plot"..letter)
    local cooler=site and site:FindFirstChild("PlotCooler")
    local pt=at(cooler)
    zone("Fan"..letter,pt and site:GetAttribute("CoolingOn")==true and "DTC_CoolerFan",.34,pt,55)
   end
  else
   local hall=world:FindFirstChild("Pantheon")
   local localPoint=hall and at(hall)
   zone("LobbyHall",localPoint and "DTC_Hall",.2,localPoint,72)
   local nearEdge=math.max(math.abs(p.X),math.abs(p.Z))>112
   if nearEdge then cue(15,.06,nil,nil,nil,17) end
   if now>=nextGarden then
    nextGarden=now+5
    local palm=nearest(world:FindFirstChild("Palms"),p)
    local leaves=nearest(world:FindFirstChild("Botanical"),p)
    if palm then cue(18,.065,palm,89,nil,9) end
    if leaves then cue(19,.065,leaves,68,nil,11) end
   end
   local rail=world:FindFirstChild("Rails")
   local train=rail and at(rail:FindFirstChild("Train"))
   if train and (p-train).Magnitude<58 then cue(46,.12,train,78,nil,26) end
   local digger=rail and at(rail:FindFirstChild("Digger"))
   if digger and (p-digger).Magnitude<56 then cue(53,.08,digger,65,"Start",4.8) end
   if now>nextAir then
    nextAir=now+math.random(11,23)
    if nearEdge then cue(math.random(16,17),.065,p+V(8,2,7),34) end
   end
  end
 end
 return api
end
return S
