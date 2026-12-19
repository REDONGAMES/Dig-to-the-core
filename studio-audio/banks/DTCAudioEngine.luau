-- Shared client audio routing. Clip boundaries are absolute 48 kHz sample offsets.
local E={}
local ss=game:GetService("SoundService")
local studio=game:GetService("RunService"):IsStudio()
local ids=require(script.Parent:WaitForChild("DTCAudioBanks"))
local samples=ids.regions
function E.hasBanks() return #ids.banks==4 end
local pfx="rbxasset://sounds/"
-- Built-in Roblox clips are available without a local Studio pack or group uploads.
-- Keep loops quiet and route them through the same spatial emitters and faders.
local ping,click,lever,bass,thud,wind,water="electronicpingshort.wav","clickfast.wav","switch.wav","bass.mp3","action_jump_land.mp3","action_falling.ogg","action_swim.mp3"
local tone={
 [97]=.68,[105]=.65,[109]=1.24,[136]=1.2,[138]=1.46,[144]=.64,[146]=1.4,[148]=1.28,[153]=.76,[156]=1.06,
 [177]=1.54,[249]=.92,[254]=.78,[255]=1.41,[301]=1.41,[309]=1.22,[310]=1.34,[311]=1.62,[317]=1.18,[318]=1.5,[319]=1.38,[322]=1.35,[323]=.92,
 [327]=.83,[329]=.65,[330]=1.2,[331]=1.61,[339]=1.35,[343]=1.17,[358]=.71,[359]=1.65,
 [366]=1.05,[367]=.78,[368]=.66,[369]=1.45,[374]=1.12,[375]=1.33,[384]=1.22,[385]=1.53,[386]=.65,[389]=1.47,[390]=1.54,[391]=1.59,
 [425]=.94,[426]=1.12,[427]=1.27,[445]=.66,[448]=1.32,[449]=1.85,[456]=1.51,[459]=1.8,[469]=.68,[471]=1.68,[482]=.67,[483]=1.52,[486]=1.66,
 [493]=1.5,[499]=1.17,[513]=.72,[520]=.72,[521]=.66,[522]=1.42,[737]=.87,[738]=.58,[742]=1.15,[744]=1.65,[755]=.7,[757]=.66,[758]=1.42,[765]=1.53,[770]=1.76,[771]=.67
}
local function bundled(name,looped)
 local id=tonumber(name:match("^DTC_A(%d+)_"))
 local function clip(file,speed) return pfx..file,nil,speed end
 if looped then
  if name=="DTC_DeepFall" or id==65 then return clip(wind,.81) end
  if name=="DTC_CoolerFan" then return clip(wind,1.45) end
  if name=="DTC_Pulse" then return clip(bass,.86) end
  if id==166 or id==28 or id==29 or id==30 or id==165 then return clip(water,id==166 and 1.1 or .68) end
  if id and id>=746 and id<=753 then return clip("action_footsteps_plastic.mp3",1.35+(id-746)*.11) end
  if id and id>=241 and id<=248 then return clip("action_footsteps_plastic.mp3",1.98+(id-241)*.095) end
  if id==729 or id==252 then return clip(wind,id==729 and 1.67 or 2.04) end
  if id and id>=233 and id<=237 then return clip("action_footsteps_plastic.mp3",1.18+(id-233)*.18) end
  if id==736 or id==739 or id==733 then return clip(wind,id==739 and 1.84 or 1.22) end
  if id and id>=158 and id<=168 then return clip(wind,1.12-(id-158)*.06) end
  if id==13 or id==14 or id==25 or id==47 or id==355 or id==142 or id==143 then return clip(wind,id==47 and 1.65 or .85) end
  -- Do not stack fake music or duplicate ambience on top of the main bed.
  return nil
 end
 if id then
  if tone[id] then return clip(ping,tone[id]) end
  if id>=428 and id<=434 then return clip(ping,1.04*2^((id-428)*2/12)) end
  if id>=344 and id<=353 then return clip(ping,1.4+(id-344)*.045) end
  if id>=540 and id<=671 then return clip(ping,1.32+((id-540)%7)*.095) end
  if id>=68 and id<=82 then return clip(thud,1.36+(id%4)*.12) end
  if id==61 or id==62 or id==63 or id==58 then return clip(thud,id==63 and .76 or 1.15) end
  if id==354 or id==357 or id==496 or id==285 or id==299 or id==740 or id==300 then return clip(bass,.92) end
  if id==164 or id==167 or id==735 or id==741 or id==734 then return clip("action_get_up.mp3",.76) end
  if id==180 or id==181 or id==768 or id==239 or id==730 or id==229 or id==504 or id==506 or id==516 or id==365 or id==387 then
   return clip(lever,(name:find("_Off") or id==504 or id==506 or id==181 or id==239) and .84 or 1.23)
  end
  if id==501 or id==508 or id==511 or id==767 or id==321 or id==422 or id==423 or id==424 or id==512 or id==500 then return clip(click,id==500 and 1.82 or id==424 and 1.55 or 1.22) end
  if id==286 or id==288 or id==232 or id==230 then return clip(thud,.73) end
  if id<=56 or id==112 or id==287 or id==421 or id>=182 and id<=308 then return nil end
  return clip("button.wav",1.17)
 end
 if name=="DTC_PondCast" then return clip("action_jump.mp3",.82) end
 if name=="DTC_PondRod" or name=="DTC_CoolerStart" or name=="DTC_CoolerStop" then return clip(lever,name=="DTC_CoolerStop" and .76 or 1.15) end
 if name=="DTC_PondCatch" or name:find("Lamp") or name:find("Charge") or name=="DTC_SaveAlert" or name=="DTC_AscendReady" then
  return clip(ping,(name:find("Off") or name:find("Empty") or name:find("Alert")) and .78 or 1.35)
 end
 if name:find("^DTC_Tool_") then return clip(lever,1.32) end
 local variant=(tonumber(name:match("_(%d+)$")) or 1)*.045
 if name:find("_Debris_") or name:find("_Scrape_") then return clip(thud,1.52+variant) end
 if name:find("_Break_") or name:find("_Hit_") or name:find("_Light_") or name:find("_Heavy_") or name:find("_Through_") or name:find("_Rig_") then
  local material=name:match("^DTC_(%w+)_")
  local pitch=({Soil=.86,Stone=1.28,Upper=1.13,Lower=.97,Iron=1.6,Liquid=.92,Lava=.72})[material] or 1
  if material=="Liquid" or material=="Lava" then return clip("action_get_up.mp3",pitch+variant) end
  return clip(thud,pitch*(name:find("_Break_") and .76 or name:find("_Light_") and 1.2 or 1)+variant)
 end
 return nil
end
E.bundled=bundled
function E.resolve(name,looped,path)
 local item=samples[name]
 if not item then return nil end
 if path then return path end
 local bank=ids.banks[item[1]]
 if bank then return "rbxassetid://"..bank,NumberRange.new(item[2]/48000,item[3]/48000) end
 return bundled(name,looped)
end
function E.start(a,region)
 if not region then a:Play() return end
 local function play()
  if not a.Parent or region.Max>a.TimeLength+.06 then return end
  a.PlaybackRegion=region
  if a.Looping then a.LoopRegion=region end
  a.TimePosition=region.Min
  a:Play()
 end
 if a.IsReady then play() else
  task.spawn(function()
   local timeout=os.clock()+(a.Looping and 12 or .42)
   repeat task.wait(.035) until not a.Parent or a.IsReady or os.clock()>timeout
   if a.Parent and a.IsReady then play() end
  end)
 end
end
local scores={}
local function preload(key)
 local id=ids.scores[key]
 if not id and not studio then return end
 local s=Instance.new("Sound")
 s.Name="DTC_Theme_"..key
 s.SoundId=id and "rbxassetid://"..id or pfx.."DTCEffects/DTC_"..key..".ogg"
 s.Volume=0 s.Parent=ss
 scores[key]=s
end
if game.PlaceId==101836088541822 then
 for _,key in {"Crust","Mantle","Outer","Inner","Dawn"} do preload(key) end
end
function E.score(gui,key,channel,volume)
 local source=scores[key]
 if not source or not source.IsLoaded or not gui.Parent then return false end
 local s=source:Clone()
 s.Parent=gui
 local attr="MineGain"..channel
 local bg=ss:FindFirstChild("DTCFlow")
 local duck
 if bg and bg:IsA("Sound") then
  duck=Instance.new("EqualizerSoundEffect")
  duck.Name="DTCScoreDuck"
  duck.Parent=bg
 end
 local function update()
  s.Volume=volume*(ss:GetAttribute(attr) or 1)
  if duck then
   local level=s.Volume>0 and (key=="Dawn" and -17 or -7) or 0
   game:GetService("TweenService"):Create(duck,TweenInfo.new(.22),{LowGain=level,MidGain=level,HighGain=level}):Play()
  end
 end
 update()
 local c=ss:GetAttributeChangedSignal(attr):Connect(update)
 local function finish()
  c:Disconnect()
  if duck and duck.Parent then
   game:GetService("TweenService"):Create(duck,TweenInfo.new(.45),{LowGain=0,MidGain=0,HighGain=0}):Play()
   game.Debris:AddItem(duck,.5)
   duck=nil
  end
 end
 s.Destroying:Once(finish)
 s.Ended:Once(finish)
 s:Play()
 return true
end
return E
