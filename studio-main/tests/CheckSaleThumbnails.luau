-- Edit-only sales renderer test, no inventory mutations.
assert(not game.RunService:IsRunning())
local rs=game.ReplicatedStorage
local m=game.StarterPlayer.StarterPlayerScripts.FirstHUD.ShopFront:Clone()
m.Source='local testUser=Instance.new("Folder")\n'..m.Source:gsub("game%.Players%.LocalPlayer","testUser")
local api=require(m)
m:Destroy()
local ores=require(rs.OreCatalog)
local bands=require(rs.MineSimple14)
local canvas=Instance.new("Frame")
local bag={}
local count=0
for _,item in ores.goods do bag[item.key]=1 count+=1 end
local noop=function()end
local minerals=0
api.render({w=1440,h=900,canvas=canvas,sale=true,ore=function(row,item)
 assert(not item.terrain and row.Name==item.key)
 minerals+=1
end,used=count,ores=bag,close=noop,send=noop,coin=""})
local ground=0
for _,item in ores.goods do
 if item.terrain then
  local row=assert(canvas:FindFirstChild(item.key,true))
  local thumb=assert(row.TerrainIcon:FindFirstChildWhichIsA("ImageLabel"))
  assert(not row:FindFirstChildWhichIsA("ViewportFrame",true))
  local depth=tonumber(item.key:match("%d+")) or 0
  local kind=item.key:match("^Terrain_(%a+)$") or item.key:match("^Grade%d+(%a+)$")
  if item.key:match("^Melt") then kind="Lava" end
  if not kind then
   for i=#bands,1,-1 do if depth>=bands[i].top then kind=bands[i].kind break end end
  end
  assert(thumb.Name==kind,item.key)
  local expected=kind=="Lava" and "rbxassetid://73926253540505"
  for i=#bands,1,-1 do
   if bands[i].kind==kind then
    expected=bands[i].image
    if depth>=bands[i].top then break end
   end
  end
  assert(thumb.Image==expected,item.key)
  ground+=1
 end
end
canvas:Destroy()
assert(ground==72 and minerals==100)
return {ground=ground,minerals=minerals}
