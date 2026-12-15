-- Lobby Edit. The original circular planters share meshes across the entire map.
assert(game.PlaceId==85006610134536 and game.GameId==10786765218)
assert(not game:GetService("RunService"):IsRunning())
local a=workspace.Aurum
if a:FindFirstChild("GardenBeds") then return "Already installed" end
local V=Vector3.new
local function flat(p) return V(p.X,0,p.Z) end
local moves={}
local function stage(o,transform)
    assert(not moves[o],o:GetFullName())
    moves[o]=transform*o:GetPivot()
end
local benches=0
local function bench(m,center,target,back)
    local delta=CFrame.lookAt(target,target+back)*center:Inverse()
    local n=0
    for _,folder in {a.Collisions,a.LobbySolids14} do
        for _,part in folder:GetChildren() do
            if (part.Name=="Block" or part.Name=="Backrest") and (part.Position-center.Position).Magnitude<2.6 then
                stage(part,delta)
                n+=1
            end
        end
    end
    assert(n==3,"Check bench colliders")
    stage(m,delta)
    benches+=1
end
for _,m in a.Terraces:GetChildren() do
    if m.Name~="Bench" then continue end
    local c=m:GetBoundingBox()
    local side=math.sign(c.X)
    local x=math.round(math.abs(c.X))
    if x==36 then
        bench(m,c,V(side*85,c.Y,-56),V(side*.24,0,1))
    elseif x==29 then
        bench(m,c,V(side*41,c.Y,131.5),V(side,0,0))
    elseif x==65 then
        bench(m,c,V(side*60,c.Y,62),V(-side,0,0))
    elseif x==51 then
        bench(m,c,V(side*64,c.Y,36),V(side*.48,0,-1))
    elseif x==93 or x==94 then
        local angle=math.sign(c.Z-104)*.91
        local radial=V(math.cos(angle),0,math.sin(angle))
        bench(m,c,V(-112,c.Y+.13,104)+radial*34.7,radial)
    elseif x==77 then
        local radial=V(math.cos(.44),0,math.sin(.44))
        bench(m,c,V(-112,c.Y+.13,104)+radial*34.7,radial)
    end
end
assert(benches==11)
local beds=Instance.new("Folder")
beds.Name="GardenBeds"
local function layer(parent,name,pos,r,h,color,material)
    local p=Instance.new("Part")
    p.Name=name
    p.Shape=Enum.PartType.Cylinder
    p.Size=V(h,2*r,2*r)
    p.CFrame=CFrame.new(pos)*CFrame.Angles(0,0,math.pi/2)
    p.Anchored=true
    p.CanCollide,p.CanTouch,p.CanQuery=false,false,false
    p.Color=Color3.fromHex(color)
    p.Material=material
    p.Parent=parent
end
local function bedKey(x,z) return string.format("%d:%d",x,z) end
local layout={
    [bedKey(86,66)]=Vector2.new(121,66),
    [bedKey(51,78)]=Vector2.new(128,45),
}
for _,sign in {-1,1} do
    layout[bedKey(sign*60,-51)]=Vector2.new(sign*72,-51)
    layout[bedKey(sign*28,99)]=Vector2.new(sign*61,125)
    layout[bedKey(sign*22,82)]=Vector2.new(sign*111,-60)
end
local count,shifted=0,0
for _,p in a.Collisions:GetChildren() do
    if not p:IsA("Part") or p.Shape~=Enum.PartType.Cylinder or math.abs(p.Size.X-1.1)>.01 then continue end
    local old=flat(p.Position)
    local r=p.Size.Y/2
    local key=bedKey(old.X,old.Z)
    local to=layout[key]
    local pos=if to then V(to.X,0,to.Y) else old
    if to then
        shifted+=1
        local shift=CFrame.new(pos-old)
        stage(p,shift)
        for _,tree in a.Palms:GetChildren() do
            if (flat(tree.Pivot.Position)-old).Magnitude<.2 then stage(tree,shift) end
        end
        for _,v in a.Collisions:GetChildren() do
            if v~=p and v:IsA("Part") and v.Shape==Enum.PartType.Cylinder and (flat(v.Position)-old).Magnitude<.2 then
                stage(v,shift)
            end
        end
        local roots={}
        for _,plant in a.Botanical:GetChildren() do
            local loc=plant:GetPivot().Position
            -- Leave the adjacent continuous flower borders in place.
            if (flat(loc)-old).Magnitude<r-.2 and not plant.Name:match("^Floral")
                and loc.Y>1.54 and loc.Y<9 and not (plant.Name=="Bush" and loc.Y<2.16) then
                stage(plant,shift)
                table.insert(roots,flat(loc))
            end
        end
        for _,guard in a.PlantGuards:GetChildren() do
            for _,loc in roots do
                if (flat(guard.Position)-loc).Magnitude<.08 then stage(guard,shift) break end
            end
            if guard.Name=="Trunk" and (flat(guard.Position)-old).Magnitude<.1 and not moves[guard] then stage(guard,shift) end
        end
    end
    count+=1
    local bed=Instance.new("Model")
    bed.Name=string.format("Bed_%d_%d",pos.X,pos.Z)
    layer(bed,"Limestone",pos+V(0,.48,0),r+.12,.96,"F5E6BC",Enum.Material.SmoothPlastic)
    layer(bed,"Gold trim",pos+V(0,1.02,0),r+.16,.16,"DFB453",Enum.Material.Metal)
    layer(bed,"Turf",pos+V(0,1.14,0),r-.17,.12,"518A42",Enum.Material.Grass)
    bed.Parent=beds
end
assert(count==32 and shifted==8)
local backup=game.ServerStorage:FindFirstChild("LobbyGardenOriginals")
assert(not backup)
backup=Instance.new("Folder")
backup.Name="LobbyGardenOriginals"
backup.Parent=game.ServerStorage
a.Square.Beds.Parent=backup
local total=0
for o,target in moves do
    o:SetAttribute("BeforeGardenLayout",o:GetPivot())
    o:PivotTo(target)
    total+=1
end
beds.Parent=a
game:GetService("ChangeHistoryService"):SetWaypoint("Clear lobby walkways and relocate garden seating")
return {benches=benches,beds=shifted,moved=total}
