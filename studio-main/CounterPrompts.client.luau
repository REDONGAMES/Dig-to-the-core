-- DTC automatic terrain sales only v1
-- Counter prompts share the server's native keyboard, gamepad and range checks.
local service=game:GetService("ProximityPromptService")
local player=game.Players.LocalPlayer
local gui=player:WaitForChild("PlayerGui")
local tween=game:GetService("TweenService")
local themes={
 ToolWorkshop={"도구 상점","장비 구매 · 강화","FFBD54","CE6722"},
 UpgradeTree={"업그레이드","능력 강화","C8A2FF","8054DE"},
}
local active={}
local rgb=Color3.fromHex
local off=UDim2.fromOffset
local function box(parent,x,y,w,h,color,r,angle,kind)
 local a=Instance.new(kind or "Frame")
 a.Size=off(w,h)
 a.Position=off(x,y)
 a.BackgroundColor3=rgb(color)
 a.BorderSizePixel=0
 a.Rotation=angle or 0
 if r then
  local c=Instance.new("UICorner")
  c.CornerRadius=UDim.new(0,r)
  c.Parent=a
 end
 a.Parent=parent
 return a
end
local function label(p,x,y,w,h,str,size,color,left)
 local a=box(p,x,y,w,h,color,nil,nil,"TextLabel")
 a.BackgroundTransparency=1
 a.Text=str
 a.TextSize=size
 a.TextColor3=rgb(color)
 a.Font=Enum.Font.BuilderSansBold
 if left then a.TextXAlignment=Enum.TextXAlignment.Left end
 return a
end
local skin=require(game.ReplicatedStorage:WaitForChild("MineUITheme"))
local navy="0D1C32"
local C,V,F,U=rgb,Vector3.new,CFrame.new,off
local gold="FFD15C"
local function new(class,p,props)
 local o=Instance.new(class)
 for k,v in props do o[k]=v end
 o.Parent=p return o
end
local function viewport(parent,x,y,w,h)
 local v=new("ViewportFrame",parent,{Position=U(x,y),Size=U(w,h),Ambient=C("C5CDDF"),LightColor=C("FFF3DD"),LightDirection=V(-.55,-.85,-1),BackgroundTransparency=1,BorderSizePixel=0})
 v.CurrentCamera=new("Camera",v,{FieldOfView=20}) return v
end
local function emblem(p,kind,x,y,d)
 local v=viewport(p,x,y,d,d)
 local function part(pos,sz,color,rz,disc)
  local o=new("Part",v,{Anchored=true,Color=C(color),Size=sz,CFrame=pos*CFrame.Angles(0,0,math.rad(rz or 0))})
  if disc then o.Shape=Enum.PartType.Cylinder end
 end
 local rot=CFrame.Angles(0,math.pi/2,0)
 if kind=="pick" then
  for _,s in {-1,1} do
   local a=F(0,0,s*.15)*CFrame.Angles(0,0,-s*.73)
   part(a,V(.23,2.88,.24),"AF5525")
   part(a*F(0,-1,0),V(.27,.78,.27),"49304A")
   part(a*F(0,-1.36,0),V(.3,.12,.3),gold)
   for _,j in {-1,1} do
    part(a*F(j*.42,.98,0),V(.91,.31,.38),"E0F3FF",-j*12)
    part(a*F(j*.99,.73,0),V(.47,.17,.26),"AAC9E8",-j*36)
   end
   part(a*F(0,1,0),V(.49,.55,.51),"FFB624")
  end
 elseif kind=="cart" then
  for i=-2,2 do part(F(i*.43,.48+(.7-math.abs(i)*.25),0)*CFrame.Angles(.3,.6,0),V(.62,1,.6),({"844BDD","51D9FF","FFD447","44F4BD","44BBFF"})[i+3],-i*18) end
  part(F(0,-.13,0),V(2.55,1.29,1.55),"354F68")
  for _,h in {-.68,.41} do part(F(0,h,0),V(2.82,.2,1.72),"A9D6E1") end
  for _,s in {-1,1} do
   part(F(s*.8,-1,.7)*rot,V(.38,.83,.83),navy,0,true)
   part(F(s*.8,-1,.96)*rot,V(.16,.45,.45),"FFBC43",0,true)
   part(F(s*.83,-.09,.82),V(.17,1.05,.14),"FFC14D")
  end
 else
  for i=-1,1 do for j=1,(i==0 and 7 or i==-1 and 4 or 3) do
   part(F(i*.93,j*.32-1.4,i*.25)*CFrame.Angles(0,0,math.pi/2),V(.31,1.33,1.33),j%2==0 and "FFAB17" or "FFDE46",0,true)
  end end
 end
 v.CurrentCamera.CFrame=CFrame.lookAt(V(3,3,11.5),Vector3.zero)
end
local function icon(tile,id,c)
 if id=="UpgradeTree" then
  for _,y in {13,25} do
   box(tile,8,y,19,6,navy,3,-37)
   box(tile,21,y,19,6,navy,3,37)
  end
 else
  emblem(tile,id=="ToolWorkshop" and "pick" or "cart",-6,-6,60)
 end
end
local function hide(p)
 local b=active[p]
 if b then active[p]=nil;b:Destroy() end
end
local function petPrompt(p,input)
 local index=p:GetAttribute("MachineIndex")
 local spec=require(game.ReplicatedStorage.PetProgression).machines[index]
 if not spec or not p.Parent then return end
 hide(p)
 local accent=({"65FBD0","79DBFF","E4ACFF"})[index]
 local shade=({"168972","216DB7","923DD0"})[index]
 local screen=new("ScreenGui",gui,{Name="PetStationPrompt",DisplayOrder=9,ResetOnSpawn=false,IgnoreGuiInset=true})
 active[p]=screen
 local root=box(screen,0,0,334,98,navy)
 root.BackgroundTransparency=1 root.AnchorPoint=Vector2.new(.5,.5)
 local scale=Instance.new("UIScale",root)
 local function place()
  local sz=screen.AbsoluteSize
  root.Position=UDim2.fromScale(.5,sz.Y<500 and .39 or .63)
  scale.Scale=math.min(1.13,(sz.X-32)/334,math.max(.79,sz.Y/620))
 end
 place()
 screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
 local btn=box(root,4,16,326,86,"081327",17,nil,"TextButton")
 btn.Name="OpenPetRates" btn.Text="" btn.AutoButtonColor=false
 box(btn,156,77,14,14,accent,3,45)
 local body=box(btn,2,2,322,81,"FFFFFF",15)
 skin.fade(body,"233A58","081225",65)
 skin.edge(body,accent,1.8,.08)
 local tile=box(body,11,10,60,60,"FFFFFF",17)
 skin.fade(tile,accent,shade,58)
 skin.edge(tile,accent,1.5,.3)
 local egg=box(tile,9,9,42,42,"FFFFFF",21,-14)
 local shell=skin.fade(egg,"FFFFFF",shade,90)
 shell.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,rgb("FFFFFF")),ColorSequenceKeypoint.new(.46,rgb("D3E6FF")),ColorSequenceKeypoint.new(.51,rgb(accent)),ColorSequenceKeypoint.new(1,rgb(shade))})
 skin.edge(egg,navy,2)
 box(egg,-1,18,44,5,navy,2)
 box(egg,7,5,11,4,"FFFFFF",2,-24)
 local lock=box(egg,12,12,18,18,navy,9)
 box(lock,4,7,10,7,accent,4)
 for j=0,2 do box(lock,3+4*j,4-math.abs(j%2),3,3,accent,2) end
 for _,k in {0,90} do box(tile,48,2,3,12,"FFF8CB",2,k) end
 local title=label(body,84,7,170,27,spec.name.." 펫 뽑기",21,"FFFFFF",true)
 title.Font=Enum.Font.BuilderSansExtraBold
 local coin=box(body,85,39,15,15,"F9A51D",9)
 skin.edge(coin,"FFDD73",1)
 box(coin,5,3,5,9,"FFEF9B",2)
 local digits=tostring(spec.price):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")
 local price=label(body,106,34,145,23,"1회  "..digits.." 코인",15,"FFD477",true)
 local function fit(o,size)
  o.TextScaled=true o.TextWrapped=false
  new("UITextSizeConstraint",o,{MaxTextSize=size})
 end
 fit(title,21)
 fit(price,15)
 local function balance()
  local http=game:GetService("HttpService")
  local ok,data=pcall(http.JSONDecode,http,player:GetAttribute("HUD16State") or "{}")
  local low=ok and data.Coins and require(game.ReplicatedStorage.ToolCatalog).cash.less(data.Coins,spec.price)
  price.TextColor3=rgb(low and "FF788B" or "FFD477")
 end
 balance()
 local changed=player:GetAttributeChangedSignal("HUD16State"):Connect(balance)
 fit(label(body,84,55,151,21,"확률표 열기  ›",15,accent,true),15)
 box(body,242,14,1,52,"445371")
 local base=box(body,258,16,48,50,shade,12)
 local key=box(base,0,0,48,45,"FFFFFF",11)
 skin.fade(key,"FFFFFF","CBDEEF",82)
 local str=if input==Enum.ProximityPromptInputType.Touch then "탭" elseif input==Enum.ProximityPromptInputType.Gamepad then p.GamepadKeyCode.Name:gsub("Button","") else p.KeyboardKeyCode.Name
 local letter=label(key,0,0,48,45,str,23,navy)
 letter.Font=Enum.Font.BuilderSansExtraBold
 local function press(down)
  key.Position=off(0,down and 4 or 0)
  key.BackgroundColor3=rgb(down and accent or "FFFFFF")
 end
 btn.MouseEnter:Connect(function() key.BackgroundColor3=rgb(accent) end)
 btn.MouseLeave:Connect(function() press(false) end)
 btn.MouseButton1Down:Connect(function() press(true) end)
 btn.Activated:Connect(function()
  press(false)
  if active[p]==screen and p.Enabled and screen.Enabled then p:InputHoldBegin() p:InputHoldEnd() end
 end)
 local hud=gui:FindFirstChild("FirstPlay16")
 local modal
 if hud then
  local function refresh() screen.Enabled=not hud:GetAttribute("Modal") end
  modal=hud:GetAttributeChangedSignal("Modal"):Connect(refresh)
  refresh()
 end
 local cleanup=p.Destroying:Once(function() hide(p) end)
 screen.Destroying:Once(function()
  changed:Disconnect() cleanup:Disconnect()
  if modal then modal:Disconnect() end
 end)
 tween:Create(btn,TweenInfo.new(.21,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Position=off(4,4)}):Play()
end
local function show(p,input)
 if p.Name=="OpenPets" and p.Style==Enum.ProximityPromptStyle.Custom then
  petPrompt(p,input)
  return
 end
 local t=themes[p.Name]
 if not t or not p.Parent or p.Style~=Enum.ProximityPromptStyle.Custom then return end
 hide(p)
 local screen=Instance.new("ScreenGui")
 screen.Name="Counter_"..p.Name
 screen.ResetOnSpawn=false
 screen.DisplayOrder=9
 local b=box(screen,0,0,262,94,navy)
 b.Name="Prompt"
 b.BackgroundTransparency=1
 b.AnchorPoint=Vector2.new(.5,.5)
 local function position()
  local s=screen.AbsoluteSize
  b.Position=UDim2.fromScale(.5,s.Y<505 and .41 or s.X<970 and .48 or .62)
 end
 screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(position)
 position()
 local btn=box(b,8,6,246,70,"091828",11,nil,"TextButton")
 btn.Name="Interact";btn.Text="";btn.AutoButtonColor=false
 box(btn,116,59,14,14,t[3],3,45)
 box(btn,1,1,244,65,t[3],10)
 local body=box(btn,3,3,240,61,navy,9)
 skin.plate(body,t[3])
 skin.hover(btn,body,t[3])
 for i=1,3 do box(btn,146+8*i,14,4,10,t[3],1,26).BackgroundTransparency=.18*i end
 local tile=box(btn,10,9,48,48,p.Name=="UpgradeTree" and t[3] or t[4],14)
 skin.edge(tile,t[3],1.5,.2)
 icon(tile,p.Name,t[3])
 label(btn,69,9,117,20,t[2],13,t[3],true)
 label(btn,68,26,119,32,t[1],20,"FFFFFF",true)
 local base=box(btn,190,11,45,46,t[4],11)
 local key=box(base,0,0,45,42,"F6FBFF",11)
 skin.edge(key,t[3],1,.25)
 skin.fade(key,"FFFFFF","C6E2F9")
 local touch=input==Enum.ProximityPromptInputType.Touch
 local gamepad=input==Enum.ProximityPromptInputType.Gamepad
 label(key,0,0,45,42,touch and "탭" or gamepad and "X" or p.KeyboardKeyCode.Name,touch and 17 or 23,navy)
 btn.MouseEnter:Connect(function() key.BackgroundColor3=rgb(t[3]) end)
 btn.MouseLeave:Connect(function() key.BackgroundColor3=rgb("F6FBFF");key.Position=off(0,0) end)
 btn.MouseButton1Down:Connect(function() key.Position=off(0,4) end)
 btn.Activated:Connect(function()
  key.Position=off(0,0)
  if active[p]==screen and p.Enabled then p:InputHoldBegin();p:InputHoldEnd() end
 end)
 local cleanup=p.Destroying:Once(function() hide(p) end)
 screen.Destroying:Once(function() cleanup:Disconnect() end)
 active[p]=screen
 btn.Position=off(8,13)
 screen.Parent=gui
 tween:Create(btn,TweenInfo.new(.16,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=off(8,6)}):Play()
end
service.PromptShown:Connect(show)
service.PromptHidden:Connect(hide)
