-- Client-only mix. Keys are the exact stems from the two OGG packs.
local run=game:GetService("RunService")
local studio=run:IsStudio()
-- Silence only the default walk/run track, including respawns.
local players=game:GetService("Players")
local function silenceSteps(character)
 local function check(obj)
  if obj.Name~="Running" or not (obj:IsA("Sound") or obj:IsA("AudioPlayer")) then return end
  if obj.Parent.Name~="HumanoidRootPart" then return end
  obj.Volume=0
  obj:GetPropertyChangedSignal("Volume"):Connect(function()
   if obj.Volume~=0 then obj.Volume=0 end
  end)
 end
 character.DescendantAdded:Connect(check)
 for _,obj in character:GetDescendants() do check(obj) end
end
local function bindSteps(p)
 p.CharacterAdded:Connect(silenceSteps)
 if p.Character then silenceSteps(p.Character) end
end
players.PlayerAdded:Connect(bindSteps)
for _,p in players:GetPlayers() do bindSteps(p) end
local musicService=game:GetService("SoundService")
local function balanceMusic(sound)
 if not sound:IsA("Sound") or sound:FindFirstChild("DTCMusicClarity") then return end
 if sound.Name~="DTCFlow" and sound.Name~="Sunrail" and sound.Name~="Plaza_Express" then return end
 local eq=Instance.new("EqualizerSoundEffect")
 eq.Name="DTCMusicClarity"
 eq.LowGain=-2
 eq.MidGain=-.5
 eq.HighGain=1.5
 eq.Parent=sound
end
musicService.ChildAdded:Connect(function(s) task.defer(balanceMusic,s) end)
for _,s in musicService:GetChildren() do balanceMusic(s) end

local soilSound
local function isLocalSoil(ch,kind)
 return kind=="Soil" and ch~=nil and ch==players.LocalPlayer.Character
end
local sakId=script:GetAttribute("SakAudioId")
if game.PlaceId==101836088541822 and (studio or (tonumber(sakId) or 0)>0) then
 local sound=Instance.new("Sound")
 sound.Name="DTC_Sak"
 sound.SoundId=if (tonumber(sakId) or 0)>0 then "rbxassetid://"..sakId else "rbxasset://sounds/DTCEffects/DTC_EarthDig.ogg"
 sound.Parent=musicService
 soilSound=sound
end
local drillId=tonumber(script:GetAttribute("DrillSoilAudioId")) or 0
local drillPool={}
local cursor,lastBrush=0,-1
if game.PlaceId==101836088541822 and (studio or drillId>0) then
 for i=1,5 do
  local s=Instance.new("Sound")
  s.Name="DTC_DrillSoil"..i
  s.SoundId=if drillId>0 then "rbxassetid://"..drillId else "rbxasset://sounds/DTCEffects/DTC_EarthDrill.ogg"
  s.Parent=musicService
  drillPool[i]=s
 end
end
local function soilAudioReady()
 return drillPool[1] ~= nil and drillPool[1].IsLoaded
end
local stones={}
local nextStone,lastStone=1,-1
if game.PlaceId==101836088541822 then
 for i=1,6 do
  local assetId=tonumber(script:GetAttribute("StoneAudioId"..i)) or 0
  if studio or assetId>0 then
   local s=Instance.new("Sound")
   s.Name=string.format("DTC_Stone_ASMR_%02d",i)
   s.SoundId=if assetId>0 then "rbxassetid://"..assetId else "rbxasset://sounds/DTCEffects/"..s.Name..".ogg"
   s.Parent=musicService
   table.insert(stones,s)
  end
 end
end
local function readyStone()
 for offset=0,#stones-1 do
  local index=(nextStone+offset-1)%#stones+1
  if stones[index].IsLoaded then return stones[index],index end
 end
end
local function stoneImpact(ch,kind)
 if kind~="Stone" or not ch or ch~=players.LocalPlayer.Character then return end
 local s,index=readyStone()
 if not s then return end
 nextStone=index%#stones+1
 local now=os.clock()
 s.Volume=(musicService:GetAttribute("MineGainEffects") or 1)*(now-lastStone<.14 and .40 or .68)
 lastStone=now
 s.PlaybackSpeed=.96+math.random()*.07
 s:Stop()
 s:Play()
end
local upper={}
local upperIndex,lastUpper=0,-1
if game.PlaceId==101836088541822 then
 for i=1,6 do
  local asset=tonumber(script:GetAttribute("UpperAudioId"..i)) or 0
  if studio or asset>0 then
   local sound=Instance.new("Sound")
   sound.Name=string.format("DTC_Upper_Peridotite_%02d",i)
   -- Studio uses the six upper mantle clips shipped in impact-01.
   local clip=if i==6 then "DTC_Upper_Light_01" else string.format("DTC_Upper_Hit_%02d",i)
   sound.SoundId=if asset>0 then "rbxassetid://"..asset else "rbxasset://sounds/DTCEffects/"..clip..".ogg"
   sound.Parent=musicService
   table.insert(upper,sound)
  end
 end
end
local function upperHit(ch,kind)
 if kind~="Upper" or not ch or ch~=players.LocalPlayer.Character then return false end
 for i=1,#upper do
  upperIndex=upperIndex%#upper+1
  local s=upper[upperIndex]
  if s.IsLoaded then
   local now=os.clock()
   s.Volume=(musicService:GetAttribute("MineGainEffects") or 1)*(now-lastUpper<.16 and .38 or .67)
   lastUpper=now
   s.PlaybackSpeed=.97+math.random()*.06
   s:Stop()
   s:Play()
   return true
  end
 end
 return false
end
local function mantleBank(stem,attribute)
 local bank={clips={},last=0,time=-1,slot=0}
 if game.PlaceId==101836088541822 then
  for i=1,8 do
   local asset=tonumber(script:GetAttribute(attribute..math.min(i,6))) or 0
   if studio or asset>0 then
    local s=Instance.new("Sound")
    s.Name="DTC_"..stem.."_"..(if i>5 then "Break_01" else string.format("Hit_%02d",i))
    s.SoundId=if asset>0 then "rbxassetid://"..asset else "rbxasset://sounds/DTCEffects/"..s.Name..".ogg"
    s.Parent=musicService
    bank.clips[i]=s
   end
  end
 end
 return bank
end
local lowerBank=mantleBank("LowerMantle","LowerMantleAudioId")
local deepBank=mantleBank("MantleMineV4","DeepMantleAudioId")
local boundaryBank=mantleBank("CoreBoundary","CoreBoundaryAudioId")
local mantleCatalog=require(game.ReplicatedStorage:WaitForChild("OreCatalog"))
local function mantleAt(kind,depth)
 if kind~="Lower" or type(depth)~="number" then return nil end
 local key=mantleCatalog.harvestKey("Terrain_Lower",depth)
 if key=="Grade9700" or key=="Grade10800" then return deepBank end
 if key=="Grade11700" then return boundaryBank end
 if key=="Grade12000Lower" then return lowerBank end
 return nil
end
local function mantleImpact(bank,broken)
 local i
 if broken then
  bank.slot=bank.slot%3+1
  i=5+bank.slot
 else
  i=math.random(1,if bank.last==0 then 5 else 4)
  if bank.last>0 and i>=bank.last then i+=1 end
  bank.last=i
 end
 local s=bank.clips[i]
 if not s or not s.IsLoaded then return false end
 local now=os.clock()
 s.Volume=(musicService:GetAttribute("MineGainEffects") or 1)*(if now-bank.time<.17 then .39 else .7)
 bank.time=now
 s:Stop()
 s:Play()
 return true
end
local function impact(ch,id,_,_,_,_,_,_,broken,kind,_,depth)
 local bank=mantleAt(kind,depth)
 if bank and ch and ch==players.LocalPlayer.Character then mantleImpact(bank,broken) return end
 if kind=="Upper" then upperHit(ch,kind) return end
 if kind=="Stone" then stoneImpact(ch,kind) return end
 if not isLocalSoil(ch,kind) then return end
 local gain=musicService:GetAttribute("MineGainEffects") or 1
 local tool=require(game.ReplicatedStorage.ToolCatalog).tools[id]
 if soilAudioReady() and tool and tool.row==3 then
  cursor=cursor%#drillPool+1
  local sound=drillPool[cursor]
  local now=os.clock()
  local brush=now-lastBrush>=.205
  if brush then lastBrush=now end
  sound.PlaybackSpeed=.89+math.random()*.18
  sound.Volume=gain*(brush and .72 or .135)
  sound:Stop()
  sound:Play()
 elseif soilSound and soilSound.IsLoaded then
  soilSound.Volume=.8*gain
  soilSound:Stop()
  soilSound:Play()
 end
end
if soilSound or drillPool[1] or #stones>0 or #upper>0 or next(lowerBank.clips) or next(deepBank.clips) or next(boundaryBank.clips) then
 game.ReplicatedStorage:WaitForChild("Dig19200").OnClientEvent:Connect(impact)
 script.Destroying:Once(function()
  for _,bank in {lowerBank,deepBank,boundaryBank} do
   for _,s in bank.clips do s:Destroy() end
  end
  for _,s in upper do s:Destroy() end
  for _,s in stones do s:Destroy() end
  if soilSound then soilSound:Destroy() end
  for _,s in drillPool do s:Destroy() end
 end)
end

local remoteIds={} -- approved audio IDs by filename stem for published places
local engine=require(script.Parent:WaitForChild("DTCAudioEngine"))
local mine=game.PlaceId==101836088541822
local player=game.Players.LocalPlayer
local gui=player:WaitForChild("PlayerGui")
local rs=game.ReplicatedStorage
local ss=game.SoundService
local tween=game:GetService("TweenService")
local V=Vector3.new
local output=Instance.new("AudioDeviceOutput")
output.Name="DTCEffects"
output.Parent=ss
local function wire(a,b)
 local w=Instance.new("Wire")
 w.SourceInstance=a w.TargetInstance=b w.Parent=a
end
local listener=Instance.new("AudioListener")
listener.AudioInteractionGroup="DTCWorld"
-- Shared by spatial and direct sounds after distance attenuation.
local function band(name,lo,hi,bass,mid,treble)
 local eq=Instance.new("AudioEqualizer")
 eq.Name=name
 eq.MidRange=NumberRange.new(lo,hi)
 eq.LowGain=bass
 eq.MidGain=mid
 eq.HighGain=treble
 eq.Parent=output
 return eq
end
local clarity=band("DTCClarity",160,480,-2,-3.5,0)
local presence=band("DTCPresence",1800,5400,0,1.8,.4)
wire(listener,clarity)
wire(clarity,presence)
wire(presence,output)
local loops,last,previous={},{},{}
local root
local ambience=.5
local moving=false
local studioPack=false
if studio then
 -- A missing local sound pack must not delay initial menu or language events.
 task.spawn(function()
  local probe=Instance.new("AudioPlayer")
  probe.Asset="rbxasset://sounds/DTCEffects/DTC_A501_Cue.ogg"
  probe.Parent=output
  local untilTime=os.clock()+5
  repeat task.wait(.04) until probe.IsReady or not probe.Parent or os.clock()>untilTime
  studioPack=probe.IsReady
  probe:Destroy()
 end)
end
local function asset(name)
 if remoteIds[name] then return "rbxassetid://"..remoteIds[name] end
 if studioPack then return "rbxasset://sounds/DTCEffects/"..name..".ogg" end
end
local function stem(id,variant)
 if type(id)=="string" then return id end
 if id==147 and not variant then variant="On" end
 return string.format("DTC_A%03d_%s",id,variant or "Cue")
end
local function vary(key,count)
 local n=math.random(1,count)
 if previous[key]==n then n=n%count+1 end
 previous[key]=n
 return n
end
local function take(material,action,n)
 local prefix="DTC_"..material.."_"..action.."_"
 return prefix..string.format("%02d",vary(prefix,n))
end
-- Only Roblox bundled clips need compensation. Bank and Studio recordings stay at unity.
local function bundledGain(name,looped)
 if looped then
  local id=tonumber(name:match("^DTC_A(%d+)_Loop$"))
  if id and id>=746 and id<=753 then return 5.12 end -- rig tiers 1 to 8
  if id and id>=241 and id<=248 then return 2.08 end -- hand drill
  if id and id>=233 and id<=237 then return 1.28 end -- contact under load
  return .32
 end
 local material,action=name:match("^DTC_(%a+)_(%a+)_%d+$")
 if action=="Rig" then return 2.34 end
 if action=="Hit" or action=="Heavy" or action=="Light" or action=="Break" or action=="Through" then
  if material=="Stone" or material=="Upper" or material=="Lower" or material=="Iron" then return 3.12 end
  if material=="Soil" or material=="Sand" or material=="Lava" or material=="Liquid" then return 2.6 end
 end
 if action=="Scrape" or action=="Debris" then return 1.04 end
 return .52
end
local function oneShotVolume(vol,gain)
 return math.min(vol*gain,gain>1 and 2 or .76)
end
local function fade(a,v,duration)
 v*=a:GetAttribute("DTCBundledGain") or 1
 tween:Create(a,TweenInfo.new(duration,Enum.EasingStyle.Sine),{Volume=v}):Play()
end
local function create(name,vol,pos,range,looped,isZone)
 local path,region,pitch=engine.resolve(name,looped,asset(name))
 if path=="rbxasset://sounds/button.wav" then
  local n=tonumber(name:match("^DTC_A(%d+)_"))
  if n and (n==327 or n==329 or n==330 or (n>=344 and n<=353)) then
   path="rbxasset://sounds/electronicpingshort.wav"
   pitch=if n==327 then .83 elseif n==329 then .65 elseif n==330 then 1.2 else 1.4+(n-344)*.045
  end
 end
 if not path then return end
 local a=Instance.new("AudioPlayer")
 local gain=pitch and bundledGain(name,looped) or 1
 a.Name=name a.Asset=path a.Volume=looped and 0 or oneShotVolume(vol,gain) a.Looping=looped
 if pitch then
  a.PlaybackSpeed=pitch
  if looped then a:SetAttribute("DTCBundledGain",gain) end
 end
 a.Parent=output
 local key=if isZone then "MineGainAmbient" else "MineGainEffects"
 local fader=Instance.new("AudioFader")
 fader.Name=key
 fader.Parent=a
 local function apply() fader.Volume=ss:GetAttribute(key) or 1 end
 apply()
 local changed=ss:GetAttributeChangedSignal(key):Connect(apply)
 a.Destroying:Once(function() changed:Disconnect() end)
 wire(a,fader)
 local anchor
 if pos then
  anchor=Instance.new("Attachment")
  anchor.Name="DTCSource" anchor.Parent=workspace.Terrain anchor.WorldPosition=pos
  local emitter=Instance.new("AudioEmitter")
  emitter.AudioInteractionGroup="DTCWorld"
  emitter:SetDistanceAttenuation({[0]=1,[range*.15]=.94,[range*.48]=.41,[range*.8]=.07,[range]=0})
  emitter.Parent=anchor
  wire(fader,emitter)
  a.Destroying:Connect(function() anchor:Destroy() end)
 else wire(fader,clarity) end
 if not looped then
  a.Ended:Once(function() a:Destroy() end)
  game.Debris:AddItem(a,16)
 end
 engine.start(a,region)
 -- Studio can have a partial OGG install. Reuse the same fader and emitter on a miss.
 if studioPack and not pitch and not region and not a.IsReady then
  task.delay(looped and .8 or .24,function()
   if not a.Parent or a.IsReady then return end
   local replacement,_,speed=engine.bundled(name,looped)
   if not replacement then return end
   a:Stop()
   a.Asset=replacement a.PlaybackSpeed=speed
   local fallbackGain=bundledGain(name,looped)
   if looped then
    a:SetAttribute("DTCBundledGain",fallbackGain)
    a.Volume*=fallbackGain
   else
    a.Volume=oneShotVolume(vol,fallbackGain)
   end
   a:Play()
  end)
 end
 return a,anchor
end
local effectsBoost=1.14
local function cue(id,vol,pos,range,variant,gap)
 if not id or gui:FindFirstChild("DTCStartup") then return end
 range=range or 52
 if pos and (not root or (pos-root.Position).Magnitude>range) then return end
 local name=stem(id,variant)
 local now=os.clock()
 if now-(last[name] or -10)<(gap or .085) then return end
 last[name]=now
 create(name,(vol or .23)*((type(id)=="number" and id<=55) and 1 or 1.3*effectsBoost),pos,range,false)
end
local function loop(key,id,vol,pos,range,isZone)
 if gui:FindFirstChild("DTCStartup") then id=nil end
 range=range or 52
 if id and pos and (not root or (pos-root.Position).Magnitude>range+3) then id=nil end
 if vol and not isZone then vol*=1.12*effectsBoost end
 local old=loops[key]
 if old and old.id~=id then
  fade(old.a,0,.24)
  game.Debris:AddItem(old.a,.28)
  loops[key]=nil old=nil
 end
 if not id then return end
 if not old then
  local a,anchor=create(stem(id,"Loop"),vol,pos,range,true,isZone)
  if not a then return end
  old={a=a,id=id,anchor=anchor}
  loops[key]=old
 end
 if old.anchor and pos then old.anchor.WorldPosition=pos end
 if old.vol~=vol then fade(old.a,vol,.22) old.vol=vol end
end
local function zone(key,id,vol,pos,range)
 loop(key,not moving and not gui:FindFirstChild("DTCStartup") and ambience>0 and id or nil,vol*ambience*.8,pos,range,true)
end
local function watch(obj,key,fn)
 local prior=obj:GetAttribute(key)
 obj:GetAttributeChangedSignal(key):Connect(function()
  local value=obj:GetAttribute(key)
  if prior~=value then local old=prior prior=value fn(value,old) end
 end)
end
local function connect(name,callback)
 task.spawn(function()
  local r=rs:WaitForChild(name,45)
  if r then r.OnClientEvent:Connect(callback) end
 end)
end
local function at(o)
 if o and o:IsA("PVInstance") then return o:GetPivot().Position end
end
local extra=require(script.Parent:WaitForChild("DTCScoreEvents")).attach(player,gui,mine,cue,loop,zone,watch,connect,at,engine)
local function buttons(b)
 if not b:IsA("GuiButton") then return end
 b.MouseEnter:Connect(function() if b.Name=="Dialog" or b.Name=="Backdrop" then return end cue(b:FindFirstAncestor("SiteSelect") and 134 or 500,.055,nil,nil,nil,.12) end)
 b.Activated:Connect(function()
  local label=b:GetAttribute("DTCSourceCaption") or (b:IsA("TextButton") and b.Text or "")
  if extra.button(b,label) then return end
  local id=({Close=504,UpgradeRig=388,Back=504,Next=382,Prev=382})[b.Name]
  if b.Name=="일괄 판매" then id=374
  elseif b.Name=="이동하기" then id=131
  elseif b.Name=="UpgradeTool" then id=388
  elseif b.Name:match("^Select") then id=383
  elseif b.Name=="닫기" or b.Name=="취소" or label=="×" or label=="목록" then id=504
  elseif label=="＋  파티 만들기" then id=505
  elseif label:find("Robux") then id=481
  elseif label:find("채굴장") or label:find("친구만") or label:find("누구나") then id=508
  elseif b.Name:find("Slot") then id=511
  elseif b.Name:find("Add_") then cue(335,.15,nil,nil,"On") return end
  cue(id or 501,.14)
 end)
end
gui.DescendantAdded:Connect(buttons)
for _,b in gui:GetDescendants() do buttons(b) end
local function charReady(ch)
 local hum=ch:WaitForChild("Humanoid",12)
 local part=ch:WaitForChild("HumanoidRootPart",12)
 if not hum or not part or player.Character~=ch then return end
 root=part listener.Parent=part
 if mine then
  watch(ch,"DiveSuit",function(on,old)
   if player.Character~=ch or hum.Health<=0 or (not on and not old) then return end
   cue(387,.18,nil,nil,on and "On" or "Off")
  end)
  watch(ch,"DiveShield",function(on,old)
   if player.Character~=ch or hum.Health<=0 or not ch:GetAttribute("DiveSuit") then return end
   if on then cue(255,.13,nil,nil,nil,1.2)
   elseif old then cue(254,.11,nil,nil,nil,1.2) end
  end)
 end
 local high=nil
 hum.StateChanged:Connect(function(_,state)
  if not root or root~=part then return end
  local name=state.Name
  if name=="Jumping" then cue(61,.16)
  elseif name=="Freefall" then high=part.Position.Y
  elseif name=="Landed" then
   local drop=(high or part.Position.Y)-part.Position.Y
   if drop>2 then cue(drop>15 and 63 or 62,.2) end
   high=nil
  end
 end)
 hum.Seated:Connect(function(on) cue(on and 43 or 44,.18) end)
 watch(ch,"FocusUntil",function(finish,prior)
  if finish then cue(354) loop("focus",355,.14)
  else
   loop("focus")
   task.delay(.075,function()
    if player.Character~=ch or ch:GetAttribute("FocusUntil") then return end
    local success=prior and ch:GetAttribute("ReturnCompleted")==prior
    cue(success and 357 or 358)
    if success then task.delay(.24,function() if root and root.Position.Y>=0 then cue(359) end end) end
   end)
  end
 end)
end
player.CharacterRemoving:Connect(function(ch)
 if root and root.Parent==ch then
  listener.Parent=nil root=nil
  for k in loops do loop(k) end
 end
end)
player.CharacterAdded:Connect(charReady)
if player.Character then task.spawn(charReady,player.Character) end

local function follow(key,parent,name,id,vol,range)
 local obj=parent and parent:FindFirstChild(name)
 local pos=at(obj)
 zone(key,pos and id,vol,pos,range)
end
local tickWorld
local controls=player:WaitForChild("PlayerScripts")
if mine then
 local catalog=require(rs:WaitForChild("OreCatalog"))
 local gear=require(rs:WaitForChild("ToolCatalog"))
 local core=workspace:WaitForChild("Core52")
 local dig=controls:WaitForChild("DigClient")
 local ids={}
 for i,item in catalog.list do ids[item.key]=539+i end
 local relics={"DieselCar","PharaohTomb","DavyJonesShip","PoseidonTrident","TrojanHorse","NoahsArk","Tyrannosaurus","Megalodon","UFO","TimeMachine"}
 local previousState
 local function wallet()
  local raw=player:GetAttribute("HUD16State")
  if not raw then return end
  local d=game.HttpService:JSONDecode(raw)
  local prev=previousState previousState=d
  if not prev or not player:GetAttribute("Site") or prev.PetOwner~=d.PetOwner then return end
  extra.wallet(d,prev)
  local used,before,ore,count,terrain=0,0,nil,0,false
  for k,n in d.Ores do
   used+=n
   local gain=n-(prev.Ores[k] or 0)
   if gain>0 then
    if ids[k] and gain>count then ore,count=ids[k],gain
    elseif not ids[k] then terrain=true end
   end
  end
  for _,n in prev.Ores do before+=n end
  if ore then
   cue(ore,.27)
   if count>=3 then cue(319,.13,nil,nil,nil,.55) end
  elseif terrain then cue(321,.11,nil,nil,nil,.42) end
  local cap=gear.capacity(d.Bag,player)
  if d.Tools and prev.Tools and d.Tools.levels and prev.Tools.levels then
   for tool,level in d.Tools.levels do
    local old=prev.Tools.levels[tool]
    if old and level>old then cue(389,.21) break end
   end
  end
  if d.Bag>prev.Bag then cue(369)
  else
   if used>=cap and before<cap then cue(367,.25,nil,nil,nil,.7)
   elseif used>=cap*.9 and before<cap*.9 then cue(366,.16) end
  end
  -- Multiple payouts can arrive in one snapshot. Exclude only the rig's share.
  local rigGain=math.max(0,(d.RigGemCredits or 0)-(prev.RigGemCredits or 0))
  local gemDelta=d.Gems-prev.Gems-rigGain
  if gemDelta~=0 then cue(gemDelta>0 and 322 or 323,.25) end
  if (d.RigLevel or 1)>(prev.RigLevel or 1) then cue(770) end
  for k,v in d.Relics do
   if v and not prev.Relics[k] and not table.find(relics,k) then
    cue(339,.32)
    break
   end
  end
  for _,id in d.Equipped do
   if not table.find(prev.Equipped,id) then
    local n=tonumber(id:match("^pet(%d+)$"))
    cue(n and n<30 and 671+n or 439,.22) break
   end
  end
  if #d.Equipped<#prev.Equipped then cue(440) end
 end
 player:GetAttributeChangedSignal("HUD16State"):Connect(wallet)
 wallet()
 local lastContact=-1
 local function motor(id,old)
  local spec=id and gear.tools[id]
  local was=old and gear.tools[old]
  if was and was.row==3 then cue(239,.2)
  elseif was and was.row==4 then cue(730,.22) end
  loop("motor") loop("load")
  if not spec then return end
  if spec.row==3 then
   cue(229,.16) cue(230,.14)
   loop("motor",232+spec.model,.16)
  elseif spec.row==4 then
   cue(249,.18) loop("motor",729,.14)
  end
 end
 watch(dig,"SfxMotor",motor)
 motor(dig:GetAttribute("SfxMotor"))
 local remote=rs:WaitForChild("Dig19200")
 local lastHit=setmetatable({},{__mode="k"})
 remote.OnClientEvent:Connect(function(ch,id,interval,pos,normal,tint,progress,wet,broken,kind,marks,depth)
  if not root or (root.Position-pos).Magnitude>60 or not kind then return end
  local now=os.clock()
  if not ch then return end
  if now-(lastHit[ch] or -1)<.075 then return end
  lastHit[ch]=now
  local spec=gear.tools[id]
  if not spec then return end
  local row=spec.row or 2
  local liquid=kind=="Lava" or kind=="Liquid"
  local action,n="Hit",5
  if (row==3 or row==4) and ch==player.Character and dig:GetAttribute("SfxMotor")==id then
   if now-lastContact>.48 then cue(232,.09,nil,nil,nil,.5) end
   lastContact=now
   local loadId=({Soil=233,Stone=234,Upper=235,Lower=235,Lava=236,Liquid=236,Iron=237})[kind]
   loop("load",row==3 and loadId or 252,.075)
  end
  if broken then action,n="Break",4
  elseif (progress or 0)<.28 then action,n="Light",3
  elseif (progress or 0)>.76 then action,n="Heavy",3 end
  if kind=="Soil" then
   if isLocalSoil(ch,kind) then
    if row==1 then cue(take("Tool","Spade",3),.075,pos,32,nil,.23) end
    if row==3 and soilAudioReady() or soilSound and soilSound.IsLoaded then return end
    if engine.hasBanks() then cue(row==3 and "DTC_DrillSoil" or "DTC_Sak",.37,pos,55) return end
   end
   local soilAction=if broken then "Break" elseif action=="Heavy" then "Heavy" elseif action=="Light" then "Light" else "Hit"
   local count=if soilAction=="Break" then 4 elseif soilAction=="Hit" then 5 else 3
   cue(take("Soil",soilAction,count),broken and .38 or .32,pos,60)
   if now-(last.soilRustle or -1)>.25 then
    last.soilRustle=now
    task.delay(.045,function()
     cue(broken and take("Soil","Debris",3) or take("Soil","Scrape",2),.15,pos,38)
    end)
   end
   return
  end
  local bank=mantleAt(kind,depth)
  if bank and ch==player.Character then
   if bank.time>=0 and os.clock()-bank.time<.065 then return end
   if engine.hasBanks() then
    local base=bank==deepBank and "MantleMineV4" or bank==boundaryBank and "CoreBoundary" or "LowerMantle"
    cue(take(base,broken and "Break" or "Hit",broken and 1 or 5),.43,pos,60)
    return
   end
  end
  if kind=="Upper" and ch==player.Character and lastUpper>=0 and os.clock()-lastUpper<.06 then return end
  if kind=="Stone" and ch==player.Character then
   if row==2 then cue(take("Tool","Pick",3),.065,pos,30,nil,.23) end
   if readyStone() then return end
   if engine.hasBanks() then cue(take("Stone","ASMR",6),.44,pos,60) return end
  end
  cue(take(kind,action,n),broken and .35 or .28,pos,60)
  if row==1 then cue(({Spade=190,LargeSpade=192,PowerSpade=191})[id],.11,pos)
  elseif row==2 then cue(spec.model and 219+spec.model or 276,.12,pos)
  elseif row==4 then cue(239+spec.model,.105,pos,42,nil,.23) end
  if row==3 or row==4 then
   cue(take("Tool",row==3 and "Drill" or "Suction",3),.07,pos,36,nil,.19)
  end
  if not liquid and broken then
   task.delay(.09,function() cue(take(kind,"Debris",3),.085,pos,34) end)
  elseif not liquid and progress and progress>0 and row<=2 then
   cue(take("Detail",progress<.33 and "First" or progress<.7 and "Branch" or "Stress",5),.075,pos,30)
  elseif kind=="Lava" and broken then cue(734,.1,pos,35,nil,.4) end
 end)
 remote:WaitForChild("RigImpact").OnClientEvent:Connect(function(pos,kind,tier)
  if kind then cue(take(kind,"Rig",2),.32,pos,80) end
 end)
 local relicState={}
 player:GetAttributeChangedSignal("Site"):Connect(function() table.clear(relicState) end)
 local function relicEvent(msg,id,value,threshold)
  local index=table.find(relics,id)
  if not index then return end
  local now=os.clock()
  local state=relicState[id] or {}
  relicState[id]=state
  if msg=="rigRelicFound" then
   if not state.found then
    state.found=now
    cue(329,.24)
   end
  elseif msg=="relicExposure" and type(value)=="number" and type(threshold)=="number" then
   if value>=threshold then
    if not state.ready then
     state.ready=true
     cue(330,.24)
    end
   elseif value>0 and not state.exposed and not state.ready then
    state.exposed=true
    if not state.found or now-state.found>3 then cue(327,.16) end
   end
  elseif msg=="relicRecovered" then
   relicState[id]=nil
   cue(343+index,.31)
  end
 end
 connect("HUD16Action",function(msg,value,position,oreKey)
  if msg=="rigRelicFound" or msg=="relicExposure" or msg=="relicRecovered" then
   relicEvent(msg,value,position,oreKey)
  elseif msg=="rigReceipt" then return -- Passive rig earnings are visual only.
  elseif msg=="oresMined" and type(value)=="table" then
   local coins=(tonumber(value.total) or 0)>0
   if coins and os.clock()-(last.oreSale or -1)>.33 then
    last.oreSale=os.clock()
    local first=value.items and value.items[1]
    cue(first and ids[first.key] or 375,.13,nil,nil,nil,.33)
   end
  elseif msg=="terrainPaid" then
   if tonumber(value) and tonumber(value)>0 then cue(375,.28) end
  elseif msg=="openUpgradeTree" then cue(380,.17)
  elseif msg=="workshopResult" then
   local s=tostring(value)
   cue(s:find("더 필요") and 386 or s:find("범위 %+") and 390 or s:find("반경 %+") and 390 or s:find("시간 −") and 391 or s:find("필요") and 386 or s:find("주인") and 771 or s:find("최대") and 393 or s:find("강화") and 389 or s:find("완료") and 384 or 522)
  elseif msg=="exchangePaid" then cue(375,.3)
  elseif msg=="openExchange" then cue(372)
  elseif msg=="openWorkshop" then cue(380)
  elseif type(msg)~="string" then return
  elseif msg:find("가방이 가득") then
   if os.clock()-(last[stem(367)] or -6)>2 then cue(368,.13,nil,nil,nil,5) end
  elseif msg:find("회수 후") then cue(757)
  elseif msg:find("유물을 회수") then cue(330,.12)
  elseif msg:find("실패") or msg:find("없어요") then cue(521) end
 end)
 local visitTones={
  ["새 방문자가 입장했어요."]=146,["방문자를 내보냈어요."]=153,
  ["권한 설정을 저장했어요."]=522,["화이트리스트에 등록했어요."]=145,
  ["화이트리스트에서 삭제했어요."]=504,["공개 범위를 변경했어요."]=508,
  ["저장 실패 · 설정을 다시 확인해 주세요."]=521,["내 부지로 돌아간 뒤 변경해 주세요."]=144,
  ["이미 서버를 떠난 플레이어예요."]=521,["이미 등록된 플레이어예요."]=513,
  ["해당 부지에 방문할 권한이 없어요."]=144,["내 부지에 방문자가 있거나 지금은 이동할 수 없어요."]=521,
 }
 connect("MineVisits",function(op,packet)
  if op=="entry" then cue(packet=="denied" and 144 or 523,.14,nil,nil,nil,2)
  elseif op=="notice" then cue(146,.16,nil,nil,nil,1.5)
  elseif op=="state" and type(packet)=="table" then
   local id=visitTones[packet.message]
   if id then cue(id,id==522 and .095 or .16,nil,nil,nil,.5) end
  end
 end)
 watch(player,"VisitingUserId",function(v) cue(v and 148 or 156) end)
 watch(player,"Site",function(site) if site then cue(136) end end)
 watch(player,"MineReady",function(v) if v then cue(138,.2) end end)
 watch(player,"Heat",function(v,old)
  v=v or 0 old=old or 0
  if v>=100 and old<100 then cue(738)
  elseif old>=100 and v<100 then cue(742)
  elseif v>=85 and old<85 then cue(737) end
 end)
 watch(player,"BestDigDepth",function(v,old)
  if not old or not v or v<=old or not player:GetAttribute("MineReady") then return end
  for i,bound in {2500,7250,12000,16000,20000} do
   if old<bound and v>=bound then return end
  end
  if math.floor(v/1000)>math.floor(old/1000) then cue(177,.18) end
 end)
 local first=controls:FindFirstChild("FirstHUD")
 if first then watch(first,"SfxTab",function() cue(767,.14) end) end
 local hud=gui:WaitForChild("FirstPlay16",15)
 if hud then
  watch(hud,"Modal",function(v,old)
   local key=v or old
   if key=="가방" or key=="주머니" then cue(365,.2,nil,nil,v and "On" or "Off")
   elseif key=="펫" and v then cue(437)
   elseif key=="유물" then cue(333,.2,nil,nil,v and "On" or "Off")
   elseif key~="도구 상점" and key~="감정사" or not v then cue(v and 505 or 506,.14) end
  end)
 end
 local sites={}
 for _,name in {"PlotA","PlotB","PlotC","PlotD"} do
  local p=core:FindFirstChild(name)
  if not p then continue end
  table.insert(sites,p)
  local arm=p:FindFirstChild("Arm")
  if arm then
   watch(p,"Open",function(on)
    local id=on and 142 or 143
    cue(id,.22,arm.Position,42,"Start")
    loop(arm,id,.1,arm.Position,42)
    task.delay(.47,function()
     if p:GetAttribute("Open")==on then loop(arm) cue(id,.18,arm.Position,42,"End") end
    end)
   end)
  end
  local function track(o)
   if o.Name=="VerticalExcavator1" then
    watch(o,"Drilling",function(v) cue(v and 285 or ((o:GetAttribute("RigDepth") or 0)>=(o:GetAttribute("MaxRigDepth") or math.huge) and 298 or 299),.26,extra.origin(o),65) end)
    watch(o,"BlockedRelic",function(v,old) if old and not v then cue(758,.12,extra.origin(o),55) end end)
    watch(o,"RigLevel",function(_,prior) if prior then cue(301,.3,extra.origin(o),50) end end)
   elseif o.Name=="Deposits" then
    o.ChildAdded:Connect(function(e)
     if not root or not e:IsA("Model") then return end
     local kind=e:GetAttribute("Kind")
     cue(kind=="Ore" and 314 or nil,.12,at(e),19,nil,.65)
    end)
   end
  end
  p.ChildAdded:Connect(track)
  for _,o in p:GetChildren() do track(o) end
 end
 local equipped,contact,health
 tickWorld=function(pos,ch,hum)
  local depth=player:GetAttribute("DTCDepth") or 0
  local wet=depth>0 and player:GetAttribute("SfxContact") or nil
  local heat=player:GetAttribute("Heat") or 0
  if wet~=contact then
   cue(wet and (wet=="Liquid" and 164 or 735) or (contact=="Liquid" and 167 or 741))
   contact=wet
  end
  local layer=depth<12 and 14 or depth<300 and 158 or depth<2500 and 159 or depth<7250 and 161 or depth<12000 and 162 or depth<16000 and 165 or 168
  zone("strata",layer,.21)
  zone("swim",wet=="Liquid" and hum.MoveDirection.Magnitude>.1 and 166,.22)
  loop("burn",heat>=100 and hum.Health>0 and 739,.18)
  loop("hot",wet and heat<100 and 736,.1)
  if health and hum.Health<health and heat>=100 then cue(740,.16,nil,nil,nil,2) end
  if health and health<hum.MaxHealth and hum.Health>=hum.MaxHealth and depth==0 then cue(744,.14) end
  health=hum.Health
  local tool=ch:FindFirstChildOfClass("Tool")
  local id=tool and tool:GetAttribute("GearId")
  if equipped~=id then cue(id and (equipped and 768 or 180) or 181,.18) equipped=id end
  if os.clock()-lastContact>.32 then loop("load") end
  for _,p in sites do
   local rig=p:FindFirstChild("VerticalExcavator1")
   local on=rig and rig:GetAttribute("Drilling")
   local tier=rig and rig:GetAttribute("RigLevel") or 1
   zone(p,on and 745+tier,.32,extra.origin(rig),78)
  end
  local plaza=core:FindFirstChild("Plaza")
  local shop=plaza and plaza:FindFirstChild("Open Pet Gacha")
  if shop then for _,v in shop:GetChildren() do follow(v,v,"Cabinet collider",412,.21,22) end end
 end
 if not player:GetAttribute("Site") then cue(133,.18) end
else
 local world=workspace:WaitForChild("Aurum")
 local main=controls:WaitForChild("Aurum_client")
 main:SetAttribute("SfxEnabled",true)
 watch(main,"SfxAmbient",function() cue(517,.11) end)
 local rooms,flight=nil,0
 local menuSounds={Daily=454,Club=467,Fountain=480,Party=92,Browse=94,Quick=93,Shop=40,Settings=505,Titles=505,Pets=437,Inventory=511,Wealth=490,Rebirth=490,Clears=490,Playtime=490,Support=490}
 watch(main,"SfxView",function(key) cue(key and (menuSounds[key] or 505) or 506,.17) end)
 watch(main,"SfxClaim",function(v) if v then cue(456,.24) end end)
 watch(main,"SfxClub",function(v) if v then cue(486,.22) end end)
 watch(main,"SfxPrompt",function() cue(474,.2) end)
 watch(player,"AurumTitle",function(v) cue(v=="" and 488 or 487,.15) end)
 connect("AurumAction",function(kind,data)
  if kind=="Rooms" then
   local current
   for _,r in data do if r.mine then current=r break end end
   if current and not rooms then cue(current.leader==player.UserId and 98 or 104)
   elseif not current and rooms then cue(106)
   elseif current and rooms then
    if current.leader~=rooms.leader then cue(107)
    elseif #current.users~=#rooms.users then cue(#current.users>#rooms.users and 104 or 106) end
   end
   rooms=current
  elseif kind=="Launch" then
   moving=true flight+=1
   local seq=flight
   if main:FindFirstChild("DrillDescent") and main.DrillDescent:FindFirstChild("RideAudio") then return end
   cue(112,.16,nil,nil,"Sequence")
   for i,t in {0,.25,.45,.85,1,1.25,1.75,2,2.2,2.55,3,3.3,4,4.65,5} do
    task.delay(t,function() if moving and seq==flight then cue(112+i,.29) end end)
   end
  elseif kind=="Return" then moving=false flight+=1 cue(130)
  elseif kind=="Notice" then cue(tostring(data):find("비밀번호") and 101 or 521,.17) end
 end)
 connect("LobbySupportNotice",function(uid)
  cue(uid==player.UserId and 483 or 484,.29)
  cue(32,.44*ambience,V(-91,6,0),60)
 end)
 local quarryPhase,nightBefore
 local trainNear=false
 local nextBird,timeWater=0,0
 tickWorld=function(pos)
  ambience=main:GetAttribute("SfxAmbient") or .5
  local night=game.Lighting.ClockTime<6 or game.Lighting.ClockTime>=18
  if nightBefore~=nil and night~=nightBefore then cue(night and 26 or 27,.1*ambience) end
  nightBefore=night
  zone("air",night and 25 or 13,.2)
  zone("skyline",22,.12,V(0,16,138),105)
  zone("spray",28,.3,V(-130,5,106),120)
  zone("falls",29,.46,V(-130,5,106),52)
  follow("fountain",world,"RoyalFountain",30,.42,58)
  follow("globe",world:FindFirstChild("Heart"),"World",36,.23,69)
  zone("showroom",41,.19,V(100,8,0),45)
  local rails=world:FindFirstChild("Rails")
  local train=rails and at(rails:FindFirstChild("Train"))
  zone("train",train and 47,.56,train,138)
  zone("rails",train and 48,.32,train,100)
  local near=train and (pos-train).Magnitude<112
  if near and not trainNear then cue(45,.47*ambience,train,155,nil,12) end
  trainNear=near
  follow("quarry",rails,"Digger",52,.36,75)
  local phase=math.sin(workspace.DistributedGameTime*1.05)
  if quarryPhase and math.abs(phase)>.96 and math.abs(quarryPhase)<=.96 then
   cue(phase>0 and 54 or 55,.32*ambience,V(157,30,-136),82)
  end
  quarryPhase=phase
  local now=os.clock()
  if now>timeWater then
   timeWater=now+math.random(3,7)
   cue(31,.2*ambience,V(-91,6,0),36)
  end
  if now>nextBird and not night and not moving then
   nextBird=now+math.random(13,26)
   local flock=world:FindFirstChild("Air")
   local point=flock and at(flock:FindFirstChild("Birds"))
   if point then cue(20,.28*ambience,point,156) end
  end
 end
 cue(5,.19)
end
local params=RaycastParams.new()
params.FilterType=Enum.RaycastFilterType.Exclude
local previousPos,belt,fall
local elapsed,worldTime=0,0
run.Heartbeat:Connect(function(dt)
 elapsed+=dt worldTime+=dt
 if elapsed<.065 then return end
 elapsed=0
 if not root or not root.Parent then previousPos=nil return end
 local ch=root.Parent
 local hum=ch:FindFirstChildOfClass("Humanoid")
 local pos=root.Position
 local delta=previousPos and pos-previousPos or Vector3.zero
 previousPos=pos
 if worldTime>=.14 then
  worldTime=0
  extra.tick(pos,ch,hum,moving)
  tickWorld(pos,ch,hum or {Health=0,MaxHealth=0,MoveDirection=Vector3.zero})
 end
 if not hum or hum.Health<=0 or moving or root.Anchored or hum.Sit then
  loop("fall") loop("belt")
  fall=nil belt=nil return
 end
 if delta.Magnitude>45 and math.abs(delta.Y)<25 then cue(90,.2) end
 local falling=root.AssemblyLinearVelocity.Y < -35
 if falling and not fall then cue(64,.14) end
 fall=falling
 loop("fall",fall and 65,.12)
 params.FilterDescendantsInstances={ch}
 local hit=workspace:Raycast(pos,V(0,-5,0),params)
 extra.steps(ch,hum,pos,hit,dt)
 local onBelt=hit and hit.Instance.Name:match("^Belt")~=nil or false
 if onBelt~=belt then
  if onBelt or belt then cue(onBelt and 85 or 87,.15) end
  belt=onBelt
  loop("belt",belt and 83,.14)
 end
end)
