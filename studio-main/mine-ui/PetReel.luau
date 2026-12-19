local rs=game.ReplicatedStorage
local lab=require(rs.PetProgression)
local cash=require(rs.ToolCatalog).cash
local run=game:GetService("RunService")
local rgb=Color3.fromHex
local off=UDim2.fromOffset
local colors={"BFCEE7","68F3B0","53DFFF","B59AFF","FF85D4","FFCD56"}
local accents={"5DF0C1","6CDFFF","D6A0FF"}
local M={}
local rng=Random.new()
local pending,rolled,sequence,started
M.duration=2.35
local duration=M.duration
local function pool(slot)
 local list={}
 for i,weight in lab.machines[slot].weights do
  if weight>0 then
   for n=lab.first[i],lab.first[i+1]-1 do table.insert(list,"pet"..n) end
  end
 end
 return list
end
function M.open()
 rolled=nil
end
function M.result(id,rank)
 pending=nil
 if not id or not sequence or not lab.native[id] then rolled=nil return end
 rolled={id,rank or lab.native[id]}
 started=os.clock()
 sequence[16]=id
end
local function busy()
 return pending~=nil or (rolled~=nil and os.clock()-started<duration+.55)
end
function M.render(slot,data,message,canvas,w,h,show,draw,btn,rect,text,obj,picture,items,styles,send)
 local spec=lab.machines[slot]
 local accent=accents[slot]
 local list=pool(slot)
 local featured=({{"pet9","pet3","pet15"},{"pet10","pet16","pet19"},{"pet24","pet27","pet18"}})[slot]
 local byId={}
 for _,tab in items do for _,item in tab do byId[item[1]]=item end end
 local tall=w/h<1.06
 local W,H=tall and 390 or 830,tall and 728 or 506
 local z=math.min(1.22,(w-12)/W,(h-12)/H)
 local a=btn(canvas,"Dialog",(w-W*z)/2,(h-H*z)/2,W,H,function() end)
 a.ZIndex=6
 obj("UIScale",a,{Scale=z})
 local function edge(p,c,t,alpha)
  return obj("UIStroke",p,{Color=rgb(c),Thickness=t or 1,Transparency=alpha or 0})
 end
 local function grad(p,c,d,r)
  return obj("UIGradient",p,{Color=ColorSequence.new(rgb(c),rgb(d)),Rotation=r or 90})
 end
 local function label(p,s,x,y,b,d,size,c)
  local l=text(p,s,x,y,b,d,size,c or "F3FAFF")
  l.TextScaled=true
  obj("UITextSizeConstraint",l,{MaxTextSize=size})
  return l
 end
 local function star(p,x,y,d,c)
  local f=rect(p,x,y,d,d)
  f.AnchorPoint=Vector2.new(.5,.5)
  rect(f,d*.41,0,d*.18,d,c,3)
  rect(f,0,d*.41,d,d*.18,c,3)
  rect(f,d*.32,d*.32,d*.36,d*.36,c,1,45)
  return f
 end
 local function gem(p,x,y,d,c)
  local f=rect(p,x,y,d,d,"FFFFFF",d*.22,45)
  grad(f,"FFFFFF",c,20)
  rect(f,d*.26,d*.26,d*.55,d*.55,c,2)
  return f
 end
 local function coin(p,x,y)
  local f=rect(p,x,y,18,18,"FFAB29",9)
  edge(f,"FFE593",1.6)
  rect(f,6,3,6,12,"FFF397",3,14)
 end
 local pad=tall and 12 or 18
 local sw,sh=tall and W-2*pad or 446,tall and 284 or 322
 local sy=72
 local base=rect(a,0,0,W,H,"FFFFFF",25)
 grad(base,"293158","10142C",70)
 edge(base,"879AD7",2,.23)
 rect(a,30,0,W-60,2,accent,1,0,.52)
 local med=rect(a,pad,14,43,43,"FFFFFF",15,-8)
 grad(med,accent,"6465E0",58)
 edge(med,"F3FAFF",1,.5)
 for i=0,2 do rect(med,8+10*i,8+math.abs(i-1)*4,7,9,"151A39",5) end
 rect(med,12,21,19,12,"151A39",7)
 local titleX=pad+54
 label(a,"PET   /   0"..slot,titleX,10,104,18,12,accent).TextXAlignment=Enum.TextXAlignment.Left
 label(a,spec.name.." 펫 뽑기",titleX,26,tall and 143 or 250,33,tall and 21 or 26).TextXAlignment=Enum.TextXAlignment.Left
 local balance=rect(a,W-pad-163,17,114,35,"0C1129",18)
 edge(balance,"555D87")
 coin(balance,10,8)
 label(balance,cash.format(data.Coins),34,0,73,35,16,"FFE494")
 local close=btn(a,"Close",W-pad-36,17,36,36,function() show(nil) end)
 rect(close,0,0,36,36,"424B74",13)
 for _,r in {-45,45} do rect(close,9,16,18,3,"F4F7FF",2,r) end

 -- Observatory stage. The carousel and rank labels use separate layers.
 local stage=rect(a,pad,sy,sw,sh,"FFFFFF",19)
 grad(stage,"0C1029","2B225C",72)
 local border=edge(stage,accent,1.4,.41)
 local cx,cy=sw/2,tall and 118 or 134
 local radius=tall and 94 or 109
 local rings={}
 for j=1,4 do
  local r=radius*(1.12-j*.115)
  local disk=rect(stage,cx-r,cy-r,r*2,r*2,accent,r,0,.93)
  rings[j]=disk
  if j==1 or j==3 then edge(disk,accent,1,.68) end
 end
 local wheel=rect(stage,cx,cy,0,0)
 local notches={}
 for i=1,40 do
  local angle=i*math.pi/20
  local r=radius+6
  local long=i%5==0
  local d=long and 9 or 4
  notches[i]=rect(wheel,r*math.cos(angle)-1,r*math.sin(angle)-d/2,2,d,accent,1,90+i*9,long and .12 or .58)
 end
 local lights={}
 for i=1,22 do
  local x=12+(i*71)%(sw-24)
  local y=15+(i*53)%(sh-36)
  if math.abs(cx-x)>radius*.73 then
   local f=star(stage,x,y,i%3==0 and 12 or 7,i%2==0 and accent or "F7E9FF")
   table.insert(lights,obj("UIScale",f,{Scale=1}))
  end
 end
 local beam=rect(stage,cx-68,cy+radius-18,136,5,accent,4,0,.34)
 local strip=rect(stage,2,0,sw-4,sh-7)
 strip.ClipsDescendants=true
 local cards={}
 for i=1,5 do
  local host=rect(strip,0,0,160,160)
  host.AnchorPoint=Vector2.new(.5,.5)
  cards[i]={host=host,size=obj("UIScale",host,{Scale=1})}
 end
 local pin=gem(stage,cx-6,cy-radius-6,12,accent)
 local tags={}
 for i=-1,1 do
  local bw=i==0 and 88 or 72
  local x=cx+i*(tall and 132 or 157)
  local y=i==0 and sh-40 or cy+53
  local badge=rect(stage,x-bw/2,y,bw,23,"111731",12)
  badge.Name="PetGrade"
  tags[i]={frame=badge,stroke=edge(badge,accent,1,.26),icon=rect(badge,11,8,7,7,accent,1,45),
   text=label(badge,"",21,0,bw-26,23,i==0 and 14 or 13)}
 end
 local title=label(stage,"",5,sh-73,sw-10,31,22)
 local result=rect(stage,cx-58,9,116,27,"FFE3A4",14)
 edge(result,"FFF0C7",1.2)
 label(result,"획득 완료",17,0,82,27,15,"271F39")
 for _,x in {14,102} do star(result,x,13,10,"714430") end
 local pulse=rect(stage,cx,cy,0,0,nil,500)
 pulse.AnchorPoint=Vector2.new(.5,.5)
 local wave=edge(pulse,accent,3,1)
 local burst={}
 for i=1,24 do
  local f=star(stage,0,0,7+i%4*3,"FFFFFF")
  burst[i]={f,obj("UIScale",f,{Scale=0})}
 end

 local rw=tall and sw or W-sw-3*pad
 local rh=tall and 245 or sh
 local right=rect(a,tall and pad or sw+2*pad,tall and sy+sh+12 or sy,rw,rh,"10162F",19)
 edge(right,"475480")
 local head=tall and 37 or 48
 label(right,"등장 등급",17,0,105,head,15,"DFE9FF").TextXAlignment=Enum.TextXAlignment.Left
 label(right,"등급 확률",rw-182,0,83,head,14,"B6C5E5")
 label(right,"한 마리당",rw-96,0,85,head,14,"B6C5E5")
 local step=(rh-head-7)/6
 local rows={}
 for i,weight in spec.weights do
  local c=weight>0 and colors[i] or "8992AC"
  local row=rect(right,9,head+(i-1)*step,rw-18,step-5,c,10,0,.91)
  local hh=step-5
  rows[i]=edge(row,c,1.4,1)
  gem(row,13,hh/2-6,12,c)
  label(row,lab.names[i],33,0,59,hh,15,c).TextXAlignment=Enum.TextXAlignment.Left
  local bw=rw-293
  rect(row,93,hh/2-3,bw,6,"090E23",3)
  if weight>0 then rect(row,93,hh/2-3,math.max(3,bw*weight/10000),6,c,3) end
  label(row,string.format("%g%%",weight/100),rw-191,0,83,hh,16)
  label(row,string.format("%.4g%%",weight/100/(lab.first[i+1]-lab.first[i])),rw-105,0,85,hh,14,"C8D3EC")
 end
 local info=label(a,message or "같은 등급의 펫은 각각 같은 확률로 등장해요.",10,H-108,W-20,30,14,message and "FF91A1" or "C1CDEA")
 local inv=tall and 98 or 180
 local manage=btn(a,"Inventory",pad,H-73,inv,54,function() if not busy() then show("펫 장착") end end)
 edge(rect(manage,0,0,inv,54,"303C62",15),"677BAC")
 label(manage,"펫 관리",0,0,inv,54,17)
 local bw=W-inv-2*pad-12
 local low=cash.less(data.Coins,spec.price)
 local warned=false
 local buy=btn(a,"DrawPet",pad+inv+12,H-73,bw,54,function()
  if busy() then return end
  if low then warned=true info.Text="코인이 부족해요." info.TextColor3=rgb("FF92A1") return end
  local ticket={}
  sequence={}
  for n=-2,18 do
   local j=rng:NextInteger(1,#list)
   if list[j]==sequence[n-1] then j=j%#list+1 end
   sequence[n]=list[j]
  end
  pending=ticket
  rolled=nil
  if not send() then pending=nil draw() return end
  task.delay(8,function()
   if pending==ticket then pending=nil if a.Parent then draw() end end
  end)
  draw()
 end)
 rect(buy,0,4,bw,54,"9B5427",16)
 local fill=rect(buy,0,0,bw,54,"FFFFFF",16)
 local paint=grad(fill,"FFF6A4","FFAD32",85)
 edge(fill,"FFF2AC",1.6,.24)
 local action=label(buy,"",10,0,bw-20,54,tall and 17 or 20,"21223E")
 local meter=rect(buy,15,47,0,3,"303355",2)
 local lastFrame=0
 local lastColor,wasDisabled
 local function update()
  if not a.Parent then return end
  local now=os.clock()
  if not busy() and now-lastFrame<1/30 then return end
  lastFrame=now
  local elapsed=rolled and now-started or 0
  local u=math.clamp(elapsed/duration,0,1)
  local spinning=pending or (rolled and u<1)
  local won=rolled and u>=1
  local age=elapsed-duration
  local c=won and colors[rolled[2]] or accent
  local v=math.clamp((u-.055)/.945,0,1)
  local cursor=rolled and 16*(1-(1-v)^2.35) or 0
  local center=math.round(cursor)
  local impact=won and math.exp(-age*5) or 0
  local pop=impact*math.sin(age*15)
  local pitch=tall and 132 or 157
  local function idAt(i)
   if rolled or pending then return sequence[i] end
   return featured[i+2] or list[1]
  end
  for i=center-2,center+2 do
   local card=cards[i%5+1]
   local dist=i-cursor
   local focus=math.max(0,1-math.abs(dist))
   local id=idAt(i)
   card.host.Visible=math.abs(dist)<1.62
   if not card.host.Visible then continue end
   if card.id~=id then
    if card.pic then card.pic:Destroy() end
    card.id=id
    card.pic=rect(card.host,0,0,160,160)
    picture(card.pic,byId[id],true,0,0,160,nil,styles[id] or "Original")
    card.view=card.pic:FindFirstChildWhichIsA("ViewportFrame",true)
   end
   local scale=(tall and .88 or 1)*(.57+focus*(.49+.34*pop))
   if spinning then scale*=1-.12*math.sin(u*math.pi) end
   card.size.Scale=scale
   card.host.Position=off(cx-2+dist*pitch,cy-2+math.sin(now*2.5+i)*3-13*pop*focus)
   card.host.ZIndex=1+math.round(focus*5)
   local view=card.view
   if view then
    view.ImageColor3=if spinning and i==16 then rgb("201D40") else Color3.new(1,1,1)
    view.ImageTransparency=(1-focus)*(won and .64 or .34)
    if won and focus>.99 and age<.72 and view.CurrentCamera then
     local yaw=-.24+math.sin(math.min(1,age/.65)*math.pi)*.85
     view.CurrentCamera.CFrame=CFrame.lookAt(Vector3.new(yaw,.12,-1).Unit*4.75,Vector3.zero)
    end
   end
  end
  for i,tag in tags do
   tag.frame.Visible=not spinning
   if not spinning then
    local id=idAt(center+i)
    local rank=if won and i==0 then rolled[2] else lab.native[id]
    if tag.rank~=rank then
     tag.rank=rank
     local tone=rgb(colors[rank])
     tag.stroke.Color=tone
     tag.icon.BackgroundColor3=tone
     tag.text.TextColor3=tone
     tag.text.Text=lab.names[rank]
    end
   end
  end
  if c~=lastColor then
   lastColor=c
   for _,o in rings do o.BackgroundColor3=rgb(c) end
   for _,o in notches do o.BackgroundColor3=rgb(c) end
   for i,o in rows do o.Transparency=if won and i==rolled[2] then .1 else 1 end
   border.Color=rgb(c)
   beam.BackgroundColor3=rgb(c)
   title.TextColor3=rgb(won and c or "F3FAFF")
   for i,p in burst do
    for _,arm in p[1]:GetChildren() do
     if arm:IsA("Frame") then arm.BackgroundColor3=rgb(i%3==0 and "FFFFFF" or c) end
    end
   end
  end
  wheel.Rotation=now*4+cursor*18
  rings[4].BackgroundTransparency=.9-.035*math.sin(now*3)-.38*impact
  pin.Rotation=45+math.sin(cursor*math.pi*2)*14
  for j,scale in lights do scale.Scale=.72+.34*math.sin(now*3+j*1.7) end
  local progress=math.clamp(age/.88,0,1)
  wave.Transparency=if won then math.min(1,.14+progress*1.4) else 1
  wave.Color=rgb(c)
  local size=radius*(.65+1.48*(1-(1-progress)^3))
  pulse.Size=off(size,size)
  if won and age<1.05 then
   for i,p in burst do
    local q=i*math.pi/12
    local t=math.min(1,age/(.62+i%4*.14))
    local r=48+(1-(1-t)^3)*(53+i%4*13)
    p[1].Position=off(cx+r*math.cos(q),cy+r*.65*math.sin(q)+t*t*13)
    p[1].Rotation=160*t
    p[2].Scale=(1-t*t)*(if rolled[2]>=5 then 1.28 else 1)
   end
  elseif won and burst[1][1].Visible then
   for _,p in burst do p[1].Visible=false end
  end
  title.Text=if spinning then (u>.8 and "곧 만나요!" or "펫을 뽑고 있어요…") else byId[idAt(center)][2]
  result.Visible=won and true or false
  pin.Visible=not won
  if won then result.BackgroundColor3=rgb(c) end
  if won and not warned then info.Text=byId[rolled[1]][2].."  ·  현재 "..lab.count(data,rolled[1],rolled[2]).."마리 보유" end
  local disabled=low or busy()
  if disabled~=wasDisabled then
   wasDisabled=disabled
   paint.Color=ColorSequence.new(rgb(disabled and "A9BBDB" or "FFF6A4"),rgb(disabled and "687FA5" or "FFAD32"))
  end
  meter.Visible=spinning and true or false
  if spinning then meter.Size=off((bw-30)*u,3) end
  action.Text=busy() and (won and "획득 완료!" or "뽑는 중…") or ((low and "코인 부족" or won and "다시 뽑기" or "1회 뽑기").."    ·    "..cash.format(spec.price).." 코인")
 end
 update()
 local conn=run.RenderStepped:Connect(update)
 a.Destroying:Once(function() conn:Disconnect() end)
end
return M
