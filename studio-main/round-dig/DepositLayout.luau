-- DTC ore auto sale and terrain 512 v1
-- DTC double shared gems v1
-- DTC 1000 ore layout v1
local hud=require(game.ServerScriptService:WaitForChild("HUDData"))
-- Server-only deposit layouts. Depth is measured down from Y=0.
local M = {}
local ORES, RELICS = 160, 2
local MIN_ORE_DEPTH = 300
local V, rgb = Vector3.new, Color3.fromRGB
local catalog=require(game.ReplicatedStorage:WaitForChild("OreCatalog"))
local storage=game:GetService("ServerStorage")
-- Depth at bounding-box center, source assembly number and longest dimension.
local relicSpecs={
    {"DieselCar",2000,4,36,"오래된 디젤 자동차"},
    {"PharaohTomb",4000,9,48,"파라오의 무덤"},
    {"DavyJonesShip",6000,3,106,"데비존스의 함선"},
    {"PoseidonTrident",8000,5,15,"포세이돈의 삼지창"},
    {"TrojanHorse",10000,7,64,"트로이 목마"},
    {"NoahsArk",12000,6,122,"노아의 방주"},
    {"Tyrannosaurus",14000,1,95,"티라노사우르스 화석"},
    {"Megalodon",16000,8,138,"메갈로돈 화석"},
    {"UFO",18000,2,76,"UFO"},
    {"TimeMachine",19000,10,24,"타임머신"},
}
local templates={}
local function relicTemplate(spec)
    local id=spec[1]
    if templates[id] then return templates[id] end
    local model=Instance.new("Model")
    model.Name=id
    local prefix=string.format("R%02d",spec[3])
    for _,part in storage.DTC_Relics10:GetDescendants() do
        if part:IsA("MeshPart") and part.Name:sub(1,3)==prefix then
            local p=part:Clone()
            p.Anchored=true
            p.CanCollide=true
            p.CanTouch=false
            p.CanQuery=true
            p.CastShadow=false
            p.Parent=model
        end
    end
    assert(#model:GetChildren()>0,id)
    model.WorldPivot=CFrame.new(model:GetChildren()[1].Position)
    local cf,size=model:GetBoundingBox()
    model.WorldPivot=cf
    model:ScaleTo(spec[4]/math.max(size.X,size.Y,size.Z))
    model.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
    templates[id]=model
    return model
end

local function nearbyRelic(m,index)
    for i,spec in relicSpecs do
        local depth=spec[2]
        if math.abs(index*64+32-depth)>104 then continue end
        local template=relicTemplate(spec)
        local size=template:GetExtentsSize()
        if math.abs(index*64+32-depth)>32+size.Y/2+3 then continue end
        local rng=Random.new(m.seed*512+400+i)
        local yaw=rng:NextInteger(0,3)*math.pi/2
        local c,s=math.abs(math.cos(yaw)),math.abs(math.sin(yaw))
        local dx=71-(c*size.X+s*size.Z)/2
        local dz=71-(s*size.X+c*size.Z)/2
        assert(dx>0 and dz>0,spec[1])
        local pos=V(m.x+rng:NextNumber(-dx,dx),-depth,m.z+rng:NextNumber(-dz,dz))
        return {name="Relic",artifact=spec[1],label=spec[5],template=template,
            pos=pos,angle=yaw,scale=template:GetScale(),cell=399,
            box=CFrame.new(pos)*CFrame.Angles(0,yaw,0),half=size*.5}
    end
end

-- Keep ore IDs, depths and the original random stream. Move intersecting ores
-- sideways, including in adjacent 64-stud sections of the same large fossil.
local function placeRelic(m,index,entries)
    local e=nearbyRelic(m,index)
    if not e then return end
    local function inside(pos)
        local q=e.box:PointToObjectSpace(pos):Abs()-e.half
        return math.max(q.X,q.Y,q.Z)<2.5
    end
    local rng=Random.new(m.seed*512+index+800)
    for _,ore in entries do
        if not inside(ore.pos) then continue end
        for _=1,256 do
            local candidate=V(m.x+rng:NextNumber(-71,71),ore.pos.Y,m.z+rng:NextNumber(-71,71))
            if inside(candidate) then continue end
            local free=true
            for _,other in entries do
                if other~=ore and (other.pos-candidate).Magnitude<5 then free=false break end
            end
            if free then ore.pos=candidate break end
        end
    end
    if math.floor(-e.pos.Y/64)==index then table.insert(entries,e) end
end

-- Independent stream and unused save cells. Ore layouts and the relic's
-- reserved 399 slot must be identical to saves from before shared gems.
local function addSharedGems(m,index,entries,count,oreHeight)
    local target=math.round(4*oreHeight/64)
    if target==0 then return end
    local occupied={}
    for _,entry in entries do occupied[entry.cell]=true end
    local relic=nearbyRelic(m,index)
    local rng=Random.new(m.seed*512+index+2000000000000)
    local choices={}
    for cell=0,math.min(count,400-RELICS)-1 do
        if not occupied[cell] then table.insert(choices,cell) end
    end
    rng:Shuffle(choices)
    local function free(pos)
        if relic then
            local gap=relic.box:PointToObjectSpace(pos):Abs()-relic.half
            if math.max(gap.X,gap.Y,gap.Z)<3 then return false end
        end
        for _,other in entries do
            if not other.template and (pos-other.pos).Magnitude<8 then return false end
        end
        return true
    end
    for _,cell in choices do
        local d=index*64+math.floor(cell/100)*16+8+rng:NextNumber(-3,3)
        if d<MIN_ORE_DEPTH then continue end
        local pos=V(m.x+(cell%10-4.5)*15+rng:NextNumber(-3,3),-d,
            m.z+(math.floor(cell/10)%10-4.5)*15+rng:NextNumber(-3,3))
        if not free(pos) then continue end
        local entry={name="SharedGem",pos=pos,cell=cell,scale=rng:NextNumber(.9,1.1),angle=rng:NextNumber(0,2*math.pi)}
        -- Consumers expect a section's relic, if present, to be last.
        local last=entries[#entries]
        table.insert(entries,if last and last.template then #entries else #entries+1,entry)
        target-=1
        if target==0 then break end
    end
end

local function placeMesh(parent,ore,cf,scale)
    local folder=storage:FindFirstChild("CrystalCabinet100")
    local template=folder and folder:FindFirstChild(ore.mesh,true)
    if template and template:IsA("Model") then template=template:FindFirstChildWhichIsA("MeshPart",true) end
    if not template or not template:IsA("MeshPart") then return false end
    local p=template:Clone()
    p.Anchored=true
    p.CanCollide=true
    p.CanTouch=false
    p.CanQuery=true
    p.Size=p.Size*(3.6*scale/math.max(p.Size.X,p.Size.Y,p.Size.Z))
    p.Color=Color3.new(1,1,1)
    p.CFrame=cf
    p.Parent=parent
    return true
end
local entropy, used = Random.new(), {}
local function seed()
    local n
    repeat n=entropy:NextInteger(1,2000000000) until not used[n]
    used[n]=true
    return n
end

local function exhibit(m,id,owned)
    local model=m.exhibits and m.exhibits[id]
    if model then model.Parent=if owned then m.plot.RelicDisplays else nil end
end
local function updateGallery(m)
    if not m.exhibits then return end
    local raw=m.owner and m.owner:GetAttribute("HUD16State")
    m.owned=raw and game:GetService("HttpService"):JSONDecode(raw).Relics or {}
    -- Only the archive's manual recovery flag can unlock an exhibit.
    for id in m.exhibits do exhibit(m,id,false) end
end

function M.init(m)
    m.exhibits={}
    local gallery=m.plot:FindFirstChild("RelicDisplays")
    if gallery then
        for _,model in gallery:GetChildren() do
            local id=model.Name:match("^%d%d_(.+)$")
            if id then m.exhibits[id]=model end
        end
    end
    updateGallery(m)
    m.relics={}
    m.seed=seed()
    m.layouts={}
    m.deposits=Instance.new("Folder")
    m.deposits.Name="Deposits"
    m.deposits.Parent=m.plot
end

function M.reset(m)
    m.relics={}
    updateGallery(m)
    m.deposits:ClearAllChildren()
    m.layouts={}
end

-- A separate stream keeps existing ore, gem and relic save cells stable.
local function enlargeOres(m,index,entries,first,expanded)
    local rng=Random.new(m.seed*512+index+(if expanded then 18000000000000 elseif first then 15000000000000 else 4000000000000))
    local relic=nearbyRelic(m,index)
    for i=first or 1,#entries do
        local e=entries[i]
        if e.template or e.name=="SharedGem" then continue end
        local roll=rng:NextInteger(1,1000)
        if roll>(if expanded then 15 else 10) then continue end
        if expanded then roll=math.ceil(roll*2/3) end
        local units=if roll==1 then 5 elseif roll<=4 then 4 else 3
        local scale=1.65+(units-3)*.30
        -- Bound a rotated 3.6-stud mesh on the horizontal plane.
        local radius=2.55*scale
        if math.max(math.abs(e.pos.X-m.x),math.abs(e.pos.Z-m.z))+radius>75 then continue end
        if -e.pos.Y-1.8*scale<MIN_ORE_DEPTH then continue end
        if relic then
            local gap=relic.box:PointToObjectSpace(e.pos):Abs()-relic.half
            if math.max(gap.X,gap.Y,gap.Z)<radius then continue end
        end
        local clear=true
        for _,other in entries do
            if other==e or other.template then continue end
            local delta=(other.pos-e.pos):Abs()
            if delta.Y<1.8*(scale+other.scale) and delta.X^2+delta.Z^2<(radius+2.55*other.scale)^2 then
                clear=false
                break
            end
        end
        if clear then e.scale,e.units=scale,units end
    end
end

local archive=require(game.ServerScriptService.MineArchive)
local geology=require(game.ServerScriptService.DigServer.Geology)
local soil=require(game.ReplicatedStorage.MineScale).Palette.Soil
local function voxelCenter(x)
    return math.floor(x/4)*4+2
end

-- Replay the 500-ore layout before adding slots 512..1023.
local function fillOreGaps(m,index,entries,oreHeight,height,expanded)
    local depth0=index*64
    local rng=Random.new(m.seed*512+index+(if expanded then 17000000000000 else 14000000000000))
    local relic=nearbyRelic(m,index)
    local bins={}
    local function key(p)
        return math.floor(p.X/10)*1024+math.floor(p.Z/10)*32+math.floor((p.Y+depth0)/10)
    end
    local function insert(e)
        local k=key(e.pos)
        bins[k]=bins[k] or {}
        table.insert(bins[k],e)
    end
    local count=0
    for _,e in entries do
        if e.template then continue end
        insert(e)
        if e.name~="SharedGem" then count+=1 end
    end
    local target=if expanded then 1000 else 500
    local missing=math.min(if expanded then 512 else 112,math.round(target*oreHeight/64)-count)
    if missing<=0 then return end
    local offsets={}
    for x=-1,1 do for z=-1,1 do for y=-1,1 do
        table.insert(offsets,x*1024+z*32+y)
    end end end
    local function free(pos,gapSize)
        if relic then
            local gap=relic.box:PointToObjectSpace(pos):Abs()-relic.half
            if math.max(gap.X,gap.Y,gap.Z)<3.2 then return false end
        end
        local k=key(pos)
        for _,offset in offsets do
            local bucket=bins[k+offset]
            if bucket then
                for _,e in bucket do
                    if (pos-e.pos).Magnitude<(if e.units then 9 elseif e.name=="SharedGem" then 8 else gapSize) then return false end
                end
            end
        end
        return true
    end
    local last=entries[#entries]
    if last and last.template then table.remove(entries) else last=nil end
    local first=#entries+1
    local shallow=math.max(MIN_ORE_DEPTH+3,depth0+5)
    local deep=depth0+height-5
    local added=0
    for attempt=1,(if expanded then 36000 else 6000) do
        local depth=if expanded then rng:NextNumber(shallow-1.5,deep+1.5) else rng:NextNumber(shallow,deep)
        local pos=V(m.x+rng:NextNumber(-71,71),-depth,m.z+rng:NextNumber(-71,71))
        if not free(pos,if expanded then (if attempt<=3000 then 7 elseif attempt<=6500 then 6.3 else 5.8) elseif attempt<=1200 then 8 else 7) then continue end
        local e={name=catalog.pick(depth,rng),pos=pos,cell=(if expanded then 512 else 400)+added,extra=true,
            scale=rng:NextNumber(.84,if expanded and attempt>6500 then 1.02 else 1.22),angle=rng:NextNumber(0,2*math.pi)}
        table.insert(entries,e)
        insert(e)
        added+=1
        if added==missing then break end
    end
    enlargeOres(m,index,entries,first,expanded)
    if last then table.insert(entries,last) end
end

-- Thin the original candidates only after size and spacing decisions.
-- Keep previously exposed and collected cells on their original save keys.
-- Add an independent set after all legacy positions and rolls are final.
local function addBonusGems(m,index,entries,oreHeight,height)
    local count=math.round(4*oreHeight/64)
    if count==0 then return end
    local rng=Random.new(m.seed*512+index+19000000000000)
    local relic=nearbyRelic(m,index)
    local cx=m.cx or math.round(m.x/4)*4
    local cz=m.cz or math.round(m.z/4)*4
    local occupied={}
    for _,e in entries do occupied[e.cell]=true end
    local function clear(pos)
        if relic then
            local gap=relic.box:PointToObjectSpace(pos):Abs()-relic.half
            if math.max(gap.X,gap.Y,gap.Z)<3.2 then return false end
        end
        for _,e in entries do
            if not e.template and (pos-e.pos).Magnitude<(if e.units then 9 else 8) then return false end
        end
        return true
    end
    local base=index*64
    for cell=1023,1024-count,-1 do
        if occupied[cell] then continue end
        local roll=rng:NextInteger(1,100)
        if roll>60 then continue end
        for _=1,1024 do
            local depth=rng:NextNumber(math.max(MIN_ORE_DEPTH+4,base+4),base+height-4)
            local pos=V(m.x+rng:NextNumber(-71,71),-depth,m.z+rng:NextNumber(-71,71))
            if not clear(pos) then continue end
            local layer,sample=geology.slice(m.seed,-voxelCenter(pos.Y))
            if sample then layer=sample(voxelCenter(pos.X)-cx,voxelCenter(pos.Z)-cz) end
            if layer==soil and roll>1 then break end
            local gem={name="SharedGem",cell=cell,pos=pos,scale=rng:NextNumber(.9,1.1),angle=rng:NextNumber(0,2*math.pi)}
            local last=entries[#entries]
            table.insert(entries,if last and last.template then #entries else #entries+1,gem)
            break
        end
    end
end

local function thinSharedGems(m,index,entries)
    local rng=Random.new(m.seed*512+index+6000000000000)
    local cx=m.cx or math.round(m.x/4)*4
    local cz=m.cz or math.round(m.z/4)*4
    for i=#entries,1,-1 do
        local e=entries[i]
        if e.name~="SharedGem" then continue end
        local roll=rng:NextInteger(1,100)
        if m.archive and archive.status(m.archive,index,e.cell)~=0 then continue end
        local layer,sample=geology.slice(m.seed,-voxelCenter(e.pos.Y))
        if sample then layer=sample(voxelCenter(e.pos.X)-cx,voxelCenter(e.pos.Z)-cz) end
        local chance=if layer==soil then 1 else 60
        if roll>chance then table.remove(entries,i) end
    end
end

-- Keep the original 160 draws and all saved cell IDs. Fill vacant cells
-- on a separate seed stream, after reserving any shared gems and relics.
local function addExtraOres(m,index,entries,count,target,salt,spacing)
    if target==0 then return end
    local occupied={}
    for _,entry in entries do occupied[entry.cell]=true end
    local choices={}
    for cell=0,math.min(count,400-RELICS)-1 do
        if not occupied[cell] then table.insert(choices,cell) end
    end
    local rng=Random.new(m.seed*512+index+salt)
    rng:Shuffle(choices)
    local relic=nearbyRelic(m,index)
    local function put(cell,pos)
        local depth=-pos.Y
        local entry={name=catalog.pick(depth,rng),pos=pos,cell=cell,extra=true,
            scale=rng:NextNumber(.84,1.22),angle=rng:NextNumber(0,2*math.pi)}
        local last=entries[#entries]
        table.insert(entries,if last and last.template then #entries else #entries+1,entry)
        target-=1
    end
    local function free(pos)
        local gap=relic.box:PointToObjectSpace(pos):Abs()-relic.half
        if math.max(gap.X,gap.Y,gap.Z)<3.2 then return false end
        for _,other in entries do
            if not other.template and (pos-other.pos).Magnitude<spacing then return false end
        end
        return true
    end
    local spare={}
    for _,cell in choices do
        local depth=index*64+math.floor(cell/100)*16+8+rng:NextNumber(-2,2)
        if depth<MIN_ORE_DEPTH then continue end
        -- Normal lattice spacing is at least 15-3.5-2 = 9.5 studs.
        local pos=V(m.x+(cell%10-4.5)*15+rng:NextNumber(-2,2),-depth,
            m.z+(math.floor(cell/10)%10-4.5)*15+rng:NextNumber(-2,2))
        if relic and not free(pos) then
            table.insert(spare,cell)
            continue
        end
        put(cell,pos)
        if target==0 then return end
    end
    -- Reuse the rejected save IDs around very large relics such as Noah's Ark.
    -- Stay five studs from adjacent sections and keep original ore untouched.
    if not relic then return end
    for attempt=1,6000 do
        if target==0 or #spare==0 then break end
        local pos=V(m.x+rng:NextNumber(-71,71),-index*64-rng:NextNumber(5,59),
            m.z+rng:NextNumber(-71,71))
        if free(pos) then put(table.remove(spare),pos) end
    end
end

-- DepositGridRotationV1
-- Positive turns map X to Z, opposite the sign of Roblox's Y rotation.
-- Rotate only after the seed stream, exclusions, scale rolls and gem tests finish.
local function turnXZ(x,z,n)
    if n==1 then return -z,x end
    if n==2 then return -x,-z end
    if n==3 then return z,-x end
    return x,z
end

-- A separate random stream keeps existing deposits, relics and gem rolls intact.
-- Replay the original 256-320 section before filtering so saved cell IDs never shift.
local function enrich(m,index,entries,height)
    local top=index*64
    local shallow=top+3.5
    local deep=top+height-3.5
    if shallow>=deep then return end
    local rng=Random.new(m.seed*512+index+21000000000000)
    local relic=nearbyRelic(m,index)
    local used,bins={},{}
    local function bin(p)
        return math.floor((p.X-m.x)/10)*512+math.floor((p.Z-m.z)/10)*16+math.floor((p.Y+top)/10)
    end
    local function remember(e)
        local k=bin(e.pos)
        if not bins[k] then bins[k]={} end
        table.insert(bins[k],e)
    end
    local count=0
    for _,e in entries do
        used[e.cell]=true
        if not e.template then
            remember(e)
            if e.name~="SharedGem" then count+=1 end
        end
    end
    local missing=math.round(1400*height/64)-count
    if missing<=0 then return end
    local offsets={}
    for x=-1,1 do for z=-1,1 do for y=-1,1 do
        table.insert(offsets,x*512+z*16+y)
    end end end
    local function clear(p)
        if relic then
            local gap=relic.box:PointToObjectSpace(p):Abs()-relic.half
            if math.max(gap.X,gap.Y,gap.Z)<3.2 then return false end
        end
        local k=bin(p)
        for _,offset in offsets do
            local bucket=bins[k+offset]
            if not bucket then continue end
            for _,e in bucket do
                if (p-e.pos).Magnitude<(if e.units then 9 elseif e.name=="SharedGem" then 8 else 5.5) then return false end
            end
        end
        return true
    end
    local cell=if index<=4 then 0 else 1024
    local last=entries[#entries]
    if last and last.template then table.remove(entries) else last=nil end
    for attempt=1,math.min(12500,missing*24) do
        while used[cell] or cell==398 or cell==399 do cell+=1 end
        if cell>=1536 then break end
        local depth=rng:NextNumber(shallow,deep)
        local p=V(m.x+rng:NextNumber(-71,71),-depth,m.z+rng:NextNumber(-71,71))
        if not clear(p) then continue end
        local entry={cell=cell,pos=p,extra=true,name=catalog.pick(depth,rng,m.archive and m.archive.rebirth),
            scale=rng:NextNumber(.82,1.02),angle=rng:NextNumber(0,2*math.pi)}
        remember(entry)
        table.insert(entries,entry)
        cell+=1
        missing-=1
        if missing<=0 then break end
    end
    if last then table.insert(entries,last) end
end

local function generateCanonical(m,index,height)
    height=height or 64
    local count=height/16*100
    local relicCount=math.round(RELICS*height/64)
    local oreHeight=math.clamp(index*64+height-MIN_ORE_DEPTH,0,height)
    local oreCount=math.round(ORES*oreHeight/64)
    if m.layouts[index] then return m.layouts[index] end
    local rng=Random.new(m.seed*512+index)
    local cells=table.create(count)
    for i=1,count do cells[i]=i-1 end
    rng:Shuffle(cells)
    local entries={}
    -- Replay the old two exclusion points only to preserve saved ore layouts.
    local legacy={}
    for i=1,relicCount do
        local pos
        repeat
            pos=V(m.x+rng:NextNumber(-71,71),-index*64-rng:NextNumber(5,height-5),m.z+rng:NextNumber(-71,71))
        until i==1 or (pos-legacy[1].pos).Magnitude>=8
        legacy[i]={pos=pos,scale=rng:NextNumber(.7,1.22),
            angle=rng:NextNumber(0,2*math.pi),cell=400-i}
    end
    if oreCount==0 then
        m.layouts[index]=entries
        return entries
    end
    local ores=0
    for _,cell in ipairs(cells) do
        -- One object per cell. Jitter leaves >=8 studs between centers.
        local x=(cell%10-4.5)*15+rng:NextNumber(-3.5,3.5)
        local z=(math.floor(cell/10)%10-4.5)*15+rng:NextNumber(-3.5,3.5)
        local depth=index*64+math.floor(cell/100)*16+8+rng:NextNumber(-3,3)
        local pos=V(m.x+x,-depth,m.z+z)
        if depth<MIN_ORE_DEPTH or cell>=400-RELICS then continue end
        if (pos-legacy[1].pos).Magnitude<8 or (relicCount>1 and (pos-legacy[2].pos).Magnitude<8) then continue end
        local name
        if ores<oreCount then
            name=catalog.pick(-pos.Y,rng,m.archive and m.archive.rebirth)
            ores+=1
        end
        if name then
            table.insert(entries,{name=name,pos=V(m.x+x,-depth,m.z+z),
                scale=rng:NextNumber(.7,1.22),angle=rng:NextNumber(0,2*math.pi),cell=cell})
        end
        if ores==oreCount then break end
    end
    placeRelic(m,index,entries)
    addSharedGems(m,index,entries,count,oreHeight)
    -- Replay both existing streams before populating the remaining free IDs.
    -- Only one row is available between 300 and 320 studs.
    addExtraOres(m,index,entries,count,math.round(80*oreHeight/64),8000000000000,9.5)
    addExtraOres(m,index,entries,count,if index==4 then 15 else math.round(120*oreHeight/64),10000000000000,8.9)
    addExtraOres(m,index,entries,count,if index==4 then 4 else math.round(30*oreHeight/64),12000000000000,8.9)
    enlargeOres(m,index,entries)
    fillOreGaps(m,index,entries,oreHeight,height)
    fillOreGaps(m,index,entries,oreHeight,height,true)
    thinSharedGems(m,index,entries)
    addBonusGems(m,index,entries,oreHeight,height)
    enrich(m,index,entries,height)
    if index*64<MIN_ORE_DEPTH then
        local filtered={}
        for _,e in entries do
            if e.template or -e.pos.Y>=MIN_ORE_DEPTH then table.insert(filtered,e) end
        end
        entries=filtered
    end
    m.layouts[index]=entries
    return entries
end

function M.generate(m,index,height)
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

-- Independent tilt and spin, stable across unloads and saved plot restores.
local function depositId(index,cell)
    if cell>=1024 then return 313*1024+index*512+(cell-1024) end
    if cell<400 then return index*400+cell end
    if cell>=512 then return 313*512+index*512+(cell-512) end
    return 313*400+index*112+(cell-400)
end
local function depositPose(m,e,index)
    local rng=Random.new((m.seed or 0)*131072+(if e.cell<400 then index*400+e.cell else 16000000000000+depositId(index,e.cell)))
    local lean=math.rad(rng:NextNumber(22,84))
    local spin=rng:NextNumber(0,2*math.pi)
    local origin=CFrame.new(e.pos)
    local dx=math.abs(e.pos.X-m.x)
    local dz=math.abs(e.pos.Z-m.z)
    -- Close to a wall, tilt about a cardinal axis so the horizontal
    -- extent stays within the original 2.55 * scale spacing allowance.
    if math.max(dx,dz)+3.12*e.scale>75 then
        local n=(m.turn or 0)%4
        if n%2==1 then dx,dz=dz,dx end
        local yaw=(if dx>dz then 0 else math.pi/2)+rng:NextInteger(0,1)*math.pi-n*math.pi/2
        return origin*CFrame.Angles(0,yaw,0)*CFrame.Angles(lean,0,0)
    end
    return origin*CFrame.Angles(0,e.angle,0)*CFrame.Angles(lean,0,0)*CFrame.Angles(0,spin,0)
end

local function render(m,e,index,preview)
    if e.template then
        local model=e.template:Clone()
        model:PivotTo(e.box)
        model:SetAttribute("Artifact",e.artifact)
        model:SetAttribute("DisplayName",e.label)
        model:SetAttribute("Kind","Relic")
        model:SetAttribute("DepositId",depositId(index,e.cell))
        model:SetAttribute("Depth",-e.pos.Y)
        model.Parent=m.deposits
        e.model=model
        e.spawned=true
        return
    end
    local object=Instance.new("Model")
    object.Name=e.name
    object:SetAttribute("Kind",if e.name=="Relic" then "Relic" else "Ore")
    object:SetAttribute("DepositId",depositId(index,e.cell))
    object:SetAttribute("SizeFactor",e.scale)
    local base=if e.name=="Relic" then CFrame.new(e.pos)*CFrame.Angles(.23,e.angle,-.19) else depositPose(m,e,index)
    local function piece(name,size,offset,rotation,color,material,shape)
        local p=Instance.new("Part")
        p.Name=name
        p.Anchored=true
        p.CanCollide=e.name~="Relic"
        p.CanQuery=p.CanCollide
        p.CanTouch=false
        p.CastShadow=false
        p.Size=size*e.scale
        p.Shape=shape or Enum.PartType.Block
        p.CFrame=base*CFrame.new(offset*e.scale)*rotation
        p.Color=color
        p.Material=material
        p.Parent=object
    end
    local zero=V(0,0,0)
    local gold=rgb(242,174,51)
    if e.name=="SharedGem" then
        object:SetAttribute("Kind","SharedGem")
        object:SetAttribute("DisplayName","공동 보석")
        local source=storage:FindFirstChild("SharedGem_Brilliant")
        local part=source and (if source:IsA("MeshPart") then source else source:FindFirstChildWhichIsA("MeshPart",true))
        if part then
            local gem=part:Clone()
            gem.Anchored=true
            gem.CanCollide=true
            gem.CanTouch=false
            gem.CanQuery=true
            gem.Size*=3.6*e.scale/math.max(gem.Size.X,gem.Size.Y,gem.Size.Z)
            gem.CFrame=base
            gem.Parent=object
        else
            piece("Violet",V(2.45,2.45,2.45),zero,CFrame.Angles(0,0,math.pi/4),rgb(148,84,255),Enum.Material.SmoothPlastic)
        end
    elseif e.name=="Relic" then
        local side=CFrame.Angles(0,math.pi/2,0)
        piece("Seal",V(.72,3.4,3.4),zero,side,gold,Enum.Material.Metal,Enum.PartType.Cylinder)
        piece("Inlay",V(.84,2.8,2.8),zero,side,rgb(26,53,65),Enum.Material.Slate,Enum.PartType.Cylinder)
        for i=0,7 do
            local a=i*math.pi/4
            piece("Rune",V(.16,.46,.96),V(math.sin(a),math.cos(a),0),CFrame.Angles(0,0,-a),gold,Enum.Material.Metal)
        end
        piece("Heart",V(.92,.92,1.12),zero,CFrame.Angles(0,0,math.pi/4),rgb(41,235,206),Enum.Material.Neon)
    else
        local ore=catalog.byKey[e.name]
        object:SetAttribute("OreKey",ore.key)
        object:SetAttribute("MeshName",ore.mesh)
        object:SetAttribute("OreUnits",e.units or 1)
        object:SetAttribute("DisplayName",if e.units then "대형 "..ore.label.." ×"..e.units else ore.label)
        if not placeMesh(object,ore,base,e.scale) then
            local color=Color3.fromHex(ore.hex)
            local material=if e.name=="Iron" then Enum.Material.Metal else Enum.Material.SmoothPlastic
            for i=-1,1 do
                local height=if i==0 then 2.9 else 1.85
                local rot=CFrame.Angles(.14*i,.36*i,-.49*i)
                local offset=V(i*.85,-.25*math.abs(i),0)
                piece("Crystal",V(1.35,height,1.4),offset,rot,color,material)
                piece("Facet",V(.96,.96,1.25),offset+rot.UpVector*(height/2-.05),
                    rot*CFrame.Angles(0,0,math.pi/4),color:Lerp(Color3.new(1,1,1),.26),material)
            end
        end
    end
    -- Keep excavation checks aligned with the tilted mesh.
    object.PrimaryPart=object:FindFirstChildWhichIsA("MeshPart")
    if preview then return object end
    object.Parent=m.deposits
    e.model=object
    e.spawned=true
end

-- Check the voxels intersecting the visible ore before granting it.
function M.restore(m,list,index)
    for _,e in list do
        local state=archive.status(m.archive,index,e.cell)
        if e.template then
            m.relics=m.relics or {}
            m.relics[index]=e
            if state==3 then
                e.collected=true
                exhibit(m,e.artifact,true)
            else
                -- Old automatic rewards remain in inventory. Recover the model once
                -- to unlock the pedestal without granting the item again.
                e.previouslyGranted=state==2 and m.owned and m.owned[e.artifact]==true
                render(m,e,index)
            end
        elseif state==2 then e.collected=true
        elseif state==1 then render(m,e,index)
        elseif e.extra and alreadyCleared(m,e) then
            e.collected=true
        end
    end
end

-- Sample the smooth terrain at the ore, not every corner of its grid-aligned box.
local terrainOnly=RaycastParams.new()
terrainOnly.FilterType=Enum.RaycastFilterType.Include
terrainOnly.FilterDescendantsInstances={workspace.Terrain}
local directions={V(1,0,0),V(0,1,0),V(0,0,1)}
for _,y in {-1,1} do
    for _,z in {-1,1} do table.insert(directions,V(1,y,z).Unit) end
end
-- Cache area-weighted surface probes in the ore's unscaled local frame.
-- Raycast inside a private world so the rig can test invisible deposits too.
local oreShells={}
local function shellFor(m,e,index,pose)
    local cached=oreShells[e.name]
    if cached then return cached end
    local model=render(m,e,index,true)
    local world=Instance.new("WorldModel")
    world.Parent=storage
    for _,p in model:GetChildren() do
        if p:IsA("BasePart") then p.CFrame=pose:ToObjectSpace(p.CFrame) end
    end
    model.Parent=world
    local shell={total=0}
    local directions3={Vector3.xAxis,Vector3.yAxis,Vector3.zAxis}
    local low,high=V(100,100,100),V(-100,-100,-100)
    for _,p in model:GetChildren() do
        if not p:IsA("BasePart") then continue end
        local cf,size=p.CFrame,p.Size
        local ext=(cf.RightVector:Abs()*size.X+cf.UpVector:Abs()*size.Y+cf.LookVector:Abs()*size.Z)*.5
        low=low:Min(cf.Position-ext)
        high=high:Max(cf.Position+ext)
    end
    local mid,h=(low+high)*.5,(high-low)*.5
    local grid=5
    for i,n in directions3 do
        local u,v=directions3[i%3+1],directions3[(i+1)%3+1]
        local a,b,c=h:Dot(u),h:Dot(v),h:Dot(n)
        for x=1,grid do for y=1,grid do
            local start=mid+u*(a*((2*x-1)/grid-1))+v*(b*((2*y-1)/grid-1))
            for sign=-1,1,2 do
                local offset=n*(sign*(c+.5))
                local hit=world:Raycast(start+offset,-2*offset)
                if hit then
                    local normal=hit.Normal:Abs()
                    local weight=a*b/(normal.X+normal.Y+normal.Z)
                    table.insert(shell,{hit.Position/e.scale,weight})
                    shell.total+=weight
                end
            end
        end end
    end
    world:Destroy()
    if shell.total>0 then oreShells[e.name]=shell end
    return shell
end

-- Sample the smooth surface between 4-stud voxel centres, including liquids.
local function exposedAt(points,total,isOpen)
    if total<=0 then return false end
    local covered=0
    for _,sample in ipairs(points) do
        if not isOpen(sample[1]) then
            covered+=sample[2]
            if covered>total*.2+1e-7 then return false end
        end
    end
    return true
end
local function oreReady(m,e,index)
    local pose=depositPose(m,e,index)
    local radius=Vector3.one*(3.2*e.scale+2.1)
    local region=Region3.new(e.pos-radius,e.pos+radius):ExpandToGrid(4)
    local data=workspace.Terrain:ReadVoxelChannels(region,4,{"SolidOccupancy","LiquidOccupancy"})
    local solid,liquid=data.SolidOccupancy,data.LiquidOccupancy
    local first=region.CFrame.Position-region.Size*.5+V(2,2,2)
    local shell=shellFor(m,e,index,pose)
    local function open(point)
        local p=(pose:PointToWorldSpace(point*e.scale)-first)*.25
        local q=p:Floor()
        local t=p-q
        local sum=0
        for dx=0,1 do
            local x=q.X+1+dx
            local wx=if dx==0 then 1-t.X else t.X
            for dy=0,1 do
                local y=q.Y+1+dy
                local w=wx*(if dy==0 then 1-t.Y else t.Y)
                local a,b=solid[x][y],liquid[x][y]
                local z=q.Z+1
                sum+=w*(math.min(1,a[z]+b[z])*(1-t.Z)+math.min(1,a[z+1]+b[z+1])*t.Z)
            end
        end
        return sum<.5
    end
    return exposedAt(shell,shell.total,open)
end

local function uncovered(m,e,index,origin)
    local model=e.model
    local cf,size=model:GetBoundingBox()
    local pos=cf.Position
    local toOre=pos-origin
    if toOre.Magnitude>.01 and workspace:Raycast(origin,toOre,terrainOnly) then return false end
    if e.name~="SharedGem" then return oreReady(m,e,index) end
    -- Shared gems retain their existing centre and bounding checks.
    local low=V(math.floor(pos.X/4),math.floor(pos.Y/4),math.floor(pos.Z/4))*4
    local region=Region3.new(low,low+V(4,4,4))
    local cells=workspace.Terrain:ReadVoxelChannels(region,4,{"SolidOccupancy","LiquidOccupancy"})
    if cells.SolidOccupancy[1][1][1]>=.5 or cells.LiquidOccupancy[1][1][1]>=.5 then return false end
    for _,axis in directions do
        local offset=cf:VectorToWorldSpace(axis*size*.5)
        if workspace:Raycast(pos,offset,terrainOnly) or workspace:Raycast(pos,-offset,terrainOnly) then return false end
    end
    return true
end

-- Only confirmed automatic sales are eligible. Limit the cosmetic payload per frame.
local payoutCash=require(game.ReplicatedStorage.ToolCatalog).cash
local pendingOre={}
local function notifyOre(player,e)
 if not catalog.byKey[e.name] then return end
 local batch=pendingOre[player]
 if not batch then
  batch={total=0,gems=0,units=0,items={}}
  pendingOre[player]=batch
  task.defer(function()
   pendingOre[player]=nil
   if player.Parent==game.Players then
    game.ReplicatedStorage.HUD16Action:FireClient(player,"oresMined",batch)
   end
  end)
 end
 batch.total=payoutCash.add(batch.total,e.coinPayout or 0)
 batch.gems+=e.gemPayout or 0
 batch.units+=e.units or 1
 if batch.items[1] and batch.items[1].key~=e.name then batch.mixed=true end
 if #batch.items<6 then table.insert(batch.items,{key=e.name,pos=e.pos}) end
end

local function award(m,e,index,player,fromDig,sell)
    if e.name=="SharedGem" and (not m.owner or hud.Host(player)~=m.owner or hud.Mine(m.owner)~=m.archive) then return end
    if e.previouslyGranted then
        e.collected=true
    elseif sell and e.name~="SharedGem" then
        if not sell(e) then return end
    elseif not hud.Collect(player,e,fromDig,sell~=nil) then
        return
    else
        notifyOre(player,e)
    end
    if m.archive then archive.mark(m.archive,index,e.cell,true,e.template~=nil) end
    if e.name=="SharedGem" and not e.previouslyGranted and e.gemPayout then
        game.ReplicatedStorage.HUD16Action:FireClient(player,"gemMined",e.gemPayout,e.pos,e.name)
    end
    if e.model then e.model:Destroy() e.model=nil end
end

-- Recheck exposed ores after reconnects or freeing bag space, even without a new dig.
-- Cache projected surface samples on the actual relic collision mesh.
local TARGET=70
local function surface(e)
    local h=e.half
    if math.abs(math.sin(e.angle))>.5 then h=V(h.Z,h.Y,h.X) end
    local region=Region3.new(e.pos-h-Vector3.one,e.pos+h+Vector3.one):ExpandToGrid(4)
    local lo=region.CFrame.Position-region.Size*.5
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Include
    params.FilterDescendantsInstances={e.model}
    local cells,total={},0
    local function sample(pos,weight)
        local index=((pos-lo)/4):Floor()+Vector3.one
        cells[index]=(cells[index] or 0)+weight
        total+=weight
    end
    local axes={Vector3.xAxis,Vector3.yAxis,Vector3.zAxis}
    for i,n in axes do
        local u,v=axes[i%3+1],axes[(i+1)%3+1]
        local a,b,c=h:Dot(u),h:Dot(v),h:Dot(n)
        local nx=math.clamp(math.ceil(a/2),4,12)
        local ny=math.clamp(math.ceil(b/2),4,12)
        for x=1,nx do for y=1,ny do
            local center=e.pos+u*(a*((2*x-1)/nx-1))+v*(b*((2*y-1)/ny-1))
            for sign=-1,1,2 do
                local offset=n*(sign*(c+1))
                local hit=workspace:Raycast(center+offset,-2*offset,params)
                if hit then sample(hit.Position+hit.Normal*.12,a*b/(nx*ny)) end
            end
        end end
    end
    -- A non-queryable asset still has a measurable outer shell.
    if total==0 then
        for x=-2,2 do for y=-2,2 do for z=-2,2 do
            if math.max(math.abs(x),math.abs(y),math.abs(z))==2 then sample(e.pos+h*V(x,y,z)*.5,1) end
        end end end
    end
    return {region=region,lo=lo,cells=cells,total=total}
end
local function exposure(m,e)
    e.surface=e.surface or surface(e)
    local s=e.surface
    local data=workspace.Terrain:ReadVoxelChannels(s.region,4,{"SolidOccupancy","LiquidOccupancy"})
    local visible=0
    for p,w in s.cells do
        if -(s.lo.Y+4*p.Y-2)<=m.loaded then
            local occupied=data.SolidOccupancy[p.X][p.Y][p.Z]+data.LiquidOccupancy[p.X][p.Y][p.Z]
            visible+=w*math.clamp(1-occupied,0,1)
        end
    end
    local percent=math.clamp(math.floor(100*visible/s.total+1e-6),0,100)
    e.exposed=percent
    return percent
end
local function offer(m,e,index)
    if not e.model or e.collected then return end
    local percent=exposure(m,e)
    if e.offered then
        e.recoveryPrompt.Enabled=percent>=TARGET
        return
    end
    if percent<TARGET then return end
    e.offered=true
    local model=e.model
    local prompt=Instance.new("ProximityPrompt")
    prompt.Name="RecoverRelic"
    e.recoveryPrompt=prompt
    prompt.ActionText=e.previouslyGranted and "전시용 회수" or "유물 회수"
    prompt.ObjectText=e.label
    prompt.HoldDuration=.35
    prompt.RequiresLineOfSight=false
    -- A full-width cut can leave the fossil suspended over a 64-stud drop.
    prompt.MaxActivationDistance=235
    prompt.Triggered:Connect(function(player)
        if e.collected or not m.ready or e.model~=model or model.Parent~=m.deposits then return end
        if not m.owner or hud.Host(player)~=m.owner or player:GetAttribute("Site")~=m.plot.Name then return end
        if m.plot:GetAttribute("Occupant")~=m.owner.Name then return end
        local ch=player.Character
        local root=ch and ch:FindFirstChild("HumanoidRootPart")
        local hum=ch and ch:FindFirstChildOfClass("Humanoid")
        if not root or not hum or hum.Health<=0 then return end
        local p=root.Position
        if math.abs(p.X-m.x)>76 or math.abs(p.Z-m.z)>76 or (p-e.pos).Magnitude>235 then return end
        if exposure(m,e)<TARGET then prompt.Enabled=false e.checked=nil return end
        award(m,e,index,player)
        if e.collected then
            exhibit(m,e.artifact,true)
            hud.RefreshRelics(m.owner,e.artifact)
        end
    end)
    local socket=Instance.new("Attachment")
    socket.Name="RecoveryPoint"
    socket.Parent=model:FindFirstChildWhichIsA("BasePart")
    socket.WorldPosition=e.pos
    prompt.Parent=socket
    local rim=Instance.new("Highlight")
    rim.Name="Excavated"
    rim.DepthMode=Enum.HighlightDepthMode.Occluded
    rim.FillTransparency=.92
    rim.OutlineColor=Color3.fromRGB(255,213,100)
    rim.Parent=model
end

local function scanRelics(m,depth,player,origin)
    for i=math.max(0,math.floor((depth-235)/64)),math.floor((depth+235)/64) do
        local e=m.relics and m.relics[i]
        if e and e.model and not e.collected and (origin-e.pos).Magnitude<=235 then
            if not e.checked or e.checkedDepth~=m.loaded then
                e.checked=true
                e.checkedDepth=m.loaded
                offer(m,e,i)
            end
            local rig=m.plot:FindFirstChild("VerticalExcavator1")
            if (e.exposed or 0)>0 or (rig and rig:GetAttribute("BlockedRelic")==e.artifact) then
                game.ReplicatedStorage.HUD16Action:FireClient(player,"relicExposure",e.artifact,e.exposed or 0,TARGET)
            end
        end
    end
end

function M.pickupNearby(m,player,origin)
    scanRelics(m,-origin.Y,player,origin)
    local depth=-origin.Y
    if depth<MIN_ORE_DEPTH-10 then return end
    for i=math.max(0,math.floor((depth-10)/64)),math.floor((depth+10)/64) do
        local list=m.layouts[i]
        if not list then continue end
        for _,e in list do
            if not e.template and e.model and not e.collected and (origin-e.pos).Magnitude<=(if e.name=="SharedGem" then 6 else 10)
                and uncovered(m,e,i,origin) then
                award(m,e,i,player)
            end
        end
    end
end

function M.sweep(m,top,bottom,player)
    if m.owner~=player or not hud.IsMineAdmin(player) then return end
    local batch={}
    for i=math.max(0,math.floor((top-64)/64)),math.floor((bottom+64)/64) do
        for _,e in m.layouts[i] or {} do
            if e.collected then continue end
            local depth=-e.pos.Y
            if e.template then
                if depth-e.half.Y>=bottom or depth+e.half.Y<=top then continue end
                e.clear=nil
                offer(m,e,i)
                continue
            elseif e.name=="SharedGem" then
                if depth<top or depth>=bottom then continue end
            elseif depth<top-3.2*e.scale or depth>=bottom then continue
            elseif not oreReady(m,e,i) then
                if not e.spawned then
                    render(m,e,i)
                    if m.archive then archive.mark(m.archive,i,e.cell,false) end
                end
                continue
            end
            table.insert(batch,e)
        end
    end
    hud.CollectLayer(player,batch)
    local gems=0
    for _,e in batch do
        if e.collected then
            if e.name=="SharedGem" then gems+=e.gemPayout or 0 else notifyOre(player,e) end
            archive.mark(m.archive,math.floor(-e.pos.Y/64),e.cell,true)
            if e.model then e.model:Destroy() e.model=nil end
        end
    end
    if gems>0 then game.ReplicatedStorage.HUD16Action:FireClient(player,"gemMined",gems,nil,"SharedGem") end
end

-- Separating axes for the square drill cut and each tilted deposit part.
local axes={Vector3.xAxis,Vector3.yAxis,Vector3.zAxis}
local function intersectsCut(part,center,half)
    local cf=part.CFrame
    local delta=cf.Position-center
    local h=part.Size*.5
    local function separated(axis)
        local localAxis=cf:VectorToObjectSpace(axis):Abs()
        return math.abs(delta:Dot(axis))>half:Dot(axis:Abs())+h:Dot(localAxis)
    end
    for _,axis in axes do
        if separated(axis) then return false end
    end
    for _,axis in axes do
        local edge=cf:VectorToWorldSpace(axis)
        if separated(edge) then return false end
        for _,world in axes do
            if separated(edge:Cross(world)) then return false end
        end
    end
    return true
end

-- The live bore has rounded, eroded edges. Match its voxel coverage
-- even on retries where the terrain occupancy is already zero.
local function touchesBore(part,center,half,margin)
    if not intersectsCut(part,center,half) then return false end
    if not margin then return true end
    local radius=part.Size.Magnitude*.5
    local lower=(part.Position-Vector3.one*radius):Max(center-half)
    local upper=(part.Position+Vector3.one*radius):Min(center+half)
    for x=math.floor(lower.X/4)*4+2,math.floor(upper.X/4)*4+2,4 do
        for z=math.floor(lower.Z/4)*4+2,math.floor(upper.Z/4)*4+2,4 do
            if margin(x-center.X,z-center.Z,center.Y,half.X)<=-2 then continue end
            local p=V(x,center.Y,z)
            local lo=(p-Vector3.one*2):Max(center-half)
            local hi=(p+Vector3.one*2):Min(center+half)
            if hi.X>lo.X and hi.Z>lo.Z and intersectsCut(part,(lo+hi)*.5,(hi-lo)*.5) then return true end
        end
    end
    return false
end

local function rigTouches(m,e,index,center,half,margin)
    -- A rotated 3.6-stud cube fits inside this sphere, including large ores.
    local gap=((e.pos-center):Abs()-half):Max(Vector3.zero)
    if gap.Magnitude>math.sqrt(3)*1.8*e.scale then return false end
    local model=e.model or render(m,e,index,true)
    local hit=false
    for _,part in model:GetChildren() do
        if part:IsA("BasePart") and touchesBore(part,center,half,margin) then
            hit=true
            break
        end
    end
    if not e.model then model:Destroy() end
    return hit
end

function M.reveal(m,center,player,rigHalf,fromDig,sell,margin)
    local cutHalf=if rigHalf then V(rigHalf,2,rigHalf) else nil
    local depth=-center.Y
    for i=math.max(0,math.floor((depth-80)/64)),math.floor((depth+80)/64) do
        local e=m.relics and m.relics[i]
        if e then e.checked=nil end
    end
    for i=math.max(0,math.floor((depth-16)/64)),math.floor((depth+16)/64) do
        local list=m.layouts[i]
        if list then
            for _,e in ipairs(list) do
                if not e.template and not e.collected then
                    local distance=(e.pos-center).Magnitude
                    if cutHalf then
                        if player and rigTouches(m,e,i,center,cutHalf,margin) then
                            if e.name=="SharedGem" or oreReady(m,e,i) then
                                award(m,e,i,player,fromDig,sell)
                            elseif not e.spawned then
                                render(m,e,i)
                                if m.archive then archive.mark(m.archive,i,e.cell,false) end
                            end
                        end
                        continue
                    end
                    if distance>16 then continue end
                    if not e.spawned then
                        render(m,e,i)
                        if m.archive then archive.mark(m.archive,i,e.cell,false) end
                    end
                    if player then
                        local ready=distance<=(if e.name=="SharedGem" then 14 else 16) and uncovered(m,e,i,center)
                        if ready then award(m,e,i,player,fromDig,sell) end
                    end
                end
            end
        end
    end
end
return M
