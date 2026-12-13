local player = game:GetService("Players").LocalPlayer
local run = game:GetService("RunService")
local gui = script.Parent
local site = workspace:WaitForChild("Core52")
local event = game.ReplicatedStorage:WaitForChild("SelectPlot")
local function text(class,s,x,y,w,h)
 local a = Instance.new(class)
 a.AnchorPoint = Vector2.new(.5,.5)
 a.Position = UDim2.fromScale(x,y)
 a.Size = UDim2.fromOffset(w,h)
 a.BackgroundColor3 = Color3.fromRGB(15,38,48)
 a.TextColor3 = Color3.fromRGB(255,230,159)
 a.Font = Enum.Font.GothamBold
 a.TextSize = 18
 a.Text = s
 a.Parent = gui
 Instance.new("UICorner",a)
 return a
end
local initialFov = workspace.CurrentCamera.FieldOfView
local buttons = {}
if not player:GetAttribute("Site") then
 text("TextLabel","DIG TO THE CORE   /   부지 선택",.5,.08,305,44)
 for _,id in ipairs({"PlotA","PlotB","PlotC","PlotD"}) do
  local p = site:WaitForChild(id)
  local b = text("TextButton","",.5,.5,140,42)
  buttons[p] = b
  b.Activated:Connect(function()
   if (p:GetAttribute("Occupant") or "") == "" and not player:GetAttribute("Site") then
    event:FireServer(id)
   end
  end)
 end
end
while not player:GetAttribute("Site") do
 local cam = workspace.CurrentCamera
 if cam and cam.ViewportSize.X > 1 then
  local height = 325
  cam.FieldOfView = math.min(115, math.deg(2*math.atan(425*math.max(1,cam.ViewportSize.Y/cam.ViewportSize.X)/height)))
  cam.CameraType = Enum.CameraType.Scriptable
  cam.CFrame = CFrame.fromMatrix(Vector3.new(0,height,0),Vector3.xAxis,-Vector3.zAxis,Vector3.yAxis)
  cam.Focus = CFrame.new()
  for p,b in pairs(buttons) do
   local pad = p:FindFirstChild("DigSite")
   if pad then
    local v = cam:WorldToScreenPoint(pad.Position)
    local name = p:GetAttribute("Occupant") or ""
    b.Position = UDim2.fromOffset(v.X,v.Y)
    b.Text = p.Name:sub(-1).."  |  "..(name=="" and "빈 부지" or name)
    b.TextColor3 = name=="" and Color3.fromRGB(102,250,218) or Color3.fromRGB(160,166,172)
   end
  end
 end
 run.RenderStepped:Wait()
end
gui.Enabled = false
workspace.CurrentCamera.FieldOfView = initialFov
local function follow(ch)
 local hum = ch:WaitForChild("Humanoid",8)
 local root = ch:WaitForChild("HumanoidRootPart",8)
 local cam = workspace.CurrentCamera
 if not cam or ch~=player.Character then return end
 if hum then cam.CameraSubject = hum end
 if root then
  local plot = site:FindFirstChild(player:GetAttribute("Site"))
  local facing = plot and plot:FindFirstChild("Owner") and -plot.Owner.CFrame.LookVector or root.CFrame.LookVector
  local focus = root.Position + Vector3.new(0,1.5,0)
  cam.CFrame = CFrame.lookAt(focus - facing*11 + Vector3.new(0,4.8,0),focus)
  cam.Focus = CFrame.new(focus)
 end
 cam.CameraType = Enum.CameraType.Custom
end
player.CharacterAdded:Connect(follow)
if player.Character then follow(player.Character) else workspace.CurrentCamera.CameraType=Enum.CameraType.Custom end

-- Local transit lights. No camera overrides during normal gameplay.
local flash = Instance.new("ColorCorrectionEffect")
flash.Name = "TunnelGlow"
flash.Parent = game:GetService("Lighting")
local pulses = {}
local transit = site:WaitForChild("Oasis Transit")
for _,item in transit:GetDescendants() do
 if item.Name=="Pulse" then
  local v = item.Position
  local depth = math.max(math.abs(v.X),math.abs(v.Z))
  table.insert(pulses,{item, (depth-326)/22, item.Parent.Name=="Entry" and 1 or -1})
 end
end
local elapsed = 0
local glow = 0
run.Heartbeat:Connect(function(dt)
 elapsed += dt
 if elapsed < .04 then return end
 local ch = player.Character
 local root = ch and ch:FindFirstChild("HumanoidRootPart")
 local intensity = 0
 if root then
  local v = root.Position
  local x,z = math.abs(v.X),math.abs(v.Z)
  local dist,side = math.max(x,z),math.min(x,z)
  if dist>300 and side>11.5 and side<22.5 and v.Y<13 and v.Y>0 then
   intensity = math.clamp((dist-335)/7,0,1)
   for _,p in pulses do
    if (p[1].Position-v).Magnitude<70 then
     p[1].LocalTransparencyModifier=.28+.28*math.cos(os.clock()*8-p[3]*p[2]*7)
    end
   end
  end
 end
 glow = math.max(intensity,glow-elapsed*2.8)
 flash.Brightness=glow*.54
 flash.TintColor=Color3.new(1,1-.055*glow,1-.18*glow)
 elapsed=0
end)

