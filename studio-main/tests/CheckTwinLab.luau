-- Non-destructive, edit mode. Check an isolated copy of each display for a full cycle.
assert(game.PlaceId==101836088541822 and not game:GetService("RunService"):IsRunning())
local pose=require(game.StarterPlayer.StarterPlayerScripts.TwinLab.Motion)
local t={}
for _,id in {"PlotA","PlotB","PlotC","PlotD"} do
 local shop=workspace.Core52[id]["Upgrade Shop"]
 local lab=shop.TwinLab:Clone()
 local B=lab:GetPivot()
 local floor=100 local gap=100 local clearance=100
 local bad=0
 for _,p in lab:GetDescendants() do
  if p:IsA("BasePart") and not p.Anchored then bad+=1 end
 end
 for i=0,180 do
  pose(lab,i*.05)
  local z1,z2=-100,100
  for j=1,2 do
   for _,p in lab["Boot"..j]:GetChildren() do
    local c=B:ToObjectSpace(p.CFrame)
    local a=(c.XVector:Abs()*p.Size.X+c.YVector:Abs()*p.Size.Y+c.ZVector:Abs()*p.Size.Z)*.5
    floor=math.min(floor,c.Y-a.Y-.293)
    if j==1 then z1=math.max(z1,c.Z+a.Z) else z2=math.min(z2,c.Z-a.Z) end
   end
  end
  gap=math.min(gap,z2-z1)
  for _,p in lab.Cog:GetChildren() do
   if p.Name=="Tooth" then
    local c=B:ToObjectSpace(p.CFrame)
    local a=(c.XVector:Abs()*p.Size.X+c.YVector:Abs()*p.Size.Y+c.ZVector:Abs()*p.Size.Z)*.5
    clearance=math.min(clearance,c.Y-a.Y-5.84)
   end
  end
 end
 assert(floor>0 and gap>0 and clearance>0 and bad==0, id.." clearance or anchoring failed")
 table.insert(t,string.format("%s boot clearance %.4f lane gap %.4f sign clearance %.4f loose %d",id,floor,gap,clearance,bad))
 lab:Destroy()
end
return table.concat(t," / ")
