-- Run in lobby Edit after importing AurumFountain.glb with default axes.
assert(game.PlaceId==85006610134536 and game.GameId==10786765218)
assert(not game:GetService("RunService"):IsRunning())
local storage = game:GetService("ServerStorage")
local lobby = workspace.Aurum
local source = storage:FindFirstChild("AurumFountain") or workspace.AurumFountain
local previous = lobby:FindFirstChild("RoyalFountain")
assert(not previous or previous:GetAttribute("CrownPeriod"))
local backup = storage:FindFirstChild("OriginalLobbyFountain")
local base = if backup then backup.FountainBase0 else lobby.Landmarks.FountainBase0
local origin = base.Position - Vector3.yAxis*base.Size.Y/2
local palette = {
    BasinAzure0="16BCF1", BasinAqua0="66EBFF", BasinFoam0="D6FFFF",
    BasinCrystal0="2693FF", BasinTurquoise0="0FD3BC", BasinVanilla0="FFF1D0",
    BasinMidnight0="192A56", BasinSunlit0="FFDB65", BasinHoney0="FFB639",
    CrownMidnight0="172457", CrownHoney0="FFB634", CrownSunlit0="FFDF74", CrownCrystal0="2588FF",
}
local model = Instance.new("Model")
model.Name = "RoyalFountain"
model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
model:SetAttribute("CrownPeriod",12)
local crown = Instance.new("Model")
crown.Name = "Crown"
crown.Parent = model
for _,p in source:GetDescendants() do
    if not p:IsA("MeshPart") then continue end
    local hex = assert(palette[p.Name],p.Name)
    palette[p.Name] = nil
    local mesh = p:Clone()
    mesh.Anchored = true
    mesh.CanCollide,mesh.CanTouch,mesh.CanQuery = false,false,false
    mesh.Color = Color3.fromHex(hex)
    mesh.Material = if p.Name=="BasinFoam0" or p.Name=="BasinAqua0" then Enum.Material.Neon else Enum.Material.SmoothPlastic
    mesh.Parent = if p.Name:match("^Crown") then crown else model
end
assert(not next(palette),"Incomplete fountain import")
local center = model.BasinHoney0.Position
model.WorldPivot = CFrame.new(center)
model:ScaleTo(base.Size.X/model.BasinHoney0.Size.X)
local bottom = model.BasinMidnight0.Position-Vector3.yAxis*model.BasinMidnight0.Size.Y/2
model:PivotTo(CFrame.new(origin)*CFrame.Angles(0,-math.pi/2,0)*CFrame.new(-bottom)*model:GetPivot())
local pivot = crown:GetBoundingBox()
crown.WorldPivot = CFrame.new(origin.X,pivot.Y,origin.Z)
local function cylinder(name,diameter,lo,hi)
    local p = Instance.new("Part")
    p.Name = name
    p.Shape = Enum.PartType.Cylinder
    p.Size = Vector3.new(hi-lo,diameter,diameter)
    p.CFrame = CFrame.new(origin+Vector3.yAxis*(lo+hi)/2)*CFrame.Angles(0,0,math.pi/2)
    p.Transparency,p.Anchored,p.CanTouch = 1,true,false
    p.Parent = model
end
cylinder("Pool",24.85,0,2.63)
cylinder("Column",5.95,2.63,6.7)
cylinder("Bowl",10.85,6.7,8)
local scripts = game.StarterPlayer.StarterPlayerScripts
local spin = scripts:FindFirstChild("LobbyCrownSpin") or Instance.new("LocalScript")
assert(spin:IsA("LocalScript"))
spin.Name = "LobbyCrownSpin"
spin.Source = [==[local fountain = workspace:WaitForChild("Aurum"):WaitForChild("RoyalFountain")
local crown = fountain:WaitForChild("Crown")
local center = crown:GetPivot()
local period = fountain:GetAttribute("CrownPeriod")
game:GetService("RunService").PreRender:Connect(function()
    local phase = workspace:GetServerTimeNow() % period / period
    crown:PivotTo(center * CFrame.Angles(0,phase*2*math.pi,0))
end)
]==]
if not backup then
    local parts = {base,lobby.Hall.Pantheon.Pantheon_Water0,lobby.Hall.Pantheon.Pantheon_Metal2}
    for _,name in {"CoinRelief","CoinCrest","UpperBowl","LowerBowl","GoldCoin","Basin","Stem"} do
        table.insert(parts,lobby.LobbySolids14[name])
    end
    for _,parent in {lobby.Collisions,lobby.Landmarks.BuildingCollision} do
        for _,p in parent:GetChildren() do
            if p:IsA("Part") and p.Shape==Enum.PartType.Cylinder
                and (p.Name=="Block" or p.Name=="Step")
                and (p.Position-origin).Magnitude<8 and math.abs(p.Position.X-origin.X)<.01
                and math.abs(p.Position.Z-origin.Z)<.01 then table.insert(parts,p) end
        end
    end
    assert(#parts==12,"Review original collision layout")
    backup = Instance.new("Folder")
    backup.Name = "OriginalLobbyFountain"
    backup.Parent = storage
    for _,p in parts do
        p:SetAttribute("OriginalParent",p.Parent:GetFullName())
        p.Parent = backup
    end
end
source.Parent = storage
if previous then previous:Destroy() end
model.Parent = lobby
spin.Parent = scripts
game:GetService("ChangeHistoryService"):SetWaypoint("Replace lobby fountain and float rotating crown")
