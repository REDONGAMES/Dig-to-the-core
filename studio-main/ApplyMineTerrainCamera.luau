-- Run in the mine Studio command bar in Edit mode. Mirrors mine-ui sources.
assert(game.PlaceId == 101836088541822 and game.GameId == 10785962084)
assert(not game:GetService("RunService"):IsRunning())
local scripts = game.StarterPlayer.StarterPlayerScripts
local editor = game:GetService("ScriptEditorService")
local function install(name, class, source)
    local obj = scripts:FindFirstChild(name) or Instance.new(class)
    assert(obj.ClassName == class, name)
    obj.Name = name
    if obj.Parent then
        editor:UpdateSourceAsync(obj, function() return source end)
    else
        obj.Source = source
        obj.Parent = scripts
    end
end
install("IronClearance", "ModuleScript", [==[-- Axis-aligned swept volume. Water raycasts alone miss rays that start inside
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
]==])
install("IronSurfaceSwim", "LocalScript", [==[local guard=require(script.Parent:WaitForChild("IronClearance"))
-- Local character physics: allow a shallow swimming draft, but no diving.
local run=game:GetService("RunService")
local player=game.Players.LocalPlayer
local scale=require(game.ReplicatedStorage:WaitForChild("MineScale"))
local terrain=workspace.Terrain
local upper=scale.Layers[2].bottom-scale.BlendWidth
local lower=scale.Layers[3].bottom+scale.BlendWidth
local up=Vector3.yAxis
local draft=.34
local ironWalls=RaycastParams.new()
ironWalls.FilterType=Enum.RaycastFilterType.Include
ironWalls.FilterDescendantsInstances={terrain}
ironWalls.IgnoreWater=false

-- Inspect only the column under the root. A cut immediately removes support.
-- Never use water above an empty cell as a floor.
local function surfaceAt(pos)
    local base=(pos/4):Floor()*4
    local channel=terrain:ReadVoxelChannels(Region3.new(base,base+Vector3.new(4,32,4)),4,{"LiquidOccupancy","SolidOccupancy"})
    local liquid=channel.LiquidOccupancy[1]
    local solid=channel.SolidOccupancy[1]
    if liquid[1][1]<=.01 or pos.Y>=base.Y+4*liquid[1][1] then return nil end
    for i=1,8 do
        local y=base.Y+(i-1)*4
        if solid[i][1]>.1 then return false end
        local fill=liquid[i][1]
        if fill<.99 then return y+fill*4 end
    end
    return false
end

local function controller()
    local turning,auto,heading,lean
    local function releaseTurn()
        if turning and turning.Parent then turning.AutoRotate=auto end
        turning,heading,lean=nil,nil,0
    end
    script.Destroying:Connect(releaseTurn)
    local lastRoot,lastPos,lastWater
    local phase,impact,age,fallSpeed=0,0,1,0
    return function(root,hum,dt)
        if not root or not hum or hum.Health<=0 or root.Anchored or hum.SeatPart
            or -root.Position.Y<upper or -root.Position.Y>=lower then
            releaseTurn()
            lastRoot,lastPos,lastWater=nil,nil,nil
            age,fallSpeed=1,0
            return
        end
        local pos=root.Position
        if lastRoot~=root or (lastPos and (lastPos-pos).Magnitude>math.max(12,dt*200)) then
            lastPos=nil
            lastRoot=root
            lastWater,age,fallSpeed=nil,1,0
        end
        local v=root.AssemblyLinearVelocity
        local swept=guard.body(lastPos,pos)
        if (swept-pos).Magnitude>.001 then
            v=Vector3.new(if math.abs(swept.X-pos.X)>.001 then 0 else v.X,
                if math.abs(swept.Y-pos.Y)>.001 then 0 else v.Y,
                if math.abs(swept.Z-pos.Z)>.001 then 0 else v.Z)
            pos=swept
        end
        -- Sweep the swimmer's shoulders and the eye line separately. The
        -- underwater root alone cannot distinguish a floor from a side wall.
        if lastPos then
            local delta=pos-lastPos
            local flat=Vector3.new(delta.X,0,delta.Z)
            if flat.Magnitude>.0001 then
                local x,z=lastPos.X,lastPos.Z
                local function slide(axis,travel)
                    if math.abs(travel)<.0001 then return travel end
                    local unit=axis*math.sign(travel)
                    local allowed=math.abs(travel)
                    local origin=Vector3.new(x,math.min(pos.Y,lastPos.Y),z)
                    for _,level in {.96,1.85,2.40} do
                        local hit=workspace:Raycast(origin+up*level,unit*(allowed+1.74),ironWalls)
                        if hit and hit.Material==Enum.Material.Water then
                            allowed=math.min(allowed,math.max(0,hit.Distance-1.74))
                        end
                    end
                    return allowed*math.sign(travel)
                end
                local dx=slide(Vector3.xAxis,flat.X)
                x+=dx
                local dz=slide(Vector3.zAxis,flat.Z)
                z+=dz
                if math.abs(dx-flat.X)>.0001 or math.abs(dz-flat.Z)>.0001 then
                    v=Vector3.new(if math.abs(dx-flat.X)>.0001 then 0 else v.X,v.Y,if math.abs(dz-flat.Z)>.0001 then 0 else v.Z)
                    pos=Vector3.new(x,pos.Y,z)
                end
            end
        end
        -- Treat the sides and underside of liquid cells as boundaries, even
        -- if the centre of the character has not entered water yet.
        local base=(pos/4):Floor()*4
        local near=terrain:ReadVoxelChannels(Region3.new(base-Vector3.one*4,base+Vector3.one*8),4,{"LiquidOccupancy"}).LiquidOccupancy
        local x,y,z=pos.X,pos.Y,pos.Z
        local vx,vy,vz=v.X,v.Y,v.Z
        local contact=false
        if lastPos then
            for i=1,3 do for k=1,3 do
                local a,b=base.X+4*(i-2),base.Z+4*(k-2)
                if x<=a-1.72 or x>=a+5.72 or z<=b-1.72 or z>=b+5.72 then continue end
                for j=1,3 do
                    local fill=near[i][j][k]
                    if fill<=.01 then continue end
                    local low=base.Y+4*(j-2)
                    local high=low+fill*4
                    if high<=y+.78 or low>=y+2.70 then continue end
                    if lastPos.Y>=high-.68 and y<lastPos.Y and lastPos.X>=a and lastPos.X<a+4 and lastPos.Z>=b and lastPos.Z<b+4 then continue end
                    contact=true
                    if lastPos.Y<low-.65 and y>=lastPos.Y and lastPos.X>=a and lastPos.X<a+4 and lastPos.Z>=b and lastPos.Z<b+4 then
                        y=math.min(y,low-2.70)
                        vy=math.min(0,vy)
                    elseif lastPos.X<a and x>=a-1.72 then
                        x=a-1.72 vx=math.min(0,vx)
                    elseif lastPos.X>=a+4 and x<=a+5.72 then
                        x=a+5.72 vx=math.max(0,vx)
                    elseif lastPos.Z<b and z>=b-1.72 then
                        z=b-1.72 vz=math.min(0,vz)
                    elseif lastPos.Z>=b+4 and z<=b+5.72 then
                        z=b+5.72 vz=math.max(0,vz)
                    end
                end
            end end
        end
        pos=Vector3.new(x,y,z)
        v=Vector3.new(vx,vy,vz)
        local height=surfaceAt(pos)
        if lastPos and (height==false or (height and height>lastPos.Y+1.1)) then
            pos=lastPos
            v=Vector3.zero
            height=surfaceAt(pos)
        end
        if height then
            if not lastWater or height<lastWater-1 then
                impact=math.clamp((math.max(fallSpeed,-v.Y)-4)*.018,0,.29)
                age=0
            end
            local speed=math.min(1,Vector3.new(v.X,0,v.Z).Magnitude/10)
            phase=(phase+dt*(3.6+speed*3))%(2*math.pi)
            age+=dt
            local t=math.min(1,age/.48)
            local dip=impact*math.sin(math.pi*t^.65)^2
            local wave=(.025+.045*speed)*math.sin(phase)*t
            local floor=height-draft-dip+wave
            if pos.Y<=floor or (t<1 and impact>.01 and v.Y<3 and not hum.Jump and height-pos.Y>.12) then
                pos+=up*math.clamp(floor-pos.Y,-dt*4,math.huge)
                if v.Y<0 or (t<1 and v.Y<3 and not hum.Jump) then v=Vector3.new(v.X,0,v.Z) end
            end
        end
        if contact and not height and hum:GetState()==Enum.HumanoidStateType.Swimming then
            -- Water against the head or shoulder is not support under the feet.
            -- Let the player slide down the wall, keeping lateral movement.
            if surfaceAt(pos-up*.65)==nil then
                v=Vector3.new(v.X,math.min(v.Y,-4),v.Z)
            end
        end
        lastWater=height
        fallSpeed=if height then 0 else math.max(0,-v.Y)
        pos=guard.body(lastPos,pos)
        local correction=pos-root.Position
        local frame=root.CFrame
        local tilt=frame.UpVector
        if hum:GetState()==Enum.HumanoidStateType.Swimming and height then
            if turning~=hum then
                releaseTurn()
                turning,auto=hum,hum.AutoRotate
            end
            hum.AutoRotate=false
            local move=hum.MoveDirection
            local flat=Vector3.new(move.X,0,move.Z)
            local moving=flat.Magnitude>.04
            local front=frame.LookVector
            local cam=workspace.CurrentCamera
            local idle=cam and cam.CFrame.LookVector or front
            local direction=if moving then flat else Vector3.new(idle.X,0,idle.Z)
            local desired=if direction.Magnitude>.01 then math.atan2(-direction.X,-direction.Z) else heading or 0
            if not heading then heading=desired end
            local angle=desired-heading
            heading+=math.atan2(math.sin(angle),math.cos(angle))*(1-math.exp(-dt*22))
            lean+=((if moving then .72 else .08)-lean)*(1-math.exp(-dt*12))
            root.CFrame=CFrame.new(pos)*CFrame.Angles(0,heading,0)*CFrame.Angles(-lean,0,0)
            root.AssemblyAngularVelocity=Vector3.zero
        else
            releaseTurn()
            if height and tilt.Y<.68 then
            -- Keep the head above the surface without constraining yaw.
            local axis=tilt:Cross(up)
            local angle=math.acos(math.clamp(tilt.Y,-1,1))-math.acos(.68)
            root.CFrame=CFrame.new(pos)*CFrame.fromAxisAngle(if axis.Magnitude>.001 then axis.Unit else frame.RightVector,angle)*frame.Rotation
            local spin=root.AssemblyAngularVelocity
            root.AssemblyAngularVelocity=up*spin.Y
            elseif correction.Magnitude>.0001 then root.CFrame+=correction end
        end
        if v~=root.AssemblyLinearVelocity then root.AssemblyLinearVelocity=v end
        lastPos=pos
    end
end
local function blockedAbove(pos)
    local base=(pos/4):Floor()*4
    local wet=terrain:ReadVoxelChannels(Region3.new(base-Vector3.new(4,0,4),base+Vector3.new(8,8,8)),4,{"LiquidOccupancy"}).LiquidOccupancy
    for x=1,3 do for z=1,3 do
        local a,b=base.X+(x-2)*4,base.Z+(z-2)*4
        if pos.X<a-1.48 or pos.X>a+5.48 or pos.Z<b-1.48 or pos.Z>b+5.48 then continue end
        for y=1,2 do
            local low=base.Y+(y-1)*4
            local fill=wet[x][y][z]
            if fill>.01 and low+fill*4>pos.Y+.85 and low<pos.Y+3.1 then return true end
        end
    end end
    return false
end
local function surfaceInput(root,hum)
    if not root or not hum or hum.Health<=0 or root.Anchored or hum.SeatPart
        or -root.Position.Y<upper or -root.Position.Y>=lower then return end
    local swimming=hum:GetState()==Enum.HumanoidStateType.Swimming
    local move=hum.MoveDirection
    local v=root.AssemblyLinearVelocity
    local stopRise=(hum.Jump or swimming or v.Y>0) and blockedAbove(root.Position)
    if stopRise then
        hum.Jump=false
        if v.Y>0 then root.AssemblyLinearVelocity=Vector3.new(v.X,0,v.Z) end
    end
    if swimming and (move.Y<=0 or stopRise) then
        local flat=Vector3.new(move.X,0,move.Z)
        hum:Move(if flat.Magnitude>.04 then flat else Vector3.zero,false)
    end
end
local step=controller()
run.PreSimulation:Connect(function()
    local ch=player.Character
    if ch and player:GetAttribute("Site") then
        surfaceInput(ch:FindFirstChild("HumanoidRootPart"),ch:FindFirstChildOfClass("Humanoid"))
    end
end)
run.PostSimulation:Connect(function(dt)
    local ch=player.Character
    local root=ch and ch:FindFirstChild("HumanoidRootPart")
    local hum=ch and ch:FindFirstChildOfClass("Humanoid")
    step(if player:GetAttribute("Site") then root else nil,hum,dt)
end)
]==])
install("MineTerrainCamera", "LocalScript", [==[local guard=require(script.Parent:WaitForChild("IronClearance"))
local run=game:GetService("RunService")
local vr=game:GetService("VRService")
local player=game.Players.LocalPlayer
local scale=require(game.ReplicatedStorage:WaitForChild("MineScale"))
local terrain=workspace.Terrain
local function terrainFilter(ignore)
    local p=RaycastParams.new()
    p.FilterType=Enum.RaycastFilterType.Include
    p.FilterDescendantsInstances={terrain}
    p.IgnoreWater=ignore
    return p
end
local dry=terrainFilter(true)
local walls=terrainFilter(false)
local up=Vector3.yAxis
local lastArm,previous,heldY,lastFirst,lastDry
local safeEye
local function reset()
    safeEye=nil
    lastDry=nil
    lastArm,previous,heldY,lastFirst=nil,nil,nil,nil
    if script:GetAttribute("OutsideIron")~=nil then script:SetAttribute("OutsideIron",nil) end
end
-- Only use the first pocket above the swimmer. Never jump over a solid ceiling.
local function airColumn(pos)
    local base=(pos/4):Floor()*4
    local data=terrain:ReadVoxelChannels(Region3.new(base,base+Vector3.new(4,24,4)),4,{"LiquidOccupancy","SolidOccupancy"})
    local wet,solid=data.LiquidOccupancy[1],data.SolidOccupancy[1]
    local wetRoot=wet[1][1]>0 and pos.Y<base.Y+wet[1][1]*4
    local bottom
    for i=1,6 do
        local y=base.Y+(i-1)*4
        local fill=wet[i][1]
        if solid[i][1]>.1 then
            if bottom then return bottom,y,wetRoot end
            if i>1 then return nil,nil,wetRoot end
        elseif bottom then
            if fill>.02 then return bottom,y,wetRoot end
        elseif fill<.99 then
            bottom=y+fill*4
        end
    end
    return bottom,base.Y+24,wetRoot
end
local function shorten(origin,delta,filter)
    local length=delta.Magnitude
    if length<.001 then return 0 end
    local limit=length
    local hit=workspace:Spherecast(origin,.55,delta,filter)
    if hit then limit=math.min(limit,math.max(0,hit.Distance-(if hit.Material==Enum.Material.Water then 1.7 else .2))) end
    -- A sphere starting against a wall can miss it. Also check the centre line.
    local ray=workspace:Raycast(origin,delta,filter)
    if ray then limit=math.min(limit,math.max(0,ray.Distance-(if ray.Material==Enum.Material.Water then 2.25 else .8))) end
    return limit
end
-- Cast the padded camera against voxel boxes too. Smooth water can hide
-- a partially filled corner from both a ray and a sphere starting inside it.
local pad=Vector3.new(1.6,1,1.6)
local function clipBox(a,d,lo,hi,limit)
    local enter,exit=0,limit
    for i=1,3 do
        local v=if i==1 then d.X elseif i==2 then d.Y else d.Z
        local x=if i==1 then a.X elseif i==2 then a.Y else a.Z
        local l=if i==1 then lo.X elseif i==2 then lo.Y else lo.Z
        local h=if i==1 then hi.X elseif i==2 then hi.Y else hi.Z
        if math.abs(v)<.00001 then
            if x<=l or x>=h then return limit end
        else
            local t,u=(l-x)/v,(h-x)/v
            enter=math.max(enter,math.min(t,u))
            exit=math.min(exit,math.max(t,u))
            if enter>=exit then return limit end
        end
    end
    return math.max(0,enter-.04)
end
local function voxelLimit(pivot,dir,length,clearance)
    local pad=clearance or pad
    local start=0
    while start<length do
        local finish=math.min(start+24,length)
        local a,b=pivot+dir*start,pivot+dir*finish
        local region=Region3.new(a:Min(b)-pad,b:Max(a)+pad):ExpandToGrid(4)
        local base=region.CFrame.Position-region.Size*.5
        local cells=terrain:ReadVoxelChannels(region,4,{"LiquidOccupancy","SolidOccupancy"})
        for x,plane in cells.LiquidOccupancy do
            for y,row in plane do
                local rock=cells.SolidOccupancy[x][y]
                for z,w in row do
                    if w<=.01 and rock[z]<=.01 then continue end
                    local low=base+Vector3.new(x-1,y-1,z-1)*4
                    local height=if rock[z]>.01 then 4 else math.min(4,w*4+.16)
                    length=clipBox(pivot,dir,low-pad,low+Vector3.new(4,height,4)+pad,length)
                end
            end
        end
        start=finish
    end
    return length
end
local function resolve(pos,focus,offset,dt,swimming)
    local bottom,top,wetRoot=airColumn(pos)
    local inside=swimming or wetRoot
    local distance=offset.Magnitude
    local first=distance<=1
    if not previous or (pos-previous).Magnitude>10 or first~=lastFirst then
        lastArm,heldY,lastDry=nil,nil,nil
        safeEye=nil
    end
    previous,lastFirst=pos,first
    if not bottom or top-bottom<1.5 or bottom-pos.Y>16 then
        -- Retain the open side of the wall during a corner contact.
        if lastDry and (lastDry-pos).Magnitude<5 then
            return lastDry,lastDry,true
        end
        local safe=pos+up*.5
        return safe,safe,true
    end
    local minY=bottom+1.2
    local maxY=top-1.1
    if minY>maxY then minY,maxY=(bottom+top)*.5,(bottom+top)*.5 end
    local eyeHeight=if first then 2.55 else 1.55
    local target=math.clamp(pos.Y+eyeHeight,minY,maxY)
    if wetRoot and bottom-pos.Y<1.1 then
        -- Body motion stays below the camera. Pin eye height to the water line.
        target=math.clamp(bottom+eyeHeight-.30,minY,maxY)
    end
    if heldY and target<heldY then
        -- Follow normal falling immediately; damp only the last few studs at the surface.
        if swimming or target<minY+1.2 then
            target=math.min(target+.75,target+(heldY-target)*math.exp(-dt*11))
        end
    end
    heldY=math.clamp(target,minY,maxY)
    local pivot=Vector3.new(pos.X,heldY,pos.Z)
    -- Keep the pivot itself clear even when the avatar hugs a side wall.
    local base=(pivot/4):Floor()*4
    local sample=terrain:ReadVoxelChannels(Region3.new(base-Vector3.one*4,base+Vector3.one*8),4,{"LiquidOccupancy","SolidOccupancy"})
    local x,z=pivot.X,pivot.Z
    for i=1,3 do for k=1,3 do
        if i==2 and k==2 then continue end
        local lx,lz=base.X+(i-2)*4,base.Z+(k-2)*4
        if x<lx-1.65 or x>lx+5.65 or z<lz-1.65 or z>lz+5.65 then continue end
        for j=1,3 do
            local y=base.Y+(j-2)*4
            local h=if sample.SolidOccupancy[i][j][k]>.01 then 4 else 4*sample.LiquidOccupancy[i][j][k]
            if h>.04 and pivot.Y>y-1 and pivot.Y<y+h+1.2 then
                if i==1 then x=math.max(x,base.X+1.68) elseif i==3 then x=math.min(x,base.X+2.32) end
                if k==1 then z=math.max(z,base.Z+1.68) elseif k==3 then z=math.min(z,base.Z+2.32) end
                break
            end
        end
    end end
    pivot=Vector3.new(x,heldY,z)
    for _,axis in {Vector3.xAxis,Vector3.zAxis,up} do
        local left=workspace:Raycast(pivot,-axis*1.4,walls)
        local right=workspace:Raycast(pivot,axis*1.4,walls)
        if left or right then
            local lo=if left then left.Distance else 1.4
            local hi=if right then right.Distance else 1.4
            pivot+=axis*math.clamp((hi-lo)*.5,-.68,.68)
        end
    end
    if first then
        -- Keep the lens on the dry side of the open cell even when moving
        -- sideways with the camera pointed down at a newly excavated floor.
        local from=pos+up*math.min(1.15,math.max(0,pivot.Y-pos.Y))
        if pivot.Y>from.Y then
            local roof=workspace:Raycast(from,up*(pivot.Y-from.Y+.85),walls)
            if roof and roof.Material==Enum.Material.Water then
                pivot=Vector3.new(pivot.X,math.min(pivot.Y,math.max(from.Y,roof.Position.Y-1.05)),pivot.Z)
            end
        end
        local delta=pivot-from
        if delta.Magnitude>.01 then
            local obstruction=workspace:Raycast(from,delta,walls)
            if obstruction then pivot=from+delta.Unit*math.max(0,obstruction.Distance-.85) end
        end
    end
    local allowed=shorten(pivot,offset,walls)
    if allowed>.001 then allowed=voxelLimit(pivot,offset.Unit,allowed) end
    -- In narrow galleries keep extra room for the visual water mesh beside the arm.
    if allowed>7 then
        local unit=offset.Unit
        allowed=7+voxelLimit(pivot+unit*7,unit,allowed-7,Vector3.new(4.6,1.45,4.6))
    end
    if not first and lastArm then
        allowed=math.min(allowed,lastArm+math.max(10,allowed*3)*dt)
    end
    local dir=offset/math.max(distance,.001)
    local eye=pivot+dir*allowed
    -- The rendered surface can bulge between adjacent cells, particularly
    -- at diagonal joins. Keep the near plane away from it on all sides.
    do
        for attempt=1,4 do
            local blocked=false
            for _,v in {up,-up,Vector3.xAxis,-Vector3.xAxis,Vector3.zAxis,-Vector3.zAxis} do
                if workspace:Raycast(eye,v*.85,walls) then blocked=true break end
            end
            if not blocked or allowed<.01 then break end
            allowed=if attempt==4 then 0 else math.max(0,allowed-.9)
            eye=pivot+dir*allowed
        end
    end
    lastArm=allowed
    return pivot,eye,true
end
-- Leave room for the rendered water surface, which extends beyond the ray hit.
-- Translating along the aim ray keeps the centre target and the zoom unchanged.
local retreat=0
local function clearFace()
    retreat=0
end
local function closeFace(pivot,eye,look,dt)
    local hit=workspace:Raycast(eye,look*7,walls)
    local water=hit and hit.Material==Enum.Material.Water
    local distance=if water then hit.Distance else 7
    local wanted=math.clamp(2.65-distance,0,.55)
    retreat=math.max(wanted,wanted+(retreat-wanted)*math.exp(-dt*11))
    if retreat>.005 then
        local back=-look
        local room=shorten(eye,back*(retreat+2.25),walls)
        local travel=math.min(retreat,room)
        if travel>.001 then travel=voxelLimit(eye,back,travel) end
        retreat=travel
        local shift=back*travel
        eye+=shift
        pivot+=shift
    end
    return pivot,eye
end
local function protect(pos,pivot,eye)
    if safeEye and (safeEye-pos).Magnitude>10 then safeEye=nil end
    local nextEye=guard.eye(safeEye,eye,pos)
    if nextEye then
        safeEye=nextEye
        lastDry=nextEye
        return pivot+(nextEye-eye),nextEye
    end
    if safeEye then return pivot+(safeEye-eye),safeEye end
    return pivot,eye
end
local function update(dt)
    local camera=workspace.CurrentCamera
    local ch=player.Character
    local root=ch and ch:FindFirstChild("HumanoidRootPart")
    local hum=ch and ch:FindFirstChildOfClass("Humanoid")
    if not camera or not root or not hum or hum.Health<=0 or camera.CameraSubject~=hum
        or camera.CameraType~=Enum.CameraType.Custom or vr.VREnabled then clearFace() reset() return end
    local focus=camera.Focus.Position
    local offset=camera.CFrame.Position-focus
    local pos=root.Position
    local swimming=hum:GetState()==Enum.HumanoidStateType.Swimming
    if -pos.Y>=scale.Layers[2].bottom-scale.BlendWidth and -pos.Y<scale.Layers[3].bottom+scale.BlendWidth and player:GetAttribute("Site") then
        local pivot,eye,outside=resolve(pos,focus,offset,dt,swimming)
        if offset.Magnitude<=1 then
            pivot,eye=closeFace(pivot,eye,camera.CFrame.LookVector,dt)
            pivot,eye=protect(pos,pivot,eye)
        else
            clearFace()
        end
        if script:GetAttribute("OutsideIron")~=outside then script:SetAttribute("OutsideIron",outside) end
        camera.Focus+=pivot-focus
        camera.CFrame+=eye-camera.CFrame.Position
        return
    end
    clearFace()
    reset()
    if offset.Magnitude>1 then
        local length=shorten(focus,offset,dry)
        camera.CFrame+=offset.Unit*(length-offset.Magnitude)
    elseif swimming then
        local shift=up*shorten(camera.CFrame.Position,up*1.05,dry)
        camera.CFrame+=shift
        camera.Focus+=shift
    end
end
player.CharacterRemoving:Connect(reset)
run:BindToRenderStep("MineTerrainClearance",Enum.RenderPriority.Camera.Value+1,update)
-- Hide local obstructions only while the camera is up against the rig.
local masked={}
local effects={}
local function unmask()
    for obj,value in masked do
        if obj.Parent then
            if obj:IsA("BasePart") or obj:IsA("Decal") then
                if obj.LocalTransparencyModifier==1 then obj.LocalTransparencyModifier=value end
            elseif not obj.Enabled then obj.Enabled=value end
        end
    end
    table.clear(masked)
end
local function mask(model)
    for _,obj in model:GetDescendants() do
        if obj:IsA("BasePart") or obj:IsA("Decal") then
            if obj.LocalTransparencyModifier~=1 then
                masked[obj]=obj.LocalTransparencyModifier
                obj.LocalTransparencyModifier=1
            end
        elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Sparkles") then
            if obj.Enabled then effects[obj]=model obj.Enabled=false end
        end
    end
end
local function checkView()
    for obj,model in effects do
        if not obj:IsDescendantOf(model) or not model.Parent then
            if obj.Parent then obj.Enabled=true end
            effects[obj]=nil
        end
    end
    local cam=workspace.CurrentCamera
    local ch=player.Character
    local near=ch and cam and script:GetAttribute("OutsideIron") and cam.CameraType==Enum.CameraType.Custom and (cam.CFrame.Position-cam.Focus.Position).Magnitude<=1.35
    for obj,model in effects do
        if not near or (model~=ch and (model:GetPivot().Position-cam.CFrame.Position).Magnitude>=5) then
            obj.Enabled=true effects[obj]=nil
        end
    end
    if not near then return end
    local eye=cam.CFrame.Position
    mask(ch)
    for _,v in workspace:GetChildren() do
        if v:IsA("Model") and v:GetAttribute("CompanionOwner")==player.UserId and (v:GetPivot().Position-eye).Magnitude<5 then mask(v) end
    end
end
run:BindToRenderStep("IronUnmask",Enum.RenderPriority.Camera.Value-1,unmask)
run:BindToRenderStep("IronNearRig",Enum.RenderPriority.Last.Value-1,checkView)
script.Destroying:Connect(function()
    run:UnbindFromRenderStep("IronUnmask")
    run:UnbindFromRenderStep("IronNearRig")
    unmask()
    for obj in effects do if obj.Parent then obj.Enabled=true end end
end)
]==])
install("InnerCoreFill", "LocalScript", [==[-- Neutral bounce light on a fixed world grid in the solid inner core.
-- Stream distant lights out without moving light sources or changing Lighting.
local player=game.Players.LocalPlayer
local scale=require(game.ReplicatedStorage:WaitForChild("MineScale"))
local strata=require(game.ReplicatedStorage:WaitForChild("MineSimple14"))
local top=strata[13].top
local bottom=scale.Studs
local step,range=32,38
local lights={}
local function clear()
    for pos,part in lights do part:Destroy() lights[pos]=nil end
end
local function create(pos)
    local part=Instance.new("Attachment")
    part.Name="InnerCoreBounce"
    part.Parent=workspace.Terrain
    part.WorldPosition=pos
    local light=Instance.new("PointLight")
    light.Color=Color3.fromRGB(255,255,255)
    light.Brightness=.27
    light.Shadows=false
    light.Range=range
    light.Parent=part
    lights[pos]=part
end
local function update(pos,center)
    if not pos or not center or -pos.Y<top or -pos.Y>bottom+8 then clear() return end
    local origin=Vector3.new(center.X,-top-range,center.Z)
    local idx=((pos-origin)/step+Vector3.one*.5):Floor()
    local keep={}
    for x=math.max(-2,idx.X-2),math.min(2,idx.X+2) do
        for z=math.max(-2,idx.Z-2),math.min(2,idx.Z+2) do
            for y=math.max(0,-idx.Y-2),-idx.Y+2 do
                local point=origin+Vector3.new(x,-y,z)*step
                if -point.Y<=bottom+step and (point-pos).Magnitude<=74 then
                    keep[point]=true
                    if not lights[point] then create(point) end
                end
            end
        end
    end
    for point,part in lights do
        if not keep[point] then part:Destroy() lights[point]=nil end
    end
end
script.Destroying:Connect(clear)
local core=workspace:WaitForChild("Core52")
while script.Parent do
    local ch=player.Character
    local root=ch and ch:FindFirstChild("HumanoidRootPart")
    local plot=core:FindFirstChild(player:GetAttribute("Site") or "")
    local pad=plot and plot:FindFirstChild("DigSite")
    update(root and root.Position,pad and pad.Position)
    task.wait(.22)
end
]==])
game:GetService("ChangeHistoryService"):SetWaypoint("Install iron surface clearance and inner core fill")
