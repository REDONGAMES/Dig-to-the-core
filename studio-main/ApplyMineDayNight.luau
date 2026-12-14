-- Run in the mine's Studio command bar in Edit mode.
assert(game.PlaceId == 101836088541822 and game.GameId == 10785962084)
assert(not game:GetService("RunService"):IsRunning())
local Lighting = game:GetService("Lighting")
local sky = Lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky")
sky.Name = "MineSky"
sky.CelestialBodiesShown = true
sky.SunAngularSize = 17
sky.MoonAngularSize = 14
sky.StarCount = 650
sky.Parent = Lighting

local scripts = game.StarterPlayer.StarterPlayerScripts
local client = scripts:FindFirstChild("MineDayNight") or Instance.new("LocalScript")
assert(client:IsA("LocalScript"))
client.Name = "MineDayNight"
client.Source = [==[-- The mine shares a 20-minute day across servers and late joins.
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local DAY_SECONDS = 20 * 60
local dayOutdoor = Lighting.OutdoorAmbient
local dayBrightness = Lighting.Brightness
local daySun = Lighting.ColorShift_Top
local nightOutdoor = Color3.fromRGB(112, 117, 143)
local air = Instance.new("Atmosphere")
air.Name = "MineTwilight"
air.Offset = 0.15

local function smooth(low, high, x)
    local t = math.clamp((x - low) / (high - low), 0, 1)
    return t * t * (3 - 2 * t)
end

local function update(now)
    local hour = (now % DAY_SECONDS) * 24 / DAY_SECONDS
    Lighting.ClockTime = hour
    local altitude = Lighting:GetSunDirection().Y
    local daylight = smooth(-0.32, 0.38, altitude)
    -- Peak while the sun is still visible above the canyon rim.
    local glow = smooth(-0.24, 0.07, altitude) * (1 - smooth(0.18, 0.55, altitude))
    local dusk = if hour >= 12 then 1 else 0.65
    local warmth = glow * dusk
    local twilight = smooth(-0.42, -0.14, altitude) * (1 - smooth(-0.14, 0.08, altitude))
    Lighting.Brightness = 1.2 + (dayBrightness - 1.2) * daylight
    Lighting.OutdoorAmbient = nightOutdoor:Lerp(dayOutdoor, daylight)
        :Lerp(Color3.fromRGB(181, 139, 133), warmth * 0.7)
    Lighting.ColorShift_Top = daySun:Lerp(Color3.fromRGB(255, 128, 55), warmth * 0.55)
    air.Color = Color3.fromRGB(159, 178, 226):Lerp(Color3.fromRGB(255, 161, 104), warmth)
    air.Decay = Color3.fromRGB(92, 101, 176):Lerp(Color3.fromRGB(255, 101, 60), warmth)
    air.Density = 0.26 * glow + 0.12 * twilight
    air.Haze = 2.1 * glow + 0.75 * twilight
    air.Glare = 0.7 * glow
end

local function refresh()
    update(workspace:GetServerTimeNow())
end

refresh()
air.Parent = Lighting
-- Limit atmosphere updates to 20 Hz without accumulating clock drift.
local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
    elapsed += dt
    if elapsed >= 0.05 then
        elapsed %= 0.05
        refresh()
    end
end)
]==]
client.Enabled = true
client.Parent = scripts
