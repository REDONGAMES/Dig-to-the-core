-- Studio command bar, mine Edit mode. Put the imported V1_Iron model
-- (all nine mesh parts) in ServerStorage as V1_Iron before running.
assert(game.PlaceId == 101836088541822 and game.GameId == 10785962084)
assert(not game:GetService("RunService"):IsRunning(), "Stop Play first")
local source = assert(game.ServerStorage:FindFirstChild("V1_Iron"), "Missing ServerStorage.V1_Iron")
assert(source:IsA("Model"), "V1_Iron must be a Model")
local core = workspace.Core52
local name = "VerticalExcavator1"
local planned = {}
local length = 18.5
local inset = 10.5

local function mesh(model, suffix)
    for _, part in model:GetDescendants() do
        if part:IsA("MeshPart") and part.Name:lower():find(suffix, 1, true) then
            return part
        end
    end
    error("Missing V1_Iron component: " .. suffix)
end

local function prepare(plot)
    local old = plot:FindFirstChild(name)
    assert(not old or old:GetAttribute("DTCModel") == "V1_Iron", "Unexpected model at " .. plot.Name)
    local land = plot:FindFirstChild("Dune sand") or plot.Gravel
    local center = plot.DigSite.Position
    local away = center - plot.Arm.Position
    local corner = land.Position + Vector3.new(
        math.sign(away.X) * (land.Size.X/2 - inset), 0,
        math.sign(away.Z) * (land.Size.Z/2 - inset))
    local forward = ((center - corner) * Vector3.new(1,0,1)).Unit
    local ray = RaycastParams.new()
    ray.FilterType = Enum.RaycastFilterType.Include
    ray.FilterDescendantsInstances = {land}
    local ground = assert(workspace:Raycast(corner + Vector3.yAxis*30, -Vector3.yAxis*60, ray))
    local model = source:Clone()
    model.Name = name
    model:SetAttribute("DTCModel","V1_Iron")
    local body = mesh(model,"body")
    local shaft = mesh(model,"shaft")
    local bit = mesh(model,"bit")
    local motor = mesh(model,"motor")
    local count = 0
    for _, part in model:GetDescendants() do
        assert(not part:IsA("LuaSourceContainer"), "Use the geometry-only GLB")
        if part:IsA("MeshPart") then
            count += 1
            part.Anchored = true
            part.CanTouch = false
            part.CanCollide = part == body
            part.CanQuery = part == body
        end
    end
    assert(count == 9, "Expected all nine V1_Iron meshes")
    -- Infer source axes from the actual geometry, independent of import yaw.
    local span = math.max(body.Size.X,body.Size.Y,body.Size.Z)
    model:ScaleTo(model:GetScale() * length / span)
    local up = (mesh(model,"ring10").Position - mesh(model,"ring50").Position).Unit
    local front = body.CFrame.RightVector
    if body.Size.Z > body.Size.X then front = body.CFrame.ZVector end
    if front:Dot(shaft.Position - motor.Position) < 0 then front = -front end
    assert(math.abs(front:Dot(up)) < .01, "Check imported axes")
    -- In the source GLB the body base is at Y=0 and the drill bit extends
    -- below it. Align the base, not the tip, to the surface of the sand.
    local scale = length / 10.42809677
    local base = shaft.Position - up * ((shaft.Position-body.Position):Dot(up) + body.Size.Y/2) - front * (4.586 * scale)
    local from = CFrame.lookAlong(base,front,up)
    local to = CFrame.lookAlong(ground.Position,forward)
    model:PivotTo(to * from:Inverse() * model:GetPivot())
    assert((shaft.Position-motor.Position):Dot(forward)>0 and bit.Position.Y<ground.Position.Y)
    table.insert(planned,{plot=plot,old=old,model=model})
end

for _, id in {"PlotA","PlotB","PlotC","PlotD"} do prepare(core[id]) end
for _, item in planned do
    if item.old then item.old:Destroy() end
    item.model.Parent = item.plot
end
game:GetService("ChangeHistoryService"):SetWaypoint("Place V1 iron drills facing plot centers")
