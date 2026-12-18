-- Counter prompts share the server's native keyboard, gamepad and range checks.
local service=game:GetService("ProximityPromptService")
local player=game.Players.LocalPlayer
local gui=player:WaitForChild("PlayerGui")
local tween=game:GetService("TweenService")
local themes={
 ToolWorkshop={"도구 상점","구매 · 강화","58F0D0","139F9F"},
 UpgradeTree={"업그레이드","능력 강화","C8A2FF","8054DE"},
 AppraiseResources={"자원 판매","광물 감정사","FFDA65","DF8B25"}
}
local active={}
local rgb=Color3.fromHex
local off=UDim2.fromOffset
local function box(parent,x,y,w,h,color,r,angle,kind)
 local a=Instance.new(kind or "Frame")
 a.Size=off(w,h)
 a.Position=off(x,y)
 a.BackgroundColor3=rgb(color)
 a.BorderSizePixel=0
 a.Rotation=angle or 0
 if r then
  local c=Instance.new("UICorner")
  c.CornerRadius=UDim.new(0,r)
  c.Parent=a
 end
 a.Parent=parent
 return a
end
local function label(p,x,y,w,h,str,size,color,left)
 local a=box(p,x,y,w,h,color,nil,nil,"TextLabel")
 a.BackgroundTransparency=1
 a.Text=str
 a.TextSize=size
 a.TextColor3=rgb(color)
 a.Font=Enum.Font.GothamBold
 if left then a.TextXAlignment=Enum.TextXAlignment.Left end
 return a
end
local navy="10243B"
local function icon(tile,id,c)
 if id=="ToolWorkshop" then
  box(tile,16,9,16,20,navy,8)
  box(tile,19,12,10,15,c,5)
  box(tile,10,18,28,21,navy,5)
  box(tile,21,22,5,13,c,2)
  box(tile,17,26,13,5,c,2)
 elseif id=="UpgradeTree" then
  for _,y in {14,25} do
   box(tile,10,y,18,6,navy,3,-36)
   box(tile,20,y,18,6,navy,3,36)
  end
 else
  box(tile,8,9,32,32,navy,16)
  box(tile,11,12,26,26,c,13)
  box(tile,16,17,16,16,navy,3,45)
  box(tile,21,22,6,6,c,1,45)
 end
end
local function hide(p)
 local b=active[p]
 if b then active[p]=nil;b:Destroy() end
end
local function show(p,input)
 local t=themes[p.Name]
 if not t or not p.Parent or p.Style~=Enum.ProximityPromptStyle.Custom then return end
 hide(p)
 local screen=Instance.new("ScreenGui")
 screen.Name="Counter_"..p.Name
 screen.ResetOnSpawn=false
 screen.DisplayOrder=9
 local b=box(screen,0,0,262,94,navy)
 b.Name="Prompt"
 b.BackgroundTransparency=1
 b.AnchorPoint=Vector2.new(.5,.5)
 b.Position=UDim2.fromScale(.5,.67)
 local btn=box(b,8,6,246,70,"091828",18,nil,"TextButton")
 btn.Name="Interact";btn.Text="";btn.AutoButtonColor=false
 box(btn,116,59,14,14,t[3],3,45)
 box(btn,1,1,244,65,t[3],17)
 local body=box(btn,3,3,240,61,navy,15)
 local gradient=Instance.new("UIGradient")
 gradient.Color=ColorSequence.new(rgb("FFFFFF"),rgb("92B1D1"))
 gradient.Rotation=65;gradient.Parent=body
 local tile=box(btn,10,9,48,48,t[3],13)
 icon(tile,p.Name,t[3])
 label(btn,69,9,117,20,t[2],13,t[3],true)
 label(btn,68,26,119,32,t[1],20,"FFFFFF",true)
 local base=box(btn,190,11,45,46,t[4],11)
 local key=box(base,0,0,45,42,"F6FBFF",11)
 local touch=input==Enum.ProximityPromptInputType.Touch
 local gamepad=input==Enum.ProximityPromptInputType.Gamepad
 label(key,0,0,45,42,touch and "탭" or gamepad and "X" or p.KeyboardKeyCode.Name,touch and 17 or 23,navy)
 btn.MouseEnter:Connect(function() key.BackgroundColor3=rgb(t[3]) end)
 btn.MouseLeave:Connect(function() key.BackgroundColor3=rgb("F6FBFF");key.Position=off(0,0) end)
 btn.MouseButton1Down:Connect(function() key.Position=off(0,4) end)
 btn.Activated:Connect(function()
  key.Position=off(0,0)
  if active[p]==screen and p.Enabled then p:InputHoldBegin();p:InputHoldEnd() end
 end)
 local cleanup=p.Destroying:Once(function() hide(p) end)
 screen.Destroying:Once(function() cleanup:Disconnect() end)
 active[p]=screen
 btn.Position=off(8,13)
 screen.Parent=gui
 tween:Create(btn,TweenInfo.new(.16,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=off(8,6)}):Play()
end
service.PromptShown:Connect(show)
service.PromptHidden:Connect(hide)
