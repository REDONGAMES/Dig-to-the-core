-- Studio Edit. No real player, network request or datastore write.
local site=game.ServerScriptService.SiteController.Source
local menu=game.ReplicatedStorage.PlotAccessMenu.Source
local ui=game.StarterPlayer.StarterPlayerScripts.CoreRebirthUI.Source
local function section(s,a,b)
 local i=assert(s:find(a,1,true),a)
 return s:sub(i,assert(s:find(b,i+1,true),b)-1)
end
local players={}
local viewer={Parent=players,UserId=1}
local host={Parent=players,UserId=2,MineReady=true}
function host:GetAttribute(key) return self[key] end
viewer.GetAttribute=host.GetAttribute
function players:GetPlayers()return {viewer,host}end
local mode,friend="friends",false
local ids={}
function host:IsFriendsWithAsync(id)
 assert(id==1)
 if friend=="fail" then error("mock unavailable") end
 if friend=="wait" then coroutine.yield() return true end
 return friend
end
local hud={
 PlotAccess=function()return {mode=mode,ids=ids}end,
 Host=function(p)return p end
}
local calls,row=0
local visits={FireClient=function(_,p,event,packet)
 assert(p==viewer and event=="state")
 row=packet.roster[1]
 calls+=1
end}
local jobs={}
local schedule={spawn=function(f,...)
 local job=coroutine.create(f)
 assert(coroutine.resume(job,...))
 if coroutine.status(job)=="suspended" then table.insert(jobs,job) end
end}
local build=assert(loadstring("local players,hud,visits,task,ready=...\n"..
 section(site,"local revisions,saving=","local function changed(").."return send,revisions"))
local send,revisions=build(players,hud,visits,schedule,function(p)return p.MineReady end)
local function check(visit,tag)
 send(viewer)
 assert(row.visit==visit and row.friend==tag,mode)
end
check(false,false)
friend=true check(true,true)
friend="fail" check(false,false)
friend="wait" send(viewer)
mode="public" check(true,false)
local last=calls
assert(coroutine.resume(jobs[1]) and calls==last)
mode="friends" send(viewer)
revisions[host]=1
assert(coroutine.resume(jobs[2]) and not row.visit)
mode="private" check(false,false)
mode="list" check(false,false)
ids["1"]="viewer" check(true,false)
host.MineReady=false check(false,false)
assert(menu:find("tab==1 and p.available and p.visit then",1,true))
local restricted=assert(loadstring("local p,LOBBY=...\n"..
 section(ui,"local function visiting()","local function home(").."return visiting"))
assert(not restricted(viewer,false)())
viewer.VisitingUserId=host.UserId
assert(restricted(viewer,false)() and not restricted(viewer,true)())
assert(ui:find('if mode~="confirm" or visiting() then return end',1,true))
assert(ui:find('GetAttributeChangedSignal("VisitingUserId")',1,true))
local ready=assert(loadstring("local p,visiting=... local known,funded,cap=true,true,false local R={goal=function()return 16000 end}\n"..
 section(ui,"local ready=known","if mode==\"tiers\"").."return ready"))
viewer.BestDigDepth=20000
assert(not ready(viewer,restricted(viewer,false)))
viewer.VisitingUserId=nil
assert(ready(viewer,restricted(viewer,false)))
viewer.BestDigDepth=0
assert(not ready(viewer,restricted(viewer,false)))
return "PASS visit permissions, stale responses, friendship failure and rebirth ownership"
