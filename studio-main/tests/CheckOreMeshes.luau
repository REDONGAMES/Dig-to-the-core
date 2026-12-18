-- Run on the Studio server during Play. No terrain or inventory changes.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsServer())
local layout = require(game.ServerScriptService.DigServer.DepositLayout)
local ores = require(game.ReplicatedStorage.OreCatalog)
local source = game.ServerStorage.CrystalCabinet100
local deposits = Instance.new("Folder")
local center = Vector3.new(0, -320, 0)
local entries = {}
for i, ore in ipairs(ores.list) do
    entries[i] = {name=ore.key, pos=center, angle=0, cell=i, scale=1}
end
assert(#entries == 100)
layout.reveal({x=0,z=0,layouts={[5]=entries}, deposits=deposits}, center, nil)
for _, entry in ipairs(entries) do
    local name = ores.byKey[entry.name].mesh
    local original = source:FindFirstChild(name, true)
    local part = assert(entry.model:FindFirstChildWhichIsA("MeshPart"), name)
    assert(part.MeshId ~= "" and part.MeshId == original.MeshId, name)
    assert(part.Anchored and part.CanCollide and part.CanQuery and not part.CanTouch, name)
    assert(part.CFrame.UpVector:Dot(Vector3.yAxis)>.999 and part.Color==Color3.new(1,1,1), name)
    local ratio=part.Size/original.Size
    assert(math.abs(ratio.X-ratio.Y)<.001 and math.abs(ratio.X-ratio.Z)<.001, name)
    local surface = part:FindFirstChildOfClass("SurfaceAppearance")
    local sourceSurface=original:FindFirstChildOfClass("SurfaceAppearance")
    assert(surface and sourceSurface and surface.ColorMap==sourceSurface.ColorMap
        and surface.MetalnessMap==sourceSurface.MetalnessMap
        and surface.RoughnessMap==sourceSurface.RoughnessMap, name)
    assert((surface and surface.ColorMap ~= "") or part.TextureID ~= "", name)
end
deposits:Destroy()
return #entries
