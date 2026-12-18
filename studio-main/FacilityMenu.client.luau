local player=game.Players.LocalPlayer
local gui=player:WaitForChild("PlayerGui")
local cash=require(game.ReplicatedStorage:WaitForChild("ToolCatalog")).cash
local balance
local function readBalance()
 local raw=player:GetAttribute("HUD16State")
 balance=raw and game.HttpService:JSONDecode(raw).Coins
end
player:GetAttributeChangedSignal("HUD16State"):Connect(readBalance)
readBalance()
local service=game:GetService("ProximityPromptService")
local rgb=Color3.fromRGB
local dark=rgb(23,27,43)
local paper=rgb(249,246,236)
local function make(parent,kind,props,radius)
 local obj=Instance.new(kind)
 for k,v in props do obj[k]=v end
 if radius then
  local corner=Instance.new("UICorner")
  corner.CornerRadius=UDim.new(0,radius)
  corner.Parent=obj
 end
 obj.Parent=parent
 return obj
end
local function box(parent,kind,x,y,w,h,color,title)
 local obj=make(parent,kind,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=color,BorderSizePixel=0},12)
 if title then
  obj.Text=title
  obj.Font=Enum.Font.GothamBold
  obj.TextColor3=if color==paper then dark else paper
  obj.TextSize=18
 end
 return obj
end
local function outline(obj,color)
 make(obj,"UIStroke",{Color=color,Thickness=3,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
local screen=make(gui,"ScreenGui",{Name="FacilityMenu",ResetOnSpawn=false,DisplayOrder=85})
local shown={}
local current
local function close()
 current=nil
 screen:ClearAllChildren()
 for _,b in shown do b.Enabled=true end
end
local function preview(view,model,rig)
 view:ClearAllChildren()
 local copy=model:Clone()
 if not copy then return end
 for _,v in copy:GetDescendants() do
  if (rig and v.Name=="DrillShaft") or v:IsA("LuaSourceContainer") or v:IsA("ProximityPrompt") then v:Destroy()
  elseif v:IsA("BasePart") then v.Anchored=true end
 end
 if rig and copy:FindFirstChild("Head") and copy:GetAttribute("ChuckOrigin") then
  copy.Head:PivotTo(copy:GetAttribute("ChuckOrigin"))
 end
 copy.Parent=view
 local cf,size=copy:GetBoundingBox()
 local camera=make(view,"Camera",{FieldOfView=35})
 local dir=model:GetPivot():VectorToWorldSpace(Vector3.new(.55,.3,-1).Unit)
 camera.CFrame=CFrame.lookAt(cf.Position+dir*size.Magnitude*1.72,cf.Position)
 view.CurrentCamera=camera
end
local function rigLimit(unit)
 local depth,cap=unit:GetAttribute("RigDepth"),unit:GetAttribute("MaxRigDepth")
 if unit:GetAttribute("BlockedRelic") then return "유물을 회수한 뒤 시추를 재개하세요." end
 if depth and cap and depth+4>cap then
  return if cap>=20000 then "지구 중심에 도달했어요." else "시추 한도 도달 · 도구 상점에서 강화하세요."
 end
end
local function open(p)
 if not shown[p] or current then return end
 local rig=p.Name=="RigSwitch"
 local plot=if rig then p:FindFirstAncestor("VerticalExcavator1").Parent else p.Parent.Parent
 local unit=if rig then plot.VerticalExcavator1 else plot
 local control=p:FindFirstChild("Control")
 if not control then return end
 current=p
 for _,b in shown do b.Enabled=false end
 local accent=if rig then rgb(255,147,29) else rgb(28,213,254)
 local panel=box(screen,"Frame",0,0,360,500,dark)
 panel.Name=if rig then "RigPanel" else "CoolerPanel"
 panel.AnchorPoint=Vector2.new(.5,.5)
 panel.Position=UDim2.fromScale(.5,.5)
 panel.Active=true
 outline(panel,accent)
 local scale=make(panel,"UIScale",{})
 local title=box(panel,"TextLabel",16,10,276,42,dark,"")
 title.TextColor3=accent
 title.TextSize=24
 box(panel,"TextButton",304,12,40,38,paper,"×").Activated:Connect(close)
 local view=box(panel,"ViewportFrame",16,60,328,165,rgb(38,45,66))
 view.Ambient=rgb(195,195,205)
 local rows={}
 for i=1,3 do rows[i]=box(panel,"TextLabel",16,192+i*39,328,35,rgb(35,40,60),"") end
 local extra=box(panel,"TextButton",16,353,328,52,dark,"")
 extra.TextSize=15
 extra.TextWrapped=true
 extra.TextColor3=accent
 local status=box(panel,"TextLabel",16,423,192,54,dark,"")
 local switch=box(panel,"TextButton",220,423,120,54,dark,"")
 switch.Name="Power"
 local knob=box(switch,"Frame",0,5,44,44,paper)
 knob.UICorner.CornerRadius=UDim.new(1,0)
 switch.UICorner.CornerRadius=UDim.new(1,0)
 local running,tier,lastModel,confirm,pending
 if not rig then
  local notice=box(panel,"TextLabel",20,166,320,55,dark,"")
  notice.Visible=false
  notice.TextWrapped=true
  notice.TextSize=15
  notice.ZIndex=5
  local receipt=0
  local reply=control.OnClientEvent:Connect(function(message)
   if current~=p or not panel.Parent then return end
   pending=nil
   notice.Text=message
   notice.Visible=true
   receipt+=1
   local id=receipt
   task.delay(3,function()
    if notice.Parent and receipt==id then notice.Visible=false end
   end)
  end)
  panel.Destroying:Once(function() reply:Disconnect() end)
 end
 switch.Activated:Connect(function()
  if plot:GetAttribute("Occupant")==player.Name and not (rig and rigLimit(unit)) then control:FireServer(not running) end
 end)
 extra.Activated:Connect(function()
  if rig or pending or not p:GetAttribute("CanUpgrade") or plot:GetAttribute("Occupant")~=player.Name then return end
  if confirm and confirm.tier==tier and confirm.untilTime>os.clock() then
   pending=os.clock()
   control:FireServer("upgrade",tier)
   confirm=nil
  else confirm={tier=tier,untilTime=os.clock()+4} end
 end)
 while current==p and panel.Parent do
  if not p:IsDescendantOf(workspace) or not p.Enabled then close() break end
  local size=screen.AbsoluteSize
  scale.Scale=math.min(1.15,size.X/390,size.Y/535)
  local function attr(name) return unit:GetAttribute(name) end
  tier=attr(if rig then "RigLevel" else "CoolerTier") or 1
  running=attr(if rig then "Drilling" else "CoolingOn")==true
  local owner=plot:GetAttribute("Occupant")==player.Name
  title.Text=(if rig then "시추기" else "냉각기").."  ·  "..tier.."단계"
  local model=unit:FindFirstChild(if rig then "Assembly" else "PlotCooler")
  if model and lastModel~=model and model:FindFirstChildWhichIsA("BasePart",true) then
   preview(view,model,rig)
   lastModel=model
  end
  local reason=rig and rigLimit(unit)
  if rig then
   rows[1].Text=string.format("시추 속도    4 스터드 / %.2f초",attr("StepTime") or 0)
   rows[2].Text="시추 너비    "..tostring(attr("BoreWidth")).." 스터드"
   rows[3].Text=string.format("깊이    %s / %s 스터드",tostring(attr("RigDepth")),tostring(attr("MaxRigDepth")))
   extra.Text=reason or "총 수익    "..tostring(attr("CoinsPerSecond") or 0).." 코인/초"
  else
   rows[1].Text="정격 냉각 효과    "..(p:GetAttribute("Rated") or 0).."%"
   rows[2].Text="열기 증가 감소    "..(attr("CoolingPercent") or 0).."%"
   rows[3].Text="용암 피해 감소    "..(attr("CoolingPercent") or 0).."%"
   local price=p:GetAttribute("UpgradeCost")
   extra.TextColor3=if owner and price and balance and cash.less(balance,price) then rgb(255,94,110) else accent
   if pending and os.clock()-pending>4 then pending=nil end
   extra.Text=if pending then "강화 확인 중…" elseif confirm and confirm.tier==tier and confirm.untilTime>os.clock() then "다시 눌러 구매 확정 • "..p.ActionText else p.ActionText
  end
  extra.AutoButtonColor=not rig and owner and p:GetAttribute("CanUpgrade")==true
  switch.Visible=owner and not reason
  status.Size=UDim2.fromOffset(if switch.Visible then 192 else 328,54)
  status.Text=(if running then "작동 중" else "정지됨")..(if owner then "" else " · 보기 전용")
  switch.BackgroundColor3=if running then rgb(51,191,58) else rgb(87,92,109)
  knob.Position=UDim2.fromOffset(if running then 71 else 5,5)
  task.wait(.15)
 end
end
service.PromptShown:Connect(function(p,input)
 if shown[p] or (p.Name~="RigSwitch" and p.Name~="CoolerUpgrade") or p.Style~=Enum.ProximityPromptStyle.Custom then return end
 local rig=p.Name=="RigSwitch"
 local b=make(gui,"BillboardGui",{Adornee=p.Parent,Size=UDim2.fromOffset(218,62),AlwaysOnTop=true,Active=true,Enabled=current==nil})
 shown[p]=b
 b.Name=if rig then "RigPrompt" else "CoolerPrompt"
 local btn=box(b,"TextButton",4,4,210,54,dark,if rig then "          시추기 관리" else "          냉각기 관리")
 outline(btn,if rig then rgb(255,147,29) else rgb(28,213,254))
 box(btn,"TextLabel",7,6,46,42,paper,if input==Enum.ProximityPromptInputType.Touch then "탭" elseif input==Enum.ProximityPromptInputType.Gamepad then "X" else "E")
 btn.Activated:Connect(function() open(p) end)
 local cleanup=p.Destroying:Once(function()
  if shown[p]==b then shown[p]=nil b:Destroy() if current==p then close() end end
 end)
 b.Destroying:Once(function() cleanup:Disconnect() end)
end)
service.PromptHidden:Connect(function(p)
 if shown[p] then shown[p]:Destroy() shown[p]=nil end
 if current==p then close() end
end)
service.PromptTriggered:Connect(function(p) if shown[p] then open(p) end end)
