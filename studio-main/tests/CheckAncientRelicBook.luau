-- Studio Edit only. Exercise both layouts and the manual recovery mask without a save.
assert(not game:GetService("RunService"):IsRunning())
local hud=game.StarterPlayer.StarterPlayerScripts.FirstHUD
local src=hud.Source
local module=hud.AncientRelicBook
assert(not src:find("RelicRecipes",1,true) and not src:find("RelicArt",1,true))
assert(src:find('if modal=="유물" then',1,true) and src:find('btn(a,"OpenAncientRelics"',1,true))
assert(src:find("local list=pets[tab]",1,true))
local i=assert(src:find("local function obj(kind,parent,props)",1,true))
local j=assert(src:find("return b\nend",src:find("local function btn(",i,true),true))
local btn,rect,text,obj=assert(loadstring("local lastClick,DARK,WHITE=0,'111D26','FFF9E9'\n"..src:sub(i,j-1).."return b\nend\nreturn btn,rect,text,obj"))()
local display=assert(loadstring("local script=...\n"..module.Source))(module)
local shop=require(game.ReplicatedStorage.ToolCatalog:Clone())
local player=Instance.new("Folder")
local root=Instance.new("Frame")
local count=0
for _,size in {{390,844},{1280,720},{844,390}} do
 for _,mask in {0,129,1023} do
  player:SetAttribute("PlotRelicMask",mask)
  display(root,size[1],size[2],player,shop,function()end,btn,rect,text,obj)
  local dialog=root.Dialog
  local scale=dialog.UIScale.Scale
  assert(dialog.Size.X.Offset*scale<=size[1] and dialog.Size.Y.Offset*scale<=size[2])
  local recovered=0
  local last=0
  for n,r in ipairs(shop.relics) do
   local card=dialog[r[1]]
   assert(r[2]>last)
   last=r[2]
   assert(card.Title.Text==r[3] and card.Effect.Text==r[4])
   local known=bit32.btest(mask,2^(n-1))
   if known then recovered+=1 end
   assert(card:GetAttribute("Recovered")==known)
   local viewport=card.Artifact
   local model=viewport[r[1]]
   assert(model:IsA("Model") and viewport.CurrentCamera)
   assert((model:FindFirstChildWhichIsA("SurfaceAppearance",true)~=nil)==known)
   assert(card.Position.X.Offset+card.Size.X.Offset<dialog.Size.X.Offset)
   assert(card.Position.Y.Offset+card.Size.Y.Offset<dialog.Size.Y.Offset)
   count+=1
  end
  assert(dialog.RecoveryCount.Text=="회수  "..recovered.." / 10")
  dialog:Destroy()
 end
end
root:Destroy()
player:Destroy()
return {cards=count,models=#module:GetChildren()}
