-- Main map, Edit mode. Install after ApplyMineDigging.
assert(game.PlaceId==101836088541822 and not game:GetService("RunService"):IsRunning())
local parent=game.StarterPlayer.StarterPlayerScripts
local client=parent:FindFirstChild("MineFacets") or Instance.new("LocalScript")
assert(client:IsA("LocalScript"))
client.Name="MineFacets"
client.Source=[===[local run=game:GetService("RunService")
-- Client-side faceted skin. Terrain owns physics, mining, ore checks and save data.
local Players=game:GetService("Players")
local player=Players.LocalPlayer
local terrain=workspace.Terrain
local core=workspace:WaitForChild("Core52")
local scale=require(game.ReplicatedStorage:WaitForChild("MineScale"))
local V=Vector3.new
local flat=V(1,0,1)
local params=RaycastParams.new()
params.FilterType=Enum.RaycastFilterType.Include
params.FilterDescendantsInstances={terrain}
params.IgnoreWater=true
local colors={}
local slotColors,variants={},{}
for _,layer in scale.Palette do
 if not layer.liquid then colors[layer.material]=Color3.fromHex(layer.hex) end
end
local container=Instance.new("Folder")
container.Name="MineFacets"
container.Parent=workspace
local chunks={}
local gridBase=Vector3.zero
local version=0
-- Match DigServer's per-voxel removal, then keep only unshared rendered edges.
local boundary=Instance.new("BindableFunction")
boundary.Name="CutEdges"
boundary.OnInvoke=function(point,normal,soil,rock,whole,shovel,limit)
 local center=point-normal*1.8
 local axis=math.abs(normal.Y)>.85 and Vector3.zAxis or Vector3.yAxis
 local right=axis:Cross(normal).Unit
 local up=normal:Cross(right)
 local top=math.max(0,math.floor(-center.Y/4)*4)
 local edges={}
 local function toggle(a,b)
  local row=edges[a]
  if row and row[b] then row[b]=nil return end
  local reverse=edges[b]
  if reverse and reverse[a] then reverse[a]=nil return end
  if not row then row={} edges[a]=row end
  row[b]=true
 end
 for origin,chunk in chunks do
  if not chunk.faces or (not whole and (origin+V(16,16,16)-center).Magnitude>49) then continue end
  for cell,face in chunk.faces do
   if whole then
    if -cell.Y<top or -cell.Y>=top+64 then continue end
   else
    local delta=cell-center
    if limit and delta.Magnitude>limit then continue end
    if shovel and math.abs(delta:Dot(normal))>3.5 then continue end
    local radius=if face.soil then soil else rock
    local x,y=delta:Dot(right),delta:Dot(up)
    local side=math.max(-y,.5*y+math.abs(x)*.866025404)-radius*.83
    local cap=math.abs(delta:Dot(normal))-radius*.82
    local removed=1-math.clamp(.5+math.max(side,cap)/3,0,1)
    if shovel then
     if removed<=0 then continue end
    elseif math.round(face.amount*255)<=math.round(math.max(0,face.amount-removed)*255) then continue end
   end
   for i=1,#face,3 do
    local a,b,c=face[i],face[i+1],face[i+2]
    toggle(a,b) toggle(b,c) toggle(c,a)
   end
  end
 end
 local result={}
 for a,row in edges do
  for b in row do
   table.insert(result,a)
   table.insert(result,b)
  end
 end
 return result
end
boundary.Parent=container
-- Only return exposed faces belonging to damaged cells. Preserve the
-- triangle subdivision of each side so cracks follow the actual skin.
local surface=Instance.new("BindableFunction")
surface.Name="CrackSurface"
surface.OnInvoke=function(cells,versions)
 local result={}
 for i,cell in cells do
  local origin=V(math.floor((cell.X-gridBase.X)/32)*32+gridBase.X,
   math.floor(cell.Y/32)*32,math.floor((cell.Z-gridBase.Z)/32)*32+gridBase.Z)
  local chunk=chunks[origin]
  local face=chunk and chunk.faces and chunk.faces[cell]
  if face and versions[i]==chunk.version then
   result[#result+1]={i,{},chunk.version}
  elseif face then
   local sides={}
   for j,side in ipairs(face.sides) do
    local last=if j<#face.sides then face.sides[j+1][5]-1 else #face
    local data={side[1],side[2],side[3],side[4],side[6]}
    for k=side[5],last do data[#data+1]=face[k] end
    if #data>=8 then sides[#sides+1]=data end
   end
   result[#result+1]={i,sides,chunk.version}
  end
 end
 return result
end
surface.Parent=container
local function clear()
 for _,chunk in chunks do chunk.folder:Destroy() end
 table.clear(chunks)
end
script.Destroying:Connect(function() container:Destroy() end)
local function wedge(parent)
 local p=Instance.new("WedgePart")
 p.Name="Facet"
 p.Anchored=true
 p.CanCollide=false
 p.CanQuery=false
 p.CanTouch=false
 p.CastShadow=false
 p.Material=Enum.Material.Plastic
 p.Parent=parent
 return p
end
local function triangle(chunk,a,b,c,color)
 local ab,ac,bc=b-a,c-a,c-b
 if ab.Magnitude>ac.Magnitude and ab.Magnitude>bc.Magnitude then a,c=c,a
 elseif ac.Magnitude>bc.Magnitude then a,b=b,a end
 ab,ac,bc=b-a,c-a,c-b
 local cross=ac:Cross(ab)
 if cross.Magnitude<.02 then return end
 local face=chunk.currentFace
 local index=#face
 face[index+1],face[index+2],face[index+3]=a,b,c
 local right=cross.Unit
 local up=bc:Cross(right).Unit
 local back=bc.Unit
 local height=math.abs(ab:Dot(up))
 local first=chunk.used+1
 local l=chunk.parts[first] or wedge(chunk.folder)
 local r=chunk.parts[first+1] or wedge(chunk.folder)
 chunk.parts[first],chunk.parts[first+1]=l,r
 chunk.used+=2
 l.Size=V(.001,height,math.abs(ab:Dot(back)))
 r.Size=V(.001,height,math.abs(ac:Dot(back)))
 l.CFrame=CFrame.fromMatrix((a+b)/2,right,up,back)
 r.CFrame=CFrame.fromMatrix((a+c)/2,-right,up,-back)
 if chunk.variant then
  l.Material=chunk.base r.Material=chunk.base
  l.MaterialVariant=chunk.variant r.MaterialVariant=chunk.variant
 else
  l.MaterialVariant="" r.MaterialVariant=""
  l.Material=Enum.Material.Plastic r.Material=Enum.Material.Plastic
 end
 l.Color=color r.Color=color
end
local dirs={V(1,0,0),V(-1,0,0),V(0,1,0),V(0,-1,0),V(0,0,1),V(0,0,-1)}
local function tint(color,rng)
 local f=rng:NextNumber(-.105,.105)
 return color:Lerp(if f>0 then Color3.fromRGB(255,213,149) else Color3.fromRGB(56,28,30),math.abs(f))
end
-- Each 32-stud chunk reads one extra voxel on every side. Shared corners
-- have identical samples and projection, even across chunk boundaries.
local function rebuild(chunk,site,origin,detail)
 local region=Region3.new(origin-V(4,4,4),origin+V(36,36,36))
 local data=terrain:ReadVoxelChannels(region,4,{"SolidOccupancy","SolidMaterialIndex"})
 local density=data.SolidOccupancy
 local signature=buffer.create(2000)
 local i=0
 for x=1,10 do
  for y=1,10 do
   local row,slot=density[x][y],data.SolidMaterialIndex[x][y]
   for z=1,10 do
    buffer.writeu16(signature,i,math.round(row[z]*255)+slot[z]*256)
    i+=2
   end
  end
 end
 local key=buffer.tostring(signature)
 if key==chunk.key and chunk.detail==detail then return end
 -- Refresh stale terrain tiles after a saved shaft replaces the initial soil.
 -- Only touch an empty client cell, synchronously, once per cleared surface tile.
 if origin.Y==-32 and not chunk.refreshed and (origin.X-gridBase.X)%64==0 and (origin.Z-gridBase.Z)%64==0 then
  local empty=true
  for x=3,8 do
   for z=3,8 do
    if density[x][9][z]>0 then empty=false break end
   end
   if not empty then break end
  end
  if empty then
   local center=origin+V(18,30,18)
   local cell=Region3.new(center-V(2,2,2),center+V(2,2,2))
   local state=terrain:ReadVoxelChannels(cell,4,{"SolidOccupancy","LiquidOccupancy","SolidMaterialIndex"})
   if state.SolidOccupancy[1][1][1]==0 and state.LiquidOccupancy[1][1][1]==0 and state.SolidMaterialIndex[1][1][1]==0 then
    local cf,size=CFrame.new(center),V(4,4,4)
    terrain:FillBlock(cf,size,Enum.Material.Rock)
    terrain:FillBlock(cf,size,Enum.Material.Air)
    chunk.refreshed=true
   end
  end
 end
 chunk.detail=detail
 chunk.used=0
 chunk.faces={}
 version+=1
 chunk.version=version
 local corners, normals, grid={},{},{}
 local function corner(v)
  if corners[v] then return corners[v] end
  local pos=origin+(v-V(2,2,2))*4
  local normal=Vector3.zero
  for x=v.X-1,v.X do
   for y=v.Y-1,v.Y do
    for z=v.Z-1,v.Z do
     normal+=V(v.X-x-.5,v.Y-y-.5,v.Z-z-.5)*density[x][y][z]
    end
   end
  end
  local n=if normal.Magnitude>.001 then normal.Unit else Vector3.yAxis
  local hit=workspace:Raycast(pos+n*3.5,-n*7,params)
  local point
  if hit and hit.Normal:Dot(n)>.25 and (hit.Position-pos).Magnitude<2.9 then
   point=hit.Position+n*(if n.Y>.999 then .115 else .3)
  else
   point=pos+n*.22
  end
  if pos.Y==0 and n.Y>.999 then
   -- Tiny variations break up the flat surface without raising its edges.
   local rng=Random.new(pos.X*1009+pos.Z*9176)
   point+=V(rng:NextNumber(-.46,.46),rng:NextNumber(-.035,.035),rng:NextNumber(-.46,.46))
  end
  point=V(math.clamp(point.X,site.X-74.8,site.X+74.8),math.min(.13,point.Y),math.clamp(point.Z,site.Z-74.8,site.Z+74.8))
  grid[point]=v
  normals[point]=n
  corners[v]=point
  return point
 end
 -- Curved faces need extra samples where a single chord cuts through the ground.
 local midpoints={}
 local function project(p,n)
  if n.Magnitude<.01 then return p end
  n=n.Unit
  local hit=workspace:Raycast(p+n*2,-n*4,params)
  if not hit or hit.Normal:Dot(n)<.3 then return p end
  local shift=math.clamp((hit.Position-p):Dot(n)+.19,-.75,1.15)
  local q=p+n*shift
  return V(math.clamp(q.X,site.X-74.8,site.X+74.8),math.min(.13,q.Y),math.clamp(q.Z,site.Z-74.8,site.Z+74.8))
 end
 local function edge(a,b,m,color,rng)
  -- Both faces sharing this edge use the same subdivision, including at chunk seams.
  local u,v=grid[a],grid[b]
  local seam=(u.X==v.X and (u.X==2 or u.X==10)) or (u.Y==v.Y and (u.Y==2 or u.Y==10)) or (u.Z==v.Z and (u.Z==2 or u.Z==10))
  if not seam and math.min(a.Y,b.Y)<-.05 and (math.abs(a.Y-b.Y)>.55 or (a-b).Magnitude>4.8 or normals[a]:Dot(normals[b])<.86) then
   local row=midpoints[a]
   local half=row and row[b] or (midpoints[b] and midpoints[b][a])
   if not half then
    half=project((a+b)*.5,normals[a]+normals[b])
    if not row then row={} midpoints[a]=row end
    row[b]=half
   end
   triangle(chunk,a,half,m,tint(color,rng))
   triangle(chunk,half,b,m,tint(color,rng))
  else
   triangle(chunk,a,b,m,tint(color,rng))
  end
 end
 for x=2,9 do
  for y=2,9 do
   for z=2,9 do
    if density[x][y][z]<.25 then continue end
    local cell=V(x,y,z)
    local center=origin+(cell-V(1.5,1.5,1.5))*4
    if math.abs(center.X-site.X)>75 or math.abs(center.Z-site.Z)>75 then continue end
    for j,d in dirs do
     if density[x+d.X][y+d.Y][z+d.Z]>=.25 then continue end
     -- MineWall and the floor already close the plot. Never draw hidden faces behind them.
     local neighbor=center+d*4
     if math.abs(neighbor.X-site.X)>75 or math.abs(neighbor.Z-site.Z)>75 or neighbor.Y < -scale.Studs then continue end
     local start=cell+d:Max(Vector3.zero)
     local u=if d.X==0 then Vector3.xAxis else Vector3.yAxis
     local v=if d.Z==0 then Vector3.zAxis else Vector3.yAxis
     local a,b,c,e=corner(start),corner(start+u),corner(start+v),corner(start+u+v)
     local seed=center.X*1381+center.Z*197+center.Y*523+j*11
     local rng=Random.new(seed)
     local depth=-center.Y
     local palette=scale.Palette
     local layer=if depth<scale.Layers[1].bottom then palette.Soil elseif depth<scale.MantleSplit then palette.Upper elseif depth<scale.Layers[2].bottom then palette.Lower else palette.Iron
     local slot=data.SolidMaterialIndex[x][y][z]
     if not slotColors[slot] then
      local base,name=terrain:GetMaterialSlot(slot)
      if name and name:match("^DTC_Simple14_") then
       variants[slot]={base,name}
       slotColors[slot]=Color3.new(1,1,1)
      else
       slotColors[slot]=colors[base]
      end
     end
     local variant=variants[slot]
     chunk.base=variant and variant[1]
     chunk.variant=variant and variant[2]
     local color=slotColors[slot] or Color3.fromHex(layer.hex)
     local face=chunk.faces[center]
     if not face then
      face={soil=terrain:GetMaterialSlot(slot)==palette.Soil.material,amount=density[x][y][z],sides={}}
      chunk.faces[center]=face
     end
     face.sides[#face.sides+1]={a,b,e,c,#face+1,d}
     chunk.currentFace=face
     if detail and (math.min(a.Y,b.Y,c.Y,e.Y)<-.05 or math.max((a-e).Magnitude,(b-c).Magnitude)>6.6) then
      local m=project((a+b+c+e)*.25,normals[a]+normals[b]+normals[c]+normals[e])
      edge(a,b,m,color,rng)
      edge(b,e,m,color,rng)
      edge(e,c,m,color,rng)
      edge(c,a,m,color,rng)
     elseif (a-e).Magnitude+rng:NextNumber(-.9,.9)<(b-c).Magnitude then
      triangle(chunk,a,b,e,tint(color,rng))
      triangle(chunk,a,e,c,tint(color,rng))
     else
      triangle(chunk,a,b,c,tint(color,rng))
      triangle(chunk,b,e,c,tint(color,rng))
     end
    end
   end
  end
 end
 for k=#chunk.parts,chunk.used+1,-1 do chunk.parts[k]:Destroy() chunk.parts[k]=nil end
 chunk.key=key
end
local active
local function update()
 local id=player:GetAttribute("Site")
 local plot=id and core:FindFirstChild(id)
 local pad=plot and plot:FindFirstChild("DigSite")
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 if not root or not pad or not player:GetAttribute("MineReady") then
  if active then clear() active=nil end
  return
 end
 if active~=id then clear() active=id end
 local site=pad.Position*flat
 local base=V(math.round(site.X/4)*4-80,0,math.round(site.Z/4)*4-80)
 gridBase=base
 local pos=root.Position
 local depth=math.clamp(-pos.Y,0,scale.Studs)
 local first=math.max(0,math.floor((depth-48)/32))
 local last=math.min(math.ceil(scale.Studs/32)-1,math.floor((depth+48)/32))
 local wanted,queue={},{}
 local now=os.clock()
 for level=first,last do
  for ix=0,4 do
   for iz=0,4 do
    local origin=base+V(ix,-level-1,iz)*32
    local middle=origin+V(16,16,16)
    local distance=(pos-middle).Magnitude
    if level==0 or distance<49 then
     wanted[origin]=true
     local chunk=chunks[origin]
     if not chunk then
      chunk={parts={},used=0,folder=Instance.new("Folder"),next=0}
      chunk.folder.Name="Surface"
      chunk.folder.Parent=container
      chunks[origin]=chunk
     end
     if chunk.next<=now then table.insert(queue,{chunk,origin,distance}) end
    end
   end
  end
 end
 for origin,chunk in chunks do
  if not wanted[origin] then chunk.folder:Destroy() chunks[origin]=nil end
 end
 table.sort(queue,function(a,b) return a[3]<b[3] end)
 local start=os.clock()
 for _,entry in queue do
  if active~=player:GetAttribute("Site") then break end
  local chunk,origin,distance=entry[1],entry[2],entry[3]
  local detail=distance<(if chunk.detail then 42 else 35)
  rebuild(chunk,site,origin,detail)
  chunk.next=os.clock()+(if distance<=44 then .095 else .75)
  if os.clock()-start>.003 then
   run.Heartbeat:Wait()
   start=os.clock()
  end
 end
end
while task.wait(.055) do update() end]===]
client.Enabled=true
client.Parent=parent
game:GetService("ChangeHistoryService"):SetWaypoint("Render faceted terrain on the active mine")
