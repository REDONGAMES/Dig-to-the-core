local rs=game.ReplicatedStorage
local lab=require(rs.PetProgression)
local cash=require(rs.ToolCatalog).cash
local run=game:GetService("RunService")
local rgb=Color3.fromHex
local off=UDim2.fromOffset
local colors={"9CB9D7","62E9A9","57D5FF","999AFF","F18DFF","FFD068"}
local accents={"5DF0C1","6CDFFF","D6A0FF"}
local M={}
local rng=Random.new()
local pending,rolled,sequence,started
local duration=2.85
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
 if not id or not sequence then return end
 rolled={id,rank}
 started=os.clock()
 sequence[20]=id
end
local function busy()
 return pending~=nil or (rolled~=nil and os.clock()-started<duration+.55)
end
function M.render(slot,data,message,canvas,w,h,show,draw,btn,rect,text,obj,picture,items,styles,send)
 local spec=lab.machines[slot]
 local accent=accents[slot]
 local list=pool(slot)
 local byId={}
 for _,tab in items do for _,item in tab do byId[item[1]]=item end end
 local tall=w/h<1.15
 local W,H=tall and 380 or 760,tall and 650 or 448
 local z=math.min(1.18,(w-12)/W,(h-12)/H)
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
 local base=rect(a,0,0,W,H,"FFFFFF",22)
 grad(base,"203550","0C162C")
 edge(base,"627D9D",1.5)
 local top=rect(a,14,12,38,38,"0B192F",12)
 edge(top,accent,1,.35)
 for i=0,2 do rect(top,7+i*9,10+math.abs(i-1)*3,6,8,accent,4) end
 rect(top,11,21,16,10,accent,5)
 label(a,spec.name.." 펫 뽑기",62,6,149,32,23).TextXAlignment=Enum.TextXAlignment.Left
 label(a,"PET  /  0"..slot,63,34,110,18,12,accent).TextXAlignment=Enum.TextXAlignment.Left
 local balance=rect(a,W-169,14,112,33,"0A1628",16)
 edge(balance,"506582")
 local coin=rect(balance,9,8,17,17,"FFB329",9)
 edge(coin,"FFE790",2)
 rect(coin,7,4,3,9,"FFF2A4",2)
 label(balance,cash.format(data.Coins),31,0,74,33,15,"FFE198")
 local close=btn(a,"Close",W-47,14,33,33,function()show(nil)end)
 rect(close,0,0,33,33,"3A4C66",10)
 for _,r in {-45,45} do rect(close,8,15,17,3,"FFFFFF",2,r) end
 local sw,sh=tall and 352 or 396,tall and 233 or 288
 local stage=rect(a,14,62,sw,sh,"FFFFFF",16)
 grad(stage,"081228","193150")
 edge(stage,accent,1,.58)
 local cx,cy=sw/2,sh*.45
 local halo=rect(stage,cx-88,cy-88,176,176,accent,88,0,.93)
 local rim=edge(halo,accent,1,.65)
 local orbit=rect(stage,cx-77,cy-77,154,154,nil,77)
 edge(orbit,accent,1,.8)
 for i=1,28 do
  local q=i*math.pi/14
  rect(stage,cx+83*math.cos(q)-1,cy+83*math.sin(q)-3,2,6,accent,1,i*180/14+90,i%7==0 and .1 or .68)
 end
 for i=1,12 do
  star(stage,i%2==0 and sw-15-i*5 or 15+i*5,18+(i*47)%(sh-66),i%3==0 and 9 or 5,"607C99")
 end
 local strip=rect(stage,1,cy-78,sw-2,156)
 strip.ClipsDescendants=true
 local cards={}
 for i=1,5 do cards[i]=rect(strip,0,0,144,144) end
 local pointer=rect(stage,cx-5,cy-88,10,10,accent,2,45)
 local title=label(stage,"",8,sh-47,sw-16,25,20)
 local sub=label(stage,"",8,sh-22,sw-16,18,13,accent)
 local right=rect(a,tall and 14 or 422,tall and 305 or 62,tall and 352 or 324,tall and 244 or 288,"101F36",16)
 edge(right,"405775")
 local rw=tall and 352 or 324
 label(right,"등급",10,5,78,30,14,"ADC4DF")
 label(right,"등급 확률",rw-184,5,84,30,14,"ADC4DF")
 label(right,"펫 한 마리당",rw-98,5,92,30,14,"ADC4DF")
 local step=tall and 34 or 41
 for i,weight in spec.weights do
  local c=weight>0 and colors[i] or "7C8DA4"
  local row=rect(right,8,35+(i-1)*step,rw-16,step-4,c,8,0,.91)
  rect(row,12,(step-14)/2,10,10,c,2,45)
  label(row,lab.names[i],27,0,57,step-4,15,c)
  local bar=rw-284
  rect(row,87,step/2-4,bar,5,"091427",3)
  if weight>0 then rect(row,87,step/2-4,math.max(2,bar*weight/10000),5,c,3) end
  label(row,string.format("%g%%",weight/100),rw-192,0,84,step-4,16)
  label(row,string.format("%.4g%%",weight/100/(lab.first[i+1]-lab.first[i])),rw-105,0,88,step-4,14,"B8CCE5")
 end
 local info=label(a,message or "같은 등급의 펫은 각각 같은 확률로 등장해요.",10,H-96,W-20,27,14,message and "FF91A1" or "B4C9E3")
 local inv=tall and 100 or 180
 local manage=btn(a,"Inventory",14,H-64,inv,49,function()if not busy() then show("펫 장착") end end)
 edge(rect(manage,0,0,inv,49,"263C59",13),"526D90")
 label(manage,"펫 관리",0,0,inv,49,17)
 local bw=W-inv-39
 local low=cash.less(data.Coins,spec.price)
 local buy=btn(a,"DrawPet",inv+25,H-64,bw,49,function()
  if busy() then return end
  if low then info.Text="코인이 부족해요." info.TextColor3=rgb("FF92A1") return end
  local ticket={}
  sequence={}
  for n=-2,23 do sequence[n]=list[rng:NextInteger(1,#list)] end
  pending=ticket
  rolled=nil
  if not send() then pending=nil return end
  task.delay(8,function()
   if pending==ticket then pending=nil if a.Parent then draw() end end
  end)
  draw()
 end)
 rect(buy,0,3,bw,49,"071222",14)
 local fill=rect(buy,0,0,bw,49,"FFFFFF",13)
 local disabled=low or busy()
 local paint=grad(fill,disabled and "7F93AD" or "FFF2AB",disabled and "647F9A" or "FFB437",75)
 edge(fill,"FFEDAE",1,.45)
 local action=label(buy,"",8,0,bw-16,49,18,"18253B")
 local burst={}
 local lastFrame=0
 local function update()
  if not a.Parent then return end
  if not busy() and os.clock()-lastFrame<1/30 then return end
  lastFrame=os.clock()
  local elapsed=rolled and os.clock()-started or 0
  local u=math.clamp(elapsed/duration,0,1)
  local spinning=pending or (rolled and u<1)
  local won=rolled and u>=1
  local age=elapsed-duration
  local c=won and colors[rolled[2]] or accent
  local cursor=rolled and 20*(1-(1-u)^3) or 0
  local center=math.round(cursor)
  for i=center-2,center+2 do
   local card=cards[i%5+1]
   local dist=i-cursor
   local focus=math.max(0,1-math.abs(dist))
   local id=if rolled or pending then sequence[i] else list[(i+#list+1)%#list+1]
   if card.Name~=id then
    card:ClearAllChildren()
    card.Name=id
    local modelHost=rect(card,0,0,144,144)
    picture(modelHost,byId[id],true,0,0,144,nil,styles[id] or "Original")
    obj("UIScale",card,{Scale=1})
   end
   local pop=won and math.sin(math.min(1,age/.42)*math.pi)*.17 or 0
   local scale=.53+focus*(.47+pop)
   card.UIScale.Scale=scale
   card.Position=off(cx-1+dist*130-72*scale,78-72*scale+focus*math.sin(os.clock()*2.5)*3)
   local view=card:FindFirstChildWhichIsA("ViewportFrame",true)
   if view then
    view.ImageTransparency=(1-focus)*.60
    if won and focus>.99 and age<.65 then
     local yaw=-.24+math.sin(age/.65*math.pi)*.72
     view.CurrentCamera.CFrame=CFrame.lookAt(Vector3.new(yaw,.12,-1).Unit*4.75,Vector3.zero)
    elseif won and focus>.99 and age<.72 then
     view.CurrentCamera.CFrame=CFrame.lookAt(Vector3.new(-.24,.12,-1).Unit*4.75,Vector3.zero)
    end
   end
  end
  halo.BackgroundColor3=rgb(c)
  rim.Color=rgb(c)
  pointer.BackgroundColor3=rgb(c)
  halo.BackgroundTransparency=.89+.035*math.sin(os.clock()*3)-(won and .28*math.max(0,1-age/.6) or 0)
  if won and age<.85 then
   for i=1,16 do
    local q=i*math.pi/8
    local v=age/.85
    local radius=54+(1-(1-v)^3)*(42+i%3*17)
    if not burst[i] then
     burst[i]=star(stage,0,0,9+i%3*3,i%2==0 and c or "FFFFFF")
     obj("UIScale",burst[i],{Scale=1})
    end
    burst[i].Position=off(cx+radius*math.cos(q),cy+radius*.64*math.sin(q))
    burst[i].Rotation=120*v
    burst[i].UIScale.Scale=1-v
   end
  elseif #burst>0 then
   for _,s in burst do s:Destroy() end
   table.clear(burst)
  end
  title.Text=won and (lab.names[rolled[2]].."  ·  "..byId[rolled[1]][2]) or spinning and "펫을 뽑고 있어요…" or "어떤 펫을 만날까요?"
  title.TextColor3=rgb(won and c or "F3FAFF")
  sub.Text=won and ("획득 완료   /   보유 "..lab.count(data,rolled[1],rolled[2]).."마리") or spinning and "✦    ✦    ✦" or "등장 펫 미리보기"
  if not busy() and disabled and not low then
   disabled=false
   paint.Color=ColorSequence.new(rgb("FFF2AB"),rgb("FFB437"))
  end
  action.Text=busy() and "뽑는 중…" or ((low and "코인 부족" or won and "다시 뽑기" or "1회 뽑기").."    ·    "..cash.format(spec.price).." 코인")
 end
 update()
 local conn=run.RenderStepped:Connect(update)
 a.Destroying:Once(function() conn:Disconnect() end)
end
return M
