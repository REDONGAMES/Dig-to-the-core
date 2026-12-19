local p=game.Players.LocalPlayer
local root=p:WaitForChild("PlayerGui")
local R=require(game.ReplicatedStorage:WaitForChild("CoreRebirth"))
local cash=require(game.ReplicatedStorage:WaitForChild("ToolCatalog")).cash
local remote=game.ReplicatedStorage:WaitForChild("CoreRebirthRequest")
local gui=Instance.new("ScreenGui")
gui.Name="CoreRebirthUI"
gui.ResetOnSpawn=false
gui.DisplayOrder=45
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
gui.Enabled=false
gui.Parent=root
local hex=Color3.fromHex
local gold,mint,white,sub="FFD484","67EBD1","EFF6FF","ADBFD7"
local function block(parent,x,y,w,h,color,r,kind)
 local a=Instance.new(kind or "Frame")
 a.Position=UDim2.fromOffset(x,y)
 a.Size=UDim2.fromOffset(w,h)
 a.BorderSizePixel=0
 a.BackgroundColor3=hex(color or "101829")
 a.BackgroundTransparency=color and 0 or 1
 if a:IsA("TextButton") then a.Text="" end
 if r then local c=Instance.new("UICorner",a) c.CornerRadius=UDim.new(0,r) end
 a.Parent=parent
 return a
end
local function label(a,t,x,y,w,h,size,color)
 local b=block(a,x,y,w,h,nil,nil,"TextLabel")
 b.Text=t
 b.Font=Enum.Font.GothamBold
 b.TextSize=size
 b.TextColor3=hex(color or white)
 return b
end
local shade=block(gui,0,0,1,1,"030917",0,"TextButton")
shade.BackgroundTransparency=.23
shade.Size=UDim2.fromScale(1,1)
local LOBBY=false
local preview=0
local skin=require(game.ReplicatedStorage:WaitForChild("MineUITheme"))
local tween=game:GetService("TweenService")
local panel=block(shade,0,0,760,520,"0D182B",23)
panel.AnchorPoint=Vector2.one*.5
panel.Position=UDim2.fromScale(.5,.5)
skin.edge(panel,"6285AD",1.5,.13)
local scale=Instance.new("UIScale",panel)
local mode,msg,expected,requestId="home","",0,0
local draw,compact,W,H
local function fit()
 local v=shade.AbsoluteSize
 local small=v.X/v.Y<1.09
 local changed=compact~=small
 compact=small
 W,H=if small then 420 else 750,if small then 695 else 520
 panel.Size=UDim2.fromOffset(W,H)
 scale.Scale=math.max(.01,math.min(1.15,(v.X-18)/W,(v.Y-18)/H))
 if changed and gui.Enabled and draw then draw() end
end
shade:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
fit()
local function page(m) mode=m msg="" draw() end
local function close()
 if mode~="pending" then root:SetAttribute("OpenRebirth",false) end
end
local function txt(a,t,x,y,w,h,size,c,align)
 local l=label(a,t,x,y,w,h,size,c)
 l.Font=if size>=19 then Enum.Font.BuilderSansExtraBold else Enum.Font.BuilderSansBold
 l.TextXAlignment=align or Enum.TextXAlignment.Center
 l.TextScaled=true
 Instance.new("UITextSizeConstraint",l).MaxTextSize=size
 return l
end
local L,Rt=Enum.TextXAlignment.Left,Enum.TextXAlignment.Right
local function key(parent,id,t,x,y,w,h,bg,fg,fn)
 local b=block(parent,x,y,w,h,bg,11,"TextButton")
 b.Name=id b.AutoButtonColor=false
 local f=txt(b,t,4,0,w-8,h,if h>43 then 19 else 16,fg)
 local s=skin.edge(b,fg,1,.78)
 local function glow(v)
  tween:Create(s,TweenInfo.new(.13),{Transparency=v and .12 or .78}):Play()
 end
 b.MouseEnter:Connect(function()glow(true)end)
 b.MouseLeave:Connect(function()glow(false)end)
 b.Activated:Connect(fn)
 return b
end
local function button(t,x,y,w,h,bg,fg,fn)
 return key(panel,"Action",t,x,y,w,h,bg,fg,fn)
end
local function stats(n)
 local c,b,l=R.bonuses(n)
 local function mult(v) return ("×%.1f"):format(v):gsub("%.0$","") end
 return {mult(c),mult(b),"+"..l.."%"}
end
local function num(n)
 return tostring(math.floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")
end
local function diamond(a,x,y,d,c)
 local q=block(a,x-d/2,y-d/2,d,d,c,math.max(1,d*.12))
 q.Rotation=45
 return q
end
local function orbit(a,x,y,d,c,w,alpha)
 local o=block(a,x-d/2,y-d/2,d,d,nil,500)
 skin.edge(o,c,w,alpha)
 return o
end
local function insignia(a,x,y,n,k)
 local tone=n==0 and "FFCB74" or R.rank(n)[3]
 local stage=block(a,x,y,230,230)
 stage.AnchorPoint=Vector2.one*.5
 Instance.new("UIScale",stage).Scale=k
 for i=1,7 do
  local d=215-i*15
  block(stage,115-d/2,115-d/2,d,d,"FF823E",500).BackgroundTransparency=.976-i*.006
 end
 orbit(stage,115,115,204,"79B8F0",1,.65)
 orbit(stage,115,115,168,"F4B75C",1,.35)
 for j=0,29 do
  local t=j*math.pi/15
  local bar=block(stage,113+93*math.sin(t),109-93*math.cos(t),4,12,j<n and "FFE298" or j%5==0 and "94AECE" or "405979",2)
  bar.Rotation=j*12
 end
 local rotor=block(stage,0,0,230,230)
 for j=0,2 do
  local t=j*math.pi*2/3
  diamond(rotor,115+102*math.sin(t),115-102*math.cos(t),10,"FFE19C")
 end
 tween:Create(rotor,TweenInfo.new(34,Enum.EasingStyle.Linear,Enum.EasingDirection.InOut,-1),{Rotation=360}):Play()
 skin.hex(stage,115,115,128,tone,"4F2540")
 skin.hex(stage,115,115,114,"E07841","211B36")
 for j=0,5 do
  local t=j*math.pi/3
  diamond(stage,115+62*math.sin(t),115-62*math.cos(t),6,"FFF2B8")
 end
 local jewel=diamond(stage,115,115,66,"FFFFFF")
 skin.fade(jewel,n==0 and "FFF6A2" or tone,n==0 and "FF5538" or "5C46BA",30)
 skin.edge(jewel,"FFAF56",4,.3)
 local inset=diamond(stage,115,115,46,"FFFFFF")
 skin.fade(inset,n==0 and "FE6423" or "492A9A",tone,20)
 diamond(stage,115,115,25,"FFFFCE")
 local flare=diamond(stage,115,115,14,"FFFFFF")
 tween:Create(flare,TweenInfo.new(1.25,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{BackgroundTransparency=.9}):Play()
end
local function hero(n,rank,nextRank,known)
 if panel:FindFirstChild("RankShowcase") then return end
 local w,h=compact and 384 or 300,compact and 155 or 422
 local a=block(panel,18,76,w,h,"FFFFFF",17)
 a.Name="RankShowcase"
 a:SetAttribute("Badge",tostring(compact)..tostring(known)..n)
 skin.fade(a,"243754","14192F",60)
 skin.edge(a,"576D92",1,.47)
 local rng=Random.new(246)
 for i=1,38 do
  local x,y=rng:NextInteger(12,w-12),rng:NextInteger(12,h-12)
  diamond(a,x,y,i%8==0 and 4 or 2,i%3==0 and gold or "BFDDFF").BackgroundTransparency=.59
 end
 local x=compact and 142 or 0
 local tw=w-x
 insignia(a,compact and 71 or 150,compact and 78 or 155,n,compact and .58 or 1.04)
 txt(a,known and "현재 등급" or "등급 미리보기",x,compact and 10 or 11,tw,26,15,gold)
 txt(a,rank[2],x,compact and 35 or 276,tw,40,27,rank[3])
 txt(a,("환생  %02d  /  30"):format(n),x,compact and 75 or 318,tw,25,17,white)
 block(a,x+23,compact and 105 or 357,tw-46,1,"41506B")
 txt(a,nextRank and ("다음 등급  ·  "..nextRank[2].."까지 "..(nextRank[1]-n).."회") or "최고 등급 달성",x+8,compact and 111 or 370,tw-16,30,15,mint)
end
local cinema=require(game.ReplicatedStorage:WaitForChild("RebirthCinema"))
local function heading(title,showRanks)
 txt(panel,title,24,10,showRanks and W-214 or W-100,44,25,white,L)
 if showRanks then key(panel,"Ranks","등급표  ›",W-178,14,103,36,"243752",gold,function()page("tiers")end) end
 if mode~="pending" then
  local x=key(panel,"Close","",W-57,14,37,36,"582E42","FFABB1",close)
  for _,angle in {-45,45} do block(x,9,16,19,3,"FFE1DB",2).Rotation=angle end
 end
 block(panel,20,61,W-40,1,"304560")
end
local function rankTable(n,known)
 heading("환생 등급표")
 local width=W-40
 local step=compact and 52 or 37
 local function row(j,items,c)
  local y=70+j*step
  local on=j>0 and select(3,R.rank(n))==j
  local r=block(panel,20,y,width,step-3,on and "1E464D" or j%2==0 and "16263D" or "122036",8)
  if on then skin.edge(r,mint,1,.3) end
  for i,item in items do
   local w=i==1 and width*.4 or width*.2
   txt(r,item,i==1 and 10 or width*(i*.2),0,w-(i==1 and 14 or 0),step-3,16,i==1 and c or white,i==1 and L or nil)
  end
 end
 row(0,{"횟수  /  칭호","판매가","채굴력","행운"},sub)
 for i,r in R.ranks do
  local v=stats(r[1])
  row(i,{("%02d   %s"):format(r[1],r[2]),v[1],v[2],v[3]},r[3])
 end
 button("돌아가기",20,H-62,width,44,"243B54",white,function()page("home")end)
end
local function visiting()
 return not LOBBY and p:GetAttribute("VisitingUserId")~=nil
end
local function home(n,known,rank,nextRank,cap,earned,target,funded,ready)
 heading("환생",true)
 hero(n,rank,nextRank,known)
 local board=block(panel,compact and 18 or 336,compact and 246 or 76,384,429)
 if visiting() then
  txt(board,"다른 부지를 방문 중이에요",0,85,384,44,21,white)
  txt(board,"내 부지로 돌아가면 환생 조건을 확인할 수 있어요.",0,139,384,38,16,sub)
  txt(board,"설정  ›  부지 권한 관리  ›  내 부지로 복귀",0,186,384,38,16,mint)
  key(board,"CloseVisit","닫기",0,362,384,59,"243B54",white,close)
  return
 end
 local d=math.clamp(p:GetAttribute("BestDigDepth") or 0,0,R.depth)
 local goal=R.goal(n)
 txt(board,cap and "최고 단계 완료" or (n+1).."번째 환생 조건",0,0,240,32,20,white,L)
 if known then
  local met=(d>=goal and 1 or 0)+(funded and 1 or 0)
  txt(board,cap and "30 / 30" or met.." / 2 충족",242,0,142,32,16,ready and mint or gold,Rt)
 else
  key(board,"Previous","‹",296,0,38,31,"243B54",white,function()preview=(preview+29)%30 draw()end)
  key(board,"Next","›",346,0,38,31,"243B54",white,function()preview=(preview+1)%30 draw()end)
 end
 local function meter(y,name,now,limit,met,v)
  local c=known and met and mint or gold
  txt(board,name,0,y,114,24,16,sub,L)
  txt(board,(known and now.."  /  " or "")..limit,110,y,274,24,16,c,Rt)
  local bar=block(board,0,y+29,384,9,"293B53",5)
  if known and v>0 then
   local line=block(bar,0,0,384*(met and 1 or math.min(v,.995)),9,"FFFFFF",5)
   skin.fade(line,met and "208FA4" or "EB642E",c,0)
  end
  for i=1,9 do block(bar,i*38.4,0,2,9,"102038") end
 end
 if cap then
  txt(board,"모든 환생을 완료했어요",0,42,384,80,21,mint)
 else
  meter(41,"최고 깊이",num(d),num(goal).." 스터드",d>=goal,d/goal)
  meter(92,"이번 회차 획득",cash.format(earned),cash.format(target).." 코인",funded,tonumber(earned)/tonumber(target))
 end
 txt(board,"영구 보너스",0,145,154,31,19,white,L)
 txt(board,known and "현재" or "예시",174,145,81,31,14,sub)
 txt(board,cap and "최대" or "환생 후",286,145,94,31,14,mint)
 local before,after=stats(n),stats(n+1)
 for i,name in {"판매가","채굴력","행운"} do
  local c=({gold,"83CEFF","7BF2C8"})[i]
  local row=block(board,0,178+(i-1)*46,384,41,"192A43",10)
  skin.hex(row,24,20,27,c,"142134")
  if i==1 then
   orbit(row,24,20,13,c,2,0)
   block(row,23,16,2,8,c,1)
  elseif i==2 then
   block(row,23,13,3,15,c,1).Rotation=36
   block(row,20,15,14,3,c,1).Rotation=36
  else
   for _,v in {{0,-4},{4,0},{-4,0},{0,4}} do block(row,21+v[1],17+v[2],6,6,c,4) end
  end
  txt(row,name,48,0,105,41,17,white,L)
  txt(row,before[i],174,0,81,41,17,sub)
  txt(row,"→",255,0,30,41,18,"849FBE")
  txt(row,after[i],286,0,94,41,20,c)
 end
 local note=LOBBY and (known and "환생은 채굴장 내 부지에서 진행해요." or "개인 기록 미연결  ·  화살표로 회차별 조건을 확인하세요.") or "펫과 도감은 유지돼요. 초기화 항목은 다음 화면에서 확인하세요."
 txt(board,msg~="" and msg or cap and "최고 등급에 도달했어요." or note,0,315,384,39,14,msg~="" and gold or sub)
 local action=cap and "닫기" or LOBBY and "채굴장 입장 메뉴 열기  ›" or ready and "환생 조건 확인하기  ›" or d<goal and num(goal-d).." 스터드 더 굴착하세요" or cash.format(cash.sub(target,earned)).." 코인 더 획득하세요"
 local live=LOBBY or ready or cap
 local b=key(board,"Continue",action,0,362,384,59,live and "FFFFFF" or "273952",live and "112838" or "CFDDED",function()
  if cap then close() elseif LOBBY then close() root:SetAttribute("RebirthTravel",true)
  elseif ready and not visiting() then expected=n page("confirm") end
 end)
 if live then skin.fade(b,"50DCC7","B1F7CA",10) end
end
draw=function()
 local known=not LOBBY or p:GetAttribute("MineStatsLoaded")==true
 local n=known and R.count(p:GetAttribute(LOBBY and "Rebirth" or "RebirthCount")) or preview
 local badge=tostring(compact)..tostring(known)..n
 for _,a in panel:GetChildren() do
  if a:IsA("GuiObject") and not (mode=="home" and a.Name=="RankShowcase" and a:GetAttribute("Badge")==badge) then a:Destroy() end
 end
 local rank,nextRank=R.rank(n)
 local cap=n==R.limit
 local earned=p:GetAttribute("RunCoins") or 0
 local target=R.coinGoal(n)
 local funded=if LOBBY then tonumber(earned)>=tonumber(target) else not cash.less(earned,target)
 local ready=known and not visiting() and (p:GetAttribute("BestDigDepth") or 0)>=R.goal(n) and funded and not cap
 if mode=="tiers" then rankTable(n,known)
 elseif mode=="confirm" then
  heading("환생 최종 확인")
  local x=(W-380)/2
  local y=(H-420)/2+33
  txt(panel,(expected+1).."회차로 환생할까요?",x,y,380,45,24,white)
  local warn=block(panel,x,y+60,380,148,"402432",15)
  skin.edge(warn,"E46E78",1,.4)
  txt(warn,"영구 초기화",0,12,380,28,19,"FF949C")
  txt(warn,"부지와 채굴 깊이 · 코인과 보석 · 광물",8,52,364,25,16,white)
  txt(warn,"시추기와 냉각기 · 장비와 강화",8,79,364,25,16,white)
  txt(warn,"보석으로 구매한 장비도 사라져요.",8,107,364,25,16,"FFC3B3")
  txt(panel,"유지   /   펫 · 도감 · 환생 보너스",x,y+220,380,38,17,mint)
  txt(panel,"환생 후에는 되돌릴 수 없어요.",x,y+273,380,30,16,sub)
  button("취소",x,y+325,120,55,"293951",white,function()page("home")end)
  button("초기화하고 환생",x+132,y+325,248,55,"FF8989","32192A",function()
   if mode~="confirm" or visiting() then return end
   page("pending")
   requestId+=1
   local id=requestId
   root:SetAttribute("RebirthSequence",true)
   remote:FireServer(expected,"RESET_MY_MINE")
   task.delay(25,function()
    if mode=="pending" and requestId==id then
     root:SetAttribute("RebirthSequence",false)
     mode="home"
     msg="응답이 지연되고 있어요. 환생 횟수를 확인해 주세요."
     draw()
    end
   end)
  end)
 elseif mode=="pending" then
  txt(panel,"새 부지를 준비하고 있어요…",0,H/2-25,W,50,22,gold)
 else home(n,known,rank,nextRank,cap,earned,target,funded,ready) end
end
root:GetAttributeChangedSignal("OpenRebirth"):Connect(function()
 gui.Enabled=root:GetAttribute("OpenRebirth")==true
 if gui.Enabled then fit() page("home") else
  local heroFrame=panel:FindFirstChild("RankShowcase")
  if heroFrame then heroFrame:Destroy() end
 end
end)
p:GetAttributeChangedSignal("VisitingUserId"):Connect(function()
 if gui.Enabled and (mode=="home" or mode=="confirm") then page("home") end
end)
for _,key in {"BestDigDepth","RebirthCount","RunCoins"} do
 p:GetAttributeChangedSignal(key):Connect(function()
  if gui.Enabled and mode=="home" and not gui:GetAttribute("Refreshing") then
   gui:SetAttribute("Refreshing",true)
   task.delay(.12,function()
    gui:SetAttribute("Refreshing",false)
    if gui.Enabled and mode=="home" then draw() end
   end)
  end
 end)
end
remote.OnClientEvent:Connect(function(ok,message)
 local pending=mode=="pending"
 requestId+=1
 mode="home"
 msg=message
 if ok and pending then
  root:SetAttribute("OpenRebirth",false)
  local ran,err=pcall(cinema,R.count(expected+1),message,false)
  if not ran then warn(err) end
 else
  draw()
 end
 root:SetAttribute("RebirthSequence",false)
end)
