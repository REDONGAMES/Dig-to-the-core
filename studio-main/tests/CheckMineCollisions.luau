-- Run in Studio Edit or on the Play server. Ignore the movable gate arms and characters.
local function checkPaths()
local a=workspace.Core52 local V=Vector3.new local t={} local r=RaycastParams.new() r.RespectCanCollide=true
local paths=0
local function path(name,start,delta)
 paths+=1
 local hit=workspace:Blockcast(CFrame.new(start),V(3,4,3),delta,r)
 if hit then table.insert(t,name.." "..hit.Instance:GetFullName().." "..math.round(hit.Distance)) end
end
local ignore={}

for _,p in a:GetChildren() do
 if p.Name:match("^Plot[A-D]$") then table.insert(ignore,p.Arm) end
end
for _,pl in game.Players:GetPlayers() do if pl.Character then table.insert(ignore,pl.Character) end end r.FilterType=Enum.RaycastFilterType.Exclude r.FilterDescendantsInstances=ignore
for _,p in a:GetChildren() do
 if p.Name:match("^Plot[A-D]$") then
  local dir=(p.DigSite.Position*V(1,0,1)).Unit
  local mid=dir*(109*math.sqrt(2))+V(0,3.7,0)
  path(p.Name,mid-dir*15,dir*37)
 elseif p.Name:match("^Route%d$") then
  for _,b in p:GetChildren() do if b.Name:match("^Belt") then
   local pos=b.Position local dir=V(math.round(pos.X/220),0,math.round(pos.Z/220))
   local xy=pos*V(1,0,1)-dir*pos:Dot(dir)
   path(p.Name..b.Name,xy+dir*285+V(0,4,0),dir*61)
  end end
 end
end
assert(paths==12 and #t==0,table.concat(t,", "))
return paths
end
local function checkProps()
local a=workspace.Core52 local V=Vector3.new local t={} local r=RaycastParams.new() r.RespectCanCollide=true r.FilterType=Enum.RaycastFilterType.Include
local n,m=0,0
for _,p in a:GetDescendants() do if p:IsA("BasePart") and (p.Name:match("^R%d%d[A-C]$") or p.Name=="Auger" and p.Transparency<1 and p:FindFirstAncestor("VerticalExcavator1") or p.Name=="Trunk collider" or p.Parent==a.SolidScenery or p.Name=="Fence collider" or p.Name=="Shop footprint" or p.Name=="Cabinet collider") then
 r.FilterDescendantsInstances={p}
 local key=p.Name:match("^R%d%d") and "Relic" or p.Name
 local hit=false
 if key=="TunnelRock" then
  for _,x in {40,50,65,76} do
   local start=p.CFrame:PointToWorldSpace(V(x,0,65))
   local h=workspace:Raycast(V(start.X,5,start.Z),-p.CFrame.LookVector*42,r)
   if h then hit=true break end
  end
 else
  local v=V(0,math.max(p.Size.Magnitude,10),0)
  hit=workspace:Blockcast(CFrame.new(p.Position+v),V(2.4,3,2.4),-v*2,r)
 end
 n+=1
 if not hit then m+=1 t[key]=(t[key] or 0)+1 end
end end assert(m==0,game.HttpService:JSONEncode(t))
assert(n>=494,"Some mine assets or collision guards are missing")
return n
end
return {paths=checkPaths(),props=checkProps()}
