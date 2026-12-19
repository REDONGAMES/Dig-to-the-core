local rs=game:GetService("ReplicatedStorage")
local lab=require(rs:WaitForChild("PetProgression"))
local remote=rs:WaitForChild("PetStationAction")
local cash=require(rs.ToolCatalog).cash
local me=game.Players.LocalPlayer
local panel={data={Pets={}},names=lab.names}
local station,point,selected,grade,award,message,untilTime
local last=0
local reel=require(rs:WaitForChild("PetReel"))
local white,ink="FFFFFF","142F55"
local shades={"71CCF5","80E7AB","40D7DB","93A7FF","DA98FF","FFC642"}
local function firstGrade(id)
 local fallback=0
 for i=1,6 do
  local n=lab.count(panel.data,id,i)
  if n>=5 and i<6 then return i end
  if n>0 then fallback=i end
 end
 return fallback
end
function panel.pick(id,show)
 selected=id
 grade=firstGrade(id)
 if grade==0 then return end
 award=nil message=nil
 show("펫 합성")
end
function panel.summary(id)
 local best,value=lab.best(panel.data,id)
 local total=0
 for i=1,6 do total+=lab.count(panel.data,id,i) end
 return total,best,value
end
function panel.bind(show,draw,current)
 remote.OnClientEvent:Connect(function(op,id,rank,reason,kind)
  if op=="open" then
   if current() and current()~="펫 뽑기" then return end
   station,point=id,rank
   reel.open()
   selected,award,message=nil,nil,nil
   show("펫 뽑기")
  elseif op=="close" then
   if current()=="펫 뽑기" or current()=="펫 합성" then show(nil) end
  elseif op=="result" and current()==(kind=="draw" and "펫 뽑기" or "펫 합성") then
   if kind=="draw" then
    reel.result(id,rank)
    message=reason
    draw()
    return
   end
   if kind=="fuse" and id and id~=selected then return end
   if id then
    award={id,rank}
    untilTime=os.clock()+.48
    if kind=="fuse" then grade=rank end
   end
   message=reason
   draw()
  end
 end)
 game:GetService("RunService").Heartbeat:Connect(function()
  if current()~="펫 뽑기" then return end
  local root=me.Character and me.Character:FindFirstChild("HumanoidRootPart")
  if not root or not point or (root.Position-point).Magnitude>14 then show(nil) end
 end)
end
function panel.draw(mode,canvas,w,h,show,draw,btn,rect,text,obj,picture,items,styles)
 local data=panel.data
 local function send(op,key,r)
  if os.clock()-last<.45 then return false end
  last=os.clock()
  remote:FireServer(op,key,r,data.PetRevision or 0,data.PetOwner)
  return true
 end
 if mode=="펫 뽑기" then
  return reel.render(station,data,message,canvas,w,h,show,draw,btn,rect,text,obj,picture,items,styles,function()return send("draw",station,0)end)
 end
 local tone="7144CA"
 local id=selected
 local item
 for _,tab in ipairs(items) do for _,entry in ipairs(tab) do if entry[1]==id then item=entry end end end
 local skin=require(game.ReplicatedStorage:WaitForChild("MineUITheme"))
 local width,height=494,394
 local z=math.min(1.15,(w-14)/width,(h-14)/height)
 local a=btn(canvas,"Dialog",(w-width*z)/2,(h-height*z)/2,width,height,function() end)
 a.ZIndex=6
 obj("UIScale",a,{Scale=z})
 skin.sheet(a,width,height,58,"EBB562")
 skin.edge(rect(a,12,63,470,316,"EEF4FA",14),"C2D4E4",1)
 local function label(s,x,y,bw,bh,sz,c)
  local l=text(a,s,x,y,bw,bh,sz,c or ink)
  l.TextScaled=true
  obj("UITextSizeConstraint",l,{MaxTextSize=sz})
 end
 local function button(name,s,x,y,bw,bh,fill,fn)
  local b=btn(a,name,x,y,bw,bh,fn)
  rect(b,0,3,bw,bh,ink,10)
  skin.fade(rect(b,1,0,bw-2,bh-1,fill,9),"FFFFFF","CAD7F5")
  local title=text(b,s,4,0,bw-8,bh,17,white)
  title.TextScaled=true
  obj("UITextSizeConstraint",title,{MaxTextSize=17})
 end
 label("펫 합성",16,8,168,44,24,white)
 label(cash.format(data.Coins).." 코인",210,10,206,39,18,white)
 button("Close","×",437,10,40,35,"DE415C",function()show("펫 장착")end)
 rect(a,23,71,190,194,white,14)
 local face=rect(a,53,83,130,130)
 if item then
  picture(face,item,true,0,0,130,nil,styles[id] or "Original")
  local shown=grade
  label(item[2].."  ·  "..lab.names[shown],26,209,184,26,17)
  label("보유 "..lab.count(data,id,shown).."마리",27,235,182,22,14,tone)
  if untilTime and untilTime>os.clock() then
   local scale=obj("UIScale",face,{Scale=.65})
   game:GetService("TweenService"):Create(scale,TweenInfo.new(.36,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
   untilTime=nil
  end
 end
  label("재료 등급 선택",224,70,242,26,16)
  for i=1,6 do
   local n=lab.count(data,id,i)
   local x,y=224+((i-1)%2)*125,101+math.floor((i-1)/2)*48
   button("Grade"..i,lab.names[i].."  ×"..n,x,y,119,39,grade==i and tone or n>0 and "377AA8" or "889CB5",function()
    if n>0 then grade=i message=nil award=nil draw() end
   end)
  end
  local count=lab.count(data,id,grade)
  local textInfo=grade==6 and "전설은 최고 등급이에요." or ("5마리 → "..lab.names[grade+1].." 1마리  ·  효과 "..(lab.values[grade+1]-1).."%")
  label(message or (award and "합성 성공!  "..item[2].."  ·  "..lab.names[grade] or textInfo),20,245+20,454,30,16,message and "BF2546" or ink)
  label("합성 펫은 기본 효과보다 1%p 낮아요. 가장 높은 등급이 장착돼요.",22,292,450,20,13)
  button("Back","장착 관리",24,318,146,42,"426597",function()show("펫 장착")end)
  local ok=grade<6 and count>=5
  button("FusePet",grade==6 and "최고 등급" or ("5마리 합성   ·   "..count.." / 5"),179,318,290,42,ok and tone or "8194B1",function()
   if ok then send("fuse",id,grade) end
  end)
end
return panel
