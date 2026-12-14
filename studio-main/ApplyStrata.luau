-- Mine Studio command bar in Edit mode. Textures baked from 기본질감.blend.
assert(game.PlaceId == 101836088541822 and not game:GetService("RunService"):IsRunning())
local service = game:GetService("MaterialService")
local maps = {
    Soil = {Enum.Material.Ground, 14, "rbxassetid://87924323621098", "rbxassetid://100006005967607", "rbxassetid://137227089981479", "rbxassetid://83467499724558"},
    Stone = {Enum.Material.Rock, 20, "rbxassetid://92797382493569", "rbxassetid://96927646288877", "rbxassetid://126342662031234", "rbxassetid://83467499724558"},
    Upper = {Enum.Material.Slate, 20, "rbxassetid://104490992286478", "rbxassetid://91423112618778", "rbxassetid://129577485007714", "rbxassetid://83467499724558"},
    Lower = {Enum.Material.Basalt, 20, "rbxassetid://91470462550935", "rbxassetid://85199448914637", "rbxassetid://96073009728033", "rbxassetid://83467499724558"},
    Iron = {Enum.Material.Glacier, 20, "rbxassetid://107138352774247", "rbxassetid://115848420522967", "rbxassetid://126342662031234", "rbxassetid://94114325326534"},
}
for key, data in maps do
    local name = "DTC_Strata_" .. key
    local v = service:FindFirstChild(name) or Instance.new("MaterialVariant")
    assert(v:IsA("MaterialVariant"))
    v.Name = name
    v.BaseMaterial = data[1]
    v.StudsPerTile = data[2]
    v.ColorMap = data[3]
    v.NormalMap = data[4]
    v.RoughnessMap = data[5]
    v.MetalnessMap = data[6]
    v.Parent = service
end
-- In Edit mode these parts show the surface. Runtime replaces them with voxels.
for _, name in {"PlotA","PlotB","PlotC","PlotD"} do
    local site = workspace.Core52[name].DigSite
    site.Material = Enum.Material.Ground
    site.MaterialVariant = "DTC_Strata_Soil"
    site.Color = Color3.new(1,1,1)
end
game:GetService("ChangeHistoryService"):SetWaypoint("Apply baked strata to mine previews")
