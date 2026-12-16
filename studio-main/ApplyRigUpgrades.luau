-- Run in Edit after ApplyMineHUD and ApplyVerticalExcavators. ApplyMineDigging
-- loads this module at runtime. Studio previews the final tier without awarding it.
assert(game.PlaceId==101836088541822 and not game.RunService:IsRunning())
local storage=game.ServerStorage
local bundle="Regalia-106240792809084"
local ids={
    Forge01Bit="rbxassetid://131336404708939",
    Forge01Body="rbxassetid://103236796661597",
    Forge01Shaft="rbxassetid://75166085082867",
    Forge02Bit="rbxassetid://94795634334876",
    Forge02Body="rbxassetid://119304106585247",
    Forge02Shaft="rbxassetid://74084804324455",
    Forge03Bit="rbxassetid://129764066045543",
    Forge03Body="rbxassetid://127581260565169",
    Forge03Shaft="rbxassetid://109141756549035",
    Forge04Bit="rbxassetid://107797520527697",
    Forge04Body="rbxassetid://95095450225198",
    Forge04Shaft="rbxassetid://70408360943310",
    Forge05Bit="rbxassetid://110587633471618",
    Forge05Body="rbxassetid://71086934985133",
    Forge05Shaft="rbxassetid://139855236966586",
    Forge06Bit="rbxassetid://127507282140284",
    Forge06Body="rbxassetid://128823877290018",
    Forge06Shaft="rbxassetid://120069878237409",
    Forge07Bit="rbxassetid://98434761516925",
    Forge07Body="rbxassetid://92704469442452",
    Forge07Shaft="rbxassetid://106087484575965",
    Forge08Bit="rbxassetid://116096718397416",
    Forge08Body="rbxassetid://106240792809084",
    Forge08Shaft="rbxassetid://99478986255611",
}
local lib=storage:FindFirstChild("ForgeRigs")
if not lib or lib:GetAttribute("Asset")~=bundle then
    local source=storage:FindFirstChild("ForgeImport")
    local nextLib=Instance.new("Folder")
    nextLib.Name="ForgeRigs"
    nextLib:SetAttribute("Asset",bundle)
    for key,id in ids do
        local p=(source and source:FindFirstChild(key,true)) or (lib and lib:FindFirstChild(key))
        local mesh
        if p and p:IsA("MeshPart") and p.MeshId==id then
            mesh=p:Clone()
            mesh:ClearAllChildren()
        else
            mesh=game:GetService("AssetService"):CreateMeshPartAsync(Content.fromUri(id))
        end
        mesh.TextureID="rbxassetid://70886114982781"
        mesh.Name=key
        mesh.Anchored=true
        mesh.CanCollide=false
        mesh.CanTouch=false
        mesh.CanQuery=false
        mesh.PivotOffset=CFrame.identity
        mesh.Parent=nextLib
    end
    for i=1,8 do
        for _,key in {"Body","Bit","Shaft"} do
            local mesh=assert(nextLib:FindFirstChild(string.format("Forge%02d%s",i,key)),key)
            assert(mesh.TextureID~="" or mesh:FindFirstChildOfClass("SurfaceAppearance"),mesh.Name)
        end
    end
    assert(#nextLib:GetChildren()==24)
    if lib then lib:Destroy() end
    nextLib.Parent=storage
    if source then source:Destroy() end
end
local fresh=Instance.new("ModuleScript")
fresh.Name="RigAssembly"
fresh.Source=[===[local library=game.ServerStorage:WaitForChild("ForgeRigs")
-- Blender measurements in studs, paired centre and extent per axis (X forward, Z up).
local levels={
    {base=80.68,s=4.5,body={16.243,40.67601,0,6.12,5.346,10.692},shaft={34.90279,1.0575,0,1.0575,5.64525,3.1455},bit={34.90279,3.13413,0,2.6112,2.34375,4.2675}},
    {base=82.24,s=6,body={22.65816,56.23632,0,8.04,7.41,14.82},shaft={48.42267,1.41,0,1.41,7.914,4.548},bit={48.42267,4.39305,0,3.65963,3.195,5.97}},
    {base=83.8,s=7.5,body={29.10232,71.85465,0,10.05,9.85125,19.7025},shaft={61.94256,1.7625,0,1.7625,10.37625,6.1275},bit={61.94256,5.7591,0,4.7971,4.09875,7.7775}},
    {base=85.36,s=9,body={35.57549,87.53099,0,12.06,13.0545,26.109},shaft={75.46244,2.11501,0,2.115,13.032,7.884},bit={75.46244,7.23224,0,6.02367,5.055,9.69}},
    {base=86.92,s=10.5,body={42.07767,103.26534,0,14.28,16.66875,33.3375},shaft={88.98232,2.46751,0,2.4675,15.88125,9.8175},bit={88.98232,8.81249,0,7.33929,6.06375,11.7075}},
    {base=88.48,s=12,body={50.57643,122.99286,0,16.89674,24.80962,49.61924},shaft={102.5022,2.82001,0,2.82,18.924,11.928},bit={102.5022,10.49986,0,8.74395,7.125,13.83}},
    {base=90.04,s=13.5,body={58.85343,142.27686,0,27.93954,29.835,59.67},shaft={116.02208,3.17251,0,3.1725,22.16025,14.2155},bit={116.02208,12.29433,0,10.23767,8.23875,16.0575}},
    {base=91.6,s=15,body={65.34224,161.12738,0,32.33776,40.54047,81.08095},shaft={129.54197,3.52501,0,3.525,25.59,16.68},bit={129.54196,14.19592,0,11.82043,9.405,18.39}},
}
local V=Vector3.new
return function(plot,model,tier,spec)
    local data=levels[tier]
    local s=data.s
    local center=plot.DigSite.Position*V(1,0,1)
    local corner=V(math.sign(center.X),0,math.sign(center.Z))
    local base=center+corner*data.base+V(0,.05,0)
    local axis=center+corner*spec.offset
    assert(math.abs((axis-base*V(1,0,1)).Magnitude-data.bit[1])<.01)
    local frame=CFrame.fromMatrix(base,-corner.Unit,Vector3.yAxis)
    local skin=Instance.new("Model")
    skin.Name="Assembly"
    skin:SetAttribute("Variant",spec.variant)
    local head=Instance.new("Model")
    head.Name="Head"
    head.Parent=skin
    local function part(key,name,d,parent)
        local mesh=library[string.format("Forge%02d%s",tier,key)]:Clone()
        mesh.Name=name
        mesh.Size=V(d[2],d[6],d[4])
        mesh.CFrame=if parent==head then CFrame.new(axis+V(0,.05+d[5],0))*frame.Rotation
            else frame*CFrame.new(d[1],d[5],-d[3])
        -- Studio baked a half turn around Y into the imported mesh vertices.
        mesh.CFrame*=CFrame.Angles(0,math.pi,0)
        mesh.Parent=parent
        return mesh
    end
    part("Body","Frame",data.body,skin)
    local bit=part("Bit","Auger",data.bit,head)
    local shaft=part("Shaft","Chuck",data.shaft,head)
    head.PrimaryPart=shaft
    -- The XL series used a side flywheel and a matching drive collar.
    if tier>=4 then
        local ice=tier==6 or tier==8
        local trim=Color3.fromHex(if tier==6 then "BDDFFF" else "F6AA32")
        local glow=Color3.fromHex(if ice then "5DEEFF" elseif tier==7 then "FF932A" else "FFCF55")
        local enamel=Color3.fromHex(if ice then "164886" else "542B16")
        local dark=Color3.fromHex("152437")
        local metal,neon=Enum.Material.Metal,Enum.Material.Neon
        local function detail(name,cf,size,color,material,parent,round)
            local p=Instance.new("Part")
            p.Name=name
            p.Anchored=true
            p.CanCollide=false
            p.CanTouch=false
            p.CanQuery=false
            p.CastShadow=false
            p.Size=size*s
            p.CFrame=cf
            p.Color=color
            p.Material=material
            if round then p.Shape=Enum.PartType.Cylinder end
            p.Parent=parent
            return p
        end
        local function disc(name,cf,width,dia,color,material,parent)
            return detail(name,cf,V(width,dia,dia),color,material,parent,true)
        end
        local function at(x,y,z)
            return frame*CFrame.new(x*s,y*s,z*s)
        end
        local radius=if tier>=7 then .46 elseif tier>=5 then .39 else .305
        for _,side in {-1,1} do
            local function hub(d)
                return at(-.51,1.02,side*d)*CFrame.Angles(0,-side*math.pi/2,0)
            end
            disc("Flywheel",hub(.474),.15,radius*2,dark,metal,skin)
            disc("Rim",hub(.552),.046,radius*1.89,trim,metal,skin)
            disc("Rotor",hub(.58),.028,radius*1.64,enamel,metal,skin)
            disc("Flux",hub(.6),.022,radius*1.31,glow,neon,skin)
            disc("Socket",hub(.615),.022,radius*1.12,dark,metal,skin)
            detail("Crown",hub(.638)*CFrame.Angles(math.pi/4,0,0),V(.055,.73*radius,.73*radius),trim,metal,skin)
            detail("Jewel",hub(.673)*CFrame.Angles(math.pi/4,0,0),V(.032,.49*radius,.49*radius),glow,neon,skin)
            if tier>=5 then
                for j=1,8 do
                    local cf=hub(.604)*CFrame.Angles(j*math.pi/4,0,0)*CFrame.new(0,radius*.849*s,0)
                    detail("Tooth",cf,V(.095,.116,.075),trim,metal,skin)
                end
            end
            -- The lights sit on the actual pivots of the three Regalia frames.
            local function bearing(x,y,z,r)
                local cf=at(x,y,side*z)*CFrame.Angles(0,-side*math.pi/2,0)
                disc("Bearing",cf,.026,r,glow,neon,skin)
            end
            if tier==6 then
                bearing(1.65,3.55,.62,.35)
                bearing(4.32,2.76,.62,.271)
                bearing(6.46,3.15,.62,.271)
            elseif tier==7 then
                bearing(1.18,3.14,.78,.48)
                for j=1,12 do
                    local a=j*math.pi/6
                    bearing(1.18+.985*math.cos(a),3.14+.985*math.sin(a),.725,.085)
                end
            elseif tier==8 then
                bearing(1.13,3.45,.77,.33)
                bearing(2.48,2.02,.77,.33)
                bearing(6.83,2.51,.77,.33)
                for j=1,8 do
                    local a=j*math.pi/4
                    local cf=at(4.37+math.cos(a)*1.12,3.32+math.sin(a)*1.12,side*.534)
                    detail("Star",cf*CFrame.Angles(0,0,a+math.pi/4),V(.117,.117,.054),glow,neon,skin)
                end
            end
        end
        local function collar(y)
            return CFrame.new(axis+V(0,.05+s*y,0))*CFrame.Angles(0,0,math.pi/2)
        end
        local w=.64+tier*.035
        local top=.94+.035*tier
        local h=1.7+.094*tier
        disc("CuttingBand",collar(top-.07),.05,w*.765,glow,neon,head)
        disc("BitRim",collar(top-.2),.092,w*.775,trim,metal,head)
        disc("DriveGlow",collar(h-.26),.044,w*1.124,glow,neon,skin)
        if tier==6 then
            disc("DriveRim",collar(h+.2),.094,w*1.134,trim,metal,skin)
        elseif tier>=7 then
            disc("Halo",collar(h+.33),.056,if tier==8 then 1.69 else 1.36,glow,neon,skin)
        end
    end
    -- Solid footing and engine, without a collision hull spanning the open pit.
    local foot=assert(model:FindFirstChild("Skid",true))
    foot.Anchored=true
    foot.CanTouch=false
    foot.CanCollide=true
    foot.Transparency=1
    foot.Size=V(1.68,.49,1.11)*s
    foot.CFrame=frame*CFrame.new(0,.245*s,0)
    local switch=foot:FindFirstChild("RigConsole")
    if switch then switch.Position=V(0,3-.245*s,.69*s) end
    local motor=Instance.new("Part")
    motor.Name="Engine"
    motor.Transparency=1
    motor.Anchored=true
    motor.CanTouch=false
    motor.Size=V(1.36,.77,.87)*s
    motor.CFrame=frame*CFrame.new(-.18*s,.875*s,0)
    motor.Parent=skin
    for _,obj in {model,skin} do
        obj:SetAttribute("BitOrigin",bit.CFrame)
        obj:SetAttribute("ChuckOrigin",shaft.CFrame)
    end
    local old=model:FindFirstChild("Assembly")
    if old then old:Destroy() end
    skin.Parent=model
    model:SetAttribute("DTCModel",spec.variant)
    model:SetAttribute("RigLevel",tier)
    model:SetAttribute("BoreWidth",spec.width)
    return skin
end]===]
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
    local foot=Instance.new("Part")
    foot.Name="Skid"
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
game.ChangeHistoryService:SetWaypoint("Install Forge rigs and preview their centred final tier")
return #changes
