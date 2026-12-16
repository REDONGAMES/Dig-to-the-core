-- Run in Edit on the main place. Restores the individually uploaded meshes
-- from assets/pets/DTC_Pets_14.blend. Coordinates include the importer axis conversion.
assert(not game.RunService:IsRunning() and game.PlaceId==101836088541822)
local V=Vector3.new
local data={
 {"Pet00Body","rbxassetid://119421025711200",V(2.31134,1.71746,1.002),V(6.22792,9.67106,-0.3145),1272}, -- 01_Cat
 {"Pet01Body","rbxassetid://101630283201620",V(2.29842,1.45492,1.03666),V(2.50191,9.64723,1.06726),1220}, -- 02_Dog
 {"Pet02Body","rbxassetid://84692865842188",V(2.31622,1.56746,1.04627),V(-1.234,9.66041,2.4349),1520}, -- 03_Pig
 {"Pet03Body","rbxassetid://94195235942426",V(2.16545,1.92746,1.05123),V(-5.03711,9.68097,3.81991),1340}, -- 04_Rabbit
 {"Pet04Body","rbxassetid://135995728719338",V(2.35191,1.6962,1.02139),V(5.9756,6.53486,-1.00353),1592}, -- 05_Cow
 {"Pet05Body","rbxassetid://89907382623367",V(2.0714,1.64146,1.002),V(2.1811,6.54608,0.40538),1556}, -- 06_Sheep
 {"Pet06Body","rbxassetid://114941531834880",V(2.04172,1.56246,1.002),V(-1.57407,6.54439,1.79552),1296}, -- 07_Hamster
 {"Pet07Body","rbxassetid://137254233399585",V(2.20372,1.52746,1.05),V(-5.21023,6.53169,3.14516),1036}, -- 08_Duck
 {"Pet08Body","rbxassetid://84061005645559",V(2.08894,1.56346,1.04345),V(7.58473,3.46419,-2.33508),1408}, -- 01_Frog
 {"Pet09Body","rbxassetid://94320407558771",V(2.19137,1.61746,1.13345),V(3.88923,3.46897,-0.91006),1672}, -- 02_Turtle
 {"Pet10Body","rbxassetid://100539376175085",V(2.43883,1.75746,1.10045),V(0.16321,3.4581,0.47771),1332}, -- 03_Fox
 {"Pet11Body","rbxassetid://76449245278026",V(2.5646,1.60346,1.12345),V(-3.55336,3.46552,1.90691),1604}, -- 04_Squirrel
 {"Pet12Body","rbxassetid://113859614942444",V(2.49215,1.56046,1.04345),V(-7.28846,3.46152,3.23868),1592}, -- 05_Raccoon
 {"Pet13Body","rbxassetid://87244373095824",V(2.11424,2.112,1.04345),V(7.21214,0.44401,-3.00903),1512}, -- 01_Penguin
 {"Pet13Aura","rbxassetid://76235429028857",V(2.06007,1.07029,0.374),V(7.43765,0.42386,-3.13931),188}, -- 01_Penguin_Glow
 {"Pet14Body","rbxassetid://120766821785033",V(2.4389,2.112,1.04345),V(3.63124,0.44482,-1.62667),1640}, -- 02_Seal
 {"Pet14Aura","rbxassetid://124884238107350",V(2.06007,1.07029,0.374),V(3.71643,0.42468,-1.75695),188}, -- 02_Seal_Glow
 {"Pet15Body","rbxassetid://94805233032001",V(2.56804,2.112,1.04345),V(-0.08398,0.44564,-0.23072),1816}, -- 03_Otter
 {"Pet15Aura","rbxassetid://118383937243503",V(2.06007,1.07029,0.374),V(-0.04137,0.4255,-0.361),188}, -- 03_Otter_Glow
 {"Pet16Body","rbxassetid://93620559949440",V(2.58024,2.112,1.18701),V(-3.82347,0.42417,1.07541),1584}, -- 04_Dolphin
 {"Pet16Aura","rbxassetid://77287352175253",V(2.06007,1.07029,0.374),V(-3.76495,0.40403,1.01691),188}, -- 04_Dolphin_Glow
 {"Pet17Body","rbxassetid://120039356250993",V(2.64224,2.112,1.04345),V(-7.55031,0.44728,2.54032),1608}, -- 05_Whale
 {"Pet17Aura","rbxassetid://131823584891779",V(2.06007,1.07029,0.374),V(-7.5008,0.42714,2.41004),188}, -- 05_Whale_Glow
 {"Pet18Body","rbxassetid://139292177365802",V(2.11525,2.202,1.04345),V(6.9767,-2.68382,-3.68906),1668}, -- 01_Koala
 {"Pet18Aura","rbxassetid://112833261836218",V(2.31574,1.34161,0.113),V(7.18035,-2.63958,-3.49584),264}, -- 01_Koala_Glow
 {"Pet19Body","rbxassetid://133583433038914",V(2.087,2.202,1.04345),V(3.23169,-2.683,-2.30311),1808}, -- 02_Panda
 {"Pet19Aura","rbxassetid://95805110490268",V(2.31574,1.34161,0.113),V(3.44946,-2.63876,-2.10988),264}, -- 02_Panda_Glow
 {"Pet20Body","rbxassetid://138707613773989",V(2.34824,2.202,1.27183),V(-0.38491,-2.68219,-1.03317),1788}, -- 03_Elephant
 {"Pet20Aura","rbxassetid://89261446737833",V(2.31574,1.34161,0.113),V(-0.27652,-2.63795,-0.72575),264}, -- 03_Elephant_Glow
 {"Pet21Body","rbxassetid://128002167835794",V(2.59374,2.202,1.178),V(-4.04109,-2.68137,0.41737),1576}, -- 04_Crocodile
 {"Pet21Aura","rbxassetid://101126574783058",V(2.31574,1.34161,0.113),V(-4.03345,-2.63713,0.66987),264}, -- 04_Crocodile_Glow
 {"Pet22Body","rbxassetid://104736641923938",V(2.37224,2.202,1.04345),V(-7.88682,-2.72173,1.8461),1492}, -- 05_Parrot
 {"Pet22Aura","rbxassetid://94346287435893",V(2.31574,1.34161,0.113),V(-7.74643,-2.67749,2.03932),264}, -- 05_Parrot_Glow
 {"Pet23Body","rbxassetid://81557551945426",V(2.54713,1.65746,1.23802),V(4.79851,-5.98773,-3.7633),1232}, -- 01_Rhino
 {"Pet23Aura","rbxassetid://117681693692522",V(2.59479,1.57495,0.213),V(5.13722,-5.97177,-3.42279),396}, -- 01_Rhino_Glow
 {"Pet24Body","rbxassetid://136202273342441",V(2.9002,1.79746,1.1557),V(1.22695,-5.97917,-2.32287),1308}, -- 02_Wolf
 {"Pet24Aura","rbxassetid://122806030833570",V(2.59479,1.57495,0.213),V(1.41114,-6.03321,-2.05352),396}, -- 02_Wolf_Glow
 {"Pet25Body","rbxassetid://108622743170186",V(2.66,1.66746,1.05345),V(-2.63168,-5.9834,-0.90677),1208}, -- 03_Owl
 {"Pet25Aura","rbxassetid://92338735143593",V(2.59479,1.57495,0.213),V(-2.3054,-5.97244,-0.65855),396}, -- 03_Owl_Glow
 {"Pet26Body","rbxassetid://112385897358303",V(3.132,1.72746,1.05345),V(-6.18468,-5.97836,0.48643),1400}, -- 04_Bat
 {"Pet26Aura","rbxassetid://129945883798658",V(2.59479,1.57495,0.213),V(-6.0724,-5.9974,0.73465),396}, -- 04_Bat_Glow
 {"Pet27Body","rbxassetid://104822052574990",V(2.96054,1.91,1.14345),V(2.75216,-9.29852,-3.73923),1536}, -- 01_Lion
 {"Pet27Aura","rbxassetid://127639035707638",V(2.82061,2.28241,0.313),V(2.974,-9.16247,-3.396),612}, -- 01_Lion_Glow
 {"Pet28Body","rbxassetid://81959173217828",V(2.83905,1.54946,1.14345),V(-1.03083,-9.1497,-2.32999),1640}, -- 02_Tiger
 {"Pet28Aura","rbxassetid://86002197740984",V(2.82309,2.02308,0.313),V(-0.747,-9.1806,-1.98676),536}, -- 02_Tiger_Glow
 {"Pet29Body","rbxassetid://108013171469513",V(3.05498,1.45492,1.14345),V(-4.63142,-9.23687,-0.96207),1536}, -- 03_Eagle
 {"Pet29Aura","rbxassetid://81815236111484",V(3.06054,2.043,0.313),V(-4.46393,-9.21053,-0.61885),564}, -- 03_Eagle_Glow
}
local storage=game.ReplicatedStorage
local scripts=game.StarterPlayer.StarterPlayerScripts
local old=storage:FindFirstChild("PetModels")
local folder=Instance.new("Folder")
folder.Name="PetModels"
for _,row in data do
 local name,url,size,pos=unpack(row)
 local id="pet"..tonumber(name:sub(4,5))
 local kind=name:sub(6)
 local model=folder:FindFirstChild(id)
 if not model then
  model=Instance.new("Model")
  model.Name=id
  model.Parent=folder
 end
 local src
 if old and old:FindFirstChild(id) then src=old[id]:FindFirstChild(kind) end
 local p=if src and src.MeshId==url then src:Clone() else game.AssetService:CreateMeshPartAsync(Content.fromUri(url))
 assert(p and p.MeshId==url,name)
 p:ClearAllChildren()
 p.Name=kind
 p.Size=size
 p.CFrame=CFrame.new(pos)
 p.PivotOffset=CFrame.identity
 p.Anchored=true
 p.CanCollide=false
 p.CanTouch=false
 p.CanQuery=false
 p.CastShadow=false
 p.Color=Color3.new(1,1,1)
 p.Material=if kind=="Aura" then Enum.Material.Neon else Enum.Material.SmoothPlastic
 p.Parent=model
end
assert(#folder:GetChildren()==30)
for _,model in folder:GetChildren() do
 assert(model:FindFirstChild("Body"))
 local cf,size=model:GetBoundingBox()
 model.WorldPivot=cf
 model:PivotTo(CFrame.identity)
 model:ScaleTo(1.96/math.max(size.X,size.Y,size.Z))
end

local preview=[====[-- Shared by the collection, loadout and effect slots.
local models=game.ReplicatedStorage:WaitForChild("PetModels")
return function(parent,id,x,y,d)
 local template=models:FindFirstChild(id)
 if not template then return false end
 local view=Instance.new("ViewportFrame")
 view.Name="Preview_"..id
 view.Size=UDim2.fromOffset(d,d)
 view.Position=UDim2.fromOffset(x,y)
 view.BackgroundTransparency=1
 view.Ambient=Color3.fromRGB(205,211,225)
 view.LightColor=Color3.new(1,1,1)
 view.LightDirection=Vector3.new(.38,-.65,.85)
 view.Active=false
 local model=template:Clone()
 model.Parent=view
 local camera=Instance.new("Camera")
 camera.FieldOfView=28
 camera.CFrame=CFrame.lookAt(Vector3.new(-.24,.12,-1).Unit*4.75,Vector3.zero)
 camera.Parent=view
 view.CurrentCamera=camera
 view.Parent=parent
 if d>=68 then
  local tween=game:GetService("TweenService")
  local function turn(angle)
   tween:Create(camera,TweenInfo.new(.34,Enum.EasingStyle.Sine),{
    CFrame=CFrame.lookAt(Vector3.new(angle,.12,-1).Unit*4.75,Vector3.zero)
   }):Play()
  end
  parent.MouseEnter:Connect(function() turn(.34) end)
  parent.MouseLeave:Connect(function() turn(-.24) end)
 end
 return true
end]====]
local follow=[====[-- Cosmetic companions. Ownership, slots and bonuses remain server-authoritative.
local players=game:GetService("Players")
local http=game:GetService("HttpService")
local models=game.ReplicatedStorage:WaitForChild("PetModels")
local groups={}
local function clear(group)
 for _,pet in group.pets do pet:Destroy() end
 table.clear(group.pets)
 group.key=nil
end
local function attach(player)
 if groups[player] then return end
 local group={pets={},connections={}}
 groups[player]=group
 local function refresh()
  local raw=player:GetAttribute("HUD16State")
  if not raw or not player:GetAttribute("Site") then clear(group) return end
  local ok,data=pcall(http.JSONDecode,http,raw)
  if not ok or type(data.Equipped)~="table" then clear(group) return end
  local key=table.concat(data.Equipped,",")
  if group.key==key then return end
  clear(group)
  group.key=key
  for _,id in ipairs(data.Equipped) do
   local template=models:FindFirstChild(id)
   if template and data.Pets[id] and #group.pets<3 then
    local copy=template:Clone()
    copy:SetAttribute("CompanionOwner",player.UserId)
    table.insert(group.pets,copy)
   end
  end
 end
 for _,attr in {"HUD16State","Site"} do
  table.insert(group.connections,player:GetAttributeChangedSignal(attr):Connect(refresh))
 end
 refresh()
end
players.PlayerRemoving:Connect(function(player)
 local group=groups[player]
 if group then
  for _,c in group.connections do c:Disconnect() end
  clear(group)
  groups[player]=nil
 end
end)
players.PlayerAdded:Connect(attach)
for _,player in players:GetPlayers() do attach(player) end
game:GetService("RunService").Heartbeat:Connect(function(dt)
 local now=os.clock()
 local cam=workspace.CurrentCamera
 for player,group in groups do
  if #group.pets==0 then continue end
  local char=player.Character
  local root=char and char:FindFirstChild("HumanoidRootPart")
  local hum=char and char:FindFirstChildOfClass("Humanoid")
  local visible=root and hum and hum.Health>0 and cam and (root.Position-cam.CFrame.Position).Magnitude<180
  for i,pet in group.pets do
   if not visible then pet.Parent=nil continue end
   local x=if #group.pets==1 then 2.35 elseif i==1 then -2.35 elseif i==2 then 2.35 else 0
   local target=root.CFrame*CFrame.new(x,.45+.19*math.sin(now*2.8+i*2),if i==3 then 3.65 else 1.9)
   local current=pet:GetPivot()
   if pet.Parent and (current.Position-target.Position).Magnitude<12 then
    target=current:Lerp(target,1-math.exp(-10*dt))
   end
   pet:PivotTo(target)
   if not pet.Parent then pet.Parent=workspace end
  end
 end
end)]====]
local hud=scripts.FirstHUD local source=hud.Source
assert(source:find("PetPreview",1,true),"ApplyMineHUD first")
for _,code in {source,preview,follow} do
 local check=Instance.new("ModuleScript")
 game:GetService("ScriptEditorService"):UpdateSourceAsync(check,function() return "return function()\n"..code.."\nend" end)
 assert(type(require(check))=="function")
 check:Destroy()
end
local function install(parent,kind,name,source)
 local current=parent:FindFirstChild(name)
 local scriptObject=current or Instance.new(kind)
 scriptObject.Name=name
 scriptObject.Source=source
 scriptObject.Parent=parent
end
if old then old:Destroy() end
folder.Parent=storage
install(storage,"ModuleScript","PetPreview",preview)
install(scripts,"LocalScript","PetCompanions",follow)
if hud.Source~=source then
 local prev=hud.Source
 game:GetService("ScriptEditorService"):UpdateSourceAsync(hud,function(s) assert(prev==s) return source end)
end
game:GetService("ChangeHistoryService"):SetWaypoint("Install 30 pet previews and companions")
return #folder:GetChildren()
