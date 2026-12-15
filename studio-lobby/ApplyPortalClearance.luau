-- Lobby Edit. TunnelCrags is one mesh for the north canyon, with separate hitboxes.
assert(game.PlaceId==85006610134536 and not game:GetService("RunService"):IsRunning())
local a=workspace.Aurum
local mesh=a.Canyon.TunnelCrags.TunnelCrags_Base0
local parts={mesh}
for _,p in a.RockHulls:GetChildren() do
 if p.Name:match("^TunnelCrags_%d+_%d+$") then table.insert(parts,p) end
end
assert(#parts==40)
for _,p in parts do
 local original=p:GetAttribute("BeforePortalClearance") or p.CFrame
 p:SetAttribute("BeforePortalClearance",original)
 p.CFrame=original+Vector3.new(0,0,-30)
end
game:GetService("ChangeHistoryService"):SetWaypoint("Clear rock faces from lobby portals")
return #parts