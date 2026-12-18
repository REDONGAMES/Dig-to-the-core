-- Four geological arrivals. All artwork and sound are local to the viewer.
local player=game.Players.LocalPlayer
local pg=player:WaitForChild("PlayerGui")
local prefs=require(script.Parent:WaitForChild("DTCMineSettings"))
local scale=require(game.ReplicatedStorage:WaitForChild("MineScale"))
local receipt=game.ReplicatedStorage:WaitForChild("LayerArrival")
local run=game:GetService("RunService")
local ss=game.SoundService
local colors=Color3.fromHex
local xy=UDim2.fromOffset
local uv=UDim2.fromScale
local layers={
 {"지각","CRUST",0,"F4AA53","FFE9A2",.16,0,{0,4,7,12}},
 {"맨틀","MANTLE",2500,"24DA9C","AEFFDF",.42,2,{0,7,12,16}},
 {"외핵","OUTER CORE",12000,"FF6730","FFD376",.72,5,{0,3,7,10}},
 {"내핵","INNER CORE",16000,"C8DFFF","FFF0B9",.28,3,{0,7,14,19}},
}
local function num(v)
 return (tostring(v):reverse():gsub("(%d%d%d)(%d)","%1,%2"):reverse())
end
local function mk(kind,parent,opts)
 local o=Instance.new(kind)
 for k,v in opts do o[k]=v end
 o.Parent=parent
 return o
end
local function box(parent,x,y,w,h,col)
 return mk("Frame",parent,{AnchorPoint=Vector2.new(.5,.5),Position=xy(x,y),Size=xy(w,h),BorderSizePixel=0,BackgroundColor3=colors(col)})
end
local function fade(o,rotation,points)
 local list={}
 for i,value in points do list[i]=NumberSequenceKeypoint.new((i-1)/(#points-1),value) end
 return mk("UIGradient",o,{Rotation=rotation,Transparency=NumberSequence.new(list)})
end
local function title(parent,y,str,size,col)
 local o=mk("TextLabel",parent,{Position=xy(0,y),Size=xy(520,size+10),Text=str,BackgroundTransparency=1,TextColor3=colors(col),TextSize=size,Font=Enum.Font.GothamBold})
 mk("UIStroke",o,{Color=colors("0B1019"),Thickness=1.4,Transparency=.28})
 return o
end
local function icon(parent,index,row)
 local v=mk("ViewportFrame",parent,{Size=xy(78,78),Position=xy(221,12),BackgroundTransparency=1,Ambient=colors("828BA1"),LightColor=colors("FFF6CC"),LightDirection=Vector3.new(-.6,-.9,-.4)})
 local cam=mk("Camera",v,{FieldOfView=30})
 v.CurrentCamera=cam
 local function gem(kind,cf,size,col,mat)
  return mk(kind,v,{Anchored=true,CanCollide=false,Size=size,CFrame=cf,Color=colors(col),Material=mat})
 end
 if index==1 then
  for i=0,2 do gem("Part",CFrame.new(0,.62-i*.64,0),Vector3.new(2.35,.55,2.35),({"EBBA69","AD6237","714134"})[i+1],Enum.Material.Slate) end
 elseif index==3 then
  gem("Part",CFrame.new(),Vector3.one*2.1,row[4],Enum.Material.Neon).Shape=Enum.PartType.Ball
  for i=1,12 do local a=i*math.pi/6
   gem("Part",CFrame.Angles(0,a,0)*CFrame.new(1.43,math.sin(a*2)*.32,0),Vector3.one*(.34+.16*math.cos(a)),row[5],Enum.Material.Metal).Shape=Enum.PartType.Ball
  end
 else
  for i=-1,1 do
   local cf=CFrame.new(i*.84,-math.abs(i)*.44,0)*CFrame.Angles(0,.66,-i*.41)
   local h=i==0 and 2.25 or 1.44
   gem("Part",cf,Vector3.new(.86,h,.86),i==0 and row[4] or row[5],Enum.Material.Metal)
   for _,s in {-1,1} do
    gem("WedgePart",cf*CFrame.new(0,h/2+.34,s*.215)*CFrame.Angles(0,s==1 and math.pi or 0,0),Vector3.new(.86,.68,.43),row[5],Enum.Material.Glass)
   end
  end
 end
 return cam
end
local eq,space
local function mix(i)
 local bg=ss:FindFirstChild("DTCFlow")
 if not bg then return end
 if not eq or eq.Parent~=bg then
  eq=mk("EqualizerSoundEffect",bg,{Name="StrataTone"})
  space=mk("ReverbSoundEffect",bg,{Name="StrataSpace",WetLevel=-80,DecayTime=2.6})
 end
 local ts=game:GetService("TweenService")
 local n=i or 1
 ts:Create(eq,TweenInfo.new(1.6),{LowGain=layers[n][7],HighGain=({0,-3,-8,2})[n],MidGain=({0,0,-2,1})[n]}):Play()
 ts:Create(space,TweenInfo.new(1.6),{WetLevel=({-80,-22,-17,-13})[n]}):Play()
end
local function score(gui,row,index)
 local function note(rate,gain,key,bass)
  if not gui.Parent then return end
  local sound=mk("Sound",gui,{SoundId=bass and "rbxasset://sounds/bass.mp3" or "rbxasset://sounds/electronicpingshort.wav",PlaybackSpeed=rate,Volume=gain*(ss:GetAttribute("MineGain"..key) or 1)})
  mk("ReverbSoundEffect",sound,{DecayTime=2.9,WetLevel=-7})
  sound:Play()
 end
 note(.66,.34,"Effects",true)
 if index==3 then task.delay(.48,note,.53,.26,"Effects",true) end
 for j,n in row[8] do task.delay(.14+j*.34,note,({.5,.43,.32,.69})[index]*2^(n/12),.145,"Music",false) end
end
local active,connection
local function stop()
 if connection then connection:Disconnect() connection=nil end
 if active then active:Destroy() active=nil end
end
local function ease(t)
 t=math.clamp(t,0,1)
 return t*t*(3-2*t)
end
local function play(index,full)
 stop()
 local row=layers[index]
 local gui=mk("ScreenGui",pg,{Name="StrataArrival",IgnoreGuiInset=true,DisplayOrder=7,ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
 active=gui
 local edges={}
 if full then
  for _,s in {-1,1} do
   local e=box(gui,0,0,0,0,row[4])
   e.Size=uv(.22,1) e.Position=uv(.5+.39*s,.5)
   fade(e,s==1 and 180 or 0,{0,.68,.94,1})
   edges[s]=e
  end
 end
 local h=full and 258 or 64
 local card=mk("CanvasGroup",gui,{Name="LayerTitle",BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,0),Size=xy(520,h),GroupTransparency=1})
 local zoom=mk("UIScale",card,{Scale=1})
 local bg=box(card,260,h/2,520,h,"07121C")
 fade(bg,0,{1,.52,.16,.12,.16,.52,1})
 local shade=box(card,260,h/2,520,h,row[4])
 fade(shade,0,{1,.94,.86,.94,1})
 local lines,dust={},{}
 local cam
 if full then
  for _,s in {-1,1} do
   local bar=box(card,260+s*37,54,1,2,"FFFFFF")
   bar.AnchorPoint=Vector2.new(s==1 and 0 or 1,.5)
   mk("UIGradient",bar,{Rotation=s==1 and 0 or 180,Color=ColorSequence.new(colors(row[5]),colors(row[4])),Transparency=NumberSequence.new(0,1)})
   lines[s]=bar
   for j=1,3 do
    local d=box(card,260+s*(49+j*12),54,10-j*2,10-j*2,j==1 and row[5] or row[4])
    d.Rotation=45
   end
  end
  local rng=Random.new(index*113)
  for j=1,32 do
   local w=rng:NextNumber(2,6)
   local particle=box(card,0,0,w,index==2 and w*2.4 or w,j%3==0 and row[5] or row[4])
   if index==3 or index==1 then mk("UICorner",particle,{CornerRadius=UDim.new(1,0)}) end
   if index==3 then
    particle.BackgroundTransparency=1
    mk("UIStroke",particle,{Thickness=1,Color=colors(row[5])})
   end
   table.insert(dust,{particle,260+(j%2==0 and 1 or -1)*rng:NextNumber(105,240),rng:NextNumber(),rng:NextNumber(.16,.46)})
  end
  cam=icon(card,index,row)
  title(card,82,"N E W   L A Y E R     /     0"..index,13,row[5])
  title(card,105,row[1]:sub(1,3).."  "..row[1]:sub(4),36,"FFF9E9")
  title(card,151,row[2],16,row[5])
  title(card,178,num(row[3]).." 스터드",18,"FFFFFF")
  title(card,207,"지구 중심까지  "..num(scale.Studs-row[3]).." 스터드",14,"E2ECF1")
  fade(box(card,260,239,370,2,row[4]),0,{1,0,1})
  score(gui,row,index)
 else
  title(card,14,"◆    "..row[1].."    ◆",20,row[5])
 end
 local start=os.clock()
 local life=full and 5 or 1.65
 connection=run.RenderStepped:Connect(function()
  local t=os.clock()-start
  if t>=life or not gui.Parent then stop() return end
  local size=gui.AbsoluteSize
  local a=ease(t/(full and .52 or .22))*ease((life-t)/(full and .74 or .35))
  local pulse=math.exp(-((t-.87)^2)/.21)
  local shake=full and prefs.enabled("LayerShake") and pulse*row[6]*6 or 0
  zoom.Scale=math.clamp(math.min(size.X/555,size.Y/750),.45,1.21)
  card.Position=UDim2.new(.5,math.sin(t*49)*shake,.048,(1-a)*-14+math.cos(t*58)*shake)
  card.GroupTransparency=1-a
  if cam then
   local theta=t*.94+.62
   cam.CFrame=CFrame.lookAt(Vector3.new(math.sin(theta)*8.4,3.8,math.cos(theta)*8.4),Vector3.zero)
   for s,line in lines do
    line.Size=xy(188*ease((t-.08)/.76),2)
    edges[s].BackgroundTransparency=1-(prefs.enabled("LayerLight") and a*(.15+.24*pulse) or 0)
   end
   for _,d in dust do
    local q=(t*d[4]+d[3])%1
    local part=d[1]
    part.Position=xy(d[2]+math.sin(q*7+d[3]*25)*11,245-q*233)
    part.Rotation=index==4 and 45 or q*160
    local opacity=1-.78*a*math.sin(q*math.pi)
    if index==3 then part.UIStroke.Transparency=opacity else part.BackgroundTransparency=opacity end
   end
  end
 end)
end
local current,candidate,changed,cycle,localSeen,mutedUntil=nil,nil,0,nil,0,0
local function tickLayer()
 local now=os.clock()
 local ch=player.Character
 local rev=player:GetAttribute("RebirthCount")
 local seen=player:GetAttribute("LayerSeen")
 local depth=player:GetAttribute("DTCDepth")
 local hum=ch and ch:FindFirstChildOfClass("Humanoid")
 if cycle~=rev then
  cycle=rev localSeen=0 current=nil candidate=nil stop()
 end
 if not ch or not hum or hum.Health<=0 or not player:GetAttribute("MineReady") or not player:GetAttribute("Site") or not rev or not seen or not depth or pg:FindFirstChild("DTCStartup") or pg:FindFirstChild("PartyTransfer") or pg:FindFirstChild("TrueEnding30") or pg:FindFirstChild("CoreArrival") then
  if active then stop() end
  candidate=nil
  return
 end
 if ch:GetAttribute("FocusUntil") then
  mutedUntil=now+1.1 candidate=nil
  if active then stop() end
  return
 end
 if now<mutedUntil then return end
 local i=table.find(scale.Layers,scale.layerAt(depth))
 if not i then return end
 if candidate~=i then candidate=i changed=now return end
 if i==current or now-changed<.24 then return end
 current=i
 mix(i)
 local flag=bit32.lshift(1,i-1)
 local first=bit32.band(bit32.bor(seen,localSeen),flag)==0
 localSeen=bit32.bor(localSeen,flag)
 play(i,first)
 if bit32.band(seen,flag)==0 then receipt:FireServer(i,rev) end
end
local dt=0
run.Heartbeat:Connect(function(step)
 dt+=step
 if dt>=.08 then dt=0 tickLayer() end
end)
