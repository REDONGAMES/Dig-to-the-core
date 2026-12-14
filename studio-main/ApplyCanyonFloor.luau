-- Run in the mine's Studio command bar in Edit mode.
assert(game.PlaceId == 101836088541822 and game.GameId == 10785962084)
assert(not game:GetService("RunService"):IsRunning())
local core = workspace.Core52
local ridge = core.Ridge
local sand = core.PlotA["Dune sand"]
local name = "CanyonFloor"
local old = ridge:FindFirstChild(name)
assert(not old or old:GetAttribute("MinePerimeter"), "Unexpected CanyonFloor")
local floor = Instance.new("Folder")
floor.Name = name
floor:SetAttribute("MinePerimeter", true)

-- Meet the plots edge to edge and extend beneath the canyon meshes.
local half = core.Foundation.Size.X / 2
local outer = 640
local width = outer - half
local center = half + width / 2
local top = sand.Position.Y + sand.Size.Y / 2
local function strip(label, x, z, sx, sz)
    local slab = Instance.new("Part")
    slab.Name = label
    slab.Anchored = true
    slab.CanCollide = false
    slab.CanTouch = false
    slab.CanQuery = false
    slab.CastShadow = false
    slab.Material = sand.Material
    slab.MaterialVariant = sand.MaterialVariant
    slab.Color = sand.Color
    slab.Size = Vector3.new(sx, 12, sz)
    slab.Position = Vector3.new(x, top - 6, z)
    slab.Parent = floor
end
strip("North", 0, -center, outer*2, width)
strip("South", 0, center, outer*2, width)
strip("West", -center, 0, width, half*2)
strip("East", center, 0, width, half*2)
if old then old:Destroy() end
floor.Parent = ridge
