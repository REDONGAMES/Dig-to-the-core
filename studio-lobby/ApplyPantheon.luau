-- Run once in the lobby Studio command bar, in Edit mode.
assert(game.PlaceId==85006610134536 and not game:GetService("RunService"):IsRunning(),"Open the lobby in Edit mode")
local w=workspace.Aurum
local function conceal(v)
 if v:IsA('BasePart') then v.Transparency=1 v.CanCollide=false v.CanQuery=false v.CanTouch=false
 elseif v:IsA("Light") or v:IsA("LayerCollector") or v:IsA("ParticleEmitter") then v.Enabled=false end
end
for _,v in w.Boutique:GetDescendants() do conceal(v) end
for _,v in w.Landmarks:GetChildren() do if v.Name:match("^Plinth") then conceal(v) end end
for _,v in w.LobbySolids14:GetChildren() do if v.Name=="Exhibit" then conceal(v) end end
for _,group in {w.Collisions,w.Luminaires} do
 for _,v in group:GetChildren() do
  if v:IsA("BasePart") and math.abs(v.Position.X-102)<.01 and math.abs(v.Position.Z)<=21.01 and (v.Name=="Block" or v.Name=="Accent") then
   conceal(v) for _,o in v:GetDescendants() do conceal(o) end
  end
 end
end
for _,v in w.Steps:GetChildren() do
 if v.Name:match("^Shop") then conceal(v) end
end
local m=Instance.new("Model") m.Name="Pantheon"
local V,F,A=Vector3.new,CFrame.new,CFrame.Angles
local pi=math.pi
local stone="F4E2BD" local trim="C49B62" local gold="F8BC46" local dark="14263D" local jade="13505B" local glow="FFDD88"
local function block(cf,x,y,z,col,solid,kind)
 local p=Instance.new(kind or "Part")
 p.Name=col==gold and "Gilt" or col==stone and "Travertine" or "Detail"
 p.Size=V(x,y,z) p.CFrame=cf p.Anchored=true p.CanCollide=solid==true p.CanTouch=false p.CanQuery=solid==true
 p.Color=Color3.fromHex(col)
 p.Material=col==glow and Enum.Material.Neon or col==gold and Enum.Material.Metal or col==stone and Enum.Material.Marble or Enum.Material.SmoothPlastic
 p.Parent=m return p
end
local function cyl(x,y,z,r,height,c,solid)
 local p=block(F(x,y,z)*A(0,0,pi/2),height,2*r,2*r,c,solid)
 p.Shape=Enum.PartType.Cylinder return p
end
for i=0,4 do
 cyl(115,.52+i*.43,0,39-i*1.31,.46,stone,true)
 cyl(115,.65+i*.43,0,39.05-i*1.31,.095,i==4 and gold or trim)
end
local function column(x,z)
 cyl(x,14,z,1.53,20,stone,true)
 for i=0,9 do
  local a=i*pi/5
  cyl(x+1.43*math.cos(a),14,z+1.43*math.sin(a),.17,17.2,"FFF0D4")
 end
 for _,s in {-1,1} do
  for _,q in {{8.7,1.72,.4,gold},{9.16,1.84,.54,stone},{9.55,2,.22,trim},{10,2.19,.72,stone},{10.47,2.31,.21,gold}} do
   cyl(x,14+s*q[1],z,q[2],q[3],q[4])
  end
  block(F(x,14+s*10.99,z),4.8,.9,4.8,stone,true)
 end
end
-- One continuous landing, starting at the back of the last tread.
block(F(88.125,1.67,0),12.75,2.72,69,stone,true)
for _,s in {-1,1} do
 column(82,s*9) column(82,s*24) column(82,s*32)
 block(F(88.125,3.06,s*22),12.74,.13,24.58,gold)
end
for i=-5,5 do
 local a=i*pi/8
 column(115+32*math.cos(a),32*math.sin(a))
 if i<5 then
  local cf=F(115,14,0)*A(0,-a-pi/16,0)*F(33,0,0)
  block(cf,1.2,23+(i%2)*.1,13.5,stone,true)
  block(cf*F(-.67,0,0),.25,19,10.7,trim)
  block(cf*F(-.86,0,0),.2,18.5,10.2,jade)
  block(cf*F(-1.05,3,0)*A(pi/4,0,0),.3,2.4,2.4,gold)
 end
end
for i=1,5 do
 block(F(73.5+1.5*i,.32+.27*i,0),1.5,.54*i,69,stone,true)
 block(F(72.72+1.5*i,.26+.54*i,0),.06,.1,69,trim)
end
for i=1,5 do
 local y=.32+.54*i
 if i<5 then block(F(73.5+1.5*i,y+.025,0),1.49,.05,10,"852D39") end
end
block(F(87.375,3.065,0),14.24,.105,10,"852D39")
for _,s in {-1,1} do
 block(F(87.375,3.14,s*4.7),14.10,.05,.16,gold)
end
local tau=2*pi/32
local function course(y,r,width,h,c)
 for i=0,31 do
  block(F(115,y,0)*A(0,i*tau,0)*F(r,0,0),width,h+(i%2)*.085,2*(r+width/2)*math.tan(tau/2)+.03,c)
 end
end
course(25.7,32,5,1.1,stone)
course(26.4,32,5.6,.32,gold)
course(27.9,32,4.6,2.8,dark)
course(29.5,32,5.7,.56,stone)
course(30,32,5,.4,gold)
for j=0,5 do
 local a,b=j*.224,(j+1)*.224
 local r1,r2=33*math.cos(a),33*math.cos(b)
 local y1,y2=30+30*math.sin(a),30+30*math.sin(b)
 if j>0 then
  local radius=r1+.63*math.cos(a)
  course(y1+.61*math.sin(a),radius,.26,.14,trim)
 end
 local len=math.sqrt((r1-r2)^2+(y2-y1)^2)
 for i=0,31 do
  local cf=F(115,(y1+y2)/2,0)*A(0,tau*i,0)*F((r1+r2)/2,0,0)*A(0,0,math.atan2(r1-r2,y2-y1))
  block(cf,1.1,len+.08,2*(r1+.65)*math.tan(tau/2),j%2==0 and jade or "19606A",true)
  local span=2*(r2-.6)*math.tan(tau/2)*.86
  local tile=block(cf*F(-.69,0,0),.32,len*.86,span,trim)
  tile.Name="Coffer"
  local inset=block(cf*F(-.91,0,0),.16,len*.74,span*.81,"203F4B")
  inset.Name="Inset"
  if i%2==0 then
   -- Step the rib widths so adjacent curved sections have distinct side faces.
   local relief=(j%2)*.09
   block(cf*F(.64,0,0),.35,len+.39,.42+relief,gold)
   block(cf*F(-.66,0,0),.32,len+.35,.46+relief,trim)
  end
 end
end
course(59.4,7.6,1.65,1.6,gold)
course(58.9,7.5,2,.25,glow)
for _,q in {{25.8,1.1,72,stone},{26.55,.4,73,gold},{28,2.52,72,dark},{29.5,.5,73,gold},{30.1,.85,74,stone}} do
 block(F(85,q[1],0),15+(q[3]-72)*.22,q[2],q[3],q[4])
end
for _,s in {-1,1} do
 local cf=F(85,35.65,18*s)*A(0,s==1 and pi or 0,0)
 block(cf,14.88,10.35,36,stone,false,"WedgePart")
 block(F(77.26,35.1,s*16)*A(0,s==1 and pi or 0,0),.45,8.3,32,dark,false,"WedgePart")
 local sl=F(84,36.1,s*18.4)*A(s*.279,0,0)
 block(sl,16+s*.12,1,38.8,stone)
 block(sl*F(-8.07,0,0),.25+s*.06,.44,38.85,gold)
 for j=1,7 do block(F(77.25,28,s*(4+j*4))*A(pi/4,0,0),.6,.92,.92,gold) end
end
for _,q in {{77,3.7,gold},{76.8,3.32,jade},{76.6,2.85,dark}} do
 block(F(q[1],35,0),.34,q[2]*2,q[2]*2,q[3]).Shape=Enum.PartType.Cylinder
end
for _,s in {-1,1} do
 local f=F(76.26+s*.09,35,0)*A(s*.75,0,0)
 block(f,.4,4.7,.38,gold)
 block(f*F(0,1.82,0),.48,.58,2.75,stone)
 for j=1,4 do block(F(76.98,34.5-(j-1)*.32,s*(5+j*2))*A(s*.14,0,0),.35,.3,1.65,gold) end
end
for _,z in {-28,28} do
 local cf=F(82,20,z)
 block(cf,.24,10,3.6,jade)
 block(cf*F(-.15,0,0)*A(pi/4,0,0),.15,1.8,1.8,gold)
 for _,s in {-1,1} do block(cf*F(-.14,0,s*1.65),.1,9.82,.11,gold) end
end
for _,z in {-30,-10,10,30} do
 local p=block(F(75,22,z),.2,.2,.2,stone)
 p.Transparency=1
 local l=Instance.new("PointLight",p)
 l.Color=Color3.fromHex("FFE0A6") l.Range=24 l.Brightness=1.8
end
for _,z in {-30,30} do
 cyl(74,2.5,z,1.55,2.6,stone,true)
 cyl(74,3.95,z,1.75,.38,gold)
 local fire=cyl(74,4.95,z,1.06,1.68,glow)
 cyl(74,5.86,z,1.32,.22,dark)
 cyl(74,6.15,z,.7,.38,gold)
 local l=Instance.new("PointLight",fire) l.Range=18 l.Brightness=2.4 l.Color=Color3.fromHex("FFCA79")
end
local p=block(F(76,35,0),.15,.15,.15,stone)
p.Transparency=1
local light=Instance.new("PointLight",p) light.Range=15 light.Brightness=2 light.Color=Color3.fromHex("FFF1B3")
for _,v in w.LobbySolids14:GetChildren() do
 if v:IsA("BasePart") and v.Name:match("^Shop") then v.CanCollide=false v.CanQuery=false end
end
for _,v in w.Landmarks.BuildingCollision:GetChildren() do
 if v:IsA("BasePart") and v.Position.X>76 and v.Position.X<145 and math.abs(v.Position.Z)<40 and v.Position.Y>7 then v.CanCollide=false v.CanQuery=false end
end
for j=0,44 do if math.abs(j-22)>5 then block(F(77.25,29.04,(j-22)*1.55),.65,.54,.84,stone) end end
cyl(115,2.48,0,19,.07,gold)
cyl(115,2.53,0,18.75,.06,dark)
cyl(115,2.58,0,17.9,.06,stone)
for i=0,31 do
 local cf=F(115,2.67,0)*A(0,i*pi/16,0)
 -- Keep both halves inside the angular sector even at the narrow end.
 local inner=5.8
 local len=(i%2==0 and 14.8 or 10.4)-inner
 block(cf*F(0,0,16.45)*A(0,pi/4,0),1.22,.09,1.22,gold)
 for _,side in {-1,1} do
  block(cf*F(side*.255,0,-inner-len/2)*A(0,0,-side*pi/2),.075,.50,len,side==1 and jade or trim,false,"WedgePart")
 end
end
cyl(115,2.66,0,5.68,.09,gold)
cyl(115,2.72,0,5.38,.08,dark)
cyl(115,2.79,0,3.18,.10,gold)
cyl(115,2.87,0,2.84,.1,jade)
local sky=block(F(115,54,0),.2,.2,.2,stone) sky.Transparency=1
local beam=Instance.new("PointLight",sky) beam.Range=38 beam.Brightness=1.5 beam.Color=Color3.fromHex("FFDFA8")
local ambient=block(F(115,17,0),.12,.12,.12,stone) ambient.Transparency=1
local warmth=Instance.new("PointLight",ambient) warmth.Range=33 warmth.Brightness=1.65 warmth.Color=Color3.fromHex("FFE9C4")
m:SetAttribute("MuseumVersion",3)
local old=w:FindFirstChild(m.Name)
if old then old:Destroy() end
local second=Instance.new('Folder',m) second.Name='Vault'
local batch=Instance.new('Folder') batch.Name='Dome'
for i,v in m:GetChildren() do if i>900 and v~=second then v.Parent=batch end end
m.Parent=w task.wait() batch.Parent=second
return #m:GetDescendants()
