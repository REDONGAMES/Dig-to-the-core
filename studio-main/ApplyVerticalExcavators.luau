-- Run in the mine Studio command bar in Edit mode after importing Basic_Iron.glb.
assert(game.PlaceId == 101836088541822 and game.GameId == 10785962084)
assert(not game:GetService("RunService"):IsRunning(), "Stop Play first")
local storage = game.ServerStorage
local source = assert(storage:FindFirstChild("Basic_Iron") or workspace:FindFirstChild("Basic_Iron"))
local flat = Vector3.new(1,0,1)
local planned = {}
local name = "VerticalExcavator1"
local offset = 56 -- Level one, mirrored from the center towards the outer corner.
for _,id in {"PlotA","PlotB","PlotC","PlotD"} do
    local plot = workspace.Core52[id]
    local old = plot:FindFirstChild(name)
    assert(not old or table.find({"V1_Iron","TitanV1","Basic_Iron"},old:GetAttribute("DTCModel")))
    local center = plot.DigSite.Position
    local corner = Vector3.new(math.sign(center.X),0,math.sign(center.Z))
    local forward = -corner.Unit
    local land = plot:FindFirstChild("Dune sand") or plot.Gravel
    local ground = land.Position.Y + land.Size.Y/2
    local model = source:Clone()
    model.Name = name
    model:SetAttribute("DTCModel","Basic_Iron")
    local foot = model:FindFirstChild("Skid",true)
    local shaft = model:FindFirstChild("Chuck",true)
    local bit = model:FindFirstChild("Auger",true)
    local axis = (shaft.Position-model:FindFirstChild("Stand",true).Position)*flat
    model:ScaleTo(model:GetScale()*16/bit.Size.X)
    local origin = shaft.Position*flat + Vector3.yAxis*(foot.Position.Y-foot.Size.Y/2)
    local target = center*flat + corner*offset + Vector3.yAxis*ground
    model:PivotTo(CFrame.lookAlong(target,forward)*CFrame.lookAlong(origin,axis.Unit):Inverse()*model:GetPivot())
    -- Move the chassis out over solid sand. Keep both the auger axis and
    -- rear crank attachment fixed to their respective ends of the longer beam.
    local shift=corner*9.6
    local beam=model:FindFirstChild("WalkingBeam",true)
    local rear=shaft.Position-forward*(8.11*foot.Size.X/7.04)
    local reach=(shaft.Position-rear).Magnitude
    local ratio=1+shift.Magnitude/reach
    local rearToCenter=(beam.Position-rear):Dot(forward)
    beam.Size=Vector3.new(beam.Size.X*ratio,beam.Size.Y,beam.Size.Z)
    beam.CFrame+=shift+forward*(rearToCenter*(ratio-1))
    for _,part in model:GetDescendants() do
        if part:IsA("MeshPart") and part~=bit and part~=shaft and part~=beam then
            part.CFrame+=shift
        end
    end
    local clearance=(foot.Position-center):Dot(corner.Unit)-foot.Size.X/2-75*math.sqrt(2)
    assert(clearance>1,"Rig platform overlaps the dig site")
    assert(((bit.Position-target)*flat).Magnitude < .01)
    assert(math.abs(bit.Position.Y-bit.Size.Y/2-ground)<.4)
    local count = 0
    for _, part in model:GetDescendants() do
        assert(not part:IsA("LuaSourceContainer"))
        if part:IsA("BasePart") then
            assert(part:IsA("MeshPart") and part.MeshId ~= "")
            assert(part.TextureID ~= "")
            part.Anchored = true
            part.CanTouch = false
            part.CanCollide = true
            part.CanQuery = true
            count += 1
        end
    end
    assert(count == 7)
    model:SetAttribute("RigLevel",1)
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
    local backup = storage:FindFirstChild("V1SceneryBackup")
    local saved = backup and backup:FindFirstChild(item.plot.Name)
    local fence = saved and saved:FindFirstChild("Perimeter")
    if fence then
        for _,part in fence:GetChildren() do
            part.Parent = item.plot.Perimeter
        end
    end
    clearFootprint(item.plot, item.model)
end
game:GetService("ChangeHistoryService"):SetWaypoint("Move rig platforms clear of all digging areas")
