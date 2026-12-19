-- Only lock below the surface inside the owner's excavation.
local player=game.Players.LocalPlayer
local run=game:GetService("RunService")
local core=workspace:WaitForChild("Core52")
local active=false
local function inside(pos)
    for _,plot in core:GetChildren() do
        if plot:GetAttribute("Occupant")~=player.Name then continue end
        local pad=plot:FindFirstChild("DigSite")
        if not pad or not pad:IsA("BasePart") then continue end
        local point=pad.CFrame:PointToObjectSpace(pos)
        return math.abs(point.X)<pad.Size.X*.5 and math.abs(point.Z)<pad.Size.Z*.5
            and point.Y<pad.Size.Y*.5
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
    if not root or not hum or hum.Health<=0 then setLock(false) return end
    local leg=hum.RigType==Enum.HumanoidRigType.R6 and ch:FindFirstChild("Left Leg")
    local offset=root.Size.Y*.5+hum.HipHeight+(leg and leg.Size.Y or 0)
    -- Terrain surface is Y=0. Allow for the pad's raised lip and foot motion.
    setLock(inside(root.Position-Vector3.yAxis*(offset-.5)))
end
player.CharacterRemoving:Connect(function() setLock(false) end)
run:BindToRenderStep("DigSiteFirstPerson",Enum.RenderPriority.Camera.Value-3,check)
script.Destroying:Connect(function()
    run:UnbindFromRenderStep("DigSiteFirstPerson")
    setLock(false)
end)
