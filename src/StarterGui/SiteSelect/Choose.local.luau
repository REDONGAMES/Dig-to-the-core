
local player=game.Players.LocalPlayer
local gui=script.Parent
local cam=workspace.CurrentCamera
local site=workspace:WaitForChild("Core52")
local event=game.ReplicatedStorage:WaitForChild("SelectPlot")
local function text(class,s,x,y,w,h)
 local a=Instance.new(class)
 a.AnchorPoint=Vector2.new(.5,.5)
 a.Position=UDim2.fromScale(x,y)
 a.Size=UDim2.fromOffset(w,h)
 a.BackgroundColor3=Color3.fromRGB(15,38,48)
 a.TextColor3=Color3.fromRGB(255,230,159)
 a.Font=Enum.Font.GothamBold a.TextSize=18 a.Text=s
 a.Parent=gui Instance.new("UICorner",a)
 return a
end
text("TextLabel","DIG TO THE CORE   /   부지 선택",.5,.08,305,44)
local buttons={}
for _,id in ipairs({"PlotA","PlotB","PlotC","PlotD"}) do
 local p=site:WaitForChild(id)
 local b=text("TextButton","",.5,.5,140,42)
 buttons[p]=b
 b.Activated:Connect(function() event:FireServer(id) end)
end
while not player:GetAttribute("Site") do
 cam.CameraType=Enum.CameraType.Scriptable
 cam.CFrame=CFrame.lookAt(Vector3.new(0,math.max(620,620*cam.ViewportSize.Y/cam.ViewportSize.X),0),Vector3.zero,Vector3.new(0,0,-1))
 for p,b in pairs(buttons) do
  local v=cam:WorldToScreenPoint(p.DigSite.Position)
  b.Position=UDim2.fromOffset(v.X,v.Y)
  local name=p:GetAttribute("Occupant") or ""
  b.Text=p.Name:sub(-1).."  |  "..(name=="" and "빈 부지" or name)
  b.TextColor3=name=="" and Color3.fromRGB(102,250,218) or Color3.fromRGB(160,166,172)
 end
 task.wait(.05)
end
gui.Enabled=false
local ch=player.Character or player.CharacterAdded:Wait()
cam.CameraSubject=ch:WaitForChild("Humanoid")
cam.CameraType=Enum.CameraType.Custom
