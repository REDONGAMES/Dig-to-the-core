-- Edit-only. No real players, live remotes, profile writes or rank writes.
assert(game.RunService:IsStudio() and not game.RunService:IsRunning())
local server=game.ServerScriptService
local rs=game.ReplicatedStorage
local R=require(rs.CoreRebirth:Clone())
local A=require(server.MineArchive:Clone())
local shop=require(rs.ToolCatalog:Clone())
local H=game.HttpService
local store={}
local function copy(v)
 if v~=nil then return H:JSONDecode(H:JSONEncode(v)) end
end
function store:GetAsync(key) return copy(self[key]) end
function store:SetAsync(key,v) self[key]=copy(v) end
function store:UpdateAsync(key,fn)
 local result=fn(self:GetAsync(key))
 assert(result,"memory profile rejected")
 self:SetAsync(key,result)
 return self:GetAsync(key)
end
local s=server.HUDData.Source
local function replace(first,last,text)
 local a=assert(s:find(first,1,true),first)
 local b=assert(s:find(last,a+1,true),last)
 s=s:sub(1,a-1)..text.."\n"..s:sub(b)
end
replace("local DSS=","local profiles,loading",[=[
local H=game.HttpService
local store,Archive,qaCore,qaFinale=...
local studio,persistent=true,true
local Config={MineAdmins={}}
]=])
s=s:gsub("script%.Parent%.RewardBook","game.ServerScriptService.RewardBook")
s=s:gsub('WaitForChild%("CoreRebirth"%)','WaitForChild("CoreRebirth"):Clone()')
s=s:gsub('WaitForChild%("ToolCatalog"%)','WaitForChild("ToolCatalog"):Clone()')
replace('local arrival=Instance.new("RemoteEvent")',"local depthLimit=","")
replace('local finale=Instance.new("RemoteEvent")',"function api.CheckCore","local finale=qaFinale")
replace("finale.OnServerEvent:Connect","function api.RecordDig","")
s=s:gsub("function api%.CheckCore%(p,char,hum%)","function api.CheckCore(p,char,hum)\n local workspace=qaCore")
s=s:gsub("if store and s%.session and not s%.flushing then","if false then")
assert(not s:find("GetDataStore",1,true) and not s:find("Instance.new(\"RemoteEvent\")",1,true))
local floor={Name="MineBoundary",Material=Enum.Material.Neon}
local plot={GetAttribute=function() return "QAEnd" end}
floor.Parent=plot
local world={Core52={FindFirstChild=function() return plot end},Raycast=function()return {Instance=floor,Normal=Vector3.yAxis}end}
local sent={}
local finale={FireClient=function(_,p,msg)table.insert(sent,msg)end}
s=s:gsub('WaitForChild%("PetProgression"%)','WaitForChild("PetProgression"):Clone()')
s=s:gsub('WaitForChild%("OreCatalog"%)','WaitForChild("OreCatalog"):Clone()')
local api=assert(loadstring(s,"=HUDData_memory"))(store,A,world,finale)
local function join(id)
 local p={Name="QAEnd",UserId=id,Parent=game.Players,Site="PlotA",MineReady=true}
 function p:SetAttribute(k,v)self[k]=v end
 function p:GetAttribute(k)return self[k]end
 function p:GetJoinData()return {} end
 function p:Kick(msg)error(msg)end
 api.load(p)
 assert(p.HUD16State and api.Mine(p))
 return p
end
local function state(p)return H:JSONDecode(p.HUD16State)end
local function rejoin(p)
 assert(api.save(p,true))
 assert(not api.Mine(p) and not store["u"..p.UserId].lock)
 return join(p.UserId)
end
local p=join(-995107)
local take,commit=api.BeginDig(p)
for i=1,40 do take("Terrain_Soil",255,6) end
commit()
local earned=api.SellAll(p)
local before=state(p).Coins
local msg=api.ToolAction(p,"toolBuy","LargeSpade",0)
assert(earned==187 and before==187 and state(p).Coins==37 and state(p).Tools.active=="LargeSpade")
assert(api.save(p,true))
return "PASS first sale, purchase, equip, balance"
