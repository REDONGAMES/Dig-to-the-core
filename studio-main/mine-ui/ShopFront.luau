-- DTC terrain 256 v1 migration v1
-- DTC ore auto sale and terrain 512 v1
-- ShopFront | presentation only. Prices and progression come from ToolCatalog.
local TS=game:GetService("TweenService")
local RS=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local storage=game.ReplicatedStorage
local shop=require(storage:WaitForChild("ToolCatalog"))
local ores=require(storage:WaitForChild("OreCatalog"))
local cash=shop.cash
local C,V,F,U=Color3.fromHex,Vector3.new,CFrame.new,UDim2.fromOffset
local ink,navy,white,gold,green="192D43","172B43","FFFFFF","FFD447","00885B"
local function new(class,p,props)
 local a=Instance.new(class)
 for k,v in props do a[k]=v end
 a.Parent=p return a
end
local function box(p,x,y,w,h,c,r,rot,kind)
 local a=new(kind or "Frame",p,{Position=U(x,y),Size=U(w,h),BackgroundTransparency=c and 0 or 1,BackgroundColor3=C(c or white),BorderSizePixel=0,Rotation=rot or 0})
 if r then new("UICorner",a,{CornerRadius=UDim.new(0,r)}) end
 return a
end
local function label(p,str,x,y,w,h,size,c,left)
 local a=new("TextLabel",p,{Text=tostring(str),Position=U(x,y),Size=U(w,h),BackgroundTransparency=1,Font=size>=24 and Enum.Font.BuilderSansExtraBold or Enum.Font.BuilderSansBold,TextColor3=C(c or ink),TextScaled=true,TextWrapped=false,TextXAlignment=left and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center})
 new("UITextSizeConstraint",a,{MaxTextSize=size,MinTextSize=5}) return a
end
local function line(p,x,y,w,h,col,ang)
 return box(p,x-w/2,y-h/2,w,h,col,math.min(2,h/2),ang)
end
local function glyph(p,key,x,y,size,col)
 local f=box(p,x-size/2,y-size/2,32,32)
 new("UIScale",f,{Scale=size/32})
 local function bar(a,b,w,d,r) line(f,a,b,w,d,col,r) end
 local function ring(x1,y1,w,d)
  new("UIStroke",box(f,x1,y1,w,w,nil,w),{Color=C(col),Thickness=d})
 end
 if key=="cool" then for i=0,2 do bar(16,16,29,3,i*60) end ring(10,10,12,3)
 elseif key=="check" then bar(10,19,13,5,45) bar(21,16,21,5,-48)
 elseif key=="x" then bar(16,16,30,7,45) bar(16,16,30,7,-45)
 elseif key=="clock" then ring(4,5,24,3) bar(16,12,10,3,90) bar(19,19,9,3,32)
 elseif key=="lock" then ring(9,4,14,4) box(f,4,13,24,17,col,3) box(f,14,18,4,8,navy,2)
 elseif key=="cart" then bar(4,6,8,3,0) bar(9,13,17,3,73) bar(19,20,19,3,0) bar(28,14,13,3,-76) bar(18,9,22,3,0) ring(10,25,4,3) ring(23,25,4,3)
 elseif key=="rig" then bar(16,4,28,5,0) bar(5,17,24,4,90) bar(27,17,24,4,90) bar(16,14,17,4,90) for i=0,2 do bar(16,11+i*5,12-i*2,3,-22) end
 elseif key=="pick" then bar(13,19,28,5,-48) bar(16,6,15,5,22) bar(26,16,15,5,60)
 elseif key=="range" then ring(6,6,20,3) bar(16,16,8,7,0) for _,i in {-1,1} do bar(16+i*12,16,8,3,0) bar(16,16+i*12,8,3,90) end
 elseif key=="left" or key=="right" then local s=key=="right" and 1 or -1 bar(16,10,21,7,45*s) bar(16,22,21,7,-45*s)
 else for _,b in {11,23} do bar(10,b,18,5,-35) bar(22,b,18,5,35) end end
 return f
end
local function tween(o,t,props,style)
 local a=TS:Create(o,TweenInfo.new(t,style or Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props) a:Play() return a
end
local function picture(p,id,x,y,d)
 return new("ImageLabel",p,{Position=U(x,y),Size=U(d,d),Image=id,ScaleType=Enum.ScaleType.Fit,BackgroundTransparency=1})
end
local function push(p,name,x,y,w,h,c,base,fn)
 local b=box(p,x+w/2,y+h/2,w,h,nil,nil,nil,"ImageButton")
 b.AnchorPoint=Vector2.new(.5,.5) b.Name=name b.AutoButtonColor=false
 local scale=new("UIScale",b,{Scale=1})
 local f=box(b,0,0,w,h)
 if c then
  f.ZIndex=2
  local close=name=="Close"
  local tab=string.sub(name,1,11)=="WorkshopTab"
  local tone=close and "34465A" or tab and (c==gold and "D5F3EC" or "E8EEF4") or c==gold and "70E1C6" or c
  local face=box(f,1,1,w-2,h-6,tone,6)
  if tab and c==gold then box(f,1,h-7,w-2,3,"149E8D",1)
  elseif c==white then new("UIStroke",face,{Color=C("CAD5DE"),Thickness=1}) end
 end
 if fn then
  local function move(z,dy) tween(scale,.08,{Scale=z}) tween(f,.08,{Position=U(0,dy)}) end
  b.MouseEnter:Connect(function() move(1.04,0) end)
  b.MouseLeave:Connect(function() move(1,0) end)
  b.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then move(.95,3) end end)
  b.InputEnded:Connect(function() move(1,0) end)
  b.Activated:Connect(function() if b:IsDescendantOf(game) then fn() end end)
 else b.Interactable=false end
 return f,b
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
local function display(p,id,x,y,d,hero,locked)
 local src=typeof(id)=="Instance" and id or storage.MiningToolPreviews:FindFirstChild(id)
 if not src then return end
 local view=viewport(p,x,y,d,d)
 view.Name="Display_"..src.Name
 local model=Instance.new("Model")
 local spec=shop.tools[src.Name]
 local row=spec and spec.row
 local roll=if not spec then 0 elseif row==4 then 32 elseif row==1 or row==3 then -32 else -23
 local angle=CFrame.Angles(0,0,math.rad(roll))*CFrame.Angles(.17,-.24,0)
 if src.Name:match("^DTC_Cooler") then angle=CFrame.Angles(.16,math.rad(161),0) end
 local fleet=src:FindFirstChild("Assembly")
 if fleet and not fleet:GetAttribute("Fleet08") then fleet=nil end
 local chassis=fleet and fleet.Head.PrimaryPart or not spec and src:FindFirstChild("Frame",true)
 local auger=not spec and src:FindFirstChild("Auger",true)
 local raise=chassis and auger and chassis.Position.Y-3-auger.Position.Y or 0
 if chassis then angle=CFrame.Angles(.24,-.52,0)*chassis.CFrame.Rotation:Inverse() end
 for _,o in src:GetDescendants() do
  if o:IsA("BasePart") and o.Transparency<1 and (spec or o.Name~="DrillShaft") then
   local copy=o:Clone()
   for _,child in copy:GetChildren() do if not child:IsA("SurfaceAppearance") then child:Destroy() end end
   copy.Anchored=true local loc=o.CFrame
   if fleet and o:IsDescendantOf(fleet.Head) then loc=fleet:GetAttribute("ChuckOrigin")*fleet.Head:GetPivot():ToObjectSpace(loc) end
   if not spec and (o.Name=="Auger" or o.Name=="Chuck") then loc+=V(0,raise,0) end
   copy.CFrame=angle*loc copy.Parent=model
  end
 end
 model.WorldPivot=CFrame.identity
 local cf,sz=model:GetBoundingBox()
 if chassis and hero then view.Size=U(d*1.55,d) view.Position=U(x-d*.275,y) x-=d*.275 end
 local distance=.5*sz.Z+.51*math.max(chassis and sz.X/1.55 or sz.X,sz.Y)/math.tan(math.rad(10))
 model.Parent=view
 local yaw=0
 local function turn()
  view.CurrentCamera.CFrame=F(cf.Position)*CFrame.Angles(0,yaw,0)*F(0,0,distance)
 end
 turn()
 if locked then view.ImageColor3=Color3.new() view.ImageTransparency=.26 end
 if hero then
  view.Active=true
  local grab,last
  view.InputBegan:Connect(function(i)
   if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then grab=i last=i.Position.X end
  end)
  local move=UIS.InputChanged:Connect(function(i)
   if grab and (i==grab or grab.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement) then
    yaw-=(i.Position.X-last)*.016 last=i.Position.X turn()
   end
  end)
  local stop=UIS.InputEnded:Connect(function(i) if i==grab then grab=nil end end)
  local hover=TS:Create(view,TweenInfo.new(1.6,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Position=U(x,y-7)}) hover:Play()
  view.Destroying:Connect(function() move:Disconnect() stop:Disconnect() hover:Cancel() end)
 end
 return view
end
local function rail(p,x,y,w,h,vertical)
 return new("ScrollingFrame",p,{Position=U(x,y),Size=U(w,h),BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=U(0,0),ScrollingDirection=vertical and Enum.ScrollingDirection.Y or Enum.ScrollingDirection.X,ScrollBarThickness=vertical and 11 or 6,ScrollBarImageColor3=C(vertical and "16998C" or "849AB0"),ClipsDescendants=true})
end
local function glow(p,x,y,c)
 local a=box(p,x-2,y-9,4,18,c,2,0)
 box(p,x-8,y-2,16,4,c,2)
 local t=TS:Create(a,TweenInfo.new(.8,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{BackgroundTransparency=.75}) t:Play()
end
local function badge(p,str,x,y,w,c,fg)
 box(p,x,y,w,26,c,5)
 label(p,str,x+3,y,w-6,26,16,fg or white)
end
local function maxed(p,x,y,w,caption)
 box(p,x,y,w,38,"FFE291",9)
 glyph(p,"check",x+22,y+19,23,"925018")
 label(p,caption or "MAX",x+37,y,w-42,38,21,"844309")
end
local function result(panel,W,H,str,ok)
 local width=math.min(W-34,500)
 local f=box(panel,(W-width)/2,H-61,width,47,ok and "006958" or "A52A3F",9)
 f.ZIndex=30
 if ok then glyph(f,"check",24,24,26,white) end
 label(f,str,ok and 42 or 6,2,width-(ok and 52 or 12),43,19,white)
 if ok then
  for i=1,8 do
   local g=box(panel,W*.5,H*.61,10,10,i%2==0 and gold or "42DDB0",1,45)
   g.ZIndex=33
   tween(g,.55,{Position=U(W*.5+(i-4.5)*39,H*.61-95-23*(i%3)),BackgroundTransparency=1,Rotation=215})
   game.Debris:AddItem(g,.65)
  end
  local hero=panel:FindFirstChild("Hero",true)
  if hero then local old=hero.Position hero.Position=old-U(0,16) tween(hero,.35,{Position=old},Enum.EasingStyle.Back) end
 else
  local orig=f.Position
  task.spawn(function() for _,dx in {8,-7,5,-3,0} do if not f.Parent then break end f.Position=orig+U(dx,0) task.wait(.044) end end)
 end
 game.Debris:AddItem(f,2.1)
end
local api={}
-- Grade keys can name a different material where neighbouring strata overlap.
local surfaceBands=require(storage:WaitForChild("MineSimple14"))
local function groundImage(key)
 if key=="Terrain_Lava" or key:match("^Melt%d+$") then return "rbxassetid://73926253540505","Lava" end
 local depth,suffix=key:match("^Grade(%d+)(%a*)$")
 depth=tonumber(depth) or 0
 local kind=key:match("^Terrain_(%a+)$") or (suffix~="" and suffix)
 local selected
 for _,band in surfaceBands do
  if not kind or band.kind==kind then
   if not selected or band.top<=depth then selected=band end
  end
 end
 return selected.image,selected.kind
end
function api.terrainIcon(cell,item)
 local image,kind=groundImage(item.key)
 local frame=box(cell,7,3,48,46)
 frame.Name="TerrainIcon"
 local liquid=kind=="Liquid" or kind=="Lava"
 local function sample(x,y,w,h,angle,tint)
  local thumb=new("ImageLabel",frame,{Name=kind,BackgroundColor3=C(item.hex),BorderSizePixel=0,
   Image=image,ScaleType=Enum.ScaleType.Crop,ImageColor3=C(tint),Rotation=angle,
   Position=UDim2.fromScale(x/48,y/46),Size=UDim2.fromScale(w/48,h/46)})
  new("UICorner",thumb,{CornerRadius=UDim.new(if liquid then .5 else .24,0)})
  new("UIStroke",thumb,{Color=C(navy),Transparency=.54,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
 end
 sample(7,5,34,34,-13,white)
 sample(3,26,16,15,16,"CECBD2")
 sample(29,24,16,17,21,"EFECEF")
 return frame
end
function api.close(panel,finish)
 if not panel or not panel.Parent then finish() return end
 tween(panel.UIScale,.12,{Scale=panel.UIScale.Scale*.84})
 task.delay(.12,finish)
end
-- WalletFlightsV1
function api.gemText(amount,oreKey)
 local ore=oreKey and ores.byKey[oreKey]
 local digits=tostring(amount):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")
 return (ore and ore.label.."  ·  " or "").."공동 보석 +"..digits
end
local gemRows={}
local function flight(wallet,gem,amount,origin,oreKey)
 if not wallet.Visible or not wallet.Parent.Enabled then return end
 local pane=gem and wallet.Shared or wallet.Personal
 local icon=gem and pane.SharedGem or pane.Coin
 local screen=wallet.Parent.AbsoluteSize
 local size=math.clamp(icon.AbsoluteSize.X*.78,22,44)
 local tint=C(gem and "D7A4FF" or "FFD34D")
 local function center() return icon.AbsolutePosition-wallet.Parent.AbsolutePosition+icon.AbsoluteSize*.5 end
 if typeof(origin)=="Vector3" then
  local view=workspace.CurrentCamera
  local point,visible=view:WorldToViewportPoint(origin)
  origin=visible and Vector2.new(point.X,point.Y) or nil
 end
 origin=origin or screen*Vector2.new(.5,.62)
 local playerGui=wallet.Parent.Parent
 local layer=new("ScreenGui",playerGui,{Name=gem and "GemFlight" or "CoinFlight",
  ResetOnSpawn=true,DisplayOrder=wallet.Parent.DisplayOrder+10,ScreenInsets=Enum.ScreenInsets.None,
  ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
 game.Debris:AddItem(layer,2.3)
 local function sprite(z)
  return new("ImageLabel",layer,{Name=icon.Name,AnchorPoint=Vector2.one*.5,BackgroundTransparency=1,
   Image=icon.Image,ScaleType=Enum.ScaleType.Fit,ZIndex=z})
 end
 local count=gem and math.min(amount,5) or 7
 local chips={}
 for i=1,count do
  local a=sprite(2)
  a.Visible=false
  local f=i-(count+1)*.5
  local spread=Vector2.new(f*size*.75,-size*(1.2+(.65*(i%3))))
  local mid=origin:Lerp(center(),.5)+Vector2.new(f*size*1.45,-math.min(112,screen.Y*.18))
  chips[i]={a=a,spread=spread,mid=mid,delay=(i-1)*.044}
 end
 local pulse=sprite(3)
 pulse.Visible=false
 local label=new("TextLabel",layer,{Name="Gain",Text=gem and api.gemText(amount,oreKey) or "+"..cash.format(amount),TextColor3=tint,
  Font=Enum.Font.BuilderSansExtraBold,TextSize=math.floor(size*.43+9),TextStrokeColor3=C("211831"),
  TextStrokeTransparency=.12,BackgroundTransparency=1,AnchorPoint=Vector2.one*.5,
  Size=U(150,36),Visible=false,ZIndex=4})
 local row=0
 if gem then
  while gemRows[row] do row+=1 end
  gemRows[row]=label
  layer.Destroying:Once(function() gemRows[row]=nil end)
  label.Size=U(math.min(272,screen.X-14),30)
  label.BackgroundColor3=C("19152F")
  label.BackgroundTransparency=.12
  label.TextColor3=C("F3DEFF")
  new("UICorner",label,{CornerRadius=UDim.new(0,10)})
  new("UIStroke",label,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=C("C58AFF"),Thickness=1.4,Transparency=.24})
  label.TextScaled=true
  new("UITextSizeConstraint",label,{MaxTextSize=17})
 end
 local sparkle={}
 for i=1,6 do
  local a=new("Frame",layer,{BackgroundColor3=tint,BorderSizePixel=0,AnchorPoint=Vector2.one*.5,
   Rotation=i*60,Size=U(3,9),Visible=false})
  new("UICorner",a,{CornerRadius=UDim.new(1,0)})
  sparkle[i]=a
 end
 local elapsed=0
 local conn
 local function stop()
  if conn then conn:Disconnect() conn=nil end
 end
 layer.Destroying:Once(stop)
 conn=RS.RenderStepped:Connect(function(dt)
  if not icon:IsDescendantOf(playerGui) or not wallet.Visible or not wallet.Parent.Enabled then
   stop() layer:Destroy() return
  end
  elapsed+=dt
  local dest=center()
  for i,chip in chips do
   local a=chip.a
   local t=elapsed-chip.delay
   a.Visible=t>=0 and t<.65
   if a.Visible then
    local burst=1-(1-math.clamp(t/.17,0,1))^3
    local u=math.clamp((t-.17)/.48,0,1)^1.5
    local first=origin+chip.spread*burst
    local pt=first:Lerp(chip.mid,u):Lerp(chip.mid:Lerp(dest,u),u)
    local d=size*(.4+.6*burst)*(1-.4*u)
    a.Size=U(d,d) a.Position=U(pt.X,pt.Y)
    a.Rotation=math.sin(t*9+i)*16
   end
  end
  local age=elapsed-.65
  if age<0 then return end
  local last=age-(count-1)*.044
  if last>=.94 then stop() layer:Destroy() return end
  local r=math.clamp(age/.39,0,1)
  local d=icon.AbsoluteSize.X*(1+.32*math.sin(math.pi*r))
  pulse.Visible=r<1 pulse.Position=U(dest.X,dest.Y) pulse.Size=U(d,d)
  for i,a in sparkle do
   local theta=math.rad(i*60)
   local pt=dest+Vector2.new(math.sin(theta),-math.cos(theta))*size*(.4+.65*r)
   a.Visible=r<1 a.Position=U(pt.X,pt.Y) a.BackgroundTransparency=r*r
  end
  label.Visible=true
  local fade=math.clamp((last-.48)/.46,0,1)
  local half=label.Size.X.Offset*.5
  label.Position=U(math.clamp(dest.X+size,half,math.max(half,layer.AbsoluteSize.X-half)),dest.Y+size+22-16*r-10*fade+row*28)
  if gem then
   local anchor=pane.AbsolutePosition-layer.AbsolutePosition
   local mid=anchor.X+pane.AbsoluteSize.X*.5
   label.Position=U(math.clamp(mid,half+5,math.max(half+5,layer.AbsoluteSize.X-half-5)),math.max(22,anchor.Y+pane.AbsoluteSize.Y+24-4*r)+row*36)
   label.BackgroundTransparency=.12+.88*fade
   label.UIStroke.Transparency=.24+.76*fade
  end
  label.TextTransparency=fade label.TextStrokeTransparency=.12+.88*fade
 end)
end

-- Keep separate totals for each ore even when a single strike hits several.
local waiting={}
local pending={}
local draining=false
function api.gemFlight(wallet,amount,position,oreKey)
 if type(amount)~="number" or amount<=0 then return end
 local key=oreKey or "SharedGem"
 if pending[key] then
  pending[key].amount+=amount
  return
 end
 local item={key=key,amount=amount,position=position,wallet=wallet}
 pending[key]=item
 table.insert(waiting,item)
 if draining then return end
 draining=true
 task.defer(function()
  while #waiting>0 do
   if gemRows[0] and gemRows[1] and gemRows[2] and gemRows[3] then
    task.wait(.08)
   else
    local nextItem=table.remove(waiting,1)
    pending[nextItem.key]=nil
    if nextItem.wallet.Parent then
     flight(nextItem.wallet,true,nextItem.amount,nextItem.position,nextItem.key)
    end
   end
  end
  draining=false
 end)
end
function api.payout(wallet,coin,amount,start,finish,origin)
 if not wallet or not wallet.Visible then return end
 flight(wallet,false,amount,origin)
 local balance=wallet.Personal.Balance
 if not start or not cash.less(start,finish) or cash.less(cash.add(start,amount),finish) or cash.less(finish,cash.add(start,amount)) then return end
 local began=os.clock()
 task.spawn(function()
  while balance.Parent and os.clock()-began<.68 do
   local ratio=math.floor(100*(1-(1-(os.clock()-began)/.68)^3))
   local delta=cash.times(amount,math.clamp(ratio,0,100))
   local digits=typeof(delta)=="string" and delta or string.format("%.0f",delta)
   local step=digits:sub(1,-3)
   if #step<15 then step=tonumber(step) or 0 end
   balance.Text=cash.format(cash.add(start,step))
   RS.Heartbeat:Wait()
   if wallet:GetAttribute("ShopTarget")~=tostring(finish) then return end
  end
  if balance.Parent then balance.Text=cash.format(finish) end
 end)
end
local mapState={}
local function short(d,amount,shared)
 local balance=if shared then d.gems else d.coins
 return balance~=nil and cash.less(balance,amount)
end
local function upgradeTree(d)
 local me=game.Players.LocalPlayer
 local tall=d.w/d.h<1.12
 local scale=math.min(d.w/(tall and 420 or 805),d.h/(tall and 616 or 512))
 local W,H=d.w/scale,d.h/scale
 local cx,cy=W*.5,H*.50
 local a=box(d.canvas,d.w/2,d.h/2,W,H,nil,nil,nil,"ImageButton")
 a.Name="Dialog" a.AnchorPoint=Vector2.new(.5,.5) a.ZIndex=6 a.AutoButtonColor=false a.ClipsDescendants=true
 box(a,0,0,W,H,"0E1B2A").BackgroundTransparency=.14
 local blur=new("BlurEffect",workspace.CurrentCamera,{Name="UpgradeDefocus",Size=11})
 a.Destroying:Once(function() blur:Destroy() end)
 local zoom=new("UIScale",a,{Scale=scale})
 if d.animate=="open" then
  mapState={z=1}
  zoom.Scale=scale*.9 tween(zoom,.18,{Scale=scale})
 end
 local state=mapState
 local rows={
  {"채굴 속도","pick","F1BC82","F7EEE2","speedUpgrade",d.speedTier or 0,shop.speedPrices,shop.speedPercent,"초당 타격"},
  {"이동 속도","right","76DCC5","E0F5F0","moveUpgrade",d.moveTier or 0,shop.movePrices,shop.movePercent,"이동 속도"},
  {"지상 복귀","clock","B5AFE6","EDEBF6","focusUpgrade",d.focusTier or 0,shop.focusPrices,shop.focusPercent,"복귀 대기 시간"},
  {"채굴 범위","range","87C6E6","E6F2FA","rangeUpgrade",d.rangeTier or 0,shop.rangePrices,shop.rangePercent,"굴착 반경"},
 }
 local cap=#shop.speedPrices
 local function caption(p,str,x,y,w,h,sz,c)
  local t=label(p,str,x-w/2,y-h/2,w,h,sz,c)
  return t
 end
 local function hex(p,x,y,w,c)
  for _,angle in {0,60,120} do box(p,x-w/2,y-w*.289,w,w*.578,c,w*.033,angle) end
 end
 local overview=not (if d.animate=="tab" then d.row~=0 else state.focus)
 local function pos(i,j)
  local sign=i%2==1 and -1 or 1
  if overview then j=j-math.min(rows[i][6],cap-1) end
  return sign*((tall and 69 or 75)+(j-1)*(tall and 129 or 136)),(i<=2 and -1 or 1)*(tall and 122 or 108)
 end
 local function percent(i,j)
  return (j==0 and "" or i==3 and "−" or "+")..rows[i][8](j).."%"
 end
 local layer=box(a,0,49,W,H-113)
 layer.ClipsDescendants=true
 local plane=box(layer,cx,cy-49,0,0)
 local mag=new("UIScale",plane,{Scale=state.z or 1})
 local function move(x,y,z)
  state.x=x state.y=y state.z=z
  tween(plane,.29,{Position=U(cx-x*z,cy-49-y*z)})
  tween(mag,.29,{Scale=z})
 end
 local function focus(i)
  state.focus=i state.busy=os.clock()+.32
  if i then
   local x,y=pos(i,math.min(cap,rows[i][6]+1))
   move(x,y-(i<=2 and -32 or 32),tall and 1.08 or 1.14)
  else move(0,0,1) end
 end
 local function choose(i)
  if os.clock()<(state.busy or 0) then return end
  if state.focus==i then
   local r=rows[i]
   if r[7][r[6]+1] then d.send(r[5],d.rigOwner,r[6]) end
   return
  end
  d.selectTab(5,i)
 end
 local fromX,fromY=state.x or 0,state.y or 0
 plane.Position=U(cx-fromX*mag.Scale,cy-49-fromY*mag.Scale)
 if d.animate=="tab" then focus(d.row~=0 and d.row or nil)
 elseif state.focus and state.level~=rows[state.focus][6] then focus(state.focus) end
 if state.focus then state.level=rows[state.focus][6] end
 local function home()
  if not state.focus then return end
  d.selectTab(5,0)
 end
 local sum=0
 for i,r in rows do
  local level=r[6] sum+=level
  if state.focus and state.focus~=i then continue end
  local color=r[3]
  local first=math.min(level+1,cap)
  local minShown=state.focus and math.max(1,first-3) or first
  local maxShown=math.min(cap,first+(state.focus and 3 or 1))
  for j=minShown,maxShown do
   local x,y=pos(i,j)
   local px,py=0,0
   if j>minShown or (state.focus and j>1) then px,py=pos(i,j-1) end
   local dx,dy=x-px,y-py
   local function edge(h,c)
    line(plane,(px+x)/2,(py+y)/2,math.sqrt(dx*dx+dy*dy),h,c,math.deg(math.atan2(dy,dx)))
   end
   edge(16,"101D30") edge(8,j<=level+1 and color or "536279")
  end
 end
 for i,r in rows do
  if state.focus and state.focus~=i then continue end
  local level=r[6]
  local color=r[3]
  local first=math.min(level+1,cap)
  local minShown=state.focus and math.max(1,first-3) or first
  local maxShown=math.min(cap,first+(state.focus and 3 or 1))
  local dir=i%2==1 and -1 or 1
  local v=i<=2 and -1 or 1
  for j=minShown,maxShown do
   local x,y=pos(i,j)
   local done=j<=level
   local locked=j>level+1
   local active=state.focus==i and j==math.min(cap,level+1)
   local b=box(plane,x,y,116,120,nil,nil,nil,"ImageButton")
   b.Name="Branch"..i.."Level"..j b.AnchorPoint=Vector2.new(.5,.5) b.AutoButtonColor=false
   local bs=new("UIScale",b,{Scale=1})
   b.MouseEnter:Connect(function() tween(bs,.09,{Scale=1.045}) end)
   b.MouseLeave:Connect(function() tween(bs,.09,{Scale=1}) end)
   b.Activated:Connect(function()
    if not a.Parent then return end
    if locked or done then d.selectTab(5,i) else choose(i) end
   end)
   if active then hex(b,58,60,118,gold) end
   hex(b,58,59,106,"101A2E")
   hex(b,58,59,102,locked and C(color):Lerp(C("152037"),.55):ToHex() or color)
   hex(b,58,59,97,locked and C(color):Lerp(C("10172D"),.83):ToHex() or done and "19334B" or r[4])
   if locked then
    label(b,"?",22,25,72,66,32,color)
   elseif done then
    glyph(b,"check",58,42,29,color)
    label(b,percent(i,j),9,56,98,37,22,white)
   else
    glyph(b,r[2],58,29,25,navy)
    label(b,percent(i,j),8,41,100,30,22,ink)
    picture(b,d.coin,23,71,21)
    label(b,cash.format(r[7][j]),45,68,48,26,17,short(d,r[7][j]) and "C00023" or "903B21")
   end
   if (not state.focus and j==minShown) or active then
    caption(plane,r[1].."  "..level.."/"..cap,x,y+v*76,142,30,19,color)
   end
  end
 end
 local core=box(plane,-58,-62,116,124,nil,nil,nil,"ImageButton")
 core.Name="MapCenter" core.AutoButtonColor=false core.Activated:Connect(home)
 hex(core,58,64,114,"0E1829") hex(core,58,61,105,gold) hex(core,58,61,89,"172B43")
 local face=picture(core,"rbxthumb://type=AvatarHeadShot&id="..me.UserId.."&w=150&h=150",17,20,82)
 face.BackgroundColor3=C("8CBEF3") face.BackgroundTransparency=0
 new("UICorner",face,{CornerRadius=UDim.new(1,0)})
 box(a,9,3,188,44,"101E35",10)
 box(a,14,12,4,26,"66F0D1",2)
 glyph(a,"up",39,25,29,"6BFFD1")
 caption(a,"업그레이드",119,24,139,40,25,white)
 local close=push(a,"Close",W-60,1,53,48,"FF5264","B72746",d.close)
 glyph(close,"x",26,21,28,white)
 if state.focus then
  local i=state.focus local r=rows[i] local n=r[6]
  local x,y=pos(i,math.min(cap,n+1))
  local stride=math.min(21,(W-120)/cap)
  for j=1,cap do
   box(a,cx-cap*stride/2+(j-1)*stride,H-79,stride-3,8,j<=n and r[3] or j==n+1 and gold or "374964",2)
  end
  caption(plane,r[9].."  "..percent(i,n)..(n<cap and " → "..percent(i,n+1) or "  MAX"),x,y+(i<=2 and 82 or -82),310,32,21,white)
  local back=push(a,"ReturnToMap",13,H-56,tall and 90 or 127,49,"DCF0FF","739DC4",home)
  label(back,"전체 보기",6,0,tall and 78 or 115,42,18,ink)
  local bw=tall and 192 or 255
  local low=n<cap and short(d,r[7][n+1])
  local c=push(a,"ConfirmUpgrade",W-bw-12,H-58,bw,51,low and "FFD4D6" or gold,low and "CD3247" or "EE891A",n<cap and function() choose(i) end or nil)
  if n<cap then
   label(c,"강화",9,0,bw*.4,44,21,ink)
   picture(c,d.coin,bw*.43,7,30)
   label(c,cash.format(r[7][n+1]),bw*.43+31,0,bw*.57-39,44,21,low and "B30021" or ink)
  else label(c,"최대 강화",0,0,bw,44,21,ink) end
  caption(a,n.." / "..cap,W/2-(tall and 50 or 0),H-34,78,33,19,r[3])
 else
  caption(a,sum.." / "..(cap*4).."  강화 완료",cx,H-30,246,37,21,white)
 end
 if d.notice then result(a,W,113,d.notice,d.ok) end
end
function api.render(d)
 local sale=d.sale
 if not sale and d.tab==5 then upgradeTree(d) return end
 local tall=d.w/d.h<1.14
 local W=if tall then 452 elseif sale then 754 else 816
 local H=if tall then (sale and 626 or 747) elseif sale then 460 else 516
 if not sale and d.tab==1 then H+=204 end
 local z=math.min(1.45,(d.w-18)/W,(d.h-18)/H)
 local a=box(d.canvas,d.w/2,d.h/2,W,H,nil,nil,nil,"ImageButton")
 a.ZIndex=6 a.Name="Dialog" a.AnchorPoint=Vector2.new(.5,.5) a.AutoButtonColor=false
 local zoom=new("UIScale",a,{Scale=z})
 if d.animate then zoom.Scale=z*(d.animate=="open" and .86 or .975) tween(zoom,d.animate=="open" and .18 or .12,{Scale=z}) end
 local dark=sale and "134849" or "182B3C"
 local light=sale and "69E2C4" or "EBB562"
 box(a,0,4,W,H,"0B1622",12).BackgroundTransparency=.67
 box(a,0,0,W,H,"F5F8FB",12)
 box(a,0,0,W,65,"142535",12)
 box(a,0,44,W,21,"142535")
 box(a,0,62,W,3,light)
 emblem(a,sale and "cart" or "pick",13,3,56)
 local title=sale and "지형 판매" or "도구 상점"
 label(a,title,82,6,W-160,50,28,white,true)
 local close=push(a,"Close",W-62,8,51,49,"FF5264","B72746",d.close)
 glyph(close,"x",25,22,31,white)
 if d.notice then result(a,W,H,d.notice,d.ok) end

 if sale then
  local total,_,inventory,quantity=ores.terrainSale(d.ores,d.stock,d.quarterCoin,game.Players.LocalPlayer)
  local half=d.quarterCoin or 0
  local x1=tall and 166 or 285
  local x2=tall and 225 or 394
  local x3=tall and 311 or 568
  local right=W-47
  local foot=H-(tall and 110 or 99)
  box(a,15,78,W-30,38,dark,6)
  local function fields(p,row,qty,unit,amount)
   local c=row and ink or white
   label(p,row and "×"..qty or qty,x1,0,x2-x1,row and 62 or 38,18,c)
   label(p,unit,x2,0,x3-x2-(tall and 12 or 42),row and 62 or 38,18,row and "476379" or c).TextXAlignment=Enum.TextXAlignment.Right
   if row and not tall then picture(p,d.coin,x3+3,17,28) end
   label(p,amount,x3+(row and not tall and 31 or 0),0,right-x3-(row and not tall and 31 or 0),row and 62 or 38,20,row and "006653" or white).TextXAlignment=Enum.TextXAlignment.Right
  end
  local headers=box(a,0,78,W,38)
  label(headers,"가방 + 시추기",32,0,120,38,17,white,true)
  fields(headers,false,"수량","개당 가격","받을 코인")
  local list=rail(a,15,118,W-30,foot-122,true) list.Name="SaleItems"
  local count=0
  for _,item in ores.goods do
   local qty=inventory[item.key] or 0
   if qty>0 then
    local row=box(list,0,count*62,W-43,62,count%2==0 and white or "DAF4EC")
    row.Name=item.key
    if item.terrain then
     local icon=api.terrainIcon(row,item)
     icon.Position=U(7,5)
     icon.Size=U(54,52)
    else d.ore(row,item) end
    local name,depth=item.label:match("^(.-)%s*·%s*(.+)$")
    label(row,name or item.label,69,4,x1-77,31,19,ink,true)
    label(row,(item.terrain and "지층" or "광물")..((depth or item.depth) and "  ·  "..(depth or item.depth).."스터드" or ""),69,32,x1-73,24,14,"506B79",true)
    local value
    value,half=ores.amount(item,qty,half)
    fields(box(row,-15,0,W,62),true,qty,if item.price==18.75 then "18.75" else cash.format(item.price),cash.format(value))
    count+=1
   end
  end
  list.CanvasSize=U(0,count*62)
  if count==0 then
   local y=118+(foot-118)/2
   if d.paid then
    box(a,W/2-32,y-67,64,64,green,32)
    glyph(a,"check",W/2,y-35,44,white)
    label(a,"판매 완료",20,y,W-40,37,25,dark)
    label(a,"+"..cash.format(d.paid).." 코인",20,y+36,W-40,37,27,green)
   else
    emblem(a,"cart",W/2-45,y-69,90)
    label(a,"판매할 지형이 없어요",18,y+20,W-36,36,22,dark)
   end
  end
  box(a,12,foot,W-24,H-foot-15,"142535",6)
  local bw=tall and 190 or 277
  label(a,"총 "..quantity.."개"..(shop.effects(game.Players.LocalPlayer).sale>0 and "  ·  +10%" or ""),30,foot+7,190,25,18,"95F4D7",true)
  picture(a,d.coin,25,foot+32,44)
  label(a,cash.format(total),76,foot+26,W-bw-108,54,35,"F9FAFB",true).Name="SaleTotal"
  local button,hit=push(a,"일괄 판매",W-bw-25,foot+12,bw,62,total~=0 and gold or "CDDCE3",total~=0 and "EF8B18" or "91ACB7",total~=0 and function() d.send("sellAll",total) end or nil)
  emblem(button,"coins",7,2,55)
  label(button,"모두 판매",62,0,bw-73,55,26,total~=0 and ink or "526977")
  return
 end
 local gear=d.gear
 if not gear then return end
 local tab=d.tab
 local tw=(W-53)/4
 for i,name in {"장비 강화","장비 구매","시추기 관리","냉각기 강화"} do
  local on=tab==i
  local cold=i==4
  local f=push(a,"WorkshopTab"..i,16+(i-1)*(tw+7),76,tw,47,on and gold or cold and "C6F1F7" or "DCE7F1",on and "EE891A" or cold and "5AB7C9" or "A2B8CF",function() d.selectTab(i) end)
  glyph(f,({"up","cart","rig","cool"})[i],tall and 14 or 25,21,tall and 16 or 24,on and "125E56" or "42607E")
  if tall then name=({"장비 강화","구매","시추기","냉각기"})[i] end
  label(f,name,tall and 24 or 42,0,tw-(tall and 27 or 51),41,tall and 17 or 20,on and ink or "365373")
 end
 local sx=18
 local sy=132
 local sw=tall and W-36 or 386
 local sh=tall and 207 or 219
 local ix=tall and 25 or 427
 local iy=tall and 345 or 130
 local iw=W-ix-24
 local function stat(i,icon,title,val,after)
  local y=iy+(tab==3 and 41+(i-1)*27 or 47+(i-1)*34)
  glyph(a,icon,ix+14,y+16,23,"35607F")
  label(a,title,ix+34,y,113,32,18,"425C72",true)
  local t=label(a,val,ix+145,y,after and 93 or iw-145,32,19,ink)
  if after then
   label(a,"→",ix+236,y,27,32,21,"648197")
   label(a,after,ix+264,y,iw-264,32,20,green)
  end
  return t
 end
 local function buy(name,x,y,w,h,verb,amount,key,fn)
  local low=short(d,amount,name=="UpgradeRig")
  local f=push(a,name,x,y,w,h,low and "FFD4D6" or gold,low and "CD3247" or "ED8816",fn)
  glyph(f,key,25,h/2-3,26,"17524F")
  label(f,verb,43,0,w*.44-40,h-6,21,ink)
  local sz=math.min(h-8,38)
  picture(f,name=="UpgradeRig" and d.gem or d.coin,w*.46,(h-6-sz)/2,sz)
  label(f,cash.format(amount),w*.46+sz+2,0,w*.54-sz-10,h-6,25,low and "B30021" or ink)
 end
 local function stage(id,level)
  local f=box(a,sx,sy,sw,sh,"FFECC6",12)
  f.ClipsDescendants=true
  local palette={"E6EDF2","E2F1EE","E0EDF7","E8E8F4","F5EDDC"}
  f.BackgroundColor3=C(palette[level])
  local shadow=viewport(f,sw/2-103,sh-37,206,40)
  shadow.CurrentCamera.CFrame=F(0,0,5)
  shadow.ImageTransparency=.78
  for i=1,3 do new("Part",shadow,{Anchored=true,Shape=Enum.PartType.Ball,Size=V(8-i,.98-i*.17,.2+i*.12),Color=C(({"BFA786","947A60","604B45"})[i])}) end
  local side=sh-10
  local holder=box(f,(sw-side)/2,8,side,side) holder.Name="Hero"
  if id then display(holder,id,0,0,side,true,false) end
  return f
 end
 local function arrows(f,step)
  for _,s in {-1,1} do
   local b=push(f,s<0 and "PrevOwned" or "NextOwned",s<0 and 9 or sw-58,sh/2-28,49,57,white,"AAC2DA",function() step(s) end)
   glyph(b,s<0 and "left" or "right",24,25,29,navy)
  end
 end
 if tab==4 then
  local me=game.Players.LocalPlayer
  local data=me:GetAttribute("WorkshopCooler")
  local watch=me:GetAttributeChangedSignal("WorkshopCooler"):Connect(function()
   task.delay(.12,function() if a.Parent then d.selectTab(4) end end)
  end)
  a.Destroying:Once(function() watch:Disconnect() end)
  local q=data and game.HttpService:JSONDecode(data)
  if not q or q.tier<1 then label(a,"냉각기 정보를 불러오는 중",20,sy,W-40,100,23,ink) return end
  local lv=q.tier
  local folder=storage:FindFirstChild("CoolerDisplays")
  local function model(i) return folder and folder:FindFirstChild("DTC_Cooler"..i) end
  local frame=stage(model(lv),3)
  badge(frame,"현재 "..lv.."단계",10,10,106,"125B82")
  label(a,"부지 냉각기",ix,iy,iw,45,30,ink,true)
  label(a,"가동 시 열기 상승과 용암 피해 감소",ix,iy+43,iw,25,17,"39607A",true)
  stat(2,"cool","열기 상승", "−"..q.rate.."%",q.after and "−"..q.after.."%")
  stat(3,"range","용암 피해","−"..q.rate.."%",q.after and "−"..q.after.."%")
  if not q.owner then label(a,"부지 소유자만 강화할 수 있어요",ix,iy+156,iw,54,18,ink)
  elseif q.price then
   buy("UpgradeCooler",ix,iy+156,iw,58,"강화",q.price,"up",function() d.send("coolerUpgrade",me.UserId,lv) end)
  else maxed(a,ix+60,iy+161,iw-120,"최고 단계") end
  local y=H-149
  local span=(W-38)/5
  box(a,16,y,W-32,129,"DCEAF3",7)
  for i=1,5 do
   local x=19+(i-1)*span
   local selected=i==lv
   if selected then box(a,x+2,y+3,span-4,123,"163852",6) end
   local m=model(i)
   if m then display(a,m,x+span/2-39,y+5,78,false,false) end
   label(a,(selected and "현재 " or i==lv+1 and "다음 " or "")..i.."단계",x+4,y+83,span-8,32,19,selected and "83F8E2" or ink)
   if i<5 and not tall then glyph(a,"right",x+span-1,y+51,16,"7595AB") end
  end
  return
 end
 if tab==3 then
  local rig=d.rig
  local lv=d.level
  local owned=d.unlocked or lv
  local spec,nextRig=shop.rigs[lv],shop.rigs[owned+1]
  local family=({"핸드 카트","트랙 드릴","펌프잭","데릭","카라반","아틀라스","헤일로","오버버든"})[lv]
  stage(rig,math.ceil(lv*.5)+1)
  badge(a,lv.."단계",ix,iy+8,83,"1E6994")
  label(a,family.." 시추기",ix+95,iy,iw-97,42,27,ink,true)
  stat(1,"range","굴착 폭",spec.width.."스터드",nextRig and nextRig.width.."스터드")
  local function speed(r) return string.format("%.2f",4/r.stepTime):gsub("%.?0+$","").."스터드/초" end
  stat(2,"clock","굴착 속도",speed(spec),nextRig and speed(nextRig))
  stat(3,"rig","최대 깊이",spec.maxDepth.."스터드",nextRig and nextRig.maxDepth.."스터드")
  local depth=stat(4,"rig","시추 깊이",(rig and rig:GetAttribute("RigDepth") or 0).."스터드")
  depth.Name="RigDepthLabel"
  depth:SetAttribute("PreviewLevel",rig and rig:GetAttribute("RigLevel") or lv)
  if d.owner and nextRig then
   buy("UpgradeRig",ix,iy+156,iw,58,d.confirm and "강화 확정" or (owned+1).."단계 강화",nextRig.gemCost,"up",function() d.upRig(owned) end)
  else maxed(a,ix,iy+160,iw,d.owner and "최대 단계" or "조회 전용") end
  local y=H-148
  local grid=box(a,20,y,124,124,navy,8)
  for i=1,7 do box(grid,i*15+2,2,1,120,"33516C") box(grid,2,i*15+2,120,1,"33516C") end
  local start=d.center and -d.center or (rig and rig:GetAttribute("BitOrigin"))
  local center=d.center
  local function area(r,c)
   local side=r.width*.75
   box(grid,62+(start and center and start.X<center.X and -1 or 1)*r.offset*.75-side/2,62+(start and center and start.Z<center.Z and -1 or 1)*r.offset*.75-side/2,side,side,c,2)
  end
  if nextRig then area(nextRig,gold) end area(spec,"40D1BD")
  local cols=tall and 4 or 8
  local slot=(W-180)/cols
  label(a,"단계 선택   ·   "..owned.."/8 보유",160,y-3,W-180,25,17,ink,true)
  for i=1,8 do
   local on=i==lv
   local available=i<=owned
   local h=tall and 48 or 65
   local x=160+(i-1)%cols*slot
   local topY=y+24+math.floor((i-1)/cols)*50
   local active=available and not on and d.owner
   local f=push(a,"EquipRig"..i,x,topY,slot-4,h,on and "3AD5BA" or available and "E8EFF4" or "D7DFE6",on and "12887F" or available and "82ADD1" or "ACB8C1",active and function() d.equipRig(i) end or nil)
   label(f,i.."단계",3,5,slot-10,tall and 18 or 27,tall and 15 or 19,available and ink or "657689")
   label(f,on and "장착 중" or not available and "잠김" or d.owner and "장착" or "보유",3,tall and 22 or 32,slot-10,tall and 15 or 21,tall and 12 or 15,on and "064E49" or available and "15588A" or "657689")
  end
  if not tall then label(a,"단계별 깊이 저장   ·   교체 시 시추 정지   ·   공동 보석 "..(d.gems or 0).."개",160,y+94,W-180,28,17,"74411C",true) end
  return
 end
 local buying=tab==2
 local choices=if buying then {} else table.clone(gear.slots)
 if buying then for i,track in shop.tracks do choices[i]=shop.offer(gear.levels,i) or track[#track] end end
 local pos=if buying then d.row else table.find(choices,gear.active) or 1
 local id=choices[pos]
 local item=shop.tools[id]
 local master=id=="Master" and d.admin
 local function grade(key)
  local t=shop.tools[key]
  return key=="Master" and 5 or math.min(5,math.ceil((t.stage or 1)*5/#shop.tracks[t.row]))
 end
 local level=grade(id)
 local stagePanel=stage(id,level)
 local function choose(i)
  if buying then d.selectRow(i) elseif choices[i]~=gear.active then d.send("toolEquip",choices[i]) end
 end
 if #choices>1 then arrows(stagePanel,function(delta) choose((pos-1+delta)%#choices+1) end) end
 local lv=gear.levels[id] or (buying and gear.levels[shop.tracks[pos][item.stage-1]]) or 1
 local cost=not master and shop.toolFee(id,lv)
 local function rate(l) return math.round(10/shop.interval(id,l,game.Players.LocalPlayer))/10 .."회" end
 local function power(l) return "×"..math.round(shop.power(item,l)*shop.effects(game.Players.LocalPlayer).power*100)/100 end
 local badgeColors={"4C6680","14825F","246CBE","7742AF","AB5618"}
 badge(a,master and "관리자" or id=="Master" and "마스터" or item.stage.."단계",ix,iy+9,81,badgeColors[level])
 label(a,item.name,ix+92,iy,iw-96,44,28,ink,true)
 if master then
  stat(1,"pick","고유 능력","전체 굴착")
  stat(2,"clock","채굴 간격","0.75초")
  stat(3,"range","굴착 범위","64스터드")
 else
  local nextLv=not buying and cost and lv+1
  local ground=item.row==1 and "흙" or item.row==4 and "액체" or "암석"
  local effective=shop.radius(item,game.Players.LocalPlayer)
  local radius=math.round((item.row==1 and effective.soil or item.row==4 and effective.liquid or effective.rock)*100)/100
  stat(1,"clock","초당 타격",rate(lv),nextLv and rate(nextLv))
  stat(2,"pick","타격 위력",power(lv),nextLv and power(nextLv))
  stat(3,"range",ground.." 반경",radius.."스터드")
  badge(stagePanel,"Lv."..lv,9,9,66,navy)
 end
 if buying then
  if shop.offer(gear.levels,pos) then buy("Select"..id,ix,iy+156,iw,58,"구매",item.cost,"cart",function() d.send("toolBuy",id,0) end)
  else maxed(a,ix+67,iy+164,iw-134,"구매 완료") end
 elseif cost then buy("UpgradeTool",ix,iy+156,iw,58,"강화",cost,"up",function() d.send("toolUpgrade",id,lv) end)
 else maxed(a,ix+73,iy+164,iw-146,master and "고정 성능" or "MAX") end
 local y=H-(tall and 171 or 157)
 if not buying then
  do
   local player=game.Players.LocalPlayer
   local rank=player:GetAttribute("LampTier") or 1
   local fee=shop.lampPrices[rank]
   local width=tall and 191 or 261
   local owned=player:GetAttribute("InfiniteBattery")
   local x=W-26-width
   box(a,18,y-204,W-36,62,"FFFFFF",7)
   label(a,"광산모자  Lv."..rank,32,y-201,x-42,27,17,ink,true)
   local duration=shop.lampSeconds[rank]/60 .."분"..(fee and " → "..shop.lampSeconds[rank+1]/60 .."분" or "")
   label(a,owned and "무제한 배터리" or duration.." · 지상 충전",32,y-175,x-42,25,15,"925312",true)
   if owned then maxed(a,W-166,y-192,135,"무제한")
   else
    local available=shop.batteryPass>0
    local span=available and width-69 or width
    if fee then buy("UpgradeLamp",x,y-199,span,51,"강화",fee,"up",function() d.send("lampUpgrade",player.UserId,rank) end)
    else maxed(a,x,y-192,span,"MAX") end
    if available then
     local b=push(a,"InfiniteBattery",x+span+4,y-199,65,51,"97F0CC","1C9168",function()
      game:GetService("MarketplaceService"):PromptGamePassPurchase(player,shop.batteryPass)
     end)
     label(b,"∞ R$",0,0,65,44,17,ink)
    end
   end
  end
  local rank=d.focusTier or 0
  local fee=shop.focusPrices[rank+1]
  local width=tall and 175 or 229
  box(a,18,y-136,W-36,62,"FFFFFF",2)
  box(a,18,y-136,5,62,"496B89",1)
  glyph(a,"clock",52,y-105,31,"496B89")
  label(a,"지상 복귀 시간",87,y-133,W-width-120,27,17,ink,true)
  local reduction=(rank==0 and "0%" or "−"..shop.focusPercent(rank).."%")..(fee and " → −"..shop.focusPercent(rank+1).."%" or "")
  label(a,reduction..(tall and "  ·  "..rank.."/"..#shop.focusPrices or ""),87,y-107,W-width-120,25,16,"5845A3",true)
  if fee then buy("UpgradeFocus",W-26-width,y-131,width,51,"강화",fee,"up",function() d.send("focusUpgrade",d.rigOwner,rank) end)
  else maxed(a,W-166,y-124,135,"MAX") end
  local tier=d.speedTier or 0
  local costAll=shop.speedPrices[tier+1]
  local bwAll=tall and 175 or 229
  box(a,18,y-68,W-36,62,"E9F3FA",2)
  box(a,18,y-68,5,62,"117668",1)
  glyph(a,"pick",52,y-37,31,"117668")
  label(a,"전체 채굴 속도",87,y-65,W-bwAll-120,27,17,ink,true)
  local pct=(tier==0 and "0%" or "+"..shop.speedPercent(tier).."%")..(costAll and " → +"..shop.speedPercent(tier+1).."%" or "")
  label(a,pct..(tall and "  ·  "..tier.."/"..#shop.speedPrices or ""),87,y-39,W-bwAll-120,25,16,green,true)
  if not tall then
   for _,r in {{rank,y-105,"496B89",#shop.focusPrices},{tier,y-37,"117668",#shop.speedPrices}} do
    local step=165/math.max(1,r[4])
    for j=1,r[4] do box(a,326+(j-1)*step,r[2]-6,math.max(1,step-2),12,j<=r[1] and r[3] or "C4D5E4",2) end
    label(a,r[1].."/"..r[4],493,r[2]-14,57,28,17,ink)
   end
  end
  if costAll then buy("UpgradeSpeed",W-26-bwAll,y-63,bwAll,51,"강화",costAll,"up",function() d.send("speedUpgrade",d.rigOwner,tier) end)
  else maxed(a,W-166,y-56,135,"MAX") end
  box(a,18,y,W-36,62,"FFFFFF",2)
  box(a,18,y,5,62,"375575",1)
  d.bag(a,23,y+4)
  local price=not d.admin and shop.bagPrices[d.tier]
  local cap=d.admin and "관리자 전용" or shop.capacity(d.tier,game.Players.LocalPlayer).."칸"..(price and " → "..shop.capacity(d.tier+1,game.Players.LocalPlayer).."칸" or "")
  label(a,d.admin and "무제한 가방" or "가방 용량",87,y+3,tall and 151 or 219,28,18,ink,true)
  label(a,cap,87,y+29,161,27,17,green,true)
  local bw=tall and 175 or 229
  if price then buy("UpgradeBag",W-26-bw,y+5,bw,51,"확장",price,"up",function() d.send("bagUpgrade",id,d.tier) end)
  else maxed(a,W-166,y+12,135,d.admin and "무제한" or "MAX") end
 else
  label(a,"장비 구매",24,y+3,120,31,21,ink,true)
  label(a,"구매하면 바로 장착돼요",145,y+4,W-169,30,17,"48627D",true)
 end
 local strip=rail(a,17,y+(buying and 36 or 65),W-34,buying and 103 or 74,false) strip.Name="EquipmentStrip"
 local step=if buying then (W-34)/4 else math.min((W-36)/#choices,98)
 local border={"91A7BD","51CD91","4BB7F3","BB82F4","ECA239"}
 local function slot(i,key,locked)
  local active=pos==i and not locked
  local height=buying and 96 or 64
  local f=push(strip,"Slot_"..key,(i-1)*step+4,3,step-8,height,nil,nil,function() if locked then d.selectTab(2,shop.tools[key].row) else choose(i) end end)
  box(f,0,0,step-8,height,active and "249E90" or border[grade(key)],8)
  box(f,3,3,step-14,height-6,active and "FFF4C5" or "E0EAF3",6)
  display(f,key,(step-62)/2,5,54,false,locked)
  if locked then glyph(f,"lock",(step-8)/2,32,24,white)
  elseif gear.active==key then box(f,step-31,1,22,22,"079A69",11) glyph(f,"check",step-20,12,16,white) end
  if buying then label(f,shop.tools[key].name,4,61,step-16,29,17,ink) end
 end
 for i,key in choices do slot(i,key,false) end
 local count=#choices
 if not buying then
  for i in shop.tracks do local offer=shop.offer(gear.levels,i) if offer then count+=1 slot(count,offer,true) end end
 end
 strip.CanvasSize=U(count*step,0)
 if not buying then strip.CanvasPosition=Vector2.new(math.max(0,(pos+.3)*step-W+34),0) end
end
return api


-- MineHelmetV1 installed
