-- Run in Edit after ApplyMineHUD and ApplyVerticalExcavators. ApplyMineDigging
-- loads this module at runtime. Studio previews the final tier without awarding it.
assert(game.PlaceId==101836088541822 and not game.RunService:IsRunning())
local storage=game.ServerStorage
local fresh=Instance.new("ModuleScript")
fresh.Name="RigAssembly"
fresh.Source=[===[-- A permanent skid carries the switch. Swap the skin and the moving head together.
local library=game.ServerStorage:WaitForChild("DTC_ExcavatorsXL")
local V=Vector3.new
local function build(plot,foot,tier,spec)
    local key=spec.variant
    local skin=assert(library:FindFirstChild(key),key):Clone()
    skin.Name="Assembly"
    skin:SetAttribute("Variant",key)
    local function get(suffix) return assert(skin:FindFirstChild(key.."_"..suffix,true),suffix) end
    local _,size=skin:GetBoundingBox()
    skin:ScaleTo(skin:GetScale()*(31+3.2*tier)/size.X)
    local cf,bounds=skin:GetBoundingBox()
    local body,bit,shaft=get("Body0"),get("Bit0"),get("Shaft0")
    local ground=foot.Position.Y-foot.Size.Y/2
    local baseHeight=body.Position.Y-body.Size.Y/2-cf.Y
    local anchor=foot.CFrame*CFrame.new(17-bounds.X/2,foot.Size.Y/2-baseHeight,0)
    skin:PivotTo(anchor*cf:Inverse()*skin:GetPivot())
    local center=plot.DigSite.Position
    local axis=V(center.X+math.sign(center.X)*spec.offset,ground,center.Z+math.sign(center.Z)*spec.offset)
    local root=shaft.Position+Vector3.yAxis*shaft.Size.Y/2
    local tip=V(axis.X,root.Y,axis.Z)
    local reach=(root-tip).Magnitude
    local frame=CFrame.lookAt((root+tip)/2,tip)
    local steel=Color3.fromHex("303E4A")
    local accent=Color3.fromHex(if key:find("Diamond") then "51D8E9" elseif key:find("Gold") then "F5B744" else "BF7751")
    local function bar(name,pose,dimensions,color)
        local p=Instance.new("Part")
        p.Name=name
        p.Material=Enum.Material.Metal
        p.Color=color
        p.Size=dimensions
        p.CFrame=pose
        p.Parent=skin
        return p
    end
    -- Twin cantilever rails, cross bracing and a collar at the new shaft axis.
    local width=shaft.Size.X+1.65
    local h=1.8+tier*.22
    local bays=math.ceil(reach/6)
    local step=reach/bays
    for _,side in {-1,1} do
        local sideFrame=frame*CFrame.new(side*width*.5,0,0)
        for _,y in {-h/2,h/2} do
            bar("Rail",sideFrame*CFrame.new(0,y,0),V(.58,.52,reach+.8),if y>0 then accent else steel)
        end
        for i=1,bays do
            local angle=math.atan(h/step)*(if i%2==0 then 1 else -1)
            bar("Brace",sideFrame*CFrame.new(0,0,(i-.5)*step-reach/2)*CFrame.Angles(angle,0,0),
                V(.32,.32,math.sqrt(step^2+h^2)),steel)
        end
    end
    for _,pos in {tip,root} do
        bar("Guide",CFrame.new(pos)*frame.Rotation,V(width+1,h+1,width+1),steel)
        bar("Trim",CFrame.new(pos+Vector3.yAxis*(h/2+.62))*frame.Rotation,V(width+1.2,.25,width+1.2),accent)
    end
    local head=Instance.new("Model")
    head.Name="Head"
    head.Parent=skin
    bit.Name="Auger"
    shaft.Name="Chuck"
    bit.Parent=head
    shaft.Parent=head
    local factor=math.min(1.55,(spec.width*.65)/bit.Size.X)
    bit.Size*=factor
    bit.CFrame=CFrame.new(axis+Vector3.yAxis*(bit.Size.Y/2-.08))*bit.CFrame.Rotation
    local bottom=bit.Position.Y+bit.Size.Y/2-.5
    local length=tip.Y-bottom
    assert(length>1,key)
    shaft.Size=V(shaft.Size.X,length,shaft.Size.Z)
    shaft.CFrame=CFrame.new(tip-Vector3.yAxis*length/2)*shaft.CFrame.Rotation
    for i=1,5 do
        local ring=get("Ring"..i.."0")
        ring.Parent=head
        ring.CFrame=CFrame.new(tip-Vector3.yAxis*(length*i/6))*ring.CFrame.Rotation
    end
    shaft.PivotOffset=CFrame.identity
    head.PrimaryPart=shaft
    for _,p in skin:GetDescendants() do
        assert(not p:IsA("LuaSourceContainer"))
        if p:IsA("BasePart") then
            p.Anchored=true
            p.CanTouch=false
            p.CanCollide=not p:IsDescendantOf(head)
            p.CanQuery=p.CanCollide
        end
    end
    skin:SetAttribute("BitOrigin",bit.CFrame)
    skin:SetAttribute("ChuckOrigin",shaft.CFrame)
    return skin
end

local function mount(plot,model,tier,spec)
    local foot=assert(model:FindFirstChild("Skid",true))
    local skin=build(plot,foot,tier,spec)
    local old=model:FindFirstChild("Assembly")
    if old then old:Destroy() end
    skin.Parent=model
    model:SetAttribute("BitOrigin",skin:GetAttribute("BitOrigin"))
    model:SetAttribute("ChuckOrigin",skin:GetAttribute("ChuckOrigin"))
    model:SetAttribute("DTCModel",spec.variant)
    model:SetAttribute("RigLevel",tier)
    model:SetAttribute("BoreWidth",spec.width)
    return skin
end
return mount]===]
local mount=require(fresh)
local catalog=game.ReplicatedStorage.ToolCatalog:Clone()
local rigs=require(catalog).rigs
catalog:Destroy()
local changes={}
for _,name in {"PlotA","PlotB","PlotC","PlotD"} do
    local plot=workspace.Core52[name]
    local old=plot.VerticalExcavator1
    local m=Instance.new("Model")
    m.Name=old.Name
    local foot=assert(old:FindFirstChild("Skid",true)):Clone()
    foot.Parent=m
    m.PrimaryPart=foot
    local skin=mount(plot,m,#rigs,rigs[#rigs])
    local delta=skin.Head.Auger.Position-plot.DigSite.Position
    assert(math.abs(delta.X)<.01 and math.abs(delta.Z)<.01)
    m:SetAttribute("RigDepth",0)
    m:SetAttribute("Drilling",false)
    table.insert(changes,{old,m,plot})
end
local existing=storage:FindFirstChild(fresh.Name)
if existing then existing:Destroy() end
fresh.Parent=storage
for _,change in changes do
    change[1]:Destroy()
    change[2].Parent=change[3]
end
game.ChangeHistoryService:SetWaypoint("Install XL rigs and preview their centred final tier")
return #changes
