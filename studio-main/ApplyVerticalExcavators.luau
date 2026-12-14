-- Studio command bar, mine Edit mode. Put the imported V1_Iron model
-- (all nine mesh parts) in ServerStorage as V1_Iron before running.
assert(game.PlaceId == 101836088541822 and game.GameId == 10785962084)
assert(not game:GetService("RunService"):IsRunning(), "Stop Play first")
local source = assert(game.ServerStorage:FindFirstChild("V1_Iron"), "Missing ServerStorage.V1_Iron")
assert(source:IsA("Model"), "V1_Iron must be a Model")
local core = workspace.Core52
local name = "VerticalExcavator1"
local planned = {}
local length = 73
local inset = 31

local function mesh(model, suffix)
    for _, part in model:GetDescendants() do
        if part:IsA("MeshPart") and part.Name:lower():find(suffix, 1, true) then
            return part
        end
    end
    error("Missing V1_Iron component: " .. suffix)
end

-- A raised lattice boom carries the original drill assembly to the plot axis.
local function extend(model, origin, forward, distance, scale)
    local frame = CFrame.fromMatrix(origin,forward,Vector3.yAxis)
    local steel,paint,trim = "374455","C36B2D","F3B44A"
    local boom = Instance.new("Model")
    boom.Name = "CenterBoom"
    boom.Parent = model
    local function block(label,cf,size,color,shape)
        local p = Instance.new("Part")
        p.Name = label
        p.Anchored = true
        p.CanCollide = false
        p.CanTouch = false
        p.CanQuery = false
        p.Material = Enum.Material.Metal
        p.Color = Color3.fromHex(color)
        p.Shape = shape or Enum.PartType.Block
        p.Size = size
        p.CFrame = frame * cf
        p.Parent = boom
    end
    local V = Vector3.new
    local function beam(a,b,w,h,color)
        block("Girder",CFrame.lookAt((a+b)/2,b),V(w,h,(b-a).Magnitude+.15),color)
    end
    local body, motor = mesh(model,"body"), mesh(model,"motor")
    local shaft = mesh(model,"shaft")
    local bit = mesh(model,"bit")
    local lift = origin.Y - .15 - (bit.Position.Y-bit.Size.Y/2)
    for _,part in model:GetDescendants() do
        if part:IsA("MeshPart") and part~=body and part~=motor then
            local pos = origin+forward*distance+Vector3.yAxis*(part.Position.Y+lift-origin.Y)
            part.CFrame = part.CFrame.Rotation + pos
        end
    end
    local endY = shaft.Position.Y+shaft.Size.Y/2-origin.Y
    local start = V(5.9*scale,5.15*scale,0)
    local finish = V(distance,endY+2,0)
    local function point(i,y,z)
        return start:Lerp(finish,i/8)+V(0,y,z)
    end
    for _,side in {-3.15,3.15} do
        for _,y in {-3,3} do
            beam(point(0,y,side),point(8,y,side),1.05,1.45,paint)
        end
        for i=0,7 do
            local y=if i%2==0 then -3 else 3
            beam(point(i,y,side),point(i+1,-y,side),.72,.78,steel)
        end
    end
    for i=0,8 do
        beam(point(i,3,3.15),point(i,3,-3.15),.9,1,steel)
        beam(point(i,-3,3.15),point(i,-3,-3.15),.9,1,steel)
    end
    for _,spec in {{1,7,11,steel},{4,3.6,12,paint},{6.1,.75,12.3,trim},{-2.8,1.2,9,trim}} do
        block("Drive head",CFrame.new(distance,endY+spec[1],0)*CFrame.Angles(0,0,math.pi/2),
            V(spec[2],spec[3],spec[3]),spec[4],Enum.PartType.Cylinder)
    end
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
    local base = shaft.Position - up * ((shaft.Position-body.Position):Dot(up) + body.Size.Y/2)
    local from = CFrame.lookAlong(base,front,up)
    local to = CFrame.lookAlong(ground.Position + forward * (6.02 * scale),forward)
    model:PivotTo(to * from:Inverse() * model:GetPivot())
    local origin = ground.Position
    local distance = ((center-origin)*Vector3.new(1,0,1)).Magnitude
    extend(model,origin,forward,distance,scale)
    assert(((shaft.Position-center)*Vector3.new(1,0,1)).Magnitude<.01)
    assert(math.abs(bit.Position.Y-bit.Size.Y/2-ground.Position.Y+.15)<.01)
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
                if plants and hit.Parent == plants then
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

for _, id in {"PlotA","PlotB","PlotC","PlotD"} do prepare(core[id]) end
for _, item in planned do
    if item.old then item.old:Destroy() end
    item.model.Parent = item.plot
    clearFootprint(item.plot, item.model)
end
game:GetService("ChangeHistoryService"):SetWaypoint("Center giant V1 drills on all plots")
