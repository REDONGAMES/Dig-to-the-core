-- Run in lobby Edit after ApplyPortalClearance and reward placement.
assert(game.PlaceId == 85006610134536 and not game:GetService("RunService"):IsRunning())
local a = workspace.Aurum
local V = Vector3.new
local crags = a.Canyon.TunnelCrags.TunnelCrags_Base0
local original = crags:GetAttribute("BeforePortalClearance")
assert(original and (crags.Position - original.Position + V(0,0,30)).Magnitude < .01)
local hulls = 0
for _, p in a.RockHulls:GetChildren() do
    if p.Name:match("^TunnelCrags_%d+_%d+$") and p.CanCollide then hulls += 1 end
end
assert(hulls == 39)
local stale = {}
for _, p in a.Collisions:GetChildren() do
    if p.Name ~= "Block" then continue end
    local x,y,z = math.abs(p.Position.X),p.Position.Y,p.Position.Z
    if (p.Size == V(14,10,10) and y == 6 and x >= 33 and x <= 63 and z < -110)
        or (p.Size == V(16,13,13) and y == 7 and x >= 136 and z < -90) then
        table.insert(stale,p)
    end
end
-- Some edit snapshots already omit the old boxes.
assert(#stale <= 26, #stale)
local folder = Instance.new("Folder")
folder.Name = "LobbyPropCollision"
local function post(name,x,z,bottom,top,diameter)
    local p = Instance.new("Part")
    p.Name = name
    p.Shape = Enum.PartType.Cylinder
    p.Size = V(top-bottom,diameter,diameter)
    p.CFrame = CFrame.new(x,(top+bottom)/2,z)*CFrame.Angles(0,0,math.pi/2)
    p.Anchored = true
    p.Transparency = 1
    p.CastShadow = false
    p.CanTouch = false
    p.CanCollide = true
    p.Parent = folder
end
for _, p in a.Rewards.Calendar:GetChildren() do
    if p.Name == "DailyLamp" then
        post("CalendarLamp",p.Position.X,p.Position.Z,p.Position.Y-p.Size.Y/2,p.Position.Y+p.Size.Y/2,p.Size.X)
    end
end
assert(#folder:GetChildren() == 2)
-- Short stone lights are baked into the shop and hall floor meshes.
for _, sign in {-1,1} do
    for _, x in {95.9,134.1} do
        post("ShopLight",x,sign*26.5,2.45,6,2.45)
    end
    for _, x in {-92,-134} do
        post("HallLight",x,sign*29.1,2.4,6,2.45)
    end
    post("MeridianTrim",sign*19.75,0,.35,2.4,2.45)
    post("MeridianTrim",0,sign*19.75,.35,2.4,2.45)
end
local previous = a:FindFirstChild(folder.Name)
if previous then previous:Destroy() end
folder.Parent = a
for _, p in stale do
    p.CanCollide = false
    p.CanTouch = false
    p.CanQuery = false
end
game:GetService("ChangeHistoryService"):SetWaypoint("Align lobby prop and canyon collision")
return {disabled=#stale, guards=#folder:GetChildren(), rockHulls=hulls}
