-- Run in the mine's Studio command bar in Edit mode.
assert(game.PlaceId == 101836088541822 and game.GameId == 10785962084)
assert(not game:GetService("RunService"):IsRunning())

local scale = 0.7
local tolerance = 0.002
local referenceCollider = Vector3.new(10, 17, 9.25)
-- Sum of Size for the seven machine meshes in CORE1_Oasis57.rbxl.
local referenceMeshSizes = {
    ["01"] = Vector3.new(79.72229, 72.07492, 78.42998),
    ["02"] = Vector3.new(67.44011, 62.78044, 63.73081),
    ["03"] = Vector3.new(80.02226, 72.44570, 78.29546),
}
local cabinetFolder = workspace.Core52.Plaza["Open Pet Gacha"]
local cabinets = cabinetFolder:GetChildren()
assert(#cabinets == 3, "Expected the three Oasis57 machines")

local pending = {}
for _, cabinet in cabinets do
    local id = cabinet.Name:sub(1, 2)
    local reference = referenceMeshSizes[id]
    assert(reference, "Unexpected machine: " .. cabinet:GetFullName())
    referenceMeshSizes[id] = nil

    local collider = cabinet["Cabinet collider"]
    local parts = {collider}
    local meshSizes = Vector3.zero
    local daisTop = -math.huge
    local daisCount = 0
    for _, part in cabinet:GetChildren() do
        if part.Name == "Circular dais" then
            assert(part:IsA("BasePart") and part.CFrame.XVector.Y > 0.999, "Expected an upright Oasis57 dais")
            assert((Vector3.new(part.Position.X, 0, part.Position.Z)
                - Vector3.new(collider.Position.X, 0, collider.Position.Z)).Magnitude < tolerance,
                "Expected the cabinet to stand on the center of its dais")
            daisTop = math.max(daisTop, part.Position.Y + part.Size.X / 2)
            daisCount += 1
        elseif part.Name == "Body" or part.Name == "Glass" or part.Name == "Bubble" or part.Name == "Light" then
            assert(part:IsA("MeshPart"))
            meshSizes += part.Size
            table.insert(parts, part)
        end
    end
    assert(#parts == 8 and daisCount == 5, "Expected seven Oasis57 meshes and a five-tier dais")

    if (collider.Size - referenceCollider * scale).Magnitude < tolerance
        and (meshSizes - reference * scale).Magnitude < tolerance then
        continue
    end
    assert((collider.Size - referenceCollider).Magnitude < tolerance
        and (meshSizes - reference).Magnitude < tolerance, "Unexpected Oasis57 dimensions for " .. cabinet.Name)

    local pivot = Vector3.new(collider.Position.X, daisTop, collider.Position.Z)
    for _, part in parts do
        assert(part:IsA("BasePart") and part.Anchored)
        local lights = {}
        for _, descendant in part:GetDescendants() do
            if descendant:IsA("Attachment") then
                lights[descendant] = descendant.Position * scale
            elseif descendant:IsA("PointLight") then
                lights[descendant] = descendant.Range * scale
            end
        end
        table.insert(pending, {
            part = part,
            size = part.Size * scale,
            frame = CFrame.new(pivot + (part.Position - pivot) * scale) * part.CFrame.Rotation,
            lights = lights,
        })
    end
end

-- SiteController configures all eight carrying surfaces at server startup.
local controller = game:GetService("ServerScriptService").SiteController
local before = "b.AssemblyLinearVelocity=b.CFrame.LookVector*s*22"
local after = "b.AssemblyLinearVelocity=b.CFrame.LookVector*s*38.5"
local updatedSpeed = false
game:GetService("ScriptEditorService"):UpdateSourceAsync(controller, function(source)
    local first, last = source:find(before, 1, true)
    local installed = source:find(after, 1, true)
    updatedSpeed = first ~= nil
    if installed then
        assert(not first and not source:find(after, installed + #after, true), "Ambiguous SiteController belt code")
        return nil
    end
    assert(first and not source:find(before, last + 1, true), "Review SiteController's belt code before installing")
    return source:sub(1, first - 1) .. after .. source:sub(last + 1)
end)

-- The existing AlignPetGacha command owns facing. Scale around each fixed dais.
for _, edit in pending do
    edit.part.Size = edit.size
    edit.part.CFrame = edit.frame
    for light, value in edit.lights do
        if light:IsA("Attachment") then
            light.Position = value
        else
            light.Range = value
        end
    end
end
if updatedSpeed or #pending > 0 then
    game:GetService("ChangeHistoryService"):SetWaypoint("Apply mine walkway speed and pet machine scale")
end
return { updatedSpeed = updatedSpeed, scaledCabinets = #pending / 8 }
