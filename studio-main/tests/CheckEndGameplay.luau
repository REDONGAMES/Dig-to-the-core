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
assert(not api.Rebirth(p,0))
local mine=api.Mine(p)
mine.volume=890
A.write(mine,5,4999,8,0)
for _,r in shop.relics do
 local entry={name="Relic",artifact=r[1]}
 assert(api.Collect(p,entry) and not api.Collect(p,entry))
 A.mark(mine,math.floor(r[2]/64),399,true,true)
end
assert(api.RecordDig(p,R.depth-1) and state(p).Clears==0)
assert(not api.RecordDig(p,R.depth+1))
assert(api.RecordDig(p,R.depth) and not api.RecordDig(p,R.depth))
assert(state(p).Clears==1 and p.PlotRelicMask==1023 and p.BestDigDepth==20000)
local char=Instance.new("Model")
local root=Instance.new("Part",char)
root.Name="HumanoidRootPart"
root.Position=Vector3.new(0,-19997,0)
local hum={Health=100,FloorMaterial=Enum.Material.Air,HipHeight=2,RigType=Enum.HumanoidRigType.R15}
api.CheckCore(p,char,hum)
assert(#sent==0)
hum.FloorMaterial=Enum.Material.Neon
api.CheckCore(p,char,hum)
api.CheckCore(p,char,hum)
char:Destroy()
assert(#sent==1 and sent[1].depth==R.depth and sent[1].clears==1)
p=rejoin(p)
assert(api.Mine(p).volume==890 and p.BestDigDepth==20000 and p.PlotRelicMask==1023)
assert(not api.Rebirth(p,0),"rebirth accepted without funds")
assert(api.ChangeCurrency(p,"Coins",tonumber(R.coinGoal(0))))
assert(not api.Rebirth(p,1),"stale request accepted")
local guest=join(-995108)
assert(api.Visit(guest,p) and not api.Rebirth(p,0))
assert(api.ReturnHome(guest)==p and api.save(guest,true))
assert(api.Rebirth(p,0))
assert(not api.Rebirth(p,0))
p=rejoin(p)
local d=state(p)
assert(d.BestDepth==0 and p.BestDigDepth==0 and d.Coins==0 and d.RunCoins==0)
assert(d.Clears==1 and d.HighestDepth==20000 and d.Rebirth==1 and p.PlotRelicMask==1023)
assert(api.Mine(p).volume==0 and api.Mine(p).rebirth==1)
for _,r in shop.relics do
 assert(d.Relics[r[1]]==true)
 assert(A.status(api.Mine(p),math.floor(r[2]/64),399)==0,"relic did not respawn")
end
assert(api.ChangeCurrency(p,"Coins",tonumber(R.coinGoal(1))))
assert(api.RecordDig(p,R.goal(1)-1) and not api.Rebirth(p,1))
assert(api.RecordDig(p,R.goal(1)) and api.Rebirth(p,1))
p=rejoin(p)
local early=state(p).Clears
assert(p.RebirthCount==2 and p.BestDigDepth==0 and p.PlotRelicMask==1023)
assert(api.RecordDig(p,R.depth))
p=rejoin(p)
local final=state(p).Clears
assert(api.save(p,false))
local ranks=api.SavedRanks(p)
assert(ranks.Clears==final and ranks.Rebirth==2)
assert(api.save(p,true))
assert(early==1 and final==2,("Clear count after early rebirth and next finish: %s, %s; expected 1, 2"):format(early,final))
return "PASS: two full clears, one early rebirth, two cycles, ten relics, finale, rank snapshot and four reconnects"
