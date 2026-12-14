-- Run in the mine Studio command bar in Edit mode after importing TitanV1.glb.
assert(game.PlaceId == 101836088541822 and game.GameId == 10785962084)
assert(not game:GetService("RunService"):IsRunning(), "Stop Play first")
local storage = game.ServerStorage
local source = assert(storage:FindFirstChild("TitanV1") or workspace:FindFirstChild("TitanV1"))
local flat = Vector3.new(1,0,1)
local planned = {}
local name = "VerticalExcavator1"
local reach = 129
for _,id in {"PlotA","PlotB","PlotC","PlotD"} do
    local plot = workspace.Core52[id]
    local old = plot:FindFirstChild(name)
    assert(not old or table.find({"V1_Iron","TitanV1"},old:GetAttribute("DTCModel")))
    local center = plot.DigSite.Position
    local forward = ((plot.Arm.Position-center)*flat).Unit
    local land = plot:FindFirstChild("Dune sand") or plot.Gravel
    local ground = land.Position.Y + land.Size.Y/2
    local model = source:Clone()
    model.Name = name
    model:SetAttribute("DTCModel","TitanV1")
    local foot = model:FindFirstChild("Titan_Foot",true)
    local shaft = model:FindFirstChild("Titan_Shaft",true)
    local bit = model:FindFirstChild("Titan_Bit",true)
    local axis = (shaft.Position-model:FindFirstChild("Titan_Hub",true).Position)*flat
    model:ScaleTo(model:GetScale()*reach/axis.Magnitude)
    local origin = shaft.Position*flat + Vector3.yAxis*(foot.Position.Y-foot.Size.Y/2)
    local target = center*flat + Vector3.yAxis*ground
    model:PivotTo(CFrame.lookAlong(target,forward)*CFrame.lookAlong(origin,axis.Unit):Inverse()*model:GetPivot())
    assert(((bit.Position-center)*flat).Magnitude < .01)
    assert(math.abs(bit.Position.Y-bit.Size.Y/2-ground+.12*reach/135)<.01)
    local count = 0
    for _, part in model:GetDescendants() do
        assert(not part:IsA("LuaSourceContainer"))
        if part:IsA("BasePart") then
            assert(part:IsA("MeshPart") and part.MeshId ~= "")
            part.Anchored = true
            part.CanTouch = false
            part.CanCollide = part == foot or part == model:FindFirstChild("Titan_Tower",true) or part == model:FindFirstChild("Titan_Motor",true)
            part.CanQuery = part.CanCollide
            count += 1
        end
    end
    assert(count == 8)
    table.insert(planned,{plot=plot,old=old,model=model})
end

-- Keep only intersecting scenery out of the world, with a per-plot backup.
local function folder(parent, key)
    local f = parent:FindFirstChild(key)
    if not f then
        f = Instance.new("Folder")
        f.Name = key
        f.Parent = parent
    end
    return f
end
local function clearFootprint(plot, model)
    local palms = plot:FindFirstChild("Palms")
    local plants = plot:FindFirstChild("Desert planting")
    local overlaps = {}
    for _, part in model:GetDescendants() do
        if part:IsA("MeshPart") then
            for _, hit in workspace:GetPartsInPart(part) do
                if hit.Parent == plot.Perimeter then
                    overlaps[hit] = "Perimeter"
                elseif plants and hit.Parent == plants then
                    overlaps[hit] = plants.Name
                elseif palms and hit.Parent.Parent == palms then
                    overlaps[hit.Parent] = palms.Name
                end
            end
        end
    end
    for item, group in overlaps do
        local backup = folder(game.ServerStorage, "V1SceneryBackup")
        item.Parent = folder(folder(backup, plot.Name), group)
    end
end

source.Parent = storage
for _, item in planned do
    if item.old then item.old:Destroy() end
    item.model.Parent = item.plot
    clearFootprint(item.plot, item.model)
end
game:GetService("ChangeHistoryService"):SetWaypoint("Install TitanV1 drills on all plots")
