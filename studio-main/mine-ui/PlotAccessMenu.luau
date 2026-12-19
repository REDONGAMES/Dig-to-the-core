local players=game:GetService("Players")
local me=players.LocalPlayer
local pg=me:WaitForChild("PlayerGui")
local remote=game.ReplicatedStorage:WaitForChild("MineVisits")
local ts=game:GetService("TweenService")
local C=Color3.fromHex
local off=UDim2.fromOffset
local M={}
local gui,render,data,notice
local modes={{"private","나만"},{"friends","친구만"},{"list","화이트리스트"},{"public","서버 전체"}}
local info={
 private="나만 채굴할 수 있어요. 첫 등록 시 화이트리스트 모드로 바뀌어요.",
 friends="Roblox 친구만 방문할 수 있어요. 저장된 명단은 유지돼요.",
 list="등록된 사람만 방문해 함께 채굴할 수 있어요.",
 public="현재 서버의 모든 플레이어가 방문해 채굴할 수 있어요."
}
local function node(class,p,x,y,w,h,c,r)
 local o=Instance.new(class)
 o.Position=off(x,y) o.Size=off(w,h) o.BorderSizePixel=0
 o.BackgroundTransparency=c and 0 or 1
 if c then o.BackgroundColor3=C(c) end
 if r then Instance.new("UICorner",o).CornerRadius=UDim.new(0,r) end
 o.Parent=p
 return o
end
local function box(...)return node("Frame",...) end
local function edge(o,c,t)
 local v=Instance.new("UIStroke",o)
 v.ApplyStrokeMode=Enum.ApplyStrokeMode.Border v.Color=C(c) v.Transparency=t or .3 v.Thickness=1.2
 return v
end
local function grad(o,a,b)
 local g=Instance.new("UIGradient",o)
 g.Color=ColorSequence.new(C(a),C(b)) g.Rotation=24
end
local function label(p,x,y,w,h,s,size,color,center)
 local o=node("TextLabel",p,x,y,w,h)
 o.Font=Enum.Font.BuilderSansBold o.Text=s o.TextColor3=C(color or "F0F7FF") o.TextScaled=true
 o.TextXAlignment=center and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
 Instance.new("UITextSizeConstraint",o).MaxTextSize=size
 return o
end
local function button(p,x,y,w,h,s,bg,fg,fn)
 local o=node("TextButton",p,x,y,w,h,bg,10)
 o.Text="" o.AutoButtonColor=false o.Name=s
 label(o,4,0,w-8,h,s,15,fg,true)
 local border=edge(o,fg,.79)
 local function focus(v) ts:Create(border,TweenInfo.new(.14),{Transparency=v}):Play() end
 o.MouseEnter:Connect(function()focus(.18)end)
 o.MouseLeave:Connect(function()focus(.79)end)
 o.SelectionGained:Connect(function()focus(.18)end)
 o.SelectionLost:Connect(function()focus(.79)end)
 o.Activated:Connect(fn)
 return o
end
local function close()
 if gui then gui:Destroy() end
 gui=nil render=nil data=nil notice=nil
end
function M.open()
 if gui then return end
 gui=Instance.new("ScreenGui")
 gui.Name="PlotAccessMenu" gui.DisplayOrder=14490 gui.ResetOnSpawn=false
 gui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
 local bg=node("TextButton",gui,0,0,0,0,"020A19")
 bg.Size=UDim2.fromScale(1,1) bg.BackgroundTransparency=.24 bg.Text="" bg.AutoButtonColor=false bg.Modal=true bg.Selectable=false
 bg.Activated:Connect(close)
 local base=box(gui,0,0,560,480)
 base.Position=UDim2.fromScale(.5,.54) base.AnchorPoint=Vector2.one*.5 base.Active=true
 local scale=Instance.new("UIScale",base)
 local function resize()
  local v=gui.AbsoluteSize
  scale.Scale=math.min(1.2,(v.X-14)/560,(v.Y-14)/480)
 end
 gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
 box(base,0,7,560,480,"030C1D",22).BackgroundTransparency=.23
 local card=box(base,0,0,560,480,"FFFFFF",22)
 grad(card,"193855","09172C") edge(card,"83BEDA")
 local emblem=box(card,19,15,48,48,"0D2337",14)
 edge(emblem,"5FE5CB",.48)
 for i=0,2 do
  local layer=box(emblem,14,9+i*5,20,20,({"407D9A","52B8BB","85F5D4"})[3-i],4)
  layer.Rotation=45
 end
 label(card,80,12,284,31,"부지 권한 관리",23)
 local status=label(card,81,43,404,19,"서버와 연결 중…",13,"9ABCD7")
 button(card,501,17,39,39,"×","304960","FFFFFF",close)
 local head=box(card,18,76,524,90,"0C1D31",15)
 edge(head,"527B9A",.57)
 local controls=box(head,0,0,524,90)
 local tabs=box(card,18,178,524,36)
 local field=node("TextBox",card,18,225,524,37,"0C1D31",10)
 field.Name="PlayerSearch" field.ClearTextOnFocus=false field.Text="" field.PlaceholderText="이름 또는 @사용자 이름 검색"
 field.PlaceholderColor3=C("91ACC5") field.TextColor3=C("F2F8FF") field.TextSize=15 field.Font=Enum.Font.BuilderSansBold
 field.TextXAlignment=Enum.TextXAlignment.Left
 local pad=Instance.new("UIPadding",field) pad.PaddingLeft=UDim.new(0,16)
 edge(field,"48728C",.45)
 local list=node("ScrollingFrame",card,18,273,524,148)
 list.Name="AccessRows" list.ScrollBarThickness=4 list.ScrollBarImageColor3=C("60DCC9")
 list.ScrollingDirection=Enum.ScrollingDirection.Y list.CanvasSize=off(0,0)
 local foot=box(card,18,431,524,34,"102A40",10)
 local note=label(foot,9,0,506,34,"",14,"A3EBD9",true)
 local tab,confirm=1,nil
 local sent=0
 local function send(op,id)
  if os.clock()-sent<.34 then return end
  sent=os.clock() confirm=nil
  note.Text="서버 확인 중…"
  remote:FireServer(op,id)
 end
 local function ask(op,id,explain)
  local token=op..tostring(id)
  if confirm==token then send(op,id) return end
  confirm=token
  note.Text=explain.."  ·  한 번 더 눌러 확정"
  task.delay(4,function() if confirm==token and card.Parent then confirm=nil render() end end)
 end
 local function showRows()
  list:ClearAllChildren()
  if not data then return end
  local roster,online={},{}
  for _,p in data.roster do
   online[tostring(p.id)]=p
   if tab==1 or (tab==3 and p.guest) then table.insert(roster,p) end
  end
  if tab==2 then
   for key,name in data.ids do
    table.insert(roster,online[key] or {id=tonumber(key),name=name,display=name,offline=true})
   end
  end
  table.sort(roster,function(a,b) if a.offline~=b.offline then return not a.offline end return a.name:lower()<b.name:lower() end)
  local term=field.Text:lower():gsub("^%s*@?",""):gsub("%s+$","")
  local count=0
  for _,p in roster do
   if not (p.name:lower():find(term,1,true) or p.display:lower():find(term,1,true)) then continue end
   local saved=data.ids[tostring(p.id)]~=nil
   local row=box(list,1,1+count*65,515,59,"203B53",12)
   count+=1
   local avatar=node("ImageLabel",row,9,7,45,45,"0E2439",12)
   avatar.Image="rbxthumb://type=AvatarHeadShot&id="..p.id.."&w=100&h=100"
   edge(avatar,p.offline and "8393AC" or "72E3D0",.4)
   local dot=box(row,45,43,10,10,p.offline and "96ABC2" or "53E4B2",5)
   edge(dot,"16344B",0)
   local name=label(row,66,6,215,24,p.display,17)
   name.AutoLocalize=false
   label(row,66,30,218,21,"@"..p.name..(p.offline and "  ·  오프라인" or p.guest and "  ·  방문 중" or ""),13,"B1CBDE").AutoLocalize=false
   if data.host then
    label(row,294,9,211,41,p.id==data.host and "방문 중인 부지" or "방문 중",14,"B9DDFF",true)
   else
    if p.guest then
     button(row,288,11,99,37,"내보내기","533344","FFB7C0",function() send("remove",p.id) end)
    elseif tab==1 and p.available and p.visit then
     button(row,288,11,99,37,p.friend and "친구 방문" or "방문하기","275583","CBE7FF",function() send("visit",p.id) end)
    elseif tab==1 then
     label(row,288,11,99,37,p.available and "방문 제한" or "준비 중",13,"A4C1D6",true)
    end
    if tab~=3 then
     button(row,396,11,108,37,saved and "목록 삭제" or "+ 추가",saved and "45394A" or "65E4C7",saved and "FFC7C7" or "073C42",function()
      if saved then ask("delete",p.id,"@"..p.name.." 삭제")
      else send("add",p.id) end
     end)
    end
   end
  end
  if count==0 then
   label(list,6,40,504,44,term~="" and "검색 결과가 없어요." or ({"같은 서버에 다른 플레이어가 없어요.","서버 목록에서 + 추가를 눌러 등록하세요.","현재 내 부지에 방문자가 없어요."})[tab],16,"B0CADF",true)
  end
  list.CanvasSize=off(0,count*65)
 end
 render=function()
  if not data or not card.Parent then return end
  controls:ClearAllChildren() tabs:ClearAllChildren()
  local n,g=0,0
  for _ in data.ids do n+=1 end
  for _,p in data.roster do if p.guest then g+=1 end end
  status.Text=(data.persistent and (data.saving and "저장 중" or "자동 저장") or "임시 세션 · 저장 불가").."   /   등록 "..n.."명   /   방문 "..g.."명"
  if data.host then
   label(controls,16,10,320,33,"다른 부지에서 채굴 중",20)
   label(controls,16,46,320,28,"내 부지로 돌아가면 권한을 변경할 수 있어요.",14,"AAC9DE")
   button(controls,349,22,159,45,"내 부지로 복귀","FFD27C","473318",function()send("home")end)
  else
   for i,mode in modes do
    local active=data.mode==mode[1]
    button(controls,10+(i-1)*127,10,122,39,mode[2],active and "6AE5CC" or "203B54",active and "083F40" or "C8DDED",function()
     if active then return end
     if mode[1]=="public" or g>0 then ask("mode",mode[1],"공개 범위를 "..mode[2].."(으)로 변경") else send("mode",mode[1]) end
    end)
   end
   label(controls,14,54,496,26,info[data.mode] or info.private,14,"BBD5E8",true)
  end
  for i,s in {"서버 인원  "..#data.roster,"화이트리스트  "..n,"방문자  "..g} do
   button(tabs,(i-1)*177,0,170,35,s,i==tab and "FFCF7B" or "213950",i==tab and "482F16" or "D3E6F4",function()
    tab=i confirm=nil field.Text="" list.CanvasPosition=Vector2.zero render()
   end)
  end
  if not confirm then note.Text=notice or "방문자는 채굴과 공동 보석 사용이 가능해요. 코인은 각자 정산돼요." end
  showRows()
 end
 field:GetPropertyChangedSignal("Text"):Connect(function() list.CanvasPosition=Vector2.zero showRows() end)
 gui.Parent=pg resize()
 ts:Create(base,TweenInfo.new(.2,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Position=UDim2.fromScale(.5,.5)}):Play()
 local current=gui
 task.spawn(function()
  while gui==current do remote:FireServer("list") task.wait(4) end
 end)
end
local function toast(msg)
 local prev=pg:FindFirstChild("PlotAccessNotice")
 if prev then prev:Destroy() end
 local layer=Instance.new("ScreenGui")
 layer.Name="PlotAccessNotice" layer.DisplayOrder=55 layer.ResetOnSpawn=false
 local f=box(layer,0,0,360,61,"102940",14)
 f.AnchorPoint=Vector2.new(.5,0) f.Position=UDim2.fromScale(.5,.1)
 edge(f,"6AE5CC")
 label(f,10,6,340,26,msg,16,"F0FAFF",true)
 label(f,8,32,344,22,"설정  ›  부지 권한 관리",13,"72E6CD",true)
 local scale=Instance.new("UIScale",f)
 layer.Parent=pg
 scale.Scale=math.clamp((layer.AbsoluteSize.X-22)/360,.6,1)
 ts:Create(f,TweenInfo.new(.2),{Position=UDim2.fromScale(.5,.14)}):Play()
 game:GetService("Debris"):AddItem(layer,4)
end
local accessCopy={
 ko={"출입 권한이 없어요","부지 주인에게 방문 허용을 요청하세요.","방문 메뉴로 입장하세요","설정 › 부지 권한 관리에서 방문을 선택하세요."},
 en={"Access denied","Ask the plot owner for permission to visit.","Use the visit menu","Choose Visit in Settings › Plot Access."},
 zh={"没有进入权限","请联系地块主人，申请访问权限。","请通过菜单访问","请在设置 › 地块权限管理中选择访问。"},
}
local function showAccess(kind)
 local previous=pg:FindFirstChild("PlotEntryNotice")
 if previous then previous:Destroy() end
 local layer=Instance.new("ScreenGui")
 layer.Name="PlotEntryNotice" layer.DisplayOrder=14510 layer.ResetOnSpawn=false layer.AutoLocalize=false
 local denied=kind=="denied"
 local accent=denied and "FFAB62" or "62EFDC"
 local card=Instance.new("CanvasGroup")
 card.Size=off(392,84) card.AnchorPoint=Vector2.new(.5,0)
 card.Position=UDim2.new(.5,0,.085,-16) card.GroupTransparency=1
 card.BackgroundColor3=C("FFFFFF") card.Parent=layer
 Instance.new("UICorner",card).CornerRadius=UDim.new(0,17)
 grad(card,denied and "412632" or "163D47","0C172B")
 edge(card,accent,.22)
 local badge=box(card,15,14,54,54,"0E1728",16)
 edge(badge,accent,.5)
 local arc=box(badge,18,11,18,24,nil,10)
 edge(arc,accent,0).Thickness=3
 if not denied then arc.Position=off(22,8) end
 local lock=box(badge,12,23,30,21,accent,6)
 box(lock,12,5,6,6,"192136",4)
 box(lock,14,9,2,7,"192136",1)
 local title=label(card,84,10,296,30,"",24,"FFE7CE")
 local hint=label(card,84,41,296,28,"",18,"EDF0FA")
 local function refresh()
  local t=accessCopy[me:GetAttribute("DTCSelectedLanguage") or me:GetAttribute("DTCTransferLanguage")] or accessCopy.ko
  title.Text=t[denied and 1 or 3]
  hint.Text=t[denied and 2 or 4]
 end
 refresh()
 local track=box(card,18,79,356,3,"414154",2)
 local bar=box(track,0,0,356,3,accent,2)
 local scale=Instance.new("UIScale",card)
 layer.Parent=pg
 local function fit() scale.Scale=math.clamp((layer.AbsoluteSize.X-24)/392,.4,1) end
 fit()
 layer:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
 local lang=me:GetAttributeChangedSignal("DTCSelectedLanguage"):Connect(refresh)
 layer.Destroying:Connect(function() lang:Disconnect() end)
 ts:Create(card,TweenInfo.new(.22),{Position=UDim2.fromScale(.5,.085),GroupTransparency=0}):Play()
 ts:Create(bar,TweenInfo.new(3.6,Enum.EasingStyle.Linear),{Size=off(0,3)}):Play()
 task.delay(3.6,function()
  if not layer.Parent then return end
  ts:Create(card,TweenInfo.new(.2),{GroupTransparency=1}):Play()
  game:GetService("Debris"):AddItem(layer,.22)
 end)
end
remote.OnClientEvent:Connect(function(op,packet)
 if op=="entry" then showAccess(packet) return end
 if op=="notice" then toast(packet) return end
 if op~="state" then return end
 if not gui then
  if packet.message=="새 방문자가 입장했어요." or packet.message=="권한 변경으로 복귀했어요." or packet.message=="방문 권한이 변경되어 내 부지로 돌아왔어요." or packet.message=="내 부지로 돌아왔어요." then toast(packet.message) end
  return
 end
 data=packet
 if packet.message then
  notice=packet.message
  local current=notice
  task.delay(3,function()if render and notice==current then notice=nil render() end end)
 end
 render()
end)
me:GetAttributeChangedSignal("MineReady"):Connect(function()if not me:GetAttribute("MineReady") then close() end end)
return M