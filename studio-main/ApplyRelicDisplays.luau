-- Run in Team Create Edit after ApplyRelicGallery and importing DTC_Relics10.glb
-- as DTC_Relics10 with the default axes. Keep the original assembly for reuse.
assert(game.PlaceId == 101836088541822 and not game:GetService("RunService"):IsRunning())
local storage = game:GetService("ServerStorage")
local source = storage:FindFirstChild("DTC_Relics10") or workspace.DTC_Relics10
local names = {"Tyrannosaurus","UFO","DavyJonesShip","DieselCar","PoseidonTrident",
    "NoahsArk","TrojanHorse","Megalodon","PharaohTomb","TimeMachine"}
local depthOrder = {"DieselCar","PharaohTomb","DavyJonesShip","PoseidonTrident","TrojanHorse",
    "NoahsArk","Tyrannosaurus","Megalodon","UFO","TimeMachine"}
local widths = {14,11,13,12,11,13,11,14,9,10}
local counts = {2,2,2,2,1,2,1,1,2,3}
-- Indexed by the same slot order as names. Keep the glow local to each exhibit.
local colors = {
    Color3.fromRGB(255,147,49),  -- amber
    Color3.fromRGB(101,255,81),  -- alien green
    Color3.fromRGB(39,240,176),  -- spectral jade
    Color3.fromRGB(255,74,67),   -- tail light red
    Color3.fromRGB(31,201,255),  -- ocean cyan
    Color3.fromRGB(255,168,121), -- peach
    Color3.fromRGB(255,95,177),  -- rose
    Color3.fromRGB(76,120,255),  -- deep blue
    Color3.fromRGB(255,219,46),  -- gold
    Color3.fromRGB(183,99,255),  -- violet
}

local function addAura(model, color)
    local host = model:GetChildren()[1]
    for _,part in model:GetChildren() do
        if part.Size.Magnitude > host.Size.Magnitude then host = part end
    end
    local rim = Instance.new("Highlight")
    rim.Name = "RelicAura"
    rim.DepthMode = Enum.HighlightDepthMode.Occluded
    rim.FillColor = color
    rim.FillTransparency = 0.91
    rim.OutlineColor = color
    rim.OutlineTransparency = 0.24
    rim.Parent = model

    local key = NumberSequenceKeypoint.new
    local stars = Instance.new("ParticleEmitter")
    stars.Name = "RelicStars"
    stars.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    stars.Color = ColorSequence.new(color, color:Lerp(Color3.new(1,1,1),0.55))
    stars.LightEmission = 0.6
    stars.LightInfluence = 0
    stars.Brightness = 2
    stars.Rate = 8
    stars.Lifetime = NumberRange.new(1.2,2.1)
    stars.Speed = NumberRange.new(1.2,2.4)
    stars.SpreadAngle = Vector2.new(12,12)
    stars.Rotation = NumberRange.new(-30,30)
    stars.RotSpeed = NumberRange.new(-45,45)
    stars.Size = NumberSequence.new({key(0,0),key(0.3,1.15),key(0.55,0.35),key(0.74,0.85),key(1,0)})
    stars.Transparency = NumberSequence.new({key(0,1),key(0.22,0.05),key(0.7,0.15),key(1,1)})
    stars.Parent = host
end

local parts = {}
for _,p in source:GetDescendants() do
    if p:IsA("MeshPart") then
        assert(not parts[p.Name] and p.MeshId ~= "",p.Name)
        parts[p.Name] = p
    end
end

local staged = {}
for _,id in {"PlotA","PlotB","PlotC","PlotD"} do
    local plot = workspace.Core52[id]
    local old = plot:FindFirstChild("RelicDisplays")
    assert(not old or old:GetAttribute("DisplaySource")==source.Name)
    local folder = Instance.new("Folder")
    folder.Name = "RelicDisplays"
    folder:SetAttribute("DisplaySource",source.Name)
    for i,name in names do
        local slot = assert(table.find(depthOrder,name))
        local plate = plot.RelicGallery[string.format("Pedestal%02d",slot)]
        local pos = plate.Display.RelicMount.WorldPosition
        assert(plate:GetAttribute("RelicSlot")==slot)
        local model = Instance.new("Model")
        model.Name = string.format("%02d_%s",slot,name)
        model:SetAttribute("RelicSlot",slot)
        model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
        for j=1,counts[i] do
            local p = parts[string.format("R%02d%s",i,string.char(64+j))]:Clone()
            p.Anchored = true
            p.CanCollide = true
            p.CanTouch = false
            p.CanQuery = true
            p.Parent = model
        end
        model.WorldPivot = CFrame.new(model:GetChildren()[1].Position)
        local size = model:GetExtentsSize()
        -- The fossil's head and tail can extend beyond the rim, leaving clearance to both neighbors.
        local span = math.max(size.X,size.Z)
        local scale = if name == "Tyrannosaurus" then 19/size.X
            else math.min(1.265*widths[i]/span, 16.445/size.Y, 16.9/span)
        assert(span*scale <= (if name == "Tyrannosaurus" then 19.01 else 17), name)
        model:ScaleTo(scale)
        local cf,extent = model:GetBoundingBox()
        local bottom = cf.Position - Vector3.yAxis*extent.Y/2
        local yaw = if pos.Z>0 then math.pi else 0
        model:PivotTo(CFrame.new(pos)*CFrame.Angles(0,yaw,0)*CFrame.new(-bottom)*model:GetPivot())
        addAura(model,colors[i])
        model.Parent = folder
    end
    staged[plot] = {old=old,folder=folder}
end

source.Parent = storage
for plot,item in staged do
    if item.old then item.old:Destroy() end
    item.folder.Parent = plot
end
game:GetService("ChangeHistoryService"):SetWaypoint("Enlarge relics and add colored auras")
