-- DTC ore auto sale and terrain 512 v1
local hud=require(game.ServerScriptService:WaitForChild("HUDData"))
local archive=require(script.Parent.MineArchive)
local Players = game:GetService("Players")
local core = workspace:WaitForChild("Core52")
local terrain = workspace.Terrain
local scale = require(game:GetService("ReplicatedStorage"):WaitForChild("MineScale"))
local DEPTH, STEP, HALF = scale.Studs, 64, 75
local liquidTop,liquidBottom=scale.Layers[2].bottom,scale.Layers[3].bottom
assert(not workspace.FallHeightEnabled or workspace.FallenPartsDestroyHeight < -DEPTH-10,
    "Set Workspace.FallenPartsDestroyHeight = -20500 in Studio first")
local rulesModule = script.Parent:FindFirstChild("PlotRules")
local rules = rulesModule and require(rulesModule)
local remote = Instance.new("RemoteEvent")
remote.Name = "Dig19200"
local rigImpact=Instance.new("UnreliableRemoteEvent")
rigImpact.Name="RigImpact"
rigImpact.Parent=remote
local mines, timers = {}, {}
local V = Vector3.new
local function slab(parent, center, size, template)
    local p = template and template:Clone() or Instance.new("Part")
    p.Name = "MineBoundary"
    p.Anchored = true
    p.Size = size
    p.CFrame = CFrame.new(center)
    if not template then
        p.Transparency = 1
        p.CanQuery = true
        p.CastShadow = false
    end
    p.Parent = parent
    return p
end

-- Cut rectangular openings in the two overlapping floor layers.
local function split(part, holes, radius)
    local c, h = part.Position, part.Size/2
    local rects = {{c.X-h.X,c.Z-h.Z,c.X+h.X,c.Z+h.Z}}
    for _,m in ipairs(holes) do
        local nextRects = {}
        local function add(x,z,u,w)
            if u>x and w>z then table.insert(nextRects,{x,z,u,w}) end
        end
        for _,rect in ipairs(rects) do
            local x,z,u,w = table.unpack(rect)
            local a,b = math.max(x,m.x-radius),math.max(z,m.z-radius)
            local d,e = math.min(u,m.x+radius),math.min(w,m.z+radius)
            if a<d and b<e then
                add(x,z,a,w) add(d,z,u,w) add(a,z,d,b) add(a,e,d,w)
            else
                add(x,z,u,w)
            end
        end
        rects = nextRects
    end
    for _,r in ipairs(rects) do
        local x,z,u,w = table.unpack(r)
        slab(part.Parent,V((x+u)/2,c.Y,(z+w)/2),V(u-x,2*h.Y,w-z),part)
    end
    part.Transparency,part.CanCollide,part.CanQuery = 1,false,false
end

local deposits = require(script:WaitForChild("DepositLayout"))
-- Keep the palette local to this mine, without recoloring the surface map.
local slots,resourceBySlot={},{}
local slot=23
for _,band in require(game.ReplicatedStorage:WaitForChild("MineSimple14")) do
    local layer=scale.Palette[band.kind]
    if layer.liquid then continue end
    while slot<=62 and terrain:GetMaterialSlot(slot) do slot+=1 end
    assert(slot<=62,"No free terrain material slot")
    terrain:SetMaterialSlot(slot,layer.material,band.name,Color3.new(1,1,1))
    slots[layer]=slots[layer] or {}
    table.insert(slots[layer],{top=band.top,slot=slot})
    resourceBySlot[slot]="Terrain_"..band.kind
    slot+=1
end
local function bandSlot(layer,depth)
    local list=slots[layer]
    if not list then return 0 end
    for i=#list,2,-1 do
        if depth>=list[i].top then return list[i].slot end
    end
    return list[1].slot
end

local geology=require(script:WaitForChild("Geology"))
-- Ordinary lava stays in its generated or saved cells until mined.
local function inMoltenBand(d)
    return (d>=scale.LavaStart and d<scale.LavaEnd)
        or (d>=liquidTop-scale.BlendWidth and d<liquidBottom+scale.BlendWidth)
end

local function fillSection(m,top,height)
    -- Only the top voxel row supports the sand rim. Deeper backing
    -- voxels outside the dig limit would leave a second face on the wall.
    if top==0 and height>4 then
        fillSection(m,0,4)
        fillSection(m,4,height-4)
        return
    end
    local radius=top==0 and 80 or 76
    local width=radius*2/4
    local region=Region3.new(V(m.cx-radius,-top-height,m.cz-radius),V(m.cx+radius,-top,m.cz+radius))
    local indices,solid,water={},{},{}
    local layers,samples={},{}
    for y=1,height/4 do
        layers[y],samples[y]=geology.slice(m.seed,top+height-4*y+2)
    end
    for x=1,width do
        indices[x],solid[x],water[x]={},{},{}
        for y=1,height/4 do
            -- Roblox voxel rows run from the bottom towards the surface.
            local depth=top+height-4*y
            local layer,sample=layers[y],samples[y]
            local row=table.create(width,bandSlot(layer,depth+2))
            local density=table.create(width,layer.liquid and 0 or (depth==0 and .5 or 1))
            local liquid=table.create(width,layer.liquid and 1 or 0)
            if sample then
                local dx=4*x-radius-2
                for z=1,width do
                    local dz=4*z-radius-2
                    local material=if m.turn==0 then sample(dx,dz) else sample(archive.offset(m.turn,dx,dz))
                    row[z]=bandSlot(material,depth+2)
                    density[z]=material.liquid and 0 or 1
                    liquid[z]=material.liquid and 1 or 0
                end
            end
            indices[x][y],solid[x][y],water[x][y]=row,density,liquid
            local localX=x-1-(width-38)/2
            if m.archive and localX>=0 and localX<38 then
                archive.apply(m.archive,depth,localX,row,solid[x][y],water[x][y])
            end
        end
    end
    terrain:WriteVoxelChannels(region,4,{
        SolidMaterialIndex=indices,SolidOccupancy=solid,LiquidOccupancy=water
    })
end

local function extend(m, depth)
    while m.loaded < math.min(DEPTH,depth+STEP) do
        local height = math.min(STEP,DEPTH-m.loaded)
        fillSection(m,m.loaded,height)
        local index=m.loaded/STEP
        local list=deposits.generate(m,index,height)
        if m.archive then deposits.restore(m,list,index) end
        m.loaded += height
    end
end

local all = {}
for _,id in ipairs({"PlotA","PlotB","PlotC","PlotD"}) do
    local p = core:WaitForChild(id)
    local d = p.DigSite
    local x,z = d.Position.X,d.Position.Z
    local m = {x=x,z=z,cx=math.round(x/4)*4,cz=math.round(z/4)*4,loaded=0,plot=p}
    m.base = assert(p:FindFirstChild("Dune sand") or p:FindFirstChild("Gravel"))
    mines[id] = m
    table.insert(all,m)
end
-- Recess the foundation inside the walls so their faces never coincide.
local streams=core:FindFirstChild("Waterways")
if streams and streams:FindFirstChild("Subgrade") then
    for _,piece in streams.Subgrade:GetChildren() do
        if piece:IsA("BasePart") and piece.Name=="Subsoil" then
            split(piece,all,HALF+1)
        end
    end
else
    split(core.Foundation,all,HALF+1)
end
for _,m in ipairs(all) do
    local p = m.plot
    deposits.init(m)
    split(m.base,{m},HALF)
    for _,v in ipairs(p:GetChildren()) do
        if v.Name=="Soil" or v.Name=="DigSite" then
            v.Transparency,v.CanCollide,v.CanQuery = 1,false,false
        end
    end
    -- A flat voxel face can land exactly on the 75-stud boundary.
    -- Keep the opaque face slightly in front, including at chunk seams.
    local wallHalf = HALF-.25
    local thickness = 16
    local function bedrock(center, size)
        local part = slab(p,center,size)
        part.Name = "MineWall"
        part.Material = Enum.Material.Slate
        part.Color = Color3.fromRGB(70,63,61)
        part.Transparency = 0
        part.CanCollide = true
        part.CanQuery = true
        part.CanTouch = false
    end
    for i=0,DEPTH-1,1200 do
        -- The sand rim itself closes the top of the shaft.
        local top = i==0 and (m.base.Position.Y-m.base.Size.Y/2) or -i
        local bottom = -math.min(i+1200,DEPTH)
        local wall = top-bottom
        local y = (top+bottom)/2
        for _,sign in ipairs({-1,1}) do
            local offset = sign*(wallHalf+thickness/2)
            bedrock(V(m.x+offset,y,m.z),V(thickness,wall,2*(wallHalf+thickness)))
            bedrock(V(m.x,y,m.z+offset),V(2*wallHalf,wall,thickness))
        end
    end
    local floor = slab(p,V(m.x,-DEPTH-2,m.z),V(154,4,154))
    m.coreFloor=floor
    floor.Transparency = 0
    floor.Material = Enum.Material.Neon
    floor.Color = Color3.fromRGB(255,125,45)
    extend(m,0)
    p:GetAttributeChangedSignal("Occupant"):Connect(function()
        if p:GetAttribute("Occupant") ~= "" then return end
        m.owner,m.archive,m.ready=nil,nil,false
        m.turn=0
        m.wear=nil
        -- The next owner gets fresh ground. Rebuild deeper slices only on demand.
        for start = 0,m.loaded-1,1024 do
            local height = math.min(1024,m.loaded-start)
            local width=start==0 and 160 or 152
            terrain:FillBlock(CFrame.new(m.cx,-start-height/2,m.cz),V(width,height,width),Enum.Material.Air)
        end
        deposits.reset(m)
        m.loaded = 0
        extend(m,0)
    end)
end

task.spawn(function()
    while task.wait(.10) do
        for _,m in all do
            if m.wear and m.ready and m.owner and hud.Mine(m.owner)==m.archive then
                local now=os.clock()
                if now>=(m.nextWearSweep or 0) then
                    m.nextWearSweep=now+.5
                    for point,hit in m.wear do
                        if now>=hit.expires then m.wear[point]=nil end
                    end
                end
            end
        end
    end
end)

-- The profile owns all mutations even after SiteController frees the slot.
local function restoreMine(m,player,data)
    m.owner,m.archive,m.seed=player,data,data.seed
    m.turn=archive.bindPlot(data,m.plot)
    m.ready=false
    m.wear={}
    data.damage={} -- Ignore unfinished strikes from older saves.
    deposits.reset(m)
    m.loaded=0
    local limit=math.min(DEPTH,(data.last+2)*STEP)
    if not next(data.blocks) then limit=STEP end
    while m.loaded<limit do
        if m.archive~=data or m.plot:GetAttribute("Occupant")~=player.Name then return end
        extend(m,m.loaded)
        if m.loaded<limit and m.loaded%(STEP*4)==0 then task.wait() end
    end
    local ok,err=pcall(hud.ResumePosition,player,m.plot,m.loaded)
    if not ok then warn("Mine return failed",err) end
    m.ready=true
    player:SetAttribute("MineReady",true)
end
local rebirthRequest=Instance.new("RemoteEvent")
rebirthRequest.Name="CoreRebirthRequest"
local recent=setmetatable({},{__mode="k"})
rebirthRequest.OnServerEvent:Connect(function(pl,expected,confirmation)
    if confirmation~="RESET_MY_MINE" or type(expected)~="number" or os.clock()<(recent[pl] or 0) then return end
    recent[pl]=os.clock()+1
    local m=mines[pl:GetAttribute("Site")]
    local ch=pl.Character
    local hum=ch and ch:FindFirstChildOfClass("Humanoid")
    if not m or not m.ready or m.owner~=pl or m.archive~=hud.Mine(pl) or not pl:GetAttribute("MineReady")
        or m.plot:GetAttribute("Occupant")~=pl.Name or not hum or hum.Health<=0 or not rules then
        rebirthRequest:FireClient(pl,false,"내 부지에서 다시 시도해 주세요.")
        return
    end
    local target=rules.entranceCFrame(m.plot,ch)
    local data,reason=hud.Rebirth(pl,expected)
    if not data then rebirthRequest:FireClient(pl,false,reason) return end
    m.ready=false
    m.archive=data
    ch:PivotTo(target)
    local root=ch:FindFirstChild("HumanoidRootPart")
    if root then root.AssemblyLinearVelocity=V(0,0,0) end
    for start=0,m.loaded-1,1024 do
        local height=math.min(1024,m.loaded-start)
        local width=if start==0 then 160 else 152
        terrain:FillBlock(CFrame.new(m.cx,-start-height/2,m.cz),V(width,height,width),Enum.Material.Air)
    end
    restoreMine(m,pl,data)
    local saved=hud.save(pl,false)
    if pl.Parent==Players then
        rebirthRequest:FireClient(pl,true,if saved then "환생 완료" else "환생 완료 · 저장 재시도 중")
    end
end)
rebirthRequest.Parent=game.ReplicatedStorage
task.spawn(function()
    while task.wait(.1) do
        for _,pl in Players:GetPlayers() do
            local m=mines[pl:GetAttribute("Site")]
            local data=hud.Mine(pl)
            if data and m and not m.owner and m.plot:GetAttribute("Occupant")==pl.Name then
                task.spawn(restoreMine,m,pl,data)
            end
        end
    end
end)

-- Sweep the server's last observed fall segment, including skipped replication frames.
-- Stop on terrain and buried relics, never on water or non-colliding ore.
local solidRay=RaycastParams.new()
solidRay.FilterType=Enum.RaycastFilterType.Include
local landingSurfaces={terrain}
for _,mine in all do
    table.insert(landingSurfaces,mine.deposits)
    if mine.coreFloor then table.insert(landingSurfaces,mine.coreFloor) end
end
solidRay.RespectCanCollide=true
solidRay.FilterDescendantsInstances=landingSurfaces
solidRay.IgnoreWater=true
local falling={}
local function protectLanding(player)
    local m=mines[player:GetAttribute("Site")]
    local ch=player.Character
    local root=ch and ch:FindFirstChild("HumanoidRootPart")
    local prev=falling[player]
    if not root or not m or not m.ready or m.owner~=hud.Host(player) then
        falling[player]=nil
        return
    end
    local pos=root.Position
    if math.abs(pos.X-m.x)>HALF or math.abs(pos.Z-m.z)>HALF or pos.Y>16 then
        falling[player]=nil
        return
    end
    if not prev or prev.root~=root or prev.mine~=m then
        prev={root=root,mine=m,pos=pos}
        falling[player]=prev
    end
    local delta=pos-prev.pos
    local hit
    if delta.Y < -1 and delta.Magnitude<15000 then
        hit=workspace:Raycast(prev.pos,delta,solidRay)
    end
    prev.pos=pos
    if not hit and -pos.Y>m.loaded+2 and m.loaded<DEPTH then
        -- Recover a character already below the loaded terrain after spawning or reconnecting.
        local from=V(pos.X,-math.max(0,m.loaded-256),pos.Z)
        hit=workspace:Raycast(from,-Vector3.yAxis*260,solidRay)
        if not hit then
            local surface=rules and rules.entranceCFrame(m.plot,ch)
            if not surface then return end
            ch:PivotTo(surface)
            root.AssemblyLinearVelocity=Vector3.zero
            root.AssemblyAngularVelocity=Vector3.zero
            falling[player]=nil
            return
        end
    end
    if not hit or hit.Normal.Y<=0 or pos.Y>hit.Position.Y then return end
    local hum=ch:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health<=0 or hum.SeatPart then return end
    local safe=hit.Position+Vector3.yAxis*math.max(3.5,hum.HipHeight+root.Size.Y*.5+.5)
    ch:PivotTo(ch:GetPivot()+(safe-pos))
    root.AssemblyLinearVelocity=Vector3.zero
    root.AssemblyAngularVelocity=Vector3.zero
    prev.pos=safe
end
game:GetService("RunService").Heartbeat:Connect(function()
    for _,player in Players:GetPlayers() do protectLanding(player) end
end)
Players.PlayerRemoving:Connect(function(player) falling[player]=nil end)

-- Swimmers can cross the liquid without swinging. Prefetch only from loaded cells.
task.spawn(function()
    while task.wait(.25) do
        for _,player in ipairs(Players:GetPlayers()) do
            local m=mines[player:GetAttribute("Site")]
            local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            if m and m.ready and m.owner==hud.Host(player) and root and m.plot:GetAttribute("Occupant")==m.owner.Name then
                local p=root.Position
                local d=-p.Y
                local hum=player.Character:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health>0 and hud.Host(m.owner)==m.owner and d<=m.loaded
                    and math.abs(p.X-m.x)<=HALF and math.abs(p.Z-m.z)<=HALF then
                    deposits.pickupNearby(m,player,p)
                end
                if inMoltenBand(d+16) and d<=m.loaded and d+STEP>m.loaded
                    and math.abs(p.X-m.x)<=HALF and math.abs(p.Z-m.z)<=HALF then
                    extend(m,d)
                end
            end
        end
    end
end)

-- All visual sublayers share their original resource key.

local tools=require(game.ReplicatedStorage:WaitForChild("ToolCatalog"))
local bagNotice={}
-- Smooth ellipsoid in the plane of the struck surface. Keep occupancy in
-- the fringe, so the exposed walls do not follow whole four-stud cells.
local function roundWeight(delta,normal,radius)
    local axial=delta:Dot(normal)
    local radial=math.sqrt(delta:Dot(delta)+.42*axial*axial)
    return math.clamp(.5+(radius-radial)/4,0,1)
end
-- Signed distance inside the nominal width. Stable across retries and saves.
local function boreMargin(x,z,y,h)
    local ax,az=math.abs(x),math.abs(z)
    local r=h*.58
    local u,v=math.max(0,ax-h+r),math.max(0,az-h+r)
    local edge=if u==0 or v==0 then h-math.max(ax,az) else r-math.sqrt(u*u+v*v)
    local scale=math.max(6,h*.36)
    local erosion=math.clamp(.38+math.noise(x/scale+.27,z/scale+.71,y/31)*.8+math.noise(x/6,z/6,y/12)*.28,0,1)
    return edge-math.min(4.6,h*.14)*erosion
end
-- Balance the first moments of the nominal cut on the 4-stud voxel grid.
-- Only adjust fractional rim cells. Never compensate for previously mined terrain.
local function boreCoverage(region,axis,h)
    local size=region.Size
    local first=region.CFrame.Position-size*.5+V(2,2,2)-axis
    local mask,rim={},{}
    local mx,mz=0,0
    for i=1,size.X/4 do
        local row={}
        mask[i]=row
        local x=first.X+4*(i-1)
        for j=1,size.Z/4 do
            local z=first.Z+4*(j-1)
            local w=math.clamp((boreMargin(x,z,axis.Y,h)+2)/4,0,1)
            row[j]=w
            mx+=x*w
            mz+=z*w
            if w>0 and w<1 then table.insert(rim,{row,j,x,z}) end
        end
    end
    -- Solve both axes together. Re-solve if a rim cell saturates.
    for _=1,6 do
        if mx*mx+mz*mz<1e-8 then break end
        local xx,xz,zz=0,0,0
        for _,c in rim do
            local x,z=c[3],c[4]
            xx+=x*x
            xz+=x*z
            zz+=z*z
        end
        local det=xx*zz-xz*xz
        if det<=0 then break end
        local dx,dz=(mx*zz-mz*xz)/det,(mz*xx-mx*xz)/det
        for k=#rim,1,-1 do
            local c=rim[k]
            local row,j,x,z=c[1],c[2],c[3],c[4]
            local old=row[j]
            local w=math.clamp(old-x*dx-z*dz,0,1)
            row[j]=w
            mx+=x*(w-old)
            mz+=z*(w-old)
            if w==0 or w==1 then table.remove(rim,k) end
        end
    end
    return mask
end
local function excavate(m, hit, player, spec, whole, rigRegion, level)
    local take,commit,sell
    if rigRegion then
        take,commit,sell=hud.BeginRig(player,m.plot.Name)
        m.rigIncome=0
    else
        take,commit=hud.BeginDig(player)
    end
    if not take then
        local now=os.clock()
        local notice=game.ReplicatedStorage:FindFirstChild("HUD16Action")
        if not rigRegion and notice and player:GetAttribute("HUD16State") and now>=(bagNotice[player] or 0) then
            bagNotice[player]=now+3.2
            notice:FireClient(player,"가방이 가득 찼어요. 광물 감정사에게 지형을 판매해 주세요.")
        end
        return 0
    end
    local pos = hit.Position
    if math.abs(pos.X-m.x)>HALF or math.abs(pos.Z-m.z)>HALF or pos.Y < -DEPTH then return 0 end
    local center = if rigRegion then V(pos.X,rigRegion.CFrame.Y,pos.Z) else pos-hit.Normal*1.8
    local coverage=if rigRegion then boreCoverage(rigRegion,center,spec.half) else nil
    local top,bottom
    if rigRegion then
        extend(m,-center.Y)
    elseif whole then
        -- Match the archive's 38 x 38 cells, including the partial wall voxels.
        top=math.max(0,math.floor(-center.Y/4)*4)
        if top>=DEPTH then return 0 end
        bottom=math.min(DEPTH,top+64)
        extend(m,bottom)
    else
        extend(m,math.max(0,-center.Y))
    end
    local bonus=tools.effects(if whole or rigRegion or not spec.row then nil else player)
    local rebirthPower=1+.2*math.clamp(player and player:GetAttribute("RebirthCount") or 0,0,30)
    if not whole and not rigRegion then spec=tools.radius(spec,player) end
    local reach=math.max(spec.soil,spec.rock,spec.liquid or 0)*1.86+4
    local delta = V(reach,reach,reach)
    local region = if rigRegion then rigRegion elseif whole then Region3.new(V(m.cx-76,-bottom,m.cz-76),V(m.cx+76,-top,m.cz+76))
        else Region3.new(center-delta,center+delta):ExpandToGrid(4)
    local origin = region.CFrame.Position-region.Size/2
    local cells=terrain:ReadVoxelChannels(region,4,{"SolidMaterialIndex","SolidOccupancy","LiquidOccupancy"})
    local occupancy=cells.SolidOccupancy
    local volume,deepest = 0,0
    local cutKind,cutPoint,cutDistance
    local manual=not whole and not rigRegion
    local now=os.clock()
    local cleared=true
    local changes={}
    local nearest,progress,wet,broken=math.huge,0,false,false
    local wear=m.wear
    local shovel=manual and spec.row==1
    local limit=manual and tools.cutLimit(spec)
    local footprint=shovel and tools.shovelRadius(spec,hit.Material,scale.Palette.Soil.material)

    -- All handheld tools can stall on a rounded solid rim. Liquid suction is separate.
    -- Retry just the nearest such voxel if this swing could not damage anything.
    local rimX,rimY,rimZ,rimDistance
    local function cutPlane(x,plane,finishRim)
        for y,row in ipairs(plane) do
            if finishRim and y~=rimY then continue end
            for z,amount in ipairs(row) do
                if finishRim and z~=rimZ then continue end
                local liquid=cells.LiquidOccupancy[x][y][z]>0
                local old=liquid and cells.LiquidOccupancy[x][y][z] or amount
                local point = origin+V(x-.5,y-.5,z-.5)*4
                if old>0 and point.Y<0 and point.Y > -DEPTH
                    and math.abs(point.X-m.x)<=HALF and math.abs(point.Z-m.z)<=HALF then
                    local key=if liquid then (if -point.Y<scale.LavaEnd then "Terrain_Lava" else "Terrain_Liquid")
                        else resourceBySlot[cells.SolidMaterialIndex[x][y][z]]
                    if not key then cleared=false continue end
                    -- Check each solid cell before wear, rim retries or inventory credit.
                    if shovel and not liquid and key~="Terrain_Soil" then continue end
                    local radius=if liquid then spec.liquid or spec.rock elseif footprint then footprint
                        elseif key=="Terrain_Soil" then spec.soil else spec.rock
                    local offset=point-center
                    local before=math.round(old*255)
                    local ticks,carry=before,0
                    local full=if point.Y==-2 and not liquid then 128 else 255
                    local previous=wear[point]
                    local pending=if previous and now<previous.expires then previous.amount else 0
                    local distance=offset.Magnitude
                    if rigRegion then
                        local cover=coverage[x][z]
                        local keep=math.round(full*(1-cover))
                        ticks=math.max(0,before-keep)
                        if ticks==0 then continue end
                    elseif not whole then
                        if not liquid then
                            if limit and distance>limit and not finishRim then
                                -- On steep corners the inward centre can miss the very cell
                                -- touched by the ray. Only consider a partial cell on that face.
                                if before>0 and before<full then
                                    local contact=point-pos
                                    local d=contact.Magnitude
                                    if d<=limit and math.max(math.abs(contact.X),math.abs(contact.Y),math.abs(contact.Z))<=2.02
                                        and contact:Dot(hit.Normal)<0 and (not rimDistance or d<rimDistance) then
                                        rimX,rimY,rimZ,rimDistance=x,y,z,d
                                    end
                                end
                                continue
                            end
                            if shovel and math.abs(offset:Dot(hit.Normal))>3.5 then continue end
                        end
                        local weight=if liquid then math.clamp((radius+2-distance)/4,0,1)
                            else roundWeight(offset,hit.Normal,radius)
                        -- The closest voxel is always a centre hit, even at grid corners.
                        if distance<=math.min(radius,math.sqrt(12)) or (not liquid and radius>0
                            and offset.X>-2 and offset.X<=2 and offset.Y>-2 and offset.Y<=2
                            and offset.Z>-2 and offset.Z<=2) then weight=1 end
                        -- A stalled swing treats the single selected fragment as the target.
                        if finishRim then weight=1 end
                        if weight<=0 then continue end
                        if not liquid and weight<1 then
                            -- Never refill a previously damaged cell or pay twice for its rim.
                            ticks=before-math.round(full*(1-weight))
                            if ticks<=0 then
                                if before>0 and before<full then
                                    local d=(point-pos).Magnitude
                                    if d<=radius+2 and (not rimDistance or d<rimDistance) then
                                        rimX,rimY,rimZ,rimDistance=x,y,z,d
                                    end
                                end
                                continue
                            end
                        end
                        -- Each voxel has an independent three-second window shared by all miners.
                        local strength=rebirthPower*bonus.power*(if liquid then bonus.liquid else 1)
                        carry=pending+full*strength*tools.damage(spec,key,-point.Y,level)*(if shovel and not liquid then 1 else weight)
                        if carry>=before-1e-8 then carry=0 else ticks=0 end
                    end
                    local removed=if ticks>0 then take(key,ticks,-point.Y,manual) else 0
                    if removed==ticks then
                        if manual and ticks==0 then
                            wear[point]={amount=carry,expires=now+3}
                        elseif removed>0 then
                            wear[point]=nil
                        end
                    end
                    local fraction=math.clamp(1-(before-removed-carry)/full,0,1)
                    if removed==ticks then
                        if distance<nearest then
                            nearest=distance
                            progress=fraction
                            wet=liquid
                            broken=removed==before
                        end
                    end

                    if removed<ticks then cleared=false end
                    if removed==0 then
                        if manual and ticks==0 and distance<(cutDistance or math.huge) then
                            cutDistance,cutKind,cutPoint=distance,key:sub(9),point
                        end
                        continue
                    end
                    if distance<(cutDistance or math.huge) then
                        cutDistance=distance
                        cutKind=key:sub(9)
                        cutPoint=point
                    end
                    local left=(before-removed)/255
                    table.insert(changes,{point,before-removed})
                    if left<old then
                        -- Only a fully cleared bottom voxel can finish the mine.
                        deepest=math.max(deepest,math.floor(-point.Y+2-4*left))
                    end
                    volume += removed*64/255
                    if liquid then
                        cells.LiquidOccupancy[x][y][z]=left
                    else
                        row[z]=left
                        if left==0 then cells.SolidMaterialIndex[x][y][z]=0 end
                    end
                end
            end
        end
    end
    for x,plane in ipairs(occupancy) do cutPlane(x,plane,false) end
    if rimX and nearest==math.huge then
        cutPlane(rimX,occupancy[rimX],true)
    end
    if volume>0 then
        terrain:WriteVoxelChannels(region,4,{SolidMaterialIndex=cells.SolidMaterialIndex,
            SolidOccupancy=occupancy,LiquidOccupancy=cells.LiquidOccupancy})
        for _,change in changes do
            local point=change[1]
            archive.write(m.archive,(point.X-m.cx+74)/4,(-point.Y-2)/4,(point.Z-m.cz+74)/4,change[2])
        end
        if not rigRegion then commit() end
        m.archive.volume+=volume
        if whole then
            deposits.sweep(m,top,bottom,player)
        elseif not rigRegion then
            deposits.reveal(m,center,player,nil,true,sell)
        end
    end
    -- Even an already hollow layer can contain an uncollected deposit.
    if rigRegion and cleared then
        deposits.reveal(m,center,player,spec.half,true,sell,boreMargin)
    end
    if rigRegion then m.rigIncome,m.rigMembers=commit() end
    if volume>0 then hud.RecordDig(player,deepest) end
    return volume,cleared,progress,wet,broken,cutKind,cutPoint
end

-- The rig cuts one grid-aligned layer, using exactly the same inventory,
-- archive, depth and deposit transaction as a manual excavation.
-- Relics use the same oriented box for manual recovery and rig contact.
-- Test the closest point on the relic against the rounded cut.
local function rigContact(m,x,z,half,d)
    for _,e in m.relics or {} do
        if e.collected then continue end
        local delta=e.box:PointToObjectSpace(V(x,-d-2,z)):Abs()
        if delta.Y<=e.half.Y+2 and delta.X<=e.half.X+half and delta.Z<=e.half.Z+half then
            local axis=V(x,-d-2,z)
            local localPoint=e.box:PointToObjectSpace(axis)
            local q=e.box:PointToWorldSpace(localPoint:Max(-e.half):Min(e.half))-axis
            if boreMargin(q.X,q.Z,axis.Y,half)>=0 then return e end
        end
    end
end

local function installRig(m)
    local model=m.plot:FindFirstChild("VerticalExcavator1")
    if not model then return end
    local assemble=require(game.ServerStorage.RigAssembly)
    local foot=model:FindFirstChild("Skid",true)
    local head,home,socket
    local mount=Instance.new("Attachment")
    mount.Name="RigConsole"
    mount.Position=V(0,foot.Size.Y/2+2,foot.Size.Z/2)
    mount.Parent=foot
    local prompt=Instance.new("ProximityPrompt")
    prompt.Name="RigSwitch"
    prompt.MaxActivationDistance=15
    prompt.RequiresLineOfSight=false
    prompt.Style=Enum.ProximityPromptStyle.Custom
prompt.HoldDuration=0
local control=Instance.new("RemoteEvent")
control.Name="Control"
control.Parent=prompt

    prompt.KeyboardKeyCode=Enum.KeyCode.E
    prompt.Enabled=false
    prompt.Parent=mount
    local bitPrompt,bitMount,operate
    local level,x,z,half,stepTime,maxDepth
    local function configure(tier)
        if tier==0 then
            prompt.Enabled=false
            if bitPrompt then bitPrompt.Enabled=false end
            local old=model:FindFirstChild("Assembly")
            if old then old:Destroy() end
            foot.Anchored=true
            foot.Transparency=1
            foot.CanCollide=false
            foot.CanTouch=false
            foot.CanQuery=false
            head,bitPrompt,bitMount=nil,nil,nil
            for _,key in {"BitOrigin","ChuckOrigin","DTCModel","BlockedRelic"} do model:SetAttribute(key,nil) end
            for _,key in {"RigDepth","MaxRigDepth","BoreWidth","StepTime","RigMembers","RigLevel"} do model:SetAttribute(key,0) end
            model:SetAttribute("Drilling",false)
            model:SetAttribute("CoinsPerSecond","0")
            level=0
            return
        end
        local spec=tools.rigs[tier]
        local skin=assemble(m.plot,model,tier,spec)
        -- Assembly moves the skid on each tier change. Keep the switch beside the cooler.
        local cooler=m.plot:GetAttribute("CoolerMount")
        if typeof(cooler)=="CFrame" then
            local towardCenter=math.sign(m.x-cooler.Position.X)
            mount.WorldPosition=cooler:PointToWorldSpace(V(0,3,-3))+V(8*towardCenter,0,0)
        end
        head=skin.Head
        -- Keep the chuck seated. Fit the cutter between the drive and the first voxel.
        if skin:GetAttribute("Fleet08") then
            local mount=skin:GetAttribute("ChuckOrigin")
            local low,high=math.huge,-math.huge
            local blades={}
            for _,part in head:GetDescendants() do
                if part:IsA("BasePart") and part.Transparency<1 then
                    table.insert(blades,part)
                    low=math.min(low,part.Position.Y-part.Size.Y*.5)
                    high=math.max(high,part.Position.Y+part.Size.Y*.5)
                end
            end
            if high>low then
                local tip=-4.25
                local span=mount.Y-tip
                local ratio=span/(high-low)
                for _,part in blades do
                    local cf=part.CFrame
                    local y=tip+(cf.Y-low)*ratio
                    part.Size=V(part.Size.X,part.Size.Y*ratio,part.Size.Z)
                    part.CFrame=cf+Vector3.yAxis*(y-cf.Y)
                end
                local middle=mount-Vector3.yAxis*(span*.5)
                local hull=head.CutterHull
                hull.Size=V(span,hull.Size.Y,hull.Size.Z)
                hull.CFrame=middle*CFrame.Angles(0,0,math.pi/2)
                head.Auger.Size=V(head.Auger.Size.X,span,head.Auger.Size.Z)
                head.Auger.CFrame=middle
                for _,obj in {skin,model} do obj:SetAttribute("BitOrigin",middle) end
                -- Overlap both the telescoping shaft and the moving rotor hub.
                local diameter=head.Chuck.Size.X
                local function sleeve(name,offset,height,width,tint)
                    local p=Instance.new("Part")
                    p.Name=name
                    p.Anchored=true
                    p.CanCollide=false
                    p.CanQuery=false
                    p.CanTouch=false
                    p.Shape=Enum.PartType.Cylinder
                    p.Material=Enum.Material.Metal
                    p.Color=tint
                    p.Size=V(height,width,width)
                    p.CFrame=(mount-Vector3.yAxis*offset)*CFrame.Angles(0,0,math.pi/2)
                    p.Parent=head
                end
                sleeve("DriveSleeve",diameter*.27,diameter*.82,diameter*1.32,Color3.fromRGB(67,81,95))
                sleeve("DriveRing",diameter*.06,diameter*.14,diameter*1.42,Color3.fromRGB(198,175,112))
            end
        end
        -- Rebuild with the moving head. The old assembly owns its connection.
        local cf,size=head:GetBoundingBox()
        local chuck=head.Chuck
        local top=cf.Y+size.Y/2-chuck.Position.Y
        local bottom=cf.Y-size.Y/2-chuck.Position.Y
        bitMount=Instance.new("Attachment")
        bitMount.Name="BitConsole"
        bitMount:SetAttribute("MinY",bottom+3)
        bitMount:SetAttribute("MaxY",top-3)
        bitMount.Parent=chuck
        bitMount.WorldPosition=chuck.Position+V(0,bottom+3,0)
        bitPrompt=prompt:Clone()
        bitPrompt.Enabled=false
        bitPrompt.MaxActivationDistance=math.max(15,math.max(size.X,size.Z)*.5+10)
        bitPrompt.Control.OnServerEvent:Connect(function(pl,desired)
            operate(pl,desired,true)
        end)
        bitPrompt.Parent=bitMount
        home=skin:GetAttribute("BitOrigin")
        socket=skin:GetAttribute("ChuckOrigin")
        x,z=home.X,home.Z
        half=spec.width/2
        level=tier
        stepTime,maxDepth=spec.stepTime,spec.maxDepth
        model:SetAttribute("StepTime",stepTime)
        model:SetAttribute("MaxRigDepth",maxDepth)
    end
    configure(0)
    local running=false
    local active=nil
    local nextStep=0
    local blocked
    local function show(depth)
        if level==0 then return end
        local rate=if running then hud.RigRate(m.rigIncome or 0,stepTime) else "0"
        local status=if running then "총 "..rate.." 코인/초" else "접속 중에만 작동"
        prompt.ObjectText=level.."단계 · "..depth.."스터드 · "..status
        model:SetAttribute("CoinsPerSecond",rate)
        model:SetAttribute("RigMembers",if running then m.rigMembers or 1 else 0)
        prompt.ActionText=if blocked then "유물 회수 필요" elseif running then "시추 정지" else "시추 시작"
        prompt.Enabled=active~=nil
        bitPrompt.ObjectText=prompt.ObjectText
        bitPrompt.ActionText=prompt.ActionText
        bitPrompt.Enabled=prompt.Enabled
        model:SetAttribute("BlockedRelic",blocked and blocked.artifact)
        model:SetAttribute("Drilling",running)
        model:SetAttribute("RigDepth",depth)
        head:PivotTo(socket-Vector3.yAxis*depth)
    end
    local function allowed(player)
        return player and player.Parent==Players and m.ready and m.owner==player
            and m.archive and hud.Mine(player)==m.archive and hud.Host(player)==player
            and player:GetAttribute("Site")==m.plot.Name and m.plot:GetAttribute("Occupant")==player.Name
    end
    operate=function(player,desired,atBit)
        if not prompt.Enabled or typeof(desired)~="boolean" or desired==running then return end
        local ch=player.Character
        local root=ch and ch:FindFirstChild("HumanoidRootPart")
        if not root or not allowed(player) or not active or active~=m.archive or active.rigDepth+4>maxDepth then return end
        if hud.RigLevel(player)~=level then return end
        if atBit then
            if not bitPrompt.Enabled or not bitMount.Parent then return end
            local delta=root.Position-bitMount.Parent.Position
            local y=math.clamp(delta.Y,bitMount:GetAttribute("MinY"),bitMount:GetAttribute("MaxY"))
            if (delta-V(0,y,0)).Magnitude>bitPrompt.MaxActivationDistance+5 then return end
        elseif (root.Position-mount.WorldPosition).Magnitude>prompt.MaxActivationDistance+1 then return end
        if blocked and not blocked.collected then
            game.ReplicatedStorage.HUD16Action:FireClient(player,"rigRelicFound",blocked.artifact,-blocked.pos.Y)
            return
        end
        blocked=nil
        running=not running
        -- A new session or a manual restart must earn a full step before cutting.
        if running then nextStep=os.clock()+stepTime end
        m.rigIncome,m.rigMembers=0,nil
        show(active.rigDepth)
    end
    control.OnServerEvent:Connect(function(player,desired)
        operate(player,desired,false)
    end)
    local function tickRig()
        local owner=m.owner
        local data=if allowed(owner) then m.archive else nil
        local tier=if data then hud.RigLevel(owner) else 0
        if data~=active or tier~=level then
            active=data
            blocked=nil
            running=false
            configure(tier)
            show(if data then data.rigDepth else 0)
        end
        if blocked and blocked.collected then
            blocked=nil
            show(data.rigDepth)
        end
        if not running or not data or os.clock()<nextStep then return end
        local d=data.rigDepth
        if d+4>maxDepth then running=false show(d) return end
        nextStep=os.clock()+stepTime
        -- Restore the centre section even for the largest 138-stud fossil.
        -- The next cut ends at d+4 and a centre may be 69 studs below it.
        extend(m,d+4+69-STEP+.01)
        if not running or m.archive~=data or not allowed(owner) or hud.RigLevel(owner)~=level then return end
        blocked=rigContact(m,x,z,half,d)
        if blocked then
            running=false
            show(d)
            for _,member in Players:GetPlayers() do
                if hud.Host(member)==owner and member:GetAttribute("Site")==m.plot.Name then
                    game.ReplicatedStorage.HUD16Action:FireClient(member,"rigRelicFound",blocked.artifact,-blocked.pos.Y)
                end
            end
            return
        end
        local region=Region3.new(V(x-half,-d-4,z-half),V(x+half,-d,z+half)):ExpandToGrid(4)
        local hit={Position=V(x,-d,z),Normal=Vector3.yAxis}
        local volume,cleared,_,_,_,cutKind,cutPoint=excavate(m,hit,owner,{soil=8,rock=8,half=half},false,region)
        if m.archive~=data or hud.RigLevel(owner)~=level then return end
        if volume>0 and cutKind then
            rigImpact:FireAllClients(cutPoint+V(0,2,0),cutKind,level,V(x,-d,z))
        end
        if cleared then data.rigDepth=d+4 end
        if not cleared or data.rigDepth+4>maxDepth then
            running=false
            if cleared then
                local note=if maxDepth==DEPTH then "지구 중심에 도달했어요!" else "다음 단계로 업그레이드해 주세요."
                game.ReplicatedStorage.HUD16Action:FireClient(owner,"시추 한도 도달  ·  "..maxDepth.."스터드\n"..note)
            else
                game.ReplicatedStorage.HUD16Action:FireClient(owner,"시추 정지  ·  부지 상태를 확인한 뒤 다시 시작하세요.")
            end
        end
        show(data.rigDepth)
    end
    show(0)
    while model.Parent do
        task.wait(if running then math.clamp(nextStep-os.clock(),0,.15) else .15)
        local ok,message=pcall(tickRig)
        if not ok then
            running=false
            show(active and active.rigDepth or 0)
            warn("Vertical rig",m.plot.Name,message)
        end
    end
end
for _,m in all do task.spawn(installRig,m) end

remote.OnServerEvent:Connect(function(player,target,strikeId)
    local now = os.clock()
    local due=timers[player] or 0
    local id,level=hud.ActiveTool(player)
    if not id then return end
    -- Absorb arrival jitter without granting extra sustained strikes.
    local period=tools.interval(id,level,player)
    local slack=math.min(.025,period*.4)
    if now<due-slack then return end
    local m = mines[player:GetAttribute("Site")]
    local owner=hud.Host(player)
    if not m or not m.ready or m.owner~=owner or m.plot:GetAttribute("Occupant")~=owner.Name then return end
    if hud.Host(owner)~=owner or not rules or rules.getOwnedSlot(owner.UserId)~=m.plot then return end
    local ch = player.Character
    local root = ch and ch:FindFirstChild("HumanoidRootPart")
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    if not root or not hum or hum.Health<=0 then return end
    if target=="home" or ch:GetAttribute("FocusUntil") then return end
    local tool = ch:FindFirstChildOfClass("Tool")
    if not tool or not tool:IsA("Tool") or not tool:GetAttribute("MasterDig") then return end
    -- A delayed swing must never use the next tool's power or area.
    if strikeId~=id or tool:GetAttribute("GearId")~=id then return end
    if typeof(target)~="Vector3" then return end
    local pos = root.Position
    if math.abs(pos.X-m.x)>HALF or math.abs(pos.Z-m.z)>HALF then return end
    local dir = target-pos
    if not (dir.Magnitude>.01 and dir.Magnitude<20) then return end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {ch,m.deposits}
    local hit = workspace:Raycast(pos,dir.Unit*16,params)
    -- A ray starting underwater may have no intersection within reach.
    if inMoltenBand(-pos.Y) and -pos.Y<=m.loaded and hum:GetState()==Enum.HumanoidStateType.Swimming
        and (not hit or hit.Distance>6) then
        hit={Instance=terrain,Position=pos+dir.Unit*5,Normal=-dir.Unit}
    end
    if not hit or hit.Instance~=terrain then return end
    if not player:GetAttribute("HUD16State") then return end
    if tools.tools[id].row==1 and hit.Material and hit.Material~=Enum.Material.Water and hit.Material~=scale.Palette.Soil.material then return end
    local whole=id=="Master" and owner==player and hud.IsMineAdmin(player)
    timers[player]=math.max(due,now)+(if whole then .75 else period)
    local volume,_,progress,wet,broken,cutKind,cutPoint=excavate(m,hit,player,tools.tools[id],whole,nil,level)
    if volume>0 or (progress and progress>0) then
        local tint=if hit.Material and hit.Material~=Enum.Material.Water then terrain:GetMaterialColor(hit.Material)
            elseif -hit.Position.Y<scale.LavaEnd then Color3.fromHex(scale.Palette.Lava.hex) else Color3.fromHex(scale.Palette.Liquid.hex)
        remote:FireAllClients(ch,id,whole and .75 or period,hit.Position,hit.Normal,tint,progress,wet,broken,cutKind,nil,cutPoint and -cutPoint.Y)
    end
end)
Players.PlayerRemoving:Connect(function(player) timers[player]=nil bagNotice[player]=nil end)
remote.Parent = game.ReplicatedStorage

-- The starter tool is the handle for the selected loadout, also after respawns.
local kit=game:GetService("ServerStorage"):WaitForChild("DTC_ToolKit")
local shape={
    Pick_25496a={V(0.131872,-0.066950,0.032229),V(0.394665,2.996211,0.385229)},
    Pick_8ce7ed={V(0.126977,-0.046008,0.075182),V(0.404858,2.761681,0.484159)},
    Pick_38bed0={V(0.137579,1.011448,-0.034168),V(3.163893,0.806867,0.566187)},
    Pick_b1f3f4={V(0.138573,1.011448,-0.034168),V(3.161904,0.806867,0.566187)},
    Pick_c5d8e3={V(0.159554,1.237086,0.002497),V(0.571934,0.552902,0.579642)},
    Shovel_60798b={V(0.190218,0.976996,0.000000),V(2.636655,0.920219,0.590236)},
    Shovel_bccdd5={V(0.198387,0.974495,0.051657),V(2.746515,0.958560,0.486922)},
    Shovel_293d4d={V(0.138903,-0.143848,-0.011697),V(0.355824,1.783543,0.317910)},
    Shovel_ffdc81={V(0.038639,-1.285546,-0.017875),V(0.824234,0.667889,0.295732)},
    Auger_e6ad42={V(-0.120250,0.054573,-0.008573),V(1.690779,2.987478,1.130190)},
    Auger_ffdc81={V(-0.172465,0.000744,-0.018884),V(1.461244,2.955081,1.000032)},
    Auger_2c343d={V(-0.127948,-0.798558,-0.019844),V(2.630598,1.463146,0.747803)},
    Auger_293d4d={V(-0.121196,-0.391022,0.090172),V(2.646402,1.115737,0.939799)},
    Auger_17242f={V(-0.394654,-1.026598,0.498256),V(0.337298,0.258872,0.114513)},
    Auger_8ce7ed={V(0.007114,-0.392329,0.512435),V(0.478046,0.121153,0.122465)},
    Auger_60798b={V(-0.006050,-0.390069,0.443721),V(0.932990,0.158341,0.247403)},
}
local styles={
    Master={"Pick",1.20,{["38bed0"]="EF9D22",b1f3f4="FFE68D",["8ce7ed"]="FFE59A",["25496a"]="482D59"}},
    Pick={"Pick",.93,{["38bed0"]="687888",b1f3f4="C1D1DD",["25496a"]="633E2C",["8ce7ed"]="C99A62"}},
    Steel={"Pick",1.04,{["38bed0"]="869EB8",b1f3f4="EDF6FF",["8ce7ed"]="BCD0E8"}},
    DiamondPick={"Pick",1.13,{}},
    Spade={"Shovel",.89,{}},
    LargeSpade={"Shovel",1.09,{["60798b"]="496E97",bccdd5="A8D4E8",ffdc81="E38B4F"}},
    PowerSpade={"Shovel",1.18,{["60798b"]="156E7B",bccdd5="69F5DF",ffdc81="FFD24B"}},
    Drill={"Auger",.94,{}},
    TurboDrill={"Auger",1.05,{e6ad42="0097B8",ffdc81="66F9FF",["293d4d"]="184C75"}},
    CoreDrill={"Auger",1.15,{e6ad42="D53143",ffdc81="FF9155",["293d4d"]="54344A"}},
}
local function dress(tool,id,level,admin)
    if tool:GetAttribute("GearId")==id and tool:GetAttribute("GearLevel")==level then return end
    tool:SetAttribute("GearId",id)
    tool:SetAttribute("GearLevel",level)
    tool.Name=tools.tools[id].name
    local control=if tools.tools[id].row==3 then "클릭 또는 탭으로 켜기/끄기" else "누르는 동안 채굴"
    tool.ToolTip=tool.Name.." Lv."..level.." · "..control
    if admin and id=="Master" then
        tool.ToolTip="관리자 · 내 부지 전체 64스터드 채굴 · "..control
    end
    tool:SetAttribute("SwingInterval",tools.interval(id,level))
    local previous=tool.Handle:FindFirstChild("Intake")
    if previous then previous:Destroy() end
    local spec=tools.tools[id]
    if spec.model then
        local template=game.ServerStorage.Foundry24[tostring(spec.model)]
        local handle=tool.Handle
        local old=tool:FindFirstChild("Fittings")
        local model=template:Clone()
        model.Name="Fittings"
        local pose=if spec.row==2 then CFrame.Angles(math.rad(-12),-math.pi/2,0)
            elseif spec.row==3 then CFrame.Angles(math.rad(18),0,0)
            else CFrame.Angles(math.rad(-16),math.pi/2,0)
        for _,mesh in model:GetChildren() do
            mesh.CFrame=handle.CFrame*pose*mesh.CFrame
            mesh.Anchored=false
            local joint=Instance.new("WeldConstraint")
            joint.Part0=handle
            joint.Part1=mesh
            joint.Parent=mesh
        end
        if spec.row==4 then
            local intake=Instance.new("Attachment")
            intake.Name="Intake"
            intake.CFrame=pose*CFrame.new(2.72,.76,0)
            intake.Parent=handle
        end
        if old then old:Destroy() end
        tool.ToolTip=spec.name.." Lv."..level.." · "..control
        model.Parent=tool
        return
    end
    local style=styles[id]
    local family,factor,palette=style[1],style[2],style[3]
    local handle=tool.Handle
    local old=tool:FindFirstChild("Fittings")
    local model=Instance.new("Model")
    model.Name="Fittings"
    local grip=if family=="Auger" then V(-1.03,.88,0) elseif family=="Shovel" then V(-.08,1.48,0) else V(-.13,.92,0)
    -- The equipped Handle already follows the wrist. Keep the pick's cutting plane
    -- parallel to the swing and put the drill point below the two side grips.
    local pose=if family=="Auger" then CFrame.Angles(math.rad(-168),0,0)
        elseif family=="Shovel" then CFrame.Angles(math.rad(-14),0,0)
        else CFrame.Angles(math.rad(-12),math.pi/2,0)
    local base=handle.CFrame*pose
    if family=="Shovel" then
        -- V2 geometry uses the handle pivot as its origin.
        local body=game.ServerStorage.ShovelV2[id]:Clone()
        body.Name="Fittings"
        body:PivotTo(base)
        for _,p in body:GetChildren() do
            p.Anchored=false
            local weld=Instance.new("WeldConstraint")
            weld.Part0=handle
            weld.Part1=p
            weld.Parent=p
        end
        if old then old:Destroy() end
        body.Parent=tool
        return
    end
    for key,part in shape do
        local kind,color=key:match("^(%a+)_(%x+)$")
        if kind~=family then continue end
        local mesh=kit:FindFirstChild(key,true):Clone()
        mesh.Name=key
        mesh.Anchored=false
        mesh.CanCollide=false
        mesh.CanTouch=false
        mesh.CanQuery=false
        mesh.Massless=true
        mesh.Size=part[2]*factor
        mesh.CFrame=base*CFrame.new((part[1]+grip)*factor)*CFrame.Angles(0,math.pi,0)
        mesh.Color=Color3.fromHex(palette[color] or color)
        mesh.Material=Enum.Material.SmoothPlastic
        local joint=Instance.new("WeldConstraint")
        joint.Part0=handle
        joint.Part1=mesh
        joint.Parent=mesh
        mesh.Parent=model
    end
    if old then old:Destroy() end
    model.Parent=tool
end
-- Publish static, grip-independent copies for the workshop and quick slots.
-- Only the server owns the original equipment and decides which tool is equipped.
local function publishPreviews()
    local folder=Instance.new("Folder")
    folder.Name="MiningToolPreviews"
    for _,id in tools.order do
        local spec=tools.tools[id]
        local model
        if spec.model then
            model=game.ServerStorage.Foundry24[tostring(spec.model)]:Clone()
        elseif game.ServerStorage.ShovelV2:FindFirstChild(id) then
            model=game.ServerStorage.ShovelV2[id]:Clone()
        else
            local style=styles[id]
            local family,factor,palette=style[1],style[2],style[3]
            model=Instance.new("Model")
            for key,part in shape do
                local kind,color=key:match("^(%a+)_(%x+)$")
                if kind~=family then continue end
                local mesh=kit:FindFirstChild(key,true):Clone()
                mesh.Size=part[2]*factor
                mesh.CFrame=CFrame.new(part[1]*factor)*CFrame.Angles(0,math.pi,0)
                mesh.Color=Color3.fromHex(palette[color] or color)
                mesh.Material=Enum.Material.SmoothPlastic
                mesh.Parent=model
            end
        end
        model.Name=id
        model:SetAttribute("PieceCount",#model:GetChildren())
        model.Parent=folder
    end
    folder.Parent=game.ReplicatedStorage
end
publishPreviews()
local function miningTool(container)
    if not container then return end
    for _,item in container:GetChildren() do
        if item:IsA("Tool") and item:GetAttribute("MasterDig") then return item end
    end
end
local function setupMaster(player)
    local function refresh()
        local ch=player.Character
        local bag=player:FindFirstChildOfClass("Backpack")
        local tool=miningTool(ch) or miningTool(bag)
        local id,level=hud.ActiveTool(player)
        if tool and tool:GetAttribute("MasterDig") and id then dress(tool,id,level,hud.IsMineAdmin(player)) end
    end
    player:GetAttributeChangedSignal("HUD16State"):Connect(refresh)
    local function equip()
        local ch = player.Character
        if not ch or not player:GetAttribute("Site") then return end
        local hum = ch:WaitForChild("Humanoid", 8)
        local bag = player:WaitForChild("Backpack", 8)
        if not hum or not bag or miningTool(ch) then return end
        -- Profile sync may already have renamed the tool to the player's active tier.
        local tool=miningTool(bag) or bag:WaitForChild("마스터 곡괭이",8)
        if tool and tool:GetAttribute("MasterDig") and player.Character == ch and hum.Health > 0 then
            hum:EquipTool(tool)
            refresh()
        end
    end
    player.CharacterAdded:Connect(function() task.defer(equip) end)
    player:GetAttributeChangedSignal("Site"):Connect(equip)
    task.defer(equip)
end
Players.PlayerAdded:Connect(setupMaster)
for _,player in ipairs(Players:GetPlayers()) do setupMaster(player) end
