-- Coordinates are plot-relative. Never consume the deposit generator's RNG.
local scale=require(game.ReplicatedStorage:WaitForChild("MineScale"))
local p=scale.Palette
local crust,split,outer,inner=scale.Layers[1].bottom,scale.MantleSplit,scale.Layers[2].bottom,scale.Layers[3].bottom
local band=scale.BlendWidth
local soilBottom=300
local geology={}
local function poolAt(seed,index)
    local rng=Random.new(seed*1024+index+517)
    local top=scale.LavaStart+index*160+rng:NextInteger(4,30)*4
    return {top=top,x=rng:NextInteger(-43,43),z=rng:NextInteger(-43,43),
        rx=rng:NextInteger(15,26),rz=rng:NextInteger(12,23),height=rng:NextInteger(3,5)*4}
end

-- Each horizontal slice is shared by all rows in a section. The absolute
-- depth and local seed keep a lens intact across section boundaries.
function geology.slice(seed,d)
    local a,b,c=seed%997,math.floor(seed/997)%997,math.floor(seed/994009)%997
    local pool
    if d>=scale.LavaStart and d<scale.LavaEnd then
        local candidate=poolAt(seed,math.floor((d-scale.LavaStart)/160))
        if d>=candidate.top and d<candidate.top+candidate.height then pool=candidate end
    end
    local edge
    if math.abs(d-crust)<band then edge=crust
    elseif math.abs(d-split)<band then edge=split
    elseif math.abs(d-outer)<band then edge=outer
    elseif math.abs(d-inner)<band then edge=inner end
    local base=if d<soilBottom then p.Soil elseif d<crust then p.Stone elseif d<split then p.Upper elseif d<outer then p.Lower
        elseif d<inner then p.Liquid else p.Iron
    if not edge and not pool and (d<16 or d>=soilBottom) then return base end
    return base,function(x,z)
        if pool then
            local u,v=(x-pool.x)/pool.rx,(z-pool.z)/pool.rz
            local r=u*u+v*v
            if r<1.4 and r+((d-pool.top)/pool.height)^2<1+.34*math.noise(a+x/13,b+pool.top/31,c+z/13) then
                return p.Lava
            end
        end
        if edge then
            local broad=math.noise(a+x/71,b+edge/97,c+z/71)
            local small=math.noise(a+x/22,b+d/28,c+z/22)
            local boundary=edge+band*math.clamp(1.38*broad+.48*small,-1,1)
            if edge==inner then return if d<boundary then p.Liquid else p.Iron end
            if edge==outer then return if d<boundary then p.Lower else p.Liquid end
            if edge==split then return if d<boundary then p.Upper else p.Lower end
            if d>=boundary then return p.Upper end
        end
        if d<16 then return p.Soil end
        if d>=soilBottom then return p.Stone end
        local rock=math.noise(a+x/34,b+d/23,c+z/34)+.38*math.noise(a+x/15,b+d/12,c+z/15)
        return if rock>.36-.94*(d-16)/(soilBottom-16) then p.Stone else p.Soil
    end
end
return geology
