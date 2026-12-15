-- Run once in Studio Edit mode on the Oasis main map.
assert(game.PlaceId == 101836088541822 and game.GameId == 10785962084)
assert(not game:GetService("RunService"):IsRunning())
local core = workspace.Core52
local water = core.Waterways
local terrain = workspace.Terrain
local V = Vector3.new
local M = Enum.Material
local rgb = Color3.fromRGB
local concrete, cap, steel = rgb(137,145,147), rgb(212,208,187), rgb(45,59,68)
local plans = {}
for _, sign in {-1,1} do
    local folder = water[sign == 1 and "Brook_3_R" or "Brook_3_L"]
    assert(not folder:GetAttribute("StraightCanal"), "East canal already installed")
    local banks = folder:GetChildren()
    assert(#banks > 140)
    for _, bank in banks do
        assert(bank.Name == "Bank" and bank:IsA("BasePart"))
    end
    local region = Region3.new(V(140,-4,sign*72-24), V(344,0,sign*72+24))
    local materials, density = terrain:ReadVoxels(region,4)
    for i, column in ipairs(materials) do
        local x = 138 + i*4
        for k, material in ipairs(column[1]) do
            assert(material == M.Water or material == M.Air)
            local wet = x > 144 and x < 324 and k >= 5 and k <= 8
            column[1][k] = wet and M.Water or M.Air
            density[i][1][k] = wet and 1 or 0
        end
    end
    local model = Instance.new("Model")
    model.Name = "East spillway"
    local function part(name,x,y,z,w,h,d,mat,color,solid)
        local p = Instance.new("Part")
        p.Name = name
        p.Anchored = true
        p.Size = V(w,h,d)
        p.Position = V(x,y,sign*z)
        p.Material = mat
        p.Color = color
        p.CanCollide = solid == true
        p.CanTouch = false
        p.CanQuery = p.CanCollide
        p.Parent = model
    end
    local function lawn(x1,x2,z1,z2)
        part("Bank",(x1+x2)/2,-1.56,(z1+z2)/2,x2-x1,3.84,z2-z1,M.Grass,folder.Bank.Color,true)
    end
    lawn(100,141,23.5,98.5)
    lawn(327,348,23.5,98.5)
    lawn(141,327,23.5,61)
    lawn(141,327,83,98.5)
    part("Bed",234,-3.6,72,180,0.8,16,M.Slate,rgb(44,93,103),true)
    for _, side in {-1,1} do
        local z = 72+side*9.5
        part("Retaining wall",234,-1.65,z,180,4.3,3,M.Concrete,concrete,true)
        part("Recess",234,0.53,z,180,0.1,2.8,M.Metal,steel)
        for i=0,14 do
            local x = 150+i*12
            part("Precast coping",x,0.66,z,11.87,0.22,2.82,M.Concrete,cap,true)
            if i%3 == 1 then
                part("Beacon housing",x,0.8,z,4,0.1,1.18,M.Metal,steel)
                part("Guide light",x,0.87,z,3.3,0.06,0.48,M.Neon,sign==1 and rgb(255,185,51) or rgb(55,222,245))
            end
        end
        local x = 234+side*91.5
        part("Headwall",x,-1.5,72,3,4.6,22,M.Concrete,concrete,true)
        part("Steel apron",x-side*2.6,0.39,72,5,0.32,15.96,M.Metal,steel,true)
        for i=-7,7 do
            part("Intake grate",x-side*2.6,0.62,72+i,4.9,0.16,0.35,M.DiamondPlate,concrete)
        end
        for i=-3,3 do
            part("Safety marker",x,0.86,72+i*2,1.5,0.14,1,M.Metal,rgb(245,164,39))
        end
    end
    table.insert(plans,function()
        terrain:WriteVoxels(region,4,materials,density)
        model.Parent = folder
        for _,bank in banks do bank:Destroy() end
        folder:SetAttribute("StraightCanal",true)
    end)
end
local route = core.Route3
local plants = route.Promenade:GetChildren()
local palms = route.Palms:GetChildren()
local history = game:GetService("ChangeHistoryService")
history:SetWaypoint("Before east canals")
for _,apply in plans do apply() end
for _,plant in plants do
    local p = plant.Position
    local z = math.abs(p.Z)
    if p.X > 140 and p.X < 329 and z >= 60 and z < 84 then
        plant.Position += V(0,0,math.sign(p.Z)*(z < 72 and -15 or 14))
    end
end
for _,palm in palms do
    local trunk = palm:FindFirstChild("Trunk collider")
    if trunk and math.abs(trunk.Position.Z) > 59 and math.abs(trunk.Position.Z) < 84 then
        local offset = V(0,0,math.sign(trunk.Position.Z)*54-trunk.Position.Z)
        for _,piece in palm:GetDescendants() do
            if piece:IsA("BasePart") then piece.Position += offset end
        end
    end
end
history:SetWaypoint("East concrete canals")

