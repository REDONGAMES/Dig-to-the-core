local P=game:GetService("Players")
local pl=P.LocalPlayer
local run=game:GetService("RunService")
local inp=game:GetService("UserInputService")
local ts=game:GetService("TweenService")
local lt=game:GetService("Lighting")
local world=workspace:WaitForChild("Aurum")
local net=game.ReplicatedStorage:WaitForChild("AurumAction")
local cam=workspace.CurrentCamera
local V,CF,rot,dim,scale,hex=Vector3.new,CFrame.new,CFrame.Angles,UDim2.fromOffset,UDim2.fromScale,Color3.fromHex
local dark,ink,gold,light,white,teal,blue=hex("112339"),hex("081429"),hex("ffd370"),hex("bdd9e9"),hex("fffdf5"),hex("118981"),hex("25445f")
local half=Vector2.new(.5,.5)
local mobile=inp.TouchEnabled and not inp.KeyboardEnabled
local function mk(typ,parent,params)
 local o=Instance.new(typ)
 for k,v in pairs(params or {}) do o[k]=v end
 o.Parent=parent;return o
end
local function ease(o,t,props)
 ts:Create(o,TweenInfo.new(t,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),props):Play()
end
local function round(o,r,edge,w)
 mk('UICorner',o,{CornerRadius=UDim.new(0,r)})
 if edge then mk('UIStroke',o,{Color=edge,Thickness=w or 1.7,ApplyStrokeMode=Enum.ApplyStrokeMode.Border}) end
 return o
end
local function panel(parent,pos,size,c,alpha)
 return mk('Frame',parent,{Position=pos,Size=size,BackgroundColor3=c or dark,BackgroundTransparency=alpha or 0,BorderSizePixel=0})
end
local function text(parent,s,pos,sz,fs,c)
 return mk('TextLabel',parent,{Text=s,Position=pos,Size=sz,Font=Enum.Font.GothamBold,TextSize=fs or 15,TextColor3=c or white,BackgroundTransparency=1,TextWrapped=true})
end
-- Local layered glyphs. Children never capture button input.
local function icon(parent,i,pos,d)
 local root=mk("Frame",parent,{Name="Glyph"..i,Position=pos,Size=dim(d,d),BackgroundTransparency=1,Active=false,Selectable=false})
 local edge="14233A"
 local cream="FFF9E4"
 local function box(x,y,w,h,color,r,a)
  local o=mk("Frame",root,{AnchorPoint=half,Position=scale(x/48,y/48),Size=scale(w/48,h/48),Rotation=a or 0,BorderSizePixel=0,BackgroundColor3=hex(color),Active=false})
  if r then mk("UICorner",o,{CornerRadius=UDim.new(math.min(.5,r/math.min(w,h)),0)}) end
  return o
 end
 local function badge(x,y,w,h,c,r,a)
  box(x,y+.6,w+4,h+4,edge,r+2,a)
  box(x,y,w,h,c,r,a)
 end
 local function dot(x,y,w,c) box(x,y,w,w,c,w/2) end
 local function chevron(y,c)
  for _,s in {-1,1} do box(24+s*4,y,10,3.6,c,1,s*-26) end
 end
 if i==1 then
  badge(24,24,32,32,"FFA425",16)
  dot(24,23,29,"FFE28A") dot(24,23,23,"DE7D18") dot(24,24,21,"FFB730")
  chevron(20,cream) chevron(26,cream)
  dot(14,13,3,cream)
 elseif i==2 then
  badge(24,24,24,24,"2593CE",4,45)
  box(24,22,20,20,"55F5ED",3,45)
  box(24,25,12,16,"00BECF",3,45)
  box(20,17,5,10,cream,2,45)
 elseif i==3 then
  badge(24,12,13,8,"855039",3)
  box(24,13,7,5,edge,1)
  badge(24,28,34,15,"B76234",4)
  badge(24,25,26,28,"D77B39",6)
  box(24,18,26,12,"FFE2A2",5)
  for _,x in {16,32} do box(x,18,4,14,"884029",1) box(x,23,5,4,cream,1) end
  badge(24,31,18,9,"EF984D",2)
  box(24,29,14,2,"9D482A",1) box(28,30,3,4,"FFDE7B",1)
 elseif i==4 then
  for _,s in {-1,1} do
   badge(24+s*13,21,6,9,cream,3,s*24)
   badge(24+s*5,14,6.5,10,cream,3,s*10)
  end
  badge(24,31,21,13,cream,7)
  dot(24,28,14,cream)
  box(24,29,7,7,"FC9169",2,45)
 elseif i==5 then
  for pass=1,2 do
   local pad=pass==1 and 4 or 0
   local color=pass==1 and edge or "FFD15A"
   for _,side in {-1,1} do box(24+side*11,24,6+pad,18+pad,color,1,side*20) end
   box(24,22,10+pad,18+pad,color,2)
   box(24,28,24+pad,10+pad,color,2)
  end
  badge(24,35,24,4,"FFAE36",1)
  box(24,26,6,6,"8B4AD8",1,45)
  for _,x in {10,24,38} do local y=x==24 and 12 or 16 dot(x,y,7,edge) dot(x,y,4,cream) end
 elseif i==6 then
  badge(24,28,27,20,"F44F67",3)
  for _,s in {-1,1} do badge(24+s*6,14,9,9,"FFE78F",3,45) dot(24+s*6,14,4,"BD4249") end
  badge(24,21,32,7,"FF8090",2)
  box(24,28,6,20,"FFDA69",1)
  box(24,21,6,6,cream,1)
 elseif i==7 then
  for _,s in {-1,1} do
   badge(24+s*11,30,12,10,"91D4FF",5)
   badge(24+s*11,19,9,9,"91D4FF",5)
  end
  badge(24,32,18,12,cream,6)
  badge(24,17,13,13,cream,7)
 elseif i==8 then
  badge(24,22,30,22,cream,7)
  box(17,33,10,10,edge,1,45)
  box(17,31,7,8,cream,1,45)
  box(24,23,10,10,"F34A68",1,45)
  dot(21,20,8,"F34A68") dot(27,20,8,"F34A68")
 elseif i==9 then
  for pass=1,2 do
   local m=pass==1 and 4 or 0
   local c=pass==1 and edge or "E4F3FA"
   for k=0,3 do box(24,24,8+m,32+m,c,2,45*k) end
   dot(24,24,24+m,c)
  end
  dot(24,24,15,edge) dot(24,24,9,"6D869D")
 end
 return root
end

local function button(parent,title,x,y,w,h,fn,c)
 local b=round(mk('TextButton',parent,{Text=title,Font=Enum.Font.GothamBold,TextSize=15,TextColor3=white,BackgroundColor3=c or blue,Size=dim(w,h),Position=dim(x,y),AutoButtonColor=false}),11)
 b.Activated:Connect(fn)
 b.MouseEnter:Connect(function() ease(b,.18,{BackgroundColor3=(c or blue):Lerp(white,.17)}) end)
 b.MouseLeave:Connect(function() ease(b,.19,{BackgroundColor3=c or blue}) end)
 return b
end
local gui=mk('ScreenGui',pl:WaitForChild('PlayerGui'),{Name='AURUM',ResetOnSpawn=false,DisplayOrder=8,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local view=panel(gui,dim(0,0),scale(1,1),dark,1)
local scaler=mk('UIScale',view)
local function sizeUI()
 local s=math.clamp(math.min((cam.ViewportSize.Y-62)/652,cam.ViewportSize.X/890),.41,1.25)
 scaler.Scale=s;view.Size=scale(1/s,1/s)
end
sizeUI();cam:GetPropertyChangedSignal('ViewportSize'):Connect(sizeUI)
local notice=round(panel(view,scale(.5,.86),dim(390,46),ink,.06),16,gold)
notice.AnchorPoint=half;notice.Visible=false;notice.ZIndex=10
local msg=text(notice,'',dim(4,0),UDim2.new(1,-8,1,0),15)
local seq=0
local function toast(s)
 seq+=1;local id=seq;msg.Text=s;notice.Visible=true
 task.delay(3,function() if seq==id then notice.Visible=false end end)
end
local function music(name,vol,part)
 local s=mk('Sound',part or game.SoundService,{Name=name,SoundId='rbxasset://AurumLobby1/'..name..'.wav',Looped=true,Volume=vol,RollOffMinDistance=23,RollOffMaxDistance=120,RollOffMode=Enum.RollOffMode.LinearSquare})
 s:Play();return s
end
-- DTC Flow begin
local bg = Instance.new("Sound")
do
    local mine = game.PlaceId == 101836088541822
    local fallback = mine and "rbxassetid://133730264955113" or "rbxassetid://126287597408414"
    local tracks = {
        "19_Soft_Ascent_Clear.ogg",
        "20_Riverwalk_Clear.ogg",
        "22_Golden_Hour_Clear.ogg",
        "23_Open_Miles_Clear.ogg",
    }
    local remote = mine and {} or {}
    local studio = game:GetService("RunService"):IsStudio()
    bg.Name = "DTCFlow"
    bg.Volume = mine and .20 or .50
    bg.Parent = game:GetService("SoundService")
    -- Keep the same Sound so the lobby volume and teleport tweens survive transitions.
    task.spawn(function()
        local function play(id, index)
            bg:Stop()
            bg.Looped = false
            bg.SoundId = id
            local untilTime = os.clock()+6
            while bg.Parent and not bg.IsLoaded and os.clock()<untilTime do task.wait(.1) end
            if not bg.Parent or not bg.IsLoaded then return false end
            bg.TimePosition = 0
            bg:SetAttribute("TrackIndex",index)
            local ended = false
            local connection = bg.Ended:Connect(function() ended=true end)
            bg:Play()
            local deadline = os.clock()+math.max(bg.TimeLength,65)+8
            repeat task.wait(.08) until ended or not bg.Parent or os.clock()>deadline
                or (bg.TimeLength>0 and bg.TimePosition>=bg.TimeLength-.12)
            connection:Disconnect()
            return ended or bg.TimePosition>=bg.TimeLength-.12
        end
        while bg.Parent do
            local played = false
            for i,file in ipairs(tracks) do
                if not bg.Parent then return end
                local ok = remote[i] and play("rbxassetid://"..remote[i],i)
                if not ok and studio then ok=play("rbxasset://sounds/DTCFlow/"..file,i) end
                if ok then played=true end
            end
            if not played and bg.Parent then
                bg:Stop()
                bg.SoundId=fallback
                bg.Looped=true
                bg:SetAttribute("TrackIndex",0)
                bg:Play()
                return
            end
        end
    end)
end
-- DTC Flow end
local function marker(pos)
 return mk('Part',world,{Name='Mist',Transparency=1,Anchored=true,CanCollide=false,CanQuery=false,CanTouch=false,Size=V(.1,.1,.1),Position=pos})
end
local spray=music('Spray',.5,marker(V(-130,5,106)))
 local function mixSpray()
  script:SetAttribute("SfxAmbient",spray.Volume)
  if script:GetAttribute("SfxEnabled") and spray.IsPlaying then spray:Stop() end
 end
 spray:GetPropertyChangedSignal("Volume"):Connect(mixSpray)
 script:GetAttributeChangedSignal("SfxEnabled"):Connect(mixSpray)
 mixSpray()
local names={Quick='빠른 입장',Party='파티 입장',Browse='서버 선택',Clears='클리어',Rebirth='환생',Wealth='보유 자산',Support='후원 금액',Playtime='플레이 시간',Shop='장비 상점',Daily='출석 보상',Club='커뮤니티',Fountain='황금 분수',Hall='명예의 전당'}
local entries={Quick=V(0,1,-129),Party=V(99,1,-104),Browse=V(-99,1,-104),Shop=V(99.35,3,0),Daily=workspace.Aurum.Rewards.Calendar:GetAttribute("DailyEntry"),Club=workspace.Aurum.Rewards.Vault:GetAttribute("ClubEntry"),Fountain=V(-91,4.415,0),Hall=V(-113,2,0)}
local terminals={Quick=true,Party=true,Browse=true}
local function tag(obj,title,c,w,h,d)
 local b=mk('BillboardGui',obj,{Size=scale(w,h),MaxDistance=d,LightInfluence=0,AlwaysOnTop=false})
 local f=round(panel(b,dim(0,0),scale(1,1),ink,.11),10)
 local txt=text(f,title,scale(.04,.09),scale(.92,.82),17,c);txt.TextScaled=true
 return b
end
local categories={'Clears','Rebirth','Wealth','Support','Playtime'}
local lists={}
local function scores(key)
 local result={}
 for _,user in P:GetPlayers() do
  local stats=user:FindFirstChild("leaderstats")
  local obj=stats and (stats:FindFirstChild(key) or stats:FindFirstChild(names[key]))
  local value=obj and (obj:IsA("IntValue") or obj:IsA("NumberValue")) and obj.Value or user:GetAttribute(key)
  if key=="Playtime" and value==nil and user:GetAttribute("JoinedAt") then
   value=math.max(0,math.floor(workspace:GetServerTimeNow()-user:GetAttribute("JoinedAt")))
  end
  if typeof(value)=="number" then table.insert(result,{user=user,value=value}) end
 end
 table.sort(result,function(a,b)
  if a.value==b.value then return a.user.UserId<b.user.UserId end
  return a.value>b.value
 end)
 return result
end
local function fill(list,rows)
 for j,item in ipairs(list) do
  local r=rows[j]
  item[1].Text=r and r.user.DisplayName or "—"
  item[1].TextColor3=r and (r.user==pl and hex("65eed8") or white) or light
  item[2].Text=r and (list.key=="Playtime" and string.format("%d:%02d:%02d",math.floor(r.value/3600),math.floor(r.value/60)%60,r.value%60) or tostring(r.value)) or ""
 end
end
local accents={Clears="FFCA75",Rebirth="78EDFF",Wealth="FF9AE4",Support="65FFCA",Playtime="FFE591"}
local function rankings(parent,key,wall)
 local h=wall and 100 or 44
 local sc=mk("ScrollingFrame",parent,{Name="Top30_"..key,Active=true,ScrollingDirection=Enum.ScrollingDirection.Y,
  Position=wall and dim(0,0) or dim(23,117),Size=wall and scale(1,1) or dim(390,220),
  CanvasSize=dim(0,30*h),BackgroundColor3=ink,BorderSizePixel=0,ScrollBarThickness=wall and 16 or 8,
  ScrollBarImageColor3=gold,ElasticBehavior=Enum.ElasticBehavior.Never,ClipsDescendants=true})
 local list={key=key}
 for j=1,30 do
  local band=panel(sc,dim(0,(j-1)*h),UDim2.new(1,-sc.ScrollBarThickness,0,h-2),j%2==0 and dark or ink)
  if wall then
   panel(band,dim(10,14),dim(11,70),hex(accents[key]))
  end
  local function cell(str,x,w,c)
   local lbl=text(band,str,scale(x,.1),scale(w,.8),wall and 43 or 17,c)
   lbl.TextWrapped=false;lbl.TextTruncate=Enum.TextTruncate.AtEnd
   return lbl
  end
  cell(string.format("%02d",j),wall and .03 or 0,.16,({gold,light,hex("efab82")})[j] or white)
  local who=cell("",.18,.49,white)
  who.TextXAlignment=Enum.TextXAlignment.Left
  local amount=cell("",.68,.30,gold)
  amount.TextXAlignment=Enum.TextXAlignment.Right
  list[j]={who,amount}
 end
 lists[sc]=list
 sc.Destroying:Connect(function() lists[sc]=nil end)
 fill(list,scores(key))
 return sc
end
for i,key in ipairs(categories) do
 local base=world.Signs:WaitForChild("Rank"..(i-1).."0")
 local face=mk("Part",world,{Name="Scroll_"..key,Anchored=true,CanCollide=false,CanTouch=false,CanQuery=true,Transparency=1,
  Size=V(16.65,23.4,.05),CFrame=base.CFrame*CF(-.3552,-10.764,.23)})
 local surface=mk("SurfaceGui",pl.PlayerGui,{Name="Ranks_"..key,Adornee=face,Face=Enum.NormalId.Back,Active=true,
  LightInfluence=0,ResetOnSpawn=false,SizingMode=Enum.SurfaceGuiSizingMode.FixedSize,CanvasSize=Vector2.new(712,1000)})
 rankings(surface,key,true)
end
task.spawn(function()
 while gui.Parent do
  task.wait(1)
  local cache={}
  for sc,list in pairs(lists) do
   if sc.Parent then
    cache[list.key]=cache[list.key] or scores(list.key)
    fill(list,cache[list.key])
   end
  end
 end
end)
for _,p in world.Signs:GetChildren() do
 local n=p.Name
 if n:sub(1,4)=='Rank' then continue end
 if terminals[n] then
  p.Position+=V(0,1,0)
  tag(p,names[n],p.Color,18,4.3,172)
 else
  local gui0=mk('SurfaceGui',p,{Face=Enum.NormalId.Back,LightInfluence=0,PixelsPerStud=48,SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud})
  local str=names[n] or n
  local lb=text(gui0,str,scale(.06,.08),scale(.88,.84),16,p.Color);lb.TextScaled=true
 end
end
for n,pos in pairs(entries) do
 if not terminals[n] then tag(marker((n=="Club" and V(-entries.Daily.X,entries.Daily.Y,entries.Daily.Z) or pos)+V(n=='Shop' and -24.8 or 0,n=='Hall' and 29 or n=='Shop' and 25 or 21,0)),names[n],gold,14,3.28,94) end
end
local busy=false
local function avatar(p,c)
 local h=c:WaitForChild("Head",12);if not h then return end
 local b=mk("BillboardGui",h,{Name="AurumTitle",Size=dim(200,49),StudsOffset=V(0,2.54,0),MaxDistance=73})
 local t=text(b,p.DisplayName,dim(0,22),dim(200,25),16)
 t.TextStrokeTransparency=.21
 local top=text(b,'',dim(0,2),dim(200,20),13,gold);top.TextStrokeTransparency=.21;top.RichText=true
 local function refresh() top.Text=p:GetAttribute("AurumTitle") or "" end
 refresh();p:GetAttributeChangedSignal('AurumTitle'):Connect(refresh)
 if p==pl then
  local root=c:WaitForChild('HumanoidRootPart',10)
  task.wait(.22)
  if root and not busy then cam.CFrame=CF(root.Position+V(0,8,17),root.Position+V(0,3,0)) end
 end
end
local function watch(p)
 p.CharacterAdded:Connect(function(c) avatar(p,c) end)
 if p.Character then task.spawn(avatar,p,p.Character) end
end
P.PlayerAdded:Connect(watch);for _,p in P:GetPlayers() do watch(p) end
local function sprint(b) net:FireServer('Run',b) end
inp.InputBegan:Connect(function(k,used) if not used and (k.KeyCode==Enum.KeyCode.LeftShift or k.KeyCode==Enum.KeyCode.RightShift) then sprint(true) end end)
inp.InputEnded:Connect(function(k) if k.KeyCode==Enum.KeyCode.LeftShift or k.KeyCode==Enum.KeyCode.RightShift then sprint(false) end end)
inp.WindowFocusReleased:Connect(function() sprint(false) end)
if mobile then
 local b=button(view,'달리기',0,0,82,57,function() end,teal)
 b.Position=UDim2.new(1,-125,.52,0)
 b.MouseButton1Down:Connect(function() sprint(true) end);b.MouseButton1Up:Connect(function() sprint(false) end);b.MouseLeave:Connect(function() sprint(false) end)
end
local menuNames={'일반 재화','공용 재화','인벤토리','펫 관리','칭호 관리','출석 보상','파티 관리','커뮤니티','설정'}
local menuKeys={'Coin','Gem','Inventory','Pets','Titles','Daily','Party','Club','Settings'}
local palette={'fff183','54faff','ffa633','ff815f','ad7afd','34dbc2','579dff','ff5779','839cb2'}
for j,n in ipairs(menuKeys) do if n~='Party' then names[n]=menuNames[j] end end
local wallet=panel(view,dim(14,8),dim(356,50),dark,1)
wallet.Name="DTCWalletBar"
do
 local labels={}
 local mirror=game:GetService("ReplicatedStorage"):WaitForChild("DTCWalletMirror",5)
 for j=1,2 do
  local coin=j==1
  local f=panel(wallet,dim((j-1)*183,0),dim(173,50),dark,1)
  f.Name=coin and "Personal" or "Shared"
  round(panel(f,dim(14,5),dim(159,46),hex("111D26"),.32),8)
  round(panel(f,dim(14,2),dim(159,46),hex("111D26")),8)
  round(panel(f,dim(16,4),dim(155,41),hex("233641")),6)
  mk("ImageLabel",f,{Name=coin and "Coin" or "SharedGem",Position=dim(-2,-2),Size=dim(54,54),BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit,Image=coin and "rbxassetid://120343933172177" or "rbxassetid://115528636421783"})
  text(f,coin and "기본 재화" or "공동 보석",dim(47,10),dim(75,27),14,hex(coin and "FFE1A2" or "E0CAFF")).Name="Label"
  panel(f,dim(124,14),dim(1,22),hex("536B72")).Name="Divider"
  local n=text(f,"…",dim(126,7),dim(41,34),21,hex("FFF9E9"))
  n.Name="Balance"
  n.TextWrapped=false
  n.TextScaled=true
  mk("UITextSizeConstraint",n,{MaxTextSize=21,MinTextSize=7})
  labels[j]=n
 end
 local function refresh(status,a,b)
  wallet:SetAttribute("SyncStatus",status)
  labels[1].Text=status=="ok" and tostring(a) or "—"
  labels[2].Text=status=="ok" and tostring(b) or "—"
 end
 if mirror then
  mirror.OnClientEvent:Connect(refresh)
  mirror:FireServer()
  task.delay(15,function() if not wallet:GetAttribute("SyncStatus") then refresh("timeout") end end)
 else refresh("offline") end
end
local open,close,launch
local dock=panel(view,UDim2.new(.5,0,1,-15),dim(502,mobile and 84 or 62),ink,.09)
dock.AnchorPoint=Vector2.new(.5,1);round(dock,21,hex('ceb27a'),1.6)
for j=3,9 do
 local color=hex(palette[j])
 local base=panel(dock,dim(41+70*(j-3),31),dim(51,50),dark,1);base.AnchorPoint=half
 local b=round(mk('TextButton',base,{BackgroundColor3=white,Text='',Size=scale(1,1),AutoButtonColor=false}),14,color:Lerp(white,.54),1.7)
 mk('UIGradient',b,{Color=ColorSequence.new(color:Lerp(white,.67),color:Lerp(ink,.3)),Rotation=90})
 if j==9 then b.Name='OpenSettings' end
 icon(b,j,dim(0,0),51)
 local sc=mk('UIScale',base);local tip=round(panel(base,dim(-19,-36),dim(90,27),ink,.04),9)
 tip.Visible=mobile
 if mobile then tip.Position=dim(-11,50);tip.Size=dim(74,24);tip.BackgroundTransparency=1 end
 text(tip,menuNames[j],dim(0,0),scale(1,1),mobile and 12 or 14,white)
 b.MouseEnter:Connect(function() if not mobile then tip.Visible=true;ease(sc,.19,{Scale=1.18}) end end)
 b.MouseLeave:Connect(function() if not mobile then tip.Visible=false;ease(sc,.17,{Scale=1}) end end)
 b.Activated:Connect(function() open(menuKeys[j]) end)
end
local active,frame,near,seen,rooms=nil,nil,nil,nil,{}
local mode,dest=1,false
local partyPage,partyTarget='list',nil
local lobbySettings=require(script.Parent:WaitForChild("DTCMineSettings"))
local function applyAmbient()
 spray.Volume=.5*(game.SoundService:GetAttribute("MineGainAmbient") or 1)
end
game.SoundService:GetAttributeChangedSignal("MineGainAmbient"):Connect(applyAmbient)
applyAmbient()
local club,award=false,0
local equipped={}
local function titleText()
 local bits={}
 for _,n in ipairs(equipped) do table.insert(bits,n=='REDONGAMES' and '<font color="#ff4439">[RED</font><font color="#151515">ONGAMES]</font>' or '['..n..']') end
 pl:SetAttribute('AurumTitle',table.concat(bits,' '))
end
local function grant(n)
 if not table.find(equipped,n) then if #equipped>=2 then table.remove(equipped,1) end;table.insert(equipped,n) end;titleText()
end
local gifts=game.ReplicatedStorage:WaitForChild("RewardAction")
local book=require(game.ReplicatedStorage:WaitForChild("RewardBook"))
local waiting,joinNeeded,failed=false,false,false
local function act(op)
 if waiting then return end
 waiting=true
 gifts:FireServer(op)
 task.delay(6,function()
  if waiting then waiting=false failed=true
   if active=="Daily" or active=="Club" then open(active,true) end
  end
 end)
end
local function restoreTitle()
 club=pl:GetAttribute("GiftClub")==true
 local idx=table.find(equipped,"REDONGAMES")
 if pl:GetAttribute("GiftWorn") and not idx then grant("REDONGAMES")
 elseif not pl:GetAttribute("GiftWorn") and idx then table.remove(equipped,idx) titleText() end
end
restoreTitle()
pl:GetAttributeChangedSignal("GiftWorn"):Connect(restoreTitle)
pl:GetAttributeChangedSignal("GiftClub"):Connect(restoreTitle)
gifts.OnClientEvent:Connect(function(msg)
 waiting=false failed=msg=="error"
 if msg=="join" then joinNeeded=true
 elseif msg=="daily" or msg=="club" then
  script:SetAttribute(msg=="daily" and "SfxClaim" or "SfxClub",os.clock())
  toast(msg=="daily" and "출석 선물을 받았어요!" or "가입 선물과 칭호를 받았어요!")
 elseif failed then toast("저장소 연결을 확인해 주세요") end
 task.defer(function()
  restoreTitle()
  if active=="Daily" or active=="Club" or active=="Titles" then open(active,true) end
 end)
end)
local function giftWindow(key)
 local daily=key=="Daily"
 local ready=pl:GetAttribute("GiftReady")
 local count=pl:GetAttribute("GiftDays") or 0
 local today=pl:GetAttribute("GiftLast")==book.day()
 local taken=today and (count-1)%7+1 or count%7
 local owned=pl:GetAttribute("GiftClub")
 local worn=pl:GetAttribute("GiftWorn")
 local navy,cream,muted=hex("243451"),hex("FFFAEC"),hex("56647E")
 local accent=daily and hex("FFC95B") or hex("FFA9BC")
 local fill=daily and hex("FFE5A3") or hex("FFDBE3")
 frame.Name=key.."Gifts"
 frame.BackgroundColor3=cream frame.BackgroundTransparency=0
 frame.UIStroke.Color=navy frame.UIStroke.Thickness=4
 round(panel(frame,dim(0,0),dim(436,69),accent),20)
 panel(frame,dim(0,39),dim(436,30),accent)
 panel(frame,dim(0,67),dim(436,3),navy)
 icon(frame,daily and 6 or 8,dim(11,7),53)
 text(frame,daily and "출석 선물" or "커뮤니티 선물",dim(64,6),dim(308,55),27,navy)
 local x=button(frame,"×",378,11,44,43,close,hex("F65368"))
 x.TextSize=32
 mk("UIStroke",x,{Color=navy,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
 local function image(parent,i,x,y,size)
  if i<=2 then
   mk("ImageLabel",parent,{Position=dim(x,y),Size=dim(size,size),BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit,Image=i==1 and "rbxassetid://120343933172177" or "rbxassetid://115528636421783"})
  else icon(parent,i,dim(x,y),size) end
 end
 local function tile(x,y,w,h,index,amount,caption,takenNow,selected)
  local c=takenNow and hex("DBF5E6") or selected and fill or white
  local card=round(panel(frame,dim(x,y),dim(w,h),c),12,selected and navy or hex("D5CFBF"),selected and 3 or 1.5)
  text(card,caption,dim(0,2),dim(w,22),15,navy)
  local size=h-45
  image(card,index,(w-size)/2,22,size)
  text(card,amount,dim(0,h-25),dim(w,24),index==8 and 13 or 17,navy)
  if takenNow then
   local check=round(panel(card,dim(w-21,-5),dim(26,26),hex("129973")),13,white,2)
   text(check,"✓",dim(0,0),dim(26,26),18,white)
  end
 end
 if daily then
  for i,reward in book.Days do
   local coin=reward[1]>0
   local selected=ready and not today and i==taken+1
   tile(i<=4 and 20+(i-1)*101 or 70+(i-5)*101,i<=4 and 86 or 191,93,94,coin and 1 or 2,
    coin and string.format("%d,000",reward[1]/1000) or "×"..reward[2],selected and "오늘" or i.."일차",i<=taken,selected)
  end
 else
  text(frame,"REDONGAMES",dim(0,82),dim(436,38),26,navy)
  text(frame,"커뮤니티에 가입하면 한 번 받을 수 있어요",dim(0,119),dim(436,27),16,muted)
  for i,name in {"코인","보석","전용 칭호"} do
   tile(21+(i-1)*134,157,126,123,i==3 and 8 or i,({"10,000","×5","REDONGAMES"})[i],name,owned,i==3)
  end
 end
 local note=run:IsStudio() and "Studio 테스트용 · 종료하면 초기화돼요" or failed and "연결하지 못했어요. 다시 시도해 주세요" or daily and today and "한국 시간 자정에 다시 만나요!" or "코인과 보석은 다음 채굴장 입장 때 지급돼요"
 text(frame,note,dim(6,291),dim(424,28),15,muted)
 local title=waiting and "확인 중…" or not ready and "다시 불러오기" or daily and (today and "오늘 출석 완료" or "오늘 선물 받기") or owned and (worn and "칭호 벗기" or "칭호 착용하기") or joinNeeded and "가입하고 선물 받기" or "가입 확인하고 받기"
 local disabled=waiting or daily and today
 round(panel(frame,dim(24,332),dim(388,49),navy),14)
 local btn=button(frame,title,24,327,388,49,function()
  if disabled or waiting then return end
  if not ready then act("load")
  elseif daily then act("daily")
  elseif owned then act(worn and "remove" or "wear")
  elseif joinNeeded then
   local ok,res=pcall(function() return game.GroupService:PromptJoinAsync(book.Group) end)
   if not ok then toast("REDONGAMES 가입 후 다시 확인해 주세요") joinNeeded=false
   elseif res.Name=="Joined" or res.Name=="AlreadyMember" then joinNeeded=false act("club")
   else toast("가입 완료 후 다시 확인해 주세요") end
  else act("club") end
  if frame and active==key then open(key,true) end
 end,disabled and hex("D6E4E6") or hex("67E5BF"))
 btn.TextColor3=navy btn.TextSize=21
 mk("UIStroke",btn,{Color=navy,Thickness=2.5,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
 if joinNeeded and not owned and not daily then
  text(frame,"이미 가입했다면 다시 확인",dim(0,381),dim(436,15),12,muted)
  local re=mk("TextButton",frame,{BackgroundTransparency=1,Text="",Size=dim(290,22),Position=dim(73,376)})
  re.Activated:Connect(function() joinNeeded=false act("club") open(key,true) end)
 end
end
local function row(title,y,c,fs) return text(frame,title,dim(25,y),dim(386,36),fs or 16,c or light) end
local function btn(title,y,fn,c) return button(frame,title,24,y,388,44,fn,c or teal) end
local function entry(y,ph)
 return round(mk("TextBox",frame,{PlaceholderText=ph,Text="",TextSize=15,Font=Enum.Font.GothamBold,TextColor3=white,BackgroundColor3=ink,Position=dim(24,y),Size=dim(249,41),ClearTextOnFocus=false}),10)
end
close=function()
 if frame then frame:Destroy();frame=nil end
 active=nil
 task.defer(function() if not active then script:SetAttribute("SfxView",nil) end end)
end
local pendingView
local function send(key)
 if busy then return end
 pendingView={cam.CFrame,cam.Focus,cam.FieldOfView,os.clock()}
 net:FireServer('Enter',key)
end
local supportTiers = {
 {min=1, count=3, height=2.5, kinds=1, tint="FFD983"},
 {min=10, title="SUPPORTER", count=4, height=3, kinds=1, tint="FFC958"},
 {min=100, title="BRONZE", count=5, height=3.5, kinds=2, tint="FFAE73"},
 {min=500, title="SILVER", count=6, height=4, kinds=2, tint="A6E9FF"},
 {min=1000, title="GOLD", count=8, height=4.5, kinds=3, tint="FFD24A"},
 {min=5000, title="DIAMOND", count=10, height=5, kinds=3, tint="66FFF6"},
 {min=10000, title="LEGEND", count=12, height=5.5, kinds=3, tint="BD76FF"},
}
local function supportTier(total)
 for i=#supportTiers,1,-1 do
  if total>=supportTiers[i].min then return supportTiers[i] end
 end
end
local function supportGlyph(parent,kind)
 local gui=mk("BillboardGui",parent,{Name="Reward",Size=scale(1,1),AlwaysOnTop=false,LightInfluence=0,MaxDistance=160})
 if kind<3 then
  local glyph=icon(gui,kind,dim(0,0),48)
  glyph.Size=scale(1,1)
  return glyph
 end
 -- Built-in Robux glyph, kept white against the colored fountain.
 return mk("TextLabel",gui,{Name="Robux",BackgroundTransparency=1,Size=scale(1,1),
  Font=Enum.Font.GothamBold,Text=utf8.char(0xE002),TextScaled=true,
  TextColor3=Color3.new(1,1,1),TextStrokeColor3=hex("263453"),TextStrokeTransparency=.68})
end
-- One local loop per player. Reuse the icons for the entire tier.
local activeSupport
local function showSupport(tier)
 if activeSupport and activeSupport.tier==tier then
  activeSupport.stars:Emit(4)
  return
 end
 local fountain=world:FindFirstChild("RoyalFountain")
 local crown=fountain and fountain:FindFirstChild("Crown")
 if not crown then return end
 if activeSupport then
  activeSupport.connection:Disconnect()
  activeSupport.folder:Destroy()
 end
 local folder=mk("Folder",fountain,{Name="SupportPreview"})
 local center=crown:GetPivot().Position
 local start=center+V(0,1.15,0)
 local function anchor(name,position)
  local p=marker(position)
  p.Name=name
  p.Parent=folder
  p.CastShadow=false
  return p
 end
 local hue=hex(tier.tint)
 local source=anchor("CrownAura",center)
 source.Size=V(6,2.6,6)
 local glow=mk("BillboardGui",source,{Name="Halo",Size=scale(13,12),LightInfluence=0,MaxDistance=160})
 local halo=mk("ImageLabel",glow,{BackgroundTransparency=1,Size=scale(1,1),
  Image="rbxasset://textures/glow.png",ImageColor3=hue,ImageTransparency=.64})
 local key=NumberSequenceKeypoint.new
 local stars=mk("ParticleEmitter",source,{Name="CrownSparkles",Texture="rbxasset://textures/particles/sparkles_main.dds",
  Color=ColorSequence.new(hue,hex("FFFCE7")),Rate=7+tier.count*1.6,
  Lifetime=NumberRange.new(1.15,1.85),Speed=NumberRange.new(1.1,2.3),
  SpreadAngle=Vector2.new(24,24),LightInfluence=0,LightEmission=.76,Brightness=2,
  RotSpeed=NumberRange.new(-35,35),Rotation=NumberRange.new(-30,30),
  Size=NumberSequence.new({key(0,0),key(.25,1.16),key(.52,.2),key(.71,.55),key(1,0)}),
  Transparency=NumberSequence.new({key(0,1),key(.25,.06),key(.7,.18),key(1,1)})})
 stars:Emit(5)
 local power=math.clamp((tier.count-3)/9,0,1)
 local goldLight=hex("FFCE55")
 local ice=hex("5EF6FF")
 local colors={goldLight,hue,if tier.count>=8 then ice else hue}
 local function point(pos)
  return mk("Attachment",source,{Position=pos})
 end
 local function beam(a,b,color,width,tip,fade)
  return mk("Beam",source,{Attachment0=a,Attachment1=b,Width0=width,Width1=tip,
   Color=ColorSequence.new(color,hex("FFFCDF")),Transparency=fade,FaceCamera=true,
   LightEmission=.42,LightInfluence=0,Brightness=1.35,Segments=12})
 end
 local function radial(angle,r,y) return V(math.cos(angle)*r,y,math.sin(angle)*r) end
 local pool=fountain.Pool.Position.Y+1.21-center.Y
 local lights={}
 local shafts={}
 local doubleRing=tier.count>=8
 local function ring(radius,y,color)
  local points={}
  for i=1,8 do
   local a=i*math.pi/4
   points[i]=point(radial(a,radius,y))
   points[i].Axis=radial(a+math.pi/2,1,0)
  end
  for i,a in points do
   local arc=beam(a,points[i%8+1],color,.062,.062,NumberSequence.new(.23))
   arc.CurveSize0=radius*.2652
   arc.CurveSize1=arc.CurveSize0
  end
 end
 ring(10.45,pool+.14,hue)
 if doubleRing then ring(9.85,pool+.17,goldLight) end
 local shaftCount=6+math.floor(power*6)
 for i=1,shaftCount do
  local a=(i-.5)*2*math.pi/shaftCount
  local base=radial(a,10.15,pool+.15)
  local top=point(base+V(0,4,0))
  local fade=NumberSequence.new({key(0,.25),key(.18,.52),key(.62,.86),key(1,1)})
  local ray=beam(point(base),top,colors[i%3+1],.42+power*.5,.12,fade)
  shafts[i]={top=top,base=base,angle=a,ray=ray}
 end
 mk("Highlight",folder,{Name="CrownRim",Adornee=crown,DepthMode=Enum.HighlightDepthMode.Occluded,
  FillColor=goldLight,OutlineColor=hex("FFF4B2"),FillTransparency=.8,OutlineTransparency=.1})
 mk("PointLight",source,{Color=hue,Range=10+power*5,Brightness=.65+power,Shadows=false})
 local sparks=stars:Clone()
 sparks.Name="PoolGlints"
 local bed=anchor("SparklingWater",center+V(0,pool+.15,0))
 bed.Size=V(15,.1,15)
 sparks.Color=ColorSequence.new(goldLight,hue)
 sparks.Speed=NumberRange.new(1.8,4+power*3)
 sparks.Rate=7+power*18
 sparks.Parent=bed
 local count=if power>.7 then 6 elseif power>.25 then 4 else 2
 for i=1,count do
  local color=colors[(i-1)%3+1]
  local p=anchor("Comet",center)
  p.Size=V(.21,.21,.21)
  p.Shape=Enum.PartType.Ball
  p.Material=Enum.Material.Neon
  p.Color=color
  p.Transparency=.06
  local width=.16+.22*power
  local a=mk("Attachment",p,{Position=V(0,width/2,0)})
  local b=mk("Attachment",p,{Position=V(0,-width/2,0)})
  local tail=mk("Trail",p,{Attachment0=a,Attachment1=b,FaceCamera=true,
   Color=ColorSequence.new(hex("FFFEE9"),color),LightEmission=.57,Brightness=1.45,
   Lifetime=.72+.42*power,MinLength=.015,WidthScale=NumberSequence.new(1,0),
   Transparency=NumberSequence.new(.06,1)})
  local flash=mk("BillboardGui",p,{Size=scale(1.65,1.65),LightInfluence=0,MaxDistance=160})
  mk("ImageLabel",flash,{BackgroundTransparency=1,Size=scale(1,1),ImageColor3=color,
   Image="rbxasset://textures/particles/sparkles_main.dds"})
  lights[i]={p=p,tail=tail}
 end
 -- A rotating sunburst behind the crown, with an open center for its silhouette.
 local wheel
 if tier.count>=6 then
  local span=10+power*5
  local sun=mk("BillboardGui",source,{Name="Sunburst",Size=scale(span,span),StudsOffset=V(0,0,-1.8),
   LightInfluence=0,MaxDistance=160,AlwaysOnTop=false})
  wheel=mk("Frame",sun,{Size=scale(1,1),BackgroundTransparency=1})
  local function disk(r,color,thick)
   local circle=mk("Frame",wheel,{Size=scale(r,r),Position=scale(.5,.5),AnchorPoint=half,BackgroundTransparency=1})
   mk("UICorner",circle,{CornerRadius=UDim.new(.5,0)})
   mk("UIStroke",circle,{Color=color,Thickness=thick,Transparency=.22})
  end
  disk(.61,goldLight,1.7)
  if tier.count>=10 then disk(.66,hex("FFF2AD"),1) end
  local spokes=if tier.count>=10 then 24 else 12
  for i=1,spokes do
   local a=2*math.pi*i/spokes
   local big=i%3==0
   local length=if big then .148 else .082
   local color=if big then hex("FFF4B0") else hue
   local function loc(r) return scale(.5+math.sin(a)*r,.5-math.cos(a)*r) end
   local ray=mk("Frame",wheel,{Position=loc(.325+length/2),AnchorPoint=half,BorderSizePixel=0,
    Rotation=math.deg(a),Size=scale(big and .016 or .009,length),BackgroundColor3=color})
   mk("UIGradient",ray,{Rotation=90,Transparency=NumberSequence.new({key(0,1),key(.78,.08),key(1,.32)})})
   if big then
    local star=mk("Frame",wheel,{Position=loc(.39),Size=scale(.043,.043),Rotation=45+math.deg(a),
     BackgroundColor3=color,BorderSizePixel=0,AnchorPoint=half})
    mk("UIStroke",star,{Thickness=1.3,Color=goldLight})
    mk("ImageLabel",wheel,{Position=loc(.39),AnchorPoint=half,BackgroundTransparency=1,Size=scale(.18,.18),
     Image="rbxasset://textures/glow.png",ImageColor3=goldLight,ImageTransparency=.18})
   end
  end
 end
 local function shimmer(t)
  if wheel then wheel.Rotation=(t*11)%360 end
  for i,v in shafts do
   local wave=.5+.5*math.cos(2*t+v.angle*3)
   v.top.Position=v.base+radial(v.angle,1.15,3+(3+7*power)*wave)
   v.ray.Width0=(.42+power*.65)*(.68+.45*wave)
  end
  for i,v in lights do
   local upper=i%2==0
   local a=(if upper then t*1.6 else -t*1.22)+2*math.pi*i/count
   local y=if upper then .2+1.6*math.sin(2*a+t*.5) else -5+1.85*math.cos(2*a)
   local radius=if upper then 4.1+.5*math.sin(t+a) else 7.35+.5*math.cos(t+a)
   v.p.Position=center+radial(a,radius,y)
  end
 end
 shimmer(0)
 local items={}
 local radiusHeight=start.Y-(fountain.Pool.Position.Y+1.21)
 local rng=Random.new()
 local angle=rng:NextNumber(0,math.pi*2)
 local function launch(item)
  angle=(angle+2.39996)%(2*math.pi)
  local radius=rng:NextNumber(7.6,9.7)
  item.delta=V(math.cos(angle)*radius,0,math.sin(angle)*radius)
  item.height=tier.height*rng:NextNumber(.75,1)
  item.up=math.sqrt(item.height/12)
  item.life=item.up+math.sqrt((item.height+radiusHeight)/12)
  item.size=rng:NextNumber(.84,1.08)
 end
 for k=1,tier.count do
  local kind=(k-1)%tier.kinds+1
  local p=anchor("Currency",start)
  local glyph=supportGlyph(p,kind)
  glyph.Parent.Enabled=false
  local item={p=p,g=glyph,kind=kind}
  launch(item)
  item.t=-(k-1)*item.life/tier.count
  items[k]=item
 end
 local state={folder=folder,tier=tier,stars=stars}
 activeSupport=state
 local clock=0
 state.connection=run.Heartbeat:Connect(function(dt)
  if not folder.Parent then state.connection:Disconnect() activeSupport=nil return end
  local camera=workspace.CurrentCamera
  local visible=camera~=nil and (camera.CFrame.Position-center).Magnitude<160
  if stars.Enabled~=visible then
   stars.Enabled=visible
   sparks.Enabled=visible
   for _,v in lights do v.tail.Enabled=visible end
  end
  if not visible then return end
  clock+=dt
  shimmer(clock)
  halo.ImageTransparency=.44+.12*math.cos(clock*2.6)
  for _,item in items do
   item.t+=dt
   if item.t>=item.life then
    item.t=math.min(item.t-item.life,.05)
    launch(item)
   end
   local t=item.t
   if t<0 then continue end
   local u=t/item.life
   local s=math.min(1,u*8,(1-u)*5)*item.size
   local gui=item.g.Parent
   gui.Enabled=true
   gui.Size=scale(s,s)
   item.g.Rotation=(item.kind==3 and 14 or 0)+math.sin(u*math.pi*2)*17
   item.p.Position=start+item.delta*u+V(0,12*t*(2*item.up-t),0)
  end
 end)
end
local supportRemote=game.ReplicatedStorage:WaitForChild("LobbySupportNotice")
local announceSupport = (function()
 local card=round(panel(view,UDim2.new(.5,0,0,-80),dim(490,46),ink,.03),18,gold,1.8)
 card.Name="SupportAnnouncement"
 card.AnchorPoint=Vector2.new(.5,0)
 card.Visible=false
 card.ZIndex=20
 local portrait=round(mk("ImageLabel",card,{Name="Headshot",Size=dim(36,36),Position=dim(7,5),
  BackgroundColor3=hex("294767"),BorderSizePixel=0,
  Image="rbxthumb://type=AvatarHeadShot&id="..pl.UserId.."&w=150&h=150"}),21,gold,1.4)
 local label=text(card,"",dim(52,3),UDim2.new(1,-65,1,-6),17,white)
 label.Name="Message"
 label.TextScaled=true
 label.RichText=true
 mk("UITextSizeConstraint",label,{MaxTextSize=17,MinTextSize=10})
 local function target()
  -- Keep clear of the wallet on narrower screens.
  local width=view.AbsoluteSize.X/scaler.Scale
  return UDim2.new(.5,math.max(0,590-width/2),0,6)
 end
 view:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
  if card.Visible then card.Position=target() end
 end)
 local queue={}
 local showing=false
 local function display(userId,displayName,amount,preview)
  portrait.Image="rbxthumb://type=AvatarHeadShot&id="..userId.."&w=150&h=150"
  local name=displayName:gsub("&","&amp;"):gsub("<","&lt;"):gsub(">","&gt;")
  local prefix=preview and '<font color="#BDD9E9">[미리보기] </font>' or ''
  label.Text=prefix..'<font color="#91EDFF">'..name..'</font>님이 <font color="#FFD36C">'..amount..'로벅스</font>를 후원하였습니다!'
  local pos=target()
  card.Position=pos-UDim2.fromOffset(0,74)
  card.Visible=true
  ease(card,.32,{Position=pos})
  task.wait(5)
  ease(card,.26,{Position=pos-UDim2.fromOffset(0,74)})
  task.wait(.28)
  card.Visible=false
 end
 return function(userId,name,amount,preview)
  if preview and #queue>=3 then return end
  table.insert(queue,{userId,name,amount,preview})
  if showing then return end
  showing=true
  repeat display(table.unpack(table.remove(queue,1))) until #queue==0
  showing=false
 end
end)()
local market=game:GetService("MarketplaceService")
local pending
local totalLabel
local function syncSupport()
 local value=pl:GetAttribute("Support")
 if not value then return end
 if totalLabel and totalLabel.Parent then totalLabel.Text="내 누적 후원    "..value.." R$" end
 if value<=award then return end
 award=value
 local tier=supportTier(value)
 if tier.title then grant(tier.title) end
 showSupport(tier)
end
pl:GetAttributeChangedSignal("Support"):Connect(syncSupport)
task.defer(syncSupport)
supportRemote.OnClientEvent:Connect(function(userId,name,amount,preview,total)
 if userId~=pl.UserId and type(total)=="number" then showSupport(supportTier(total)) end
 announceSupport(userId,name,amount,preview)
end)
market.PromptProductPurchaseFinished:Connect(function(uid,id)
 if uid==pl.UserId and pending==id then pending=nil end
end)
local function promptSupport(price)
 if pending then return end
 local id=supportRemote:GetAttribute("Product"..price)
 if not id then toast("후원 상품을 준비 중입니다") return end
 pending=id
 script:SetAttribute("SfxPrompt",os.clock())
 local ok=pcall(function()
  local info=market:GetProductInfoAsync(id,Enum.InfoType.Product)
  assert(info.IsForSale and info.PriceInRobux==price)
  market:PromptProductPurchase(pl,id)
 end)
 if ok then close() else pending=nil toast("상품 가격 또는 판매 상태를 확인할 수 없어요") end
end
do
 local skin=require(game.ReplicatedStorage:WaitForChild("MineUITheme"))
 local function rebirthLauncher(button,player,tag)
 local skin=require(game.ReplicatedStorage:WaitForChild("MineUITheme"))
 local rules=require(game.ReplicatedStorage:WaitForChild("CoreRebirth"))
 skin.hex(button,24,22,30,"FFBA60","AF4D26")
 skin.hex(button,24,22,17,"FF993A","FFED97")
 local function refresh()
  local n=player:GetAttribute(tag)
  local rank=rules.rank(n)
  local title=button:FindFirstChild("Rank")
  if title then
   title.Text=n and rank[2] or "등급 · 보상"
   title.TextColor3=Color3.fromHex(n and rank[3] or "FFD48D")
   button.Count.Text=n and ("환생  ·  "..n.."회") or "환생"
  end
 end
 local conn=player:GetAttributeChangedSignal(tag):Connect(refresh)
 button.Destroying:Once(function()conn:Disconnect()end)
 refresh()
end
 local b=mk("TextButton",view,{Name="OpenRebirth",Text="",Position=dim(20,67),Size=dim(154,44),BackgroundTransparency=1,AutoButtonColor=false})
 local plate=round(panel(b,dim(0,0),dim(154,44),white),13)
 skin.plate(plate,"FFC070")
 skin.hover(b,plate,"FFC070")
 text(b,"환생",dim(39,2),dim(110,22),17,white).Name="Count"
 text(b,"",dim(39,23),dim(110,17),13,white).Name="Rank"
 rebirthLauncher(b,pl,"Rebirth")
 b.Activated:Connect(function()
  if busy then return end
  close()
  pl.PlayerGui:SetAttribute("OpenRebirth",true)
 end)
 pl.PlayerGui:GetAttributeChangedSignal("RebirthTravel"):Connect(function()
  if pl.PlayerGui:GetAttribute("RebirthTravel") then
   pl.PlayerGui:SetAttribute("RebirthTravel",false)
   open("Quick")
  end
 end)
end
open=function(key,refresh)
 if busy then return end
 if active==key and not refresh then close();return end
 if key=="Party" and not refresh then
  partyPage,partyTarget,mode,dest="list",nil,1,false
  net:FireServer("Sync")
 end
 close();active=key
 script:SetAttribute("SfxView",key)
 if key=='Settings' then frame=lobbySettings.mount(gui,wallet,close) return end
 local side=key=='Inventory' or key=='Pets' or key=='Titles'
 local pos=side and UDim2.new(1,-241,.46,0) or scale(.5,.46)
 frame=round(panel(view,pos,dim(436,396),dark,.018),23,gold,2)
 frame.AnchorPoint=half;frame.ZIndex=6
 if not refresh then
  frame.Position=pos+dim(side and 90 or 0,side and 0 or 22);ease(frame,.24,{Position=pos})
 end
 if key=="Daily" or key=="Club" then giftWindow(key) return end
 local header=text(frame,key=='Party' and '파티 관리' or names[key],dim(24,10),dim(311,48),24,white);header.TextXAlignment=Enum.TextXAlignment.Left
 button(frame,'×',373,14,40,36,close,blue)
 panel(frame,dim(23,64),dim(390,2),gold,.66)
 if key=='Party' then
  frame.Name="PartyPanel"
  local mine,target
  for _,r in rooms do
   if r.mine then mine=r end
   if r.id==partyTarget then target=r end
  end
  local function page(name,id)
   partyPage,partyTarget=name,id
   open("Party",true)
  end
  local function caption(parent,title,x,y,w,h,fs,c)
   local l=text(parent,title,dim(x,y),dim(w,h),fs,c)
   l.TextWrapped=false
   l.TextTruncate=Enum.TextTruncate.AtEnd
   l.TextXAlignment=Enum.TextXAlignment.Left
   return l
  end
  if mine then
   partyPage,partyTarget="list",nil
   header.Text="내 파티    "..#mine.users.." / 4"
   row((mine.mode==2 and "친구 전용" or "공개")..(mine.protected and "  ·  비밀번호 설정됨" or "").."  ·  "..(mine.private and "전용 채굴장" or "공개 채굴장"),71,gold,14)
   for i=1,4 do
    local strip=round(panel(frame,dim(24,115+(i-1)*44),dim(388,38),ink,.15),9)
    caption(strip,mine.users[i] or "모집 중",14,0,276,38,16,mine.users[i] and white or light)
    text(strip,i==1 and "파티장" or mine.users[i] and "파티원" or "—",dim(296,0),dim(84,38),14,i==1 and gold or light)
   end
   button(frame,"나가기",24,326,110,45,function() net:FireServer("Leave") end,blue)
   if mine.leader==pl.UserId and not mine.boarding then
    button(frame,"함께 출발하기",145,326,267,45,function() send("Party") end,teal)
   else
    text(frame,mine.boarding and "탑승 준비 중" or "파티장의 출발을 기다리는 중",dim(144,326),dim(268,45),15,light)
   end
  elseif partyPage=="create" or target then
   local creating=partyPage=="create"
   header.Text=creating and "파티 만들기" or "비밀번호 입력"
   if creating then
    local function choice(y,titles,selected,set)
     local buttons={}
     local function refresh()
      for i,b in buttons do
       b.Text=(i==selected and "✓  " or "")..titles[i]
       b.TextColor3=i==selected and gold or light
      end
     end
     for i,title in titles do
      buttons[i]=button(frame,title,24+(i-1)*199,y,189,40,function() selected=i set(i) refresh() end,blue)
     end
     refresh()
    end
    choice(84,{"누구나 참가","친구만 참가"},mode,function(i) mode=i end)
    choice(134,{"공개 채굴장","전용 채굴장"},dest and 2 or 1,function(i) dest=i==2 end)
   else
    caption(frame,target.owner.."님의 파티",26,90,380,40,20,gold)
    row("파티원  "..#target.users.." / 4     ·     "..(target.private and "전용 채굴장" or "공개 채굴장"),136,light,15)
   end
   caption(frame,creating and "비밀번호  ·  선택 사항" or "파티 비밀번호",26,188,380,32,16,white)
   local field=entry(226,"숫자 4~8자리")
   field.Name="PartyPassword"
   field.Size=dim(388,44)
   field.TextTransparency=1
   field.PlaceholderText=""
   local mask=text(frame,"숫자 4~8자리",dim(24,226),dim(388,44),16,light)
   mask.ZIndex=field.ZIndex+1
   field:GetPropertyChangedSignal("Text"):Connect(function()
    local digits=field.Text:gsub("%D",""):sub(1,8)
    if digits~=field.Text then field.Text=digits end
    mask.Text=digits=="" and "숫자 4~8자리" or string.rep("● ",#digits)
   end)
   row(creating and "비워 두면 비밀번호 없이 참가할 수 있어요." or "파티장이 설정한 숫자를 입력하세요.",274,light,14)
   local function submit()
    local pin=field.Text
    if #pin<4 and not (creating and pin=="") then toast("숫자 4~8자리를 입력해 주세요.") return end
    if creating then net:FireServer("New",mode,dest,pin)
    else net:FireServer("Join",target.id,pin) end
    field.Text=""
   end
   field.FocusLost:Connect(function(enter) if enter then submit() end end)
   button(frame,"목록",24,326,110,45,function() page("list") end,blue)
   button(frame,creating and "파티 만들기" or "참가하기",145,326,267,45,submit,teal)
  else
   partyPage,partyTarget="list",nil
   header.Text="파티 입장"
   caption(frame,"현재 로비의 파티  "..#rooms,26,75,295,34,16,gold)
   text(frame,"최대 4명",dim(320,75),dim(92,34),14,light)
   local scroll=mk("ScrollingFrame",frame,{Name="PartyList",Position=dim(24,115),Size=dim(390,198),CanvasSize=dim(0,#rooms*66),BackgroundTransparency=1,ScrollBarThickness=4,BorderSizePixel=0})
   for j,r in rooms do
    local card=round(panel(scroll,dim(0,(j-1)*66),dim(382,60),ink,.09),11)
    caption(card,r.owner,12,4,190,27,16,white)
    caption(card,#r.users.."/4",207,4,50,27,15,gold)
    caption(card,(r.mode==2 and "친구만" or "공개")..(r.protected and " · 비밀번호" or "").." · "..(r.private and "전용 채굴장" or "공개 채굴장"),12,30,256,24,13,light)
    if r.boarding or #r.users>=4 then
     text(card,r.boarding and "출발 중" or "가득 참",dim(275,9),dim(96,42),14,light)
    else
     button(card,"참가",275,9,96,42,function()
      if r.protected then page("join",r.id) else net:FireServer("Join",r.id,"") end
     end,teal)
    end
   end
   if #rooms==0 then
    row("아직 만들어진 파티가 없어요.",172,white,17)
    row("첫 파티를 만들어 함께 출발해 보세요.",208,light,14)
   end
   btn("＋  파티 만들기",326,function() page("create") end)
  end
 elseif key=='Quick' or key=='Browse' then
  icon(frame,2,dim(169,82),98)
  row(key=='Quick' and '드릴을 타고 채굴장으로 출발해요' or '공개 채굴장에 자동으로 연결해요',184,white,19)
  row('채굴장   ·   부지 4곳',228,gold)
  row('도착하면 빈 부지를 선택해 주세요',268,light,14)
  btn('채굴장으로 출발',322,function() send(key) end)
 elseif key=='Fountain' then
  local ready=supportRemote:GetAttribute("Product5")~=nil
  local studio=game:GetService("RunService"):IsStudio()
  row(not ready and "후원 상품 준비 중" or studio and "Studio 테스트  ·  실제 결제 없음" or "후원 금액을 선택해 주세요",76,gold)
  for i,q in {5,10,50,100,500,1000,5000,10000} do
   local enabled=supportRemote:GetAttribute("Product"..q)~=nil
   local b=button(frame,q..' R$',24+(i-1)%2*199,119+math.floor((i-1)/2)*48,189,40,function()
    if enabled then promptSupport(q) end
   end,enabled and teal or ink)
   b.Interactable=enabled
   if not enabled then b.TextColor3=light end
  end
  totalLabel=row("내 누적 후원 불러오는 중",313,gold,15)
  syncSupport()
  row(studio and "테스트 기록은 저장되지 않아요" or "일회성 후원  ·  게임 재화 지급 없음",347,light,13)
 elseif key=='Shop' then
  local pane=round(panel(frame,dim(20,82),dim(396,204),hex("183448")),16,hex("456378"),1)
  local seal=round(panel(pane,dim(164,16),dim(68,68),hex("102537")),34,gold,2)
  local shackle=round(panel(seal,dim(23,14),dim(22,25),gold),11)
  round(panel(shackle,dim(4,4),dim(14,19),hex("102537")),7)
  round(panel(seal,dim(17,31),dim(34,24),gold),5)
  round(panel(seal,dim(31,38),dim(6,11),ink),3)
  text(pane,"장비 상품 준비 중",dim(0,94),dim(396,34),23,white)
  text(pane,"로벅스로 구매할 수 있는 장비를 준비하고 있어요.",dim(12,135),dim(372,44),15,light)
  local locked=round(mk("TextButton",frame,{Name="PurchaseUnavailable",Text="구매 불가",Font=Enum.Font.BuilderSansBold,TextSize=18,TextColor3=light,BackgroundColor3=hex("33495B"),AutoButtonColor=false,Active=false,Interactable=false,Selectable=false,Position=dim(20,303),Size=dim(396,58)}),13)
 elseif key=='Inventory' then
  row('로비 장비 미리보기',78,gold)
  for _,v in world.Boutique:GetChildren() do
   if v.Name~='Display' or not v.PrimaryPart then continue end
   local idx=v:GetAttribute('ExhibitSlot')
   if not idx then continue end
   local x=23+(idx-1)*133
   local y=121
   local vp=round(mk('ViewportFrame',frame,{Position=dim(x,y),Size=dim(123,153),BackgroundColor3=blue,Ambient=Color3.new(.82,.82,.89),LightDirection=V(-1,-1,-1)}),12)
   local lens=mk('Camera',vp,{CFrame=CF(0,0,17.8),FieldOfView=53})
   vp.CurrentCamera=lens
   local center=v:GetPivot()
   for _,part in v:GetChildren() do
    if part:IsA('MeshPart') then
     local copy=part:Clone()
     copy.Transparency=0
     copy.CFrame=rot(.09,.27,.08)*center:ToObjectSpace(part.CFrame)
     copy.Parent=vp
    end
   end
   text(frame,({'천상 곡괭이','마그마 드릴','블랙홀 드릴'})[idx],dim(x,y+153),dim(123,38),14)
  end
  row('전시용  ·  구매 및 계정 저장은 연결 전이에요',325,light,14)
 elseif key=='Hall' then
  local selected,scroll
  local tabs={}
  local function selectTab(i)
   if scroll then scroll:Destroy() end
   if selected then tabs[selected].BackgroundColor3=blue end
   selected=i
   tabs[i].BackgroundColor3=teal
   scroll=rankings(frame,categories[i],false)
  end
  for i,label in ipairs({"클리어","환생","자산","후원","시간"}) do
   local tab=round(mk('TextButton',frame,{Text=label,Font=Enum.Font.GothamBold,TextSize=15,TextColor3=white,BackgroundColor3=blue,Size=dim(73,38),Position=dim(23+(i-1)*79,66)}),10)
   tabs[i]=tab
   tab.Activated:Connect(function() selectTab(i) end)
  end
  selectTab(1)
  row("현재 서버  ·  1–30위",345,light,14)
 elseif key=='Titles' then
  row('칭호 두 개까지 함께 착용할 수 있어요',85,gold)
  row(#equipped>0 and table.concat(equipped,'   +   ') or '착용 중인 칭호 없음',150,white,18)
  if club then btn('REDONGAMES 착용',210,function() act('wear') end) end
  btn('모두 해제',316,function() equipped={};titleText();if club then act('remove') end;open(key,true) end,blue)
 else
  icon(frame,4,dim(164,111),108)
  row('아직 함께하는 펫이 없어요',224,white,18)
  btn('표시 설정',316,function() open('Settings') end)
 end
end
local mini=round(panel(view,UDim2.new(.5,0,1,-124),dim(218,46),ink,.15),16,gold)
mini.AnchorPoint=half;mini.Visible=false
local action=button(mini,'',5,4,208,38,function() if near then open(near) end end,teal)
inp.InputBegan:Connect(function(k,used)
 if used or busy then return end
 if k.KeyCode==Enum.KeyCode.E and near then open(near) end
 if k.KeyCode==Enum.KeyCode.X and frame then close() end
end)

local function prepareQuarry(o)
 local group=world:FindFirstChild("QuarryMotion")
 if not group then return end
 local moving,stones={},{}
 for _,v in o:GetDescendants() do
  if v:IsA("BasePart") and (v.Name=="Diggerb" or v.Name=="Arm" or v.Name=="Boom" or v.Name=="Bucket") then
   moving[v]=v.CFrame
  end
 end
 for _,v in group:GetChildren() do if v:GetAttribute("RollSide") then stones[v]=v.CFrame end end
 local pivot=CF(164,33,-136)
 return function(time)
  local phase=time*1.05
  local swing=math.sin(phase)
  local lift=.006+.086*math.cos(phase)^2
  local delta=pivot*rot(0,.085*swing,-lift)*pivot:Inverse()
  for v,home in moving do if v.Parent then v.CFrame=delta*home end end
  for v,home in stones do if v.Parent then
   local sign=v:GetAttribute("RollSide")
   local contact=math.max(0,sign*swing)
   local lag=math.max(0,sign*math.sin(phase-.44))
   local follow=math.max(contact,lag)
   local roll=v:GetAttribute("Travel")*(contact*.65+follow*.35)
   v.CFrame=CF(0,roll*.16,sign*roll)*home*rot(sign*roll/(v.Size.Y*.56),0,0)
  end end
 end
end
local quarryStep

local motions,fixtures={},{}
for _,folder in world:GetChildren() do
 for _,o in folder:GetChildren() do
  if o:IsA('Model') and o.PrimaryPart and folder.Name~='Dive' then
   if o.Name=='Bulb' then
    for _,v in o:GetChildren() do if v:IsA('MeshPart') then table.insert(fixtures,v) end end
   else table.insert(motions,{o,o:GetPivot(),math.random()*6.28}) end
  end
 end
end
for _,m in world.Skyline:GetDescendants() do if m:IsA('MeshPart') and m.Name:find('Window') then table.insert(fixtures,m) end end
local function makeBasinSplashes()
 local fountain = world:WaitForChild("RoyalFountain")
 local pool = fountain:WaitForChild("Pool")
 local unit = fountain.BasinHoney0.Size.X/15.94
 -- Raise the surface just past the two static rings baked into the imported mesh.
 local center = pool.Position + Vector3.yAxis*(1.61*unit-pool.Size.X/2)
 local surface = marker(center-Vector3.yAxis*.03)
 surface.Name = "LowerWater"
 surface.Parent = fountain
 surface.Shape = Enum.PartType.Cylinder
 surface.Size = V(.06,13.99*unit,13.99*unit)
 surface.CFrame = CF(surface.Position)*rot(0,0,math.pi/2)
 surface.Color = fountain.BasinAzure0.Color
 surface.Material = Enum.Material.SmoothPlastic
 surface.CastShadow = false
 surface.Transparency = 0

 local sites = {}
 local rng = Random.new()
 for i=1,6 do
  -- Six stream ends from the Blender model, rotated into lobby space.
  local a = (i-.5)*math.pi/3
  local pos = center + V(math.cos(a),0,math.sin(a))*5.81*unit
  local anchor = marker(pos)
  anchor.Name = "Impact"..i
  anchor.Parent = fountain
  anchor.Size = V(3.2,.04,3.2)
  anchor.CastShadow = false
  local gui = mk("SurfaceGui",anchor,{Face=Enum.NormalId.Top,CanvasSize=Vector2.new(192,192),
   SizingMode=Enum.SurfaceGuiSizingMode.FixedSize,LightInfluence=0,AlwaysOnTop=false,MaxDistance=100})
  local ring = mk("Frame",gui,{BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5)})
  mk("UICorner",ring,{CornerRadius=UDim.new(.5,0)})
  local stroke = mk("UIStroke",ring,{Color=hex("baf6ff"),Thickness=2.6,Transparency=1})
  local site = {pos=pos,ring=ring,stroke=stroke,drops={},phase=rng:NextNumber(),duration=rng:NextNumber(.79,1.04)}
  for j=1,4 do
   local p = marker(pos)
   p.Name = "Droplet"
   p.Parent = anchor
   p.Shape = Enum.PartType.Ball
   p.Color = hex("c8faff")
   p.CastShadow = false
   site.drops[j] = {part=p,start=-1}
  end
  sites[i] = site
 end
 return function(t)
  local camera = workspace.CurrentCamera
  if not camera or (camera.CFrame.Position-center).Magnitude>105 then return end
  for _,site in sites do
   local f = (t/site.duration + site.phase)%1
   local size = .2+.68*f*(1.35-.35*f)
   site.ring.Size = UDim2.fromScale(size,size)
   site.stroke.Transparency = 1-.63*math.sin(math.pi*f)^.75
   for j,d in site.drops do
    if not d.life or t>=d.start+d.life then
     d.start = t + rng:NextNumber(.015,.14)
     d.life = rng:NextNumber(.32,.52)
     local a = rng:NextNumber(0,math.pi*2)
     d.travel = V(math.cos(a),0,math.sin(a))*rng:NextNumber(.56,1.12)
     local r = rng:NextNumber(.09,.17)
     d.part.Size = V(r,r*1.24,r)
    end
    local u = math.clamp((t-d.start)/d.life,0,1)
    d.part.Position = site.pos + d.travel*(.15+.85*u) + Vector3.yAxis*(10*d.life*d.life*u*(1-u))
    d.part.Transparency = 1-.83*math.min(1,u*7,(1-u)*5)
   end
  end
 end
end
local updateBasinSplashes
task.spawn(function() updateBasinSplashes = makeBasinSplashes() end)
local wasDark,t0,step,second=false,os.clock(),0,0
run.Heartbeat:Connect(function(dt)
 step+=dt;second+=dt
 if step<1/30 then return end
 step=0
 local t=os.clock()-t0
 if second>.17 then
  second=0
  local clock=(workspace.DistributedGameTime+361)%1200
  lt.ClockTime=clock<600 and 8+clock/75 or clock<840 and 16+(clock-600)/60 or (20+(clock-840)/30)%24
  local night=lt.ClockTime>17.7 or lt.ClockTime<6.7
  if night~=wasDark then
   wasDark=night
   for _,v in fixtures do v.Material=night and Enum.Material.Neon or Enum.Material.SmoothPlastic end
   for _,v in world.Luminaires:GetChildren() do if v.Name=='Lamp' then v.Light.Enabled=night end end
  end
  local char=pl.Character
  local root=char and char:FindFirstChild('HumanoidRootPart')
  if root and not busy then
   local nearest,dist=nil,math.huge
   for k,v in pairs(entries) do
    local d=(root.Position-v).Magnitude
    if d<(terminals[k] and 16 or k=='Shop' and 26 or 16) and d<dist then nearest=k;dist=d end
   end
   if nearest~=near then
    if near and terminals[near] and active==near then close() end
    near=nearest
    if near and terminals[near] and not active then open(near) end
   end
   mini.Visible=near~=nil and not active
   if near then action.Text=(mobile and '' or '[E]   ')..names[near] end
  end
 end
 for _,pair in ipairs(motions) do
  local o,c,k=table.unpack(pair)
  local n=o.Name
  if n=='Palm' then
   if (cam.CFrame.Position-c.Position).Magnitude<144 then o:PivotTo(c*rot(.019*math.sin(t*1.3+k),0,.021*math.sin(t*.94+k))) end
  elseif n=='Display' then o:PivotTo(c*CF(0,math.sin(t*1.55+k)*.44,0)*rot(0,t*.52,0))
  elseif n=='World' then o:PivotTo(c*rot(0,t*math.pi/16,0))
  elseif n=='Orbit' then o:PivotTo(c*rot(0,t*.23,0))
  elseif n=='Birds' then o:PivotTo(CF(117*math.cos(t*.119),77+6*math.sin(t*.58),-104*math.sin(t*.119))*rot(.08,t*.119,0))
  elseif n=='Train' then o:PivotTo(CF(224-((t*10.6+278)%448),53.52,-166))
  elseif n=='Digger' then quarryStep=quarryStep or prepareQuarry(o) if quarryStep then quarryStep(t) end end
 end
 if updateBasinSplashes then updateBasinSplashes(t) end
end)
local curtain=mk('ScreenGui',pl.PlayerGui,{Name='Transfer',DisplayOrder=99,IgnoreGuiInset=true,ResetOnSpawn=false,Enabled=false})
local black=panel(curtain,dim(0,0),scale(1,1),Color3.new(),1)
local jewel=icon(black,2,scale(.5,.42),116);jewel.AnchorPoint=half
local tip=text(black,'채굴한 광물은 내 부지의 자원 판매점에서 팔 수 있어요.',scale(.1,.57),scale(.8,.14),18,Color3.new(1,1,1))
local status=text(black,"채굴장에 연결 중…",scale(.1,.51),scale(.8,.07),21,gold)
status.Name="MineStatus"
local restore,oldfov,clone,connection,originalVolume
local function connecting()
 black.BackgroundTransparency=0
 status.Visible=true tip.Visible=true jewel.Visible=true
 if not originalVolume then
  originalVolume=bg.Volume
  ease(bg,.52,{Volume=0})
 end
end
local flightId=0
local function home(message)
 if not busy then return end
 status.Visible=false tip.Visible=false jewel.Visible=false
 if originalVolume then ease(bg,.38,{Volume=originalVolume}) originalVolume=nil end
 if connection then connection:Disconnect();connection=nil end
 if clone then clone:Destroy();clone=nil end
 if restore then restore() end
 cam.CameraType=Enum.CameraType.Custom;cam.FieldOfView=oldfov or 70
 if pl.Character then cam.CameraSubject=pl.Character:FindFirstChildOfClass('Humanoid') end
 gui.Enabled=true
 restore=nil
 local flight=flightId
 if message then toast(message) end
 black.BackgroundTransparency=0
 task.delay(.09,function()
  if flightId~=flight then return end
  ease(black,.4,{BackgroundTransparency=1})
  task.wait(.41)
  curtain.Enabled=false busy=false
 end)
end
launch=function()
 if busy then return end
 flightId+=1
 local flight=flightId
 busy=true status.Visible=false gui.Enabled=false curtain.Enabled=true tip.Visible=false jewel.Visible=false
 black.BackgroundTransparency=0
 local startCF,startFocus=cam.CFrame,cam.Focus
 oldfov=cam.FieldOfView
 if pendingView and os.clock()-pendingView[4]<2 then
  startCF,startFocus,oldfov=pendingView[1],pendingView[2],pendingView[3]
 end
 pendingView=nil
 restore=function() cam.CFrame=startCF cam.Focus=startFocus end
 cam.CameraType=Enum.CameraType.Scriptable
 clone=Instance.new("Folder") clone.Name="DescentPreview" clone.Parent=workspace
 local ok,tickScene=pcall(function()
  return require(script.DrillDescent)(world.Dive,pl.Character,clone,cam,black)
 end)
 task.delay(36,function()
  if flight==flightId and busy then home("연결 시간이 초과됐어요. 다시 시도해 주세요.") end
 end)
 if not ok then warn(tickScene) connecting() return end
 local zero=os.clock()
 connection=run.RenderStepped:Connect(function()
  local t=math.min(os.clock()-zero,12.47)
  local success,err=pcall(tickScene,t)
  if not success or t>=12.46 then
   connection:Disconnect() connection=nil
   if not success then warn(err) end
   connecting()
  end
 end)
end
net.OnClientEvent:Connect(function(kind,data)
 if kind=="Rooms" then
  rooms=data
  if active=="Party" then
   local mine,available=false,false
   for _,r in rooms do
    if r.mine then mine=true end
    if r.id==partyTarget and not r.boarding and #r.users<4 then available=true end
   end
   if mine or partyPage=="list" or (partyPage=="join" and not available) then
    if not mine and partyPage=="join" then partyPage,partyTarget="list",nil toast("더 이상 참가할 수 없는 파티예요.") end
    open("Party",true)
   end
  end
 elseif kind=='Launch' then launch()
 elseif kind=='Return' then home(data)
 else toast(data) end
end)
net:FireServer('Sync')
print('AURUM | HUD, portals and sky online')
