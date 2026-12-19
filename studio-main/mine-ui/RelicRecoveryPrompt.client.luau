-- Recovery plate for excavation prompts only. Native ProximityPrompt owns the action.
local players = game:GetService("Players")
local inputService = game:GetService("UserInputService")
local prompts = game:GetService("ProximityPromptService")
local tweens = game:GetService("TweenService")
local player = players.LocalPlayer
local gui = player:WaitForChild("PlayerGui")
local off = UDim2.fromOffset
local rgb = Color3.fromHex
local vec = Vector3.new
local function animate(obj, duration, properties, style)
 local anim = tweens:Create(obj, TweenInfo.new(duration, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), properties)
 anim:Play()
 return anim
end
local function block(parent, name, x, y, w, h, fill, radius, class)
 local o = Instance.new(class or "Frame")
 o.Name = name
 o.BorderSizePixel = 0
 o.Position = off(x,y)
 o.Size = off(w,h)
 if fill then o.BackgroundColor3 = rgb(fill) else o.BackgroundTransparency = 1 end
 if radius then
  local corner = Instance.new("UICorner")
  corner.CornerRadius = UDim.new(0,radius)
  corner.Parent = o
 end
 o.Parent = parent
 return o
end
local function colorize(o, a, b, c, angle)
 local g = Instance.new("UIGradient")
 g.Rotation = angle or 90
 g.Color = ColorSequence.new({
  ColorSequenceKeypoint.new(0,rgb(a)),
  ColorSequenceKeypoint.new(.48,rgb(b)),
  ColorSequenceKeypoint.new(1,rgb(c))
 })
 g.Parent = o
 return g
end
local function outline(o, color, width, transparency)
 local s = Instance.new("UIStroke")
 s.Color = rgb(color)
 s.Thickness = width
 s.Transparency = transparency or 0
 s.Parent = o
 return s
end
local function text(o, name, x,y,w,h, str, size, color, center)
 local t = block(o,name,x,y,w,h,nil,nil,"TextLabel")
 t.Text = str
 t.Font = Enum.Font.BuilderSansBold
 t.TextSize = size
 t.TextColor3 = rgb(color)
 t.TextXAlignment = center and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
 t.TextStrokeColor3 = rgb("06101F")
 t.TextStrokeTransparency = .8
 return t
end
local function gem(parent,x,y,n,fill)
 local d = block(parent,"Facet",x,y,n,n,fill,1)
 d.AnchorPoint = Vector2.new(.5,.5)
 d.Rotation = 45
 return d
end
local function drawModel(host, source)
 if not source then return false end
 local viewport = block(host,"RelicPreview",0,0,92,92,nil,nil,"ViewportFrame")
 viewport.Ambient = rgb("FFF7E0")
 viewport.LightColor = rgb("FFF6D2")
 viewport.LightDirection = vec(-.46,-.62,-1)
 local m = Instance.new("Model")
 m.Name = "Display"
 local first
 -- Only render geometry and its surface. No prompts, scripts or effects in the preview.
 for _,o in source:GetChildren() do
  if o:IsA("MeshPart") and o.Archivable then
   local v = o:Clone()
   for _,a in v:GetChildren() do
    if not a:IsA("SurfaceAppearance") then a:Destroy() end
   end
   v.Anchored = true
   v.CanCollide = false
   v.CanTouch = false
   v.CanQuery = false
   v.LocalTransparencyModifier = 0
   v.Parent = m
   first = first or v
  end
 end
 if not first then m:Destroy() viewport:Destroy() return false end
 m.WorldPivot = first.CFrame
 local center, size = m:GetBoundingBox()
 m.WorldPivot = center
 m:PivotTo(CFrame.identity)
 m.Parent = viewport
 local flat = size.Z < size.X*.36
 local side = size.Z > size.X*1.6
 local direction = flat and vec(.09,.055,1) or (side and vec(1,.39,.48) or vec(.46,.37,1))
 local camera = Instance.new("Camera")
 camera.FieldOfView = 28
 local dist = math.max(size.X,size.Y,size.Z)*(flat and 2.93 or 3.12)
 camera.CFrame = CFrame.lookAt(direction.Unit*dist,Vector3.zero)
 camera.Parent = viewport
 viewport.CurrentCamera = camera
 return true
end
local function seal(parent,model)
 local coin = block(parent,"Medallion",0,1,92,92,"0B1221",46)
 outline(coin,"080F1E",2)
 local metal = block(coin,"Gilt",2,2,88,88,"FFFFFF",44)
 colorize(metal,"FFFFBE","CE7C2C","FFE990",60)
 block(coin,"Rim",5,5,82,82,"151B30",41)
 local face = block(coin,"Enamel",10,10,72,72,"FFFFFF",36)
 colorize(face,"593523","293048","0E192D",62)
 outline(face,"CD9043",1,.25)
 for i=0,23 do
  local a = i*math.pi/12
  local x,y = 46+38.5*math.sin(a),46-38.5*math.cos(a)
  if i%6==0 then
   gem(coin,x,y,6,"FFE899")
   gem(coin,x,y,3,"AB5B24")
  else
   local mark = block(coin,"Engraving",x,y,1.45,i%3==0 and 4 or 2,"E8B868",1)
   mark.AnchorPoint = Vector2.new(.5,.5)
   mark.Rotation = i*15
  end
 end
 local rendered,hasIcon = pcall(drawModel,coin,model)
 if not (rendered and hasIcon) then
  gem(coin,46,46,34,"9A5E32")
  gem(coin,46,46,29,"FFDF83")
  gem(coin,46,46,21,"1B3144")
  gem(coin,46,46,13,"66F6DF")
 end
 return coin
end
local function prettyNumber(n)
 local s = tostring(math.floor(n+.5))
 return (s:reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,",""))
end
local function makeView(p,input,model)
 local screen = Instance.new("ScreenGui")
 screen.Name = "RelicRecovery"
 screen.ResetOnSpawn = false
 screen.DisplayOrder = 10
 screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
 local button = block(screen,"Recover",0,0,382,94,nil,nil,"TextButton")
 button.Text = ""
 button.AutoButtonColor = false
 button.Selectable = false
 button.AnchorPoint = Vector2.new(.5,1)
 local scale = Instance.new("UIScale")
 scale.Parent = button
 local plate = block(button,"Plate",31,7,350,80,"FFFFFF",17)
 colorize(plate,"FFF4AB","CF8531","FFE598",74)
 outline(plate,"060D1B",2)
 local field = block(plate,"Field",2,2,346,76,"FFFFFF",15)
 colorize(field,"2B3952","14233B","0A1629",78)
 local top = block(field,"EdgeLight",57,1,239,1,"FFFFFF",1)
 colorize(top,"805437","FFF2C1","8D623D",0)
 top.BackgroundTransparency = .38
 local line = block(button,"Divider",295,20,1,54,"FFF0BE")
 line.BackgroundTransparency = .7
 seal(button,model)
 local action = text(button,"Action",105,16,93,20,p.ActionText,15,"FFD77C")
 local depth = model and model:GetAttribute("Depth")
 if type(depth)=="number" then
  gem(button,190,26,4,"B48C55")
  text(button,"Depth",201,17,87,18,prettyNumber(depth).." 스터드",12,"B8CBDF")
 end
 local title = text(button,"Title",104,33,183,31,p.ObjectText~="" and p.ObjectText or "유물",24,"FFF9E9")
 title.TextScaled = true
 title.Font = Enum.Font.BuilderSansExtraBold
 local limit = Instance.new("UITextSizeConstraint")
 limit.MaxTextSize = 24
 limit.MinTextSize = 12
 limit.Parent = title
 local track = block(button,"HoldTrack",106,67,174,5,"060D1C",3)
 outline(track,"51627B",1,.32)
 local fill = block(track,"Progress",0,0,0,5,"FFFFFF",3)
 colorize(fill,"F59022","FFD25A","FFFCB0",0)
 local spark = gem(track,0,2.5,7,"FFF2AE")
 spark.Visible = false
 local socket = block(button,"KeySocket",310,17,54,43,"07121F",11)
 block(socket,"KeyBase",2,1,50,40,"A75E23",9)
 local key = block(socket,"Keycap",2,1,50,35,"FFFFFF",9)
 local tint = colorize(key,"FFFAD1","FFDC81","F8B347",87)
 outline(key,"FFF0AE",1,.2)
 local isTouch = input==Enum.ProximityPromptInputType.Touch
 local pad = input==Enum.ProximityPromptInputType.Gamepad
 local glyph = isTouch and "터치" or (pad and p.GamepadKeyCode.Name:gsub("^Button","") or p.KeyboardKeyCode.Name)
 local name = text(key,"Glyph",0,-1,50,36,glyph,#glyph==1 and 26 or 16,"37210F",true)
 name.Font = Enum.Font.BuilderSansExtraBold
 name.TextStrokeTransparency = 1
 local hint = text(button,"Hint",298,60,78,17,p.HoldDuration>0 and "길게 누르기" or "누르기",13,"F8E4B5",true)
 local function layout()
  local s = screen.AbsoluteSize
  if s.Y<1 or s.X<1 then return end
  local k = math.min((s.X-22)/382, math.clamp(s.Y/605,.78,1.08))
  scale.Scale = k
  local lower = math.clamp(s.Y*.145,68,115)
  local hud = gui:FindFirstChild("FirstPlay16")
  local main = hud and hud:FindFirstChild("FirstPlay")
  local slots = main and main:FindFirstChild("ToolSlots")
  if slots and slots.Visible and slots.AbsolutePosition.Y>s.Y*.5 then
   lower=math.clamp(s.Y-slots.AbsolutePosition.Y+16,58,math.max(58,s.Y*.32))
  end
  button.Position = UDim2.new(.5,0,1,-math.round(lower))
 end
 screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
 screen.Parent = gui
 layout()
 local resting = scale.Scale
 scale.Scale = resting*.92
 animate(scale,.19,{Scale=resting},Enum.EasingStyle.Back)
 local tweenA,tweenB
 local function progress(held)
  if tweenA then tweenA:Cancel() tweenB:Cancel() end
  local goal = held and 1 or 0
  local duration = held and math.max(.01,p.HoldDuration) or .105
  if held then
   fill.Size=UDim2.fromScale(0,1)
   spark.Position=UDim2.fromScale(0,.5)
  end
  spark.Visible = held
  tweenA=animate(fill,duration,{Size=UDim2.fromScale(goal,1)},Enum.EasingStyle.Linear)
  tweenB=animate(spark,duration,{Position=UDim2.fromScale(goal,.5)},Enum.EasingStyle.Linear)
  animate(key,.07,{Position=off(2,held and 5 or 1)})
  animate(action,.08,{TextColor3=rgb(held and "FFF3BE" or "FFD77C")})
  hint.Text=held and "회수 중" or (p.HoldDuration>0 and "길게 누르기" or "누르기")
 end
 button.MouseEnter:Connect(function() animate(tint,.14,{Rotation=55}) end)
 button.MouseLeave:Connect(function() animate(tint,.14,{Rotation=87}) end)
 return screen,button,progress
end

local core = workspace:WaitForChild("Core52")
local current
local function isRecovery(p)
 return p.Name=="RecoverRelic" and p:IsA("ProximityPrompt")
  and p.Parent and p.Parent.Name=="RecoveryPoint"
  and p:IsDescendantOf(core) and p:FindFirstAncestor("Deposits")~=nil
end
local function prepare(p)
 if isRecovery(p) then
  p.Style=Enum.ProximityPromptStyle.Custom
 end
end
local function hide(p)
 local old=current
 if not old or old.prompt~=p then return end
 current=nil
 for _,c in old.signals do c:Disconnect() end
 old.release()
 old.screen:Destroy()
end
local function show(p,input)
 if not isRecovery(p) or not p.Enabled then return end
 if current then hide(current.prompt) end
 local model=p:FindFirstAncestorOfClass("Model")
 local screen,b,progress=makeView(p,input,model)
 local pointer
 local signals={}
 local function bind(signal,callback)
  table.insert(signals,signal:Connect(callback))
 end
 local function release()
  if not pointer then return end
  pointer=nil
  if p.Parent then p:InputHoldEnd() end
 end
 local record={prompt=p,screen=screen,signals=signals,release=release}
 current=record
 local function down(key)
  if pointer or current~=record or not p.Parent or not p.Enabled then return end
  local kind=key.UserInputType
  if kind==Enum.UserInputType.Touch or (kind==Enum.UserInputType.MouseButton1 and p.ClickablePrompt) then
   pointer=key
   p:InputHoldBegin()
  end
 end
 local function up(key)
  if pointer and (key==pointer or (key.UserInputType==Enum.UserInputType.MouseButton1 and pointer.UserInputType==key.UserInputType)) then release() end
 end
 -- Keyboard and gamepad holds remain native. Only pointer presses need forwarding.
 bind(b.InputBegan,down)
 bind(b.InputEnded,up)
 bind(inputService.InputEnded,up)
 bind(inputService.WindowFocusReleased,release)
 bind(b.MouseLeave,function()
  if pointer and pointer.UserInputType==Enum.UserInputType.MouseButton1 then release() end
 end)
 bind(p.PromptButtonHoldBegan,function(who)
  if current==record and (not who or who==player) then progress(true) end
 end)
 bind(p.PromptButtonHoldEnded,function(who)
  if current==record and (not who or who==player) then progress(false) end
 end)
 bind(p:GetPropertyChangedSignal("Enabled"),function() if not p.Enabled then hide(p) end end)
 bind(p.AncestryChanged,function() if not p:IsDescendantOf(core) then hide(p) end end)
 bind(p.Destroying,function() hide(p) end)
end
local shown=prompts.PromptShown:Connect(show)
local hidden=prompts.PromptHidden:Connect(hide)
local added=core.DescendantAdded:Connect(prepare)
for _,plot in core:GetChildren() do
 local folder=plot:FindFirstChild("Deposits")
 if folder then
  for _,o in folder:GetDescendants() do prepare(o) end
 end
end
if script then
 script.Destroying:Once(function()
  shown:Disconnect()
  hidden:Disconnect()
  added:Disconnect()
  if current then hide(current.prompt) end
 end)
end
