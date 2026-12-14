-- Run in mine Edit mode after importing CrystalCabinet100_Studio.glb as CrystalCabinet100.
assert(game.PlaceId == 101836088541822 and not game:GetService("RunService"):IsRunning())
local storage = game.ServerStorage
local folder = assert(workspace:FindFirstChild("CrystalCabinet100") or storage:FindFirstChild("CrystalCabinet100"))
assert(not storage:FindFirstChild(folder.Name) or storage[folder.Name] == folder, "Review existing ore library before replacing it")
local count = 0
for _, obj in folder:GetDescendants() do
    assert(not obj:IsA("LuaSourceContainer"))
    if obj:IsA("MeshPart") then
        count += 1
        local surface = obj:FindFirstChildOfClass("SurfaceAppearance")
        assert(obj.MeshId ~= "" and surface and surface.ColorMap ~= "", obj.Name)
    end
end
assert(count == 100)
local catalog = require(game.ReplicatedStorage.OreCatalog)
assert(#catalog.list == count)
for _, ore in ipairs(catalog.list) do
    local part = folder:FindFirstChild(ore.mesh, true)
    assert(part and part:IsA("MeshPart"), ore.mesh)
end
folder.Parent = storage
game:GetService("ChangeHistoryService"):SetWaypoint("Connect bright CrystalCabinet100 to DepositLayout")
return count
