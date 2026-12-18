-- Install in Studio Edit after ApplyMineDigging. The owner sets m.turn before generation.
local function rotatedSource(source)
    if source:find("-- DepositGridRotationV1",1,true) then return source end
    local function replace(old,new)
        local i,j=source:find(old,1,true)
        assert(i,"DepositLayout missing "..old)
        assert(not source:find(old,j+1,true),"Ambiguous DepositLayout fragment "..old)
        source=source:sub(1,i-1)..new..source:sub(j+1)
    end
    replace("function M.generate(m,index,height)",[==[-- DepositGridRotationV1
-- Positive turns map X to Z, opposite the sign of Roblox's Y rotation.
-- Rotate only after the seed stream, exclusions, scale rolls and gem tests finish.
local function turnXZ(x,z,n)
    if n==1 then return -z,x end
    if n==2 then return -x,-z end
    if n==3 then return z,-x end
    return x,z
end

local function generateCanonical(m,index,height)]==])
    replace("-- Independent tilt and spin, stable across unloads and saved plot restores.",[==[function M.generate(m,index,height)
    if m.layouts[index] then return m.layouts[index] end
    local n=(m.turn or 0)%4
    if n==0 then return generateCanonical(m,index,height) end
    -- Keep both origins: ore lattice at ±225 and voxel grid at ±224.
    local cx,cz=m.cx or math.round(m.x/4)*4,m.cz or math.round(m.z/4)*4
    local sx,sz=turnXZ(cx,cz,4-n)
    local ox,oz=turnXZ(m.x-cx,m.z-cz,4-n)
    local origin={x=sx+ox,z=sz+oz,cx=sx,cz=sz,seed=m.seed,archive=m.archive,layouts={}}
    local entries=generateCanonical(origin,index,height)
    local yaw=-n*math.pi/2
    for _,e in entries do
        local x,z=turnXZ(e.pos.X-sx,e.pos.Z-sz,n)
        if e.extra then e.sourcePos=e.pos end
        e.pos=V(cx+x,e.pos.Y,cz+z)
        e.angle+=yaw
        if e.template then
            e.box=CFrame.new(e.pos)*CFrame.Angles(0,e.angle,0)
        end
    end
    m.layouts[index]=entries
    return entries
end

local function alreadyCleared(m,e)
    if not e.sourcePos then return archive.wasCleared(m.archive,e.pos,m.cx,m.cz) end
    -- wasCleared reads raw canonical bytes, including at exact voxel boundaries.
    local sx,sz=turnXZ(m.cx,m.cz,4-(m.turn or 0)%4)
    return archive.wasCleared(m.archive,e.sourcePos,sx,sz)
end

-- Independent tilt and spin, stable across unloads and saved plot restores.]==])
    replace("elseif e.extra and archive.wasCleared(m.archive,e.pos,m.cx,m.cz) then",
        "elseif e.extra and alreadyCleared(m,e) then")
    replace("        local yaw=(if dx>dz then 0 else math.pi/2)+rng:NextInteger(0,1)*math.pi",[==[        local n=(m.turn or 0)%4
        if n%2==1 then dx,dz=dz,dx end
        local yaw=(if dx>dz then 0 else math.pi/2)+rng:NextInteger(0,1)*math.pi-n*math.pi/2]==])
    return source
end

assert(game.PlaceId==101836088541822 and not game:GetService("RunService"):IsRunning())
local module=game.ServerScriptService.DigServer.DepositLayout
local previous=module.Source
local source=rotatedSource(previous)
if loadstring then local check,why=loadstring(source) assert(check,why) end
if previous~=source then module.Source=source end
