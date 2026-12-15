-- During solo Studio Play, run on the server, then immediately on the client.
-- This sends synthetic discoveries without editing inventory or terrain.
local runService = game:GetService("RunService")
assert(runService:IsStudio() and runService:IsRunning())

local players = game:GetService("Players")
local replicatedStorage = game:GetService("ReplicatedStorage")
local ore = require(replicatedStorage.OreCatalog).byKey.Lapis
local origin = Vector3.new(421, -7014, 523)

if runService:IsServer() then
    local clients = players:GetPlayers()
    assert(#clients == 1, "Run this check in a solo Studio session")
    local player = clients[1]
    local discovery = replicatedStorage.MineDiscovery
    task.delay(3, function()
        discovery:FireClient(player, "UnknownOre", origin)
        discovery:FireClient(player, ore.key, "invalid position")
        discovery:FireClient(player, ore.key, origin)
        discovery:FireClient(player, ore.key, origin)
        for x = 1, 6 do
            discovery:FireClient(player, ore.key, origin + Vector3.new(x, 0, 0))
        end
        discovery:FireClient(player, "Relic", origin)
        discovery:FireClient(player, "Relic", origin)
    end)
    return "Synthetic discoveries scheduled. Run the client check now."
end

local folder = assert(workspace:WaitForChild("MineDiscoveryEffects", 5), "Discovery client did not start")
local deadline = time() + 7
repeat task.wait() until #folder:GetChildren() >= 5 or time() >= deadline

local ores, relics = 0, 0
local positions = {}
for _, anchor in folder:GetChildren() do
    local gui = assert(anchor:FindFirstChildWhichIsA("BillboardGui"))
    local label = assert(gui:FindFirstChildWhichIsA("TextLabel"))
    local emitter = assert(anchor:FindFirstChildWhichIsA("ParticleEmitter"))
    assert(not emitter.Enabled, "Discovery particles should use one-shot emission")
    assert(anchor.Anchored and not anchor.CanCollide and not anchor.CanQuery and not anchor.CanTouch)
    if anchor.Name == "Relic" then
        relics += 1
        assert(anchor.Position == origin and label.Text == "유물 발견!")
    else
        ores += 1
        assert(anchor.Name == ore.key and label.Text == "+ " .. ore.label)
        assert(not positions[anchor.Position], "Duplicate ore burst")
        positions[anchor.Position] = true
    end
end
assert(ores == 4 and relics == 1, "Expected four ore bursts and an independent relic burst")
assert(positions[origin], "The first ore burst should use the server's discovery position")

deadline = time() + 2
repeat task.wait() until #folder:GetChildren() == 0 or time() >= deadline
assert(#folder:GetChildren() == 0, "Discovery effects remained after their lifetime")

local client = players.LocalPlayer.PlayerScripts.MineDiscoveryEffects
local oreSound, relicSound = client.OrePickup, client.RelicPickup
deadline = time() + 5
repeat task.wait() until (oreSound.IsReady and relicSound.IsReady) or time() >= deadline
assert(oreSound.IsReady and relicSound.IsReady, "Discovery audio failed to load")
assert(oreSound.Wire.Connected and relicSound.Wire.Connected, "Discovery audio is not routed to the output")
return {ores = ores, relics = relics, cleanedUp = true, audioReady = true}
