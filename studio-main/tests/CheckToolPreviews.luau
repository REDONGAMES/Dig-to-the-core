-- Run in Studio Play after DigServer starts. Every stage has a distinct mesh and colour combination.
local cat=require(game.ReplicatedStorage.ToolCatalog)
local icons=game.ReplicatedStorage:WaitForChild("MiningToolPreviews",10)
local seen={}
for _,id in cat.order do
 local m=assert(icons:FindFirstChild(id),id)
 local pieces=m:GetChildren()
 assert(#pieces>0 and #pieces==m:GetAttribute("PieceCount"),id)
 local parts={}
 for _,v in pieces do
  assert(v:IsA("MeshPart") and v.MeshId~="",id)
  table.insert(parts,v.MeshId..v.Color:ToHex())
 end
 table.sort(parts)
 local key=table.concat(parts,"|")
 assert(not seen[key],id)
 seen[key]=id
end
return #cat.order
