-- Confirm before changing away from a railgun. Only the server removes protection.
local player=game.Players.LocalPlayer
local tools=require(game.ReplicatedStorage.ToolCatalog)
local tween=game:GetService("TweenService")
local input=game:GetService("UserInputService")
local C=Color3.fromHex
local off=UDim2.fromOffset
local center=Vector2.new(.5,.5)
local function make(kind,parent,props)
 local x=Instance.new(kind)
 for k,v in props do x[k]=v end
 x.Parent=parent
 return x
end
local function block(parent,x,y,w,h,color,r,alpha,rot)
 local f=make("Frame",parent,{Position=off(x,y),Size=off(w,h),BackgroundColor3=C(color),BorderSizePixel=0,BackgroundTransparency=alpha or 0,Rotation=rot or 0})
 if r then make("UICorner",f,{CornerRadius=UDim.new(0,r)}) end
 return f
end
local function edge(f,c,a,t)
 return make("UIStroke",f,{Color=C(c),Transparency=a,Thickness=t or 1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
local function grad(f,a,b,rot)
 make("UIGradient",f,{Color=ColorSequence.new(C(a),C(b)),Rotation=rot or 90})
end
local function label(parent,x,y,w,h,s,n,c,align)
 local l=make("TextLabel",parent,{Position=off(x,y),Size=off(w,h),Text=s,TextColor3=C(c),TextScaled=true,
  Font=n>=18 and Enum.Font.BuilderSansExtraBold or Enum.Font.BuilderSansBold,BackgroundTransparency=1,
  TextXAlignment=align or Enum.TextXAlignment.Center})
 make("UITextSizeConstraint",l,{MaxTextSize=n})
 return l
end
local function animate(x,t,goal,style)
 tween:Create(x,TweenInfo.new(t,style or Enum.EasingStyle.Quad,Enum.EasingDirection.Out),goal):Play()
end
return function(ui,id,proceed,buy)
 if ui:FindFirstChild("RailgunWarning") then return end
 local ch=player.Character
 if not ch or not ch:GetAttribute("DiveSuit") or table.find(tools.tracks[4],id) then
  proceed()
  return
 end
 local site=player:GetAttribute("Site")
 local from=ui:GetAttribute("Modal")
 local marker="RailgunWarning"
 local panel=make("TextButton",ui,{Name=marker,Text="",Size=UDim2.fromScale(1,1),BackgroundColor3=C("060A16"),
  BackgroundTransparency=1,BorderSizePixel=0,AutoButtonColor=false,Active=true,Selectable=false,ZIndex=100})
 if not from then ui:SetAttribute("Modal",marker) end
 local W,H=484,358
 local host=block(panel,0,0,W,H,"101A2C",23)
 host.Name="Dialog"
 host.AnchorPoint=center
 host.Position=UDim2.fromScale(.5,.5)
 local function fit()
  local size=panel.AbsoluteSize
  return math.clamp(math.min((size.X-24)/W,(size.Y-18)/H),.3,1.18)
 end
 local scale=make("UIScale",host,{Scale=fit()*.91})
 animate(panel,.16,{BackgroundTransparency=.31})
 animate(scale,.25,{Scale=fit()},Enum.EasingStyle.Back)
 block(host,0,7,W,H,"040712",23,.47)
 local face=block(host,0,0,W,H,"FFFFFF",23)
 face.Name="Face"
 grad(face,"263149","0C1526",73)
 edge(face,"FF9450",.19,1.6)
 block(face,36,0,W-72,3,"FF9948",2)
 -- Hazard stripe and a backlit thermometer.
 for i=0,6 do block(face,W-120+12*i,24,6,17,"FF9C56",1,i*.09,27) end
 local tile=block(face,23,21,66,66,"351E26",19)
 edge(tile,"FF9751",.4,1.4)
 local inner=block(tile,7,7,52,52,"FFFFFF",15)
 grad(inner,"FFCC64","FF5936",60)
 block(inner,16,8,12,31,"461E25",7)
 block(inner,12,25,20,20,"461E25",10)
 block(inner,20,14,4,21,"FFF5CF",2)
 block(inner,17,30,10,10,"FFF5CF",5)
 for i=0,2 do block(inner,31,13+6*i,8-i%2*3,2,"6D302B",1) end
 local left,right=Enum.TextXAlignment.Left,Enum.TextXAlignment.Right
 label(face,106,20,217,23,"HADAL-08    /    보호 해제",14,"FFB26E",left)
 label(face,105,43,340,42,"화상 위험",31,"FFF6E8",left)
 label(face,24,103,436,32,"레일건을 빼면 잠수복도 벗겨져요.",22,"F5F9FF",left)
 label(face,24,137,436,26,"외핵 냉각이 멈추고 열기가 100%에 도달하면 화상을 입어요.",15,"CCD8EE",left)
 local band=block(face,23,179,438,74,"091222",14)
 edge(band,"536680",.48)
 label(band,16,8,86,25,"현재 열기",15,"C6D6E9",left)
 local heat=label(band,276,6,146,28,"",18,"FFB267",right)
 local track=block(band,16,37,406,7,"29354B",4)
 local fill=block(track,0,0,0,7,"FFFFFF",4)
 grad(fill,"FFCE5F","FF593D",0)
 for i=1,9 do block(track,40.6*i,0,2,7,"091222") end
 local tool=tools.tools[id]
 label(band,16,47,406,22,"변경할 도구   /   "..(tool and tool.name or tostring(id)),14,"B7C9E2",left)
 local function updateHeat()
  local n=math.clamp(player:GetAttribute("Heat") or 0,0,100)
  heat.Text=math.floor(n).."%"
  heat.TextColor3=C(n>=80 and "FF7659" or "FFCA75")
  animate(fill,.12,{Size=UDim2.fromScale(n/100,1)})
 end
 updateHeat()
 local links={}
 local closed=false
 local function watch(signal,fn) table.insert(links,signal:Connect(fn)) end
 local function close(ok)
  if closed then return end
  closed=true
  for _,c in links do c:Disconnect() end
  local valid=ui.Enabled and player.Character==ch and ch:GetAttribute("DiveSuit")
    and player:GetAttribute("Site")==site and ui:GetAttribute("Modal")==(from or marker)
  if not from and ui:GetAttribute("Modal")==marker then ui:SetAttribute("Modal",nil) end
  panel:Destroy()
  if ok==true and valid then proceed() end
 end
 local function cancel() close(false) end
 local function choice(name,x,w,title,confirm)
  local b=make("TextButton",face,{Name=name,Position=off(x,274),Size=off(w,58),Text="",AutoButtonColor=false,BackgroundTransparency=1})
  local f=block(b,0,0,w,58,"FFFFFF",14)
  grad(f,confirm and "FFCA70" or "314863",confirm and "FF8045" or "203047")
  local line=edge(f,confirm and "FFE4A3" or "81C9ED",.45,1.3)
  label(f,7,0,w-14,58,title,18,confirm and "331822" or "EAF7FF")
  b.MouseEnter:Connect(function() animate(line,.12,{Transparency=0}) end)
  b.MouseLeave:Connect(function() animate(line,.12,{Transparency=.45}) end)
  b.Activated:Connect(function() close(confirm) end)
 end
 choice("KeepRailgun",23,208,"레일건 유지",false)
 choice("ConfirmSwitch",243,218,buy and "구매하고 교체" or "도구 교체",true)
 panel.Activated:Connect(cancel)
 watch(input.InputBegan,function(key)
  if key.KeyCode==Enum.KeyCode.Escape or key.KeyCode==Enum.KeyCode.ButtonB then cancel() end
 end)
 watch(player:GetAttributeChangedSignal("Heat"),updateHeat)
 watch(player:GetAttributeChangedSignal("Site"),cancel)
 watch(player:GetAttributeChangedSignal("MineReady"),cancel)
 watch(player.CharacterRemoving,cancel)
 watch(ch:GetAttributeChangedSignal("DiveSuit"),cancel)
 watch(ui:GetAttributeChangedSignal("Modal"),cancel)
 watch(ui:GetPropertyChangedSignal("Enabled"),cancel)
 watch(panel:GetPropertyChangedSignal("AbsoluteSize"),function() scale.Scale=fit() end)
 watch(ui.Destroying,cancel)
end
