local player=game.Players.LocalPlayer
local gui=player:WaitForChild("PlayerGui")
local input=game:GetService("UserInputService")
local run=game:GetService("RunService")
local system=game:GetService("GuiService")
local layer=Instance.new("ScreenGui")
layer.Name="DigAimDot"
layer.ResetOnSpawn=false
layer.ScreenInsets=Enum.ScreenInsets.None
layer.DisplayOrder=5
layer.Enabled=false
local dot=Instance.new("Frame")
dot.Name="Dot"
dot.Size=UDim2.fromOffset(6,6)
dot.AnchorPoint=Vector2.new(.5,.5)
dot.Position=UDim2.fromScale(.5,.5)
dot.BorderSizePixel=0
dot.BackgroundColor3=Color3.new(1,1,1)
dot.Active=false
dot.Interactable=false
Instance.new("UICorner",dot).CornerRadius=UDim.new(1,0)
local border=Instance.new("UIStroke",dot)
border.Color=Color3.fromRGB(12,17,24)
border.Thickness=1.4
border.Transparency=.12
dot.Parent=layer
layer.Parent=gui
local prior
local function show(on)
 if on then
  if prior==nil then prior=input.MouseIconEnabled end
  if input.MouseIconEnabled then input.MouseIconEnabled=false end
 elseif prior~=nil then
  input.MouseIconEnabled=prior
  prior=nil
 end
 if layer.Enabled~=on then layer.Enabled=on end
end
run:BindToRenderStep("DTCMineAimDot",Enum.RenderPriority.Camera.Value+4,function()
 local cam=workspace.CurrentCamera
 local hint=gui:FindFirstChild("DigCursorHint")
 local first=player.CameraMode==Enum.CameraMode.LockFirstPerson and hint and hint.Enabled
 if player.CameraMode==Enum.CameraMode.Classic and cam then
  first=(cam.Focus.Position-cam.CFrame.Position).Magnitude<1
 end
 show(first==true and player:GetAttribute("MineReady")==true and input.MouseEnabled
  and not player:GetAttribute("DigCursorFree") and input.MouseBehavior==Enum.MouseBehavior.LockCenter
  and cam~=nil and cam.CameraType~=Enum.CameraType.Scriptable and not system.MenuIsOpen and not input:GetFocusedTextBox())
end)
script.Destroying:Connect(function()
 run:UnbindFromRenderStep("DTCMineAimDot")
 show(false)
 layer:Destroy()
end)