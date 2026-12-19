local player=game.Players.LocalPlayer
local ui=player:WaitForChild("PlayerGui")
local input=game:GetService("UserInputService")
local run=game:GetService("RunService")
local gs=game:GetService("GuiService")
local screen=Instance.new("ScreenGui")
screen.Name="DigCursorHint"
screen.ResetOnSpawn=false
screen.DisplayOrder=8
screen.Enabled=false
local function box(parent,class,x,y,w,h,color,r)
 local b=Instance.new(class)
 b.BorderSizePixel=0
 b.Position=UDim2.fromOffset(x,y)
 b.Size=UDim2.fromOffset(w,h)
 b.BackgroundColor3=Color3.fromHex(color)
 local corner=Instance.new("UICorner")
 corner.CornerRadius=UDim.new(0,r)
 corner.Parent=b
 b.Parent=parent
 return b
end
local card=box(screen,"TextButton",0,0,192,40,"102239",12)
card.Name="AltToggle"
card.Text=""
card.AutoButtonColor=false
card.Selectable=false
card.AnchorPoint=Vector2.new(1,1)
card.BackgroundTransparency=.06
local edge=Instance.new("UIStroke",card)
edge.Thickness=1.4
local scale=Instance.new("UIScale",card)
local function layout()
 local v=screen.AbsoluteSize
 local k=math.clamp(math.min(v.X/1150,v.Y/660),.7,1)
 scale.Scale=k
 card.Position=UDim2.new(1,-math.round(105*k),1,-math.round(17*k))
end
local key=box(card,"TextLabel",7,6,47,28,"75ECDA",7)
key.Text="ALT"
key.TextColor3=Color3.fromHex("102139")
key.TextSize=16 key.Font=Enum.Font.BuilderSansExtraBold
local label=box(card,"TextLabel",58,0,128,40,"FFFFFF",0)
label.BackgroundTransparency=1
label.TextColor3=Color3.fromHex("F2FAFF")
label.Font=Enum.Font.BuilderSansBold label.TextSize=15
local manual=false
local free,shopping
local function shopOpen()
 local hud=ui:FindFirstChild("FirstPlay16")
 local mode=hud and hud.Enabled and hud:GetAttribute("Modal")
 return mode=="상점" or mode=="도구 상점"
end
local function set(value,shop)
 if free==value and shopping==shop then return end
 free,shopping=value,shop
 key.Text=shop and "자동" or "ALT"
 card.Modal=value
 player:SetAttribute("DigCursorFree",value)
 key.BackgroundColor3=Color3.fromHex(value and "FFCF72" or "73EDDC")
 edge.Color=key.BackgroundColor3
 label.Text=shop and "상점 이용 중" or value and "마우스 다시 잠금" or "마우스 잠금 해제"
 if value then input.MouseBehavior=Enum.MouseBehavior.Default end
end
local function available()
 return input.MouseEnabled and input.KeyboardEnabled and player.CameraMode==Enum.CameraMode.LockFirstPerson
  and player:GetAttribute("MineReady")==true and not ui:FindFirstChild("DTCStartup")
  and not (ui:FindFirstChild("SiteSelect") and ui.SiteSelect.Enabled) and not ui:FindFirstChild("CoreArrival")
  and not ui:FindFirstChild("TrueEnding30") and not ui:FindFirstChild("RebirthCinema")
end
local function toggle()
 if shopOpen() or not available() or input:GetFocusedTextBox() or gs.MenuIsOpen then return end
 manual=not manual
 set(manual,false)
end
screen.Parent=ui
screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
layout()
set(false)
card.Activated:Connect(toggle)
input.InputBegan:Connect(function(i,used)
 if not used and (i.KeyCode==Enum.KeyCode.LeftAlt or i.KeyCode==Enum.KeyCode.RightAlt) then toggle() end
end)
player.CharacterRemoving:Connect(function() manual=false set(false,false) end)
run:BindToRenderStep("DTCAltCursor",Enum.RenderPriority.Camera.Value+2,function()
 local firstPerson=available()
 local shop=input.MouseEnabled and shopOpen()
 local on=firstPerson or shop
 if not on then manual=false end
 if screen.Enabled~=on then screen.Enabled=on end
 -- The shop borrows the cursor without changing the player's Alt preference.
 set(shop or (firstPerson and manual),shop)
 if free and not gs.MenuIsOpen and input.MouseBehavior~=Enum.MouseBehavior.Default then
  input.MouseBehavior=Enum.MouseBehavior.Default
 end
end)
script.Destroying:Connect(function()
 run:UnbindFromRenderStep("DTCAltCursor")
 set(false)
 screen:Destroy()
end)
