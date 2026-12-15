-- Continuous backing behind the uneven sandstone, outside both 11-stud belt lanes.
assert(game.PlaceId==101836088541822 and not game:GetService("RunService"):IsRunning())
local core=workspace.Core52
local guards=Instance.new("Folder")
guards.Name="TransitRockBacking"
local function wall(frame,x,z,w,d,h)
    local p=Instance.new("Part")
    p.Name="TunnelBacking"
    p.Size=Vector3.new(w,h+2,d)
    p.CFrame=frame*CFrame.new(x,h/2-1,z)
    p.Transparency=1
    p.Anchored=true
    p.CanCollide=true
    p.CanQuery=true
    p.CanTouch=false
    p.CastShadow=false
    p.Parent=guards
end
for _,side in core["Oasis Transit"]:GetChildren() do
    local frame=side.Sandstone.CFrame.Rotation
    for _,sign in {-1,1} do
        wall(frame,sign*30,339,11,21,13)
        wall(frame,sign*59,339,48,20,10)
        wall(frame,sign*84,338,5,19,7)
    end
    wall(frame,0,341,20,16,13)
end
assert(#guards:GetChildren()==28)
local old=core:FindFirstChild(guards.Name)
if old then old:Destroy() end
guards.Parent=core
game:GetService("ChangeHistoryService"):SetWaypoint("Back transit tunnel rocks")
return #guards:GetChildren()
