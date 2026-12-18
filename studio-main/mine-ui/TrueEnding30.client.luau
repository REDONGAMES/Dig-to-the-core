-- The core remembers. No world, camera or player inventory changes.
local player=game:GetService("Players").LocalPlayer
local pg=player:WaitForChild("PlayerGui")
local run=game:GetService("RunService")
local event=game.ReplicatedStorage:WaitForChild("TrueEnding30")
local function eligible(count,ready)
 return count==30 and ready==true
end
local function ease(x)
 x=math.clamp(x,0,1)
 return x*x*(3-2*x)
end
local function window(t,a,b,w)
 return ease((t-a)/w)*ease((b-t)/w)
end
local function play(gui)
 local rgb=Color3.fromHex
 local function part(parent,name,x,y,w,h,col,z,class)
  local p=Instance.new(class or "Frame")
  p.Name=name
  p.BorderSizePixel=0
  p.AnchorPoint=Vector2.new(.5,.5)
  p.Position=UDim2.fromScale(x,y)
  p.Size=UDim2.fromScale(w,h)
  p.BackgroundColor3=rgb(col)
  p.ZIndex=z
  p.Parent=parent
  return p
 end
 local function disc(parent,name,x,y,d,col,z)
  local p=part(parent,name,x,y,d,d,col,z)
  Instance.new("UICorner",p).CornerRadius=UDim.new(.5,0)
  return p
 end
 local function label(parent,str,y,h,size,col,bold)
  local p=part(parent,"Caption",.5,y,.91,h,"000000",30,"TextLabel")
  p.BackgroundTransparency=1
  p.TextColor3=rgb(col)
  p.Font=bold and Enum.Font.GothamBold or Enum.Font.GothamMedium
  p.TextScaled=true
  p.Text=str
  p.TextTransparency=1
  local c=Instance.new("UITextSizeConstraint",p)
  c.MaxTextSize=size c.Parent=p
  return p
 end
 local screen=part(gui,"Sky",.5,.5,1,1,"FFFFFF",1)
 screen.Active=true
 local sky=Instance.new("UIGradient")
 sky.Rotation=90
 sky.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,rgb("020410")),ColorSequenceKeypoint.new(.42,rgb("0B1630")),ColorSequenceKeypoint.new(.68,rgb("344F75")),ColorSequenceKeypoint.new(1,rgb("F9A867"))})
 sky.Parent=screen
 local stage=part(screen,"Orbit",.5,.5,1,1,"000000",2)
 stage.BackgroundTransparency=1
 local aspect=Instance.new("UIAspectRatioConstraint")
 aspect.AspectRatio=1 aspect.DominantAxis=Enum.DominantAxis.Height
 aspect.AspectType=Enum.AspectType.ScaleWithParentSize
 aspect.Parent=stage
 local rng=Random.new(30)
 local stars={}
 for i=1,108 do
  local p=disc(screen,"Star",rng:NextNumber(),rng:NextNumber(0,.76),0,"FFF3D9",3)
  local d=rng:NextInteger(1,3)
  p.Size=UDim2.fromOffset(d,d) stars[i]=p
 end
 local glow={}
 for i=1,36 do
  local p=disc(stage,"Dawn",.5,.46,1,"FF8526",4)
  p.BackgroundColor3=rgb("FF6127"):Lerp(rgb("FFF2B0"),(i/36)^3)
  glow[i]=p
 end
 local sun=disc(stage,"Core",.5,.46,.1,"FFF5C3",6)
 local fragments={}
 for i=1,30 do
  local p=part(stage,"Ember",.5,.5,.008,.019,"FFBB56",7)
  p.Rotation=45
  fragments[i]=p
 end
 local earth=disc(stage,"Horizon",.5,3,3.8,"FFFFFF",9)
 local ocean=Instance.new("UIGradient")
 ocean.Rotation=90
 ocean.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,rgb("FFDF91")),ColorSequenceKeypoint.new(.003,rgb("79D7FA")),ColorSequenceKeypoint.new(.014,rgb("186594")),ColorSequenceKeypoint.new(.05,rgb("0A2040")),ColorSequenceKeypoint.new(.112,rgb("020611")),ColorSequenceKeypoint.new(1,rgb("01030A"))})
 ocean.Parent=earth
 local beam=part(stage,"FirstLight",.5,.54,1,.003,"FFF4C1",12)
 local edge=Instance.new("UIGradient")
 edge.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.5,0),NumberSequenceKeypoint.new(1,1)})
 edge.Parent=beam
 local first=label(screen,"서른 번, 우리는 지구의 심장에 닿았다.",.73,.048,30,"FFEDCE")
 local nextLine=label(screen,"마지막에 우리가 꺼낸 건 빛이었다.",.76,.048,30,"FFF0D2")
 local badge=label(screen,"T R U E   E N D I N G    /    3 0",.155,.026,18,"FFCC80",true)
 local title=label(screen,"다시 떠오른 태양",.245,.082,56,"FFFAEA",true)
 local thanks=label(screen,"지구의 핵까지 함께해 주셔서 감사합니다.",.775,.041,25,"FFF0DA")
 local studio=label(screen,"R E D   O N   G A M E S",.865,.024,16,"B9CDE6",true)
 local skip=part(screen,"Skip",1,1,0,0,"11192D",40,"TextButton")
 skip.AnchorPoint=Vector2.one
 skip.Position=UDim2.new(1,-16,1,-16)
 skip.Size=UDim2.fromOffset(102,38)
 skip.BackgroundTransparency=.35
 skip.Modal=true
 skip.Text="건너뛰기"
 skip.Font=Enum.Font.GothamMedium skip.TextSize=15 skip.TextColor3=rgb("F5E9D6")
 Instance.new("UICorner",skip)
 local curtain=part(screen,"Fade",.5,.5,1,1,"000000",45)
 local flash=part(screen,"Flash",.5,.5,1,1,"FFF1CF",25)
 local t=0
 local exit
 skip.Activated:Connect(function() if t>1 and not exit then exit=t end end)
 local tone=Instance.new("Sound")
 tone.SoundId="rbxasset://sounds/electronicpingshort.wav"
 tone.Volume=.14 tone.PlaybackSpeed=.64 tone.Parent=screen
 local chimed=false
 while gui.Parent do
  t+=run.RenderStepped:Wait()
  local intro=ease(t/.8)
  local fade=ease((t-(exit or 14))/.8)
  if fade>=1 then break end
  local gather=ease((t-1.2)/4.2)
  local sunrise=ease((t-5.2)/3.4)
  local reveal=ease((t-8.6)/1.2)
  if t>5.4 and not chimed then tone:Play() chimed=true end
  curtain.BackgroundTransparency=math.min(intro,1-fade)
  screen.BackgroundColor3=rgb("15131D"):Lerp(rgb("FFFFFF"),sunrise)
  flash.BackgroundTransparency=1-.67*window(t,5.1,6.65,.75)
  local y=.46+.22*sunrise-.21*ease((t-6.6)/4.8)
  local r=.017+.048*gather+.023*sunrise+.002*math.sin(3*t)
  sun.Position=UDim2.fromScale(.5,y)
  sun.Size=UDim2.fromScale(r*2,r*2)
  for i,p in glow do
   local u=i/36
   local d=r*(2+12*(1-u)^2)
   p.Size=UDim2.fromScale(d,d)
   p.Position=sun.Position
   p.BackgroundTransparency=.989-.17*u^3
  end
  for i,p in fragments do
   local a=i*2.39996+.14*t+gather*1.5
   local f=ease((t-.6-i*.061)/3.1)
   local radius=(.31+.06*math.sin(i))*(1-f)
   p.Position=UDim2.fromScale(.5+radius*math.cos(a),y+radius*math.sin(a)*.62)
   p.Rotation=math.deg(a)+90
   p.BackgroundTransparency=1-window(t,.15,5.5,.65)*(1-f^.5)
  end
  for i,p in stars do p.BackgroundTransparency=.58+.26*math.sin(i*17+t*.85) end
  earth.Position=UDim2.fromScale(.5,1.9+1.12-.53*ease((t-4.35)/2.5))
  beam.Position=UDim2.fromScale(.5,.59)
  beam.BackgroundTransparency=1-.84*window(t,7.6,11.7,1.7)
  first.TextTransparency=1-window(t,.55,5.2,.7)
  nextLine.TextTransparency=1-window(t,6.25,9.25,.56)
  badge.TextTransparency=1-reveal
  title.TextTransparency=1-reveal
  title.Position=UDim2.fromScale(.5,.245+.025*(1-reveal))
  thanks.TextTransparency=1-ease((t-9.8)/1.1)
  studio.TextTransparency=1-ease((t-10.8)/1.1)
  skip.Visible=t>1 and fade==0
 end
 return gui.Parent~=nil
end
local played=false
local function check()
 if pg:GetAttribute("RebirthSequence") or pg:FindFirstChild("RebirthCinema") then return end
 if played or not eligible(player:GetAttribute("RebirthCount"),player:GetAttribute("Ending30Ready")) then return end
 if not player:GetAttribute("MineReady") or not player:GetAttribute("Site") or pg:FindFirstChild("DTCStartup") then return end
 played=true
 local gui=Instance.new("ScreenGui")
 gui.Name="TrueEnding30"
 gui.ResetOnSpawn=false
 gui.ScreenInsets=Enum.ScreenInsets.None
 gui.DisplayOrder=999999
 gui.Parent=pg
 local actions=game:GetService("ContextActionService")
 local ok,done=xpcall(function()
 actions:BindActionAtPriority("DTCEnding30Lock",function() return Enum.ContextActionResult.Sink end,false,4000,Enum.PlayerActions.CharacterForward,Enum.PlayerActions.CharacterBackward,Enum.PlayerActions.CharacterLeft,Enum.PlayerActions.CharacterRight,Enum.PlayerActions.CharacterJump,Enum.KeyCode.B,Enum.KeyCode.E)
 return play(gui)
 end,debug.traceback)
 actions:UnbindAction("DTCEnding30Lock")
 gui:Destroy()
 if ok and done then event:FireServer() elseif not ok then warn(done) end
end
for _,key in {"RebirthCount","Ending30Ready","MineReady","Site"} do player:GetAttributeChangedSignal(key):Connect(check) end
pg:GetAttributeChangedSignal("RebirthSequence"):Connect(check)
pg.ChildRemoved:Connect(function(p) if p.Name=="DTCStartup" or p.Name=="RebirthCinema" then task.defer(check) end end)
check()