-- Edit mode. Temporary clones test the same assembly builder used by the server.
assert(game.PlaceId==101836088541822 and not game.RunService:IsRunning())
local core=workspace.Core52
local clone=game.ServerStorage.RigAssembly:Clone()
local mount=require(clone)
local catalog=game.ReplicatedStorage.ToolCatalog:Clone()
local specs=require(catalog).rigs
local total=0
local hit={}
local biggest=0
for _,id in {"PlotA","PlotB","PlotC","PlotD"} do
 local plot=core[id]
 local rig=plot.VerticalExcavator1
 local preview=Instance.new("Model")
 local foot=rig:FindFirstChild("Skid",true):Clone()
 foot.Parent=preview
 local lastSize=Vector3.zero
 local center=plot.DigSite.Position
 for i,spec in ipairs(specs) do
    local skin=mount(plot,preview,i,spec)
    local bit=skin.Head.Auger
    local size=skin.Frame.Size
    assert(size.X>lastSize.X and size.Y>lastSize.Y and size.Z>lastSize.Z)
    lastSize=size
    assert(skin.Frame.TextureID~="" and bit.TextureID~="")
    local lower=foot.Position+foot.CFrame.RightVector*(foot.Size.X/2)
    local edge=math.abs(lower.X-center.X)-math.abs(foot.CFrame.ZVector.X)*foot.Size.Z/2
    assert(edge>=75 and bit.Position.Y-bit.Size.Y/2>=0)
    local delta=bit.Position-center
    assert(math.abs(delta.X-math.sign(center.X)*spec.offset)<.001 and math.abs(delta.Z-math.sign(center.Z)*spec.offset)<.001)
    assert((bit.Position-skin.Head.Chuck.Position)*Vector3.new(1,0,1)==Vector3.zero)
    if i==8 then biggest=math.max(biggest,math.abs(delta.X),math.abs(delta.Z)) end
    preview.Parent=workspace
    for _,p in preview:GetDescendants() do
        if p:IsA("BasePart") then
            for _,o in workspace:GetPartsInPart(p) do
                if not o:IsDescendantOf(preview) and not o:IsDescendantOf(rig) and o.Name~="DigSite" and o.Name~="Soil" and o.Name~="Dune sand" then hit[o.Parent.Name.."."..o.Name]=p.Name end
            end
        end
    end
    preview.Parent=nil
    local pivot=skin.Head:GetPivot()
    skin.Head:PivotTo(pivot-Vector3.yAxis*256)
    assert((bit.Position-skin:GetAttribute("BitOrigin").Position+Vector3.yAxis*256).Magnitude<.01)
    total+=1
 end
 preview:Destroy()
end
assert(total==32 and biggest==0 and next(hit)==nil,game.HttpService:JSONEncode(hit))
return {checked=total,overlap=hit,error=biggest}
