local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local core=workspace.Core52
assert(game.PlaceId==101836088541822)
assert(not game:GetService("RunService"):IsRunning())
local H=.65
local function deck(p,x,z)
 local m=Instance.new("Model")
 m.Name="Foundry Deck"
 local frame=C(x,H,z)*A(0,z>0 and math.pi or 0,0)
 local function part(name,col,w,h,d,cf,mat,solid)
  local v=Instance.new("Part")
  v.Name=name v.Size=V(w,h,d) v.CFrame=frame*cf
  v.Color=Color3.fromHex(col) v.Material=mat or Enum.Material.Metal
  v.Anchored=true v.CanCollide=solid==true v.CanTouch=false v.CanQuery=v.CanCollide
  v.CastShadow=solid==true v.TopSurface=Enum.SurfaceType.Smooth v.BottomSurface=Enum.SurfaceType.Smooth
  v.Parent=m return v
 end
 local function rail(name,col,w,d,cf,h,mat)
  return part(name,col,w,h,d,cf*C(0,h/2,0),mat)
 end
 local W,D=121.6,48.8
 local function base(name,col,w,d,x,z,h)
  return part(name,col,w,h,d,C(x,-h*.5,z),nil,true)
 end
 part("Underframe","18202D",W,.50,D,C(0,-.355,0),nil,true)
 local pw,pd=(W-3.2)/8,(D-3.2)/4
 for i=1,8 do for j=1,4 do
  local u,v=(i-4.5)*pw,(j-2.5)*pd
  base("Steel plate",({"809BB8","849FBF","738CAF","7A94B5"})[((3+j)*math.min(i,9-i)+j*7)%4+1],pw-.155,pd-.155,u,v,.105)
  for _,a in {-1,1} do for _,b in {-1,1} do
   local X,Z=u+a*(pw/2-.56),v+b*(pd/2-.56)
   local pos=frame:PointToWorldSpace(V(X,0,Z))
   local ax,az=math.abs(pos.X),math.abs(pos.Z)
   local open=az<305 or (az>341 and math.abs(X)>23) or math.abs(X)>55
   if open then
    local cf=C(X,0,Z)*A(0,0,math.pi/2)
    for k,color in {"202B39","B0C3D7"} do
     local diam=k==1 and .58 or .315
     local bolt=part(k==1 and "Socket" or "Fastener",color,.035,diam,diam,cf*C(k==1 and .0175 or .0525,0,0))
     bolt.Shape=Enum.PartType.Cylinder
    end
   end
  end end
 end end
 for _,a in {-1,1} do
  base("Side beam","435976",1.6,D,a*60,0,.105)
  base("Edge beam","435976",W-3.2,1.6,0,a*23.6,.105)
  for _,b in {-1,1} do
   local corner=C(a*59.48,0,b*23.08)
   rail("Corner shoe","34465B",2.54,2.54,corner,.095)
   rail("Corner inlay","172330",1.9,.38,corner*C(0,.095,0)*A(0,-a*b*.72,0),.035)
   for j=-1,1 do
    rail("Tie down","64778B",.19,.39,corner*C(j*.49,.095,-b*.78),.035)
   end
  end
 end
 local function lamp(cf)
  rail("Lamp housing","121D2B",7,1.2,cf,.06)
  rail("Frosted lens","C3E9FF",5.45,.41,cf*C(0,.06,0),.04,Enum.Material.Neon)
  for _,a in {-1,1} do rail("Lamp clip","748DA6",.24,.85,cf*C(a*3.06,.06,0),.045) end
 end
 for _,a in {-1,1} do
  for _,b in {-1,1} do lamp(C(a*60,0,b*12.1)*A(0,math.pi/2,0)) end
  lamp(C(a*43.7,0,-23.6))
  for _,u in {14.8,44.4} do lamp(C(a*u,0,23.6)) end
 end
 for _,u in {-29.6,0,29.6} do
  local cf=C(u,0,23.52)
  rail("Hazard cassette","101925",10.8,1.78,cf,.075)
  for j=-3,3 do
   rail("Warning stripe","FFBD24",.78,1.55,cf*C(j*1.29,.075,0)*A(0,-.55*math.sign(u+j*1.29),0),.04,Enum.Material.SmoothPlastic)
  end
  for _,a in {-1,1} do rail("Latch","738399",.28,1.15,cf*C(a*5,.075,0),.04) end
 end
 for _,a in {-1,1} do
  for _,b in {-1,1} do
   local cf=C(a*52.8,0,b*23.6)
   rail("Drain recess","15202E",6.6,1.08,cf,.035)
   for j=-5,5 do rail("Grate","516174",.24,.98,cf*C(j*.56,.035,0),.035) end
  end
 end
 return m
end
local function inside(v,x,z)
 local cf,s=v.CFrame,v.Size
 local e=(cf.XVector:Abs()*s.X+cf.YVector:Abs()*s.Y+cf.ZVector:Abs()*s.Z)*.5
 return math.abs(cf.X-x)<60.8+e.X and math.abs(cf.Z-z)<24.4+e.Z
end
local function plants(p,x,z)
 local found={}
 for _,f in {p["Desert planting"],core.SolidScenery} do
  for _,v in f:GetChildren() do if v:IsA("BasePart") and inside(v,x,z) then table.insert(found,v) end end
 end
 for _,v in p.Palms:GetChildren() do
  local trunk=v:FindFirstChild("Trunk collider",true)
  if trunk and inside(trunk,x,z) then table.insert(found,v) end
 end
 for _,v in p:GetChildren() do if v.Name=="Soil" and inside(v,x,z) then table.insert(found,v) end end
 return found
end
-- Absolute targets make repeated installation safe on the current Core52 layout.
local jobs={}
for _,id in {"A","B","C","D"} do
 local p=core["Plot"..id]
 local sx=if id=="A" or id=="C" then -1 else 1
 local sz=if id=="A" or id=="B" then -1 else 1
 local x,z=sx*219,sz*324.46
 local moves={}
 local function place(name,target)
  local model=p[name]
  local anchor=if model:IsA("Model") then model:GetPivot() else model:FindFirstChild("Counter pad",true).CFrame
  local delta=target-anchor.Position
  assert(delta.Magnitude<15,"Review changed layout: "..model:GetFullName())
  if delta.Magnitude>.001 then table.insert(moves,{model,delta}) end
 end
 place("ReturnPad",V(x,.8035,sz*313))
 place("Upgrade Shop",V(x+sz*29.8038,.659,sz*323.628))
 place("Tool Works",V(x,.65,sz*332.82))
 place("PlotCooler",V(sx*264.8,.65,sz*313))
 place("Ore Exchange",V(x-sz*29,.852,sz*323))
 local floor=deck(p,x,z)
 assert(#floor:GetChildren()==251)
 table.insert(jobs,{p,floor,moves,plants(p,x,z)})
end
for _,job in jobs do
 local p,floor,moves,remove=table.unpack(job)
 local old=p:FindFirstChild(floor.Name)
 if old then old:Destroy() end
 for _,v in remove do v:Destroy() end
 for _,move in moves do
  local model,delta=table.unpack(move)
  if model:IsA("Model") then model:PivotTo(model:GetPivot()+delta)
  else
   for _,v in model:GetDescendants() do
    if v:IsA("BasePart") then v.CFrame+=delta end
   end
  end
 end
 floor.Parent=p
end
game:GetService("ChangeHistoryService"):SetWaypoint("Align foundry decks and counters")
