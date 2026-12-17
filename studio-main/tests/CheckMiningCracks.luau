-- Edit only. Exercise the installed server cutter with synthetic terrain,
-- followed by the actual client decoder and a pair of neighboring sloped cells.
assert(not game.RunService:IsRunning())
local src=game.ServerScriptService.DigServer.Source
local scripts=game.StarterPlayer.StarterPlayerScripts
local client=scripts.DigClient.Source
local function slice(s,a,b)
    local first=assert(s:find(a,1,true))
    return s:sub(first,assert(s:find(b,first,true))-1)
end
local m=Instance.new("ModuleScript")
m.Source=[===[
local V=Vector3.new
local DEPTH,HALF=20000,75
local function noop() end
local hud={BeginDig=function() return function(_,amount) return amount end,noop end,RecordDig=noop}
local extend=noop
local archive={write=noop}
local deposits={reveal=noop}
local tools=require(game.ReplicatedStorage.ToolCatalog:Clone())
local scale=require(game.ReplicatedStorage.MineScale:Clone())
local resourceBySlot={[1]="Terrain_Soil"}
local liquid=false
local terrain={WriteVoxelChannels=noop}
function terrain:ReadVoxelChannels(region)
    local size=region.Size/4
    local origin=region.CFrame.Position-region.Size*.5
    local function channel(value)
        local data={}
        for x=1,size.X do
            data[x]={}
            for y=1,size.Y do
                data[x][y]=table.create(size.Z,if origin.Y+4*y==0 then value else 0)
            end
        end
        return data
    end
    return {SolidOccupancy=channel(liquid and 0 or 128/255),SolidMaterialIndex=channel(1),
        LiquidOccupancy=channel(liquid and 1 or 0)}
end
]===]..slice(src,"local function triangleCut","-- The rig cuts one grid-aligned")..
slice(client,"local function line(","local overlay=")..
slice(client,"local cracks={}","local function fracture("):gsub("local redraw=false","local redraw=true")..[===[
local point,n=V(-226,-.015625,-226),V(0,1,0)
local writes,grants,commits,records=0,0,0,0
function terrain:WriteVoxelChannels() writes+=1 end
hud.BeginDig=function()
    return function(_,amount)
        grants+=amount
        return amount
    end,function() commits+=1 end
end
hud.RecordDig=function() records+=1 end
local function fresh()
    return {x=-225,z=-225,cx=-224,cz=-224,wear={},archive={volume=0}}
end
local function cut(mine,id,level)
    return excavate(mine,{Position=point,Normal=n},nil,tools.tools[id],false,nil,level)
end
local marks
local cases=0
for _,id in {"Spade","LargeSpade","PowerSpade"} do
    for _,level in {1,5} do
        for _,key in {"Terrain_Soil","Terrain_Stone"} do
            resourceBySlot[1]=key
            local mine=fresh()
            local hits=tools.hits(tools.tools[id],key,2,level)
            assert(hits>=2)
            writes,grants,commits,records=0,0,0,0
            local previous=0
            for i=1,hits do
                local volume,_,progress,wet,broken,kind,_,packet=cut(mine,id,level)
                assert(not wet and kind==key:sub(9) and #packet>0)
                if i<hits then
                    assert(not broken and progress>previous and progress<1)
                    assert(volume==0 and mine.archive.volume==0 and writes+grants+commits+records==0)
                    for j=4,#packet,4 do assert(packet:byte(j)>0) end
                    if not marks then marks=packet end
                else
                    assert(broken and progress==1 and volume>0 and volume==mine.archive.volume)
                    assert(writes==1 and commits==1 and records==1 and grants==128*(#packet/4))
                    for j=4,#packet,4 do assert(packet:byte(j)==0) end
                    assert(next(mine.archive.damage)==nil)
                end
                previous=progress
            end
            cases+=1
        end
    end
end
resourceBySlot[1]="Terrain_Soil"
local pickVolume=cut(fresh(),"Pick",1)
assert(pickVolume>0)
assert(#marks>4 and #marks%4==0)
damageArea(point,n,marks)
local total=0
for cell,patch in cracks do
    assert(cell.Y==-2 and patch.level>=1 and patch.level<=8)
    total+=1
end
assert(total>1,"expected visible wear beyond the centre")
damageArea(point,n,string.char(128,128,128,0))
assert(not cracks[V(-226,-2,-226)] and next(cracks))
liquid=true
local wetVolume,_,_,wet,_,_,_,wetMarks=cut(fresh(),"Spade",1)
assert(wet and wetVolume>0 and #wetMarks==0)
local a,b,c,d=V(0,181,0),V(4,181,0),V(4,182,4),V(0,182,4)
local e,f=V(8,181,0),V(8,182,4)
local function check(seed,side)
    local count=0
    local crossing
    traceFace(side,8,seed,function(p,q)
        count+=1
        for _,v in {p,q} do
            assert(math.abs(v.Y-181-v.Z*.25-.048)<.001)
            if math.abs(v.X-4)<.001 and v.Z>1 and v.Z<3 then crossing=v end
        end
    end)
    assert(count>=12 and crossing)
    return crossing
end
local first=check(1,{a,b,c,d,n,a,b,c,a,c,d})
local second=check(2,{b,e,f,c,n,b,e,f,b,f,c})
assert((first-second).Magnitude<.001)
-- Low wear should reach a shared edge, but taper before untouched soil.
local center=V(2,178,2)
local adjacent=center+V(4,0,0)
local function edgeContact()
    local touched=false
    traceFace({a,b,c,d,n,a,b,c,a,c,d},1,1,function(p,q)
        if math.max(p.X,q.X)>=3.999 then touched=true end
    end,center)
    return touched
end
assert(not edgeContact())
cracks[adjacent]={parts={}}
assert(neighbourMask(center)~=0 and edgeContact())
eraseCrack(adjacent)
assert(neighbourMask(center)==0 and not edgeContact())
-- Keep the written occupancy between swings, so the test can continue
-- striking the same stone after the adjacent soil has been removed.
liquid=false
resourceBySlot[2]="Terrain_Stone"
local remaining,paid={},{}
local seam=V(-224,-32,-226)
local soilCell=V(-226,-34,-226)
local rockCell=V(-222,-34,-226)
local function position(region,x,y,z)
    return region.CFrame.Position-region.Size*.5+V(x-.5,y-.5,z-.5)*4
end
function terrain:ReadVoxelChannels(region)
    local size=region.Size/4
    local solid,slots,water={},{},{}
    for x=1,size.X do
        solid[x],slots[x],water[x]={},{},{}
        for y=1,size.Y do
            solid[x][y],slots[x][y],water[x][y]={},{},table.create(size.Z,0)
            for z=1,size.Z do
                local pos=position(region,x,y,z)
                local value=remaining[pos] or 0
                solid[x][y][z]=value
                slots[x][y][z]=if value==0 then 0 elseif pos==soilCell then 1 else 2
            end
        end
    end
    return {SolidOccupancy=solid,SolidMaterialIndex=slots,LiquidOccupancy=water}
end
function terrain:WriteVoxelChannels(region,_,data)
    for x,plane in data.SolidOccupancy do
        for y,row in plane do
            for z,value in row do
                local pos=position(region,x,y,z)
                if remaining[pos] then remaining[pos]=value end
            end
        end
    end
end
hud.BeginDig=function()
    return function(key,amount)
        paid[key]=(paid[key] or 0)+amount
        return amount
    end,noop
end
local mixed=0
for _,id in {"Spade","LargeSpade","PowerSpade"} do
    local tool=tools.tools[id]
    local soilHits=tools.hits(tool,"Terrain_Soil",34,1)
    local rockHits=tools.hits(tool,"Terrain_Stone",34,1)
    assert(rockHits>soilHits)
    for _,startOnSoil in {true,false} do
        local mine=fresh()
        remaining={[soilCell]=1,[rockCell]=1}
        paid={}
        for i=1,rockHits do
            local dirt=startOnSoil and i<=soilHits
            local hit={Position=seam+V(if dirt then -.2 else .2,0,0),Normal=n,
                Material=if dirt then scale.Palette.Soil.material else scale.Palette.Stone.material}
            local volume,_,_,_,_,_,_,packet=excavate(mine,hit,nil,tool,false,nil,1)
            assert(#packet==(if i<=soilHits then 8 else 4))
            assert(volume==(if i==soilHits or i==rockHits then 64 else 0))
            assert(remaining[soilCell]==(if i<soilHits then 1 else 0))
            assert(remaining[rockCell]==(if i<rockHits then 1 else 0))
            assert((paid.Terrain_Soil or 0)==(if i<soilHits then 0 else 255))
            assert((paid.Terrain_Stone or 0)==(if i<rockHits then 0 else 255))
            if i<rockHits then
                assert(math.abs(mine.archive.damage[(8*38+19)*38+18]/255-i/rockHits)<1e-7)
            end
            if i==soilHits then
                assert(packet:byte(4)==0 and packet:byte(8)>0)
            end
        end
        assert(next(mine.archive.damage)==nil)
        mixed+=1
    end
end
-- A fresh ore centre remains buried at >= 0.5 occupancy. Exercise both
-- horizontal and vertical faces, including the boundary of the 64-stud slab.
local trials=0
-- Use the installed pickup check. Simulate clear sight lines, so even
-- a small ore that fits inside one cell is protected by the terrain itself.
local function canCollect(host)
    local workspace={Terrain=terrain,Raycast=noop}
    local directions={Vector3.xAxis,Vector3.yAxis,Vector3.zAxis}
    local terrainOnly=nil
]===]..(function()
    local layout=game.ServerScriptService.DigServer.DepositLayout.Source
    local cached=layout:find("local function clearOfTerrain",1,true)
    return slice(layout,cached and "local function clearOfTerrain" or "local function uncovered","local function award(")
        .."local cached="..tostring(cached~=nil).."\n"
end)()..[===[
    local model={GetBoundingBox=function() return CFrame.new(host),V(3,3,3) end}
    return uncovered(if cached then {pos=host,model=model} else model,host+n*3)
end
for _,track in tools.tracks do
    for stage,id in track do
        if stage>2 and id~="PowerSpade" then continue end
        local spec=tools.tools[id]
        for _,normal in {n,Vector3.xAxis} do
            for _,level in {1,5} do
                local mine=fresh()
                local host=V(-226,-318,-226)
                local behind=host-normal*4
                local side=host+V(0,0,4)
                local hit={Position=host+normal*2,Normal=normal,Material=scale.Palette.Stone.material}
                remaining={[host]=1,[behind]=1,[side]=1}
                paid={}
                local hits=tools.hits(spec,"Terrain_Stone",318,level)
                for i=1,hits do
                    excavate(mine,hit,nil,spec,false,nil,level)
                    if i==1 then assert(remaining[host]>=.5 and not canCollect(host),id.." freed fresh ore") end
                    assert(remaining[behind]==1,id.." cut through the next layer")
                    if spec.row~=1 then assert(remaining[side]==1,id.." clipped side") end
                end
                assert(remaining[host]==0 and canCollect(host),id.." could not finish ore")
                trials+=1
            end
        end
    end
end
-- Shared damage survives archive round trips and transfers in both directions.
local A=require(game.ServerScriptService.MineArchive:Clone())
local mine=fresh()
mine.archive=A.new(89)
remaining={[soilCell]=1}
paid={}
local function hitAs(id,who)
    local hit={Position=soilCell+n*2,Normal=n,Material=scale.Palette.Soil.material}
    local _,_,progress=excavate(mine,hit,who,tools.tools[id],false,nil,1)
    return progress
end
local owner,guest={},{}
hitAs("Spade",owner)
assert(math.abs(hitAs("Spade",guest)-2/3)<1e-7 and remaining[soilCell]==1)
local http=game:GetService("HttpService")
mine.archive=A.open(http:JSONDecode(http:JSONEncode(A.pack(mine.archive))))
mine.wear={}
assert(math.abs(hitAs("Pick",guest)-(2/3+1/5))<1e-7)
assert(hitAs("Spade",owner)==1 and remaining[soilCell]==0)
assert(paid.Terrain_Soil==255 and next(mine.archive.damage)==nil)
assert(total==4)
return {oreCases=trials,mixed=mixed,shovelCases=cases,damaged=total,sharedEdge=true,liquidExcluded=true}
]===]
local result=require(m)
m:Destroy()
return result
