local player=game.Players.LocalPlayer
local gui=player:WaitForChild("PlayerGui")
local catalog=require(game.ReplicatedStorage:WaitForChild("ToolCatalog")).relics
local book=script.Parent:WaitForChild("AncientRelicBook")
local run=game:GetService("RunService")
local U,C=UDim2.fromOffset,Color3.fromHex
local function make(kind,parent,props)
 local o=Instance.new(kind)
 for k,v in props do o[k]=v end
 o.Parent=parent
 return o
end
local function box(p,x,y,w,h,c,r)
 local f=make("Frame",p,{BorderSizePixel=0,Position=U(x,y),Size=U(w,h),BackgroundColor3=C(c)})
 if r then make("UICorner",f,{CornerRadius=UDim.new(0,r)}) end
 return f
end
local function stroke(p,c,w,a)
 return make("UIStroke",p,{Thickness=w,Color=C(c),Transparency=a or 0})
end
local function fade(p,c1,c2,angle)
 make("UIGradient",p,{Color=ColorSequence.new(C(c1),C(c2)),Rotation=angle})
end
local function label(p,s,x,y,w,h,size,color)
 local t=make("TextLabel",p,{BackgroundTransparency=1,Text=s,Font=Enum.Font.BuilderSansExtraBold,TextScaled=true,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=C(color),Position=U(x,y),Size=U(w,h)})
 make("UITextSizeConstraint",t,{MaxTextSize=size})
 return t
end
local meter
local function hideMeter()
 if not meter then return end
 meter.conn:Disconnect()
 meter.screen:Destroy()
 meter=nil
end
local function updateMeter(id,pct,goal)
 if meter and meter.id~=id then hideMeter() end
 if not meter then
  local name
  for _,r in catalog do if r[1]==id then name=r[3] break end end
  if not name then return end
  local screen=make("ScreenGui",gui,{Name="RelicExcavation",DisplayOrder=332,IgnoreGuiInset=true,ResetOnSpawn=false})
  local card=box(screen,0,0,392,93,"FFFFFF",15)
  card.AnchorPoint=Vector2.new(.5,0)
  fade(card,"20354C","0A1022",32)
  local edge=stroke(card,"EBC57E",1.5)
  local scale=make("UIScale",card,{})
  local jewel=box(card,18,21,11,11,"FCD087",2) jewel.Rotation=45
  local core=box(jewel,3,3,5,5,"735230",1)
  label(card,name,41,8,214,31,21,"FFF6E2")
  local digits=label(card,"",255,5,120,36,26,"FFDA92")
  digits.TextXAlignment=Enum.TextXAlignment.Right
  local track=box(card,17,44,358,11,"060D1C",6)
  local fill=box(track,0,0,0,11,"FFFFFF",6)
  local grad=make("UIGradient",fill,{})
  local mark=box(track,0,-3,3,17,"FFF9DD",2)
  local pin=box(mark,-2,-2,7,7,"FFF2C6",1) pin.Rotation=45
  stroke(mark,"38261A",1,.3)
  local note=label(card,"",17,61,235,24,17,"D0E0F2")
  local tag=label(card,"",236,61,139,24,17,"F5CD83")
  tag.TextXAlignment=Enum.TextXAlignment.Right
  local state={id=id,screen=screen,digits=digits,edge=edge,jewel=jewel,tag=tag,note=note,mark=mark,grad=grad,fill=fill,shown=0}
  meter=state
  state.conn=run.RenderStepped:Connect(function(dt)
   if not screen.Parent or time()-state.last>1.25 then hideMeter() return end
   local sz=screen.AbsoluteSize
   scale.Scale=math.min(1.08,(sz.X-24)/392,math.max(.69,sz.Y/535))
   card.Position=UDim2.new(.5,0,0,math.clamp(sz.Y*.105,54,88))
   card.Visible=not (gui:FindFirstChild("RigDiscovery") or gui:FindFirstChild("AncientRelicReward") or gui:FindFirstChild("CoreArrival"))
   state.shown+=(state.pct-state.shown)*(1-math.exp(-15*dt))
   fill.Size=U(math.round(358*state.shown/100),11)
   fill.Visible=state.pct>0
  end)
 end
 local m=meter
 m.last=time()
 if m.pct==pct and m.goal==goal then return end
 m.pct,m.goal=pct,goal
 local ready=pct>=goal
 local tone=ready and "79F3CD" or "FFD182"
 m.edge.Color=C(tone) m.jewel.BackgroundColor3=C(tone)
 m.digits.Text=pct.."%" m.digits.TextColor3=C(tone)
 m.grad.Color=ColorSequence.new(C(ready and "20B5AC" or "F28A36"),C(tone))
 m.mark.Position=U(math.round(358*goal/100)-1,-3)
 m.note.Text=ready and "유물 회수 버튼을 길게 누르세요" or "유물 노출도  ·  "..(goal-pct).."%p 더 필요"
 m.tag.Text=ready and "회수 가능" or "회수 기준  "..goal.."%"
 m.tag.TextColor3=C(tone)
end
local active
local function display(screen,r,index,mask,depthFound)
 local duration=depthFound and 6 or 4.2
 local card=box(screen,0,0,500,150,"FFFFFF",21)
 card.Name="Discovery"
 card.AnchorPoint=Vector2.new(.5,0)
 local scale=make("UIScale",card,{Scale=1})
 fade(card,"263753","090E20",25)
 stroke(card,"FAD48B",2)
 local inner=box(card,5,5,490,140,"101527",17)
 inner.BackgroundTransparency=1
 stroke(inner,"EDC784",1,.65)
 local disc=box(card,11,9,132,132,"FFFFFF",70)
 fade(disc,"785239","182038",70)
 stroke(disc,"F8D18C",1.6,.18)
 local ring=box(disc,8,8,116,116,"FFFFFF",60)
 fade(ring,"384769","0C1426",70)
 stroke(ring,"F7C770",1,.46)
 for i=0,23 do
  local a=math.pi*i/12
  local big=i%3==0
  local tick=box(disc,66+62*math.sin(a),66-62*math.cos(a),big and 3 or 1,big and 7 or 4,"FFDA90",1)
  tick.AnchorPoint=Vector2.one*.5 tick.Rotation=i*15
 end
 local vp=make("ViewportFrame",card,{Name="Relic",Position=U(12,10),Size=U(130,130),BackgroundTransparency=1,Ambient=C("D8D8DC"),LightColor=C("FFF3CB"),LightDirection=Vector3.new(-.6,-.8,-.4)})
 local model=book:WaitForChild(r[1],3):Clone()
 model.Parent=vp
 local cf,sz=model:GetBoundingBox()
 local cam=make("Camera",vp,{FieldOfView=28})
 vp.CurrentCamera=cam
 local lens=math.tan(math.rad(14))
 local yaw=sz.Z>sz.X and 1.23 or .34
 local function pose(a)
  local rot=cf.Rotation*CFrame.Angles(0,a,0)*CFrame.Angles(-.27,0,0)
  local dist=0
  for i=-1,1,2 do for j=-1,1,2 do for k=-1,1,2 do
   local q=rot:VectorToObjectSpace(cf:VectorToWorldSpace(sz*Vector3.new(i,j,k)*.5))
   dist=math.max(dist,q.Z+math.sqrt(q.X*q.X+q.Y*q.Y)/lens)
  end end end
  cam.CFrame=CFrame.new(cf.Position)*rot*CFrame.new(0,0,dist*1.11)
 end
 if depthFound then
  local status=box(card,158,14,96,25,"FFB552",7)
  for j=0,1 do box(status,10+5*j,7,3,11,"46250B",1) end
  label(status,"시추 정지",26,0,65,25,18,"392008")
  local dep=tostring(math.round(depthFound)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")
  label(card,"깊이  "..dep.." 스터드",267,14,207,25,17,"FFDA92").TextXAlignment=Enum.TextXAlignment.Right
  label(card,r[3].." 발견!",157,42,320,35,28,"FFF5D8").Name="RelicTitle"
  label(card,"표면을 70% 이상 드러내면 회수할 수 있어요.",158,76,322,24,18,"E5ECF8")
  local action=box(card,158,108,316,26,"183D44",8)
  stroke(action,"69DBC6",1,.55)
  label(action,"①  유물 회수",24,0,115,26,17,"BCFFEB")
  label(action,"→",142,0,26,26,19,"60CFB8")
  label(action,"②  시추 재개",190,0,119,26,17,"BCFFEB")
 else
 local badge=box(card,159,19,8,8,"FFCE75",1) badge.Rotation=45
 label(card,string.format("고대 유물   /   %02d",index),177,11,159,23,15,"FFDA92")
 local depth=tostring(r[2]):reverse():gsub("^(%d%d%d)","%1,"):reverse()
 label(card,depth.." 스터드",333,11,142,23,15,"B3C8E5").TextXAlignment=Enum.TextXAlignment.Right
 local last=utf8.codepoint(r[3],utf8.offset(r[3],-1))
 local particle=if last>=0xAC00 and last<=0xD7A3 and (last-0xAC00)%28~=0 then "을" else "를"
 local title=label(card,r[3]..particle.." 얻었습니다!",157,34,324,37,25,"FFFAE7")
 title.Name="RelicTitle"
 local count=0
 for i=1,#catalog do
  local found=bit32.btest(mask,2^(i-1))
  if found then count+=1 end
  local pip=box(card,270+(i-1)*21,81,17,6,found and "FFCF79" or "425571",3)
  if i==index then stroke(pip,"FFE9AC",1) end
 end
 label(card,"부지 도감  "..count.." / "..#catalog,159,72,108,22,15,"CEDCEF")
 local perk=box(card,158,104,316,29,"103A40",8)
 stroke(perk,"54DDC0",1,.58)
 label(perk,"부지 효과",12,1,72,26,15,"79EBCF")
 box(perk,84,6,1,17,"427678")
 label(perk,r[4],96,1,212,26,17,"BCFFEA")
 end
 local line=box(card,23,146,454,2,"FFDA88",1)
 local start=time()
 repeat
  local t=time()-start
  local size=screen.AbsoluteSize
  local z=math.min(1.1,(size.X-20)/500,math.max(.68,size.Y/540))
  local intro=1-(1-math.min(t/.38,1))^4
  local leave=math.clamp((t-duration+.35)/.35,0,1)^2
  scale.Scale=z*(.9+.1*intro)
  card.Position=UDim2.new(.5,0,0,math.min(78,size.Y*.14)-(1-intro+leave)*(166*z+84))
  pose(yaw+.26*math.sin(t*1.45-.8))
  line.Size=U(454*math.clamp(1-t/duration,0,1),2)
  run.RenderStepped:Wait()
 until not screen.Parent or time()-start>=duration or active.cancelled
 card:Destroy()
end
local queue={}
local busy=false
return function(id,mask,depthFound,goal)
 if goal then updateMeter(id,mask,goal) return end
 if not depthFound and meter and meter.id==id then hideMeter() end
 if active and active.id==id and active.discovery then
  if depthFound then return end
  active.cancelled=true
 end
 for j=#queue,1,-1 do
  if catalog[queue[j][1]][1]==id and queue[j][3] then table.remove(queue,j) end
 end
 for i,r in catalog do
  if r[1]==id then table.insert(queue,{i,mask or player:GetAttribute("PlotRelicMask") or 0,depthFound}) break end
 end
 if busy or #queue==0 then return end
 busy=true
 task.spawn(function()
  while #queue>0 do
   local item=table.remove(queue,1)
   local index,progress,depth=item[1],item[2],item[3]
   active={id=catalog[index][1],discovery=depth~=nil}
   local screen=make("ScreenGui",gui,{Name=depth and "RigDiscovery" or "AncientRelicReward",ResetOnSpawn=false,DisplayOrder=340,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,IgnoreGuiInset=true})
   local ok,err=pcall(display,screen,catalog[index],index,progress,depth)
   active=nil
   screen:Destroy()
   if not ok then warn(err) end
  end
  busy=false
 end)
end
