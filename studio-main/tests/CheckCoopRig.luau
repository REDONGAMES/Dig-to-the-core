-- Run in Studio Edit. Isolated player profiles and an in-memory save adapter.
assert(not game.RunService:IsRunning())
local server=game.ServerScriptService
local function loadModule(source)
 local module=Instance.new("ModuleScript")
 module.Source=source
 local value=require(module)
 module:Destroy()
 return value
end
local data=server.HUDData.Source:gsub('Instance%.new%("RemoteEvent"%)','{OnServerEvent={Connect=function() end},FireClient=function() end}'):gsub("script%.Parent%.RewardBook","game.ServerScriptService.RewardBook"):gsub('WaitForChild%("OreCatalog"%)','WaitForChild("OreCatalog"):Clone()')
data=data:gsub('WaitForChild%("ToolCatalog"%)','WaitForChild("ToolCatalog"):Clone()')
local first=assert(data:find("local Config=",1,true))
local last=assert(data:find("local profiles,loading",first,true))
local fake=[==[
local Config={MineAdmins={}}
local Archive=require(game.ServerScriptService.MineArchive:Clone())
local studio,persistent=true,true
local store={}
function store:UpdateAsync(k,fn)
 local v=fn(self[k])
 if v then self[k]=v end
 return v
end
]==]
local api=loadModule(data:sub(1,first-1)..fake..data:sub(last))
local function player(id)
 local p={UserId=id,Parent=game.Players,Name="Test"..id,Site="PlotA",MineReady=true}
 function p:GetJoinData()return {} end
 function p:GetAttribute(k)return self[k]end
 function p:SetAttribute(k,v)self[k]=v end
 function p:Kick(msg)error(msg)end
 api.load(p)
 return p
end
local function state(p)return game.HttpService:JSONDecode(p.HUD16State)end
local host,a,b=player(-5111),player(-5112),player(-5113)
api.ChangeCurrency(host,"Gems",4)
api.ChangeCurrency(a,"Gems",90)
api.ChangeCurrency(a,"Coins",111)
api.Mine(a).rigDepth=40
api.Mine(host).rigDepth=80
assert(api.Visit(a,host) and api.Visit(b,host))
assert(api.UpgradeRig(a,1):find("공동 보석") and api.Mine(host).rigDepth==80)
local e={name="SharedGem"}
assert(api.Collect(b,e) and not api.Collect(a,e))
assert(state(host).Gems==5 and state(a).Gems==5)
local service=server.HUDService.Source
local x=assert(service:find('elseif op=="rigUpgrade" or op=="rigEquip" then',1,true))
local y=assert(service:find('elseif op=="moveUpgrade"',x,true))
local handler=loadModule([==[
return function(api,pl,id,expected,near)
 local Players=game.Players
 local host=api.Host(pl)
 local site={Name="PlotA",GetAttribute=function()return host.Name end,FindFirstChild=function()return true end}
 local workspace={Core52={FindFirstChild=function()return site end}}
 local workshops={}
 local function currentCounter()return near end
 local remote={FireClient=function()end}
 local op="rigUpgrade"
 if false then
]==]..service:sub(x,y-1).."end end")
handler(api,a,a.UserId,1,true)
handler(api,a,host.UserId,1,false)
host.MineReady=false
handler(api,a,host.UserId,1,true)
host.MineReady=true
assert(state(a).Gems==5 and api.RigLevel(host)==1)
local cost=require(game.ReplicatedStorage.ToolCatalog:Clone()).rigs[2].gemCost
api.ChangeCurrency(host,"Gems",15+cost)
handler(api,a,host.UserId,1,true)
handler(api,b,host.UserId,1,true)
for _,p in {host,a,b} do
 assert(state(p).Gems==20 and state(p).RigLevel==2 and api.RigLevel(p)==2)
end
assert(api.Mine(host).rigDepth==0 and api.Mine(a).rigDepth==40)
assert(api.ReturnHome(a)==host and api.ReturnHome(b)==host)
handler(api,a,host.UserId,1,true)
assert(state(a).Gems==90 and state(a).Coins==111 and api.RigLevel(a)==1)
assert(api.save(host,true))
host=player(-5111)
assert(state(host).Gems==20 and api.RigLevel(host)==2 and api.Mine(host).rigDepth==0)
assert(api.Visit(b,host) and state(b).RigLevel==2)
return "PASS: shared pickup, rejection, two requests one debit, guest isolation, save/reload"
