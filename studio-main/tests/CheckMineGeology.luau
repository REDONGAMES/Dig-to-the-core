-- Studio Play server. Pure generation checks, no profile writes.
local rs=game.ReplicatedStorage
local scale=require(rs.MineScale)
local p=scale.Palette
local geo=require(game.ServerScriptService.DigServer.Geology)
local cat=require(rs.OreCatalog)
local tools=require(rs.ToolCatalog)
assert(cat.goodsByKey.Terrain_Lava.price==9000 and cat.goodsByKey.Terrain_Liquid.price==200000000000)
assert(tools.damage(tools.tools.Pulse,"Terrain_Lava",320,1)==1/5)
local function sample(seed,d,x,z)
    local base,f=geo.slice(seed,d)
    return if f then f(x,z) else base
end
local function find(seed)
    local first,count=nil,0
    for d=scale.LavaStart+2,scale.LavaStart+158,4 do
        local _,f=geo.slice(seed,d)
        if not f then continue end
        for x=-74,74,4 do
            for z=-74,74,4 do
                local material=f(x,z)
                if material==p.Lava then
                    assert(math.abs(x)<74 and math.abs(z)<74)
                    count+=1
                    first=first or {d,x,z}
                end
            end
        end
    end
    assert(first and count>16)
    return table.concat(first,","),count
end
local pos,n=find(7891)
local pos2,n2=find(7891)
assert(pos==pos2 and n==n2 and pos~=find(4512))
local mixed=0
for _,edge in {2500,7250,12000,16000} do
    local kinds={}
    for x=-74,74,4 do
        for z=-74,74,4 do
            kinds[sample(7891,edge+2,x,z)]=true
        end
    end
    assert(next(kinds,next(kinds))~=nil,tostring(edge))
    mixed+=1
end
assert(sample(7891,2,0,0)==p.Soil)
assert(sample(7891,14002,0,0)==p.Liquid)
assert(sample(7891,19998,0,0)==p.Iron)
return {mixed=mixed,lavaCells=n,first=pos}
