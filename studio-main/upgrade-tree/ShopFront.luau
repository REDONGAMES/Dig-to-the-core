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
 local a=new("TextLabel",p,{Text=tostring(str),Position=U(x,y),Size=U(w,h),BackgroundTransparency=1,Font=Enum.Font.GothamBlack,TextColor3=C(c or ink),TextScaled=true,TextWrapped=false,TextXAlignment=left and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center})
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
  box(b,0,1,w,h,navy,10).ZIndex=1
  f.ZIndex=2
  box(b,3,3,w-6,h-6,base,8).ZIndex=1
  box(f,3,3,w-6,h-11,c,8)
  box(f,10,5,w-20,3,c==gold and "FFF3A6" or white,2).BackgroundTransparency=.32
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
function api.payout(wallet,coin,amount,start,finish,origin)
 if not wallet or not wallet.Visible then return end
 local balance=wallet.Personal.Balance
 local endPos=wallet.Personal.Coin.AbsolutePosition+wallet.Personal.Coin.AbsoluteSize*.5
 local parent=wallet.Parent
 local number=label(parent,"+"..cash.format(amount),endPos.X,endPos.Y+18,150,36,23,gold)
 number.ZIndex=90 number.TextStrokeTransparency=.1 number.TextStrokeColor3=C(navy)
 tween(number,1.1,{Position=number.Position+U(0,24),TextTransparency=1,TextStrokeTransparency=1})
 game.Debris:AddItem(number,1.2)
 for i=1,6 do
  local a=picture(parent,coin,origin.X-20+(i-3)*12,origin.Y-20,41)
  a.ZIndex=89 tween(a,.32+i*.055,{Position=U(endPos.X-14,endPos.Y-14),Size=U(28,28)})
  game.Debris:AddItem(a,.32+i*.055)
 end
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
local function upgradeTree(d)
 local me=game.Players.LocalPlayer
 local tall=d.w/d.h<1.12
 local scale=math.min(d.w/(tall and 420 or 805),d.h/(tall and 616 or 512))
 local W,H=d.w/scale,d.h/scale
 local cx,cy=W*.5,H*.50
 local a=box(d.canvas,d.w/2,d.h/2,W,H,nil,nil,nil,"ImageButton")
 a.Name="Dialog" a.AnchorPoint=Vector2.new(.5,.5) a.ZIndex=6 a.AutoButtonColor=false a.ClipsDescendants=true
 local blur=new("BlurEffect",workspace.CurrentCamera,{Name="UpgradeDefocus",Size=11})
 a.Destroying:Once(function() blur:Destroy() end)
 local zoom=new("UIScale",a,{Scale=scale})
 if d.animate=="open" then
  mapState={z=1}
  zoom.Scale=scale*.9 tween(zoom,.18,{Scale=scale})
 end
 local state=mapState
 local rows={
  {"채굴 속도","pick","FF815D","FFE1D4","speedUpgrade",d.speedTier or 0,shop.speedPrices,shop.speedPercent,"초당 타격"},
  {"이동 속도","right","52E1AB","D9FFF0","moveUpgrade",d.moveTier or 0,shop.movePrices,shop.movePercent,"걷기 · 달리기"},
  {"텔포 속도","clock","BA93FF","F1E5FF","focusUpgrade",d.focusTier or 0,shop.focusPrices,shop.focusPercent,"복귀 대기 시간"},
  {"채굴 범위","range","56C6FF","DDF5FF","rangeUpgrade",d.rangeTier or 0,shop.rangePrices,shop.rangePercent,"굴착 반경"},
 }
 local function caption(p,str,x,y,w,h,sz,c)
  local t=label(p,str,x-w/2,y-h/2,w,h,sz,c)
  new("UIStroke",t,{Thickness=2,Color=C("0D182C")}) return t
 end
 local function hex(p,x,y,w,c)
  for _,angle in {0,60,120} do box(p,x-w/2,y-w*.289,w,w*.578,c,w*.073,angle) end
 end
 local function pos(i,j)
  local sign=i%2==1 and -1 or 1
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
   local x,y=pos(i,math.min(5,rows[i][6]+1))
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
  local maxShown=math.min(5,level+2)
  for j=1,maxShown do
   local x,y=pos(i,j)
   local px,py=0,0
   if j>1 then px,py=pos(i,j-1) end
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
  local maxShown=math.min(5,level+2)
  local dir=i%2==1 and -1 or 1
  local v=i<=2 and -1 or 1
  for j=1,maxShown do
   local x,y=pos(i,j)
   local done=j<=level
   local locked=j>level+1
   local active=state.focus==i and j==math.min(5,level+1)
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
   hex(b,58,62,110,"101A2E")
   hex(b,58,59,102,locked and C(color):Lerp(C("152037"),.55):ToHex() or color)
   hex(b,58,59,90,locked and C(color):Lerp(C("10172D"),.83):ToHex() or done and "19334B" or r[4])
   if locked then
    label(b,"?",22,25,72,66,48,color)
   elseif done then
    glyph(b,"check",58,42,29,color)
    label(b,percent(i,j),9,56,98,37,22,white)
   else
    glyph(b,r[2],58,29,25,navy)
    label(b,percent(i,j),8,41,100,30,22,ink)
    picture(b,d.coin,23,71,21)
    label(b,cash.format(r[7][j]),45,68,48,26,17,"903B21")
   end
   if (not state.focus and j==1) or active then
    caption(plane,r[1],x,y+v*76,135,30,21,color)
   end
  end
 end
 local core=box(plane,-58,-62,116,124,nil,nil,nil,"ImageButton")
 core.Name="MapCenter" core.AutoButtonColor=false core.Activated:Connect(home)
 hex(core,58,64,114,"0E1829") hex(core,58,61,105,gold) hex(core,58,61,89,"172B43")
 local face=picture(core,"rbxthumb://type=AvatarHeadShot&id="..me.UserId.."&w=150&h=150",17,20,82)
 face.BackgroundColor3=C("8CBEF3") face.BackgroundTransparency=0
 new("UICorner",face,{CornerRadius=UDim.new(1,0)})
 glyph(a,"up",34,25,31,"6BFFD1")
 caption(a,"업그레이드",119,24,139,40,25,white)
 local close=push(a,"Close",W-60,1,53,48,"FF5264","B72746",d.close)
 glyph(close,"x",26,21,28,white)
 if state.focus then
  local i=state.focus local r=rows[i] local n=r[6]
  local x,y=pos(i,math.min(5,n+1))
  caption(plane,r[9].."  "..percent(i,n)..(n<5 and " → "..percent(i,n+1) or "  MAX"),x,y+(i<=2 and 82 or -82),310,32,21,white)
  local back=push(a,"ReturnToMap",13,H-56,tall and 90 or 127,49,"DCF0FF","739DC4",home)
  label(back,"전체 보기",6,0,tall and 78 or 115,42,18,ink)
  local bw=tall and 192 or 255
  local c=push(a,"ConfirmUpgrade",W-bw-12,H-58,bw,51,gold,"EE891A",n<5 and function() choose(i) end or nil)
  if n<5 then
   label(c,"강화",9,0,bw*.4,44,21,ink)
   picture(c,d.coin,bw*.43,7,30)
   label(c,cash.format(r[7][n+1]),bw*.43+31,0,bw*.57-39,44,21,ink)
  else label(c,"최대 강화",0,0,bw,44,21,ink) end
  caption(a,n.." / 5",W/2-(tall and 45 or 0),H-34,81,33,20,r[3])
 else
  caption(a,sum.." / 20  강화 완료",cx,H-30,246,37,21,white)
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
 local dark=sale and "08655D" or "7E3B22"
 local top=sale and "0BB59D" or "FA8724"
 local light=sale and "82F7D3" or "FFD778"
 box(a,0,6,W,H,navy,18)
 box(a,0,0,W,H,navy,18)
 box(a,5,5,W-10,H-10,dark,14)
 box(a,8,8,W-16,H-18,"F4F8FC",11)
 box(a,5,5,W-10,65,dark,12)
 box(a,5,4,W-10,59,top,12)
 box(a,15,6,W-30,4,light,2)
 for _,side in {-1,1} do
  for i=0,1 do
   local b=box(a,W/2+side*(tall and 94 or 133)+side*i*16,16,9,36,dark,1,side*25)
   b.BackgroundTransparency=.75
  end
  local x=side<0 and 90 or W-84
  if not tall then box(a,x-7,26,14,14,navy,5,45) box(a,x-4,28,8,8,"C9DEEB",3,45) line(a,x,32,7,2,"687A8E",30) end
 end
 box(a,12,0,64,64,navy,13,-7)
 box(a,16,4,56,55,dark,10,-7)
 emblem(a,sale and "cart" or "pick",6,-7,76)
 local title=sale and "자원 판매" or "도구 상점"
 label(a,title,W/2-100,12,200,50,33,navy)
 local head=label(a,title,W/2-100,9,200,50,33,white)
 new("UIStroke",head,{Color=C(navy),Thickness=2})
 local close=push(a,"Close",W-62,8,51,49,"FF5264","B72746",d.close)
 glyph(close,"x",25,22,31,white)
 if d.notice then result(a,W,H,d.notice,d.ok) end

 if sale then
  local total=shop.saleValue(ores.quote(d.ores),game.Players.LocalPlayer)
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
  label(headers,"보유 자원",32,0,120,38,17,white,true)
  fields(headers,false,"수량","단가","판매 금액")
  local list=rail(a,15,118,W-30,foot-122,true) list.Name="SaleItems"
  local count=0
  for _,item in ores.goods do
   local qty=d.ores[item.key] or 0
   if qty>0 then
    local row=box(list,0,count*62,W-43,62,count%2==0 and white or "E8F7F3")
    row.Name=item.key
    if item.terrain then
     local icon=api.terrainIcon(row,item)
     icon.Position=U(7,5)
     icon.Size=U(54,52)
    else d.ore(row,item) end
    local name,depth=item.label:match("^(.-)%s*·%s*(.+)$")
    label(row,name or item.label,69,4,x1-77,31,19,ink,true)
    label(row,(item.terrain and "지층" or "광물")..((depth or item.depth) and "  ·  "..(depth or item.depth).."스터드" or ""),69,32,x1-73,24,14,"506B79",true)
    fields(box(row,-15,0,W,62),true,qty,cash.format(item.price),cash.format(cash.times(item.price,qty)))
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
    label(a,"판매할 자원이 없어요",18,y+20,W-36,36,22,dark)
   end
  end
  box(a,12,foot,W-24,H-foot-15,"11384A",6)
  local bw=tall and 190 or 277
  label(a,"총 "..d.used.."개"..(shop.effects(game.Players.LocalPlayer).sale>0 and "  ·  +10%" or ""),30,foot+7,190,25,18,"95F4D7",true)
  picture(a,d.coin,25,foot+32,44)
  label(a,cash.format(total),76,foot+26,W-bw-108,54,35,"FFF3A6",true).Name="SaleTotal"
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
  glyph(f,({"up","cart","rig","cool"})[i],tall and 14 or 25,21,tall and 16 or 24,on and "8A411B" or "42607E")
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
  local f=push(a,name,x,y,w,h,gold,"ED8816",fn)
  glyph(f,key,25,h/2-3,26,"8D4718")
  label(f,verb,43,0,w*.44-40,h-6,21,ink)
  local sz=math.min(h-8,38)
  picture(f,name=="UpgradeRig" and d.gem or d.coin,w*.46,(h-6-sz)/2,sz)
  label(f,cash.format(amount),w*.46+sz+2,0,w*.54-sz-10,h-6,25,ink)
 end
 local function stage(id,level)
  local f=box(a,sx,sy,sw,sh,"FFECC6",12)
  f.ClipsDescendants=true
  local palette={"FFF2D6","DDF8E9","D7EFFF","EAE0FF","FFE5AB"}
  f.BackgroundColor3=C(palette[level])
  for i=1,12 do
   local angle=i*math.pi/6
   local l=line(f,sw/2+math.sin(angle)*116,sh/2+math.cos(angle)*116,19,188,white,-i*30)
   l.BackgroundTransparency=.77
  end
  local shadow=viewport(f,sw/2-103,sh-37,206,40)
  shadow.CurrentCamera.CFrame=F(0,0,5)
  shadow.ImageTransparency=.78
  for i=1,3 do new("Part",shadow,{Anchored=true,Shape=Enum.PartType.Ball,Size=V(8-i,.98-i*.17,.2+i*.12),Color=C(({"BFA786","947A60","604B45"})[i])}) end
  if level>=3 then
   for i=1,level do glow(f,sw/2+(-1)^i*(88+12*(i%3)),28+i*29,level==5 and "F7971C" or white) end
  end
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
 local cost=not master and shop.upgrades[lv]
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
   box(a,18,y-204,W-36,62,"FFF2CC",7)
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
  box(a,18,y-136,5,62,"6951BA",1)
  glyph(a,"clock",52,y-105,31,"6951BA")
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
   for _,r in {{rank,y-105,"6951BA"},{d.speedTier or 0,y-37,"117668"}} do
    for j=1,5 do box(a,302+j*31,r[2]-6,26,12,j<=r[1] and r[3] or "C4D5E4",2) end
    label(a,r[1].."/5",497,r[2]-14,49,28,17,ink)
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
  box(f,0,0,step-8,height,active and "FFAE13" or border[grade(key)],8)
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
