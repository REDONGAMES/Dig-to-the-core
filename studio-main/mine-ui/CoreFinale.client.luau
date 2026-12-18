-- Core clear. Isolated viewport; never writes to CurrentCamera or character physics.
local players=game:GetService("Players")
local pl=players.LocalPlayer
local pg=pl:WaitForChild("PlayerGui")
local run=game:GetService("RunService")
local rep=game.ReplicatedStorage

local C,U,S=Color3.fromHex,UDim2.fromOffset,UDim2.fromScale
local V,F,A=Vector3.new,CFrame.new,CFrame.Angles
local gold,white,blue="FFCD76","FFF7E6","A0B7CE"
local heavy,body,clock=Enum.Font.GothamBlack,Enum.Font.BuilderSansBold,Enum.Font.RobotoMono
local function new(class,parent,props)
 local o=Instance.new(class)
 for k,v in props do o[k]=v end
 o.Parent=parent
 return o
end
local function box(p,x,y,w,h,c,r)
 local o=new("Frame",p,{Position=U(x,y),Size=U(w,h),BackgroundColor3=C(c),BorderSizePixel=0})
 if r then new("UICorner",o,{CornerRadius=UDim.new(0,r)}) end
 return o
end
local function text(p,s,x,y,w,h,size,c,font)
 local o=new("TextLabel",p,{Position=U(x,y),Size=U(w,h),BackgroundTransparency=1,Text=s,TextColor3=C(c),Font=font or body,TextScaled=true})
 new("UITextSizeConstraint",o,{MaxTextSize=size})
 return o
end
local function button(p,s,x,y,w,h,bg,fg,fn)
 local b=new("TextButton",p,{Position=U(x,y),Size=U(w,h),BackgroundColor3=C(bg),BorderSizePixel=0,Text="",Selectable=true})
 new("UICorner",b,{CornerRadius=UDim.new(0,12)})
 text(b,s,9,0,w-18,h,20,fg)
 b.Activated:Connect(fn)
 return b
end
local function fmt(n)
 return string.format("%02d:%02d:%02d",math.floor(n/3600),math.floor(n/60)%60,n%60)
end
local function ease(v)
 v=math.clamp(v,0,1) return v*v*(3-2*v)
end
local function scene(root,data)
 local vp=new("ViewportFrame",root,{Size=S(1,1),BackgroundTransparency=1,Ambient=C("AC7974"),LightColor=C("FFF1AD"),LightDirection=V(-1,-1,-.7)})
 local camera=new("Camera",vp,{FieldOfView=52})
 vp.CurrentCamera=camera
 local rng=Random.new(171)
 local function rock(size,c,neon,ball)
  return new("Part",vp,{Anchored=true,Size=size,Color=C(c),Shape=ball and Enum.PartType.Ball or Enum.PartType.Block,Material=neon and Enum.Material.SmoothPlastic or Enum.Material.Slate})
 end
 local sun=rock(Vector3.one*13,"FFB432",true,true)
 local halo=rock(Vector3.one*14.5,"FF7230",true,true) halo.Transparency=.72
 local magma=rock(Vector3.one*13.6,"FF950E",true,true) magma.Transparency=.55
 local glow=new("ImageLabel",root,{BackgroundTransparency=1,Image="rbxasset://textures/particles/flare_main.dds",ImageColor3=C("FFBA50"),AnchorPoint=Vector2.new(.5,.5),ImageTransparency=1})
 local veins={}
 local noise=Random.new(91)
 for j=1,10 do
  local a=j*.628
  local b=.27+noise:NextNumber(0,.4)
  local function pt()
   return V(math.sin(b)*math.cos(a),math.sin(b)*math.sin(a),math.cos(b))*6.54
  end
  local prev=pt()
  for k=1,9 do
   b+=.14 a+=noise:NextNumber(-.17,.17)
   local pos=pt()
   local part=rock(V(.054+k*.009,.13,(pos-prev).Magnitude+.03),"FFF1A0",true)
   part.Material=Enum.Material.Neon
   table.insert(veins,{part,CFrame.lookAt((pos+prev)*.5,pos)})
   if k==4 or k==7 then
    local endpt=(pos+V(-math.sin(a),math.cos(a),0)*.85+(pos-prev)*.42).Unit*6.56
    local branch=rock(V(.046,.09,(endpt-pos).Magnitude),"FF9628",true)
    branch.Material=Enum.Material.Neon
    table.insert(veins,{branch,CFrame.lookAt((pos+endpt)*.5,endpt)})
   end
   prev=pos
  end
 end
 local fragments={}
 for i=1,72 do
  local a=i*2.4
  local r=rng:NextNumber(8.8,16)
  local size=rng:NextNumber(.12,1.4)
  local p=rock(V(size,size*.75,size*.69),i%4==0 and "FFBB42" or "6F352D",i%4==0)
  fragments[i]={p,a,r,rng:NextNumber(-.42,.42)}
 end
 local strata={}
 for i=1,48 do
  local a=i*math.pi/24
  local p=rock(V(.15,.39,.82),i%3==0 and "FA7D20" or "FFDC60",true)
  strata[i]={p,a}
 end
 local wall={}
 for i=-4,4 do for j=-3,3 do
  local cf=F((i+j%2*.46)*4.04,j*4.04,12+rng:NextNumber(0,.8))
  local part=rock(V(4,4,3),({"402126","5A3230","321D24"})[rng:NextInteger(1,3)])
  part.CFrame=cf
  table.insert(wall,{part,cf,V(i*6+rng:NextNumber(-2,2),j*6+9,rng:NextNumber(6,12)),rng:NextNumber(-3,3)})
 end end
 local avatars={}
 for i,id in data.party do
  if i>6 then break end
  local p=players:GetPlayerByUserId(id)
  local ch=p and p.Character
  if ch and ch.Parent then
   local was=ch.Archivable ch.Archivable=true
   local ok,model=pcall(ch.Clone,ch) ch.Archivable=was
   if ok and model then
    for _,o in model:GetDescendants() do
     if o:IsA("BaseScript") or o:IsA("LayerCollector") or o:IsA("Sound") then o:Destroy()
     elseif o:IsA("BasePart") then o.Anchored=true o.LocalTransparencyModifier=0 end
    end
    model:ScaleTo(.84) model.Parent=vp
    table.insert(avatars,model)
   end
  end
 end
 local ledge=rock(V(26,1.8,7),"311E29") ledge.CFrame=F(0,-7.6,12)
 for k=-2,2 do
  local tile=rock(V(5.14,.26,6.66),"332639")
  tile.CFrame=F(k*5.2,-6.56,12)
  local trim=rock(V(4.82,.07,.09),"FF9B2A",true)
  trim.Material=Enum.Material.Neon trim.CFrame=F(k*5.2,-6.41,15.18)
 end
 local rim=rock(V(26,.12,.14),"FFAB28",true) rim.CFrame=F(0,-6.62,15.42)
 for i,m in avatars do m:PivotTo(F((i-(#avatars+1)*.5)*3,-4.07,12)*A(0,math.pi-.24,0)) end
 return function(t)
  local open=ease((t-1.7)/2.2)
  local pull=ease((t-4.3)/5)
  local turn=ease((t-6)/5)
  local point=V(0,1.3-2*pull,0)
  local eye=V(math.sin(t*.41)*2,1+pull*1.8,24-3*open+11*pull)
  camera.CFrame=CFrame.lookAt(eye,point)
  for _,v in wall do
   v[1].CFrame=v[2]*F(v[3]*open+V(math.sin(t*30+v[4])*.014,0,0))*A(open*v[4],open*2,open*v[4])
   v[1].Transparency=ease((t-2.55)/1.1)
  end
  local pulse=.18*math.sin(t*3.2)
  sun.Size=Vector3.one*13 halo.Size=Vector3.one*(14.5+pulse*2)
  sun.Color=C("DF3915"):Lerp(C("FF9B22"),.44+.24*math.sin(t*3))
  local spin=A(.12,.16*math.sin(t*.7),t*.083)
  for _,v in veins do v[1].CFrame=spin*v[2] end
  local h=root.AbsoluteSize.Y
  local r=h*1.05/eye.Z
  glow.Position=S(.5,.5+point.Y*r/h)
  glow.Size=U(37*r,37*r) glow.ImageTransparency=1-open*(.86+pulse*.5)
  for _,v in fragments do
   local a=v[2]+t*(.14+v[4]*.15)
   v[1].CFrame=F(0,0,-6)*A(0,0,v[4])*A(0,a,0)*F(v[3],math.sin(a*4)*1.5+v[4]*9,0)*A(t,v[2],t*.53)
  end
  for _,v in strata do v[1].CFrame=A(0,0,.44)*A(0,v[2]+t*.3,0)*F(8.4,.24*math.sin(v[2]*6+t),0)*A(.6,0,0) end
  for i,m in avatars do m:PivotTo(F((i-(#avatars+1)*.5)*3,-4.07,12)*A(0,.3+turn*(math.pi-.45),0)) end
 end,vp
end

local function play(d,remote,preview)
 if pg:FindFirstChild("CoreArrival") then return end
 local gui=new("ScreenGui",pg,{Name="CoreArrival",IgnoreGuiInset=true,DisplayOrder=9000,ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
 local conn,death
 local audio=game:GetService("SoundService")
 local score,duck,gain
 local function release()
  if gain then gain:Disconnect() gain=nil end
  if duck then duck:Destroy() duck=nil end
  if score then score:Destroy() score=nil end
 end
 gui.Destroying:Connect(release)
 local closed=false
 local function close()
  if closed then return end
  closed=true
  if conn then conn:Disconnect() end
  if death then death:Disconnect() end
  release()
  gui:Destroy()
  if remote then remote:FireServer() end
 end
 death=pl.CharacterRemoving:Connect(close)
 task.delay(preview and 16 or 28,close)
 local root=box(gui,0,0,1,1,"FFFFFF") root.Size=S(1,1) root.Active=true
 new("UIGradient",root,{Rotation=78,Color=ColorSequence.new({ColorSequenceKeypoint.new(0,C("090F21")),ColorSequenceKeypoint.new(.52,C("682921")),ColorSequenceKeypoint.new(1,C("060C19"))})})
 local step,vp=scene(root,d)
 local flash=box(root,0,0,1,1,"FFE6A0") flash.Size=S(1,1) flash.BackgroundTransparency=1
 local label=text(root,"",0,0,1,1,17,gold,heavy)
 label.Size=S(.86,.04) label.Position=S(.07,.072)
 local title=text(root,"",0,0,1,1,44,white,heavy)
 title.Size=S(.9,.095) title.Position=S(.05,.12) title.TextStrokeTransparency=.55
 local skip=button(root,"건너뛰기  »",0,0,124,42,"172339",white,function() preview=12 end)
 skip.Position=UDim2.new(1,-150,1,-64)
 local start=time()
 if run:IsStudio() and not preview then
  score=new("Sound",gui,{Name="CoreFinaleScore",SoundId="rbxasset://sounds/DTCFlow/CoreFinale.ogg"})
  local function adjust()
   if score then score.Volume=.84*math.clamp(audio:GetAttribute("MineGainMusic") or 1,0,1) end
  end
  adjust()
  gain=audio:GetAttributeChangedSignal("MineGainMusic"):Connect(adjust)
  local function begin()
   if closed or not score then return end
   local pos=preview or time()-start
   if pos>=score.TimeLength then release() return end
   local bg=audio:FindFirstChild("DTCFlow")
   if bg and bg:IsA("Sound") then
    duck=new("EqualizerSoundEffect",bg,{Name="CoreFinaleDuck",LowGain=-19,MidGain=-19,HighGain=-19})
   end
   score.Ended:Once(release)
   score.TimePosition=pos
   score:Play()
  end
  if score.IsLoaded then begin() else score.Loaded:Once(begin) end
 elseif not preview then
  for i,delay in {.14,.79,1.65,1.94,2.19} do
   task.delay(delay,function()
    if closed or preview then return end
    local s=game.SoundService:FindFirstChild("DTC_Stone_ASMR_0"..i,true)
    if s and s:IsA("Sound") then
     local hit=s:Clone()
     hit.PlaybackSpeed=.95-i*.09 hit.Parent=gui hit:Play()
    end
   end)
  end
 end

 local function results()

  if preview and score and score.IsLoaded then score.TimePosition=12 end
  label:Destroy() title:Destroy() skip:Destroy() flash:Destroy()
  local shade=box(root,0,0,1,1,"040B19") shade.Size=S(1,1) shade.BackgroundTransparency=.22
  local card=box(shade,0,0,564,578,"101B30",24)
  card.AnchorPoint=Vector2.new(.5,.5) card.Position=S(.5,.5)
  new("UIStroke",card,{Color=C("C89956"),Thickness=1.6})
  new("UIGradient",card,{Rotation=90,Color=ColorSequence.new(C("FFFFFF"),C("8596AF"))})
  local scale=new("UIScale",card,{Scale=.7})
  local function resize()
   scale.Scale=math.min(1.22,root.AbsoluteSize.X/604,root.AbsoluteSize.Y/654)
  end
  card.Position=S(.5,.57)
  game:GetService("TweenService"):Create(card,TweenInfo.new(.52,Enum.EasingStyle.Quint),{Position=S(.5,.5)}):Play()
  resize() root:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
  for _,x in {56,397} do box(card,x,37,111,2,"846544") end
  text(card,"◆   20,000  STUDS   ◆",162,22,240,30,17,gold,body)
  local heading=text(card,"CORE REACHED",14,54,536,60,54,"FFFFFF",heavy)
  new("UIGradient",heading,{Rotation=90,Color=ColorSequence.new(C("FFFBE8"),C("FFBA52"))})
  text(card,"지구의 중심에 도달했습니다",18,116,528,30,21,gold)
  local panel=box(card,24,164,516,146,"071121",16)
  new("UIStroke",panel,{Color=C("304767")})
  text(panel,"누적 채굴 시간",0,10,516,24,17,"75E3E5")
  for i=0,24 do
   local len=i%6==0 and 9 or 4
   box(panel,18+i*20,141-len,2,len,i%6==0 and "65BEC9" or "29425A")
  end
  local counter=text(panel,fmt(d.total),12,30,492,74,68,white,clock)
  task.spawn(function()
   local begin=time()
   repeat
    local f=math.min(1,(time()-begin)/.95)
    counter.Text=fmt(math.floor(d.total*ease(f)))
    if f==1 then break end
    task.wait()
   until closed
  end)
  text(panel,"이번 접속   "..fmt(d.session),0,103,516,26,18,blue)
  for i,v in {{"부지 클리어",tostring(d.clears).."회"},{"내 보유 코인",d.coins},{"공동 보석",d.gems}} do
   local x=24+(i-1)*174
   local tile=box(card,x,323,168,78,"1A2C44",11)
   box(tile,64,0,40,3,i==3 and "79DFE9" or gold,2)
   text(tile,v[1],4,9,160,22,16,blue)
   text(tile,tostring(v[2]),8,32,152,35,26,i==3 and "95EBEF" or gold,heavy)
  end
  text(card,"탐사대  ·  "..#d.party.."명",32,413,134,50,19,white)
  for i,id in d.party do
   if i>7 then break end
   local circle=box(card,179+(i-1)*51,417,42,42,"263955",22)
   new("UIStroke",circle,{Color=C(i==1 and gold or blue)})
   local face=new("ImageLabel",circle,{Size=S(1,1),BackgroundTransparency=1,Image="rbxthumb://type=AvatarHeadShot&id="..id.."&w=150&h=150"})
   new("UICorner",face,{CornerRadius=UDim.new(1,0)})
  end
  button(card,"로비로",24,477,146,54,"253753",white,function()
   close() if remote then rep.HUD16Action:FireServer("lobby") end
  end)
  local owner=d.owner==pl.UserId
  button(card,"계속하기",180,477,owner and 166 or 360,54,owner and "304965" or gold,owner and white or "291A0B",close)
  if owner then button(card,"환생 보기  ›",356,477,184,54,gold,"291A0B",function()
   close() if remote then pg:SetAttribute("OpenRebirth",true) end
  end) end
  local timer=text(card,"",16,537,532,30,15,blue)
  task.spawn(function()
   while not closed do
    timer.Text=math.max(0,math.ceil(28-time()+start)).."초 후 채굴 화면으로 복귀"
    task.wait(.25)
   end
  end)
 end
 local function render()
  local t=preview or time()-start
  if t>=12 then
   conn:Disconnect()
   step(11)
   results()
   return
  end
  step(t)
  flash.BackgroundTransparency=1-.78*math.exp(-((t-3.18)^2)/.13)
  title.Text=t<3 and "마지막 암반" or t<7 and "지구의 핵" or "20,000  STUDS"
  local a,b=0,3
  if t>=7 then a,b=7,12 elseif t>=3 then a,b=3.45,7 end
  title.TextTransparency=1-ease((t-a)/.65)*ease((b-t)/.6)
  label.Text=t<3 and "01    /    BREAKTHROUGH" or t<7 and "02    /    INNER CORE" or "03    /    EXPEDITION COMPLETE"
  label.TextTransparency=title.TextTransparency
  title.TextStrokeTransparency=.55+.45*title.TextTransparency
 end
 conn=run.RenderStepped:Connect(function()
  local ok,err=pcall(render)
  if not ok then close() warn(err) end
 end)
end

local remote=rep:WaitForChild("CoreFinale")
remote.OnClientEvent:Connect(function(d)
 local ok,err=pcall(play,d,remote)
 if not ok then
  warn(err)
  local gui=pg:FindFirstChild("CoreArrival")
  if gui then gui:Destroy() end
  remote:FireServer()
 end
end)
