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
-- Supersedes ApplyEastCanals. Coordinates are distance from plaza and lateral offset.
local moves = {}
local function shift(piece,delta)
    moves[piece] = delta
end
for index = 0,3 do
    local route = core["Route"..index]
    local horizontal = index%2 == 1
    local radial = ({-1,-1,1,1})[index+1]
    local function map(r,y,t)
        if horizontal then return V(radial*r,y,t) end
        return V(t,y,radial*r)
    end
    local function offset(p,hedge)
        local r = p:Dot(map(1,0,0))
        local t = p:Dot(map(0,0,1))
        local z = math.abs(t)
        if r < 88 or r > 330 or z < (hedge and 58 or 59) or z > (hedge and 89 or 85) then return end
        local target = if hedge then (z < 72 and 51 or 91) else (z < 72 and z-16 or 90+(z-78)*0.45)
        return map(0,0,math.sign(t)*(target-z))
    end
    for _,plant in route.Promenade:GetChildren() do
        local delta = offset(plant.Position,plant.Name=="Hedge")
        if delta then shift(plant,delta) end
    end
    for _,hedge in core.SolidScenery:GetChildren() do
        if hedge.Name=="Hedge" then
            local delta = offset(hedge.Position,true)
            if delta then shift(hedge,delta) end
        end
    end
    for _,palm in route.Palms:GetChildren() do
        local trunk = palm:FindFirstChild("Trunk collider")
        if trunk then
            local delta = offset(trunk.Position,false)
            if delta then
                for _,piece in palm:GetDescendants() do
                    if piece:IsA("BasePart") then shift(piece,delta) end
                end
            end
        end
    end
    for _,sign in {-1,1} do
        local folder = water["Brook_"..index..(sign==1 and "_R" or "_L")]
        assert(not folder:GetAttribute("PlazaCanal"))
        local banks = folder:GetChildren()
        local east = folder:FindFirstChild("East spillway")
        if east then
            assert(index==3 and #banks==1 and east.Bank)
        else
            assert(#banks>140)
            for _,bank in banks do assert(bank.Name=="Bank" and bank:IsA("BasePart")) end
        end
        local grass = (east or folder).Bank.Color
        local center = map(216,-2,sign*60)
        local half = map(128,2,36):Abs()
        local region = Region3.new(center-half,center+half)
        local materials,density = terrain:ReadVoxels(region,4)
        for i,column in ipairs(materials) do
            for k,material in ipairs(column[1]) do
                local point = center-half+V(4*i-2,2,4*k-2)
                local r = point:Dot(map(1,0,0))
                local t = math.abs(point:Dot(map(0,0,1)))
                assert(material==M.Air or material==M.Water)
                local wet = r < 324 and t>64 and t<80
                column[1][k] = wet and M.Water or M.Air
                density[i][1][k] = wet and 1 or 0
            end
        end
        local model = Instance.new("Model")
        model.Name = "Plaza spillway"
        local function part(name,x,y,z,w,h,d,mat,color,solid)
            local p = Instance.new("Part")
            p.Name = name
            p.Anchored = true
            p.Size = map(w,h,d):Abs()
            p.Position = map(x,y,sign*z)
            p.Material = mat
            p.Color = color
            p.CanCollide = solid == true
            p.CanTouch = false
            p.CanQuery = p.CanCollide
            p.Parent = model
            return p
        end
        local function lawn(x1,x2,z1,z2)
            part("Bank",(x1+x2)/2,-1.56,(z1+z2)/2,x2-x1,3.84,z2-z1,M.Grass,grass,true)
        end
        lawn(327,348,23.5,98.5)
        lawn(87.5,327,23.5,61)
        lawn(87.5,100,83,87.5)
        lawn(100,327,83,98.5)
        part("Bed",206,-3.6,72,236,0.8,16,M.Slate,rgb(44,93,103),true)
        for _, side in {-1,1} do
            local z = 72+side*9.5
            part("Retaining wall",206,-1.65,z,236,4.3,3,M.Concrete,concrete,true)
            part("Recess",206,0.53,z,236,0.1,2.8,M.Metal,steel)
            for i=0,19 do
                local x = 93.9+i*11.8
                part("Precast coping",x,0.66,z,11.67,0.22,2.82,M.Concrete,cap,true)
                if i%3 == 1 then
                    -- Clear the diagonal bridges near the plaza.
                    if i==1 and side==1 then x += 11.8 end
                    local color = if sign==1 then rgb(255,197,106) else rgb(100,225,255)
                    local t = z+side*2.25
                    part("Recessed fixture",x,0.38,t,3.6,0.14,1.24,M.Metal,steel)
                    local lens = part("Uplight",x,0.47,t,2.95,0.08,0.65,M.Neon,color)
                    local aim = Instance.new("Attachment")
                    aim.CFrame = CFrame.lookAt(Vector3.zero,map(0,1,-sign*side*0.6))
                    aim.Parent = lens
                    local light = Instance.new("SpotLight")
                    light.Face = Enum.NormalId.Front
                    light.Color = color
                    light.Range = 13
                    light.Angle = 86
                    light.Brightness = 3.5
                    light.Parent = aim
                    part("Beacon housing",x,0.8,z,4,0.1,1.18,M.Metal,steel)
                    part("Guide light",x,0.87,z,3.3,0.06,0.48,M.Neon,sign==1 and rgb(255,185,51) or rgb(55,222,245))
                end
            end
            local x = if side == -1 then 87.75 else 325.5
            part("Headwall",x,-1.5,72,if side == -1 then 0.5 else 3,4.6,22,M.Concrete,concrete,true)
            part("Steel apron",x-side*2.6,0.39,72,5,0.32,15.96,M.Metal,steel,true)
            for i=-7,7 do
                part("Intake grate",x-side*2.6,0.62,72+i,4.9,0.16,0.35,M.DiamondPlate,concrete)
            end
            for i=-3,3 do
                part("Safety marker",x,0.86,72+i*2,if side == -1 then 0.4 else 1.5,0.14,1,M.Metal,rgb(245,164,39))
            end
        end
        table.insert(plans,function()
            terrain:WriteVoxels(region,4,materials,density)
            model.Parent = folder
            for _,bank in banks do bank:Destroy() end
            folder:SetAttribute("PlazaCanal",true)
        end)
    end
end
assert(#plans==8)
local history = game:GetService("ChangeHistoryService")
history:SetWaypoint("Before plaza waterways")
for _,apply in plans do apply() end
for piece,delta in moves do piece.Position += delta end
history:SetWaypoint("Eight plaza waterways")
