local U={}
local T=game:GetService("TweenService")
local input=game:GetService("UserInputService")
local rgb,at=Color3.fromHex,UDim2.fromOffset
local navy=rgb("101E36")
local white=rgb("FAFCFF")
local colors={
 Quick={"53EAC8","채굴장으로 바로 출발","arrow"},
 Party={"BFA2FF","파티 만들기 · 참가하기",7},
 Browse={"83C7FF","공개 채굴장 찾기","server"},
 Shop={"FFB969","프리미엄 장비 둘러보기",3},
 Daily={"FFCF61","오늘의 선물 확인하기",6},
 Club={"FF9FB6","가입 선물과 칭호 확인하기",8},
 Fountain={"FFE184","후원 금액과 기록 확인하기",1},
 Hall={"97BFFF","전체 서버 순위 보기","cup"},
 Fish={"61E4EF","연못 낚시","fish"},
 Inventory={"FFB969","",3},Pets={"8DE9CE","",4},Titles={"FFBC80","",5}
}
local function add(typ,p,props)
 local o=Instance.new(typ)
 for k,v in props do o[k]=v end
 o.Parent=p
 return o
end
local function radius(o,r)
 add("UICorner",o,{CornerRadius=UDim.new(0,r)})
 return o
end
local function border(o,c,w)
 return add("UIStroke",o,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=c,Thickness=w})
end
local function wash(o,a,b,rot)
 return add("UIGradient",o,{Color=ColorSequence.new(a,b),Rotation=rot or 90})
end
local function rect(p,x,y,w,h,c,r)
 return radius(add("Frame",p,{Position=at(x,y),Size=at(w,h),BackgroundColor3=c,BorderSizePixel=0}),r or 0)
end
local function txt(p,str,x,y,w,h,sz,c)
 return add("TextLabel",p,{Position=at(x,y),Size=at(w,h),BackgroundTransparency=1,Text=str,TextSize=sz,TextColor3=c,Font=Enum.Font.BuilderSansExtraBold,TextXAlignment=Enum.TextXAlignment.Left})
end
local function glide(o,props,t)
 T:Create(o,TweenInfo.new(t or .16,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),props):Play()
end
function U.color(key) return rgb((colors[key] or colors.Quick)[1]) end
local function emblem(host,key,icon,x,y,size)
 local color=U.color(key)
 local slot=rect(host,x,y,46,46,white,14)
 add("UIScale",slot,{Scale=size/46})
 wash(slot,color:Lerp(white,.36),color)
 local id=colors[key][3]
 if typeof(id)=="number" then icon(slot,id,at(3,3),40) return end
 local function bar(x0,y0,w,h,r,c)
  local f=rect(slot,x0-w/2,y0-h/2,w,h,c or navy,math.min(w,h)/2)
  f.Rotation=r or 0
 end
 if id=="arrow" then
  for i=0,1 do bar(17+i*11,18,17,5,45) bar(17+i*11,28,17,5,-45) end
 elseif id=="server" then
  for i=0,2 do bar(23,13+i*10,28,8) bar(14,13+i*10,4,4,0,color) end
 elseif id=="cup" then
  for _,a in {13,33} do border(rect(slot,a-5,13,10,11,color,5),navy,3) end
  rect(slot,14,10,18,17,navy,7) rect(slot,14,10,18,8,navy,2)
  bar(23,30,5,10) bar(23,35,18,4) bar(23,17,7,7,45,color)
 else
  bar(20,23,23,17) bar(33,20,12,5,-43) bar(33,26,12,5,43) bar(15,21,4,4,0,color)
 end
end
function U.header(frame,key,title,icon,close,button)
 local c=U.color(key)
 frame.BackgroundColor3=white
 wash(frame,rgb("1D3450"),rgb("0C192F"),72)
 frame.UIStroke.Color=c frame.UIStroke.Thickness=2
 local top=rect(frame,1,1,434,61,white,21)
 wash(top,c:Lerp(navy,.68),rgb("15253F"),0)
 emblem(top,key,icon,14,9,42)
 local label=txt(top,title,68,4,287,52,23,white)
 local x=button(top,"×",373,11,42,38,close,rgb("A83D56"))
 x.TextSize=26
 local rule=rect(frame,19,62,398,2,white,1)
 wash(rule,c,rgb("243856"),0)
 return label
end
function U.style(b,c)
 border(b,c:Lerp(white,.24),1).Transparency=.38
 wash(b,white,rgb("DADFEA"))
 local s=add("UIScale",b,{Scale=1})
 b.AnchorPoint=Vector2.new(.5,.5)
 b.Position+=UDim2.fromOffset(b.Size.X.Offset/2,b.Size.Y.Offset/2)
 b.InputBegan:Connect(function(i)
  if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then glide(s,{Scale=.96},.08) end
 end)
 b.InputEnded:Connect(function() glide(s,{Scale=1}) end)
end
function U.mount(gui,icon,activate)
 local root=add("Frame",gui,{Name="LobbyInteraction",BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,1),Size=at(326,78),Visible=false,ZIndex=5})
 local zoom=add("UIScale",root,{Scale=1})
 local function layout()
  local s=workspace.CurrentCamera.ViewportSize
  local scale=math.clamp(math.min((s.X-22)/326,s.Y/660),.78,1.16)
  zoom.Scale=scale
  root.Position=UDim2.new(.5,0,1,-math.floor(math.clamp(math.min((s.Y-62)/652,s.X/890),.41,1.25)*106+9))
 end
 layout()
 workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(layout)
 local shadow=rect(root,0,6,326,76,navy,21)
 shadow.BackgroundTransparency=.28
 local b=radius(add("TextButton",root,{Name="Use",Text="",AutoButtonColor=false,Size=at(326,76),BackgroundColor3=white,BorderSizePixel=0,Selectable=false}),21)
 local edge=border(b,white,2)
 local bg=wash(b,navy,navy,12)
 local lane=rect(b,0,0,326,76,navy,21)
 lane.BackgroundTransparency=1
 local title=txt(lane,"",76,10,180,30,21,white)
 local hint=txt(lane,"",77,40,182,23,14,rgb("C6DAEC"))
 local keycap=rect(lane,264,17,46,43,white,12)
 local cap=rect(lane,264,14,46,42,white,12)
 local keyText=txt(cap,"E",0,0,46,42,22,navy)
 keyText.TextXAlignment=Enum.TextXAlignment.Center
 local glyph=rect(lane,13,14,48,48,white,12)
 glyph.BackgroundTransparency=1
 local function keyMode()
  local device=input.PreferredInput
  keyText.Text=if device==Enum.PreferredInput.Touch then "탭" elseif device==Enum.PreferredInput.Gamepad then "X" else "E"
 end
 keyMode()
 input:GetPropertyChangedSignal("PreferredInput"):Connect(keyMode)
 b.MouseEnter:Connect(function() glide(cap,{Position=at(264,11)}) end)
 b.MouseLeave:Connect(function() glide(cap,{Position=at(264,14)}) end)
 local fish,current,zone,caption,hidden
 local function paint()
  local key=if fish then "Fish" else zone
  if hidden or not key then root.Visible=false current=nil return end
  if key==current and not fish then return end
  title.Text=if fish then fish.ActionText else caption
  if key==current then return end
  current=key
  local color=U.color(key)
  glyph:ClearAllChildren()
  emblem(glyph,key,icon,0,0,48)
  hint.Text=colors[key][2]
  cap.BackgroundColor3=color keycap.BackgroundColor3=color:Lerp(navy,.5)
  edge.Color=color
  bg.Color=ColorSequence.new(navy:Lerp(color,.17),rgb("0B182D"))
  root.Visible=true
  b.Position=at(0,9)
  glide(b,{Position=at(0,0)},.22)
 end
 input.InputBegan:Connect(function(k,used)
  if not used and k.KeyCode==Enum.KeyCode.ButtonX and root.Visible and not fish then activate() end
 end)
 local function trigger()
  if not root.Visible then return end
  if fish then fish:InputHoldBegin() fish:InputHoldEnd() else activate() end
 end
 b.Activated:Connect(trigger)
 local seen={}
 local function register(p)
  if p.Name~="Borrow" or seen[p] or not p:IsA("ProximityPrompt") or not p:FindFirstAncestor("JettyFishing") then return end
  seen[p]=true
  p.Style=Enum.ProximityPromptStyle.Custom
  p.PromptShown:Connect(function() fish=p paint() end)
  local function clear() if fish==p then fish=nil paint() end end
  p.PromptHidden:Connect(clear)
  p:GetPropertyChangedSignal("ActionText"):Connect(function() if fish==p then paint() end end)
  p.Destroying:Connect(function() clear() seen[p]=nil end)
 end
 workspace.DescendantAdded:Connect(register)
 local stand=workspace:FindFirstChild("JettyFishing")
 if stand then for _,p in stand:GetDescendants() do register(p) end end
 return function(k,name,hide)
  zone=k caption=name hidden=hide
  paint()
 end
end
return U
