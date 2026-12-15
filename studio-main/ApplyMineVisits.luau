-- Run after ApplyMineHUD, ApplyMineDigging, sprint and gate installers.
assert(game.PlaceId==101836088541822 and not game:GetService("RunService"):IsRunning())
local server=game.ServerScriptService
assert(server.HUDData.Source:find("function api.Visit(",1,true))
assert(server.DigServer.Source:find("hud.Host(player)",1,true))
local editor=game:GetService("ScriptEditorService")
editor:UpdateSourceAsync(server.SiteController,function(src)
 local s=src:gsub("\r","")
 if s:find('visits.Name="MineVisits"',1,true) then return src end
 local function replace(before,after)
  local i,j=s:find(before,1,true)
  assert(i,"SiteController changed: "..before)
  s=s:sub(1,i-1)..after..s:sub(j+1)
 end
 replace("local function enter(player, ch)",[==[local hud=require(script.Parent.HUDData)
local visits=Instance.new("RemoteEvent")
visits.Name="MineVisits"
local invited,last={},{}
local function activeSlot(pl)
 return plotRules.getOwnedSlot(hud.Host(pl).UserId)
end
local function ready(pl)
 return pl and pl.Parent==players and pl:GetAttribute("MineReady") and hud.Mine(pl) and plotRules.getOwnedSlot(pl.UserId)
end
local function move(pl,plot,outside)
 pl:SetAttribute("Site",plot.Name)
 local ch=pl.Character
 local root=ch and ch:FindFirstChild("HumanoidRootPart")
 if not root then return end
 ch:PivotTo(if outside then outside.Owner.CFrame*CFrame.new(0,-15,21) else plotRules.surfaceCFrame(plot))
 root.AssemblyLinearVelocity=Vector3.zero
 root.AssemblyAngularVelocity=Vector3.zero
end
local function home(pl,outside)
 local host=hud.ReturnHome(pl)
 if not host then return end
 pl:SetAttribute("VisitingUserId",nil)
 local plot=plotRules.getOwnedSlot(pl.UserId)
 if plot then move(pl,plot,outside) end
 if not outside then task.spawn(hud.save,host,false) end
end
local function withdraw(pl)
 invited[pl]=nil
 for other,offer in invited do
  if offer.host==pl then invited[other]=nil end
 end
end
local function hasGuests(pl)
 for _,other in players:GetPlayers() do
  if other~=pl and hud.Host(other)==pl then return true end
 end
 return false
end
visits.OnServerEvent:Connect(function(pl,op,id)
 if not ready(pl) or os.clock()<(last[pl] or 0) then return end
 last[pl]=os.clock()+.35
 if op=="home" then home(pl) return end
 if hud.Host(pl)~=pl or type(id)~="number" or id~=id or math.abs(id)>9007199254740991 or id%1~=0 then return end
 local other=players:GetPlayerByUserId(id)
 if other==pl or not ready(other) then return end
 if op=="remove" and hud.Host(other)==pl then home(other) return end
 if hud.Host(other)~=other then return end
 if op=="invite" and not hasGuests(other) then
  local old=invited[other]
  if old and old.expires>os.clock() then visits:FireClient(pl,"busy") return end
  invited[other]={host=pl,expires=os.clock()+30}
  visits:FireClient(other,"offer",pl)
  visits:FireClient(pl,"sent")
 elseif op=="decline" or op=="accept" then
  local offer=invited[pl]
  if not offer or offer.host~=other then return end
  invited[pl]=nil
  if op=="decline" then return end
  if offer.expires<=os.clock() or hasGuests(pl) or not hud.Visit(pl,other) then
   visits:FireClient(pl,"expired")
   return
  end
  withdraw(pl)
  pl:SetAttribute("VisitingUserId",other.UserId)
  move(pl,activeSlot(pl))
 end
end)
visits.Parent=game.ReplicatedStorage

local function enter(player, ch)]==])
 replace("local p = plotRules.getOwnedSlot(player.UserId)","local p = activeSlot(player)")
 for _=1,2 do
  replace("plotRules.getOwnedSlot(player.UserId)~=p","activeSlot(player)~=p")
 end
 replace("local ownedPlot=plotRules.getOwnedSlot(pl.UserId)","local ownedPlot=activeSlot(pl)")
 replace(" local p=plotRules.release(player.UserId)",[==[ withdraw(player)
 last[player]=nil
 local slot=plotRules.getOwnedSlot(player.UserId)
 for _,other in players:GetPlayers() do
  if other~=player and hud.Host(other)==player then home(other,slot) end
 end
 local p=plotRules.release(player.UserId)]==])
 return s
end)
local parent=game.StarterPlayer.StarterPlayerScripts
local menu=parent:FindFirstChild("MineVisitMenu") or Instance.new("LocalScript")
menu.Name="MineVisitMenu"
menu.Source=[==[-- Session invitations. Only the server can switch plot and wallet.
local players=game:GetService("Players")
local me=players.LocalPlayer
local remote=game.ReplicatedStorage:WaitForChild("MineVisits")
local gui=Instance.new("ScreenGui")
gui.Name="MineVisitMenu"
gui.ResetOnSpawn=false
gui.DisplayOrder=10
gui.IgnoreGuiInset=true
gui.Parent=me:WaitForChild("PlayerGui")
local navy=Color3.fromRGB(23,40,63)
local teal=Color3.fromRGB(10,126,122)
local function box(parent,class,label,y,width,color)
 local obj=Instance.new(class)
 obj.AnchorPoint=Vector2.new(.5,0)
 obj.Position=UDim2.new(.5,0,0,y)
 obj.Size=UDim2.fromOffset(width,34)
 obj.BackgroundColor3=color or navy
 obj.BorderSizePixel=0
 if class~="Frame" then
  obj.Text=label
  obj.TextColor3=Color3.new(1,1,1)
  obj.Font=Enum.Font.GothamBold
  obj.TextSize=14
  obj.TextTruncate=Enum.TextTruncate.AtEnd
 end
 Instance.new("UICorner",obj).CornerRadius=UDim.new(0,10)
 obj.Parent=parent
 return obj
end
local toggle=box(gui,"TextButton","부지 초대",9,110)
local panel=box(gui,"Frame","",49,302)
local outline=Instance.new("UIStroke",panel)
outline.Color=Color3.fromRGB(94,209,195)
outline.Thickness=2
local pg=gui.Parent
local function align()
 local wallet=pg:FindFirstChild("DTCWalletBar")
 local row=wallet and wallet:FindFirstChild("Balances")
 local x,y=gui.AbsoluteSize.X/2,62
 if row then
  local pos=row.AbsolutePosition-gui.AbsolutePosition
  local edge=pos.X+row.AbsoluteSize.X
  if edge+126<=gui.AbsoluteSize.X then
   x,y=edge+65,pos.Y+(row.AbsoluteSize.Y-34)/2
  else
   y=pos.Y+row.AbsoluteSize.Y+6
  end
 end
 toggle.Position=UDim2.fromOffset(x,y)
 panel.Position=UDim2.fromOffset(math.clamp(x,155,math.max(155,gui.AbsoluteSize.X-155)),y+39)
end
task.spawn(function()
 local bar=pg:WaitForChild("DTCWalletBar",12)
 local row=bar and bar:WaitForChild("Balances",5)
 if row then
  row:GetPropertyChangedSignal("AbsolutePosition"):Connect(align)
  row:GetPropertyChangedSignal("AbsoluteSize"):Connect(align)
 end
 gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(align)
 align()
end)
local offer,notice
local function draw()
 align()
 local host=me:GetAttribute("VisitingUserId")
 if host then offer=nil end
 gui.Enabled=me:GetAttribute("MineReady")==true
 toggle.Text=notice or (host and "방문 중" or "부지 초대")
 for _,child in panel:GetChildren() do if child:IsA("GuiObject") then child:Destroy() end end
 local y=8
 local function row(label,op,p)
  local b=box(panel,op and "TextButton" or "TextLabel",label,y,282,op and teal or navy)
  y+=39
  if op then
   b.Activated:Connect(function()
    remote:FireServer(op,p and p.UserId)
    offer=nil
    panel.Visible=false
   end)
  end
 end
 if host then
  local p=players:GetPlayerByUserId(host)
  row((p and p.DisplayName or "친구").."님의 부지")
  row("가방과 코인은 이 부지에 따로 저장돼요")
  row("내 부지로 돌아가기","home")
 elseif offer then
  row(offer.DisplayName.."님의 부지 초대")
  row("가방과 코인은 각자 따로 받아요")
  row("수락하고 이동","accept",offer)
  row("거절","decline",offer)
 else
  row("내 부지에서 함께 굴착하기")
  local hosting=false
  for _,p in players:GetPlayers() do
   if p:GetAttribute("VisitingUserId")==me.UserId then hosting=true end
  end
  for _,p in players:GetPlayers() do
   if p~=me and p:GetAttribute("MineReady") then
    local guest=p:GetAttribute("VisitingUserId")
    local name=p.DisplayName.."  @"..p.Name
    if guest==me.UserId then row("내보내기 · "..name,"remove",p)
    elseif not guest then
     local busy=false
     for _,q in players:GetPlayers() do if q:GetAttribute("VisitingUserId")==p.UserId then busy=true end end
     if not busy then row("초대 · "..name,"invite",p) end
    end
   end
  end
  if y==47 then row("지금 초대할 수 있는 사람이 없어요") end
  if hosting then row("방문자를 내보낸 후 다른 부지에 갈 수 있어요") end
 end
 panel.Size=UDim2.fromOffset(302,y+3)
end
toggle.Activated:Connect(function() panel.Visible=not panel.Visible draw() end)
remote.OnClientEvent:Connect(function(op,p)
 if op=="offer" and p then
  offer=p
  panel.Visible=true
  task.delay(30,function() if offer==p then offer=nil draw() end end)
 else
  notice=({sent="초대 보냄",busy="초대 대기 중",expired="초대 만료"})[op]
  task.delay(2,function() notice=nil draw() end)
 end
 draw()
end)
local function watch(p)
 p:GetAttributeChangedSignal("VisitingUserId"):Connect(draw)
 p:GetAttributeChangedSignal("MineReady"):Connect(draw)
end
for _,p in players:GetPlayers() do watch(p) end
players.PlayerAdded:Connect(watch)
players.PlayerRemoving:Connect(function(p)
 if p==offer then offer=nil end
 task.defer(draw)
end)
panel.Visible=false
draw()
]==]
menu.Parent=parent
game:GetService("ChangeHistoryService"):SetWaypoint("Personal wallets for invited players")
