assert(game.PlaceId==85006610134536 and game.GameId==10786765218 and not game.RunService:IsRunning())
local w=workspace.Aurum
local V=Vector3.new
local scripts=game.StarterPlayer.StarterPlayerScripts
local editor=game:GetService("ScriptEditorService")
local terrain=workspace.Terrain
local http=game.HttpService
local function dry(x,z)
 return (math.abs(x)==85 and z==-141) or (math.abs(x)==156 and z==-80)
end
local src=scripts.SwimExit.Source
local old=assert(src:match("%[=%[(.-)%]=%]"))
local pools=http:JSONDecode(old)
local wet={}
local moves={}
for _,p in w.Terraces:GetDescendants() do
 if p:IsA("MeshPart") and p.Name=="Bench" then
 local x,z=p.Position.X,p.Position.Z
 local dx=math.sign(x)
 local offset=math.abs(x)>125 and math.abs(z+60)<.1 and V(0,0,-3.8) or math.abs(math.abs(x)-47.14)<.15 and math.abs(z-34)<.1 and V(dx*3.6,0,2.2)
 if offset then
  local n=0
  for _,g in {w.Collisions,w.LobbySolids14} do
   for _,b in g:GetChildren() do
    if (b.Name=="Block" or b.Name=="Backrest") and (b.Position-p.Position).Magnitude<2 and b.Size.X>7.6 and b.Size.X<8.1 then
     moves[b]=offset n+=1
    end
   end
  end
  assert(n==3,n)
  moves[p]=offset
 end
 end
end
local guard=workspace:FindFirstChild("RailExclusion") or Instance.new("Part")
guard.Name="RailExclusion" guard.Anchored=true guard.Transparency=1 guard.CastShadow=false guard.CanTouch=false
guard.Size=V(402,300,41) guard.Position=V(0,174,-169) guard.CanCollide=true guard.Parent=workspace
local folder=w:FindFirstChild("PlantGuards") or Instance.new("Folder")
folder.Name="PlantGuards" folder.Parent=w
local function block(name,pos,size,shape)
 local p=Instance.new("Part")
 p.Name=name p.Anchored=true p.CanTouch=false p.CastShadow=false p.Transparency=1
 p.Shape=shape p.Size=size p.CFrame=CFrame.new(pos)*CFrame.Angles(0,0,math.pi/2) p.Parent=folder
end
if #folder:GetChildren()==0 then
 local seen={}
 for _,p in w.Botanical:GetDescendants() do
  if p:IsA("MeshPart") and (p.Name:match("^Floral") or p.Name=="Bush" or p.Name=="Rosette" or p.Name=="Tall") and p.Size.Magnitude<13 then
   local a=p.Position
   local key=math.round(a.X).."/"..math.round(a.Z)
   if not seen[key] and a.Y<6 then
    seen[key]=true
    local h=math.max(1.6,a.Y+p.Size.Y*.43)
    local width=math.clamp(math.min(p.Size.X,p.Size.Z)*.77,1.4,4)
    block("Flower",V(a.X,h/2,a.Z),V(h,width,width),Enum.PartType.Cylinder)
   end
  end
 end
 for _,m in w.Palms:GetChildren() do
  local p=m:FindFirstChildOfClass("MeshPart")
  if p and m.PrimaryPart then
   local base=m:GetPivot().Position
   local height=p.Size.Y
   block("Trunk",base+V(0,height*.38,0),V(height*.76,1.7,1.7),Enum.PartType.Cylinder)
   if math.abs(base.X)>140 or base.Z< -110 or base.Z>149 then
    local r=math.min(p.Size.X,p.Size.Z)*.61
    block("Crown",p.Position+V(0,height*.31,0),V(height*.29,r,r),Enum.PartType.Cylinder)
   end
  end
 end
end
for p,v in moves do p.CFrame+=v end
for _,a in pools do
 local x,z,rx,rz=table.unpack(a)
 if dry(x,z) then
  local dryBase=w.RockHulls.DryFooting:Clone()
  dryBase.Size=V(rx*2+1,14,rz*2+1)
  dryBase.Position=V(x,-6.32,z)
  dryBase.Name="GardenFooting" dryBase.Parent=w.RockHulls
  local reg=Region3.new(V(x-rx-4,-20,z-rz-4),V(x+rx+4,8,z+rz+4)):ExpandToGrid(4)
  local materials,occ=terrain:ReadVoxels(reg,4)
  for i,row in ipairs(materials) do for j,col in ipairs(row) do for k,mat in ipairs(col) do
   if mat==Enum.Material.Water then col[k]=Enum.Material.Air occ[i][j][k]=0 end
  end end end
  terrain:WriteVoxels(reg,4,materials,occ)
 else table.insert(wet,a) end
end
if #wet<#pools then editor:UpdateSourceAsync(scripts.SwimExit,function() return (src:gsub("%[=%[.-%]=%]","[=["..http:JSONEncode(wet).."]=]",1)) end) end
local cam=scripts:FindFirstChild("LobbyCameraGuard") or Instance.new("LocalScript")
cam.Name="LobbyCameraGuard" cam.Parent=scripts
editor:UpdateSourceAsync(cam,function() return [====[
local run=game:GetService("RunService")
local player=game.Players.LocalPlayer
local params=RaycastParams.new()
params.FilterType=Enum.RaycastFilterType.Include
params.IgnoreWater=true
params.RespectCanCollide=true
local lobby=workspace:WaitForChild("Aurum")
local water=workspace:WaitForChild("AurumFlow")
params.FilterDescendantsInstances={lobby,water,workspace.Terrain}
local previous,raw,adjusted
local priority=Enum.RenderPriority.Camera.Value
run:BindToRenderStep("LobbyRestoreZoom",priority-1,function()
 local c=workspace.CurrentCamera
 if c and c==previous and c.CameraType==Enum.CameraType.Custom and c.CFrame==adjusted then c.CFrame=raw end
 previous=nil
end)
run:BindToRenderStep("LobbyWallGuard",priority+3,function()
 local c=workspace.CurrentCamera
 local ch=player.Character
 local head=ch and ch:FindFirstChild("Head")
 if not c or c.CameraType~=Enum.CameraType.Custom or not head or not c.CameraSubject or not c.CameraSubject:IsDescendantOf(ch) then return end
 local cf=c.CFrame
 if (cf.Position-c.Focus.Position).Magnitude<.85 then return end
 local start=head.Position
 local delta=cf.Position-start
 if delta.Magnitude<.1 or delta.Magnitude>140 then return end
 local near=math.abs(c.NearPlaneZ)
 local radius=math.clamp(near*math.sqrt(1+(math.tan(math.rad(c.FieldOfView/2))*c.ViewportSize.Magnitude/math.max(1,c.ViewportSize.Y))^2)+.13,.6,1.5)
 local hit=workspace:Spherecast(start,radius,delta,params)
 local ray=workspace:Raycast(start,delta,params)
 local len=delta.Magnitude
 if hit then len=math.min(len,hit.Distance-.08) end
 if ray then len=math.min(len,ray.Distance-radius) end
 if len<delta.Magnitude then
  previous=c raw=cf
  c.CFrame=CFrame.new(start+delta.Unit*math.max(0,len))*cf.Rotation
  adjusted=c.CFrame
 end
end)

]====] end)
return {plants=#folder:GetChildren(),wet=#wet,cam=#cam.Source}
