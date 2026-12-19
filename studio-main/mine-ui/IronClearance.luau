-- Axis-aligned swept volume. Water raycasts alone miss rays that start inside
-- terrain and thin residual water voxels on newly dug walls.
local terrain=workspace.Terrain
local V=Vector3.new
local axes={Vector3.xAxis,Vector3.zAxis,Vector3.yAxis}
local function boxes(a,b,margin,solid)
    local region=Region3.new(a:Min(b)-margin,b:Max(a)+margin):ExpandToGrid(4)
    local origin=region.CFrame.Position-region.Size*.5
    local c=terrain:ReadVoxelChannels(region,4,if solid then {"LiquidOccupancy","SolidOccupancy"} else {"LiquidOccupancy"})
    local result={}
    for i,plane in c.LiquidOccupancy do
        for j,row in plane do
            for k,w in row do
                local rock=solid and c.SolidOccupancy[i][j][k]>.1
                if not rock and w<=0 then continue end
                local lo=origin+V(i-1,j-1,k-1)*4
                local h=if rock then 4 else math.min(4,w*4+.16)
                result[#result+1]={lo-margin,lo+V(4,h,4)+margin}
            end
        end
    end
    return result
end
local function inside(p,box)
    local l,h=box[1],box[2]
    return p.X>l.X and p.X<h.X and p.Y>l.Y and p.Y<h.Y and p.Z>l.Z and p.Z<h.Z
end
local function clear(p,list)
    for _,box in list do if inside(p,box) then return false end end
    return true
end
local function slide(start,goal,list)
    local p=start
    for _,axis in axes do
        local origin=p:Dot(axis)
        local d=goal:Dot(axis)-origin
        if math.abs(d)<.0001 then continue end
        for _,box in list do
            local lo,hi=box[1]:Dot(axis),box[2]:Dot(axis)
            if not inside(p+axis*((lo+hi)*.5-origin),box) then continue end
            if d>0 and origin<=lo then d=math.min(d,math.max(0,lo-origin-.005))
            elseif d<0 and origin>=hi then d=math.max(d,math.min(0,hi-origin+.005)) end
        end
        p+=axis*d
    end
    return p
end
local function fit(goal,old,margin,solid)
    local list=boxes(old or goal,goal,margin,solid)
    if old and clear(old,list) then
        local nextPos=slide(old,goal,list)
        if clear(nextPos,list) then return nextPos end
        return old
    end
    if clear(goal,list) then return goal end
    -- On first contact, move out of an overlap by the shortest possible
    -- distance. Include the neighbours before accepting a corner correction.
    local around=boxes(goal-Vector3.one*3,goal+Vector3.one*3,margin,solid)
    local p=goal
    for pass=1,6 do
        local best,dist=nil,3.1
        for _,box in around do
            if not inside(p,box) then continue end
            for _,axis in axes do
                for i=1,2 do
                    local d=(box[i]-p):Dot(axis)+(if i==1 then -.01 else .01)
                    if math.abs(d)<dist then best=p+axis*d dist=math.abs(d) end
                end
            end
        end
        if not best or (best-goal).Magnitude>3 then break end
        p=best
        if clear(p,around) then return p end
    end
    return nil
end
local guard={}
local shoulder=V(1.76,1,1.76)
local center=Vector3.yAxis*1.86
function guard.body(previous,target)
    local point=fit(target+center,previous and previous+center,shoulder,false)
    return if point then point-center else previous or target
end
local lens=V(1.83,1.32,1.83)
function guard.eye(previous,wanted,root)
    local p=fit(wanted,previous,lens,true)
    if p and (p-root).Magnitude<=5 then return p end
    -- A newly opened low ceiling may not accommodate the full comfort margin.
    -- Retain a protected near plane even in the narrowest accessible passage.
    local small=V(1.18,.83,1.18)
    local q=fit(root+Vector3.yAxis*1.85,nil,small,true)
    if q then return q end
    local emergency=V(.76,.66,.76)
    local around=boxes(root-Vector3.one*8,root+Vector3.one*8,emergency,true)
    if previous and clear(previous,around) then return previous end
    local best,score=nil,math.huge
    local cell=(root/4):Floor()*4+Vector3.one*2
    for i=-1,1 do for j=-1,2 do for k=-1,1 do
        local candidate=cell+V(i,j,k)*4
        local cost=(candidate-wanted).Magnitude
        if cost<score and clear(candidate,around) then best,score=candidate,cost end
    end end end
    return best
end
return guard
