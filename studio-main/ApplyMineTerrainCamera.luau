-- Install in the mine's Studio command bar in Edit mode.
assert(game.PlaceId == 101836088541822 and game.GameId == 10785962084)
assert(not game:GetService("RunService"):IsRunning())
local scripts = game.StarterPlayer.StarterPlayerScripts
local client = scripts:FindFirstChild("MineTerrainCamera") or Instance.new("LocalScript")
assert(client:IsA("LocalScript"))
client.Name = "MineTerrainCamera"
client.Source = [==[local run = game:GetService("RunService")
local vr = game:GetService("VRService")
local player = game:GetService("Players").LocalPlayer
local terrainOnly = RaycastParams.new()
terrainOnly.FilterType = Enum.RaycastFilterType.Include
terrainOnly.FilterDescendantsInstances = {workspace.Terrain}
terrainOnly.IgnoreWater = true

-- Keep the default camera's rotation and zoom input. Only shorten its
-- third-person offset when the near plane would cut through mine terrain.
run:BindToRenderStep("MineTerrainClearance", Enum.RenderPriority.Camera.Value + 1, function()
    local camera = workspace.CurrentCamera
    local character = player.Character
    if not camera or camera.CameraType ~= Enum.CameraType.Custom or not character
        or not camera.CameraSubject or not camera.CameraSubject:IsDescendantOf(character)
        or vr.VREnabled then return end

    local focus = camera.Focus.Position
    local offset = camera.CFrame.Position - focus
    local distance = offset.Magnitude
    if distance <= 1 then return end
    local hit = workspace:Spherecast(focus, 0.45, offset, terrainOnly)
    if hit and hit.Distance < distance then
        camera.CFrame = camera.CFrame + offset.Unit * (hit.Distance - distance)
    end
end)
]==]
client.Parent = scripts
game:GetService("ChangeHistoryService"):SetWaypoint("Keep third-person camera clear of mine terrain")
