-- Run in Edit with ServerStorage.DTC_ExcavatorsXL. Static scale models only.
assert(game.PlaceId==101836088541822 and not game.RunService:IsRunning())
local core=workspace.Core52
local previous=core:FindFirstChild("RigGallery")
assert(not previous or previous:GetAttribute("DTCGallery")==true)
local mount=require(game.ServerStorage.RigAssembly:Clone())
local original=core.PlotD.VerticalExcavator1:FindFirstChild("Skid",true)
local fresh=game.ReplicatedStorage.ToolCatalog:Clone()
local rigs=require(fresh).rigs
fresh:Destroy()
assert(#rigs==8)
local gallery=Instance.new("Model")
gallery.Name="RigGallery"
gallery:SetAttribute("DTCGallery",true)
local V=Vector3.new
local function block(parent,name,pos,size,hex)
 local p=Instance.new("Part")
 p.Name=name
 p.Anchored=true
 p.CanTouch=false
 p.CastShadow=false
 p.Material=Enum.Material.Metal
 p.Color=Color3.fromHex(hex)
 p.Size=size
 p.CFrame=CFrame.new(pos)
 p.Parent=parent
 return p
end
local params=OverlapParams.new()
params.FilterType=Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances=previous and {previous} or {}
local ground=core.Ridge.CanyonFloor.South
local y=ground.Position.Y+ground.Size.Y/2
local top=y+10
local z=355
local count=0
for i,spec in ipairs(rigs) do
 local x=345-30*i
 local exhibit=Instance.new("Model")
 exhibit.Name=string.format("Rig%02d",i)
 exhibit:SetAttribute("Stage",i)
 exhibit:SetAttribute("BoreWidth",spec.width)
 exhibit.Parent=gallery
 local key=spec.variant
 exhibit:SetAttribute("Variant",key)
 local rig=Instance.new("Model")
 rig.Name="Display"
 local foot=original:Clone()
 foot.Parent=rig
 rig.PrimaryPart=foot
 mount(core.PlotD,rig,i,spec)
 local _,size=rig:GetBoundingBox()
 rig:ScaleTo(math.min(24/size.X,10.5/size.Y,5.8/size.Z))
 local cf,scaled=rig:GetBoundingBox()
 rig:PivotTo(CFrame.new(x,top+scaled.Y/2,z)*cf:Inverse()*rig:GetPivot())
 for _,part in rig:GetDescendants() do
  assert(not part:IsA("LuaSourceContainer") and not part:IsA("ProximityPrompt"))
  if part:IsA("BasePart") then
   part.Anchored=true
   part.CanCollide=part:IsA("MeshPart")
   part.CanTouch=false
   part.CastShadow=false
   if part:IsA("MeshPart") then count+=1 end
  end
 end
 rig.Parent=exhibit
 local accent=if i==8 then "53E6CF" else "F8B754"
 for _,side in {-1,1} do
  block(exhibit,"Column",V(x+side*10,y+3.75,z),V(1.2,7.5,1.45),"3C454D")
  block(exhibit,"Foot",V(x+side*10,y+.36,z),V(2.4,.72,2.65),"865638")
 end
 block(exhibit,"Deck",V(x,top-.24,z),V(26,.48,6),"9F7453")
 local sign=block(exhibit,"Fascia",V(x,top-1.52,z),V(25.8,2.08,5.9),"202E39")
 local span=spec.width*.155
 block(exhibit,"WidthGauge",V(x,top-.55,z-2.99),V(span,.13,.1),accent)
 for _,face in {Enum.NormalId.Front,Enum.NormalId.Back} do
  local ui=Instance.new("SurfaceGui")
  ui.Face=face
  ui.LightInfluence=0
  ui.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud
  ui.PixelsPerStud=32
  ui.Parent=sign
  local title=Instance.new("TextLabel")
  title.BackgroundTransparency=1
  title.Size=UDim2.fromScale(1,.9)
  title.Position=UDim2.fromScale(0,.08)
  title.Font=Enum.Font.GothamBold
  title.TextColor3=Color3.fromHex(accent)
  title.TextScaled=true
  title.Text=string.format("LV.%02d    %s    %d × %d",i,key:gsub("_"," "):upper(),spec.width,spec.width)
  title.Parent=ui
 end
 local cf,size=exhibit:GetBoundingBox()
 assert(math.abs(cf.Position.X-x)+size.X/2<14 and cf.Position.Z-size.Z/2>351)
 for _,hit in workspace:GetPartBoundsInBox(CFrame.new(x,y+11,z),V(28,21.9,6.6),params) do
  assert(hit==ground,"Blocked by "..hit:GetFullName())
 end
end
assert(count>=72)
if previous then previous:Destroy() end
gallery.Parent=core
game.ChangeHistoryService:SetWaypoint("Eight rig comparison displays outside Plot D")
return {stages=#gallery:GetChildren(),meshes=count}
