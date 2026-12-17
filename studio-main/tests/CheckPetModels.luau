-- Edit only. Build every pet tab with real HUD layout and the installed
-- ViewportFrame module. Exercise server equip against an isolated profile.
assert(not game.RunService:IsRunning())
local hud=game.StarterPlayer.StarterPlayerScripts.FirstHUD.Source
local server=game.ServerScriptService.HUDData.Source
local function slice(s,a,b)
 local i=assert(s:find(a,1,true),a)
 return s:sub(i,assert(s:find(b,i,true),b)-1)
end
local m=Instance.new("ModuleScript")
m.Source=[===[
local profile={Pets={pet0=true,pet1=true,pet2=true,pet3=true},Equipped={}}
local api={}
local pets=profile.Pets
local function get() return profile end
local function sync() end
]===]..slice(server,"function api.Equip(","function api.GrantReturn")..[===[
assert(not api.Equip(nil,"pet4"))
for i=0,2 do assert(api.Equip(nil,"pet"..i)) end
assert(not api.Equip(nil,"pet3"))
assert(not api.Equip(nil,"pet1","Invalid"))
assert(not api.Equip(nil,"pet4","Core"))
assert(api.Equip(nil,"pet1","Golden"))
assert(api.Equip(nil,"pet1","Core"))
assert(profile.PetStyles.pet1=="Core" and #profile.Equipped==3)
local json=game.HttpService
profile=json:JSONDecode(json:JSONEncode(profile))
assert(profile.PetStyles.pet1=="Core" and profile.Equipped[2]=="pet1")
assert(api.Equip(nil,"pet1") and api.Equip(nil,"pet3"))
assert(table.concat(profile.Equipped,",")=="pet0,pet2,pet3")
local DARK="000000"
local lastClick=0
local function star() end
local function emblem() end
local function group() end
local function equip() end
local w,h=1280,720
local canvas=Instance.new("Frame")
local portrait,modal,petPage
local equipped,owned={},{}
local petLab=require(game.ReplicatedStorage.PetPanel:Clone())
]===]..slice(hud,"local function obj(kind,parent,props)","local function btn(")..slice(hud,"local function btn(", "\nend\n").."\nend\n"..[===[
]===]..slice(hud,"local pets={","local imageIds=")..slice(hud,"local petStyle,petStyles="," local key=item[1]..")..[===[
 error("missing 3D pet preview")
end
]===]..slice(hud,"local function book()","local catalog=bagCatalog")..[===[
local checks=0
for _,style in {"Original","Shiny","Golden","Core"} do
petStyle=style
for _,mobile in {false,true} do
 portrait=mobile
 w,h=if mobile then 360 else 1280,720
 for _,mode in {"펫","펫 장착"} do
  modal=mode
  for i,tab in pets do
   petPage=i
   petStyles[tab[1][1]]=style
   owned={}
   if mode=="펫 장착" then for _,v in tab do owned[v[1]]=true end end
   equipped=if mode=="펫" then {} else {tab[1]}
   petLab.data={Pets=owned}
   book()
   for j,item in tab do
    local id=item[1]
    local view
    for _,candidate in canvas:GetDescendants() do
     if candidate.Name=="Preview_"..id and candidate.Size.X.Offset>40 then view=candidate break end
    end
    assert(view,id)
    assert(view.CurrentCamera and view[id].Body and not view[id].Body.CanCollide)
    assert((view[id]:FindFirstChild("Aura")~=nil)==(i>=2 or style~="Original"))
    assert((canvas:FindFirstChild("Equip_"..id,true)~=nil)==(owned[id]==true))
    assert((canvas:FindFirstChild("Fuse_"..id,true)~=nil)==(owned[id]==true))
    assert(view:GetAttribute("Style")==style)
    local known=owned[id]==true
    assert(view.ImageColor3==(if known then Color3.new(1,1,1) else Color3.new()))
    local found=false
    for _,label in view.Parent:GetChildren() do
     if label:IsA("TextLabel") and label.Text==(if known then item[2] else "???") then found=true end
    end
    assert(found,id)
    assert(view[id].Tool and view[id].Blink.Transparency==1)
    assert(canvas:FindFirstChild("Style_"..style,true))
    checks+=1
   end
   canvas:ClearAllChildren()
  end
 end
end
end
canvas:Destroy()
assert(checks==480)
return checks
]===]
local result=require(m)
m:Destroy()
return result
