-- Run in Studio Edit mode. No player data or DataStore access.
assert(not game:GetService("RunService"):IsRunning())
local archive = require(game.ServerScriptService.MineArchive)
local mine = archive.new(123)
mine.rigDepth = 1536
mine.volume = 2000
archive.write(mine,10,383,10,0)
local snapshot = archive.pack(mine)
local restored = archive.open(snapshot)
assert(restored.rigDepth == mine.rigDepth and restored.volume == mine.volume)
for k,v in mine.blocks do
    assert(buffer.tostring(v) == buffer.tostring(restored.blocks[k]))
end
snapshot.rigDepth = nil
assert(archive.open(snapshot).rigDepth == 0)
for _,depth in {-4,7,20004} do
    snapshot.rigDepth = depth
    assert(archive.open(snapshot).rigDepth == 0)
end
for _,id in {"PlotA","PlotB","PlotC","PlotD"} do
    local rig = workspace.Core52[id].VerticalExcavator1
    local bit = rig:FindFirstChild("Auger",true)
    local chuck = rig:FindFirstChild("Chuck",true)
    assert(rig:FindFirstChild("Skid",true))
    assert(rig:GetAttribute("DTCModel")=="V5_Diamond" and rig:GetAttribute("RigLevel")==8)
    local centre=workspace.Core52[id].DigSite.Position
    assert(math.abs(centre.X-bit.Position.X)<.001 and math.abs(centre.Z-bit.Position.Z)<.001)
    assert(((bit.Position-chuck.Position)*Vector3.new(1,0,1)).Magnitude<.1)
end
return "Four rigs and archive compatibility OK"
