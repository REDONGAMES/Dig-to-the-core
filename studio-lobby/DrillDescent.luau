-- Local cinematic stage. No changes to lobby terrain or other players.
local V,C,R,H=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromHex
local sin,cos,pi=math.sin,math.cos,math.pi
local base=C(420,-176,0)
local function ramp(t,a,b) return math.clamp((t-a)/(b-a),0,1) end
local function ease(t,a,b) local x=ramp(t,a,b) return x*x*(3-2*x) end
local function pilot(character,stage,step,cabin,part)
 local old=character.Archivable
 character.Archivable=true
 local rig=character:Clone()
 character.Archivable=old
 local root=rig.HumanoidRootPart
 local hum=rig:FindFirstChildOfClass("Humanoid")
 local standing=hum.HipHeight+root.Size.Y/2
 if hum.RigType==Enum.HumanoidRigType.R6 then standing=3 end
 local joints={}
 for _,p in rig:GetDescendants() do
  if p:IsA("BasePart") then
   p.Anchored=p==root
   p.CanCollide=false p.CanTouch=false p.CanQuery=false p.LocalTransparencyModifier=0
  elseif p:IsA("AnimationConstraint") or p:IsA("Motor6D") then
   local frame
   if p:IsA("AnimationConstraint") and p.Attachment0 then
    p.IsKinematic=true
    frame=p.Attachment0.CFrame
   elseif p:IsA("Motor6D") then frame=p.C0 end
   if frame then
    p.Enabled=true
    p.Transform=CFrame.identity
    table.insert(joints,{p,frame.Rotation,p.Name:gsub(" ","")})
   end
  elseif p:IsA("LuaSourceContainer") or p:IsA("BillboardGui") or p:IsA("ParticleEmitter") then p:Destroy()
  end
 end
 hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
 hum.AutoRotate=false hum.EvaluateStateMachine=false
 local animator=hum:FindFirstChildOfClass("Animator")
 if animator then for _,track in animator:GetPlayingAnimationTracks() do track:Stop(0) end end
 rig.PrimaryPart=root
 rig:PivotTo(base*C(0,standing+1.27,12.5))
 rig.Parent=stage
 local thigh=rig:FindFirstChild("RightUpperLeg") or rig:FindFirstChild("Right Leg")
 local torso=rig:FindFirstChild("LowerTorso") or rig:FindFirstChild("Torso") or root
 local function offset(body,n)
  local a=body and body:FindFirstChild(n.."RigAttachment")
  return a and a.Position
 end
 local hip=offset(torso,"RightHip")
 local knee=offset(thigh,"RightKnee")
 local upper=offset(thigh,"RightHip")
 local thighLen=upper and knee and (upper-knee).Magnitude or 1
 local ra,rb=offset(root,"Root"),offset(torso,"Root")
 local hipDrop=hip and ra and rb and -(ra.Y-rb.Y+hip.Y) or root.Size.Y*.5
 local padding,back,sleeve=0,0,0
 for _,v in rig:GetChildren() do
  if v:IsA("Accessory") then
   local handle=v:FindFirstChild("Handle")
   if handle then
    local d=math.clamp((handle.Size.Z-torso.Size.Z)*.35,.025,.28)
    local typ=v.AccessoryType.Name
    if typ=="Pants" or typ=="DressSkirt" or typ=="Shorts" then padding=math.max(padding,d)
    elseif typ=="Back" then back=math.max(back,math.min(.48,handle.Size.Z*.4))
    elseif handle:FindFirstChildOfClass("WrapLayer") then
     sleeve=math.max(sleeve,d) back=math.max(back,d)
    end
   end
  end
 end
 local radius=(thigh and thigh.Size.Z or 1)*.49+padding*.52
 local seated=3.34+hipDrop+radius-.045
 local seatZ=math.max(-2.74+back+torso.Size.Z*.14,-1.52-thighLen+.12)
 local rise=math.clamp(seated+thighLen-(1.27+standing),0,1.85)
 local elbow=1.24
 local spread=.23+sleeve*.34
 local rests={}
 local bind={}
 for _,j in joints do
  local p=j[1]
  if p:IsA("AnimationConstraint") and p.Attachment0 and p.Attachment1 then
   bind[p.Attachment1.Parent]={p.Attachment0.Parent,p.Attachment0.CFrame,p.Attachment1.CFrame,j[3]}
  elseif p:IsA("Motor6D") and p.Part0 and p.Part1 then
   bind[p.Part1]={p.Part0,p.C0,p.C1,j[3]}
  end
 end
 local function seatedFrame(p,angles)
  if p==root then return C(0,seated,seatZ)*R(0,pi,0) end
  local j=bind[p]
  if not j then return C(0,seated,seatZ) end
  return seatedFrame(j[1],angles)*C(j[2].Position)*(angles[j[4]] or CFrame.identity)*j[2].Rotation*j[3]:Inverse()
 end
  for _,side in {-1,1} do
  local n=side==1 and "Right" or "Left"
  local arm=rig:FindFirstChild(n.."LowerArm") or rig:FindFirstChild(n.." Arm")
  if arm then
   local angles={Waist=R(.06,0,0)}
   angles[n.."Shoulder"]=R(.17,0,side*spread)
   angles[n.."Elbow"]=R(elbow,0,0)
   local cf=seatedFrame(arm,angles)
   local a=cf*(offset(arm,n.."Elbow") or V(0,-arm.Size.Y*.27,0))
   local b=cf*(offset(arm,n.."Wrist") or V(0,-arm.Size.Y*.49,0))
   local center=(a+b)*.5
   local length=math.max(.94,(b-a).Magnitude+arm.Size.Y*.83)
   local width=math.clamp(arm.Size.X+sleeve*.65+.26,.57,1.38)
   local y=math.max(3.63,center.Y-arm.Size.Z*.43-sleeve*.29)
   local basis=C(center.X,y,center.Z)*R(0,math.atan2(b.X-a.X,math.max(.25,b.Z-a.Z)),0)
   local function piece(name,delta,size,color,material)
    local p=part(cabin,basis*delta,size,color,material)
    p.Name=n..name
    return p
   end
   local pad=piece("ArmPad",C(0,-.11,0),V(width,.22,length),"334B62")
   local rail=piece("ArmRail",C(0,-.27,0),V(width+.06,.13,length+.03),"172838",Enum.Material.Metal)
   local led=piece("ArmTrim",C(0,-.18,length/2+.02),V(width*.68,.06,.04),"68BEBD",Enum.Material.Neon)
   local post=piece("ArmPost",C(),V(width*.65,.2,length*.49),"243447",Enum.Material.Metal)
   table.insert(rests,{pad,rail,led,post,basis,y,length})
  end
 end
 return function(t,carrier)
  local extend=ease(t,4.88,5.71)
  for _,v in rests do
   local pad,rail,led,post,basis,top,length=table.unpack(v)
   local height=(top-3.6)*extend
   local cf=carrier*basis*C(0,3.6+height-top,0)
   pad.CFrame=cf*C(0,-.11,0)
   rail.CFrame=cf*C(0,-.27,0)
   led.CFrame=cf*C(0,-.18,length/2+.02)
   post.Size=V(post.Size.X,.22+height,post.Size.Z)
   post.CFrame=cf*C(0,-.41-height/2,0)
  end
  local x=ramp(t,1.12,3.67)
  local walk=x-sin(2*pi*x)*.055
  local turn=ease(t,3.45,4.41)
  local mount=ease(t,4.19,4.96)
  local sit=ease(t,4.84,5.73)
  local settle=sin(pi*ease(t,5.5,5.98))
  local bend=1.54*sit
  step.CFrame=carrier*C(0,1.18+rise*mount,.13)
    local stride=ease(t,1.12,1.47)*(1-ease(t,3.28,3.75))
  local phase=walk*6*pi
  local bob=.105*stride*sin(phase)^2+.07*sin(turn*2*pi)^2
  local plant=seatZ+thighLen+.21
  local z=12.5-(12.5-plant)*walk-thighLen*sin(bend)-.21*sit
  local y=1.27+standing+bob+rise*mount+(seated-1.27-standing-rise)*(1-cos(bend))-.055*settle
  local lean=sin(pi*ease(t,4.54,5.76))
  local a={Waist=R(-.09*stride-.31*lean+.06*sit,.18*sin(turn*pi),0),Neck=R(.13*lean-.05*sit+.03*sin(t*2),.37*sin(turn*pi),0)}
  for _,side in {-1,1} do
   local n=side==1 and "Right" or "Left"
   local swing=side*(.53*sin(phase)*stride+.25*sin(turn*4*pi)*sin(turn*pi))
   local knee=.62*math.max(0,side*cos(phase))*stride+.43*math.max(0,side*sin(turn*4*pi))*sin(turn*pi)
   a[n.."Hip"]=R(swing+knee*.45+bend,0,side*(.065+.1*padding)*sit)
   a[n.."Knee"]=R(-knee-bend+.07*sit,0,0)
   a[n.."Ankle"]=R(.33*knee-.07*sit,0,0)
   a[n.."Shoulder"]=R(-swing*.77+.17*sit+.26*lean,0,side*(.09+(spread-.09)*sit))
   a[n.."Elbow"]=R(.16+.15*stride+(elbow-.16)*sit+.2*lean,0,0)
  end
  root.CFrame=carrier*C(.21*sin(pi*turn),y,z)*R(0,pi*turn,0)
  for _,joint in joints do
   local frame=joint[2]
   joint[1].Transform=frame:Inverse()*(a[joint[3]] or CFrame.identity)*frame
  end
 end
end
return function(source,char,stage,cam,black)
 local rng=Random.new(924)
 local function rand(a,b) return rng:NextNumber(a,b) end
 local function part(parent,cf,size,color,mat,kind)
  local p=Instance.new(kind or "Part")
  p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
  p.Size=size p.CFrame=base*cf p.Color=H(color) p.Material=mat or Enum.Material.SmoothPlastic
  p.CastShadow=false p.Parent=parent return p
 end
 local function lamp(parent,pos,col,brightness,range,inside)
  local p=part(parent,C(pos),V(.1,.1,.1),col)
  p.Transparency=1
  local l=Instance.new("PointLight") l.Color=p.Color l.Range=range l.Brightness=brightness l.Parent=p if inside then l.Name="CabinLight" end
 end
 local function copy(name)
  local m=source[name]:Clone()
  m:PivotTo(m:GetPivot()+V(420,0,0))
  m.Parent=stage return m
 end
 local cabin,bit=copy("Lift"),copy("Bit")
 local doors={copy("Left"),copy("Right")}
 local metal,neon=Enum.Material.Metal,Enum.Material.Neon
 local navy,steel,brass,ice="182937","415668","EBA949","89ECF1"
 for i,d in doors do
  local s=i*2-3
  part(d,C(2.62*s,6.1,5.08),V(5.32,11.12,.38),navy,metal)
  part(d,C(2.55*s,10.99,5.7),V(5.13,1.08,1.15),steel,metal)
  part(d,C(2.55*s,1.33,5.76),V(5.13,.85,1.21),steel,metal)
  part(d,C(s*.09,6.32,6.26),V(.21,10.2,.2),navy,metal)
  for k=-1,1 do part(d,C(s*(1.95+.56*k),4.17,6.27)*R(0,0,-.42*s),V(.23,.54,.07),brass) end
  part(cabin,C(5.43*s,6.15,4.7),V(1.32,10.93,2.04),navy,metal)
  part(cabin,C(5.42*s,6.21,5.76),V(.48,10.9,.23),steel,metal)
  for _,y in {2,10.4} do part(cabin,C(5.4*s,y,5.91),V(.68,.54,.21),brass) end
 end
 part(cabin,C(0,11.49,5.44),V(11.65,.99,2.05),navy,metal)
 part(cabin,C(0,11.37,6.49),V(4.64,.14,.05),ice,neon)
 part(cabin,C(0,1.05,6.1),V(11.45,.49,2.7),steel,metal)
 part(cabin,C(0,3.25,-2.81),V(3.4,.18,2.39),"395367")
 part(cabin,C(0,6.26,-3.78),V(3.36,5.77,.46),"384B60")
 for _,x in {-1.52,1.52} do part(cabin,C(x,6.36,-3.5),V(.16,4.73,.12),brass) end
 lamp(cabin,V(1,8,3),"FFE0B4",2.4,14,true)
 lamp(cabin,V(-4,6,-2),"8BDAFF",1.5,12,true)
 lamp(cabin,V(4,7,12),"FFE1C2",3.1,22)
 lamp(cabin,V(-8,-4,7),"ACDEFF",2.65,23)
 lamp(cabin,V(4,-10,5),"FFDCAC",2.6,17)
 local bridge=Instance.new("Model") bridge.Parent=stage
 bridge.PrimaryPart=part(bridge,C(0,.92,12.45),V(8,.68,10.1),navy,metal)
 for i=1,10 do part(bridge,C(0,1.254,6.88+i),V(7.37,.06,.934),steel,metal) end
 for _,s in {-1,1} do
  local strip=part(bridge,C(3.72*s,1.292,12.45),V(.18,.075,9.96),"51D6DF",neon)
  strip.Name="BoardingStrip"
 end
 local soil,stone="896047","505869"
 part(stage,C(0,-72,-24),V(170,225,8),"1A2532")
 for j=0,30 do
  local y=18-j*6.36
  for _,s in {-1,1} do
   part(stage,C(s*27,y,1)*R(rand(-.17,.17),rand(-.24,.24),rand(-.22,.22)),V(17.9,10,13),"36313A",Enum.Material.Slate)
  end
  local col=y>-34 and soil or stone
  for k=-3,3 do
   local cf=C(k*10+rand(-2,2),y+rand(-.9,.9),rand(-18,-15))*R(rand(-.22,.22),rand(-.34,.34),rand(-.24,.24))
   local p=part(stage,cf,V(rand(11,16),rand(7.6,10),rand(6,9)),col,Enum.Material.Slate)
   p.Color=p.Color:Lerp(H("121C26"),rand(.03,.36))
  end
  for _,s in {-1,1} do
   part(stage,C(s*rand(14,16),y,-3)*R(rand(-.21,.21),rand(-.25,.25),rand(-.21,.21)),V(10,rand(8,10),15),col,Enum.Material.Slate)
  end
 end
 -- Embedded finds in the cutaway wall
 local function rubble(cf,x,y,z,w,h,d,angle,col,mat)
  return part(stage,cf*C(x,y,z)*R(rand(-.28,.22),rand(-.28,.28),angle),V(w,h,d),col,mat)
 end
 local function buried(x,y,tilt,side)
  local cf=C(x,y,5.08)*R(-.08,x>0 and -.21 or .18,tilt)
  local dirt={"81583F","865E41","77553F","795540","875E43"}
  for i=1,12 do
   local a=i*pi/6
   rubble(cf,3.25*cos(a),2.9*sin(a),-1.72,rand(2.8,4.4),rand(2.4,3.6),rand(2.5,3.82),a+.35,dirt[i%5+1],Enum.Material.Slate)
  end
  rubble(cf,0,0,-1.32,4.1,4.36,2.74,.08,"72513D",Enum.Material.Slate)
  for i=-3,3 do
   local x0=i*.61
   local edge=-.89+side*.34*x0+rand(-.17,.22)
   rubble(cf,x0,edge-.62,.58,rand(.95,1.64),1.71,1.42,side*.28+rand(-.26,.26),dirt[i+4] or dirt[2],Enum.Material.Slate)
   rubble(cf,x0,edge+.15,1.21,rand(.22,.59),rand(.19,.47),.38,rand(-.6,.6),dirt[4-i] or dirt[1],Enum.Material.Slate)
  end
  rubble(cf,side*1.75,.23,.62,1.52,2.32,1.41,-side*.27,dirt[2],Enum.Material.Slate)
  return cf
 end
 local cf=buried(-12.24,-16.85,.54,-1)
 local function oval(off,sz,col)
  local p=part(stage,cf*off,sz,col)
  p.Shape=Enum.PartType.Ball
 end
 local bone="E6C796"
 oval(C(0,.35,0),V(3.04,2.78,2.25),bone)
 part(stage,cf*C(0,-.51,.56),V(1.88,1.16,.88),bone)
 for _,s in {-1,1} do
  oval(C(s*.64,.29,.986),V(.89,.92,.44),"342720")
  part(stage,cf*C(s*1.03,-.29,.66)*R(0,0,s*.25),V(.55,.44,.41),bone)
 end
 oval(C(0,-.24,1.1),V(.37,.46,.24),"452F24")
 for i=-2,2 do part(stage,cf*C(i*.327,-.92,1.04),V(.28,.42,.24),"F1DBAE") end
 cf=buried(12.7,-26.2,-.83,1)
 oval(C(0,.14,0),V(3,2.88,2.42),"C26D43")
 for _,band in {{1.35,1.02,.6,"8C4329"},{1.68,1.21,.23,"F5B967"},{.2,1.52,.44,"286979"},{-.13,1.49,.13,"F5B967"},{1.8,.92,.05,"452720"}} do
  local p=part(stage,cf*C(0,band[1],0)*R(0,0,pi/2),V(band[3],band[2]*2,band[2]*2),band[4])
  p.Shape=Enum.PartType.Cylinder
 end
 local function seam(x,y,angle,palette,layout)
  local bed=C(x,y,4.96)*R(-.05,x>0 and -.23 or .23,angle)
  for i=-3,3 do
   local q=i*1.24
   rubble(bed,q,.33*sin(i),-1.55,2.83,rand(3.6,5.1),3.23,rand(-.35,.35),i%2==0 and "47505C" or "505869",Enum.Material.Slate)
  end
  for i,spot in layout do
   local u,v,r=table.unpack(spot)
   local cf=bed*C(u,v,.07)*R(rand(-.19,.18),rand(-.22,.24),rand(-.68,.68))
   local w,h=r*1.17,r*rand(.84,1.12)
   part(stage,cf*C(0,0,-.14),V(w*1.16,h*1.16,r*.84),"293440",Enum.Material.Slate)
   part(stage,cf,V(w,h*.71,r*.96),palette[1],metal)
   part(stage,cf,V(w*.73,h,r*.91),palette[1],metal)
   part(stage,cf*C(0,0,.42*r)*R(.11,-.17,.04),V(w*.75,h*.74,r*.27),palette[2],metal)
   part(stage,cf*C(-w*.13,h*.32,r*.52)*R(.38,.15,.13),V(.53*w,.16*h,.09*r),palette[3],Enum.Material.SmoothPlastic)
   if i%2==0 then rubble(cf,.4*w,-.36*h,.41*r,.71*w,.49*h,.44*r,.34,"464C58",Enum.Material.Slate) end
  end
 end
 seam(-12.8,-37,.57,{"246861","49B5A4","94DECA"},{{-2,.16,.72},{-.94,-.29,1.19},{.32,.45,1.66},{1.82,.15,1},{2.6,-.4,.46},{-.36,-1.13,.62}})
 seam(13,-45.5,-.38,{"9F5D22","E3A13F","FFE19A"},{{-2.5,.23,.52},{-1.54,.36,1.07},{-.25,-.21,1.48},{.74,.83,.71},{1.56,.04,1.14},{2.42,-.7,.63},{-1,-1,.52}})
 seam(-13.6,-51.8,-.54,{"355479","6096BE","AAD4E3"},{{-1.51,0,.68},{-.31,.1,1.46},{1,-.23,1.05},{1.92,.32,.53}})
 -- Cutting shoes and opposing spiral edges
 for k=0,11 do
  local cf=R(0,k*pi/6,0)*C(5.55,-2.5,0)*R(.22,0,0)
  part(bit,cf,V(1.32,1.4,1.46),k%3==0 and brass or steel,metal)
  part(bit,cf*C(0,-.74,0),V(1.42,.23,1.52),"C1CCD1",metal)
 end
 for k=0,46 do
  local f=k/46
  local radius=5.68*(1-f)+.52
  local cf=R(0,f*4.6*pi,0)*C(radius,-2.94-f*8.65,0)*R(-math.atan(.6/radius),0,-.16)
  part(bit,cf,V(1.05-f*.62,.43,radius*.34+.17),k%7==1 and brass or "99AFC0",metal)
 end
 local rocks,chips={},{}
 local strataRandom=Random.new(410)
 local function jitter(a,b) return strataRandom:NextNumber(a,b) end
 local function clast(x,y,z,w,h,d,col,rough)
  local cf=base*C(x,y,z)*R(jitter(-.35,.35),jitter(-.46,.46),jitter(-.77,.77))
  local size=V(w,h,d)
  local shape=rough and "Part" or (w<3.4 and "CornerWedgePart" or "WedgePart")
  local p=part(stage,C(),size,col,Enum.Material.Slate,shape)
  p.CFrame=cf
  p.Color=p.Color:Lerp(H("171929"),jitter(0,.26))
  if not rough then cf=cf*R(0,pi,0) p.CFrame=cf end
  return p,cf,size
 end
 -- Cutaway bank: irregular shoulders remain after the central bore clears.
 for _,s in {-1,1} do
  for i=0,21 do
   local depth=i*2.5-5+jitter(-.62,.62)
   local stoneBand=depth>22
   local x=s*(10.22+.56*sin(depth*.44+s)+jitter(-.5,.45))
   clast(x,-12-depth,jitter(-1,1),jitter(4.8,6.1),jitter(4.4,6),jitter(7,9),stoneBand and stone or soil,false)
   clast(x,-12-depth,jitter(2.5,3.6),jitter(2.65,4.5),jitter(2.45,4.1),jitter(1.7,3.4),stoneBand and stone or soil,i%3~=1)
  end
 end
 -- Staggered clasts, each cut at its radial distance from the spindle.
 for row=0,19 do
  local x=-9.6+jitter(-.6,.4)
  while x<9.7 do
   local w=jitter(1.98,3.48)
   local depth=row*2.09+jitter(-.55,.55)
   local px=x+w*.5
   local col=depth>22 and stone or soil
   local z=jitter(-.8,.35)
   local p,cf,size=clast(px,-13.36-depth,z,w*1.64,jitter(3.68,4.83),jitter(5.7,7.48),col,true)
   local radius=math.sqrt(px*px+z*z)
   local at=depth+math.min(10.5,radius*1.54)+jitter(-.68,.68)
   table.insert(rocks,{p,cf,size,at,px,jitter(0,6.28),false})
   x+=w
  end
 end
 -- Fractured outer crust wraps around the exposed front of the auger.
 for row=0,19 do
  local x=-9.6-jitter(0,1.32)
  while x<9.2 do
   local w=jitter(1.04,2.65)
   local px=x+w*.5
   local depth=row*2.07+jitter(-.7,.7)
   local z=3.42+.013*px*px+jitter(-.68,.57)
   local dense=depth+jitter(-1.1,1.1)>22
   local p,cf,size=clast(px,-13.3-depth,z,w*1.35,jitter(2.06,3.49),jitter(1.65,2.96),dense and stone or soil,jitter(0,1)<(dense and .32 or .17))
   local radius=math.sqrt(px*px+.57*z*z)
   local at=depth+math.min(10.4,radius*1.49)+jitter(-.68,.68)
   table.insert(rocks,{p,cf,size,at,px,jitter(0,6.28),true})
   x+=w
  end
 end
 for k=1,33 do
  local w=rand(.11,.54)
  local p=part(stage,C(),V(w,w*.7,w*1.29),"746964",Enum.Material.Slate)
  table.insert(chips,{p,rand(0,1),k%2==0 and 1 or -1,rand(3,8),rand(2,6)})
 end
 local step=part(cabin,C(0,1.18,.13),V(3.37,.2,3.14),steel,metal)
 local move=pilot(char,stage,step,cabin,part)
 local glow={}
 for _,unit in {cabin,doors[1],doors[2],bridge,bit} do
  for _,p in unit:GetDescendants() do
   if p:IsA("Light") then
    p.Enabled=true
    p.Brightness=p.Brightness*.10
   elseif p:IsA("BasePart") then
    if p.Name:match("ArmTrim$") then
     glow[p]=p.Color
    elseif unit~=bridge and (p.Material==Enum.Material.Neon or p.Name=="Lift_Light0") then
     p.Material=Enum.Material.SmoothPlastic
     p.Color=Color3.fromRGB(32,40,52)
    end
   end
  end
 end
 local function travel(t)
  local x=ramp(t,6.87,8.67)
  if x<1 then return 22*x*x*(2-x) end
  local y=ramp(t,8.67,10.47)
  if y<1 then return 22+20*y+2*y*(1-y) end
  local z=t-10.47
  return 42+10*z+58*z*z
 end
 local mixRide=require(script.RideAudio)(stage)
 return function(real)
  local t=real-.8*ramp(real,4.2,6.08)
  mixRide(real,t)
  local dim=ease(real,5.46,6.28)
  local down=travel(t)
  local throttle=ease(t,6.19,7.4)
  local fall=ease(t,10.47,11.66)
  local shake=throttle*(1-fall)*(.035+.027*ease(t,8.57,8.88))
  local carrier=base*C(shake*sin(t*53),-down+shake*.5*cos(t*68),0)
  cabin:PivotTo(carrier)
  local spin=math.max(0,t-6.08)
  bit:PivotTo(carrier*R(0,-(spin-math.min(spin,1)+math.min(spin,1)^2*.5)*12.4-.34*sin(down*.5),0))
  local gap=4.35*(ease(t,.24,1.48)-ease(t,5.48,6.53))
  for i,d in doors do d:PivotTo(carrier*C((i*2-3)*(2.55+gap),0,5.7)) end
  local sealed=t>=6.53 and gap<=0 and (doors[1]:GetPivot().Position-doors[2]:GetPivot().Position).Magnitude<=5.101
  local rise=sealed and ease(t,6.65,7.08) or 0
  for p,c in glow do p.Color=c:Lerp(Color3.new(),.76-.13*rise) end
  bridge:PivotTo(base*C(0,.92-6*ease(t,5.1,5.56),12.45+35*ease(t,5.12,6.55)))
  move(real,carrier)
  for _,v in rocks do
   local p,cf,size,at,x,phase,front=table.unpack(v)
   if down>at-2.4 and not v.done then
    local f=ease(down,at-2.4,at+2.6)
    if f>=1 then
     p.Transparency=1 v.done=true
    else
     local dx=cos(phase)*.43+(x<0 and -1 or 1)*.74
     if front then
      local turn=f*.91
      p.Size=size*(1-.93*f*f)
      p.CFrame=cf*R(turn*sin(phase),turn,turn*dx)+V(f*dx*1.64,.78*f-2.18*f*f,1.08*f)
     else
      p.Size=size*(1-f*.94)
      p.CFrame=cf+V(dx*f,-.64*f,sin(phase)*f)
     end
    end
   end
  end
  local color=H(soil):Lerp(H(stone),ease(t,8.67,8.95))
  for _,v in chips do
   local p,delay,s,x,y=table.unpack(v)
   local q=(t*1.72+delay)%1
   p.Color=color
   p.Transparency=math.max(q,ease(t,10.54,10.78),1-ease(t,6.87,7.04))
   local a=delay*6.28+spin*1.7
   local spread=math.min(5.48,down*.63)*(.63+.37*math.abs(sin(a)))
   p.CFrame=carrier*C(s*(spread+x*q),-11+spread*1.43+q*y*2-13*q*q,4.2+1.4*cos(a)+q)*R(q*7,q*12,delay)
  end
  local out=ease(t,5.28,7.22)
  local walk=ease(t,0,4.88)
  local focus=V(0,5.57-.37*walk-out*5.62,6.5*(1-walk))
  local view=V(-5.5+6.32*walk,7.55-1.93*walk,26-10*walk)
  view=view:Lerp(V(4.8*cos((t-7)*.68),.8+1.2*sin(t),32.6),out)
  local origin=V(420,-176-down+math.max(0,down-44)*.46,0)
  cam.FieldOfView=54-7*walk+10*out+15*fall
  cam.CFrame=C(origin+view,origin+focus+V(shake*.27,shake*.3,0))
  black.BackgroundTransparency=math.min(ease(t,0,.29),1-ease(t,11.02,11.66))*(1-.095*dim)
 end
end
