-- Run in the mine in Edit mode. Also supports previewing in the Studio client.
assert(game.PlaceId==101836088541822 and game.GameId==10785962084)
local run=game:GetService("RunService")
assert(not run:IsRunning() or (run:IsStudio() and run:IsClient()))
local parent=run:IsRunning() and game.Players.LocalPlayer.PlayerScripts or game.StarterPlayer.StarterPlayerScripts
local source=[==[
local function mute(sound)
    if not (sound:IsA("Sound") or sound:IsA("AudioPlayer")) then return end
    sound.Volume=0
    sound:GetPropertyChangedSignal("Volume"):Connect(function()
        if sound.Volume~=0 then sound.Volume=0 end
    end)
end
local function character(ch)
    local root=ch:WaitForChild("HumanoidRootPart",15)
    if not root then return end
    local function check(v)
        if v.Name=="Jumping" then mute(v) end
    end
    root.ChildAdded:Connect(check)
    for _,v in root:GetChildren() do check(v) end
end
local function player(p)
    p.CharacterAdded:Connect(character)
    if p.Character then task.spawn(character,p.Character) end
end
game.Players.PlayerAdded:Connect(player)
for _,p in game.Players:GetPlayers() do player(p) end
local soundService=game:GetService("SoundService")
local function effect(v)
    if v.Name=="DTC_A061_Cue" and v.Parent and v.Parent.Name=="DTCEffects" then mute(v) end
end
soundService.DescendantAdded:Connect(effect)
for _,v in soundService:GetDescendants() do effect(v) end
]==]
local s=parent:FindFirstChild("MineMuteJump")
if not s then
    s=Instance.new("LocalScript")
    s.Name="MineMuteJump"
    s.Source=source
    s.Parent=parent
else
    assert(s.Source==source)
end
return s:GetFullName()
