-- Run after ApplyMineHUD, ApplyMineDigging, sprint and gate installers.
assert(game.PlaceId==101836088541822 and not game:GetService("RunService"):IsRunning())
local server=game.ServerScriptService
assert(server.HUDData.Source:find("function api.Visit(",1,true))
assert(server.DigServer.Source:find("hud.Host(player)",1,true))
local editor=game:GetService("ScriptEditorService")
editor:UpdateSourceAsync(server.SiteController,function(src)
 local s=src:gsub("\r","")
 local function replace(before,after)
  local i,j=s:find(before,1,true)
  assert(i,"SiteController changed: "..before)
  s=s:sub(1,i-1)..after..s:sub(j+1)
 end
 local handler=[==[local hud=require(script.Parent.HUDData)
local visits=Instance.new("RemoteEvent")
visits.Name="MineVisits"
visits:SetAttribute("InviteRange",10)
local function livingRoot(pl)
 local ch=pl.Character
 local hum=ch and ch:FindFirstChildOfClass("Humanoid")
 return hum and hum.Health>0 and ch:FindFirstChild("HumanoidRootPart")
end
local function withinInviteRange(pl,other)
 local a,b=livingRoot(pl),livingRoot(other)
 return a and b and (a.Position-b.Position).Magnitude<=visits:GetAttribute("InviteRange")
end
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
  if not withinInviteRange(pl,other) then visits:FireClient(pl,"far") return end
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
]==]
 if s:find('visits.Name="MineVisits"',1,true) then
  local first=assert(s:find("local hud=require(script.Parent.HUDData)",1,true))
  local _,last=s:find("visits.Parent=game.ReplicatedStorage",first,true)
  return s:sub(1,first-1)..handler..s:sub(assert(last)+1):gsub("^\n*","\n")
 end
 replace("local function enter(player, ch)",handler.."\nlocal function enter(player, ch)")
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
local toggle=box(gui,"TextButton","방문자 관리",9,110)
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
 local guests={}
 for _,p in players:GetPlayers() do
  if p:GetAttribute("VisitingUserId")==me.UserId then table.insert(guests,p) end
 end
 toggle.Visible=host~=nil or offer~=nil or #guests>0 or notice~=nil
 toggle.Text=notice or (host and "방문 중" or offer and "받은 초대" or "방문자 관리")
 if not host and not offer and #guests==0 then panel.Visible=false end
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
  row("내 부지 방문자")
  for _,p in guests do
   row("내보내기 · "..p.DisplayName.."  @"..p.Name,"remove",p)
  end
 end
 panel.Size=UDim2.fromOffset(302,y+3)
end
toggle.Activated:Connect(function() if not notice then panel.Visible=not panel.Visible draw() end end)
remote.OnClientEvent:Connect(function(op,p)
 if op=="offer" and p then
  offer=p
  panel.Visible=true
  task.delay(30,function() if offer==p then offer=nil draw() end end)
 else
  notice=({sent="초대 보냄",busy="초대 대기 중",expired="초대 만료",far="더 가까이 가세요"})[op]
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

local function livingRoot(pl)
 local ch=pl.Character
 local hum=ch and ch:FindFirstChildOfClass("Humanoid")
 return hum and hum.Health>0 and ch:FindFirstChild("HumanoidRootPart")
end
local prompts={}
local function addInviteButton(prompt,p,root)
 local button=box(gui,"TextButton","",0,172,teal)
 button.Name="InviteNearby"
 button.Visible=false
 local stroke=Instance.new("UIStroke",button)
 stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
 stroke.Color=Color3.fromRGB(114,237,222)
 stroke.Thickness=2
 local render
 local function hide()
  button.Visible=false
  if render then render:Disconnect() render=nil end
 end
 prompt.PromptHidden:Connect(hide)
 prompt.Destroying:Connect(function() hide() button:Destroy() end)
 prompt.PromptShown:Connect(function(input)
  hide()
  local hint=if input==Enum.ProximityPromptInputType.Keyboard then "[F] " elseif input==Enum.ProximityPromptInputType.Gamepad then "[Y] " else ""
  button.Text=hint.."부지 초대 · "..p.DisplayName
  render=game:GetService("RunService").RenderStepped:Connect(function()
   local camera=workspace.CurrentCamera
   if not camera or not root.Parent or prompts[p]~=prompt then hide() return end
   local point,shown=camera:WorldToViewportPoint(root.Position+Vector3.yAxis*3)
   button.Visible=shown
   button.Position=UDim2.fromOffset(math.clamp(point.X,90,math.max(90,gui.AbsoluteSize.X-90)),math.max(60,point.Y-42))
  end)
 end)
 button.Activated:Connect(function()
  if button.Visible and prompts[p]==prompt then remote:FireServer("invite",p.UserId) end
 end)
end
local function createPrompt(p,root)
 local prompt=Instance.new("ProximityPrompt")
 prompt.Name="InviteToMine"
 prompt.ActionText="부지 초대"
 prompt.ObjectText=p.DisplayName
 prompt.MaxActivationDistance=remote:GetAttribute("InviteRange")
 prompt.RequiresLineOfSight=false
 prompt.KeyboardKeyCode=Enum.KeyCode.F
 prompt.GamepadKeyCode=Enum.KeyCode.ButtonY
 prompt.ClickablePrompt=true
 prompt.Style=Enum.ProximityPromptStyle.Custom
 addInviteButton(prompt,p,root)
 prompt.Exclusivity=Enum.ProximityPromptExclusivity.OnePerButton
 prompt.Triggered:Connect(function()
  if prompts[p]==prompt then remote:FireServer("invite",p.UserId) end
 end)
 prompt.Parent=root
 return prompt
end
-- Characters may respawn or stream out without a player leaving the server.
local function updatePrompts()
 local roster=players:GetPlayers()
 local hosting={}
 for _,p in roster do
  local id=p:GetAttribute("VisitingUserId")
  if id then hosting[id]=true end
 end
 local hud=pg:FindFirstChild("FirstPlay16")
 local available=gui.Enabled and not offer and not panel.Visible and not notice
  and not me:GetAttribute("VisitingUserId") and not (hud and hud:GetAttribute("Modal"))
  and livingRoot(me)
 local targets={}
 if available then
  for _,p in roster do
   if p~=me and p:GetAttribute("MineReady") and not hosting[p.UserId] and not p:GetAttribute("VisitingUserId") then
    targets[p]=livingRoot(p)
   end
  end
 end
 for p,prompt in prompts do
  if not targets[p] or prompt.Parent~=targets[p] then
   prompts[p]=nil
   prompt:Destroy()
  end
 end
 for p,root in targets do
  if root and not prompts[p] then prompts[p]=createPrompt(p,root) end
 end
end
while gui.Parent do
 updatePrompts()
 task.wait(.2)
end
]==]
menu.Parent=parent
game:GetService("ChangeHistoryService"):SetWaypoint("Proximity invitations for nearby miners")
