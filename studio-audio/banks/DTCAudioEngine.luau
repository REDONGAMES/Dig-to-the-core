-- Shared client audio routing. Clip boundaries are absolute 48 kHz sample offsets.
local E={}
local ss=game:GetService("SoundService")
local studio=game:GetService("RunService"):IsStudio()
local ids=require(script.Parent:WaitForChild("DTCAudioBanks"))
local samples=ids.regions
function E.hasBanks() return #ids.banks==4 end
local pfx="rbxasset://sounds/"
local function bundled(name,looped)
 local id=tonumber(name:match("^DTC_A(%d+)_"))
 if looped then
  if id==65 or name=="DTC_DeepFall" then return pfx.."action_falling.ogg",nil,.81 end
  return nil
 end
 if id then
  if id>=68 and id<=82 then return pfx.."action_jump_land.mp3",nil,1.6 end
  if id==61 or id==62 or id==63 or id==58 then return pfx.."action_jump_land.mp3",nil,1.15 end
  if id==354 or id==357 or id==496 or id==285 or id==299 then return pfx.."bass.mp3",nil,.92 end
  if id<=56 or id==112 or id==287 or id==421 then return nil end
  if id==500 or (id>=540 and id<=671) then return nil end
  if id==521 or id==386 or id==358 or id==368 then return pfx.."electronicpingshort.wav",nil,.62 end
  if id>=374 and id<=379 or id>=427 and id<=434 or id==309 or id==310 or id==322 or id==389 then return pfx.."electronicpingshort.wav",nil,1.3 end
  if id>=180 and id<=309 then return nil end
  return pfx.."button.wav",nil,1.17
 end
 if name:find("Lamp") or name:find("Charge") or name=="DTC_SaveAlert" or name=="DTC_AscendReady" then
  return pfx.."electronicpingshort.wav",nil,(name:find("Off") or name:find("Empty") or name:find("Alert")) and .78 or 1.35
 end
 if name:find("_Break_") or name:find("_Hit_") or name:find("_Light_") or name:find("_Heavy_") or name:find("_Through_") or name:find("_Rig_") then
  return pfx.."action_jump_land.mp3",nil,name:find("_Break_") and .77 or 1.27
 end
 return nil
end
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
