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
layout.reveal({layouts={[5]=entries}, deposits=deposits}, center, nil)
for _, entry in ipairs(entries) do
    local name = ores.byKey[entry.name].mesh
    local original = source:FindFirstChild(name, true)
    local part = assert(entry.model:FindFirstChildWhichIsA("MeshPart"), name)
    assert(part.MeshId ~= "" and part.MeshId == original.MeshId, name)
    assert(part.Anchored and not part.CanCollide and not part.CanQuery, name)
    local surface = part:FindFirstChildOfClass("SurfaceAppearance")
    assert((surface and surface.ColorMap ~= "") or part.TextureID ~= "", name)
end
deposits:Destroy()
return #entries
