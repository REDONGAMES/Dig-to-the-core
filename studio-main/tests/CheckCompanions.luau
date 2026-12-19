-- Run the installed client loop with a mock player, clock and workspace.
local src=game.StarterPlayer.StarterPlayerScripts.PetCompanions.Source
local module=Instance.new("ModuleScript")
module.Source=[===[
local httpService=game.HttpService
local function signal()
 local s={}
 function s:Connect(fn) self.fire=fn return {Disconnect=function() self.fire=nil end} end
 return s
end
local mock={PlayerAdded=signal(),PlayerRemoving=signal()}
local heartbeat=signal()
local changed={Site=signal(),HUD16State=signal()}
local root={AssemblyLinearVelocity=Vector3.zero,Position=Vector3.zero,CFrame=CFrame.identity}
local char={FindFirstChild=function() return root end,FindFirstChildOfClass=function()return {Health=100} end}
local pl={Site="A",UserId=1,Character=char}
function pl:GetAttribute(name) return self[name] end
function pl:GetAttributeChangedSignal(name) return changed[name] end
function mock:GetPlayers() return {pl} end
local folder=Instance.new("Folder")
local workspace=folder
local script={Parent=folder}
local cam=Instance.new("Camera")
cam.Name="CurrentCamera"
cam.Parent=folder
local shared=game.ReplicatedStorage
local dig=signal()
function mock:GetPlayerFromCharacter(c) if c==char then return pl end end
local game={ReplicatedStorage={WaitForChild=function(_,id)
 if id=="Dig19200" then return {OnClientEvent=dig} end
 return shared[id]
end}}
function game:GetService(id) return ({Players=mock,HttpService=httpService,RunService={PreRender=heartbeat}})[id] end
]===]..src..[===[

local function update(ids,styles)
 pl.HUD16State=httpService:JSONEncode({Pets={pet0=true,pet13=true,pet29=true},Equipped=ids,PetStyles=styles})
 changed.HUD16State.fire()
 heartbeat.fire(.1)
end
update({"pet0","pet13","pet29"})
assert(#folder:GetChildren()==4 and folder.pet29.Aura)
assert(folder.pet0:GetPivot().X<0 and folder.pet13:GetPivot().X>0 and folder.pet29:GetPivot().Z>3)
assert(math.abs(folder.pet0:GetScale()/shared.PetModels[folder.pet0:GetAttribute("Style")].pet0:GetScale()-1.30)<.001)
assert(folder.pet0:GetAttribute("Style")=="Original")
update({"pet0","pet13","pet29"},{pet0="Core",pet13="Golden",pet29="Shiny"})
assert(folder.pet0:GetPivot().X<0 and folder.pet13:GetPivot().X>0 and folder.pet29:GetPivot().Z>3)
assert(math.abs(folder.pet0:GetScale()/shared.PetModels[folder.pet0:GetAttribute("Style")].pet0:GetScale()-1.30)<.001)
assert(folder.pet0:GetAttribute("Style")=="Core" and folder.pet13:GetAttribute("Style")=="Golden")
dig.fire(char)
assert(groups[pl].start)
local pet=folder.pet0
local start=pet:GetPivot()
root.CFrame=CFrame.new(5,0,0)
root.Position=root.CFrame.Position
heartbeat.fire(.1)
local dx=pet:GetPivot().X-start.X
assert(dx>0 and dx<5)
update({"pet13"})
assert(not pet.Parent and #folder:GetChildren()==2)
pl.Character=nil
heartbeat.fire(.1)
assert(#folder:GetChildren()==1)
pl.Character=char
heartbeat.fire(.1)
assert(folder.pet13)
pl.Site=nil
changed.Site.fire()
assert(#folder:GetChildren()==1)
mock.PlayerRemoving.fire(pl)
folder:Destroy()
return "follow, unequip, respawn and leave passed"
]===]
local result=require(module)
module:Destroy()
return result
