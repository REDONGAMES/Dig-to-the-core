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
local panel=block(shade,0,0,480,520,"101829",22)
panel.AnchorPoint=Vector2.one*.5
panel.Position=UDim2.fromScale(.5,.5)
local stroke=Instance.new("UIStroke",panel)
stroke.Color=hex("465470")
stroke.Thickness=2
local scale=Instance.new("UIScale",panel)
local function fit()
 local v=shade.AbsoluteSize
 scale.Scale=math.max(.01,math.min(1.15,(v.X-16)/480,(v.Y-16)/520))
end
shade:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
fit()
local mode,msg,expected="home","",0
local requestId=0
local draw
local function page(m)
 mode=m msg="" draw()
end
local function close()
 if mode~="pending" then root:SetAttribute("OpenRebirth",false) end
end
local function button(t,x,y,w,h,bg,fg,fn)
 local a=block(panel,x,y,w,h,bg,12,"TextButton")
 label(a,t,0,0,w,h,18,fg)
 a.Activated:Connect(fn)
 return a
end
local function stats(n)
 local c,b,l=R.bonuses(n)
 local function mult(v) return ("×%.1f"):format(v):gsub("%.0$","") end
 return {mult(c),mult(b),"+"..l.."%"}
end
local function line(y,values,col,size)
 for i,v in values do label(panel,v,({24,192,280,368})[i],y,i==1 and 168 or 88,32,size or 16,col) end
end
local function depth() return math.clamp(p:GetAttribute("BestDigDepth") or 0,0,R.depth) end
draw=function()
 for _,a in panel:GetChildren() do if a:IsA("GuiObject") then a:Destroy() end end
 local n=R.count(p:GetAttribute("RebirthCount"))
 local rank,nextRank=R.rank(n)
 local cap=n==R.limit
 local earned=p:GetAttribute("RunCoins") or 0
 local target=R.coinGoal(n)
 local funded=not cash.less(earned,target)
 local ready=depth()>=R.goal(n) and funded and not cap
 local banner=block(panel,16,16,448,92,"FFFFFF",16)
 local grad=Instance.new("UIGradient",banner)
 grad.Color=ColorSequence.new(hex("71341F"),hex("182440"))
 for i,c in {"A64328","EB6629","FFA434","FFE67B","FFFADB"} do
  local d=76-i*12
  local gem=block(banner,48-d/2,46-d/2,d,d,c,50)
  gem.Rotation=0
  gem.BackgroundTransparency=i==1 and .68 or 0
 end
 label(banner,"환생   "..n.." / 30     ·     REBIRTH",86,11,270,26,14,gold).TextXAlignment=Enum.TextXAlignment.Left
 label(banner,rank[2],86,36,300,43,28,rank[3]).TextXAlignment=Enum.TextXAlignment.Left
 if mode~="pending" then button("×",408,30,42,42,"30415B",white,close) end
 if mode=="tiers" then
  line(118,{"환생 횟수  /  칭호","판매","채굴력","행운"},sub,15)
  for i,row in R.ranks do
   local y=151+(i-1)*33
   if row==rank then block(panel,20,y,440,32,"31425B",9) end
   local v=stats(row[1])
   line(y,{row[1].."   "..row[2],v[1],v[2],v[3]},row[3],15)
  end
  button("돌아가기",24,454,432,48,"29435C",white,function()page("home")end)
 elseif mode=="confirm" then
  label(panel,"정말 "..(expected+1).."회차로 환생할까요?",0,130,480,40,24)
  local warn=block(panel,24,190,432,128,"41232F",14)
  label(warn,"영구 초기화",0,10,432,30,19,"FF8F92")
  label(warn,"부지와 채굴 깊이 · 코인과 보석 · 광물\n시추기와 냉각기 · 장비와 강화\n보석으로 구매한 장비도 사라져요.",0,42,432,76,17).LineHeight=1.25
  label(panel,"유지   /   펫 · 도감 · 환생 보너스",0,333,480,40,18,mint)
  label(panel,"환생 후에는 되돌릴 수 없어요.",0,390,480,32,16,sub)
  button("취소",24,447,140,54,"293951",white,function()page("home")end)
  button("초기화하고 환생",174,447,282,54,"FF8989","32192A",function()
   if mode~="confirm" then return end
   page("pending")
   requestId+=1
   local id=requestId
   remote:FireServer(expected,"RESET_MY_MINE")
   task.delay(25,function()
    if mode=="pending" and requestId==id then
     mode="home"
     msg="응답이 지연되고 있어요. 환생 횟수를 확인해 주세요."
     draw()
    end
   end)
  end)
 elseif mode=="pending" then
  label(panel,"새 부지를 준비하고 있어요…",0,230,480,50,22,gold)
 else
  local accent=ready and mint or gold
  local function left(a,t,x,y,w,h,size,col)
   local l=label(a,t,x,y,w,h,size,col)
   l.TextXAlignment=Enum.TextXAlignment.Left
   return l
  end
  local function num(v)
   return tostring(math.floor(v)):reverse():gsub("(%d%d%d)(%d)","%1,%2"):reverse()
  end
  local goal=R.goal(n)
  local d=depth()
  local ratio=cap and 1 or math.min(1,d/goal)
  local card=block(panel,20,119,440,112,"202D42",15)
  left(card,cap and "진엔딩 달성" or ((n+1).."번째 환생  ·  "..(goal==R.depth and "지구 중심" or "내핵")),16,9,300,24,16,accent)
  local function meter(y,name,value,fraction,met)
   local color=met and mint or gold
   left(card,name,16,y,126,21,14,sub)
   local l=label(card,value,142,y,282,21,15,color)
   l.TextXAlignment=Enum.TextXAlignment.Right
   local bar=block(card,16,y+23,408,6,"0D1524",3)
   if fraction>0 then
    local fill=block(bar,0,0,408*(met and 1 or math.min(.995,fraction)),6,"FFFFFF",3)
    Instance.new("UIGradient",fill).Color=ColorSequence.new(hex(met and "29ACAD" or "F46A36"),hex(color))
   end
  end
  if cap then
   label(card,"모든 환생을 완료했어요",0,40,440,42,21,mint)
  else
   label(card,((d>=goal and 1 or 0)+(funded and 1 or 0)).." / 2",334,9,88,23,15,accent)
   meter(34,"최고 깊이",num(d).." / "..num(goal).." 스터드",ratio,d>=goal)
   meter(70,"이번 회차 획득",cash.format(earned).." / "..cash.format(target).." 코인",tonumber(earned)/tonumber(target),funded)
  end
  left(panel,"영구 보너스",24,240,140,32,17,white)
  button("등급표  ›",344,238,112,34,"2D405A","CFDEFF",function()page("tiers")end)
  local before,after=stats(n),stats(n+1)
  for i,name in {"판매가","채굴력","행운"} do
   local col=({"FFD181","82D8FF","89EAC5"})[i]
   local a=block(panel,20+(i-1)*150,281,140,81,"1D2A40",13)
   label(a,name,0,8,140,25,15,col)
   label(a,cap and before[i] or before[i].." → "..after[i],0,34,140,35,17,white)
  end
  label(panel,nextRank and (nextRank[1].."회 달성 시  ·  "..nextRank[2]) or "최고 등급 달성",20,368,440,30,16,nextRank and nextRank[3] or gold)
  label(panel,msg~="" and msg or (cap and "30 / 30" or "펫과 도감 유지  ·  부지, 재화, 장비, 강화 초기화"),16,398,448,38,15,msg~="" and gold or sub).TextWrapped=true
  local cta=button(cap and "완료" or ready and "환생 조건 확인하기" or d<goal and num(goal-d).." 스터드 더 굴착하세요" or cash.format(cash.sub(target,earned)).." 코인 더 획득하세요",20,444,440,56,(ready or cap) and "FFFFFF" or "293952",(ready or cap) and "112533" or "CDDCF1",function()
   if cap then close() elseif ready then expected=n page("confirm") end
  end)
  if ready or cap then Instance.new("UIGradient",cta).Color=ColorSequence.new(hex("57DECB"),hex("ABF4CD")) end
 end
end
root:GetAttributeChangedSignal("OpenRebirth"):Connect(function()
 gui.Enabled=root:GetAttribute("OpenRebirth")==true
 if gui.Enabled then fit() page("home") end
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
 mode="home"
 msg=message
 draw()
end)