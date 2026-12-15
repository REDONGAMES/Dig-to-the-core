-- Run on the Team Create mine in Edit mode. Preserve the original display sockets.
assert(game.PlaceId == 101836088541822 and not game:GetService("RunService"):IsRunning())
local count, diameter, spacing = 10, 17, 18.5
local plots = {}
for _,id in {"PlotA","PlotB","PlotC","PlotD"} do
    local plot = workspace.Core52[id]
    local gallery = plot.RelicGallery
    local center = plot.DigSite.Position
    local template = gallery.Pedestal01
    local plates = {}
    for i=1,count do
        local name = string.format("Pedestal%02d",i)
        local plate = gallery:FindFirstChild(name)
        if not plate then
            assert(i>4, "Original pedestal missing")
            plate = template:Clone()
            plate.Name = name
        end
        assert(plate.Display.RelicMount:IsA("Attachment") and #plate:GetChildren()==28, "Check gallery contents first")
        plates[i] = plate
    end
    table.insert(plots,{gallery=gallery,plates=plates,sx=math.sign(center.X),sz=math.sign(center.Z)})
end

for _,layout in plots do
    local gallery,sx,sz = layout.gallery,layout.sx,layout.sz
    for i,plate in ipairs(layout.plates) do
        local pivot = plate:GetPivot()
        local x = sx*(311.5-(i-1)*spacing)
        local target = Vector3.new(x,pivot.Y,sz*120)
        -- Pedestal pivots have a vertical X axis. Keep that basis and align the mounts.
        local forward = pivot.LookVector
        local yaw = math.atan2(forward.X,forward.Z)
        local turn = CFrame.Angles(0,math.atan2(0,-sz)-yaw,0)
        local width = plate:GetExtentsSize().Y
        if math.abs(width-diameter)>.001 then
            plate:ScaleTo(plate:GetScale()*diameter/width)
        end
        plate:PivotTo(CFrame.new(target)*turn*pivot.Rotation)
        plate:SetAttribute("RelicSlot",i)
        plate.Parent = gallery
    end
    -- Keep the original planting on the fence side of the displays.
    for _,plant in gallery.Parent["Desert planting"]:GetChildren() do
        if plant:IsA("BasePart") then
            local p=plant.Position
            local x,z=sx*p.X,sz*p.Z
            if x>139 and x<325 and z>101 and z<131 then
                local lane=if plant.Name=="Rosette" then 108.0 else 105.9
                plant.Position=Vector3.new(p.X,p.Y,sz*lane)
            end
        end
    end
    gallery:SetAttribute("RelicSlotCount",count)
end
game:GetService("ChangeHistoryService"):SetWaypoint("Expand all four relic galleries to ten pedestals")
