-- Apply after ApplyCommunityLocation. Preserve the paving, ponds and central sightline.
assert(game.PlaceId==85006610134536 and not game:GetService("RunService"):IsRunning())
local a=workspace.Aurum
assert(a.Rewards.Vault:GetAttribute("ClubEntry"))
if a:FindFirstChild("LobbyLandscaping") then return "Already installed" end
local V=Vector3.new
local function flat(v) return V(v.X,0,v.Z) end
local garden=Instance.new("Folder")
garden.Name="LobbyLandscaping"
local function copy(model,delta)
 local clone=model:Clone()
 for _,key in {"BeforeGardenLayout","BeforeClubMove","BeforeDailyMove"} do clone:SetAttribute(key,nil) end
 clone:PivotTo(delta*model:GetPivot())
 clone.Parent=garden
 return clone
end
local shifts={}
local function shiftPlant(p,d)
 shifts[p]=d
 local center=flat(p:GetPivot().Position)
 for _,g in a.PlantGuards:GetChildren() do
  if (flat(g.Position)-center).Magnitude<.05 then shifts[g]=d end
 end
end
local templates={}
local rng=Random.new(2753)
for _,p in a.Botanical:GetChildren() do
 local v=p:GetPivot().Position
 if p:GetAttribute("BeforeClubMove") then
  -- Reflect the former western pond border into the empty eastern crescent.
  shiftPlant(p,V(254-2*v.X,0,math.min(0,92-v.Z)))
 elseif v.X>153 and v.X<157 and v.Z>98 and v.Z<103 then
  shiftPlant(p,V(5,0,1))
 end
 if not templates[p.Name] or p:GetBoundingBox().Position.X<templates[p.Name]:GetBoundingBox().Position.X then templates[p.Name]=p end
end
local function plant(name,x,z,h,y)
 local p=templates[name]:Clone()
 p:SetAttribute("BeforeGardenLayout",nil)
 local _,s=p:GetBoundingBox()
 p:ScaleTo(p:GetScale()*h/s.Y)
 local cf=p:GetBoundingBox()
 p:PivotTo(CFrame.new(x,y+h*.5,z)*CFrame.Angles(0,rng:NextNumber(0,6.28),0)*cf:Inverse()*p:GetPivot())
 for _,q in p:GetChildren() do if q:IsA("BasePart") then q.CanCollide=false q.CanTouch=false q.CanQuery=false end end
 local item=p:GetChildren()[1]
 if #p:GetChildren()==1 and item:IsA('BasePart') then item.Parent=garden p:Destroy() else p.Parent=garden end
end
local function turf(x,z,rx,rz,angle,h,color)
 local p=Instance.new("Part")
 p.Name="Lawn"
 p.Anchored=true
 p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false
 p.Size=V(1,1,1)
 p.CFrame=CFrame.new(x,.13,z)*CFrame.Angles(0,math.rad(angle),0)
 p.Color=Color3.fromHex(color or "689E50")
 p.Material=Enum.Material.SmoothPlastic
 local mesh=Instance.new("SpecialMesh")
 mesh.MeshType=Enum.MeshType.Sphere
 mesh.Scale=V(rx*2,h*2,rz*2)
 mesh.Parent=p p.Parent=garden
end
local function clump(x,z,scale)
 local yaw=rng:NextNumber(0,math.pi*2)
 for i,row in {{0,0,"Bush",3.1},{2,1.4,"Grass",1.95},{-1.7,1,"Rosette",1.6},{1,-1.8,"Pebble",1.3},{-2.4,-.8,"Grass",2.4}} do
  local offset=CFrame.Angles(0,yaw,0)*V(row[1],0,row[2])*scale
  local kind=if i==2 and rng:NextNumber()<.45 then 'Floral1' else row[3]
  plant(kind,x+offset.X,z+offset.Z,row[4]*scale*rng:NextNumber(.86,1.13),.39)
 end
end
-- Keep the flower rows on continuous green soil. Avoid the gold path edges.
for _,s in {-1,1} do
 turf(s*16.9,74,3.6,20,0,.53)
 turf(s*20,64,5.5,9,0,.47,"77A94F")
 turf(s*22.6,85,5.4,8,s*16,.48,"76A952")
 turf(s*56,43,18,7,-s*7,.52)
 turf(s*72,51,10,5,0,.47,"7BAB54")
 turf(s*49,145,25,10,s*10,.58)
 turf(s*57,125,15,8,-s*10,.49,"77A858")
 turf(s*65,145,13,15,0,.51,"74A953")
 turf(s*39,154,16,6,s*5,.48,"7AAE57")
 turf(s*29,-62,8,7,s*8,.54)
 turf(s*25,-69,6,10,s*22,.43,"80B25E")
 turf(s*89,-49,21,8,s*4,.52)
 turf(s*115,-55,18,6,s*12,.57,"78A852")
 turf(s*143,-58,14,14,0,.5)
 turf(s*157,-65,10,21,s*8,.55,"7EAC52")
 turf(s*155,49,10,26,-s*4,.56)
 turf(s*151,69,12,11,s*5,.62,"79A959")
 turf(s*117,-74,16,9,s*23,.5,"75A551")
 turf(s*129,-68,13,8,-s*10,.56)
 turf(s*100,-68,9,6,s*25,.47,"79AB53")
 for _,b in {{110,-74,1.05},{124,-73,.8},{134,-68,.94},{100,-68,.84},{20,-110,.85}} do clump(s*b[1],b[2],b[3]) end
 turf(s*37,-113,21,9,s*10,.58)
 turf(s*63,-119,18,8,s*10,.5,"77AA4F")
 for _,b in {{20,58,.81},{21,89,.65},{53,46,.8},{35,151,.91},{57,140,1},{68,148,1.15},{60,126,.82},{23,-70,.74},{33,-66,.8},{80,-48,.93},{103,-52,.87},{119,-55,.8},{142,-63,1.3},{154,-76,.9},{150,44,1},{154,67,1.3},{42,-108,.95}} do
  clump(s*b[1],b[2],b[3])
 end
end
for _,r in {{-68,87,8,10,-14},{-62,84,8,7,0},{-72,76,8,4,2},{-143,46,9,14,0},{91,141,21,14,17},{106,147,22,10,-6},{120,151,17,7,6},{109,133,13,6,12},{131,59,15,10,-10},{135,71,14,9,-10},{117,48,13,5,0},{77,88,15,4,0},{66,92,5,4,15},{90,92,5,4,0},{140,88,15,4,0},{128,92,5,4,0},{152,92,5,4,0}} do
 turf(r[1],r[2],r[3],r[4],r[5],.69)
end
for _,b in {{-66,90,1.2},{-70,79,.8},{-62,85,.7},{90,134,1.3},{108,131,1.2},{103,141,.9},{114,148,1.3},{81,147,1.1},{95,150,1.3},{125,61,1.1},{135,69,.94},{143,64,1.3},{132,54,1}} do clump(b[1],b[2],b[3]) end
-- Finish the cut-off paving stripes with an inset path medallion.
local function inlay(size,height,color,round,yaw)
 local p=Instance.new("Part")
 p.Name="Crossroads"
 p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false
 p.Size=size p.Color=Color3.fromHex(color) p.Material=Enum.Material.SmoothPlastic
 if round then p.Shape=Enum.PartType.Cylinder end
 p.CFrame=CFrame.new(112,height-.08,104)*CFrame.Angles(0,yaw or 0,round and math.pi/2 or 0)
 p.Parent=garden
end
inlay(V(.10,16,16),.49,"BE8C48",true)
inlay(V(.08,15.2,15.2),.54,"FFF0CD",true)
inlay(V(.06,12.8,12.8),.58,"263859",true)
inlay(V(.05,11.9,11.9),.61,"F3E3BF",true)
inlay(V(7.4,.045,7.4),.64,"DDA847",false,math.pi/4)
inlay(V(6.8,.045,6.8),.67,"EDC766",false)
inlay(V(.05,5.7,5.7),.7,"FFF2CB",true)
inlay(V(.05,4.8,4.8),.73,"33898C",true)
local from=V(61,0,125)
local bench,palm
for _,b in a.Terraces:GetChildren() do
 if b.Name=="Bench" and (flat(b:GetBoundingBox().Position)-V(64,0,36)).Magnitude<.1 then bench=b end
end
for _,m in a.Palms:GetChildren() do
 if (flat(m.Pivot.Position)-from).Magnitude<.1 then palm=m end
end
assert(palm and bench)
local function island(x,z,angle)
 local delta=CFrame.new(x,0,z)*CFrame.Angles(0,angle,0)*CFrame.new(-from)
 copy(a.GardenBeds.Bed_61_125,delta)
 copy(palm,delta)
 for _,f in {a.Botanical,a.PlantGuards,a.Collisions} do
  for _,p in f:GetChildren() do
   if (flat(p:GetPivot().Position)-from).Magnitude<5.6 then copy(p,delta) end
  end
 end
end
local function seat(x,z,back)
 local old=bench:GetBoundingBox()
 local c=V(x,old.Y+.22,z)
 local delta=CFrame.lookAt(c,c+back)*old:Inverse()
 copy(bench,delta)
 local n=0
 for _,f in {a.Collisions,a.LobbySolids14} do
  for _,p in f:GetChildren() do
   if (p.Name=="Block" or p.Name=="Backrest") and (p.Position-old.Position).Magnitude<2.6 then copy(p,delta) n+=1 end
  end
 end
 assert(n==3)
end
island(78,95.7,.75)
island(140,95.7,-1.85)
island(98,145,2.6)
for _,x in {78,140} do
 for _,s in {-1,1} do
  seat(x+s*10.9,97.5,V(s*.34,0,-1))
 end
end
for p,d in shifts do
 p:SetAttribute("BeforeLandscaping",p:GetPivot())
 p:PivotTo(p:GetPivot()+d)
end
garden.Parent=a
game:GetService("ChangeHistoryService"):SetWaypoint("Landscape lobby walks and former reward plazas")
return #garden:GetDescendants()