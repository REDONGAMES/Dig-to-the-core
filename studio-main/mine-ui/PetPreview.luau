-- Shared by the collection, loadout and effect slots.
local models=game.ReplicatedStorage:WaitForChild("PetModels")
return function(parent,id,x,y,d,style,known)
 local variants=models:FindFirstChild(style or "Original") or models:FindFirstChild("Original")
 local template=variants and variants:FindFirstChild(id)
 if not template then return false end
 local view=Instance.new("ViewportFrame")
 view.Name="Preview_"..id
 view.Size=UDim2.fromOffset(d,d)
 view.Position=UDim2.fromOffset(x,y)
 view.BackgroundTransparency=1
 -- Tint the complete render, including neon accessories, without changing the model.
 view.ImageColor3=if known==false then Color3.new(0,0,0) else Color3.new(1,1,1)
 view.Ambient=Color3.fromRGB(205,211,225)
 view.LightColor=Color3.new(1,1,1)
 view.LightDirection=Vector3.new(.38,-.65,.85)
 view.Active=false
 local model=template:Clone()
 model.Parent=view
 view:SetAttribute('Style',variants.Name)
 local camera=Instance.new("Camera")
 camera.FieldOfView=28
 camera.CFrame=CFrame.lookAt(Vector3.new(-.24,.12,-1).Unit*4.75,Vector3.zero)
 camera.Parent=view
 view.CurrentCamera=camera
 view.Parent=parent
 if d>=68 then
  local tween=game:GetService("TweenService")
  local function turn(angle)
   tween:Create(camera,TweenInfo.new(.34,Enum.EasingStyle.Sine),{
    CFrame=CFrame.lookAt(Vector3.new(angle,.12,-1).Unit*4.75,Vector3.zero)
   }):Play()
  end
  parent.MouseEnter:Connect(function() turn(.34) end)
  parent.MouseLeave:Connect(function() turn(-.24) end)
 end
 return true
end
