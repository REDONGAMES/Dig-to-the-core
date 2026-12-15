-- Run after ApplyLobbyLandscaping in the lobby Edit model.
assert(game.PlaceId==85006610134536 and not game:GetService("RunService"):IsRunning())
local a=workspace.Aurum
local g=a.LobbyLandscaping
if g:GetAttribute("BordersTrimmed") then return "Already installed" end
local V=Vector3.new
local adjustments={}
local function patch(x,z,cx,cz,rx,rz)
 for _,p in g:GetChildren() do
  if p.Name=="Lawn" and (p.Position-V(x,.13,z)).Magnitude<.05 then
   adjustments[p]={V(cx,.13,cz),V(rx*2,p.Mesh.Scale.Y,rz*2)}
   return
  end
 end
 error("Missing lawn at "..x..","..z)
end
for _,s in {-1,1} do
 patch(s*22.6,85,s*20.6,84.5,3.4,7.1)
 patch(s*72,51,s*68,49,6,3.7)
 patch(s*49,145,s*52,145,19,9)
 patch(s*57,125,s*58,124,13,6)
 patch(s*20,64,s*19.2,64,4.1,8)
 patch(s*56,43,s*55,43,15,5)
 patch(s*16.9,74,s*17.1,73,3.4,18.5)
end
patch(-62,84,-64,84,4,6)
patch(-68,87,-67.5,87,6.8,9)
patch(-72,76,-69,77,6,3)
patch(-143,46,-144,48,8,11)
patch(117,48,119,47,10,4)
patch(131,59,133,59,13,9)
patch(135,71,136,70,12,8)
patch(109,133,107,134,11,6)
for _,x in {66,90,128,152} do patch(x,92,x,90.4,4.2,3.4) end
local n=0
for p,spec in adjustments do
 p.Position=spec[1]
 p.Mesh.Scale=spec[2]
 n+=1
end
for _,p in g:GetChildren() do
 if not p:IsA("MeshPart") or p.Transparency~=0 then continue end
 local v=p.Position
 if (Vector2.new(v.X,v.Z)-Vector2.new(-62,85)).Magnitude<2 then p.Position+=V(-1.6,0,0) end
 if (Vector2.new(math.abs(v.X),v.Z)-Vector2.new(21,89)).Magnitude<2 then p.Position+=V(-.6*math.sign(v.X),0,-.65) end
end
local function flat(v) return V(v.X,0,v.Z) end
local spawn=V(0,0,126)
local function reposition(s,model,tag,entry)
 local old=V(s*42,0,89.5)
 local target=V(s*41.2,.17,93.5)
 local from=CFrame.lookAt(old,spawn)
 local to=CFrame.lookAt(target,spawn+V(0,target.Y,0))
 local k=.85
 local function place(cf)
  local rel=from:ToObjectSpace(cf)
  return to*CFrame.new(rel.Position*k)*rel.Rotation
 end
 local pivot=model:GetPivot()
 model:SetAttribute("SpacingOriginal",pivot)
 model:SetAttribute("SpacingScale",model:GetScale())
 model:SetAttribute("SpacingEntry",model:GetAttribute(entry))
 model:ScaleTo(model:GetScale()*k)
 model:PivotTo(place(pivot))
 model:SetAttribute(entry,place(CFrame.new(model:GetAttribute(entry))).Position)
 for _,f in {a.Collisions,a.Luminaires} do
  for _,p in f:GetChildren() do
   if p:GetAttribute(tag) then
    p:SetAttribute("SpacingOriginal",p.CFrame)
    p:SetAttribute("SpacingSize",p.Size)
    p.CFrame=place(p.CFrame)
    if f==a.Collisions then p.Size*=k end
   end
  end
 end
 local pos=V(s*18,0,96)
 for _,f in {a.Lights,a.Luminaires,a.Collisions} do
  for _,p in f:GetChildren() do
   if (flat(p:GetPivot().Position)-pos).Magnitude<.1 then
    p:SetAttribute("SpacingOriginal",p:GetPivot())
    p:PivotTo(p:GetPivot()+V(-s*2.7,0,-2.3))
   end
  end
 end
end
reposition(-1,a.Rewards.Vault,"BeforeClubMove","ClubEntry")
reposition(1,a.Rewards.Calendar,"BeforeDailyMove","DailyEntry")
local borders=Instance.new("Folder")
borders.Name="RewardBorders"
local templates={}
for _,p in a.Botanical:GetChildren() do
 if not templates[p.Name] or p:GetPivot().Position.X<templates[p.Name]:GetPivot().Position.X then templates[p.Name]=p end
end
for _,s in {-1,1} do
 for i,r in {{53.9,86.4,5.9},{49.4,83.4,4.9},{55,90,3.5},{44,82.45,4.49},{38.5,83.6,5.15},{33,86,5.3}} do
  local bed=Instance.new("Part")
  bed.Name="PondBank"
  bed.Shape=Enum.PartType.Cylinder
  bed.Size=V(({.86,.83,.82,.86,.83,.86})[i],2*r[3],2*r[3])
  bed.CFrame=CFrame.new(s*r[1],bed.Size.X/2,r[2])*CFrame.Angles(0,0,math.pi/2)
  bed.Anchored=true bed.CanTouch=false
  bed.Color=Color3.fromHex("699D50")
  bed.Material=Enum.Material.Grass
  bed.Parent=borders
 end
 for i,r in {{"Bush",55.5,84.1,3.2},{"Rosette",52.5,81.6,2},{"Floral1",57.3,86.9,2.2},{"Grass",57.1,88.1,1.9},{"Floral2",50.4,80.1,1.65}} do
  local p=templates[r[1]]:Clone()
  local _,size=p:GetBoundingBox()
  p:ScaleTo(p:GetScale()*r[4]/size.Y)
  local cf=p:GetBoundingBox()
  p:PivotTo(CFrame.new(s*r[2],.73+r[4]/2,r[3])*CFrame.Angles(0,i*s,0)*cf:Inverse()*p:GetPivot())
  for _,part in p:GetDescendants() do if part:IsA("BasePart") then part.CanCollide=false part.CanTouch=false part.CanQuery=false end end
  p.Parent=borders
 end
end
borders.Parent=a
for _,f in {a.Lights,a.Luminaires,a.Collisions} do
 for _,p in f:GetChildren() do
  local v=flat(p:GetPivot().Position)
  if math.abs(math.abs(v.X)-39)<.1 and math.abs(v.Z-113)<.1 then
   p:SetAttribute("SpacingOriginal",p:GetPivot())
   p:PivotTo(p:GetPivot()+V(math.sign(v.X)*14,0,1))
  end
 end
end
g:SetAttribute("BordersTrimmed",true)
game:GetService("ChangeHistoryService"):SetWaypoint("Trim landscaping away from lobby paving and water")
return n