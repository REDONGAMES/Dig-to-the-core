-- StarterPlayerScripts/MineTeamDots. Only the local viewer gets these markers.
local players=game:GetService("Players")
local viewer=players.LocalPlayer
local gui=viewer:WaitForChild("PlayerGui")
local dots={}

local function liveRoot(p)
    local ch=p.Character
    local hum=ch and ch:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health>0 and ch.Parent then
        return ch:FindFirstChild("HumanoidRootPart")
    end
end

local function teamId(p)
    return p:GetAttribute("VisitingUserId") or p.UserId
end

local function makeDot(p)
    local marker=Instance.new("BillboardGui")
    marker.Name="MineTeamDot_"..p.UserId
    marker.ResetOnSpawn=false
    marker.AlwaysOnTop=true
    marker.LightInfluence=0
    marker.MaxDistance=25000
    marker.Size=UDim2.fromOffset(14,14)
    marker.StudsOffsetWorldSpace=Vector3.new(0,3.6,0)
    local point=Instance.new("Frame")
    point.Size=UDim2.fromOffset(9,9)
    point.Position=UDim2.fromScale(.5,.5)
    point.AnchorPoint=Vector2.new(.5,.5)
    point.BorderSizePixel=0
    point.BackgroundColor3=Color3.fromRGB(77,255,218)
    Instance.new("UICorner",point).CornerRadius=UDim.new(1,0)
    local outline=Instance.new("UIStroke",point)
    outline.Color=Color3.fromRGB(12,33,46)
    outline.Thickness=1.5
    point.Parent=marker
    return marker
end

local function refresh()
    local site=viewer:GetAttribute("Site")
    local origin=site and viewer:GetAttribute("MineReady") and liveRoot(viewer)
    local visible={}
    if origin then
        for _,p in players:GetPlayers() do
            if p==viewer or not p:GetAttribute("MineReady") or p:GetAttribute("Site")~=site
                or teamId(p)~=teamId(viewer) then continue end
            local root=liveRoot(p)
            if root and (origin.Position.Y<0 or root.Position.Y<0) then
                visible[p]=true
                local marker=dots[p]
                if not marker or marker.Parent~=gui then
                    marker=makeDot(p)
                    dots[p]=marker
                end
                if marker.Adornee~=root then marker.Adornee=root end
                if marker.Parent~=gui then marker.Parent=gui end
            end
        end
    end
    for p,marker in dots do
        if not visible[p] then
            marker:Destroy()
            dots[p]=nil
        end
    end
end

-- The engine tracks each Adornee every frame. Only poll membership and depth.
while gui.Parent do
    refresh()
    task.wait(.15)
end
