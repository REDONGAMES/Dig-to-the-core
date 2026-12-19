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
local data=server.HUDData.Source:gsub('Instance%.new%("RemoteEvent"%)','{OnServerEvent={Connect=function() end},FireClient=function() end}')
data=data:gsub('WaitForChild%("ToolCatalog"%)','WaitForChild("ToolCatalog"):Clone()')
data=data:gsub("script%.Parent%.RewardBook","game.ServerScriptService.RewardBook")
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
 function p:GetAttribute(k)return self[k]end
 function p:SetAttribute(k,v)self[k]=v end
 function p:GetJoinData()return {} end
 function p:Kick(msg)error(msg)end
 api.load(p)
 return p
end
local function state(p)return game.HttpService:JSONDecode(p.HUD16State)end
local p=player(7111)
api.ChangeCurrency(p,"Coins",135)
assert(api.RecordDig(p,19999))
assert(api.save(p,false))
assert(api.SavedRanks(p).Clears==0)
assert(api.RecordDig(p,20000))
assert(not api.RecordDig(p,20000))
assert(api.save(p,false))
local stats=api.SavedRanks(p)
assert(stats.Wealth==135 and stats.Clears==1 and stats.Rebirth==0)
assert(api.save(p,true))
p=player(7111)
assert(api.save(p,false))
assert(api.SavedRanks(p).Clears==1)
return stats
