-- Run in the mine's Studio command bar in Edit mode.
assert(game.PlaceId == 101836088541822 and game.GameId == 10785962084)
assert(not game:GetService("RunService"):IsRunning())
local cabinets = workspace.Core52.Plaza["Open Pet Gacha"]
local moving = {Body=true, Light=true, Glass=true, Bubble=true, ["Cabinet collider"]=true}
local parts, frames = {}, {}
for _, cabinet in cabinets:GetChildren() do
    local collider = cabinet["Cabinet collider"]
    local pos = collider.Position
    -- Local +Z on the collider points toward the dispenser.
    local front = collider.CFrame.ZVector
    local outward = Vector3.new(pos.X, 0, pos.Z).Unit
    local yaw = math.atan2(front:Cross(outward).Y, front:Dot(outward))
    if math.abs(yaw) > 0.00001 then
        local pivot = CFrame.new(pos)
        local rotation = pivot * CFrame.Angles(0, yaw, 0) * pivot:Inverse()
        for _, part in cabinet:GetChildren() do
            if moving[part.Name] then
                assert(part:IsA("BasePart") and part.Anchored)
                table.insert(parts, part)
                table.insert(frames, rotation * part.CFrame)
            end
        end
    end
end
if #parts > 0 then
    workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
end
