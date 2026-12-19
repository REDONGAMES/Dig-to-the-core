local Players=game:GetService("Players")
local p=Players.LocalPlayer
local pg=p:WaitForChild("PlayerGui")
local ts=game:GetService("TweenService")
local m={}
local choices={{"ko","한국어","Korean","한","60E3CC"},{"en","English","English","A","FFD17E"},{"zh","简体中文","Chinese","文","A9B7FF"}}
local function frame(parent,x,y,w,h,color,r,class)
 local b=Instance.new(class or "Frame")
 b.Position=UDim2.fromOffset(x,y)
 b.Size=UDim2.fromOffset(w,h)
 b.BorderSizePixel=0
 b.BackgroundTransparency=color and 0 or 1
 if color then b.BackgroundColor3=Color3.fromHex(color) end
 if b:IsA("TextButton") then b.Text="" b.AutoButtonColor=false end
 if r then local c=Instance.new("UICorner") c.CornerRadius=UDim.new(0,r) c.Parent=b end
 b.Parent=parent
 return b
end
local function edge(o,color,w,a)
 local s=Instance.new("UIStroke")
 s.Color=Color3.fromHex(color) s.Thickness=w s.Transparency=a or 0 s.Parent=o
 return s
end
local function fade(o,a,b,rot)
 local g=Instance.new("UIGradient")
 g.Rotation=rot or 90
 g.Color=ColorSequence.new(Color3.fromHex(a),Color3.fromHex(b))
 g.Parent=o
end
local function label(parent,x,y,w,h,s,size,c,left)
 local t=frame(parent,x,y,w,h,nil,nil,"TextLabel")
 t.Text=s t.Font=Enum.Font.BuilderSansBold t.TextSize=size t.TextColor3=Color3.fromHex(c)
 t.AutoLocalize=false
 if left then t.TextXAlignment=Enum.TextXAlignment.Left end
 return t
end
local function globe(parent,x,y,d,col)
 local base=frame(parent,x,y,d,d,nil,d)
 edge(base,col,1.7)
 local center=frame(base,d*.28,0,d*.44,d,nil,d)
 edge(center,col,1.2,.1)
 for _,n in {.3,.5,.7} do
  local w=n==.5 and d or d*.91
  frame(base,(d-w)/2,n*d,w,1.4,col,1)
 end
 frame(base,d*.5,0,1,d,col)
 return base
end
local function tween(o,props)
 ts:Create(o,TweenInfo.new(.16,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props):Play()
end
local function lang() return p:GetAttribute("DTCSelectedLanguage") or "ko" end
function m.open(first)
 if pg:FindFirstChild("DTCLanguage") then return end
 local gui=Instance.new("ScreenGui")
 gui.Name="DTCLanguage" gui.DisplayOrder=14500 gui.IgnoreGuiInset=true gui.ResetOnSpawn=false
 gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
 gui.AutoLocalize=false
 local veil=frame(gui,0,0,0,0,"030B1A",nil,"TextButton")
 veil.Name="Backdrop" veil.Size=UDim2.fromScale(1,1) veil.BackgroundTransparency=.18 veil.Selectable=false veil.Modal=true
 local W,H=484,454
 local base=frame(gui,0,0,W,H,nil)
 base.Name="CoreLanguagePanel"
 base.AnchorPoint=Vector2.new(.5,.5) base.Position=UDim2.fromScale(.5,.54)
 local scale=Instance.new("UIScale",base)
 local function line(parent,x,y,w,h,c,angle)
  local a=frame(parent,x,y,w,h,c,1)
  a.Rotation=angle or 0
  return a
 end
 local function spark(parent,x,y,d,c)
  local f=frame(parent,x,y,d,d)
  line(f,d*.43,0,d*.14,d,c)
  line(f,0,d*.43,d,d*.14,c)
  line(f,d*.32,d*.32,d*.36,d*.36,c,45)
  return f
 end
 local shadow=frame(base,0,9,W,H,"020714",24)
 shadow.BackgroundTransparency=.22
 local card=frame(base,0,0,W,H,"FFFFFF",24)
 fade(card,"193958","0A1629",67)
 edge(card,"6797BB",1.5,.25)
 local inner=frame(card,5,5,W-10,H-10,nil,20)
 edge(inner,"BBE9FF",1,.87)
 local art=frame(card,0,0,484,154)
 art.Name="CoreObservatory"
 local title=frame(art,28,25,276,104)
 local chip=frame(title,0,0,182,23,"092036",11)
 edge(chip,"83E4F0",1,.72)
 globe(chip,8,5,13,"7DEBDD")
 label(chip,26,0,150,23,"DIG TO THE CORE!",13,"93F3E1",true)
 local titles={ko={"언어 선택","Select language    /    选择语言"},en={"Select language","언어 선택    /    选择语言"},zh={"选择语言","한국어    /    Select language"}}
 local words=titles[lang()] or titles.ko
 local main=label(title,-1,31,278,46,words[1],34,"FFF9ED",true)
 main.Font=Enum.Font.BuilderSansExtraBold
 label(title,1,79,277,24,words[2],16,"BBD3E7",true)
 local sky=frame(art,302,11,146,138)
 local function disc(d,c)
  return frame(sky,73-d/2,69-d/2,d,d,c,d)
 end
 for _,d in {130,112} do edge(disc(d,nil),"6CC5F0",1,.76) end
 local orbit=frame(sky,-1,48,148,44,nil,44)
 orbit.Rotation=-28
 edge(orbit,"FFC975",1.4,.3)
 local planet=disc(96,"FFFFFF")
 fade(planet,"75FBED","116593",49)
 edge(planet,"B8FFFE",1.6,.18)
 local ocean=disc(86,"FFFFFF")
 fade(ocean,"248EA3","103055",52)
 local crust=disc(73,"112439")
 edge(crust,"09192D",2)
 local mantle=disc(65,"FFFFFF")
 fade(mantle,"B74739","FF9750",-49)
 edge(mantle,"FFAD5B",1.5)
 local core=disc(48,"FFFFFF")
 fade(core,"FFBB3C","FF612D",66)
 edge(core,"7D352D",2,.25)
 local heart=disc(28,"FFF0A1")
 edge(heart,"FFDE6D",4,.34)
 disc(17,"FFF8D5")
 for i=0,11 do
  local a=math.rad(i*30+9)
  line(sky,70+40*math.cos(a),68+40*math.sin(a),6,2,"8DF8DD",i*30+9).BackgroundTransparency=.33
 end
 local moon=frame(sky,124,32,10,10,"FFE092",5)
 edge(moon,"FFBE53",3,.64)
 for _,a in {{4,32,10},{17,96,6},{116,110,10},{31,8,7},{137,73,6},{-15,83,5},{72,129,5}} do
  spark(sky,a[1],a[2],a[3],"C0E9FF")
 end
 ts:Create(heart,TweenInfo.new(1.6,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{BackgroundColor3=Color3.fromHex("FFC752")}):Play()
 local split=line(card,26,151,432,1,"39566D")
 local accent=line(card,26,150,46,3,"FFBE64")
 local rows=frame(card,22,168,440,266)
 local artScale=Instance.new("UIScale",art)
 local closeButton
 local function resize()
  local v=gui.AbsoluteSize
  local wide=v.X>v.Y*1.42 and v.Y<540
  local width,height=wide and 740 or W,wide and 310 or H
  scale.Scale=math.clamp(math.min((v.X-26)/width,(v.Y-26)/height),.25,1.16)
  base.Size=UDim2.fromOffset(width,height)
  shadow.Size=base.Size card.Size=base.Size inner.Size=UDim2.fromOffset(width-10,height-10)
  rows.Position=wide and UDim2.fromOffset(279,22) or UDim2.fromOffset(22,168)
  title.Position=wide and UDim2.fromOffset(23,190) or UDim2.fromOffset(28,25)
  sky.Position=wide and UDim2.fromOffset(75,29) or UDim2.fromOffset(302,11)
  artScale.Scale=wide and .87 or 1
  split.Visible=not wide accent.Visible=not wide
  if closeButton then closeButton.Position=wide and UDim2.fromOffset(16,14) or UDim2.fromOffset(432,14) end
 end
 gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
 local prev=game:GetService("GuiService").SelectedObject
 local selected
 local closed=false
 local function close(code)
  if closed then return end
  closed=true
  if code then
   p:SetAttribute("DTCSelectedLanguage",code)
   local remote=game.ReplicatedStorage:FindFirstChild("DTCLanguageChoice")
   if remote then remote:FireServer(code) end
  end
  if game:GetService("GuiService").SelectedObject and game:GetService("GuiService").SelectedObject:IsDescendantOf(gui) then
   game:GetService("GuiService").SelectedObject=prev and prev.Parent and prev or nil
  end
  gui:Destroy()
 end
 for i,v in choices do
  local y=(i-1)*92
  local row=frame(rows,0,y,440,81,"FFFFFF",16,"TextButton")
  row.Name="Language_"..v[1]
  local active=lang()==v[1]
  if active then selected=row end
  fade(row,active and "205568" or "203955",active and "13374A" or "12253B",8)
  local tint=v[5]
  local border=edge(row,tint,active and 2 or 1.2,active and .06 or .72)
  border.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
  local mark=frame(row,13,12,57,57,"FFFFFF",15)
  fade(mark,tint,({"31AFAC","E4933E","796EDB"})[i],64)
  edge(mark,"FFFFFF",1,.59)
  local glyph=label(mark,0,0,57,55,v[4],29,"0D2139")
  glyph.Font=Enum.Font.BuilderSansExtraBold
  local name=label(row,87,10,210,36,v[2],24,"F5FAFF",true)
  name.Font=Enum.Font.BuilderSansExtraBold
  local secondary=({ko={"한국어","영어","중국어 간체"},en={"Korean","English","Simplified Chinese"},zh={"韩语","英语","简体中文"}})[lang()]
  local sub=secondary and secondary[i] or v[3]
  if sub==v[2] then sub=({"Korean","영어","Simplified Chinese"})[i] end
  label(row,88,46,226,23,sub,15,"B6CDE0",true)
  local badge=frame(row,314,26,50,29,tint,9)
  badge.BackgroundTransparency=.89
  label(badge,0,0,50,29,string.upper(v[1]),15,tint)
  local icon=frame(row,384,23,35,35,active and tint or "0C1E33",18)
  if active then
   line(icon,8,18,9,3,"10253B",45)
   line(icon,13,15,15,3,"10253B",-47)
  else
   edge(icon,"57748F",1,.36)
   for _,k in {-1,1} do line(icon,13,16+k*3.5,11,2.6,tint,-k*45) end
  end
  local function over()
   tween(border,{Transparency=0})
   tween(mark,{Position=UDim2.fromOffset(17,12)})
   tween(badge,{BackgroundTransparency=.76})
  end
  local function out()
   tween(border,{Transparency=active and .06 or .72})
   tween(mark,{Position=UDim2.fromOffset(13,12)})
   tween(badge,{BackgroundTransparency=.89})
  end
  row.MouseEnter:Connect(over) row.MouseLeave:Connect(out)
  row.SelectionGained:Connect(over) row.SelectionLost:Connect(out)
  row.Activated:Connect(function() close(v[1]) end)
 end
 if not first then
  local x=frame(card,432,14,36,36,"0B2035",18,"TextButton")
  closeButton=x x.Name="Close"
  edge(x,"88AFC8",1,.45).ApplyStrokeMode=Enum.ApplyStrokeMode.Border
  label(x,0,0,36,36,"×",24,"FFFFFF")
  x.Activated:Connect(function() close() end)
  veil.Activated:Connect(function() close() end)
 end
 gui.Parent=pg resize()
 tween(base,{Position=UDim2.fromScale(.5,.5)})
 if game:GetService("UserInputService").PreferredInput==Enum.PreferredInput.Gamepad then game:GetService("GuiService").SelectedObject=selected end
end
function m.button(parent)
 local b=frame(parent,244,11,168,35,"122842",10,"TextButton")
 b.Name="ChooseLanguage"
 edge(b,"80DEC9",1,.33).ApplyStrokeMode=Enum.ApplyStrokeMode.Border
 fade(b,"FFFFFF","98BEDE",68)
 for _,k in {-1,1} do local a=frame(b,149,16+3*k,9,2,"8BF1DC",1) a.Rotation=-k*45 end
 globe(b,12,9,17,"8BF1DC")
 local caption=label(b,38,0,108,35,"",15,"FFFFFF",true)
 caption.TextScaled=true
 local cap=Instance.new("UITextSizeConstraint",caption) cap.MaxTextSize=15
 local function sync()
  caption.Text=({ko="언어  ·  한국어",en="Language · EN",zh="语言 · 简体中文"})[lang()]
 end
 sync()
 local c=p:GetAttributeChangedSignal("DTCSelectedLanguage"):Connect(sync)
 b.Destroying:Once(function() c:Disconnect() end)
 b.Activated:Connect(function() m.open(false) end)
end
return m
