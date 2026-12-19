local guard=require(script.Parent:WaitForChild("IronClearance"))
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
