local player = game.Players.LocalPlayer
local input = game:GetService("UserInputService")
local remote = game.ReplicatedStorage:WaitForChild("Dig19200")
local mouse = player:GetMouse()
local layers=game.ReplicatedStorage:WaitForChild("MineScale")
local scale=require(layers)
local terrain=workspace.Terrain
-- White ore and violet gem rims in the player's active plot.
do
    local rims={}
    local function refreshOreRims(folder,camera)
        local list,keep={},{}
        if folder and camera then
            local origin=camera.CFrame.Position
            for _,model in folder:GetChildren() do
                local kind=model:GetAttribute("Kind")
                if not model:IsA("Model") or (kind~="Ore" and kind~="SharedGem") then continue end
                local part=model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart",true)
                if not part then continue end
                local distance=(part.Position-origin).Magnitude
                if distance>96 then continue end
                local _,visible=camera:WorldToViewportPoint(part.Position)
                if visible then table.insert(list,{model,distance}) end
            end
            table.sort(list,function(a,b) return a[2]<b[2] end)
            for i=1,math.min(48,#list) do keep[list[i][1]]=true end
        end
        for model,rim in rims do
            if not keep[model] or rim.Parent~=model then
                rim:Destroy()
                rims[model]=nil
            end
        end
        for model in keep do
            if not rims[model] then
                local rim=Instance.new("Highlight")
                rim.Name="PlotOreOutline"
                rim.Adornee=model
                rim.DepthMode=Enum.HighlightDepthMode.Occluded
                rim.FillTransparency=1
                rim.OutlineColor=if model:GetAttribute("Kind")=="SharedGem" then Color3.fromRGB(148,84,255) else Color3.new(1,1,1)
                rim.OutlineTransparency=0
                rim.Parent=model
                rims[model]=rim
            end
        end
    end
    task.spawn(function()
        while script.Parent do
            local core=workspace:FindFirstChild("Core52")
            local plot=core and core:FindFirstChild(player:GetAttribute("Site") or "")
            refreshOreRims(plot and plot:FindFirstChild("Deposits"),workspace.CurrentCamera)
            task.wait(.2)
        end
        refreshOreRims(nil,nil)
    end)
end
-- Preserve long free falls, but approach terrain at a speed the character solver can resolve.
do
    local run=game:GetService("RunService")
    local ray=RaycastParams.new()
    ray.FilterType=Enum.RaycastFilterType.Include
    ray.RespectCanCollide=true
    local site,descending,impact
    local function approach(speed,gap,dt)
        return math.min(speed,math.max(12,gap/math.max(.14,dt*2.5)))
    end
    local function canLand(hum)
        if not hum or hum.Health<=0 or hum.SeatPart or hum.Jump then return false end
        local state=hum:GetState()
        return state~=Enum.HumanoidStateType.Jumping and state~=Enum.HumanoidStateType.Swimming
            and state~=Enum.HumanoidStateType.Climbing
    end
    run.PreSimulation:Connect(function(dt)
        impact=nil
        local ch=player.Character
        local root=ch and ch:FindFirstChild("HumanoidRootPart")
        if not root or root.Anchored or not player:GetAttribute("Site") then descending=nil return end
        local v=root.AssemblyLinearVelocity
        local speed=-v.Y
        if speed<=0 or (speed<65 and descending~=root) then descending=nil return end
        local hum=ch:FindFirstChildOfClass("Humanoid")
        if not canLand(hum) then descending=nil return end
        descending=root
        local core=workspace:FindFirstChild("Core52")
        local plot=core and core:FindFirstChild(player:GetAttribute("Site"))
        if not plot then return end
        if site~=plot then
            site=plot
            ray.FilterDescendantsInstances={terrain,plot}
        end
        local pos=root.Position
        local feet=root.Size.Y*.5+hum.HipHeight+(hum.RigType==Enum.HumanoidRigType.R6 and 2 or 0)
        local reach=math.min(15000,math.max(48,speed*math.max(.24,dt*3)))
        local hit=workspace:Raycast(pos,-Vector3.yAxis*reach,ray)
        local distance=hit and hit.Distance or pos.Y+scale.Studs
        -- Cover both feet on ledges, even if the centre ray misses the floor.
        local span=math.clamp(root.Size.X*.72,.7,2)
        local edge=workspace:Blockcast(CFrame.new(pos),Vector3.new(span,.2,span),
            -Vector3.yAxis*math.min(reach,1023),ray)
        if edge and edge.Normal.Y>.25 then distance=math.min(distance,edge.Distance+.1) end
        local gap=distance-feet
        local target=approach(speed,gap,dt)
        if target<speed then root.AssemblyLinearVelocity=Vector3.new(v.X,-target,v.Z) end
        if gap<=math.max(2,target*dt+1) then impact=root end
    end)
    run.PostSimulation:Connect(function()
        local root=impact
        impact=nil
        if not root or root.Anchored or not root.Parent or root.Parent~=player.Character then return end
        local hum=root.Parent:FindFirstChildOfClass("Humanoid")
        if not canLand(hum) then return end
        local v=root.AssemblyLinearVelocity
        if v.Y>0 then
            root.AssemblyLinearVelocity=Vector3.new(v.X,0,v.Z)
            local spin=root.AssemblyAngularVelocity
            root.AssemblyAngularVelocity=Vector3.new(0,spin.Y,0)
        end
    end)
end

-- Roblox has one water shader. Keep its map settings outside underground liquid zones.
local simple14=require(game.ReplicatedStorage:WaitForChild("MineSimple14"))
local waterDefaults,waterKind
local function setLiquidView(kind)
    if kind==waterKind then return end
    waterKind=kind
    if kind then
        waterDefaults=waterDefaults or {terrain.WaterColor,terrain.WaterTransparency,terrain.WaterReflectance,terrain.WaterWaveSize,terrain.WaterWaveSpeed}
        terrain.WaterColor=Color3.fromHex(if kind=="Lava" then "E8521B" elseif kind=="DenseIron" then "CE4623" else scale.Palette[kind].hex)
        terrain.WaterTransparency=if kind=="Lava" then 0 else .39
        terrain.WaterReflectance=if kind=="Lava" then 0 else .15
        terrain.WaterWaveSize=if kind=="Lava" then .05 else .20
        terrain.WaterWaveSpeed=if kind=="Lava" then 4 else 18
    elseif waterDefaults then
        terrain.WaterColor,terrain.WaterTransparency,terrain.WaterReflectance,terrain.WaterWaveSize,terrain.WaterWaveSpeed=table.unpack(waterDefaults)
        waterDefaults=nil
    end
end
-- Bright Blender magma follows exposed water. The terrain owns collision and heat.
do
    local samples={}
    local width,period,step=5.8,8,2.4
    -- Radial fade follows the visible window as the tiled image scrolls.
    local fade=NumberSequence.new({
        NumberSequenceKeypoint.new(0,0),
        NumberSequenceKeypoint.new(.28,0),
        NumberSequenceKeypoint.new(.68,.54),
        NumberSequenceKeypoint.new(.92,.96),
        NumberSequenceKeypoint.new(1,1),
    })
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Include
    params.FilterDescendantsInstances={terrain}
    params.IgnoreWater=false
    local function make()
        local p=Instance.new("Part")
        p.Name="MoltenLava"
        p.Anchored=true
        p.CanCollide=false
        p.CanTouch=false
        p.CanQuery=false
        p.CastShadow=false
        p.Material=Enum.Material.Neon
        p.Transparency=1
        p.Color=Color3.fromRGB(237,65,15)
        p.Size=Vector3.new(3.19,3.19,.01)
        local gui=Instance.new("SurfaceGui",p)
        gui.Face=Enum.NormalId.Front
        gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize
        gui.CanvasSize=Vector2.new(192,192)
        gui.LightInfluence=0
        gui.Brightness=.98
        gui.ClipsDescendants=true
        local tex=Instance.new("ImageLabel",gui)
        tex.BackgroundTransparency=1
        tex.Image=""
        tex.ScaleType=Enum.ScaleType.Tile
        tex.ImageTransparency=.08
        tex.Size=UDim2.fromScale(4,4)
        local mask=Instance.new("UIGradient",tex)
        mask.Type=Enum.GradientType.Radial
        mask.Scale=.173
        mask.Transparency=fade
        return {p=p,tex=tex,mask=mask}
    end
    -- Reuse a bounded set of client-only crust fragments on exposed surfaces.
    local plates={}
    local models=game.ReplicatedStorage:FindFirstChild("BagDisplayModels")
    local stone=models and models:FindFirstChild("Obsidian")
    local function crust(s,index,seed)
        local item=plates[index]
        if not item then
            local p=stone and stone:Clone() or Instance.new("Part")
            p:ClearAllChildren()
            if p:IsA("MeshPart") then p.TextureID="" else p.Shape=Enum.PartType.Ball end
            p.Transparency=0
            p.Name="CoolingCrust"
            p.Anchored=true
            p.CanCollide=false
            p.CanTouch=false
            p.CanQuery=false
            p.CastShadow=false
            p.Material=Enum.Material.Basalt
            local edge=p:Clone()
            edge.Name="HotEdge"
            edge.Material=Enum.Material.Basalt
            edge.Parent=p
            item={p=p,edge=edge}
            plates[index]=item
        end
        local p,edge=item.p,item.edge
        local w=.24+seed*2.65
        local h=.18+seed*1.94
        p.Size=Vector3.new(w,.26+seed*.26,h)
        edge.Size=Vector3.new(w+.055,.17,h+.075)
        p.Color=Color3.fromRGB(50+seed*22,35+seed*7,37+seed*6)
        edge.Color=Color3.fromRGB(136,36+seed*22,14)
        item.cf=s.cf*CFrame.new(.62*math.sin(seed*27),.57*math.cos(seed*39),-.42)
            *CFrame.Angles(-math.pi/2,seed*8,.09*math.sin(seed*32))
        item.phase=seed*37
        p.Parent=workspace
    end
    local function animateCrust(t)
        for _,v in plates do
            local cf=v.cf*CFrame.new(.09*math.cos(t*.49+v.phase),.038*math.sin(t*1.6+v.phase),0)
            v.p.CFrame=cf
            v.edge.CFrame=cf*CFrame.new(0,-.085,0)
        end
    end
    local function sparks(anchor)
        local e=Instance.new("ParticleEmitter")
        e.Name="Embers"
        e.Texture="rbxasset://textures/particles/sparkles_main.dds"
        e.Color=ColorSequence.new(Color3.fromRGB(255,226,87),Color3.fromRGB(255,54,4))
        e.LightEmission=1
        e.LightInfluence=0
        e.Rate=9
        e.Lifetime=NumberRange.new(.65,1.65)
        e.Speed=NumberRange.new(1.7,4)
        e.SpreadAngle=Vector2.new(62,62)
        e.Acceleration=Vector3.new(.36,1.6,.22)
        e.Drag=1.1
        e.Size=NumberSequence.new(.16,0)
        e.Parent=anchor
        return e
    end
    local glow,source,origin
    local function sample(root)
        local fragments=0
        glow,source,origin=nil,nil,nil
        local used=0
        local closest,dist=nil,math.huge
        if root and waterKind=="Lava" then
            local lava=waterKind=="Lava"
            local top=if lava then scale.LavaStart else scale.Layers[2].bottom-scale.BlendWidth
            local bottom=if lava then scale.LavaEnd else scale.Layers[3].bottom+scale.BlendWidth
            local center=(root.Position/step+Vector3.one*.5):Floor()*step
            local function scan(n,up,w,h)
                local right=up:Cross(-n)
                for i=-w,w do
                    for j=-h,h do
                        local from=center+(right*i+up*j)*step+n*16
                        local hit=workspace:Raycast(from,-n*32,params)
                        if not hit or hit.Material~=Enum.Material.Water then
                            hit=workspace:Raycast(from-n*16,-n*16,params)
                        end
                        if not hit or hit.Material~=Enum.Material.Water or hit.Normal:Dot(n)<.46
                            or -hit.Position.Y<top-3 or -hit.Position.Y>bottom+3 then continue end
                        used+=1
                        local s=samples[used] or make()
                        samples[used]=s
                        local pos=hit.Position
                        local normal=hit.Normal
                        -- Project a continuous downhill texture coordinate onto each tangent plane.
                        local vertical=Vector3.yAxis*(2/3)-(if n.Y==1 then Vector3.zAxis else n)
                        local tangent=vertical-normal*normal:Dot(vertical)
                        local projected=tangent.Magnitude
                        local axis=if projected>.35 and tangent:Dot(up)>.08 then tangent.Unit else up
                        local r=normal:Cross(axis).Unit
                        s.cf=CFrame.fromMatrix(pos,r,r:Cross(normal),-normal)
                        local anchor=pos+normal*.39
                        s.u=anchor:Dot(right)
                        s.v=anchor:Dot(vertical)
                        local d=(pos-root.Position).Magnitude
                        if d<dist then closest,dist=s,d end
                        local slope=1/math.max(.82,normal:Dot(n))
                        s.height=period/(math.clamp(projected,.64,1.2)*slope)
                        s.p.Size=Vector3.new(width,width*slope,.01)
                        s.tex.TileSize=UDim2.fromOffset(192*period/width,192*s.height/width)
                        local iron=if -pos.Y>=simple14[12].top then simple14[12] else simple14[11]
                        s.tex.Image=if lava then "" else iron.image
                        s.tex.ImageTransparency=if lava then 1 else .62
                        s.tex.BackgroundTransparency=if lava then .06 else 1
                        s.tex.Parent.Brightness=if lava then 1.12 else .98
                        if lava then
                            s.tex.Position=UDim2.fromScale(-1.5,-1.5)
                            s.mask.Offset=Vector2.zero
                        end
                        if lava and normal.Y>.76 and n.Y==1 and fragments<90 and d<13 then
                            local weight=math.clamp(.52+math.noise(pos.X*.37,18.2,pos.Z*.37),0,1)
                            if weight>.39 then
                                fragments+=1
                                crust(s,fragments,weight)
                            end
                        end
                        s.p.Name=if lava then "MoltenLava" else "MoltenIron"
                        s.p.Parent=workspace
                    end
                end
            end
            scan(Vector3.yAxis,-Vector3.zAxis,7,7)
            for _,n in {Vector3.xAxis,-Vector3.xAxis,Vector3.zAxis,-Vector3.zAxis} do
                scan(n,Vector3.yAxis,6,5)
            end
        end
        for i=#plates,fragments+1,-1 do plates[i].p:Destroy() plates[i]=nil end
        for i=#samples,used+1,-1 do samples[i].p:Destroy() samples[i]=nil end
        if used>0 then
            local s=samples[1]
            local light=s.p:FindFirstChildWhichIsA("PointLight",true) or Instance.new("PointLight",s.p)
            local emitter=s.p:FindFirstChild("MagmaGlow") or Instance.new("Attachment",s.p)
            emitter.Name="MagmaGlow"
            light.Parent=emitter
            emitter.Position=s.cf:PointToObjectSpace(closest.cf.Position+closest.cf.LookVector*1.8)
            light.Brightness=if waterKind=="Lava" then 2.95 else 1.35
            light.Color=Color3.fromRGB(255,87,23)
            light.Range=19
            local embers=emitter:FindFirstChild("Embers") or sparks(emitter)
            embers.Enabled=waterKind=="Lava" and dist<16
            emitter.WorldCFrame=CFrame.new(emitter.WorldPosition)
            if waterKind=="Lava" then glow,source,origin=light,emitter,closest end
        end
    end
    local frame,rescan=0,0
    game:GetService("RunService").Heartbeat:Connect(function()
        if not waterKind and #samples==0 then return end
        local t=os.clock()
        if t<frame then return end
        frame=t+.065
        if t>=rescan or not waterKind then
            local ch=player.Character
            sample(ch and ch:FindFirstChild("HumanoidRootPart"))
            rescan=t+(if #samples==0 then .65 else .32)
        end
        animateCrust(t)
        if glow then
            glow.Brightness=1.85+.16*math.sin(t*2.1)+.09*math.sin(t*4.3)
            glow.Color=Color3.fromRGB(255,98+15*math.sin(t*1.9),22)
        end
        for _,s in samples do
            local flow=if waterKind=="Lava" then t*.29+.12*math.sin(t*.72) else t*.55
            local wave=math.sin(s.u*.47+(s.v+flow)*.52)
            if waterKind=="Lava" then
                -- Blend broad warm bands in world space, with no tiled crack image.
                local drift=math.noise(s.u*.146,(s.v+flow)*.09,t*.043)
                local heat=math.clamp(.48+drift*.92+.16*wave,0,1)
                s.tex.BackgroundColor3=Color3.fromRGB(239+16*heat,65+104*heat,19+61*heat)
            else
                local u=((-s.u-width/2)%period)/width
                local v=(((-s.v-flow)*s.height/period-width/2)%s.height)/width
                s.tex.Position=UDim2.fromScale(-u,-v)
                s.mask.Offset=Vector2.new((u+.5)/4-.5,(v+.5)/4-.5)
            end
            s.p.CFrame=s.cf*CFrame.new(0,0,-.39-.018*wave)
        end
        if source then
            source.WorldCFrame=CFrame.new(origin.cf.Position+origin.cf.LookVector*.85)
        end
    end)
end
local gui = Instance.new("ScreenGui")
gui.Name = "DigHUD"
gui.ResetOnSpawn = false
gui.Enabled = false
gui.Parent = player:WaitForChild("PlayerGui")
local function widget(class, label, x, y, width)
    local w = Instance.new(class)
    w.AnchorPoint = Vector2.new(.5,0)
    w.Position = UDim2.new(.5,x,0,y)
    w.Size = UDim2.fromOffset(width,38)
    w.BackgroundColor3 = Color3.fromRGB(19,36,42)
    w.BackgroundTransparency = .08
    w.TextColor3 = Color3.fromRGB(255,222,141)
    w.Font = Enum.Font.BuilderSansBold
    w.TextSize = 15
    w.Text = label
    Instance.new("UICorner",w)
    w.Parent = gui
    return w
end
local autoTool,autoId,autoMode,autoPoint
-- CancelPendingStrikeV1
local press,interrupted=0,0
local function reset(releaseOnly)
    if releaseOnly~=true then interrupted+=1 end
    press+=1
    if autoTool then script:SetAttribute("SfxMotor",nil) end
    autoTool,autoId,autoMode,autoPoint=nil,nil,nil,nil
end
player:GetAttributeChangedSignal("DigCursorFree"):Connect(function()
    if player:GetAttribute("DigCursorFree") then reset() end
end)
input.WindowFocusReleased:Connect(reset)
game:GetService("GuiService").MenuOpened:Connect(reset)
input.TextBoxFocused:Connect(reset)
player.CharacterAdded:Connect(reset)
-- Layer poses after Animate, then remove our offsets before the next animation step.
local run=game:GetService("RunService")
-- Replicate only completed 4-stud cuts. Interpolate the moving head locally.
-- Fixed length sections avoid the part size limit in a 20,000-stud mine.
local function animateRig(plot)
    local rig=plot:WaitForChild("VerticalExcavator1",15)
    if not rig then return end
    local skin,head,bit,chuck
    local pipes={}
    local angle=0
    local depth,previousGoal,feedStart,feedTime
    local segment=512
    -- Fleet08: offsets from the chuck pivot to the visible frame and rotor hub,
    -- with a small overlap so the pipe stays seated through rotation and travel.
    local seats={{4.8,5.2},{4.8,6.3},{1.2,7.5},{5.3,8.9},{.6,10.2},{.6,11.7},{.6,16.4},{1.8,3.3}}
    local seat
    local function draw(at)
        local home=skin:GetAttribute("BitOrigin")
        local mount=skin:GetAttribute("ChuckOrigin")
        local drop=Vector3.yAxis*at
        local spin=CFrame.Angles(0,angle,0)
        if skin:GetAttribute("Fleet08") then
            -- The rotor and its Auger attachment share one pivot.
            head:PivotTo((mount-drop)*spin)
        else
            head:PivotTo(mount-drop)
            bit.CFrame=(home-drop)*spin
        end
        local upper=if seat then seat[1] else chuck.Size.Y*.48
        local span=if seat then at+upper+seat[2] else at
        local top=mount.Position+Vector3.yAxis*upper
        local count=math.ceil(span/segment)
        for i=#pipes,count+1,-1 do pipes[i]:Destroy() pipes[i]=nil end
        for i=1,count do
            local p=pipes[i]
            local length=math.min(segment,span-(i-1)*segment)
            if not p then
                p=Instance.new("Part")
                p.Name="DrillShaft"
                p.Shape=Enum.PartType.Cylinder
                p.Material=Enum.Material.Metal
                p.Color=Color3.fromRGB(126,149,166)
                p.Anchored=true
                p.CanCollide=false
                p.CanTouch=false
                p.CanQuery=false
                p.CastShadow=false
                pipes[i]=p
            elseif i<count and p.Size.X>=segment+.159 then continue end
            local diameter=chuck.Size.X*.94
            p.Size=Vector3.new(length+.16,diameter,diameter)
            p.CFrame=CFrame.new(top-Vector3.yAxis*((i-1)*segment+length/2))*CFrame.Angles(0,0,math.pi/2)
            p.Parent=skin
        end
    end
    while rig.Parent do
        local dt=run.Heartbeat:Wait()
        local goal=rig:GetAttribute("RigDepth")
        local current=rig:FindFirstChild("Assembly")
        if not current or not goal or not current:GetAttribute("ChuckOrigin") or not current:GetAttribute("BitOrigin") then continue end
        if current~=skin or not bit or not bit.Parent or not chuck or not chuck.Parent then
            local movingHead=current:FindFirstChild("Head")
            if not movingHead or not movingHead.PrimaryPart then continue end
            bit=movingHead:FindFirstChild("Auger")
            chuck=movingHead:FindFirstChild("Chuck")
            if not bit or not chuck then continue end
            for _,p in pipes do p:Destroy() end
            table.clear(pipes)
            skin,head,depth=current,movingHead,nil
            previousGoal,feedStart,feedTime=nil,nil,0
            angle=0
            local tier=rig:GetAttribute("RigLevel") or 1
            seat=skin:GetAttribute("Fleet08") and seats[tier] or nil
            if tier>=5 and not bit:FindFirstChild("CuttingArc") then
                local ice=tier==6 or tier==8
                local arc=Instance.new("Trail")
                arc.Name="CuttingArc"
                arc.Enabled=false
                arc.Lifetime=.26
                arc.LightEmission=.9
                arc.Transparency=NumberSequence.new(.13,1)
                arc.Color=ColorSequence.new(Color3.fromHex(if ice then "D5FFFF" else "FFF6BA"),
                    Color3.fromHex(if ice then "25D7FF" else "FF860D"))
                for j=0,1 do
                    local joint=Instance.new("Attachment")
                    joint.Position=Vector3.new(bit.Size.X*(.42-.042*j),bit.Size.Y*(.19-.08*j),0)
                    joint.Parent=bit
                    arc["Attachment"..j]=joint
                end
                arc.Parent=bit
            end
        end
        local moving=rig:GetAttribute("Drilling")
        local arc=bit:FindFirstChild("CuttingArc")
        if arc then arc.Enabled=moving end
        -- Keep one stable prompt at eye level along tall rotating drill heads.
        local console=chuck:FindFirstChild("BitConsole")
        local character=game.Players.LocalPlayer.Character
        local root=character and character:FindFirstChild("HumanoidRootPart")
        if console and root then
            local y=math.clamp(root.Position.Y+1.5-chuck.Position.Y,console:GetAttribute("MinY"),console:GetAttribute("MaxY"))
            local pos=chuck.Position+Vector3.yAxis*y
            if (console.WorldPosition-pos).Magnitude>.08 then console.WorldPosition=pos end
        end
        if not moving and goal==depth then continue end
        local step=math.max(.01,rig:GetAttribute("StepTime") or 2)
        if moving then
            angle=(angle+math.min(18,11/step)*dt)%(2*math.pi)
        end
        -- Only blend one confirmed cut. Snap on load, equipment changes and network catch-up.
        if goal~=previousGoal then
            feedStart=if seat and depth and goal>depth and goal-depth<=4.01 then depth else nil
            previousGoal=goal
            feedTime=0
        end
        if feedStart then
            feedTime+=dt
            local u=math.min(1,feedTime/math.min(.24,step*.78))
            depth=feedStart+(goal-feedStart)*u*u*(3-2*u)
            if u>=1 then feedStart=nil depth=goal end
        else
            depth=goal
        end
        draw(depth)
    end
end
for _,id in {"PlotA","PlotB","PlotC","PlotD"} do
    task.spawn(animateRig,workspace:WaitForChild("Core52"):WaitForChild(id))
end
local catalog=require(game.ReplicatedStorage:WaitForChild("ToolCatalog"))
local poses={}
local function line(name,tint,width)
    local p=Instance.new("Part")
    p.Name=name
    p.Color=tint
    p.Material=Enum.Material.Neon
    p.Size=Vector3.new(width,width,1)
    p.Anchored=true
    p.CanCollide=false
    p.CanTouch=false
    p.CanQuery=false
    p.CastShadow=false
    p.Transparency=1
    p.Parent=workspace
    return p
end
local overlay=Instance.new("ScreenGui")
overlay.Name="MiningOutline"
overlay.IgnoreGuiInset=true
overlay.ScreenInsets=Enum.ScreenInsets.None
overlay.ResetOnSpawn=false
overlay.DisplayOrder=-1
overlay.Parent=player.PlayerGui
-- Keep the pre-cut outline until the server confirms the strike, even after release.
local cutFill={}
do
    local previews,rows,bands={},{},{}
    local live,liveSurface
    local current,aim,used=nil,nil,0
    local lastCamera,lastSize,lastFill,lastAlpha,lastEdges
    function cutFill.preview(pos,edges,surface,sent)
        if not sent then
            aim,live,liveSurface=pos,edges,surface
        end
        if #edges<6 then return end
        local now=os.clock()
        if not sent then return end
        table.insert(previews,1,{pos=pos,edges=edges,time=now,surface=surface,sent=sent})
        previews[25]=nil
    end
    function cutFill.hit(ch,pos,value,broken)
        if not ch or ch~=player.Character then return end
        local now=os.clock()
        local match,dist=nil,1.25
        for _,entry in previews do
            local d=(entry.pos-pos).Magnitude
            if entry.sent and now-entry.time<1.2 and d<dist then
                match,dist=entry,d
                if d<.1 then break end
            end
        end
        if not match then current=nil return end
        local same=current and not current.done and (current.pos-pos).Magnitude<1.5 and now<current.untilTime
        current={pos=pos,surface=match.surface,edges=match.edges,done=broken,confirmed=now,untilTime=now+(if broken then .17 else 3),
            fill=if same then current.fill else 0,
            goal=if broken then (if same then current.fill else 0) else math.clamp(value,0,1)}
    end
    local function span(i,x,y,w,h,alpha)
        local strip=bands[i]
        if not strip then
            strip=Instance.new("Frame")
            strip.Name="CutFill"
            strip.BorderSizePixel=0
            strip.BackgroundColor3=Color3.fromRGB(205,166,112)
            strip.Parent=overlay
            bands[i]=strip
        end
        strip.Position=UDim2.fromOffset(x,y)
        strip.Size=UDim2.fromOffset(w,h)
        strip.BackgroundTransparency=alpha
        strip.Visible=true
    end
    -- Clip both the live outline and the advancing front at the camera plane.
    local polygon,projected,front,guards={},{},{},{}
    local function project(camera,edges,scale,out)
        table.clear(out)
        if current.surface then
            table.clear(polygon)
            local cf=camera.CFrame
            local function point(i)
                return scale==1 and edges[i] or current.pos:Lerp(edges[i],scale)
            end
            local prev=point(#edges-1)
            local pz=(prev-cf.Position):Dot(cf.LookVector)
            for i=1,#edges,2 do
                local v=point(i)
                local z=(v-cf.Position):Dot(cf.LookVector)
                if (pz>.12)~=(z>.12) then
                    table.insert(polygon,prev:Lerp(v,(.12-pz)/(z-pz)))
                end
                if z>.12 then table.insert(polygon,v) end
                prev,pz=v,z
            end
            if #polygon<3 then return end
            local a=camera:WorldToViewportPoint(polygon[#polygon])
            for _,v in polygon do
                local b=camera:WorldToViewportPoint(v)
                table.insert(out,a)
                table.insert(out,b)
                a=b
            end
        else
            for _,v in edges do
                local p=camera:WorldToViewportPoint(v)
                if p.Z<=.12 then table.clear(out) return end
                table.insert(out,p)
            end
        end
    end
    local growth={}
    local function scan(points,lines,step,count,protect)
        for _,row in lines do table.clear(row) end
        if protect then for _,row in guards do table.clear(row) end end
        for i=1,#points,2 do
            local a,b=points[i],points[i+1]
            if a.Y>b.Y then a,b=b,a end
            local slope=b.Y>a.Y and (b.X-a.X)/(b.Y-a.Y) or 0
            for j=math.max(0,math.floor(a.Y/step)),math.min(count-1,math.floor(b.Y/step)) do
                local mid=(j+.5)*step
                if mid>=a.Y and mid<b.Y then
                    local row=lines[j] or {}
                    lines[j]=row
                    table.insert(row,a.X+(mid-a.Y)*slope)
                end
                -- Exclude every pixel swept by a boundary across the strip's full height.
                if protect then
                    local row=guards[j] or {}
                    guards[j]=row
                    local x=a.X+math.max(0,j*step-a.Y)*slope
                    local y=b.X-math.max(0,b.Y-(j+1)*step)*slope
                    table.insert(row,math.min(x,y)-2)
                    table.insert(row,math.max(x,y)+2)
                end
            end
        end
    end
    local function paint(camera,edges,fraction,alpha)
        if fraction<=0 then return 0 end
        local viewport=camera.ViewportSize
        project(camera,edges,1,projected)
        if #projected<6 then return 0 end
        local low,high=viewport.Y,0
        for _,v in projected do low=math.min(low,v.Y) high=math.max(high,v.Y) end
        if high<=low then return 0 end
        local step=math.max(1,math.ceil((high-low)/300))
        local count=math.ceil(viewport.Y/step)
        scan(projected,rows,step,count,true)
        local growing=current.surface and fraction<1
        if growing then
            project(camera,edges,math.sqrt(fraction),front)
            scan(front,growth,step,count,false)
        end
        local n=0
        for j=math.floor(low/step),math.min(count-1,math.floor(high/step)) do
            local row=rows[j]
            local inner=if growing then growth[j] else row
            if not row or not inner or #row<2 or #inner<2 then continue end
            table.sort(row)
            if growing then table.sort(inner) end
            local trim=guards[j]
            for k=1,#row-1,2 do
                local a,b=row[k],row[k+1]
                local margin=if current.surface then 0 else (b-a)*(1-math.sqrt(fraction))*.5
                for l=1,#inner-1,2 do
                    local left=math.max(0,a+margin,inner[l])
                    local right=math.min(viewport.X,b-margin,inner[l+1])
                    if right<=left then continue end
                    for t=1,#trim,2 do
                        local x,y=trim[t],trim[t+1]
                        if y<=left or x>=right then continue end
                        if x-left>right-y then right=x else left=y end
                    end
                    left,right=math.ceil(left),math.floor(right)
                    if right<=left then continue end
                    n+=1
                    span(n,left,j*step,right-left,math.min(step,viewport.Y-j*step),alpha)
                    if n>=360 then return n end
                end
            end
        end
        return n
    end
    function cutFill.render(camera,dt)
        local count=0
        if current then
            local left=current.untilTime-os.clock()
            if left<=0 or not gui.Enabled or not player.Character then
                current=nil
            elseif camera and aim and live and #live>=6 and liveSurface==current.surface and (current.pos-aim).Magnitude<=.7 then
                current.fill+=(current.goal-current.fill)*(1-math.exp(-32*dt))
                local fade=math.clamp(left/(if current.done then .17 else .24),0,1)
                local close=(camera.CFrame.Position-current.pos).Magnitude<8
                local alpha=1-fade*(if close then .055 else .10)
                if math.abs(current.goal-current.fill)<.001 then current.fill=current.goal end
                if used>0 and lastCamera==camera.CFrame and lastSize==camera.ViewportSize
                    and lastFill==current.fill and lastAlpha==alpha and lastEdges==live then
                    return
                end
                count=paint(camera,live,current.fill,alpha)
                lastCamera,lastSize=camera.CFrame,camera.ViewportSize
                lastFill,lastAlpha,lastEdges=current.fill,alpha,live
            end
        end
        for i=count+1,used do bands[i].Visible=false end
        used=count
    end
    function cutFill.hide()
        aim,live=nil,nil
    end
end
local function pose(ch)
    if poses[ch] then return poses[ch] end
    local state={joints={},base={},start=-10,duration=1}
    for _,j in ch:GetDescendants() do
        if j:IsA("Motor6D") or j:IsA("AnimationConstraint") then
            state.joints[j.Name:gsub(" ","")]=j
        end
    end
    poses[ch]=state
    return state
end
local function swing(ch,id,interval)
    local state=pose(ch)
    state.start=os.clock()
    state.duration=interval
    state.kind=catalog.tools[id].row
end
local function watch(ch)
    local function lift()
        if ch:GetAttribute("FocusUntil") then pose(ch) end
    end
    ch:GetAttributeChangedSignal("FocusUntil"):Connect(lift)
    lift()
end
local function observe(pl)
    pl.CharacterAdded:Connect(watch)
    if pl.Character then watch(pl.Character) end
end
game.Players.PlayerAdded:Connect(observe)
for _,pl in game.Players:GetPlayers() do observe(pl) end
run.PreAnimation:Connect(function()
    for _,s in poses do
        for j,base in s.base do if j.Parent then j.Transform=base end end
        table.clear(s.base)
    end
end)
local function bend(s,key,x,y,z)
    local j=s.joints[key]
    if not j or not j.Parent then return end
    s.base[j]=j.Transform
    local rotation=CFrame.Angles(math.rad(x),math.rad(y),math.rad(z))
    if not s.joints.Waist and j:IsA("Motor6D") then
        local frame=j.C0.Rotation
        rotation=frame:Inverse()*rotation*frame
    end
    j.Transform=j.Transform*rotation
end
run.PreSimulation:Connect(function()
    for ch,s in poses do
        local root=ch:FindFirstChild("HumanoidRootPart")
        local t=(os.clock()-s.start)/s.duration
        if not root or not ch.Parent then
            if s.orbs then for _,p in s.orbs do p:Destroy() end end
            poses[ch]=nil
        elseif ch:GetAttribute("FocusUntil") then
            local left=math.max(0,ch:GetAttribute("FocusUntil")-workspace:GetServerTimeNow())
            local f=1-math.clamp(left/(ch:GetAttribute("FocusDuration") or 1),0,1)
            local weight=math.min(1,f*5)
            local pulse=math.sin(f*math.pi*4)
            if not s.orbs then
                s.orbs={}
                for i=1,9 do
                    local p=line("FocusSpark",Color3.fromRGB(115,255,232),.11)
                    p.Shape=Enum.PartType.Ball
                    p.Size=Vector3.one*.13
                    p.Transparency=.12
                    s.orbs[i]=p
                end
            end
            for i,p in s.orbs do
                local phase=(f*1.8+i/9)%1
                local angle=i*2.4+f*9
                local radius=(1.9-phase*.6)*(1-f^6)
                p.Position=root.Position+Vector3.new(math.cos(angle)*radius,-2.5+phase*5,math.sin(angle)*radius)
            end
            bend(s,"Neck",-24*weight,0,0)
            bend(s,"Waist",(-11+pulse*2)*weight,0,0)
            bend(s,"LeftShoulder",60*weight,-32*weight,-20*weight)
            bend(s,"RightShoulder",(ch:FindFirstChildOfClass("Tool") and -32 or 60)*weight,32*weight,20*weight)
            bend(s,"LeftElbow",62*weight,0,0)
            bend(s,"RightElbow",62*weight,0,0)
            bend(s,"LeftHip",17*weight,0,0)
            bend(s,"RightHip",17*weight,0,0)
            bend(s,"LeftKnee",-21*weight,0,0)
            bend(s,"RightKnee",-21*weight,0,0)
        elseif s.orbs or t>=1 or not ch:FindFirstChildOfClass("Tool") then
            if s.orbs then for _,p in s.orbs do p:Destroy() end end
            poses[ch]=nil
        else
            -- Anticipation, contact at 44%, follow-through and recovery.
            local wind=math.sin(math.pi*math.clamp(t/.44,0,1))
            local hit=if t<.44 then math.clamp((t-.22)/.22,0,1)^2 else .5+.5*math.cos(math.pi*(t-.44)/.56)
            local arc=wind-hit
            if s.kind==4 then
                bend(s,"RightShoulder",-14+5*hit,5,5)
                bend(s,"RightElbow",9+5*hit,0,0)
                bend(s,"LeftShoulder",43,18,-18)
                bend(s,"LeftElbow",30,0,-15)
                bend(s,"Waist",-8-3*hit,10,0)
            elseif s.kind==3 then
                bend(s,"RightShoulder",-7*hit,0,4*arc)
                bend(s,"RightWrist",0,15*arc,0)
                bend(s,"Waist",-9*hit,0,0)
            else
                local shovel=s.kind==1
                bend(s,"RightShoulder",(shovel and 23 or 27)*wind-83*hit,12*arc,17*wind)
                bend(s,"RightElbow",9*wind,0,0)
                bend(s,"RightWrist",-24*hit,0,shovel and 32*hit or 0)
                bend(s,"LeftShoulder",38*hit-18*wind,0,-12*hit)
                bend(s,"Waist",9*wind-28*hit,19*arc,-7*hit)
                bend(s,"Neck",10*hit,0,0)
                bend(s,"RightHip",15*hit,0,0)
                bend(s,"RightKnee",-23*hit,0,0)
            end
        end
    end
end)
-- Key each fracture by its solid voxel, independently of the miner or cursor.

local activeChips=0
local function fracture(point,normal,progress,broken,chipTint,kind)
    local camera=workspace.CurrentCamera
    if not camera or activeChips>=72 then return end
    local distance=(camera.CFrame.Position-point).Magnitude
    if distance>72 then return end
    local soil=kind=="Soil"
    local metal=kind=="Iron"
    local material=if soil then Enum.Material.Ground elseif metal then Enum.Material.Metal
        elseif kind=="Lower" then Enum.Material.Basalt elseif kind=="Stone" then Enum.Material.Rock else Enum.Material.Slate
    local axis=if math.abs(normal.Y)>.9 then Vector3.xAxis else Vector3.yAxis
    local right=axis:Cross(normal).Unit
    local up=normal:Cross(right)
    local visibility=math.clamp(.86+distance*.018,1,1.55)
    local origin=point+normal*.32
    local phase=math.min(3,math.floor(progress*4))
    local chips={}
    local rng=Random.new()
    local gravity=Vector3.new(0,-27,0)
    local count=if broken then 15 elseif metal then 8+phase else 5+phase
    if distance>38 then count=math.ceil(count*.4) end
    -- Short rays spread outward without covering the centre of the hit.
    local rays=if distance>38 or distance<8 then 0 elseif broken then 2 else 0
    local rotation=rng:NextNumber(0,math.pi*2)
    for i=1,math.min(count+rays,72-activeChips) do
        local ray=i>count
        local a=if ray then rotation+(i-count)*2*math.pi/rays+rng:NextNumber(-.16,.16)
            else i*2.4+rng:NextNumber(-.35,.35)
        local lateral=right*math.cos(a)+up*math.sin(a)
        local spark=ray or (distance>=8 and not soil and i%(if metal then 5 else 9)==0)
        local size=(if broken then .36 else .19+.032*phase)*rng:NextNumber(.75,1.25)*visibility
        local shard=Instance.new(if soil or spark or i%4==0 then "Part" else "WedgePart")
        shard.Name=if ray then "MineBurst" elseif spark then "MineSpark" else "MineChip"
        shard.Material=if spark then Enum.Material.SmoothPlastic else material
        shard.Color=if ray then Color3.fromHex(if soil then "FFD587" elseif metal then "CAEEFF" else "FFF1C5")
            elseif spark then Color3.fromHex(if kind=="Lower" then "FF893B" else "FFEAA3")
            else chipTint:Lerp(if i%3==0 then Color3.new(1,1,1) else Color3.new(),rng:NextNumber(.16,.44))
        shard.Anchored=true
        shard.CanCollide=false
        shard.CanQuery=false
        shard.CanTouch=false
        shard.CastShadow=false
        shard.Size=if spark then Vector3.new(.085,.085,rng:NextNumber(.55,1.06))*visibility
            elseif soil then Vector3.new(size,size*.83,size*1.12)
            else Vector3.new(size,size*(if metal then .36 else .86),size*1.55)
        local start=origin+lateral*(if ray then .56*visibility else rng:NextNumber(.06,.32))
        local velocity=if ray then lateral*(if broken then 15 else 10)*visibility+normal*4
            else (normal*rng:NextNumber(7,if broken then 14 else 11)
            +lateral*rng:NextNumber(4,if broken then 12 else 8))*(if spark then 1.6 else 1)
        shard.CFrame=if spark then CFrame.lookAt(start,start+velocity) else CFrame.new(start)*CFrame.Angles(a,0,a)
        shard.Parent=workspace
        activeChips+=1
        local life=if ray then .155 elseif spark then rng:NextNumber(.18,.29) else rng:NextNumber(.37,.56)
        table.insert(chips,{shard,velocity,a,life,start,spark})
        game.Debris:AddItem(shard,.63)
    end
    local elapsed=0
    local connection
    connection=run.Heartbeat:Connect(function(dt)
        elapsed+=dt
        for i=#chips,1,-1 do
            local p,velocity,a,life,start,spark=table.unpack(chips[i])
            if elapsed>=life or not p.Parent then
                p:Destroy()
                activeChips-=1
                table.remove(chips,i)
            else
                local t=elapsed/life
                local pos=start+velocity*elapsed+gravity*elapsed^2
                local dir=velocity+gravity*(2*elapsed)
                p.CFrame=if spark and dir.Magnitude>.01 then CFrame.lookAt(pos,pos+dir)
                    else CFrame.new(pos)*CFrame.Angles(a+t*5,t*3,a-t*4)
                p.Transparency=if spark then .48+.52*t else math.clamp((t-.42)/.58,0,1)
            end
        end
        if #chips==0 then connection:Disconnect() end
    end)
end

-- A burst uses the actual excavated material, including mixed layers.
local function impact(point,normal,kind,strong,power)
    local camera=workspace.CurrentCamera
    local palette=scale.Palette[kind]
    if not camera or not palette or (camera.CFrame.Position-point).Magnitude>125 then return end
    local fluid=kind=="Lava" or kind=="Liquid"
    local soil=kind=="Soil"
    local color=Color3.fromHex(palette.hex)
    local anchor=Instance.new("Attachment")
    anchor.Name="CutImpact"
    local tangent=(if math.abs(normal.Y)>.95 then Vector3.xAxis else Vector3.yAxis):Cross(normal).Unit
    anchor.CFrame=CFrame.fromMatrix(point+normal*.16,tangent,normal)
    anchor.Parent=terrain
    game.Debris:AddItem(anchor,.92)
    local close=(camera.CFrame.Position-point).Magnitude<8
    local function spray(texture,c1,c2,count,size,speed,gravity,emission,alpha)
        if close and texture=="sparkles_main" then return end
        local e=Instance.new("ParticleEmitter")
        e.Enabled=false
        e.Rate=0
        e.Texture="rbxasset://textures/particles/"..texture..".dds"
        e.Color=ColorSequence.new(c1,c2)
        e.Size=NumberSequence.new({
            NumberSequenceKeypoint.new(0,size*power*.55),
            NumberSequenceKeypoint.new(.32,size*power),
            NumberSequenceKeypoint.new(1,if gravity==0 then size*power*1.8 else 0)
        })
        e.Transparency=NumberSequence.new({
            NumberSequenceKeypoint.new(0,alpha),NumberSequenceKeypoint.new(.4,alpha+.09),NumberSequenceKeypoint.new(1,1)
        })
        e.Speed=NumberRange.new(speed*power*.45,speed*power)
        e.Lifetime=if gravity==0 then NumberRange.new(.36,.66) else NumberRange.new(.2,.49)
        e.SpreadAngle=Vector2.new(71,71)
        e.Acceleration=Vector3.new(0,-gravity*power,0)
        e.Rotation=NumberRange.new(0,360)
        e.RotSpeed=NumberRange.new(-115,115)
        e.LightEmission=emission
        e.LightInfluence=.15
        e.Parent=anchor
        e:Emit(math.ceil(count*(if strong then 1 else .45)*math.min(power,2)))
    end
    if fluid then
        spray("sparkles_main",Color3.fromHex("DB9C62"),color,3,.40,9,32,.12,.60)
        spray("smoke_main",color,Color3.fromHex("873838"),2,.9,3,0,.06,.79)
    else
        spray("smoke_main",color:Lerp(Color3.new(1,1,1),.21),color,if soil then 11 else 6,
            if soil then 1.85 else 1.18,if soil then 6 else 5,0,.04,if soil then .58 else .64)
        if not soil then
            spray("sparkles_main",Color3.fromHex("FFF8C0"),Color3.fromHex("FF8638"),
                if kind=="Iron" then 4 else 2,.38,11,36,.12,.61)
        end
    end
end
-- RigVFX: local, time-limited effects for confirmed cuts only.
do
    local V=Vector3.new
    local up=Vector3.yAxis
    local tau=math.pi*2
    local profiles={
        -- accent, dust streams, fractures, shock fronts, arcs, rotation direction
        {"E1AC72",1,2,0,0, 1}, -- hand cart
        {"8ACCF5",2,3,0,0, 1}, -- twin tracks
        {"FFB64F",2,4,1,0,-1}, -- pumpjack double strike
        {"80EEFF",4,4,1,0, 1}, -- derrick jets
        {"FF553B",4,5,1,0,-1}, -- counter-rotating embers
        {"4DEFFF",4,5,1,2, 1}, -- atlas discharges
        {"FFE08A",5,6,2,0,-1}, -- halo
        {"FF9652",6,7,3,4, 1}, -- overburden
    }
    local ground=RaycastParams.new()
    ground.FilterType=Enum.RaycastFilterType.Include
    ground.FilterDescendantsInstances={terrain}
    local function radial(a)
        return V(math.cos(a),0,math.sin(a))
    end
    local function floorAt(p)
        local h=workspace:Raycast(p+up*2,-up*11,ground)
        if h and h.Material~=Enum.Material.Water and h.Normal.Y>.3 then
            return h.Position+h.Normal*.105
        end
    end
    local function piece(parent,name,tint,neon)
        local p=Instance.new("Part")
        p.Name=name
        p.Anchored=true
        p.CanCollide=false
        p.CanTouch=false
        p.CanQuery=false
        p.CastShadow=false
        p.Material=neon and Enum.Material.Neon or Enum.Material.SmoothPlastic
        p.Color=tint
        p.Parent=parent
        return p
    end
    local function lineTo(p,a,b,w)
        p.Size=V(w,w,(a-b).Magnitude+.04)
        p.CFrame=CFrame.lookAt((a+b)*.5,b)
    end
    local active=0
    local lastRim={}
    local function rimBurst(axis,spec,kind,tier,camera)
        local mouth=V(axis.X,0,axis.Z)
        local radius=spec.width*.5
        if (camera.CFrame.Position-mouth).Magnitude>105+radius then return end
        local now=os.clock()
        if now-(lastRim[mouth] or -1)<.23 then return end
        lastRim[mouth]=now
        local wet=kind=="Liquid" or kind=="Lava"
        local tint=Color3.fromHex(scale.Palette[kind].hex)
        local rng=Random.new()
        local phase=rng:NextNumber(0,tau)
        local folder=Instance.new("Folder")
        folder.Name="BoreRimFX"
        folder.Parent=camera
        game.Debris:AddItem(folder,1.1)
        local count=if tier>=5 then 3 else 2
        for i=1,count do
            local dir=radial(phase+i*tau/count)
            local pos=mouth+dir*(radius*.95/math.max(.86,math.abs(dir.X),math.abs(dir.Z)))+up*.65
            local root=piece(folder,"Ejecta",tint,false)
            root.Transparency=1
            root.Size=V(.1,.1,.1)
            root.Position=pos
            local dust=Instance.new("ParticleEmitter")
            dust.Name=wet and "Vapour" or "Cuttings"
            dust.Texture="rbxasset://textures/particles/smoke_main.dds"
            dust.Rate=0
            dust.Lifetime=NumberRange.new(.38,.82)
            dust.Speed=NumberRange.new(4,9)
            dust.SpreadAngle=Vector2.new(38,38)
            dust.Acceleration=dir*6+up*3
            dust.Color=ColorSequence.new(tint,tint:Lerp(Color3.new(1,1,1),.64))
            dust.Transparency=NumberSequence.new(.43,1)
            dust.Size=NumberSequence.new(.7,2+tier*.6)
            dust.RotSpeed=NumberRange.new(-130,130)
            dust.Parent=root
            dust:Emit(6+tier)
            for j=1,3 do
                local chip=piece(folder,"Chipping",tint:Lerp(Color3.new(),rng:NextNumber(0,.36)),wet)
                chip.Material=if wet then Enum.Material.Neon else Enum.Material.Slate
                local size=rng:NextNumber(.12,.32)*(1+tier*.13)
                chip.Size=V(size,size*.7,size*1.35)
                chip.CFrame=CFrame.new(pos)*CFrame.Angles(i,j,phase)
                local velocity=dir*rng:NextNumber(3,9)+up*rng:NextNumber(8,17)+radial(phase+j)*4
                local start=chip.CFrame
                local t=0
                local conn
                conn=game:GetService("RunService").Heartbeat:Connect(function(dt)
                    t+=dt
                    if t>.69 or not chip.Parent then conn:Disconnect() chip:Destroy() return end
                    chip.CFrame=(start+velocity*t-up*27*t*t)*CFrame.Angles(t*9,0,t*6)
                    chip.Transparency=math.clamp((t-.37)*3.2,0,1)
                end)
            end
        end
    end
    local function playCut(point,kind,tier,axis)
        local camera=workspace.CurrentCamera
        local profile=profiles[tier]
        local spec=catalog.rigs[tier]
        if not camera or not profile or not spec or not scale.Palette[kind] then return end
        if axis and axis.Y==0 then rimBurst(axis,spec,kind,tier,camera) end
        axis=axis or point
        local distance=math.min((camera.CFrame.Position-point).Magnitude,(camera.CFrame.Position-axis).Magnitude)
        if distance>125 then return end
        local wet=kind=="Liquid" or kind=="Lava"
        local power=1.15+tier*.16
        impact(point,up,kind,true,power)
        if active>=4 then return end
        local near=distance<76 and active<2
        local duration=spec.stepTime
        local radius=math.min(spec.width*.39,4+tier*1.8)
        local tint=Color3.fromHex(scale.Palette[kind].hex)
        local accent=Color3.fromHex(profile[1])
        local hot=wet and tint:Lerp(Color3.fromHex("FFCE68"),.42) or accent
        local rng=Random.new()
        local phase=rng:NextNumber(0,tau)
        local fx=Instance.new("Folder")
        fx.Name="RigCutFX"
        fx:SetAttribute("Tier",tier)
        fx.Parent=camera
        active+=1
        local connection
        fx.Destroying:Once(function()
            if connection then connection:Disconnect() end
            active-=1
        end)
        game.Debris:AddItem(fx,duration+1)
        local marks,streams,rings,drops={},{},{},{}
        local function burst(pos)
            if not wet then
                fracture(pos,up,1,true,tint,kind)
            else
                for i=1,(near and tier+4 or 3) do
                    local a=phase+i*2.4
                    local p=piece(fx,"MoltenDrop",hot,true)
                    p.Position=point
                    p.Shape=Enum.PartType.Ball
                    local size=rng:NextNumber(.12,.32)*power
                    local velocity=radial(a)*rng:NextNumber(4,9)*power+up*rng:NextNumber(8,14)
                    table.insert(drops,{p,velocity,size})
                end
            end
        end
        burst(point)
        if not wet and near then
            local base=floorAt(point)
            if base then
                for i=1,profile[3] do
                    local a=phase+tau*i/profile[3]
                    local prev=base
                    for j=1,4 do
                        local dir=radial(a+rng:NextNumber(-.32,.32))
                        local nextPoint=floorAt(point+dir*(radius*j*.225))
                        if not nextPoint or math.abs(prev.Y-nextPoint.Y)>1.5 then break end
                        local mid=floorAt((prev+nextPoint)*.5)
                        if not mid or math.abs(mid.Y-(prev.Y+nextPoint.Y)*.5)>.45 then break end
                        local p=piece(fx,"RockSplit",tint:Lerp(Color3.new(),.84),false)
                        lineTo(p,prev,nextPoint,(5-j)*(.033+tier*.004))
                        table.insert(marks,{p,j*.025,.52})
                        if j==2 and tier>=3 then
                            local branch=floorAt(nextPoint+radial(a+.85)*radius*.18)
                            if branch and math.abs(branch.Y-nextPoint.Y)<.8 then
                                local twig=piece(fx,"RockSplit",p.Color,false)
                                lineTo(twig,nextPoint,branch,.085)
                                table.insert(marks,{twig,.075,.46})
                            end
                        end
                        prev=nextPoint
                    end
                end
            end
        end
        for i=1,(near and profile[2] or 1) do
            local p=piece(fx,"RotorDust",hot,false)
            p.Transparency=1
            p.Size=V(.1,.1,.1)
            p.Position=axis+radial(phase+tau*(i-1)/profile[2])*radius*(tier==4 and .62 or .34)+up*(.4+(tier==4 and 0 or (i%2)*.4))
            local e=Instance.new("ParticleEmitter")
            e.Name=wet and "Steam" or "Dust"
            e.Texture="rbxasset://textures/particles/smoke_main.dds"
            e.Color=ColorSequence.new(wet and hot or tint:Lerp(Color3.new(1,1,1),.28),tint)
            e.Transparency=NumberSequence.new(.46,1)
            e.Size=NumberSequence.new(.65*power,1.65*power)
            e.Lifetime=NumberRange.new(.2,.36)
            e.Speed=NumberRange.new(1,3)
            e.Rate=0
            e.LightEmission=wet and .6 or .08
            e.RotSpeed=NumberRange.new(-120,120)
            e.Parent=p
            if tier>=4 or wet then
                local trail=Instance.new("Trail")
                trail.Color=ColorSequence.new(Color3.new(1,1,1),hot)
                trail.Transparency=NumberSequence.new(.18,1)
                trail.LightEmission=.9
                trail.FaceCamera=true
                trail.Lifetime=.09+tier*.018
                for j=0,1 do
                    local a=Instance.new("Attachment",p)
                    a.Position=up*(j-.5)*power*.18
                    trail["Attachment"..j]=a
                end
                trail.Parent=p
            end
            table.insert(streams,{p,e,phase+tau*(i-1)/profile[2]})
        end
        -- Four cubic arcs form each expanding circular wake without a solid disk.
        for k=1,(near and math.max(wet and 1 or 0,profile[4]) or 0) do
            local root=piece(fx,"ShockFront",hot,false)
            root.Transparency=1
            root.Size=V(.1,.1,.1)
            local points,beams={},{}
            for j=1,4 do points[j]=Instance.new("Attachment",root) end
            for j=1,4 do
                local beam=Instance.new("Beam")
                beam.Attachment0=points[j]
                beam.Attachment1=points[j%4+1]
                beam.Color=ColorSequence.new(k==2 and Color3.fromHex("D8F8FF") or hot)
                beam.FaceCamera=true
                beam.LightEmission=.85
                beam.Segments=10
                beam.Enabled=false
                beam.Parent=root
                beams[j]=beam
            end
            table.insert(rings,{root,points,beams})
        end
        if near and not wet then
            for i=1,profile[5] do
                local a=phase+tau*i/profile[5]
                local tip=floorAt(axis+radial(a)*radius*.86)
                if not tip then continue end
                local start=axis+up*3
                local prev=start
                for j=1,5 do
                    local dest=start:Lerp(tip,j/5)
                    if j<5 then dest+=radial(a+1.57)*rng:NextNumber(-1.2,1.2)+up*rng:NextNumber(-.65,.65) end
                    local p=piece(fx,"Discharge",i%2==0 and Color3.fromHex("CEFFFF") or accent,true)
                    lineTo(p,prev,dest,.13)
                    table.insert(marks,{p,(i-1)*.065,.16})
                    prev=dest
                end
            end
        end
        for _,m in marks do m[1].Transparency=1 end
        local time,beat=0,0
        connection=game:GetService("RunService").RenderStepped:Connect(function(dt)
            time+=dt
            if time>=duration+.4 or camera~=workspace.CurrentCamera then
                connection:Disconnect()
                fx:Destroy()
                return
            end
            local u=math.min(1,time/duration)
            local hub=axis-up*(4*u)
            if beat<3 and u>=(beat+1)*.24 then
                beat+=1
                local pos=point-up*(4*u)+radial(phase+beat*2.4)*power
                impact(pos,up,kind,tier==3 and beat==2,power*.77)
                if tier==3 and beat==2 and not wet then fracture(pos,up,.7,false,tint,kind) end
            end
            for _,m in marks do
                local t=(time-m[2])/m[3]
                m[1].Transparency=t<0 and 1 or math.clamp((t-.46)*1.86,0,1)
            end
            for i,s in streams do
                local sign=if (tier==5 or tier==8) and i%2==0 then -1 else 1
                local a=s[3]+profile[6]*sign*u*(4+tier*.62)
                local width=if tier==4 then .62 else .34+.43*u
                local height=if tier==4 then math.sin(u*math.pi)*4 else (i%2)*.4+1.5*u
                s[1].Position=hub+radial(a)*radius*width+up*(height+.4)
                s[2].Rate=u<1 and (near and 23 or 12) or 0
            end
            for k,r in rings do
                local t=(time-(k-1)*.12)/math.min(.58,duration*.86)
                if t>=0 and t<1 then
                    local rad=radius*(.32+1.05*(1-(1-t)^2))
                    r[1].Position=hub+up*(.5+(k-1)*.75)
                    for j,a in r[2] do
                        local angle=tau*j/4
                        a.CFrame=CFrame.fromMatrix(radial(angle)*rad,radial(angle+math.pi/2),up)
                        local beam=r[3][j]
                        beam.CurveSize0=rad*.552285
                        beam.CurveSize1=rad*.552285
                        beam.Width0=power*.15*(1-t)
                        beam.Width1=beam.Width0
                        beam.Enabled=true
                    end
                else
                    for _,beam in r[3] do beam.Enabled=false end
                end
            end
            for _,d in drops do
                local pos=point+d[2]*time-up*22*time*time
                d[1].Position=pos
                d[1].Size=Vector3.one*math.max(.01,d[3]*(1-time))
                d[1].Transparency=math.clamp((time-.33)*4,0,1)
            end
        end)
    end
    remote:WaitForChild("RigImpact").OnClientEvent:Connect(playCut)
end
remote.OnClientEvent:Connect(function(ch,id,interval,point,normal,tint,progress,wet,broken,kind)
    if ch and ch~=player.Character then swing(ch,id,interval) end
    if ch~=player.Character and (workspace.CurrentCamera.CFrame.Position-point).Magnitude>110 then return end
    progress=progress or 0
    cutFill.hit(ch,point,progress,broken)
    if kind then
        impact(point,normal,kind,broken,1)
        tint=Color3.fromHex(scale.Palette[kind].hex)
    end

    if not wet and kind~="Liquid" and kind~="Lava" then

        fracture(point,normal,progress,broken,tint,kind)
        return
    end
    if catalog.tools[id].row==4 then
        local intake=ch and ch:FindFirstChild("Intake",true)
        if not intake then return end
        local motes={}
        local seed=os.clock()*8
        for i=1,2+math.floor(progress*2) do
            local drop=line("RailIntake",if i%2==0 then tint else Color3.fromRGB(104,237,255),.1)
            drop.Shape=Enum.PartType.Ball
            drop.Material=Enum.Material.SmoothPlastic
            drop.Size=Vector3.one*(.14+i*.03)
            motes[i]=drop
            game.Debris:AddItem(drop,.6)
        end
        task.spawn(function()
            local elapsed=0
            while elapsed<.38 and intake:IsDescendantOf(ch) and ch.Parent do
                local goal=intake.WorldPosition
                local axis=goal-point
                if axis.Magnitude<.1 or axis.Magnitude>32 then break end
                local frame=CFrame.lookAt(point,goal,math.abs(axis.Unit.Y)>.95 and Vector3.xAxis or Vector3.yAxis)
                for i,drop in motes do
                    local t=math.clamp((elapsed-.012*i)/.315,0,1)
                    local a=seed+i*2.4+7*t
                    local spread=(1-t)*(.6+.12*i+progress*.7)
                    drop.Position=point:Lerp(goal,t*t)+(frame.RightVector*math.cos(a)+frame.UpVector*math.sin(a))*spread
                    drop.Transparency=.52+.48*t^2
                end
                elapsed+=run.Heartbeat:Wait()
            end
            for _,drop in motes do drop:Destroy() end
        end)
        return
    end
    local tween=game:GetService("TweenService")
    for i=1,3 do
        local drop=line("MineSplash",tint,.15)
        drop.Shape=Enum.PartType.Ball
        drop.Size=Vector3.one*(.12+.06*i)
        drop.Position=point
        drop.Material=Enum.Material.SmoothPlastic
        drop.Transparency=.54
        local delta=normal*.8+Vector3.new(math.cos(i*2),.3,math.sin(i*2))
        tween:Create(drop,TweenInfo.new(.24),{Position=point+delta,Transparency=1}):Play()
        game.Debris:AddItem(drop,.27)
    end
end)
local updateReturn=(function()
 local function make(kind,parent,props)
  local a=Instance.new(kind)
  for k,v in props do a[k]=v end
  a.Parent=parent
  return a
 end
 local rgb=Color3.fromHex
 local xy=UDim2.fromOffset
 local function box(parent,x,y,w,h,c,r,kind)
  local a=make(kind or "Frame",parent,{Position=xy(x,y),Size=xy(w,h),BorderSizePixel=0,BackgroundColor3=rgb(c)})
  if r then make("UICorner",a,{CornerRadius=UDim.new(0,r)}) end
  return a
 end
 local function label(parent,str,x,y,w,h,size,c,right)
  return make("TextLabel",parent,{Text=str,BackgroundTransparency=1,Position=xy(x,y),Size=xy(w,h),Font=Enum.Font.GothamBold,TextColor3=rgb(c),TextSize=size,TextXAlignment=right and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left})
 end
 local function grad(a,c,d,angle)
  make("UIGradient",a,{Color=ColorSequence.new(rgb(c),rgb(d)),Rotation=angle or 0})
 end
 local layer=make("ScreenGui",player.PlayerGui,{Name="SurfaceReturn",ResetOnSpawn=false,DisplayOrder=18,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
 local panel=box(layer,0,0,406,136,"FFFFFF",18)
 panel.Name="FocusCountdown"
 panel.AnchorPoint=Vector2.new(.5,.5)
 panel.Visible=false
 grad(panel,"173A49","0C1326",28)
 local scaleUI=make("UIScale",panel,{Scale=1})
 local edge=make("UIStroke",panel,{Color=rgb("63EED8"),Thickness=1.5,Transparency=.38})
 local emblem=box(panel,18,17,50,50,"103041",25)
 make("UIStroke",emblem,{Color=rgb("5FDFCB"),Thickness=2,Transparency=.35})
 local arrows={}
 for i=1,3 do
  local row=box(emblem,10,8+i*8,30,4,"FFFFFF")
  row.BackgroundTransparency=1
  for _,sign in {-1,1} do
   box(row,sign==-1 and 2 or 13,0,15,4,"72FFDE",2).Rotation=sign*32
  end
  arrows[i]=row
 end
 local title=label(panel,"지상 복귀",82,13,170,29,21,"F6FFFA")
 local boost=label(panel,"",82,43,205,20,13,"86ECD5")
 local clock=label(panel,"",266,13,120,36,27,"FFDA91",true)
 local pct=label(panel,"",318,45,67,19,14,"BBD5E2",true)
 local rail=box(panel,20,79,366,9,"071120",5)
 local fill=box(rail,0,0,366,9,"FFFFFF",5)
 grad(fill,"269AD6","6DFFDA")
 local spark=box(rail,0,-2,5,13,"DDFFF4",3)
 local note=label(panel,"",20,97,237,29,14,"CADDE7")
 local cancel=box(panel,274,96,112,31,"30445A",9,"TextButton")
 cancel.Text="취소   [ B ]"
 cancel.Font=Enum.Font.GothamBold
 cancel.TextSize=15
 cancel.TextColor3=rgb("FFFFFF")
 local last,untilTime,owner=nil,0,nil
 cancel.Activated:Connect(function()
  if last and owner==player.Character and owner:GetAttribute("FocusUntil")==last then
   game.ReplicatedStorage.HUD16Action:FireServer("cancelFocus",last)
  end
 end)
 local function fit()
  local size=layer.AbsoluteSize
  scaleUI.Scale=math.max(.1,math.min(1.12,(size.X-24)/406,size.Y/480))
  panel.Position=UDim2.fromScale(.5,size.Y<520 and .51 or .64)
 end
 layer:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
 local previous=""
 return function(ch,finish)
  local now=workspace:GetServerTimeNow()
  if not gui.Enabled or not ch then panel.Visible=false last=nil return end
  if finish then
   local duration=ch:GetAttribute("FocusDuration")
   if not duration or duration<=0 then return end
   if last~=finish then
    owner=ch last=finish previous=""
    fit()
    panel.Visible=true cancel.Visible=true
    title.Text="지상 복귀"
    edge.Color=rgb("63EED8")
    local base=ch:GetAttribute("ReturnBase") or duration
    local reduction=math.round(100*(1-duration/base))
    boost.Text=if reduction>0 then ("대기 시간 %d%% 단축"):format(reduction) else "기본 복귀 속도"
    note.Text=("기본 %.1f초   →   적용 %.1f초"):format(base,duration)
    local dest=panel.Position
    panel.Position=dest+xy(0,10)
    game:GetService("TweenService"):Create(panel,TweenInfo.new(.18,Enum.EasingStyle.Quad),{Position=dest}):Play()
   end
   local left=math.max(0,finish-now)
   local f=math.clamp(1-left/duration,0,1)
   local digits=("%.1f초"):format(math.ceil(left*10)/10)
   if previous~=digits then clock.Text=digits previous=digits end
   pct.Text=math.floor(f*100).."%"
   fill.Size=xy(366*f,9)
   spark.Position=xy(361*f,-2)
   for i,row in arrows do row.Position=xy(10,7+i*8-3*math.sin(now*5+i*.6)) end
  elseif last then
   local arrived=owner==ch and ch:GetAttribute("ReturnCompleted")==last
   last=nil untilTime=now+.85
   title.Text=arrived and "지상 도착" or "복귀 중단"
   boost.Text=arrived and "이동 완료" or "복귀가 취소됐어요"
   edge.Color=rgb(arrived and "63EED8" or "FFAC73")
   cancel.Visible=false clock.Text=""
   if arrived then fill.Size=xy(366,9) spark.Position=xy(361,-2) pct.Text="100%" end
  elseif panel.Visible and now>=untilTime then panel.Visible=false end
 end
end)()
local nextStrike=0
-- Keep the terrain preview independent of tool cooldown.
local outline={}
local shown=0
local nextPreview=0
local function hide()
    cutFill.hide()
    for i=1,shown do outline[i].bar.Visible=false end
    shown=0
    nextPreview=0
end
local surfaceRay=RaycastParams.new()
surfaceRay.FilterType=Enum.RaycastFilterType.Include
surfaceRay.FilterDescendantsInstances={terrain}
surfaceRay.IgnoreWater=true
local prevAim,prevId
local ironPoint=Instance.new("Frame")
ironPoint.Name="IronCutCenter"
ironPoint.AnchorPoint=Vector2.new(.5,.5)
ironPoint.Size=UDim2.fromOffset(6,6)
ironPoint.BackgroundColor3=Color3.fromRGB(230,187,99)
ironPoint.BorderSizePixel=0
ironPoint.Visible=false
ironPoint.ZIndex=3
Instance.new("UICorner",ironPoint).CornerRadius=UDim.new(1,0)
local rim=Instance.new("UIStroke",ironPoint)
rim.Color=Color3.fromRGB(53,28,20)
rim.Thickness=1.5
ironPoint.Parent=overlay
local function circle(hit,radius)
    local n=hit.Normal
    local axis=math.abs(n.Y)>.85 and Vector3.zAxis or Vector3.yAxis
    local x=axis:Cross(n).Unit
    local y=n:Cross(x)
    local pts,edges={},{}
    for i=1,36 do
        local a=i*math.pi/18
        local base=hit.Position+(x*math.cos(a)+y*math.sin(a))*radius
        local sample=workspace:Raycast(base+n*2.2,-n*4.4,surfaceRay)
        local lift=sample and sample.Normal:Dot(n)>.24 and (sample.Position-base):Dot(n) or 0
        pts[i]=lift
    end
    for i=1,36 do
        local a=i*math.pi/18
        local lift=(pts[(i-2)%36+1]+2*pts[i]+pts[i%36+1])*.25
        local v=hit.Position+(x*math.cos(a)+y*math.sin(a))*radius+n*(lift+.11)
        edges[2*i-1]=v
        edges[(i-2)%36*2+2]=v
    end
    return edges
end
local function trace(hit,spec,whole,sent)
    if not sent and os.clock()<nextPreview and prevId==spec and prevAim and (prevAim-hit.Position).Magnitude<.12 then return end
    prevId,prevAim=spec,hit.Position
    local facets=workspace:FindFirstChild("MineFacets")
    local query=facets and facets:FindFirstChild("CutEdges")
    if not query then hide() return end
    spec=catalog.radius(spec,player)
    local radius=catalog.shovelRadius(spec,hit.Material,scale.Palette.Soil.material)
    local r=radius or (if hit.Material==scale.Palette.Soil.material then spec.soil elseif hit.Material==Enum.Material.Water then spec.liquid or spec.rock else spec.rock)
    local limit=catalog.cutLimit(spec)
    if limit and hit.Material~=Enum.Material.Water then r=math.min(r,limit) end
    local edges=whole and query:Invoke(hit.Position,hit.Normal,spec.soil,spec.rock,true) or circle(hit,r)
    if sent then cutFill.preview(hit.Position,edges,not whole,true) return end
    cutFill.preview(hit.Position,edges,not whole,false)
    local used=0
    for i=1,#edges,2 do
        local a,b=edges[i],edges[i+1]
        if (b-a).Magnitude<.01 then continue end
        used+=1
        local edge=outline[used]
        if not edge then
            local bar=Instance.new("Frame")
            bar.Name="DigBoundary"
            bar.ZIndex=2
            bar.AnchorPoint=Vector2.new(.5,.5)
            bar.BorderSizePixel=0
            bar.BackgroundColor3=Color3.fromRGB(255,211,88)
            bar.BackgroundTransparency=.29
            bar.Visible=false
            bar.Parent=overlay
            edge={bar=bar}
            outline[used]=edge
        end
        edge.a,edge.b=a,b
    end
    for i=used+1,shown do outline[i].bar.Visible=false end
    shown=used
    nextPreview=os.clock()+(whole and .12 or .045)
end
-- Project the exact edge endpoints so ridges cannot break a selected contour.
run:BindToRenderStep("DTC_CutProjection",Enum.RenderPriority.Camera.Value+2,function(dt)
    local camera=workspace.CurrentCamera
    cutFill.render(camera,dt)
    ironPoint.Visible=false
    if shown==0 or not camera then return end
    if prevAim and -prevAim.Y>=scale.Layers[2].bottom-scale.BlendWidth and -prevAim.Y<scale.Layers[3].bottom+scale.BlendWidth then
        local center,onScreen=camera:WorldToViewportPoint(prevAim)
        ironPoint.Position=UDim2.fromOffset(center.X,center.Y)
        ironPoint.Visible=onScreen
    end
    local size=camera.ViewportSize
    for i=1,shown do
        local edge=outline[i]
        local va,vb=edge.a,edge.b
        local cf=camera.CFrame
        local az,bz=(va-cf.Position):Dot(cf.LookVector),(vb-cf.Position):Dot(cf.LookVector)
        if (az>.12)~=(bz>.12) then
            local pt=va:Lerp(vb,(.12-az)/(bz-az))
            if az<=.12 then va=pt else vb=pt end
        end
        local a=camera:WorldToViewportPoint(va)
        local b=camera:WorldToViewportPoint(vb)
        local bar=edge.bar
        if math.min(a.Z,b.Z)<.1 or math.max(a.X,b.X)<0 or math.min(a.X,b.X)>size.X
            or math.max(a.Y,b.Y)<0 or math.min(a.Y,b.Y)>size.Y then
            bar.Visible=false
        else
            local dx,dy=b.X-a.X,b.Y-a.Y
            bar.Size=UDim2.fromOffset(math.sqrt(dx*dx+dy*dy)+1.5,3)
            bar.Position=UDim2.fromOffset((a.X+b.X)/2,(a.Y+b.Y)/2)
            bar.Rotation=math.deg(math.atan2(dy,dx))
            bar.Visible=true
        end
    end
end)
local ray=RaycastParams.new()
ray.FilterType=Enum.RaycastFilterType.Exclude
local function targetAt(ch,root,target,active,sent)
    local core=workspace:FindFirstChild("Core52")
    local plot=core and core:FindFirstChild(player:GetAttribute("Site") or "")
    local pad=plot and plot:FindFirstChild("DigSite")
    local id=active:GetAttribute("GearId")
    local spec=catalog.tools[id]
    if not pad or not spec then return end
    local offset=pad.CFrame:PointToObjectSpace(root.Position)
    if math.abs(offset.X)>75 or math.abs(offset.Z)>75 then return end
    local dir=target-root.Position
    if dir.Magnitude<.01 or dir.Magnitude>=20 then return end
    ray.FilterDescendantsInstances={ch,plot:FindFirstChild("Deposits")}
    local hit=workspace:Raycast(root.Position,dir.Unit*16,ray)
    local depth=-root.Position.Y
    local inLiquid=(depth>=scale.LavaStart and depth<scale.LavaEnd)
        or (depth>=scale.Layers[2].bottom-scale.BlendWidth and depth<scale.Layers[3].bottom+scale.BlendWidth)
    local hum=inLiquid and ch:FindFirstChildOfClass("Humanoid")
    if hum and hum:GetState()==Enum.HumanoidStateType.Swimming and (not hit or hit.Distance>6) then
        if depth<scale.Layers[2].bottom-scale.BlendWidth then hide() return false end
        -- Mirror DigServer's submerged strike rather than hiding the preview.
        hit={Instance=terrain,Material=Enum.Material.Water,Position=root.Position+dir.Unit*5,Normal=-dir.Unit}
    end
    if not hit or hit.Instance~=terrain then return end
    local whole=false
    if spec.row==1 and hit.Material~=Enum.Material.Water and hit.Material~=scale.Palette.Soil.material then
        hide()
        return false
    end
    trace(hit,spec,whole,sent)
    return whole
end
local function strike(ch,tool,target,whole,repeated)
    if whole==nil then return end
    local id=tool:GetAttribute("GearId")
    local interval=whole and .75 or tool:GetAttribute("SwingInterval")
    if not whole and interval and catalog.tools[id] then interval=catalog.interval(id,tool:GetAttribute("GearLevel"),player) end
    local now=os.clock()
    if not interval or not catalog.tools[id] or now<nextStrike then return end
    -- Keep the same deadline across releases, toggles and equipment changes.
    local base=if repeated and nextStrike>0 then math.max(nextStrike,now-math.min(interval*.25,1/60)) else now
    nextStrike=base+interval
    local token,generation=press,interrupted
    swing(ch,id,interval)
    task.delay(interval*.44,function()
        if generation~=interrupted or (repeated and token~=press) then return end
        if player.Character==ch and tool.Parent==ch and tool:GetAttribute("GearId")==id and not ch:GetAttribute("FocusUntil") and gui.Enabled then
            local hud=player.PlayerGui:FindFirstChild("FirstPlay16")
            local root=ch:FindFirstChild("HumanoidRootPart")
            if root and not (hud and hud:GetAttribute("Modal")) and targetAt(ch,root,target,tool,true)~=nil then
                remote:FireServer(target,id)
            end
        end
    end)
end
local function aimAt(root,mode,point)
    -- MoltenAimV1
    local camera=workspace.CurrentCamera
    if not camera then return end
    local target,direction
    if mode=="mouse" and (camera.Focus.Position-camera.CFrame.Position).Magnitude>1 then
        target=mouse.Hit.Position
    else
        if mode=="mouse" then point=camera.ViewportSize*.5 end
        if not point then return end
        local view=camera:ViewportPointToRay(point.X,point.Y)
        local params=RaycastParams.new()
        params.FilterType=Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances={player.Character}
        local hit=workspace:Raycast(view.Origin,view.Direction*100,params)
        target=hit and hit.Position
        direction=view.Direction
        local depth=-root.Position.Y
        if depth>=scale.Layers[2].bottom-scale.BlendWidth and depth<scale.Layers[3].bottom+scale.BlendWidth then
            local hum=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum:GetState()==Enum.HumanoidStateType.Swimming and hit and hit.Material==Enum.Material.Water
                and direction.Y<-.1 and target.Y>=root.Position.Y-.1 then
                -- Aim past the surface under the lens. The swimmer's root sits below that surface.
                local offset=view.Origin-root.Position
                local along=offset:Dot(direction)
                local disc=25-offset:Dot(offset)+along*along
                if disc>0 then target=view.Origin+direction*(math.sqrt(disc)-along) end
            end
        end
    end
    if target and (target-root.Position).Magnitude<20 then return target end
    local depth=-root.Position.Y
    if (depth>=scale.LavaStart and depth<scale.LavaEnd)
        or (depth>=scale.Layers[2].bottom-scale.BlendWidth and depth<scale.Layers[3].bottom+scale.BlendWidth) then
        local hum=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if hum and hum:GetState()==Enum.HumanoidStateType.Swimming then
            -- A submerged ray can miss or hit a distant wall. Supply a direction
            -- inside the normal reach check, matching the server's 5-stud cut.
            local dir=target and (target-root.Position) or direction
            if dir and dir.Magnitude>.01 then return root.Position+dir.Unit*5 end
        end
    end
    return target
end
local function activate(mode,point,touch)
    if player:GetAttribute("DigCursorFree") then return end
    if not gui.Enabled then return end
    local ch=player.Character
    local tool=ch and ch:FindFirstChildOfClass("Tool")
    local root=ch and ch:FindFirstChild("HumanoidRootPart")
    local hud=player.PlayerGui:FindFirstChild("FirstPlay16")
    if not root or not tool or not tool:GetAttribute("MasterDig") or ch:GetAttribute("FocusUntil") or (hud and hud:GetAttribute("Modal")) then return end
    local id=tool:GetAttribute("GearId")
    local spec=catalog.tools[id]
    if not spec then return end
    if autoTool and (autoTool~=tool or autoId~=id) then reset() end
    if autoTool then
        if spec.row==3 then reset() end
        return
    end
    autoTool,autoId,autoMode,autoPoint=tool,id,mode,touch
    if spec.row==3 or spec.row==4 then script:SetAttribute("SfxMotor",id) end
    local target=aimAt(root,mode,point)
    if target then strike(ch,tool,target,targetAt(ch,root,target,tool),spec.row==3) end
end
input.InputBegan:Connect(function(key,used)
    if used then return end
    if key.UserInputType==Enum.UserInputType.MouseButton1 then activate("mouse")
    elseif key.UserInputType==Enum.UserInputType.Touch then activate("touch",key.Position,key) end
end)
input.InputEnded:Connect(function(key)
    if autoId and catalog.tools[autoId].row==3 then
        -- Keep a stable screen coordinate after the finger leaves the glass.
        if key==autoPoint then autoPoint={Position=key.Position} end
        return
    end
    if (autoMode=="mouse" and key.UserInputType==Enum.UserInputType.MouseButton1)
        or (autoMode=="touch" and key==autoPoint) then reset(true) end
end)
game:GetService("RunService").Heartbeat:Connect(function()
    local ch = player.Character
    local root = ch and ch:FindFirstChild("HumanoidRootPart")
    gui.Enabled = root~=nil and player:GetAttribute("Site")~=nil
    local depth=root and -root.Position.Y or 0
    local water
    if gui.Enabled then
        if depth>=scale.LavaStart-100 and depth<scale.LavaEnd+100 then water="Lava"
        elseif depth>=scale.Layers[2].bottom-scale.BlendWidth-100 and depth<=scale.Layers[3].bottom+scale.BlendWidth+100 then water=if depth>=simple14[12].top then "DenseIron" else "Liquid" end
    end
    setLiquidView(water)
    local finish=ch and ch:GetAttribute("FocusUntil")
    updateReturn(ch,finish)
    local active=ch and ch:FindFirstChildOfClass("Tool")
    local hud=player.PlayerGui:FindFirstChild("FirstPlay16")
    if not gui.Enabled or finish or not active or not active:GetAttribute("MasterDig") or (hud and hud:GetAttribute("Modal")) then
        hide()
        reset()
        return
    end
    if autoTool and (autoTool~=active or autoId~=active:GetAttribute("GearId")) then reset() end
    local target=aimAt(root,autoMode or "mouse",autoPoint and autoPoint.Position)
    if not target then hide() return end
    local whole=targetAt(ch,root,target,active)
    if whole==nil then hide() end
    -- A hole, a missed ray or standing outside the plot must not stall the motor.
    -- The server checks reach, plot ownership and terrain for every impact.
    if autoTool then strike(ch,active,target,whole,true) end
end)
