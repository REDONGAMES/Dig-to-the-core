local R=game.ReplicatedStorage
local cat=require(R:WaitForChild("OreCatalog"))
local layers=require(R:WaitForChild("MineSimple14"))
local lib=R:WaitForChild("BagDisplayModels")
local C,A,V=CFrame.new,CFrame.Angles,Vector3.new
local pi=math.pi
local gold,ice,navy=Color3.fromHex("FFB42D"),Color3.fromHex("33EDFF"),Color3.fromHex("182B44")
local function obj(parent,size,col,cf,kind)
 local p=Instance.new(kind or "Part")
 p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false
 p.Material=Enum.Material.SmoothPlastic p.Color=col p.Size=size p.CFrame=cf p.Parent=parent return p
end
local function model(m)
 local g=Instance.new("Model") g.WorldPivot=C() g.Parent=m return g
end
local function triangle(m,a,b,c)
 local mid=(a+b+c)/3
 a,b,c=mid:Lerp(a,.91),mid:Lerp(b,.91),mid:Lerp(c,.91)
 if (a-b).Magnitude>(b-c).Magnitude then a,c=c,a end
 if (a-c).Magnitude>(b-c).Magnitude then a,b=b,a end
 local z=(c-b).Unit local x=(a-b):Cross(z).Unit local y=z:Cross(x)
 local function half(p,dir)
  obj(m,V(.09,math.abs((a-p):Dot(y)),math.abs((a-p):Dot(z))),ice,CFrame.fromMatrix((a+p)/2,x*dir,y,z*dir),"WedgePart")
 end
 half(b,-1) half(c,1)
end
local function ring(g,r,col)
 for i=1,32 do
  local t=A(0,pi*i/16,0)*C(0,0,r)
  obj(g,V(r*.201,.24,.22),navy,t)
  obj(g,V(r*.2,.09,.26),col,t*C(0,.12,0)).Material=Enum.Material.Neon
  if i%4==0 then obj(g,V(.72,.46,.46),gold,t) end
 end
end
local function setup(m)
 local g=model(m) g.Name="Gyroscope"
 local shell=model(g)
 local v={}
 local h=(1+math.sqrt(5))/2
 for _,a in {-1,1} do for _,b in {-h,h} do
  for _,p in {V(a,b,0),V(b,0,a),V(0,a,b)} do table.insert(v,p.Unit*3.62) end
 end end
 for i,a in v do for j,b in v do if j>i and (a-b).Magnitude<4 then
  for k,c in v do if k>j and (a-c).Magnitude<4 and (b-c).Magnitude<4 then
   local d,e,f=(a+b).Unit*3.62,(a+c).Unit*3.62,(b+c).Unit*3.62
   triangle(shell,a,d,e) triangle(shell,b,d,f) triangle(shell,c,e,f) triangle(shell,d,e,f)
  end end
 end end end
 local one,two=model(g),model(g)
 ring(one,5.23,ice) ring(two,5.985,gold)
 return {g=g,s=shell,tiles=shell:GetChildren(),a=one,b=two}
end
local states={}
local function sample(key)
 local item=cat.goodsByKey[key]
 local depth,kind=key:match("^Grade(%d+)(%a*)$")
 if not kind or kind=="" then kind=key:match("^Terrain_(%a+)$") end
 if not kind then for _,l in layers do if l.top<=(tonumber(depth) or 0) then kind=l.kind end end end
 local natural={Soil="Jasper",Stone="Magnetite",Upper="Serpentine",Lower="Chromite",Iron="Iron",Lava="Realgar"}
 local mesh=(item and not item.terrain and item.mesh and lib:FindFirstChild(item.mesh)) or lib:FindFirstChild(natural[kind] or "Magnetite") or lib.Obsidian
 return mesh,item and item.hex and Color3.fromHex(item.hex) or mesh.Color
end
local function burst(st,keys,origin)
 if st.effects then st.effects:Destroy() end
 st.wave=nil local f=model(st.g) st.effects=f st.start=os.clock() st.rocks={} st.coins={} st.from=origin
 for i=1,12 do
  local mesh,col=sample(keys[(i-1)%math.max(1,#keys)+1] or "Terrain_Stone")
  local p=mesh:Clone() p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CFrame=C(origin)
  p.CastShadow=false
  local a=Instance.new("Attachment",p) local b=Instance.new("Attachment",p)
  a.Position=V(0,.12,0) b.Position=V(0,-.12,0)
  local trail=Instance.new("Trail",p) trail.Attachment0=a trail.Attachment1=b trail.Lifetime=.16 trail.FaceCamera=true trail.LightEmission=.78
  trail.Color=ColorSequence.new(col:Lerp(ice,.5),ice) trail.Transparency=NumberSequence.new(.22,1)
  trail.WidthScale=NumberSequence.new(1,0)
  p.Size*=1.65/math.max(p.Size.X,p.Size.Y,p.Size.Z) p.Parent=f
  st.rocks[i]={p,p.Size,col}
 end
end
local function shower(st,center)
 for i=1,26 do
  local p=obj(st.effects,V(.19,1.32,1.32),gold,C(center)) p.Shape=Enum.PartType.Cylinder
  for _,face in {Enum.NormalId.Left,Enum.NormalId.Right} do
   local d=Instance.new("Decal") d.Texture="rbxassetid://120343933172177" d.Face=face d.Parent=p
  end
  st.coins[i]=p
 end
 st.wave=model(st.effects)
 for i=1,40 do obj(st.wave,V(.8,.12,.11),gold,A(0,pi*i/20,0)*C(0,0,5)).Material=Enum.Material.Neon end
end
local function draw(m,st,now)
 local heart=m.Heart local center=heart.Position
 local t=st.start and now-st.start or -1
 local pulse=math.exp(-((t-4.15)*8)^2)
 local cf=C(center+V(0,.14*math.sin(now*2),0))
 local col=ice
 if t>=0 then
  local rank=math.clamp((t-2)/.137+1,1,12)
  local hue=st.rocks[math.floor(rank)][3]:Lerp(st.rocks[math.ceil(rank)][3],rank%1)
  col=ice:Lerp(hue:Lerp(ice,.33),math.clamp((t-.4)/1.2,0,1)):Lerp(gold,math.clamp((t-3.68)/.26,0,1))
  if t>3.94 then col=gold:Lerp(ice,math.clamp((t-4.8)/1.1,0,1)) end
  for i,row in st.rocks do
   local p,size=row[1],row[2]
   local u=math.clamp((t-i*.043)/.94,0,1)
   local s=math.clamp((t-1.9-i*.137)/.47,0,1)
   local angle=i*pi/6+t*2.65
   local target=center+V(math.sin(angle)*6.95,math.sin(angle*2+i)*2.3,math.cos(angle)*6.95)*(1-s)
   p.CFrame=C(st.from:Lerp(target,u*u*(3-2*u))+V(0,4*math.sin(u*pi),0))*A(t*5,angle,0)
   p.Size=size*math.max(.01,math.min(1,u*5)*(1-s))
   m["Charge"..i].Color=(t>1.7+i*.16 and t<4.35+i*.065) and gold or Color3.fromHex("53667B")
  end
  if t>=4 then
   if not st.wave then
    shower(st,center)
    if st.localSale then
     script.Parent:SetAttribute("ShowerOrigin",center)
     script.Parent:SetAttribute("LocalCoinShower",now)
    end
   end
   local w=math.min(1,(t-4)/.68)
   st.wave:ScaleTo(.6+2.6*w) st.wave:PivotTo(cf)
   for _,p in st.wave:GetChildren() do p.Transparency=w*w end
   for i,p in st.coins do
    if not p then continue end local d=math.max(0,t-4-i*.011)
    local a=i*2.4 local r=d*(7+i%6)
    local y=(12+i%7)*d-16*d*d
    p.CFrame=C(center+V(math.sin(a)*r,y,math.cos(a)*r))*A(0,a+pi/2,d*8)
    if y< -7 then p:Destroy() st.coins[i]=false end
   end
  end
  if t>6 then st.effects:Destroy() st.effects=nil st.start=nil st.rocks=nil st.coins=nil st.wave=nil end
 end
 local scale=1.05+.27*pulse-.2*math.exp(-((t-3.86)*9)^2)
 if st.scale~=scale then st.s:ScaleTo(scale) st.scale=scale end
 local speed=now*.5+math.clamp(t/4,0,1)^2*pi*4
 st.s:PivotTo(cf*A(.21,speed,.28))
 st.a:PivotTo(cf*A(0,speed,.98)) st.b:PivotTo(cf*A(0,-speed,-1.18))
 if st.col~=col then
  st.col=col heart.Color=col heart.Glow.Color=col
  for _,p in st.tiles do p.Color=col:Lerp(navy,.46) end
 end
 local power=math.clamp(t-.25,0,1)*math.clamp(4.7-t,0,1)
 heart.Glow.Brightness=1.05+power*(1.25+.24*math.sin(t*6))+2.8*pulse
 heart.Glow.Range=14+power*3+4*pulse
end
local core=workspace:WaitForChild("Core52")
R:WaitForChild("CoreBurst").OnClientEvent:Connect(function(pl,id,keys,pos)
 local plot=core:FindFirstChild(id)
 local m=plot and plot:FindFirstChild("Extractor",true)
 if not m or not m:FindFirstChild("Heart") or (workspace.CurrentCamera.CFrame.Position-pos).Magnitude>250 then return end
 states[m]=states[m] or setup(m)
 burst(states[m],keys or {},pos)
 states[m].localSale=pl==game.Players.LocalPlayer
end)
while task.wait(.033) do
 local pos=workspace.CurrentCamera.CFrame.Position
 for m,st in states do if not m:IsDescendantOf(core) then st.g:Destroy() states[m]=nil end end
 for _,id in {"PlotA","PlotB","PlotC","PlotD"} do
  local p=core:FindFirstChild(id) local shop=p and p:FindFirstChild("Ore Exchange")
  local m=shop and shop:FindFirstChild("Extractor")
  if m and m:FindFirstChild("Heart") then
   local st=states[m] local d=(m.Heart.Position-pos).Magnitude
   if d<240 or st and st.start then
    st=st or setup(m) states[m]=st
    draw(m,st,os.clock())
   end
  end
 end
end
