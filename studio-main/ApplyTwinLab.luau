-- Mine edit mode only. Back up the place first. See docs/twinlab-collection.md.
-- All transforms are relative to an immutable shop pivot. No purchase listeners.
local F,R,V=CFrame.new,CFrame.Angles,Vector3.new
local pi,sin,cos=math.pi,math.sin,math.cos
local function pose(lab,t)
 local B=lab:GetPivot()
 local phase=t%9
 local function pulse(start,len)
  local u=(phase-start)%9
  return math.clamp(math.min(u/.48,(len-u)/.52),0,1)
 end
 local v=math.max(pulse(.35,2.7),pulse(4.95,2.55))
 local pos=V(0,.79+.042*sin(3*t),2.51)
 local function mv(name,c)
  lab[name]:PivotTo(B*c)
 end
 mv("Core",F(pos)*R(.65,t*1.37,.7))
 mv("Orbit",F(pos)*R(.44,t*1.7,0))
 mv("RearRotor",F(0,1.74,.59)*R(0,0,t*.59+.8*v))
 mv("Cog",F(0,7.88,4.51)*R(0,0,t*.125))
 for _,sign in {-1,1} do
  local id=sign<0 and "L" or "R"
  local a=V(1.59*sign,.02,2.51)
  local c=V(sign*(1.69-.35*v),2.03-.32*v+.047*sin(t*2.7),2.51)
  local d=c-a
  local b=(a+c)*.5+V(d.Y,-d.X,0).Unit*(sign*math.sqrt(1.185^2-d.Magnitude^2*.25))
  local function aim(p,q) return F(p)*R(0,0,math.atan2(p.X-q.X,q.Y-p.Y)) end
  mv("Shoulder"..id,aim(a,b))
  mv("Elbow"..id,aim(b,c))
  mv("Injector"..id,aim(c,pos))
  local beam=lab["Beam"..id]
  local tip=c+(pos-c).Unit*.826
  local endp=pos+(c-pos).Unit*.27
  local r=.065+.014*sin(t*32)
  beam.Size=V(r,r,(endp-tip).Magnitude)
  beam.CFrame=B*CFrame.lookAt((tip+endp)*.5,endp)
  beam.Transparency=1-math.clamp((v-.56)*2.8,0,1)
 end
 for i=1,11 do
  local p=lab["Signal"..i]
  local h=.045+(.08+v*.19)*(.5+.5*sin(9*t+i*.85))
  p.Size=V(.062,h,.026) p.CFrame=B*F((i-6)*.103,-.315+h/2,3.395)
 end
 -- Both toes point toward -X. The track and the planted sole share exactly the same +X displacement.
 local cycles=t*1.32-.42*sin(2*pi*t/9)
 for i=1,2 do
  local u=(cycles+(i-1)*.5)%1
  local x,y,tilt
  if u<.5 then x=-.46+1.84*u y=0 tilt=0
  else
   local k=(u-.5)*2
   x=.46+.92*k-1.84*k*k*(3-2*k)
   y=.42*sin(k*pi)^2
   tilt=.23*sin(k*2*pi)*sin(k*pi)
  end
  mv("Boot"..i,F(4.61+x,.305+y+.87*math.abs(sin(tilt)),i==1 and 1.91 or 2.83)*R(0,0,tilt))
 end
 for i=1,14 do
  lab["Tread"..i].CFrame=B*F(4.61+((i*.23+1.84*cycles)%3.22)-1.61,.263,2.37)
 end
 for _,name in {"DrumA","DrumB"} do
  mv(name,F(name=="DrumA" and 3.06 or 6.16,.11,2.37)*R(0,0,-1.84*cycles/.15))
 end
 local hit=phase%3
 local k=math.clamp((hit-.44)/.68,0,3)
 local angle=.75*(1-sin(k*pi)^4)
 mv("Pick",F(-5.62,1.618,2.43)*R(0,0,angle))
 local lift=(t/2.8)%1
 for i=1,2 do
  local u=(lift+(i-1)*.5)%1
  local r=lab["Wave"..i]
  mv(r.Name,F(9.69,-2.36+3.85*u,4.24))
  for _,p in r:GetChildren() do p.Transparency=1-.82*sin(pi*u) end
 end
 for i=1,2 do
  local height=.24+1.47*(.5+.5*sin(t*2.24))
  local p=lab["Charge"..i]
  p.Size=V(height,.25,.25)
  p.CFrame=B*F(i==1 and 8.35 or 11.03,-1.89+height/2,4.24)*R(0,0,pi/2)
 end
 mv("NeedleL",F(-3.49,2.19,1.54)*R(0,0,.72-1.48*sin(k*pi)^4))
 mv("NeedleR",F(5.16,2.23,1.38)*R(0,0,1.15*cos(2*pi*t/9)))
end
local F,V,R=CFrame.new,Vector3.new,CFrame.Angles
local pi=math.pi
local navy,blue,gold,mint,steel,black,white="102D59","2267CF","FFB536","39FFD5","89A5C1","142235","FFECC2"
local function build(shop)
 local npc=shop.UpgradeEngineer
 local anchor=npc.HumanoidRootPart
 local B=anchor.CFrame*R(0,pi,0)
 local lab=Instance.new("Model") lab.Name="TwinLab" lab.WorldPivot=B
 local function model(n,cf)
  local m=Instance.new("Model") m.Name=n m.WorldPivot=cf or F() m.Parent=lab return m
 end
 local fixed=model("Frame",B)
 local function part(parent,n,cf,sz,col,shape)
  local o=Instance.new("Part")
  o.Name=n o.Anchored=true o.CanCollide=false o.CanTouch=false o.CanQuery=false o.CastShadow=false
  if shape then o.Shape=shape end
  o.Size=sz o.CFrame=(parent==fixed or parent==lab) and B*cf or cf
  o.Material=col==mint and Enum.Material.Neon or Enum.Material.SmoothPlastic
  o.Color=Color3.fromHex(col) o.Parent=parent
  return o
 end
 local function box(parent,x,y,z,w,h,d,col,ang)
  return part(parent,"Plate",F(x,y,z)*R(0,0,ang or 0),V(w,h,d),col)
 end
 local function disc(parent,x,y,z,r,d,col,flat)
  return part(parent,"Hub",F(x,y,z)*(flat and R(0,0,pi/2) or R(0,pi/2,0)),V(d,r*2,r*2),col,Enum.PartType.Cylinder)
 end
 local function rim(m,x,y,z,r,w,n,col,horizontal)
  for i=1,n do
   local a=2*pi*i/n
   local cf=F(x,y,z)*(horizontal and R(0,a,0)*F(0,0,r) or R(0,0,a)*F(0,r,0))
   part(m,"Arc",cf,V(2*(r-w*.5)*math.tan(pi/n)-.007,w,w),col)
  end
 end
 local function guard(x,y,z,w,h,d)
  local p=box(fixed,x,y,z,w,h,d,black)
  p.Name="Safety" p.Transparency=1 p.CanCollide=true p.CanQuery=true
 end
 -- The old prompt stays on the exact same anchored root.
 for _,o in npc:GetChildren() do if o~=anchor then o:Destroy() end end
 anchor:ClearAllChildren() anchor.Transparency=1 anchor.Anchored=true anchor.CanCollide=false anchor.CanQuery=false anchor.CanTouch=false
 for _,n in {"MiningSpeed","StandLights","LiftField"} do shop[n]:Destroy() end
 local boot=shop.RunSpeed
 for i=1,2 do
  local shoe=model("Boot"..i)
  local origin=F(4.625,.02,2.385)
  for _,p in boot:GetDescendants() do
   if p:IsA("BasePart") then
    local c=p:Clone() c.Anchored=true c.CanCollide=false c.CanTouch=false c.CanQuery=false c.CastShadow=false
    local localCF=origin:ToObjectSpace(B:ToObjectSpace(p.CFrame))
    c.CFrame=F(localCF.Position*.5)*localCF.Rotation c.Size=p.Size*.5 c.Parent=shoe
   end
  end
 end
 boot:Destroy()
 -- Retain the stationary wings and the original upright double chevron.
 for _,p in shop.WingedGear:GetChildren() do
  if p:IsA("BasePart") then
   local q=B:PointToObjectSpace(p.Position)
   if not (math.abs(q.X)>2.3 and q.Z<4.04 and p.Size.Magnitude>1.48) then p:Destroy() end
  end
 end
 local cog=model("Cog")
 disc(cog,0,0,0,1.84,.29,navy)
 disc(cog,0,0,.163,1.73,.08,gold)
 disc(cog,0,0,.229,1.54,.07,black)
 for i=1,16 do
  local a=i*pi/8
  part(cog,"Tooth",R(0,0,a)*F(0,1.88,0),V(.4,.42,.23),gold)
  disc(cog,1.64*math.sin(a),1.64*math.cos(a),.228,.052,.054,navy)
 end
 guard(0,7.39,4.37,4.1,4.12,.6)
 -- Backplate, spinning flux ring and floating center.
 disc(fixed,0,1.74,.29,1.19,.25,navy)
 disc(fixed,0,1.74,.46,1.08,.09,black)
 local rotor=model("RearRotor")
 rim(rotor,0,0,0,.95,.079,24,mint,false)
 for i=1,8 do part(rotor,"Bolt",R(0,0,i*pi/4)*F(0,.765,0),V(.26,.13,.08),gold) end
 local hub=model("Core")
 box(hub,0,0,0,.625,.625,.625,mint)
 rim(model("Orbit"),0,0,0,.605,.043,18,gold,true)
 for _,row in {{-.463,.78,.174,navy},{-.327,.706,.09,gold},{-.204,.574,.15,blue},{-.094,.52,.062,mint}} do disc(fixed,0,row[1],2.51,row[2],row[3],row[4],true) end
 local function bearing(m,r)
  disc(m,0,0,0,r,.48,black)
  disc(m,0,0,.267,r*.87,.067,gold)
  disc(m,0,0,.327,r*.64,.062,blue)
  disc(m,0,0,.379,r*.37,.054,mint)
 end
 for _,s in {-1,1} do
  local id=s<0 and "L" or "R"
  disc(fixed,s*1.59,-.453,2.51,.46,.194,navy,true)
  disc(fixed,s*1.59,-.306,2.51,.416,.094,gold,true)
  disc(fixed,s*1.59,-.2,2.51,.35,.12,steel,true)
  for _,n in {"Shoulder","Elbow"} do
   local m=model(n..id)
   bearing(m,n=="Shoulder" and .349 or .303)
   box(m,0,.5925,0,.334,.91,.365,navy)
   box(m,0,.5925,.141,.397,.61,.208,blue)
   box(m,0,.5925,.27,.214,.47,.055,gold)
   box(m,0,.5925,.309,.099,.364,.03,mint)
   box(m,s*.235,.59,-.078,.086,.84,.11,steel)
  end
  local nozzle=model("Injector"..id)
  bearing(nozzle,.247)
  for _,q in {{.286,.26,.34,navy},{.43,.09,.4,gold},{.555,.16,.225,mint},{.677,.083,.31,steel},{.774,.112,.129,black}} do
   disc(nozzle,0,q[1],0,q[3]/2,q[2],q[4],true)
  end
  part(lab,"Beam"..id,F(),V(.06,.06,.5),mint)
 end
 box(fixed,0,-.178,3.16,1.83,.738,.22,navy)
 box(fixed,0,-.178,3.279,1.734,.65,.077,gold)
 box(fixed,0,-.178,3.331,1.664,.584,.063,black)
 for i=1,11 do part(lab,"Signal"..i,F(),V(.065,.15,.026),i<9 and mint or gold) end
 for _,s in {-1,1} do
  for j=-1,1 do disc(fixed,.705*s,-.178+j*.138,3.379,.032,.026,j==1 and mint or steel) end
 end
 box(fixed,0,.025,3.382,1.125,.025,.022,steel)
 guard(0,1.035,2.45,5.52,3.17,2.01)
 -- Drive belt and outward-facing rollers.
 box(fixed,4.61,.093,2.37,3.21,.255,1.68,black)
 for _,z in {1.48,3.26} do box(fixed,4.61,.092,z,3.36,.24,.09,navy) end
 for i=1,14 do part(lab,"Tread"..i,F(),V(.177,.06,1.615),i%3==0 and "328CA3" or "405971") end
 for _,name in {"DrumA","DrumB"} do
  local m=model(name)
  disc(m,0,0,.966,.145,.108,gold)
  box(m,0,0,1.046,.185,.055,.056,navy)
 end
 guard(4.61,.927,2.38,3.62,1.942,2.33)
 -- Test hammer. The working tip stops at the crown of the middle stone.
 box(fixed,-5.62,.775,2.06,.37,1.63,.35,navy)
 box(fixed,-5.62,.636,2.252,.104,1.21,.043,mint)
 local pick=model("Pick")
 bearing(pick,.329)
 box(pick,.99,0,0,2.03,.155,.156,"A96532")
 for _,x in {.43,1.43,1.79} do box(pick,x,0,0,.1,.196,.2,gold) end
 box(pick,1.97,0,0,.27,1.01,.225,steel)
 box(pick,1.806,-.551,0,.189,.431,.205,steel,-.74)
 box(pick,1.806,.551,0,.189,.431,.205,steel,.74)
 disc(pick,1.972,0,.147,.156,.118,navy)
 disc(pick,1.972,0,.228,.089,.049,gold)
 for i=1,3 do
  local height=i==2 and .889 or .577
  part(fixed,"Basalt",F(-4.05+(i-2)*.52,height*.5-.04,2.43),V(.65,height,.71),i==2 and "758BA3" or "4F627C",Enum.PartType.Ball)
 end
 guard(-4.58,1.47,2.44,3.65,3.03,1.4)
 for i=1,2 do
  local x,y,z=i==1 and -3.49 or 5.16,i==1 and 2.19 or 2.23,i==1 and 1.54 or 1.38
  box(fixed,x,1,z-.23,.11,2.1,.11,navy)
  disc(fixed,x,y,z-.154,.49,.128,gold)
  disc(fixed,x,y,z-.071,.439,.046,black)
  for j=-3,3 do
   part(fixed,"Tick",F(x,y,z-.031)*R(0,0,j*.46)*F(0,.345,0),V(.036,.096,.023),j==-3 and gold or mint)
  end
  local m=model(i==1 and "NeedleL" or "NeedleR")
  box(m,0,.149,0,.035,.315,.027,gold)
  disc(m,0,0,.031,.064,.046,gold)
 end
 for i=1,2 do
  local x=i==1 and 8.35 or 11.03
  disc(fixed,x,-1.95,4.24,.211,.115,navy,true)
  disc(fixed,x,-.065,4.24,.2,.148,gold,true)
  box(fixed,x,-1,4.064,.096,1.82,.075,steel)
  part(lab,"Charge"..i,F(),V(.5,.25,.25),mint,Enum.PartType.Cylinder)
  guard(x,-.97,4.24,.45,2.09,.46)
  rim(model("Wave"..i),0,0,0,1.035,.065,18,mint,true)
 end
 for y=0,1 do
  for _,s in {-1,1} do box(fixed,9.69+s*.34,-1.21+y*.54,4.24,.84,.172,.164,mint,-s*.59) end
 end
 disc(fixed,9.69,-2.49,4.24,.93,.169,navy,true)
 guard(9.69,-1.598,4.24,1.73,1.97,.3)
 local floor=disc(fixed,0,-3.411,6.46,2.14,.158,navy,true)
 floor.CanCollide=true floor.CanQuery=true
 disc(fixed,0,-3.309,6.46,1.943,.041,blue,true)
 rim(fixed,0,-3.26,6.46,1.8,.044,32,mint,true)
 for j=0,1 do for _,s in {-1,1} do
  part(fixed,"Chevron",F(s*.349,-3.253,6.19+j*.44)*R(0,-s*.47,0),V(.72,.05,.151),mint)
 end end
 local B=lab:GetPivot()
 lab.Cog:ScaleTo(.929)
 for _,n in {"WingedGear","Mark"} do for _,p in shop[n]:GetChildren() do if p:IsA("BasePart") then p.CFrame+=Vector3.new(0,.49,0) end end end
 for _,p in lab.Frame:GetChildren() do if p.Name=="Safety" and p.Size.Y>4 then p.CFrame=B*F(0,7.88,4.51) p.Size=V(3.96,3.96,.55) end end
 pose(lab,0)
 lab.Parent=shop
 return lab
end
assert(game.PlaceId==101836088541822 and not game:GetService("RunService"):IsRunning(),"Mine edit mode only")
local scripts=game.StarterPlayer.StarterPlayerScripts
local ui=scripts.FirstHUD.ShopFront
local storage=game.ServerStorage
local editor=game:GetService("ScriptEditorService")
assert(not storage:FindFirstChild("BeforeTwinLab") and not scripts:FindFirstChild("TwinLab"),"Already installed")
local original=editor:GetEditorSource(ui)
local uiStart=original:find("local function upgradeTree(d)",1,true)
local uiEnd=uiStart and original:find("function api.render(d)",uiStart,true)
assert(uiStart and uiEnd,"Review ShopFront before installing")
local currentTree=original:sub(uiStart,uiEnd-1)
local nextTree=[====================[local function upgradeTree(d)
 local compact=d.w/d.h<1.03
 local W,H=compact and 398 or 730,compact and 610 or 534
 local scale=math.min(d.w/(W+24),d.h/(H+24),1.28)
 local a=box(d.canvas,d.w/2,d.h/2,W,H,"132438",20,nil,"ImageButton")
 a.Name="Dialog" a.AnchorPoint=Vector2.new(.5,.5) a.ZIndex=6 a.AutoButtonColor=false
 skin.edge(a,"69D9CC",1.5,.18)
 skin.fade(a,"FFFFFF","B2C8E2",82)

 local zoom=new("UIScale",a,{Scale=scale})
 if d.animate=="open" then
  mapState={}
  zoom.Scale=scale*.96 tween(zoom,.15,{Scale=scale})
 end
 local rows={
  {"채굴 속도","pick","F1BC82","F7EEE2","speedUpgrade",d.speedTier or 0,shop.speedPrices,shop.speedPercent,"초당 타격"},
  {"이동 속도","right","76DCC5","E0F5F0","moveUpgrade",d.moveTier or 0,shop.movePrices,shop.movePercent,"이동 속도"},
  {"지상 복귀","clock","B5AFE6","EDEBF6","focusUpgrade",d.focusTier or 0,shop.focusPrices,shop.focusPercent,"복귀 대기 시간"},
  {"채굴 범위","range","87C6E6","E6F2FA","rangeUpgrade",d.rangeTier or 0,shop.rangePrices,shop.rangePercent,"굴착 반경"},
 }
  if d.animate=="tab" then mapState.focus=d.row end
 local focus=rows[mapState.focus] and mapState.focus or 1
 local function purchase(i)
  mapState.tap=nil
  local row=rows[i]
  local level=row[6]
  local fee=row[7][level+1]
  if a.Parent and i==focus and fee and not short(d,fee) then
   d.send(row[5],d.rigOwner,level)
  end
 end
 local function tapBranch(i)
  if not a.Parent then return end
  local now=os.clock()
  local prev=mapState.tap
  local level=rows[i][6]
  if i==focus and prev and prev.branch==i and prev.level==level and prev.owner==d.rigOwner and now-prev.at<=.4 then
   purchase(i)
   return
  end
  mapState.tap={branch=i,level=level,owner=d.rigOwner,at=now}
  if i~=focus then d.selectTab(5,i) end
 end
 local mint="77E6C8"
 local muted="A7C1D9"
 local pad=compact and 14 or 22
 local w=W-2*pad
 local function pct(i,n)
  return (n==0 and "" or i==3 and "−" or "+")..rows[i][8](n).."%"
 end
 local r=rows[focus]
 local accent=r[3]
 local n=r[6]
 local cost=r[7][n+1]
 local low=cost and short(d,cost)
 local function outline(p,c,t)
  return new("UIStroke",p,{Color=C(c),Thickness=t or 1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
 end
 local function chip(p,x,y,width,height,c,rad)
  return box(p,x,y,width,height,c,rad or 10)
 end
 local function circle(p,x,y,size,c)
  return chip(p,x-size/2,y-size/2,size,size,c,size)
 end
 local head=chip(a,1,1,W-2,70,"182F4C",18)
 box(head,0,50,W-2,20,"182F4C")
 box(a,0,71,W,2,"3B5970")
 local insignia=chip(a,pad,16,39,39,"0A1D32",11)
 outline(insignia,"387987")
 glyph(insignia,"up",19,19,24,mint)
 label(a,"강화 연구소",pad+49,9,compact and 124 or 196,32,compact and 21 or 24,white,true)
 label(a,"T W I N   L A B",pad+50,40,122,17,11,mint,true)
 local wallet=compact and 114 or 166
 local purse=chip(a,W-pad-wallet-51,18,wallet,35,"091C30")
 outline(purse,"38536E")
 picture(purse,d.coin,9,7,21)
 label(purse,cash.format(d.coins or 0),35,1,wallet-43,33,17,"FFDB8A",true)
 local close=box(a,W-pad-38,16,38,39,"304A66",11,nil,"ImageButton")
 close.Name="Close" close.Activated:Connect(d.close)
 glyph(close,"x",19,19,16,white)
 local sum,total=0,0
 for _,row in rows do sum+=row[6] total+=#row[7] end
 label(a,"전체 진행도",pad,81,88,24,14,muted,true)
 label(a,sum.." / "..total,W-pad-73,81,73,24,15,mint)
 for k=1,20 do
  local pitch=(w-164)/20
  chip(a,pad+90+(k-1)*pitch,90,pitch-2,6,k<=math.floor(sum*20/total) and mint or "2C455F",2)
 end
 local cx,cy=W*.5,compact and 302 or 266
 local dx,dy=compact and 94 or 211,compact and 113 or 76
 local bw,bh=compact and 175 or 230,compact and 128 or 130
 local coreSize=compact and 78 or 117
 for i,row in rows do
  local sx=i%2==1 and -1 or 1
  local sy=i<=2 and -1 or 1
  local x,y=cx+sx*dx,cy+sy*dy
  local tone=i==focus and row[3] or "345371"
  local ex,ey=compact and x or x-sx*bw*.5,compact and y-sy*bh*.5 or y
  local elbow=compact and x or cx+sx*74
  local height=compact and cy or ey
  local function wire(x1,y1,x2,y2)
   local d1,d2=x2-x1,y2-y1
   line(a,(x1+x2)/2,(y1+y2)/2,math.sqrt(d1*d1+d2*d2),i==focus and 4 or 2,tone,math.deg(math.atan2(d2,d1)))
  end
  wire(cx,cy,elbow,height) wire(elbow,height,ex,ey)
  circle(a,elbow,height,10,tone) circle(a,elbow,height,4,"0B192C")
 end
 local hub=circle(a,cx,cy,coreSize,"0A172A") hub.Name="MapCenter"
 outline(hub,"48667B",2)
 local z=coreSize/2
 outline(circle(hub,z,z,coreSize-13,"153A49"),mint,1.5)
 local gem=chip(hub,z-13,z-13,26,26,"39FFD5",5) gem.Rotation=45
 skin.fade(gem,"FFFFFF","309FDA",50)
 local glint=chip(hub,z-5,z-6,10,10,"D7FFF5",2) glint.Rotation=45
 for j=0,11 do
  local t=math.pi*j/6
  line(hub,z+(z-12)*math.cos(t),z+(z-12)*math.sin(t),5,2,j%3==0 and "FFCD67" or "6AB7B8",j*30)
 end
 if not compact then label(a,"ENERGY CORE",cx-65,cy+65,130,18,12,mint) end
 for i,row in rows do
  local level=row[6]
  local fee=row[7][level+1]
  local active=i==focus
  local x=cx+(i%2==1 and -dx or dx)
  local y=cy+(i<=2 and -dy or dy)
  local b=box(a,x,y,bw,bh,active and "223E52" or "182D43",14,nil,"ImageButton")
  b.Name="Branch"..i b.AnchorPoint=Vector2.new(.5,.5) b.AutoButtonColor=false
  outline(b,active and row[3] or "34516A",active and 2 or 1)
  local zoom=new("UIScale",b,{Scale=1})
  b.MouseEnter:Connect(function() tween(zoom,.11,{Scale=1.022}) end)
  b.MouseLeave:Connect(function() tween(zoom,.11,{Scale=1}) end)
  b.Activated:Connect(function() tapBranch(i) end)
  local ic=chip(b,12,12,36,36,"0B1B30",10)
  glyph(ic,row[2],18,18,22,row[3])
  label(b,row[1],58,9,bw-70,25,18,white,true)
  label(b,"Lv. "..level.."    "..pct(i,level),58,32,bw-69,20,14,row[3],true)
  local width=bw-28
  chip(b,14,63,width,5,"0D2035",3)
  if level>0 then chip(b,14,63,math.max(5,width*level/#row[7]),5,row[3],3) end
  local foot=chip(b,11,80,bw-22,36,"0D2035",9)
  if fee then
   picture(foot,d.coin,9,9,18)
   label(foot,cash.format(fee),34,1,bw-82,34,16,short(d,fee) and "FF9B9B" or "FFD488",true)
  else label(foot,"최대 단계",10,1,bw-60,34,15,mint,true) end
  if active then glyph(foot,"check",bw-39,18,15,row[3]) end
 end
 local btnWidth=compact and 156 or 224
 box(a,pad,H-95,w,1,"355068")
 label(a,r[9],pad,H-79,w-btnWidth-10,26,17,white,true)
 label(a,cost and pct(focus,n).."   →   "..pct(focus,n+1) or pct(focus,n).."   MAX",pad,H-50,w-btnWidth-10,25,18,accent,true)
 local confirm=box(a,W-pad-btnWidth,H-77,btnWidth,57,not cost and "304356" or low and "583343" or mint,13,nil,"ImageButton")
 confirm.Name="ConfirmUpgrade"
 label(confirm,not cost and "최대 강화" or low and "코인 부족" or "강화하기",0,0,btnWidth,57,20,not cost and muted or low and "FFB0B7" or "0A3438")
 if cost and not low then confirm.Activated:Connect(function() purchase(focus) end) end
 if d.notice then result(a,W,116,d.notice,d.ok) end
end
]====================]
local function same(a,b)
 return a:gsub("%s+"," ")==b:gsub("%s+"," ")
end
assert(same(currentTree,nextTree) or same(currentTree,[====================[local function upgradeTree(d)
 local compact=d.w/d.h<1.03
 local W,H=compact and 398 or 706,compact and 586 or 520
 local scale=math.min(d.w/(W+24),d.h/(H+24),1.28)
 local a=box(d.canvas,d.w/2,d.h/2,W,H,"132438",20,nil,"ImageButton")
 a.Name="Dialog" a.AnchorPoint=Vector2.new(.5,.5) a.ZIndex=6 a.AutoButtonColor=false
 skin.edge(a,"69D9CC",1.5,.18)
 skin.fade(a,"FFFFFF","939FC6",65)
 skin.header(box(a,0,0,W,60,"FFFFFF",17),"69D9CC")
 local zoom=new("UIScale",a,{Scale=scale})
 if d.animate=="open" then
  mapState={}
  zoom.Scale=scale*.96 tween(zoom,.15,{Scale=scale})
 end
 local rows={
  {"채굴 속도","pick","F1BC82","F7EEE2","speedUpgrade",d.speedTier or 0,shop.speedPrices,shop.speedPercent,"초당 타격"},
  {"이동 속도","right","76DCC5","E0F5F0","moveUpgrade",d.moveTier or 0,shop.movePrices,shop.movePercent,"이동 속도"},
  {"지상 복귀","clock","B5AFE6","EDEBF6","focusUpgrade",d.focusTier or 0,shop.focusPrices,shop.focusPercent,"복귀 대기 시간"},
  {"채굴 범위","range","87C6E6","E6F2FA","rangeUpgrade",d.rangeTier or 0,shop.rangePrices,shop.rangePercent,"굴착 반경"},
 }
  if d.animate=="tab" then mapState.focus=d.row end
 local focus=rows[mapState.focus] and mapState.focus or 1
 local function purchase(i)
  mapState.tap=nil
  local row=rows[i]
  local level=row[6]
  local fee=row[7][level+1]
  if a.Parent and i==focus and fee and not short(d,fee) then
   d.send(row[5],d.rigOwner,level)
  end
 end
 local function tapBranch(i)
  if not a.Parent then return end
  local now=os.clock()
  local prev=mapState.tap
  local level=rows[i][6]
  if i==focus and prev and prev.branch==i and prev.level==level and prev.owner==d.rigOwner and now-prev.at<=.4 then
   purchase(i)
   return
  end
  mapState.tap={branch=i,level=level,owner=d.rigOwner,at=now}
  if i~=focus then d.selectTab(5,i) end
 end
 local mint="77E6C8"
 local muted="ADBED1"
 local pad=compact and 14 or 22
 local w=W-2*pad
 local function pct(i,n)
  return (n==0 and "" or i==3 and "−" or "+")..rows[i][8](n).."%"
 end
 local function price(p,x,y,width,cost)
  if not cost then label(p,"최대 단계",x,y,width,28,16,mint) return end
  picture(p,d.coin,x,y+4,20)
  label(p,cash.format(cost),x+24,y,width-24,28,18,short(d,cost) and "FF858E" or "FFDB8A",true)
 end
 glyph(a,"up",pad+15,36,29,mint)
 label(a,"업그레이드",pad+37,16,compact and 113 or 170,40,compact and 22 or 26,white,true)
 local wallet=compact and 119 or 168
 local purse=box(a,W-pad-wallet-52,18,wallet,34,"0A192B",14)
 picture(purse,d.coin,9,6,22)
 label(purse,cash.format(d.coins or 0),37,2,wallet-45,30,17,"FFE2A1",true)
 local close=push(a,"Close",W-pad-38,15,40,44,"34465A",navy,d.close)
 glyph(close,"x",20,19,19,white)
 local sum,total=0,0
 for _,r in rows do sum+=r[6] total+=#r[7] end
 label(a,"전체 진행도",pad,65,90,22,15,muted,true)
 box(a,pad+96,73,w-180,6,"354B60",3)
 if sum>0 then box(a,pad+96,73,(w-180)*sum/total,6,mint,3) end
 label(a,sum.." / "..total,W-pad-79,62,79,28,16,mint)
  local cx,cy=W/2,(H-4)/2
 local dx,dy=compact and 101 or 166,compact and 106 or 80
 local function hex(p,x,y,size,color)
  for _,angle in {0,60,120} do
   box(p,x-size/2,y-size*.289,size,size*.578,color,5,angle)
  end
 end
 for i,r in rows do
  local sx=i%2==1 and -1 or 1
  local sy=i<=2 and -1 or 1
  local x,y=cx+sx*dx,cy+sy*dy
  local angle=math.deg(math.atan2(sy*dy,sx*dx))
  local distance=math.sqrt(dx*dx+dy*dy)
  local color=i==focus and r[3] or "446078"
  line(a,(cx+x)/2,(cy+y)/2,distance,10,"0B1A2A",angle)
  line(a,(cx+x)/2,(cy+y)/2,distance,4,color,angle)
  local mid=box(a,(cx+x)/2-5,(cy+y)/2-5,10,10,color,2,45)
  if not compact then
   local endX=x+sx*116
   line(a,x+sx*58,y,116,3,"40576E",0)
   hex(a,endX,y,42,"425870")
   hex(a,endX,y,39,"192D42")
   if r[6]+1<#r[7] then
    label(a,"Lv. "..(r[6]+2),endX-19,y-10,38,20,12,muted)
   else glyph(a,"check",endX,y,18,r[6]==#r[7] and mint or muted) end
  end
 end
 local core=box(a,cx-45,cy-45,90,90)
 core.Name="MapCenter"
 hex(core,45,45,90,"0A192B")
 hex(core,45,45,84,"E9BE70")
 hex(core,45,45,79,"243C51")
 local me=game.Players.LocalPlayer
 local face=picture(core,"rbxthumb://type=AvatarHeadShot&id="..(me and me.UserId or 1).."&w=150&h=150",10,10,70)
 face.Name="Avatar"
 face.BackgroundColor3=C("83B9CC") face.BackgroundTransparency=0
 new("UICorner",face,{CornerRadius=UDim.new(1,0)})
 for i,r in rows do
  local n=r[6]
  local cost=r[7][n+1]
  local active=i==focus
  local x=cx+(i%2==1 and -dx or dx)
  local y=cy+(i<=2 and -dy or dy)
  local b=box(a,x,y,136,144,nil,nil,nil,"ImageButton")
  b.Name="Branch"..i b.AnchorPoint=Vector2.new(.5,.5) b.AutoButtonColor=false
  local z=new("UIScale",b,{Scale=1})
  b.MouseEnter:Connect(function() tween(z,.1,{Scale=1.035}) end)
  b.MouseLeave:Connect(function() tween(z,.1,{Scale=1}) end)
  b.Activated:Connect(function() tapBranch(i) end)
  hex(b,68,72,132,active and r[3] or "48617A")
  hex(b,68,72,active and 124 or 129,active and C(r[3]):Lerp(C("122438"),.82):ToHex() or "1C3147")
  glyph(b,r[2],68,29,23,r[3])
  label(b,r[1],9,43,118,26,19,white)
  label(b,"Lv. "..n.."   ·   "..pct(i,n),9,69,118,19,14,r[3])
  if cost then price(b,28,92,88,cost)
  else label(b,"최대 단계",18,92,100,25,16,mint) end
 end
 local r=rows[focus]
 local n=r[6]
 local cost=r[7][n+1]
 local low=cost and short(d,cost)
 local bw=compact and 162 or 246
 box(a,pad,H-96,w,1,"354A60")
 label(a,focus==3 and "지상 복귀 시간" or r[1],pad+2,H-81,w-bw-14,29,20,white,true)
 label(a,cost and (pct(focus,n).."   →   "..pct(focus,n+1)) or (pct(focus,n).."   ·   최대 단계"),pad+2,H-50,w-bw-14,23,16,muted,true)
 local confirm=push(a,"ConfirmUpgrade",W-pad-bw,H-75,bw,58,not cost and "344A5D" or low and "552F40" or mint,navy,
  cost and not low and function() purchase(focus) end or nil)
 label(confirm,not cost and "최대 강화" or low and "코인 부족" or "강화하기",0,0,bw,52,20,not cost and muted or low and "FFACB3" or "103A36")
 if d.notice then result(a,W,111,d.notice,d.ok) end
end
]====================]),"Install the current mine-ui/ShopFront first")
local revision=original:sub(1,uiStart-1)..nextTree..original:sub(uiEnd)
local saved=Instance.new("Folder") saved.Name="BeforeTwinLab"
local backup=ui:Clone() backup.Source=original backup.Parent=saved
local staged={}
for _,id in {"PlotA","PlotB","PlotC","PlotD"} do
 local plot=workspace.Core52[id]
 local shop=plot["Upgrade Shop"]
 local copy=shop:Clone()
 local lab=build(copy)
 assert(#lab:GetDescendants()>400 and (copy.UpgradeEngineer.HumanoidRootPart.Position-shop.UpgradeEngineer.HumanoidRootPart.Position).Magnitude<.001)
 local folder=Instance.new("Folder") folder.Name=id folder.Parent=saved
 table.insert(staged,{shop,copy,plot,folder})
end
local client=Instance.new("LocalScript") client.Name="TwinLab" client.Source=[====================[-- Deterministic exhibition loop. No dependency on wallets, upgrades, or remotes.
local pose=require(script:WaitForChild("Motion"))
local world=workspace:WaitForChild("Core52")
local displays={}
for _,id in {"PlotA","PlotB","PlotC","PlotD"} do
 local plot=world:WaitForChild(id)
 local shop=plot:WaitForChild("Upgrade Shop")
 local lab=shop:WaitForChild("TwinLab",12)
 if lab then table.insert(displays,{lab=lab,last=-1,offset=#displays*1.63}) end
end
local connection
connection=game:GetService("RunService").Heartbeat:Connect(function()
 local cam=workspace.CurrentCamera
 if not cam then return end
 local t=time()
 for _,entry in displays do
  local lab=entry.lab
  if not lab.Parent then continue end
  local distance=(cam.CFrame.Position-lab:GetPivot().Position).Magnitude
  local delay=distance<48 and 0 or distance<95 and 1/24 or 1/10
  if distance<185 and t-entry.last>=delay then
   entry.last=t
   pose(lab,t+entry.offset)
  end
 end
end)
script.Destroying:Once(function() connection:Disconnect() end)
]====================]
local module=Instance.new("ModuleScript") module.Name="Motion" module.Source=[====================[-- All transforms are relative to an immutable shop pivot. No purchase listeners.
local F,R,V=CFrame.new,CFrame.Angles,Vector3.new
local pi,sin,cos=math.pi,math.sin,math.cos
local function pose(lab,t)
 local B=lab:GetPivot()
 local phase=t%9
 local function pulse(start,len)
  local u=(phase-start)%9
  return math.clamp(math.min(u/.48,(len-u)/.52),0,1)
 end
 local v=math.max(pulse(.35,2.7),pulse(4.95,2.55))
 local pos=V(0,.79+.042*sin(3*t),2.51)
 local function mv(name,c)
  lab[name]:PivotTo(B*c)
 end
 mv("Core",F(pos)*R(.65,t*1.37,.7))
 mv("Orbit",F(pos)*R(.44,t*1.7,0))
 mv("RearRotor",F(0,1.74,.59)*R(0,0,t*.59+.8*v))
 mv("Cog",F(0,7.88,4.51)*R(0,0,t*.125))
 for _,sign in {-1,1} do
  local id=sign<0 and "L" or "R"
  local a=V(1.59*sign,.02,2.51)
  local c=V(sign*(1.69-.35*v),2.03-.32*v+.047*sin(t*2.7),2.51)
  local d=c-a
  local b=(a+c)*.5+V(d.Y,-d.X,0).Unit*(sign*math.sqrt(1.185^2-d.Magnitude^2*.25))
  local function aim(p,q) return F(p)*R(0,0,math.atan2(p.X-q.X,q.Y-p.Y)) end
  mv("Shoulder"..id,aim(a,b))
  mv("Elbow"..id,aim(b,c))
  mv("Injector"..id,aim(c,pos))
  local beam=lab["Beam"..id]
  local tip=c+(pos-c).Unit*.826
  local endp=pos+(c-pos).Unit*.27
  local r=.065+.014*sin(t*32)
  beam.Size=V(r,r,(endp-tip).Magnitude)
  beam.CFrame=B*CFrame.lookAt((tip+endp)*.5,endp)
  beam.Transparency=1-math.clamp((v-.56)*2.8,0,1)
 end
 for i=1,11 do
  local p=lab["Signal"..i]
  local h=.045+(.08+v*.19)*(.5+.5*sin(9*t+i*.85))
  p.Size=V(.062,h,.026) p.CFrame=B*F((i-6)*.103,-.315+h/2,3.395)
 end
 -- Both toes point toward -X. The track and the planted sole share exactly the same +X displacement.
 local cycles=t*1.32-.42*sin(2*pi*t/9)
 for i=1,2 do
  local u=(cycles+(i-1)*.5)%1
  local x,y,tilt
  if u<.5 then x=-.46+1.84*u y=0 tilt=0
  else
   local k=(u-.5)*2
   x=.46+.92*k-1.84*k*k*(3-2*k)
   y=.42*sin(k*pi)^2
   tilt=.23*sin(k*2*pi)*sin(k*pi)
  end
  mv("Boot"..i,F(4.61+x,.305+y+.87*math.abs(sin(tilt)),i==1 and 1.91 or 2.83)*R(0,0,tilt))
 end
 for i=1,14 do
  lab["Tread"..i].CFrame=B*F(4.61+((i*.23+1.84*cycles)%3.22)-1.61,.263,2.37)
 end
 for _,name in {"DrumA","DrumB"} do
  mv(name,F(name=="DrumA" and 3.06 or 6.16,.11,2.37)*R(0,0,-1.84*cycles/.15))
 end
 local hit=phase%3
 local k=math.clamp((hit-.44)/.68,0,3)
 local angle=.75*(1-sin(k*pi)^4)
 mv("Pick",F(-5.62,1.618,2.43)*R(0,0,angle))
 local lift=(t/2.8)%1
 for i=1,2 do
  local u=(lift+(i-1)*.5)%1
  local r=lab["Wave"..i]
  mv(r.Name,F(9.69,-2.36+3.85*u,4.24))
  for _,p in r:GetChildren() do p.Transparency=1-.82*sin(pi*u) end
 end
 for i=1,2 do
  local height=.24+1.47*(.5+.5*sin(t*2.24))
  local p=lab["Charge"..i]
  p.Size=V(height,.25,.25)
  p.CFrame=B*F(i==1 and 8.35 or 11.03,-1.89+height/2,4.24)*R(0,0,pi/2)
 end
 mv("NeedleL",F(-3.49,2.19,1.54)*R(0,0,.72-1.48*sin(k*pi)^4))
 mv("NeedleR",F(5.16,2.23,1.38)*R(0,0,1.15*cos(2*pi*t/9)))
end
return pose
]====================] module.Parent=client
editor:UpdateSourceAsync(ui,function(s) assert(s==original) return revision end)
saved.Parent=storage
for _,tuple in staged do
 tuple[1].Parent=tuple[4]
 tuple[2].Parent=tuple[3]
end
client.Parent=scripts
return "TwinLab installed on "..#staged.." plots"
