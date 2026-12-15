-- Studio only. Run on the Play client. This isolated patch never edits Terrain or the profile.
local run=game:GetService("RunService")
assert(run:IsStudio() and run:IsClient() and game.PlaceId==101836088541822)
local pg=game.Players.LocalPlayer:WaitForChild("PlayerGui")
local old=pg:FindFirstChild("TriangleDigPreview")
if old then old:Destroy() end
local V=Vector3.new
local C=Color3.fromHex
local function make(class,parent,props)
 local obj=Instance.new(class)
 for k,v in props do obj[k]=v end
 obj.Parent=parent
 return obj
end
local gui=make("ScreenGui",pg,{Name="TriangleDigPreview",IgnoreGuiInset=true,DisplayOrder=500,ResetOnSpawn=false})
local shade=make("TextButton",gui,{Text="",AutoButtonColor=false,BackgroundColor3=C("08121F"),BackgroundTransparency=.08,Size=UDim2.fromScale(1,1)})
local frame=make("Frame",shade,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(.94,.94),BorderSizePixel=0,BackgroundColor3=C("132437")})
make("UISizeConstraint",frame,{MaxSize=Vector2.new(1140,920)})
local function round(obj,n) make("UICorner",obj,{CornerRadius=UDim.new(0,n)}) end
round(frame,20)
local function label(name,txt,pos,size,px,color)
 return make("TextLabel",frame,{Name=name,Position=pos,Size=size,Text=txt,BackgroundTransparency=1,TextSize=px,Font=Enum.Font.GothamBold,TextColor3=C(color),TextXAlignment=Enum.TextXAlignment.Left})
end
local title=label("Title","삼각형 지형 테스트",UDim2.fromOffset(22,8),UDim2.fromOffset(260,36),21,"FFE6AD")
local help=label("Help","땅을 누르면 파낼 수 있어요   ·   저장되지 않는 시험 구역",UDim2.fromOffset(22,42),UDim2.new(1,-44,0,22),15,"BCD0E0")
local view=make("ViewportFrame",frame,{Name="TerrainSample",Position=UDim2.fromOffset(12,74),Size=UDim2.new(1,-24,1,-144),BackgroundColor3=C("20394E"),LightDirection=V(.55,-1,.48),LightColor=C("FFEACA"),Ambient=C("B3BDCF"),BorderSizePixel=0})
round(view,12)
local camera=make("Camera",view,{FieldOfView=38})
view.CurrentCamera=camera
local world=make("WorldModel",view,{})
local function button(name,txt,pos,w,color)
 local b=make("TextButton",frame,{Name=name,Position=pos,Size=UDim2.fromOffset(w,40),Text=txt,TextSize=16,Font=Enum.Font.GothamBold,TextColor3=C("FFFFFF"),BackgroundColor3=C(color),BorderSizePixel=0})
 round(b,10)
 return b
end
local close=button("Close","닫기",UDim2.new(1,-88,0,15),70,"395067")
local reset=button("Reset","초기화",UDim2.new(1,-103,1,-55),86,"207D79")
local angle=button("Angle","시점 전환",UDim2.new(1,-211,1,-55),98,"345673")
local stats=label("Depth","",UDim2.new(0,20,1,-55),UDim2.new(1,-240,0,40),17,"FFCF67")
local n,step,limit=18,2.5,12.5
local points,faces,dirty={}, {}, {}
local function id(x,z) return 1+x+z*(n+1) end
local rng=Random.new(347)
for z=0,n do
 for x=0,n do
  local edge=x==0 or z==0 or x==n or z==n
  local dx,dz=0,0
  if not edge then dx=rng:NextNumber(-.45,.45) dz=rng:NextNumber(-.45,.45) end
  local p=V((x-n/2)*step+dx,rng:NextNumber(-.15,.15),(z-n/2)*step+dz)
  points[id(x,z)]={base=p,p=p,edge=edge,adj={}}
 end
end
local function wedge()
 return make("WedgePart",world,{Anchored=true,CanTouch=false,CanCollide=false,CanQuery=false,CastShadow=false,Material=Enum.Material.SmoothPlastic})
end
local function triangle(a,b,c,color,pair)
 local ab,ac,bc=b-a,c-a,c-b
 if ab.Magnitude>ac.Magnitude and ab.Magnitude>bc.Magnitude then a,c=c,a
 elseif ac.Magnitude>bc.Magnitude then a,b=b,a end
 ab,ac,bc=b-a,c-a,c-b
 local right=ac:Cross(ab).Unit
 local up=bc:Cross(right).Unit
 local back=bc.Unit
 local height=math.abs(ab:Dot(up))
 local l,r=pair[1],pair[2]
 l.Size=V(.018,height,math.abs(ab:Dot(back)))
 r.Size=V(.018,height,math.abs(ac:Dot(back)))
 l.CFrame=CFrame.fromMatrix((a+b)/2,right,up,back)
 r.CFrame=CFrame.fromMatrix((a+c)/2,-right,up,-back)
 l.Color=color r.Color=color
end
local function face(i,j,k)
 local f={i,j,k,pair={wedge(),wedge()},shade=rng:NextNumber(-.085,.085)}
 for _,v in {i,j,k} do table.insert(points[v].adj,f) end
 table.insert(faces,f)
 dirty[f]=true
end
for z=0,n-1 do
 for x=0,n-1 do
  local a,b,c,d=id(x,z),id(x+1,z),id(x,z+1),id(x+1,z+1)
  if rng:NextNumber()<.5 then face(a,b,c) face(b,d,c) else face(a,b,d) face(a,d,c) end
 end
end
local function wall(i,j)
 local a,b=points[i].base,points[j].base
 for k,level in {1.8,5.5,9.5,13} do
  local c,d=V(a.X,-level,a.Z),V(b.X,-level,b.Z)
  local color=C(({"B96F45","945234","743D2D","53313A"})[k])
  triangle(a,b,c,color,{wedge(),wedge()})
  triangle(b,d,c,color:Lerp(C("391F1C"),.12),{wedge(),wedge()})
  a,b=c,d
 end
end
for i=0,n-1 do
 wall(id(i,n),id(i+1,n)) wall(id(n,i),id(n,i+1))
 wall(id(i,0),id(i+1,0)) wall(id(0,i),id(0,i+1))
end
local function redraw()
 for f in dirty do
  local a,b,c=points[f[1]].p,points[f[2]].p,points[f[3]].p
  local y=-(a.Y+b.Y+c.Y)/3
  local tint=if y<.3 then C("DB9556") elseif y<2 then C("D6874A") elseif y<5 then C("BA643B") elseif y<8 then C("904935") else C("6C4450")
  local shade=f.shade
  tint=tint:Lerp(C(shade>0 and "FFF2C2" or "391922"),math.abs(shade))
  triangle(a,b,c,tint,f.pair)
 end
 table.clear(dirty)
 local depth=0
 for _,node in points do depth=math.max(depth,node.base.Y-node.p.Y) end
 stats.Text=string.format("최대 깊이  %.1f 스터드",depth)
 gui:SetAttribute("Depth",depth)
end
local function dig(center)
 for _,node in points do
  local p=node.p
  local d=(V(center.X,0,center.Z)-V(p.X,0,p.Z)).Magnitude
  if not node.edge and d<5.8 and p.Y>center.Y-3.7 then
   local y=math.max(node.base.Y-limit,p.Y-3.4*(1-(d/5.8)^2)^1.35)
   node.p=V(p.X,y,p.Z)
   for _,f in node.adj do dirty[f]=true end
  end
 end
 redraw()
end
local function resetGround()
 for _,node in points do node.p=node.base end
 for _,f in faces do dirty[f]=true end
 redraw()
end
local mode=1
local function orient()
 local size=view.AbsoluteSize
 local aspect=size.X/math.max(1,size.Y)
 if frame.AbsoluteSize.X<490 then
  stats.TextSize=12
  help.TextSize=11
  title.TextSize=16
  stats.Position=UDim2.new(0,6,1,-55)
 end
 local v=({V(39,53,55),V(.01,76,.01),V(-59,33,38)})[mode]
 local goal=V(0,-6,0)
 camera.CFrame=CFrame.lookAt(goal+v*math.max(1.18,1.36/math.max(.3,aspect)),goal)
end
local function hitAt(position)
 local size=view.AbsoluteSize
 local xy=position-view.AbsolutePosition-size/2
 local slope=2*math.tan(math.rad(camera.FieldOfView/2))/size.Y
 local origin=camera.CFrame.Position
 local ray=camera.CFrame:VectorToWorldSpace(V(xy.X*slope,-xy.Y*slope,-1)).Unit
 local best=math.huge
 for _,f in faces do
  local a,b,c=points[f[1]].p,points[f[2]].p,points[f[3]].p
  local e1,e2=b-a,c-a
  local h=ray:Cross(e2)
  local det=e1:Dot(h)
  if math.abs(det)<1e-6 then continue end
  local from=origin-a
  local u=from:Dot(h)/det
  if u<0 or u>1 then continue end
  local q=from:Cross(e1)
  local v=ray:Dot(q)/det
  if v<0 or u+v>1 then continue end
  local distance=e2:Dot(q)/det
  if distance>0 and distance<best then best=distance end
 end
 if best<math.huge then return origin+ray*best end
end
local area=make("TextButton",view,{Name="Dig",Text="",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),AutoButtonColor=false})
area.InputBegan:Connect(function(input)
 if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
  local hit=hitAt(Vector2.new(input.Position.X,input.Position.Y))
  if hit then dig(hit) end
 end
end)
angle.Activated:Connect(function() mode=mode%3+1 orient() end)
close.Activated:Connect(function() gui:Destroy() end)
reset.Activated:Connect(resetGround)
view:GetPropertyChangedSignal("AbsoluteSize"):Connect(orient)
orient()
dig(V(-5,0,-1)) dig(V(-2,-2,0)) dig(V(2,-2,1)) dig(V(-1,-5,0))
return {faces=#faces,depth=gui:GetAttribute("Depth")}
