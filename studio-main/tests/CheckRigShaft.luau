-- Verify the installed moving assembly, including the client-side shaft endpoints.
assert(game.PlaceId==101836088541822 and not game.RunService:IsRunning())
local d=game.ServerScriptService.DigServer.Source
local c=game.StarterPlayer.StarterPlayerScripts.DigClient.Source
local start=assert(d:find("head=skin.Head",1,true))
local align=d:sub(start,assert(d:find("local cf,size=head:GetBoundingBox()",start,true))-1)
local startDraw=assert(c:find("local function draw(at)",1,true))
local draw=c:sub(startDraw,assert(c:find("while rig.Parent do",startDraw,true))-1)
local updateStart=assert(c:find("        if not moving and goal==depth",1,true))
local advance=c:sub(updateStart,assert(c:find("        draw(depth)",updateStart,true))+#"        draw(depth)"-1)
local chair=c:match("local seats=(%b{})") or "{}"
local test=assert(loadstring([==[
local skin,model,seat,spec=...
local V=Vector3.new
local head
local fixed=skin:GetAttribute("ChuckOrigin")
]==]..align..[==[
local bit,chuck=head.Auger,head.Chuck
local angle,segment=.32,512
local pipes={}
]==]..draw..[==[
local depth
local rig={GetAttribute=function(_,key) assert(key=="StepTime") return spec.stepTime end}
for _,frame in {{0,false},{0,true},{4,true},{8,true},{8,false},{8,false},{12,true},{20,false},{spec.maxDepth,false},{0,false}} do
 local goal,moving=frame[1],frame[2]
 local dt=1/60
 local lastAngle=angle
]==]..advance..[==[
 assert(depth==goal,"lag after cut")
 assert((lastAngle~=angle)==moving,"rotation state")
 local hull=head.CutterHull
 assert(math.abs(hull.Position.Y-hull.Size.X*.5+goal-.05)<.012,"lag at tip")
end
assert(head:FindFirstChild("DriveSleeve") and head:FindFirstChild("DriveRing"),"missing drive")
local joint=segment-seat[1]-seat[2]
local cases=0
for _,d in {0,4,joint,joint-.1,joint+.2,511,512,513,1024,20000,4,0} do
 draw(d)
 local hull=head.CutterHull
 local tip=hull.Position.Y-hull.Size.X*.5
 assert(math.abs(tip+d-.05)<.012,"hull at "..d)
 local low=math.huge
 for _,p in head:GetDescendants() do
  if not p:IsA("BasePart") or p.Transparency>=1 then continue end
  local cf,size=p.CFrame,p.Size
  local height=math.abs(cf.RightVector.Y)*size.X+math.abs(cf.UpVector.Y)*size.Y+math.abs(cf.LookVector.Y)*size.Z
  low=math.min(low,cf.Y-height*.5)
 end
 assert(math.abs(low-tip)<.012,"visible tip "..low.." vs hull "..tip)
 local upper=if seat then seat[1] else chuck.Size.Y*.48
 local target=if seat then chuck.Position.Y-seat[2] else chuck.Position.Y+upper
 local fixedY=fixed.Y+upper
 if #pipes==0 then
  assert(target>=fixedY-.01 and low<=fixedY+.01,"retracted gap")
 else
  local seam=fixedY
  for _,p in pipes do
   local y=p.Position.Y
   assert(p.Parent==skin and math.abs(p.Position.X-chuck.Position.X)<.01 and math.abs(p.Position.Z-chuck.Position.Z)<.01,"off axis")
   assert(y+p.Size.X/2>=seam-.01,"gap between pipes")
   seam=y-p.Size.X/2
  end
  assert(math.abs(seam-target)<.25,"chuck gap")
 end
 cases+=1
end
return cases
]==]))
local plot=Instance.new("Model")
local site=Instance.new("Part",plot)
site.Name="DigSite"

local model=Instance.new("Model",plot)
local foot=Instance.new("Part",model)
foot.Name="Skid"
local specs=require(game.ReplicatedStorage.ToolCatalog:Clone()).rigs
local assemble=require(game.ServerStorage.RigAssembly:Clone())
local checked=0
local seats=assert(loadstring("return "..chair))()
local rows={}
for _,name in {"PlotA","PlotB","PlotC","PlotD"} do
site.Position=workspace.Core52[name].DigSite.Position
for i,spec in ipairs(specs) do
 local skin=assemble(plot,model,i,spec)
 local ok,res=pcall(test,skin,model,seats[i],spec)
 assert(ok,"Tier "..i.." "..tostring(res))
 checked+=res
 local axis=skin.Head.CutterHull.Position
 local delta=axis-site.Position
 local center=site.Position
 assert(math.abs(delta.X-math.sign(center.X)*spec.offset)<.01 and math.abs(delta.Z-math.sign(center.Z)*spec.offset)<.01)
 local half=spec.width*.5
 local margin=75-spec.offset-half
 local radius=skin.Head.CutterHull.Size.Y*.5
 if name=="PlotA" then table.insert(rows,{i,delta.X,delta.Z,margin,math.round(100*(half-radius))/100,axis.Y-skin.Head.CutterHull.Size.X*.5}) end
end
end
plot:Destroy()
return game.HttpService:JSONEncode({checked,rows})
