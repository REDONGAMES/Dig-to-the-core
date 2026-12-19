local guard=require(script.Parent:WaitForChild("IronClearance"))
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
