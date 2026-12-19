-- Draw the creases of excavated cavities, never individual voxel grids.
local player=game.Players.LocalPlayer
local terrain=workspace.Terrain
local view=script.Parent:WaitForChild("IronDepthView")
local scale=require(game.ReplicatedStorage:WaitForChild("MineScale"))
local V=Vector3.new
local axes={Vector3.xAxis,Vector3.yAxis,Vector3.zAxis}
local pool={}
local used=0
local gui=Instance.new("ScreenGui")
gui.Name="IronCutContours"
gui.IgnoreGuiInset=true
gui.ResetOnSpawn=false
gui.DisplayOrder=-100
gui.Parent=player:WaitForChild("PlayerGui")
local segments={}
local normals={-axes[1],axes[1],-axes[2],axes[2],-axes[3],axes[3]}
local function render()
 used=0
 local cam=workspace.CurrentCamera
 if cam and view:GetAttribute("Immersed") then
  local vp=cam.ViewportSize
  local focal=vp.Y*.5/math.tan(math.rad(cam.FieldOfView*.5))
  local cf=cam.CFrame
  for _,seg in segments do
   -- Each ridge belongs to whole face contours. Keep silhouettes bright.
   local eye=cf.Position-seg[1]
   local crease=seg[5] and ((eye:Dot(seg[4])>0)==(eye:Dot(seg[5])>0))

   local a,b=cf:PointToObjectSpace(seg[1]),cf:PointToObjectSpace(seg[2])
   if a.Z>=-1 and b.Z>=-1 then continue end
   if a.Z>=-1 then a=a:Lerp(b,(-1-a.Z)/(b.Z-a.Z)) end
   if b.Z>=-1 then b=b:Lerp(a,(-1-b.Z)/(a.Z-b.Z)) end
   local p=vp*.5+Vector2.new(a.X,-a.Y)*(-focal/a.Z)
   local q=vp*.5+Vector2.new(b.X,-b.Y)*(-focal/b.Z)
   if math.max(p.X,q.X)<0 or math.min(p.X,q.X)>vp.X or math.max(p.Y,q.Y)<0 or math.min(p.Y,q.Y)>vp.Y then continue end
   -- Clip near-camera lines before sizing UI, keeping shared endpoints intact.
   local step=q-p
   local lo,hi=0,1
   if step.X~=0 then
    local x1,x2=(-3-p.X)/step.X,(vp.X+3-p.X)/step.X
    lo,hi=math.max(lo,math.min(x1,x2)),math.min(hi,math.max(x1,x2))
   end
   if step.Y~=0 then
    local y1,y2=(-3-p.Y)/step.Y,(vp.Y+3-p.Y)/step.Y
    lo,hi=math.max(lo,math.min(y1,y2)),math.min(hi,math.max(y1,y2))
   end
   if hi<lo then continue end
   p,q=p+step*lo,p+step*hi
   local delta=q-p
   local len=delta.Magnitude
   if len<.001 then continue end
   used+=1
   local line=pool[used]
   if not line then
    line=Instance.new("Frame")
    line.Name="Rim"
    line.AnchorPoint=Vector2.new(.5,.5)
    line.BorderSizePixel=0
    line.BackgroundColor3=Color3.fromRGB(255,225,142)
    line.Parent=gui
    pool[used]=line
   end
   local mid=(p+q)*.5
   line.Position=UDim2.fromOffset(mid.X,mid.Y)
   line.Rotation=math.deg(math.atan2(delta.Y,delta.X))
   line.Size=UDim2.fromOffset(len+2,if crease or a.Z< -75 then 1 else 2)
   line.BackgroundTransparency=if crease then math.clamp(.51+seg[3]*.004,.51,.81) else math.clamp(.14+seg[3]*.005,.14,.52)
   line.Visible=true
  end
 end
 for i=used+1,#pool do pool[i].Visible=false end
end
local run=game:GetService("RunService")
run:BindToRenderStep("IronCutProjection",Enum.RenderPriority.Camera.Value+3,render)
local function trace(pos,center,cam)
 local origin=center+V(-20,math.floor(pos.Y/4)-16,-20)
 local data=terrain:ReadVoxelChannels(Region3.new(origin*4,(origin+V(40,33,40))*4),4,{"LiquidOccupancy","SolidOccupancy"})
 local water,solid=data.LiquidOccupancy,data.SolidOccupancy
 local edges={{},{},{}}
 local function edge(p,axis,normal)
  local list=edges[axis]
  local mask=bit32.bxor(list[p] or 0,bit32.lshift(1,normal-1))
  list[p]=if mask==0 then nil else mask
 end
 local function face(p,i,sign)
  local j,k=i%3+1,(i+1)%3+1
  local n=2*i-(if sign<0 then 1 else 0)
  edge(p,j,n) edge(p+axes[k],j,n)
  edge(p,k,n) edge(p+axes[j],k,n)
 end
 for y=2,32 do
  local d=-(origin.Y+y-.5)*4
  if d<scale.Layers[2].bottom-scale.BlendWidth or d>=scale.Layers[3].bottom+scale.BlendWidth then continue end
  for x=2,39 do
   local row=water[x][y]
   local rock=solid[x][y]
   local left,right=water[x-1][y],water[x+1][y]
   local below,above=water[x][y-1],water[x][y+1]
   for z=2,39 do
    if row[z]>.1 or rock[z]>.1 then continue end
    local p=origin+V(x-1,y-1,z-1)
    if left[z]>.1 then face(p,1,-1) end
    if right[z]>.1 then face(p+axes[1],1,1) end
    if below[z]>.1 then face(p,2,-1) end
    if above[z]>.1 then face(p+axes[2],2,1) end
    if row[z-1]>.1 then face(p,3,-1) end
    if row[z+1]>.1 then face(p+axes[3],3,1) end
   end
  end
 end
 table.clear(segments)
 for i,list in edges do
  local axis=axes[i]
  for p,n in list do
   if list[p-axis]==n then continue end
   local q=p+axis
   while list[q]==n do q+=axis end
   local a,b=p*4,q*4
   local dist=((a+b)*.5-pos).Magnitude
   local first,second
   for k=1,6 do
    if bit32.btest(n,bit32.lshift(1,k-1)) then
     if first then second=normals[k] break end
     first=normals[k]
    end
   end
   table.insert(segments,{a,b,dist,first,second})
  end
 end
end
local function refresh()
 table.clear(segments)
 local ch=player.Character
 local root=ch and ch:FindFirstChild("HumanoidRootPart")
 local cam=workspace.CurrentCamera
 if root and cam and view:GetAttribute("Immersed") then
  local core=workspace:FindFirstChild("Core52")
  local site=core and core:FindFirstChild(player:GetAttribute("Site") or "")
  local d=site and site:FindFirstChild("DigSite")
  if d then trace(root.Position,V(math.round(d.Position.X/4),0,math.round(d.Position.Z/4)),cam) end
 end
end
script.Destroying:Connect(function() run:UnbindFromRenderStep("IronCutProjection") gui:Destroy() end)
view:GetAttributeChangedSignal("Immersed"):Connect(refresh)
while true do
 refresh()
 task.wait(if #segments>0 then .24 else .35)
end
