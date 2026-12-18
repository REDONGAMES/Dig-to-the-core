-- Run in the Studio command bar on the Team Create mine in Edit mode.
assert(not game:GetService("RunService"):IsRunning(), "Stop play first")
assert(game.PlaceId == 101836088541822 and game.GameId == 10785962084, "Wrong place")
local core = assert(workspace:FindFirstChild("Core52"), "Missing Core52")
local server = game:GetService("ServerScriptService")
local shared = game:GetService("ReplicatedStorage")
local pending = {}
local function normalized(source)
    return (source:gsub("\r\n", "\n"):gsub("^\n", ""):gsub("[ \t]+\n", "\n"))
end
local function stage(parent, class, name, source)
    local current = parent:FindFirstChild(name)
    assert(not current or current.ClassName == class, "Unexpected class for " .. name)
    local item = current or Instance.new(class)
    if not current then item.Name = name end
    table.insert(pending, function()
        if source and normalized(item.Source) ~= normalized(source) then item.Source = source end
        if item:IsA("BaseScript") then item.Enabled = true end
        if not current then item.Parent = parent end
    end)
    return item
end
assert(shared:FindFirstChild("OreCatalog") and shared:FindFirstChild("MineScale") and server:FindFirstChild("HUDData"), "Run ApplyMineHUD first")
assert(core:FindFirstChild("Foundation") and core:FindFirstChild("Plaza"), "Missing mine geometry")
-- Rebuild the shared gem template on clean copies of the place.
if not game.ServerStorage:FindFirstChild("SharedGem_Brilliant") then
    local gem=game:GetService("AssetService"):CreateMeshPartAsync(Content.fromUri("rbxassetid://138032670712163"))
    gem.Name="SharedGem_Brilliant"
    gem.TextureID="rbxassetid://85904971252882"
    gem.Color=Color3.new(1,1,1)
    gem.Anchored=true
    gem.CanCollide=false
    gem.CanTouch=false
    gem.CanQuery=false
    gem.Parent=game.ServerStorage
end
for _,id in {"PlotA","PlotB","PlotC","PlotD"} do
    local plot = core:FindFirstChild(id)
    assert(plot and plot:FindFirstChild("DigSite") and (plot:FindFirstChild("Dune sand") or plot:FindFirstChild("Gravel")), id)
end
-- BaseMaterial can only be assigned in Studio edit mode.
local materials=game:GetService("MaterialService")
for _,layer in require(shared.MineScale).Palette do
    if layer.liquid then continue end
    local name="MineFlat_"..layer.material.Name
    local variant=materials:FindFirstChild(name) or Instance.new("MaterialVariant")
    variant.Name=name
    variant.BaseMaterial=layer.material
    variant.ColorMap=""
    variant.Parent=materials
end
stage(shared,"ModuleScript","MineSimple14",[===[-- Simple14 PNGs, ordered by depth. Preserve the actual material in mixed seams.
local bands={
    {kind="Soil",top=0,image="rbxassetid://82543392294795",name="DTC_Simple14_01"},
    {kind="Soil",top=150,image="rbxassetid://88207316884030",name="DTC_Simple14_02"},
    {kind="Stone",top=300,image="rbxassetid://91244385346025",name="DTC_Simple14_03"},
    {kind="Stone",top=950,image="rbxassetid://82520080275765",name="DTC_Simple14_04"},
    {kind="Stone",top=2250,image="rbxassetid://90249467380921",name="DTC_Simple14_05"},
    {kind="Upper",top=2500,image="rbxassetid://123673867576538",name="DTC_Simple14_06"},
    {kind="Upper",top=5000,image="rbxassetid://119496244347557",name="DTC_Simple14_07"},
    {kind="Lower",top=7250,image="rbxassetid://139672792967566",name="DTC_Simple14_08"},
    {kind="Lower",top=9700,image="rbxassetid://107055241106127",name="DTC_Simple14_09"},
    {kind="Lower",top=11700,image="rbxassetid://106070329436656",name="DTC_Simple14_10"},
    {kind="Liquid",top=12000,image="rbxassetid://85459899177815",name="DTC_Simple14_11"},
    {kind="Liquid",top=14900,image="rbxassetid://115221912871198",name="DTC_Simple14_12"},
    {kind="Iron",top=16000,image="rbxassetid://133342600839333",name="DTC_Simple14_13"},
    {kind="Iron",top=18200,image="rbxassetid://99806583533965",name="DTC_Simple14_14"},
}
return bands]===])
table.insert(pending,function()
    local materials=game:GetService("MaterialService")
    for _,band in require(shared.MineSimple14:Clone()) do
        local layer=require(shared.MineScale).Palette[band.kind]
        if layer.liquid then continue end
        local v=materials:FindFirstChild(band.name) or Instance.new("MaterialVariant")
        v.Name=band.name
        v.BaseMaterial=layer.material
        v.ColorMap=band.image
        v.StudsPerTile=12
        v.Parent=materials
    end
end)
-- Already uploaded from assets/tools/DTC_ToolKit.glb. Restore on fresh places
-- without uploading again. The original per-piece colours are encoded in names.
local function ensureToolKit()
    local ids={
        Pick_25496a="89238862622331",
        Shovel_293d4d="129538802430549",
        Pick_8ce7ed="80347558264259",
        Pick_38bed0="102451203493034",
        Pick_b1f3f4="124507676175797",
        Auger_2c343d="123998461404625",
        Pick_c5d8e3="78447001075107",
        Shovel_60798b="103900195453044",
        Shovel_bccdd5="77397991636841",
        Shovel_ffdc81="124339050057010",
        Auger_e6ad42="111326085224114",
        Auger_ffdc81="107843783620121",
        Auger_293d4d="94262410957502",
        Auger_17242f="71013667099598",
        Auger_8ce7ed="117891783548645",
        Auger_60798b="90123394315034",
    }
    local storage=game:GetService("ServerStorage")
    local kit=storage:FindFirstChild("DTC_ToolKit") or Instance.new("Model")
    kit.Name="DTC_ToolKit"
    for key,id in ids do
        local part=kit:FindFirstChild(key,true)
        if not part then
            part=game:GetService("AssetService"):CreateMeshPartAsync(Content.fromUri("rbxassetid://"..id))
            part.Name=key
            part.Anchored=true
            part.CanCollide=false
            part.CanTouch=false
            part.CanQuery=false
            part.Color=Color3.fromHex(key:match("_(%x+)$"))
            part.Parent=kit
        end
        assert(part:IsA("MeshPart") and part.MeshId~="",key)
    end
    kit.Parent=storage
end
ensureToolKit()
local function createPickaxe()
    local tool=Instance.new("Tool")
    tool.Name="마스터 곡괭이"
    tool.CanBeDropped=false
    tool.RequiresHandle=true
    tool.ManualActivationOnly=true
    tool.ToolTip="마스터 곡괭이 · 누르는 동안 채굴"
    tool:SetAttribute("MasterDig",true)
    local grip=Instance.new("Part")
    grip.Name="Handle"
    grip.Transparency=1
    grip.Size=Vector3.new(.2,.2,.55)
    grip.CanCollide=false grip.CanQuery=false grip.CanTouch=false grip.Massless=true
    grip.Parent=tool
    return tool
end
local pickaxe = game.StarterPack:FindFirstChild("마스터 곡괭이")
assert(not pickaxe or (pickaxe:IsA("Tool") and pickaxe:GetAttribute("MasterDig")), "Existing tool has a different role")
local newTool = not pickaxe and createPickaxe()
if pickaxe then
    for _,name in {"Twin steel head","Ash handle"} do
        local part=pickaxe:FindFirstChild(name)
        if part then part:Destroy() end
    end
    pickaxe:SetAttribute("GearId",nil)
    pickaxe:SetAttribute("GearLevel",nil)
end

stage(shared,"RemoteEvent","MineDiscovery")
local digServer = stage(game.ServerScriptService, "Script", "DigServer", [===[local hud=require(game.ServerScriptService:WaitForChild("HUDData"))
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
local LavaFlow=require(script:WaitForChild("LavaFlow"))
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
                    local material=sample(dx,4*z-radius-2)
                    row[z]=bandSlot(material,depth+2)
                    density[z]=material.liquid and 0 or 1
                    liquid[z]=material.liquid and 1 or 0
                end
            end
            indices[x][y],solid[x][y],water[x][y]=row,density,liquid
            local localX=x-1-(width-38)/2
            if m.archive and localX>=0 and localX<38 then
                archive.apply(m.archive,depth,localX,row,solid[x][y],water[x][y])
                if m.flow then m.flow:loadRow(localX,depth/4,water[x][y]) end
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
    floor.Transparency = 0
    floor.Material = Enum.Material.Neon
    floor.Color = Color3.fromRGB(255,125,45)
    extend(m,0)
    p:GetAttributeChangedSignal("Occupant"):Connect(function()
        if p:GetAttribute("Occupant") ~= "" then return end
        m.owner,m.archive,m.ready=nil,nil,false
        m.flow=nil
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
            if m.flow and m.ready and m.owner and hud.Mine(m.owner)==m.archive then
                m.flow:step()
            end
        end
    end
end)

-- The profile owns all mutations even after SiteController frees the slot.
local function restoreMine(m,player,data)
    m.owner,m.archive,m.seed=player,data,data.seed
    m.ready=false
    m.flow=LavaFlow.new(m,archive,scale,terrain)
    m.wear={}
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
for _,mine in all do table.insert(landingSurfaces,mine.deposits) end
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
            local surface=rules and rules.surfaceCFrame(m.plot)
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
-- Equilateral triangular prism in the struck surface's tangent plane.
-- The three edge planes and the back face determine actual voxel removal.
local function triangleCut(normal)
    local axis=math.abs(normal.Y)>.85 and Vector3.zAxis or Vector3.yAxis
    local right=axis:Cross(normal).Unit
    local up=normal:Cross(right)
    return function(offset,radius)
        local x,y=offset:Dot(right),offset:Dot(up)
        local edge=math.max(-y,.5*y+math.abs(x)*.866025404)
        local side=edge-radius*.83
        local cap=math.abs(offset:Dot(normal))-radius*.82
        -- Blend only the boundary voxels to represent partial cuts in the save format.
        return math.clamp(.5+math.max(side,cap)/3,0,1)
    end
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
            notice:FireClient(player,"가방이 가득 찼어요. 광물 감정사에게 자원을 판매해 주세요.")
        end
        return 0
    end
    local pos = hit.Position
    if math.abs(pos.X-m.x)>HALF or math.abs(pos.Z-m.z)>HALF or pos.Y < -DEPTH then return 0 end
    local center = pos-hit.Normal*1.8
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
    local cut=triangleCut(hit.Normal)
    local bonus=tools.effects(if whole or rigRegion or not spec.row then nil else player)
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
    -- Each manual solid hit carries four bytes per affected cell: signed
    -- grid deltas from the hit and a wear stage (zero removes the mark).
    local marks=if not whole and not rigRegion then {} else nil
    local grid=(pos/4):Floor()
    local cleared=true
    local changes={}
    local nearest,progress,wet,broken=math.huge,0,false,false
    local wear=m.wear
    local shovel=marks~=nil and spec.row==1
    local limit=marks and tools.cutLimit(spec)
    local footprint=shovel and tools.shovelRadius(spec,hit.Material,scale.Palette.Soil.material)
    local damage=m.archive.damage or {}
    m.archive.damage=damage
    for x,plane in ipairs(occupancy) do
        for y,row in ipairs(plane) do
            for z,amount in ipairs(row) do
                local liquid=cells.LiquidOccupancy[x][y][z]>0
                local old=liquid and cells.LiquidOccupancy[x][y][z] or amount
                local point = origin+V(x-.5,y-.5,z-.5)*4
                if old>0 and point.Y<0 and point.Y > -DEPTH
                    and math.abs(point.X-m.x)<=HALF and math.abs(point.Z-m.z)<=HALF then
                    local key=if liquid then (if -point.Y<scale.LavaEnd then "Terrain_Lava" else "Terrain_Liquid")
                        else resourceBySlot[cells.SolidMaterialIndex[x][y][z]]
                    if not key then cleared=false continue end
                    local radius=if liquid then spec.liquid or spec.rock elseif footprint then footprint
                        elseif key=="Terrain_Soil" then spec.soil else spec.rock
                    local offset=point-center
                    local before=math.round(old*255)
                    local ticks,carry=before,0
                    local full=if point.Y==-2 and not liquid then 128 else 255
                    local index=(((-point.Y-2)/4)*38+(point.X-m.cx+74)/4)*38+(point.Z-m.cz+74)/4
                    local pending=if liquid then wear[point] or 0 else damage[index] or 0
                    local strikeProgress
                    local distance=offset.Magnitude
                    if rigRegion then
                        -- Integrate the exact square over the voxel grid, including partial
                        -- edge cells. A stopped rig can resume without paying twice.
                        local dx=math.clamp(spec.half+2-math.abs(offset.X),0,4)
                        local dz=math.clamp(spec.half+2-math.abs(offset.Z),0,4)
                        local keep=math.round(full*(1-dx*dz/16))
                        ticks=math.max(0,before-keep)
                        if ticks==0 then continue end
                    elseif not whole then
                        if not liquid then
                            if limit and distance>limit then continue end
                            if shovel and math.abs(offset:Dot(hit.Normal))>3.5 then continue end
                        end
                        local weight=if liquid then math.clamp((radius+2-distance)/4,0,1)
                            else 1-cut(offset,radius)
                        if weight<=0 then continue end
                        -- The closest voxel is always a centre hit, even at grid corners.
                        if distance<=math.min(radius,math.sqrt(12)) then weight=1 end
                        if shovel and not liquid then
                            -- Keep the solid intact until the final shovel hit.
                            -- Occupancy already includes damage removed by other tools.
                            carry=pending+full*bonus.power/tools.hits(spec,key,-point.Y,level)
                            if carry>=before-1e-8 then
                                carry=0
                                ticks=before
                            else
                                ticks=0
                            end
                            strikeProgress=1-(before-ticks-carry)/full
                        else
                            ticks,carry=tools.wear(before,full,tools.damage(spec,key,-point.Y,level)*bonus.power*(if liquid then bonus.liquid else 1),weight,pending)
                        end
                    end
                    local removed=if ticks>0 then take(key,ticks,-point.Y,strikeProgress~=nil) else 0
                    if removed==ticks then
                        if rigRegion and removed<before then carry=math.min(pending,before-removed) end
                        if liquid then
                            wear[point]=if carry>1e-8 then carry else nil
                        else
                            damage[index]=if carry>1e-8 then carry else nil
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
                    if marks and not liquid and (removed>0 or (ticks==0 and (strikeProgress or carry>0))) then
                        local delta=(point/4):Floor()-grid
                        local wearStage=if removed==before then 0 else math.clamp(math.ceil(fraction*8),1,8)
                        marks[#marks+1]=string.char(delta.X+128,delta.Y+128,delta.Z+128,wearStage)
                    end
                    if removed<ticks then cleared=false end
                    if removed==0 then
                        if strikeProgress and ticks==0 and distance<(cutDistance or math.huge) then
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
    if volume>0 then
        terrain:WriteVoxelChannels(region,4,{SolidMaterialIndex=cells.SolidMaterialIndex,
            SolidOccupancy=occupancy,LiquidOccupancy=cells.LiquidOccupancy})
        for _,change in changes do
            local point=change[1]
            archive.write(m.archive,(point.X-m.cx+74)/4,(-point.Y-2)/4,(point.Z-m.cz+74)/4,change[2])
            if m.flow then m.flow:cut(point,change[2]) end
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
        deposits.reveal(m,rigRegion.CFrame.Position,player,spec.half,true,sell)
    end
    if rigRegion then m.rigIncome,m.rigMembers=commit() end
    if volume>0 then hud.RecordDig(player,deepest) end
    return volume,cleared,progress,wet,broken,cutKind,cutPoint,marks and table.concat(marks)
end

-- The rig cuts one grid-aligned layer, using exactly the same inventory,
-- archive, depth and deposit transaction as a manual excavation.
-- Relics use the same oriented box for manual recovery and rig contact.
-- Quarter turns preserve the square cross section. Check the exact cut,
-- not the larger voxel-aligned read region.
local function rigContact(m,x,z,half,d)
    for _,e in m.relics or {} do
        if e.collected then continue end
        local delta=e.box:PointToObjectSpace(V(x,-d-2,z)):Abs()
        if delta.Y<=e.half.Y+2 and delta.X<=e.half.X+half and delta.Z<=e.half.Z+half then
            return e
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
    prompt.HoldDuration=.25
    prompt.KeyboardKeyCode=Enum.KeyCode.E
    prompt.Enabled=false
    prompt.Parent=mount
    local level,x,z,half,stepTime,maxDepth
    local function configure(tier)
        local spec=tools.rigs[tier]
        local skin=assemble(m.plot,model,tier,spec)
        -- Assembly moves the skid on each tier change. Keep the switch beside the cooler.
        local cooler=m.plot:GetAttribute("CoolerMount")
        if typeof(cooler)=="CFrame" then
            local towardCenter=math.sign(m.x-cooler.Position.X)
            mount.WorldPosition=cooler:PointToWorldSpace(V(0,3,-3))+V(8*towardCenter,0,0)
        end
        head=skin.Head
        home=skin:GetAttribute("BitOrigin")
        socket=skin:GetAttribute("ChuckOrigin")
        x,z=home.X,home.Z
        half=spec.width/2
        level=tier
        stepTime,maxDepth=spec.stepTime,spec.maxDepth
        model:SetAttribute("StepTime",stepTime)
        model:SetAttribute("MaxRigDepth",maxDepth)
    end
    configure(1)
    local running=false
    local active=nil
    local nextStep=0
    local blocked
    local function show(depth)
        local rate=if running then hud.RigRate(m.rigIncome or 0,stepTime) else "0"
        local status=if running then "총 "..rate.." 코인/초" else "접속 중에만 작동"
        prompt.ObjectText=level.."단계 · "..depth.."스터드 · "..status
        model:SetAttribute("CoinsPerSecond",rate)
        model:SetAttribute("RigMembers",if running then m.rigMembers or 1 else 0)
        prompt.ActionText=if blocked then "유물 회수 필요" elseif running then "시추 정지" else "시추 시작"
        prompt.Enabled=active~=nil and depth+4<=maxDepth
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
    prompt.Triggered:Connect(function(player)
        local ch=player.Character
        local root=ch and ch:FindFirstChild("HumanoidRootPart")
        if not root or not allowed(player) or not active or active~=m.archive or active.rigDepth+4>maxDepth then return end
        if hud.RigLevel(player)~=level or (root.Position-mount.WorldPosition).Magnitude>prompt.MaxActivationDistance+1 then return end
        if blocked and not blocked.collected then
            game.ReplicatedStorage.HUD16Action:FireClient(player,blocked.label.." 회수 후 시추를 재개할 수 있어요.")
            return
        end
        blocked=nil
        running=not running
        -- A new session or a manual restart must earn a full step before cutting.
        if running then nextStep=os.clock()+stepTime end
        m.rigIncome,m.rigMembers=0,nil
        show(active.rigDepth)
    end)
    local function tickRig()
        local owner=m.owner
        local data=if allowed(owner) then m.archive else nil
        local tier=if data then hud.RigLevel(owner) else 1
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
            local message=string.format("시추 정지  ·  %s 발견!  (깊이 %d스터드)\n유물을 직접 회수한 뒤 시추를 재개하세요.",blocked.label,-blocked.pos.Y)
            for _,member in Players:GetPlayers() do
                if hud.Host(member)==owner and member:GetAttribute("Site")==m.plot.Name then
                    game.ReplicatedStorage.HUD16Action:FireClient(member,message)
                end
            end
            return
        end
        local region=Region3.new(V(x-half,-d-4,z-half),V(x+half,-d,z+half)):ExpandToGrid(4)
        local hit={Position=V(x,-d,z),Normal=Vector3.yAxis}
        local volume,cleared,_,_,_,cutKind,cutPoint=excavate(m,hit,owner,{soil=8,rock=8,half=half},false,region)
        if m.archive~=data or hud.RigLevel(owner)~=level then return end
        if volume>0 and cutKind then
            rigImpact:FireAllClients(cutPoint+V(0,2,0),cutKind,level)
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

remote.OnServerEvent:Connect(function(player,target)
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
    local whole=id=="Master" and owner==player and hud.IsMineAdmin(player)
    timers[player]=math.max(due,now)+(if whole then .75 else period)
    local volume,_,progress,wet,broken,cutKind,_,marks=excavate(m,hit,player,tools.tools[id],whole,nil,level)
    if volume>0 or (progress and progress>0) then
        local tint=if hit.Material and hit.Material~=Enum.Material.Water then terrain:GetMaterialColor(hit.Material)
            elseif -hit.Position.Y<scale.LavaEnd then Color3.fromHex(scale.Palette.Lava.hex) else Color3.fromHex(scale.Palette.Liquid.hex)
        remote:FireAllClients(ch,id,whole and .75 or period,hit.Position,hit.Normal,tint,progress,wet,broken,cutKind,marks)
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
for _,player in ipairs(Players:GetPlayers()) do setupMaster(player) end]===])

stage(digServer, "ModuleScript", "LavaFlow", [===[-- Coordinates are local voxel indices, Y increases downwards. Amounts are
-- integer bytes, so a transfer cannot create resources or lose rounding dust.
local Flow={}
Flow.__index=Flow
local V=Vector3.new
local down=V(0,1,0)
local sides={V(1,0,0),V(0,0,1),V(-1,0,0),V(0,0,-1)}
function Flow.new(m,archive,scale,terrain)
 return setmetatable({mine=m,archive=archive,terrain=terrain,first=scale.LavaStart/4,
  last=scale.LavaEnd/4,water={},queue={},queued={},head=1,tail=0,phase=0},Flow)
end
function Flow:push(p)
 if self.water[p] and not self.queued[p] then
  self.tail+=1
  self.queue[self.tail]=p
  self.queued[p]=true
 end
end
function Flow:wake(p)
 self:push(p)
 self:push(p-down)
 for _,side in sides do self:push(p+side) end
end
function Flow:loadRow(x,y,row)
 if y<self.first or y>=self.last then return end
 for z,n in row do
  if n>0 then
   local p=V(x,y,z-1)
   self.water[p]=math.round(n*255)
   self:push(p)
  end
 end
end
function Flow:cut(point,left)
 local m=self.mine
 local y=(-point.Y-2)/4
 if y<self.first or y>=self.last then return end
 local p=V((point.X-m.cx+74)/4,y,(point.Z-m.cz+74)/4)
 if self.water[p] then
  self.water[p]=if left>0 then left else nil
 elseif left>0 then return end
 self:wake(p)
end
-- Read and patch only liquid in dirty 8-cell cubes. Leave solid channels,
-- dig rewards, hit points and the player's maximum depth alone.
function Flow:flush(changed)
 local m=self.mine
 local chunks,sections={},{}
 for p in changed do
  local base=(p/8):Floor()*8
  local group=chunks[base]
  if not group then group={} chunks[base]=group end
  table.insert(group,p)
  sections[math.floor(p.Y/16)]=true
 end
 for base,points in chunks do
  local lo=V(m.cx-76+base.X*4,-(base.Y+8)*4,m.cz-76+base.Z*4)
  local region=Region3.new(lo,lo+V(32,32,32))
  local data=self.terrain:ReadVoxelChannels(region,4,{"LiquidOccupancy"})
  for _,p in points do
   local d=p-base
   local amount=self.water[p] or 0
   data.LiquidOccupancy[d.X+1][8-d.Y][d.Z+1]=amount/255
   self.archive.flow(m.archive,p.X,p.Y,p.Z,amount)
   local point=V(m.cx-74+p.X*4,-2-p.Y*4,m.cz-74+p.Z*4)
   m.wear[point]=nil
  end
  self.terrain:WriteVoxelChannels(region,4,{LiquidOccupancy=data.LiquidOccupancy})
 end
 for index in sections do
  for i=index-1,index+1 do
   for _,e in m.layouts[i] or {} do e.clear=nil end
   local relic=m.relics and m.relics[i]
   if relic then relic.checked=nil end
  end
 end
end
function Flow:step()
 local m=self.mine
 if not m.ready or not m.archive or self.head>self.tail then return end
 local changed={}
 local wet=self.water
 local function available(p)
  if p.X<0 or p.X>=38 or p.Z<0 or p.Z>=38 or p.Y>=self.last or p.Y*4>=m.loaded then return false end
  return wet[p]~=nil or changed[p] or self.archive.empty(m.archive,p.X,p.Y,p.Z)
 end
 local function transfer(p,q,n)
  if n<=0 then return end
  local rest=wet[p]-n
  wet[p]=if rest>0 then rest else nil
  wet[q]=(wet[q] or 0)+n
  changed[p],changed[q]=true,true
 end
 self.phase=(self.phase+1)%4
 -- A parcel can descend at most one voxel in this step. Rotate lateral
 -- preference so long channels don't always drain to the same side.
 local stop=math.min(self.tail,self.head+127)
 while self.head<=stop do
  local p=self.queue[self.head]
  self.queue[self.head]=nil
  self.head+=1
  self.queued[p]=nil
  if not wet[p] or changed[p] then continue end
  local below=p+down
  -- A full cell drains over several pulses. Leave the tail above the front.
  if available(below) and (wet[below] or 0)<255 then
   local amount=math.min(wet[p],255-(wet[below] or 0),24+math.floor(wet[p]/12))
   transfer(p,below,amount)
   continue
  end
  -- Surface tension holds a shallow lip instead of flooding every adjacent cell.
  local budget=18
  for i=0,3 do
   local q=p+sides[(i+self.phase)%4+1]
   if not available(q) then continue end
   local diff=wet[p]-(wet[q] or 0)
   if diff>=32 then
    local amount=math.min(budget,10,math.floor(diff/6))
    transfer(p,q,amount)
    budget-=amount
    if budget==0 then break end
   end
  end
 end
 if self.head>self.tail then self.head,self.tail=1,0 end
 if not next(changed) then return end
 self:flush(changed)
 for p in changed do self:wake(p) end
end
return Flow
]===])

stage(digServer, "ModuleScript", "Geology", [===[-- Coordinates are plot-relative. Never consume the deposit generator's RNG.
local scale=require(game.ReplicatedStorage:WaitForChild("MineScale"))
local p=scale.Palette
local crust,split,outer,inner=scale.Layers[1].bottom,scale.MantleSplit,scale.Layers[2].bottom,scale.Layers[3].bottom
local band=scale.BlendWidth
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
    local base=if d<crust then p.Soil elseif d<split then p.Upper elseif d<outer then p.Lower
        elseif d<inner then p.Liquid else p.Iron
    if not edge and not pool and (d<16 or d>=crust) then return base end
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
        if d>=crust then return p.Stone end
        local rock=math.noise(a+x/34,b+d/23,c+z/34)+.38*math.noise(a+x/15,b+d/12,c+z/15)
        return if rock>.36-.94*(d-16)/(crust-16) then p.Stone else p.Soil
    end
end
return geology]===])

stage(digServer, "ModuleScript", "DepositLayout", [===[local hud=require(game.ServerScriptService:WaitForChild("HUDData"))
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

local archive=require(game.ServerScriptService.MineArchive)
local geology=require(game.ServerScriptService.DigServer.Geology)
local soil=require(game.ReplicatedStorage.MineScale).Palette.Soil
local function voxelCenter(x)
    return math.floor(x/4)*4+2
end

-- Thin the original candidates only after size and spacing decisions.
-- Keep previously exposed and collected cells on their original save keys.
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
        local chance=if layer==soil then 1 else 40
        if roll>chance then table.remove(entries,i) end
    end
end

-- Keep the original 160 draws and all saved cell IDs. Fill vacant cells
-- on a separate seed stream, after reserving any shared gems and relics.
local function addExtraOres(m,index,entries,count,oreHeight)
    local target=math.round(80*oreHeight/64)
    if target==0 then return end
    local occupied={}
    for _,entry in entries do occupied[entry.cell]=true end
    local choices={}
    for cell=0,math.min(count,400-RELICS)-1 do
        if not occupied[cell] then table.insert(choices,cell) end
    end
    local rng=Random.new(m.seed*512+index+8000000000000)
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
            if not other.template and (pos-other.pos).Magnitude<9.5 then return false end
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

function M.generate(m,index,height)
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
            name=catalog.pick(-pos.Y,rng)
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
    addExtraOres(m,index,entries,count,oreHeight)
    thinSharedGems(m,index,entries)
    m.layouts[index]=entries
    return entries
end

local function render(m,e,index,preview)
    if e.template then
        local model=e.template:Clone()
        model:PivotTo(e.box)
        model:SetAttribute("Artifact",e.artifact)
        model:SetAttribute("DisplayName",e.label)
        model:SetAttribute("Kind","Relic")
        model:SetAttribute("DepositId",index*400+e.cell)
        model:SetAttribute("Depth",-e.pos.Y)
        model.Parent=m.deposits
        e.model=model
        e.spawned=true
        return
    end
    local object=Instance.new("Model")
    object.Name=e.name
    object:SetAttribute("Kind",if e.name=="Relic" then "Relic" else "Ore")
    object:SetAttribute("DepositId",index*400+e.cell)
    object:SetAttribute("SizeFactor",e.scale)
    local base=CFrame.new(e.pos)*CFrame.Angles(.23,e.angle,-.19)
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
        object:SetAttribute("DisplayName",ore.label)
        if not placeMesh(object,ore,CFrame.new(e.pos)*CFrame.Angles(0,e.angle,0),e.scale) then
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
    if preview then return object end
    object.Parent=m.deposits
    e.model=object
    e.spawned=true
end

local discovery=game.ReplicatedStorage:WaitForChild("MineDiscovery")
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
        elseif e.extra and archive.wasCleared(m.archive,e.pos,m.cx,m.cz) then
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
local function clearOfTerrain(model)
    local cf,size=model:GetBoundingBox()
    local pos=cf.Position
    -- A cast starting inside solid terrain can miss. Reject buried centers too.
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

local function uncovered(e,origin)
    -- Fixed deposits only need a fresh contact check after nearby excavation.
    -- Visibility depends on the current player and must never be cached.
    if e.template or e.clear==nil then e.clear=clearOfTerrain(e.model) end
    if not e.clear then return false end
    local delta=e.pos-origin
    return delta.Magnitude<=.01 or not workspace:Raycast(origin,delta,terrainOnly)
end

local function award(m,e,index,player,fromDig,sell)
    if e.name=="SharedGem" and (not m.owner or hud.Host(player)~=m.owner or hud.Mine(m.owner)~=m.archive) then return end
    if e.previouslyGranted then
        e.collected=true
    elseif sell and e.name~="SharedGem" then
        if not sell(e) then return end
    elseif not hud.Collect(player,e,fromDig) then
        return
    end
    if m.archive then archive.mark(m.archive,index,e.cell,true,e.template~=nil) end
    if e.name=="SharedGem" then game.ReplicatedStorage.HUD16Action:FireClient(player,"공동 보석 +1") end
    if e.model then e.model:Destroy() e.model=nil end
    discovery:FireClient(player,e.name,e.pos)
end

-- Retry exposed deposits after reconnects or freeing bag space.
-- Only award a large artifact once its entire volume has been excavated.
local function cleared(e)
    local h=e.half
    if math.abs(math.sin(e.angle))>.5 then h=V(h.Z,h.Y,h.X) end
    local region=Region3.new(e.pos-h,e.pos+h):ExpandToGrid(4)
    local data=workspace.Terrain:ReadVoxelChannels(region,4,{"SolidOccupancy","LiquidOccupancy"})
    for x,plane in data.SolidOccupancy do
        for y,row in plane do
            for z,n in row do
                if n>0 or data.LiquidOccupancy[x][y][z]>0 then return false end
            end
        end
    end
    return true
end
local function offer(m,e,index)
    if not e.model or e.collected or e.offered then return end
    if -e.pos.Y+e.half.Y>m.loaded or not cleared(e) then return end
    e.offered=true
    local model=e.model
    local prompt=Instance.new("ProximityPrompt")
    prompt.Name="RecoverRelic"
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
        if not cleared(e) then return end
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

local function scanRelics(m,depth)
    for i=math.max(0,math.floor((depth-235)/64)),math.floor((depth+235)/64) do
        local e=m.relics and m.relics[i]
        if e and not e.offered and not e.collected and not e.checked and -e.pos.Y+e.half.Y<=m.loaded then
            e.checked=true
            offer(m,e,i)
        end
    end
end

function M.pickupNearby(m,player,origin)
    scanRelics(m,-origin.Y)
    local depth=-origin.Y
    for i=math.floor((depth-6)/64),math.floor((depth+6)/64) do
        local list=m.layouts[i]
        if not list then continue end
        for _,e in list do
            if not e.template and e.model and not e.collected and (origin-e.pos).Magnitude<=6
                and uncovered(e,origin) then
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
            elseif depth<top or depth>=bottom then continue end
            table.insert(batch,e)
        end
    end
    hud.CollectLayer(player,batch)
    local gems=0
    for _,e in batch do
        if e.collected then
            if e.name=="SharedGem" then gems+=1 end
            archive.mark(m.archive,math.floor(-e.pos.Y/64),e.cell,true)
            if e.model then e.model:Destroy() e.model=nil end
        end
    end
    if gems>0 then game.ReplicatedStorage.HUD16Action:FireClient(player,"공동 보석 +"..gems) end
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

local function rigTouches(m,e,index,center,half)
    -- A rotated 3.6-stud cube fits inside this sphere, including large ores.
    local gap=((e.pos-center):Abs()-half):Max(Vector3.zero)
    if gap.Magnitude>math.sqrt(3)*1.8*e.scale then return false end
    local model=e.model or render(m,e,index,true)
    local hit=false
    for _,part in model:GetChildren() do
        if part:IsA("BasePart") and intersectsCut(part,center,half) then
            hit=true
            break
        end
    end
    if not e.model then model:Destroy() end
    return hit
end

function M.reveal(m,center,player,rigHalf,fromDig,sell)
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
                        if player and rigTouches(m,e,i,center,cutHalf) then
                            award(m,e,i,player,fromDig,sell)
                        end
                        continue
                    end
                    if distance>16 then continue end
                    e.clear=nil
                    if not e.spawned then
                        render(m,e,i)
                        if m.archive then archive.mark(m.archive,i,e.cell,false) end
                    end
                    if player then
                        local ready=distance<=14 and uncovered(e,center)
                        if ready then award(m,e,i,player,fromDig,sell) end
                    end
                end
            end
        end
    end
end
return M]===])

stage(game.StarterPlayer.StarterPlayerScripts, "LocalScript", "DigClient", [===[local player = game.Players.LocalPlayer
local input = game:GetService("UserInputService")
local remote = game.ReplicatedStorage:WaitForChild("Dig19200")
local mouse = player:GetMouse()
local layers=game.ReplicatedStorage:WaitForChild("MineScale")
local scale=require(layers)
local terrain=workspace.Terrain
-- Preserve long free falls, but approach terrain at a speed the character solver can resolve.
local landingRay=RaycastParams.new()
landingRay.FilterType=Enum.RaycastFilterType.Include
landingRay.FilterDescendantsInstances={terrain}
local landingDeposits
game:GetService("RunService").PreSimulation:Connect(function(dt)
    local ch=player.Character
    local root=ch and ch:FindFirstChild("HumanoidRootPart")
    if not root or root.Anchored or not player:GetAttribute("Site") then return end
    local v=root.AssemblyLinearVelocity
    if v.Y>=-80 or root.Position.Y>8 then return end
    local hum=ch:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health<=0 or hum.SeatPart then return end
    local core=workspace:FindFirstChild("Core52")
    local plot=core and core:FindFirstChild(player:GetAttribute("Site"))
    local folder=plot and plot:FindFirstChild("Deposits")
    if folder~=landingDeposits then
        landingDeposits=folder
        landingRay.FilterDescendantsInstances=if folder then {terrain,folder} else {terrain}
    end
    local p=root.Position
    local step=math.max(dt,1/30)
    local reach=math.min(15000,math.max(128,-v.Y*math.max(.28,step*3)))
    local hit=workspace:Raycast(p,-Vector3.yAxis*reach,landingRay)
    local distance=hit and hit.Distance or p.Y+scale.Studs
    if distance>reach then return end
    local limit=math.max(72,(distance-3)/math.max(.20,step*2))
    if -v.Y>limit then root.AssemblyLinearVelocity=Vector3.new(v.X,-limit,v.Z) end
end)

-- Roblox has one water shader. Keep its map settings outside underground liquid zones.
local simple14=require(game.ReplicatedStorage:WaitForChild("MineSimple14"))
local waterDefaults,waterKind
local function setLiquidView(kind)
    if kind==waterKind then return end
    waterKind=kind
    if kind then
        waterDefaults=waterDefaults or {terrain.WaterColor,terrain.WaterTransparency,terrain.WaterReflectance,terrain.WaterWaveSize,terrain.WaterWaveSpeed}
        terrain.WaterColor=Color3.fromHex(if kind=="Lava" then "CC3911" elseif kind=="DenseIron" then "CE4623" else scale.Palette[kind].hex)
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
        tex.Image="rbxassetid://73926253540505"
        tex.ScaleType=Enum.ScaleType.Tile
        tex.ImageTransparency=.08
        tex.Size=UDim2.fromScale(4,4)
        local mask=Instance.new("UIGradient",tex)
        mask.Type=Enum.GradientType.Radial
        mask.Scale=.173
        mask.Transparency=fade
        return {p=p,tex=tex,mask=mask}
    end
    local function sample(root)
        local used=0
        local closest,dist=nil,math.huge
        if root and waterKind then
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
                        s.tex.Image=if lava then "rbxassetid://73926253540505" else iron.image
                        s.tex.ImageTransparency=if lava then .08 else .62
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
        for _,s in samples do
            local flow=t*.55
            local wave=math.sin(s.u*.47+(s.v+flow)*.52)
            local u=((-s.u-width/2)%period)/width
            local v=(((-s.v-flow)*s.height/period-width/2)%s.height)/width
            s.tex.Position=UDim2.fromScale(-u,-v)
            s.mask.Offset=Vector2.new((u+.5)/4-.5,(v+.5)/4-.5)
            s.p.CFrame=s.cf*CFrame.new(0,0,-.39-.018*wave)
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
    w.Font = Enum.Font.GothamBold
    w.TextSize = 15
    w.Text = label
    Instance.new("UICorner",w)
    w.Parent = gui
    return w
end
local autoTool,autoId,autoMode,autoPoint
local press=0
local function reset()
    press+=1
    autoTool,autoId,autoMode,autoPoint=nil,nil,nil,nil
end
input.WindowFocusReleased:Connect(reset)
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
    local depth=nil
    local segment=512
    local function draw(at)
        local home=skin:GetAttribute("BitOrigin")
        local mount=skin:GetAttribute("ChuckOrigin")
        local drop=Vector3.yAxis*at
        head:PivotTo(mount-drop)
        bit.CFrame=(home-drop)*CFrame.Angles(0,angle,0)
        local top=mount.Position+Vector3.yAxis*(chuck.Size.Y*.48)
        local count=math.ceil(at/segment)
        for i=#pipes,count+1,-1 do pipes[i]:Destroy() pipes[i]=nil end
        for i=1,count do
            local p=pipes[i]
            local length=math.min(segment,at-(i-1)*segment)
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
            elseif i<count and p.Size.X>=segment then continue end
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
            local tier=rig:GetAttribute("RigLevel") or 1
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
        if arc then arc.Enabled=moving or (depth~=nil and goal>depth) end
        if not moving and goal==depth then continue end
        if depth==nil or goal<depth or goal-depth>4.01 then depth=goal end
        depth=math.min(goal,depth+dt*4/(rig:GetAttribute("StepTime") or 2))
        if moving or depth<goal then angle=(angle+dt*5.5)%(2*math.pi) end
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
overlay.ResetOnSpawn=false
overlay.DisplayOrder=-1
overlay.Parent=player.PlayerGui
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
local focus=widget("TextLabel","",0,0,228)
focus.Name="FocusCountdown"
focus.Position=UDim2.fromScale(.5,.68)
focus.Visible=false
local meter=Instance.new("Frame")
meter.BorderSizePixel=0
meter.BackgroundColor3=Color3.fromRGB(102,255,225)
meter.Position=UDim2.new(0,0,1,-3)
meter.Parent=focus
-- Key each fracture by its solid voxel, independently of the miner or cursor.
local cracks={}
local redraw=false
local function eraseCrack(cell)
    local patch=cracks[cell]
    if not patch then return end
    for _,part in patch.parts do part:Destroy() end
    cracks[cell]=nil
end
local function traceFace(side,level,seed,stroke,cell)
    local n=side[5]
    local planes={}
    for i=6,#side,3 do
        local a=side[i]
        local u,v=side[i+1]-a,side[i+2]-a
        local cross=u:Cross(v)
        local denom=cross:Dot(n)
        if math.abs(denom)>.14*cross.Magnitude then
            table.insert(planes,{a,cross/denom,v:Cross(n)/denom,n:Cross(u)/denom})
        end
    end
    local function snap(p)
        for _,plane in planes do
            local delta=p-plane[1]
            local u,v=delta:Dot(plane[3]),delta:Dot(plane[4])
            if u>=-.002 and v>=-.002 and u+v<=1.002 then
                return p+n*(.048-delta:Dot(plane[2]))
            end
        end
        return p+n*.044
    end
    -- Both cells bordering an edge choose the same crossing, even when
    -- their winding differs. The two internal junctions are asymmetric.
    local function edge(a,b)
        local order=Vector3.new(1,17,293)
        if a:Dot(order)>b:Dot(order) then a,b=b,a end
        local mid=(a+b)*.5
        local f=.5+.23*math.sin(math.floor(mid.X+.5)*37+math.floor(mid.Y+.5)*13+math.floor(mid.Z+.5)*23)
        return a:Lerp(b,f)
    end
    local rng=Random.new(seed)
    local k=rng:NextInteger(0,3)
    local a,b,c,d=side[k+1],side[(k+1)%4+1],side[(k+2)%4+1],side[(k+3)%4+1]
    local p,q,r,s=edge(a,b),edge(b,c),edge(c,d),edge(d,a)
    local u=p:Lerp(r,rng:NextNumber(.22,.39))+(b-a)*rng:NextNumber(-.16,.16)
    local v=p:Lerp(r,rng:NextNumber(.6,.77))+(b-a)*rng:NextNumber(-.16,.16)
    -- A boundary should end in a hairline. Crossing a damaged neighbour
    -- instead joins its matching edge, including on the first strike.
    local ax=if n.X==0 then Vector3.xAxis else Vector3.yAxis
    local az=if n.Z==0 then Vector3.zAxis else Vector3.yAxis
    local offsets={-az,ax,az,-ax}
    local function joined(i)
        return not cell or cracks[cell+offsets[(k+i)%4+1]*4]~=nil
    end
    local function branch(from,to,weight,tip)
        local dir=to-from
        local bend=n:Cross(dir)*rng:NextNumber(-.21,.21)
        local mid=from+dir*rng:NextNumber(.34,.62)+bend
        local x,y,z=snap(from),snap(mid),snap(to)
        stroke(x,y,n,weight)
        stroke(y,z,n,weight*(tip or .88))
        return mid
    end
    local function limb(from,to,i,weight,stage)
        local through=joined(i)
        local stop=rng:NextNumber(.55,.88)
        local target=if through then to else from:Lerp(to,stop*(.62+.047*level))
        if through or level>=stage then
            return branch(from,target,weight,if through then .86 else .43)
        end
        -- Consume the same random values as a visible branch, so the
        -- remaining strokes don't jump as more of the cut is exposed.
        rng:NextNumber()
        rng:NextNumber()
        return from
    end
    local m=branch(u,v,1.13)
    local l=limb(u,p,0,.92,1)
    local t=limb(v,r,2,.94,1)
    local left=limb(u,s,3,.71,3)
    local right=limb(v,q,1,.68,4)
    local function split(from,corner,scale)
        local tip=from:Lerp(corner,rng:NextNumber(.37,.69))
        branch(from,tip,scale,.39)
    end
    if level>=3 then split(m,if k%2==0 then a else c,.57) end
    if level>=4 then split(left,d,.52) end
    if level>=5 then split(t,c,.56) end
    if level>=6 then split(l,b,.53) end
    if level>=7 then split(right,b,.48) end
    if level>=8 then split(v,d,.46) end
end
local function drawCell(patch,cell,sides)
    local used=0
    local level=patch.level
    local function stroke(a,b,n,weight)
        local length=(a-b).Magnitude
        if length<.025 or length>3 or used>=24 then return end
        used+=1
        local mark=patch.parts[used]
        if not mark then
            mark=line("MineFissure",Color3.fromRGB(31,22,24),.08)
            mark.Material=Enum.Material.SmoothPlastic
            patch.parts[used]=mark
        end
        local w=math.max(.021,(.067+.014*level)*weight)
        mark.Size=Vector3.new(w,.029,length+w*.54)
        mark.CFrame=CFrame.lookAt((a+b)*.5,b,n)
        mark.Transparency=math.clamp(.35-.035*level+(.8-weight)*.23,.06,.53)
        patch.opacity[used]=mark.Transparency
    end
    table.sort(sides,function(a,b) return a[5]:Dot(patch.normal)>b[5]:Dot(patch.normal) end)
    for _,side in sides do
        local n=side[5]
        if n:Dot(patch.normal)<-.25 then continue end
        local seed=cell:Dot(Vector3.new(431,1297,713))+n:Dot(Vector3.new(97,79,53))
        traceFace(side,level,seed,stroke,cell)
    end
    for i=#patch.parts,used+1,-1 do patch.parts[i]:Destroy() patch.parts[i]=nil end
end
local steps={Vector3.xAxis*4,Vector3.yAxis*4,Vector3.zAxis*4}
local function neighbourMask(cell)
    local mask=0
    for _,step in steps do
        mask=mask*4+(if cracks[cell-step] then 1 else 0)+(if cracks[cell+step] then 2 else 0)
    end
    return mask
end
local function refreshCracks()
    local facets=workspace:FindFirstChild("MineFacets")
    local query=facets and facets:FindFirstChild("CrackSurface")
    local cells,versions={},{}
    local now=os.clock()
    for cell,patch in cracks do
        if not query or now>=patch.expires then eraseCrack(cell)
        else
            local mask=neighbourMask(cell)
            if mask~=patch.mask then patch.version=nil patch.mask=mask end
            table.insert(cells,cell)
            table.insert(versions,patch.version or -1)
        end
    end
    if #cells==0 then return end
    local seen={}
    local camera=workspace.CurrentCamera
    local rows=query:Invoke(cells,versions)
    if #rows>32 and camera then
        local eye=camera.CFrame.Position
        table.sort(rows,function(a,b) return (cells[a[1]]-eye).Magnitude<(cells[b[1]]-eye).Magnitude end)
    end
    for index,row in rows do
        if index>32 then break end
        local cell=cells[row[1]]
        local patch=cracks[cell]
        if not patch then continue end
        seen[cell]=true
        if patch.version~=row[3] then
            drawCell(patch,cell,row[2])
            patch.version=row[3]
        end
    end
    for _,cell in cells do
        local patch=cracks[cell]
        if patch and not seen[cell] and #patch.parts>0 then
            drawCell(patch,cell,{})
            patch.version=nil
        elseif patch then
            local fade=math.clamp(1-(patch.expires-now)/.48,0,1)
            if fade~=patch.fade or fade>0 then
                for i,part in patch.parts do
                    local alpha=patch.opacity[i]
                    part.Transparency=alpha+(1-alpha)*fade*fade
                end
                patch.fade=fade
            end
        end
    end
end
local function damageArea(point,n,marks)
    if not marks or #marks==0 then return end
    local grid=(point/4):Floor()
    local now=os.clock()
    for i=1,#marks,4 do
        local x,y,z,level=string.byte(marks,i,i+3)
        local cell=(grid+Vector3.new(x-128,y-128,z-128))*4+Vector3.one*2
        if level==0 then eraseCrack(cell) continue end
        local patch=cracks[cell] or {parts={},opacity={}}
        if patch.level~=level or not patch.normal or patch.normal:Dot(n)<.95 then patch.version=nil end
        patch.normal=n
        patch.level=level
        patch.expires=now+2.25
        cracks[cell]=patch
    end
    if redraw then return end
    redraw=true
    task.spawn(function()
        while next(cracks) do
            refreshCracks()
            task.wait(.1)
        end
        redraw=false
    end)
end
local function fracture(point,normal,progress,broken,chipTint)
    local axis=if math.abs(normal.Y)>.9 then Vector3.xAxis else Vector3.yAxis
    local right=axis:Cross(normal).Unit
    local up=normal:Cross(right)
    local origin=point+normal*.21
    local phase=math.min(3,math.floor(progress*4))
    local chips={}
    local rng=Random.new()
    local gravity=Vector3.new(0,-23,0)
    for i=1,(if broken then 9 else 2+phase) do
        local a=i*2.4+rng:NextNumber(-.35,.35)
        local size=(.067+.029*phase)*rng:NextNumber(.75,1.32)
        local shard=Instance.new("WedgePart")
        shard.Name="MineChip"
        shard.Material=Enum.Material.Slate
        shard.Color=chipTint:Lerp(Color3.new(),rng:NextNumber(0,.26))
        shard.Anchored=true
        shard.CanCollide=false
        shard.CanQuery=false
        shard.CanTouch=false
        shard.CastShadow=false
        shard.Size=Vector3.new(size,size*1.25,size*1.6)
        shard.CFrame=CFrame.new(origin)*CFrame.Angles(a,0,a)
        shard.Parent=workspace
        local lateral=right*math.cos(a)+up*math.sin(a)
        local velocity=normal*rng:NextNumber(4,8)+lateral*rng:NextNumber(2,if broken then 8 else 5)
        table.insert(chips,{shard,velocity,a,rng:NextNumber(.25,.41)})
        game.Debris:AddItem(shard,.52)
    end
    local elapsed=0
    local connection
    connection=run.Heartbeat:Connect(function(dt)
        elapsed+=dt
        for i=#chips,1,-1 do
            local p,velocity,a,life=table.unpack(chips[i])
            if elapsed>=life or not p.Parent then
                p:Destroy()
                table.remove(chips,i)
            else
                local t=elapsed/life
                p.CFrame=CFrame.new(origin+velocity*elapsed+gravity*elapsed^2)*CFrame.Angles(a+t*5,t*3,a-t*4)
                p.Transparency=math.clamp((t-.48)/.52,0,1)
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
    local tangent=if math.abs(normal.Y)>.95 then Vector3.xAxis else Vector3.yAxis:Cross(normal).Unit
    anchor.CFrame=CFrame.fromMatrix(point+normal*.16,tangent,normal)
    anchor.Parent=terrain
    game.Debris:AddItem(anchor,.92)
    local function spray(texture,c1,c2,count,size,speed,gravity,emission,alpha)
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
        e.LightInfluence=.3
        e.Parent=anchor
        e:Emit(math.ceil(count*(if strong then 1 else .45)*math.min(power,2)))
    end
    if fluid then
        spray("sparkles_main",Color3.fromHex("FFF399"),color,9,.48,10,32,.86,.05)
        spray("smoke_main",color,Color3.fromHex("873838"),3,1.1,3,0,.38,.69)
    else
        spray("smoke_main",color:Lerp(Color3.new(1,1,1),.21),color,if soil then 7 else 4,
            if soil then 1.4 else .97,4,0,.04,.56)
        if not soil then
            spray("sparkles_main",Color3.fromHex("FFF8C0"),Color3.fromHex("FF8638"),
                if kind=="Iron" then 10 else 5,.34,12,30,.92,.05)
        end
    end
end
remote:WaitForChild("RigImpact").OnClientEvent:Connect(function(point,kind,tier)
    local power=1.15+tier*.16
    impact(point,Vector3.yAxis,kind,true,power)
    -- Smaller follow-through bursts as the bit advances through a four-stud cut.
    for i=1,3 do
        task.delay(i*.34,function()
            local a=i*2.4
            local offset=Vector3.new(math.cos(a)*power,-i*.8,math.sin(a)*power)
            impact(point+offset,Vector3.yAxis,kind,false,power*.77)
        end)
    end
end)
remote.OnClientEvent:Connect(function(ch,id,interval,point,normal,tint,progress,wet,broken,kind,marks)
    if ch and ch~=player.Character then swing(ch,id,interval) end
    if (workspace.CurrentCamera.CFrame.Position-point).Magnitude>110 then return end
    progress=progress or 0
    if kind then
        impact(point,normal,kind,broken or id=="Master",if id=="Master" then 2 else 1)
        tint=Color3.fromHex(scale.Palette[kind].hex)
    end
    if id=="Master" and not marks then
        for cell in cracks do if (cell-point).Magnitude<110 then eraseCrack(cell) end end
    end
    if not wet and kind~="Liquid" and kind~="Lava" then
        damageArea(point,normal,marks)
        fracture(point,normal,progress,broken,tint)
        return
    end
    if catalog.tools[id].row==4 then
        local intake=ch and ch:FindFirstChild("Intake",true)
        if not intake then return end
        local motes={}
        local seed=os.clock()*8
        for i=1,3+math.floor(progress*4) do
            local drop=line("RailIntake",if i%2==0 then tint else Color3.fromRGB(104,237,255),.1)
            drop.Shape=Enum.PartType.Ball
            drop.Size=Vector3.one*(.16+i*.035)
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
                    drop.Transparency=.12+.88*t^5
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
        drop.Transparency=.2
        local delta=normal*.8+Vector3.new(math.cos(i*2),.3,math.sin(i*2))
        tween:Create(drop,TweenInfo.new(.24),{Position=point+delta,Transparency=1}):Play()
        game.Debris:AddItem(drop,.27)
    end
end)
local nextStrike=0
-- Keep the terrain preview independent of tool cooldown.
local outline={}
local shown=0
local nextPreview=0
local function hide()
    for i=1,shown do outline[i].bar.Visible=false end
    shown=0
    nextPreview=0
end
local function trace(hit,spec,whole)
    if os.clock()<nextPreview then return end
    local facets=workspace:FindFirstChild("MineFacets")
    local query=facets and facets:FindFirstChild("CutEdges")
    if not query then hide() return end
    spec=catalog.radius(spec,player)
    local radius=catalog.shovelRadius(spec,hit.Material,scale.Palette.Soil.material)
    local edges=query:Invoke(hit.Position,hit.Normal,radius or spec.soil,radius or spec.rock,whole,spec.row==1,catalog.cutLimit(spec))
    local used=0
    for i=1,#edges,2 do
        local a,b=edges[i],edges[i+1]
        if (b-a).Magnitude<.01 then continue end
        used+=1
        local edge=outline[used]
        if not edge then
            local bar=Instance.new("Frame")
            bar.Name="DigBoundary"
            bar.AnchorPoint=Vector2.new(.5,.5)
            bar.BorderSizePixel=0
            bar.BackgroundColor3=Color3.fromRGB(255,211,88)
            bar.BackgroundTransparency=.08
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
run.RenderStepped:Connect(function()
    local camera=workspace.CurrentCamera
    if shown==0 or not camera then return end
    local size=camera.ViewportSize
    for i=1,shown do
        local edge=outline[i]
        local a=camera:WorldToViewportPoint(edge.a)
        local b=camera:WorldToViewportPoint(edge.b)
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
local function targetAt(ch,root,target,active)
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
        hide()
        return false
    end
    if not hit or hit.Instance~=terrain then return end
    local whole=id=="Master" and player:GetAttribute("MineAdmin")==true and plot:GetAttribute("Occupant")==player.Name
    trace(hit,spec,whole)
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
    -- One accepted strike schedules one impact.
    local token=press
    swing(ch,id,interval)
    task.delay(interval*.44,function()
        if repeated and token~=press then return end
        if player.Character==ch and tool.Parent==ch and tool:GetAttribute("GearId")==id and not ch:GetAttribute("FocusUntil") and gui.Enabled then
            local hud=player.PlayerGui:FindFirstChild("FirstPlay16")
            if not (hud and hud:GetAttribute("Modal")) then remote:FireServer(target) end
        end
    end)
end
local function aimAt(root,mode,point)
    if mode=="down" then return root.Position-Vector3.yAxis*12 end
    if mode=="mouse" then return mouse.Hit.Position end
    local view=workspace.CurrentCamera:ViewportPointToRay(point.X,point.Y)
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances={player.Character}
    local hit=workspace:Raycast(view.Origin,view.Direction*100,params)
    return hit and hit.Position
end
local function activate(mode,point,touch)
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
    local target=aimAt(root,mode,point)
    if target then strike(ch,tool,target,targetAt(ch,root,target,tool),spec.row==3) end
end
input.InputBegan:Connect(function(key,used)
    if used then return end
    if key.KeyCode==Enum.KeyCode.F then activate("down")
    elseif key.UserInputType==Enum.UserInputType.MouseButton1 then activate("mouse")
    elseif key.UserInputType==Enum.UserInputType.Touch then activate("touch",key.Position,key) end
end)
input.InputEnded:Connect(function(key)
    if autoId and catalog.tools[autoId].row==3 then
        -- Keep a stable screen coordinate after the finger leaves the glass.
        if key==autoPoint then autoPoint={Position=key.Position} end
        return
    end
    if (autoMode=="mouse" and key.UserInputType==Enum.UserInputType.MouseButton1)
        or (autoMode=="down" and key.KeyCode==Enum.KeyCode.F)
        or (autoMode=="touch" and key==autoPoint) then reset() end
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
    focus.Visible=finish~=nil
    if finish then
        local left=math.max(0,finish-workspace:GetServerTimeNow())
        focus.Text=string.format("복귀 %.1f초  ·  B 취소",left)
        meter.Size=UDim2.new(1-math.clamp(left/(ch:GetAttribute("FocusDuration") or 1),0,1),0,0,3)
    end
    local active=ch and ch:FindFirstChildOfClass("Tool")
    local hud=player.PlayerGui:FindFirstChild("FirstPlay16")
    if not gui.Enabled or finish or not active or not active:GetAttribute("MasterDig") or (hud and hud:GetAttribute("Modal")) then
        hide()
        reset()
        return
    end
    if autoTool~=active or autoId~=active:GetAttribute("GearId") then reset() end
    local target=aimAt(root,autoMode or "mouse",autoPoint and autoPoint.Position)
    if not target then hide() return end
    local whole=targetAt(ch,root,target,active)
    if whole==nil then hide() end
    -- A hole, a missed ray or standing outside the plot must not stall the motor.
    -- The server checks reach, plot ownership and terrain for every impact.
    if autoTool then strike(ch,active,target,whole,true) end
end)]===])

for _,apply in ipairs(pending) do apply() end
workspace.FallenPartsDestroyHeight = -20500
if newTool then newTool.Parent = game.StarterPack end
