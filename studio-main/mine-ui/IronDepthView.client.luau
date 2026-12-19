local player=game.Players.LocalPlayer
local run=game:GetService("RunService")
local scale=require(game.ReplicatedStorage:WaitForChild("MineScale"))
local vr=game:GetService("VRService")
local hidden={}
local function reveal(model,parts)
 if parts.connection then parts.connection:Disconnect() parts.connection=nil end
 for v,value in parts do
  if v.Parent then
   if v:IsA("BasePart") then v.LocalTransparencyModifier=value else v.Enabled=value end
  end
 end
 hidden[model]=nil
end
local function clearOre()
 for m,parts in hidden do reveal(m,parts) end
end
local terrain=workspace.Terrain
local upper=scale.Layers[2].bottom-scale.BlendWidth
local lower=scale.Layers[3].bottom+scale.BlendWidth
local params=RaycastParams.new()
params.FilterType=Enum.RaycastFilterType.Include
params.FilterDescendantsInstances={terrain}
params.IgnoreWater=false
local function blocked(eye,pos)
 local depth=-pos.Y
 if math.max(depth,-eye.Y)<upper or math.min(depth,-eye.Y)>=lower then return false end
 local hit=workspace:Raycast(eye,pos-eye,params)
 if not hit then return false end
 local d=-hit.Position.Y
 return d>=upper and d<lower and (hit.Material==Enum.Material.Water or hit.Distance+1<(pos-eye).Magnitude)
end
local scanAt=0
local lastOrigin,mode
local function mute(v,parts)
 if v:IsA("BasePart") then
  if parts[v]==nil then parts[v]=v.LocalTransparencyModifier end
  v.LocalTransparencyModifier=1
 elseif v:IsA("Highlight") or v:IsA("ParticleEmitter") or v:IsA("BillboardGui") or v:IsA("Light") then
  if parts[v]==nil then parts[v]=v.Enabled end
  v.Enabled=false
 end
end
local function filterOre(root,cam,t,inside)
 local eye=cam.CFrame.Position
 if t<scanAt and mode==inside and lastOrigin and (eye-lastOrigin).Magnitude<6 then return end
 lastOrigin=eye
 mode=inside
 scanAt=t+.09

 local core=workspace:FindFirstChild("Core52")
 local plot=core and core:FindFirstChild(player:GetAttribute("Site") or "")
 local deposits=plot and plot:FindFirstChild("Deposits")
 if not deposits then clearOre() return end
 for m,parts in hidden do if m.Parent~=deposits then reveal(m,parts) end end
 for _,model in deposits:GetChildren() do
  if not model:IsA("Model") then continue end
  local o=model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart",true)
  if not o then continue end
  local pos=o.Position
  local away=(pos-root.Position).Magnitude
  local range=(pos-cam.CFrame.Position).Magnitude
  local parts=hidden[model]

  local conceal=false
  if range<=470 or away<=470 then
   conceal=blocked(eye,pos) or ((eye-root.Position).Magnitude>6 and blocked(root.Position,pos))
  end
  if not conceal then
   if parts then reveal(model,parts) end
  elseif not parts then
   parts={} hidden[model]=parts
   for _,v in model:GetDescendants() do mute(v,parts) end
   parts.connection=model.DescendantAdded:Connect(function(v)
    if hidden[model]==parts then mute(v,parts) end
   end)
  end
 end
end
local priorTransparency
local function opaque(enabled)
 if enabled then
  if terrain.WaterTransparency~=0 then
   priorTransparency=terrain.WaterTransparency
   terrain.WaterTransparency=0
  end
 elseif priorTransparency then
  if terrain.WaterTransparency==0 then terrain.WaterTransparency=priorTransparency end
  priorTransparency=nil
 end
end
-- Surface swimming never enables an underwater overlay, fog or a tint.
script:SetAttribute("Immersed",false)
local function restore()
 clearOre()
 opaque(false)
 mode=nil
end
local function update()
 local cam=workspace.CurrentCamera
 local ch=player.Character
 local root=ch and ch:FindFirstChild("HumanoidRootPart")
 if vr.VREnabled or not root or not cam or not player:GetAttribute("Site") or not cam.CameraSubject or not cam.CameraSubject:IsDescendantOf(ch) or cam.CameraType~=Enum.CameraType.Custom then restore() return end
 local depth=-root.Position.Y
 if depth<upper-100 or depth>lower+100 then restore() return end
 opaque(true)
 filterOre(root,cam,os.clock(),false)
end
player.CharacterRemoving:Connect(restore)
run:BindToRenderStep("DTCIronDepth",Enum.RenderPriority.Camera.Value+2,update)
script.Destroying:Connect(function()
 run:UnbindFromRenderStep("DTCIronDepth")
 restore()
end)
