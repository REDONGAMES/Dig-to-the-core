-- Run after the plot displays and FirstHUD are installed. Preserves server relic records.
assert(game.PlaceId==101836088541822 and not game:GetService("RunService"):IsRunning())
local hud=game.StarterPlayer.StarterPlayerScripts.FirstHUD
local gallery=workspace.Core52.PlotA.RelicDisplays
local src=hud.Source
local function replace(from,to)
 local i,j=src:find(from,1,true)
 assert(i,"Missing FirstHUD fragment "..from)
 src=src:sub(1,i-1)..to..src:sub(j+1)
end
local function span(from,to,replacement)
 local start=assert(src:find(from,1,true),from)
 local finish=assert(src:find(to,start+#from,true),to)
 src=src:sub(1,start-1)..replacement..src:sub(finish)
end
if not src:find('script:WaitForChild("AncientRelicBook")',1,true) then
 replace('local page,seen=1,{}\nlocal rows=require(script:WaitForChild("RelicArt"))','')
 span('local recipes=require(game.ReplicatedStorage:WaitForChild("RelicRecipes"))',' local cols=portrait and 2 or (#list<=6 and 3 or 4)',[==[local function book()
 if modal=="유물" then
  local render=require(script:WaitForChild("AncientRelicBook"))
  render(canvas,w,h,me,workshop,show,btn,rect,text,obj)
  return
 end
 local isPet=true
 local names=petLab.names
 local colors={"66C9FF","83EE77","52E9CF","7E9CFF","D494FF","FFCE47"}
 local tab=petPage
 local list=pets[tab]
]==])
 replace('if isPet then petPage=i else page=i end','petPage=i')
 replace(' if not isPet then relicWorkshop(a,bw,tab,list,ink,accent,paper,shade,white,raised) return end\n','')
 replace('local known=(isPet and owned or seen)[item[1]]==true','local known=owned[item[1]]==true')
 replace('ores=d.Ores seen=d.Relics owned=d.Pets','ores=d.Ores owned=d.Pets')
 replace('["유물"]="유물 수첩"','["유물"]="고대 유물 도감"')
 replace('local toggle=btn(a,"RelicEffects",94,269,298,31','local toggle=btn(a,"RelicEffects",28,269,246,31')
 span('  rect(toggle,0,0,298,31,deep,9)','  rect(a,28,198,429,42,white,12)',[==[  rect(toggle,0,0,246,31,deep,9)
  text(toggle,"부지 유물 효과   "..effects.count.." / 10   ·   보기 / 닫기",0,0,246,31,14,white)
  local open=btn(a,"OpenAncientRelics",282,269,175,31,function()show("유물")end)
  rect(open,0,0,175,31,"243752",9)
  text(open,"고대 유물 도감",0,0,175,31,15,"FFE5A6")
]==])
end
local moduleSource=[===[-- Portrait uses five rows, desktop uses two. Only the active plot's recovery mask unlocks cards.
local function preview(parent,source,known,x,y,width,height)
 local viewport=Instance.new("ViewportFrame")
 viewport.Name="Artifact"
 viewport.Size=UDim2.fromOffset(width,height)
 viewport.Position=UDim2.fromOffset(x,y)
 viewport.BackgroundTransparency=1
 viewport.Ambient=Color3.fromRGB(193,197,208)
 viewport.LightColor=Color3.fromRGB(255,243,224)
 viewport.LightDirection=Vector3.new(-.5,-.8,-.6)
 local model=source:Clone()
 model.Parent=viewport
 if not known then
  for _,part in model:GetDescendants() do
   if part:IsA("SurfaceAppearance") then part:Destroy()
   elseif part:IsA("MeshPart") then
    part.TextureID=""
    part.Color=Color3.fromRGB(41,53,71)
    part.Material=Enum.Material.SmoothPlastic
   end
  end
 end
 local cf,ext=model:GetBoundingBox()
 local camera=Instance.new("Camera")
 camera.FieldOfView=28
 local direction=if ext.Z>ext.X then Vector3.new(1,.36,.35) else Vector3.new(.35,.36,1)
 local facing=CFrame.lookAt(Vector3.zero,cf:VectorToWorldSpace(direction))
 local slope=math.tan(math.rad(camera.FieldOfView/2))
 local distance=0
 for _,i in {-1,1} do for _,j in {-1,1} do for _,k in {-1,1} do
  local corner=cf:VectorToWorldSpace(ext*Vector3.new(i,j,k)*.5)
  local q=facing:VectorToObjectSpace(corner)
  distance=math.max(distance,q.Z+math.max(math.abs(q.X)*height/width,math.abs(q.Y))/slope)
 end end end
 camera.CFrame=CFrame.new(cf.Position)*facing*CFrame.new(0,0,distance*1.04)
 camera.Parent=viewport
 viewport.CurrentCamera=camera
 viewport.Parent=parent
end

return function(canvas,w,h,player,shop,show,btn,rect,text,obj)
 local portrait=w/h<1.12
 local cols=portrait and 2 or 5
 local W,H=portrait and 384 or 852,portrait and 692 or 476
 local margin=14
 local gap=7
 local cw=(W-margin*2-(cols-1)*gap)/cols
 local ch=portrait and 114 or 184
 local scale=math.min(1.16,(w-14)/W,(h-14)/H)
 local a=btn(canvas,"Dialog",(w-W*scale)/2,(h-H*scale)/2,W,H,function()end)
 a.ZIndex=6
 obj("UIScale",a,{Scale=scale})
 local function label(p,t,x,y,width,height,size,c)
  local l=text(p,t,x,y,width,height,size,c)
  l.TextScaled=true
  obj("UITextSizeConstraint",l,{MaxTextSize=size,MinTextSize=8})
  return l
 end
 local mask=player:GetAttribute("PlotRelicMask") or 0
 local count=0
 for i in ipairs(shop.relics) do if bit32.btest(mask,2^(i-1)) then count+=1 end end
 rect(a,0,0,W,H,"101E30",18)
 rect(a,3,3,W-6,H-6,"223752",16)
 label(a,"고대 유물 도감",18,9,portrait and 148 or 170,36,portrait and 21 or 24,"FFF2C8")
 rect(a,W-179,13,121,29,"12273A",8)
 label(a,"회수  "..count.." / "..#shop.relics,W-177,13,117,28,16,"76E9CB").Name="RecoveryCount"
 local close=btn(a,"Close",W-48,8,39,39,function()show(nil)end)
 rect(close,0,0,39,39,"B84349",10)
 label(close,"×",0,-2,39,39,28,"FFFFFF")
 for i,r in ipairs(shop.relics) do
  local known=bit32.btest(mask,2^(i-1))
  local x=margin+((i-1)%cols)*(cw+gap)
  local y=55+math.floor((i-1)/cols)*(ch+gap)
  local card=rect(a,x,y,cw,ch,known and "FFF0CC" or "DFE5ED",10)
  card.Name=r[1]
  card:SetAttribute("Recovered",known)
  local ink=known and "67411D" or "2C4156"
  local tone=known and "116953" or "51647C"
  local depth=tostring(r[2]):reverse():gsub("^(%d%d%d)","%1,"):reverse()
  label(card,depth.." 스터드",4,3,cw-63,19,13,ink).Name="Depth"
  rect(card,cw-58,4,52,18,known and "117B64" or "50627B",6)
  label(card,known and "회수" or "미회수",cw-58,4,52,18,12,"FFFFFF")
  preview(card,script:WaitForChild(r[1]),known,5,24,cw-10,ch-70)
  label(card,r[3],4,ch-46,cw-8,22,16,ink).Name="Title"
  label(card,r[4],5,ch-24,cw-10,20,14,tone).Name="Effect"
 end
 label(a,count==#shop.relics and "이 부지의 고대 유물을 모두 회수했어요." or "유물 주변을 모두 파고 직접 회수하면 부지 효과가 적용돼요.",12,H-38,W-24,28,15,"DAE8F5")
end]===]
for _,source in {src,moduleSource} do
 if loadstring then local f,err=loadstring(source) assert(f,err) end
end
local module=Instance.new("ModuleScript")
module.Name="AncientRelicBook"
module.Source=moduleSource
-- Keep an offline preview source for streamed-out displays. Only mesh geometry and PBR.
local shop=require(game.ReplicatedStorage.ToolCatalog:Clone())
for i,r in ipairs(shop.relics) do
 local display=assert(gallery:FindFirstChild(string.format("%02d_%s",i,r[1])),r[1])
 local template=Instance.new("Model")
 template.Name=r[1]
 for _,part in display:GetDescendants() do
  if not part:IsA("MeshPart") then continue end
  local copy=part:Clone()
  for _,child in copy:GetChildren() do if not child:IsA("SurfaceAppearance") then child:Destroy() end end
  copy.Anchored=true
  copy.CanCollide=false copy.CanTouch=false copy.CanQuery=false copy.Transparency=0
  copy.Parent=template
 end
 assert(#template:GetChildren()>0)
 template.WorldPivot=display:GetPivot()
 template:PivotTo(CFrame.identity)
 template.Parent=module
end
assert(#module:GetChildren()==10)
local previous=hud:FindFirstChild(module.Name)
if previous then previous:Destroy() end
module.Parent=hud
hud.Source=src
