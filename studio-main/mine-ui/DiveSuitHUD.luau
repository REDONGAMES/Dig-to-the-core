local rs=game:GetService("ReplicatedStorage")
local player=game.Players.LocalPlayer
local rails=require(rs.ToolCatalog).tracks[4]
local tween=game:GetService("TweenService")
local C=Color3.fromHex
local off=UDim2.fromOffset
return function(canvas,w,h,y,compact,portrait,remote,rect,text,obj)
 local ch=player.Character
 if not ch then return end
 local card=rect(canvas,0,0,314,66)
 card.Name="OuterCoreSuit"
 card.AnchorPoint=Vector2.new(.5,1)
 card.Visible=false
 card.ZIndex=4
 local bottom=compact and h-8 or y-12
 local size=math.min(compact and .88 or 1,(w-20)/314)
 card.Position=off(w/2,bottom)
 local scale=obj("UIScale",card,{Scale=size})
 local function stroke(p,c,t,alpha)
  return obj("UIStroke",p,{Color=C(c),Thickness=t,Transparency=alpha or 0})
 end
 local function gradient(p,a,b,r)
  return obj("UIGradient",p,{Color=ColorSequence.new(C(a),C(b)),Rotation=r or 90})
 end
 local function label(p,s,x,top,width,height,n,c)
  local l=text(p,s,x,top,width,height,n,c)
  l.TextScaled=true
  obj("UITextSizeConstraint",l,{MaxTextSize=n})
  return l
 end
 rect(card,0,4,314,66,"030C1C",16,0,.48)
 local face=rect(card,0,0,314,66,"FFFFFF",16)
 gradient(face,"183F55","0C182B",21)
 local outline=stroke(face,"68BCD9",1.4,.18)
 local tile=rect(face,8,7,52,52,"071728",13)
 stroke(tile,"597C8B",1,.4)
 -- Pressurised helmet with a glass visor, air hose and collar.
 rect(tile,12,37,28,9,"8099AD",4)
 rect(tile,9,8,34,34,"BFDAE7",16)
 rect(tile,6,21,40,11,"728DA6",4)
 rect(tile,11,12,30,27,"0A2335",13)
 local glass=rect(tile,14,15,24,20,"FFFFFF",10)
 gradient(glass,"62E8FA","156196",64)
 rect(tile,18,18,11,3,"E4FFFF",2,-18,.15)
 rect(tile,19,32,14,8,"20364D",4)
 for i=0,2 do rect(tile,22+i*3,34,2,4,"80DBDF",1) end
 local led=rect(tile,40,7,8,8,"74DDFF",4)
 stroke(led,"071728",2)
 local title=label(face,"외핵 잠수복",70,7,107,25,19,"F1FAFF")
 title.TextXAlignment=Enum.TextXAlignment.Left
 local tag=rect(face,177,9,40,20,"0D1C31",7)
 local state=label(tag,"대기",1,0,38,20,12,"99E5FF")
 local note=label(face,"외핵에서 초당 1% 냉각",70,33,150,22,14,"B1DAE6")
 note.TextXAlignment=Enum.TextXAlignment.Left
 local key=obj("TextButton",face,{Name="SuitToggle",Position=off(227,9),Size=off(78,48),BackgroundTransparency=1,Text="",AutoButtonColor=false})
 rect(key,0,3,78,45,"061522",11)
 local fill=rect(key,0,0,78,45,"FFFFFF",11)
 local paint=gradient(fill,"B7FAFF","4ED3F9")
 stroke(fill,"FFFFFF",1,.6)
 local action=label(key,"착용",5,0,68,45,18,"09233C")
 local confirmUntil,waiting=0,0
 local function wearing() return ch:GetAttribute("DiveSuit")==true end
 local function holding()
  local t=ch:FindFirstChildOfClass("Tool")
  return t and t:GetAttribute("MasterDig") and table.find(rails,t:GetAttribute("GearId"))~=nil
 end
 local function refresh()
  if not card.Parent then return end
  local worn=wearing()
  local visible=player.Character==ch and player:GetAttribute("MineReady") and holding()
  if not visible then confirmUntil=0 card.Visible=false return end
  if not card.Visible then
   scale.Scale=size*.86
   tween:Create(scale,TweenInfo.new(.24,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=size}):Play()
   card.Visible=true
  end
  local on=worn and ch:GetAttribute("DiveShield")
  local cooling=on and ch:GetAttribute("DiveCooling")
  local confirm=on and os.clock()<confirmUntil
  local accent=confirm and "FFAE85" or on and "57F5BD" or worn and "91C5FF" or "74E2FF"
  outline.Color=C(accent)
  led.BackgroundColor3=C(accent)
  state.TextColor3=C(accent)
  state.Text=cooling and "냉각" or on and "보호" or worn and "착용" or "대기"
  note.Text=confirm and (cooling and "해제 시 냉각 중단" or "해제 시 액체 가열 증가")
   or cooling and "열기 초당 1% 감소"
   or on and "액체 보호 · 기본 열 적용"
   or worn and "외핵 진입 시 자동 냉각" or "외핵에서 초당 1% 냉각"
  paint.Color=ColorSequence.new(C(worn and (confirm and "FFDAB8" or "DBEBF5") or "BBFAFF"),C(worn and (confirm and "FF936B" or "92AEC6") or "52DCF7"))
  action.Text=os.clock()<waiting and "적용 중" or confirm and "해제 확인" or worn and "해제" or "착용"
 end
 key.Activated:Connect(function()
  if not card.Visible or os.clock()<waiting then return end
  if wearing() and ch:GetAttribute("DiveShield") and os.clock()>=confirmUntil then
   confirmUntil=os.clock()+2.5
   refresh()
   task.delay(2.55,refresh)
   return
  end
  confirmUntil=0
  waiting=os.clock()+1
  remote:FireServer("diveSuit",not wearing())
  refresh()
  task.delay(1.05,refresh)
 end)
 local links={}
 local function watch(signal,fn) table.insert(links,signal:Connect(fn)) end
 watch(ch:GetAttributeChangedSignal("DiveSuit"),function() waiting=0 confirmUntil=0 refresh() end)
 watch(ch:GetAttributeChangedSignal("DiveShield"),refresh)
 watch(ch:GetAttributeChangedSignal("DiveCooling"),refresh)
 watch(player:GetAttributeChangedSignal("MineReady"),refresh)
 local gear
 local function bind()
  if gear then gear:Disconnect() gear=nil end
  local t=ch:FindFirstChildOfClass("Tool")
  if t then gear=t:GetAttributeChangedSignal("GearId"):Connect(refresh) end
  refresh()
 end
 watch(ch.ChildAdded,bind)
 watch(ch.ChildRemoved,bind)
 card.Destroying:Once(function()
  if gear then gear:Disconnect() end
  for _,c in links do c:Disconnect() end
 end)
 bind()
end
