-- The portrait and all FX live in a private viewport. Never change the gameplay camera.
local players=game:GetService("Players")
local run=game:GetService("RunService")
local actions=game:GetService("ContextActionService")
local rules=require(game.ReplicatedStorage:WaitForChild("CoreRebirth"))
local theme=require(game.ReplicatedStorage:WaitForChild("MineUITheme"))
local V,C,F=Vector3.new,Color3.fromHex,CFrame.new
local tau=math.pi*2
local function ease(t)
 t=math.clamp(t,0,1)
 return t*t*(3-2*t)
end
local function make(k,p,props)
 local a=Instance.new(k)
 for key,v in props do a[key]=v end
 a.Parent=p
 return a
end
local function play(gui,n,message,preview)
 local pl=players.LocalPlayer
 local char=pl.Character
 local hum=char and char:FindFirstChildOfClass("Humanoid")
 local rank=rules.rank(n)
 local newRank=rank[1]==n
 local hue=rank[3]
 local rgb=C(hue)
 local rng=Random.new(701+n)
 local reduced=false
 pcall(function()reduced=game:GetService("GuiService").ReducedMotionEnabled end)
 local function box(p,x,y,w,h,col,z)
  return make("Frame",p,{AnchorPoint=Vector2.one*.5,Position=UDim2.fromScale(x,y),Size=UDim2.fromScale(w,h),BorderSizePixel=0,BackgroundColor3=C(col),ZIndex=z})
 end
 local bg=make("TextButton",gui,{Text="",Size=UDim2.fromScale(1,1),AutoButtonColor=false,BackgroundColor3=C("FFFFFF"),BorderSizePixel=0,Modal=true})
 local gradient=Instance.new("UIGradient",bg)
 gradient.Rotation=90
 gradient.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,C("050919")),ColorSequenceKeypoint.new(.54,C("152A49"):Lerp(rgb,.18)),ColorSequenceKeypoint.new(1,C("040914"))})
 local function text(t,y,w,h,size,col)
  local a=make("TextLabel",bg,{Text=t,Position=UDim2.fromScale(.5,y),Size=UDim2.fromScale(w,h),TextScaled=true,AnchorPoint=Vector2.one*.5,TextColor3=C(col),BackgroundTransparency=1,Font=Enum.Font.BuilderSansExtraBold,ZIndex=8,TextStrokeTransparency=.6})
  make("UITextSizeConstraint",a,{MaxTextSize=size})
  return a
 end
 local function glow(size,col,z)
  local a=box(bg,.5,.45,1,1,col,z)
  a.Size=UDim2.fromOffset(size,size)
  local mask=Instance.new("UIGradient",a)
  mask.Type=Enum.GradientType.Radial
  mask.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.48,.68),NumberSequenceKeypoint.new(1,1)})
  return a
 end
 local halo=glow(840,hue,2)
 local stars={}
 for i=1,78 do
  local x,y=rng:NextNumber(),rng:NextNumber()
  local a=box(bg,x,y,0,0,i%4==0 and hue or "FFE5AB",3)
  local d=rng:NextInteger(1,4)
  a.Size=UDim2.fromOffset(d,d)
  a.Rotation=45
  stars[i]={a,x,y}
 end
 local seal=box(bg,.5,.401,0,0,"FFFFFF",4)
 seal.BackgroundTransparency=1
 local lines={}
 for i=1,3 do
  local d=({.96,.87,.83})[i]
  local ring=box(seal,.5,.5,d,d,"FFFFFF",1)
  ring.BackgroundTransparency=1
  make("UICorner",ring,{CornerRadius=UDim.new(.5,0)})
  lines[i]=theme.edge(ring,i==2 and "FFDA81" or hue,i==2 and 2 or 1,.34)
 end
 for i=1,60 do
  local ang=i*tau/60
  local big=i%5==0
  local ray=box(seal,.5+.46*math.sin(ang),.5-.46*math.cos(ang),big and .019 or .004,big and .019 or .014,big and "FFDD93" or hue,2)
  ray.Rotation=i*6+(big and 45 or 0)
  ray.BackgroundTransparency=big and 0 or .29
 end
 for _,rot in {0,45} do
  local sigil=box(seal,.5,.5,.588,.588,hue,1)
  sigil.Rotation=rot sigil.BackgroundTransparency=1
  theme.edge(sigil,hue,1,.46)
 end
 local view=make("ViewportFrame",bg,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ZIndex=5,
  Ambient=C("A4AFD2"),LightColor=C("FFE8C7"),LightDirection=V(-.4,-.8,-.7)})
 local cam=make("Camera",view,{FieldOfView=40})
 view.CurrentCamera=cam
 local world=Instance.new("WorldModel",view)
 local avatar
 if char then
  local old=char.Archivable
  char.Archivable=true
  local ok,copy=pcall(char.Clone,char)
  char.Archivable=old
  if ok and copy then
   avatar=copy
   for _,v in copy:GetDescendants() do
    if v:IsA("LuaSourceContainer") or v:IsA("Tool") or v:IsA("LayerCollector") or v:IsA("Sound") or v:IsA("ParticleEmitter") or v:IsA("Beam") or v:IsA("Trail") or v:IsA("Highlight") then
     v:Destroy()
    elseif v:IsA("BasePart") then
     v.Anchored=true v.CanCollide=false v.LocalTransparencyModifier=0
    end
   end
   copy:PivotTo(F(0,0,0)*CFrame.Angles(0,math.pi,0))
   copy.Parent=world
  end
 end
 local function shard(size,color)
  return make("Part",world,{Anchored=true,CanCollide=false,CastShadow=false,Size=size,Material=Enum.Material.Neon,Color=color})
 end
 local shards={}
 for i=1,36 do
  local d=rng:NextNumber(.09,.32)
  local a=shard(V(d*.7,d*1.18,d*.7),i%3==0 and C("FFD579") or rgb:Lerp(C("FFFFFF"),rng:NextNumber(0,.6)))
  shards[i]={a,tau*i/36,rng:NextNumber(-3,3),rng:NextNumber(.7,1.4)}
 end
 local rings={}
 for j=1,3 do
  for i=1,48 do
   if i%8~=0 then
    local part=shard(V(.32,.043,.06),j==2 and C("FFCF74") or rgb)
    rings[#rings+1]={part,tau*i/48,j}
   end
  end
 end
 local flash=box(bg,.5,.5,1,1,"FFECC2",6)
 flash.BackgroundTransparency=1
 local top=box(bg,.5,0,1,.15,"030713",7)
 local bottom=box(bg,.5,1,1,.15,"030713",7)
 local caption=text(preview and "환생 연출 미리보기" or "코어 에너지 결집",.154,.7,.052,22,"FFE2A0")
 local title=text(rank[2],.725,.84,.098,58,hue)
 local status=text((preview and "미리보기  ·  %02d회" or "%02d번째 환생 완료"):format(n)..(newRank and "   ·   새 칭호 획득" or ""),.799,.84,.046,22,"FFFFFF")
 local c,p,l=rules.bonuses(n)
 local rewards=text(("판매가 ×%g     /     채굴력 ×%g     /     행운 +%d%%"):format(c,p,l),.864,.9,.043,19,"9AF5D5")
 local note=text(message and message:find("저장") and message or "",.953,.75,.036,16,"FFDA8D")
 local skip=make("TextButton",bg,{Text="건너뛰기  ›",Font=Enum.Font.BuilderSansBold,TextSize=15,TextColor3=C("F3F7FF"),BackgroundColor3=C("1E3049"),Size=UDim2.fromOffset(108,35),Position=UDim2.new(1,-18,0,12),AnchorPoint=Vector2.new(1,0),ZIndex=12})
 make("UICorner",skip,{CornerRadius=UDim.new(0,10)})
 theme.edge(skip,"9EC8EA",1,.4)
 local stop=false
 skip.Activated:Connect(function()stop=true end)
 local function tone(speed,volume)
  local gain=game.SoundService:GetAttribute("MineGainEffects") or 1
  if gain<=0 then return end
  local a=make("Sound",gui,{SoundId="rbxasset://sounds/electronicpingshort.wav",PlaybackSpeed=speed,Volume=volume*gain})
  a:Play()
 end
 local chimes={{0,.52,.14},{.85,.78,.12},{1.52,1.04,.13},{2.15,.66,.25},{2.28,1.32,.18},{2.51,1.65,.14}}
 local cue=1
 local start=os.clock()
 while gui.Parent and not stop and char==pl.Character and (not hum or hum.Health>0) do
  local t=os.clock()-start
  if t>=5.65 then break end
  while chimes[cue] and t>=chimes[cue][1] do
   tone(chimes[cue][2],chimes[cue][3]) cue+=1
  end
  local charge=ease(t/2.15)
  local burst=ease((t-2.12)/.74)
  local reveal=ease((t-2.37)/.55)
  local fade=ease((t-5.19)/.46)
  local sz=math.min(view.AbsoluteSize.Y*.606,view.AbsoluteSize.X*.93)*(.78+.22*reveal)
  seal.Visible=t>2.17
  seal.Size=UDim2.fromOffset(sz,sz)
  seal.Rotation=reduced and 0 or -28+reveal*25+t*2
  local angle=reduced and 0 or -.95*(1-charge)+.12*math.sin(t-2.1)
  local dist=(reduced and 19 or 22-8*charge+5.5*burst+.45*math.max(0,t-3))*math.max(1,.84*view.AbsoluteSize.Y/math.max(view.AbsoluteSize.X,1))
  cam.CFrame=CFrame.lookAt(V(math.sin(angle)*dist,1.4+2*(1-charge),math.cos(angle)*dist),V(0,-.72,0))
  if avatar then avatar:PivotTo(F(0,.2+.5*charge+.09*math.sin(t*3),0)*CFrame.Angles(0,math.pi,0)) end
  for _,v in rings do
   local a,theta,j=v[1],v[2],v[3]
   local r=3.4+.42*j-charge*1.35+burst*(2+j*.67)
   local spin=theta+(reduced and 0 or (t*.31+charge*2)*(j%2==0 and -1 or 1))
   local y=-2.65+(j-1)*.38+charge*(j-1)*1.7
   a.CFrame=F(0,y,0)*CFrame.Angles(0,spin,0)*F(0,0,r)
   a.Size=V(r*.12,.042,.058)
   a.Transparency=.13+.87*burst
  end
  for i,v in shards do
   local part,theta,height,speed=table.unpack(v)
   local r=5.4*speed*(1-charge)+1.68*charge+burst*(2+speed*2)
   local spin=theta+(reduced and 0 or t*.46+charge*2.65)
   local y=height*(1+burst)+.34*math.sin(t*2+i)+.55
   part.CFrame=F(math.cos(spin)*r,y,math.sin(spin)*r)*CFrame.Angles(.5,spin,.785)
   part.Transparency=(reduced and .78 or .2)+burst*(reduced and .16 or .52)
  end
  for i,v in stars do
   v[1].Position=UDim2.fromScale(v[2],(v[3]-t*(reduced and 0 or .025)-charge*.09)%1)
   v[1].BackgroundTransparency=.57+.32*math.sin(i+t*2)
  end
  halo.BackgroundTransparency=.7-.46*charge+.28*burst
  flash.BackgroundTransparency=1-(reduced and .08 or .72)*math.max(0,1-math.abs(t-2.19)/.32)
  caption.TextTransparency=ease((t-1.65)/.4)
  for _,a in {title,status,rewards} do
   a.TextTransparency=1-reveal
   a.TextStrokeTransparency=1-.6*reveal
  end
  title.Position=UDim2.fromScale(.5,.725+.04*(1-reveal))
  top.Size=UDim2.fromScale(1,.15+fade)
  bottom.Size=top.Size
  if fade>0 then title.Visible=false status.Visible=false rewards.Visible=false end
  run.RenderStepped:Wait()
 end
end
return function(n,message,preview)
 local pg=players.LocalPlayer.PlayerGui
 local gui=make("ScreenGui",pg,{Name="RebirthCinema",ResetOnSpawn=false,DisplayOrder=95000,ScreenInsets=Enum.ScreenInsets.DeviceSafeInsets,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
 local key="CoreRebirthCinematic"
 local ok,err=xpcall(function()
  if not preview then
   actions:BindActionAtPriority(key,function()return Enum.ContextActionResult.Sink end,false,4000,Enum.PlayerActions.CharacterForward,Enum.PlayerActions.CharacterBackward,Enum.PlayerActions.CharacterLeft,Enum.PlayerActions.CharacterRight,Enum.PlayerActions.CharacterJump,Enum.KeyCode.B,Enum.KeyCode.E)
  end
  play(gui,n,message,preview)
 end,debug.traceback)
 if not preview then actions:UnbindAction(key) end
 gui:Destroy()
 if not ok then warn(err) end
 return ok,err
end