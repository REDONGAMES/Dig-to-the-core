-- Neutral bounce light on a fixed world grid in the solid inner core.
-- Stream distant lights out without moving light sources or changing Lighting.
local player=game.Players.LocalPlayer
local scale=require(game.ReplicatedStorage:WaitForChild("MineScale"))
local strata=require(game.ReplicatedStorage:WaitForChild("MineSimple14"))
local top=strata[13].top
local bottom=scale.Studs
local step,range=32,38
local lights={}
local function clear()
    for pos,part in lights do part:Destroy() lights[pos]=nil end
end
local function create(pos)
    local part=Instance.new("Attachment")
    part.Name="InnerCoreBounce"
    part.Parent=workspace.Terrain
    part.WorldPosition=pos
    local light=Instance.new("PointLight")
    light.Color=Color3.fromRGB(255,255,255)
    light.Brightness=.27
    light.Shadows=false
    light.Range=range
    light.Parent=part
    lights[pos]=part
end
local function update(pos,center)
    if not pos or not center or -pos.Y<top or -pos.Y>bottom+8 then clear() return end
    local origin=Vector3.new(center.X,-top-range,center.Z)
    local idx=((pos-origin)/step+Vector3.one*.5):Floor()
    local keep={}
    for x=math.max(-2,idx.X-2),math.min(2,idx.X+2) do
        for z=math.max(-2,idx.Z-2),math.min(2,idx.Z+2) do
            for y=math.max(0,-idx.Y-2),-idx.Y+2 do
                local point=origin+Vector3.new(x,-y,z)*step
                if -point.Y<=bottom+step and (point-pos).Magnitude<=74 then
                    keep[point]=true
                    if not lights[point] then create(point) end
                end
            end
        end
    end
    for point,part in lights do
        if not keep[point] then part:Destroy() lights[point]=nil end
    end
end
script.Destroying:Connect(clear)
local core=workspace:WaitForChild("Core52")
while script.Parent do
    local ch=player.Character
    local root=ch and ch:FindFirstChild("HumanoidRootPart")
    local plot=core:FindFirstChild(player:GetAttribute("Site") or "")
    local pad=plot and plot:FindFirstChild("DigSite")
    update(root and root.Position,pad and pad.Position)
    task.wait(.22)
end
