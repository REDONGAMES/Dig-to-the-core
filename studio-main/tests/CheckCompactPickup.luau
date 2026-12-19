-- Isolated Studio UI, using the same thumbnail and label helpers as FirstHUD.
local rs=game.ReplicatedStorage
local hud=game.StarterPlayer.StarterPlayerScripts.FirstHUD
local shop=require(hud.ShopFront:Clone())
local ores=require(rs.OreCatalog:Clone())
local stone=assert(ores.goodsByKey[ores.harvestKey("Terrain_Stone",350)])
local src=hud.Source
local start=assert(src:find("local function rect(p,x,y,w,h,c,r,angle,alpha,kind)",1,true))
local stop=assert(src:find("local function btn(",start,true))
local function obj(class,p,props)
 local v=Instance.new(class)
 for k,value in props do v[k]=value end
 v.Parent=p
 return v
end
local rect,text=assert(loadstring("local obj=... local color,off,DARK,WHITE=Color3.fromHex,UDim2.fromOffset,'000000','FFFFFF'\n"..src:sub(start,stop-1).."return rect,text"))(obj)
local build=require(rs.MiningReceipts:Clone())
for _,kind in {"bag","pad","stock","ore","rig"} do
 local ui=Instance.new("ScreenGui")
 local show=build(ui,rect,text,obj,shop.terrainIcon,{SharedGem="",Coin=""})
 show(kind,if kind=="pad" then nil else stone,1,50,2,1,10)
 local dock=ui.MiningReceipts
 assert(dock.AnchorPoint==Vector2.new(1,0) and dock.Position==UDim2.new(1,-12,0,12))
 if kind=="ore" or kind=="rig" then
  local sale=dock.OreSalePickup
  assert(sale.BackgroundTransparency==1 and sale.OreName.Text==stone.label)
 end
 if kind=="bag" then
  show(kind,stone,2,nil,nil,3,10)
  local f=dock.OrePickup
  assert(f.BackgroundTransparency==1 and f.Quantity.Text=="3" and f.TerrainIcon:FindFirstChildWhichIsA("ImageLabel"))
  local labels,groups=0,0
  for _,v in dock:GetDescendants() do
   if v:IsA("TextLabel") then labels+=1 end
   if v:IsA("CanvasGroup") then groups+=1 end
  end
  assert(labels==1 and groups==1)
 else
  assert(dock:FindFirstChildWhichIsA("TextLabel",true))
 end
 ui:Destroy()
end
return "PASS compact terrain pickup, count merging, stock, pad, ore and rig"
