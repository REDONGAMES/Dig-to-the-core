-- Run in Team Create Edit after ApplyRelicGallery and importing DTC_Relics10.glb
-- as DTC_Relics10 with the default axes. Keep the original assembly for reuse.
assert(game.PlaceId == 101836088541822 and not game:GetService("RunService"):IsRunning())
local storage = game:GetService("ServerStorage")
local source = storage:FindFirstChild("DTC_Relics10") or workspace.DTC_Relics10
local names = {"Tyrannosaurus","UFO","DavyJonesShip","DieselCar","PoseidonTrident",
    "NoahsArk","TrojanHorse","Megalodon","PharaohTomb","TimeMachine"}
local widths = {14,11,13,12,11,13,11,14,9,10}
local counts = {2,2,2,2,1,2,1,1,2,3}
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
        local plate = plot.RelicGallery[string.format("Pedestal%02d",i)]
        local pos = plate.Display.RelicMount.WorldPosition
        assert(plate:GetAttribute("RelicSlot")==i)
        local model = Instance.new("Model")
        model.Name = string.format("%02d_%s",i,name)
        model:SetAttribute("RelicSlot",i)
        model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
        for j=1,counts[i] do
            local p = parts[string.format("R%02d%s",i,string.char(64+j))]:Clone()
            p.Anchored = true
            p.CanCollide = false
            p.CanTouch = false
            p.CanQuery = false
            p.Parent = model
        end
        model.WorldPivot = CFrame.new(model:GetChildren()[1].Position)
        local size = model:GetExtentsSize()
        local scale = 1.15 * math.min(widths[i]/math.max(size.X,size.Z),13/size.Y)
        assert(math.max(size.X,size.Z)*scale < 17, name)
        model:ScaleTo(scale)
        local cf,extent = model:GetBoundingBox()
        local bottom = cf.Position - Vector3.yAxis*extent.Y/2
        local yaw = if pos.Z>0 then math.pi else 0
        model:PivotTo(CFrame.new(pos)*CFrame.Angles(0,yaw,0)*CFrame.new(-bottom)*model:GetPivot())
        model.Parent = folder
    end
    staged[plot] = {old=old,folder=folder}
end

source.Parent = storage
for plot,item in staged do
    if item.old then item.old:Destroy() end
    item.folder.Parent = plot
end
game:GetService("ChangeHistoryService"):SetWaypoint("Display all ten relics at each plot")
