-- Run in Studio Edit. No real player, inventory, remotes or terrain writes.
assert(not game.RunService:IsRunning())
local src=game.ServerScriptService.DigServer.DepositLayout.Source
local first=assert(src:find("local pendingOre=",1,true))
local last=assert(src:find("-- Recheck exposed ores",first,true))
local sweep=assert(src:find("function M.sweep(",last,true))
local finish=assert(src:find("function M.reveal(",sweep,true))
local icons=game.StarterPlayer.StarterPlayerScripts.FirstHUD.Source:match("local indices=(%b{})")
local map=assert(loadstring("return "..icons))()
local catalog=require(game.ReplicatedStorage.OreCatalog:Clone())
for _,item in catalog.list do assert(map[item.mesh],item.mesh) end
return assert(loadstring([==[
local catalog=...
local player={Parent=game.Players}
local sent={}
local action={}
function action:FireClient(p,msg,data)
 assert(p==player and msg=="oresMined")
 table.insert(sent,data)
end
local game={Players=game.Players,ReplicatedStorage={HUD16Action=action}}
local hud={IsMineAdmin=function() return true end}
function hud.Collect(_,e) return e.ok end
function hud.CollectLayer(_,batch) for _,e in batch do e.collected=e.ok end end
local archive={mark=function() end}
local M={}
]==]..src:sub(first,last-1)..src:sub(sweep,finish-1)..[==[
local function ore(ok)
 return {ok=ok,name="Iron",pos=Vector3.new(1,-318,2),units=3}
end
award({},ore(false),0,player,true)
award({},ore(true),0,player,true,function() return true end)
award({},{name="Relic",ok=true},0,player)
award({},{name="Iron",previouslyGranted=true},0,player)
task.wait()
assert(#sent==0)
award({},ore(true),0,player,true)
award({},ore(true),0,player)
task.wait()
assert(#sent==1 and sent[1].total==6 and #sent[1].items==2)
assert(sent[1].items[1].pos==ore(true).pos)
local list={ore(false)}
for i=1,20 do table.insert(list,ore(true)) end
M.sweep({owner=player,layouts={[4]=list},archive={}},300,340,player)
task.wait()
assert(#sent==2 and sent[2].total==60 and #sent[2].items==6)
return "PASS: atlas, pickup, rejected/auto-sold/replayed awards, grouped master dig"
]==]))(catalog)
