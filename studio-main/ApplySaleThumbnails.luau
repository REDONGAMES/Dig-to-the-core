-- Run in main Studio Edit after Simple14 and ShopFront. Preserve existing UI changes.
assert(game.PlaceId==101836088541822 and not game.RunService:IsRunning())
local front=game.StarterPlayer.StarterPlayerScripts.FirstHUD.ShopFront
local source=front.Source
assert(game.ReplicatedStorage:FindFirstChild("MineSimple14"))
if source:find("function api.terrainIcon(",1,true) then return end
local _,boundary=assert(source:find("local api={}",1,true))
local start=assert(source:find("    if item.terrain and count<9 then",boundary,true))
local finish=assert(source:find("    local name,depth=item.label:match",start,true))
local code=[====[-- Grade keys can name a different material where neighbouring strata overlap.
local surfaceBands=require(storage:WaitForChild("MineSimple14"))
local function groundImage(key)
 if key=="Terrain_Lava" or key:match("^Melt%d+$") then return "rbxassetid://73926253540505","Lava" end
 local depth,suffix=key:match("^Grade(%d+)(%a*)$")
 depth=tonumber(depth) or 0
 local kind=key:match("^Terrain_(%a+)$") or (suffix~="" and suffix)
 local selected
 for _,band in surfaceBands do
  if not kind or band.kind==kind then
   if not selected or band.top<=depth then selected=band end
  end
 end
 return selected.image,selected.kind
end
function api.terrainIcon(cell,item)
 local image,kind=groundImage(item.key)
 local frame=box(cell,7,3,48,46)
 frame.Name="TerrainIcon"
 local liquid=kind=="Liquid" or kind=="Lava"
 local function sample(x,y,w,h,angle,tint)
  local thumb=new("ImageLabel",frame,{Name=kind,BackgroundColor3=C(item.hex),BorderSizePixel=0,
   Image=image,ScaleType=Enum.ScaleType.Crop,ImageColor3=C(tint),Rotation=angle,
   Position=UDim2.fromScale(x/48,y/46),Size=UDim2.fromScale(w/48,h/46)})
  new("UICorner",thumb,{CornerRadius=UDim.new(if liquid then .5 else .24,0)})
  new("UIStroke",thumb,{Color=C(navy),Transparency=.54,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
 end
 sample(7,5,34,34,-13,white)
 sample(3,26,16,15,16,"CECBD2")
 sample(29,24,16,17,21,"EFECEF")
 return frame
end]====]
local row=[====[    if item.terrain then
     local icon=api.terrainIcon(row,item)
     icon.Position=U(7,5)
     icon.Size=U(54,52)
    else d.ore(row,item) end
]====]
local updated=source:sub(1,boundary).."\n"..code..source:sub(boundary+1,start-1)..row..source:sub(finish)
if loadstring then local f,err=loadstring(updated) assert(f,err) end
front.Source=updated
