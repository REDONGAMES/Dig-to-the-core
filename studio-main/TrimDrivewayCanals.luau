-- Run after ApplyPlazaCanals in the main place, in Edit mode.
assert(game.PlaceId == 101836088541822 and game.GameId == 10785962084)
assert(not game:GetService("RunService"):IsRunning())
local water = workspace.Core52.Waterways
local history = game:GetService("ChangeHistoryService")
local terrain = workspace.Terrain
local V = Vector3
local plans = {}
-- At lateral distance 61 the diagonal road ends at radius 130.9.
-- Start the water at the next voxel boundary with clearance for the end cap.
local trim = 136-88
for _,key in {"0_R","1_L","2_L","3_R"} do
    local m = water["Brook_"..key]["Plaza spillway"]
    local bed = m.Bed
    local axis = V.new(math.sign(bed.Position.X),0,0)
    if bed.Size.Z > bed.Size.X then axis = V.new(0,0,math.sign(bed.Position.Z)) end
    local across = V.new(axis.Z,0,axis.X):Abs()
    local lateral = bed.Position:Dot(across)
    assert(bed.Size:Dot(axis:Abs())==236 and math.abs(lateral)==72)
    local center = axis*112 + across*lateral - Vector3.yAxis*2
    local half = axis:Abs()*24 + across*8 + Vector3.yAxis*2
    local box = Region3.new(center-half,center+half)
    local cells = terrain:ReadVoxels(box,4)
    for _,column in ipairs(cells) do
        for _,material in ipairs(column[1]) do assert(material==Enum.Material.Water) end
    end
    local lawn = m.Bank:Clone()
    lawn.Size = axis:Abs()*trim + across*22 + Vector3.yAxis*3.84
    lawn.Position = axis*111.5 + across*lateral - Vector3.yAxis*1.56
    local shorten,move,remove = {},{},{}
    for _,p in m:GetChildren() do
        local r = p.Position:Dot(axis)
        if p.Name=="Bed" or p.Name=="Retaining wall" or p.Name=="Recess" then
            table.insert(shorten,p)
        elseif p.Name~="Bank" and r<135 then
            if r<93 then
                table.insert(move,p)
            else
                table.insert(remove,p)
            end
        end
    end
    assert(#shorten==5 and #move==24 and #remove==16)
    table.insert(plans,function()
        terrain:FillRegion(box,4,Enum.Material.Air)
        for _,p in shorten do
            p.Size -= axis:Abs()*trim
            p.Position += axis*(trim/2)
        end
        for _,p in move do p.Position += axis*trim end
        for _,p in remove do p:Destroy() end
        -- Refit the first coping slab to the new end wall.
        for _,p in m:GetChildren() do
            if p.Name=="Precast coping" and p.Position:Dot(axis)<144 then
                p.Size -= axis:Abs()*0.8
                p.Position += axis*0.4
            end
        end
        lawn.Parent = m
    end)
end
history:SetWaypoint("Before driveway clearance")
for _,apply in plans do apply() end
history:SetWaypoint("Clear four diagonal driveways")
