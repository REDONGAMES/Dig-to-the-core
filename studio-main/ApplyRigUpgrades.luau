-- Run in Edit after ApplyMineHUD and ApplyVerticalExcavators. ApplyMineDigging
-- loads this module at runtime. Studio previews the final tier without awarding it.
assert(game.PlaceId==101836088541822 and not game.RunService:IsRunning())
local storage=game.ServerStorage
local bundle="Forge-70886114982781"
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
    Forge06Body="rbxassetid://98057389812978",
    Forge06Shaft="rbxassetid://120069878237409",
    Forge07Bit="rbxassetid://98434761516925",
    Forge07Body="rbxassetid://86849269465698",
    Forge07Shaft="rbxassetid://106087484575965",
    Forge08Bit="rbxassetid://116096718397416",
    Forge08Body="rbxassetid://124619440390678",
    Forge08Shaft="rbxassetid://99478986255611",
}
local lib=storage:FindFirstChild("ForgeRigs")
if not lib or lib:GetAttribute("Asset")~=bundle then
    local source=storage:FindFirstChild("ForgeImport")
    local nextLib=Instance.new("Folder")
    nextLib.Name="ForgeRigs"
    nextLib:SetAttribute("Asset",bundle)
    for key,id in ids do
        local p=source and source:FindFirstChild(key,true)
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
    {base=88.48,s=12,body={48.60885,119.0577,0,16.32,20.544,41.088},shaft={102.5022,2.82001,0,2.82,18.924,11.928},bit={102.5022,10.49986,0,8.74395,7.125,13.83}},
    {base=90.04,s=13.5,body={55.16903,134.90806,0,18.36,26.1765,52.353},shaft={116.02208,3.17251,0,3.1725,22.16025,14.2155},bit={116.02208,12.29433,0,10.23767,8.23875,16.0575}},
    {base=91.6,s=15,body={61.75823,150.81647,0,20.4,33.24,66.48},shaft={129.54197,3.52501,0,3.525,25.59,16.68},bit={129.54196,14.19592,0,11.82043,9.405,18.39}},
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
