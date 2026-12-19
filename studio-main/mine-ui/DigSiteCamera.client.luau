-- Lock only over the physical digging footprint, never at the shops or spawn.
local player=game.Players.LocalPlayer
local run=game:GetService("RunService")
local core=workspace:WaitForChild("Core52")
local active=false
local function inside(pos)
    for _,plot in core:GetChildren() do
        local pad=plot:FindFirstChild("DigSite")
        if not pad or not pad:IsA("BasePart") then continue end
        local point=pad.CFrame:PointToObjectSpace(pos)
        if math.abs(point.X)<=pad.Size.X*.5 and math.abs(point.Z)<=pad.Size.Z*.5 then
            return true
        end
    end
    return false
end
local function setLock(on)
    if on then
        if player.CameraMode~=Enum.CameraMode.LockFirstPerson then
            player.CameraMode=Enum.CameraMode.LockFirstPerson
        end
    elseif active then
        player.CameraMode=Enum.CameraMode.Classic
    end
    active=on
end
local function check()
    local ch=player.Character
    local root=ch and ch:FindFirstChild("HumanoidRootPart")
    local hum=ch and ch:FindFirstChildOfClass("Humanoid")
    setLock(root~=nil and hum~=nil and hum.Health>0 and inside(root.Position))
end
player.CharacterRemoving:Connect(function() setLock(false) end)
run:BindToRenderStep("DigSiteFirstPerson",Enum.RenderPriority.Camera.Value-3,check)
script.Destroying:Connect(function()
    run:UnbindFromRenderStep("DigSiteFirstPerson")
    setLock(false)
end)
