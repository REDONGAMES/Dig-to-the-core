-- Run in the mine's Studio command bar in Edit mode or on a playtest server.
assert(game.PlaceId == 101836088541822 and game.GameId == 10785962084)
local run = game:GetService("RunService")
if run:IsRunning() then
    assert(run:IsServer(), "Check moving walkways on the playtest server")
else
    local source = game:GetService("ServerScriptService").SiteController.Source
    assert(source:find("b.AssemblyLinearVelocity=b.CFrame.LookVector*s*38.5", 1, true), "Install the updated SiteController speed")
end

local core = workspace.Core52
local speed = 38.5
local tolerance = 0.002
for n = 0, 3 do
    local route = core["Route" .. n]
    for _, sign in {1, -1} do
        local belt = route["Belt" .. sign]
        assert(belt:IsA("BasePart") and belt.Anchored and belt.CanCollide)
        if run:IsRunning() then
            local expected = belt.CFrame.LookVector * sign * speed
            assert((belt.AssemblyLinearVelocity - expected).Magnitude < tolerance,
                belt:GetFullName() .. " must carry at 38.5 studs/s in its original direction")
        end
    end
end

local plaza = core.Plaza
local landmark = plaza["Monument Base"].Position
local cabinets = plaza["Open Pet Gacha"]:GetChildren()
local referenceMeshSizes = {
    ["01"] = Vector3.new(79.72229, 72.07492, 78.42998),
    ["02"] = Vector3.new(67.44011, 62.78044, 63.73081),
    ["03"] = Vector3.new(80.02226, 72.44570, 78.29546),
}
assert(#cabinets == 3)
for _, cabinet in cabinets do
    local id = cabinet.Name:sub(1, 2)
    local reference = referenceMeshSizes[id]
    assert(reference)
    referenceMeshSizes[id] = nil

    local collider = cabinet["Cabinet collider"]
    assert(collider.Anchored and collider.CanCollide)
    assert((collider.Size - Vector3.new(7, 11.9, 6.475)).Magnitude < tolerance, cabinet.Name .. " collider must be at 70%")
    local delta = collider.Position - landmark
    local outward = Vector3.new(delta.X, 0, delta.Z).Unit
    assert(collider.CFrame.ZVector:Dot(outward) > 0.999, cabinet.Name .. " must retain the established facing")

    local meshSizes, meshCount = Vector3.zero, 0
    local daisTop, daisDiameter, daisCount = -math.huge, 0, 0
    for _, part in cabinet:GetChildren() do
        if part.Name == "Body" or part.Name == "Glass" or part.Name == "Bubble" or part.Name == "Light" then
            assert(part:IsA("MeshPart") and part.Anchored)
            meshSizes += part.Size
            meshCount += 1
        elseif part.Name == "Circular dais" then
            assert((Vector3.new(part.Position.X, 0, part.Position.Z)
                - Vector3.new(collider.Position.X, 0, collider.Position.Z)).Magnitude < tolerance)
            daisTop = math.max(daisTop, part.Position.Y + part.Size.X / 2)
            daisDiameter = math.max(daisDiameter, part.Size.Y)
            daisCount += 1
        end
    end
    assert(meshCount == 7 and (meshSizes - reference * 0.7).Magnitude < tolerance,
        cabinet.Name .. " meshes must be at 70% of Oasis57")
    assert(daisCount == 5 and math.abs(daisDiameter - 21.7) < tolerance)
    assert(math.abs(collider.Position.Y - collider.Size.Y / 2 - daisTop + 0.021) < tolerance,
        cabinet.Name .. " must sit on the original dais")

    local wash = cabinet.Glass:GetChildren()
    assert(#wash == 3)
    local expectedRanges = {[0.24] = 9.8, [0.38] = 15.4, [0.96] = 14}
    for _, attachment in wash do
        local light = attachment.EveningLight
        local peak = light:GetAttribute("Peak")
        assert(attachment:IsA("Attachment") and light:IsA("PointLight"))
        assert(expectedRanges[peak] and math.abs(light.Range - expectedRanges[peak]) < tolerance)
        expectedRanges[peak] = nil
    end
end

return { verifiedBeltVelocities = if run:IsRunning() then 8 else 0, checkedCabinets = #cabinets }
