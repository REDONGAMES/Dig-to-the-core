-- Run in the main mine's Studio command bar in Edit mode.
assert(game.PlaceId == 101836088541822 and game.GameId == 10785962084)
assert(not game:GetService("RunService"):IsRunning())

local scripts = game.StarterPlayer.StarterPlayerScripts
local client = scripts:FindFirstChild("MineDiscoveryEffects") or Instance.new("LocalScript")
assert(client:IsA("LocalScript"))
client.Name = "MineDiscoveryEffects"
client.Source = [==[
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local catalog = require(ReplicatedStorage:WaitForChild("OreCatalog"))
local discovery = ReplicatedStorage:WaitForChild("MineDiscovery")

local effects = Instance.new("Folder")
effects.Name = "MineDiscoveryEffects"
effects.Parent = workspace

-- CoinTransfer_01 is Roblox's currency cue from the Creator Hub 2D audio example.
local output = Instance.new("AudioDeviceOutput", script)
local function pickupSound(name, speed, volume)
    local audio = Instance.new("AudioPlayer")
    audio.Name = name
    audio.Asset = "rbxassetid://127645268874265"
    audio.AutoLoad = true
    audio.PlaybackSpeed = speed
    audio.Volume = volume
    audio.Parent = script

    local wire = Instance.new("Wire")
    wire.SourceInstance = audio
    wire.TargetInstance = output
    wire.Parent = audio
    return audio
end

local oreSound = pickupSound("OrePickup", 1.32, 0.32)
local relicSound = pickupSound("RelicPickup", 0.90, 0.45)
local nextOreSound = 0
local oreBursts, relicBursts = {}, {}
local gold = Color3.fromRGB(255, 213, 119)
local jade = Color3.fromRGB(118, 245, 197)
local white = Color3.fromRGB(255, 248, 227)

local function sparkle(anchor, color, count, size, speed, lifetime)
    local emitter = Instance.new("ParticleEmitter")
    emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    emitter.Enabled = false
    emitter.Color = ColorSequence.new(white, color)
    emitter.LightEmission = 0.8
    emitter.Lifetime = lifetime
    emitter.Speed = speed
    emitter.EmissionDirection = Enum.NormalId.Top
    emitter.SpreadAngle = Vector2.new(70, 70)
    emitter.Acceleration = Vector3.new(0, -5, 0)
    emitter.Size = NumberSequence.new(size, 0)
    emitter.Transparency = NumberSequence.new(0.05, 1)
    emitter.Parent = anchor
    emitter:Emit(count)
end

local function showLabel(anchor, message, color, relic, lifetime)
    local offset = Vector3.new(0, relic and 2.1 or 1.1, 0)
    local gui = Instance.new("BillboardGui")
    gui.Size = UDim2.fromOffset(220, 32)
    gui.StudsOffsetWorldSpace = offset
    gui.AlwaysOnTop = true
    gui.MaxDistance = 55
    gui.Parent = anchor

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.fromScale(1, 1)
    label.Font = Enum.Font.GothamBold
    label.TextSize = relic and 22 or 15
    label.TextColor3 = color
    label.TextStrokeTransparency = 0.28
    label.Text = message
    label.Parent = gui

    local movement = TweenInfo.new(lifetime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    TweenService:Create(gui, movement, {StudsOffsetWorldSpace = offset + Vector3.new(0, 1.4, 0)}):Play()
    local fade = TweenInfo.new(0.28, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, lifetime - 0.28)
    TweenService:Create(label, fade, {TextTransparency = 1, TextStrokeTransparency = 1}):Play()
end

discovery.OnClientEvent:Connect(function(name, position)
    if type(name) ~= "string" or typeof(position) ~= "Vector3" or not (position.Magnitude < math.huge) then
        return
    end
    local relic = name == "Relic"
    local ore = catalog.byKey[name]
    if not relic and not ore then return end

    -- Reserve a separate slot so a cluster of ore discoveries cannot mask a relic.
    local bursts = relic and relicBursts or oreBursts
    local limit = relic and 1 or 4
    for i = #bursts, 1, -1 do
        local burst = bursts[i]
        if not burst.Parent then
            table.remove(bursts, i)
        elseif burst.Name == name and burst.Position == position then
            return
        end
    end
    if #bursts >= limit then return end

    local anchor = Instance.new("Part")
    anchor.Name = name
    anchor.Anchored = true
    anchor.CanCollide = false
    anchor.CanTouch = false
    anchor.CanQuery = false
    anchor.CastShadow = false
    anchor.Transparency = 1
    anchor.Size = Vector3.new(0.1, 0.1, 0.1)
    anchor.Position = position
    anchor.Parent = effects
    table.insert(bursts, anchor)

    local lifetime = relic and 1.35 or 0.72
    Debris:AddItem(anchor, lifetime + 0.05)
    if relic then
        sparkle(anchor, gold, 15, 0.72, NumberRange.new(3.5, 6.5), NumberRange.new(0.55, 0.94))
        sparkle(anchor, jade, 10, 0.52, NumberRange.new(2, 4.5), NumberRange.new(0.45, 0.8))
        showLabel(anchor, "유물 발견!", gold, true, lifetime)
    else
        local color = Color3.fromHex(ore.hex):Lerp(white, 0.45)
        sparkle(anchor, color, 8, 0.46, NumberRange.new(1.5, 3), NumberRange.new(0.26, 0.48))
        showLabel(anchor, "+ " .. ore.label, color, false, lifetime)
    end

    local audio = relic and relicSound or oreSound
    local now = time()
    if audio.IsReady and (relic or now >= nextOreSound) then
        nextOreSound = now + 0.25
        audio.TimePosition = 0
        audio:Play()
    end
end)
]==]
client.Enabled = true
client.Parent = scripts
game:GetService("ChangeHistoryService"):SetWaypoint("Install mine discovery effects")
