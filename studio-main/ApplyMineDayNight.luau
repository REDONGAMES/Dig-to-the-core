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
client.Source = [==[-- All clients follow the same 20-minute day, including late joins and respawns.
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local DAY_SECONDS = 20 * 60
local dayOutdoor = Lighting.OutdoorAmbient
local nightOutdoor = Color3.fromRGB(112, 117, 143)
local dayBrightness = Lighting.Brightness

local function update(now)
    local hour = (now % DAY_SECONDS) * 24 / DAY_SECONDS
    -- Smooth dawn (05:00-07:00) and dusk (17:00-19:00).
    local t = math.clamp((7 - math.abs(hour - 12)) / 2, 0, 1)
    local daylight = t * t * (3 - 2 * t)
    Lighting.ClockTime = hour
    Lighting.Brightness = 1.2 + (dayBrightness - 1.2) * daylight
    Lighting.OutdoorAmbient = nightOutdoor:Lerp(dayOutdoor, daylight)
end

local function refresh()
    update(workspace:GetServerTimeNow())
end

refresh()
RunService.Heartbeat:Connect(refresh)
]==]
client.Enabled = true
client.Parent = scripts
