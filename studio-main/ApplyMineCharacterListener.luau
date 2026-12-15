-- Run in the main mine's Studio command bar in Edit mode.
assert(game.PlaceId == 101836088541822 and game.GameId == 10785962084)
assert(not game:GetService("RunService"):IsRunning())
local scripts = game.StarterPlayer.StarterPlayerScripts
local client = scripts:FindFirstChild("MineCharacterListener") or Instance.new("LocalScript")
assert(client:IsA("LocalScript"))
client.Name = "MineCharacterListener"
client.Source = [==[local player = game:GetService("Players").LocalPlayer
local sound = game:GetService("SoundService")
local listeningTo

-- The mine uses spatial Sound instances. ObjectCFrame tracks both position
-- and facing without updating the listener on every camera frame.
local function follow(character)
    local root = character:WaitForChild("HumanoidRootPart", 30)
    if not root or player.Character ~= character then return end
    sound:SetListener(Enum.ListenerType.ObjectCFrame, root)
    listeningTo = character
end

player.CharacterRemoving:Connect(function(character)
    if listeningTo == character then
        sound:SetListener(Enum.ListenerType.Camera)
        listeningTo = nil
    end
end)
player.CharacterAdded:Connect(follow)
if player.Character then follow(player.Character) end
]==]
client.Parent = scripts
game:GetService("ChangeHistoryService"):SetWaypoint("Listen to spatial sounds from the mine character")
