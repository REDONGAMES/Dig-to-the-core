-- Lobby Edit, after bench placement. The existing wooden bench has separate collision blocks.
assert(game.PlaceId==85006610134536 and not game:GetService("RunService"):IsRunning())
local a=workspace.Aurum
local benches={}
for _,folder in {a.Terraces,a.LobbyLandscaping} do
 for _,m in folder:GetChildren() do
  if m:IsA("Model") and m.Name=="Bench" then
   local center=m:GetAttribute("BenchSeatOrigin") or m:GetBoundingBox()
   local base,back
   for _,part in workspace:GetPartBoundsInBox(center,Vector3.new(7,4,3)) do
    local pos=center:PointToObjectSpace(part.Position)
    if math.abs(pos.X)<.1 and math.abs(pos.Z)<1.6 then
     if part.Name=="Block" and part.Size.Z>2 and pos.Y<0 then base=part end
     if part.Name=="Backrest" then back=part end
    end
   end
   assert(base and back and center:PointToObjectSpace(back.Position).Z<0,"Check bench orientation")
   table.insert(benches,{m,center,base.Position.Y+base.Size.Y/2-center.Y})
  end
 end
end
assert(#benches>0)
for _,row in benches do
 local m,center,top=table.unpack(row)
 m:SetAttribute("BenchSeatOrigin",center)
 for _,side in {-1,1} do
  local name=if side==1 then "SeatLeft" else "SeatRight"
  local seat=m:FindFirstChild(name) or Instance.new("Seat")
  assert(seat:IsA("Seat"))
  seat.Name=name
  seat.Anchored=true
  seat.Transparency=1
  seat.CastShadow=false
  seat.CanCollide=false
  seat.CanQuery=false
  seat.CanTouch=true
  seat.Disabled=false
  seat.Size=Vector3.new(3.25,.28,2.7)
  seat.CFrame=center*CFrame.new(side*1.92,top-.08,.58)*CFrame.Angles(0,math.pi,0)
  seat.Parent=m
 end
end
game:GetService("ChangeHistoryService"):SetWaypoint("Add two usable seats to each lobby bench")
return {benches=#benches,seats=#benches*2}