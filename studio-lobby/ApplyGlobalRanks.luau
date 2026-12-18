-- Install in both mine and lobby Studio Edit. ApplyGlobalRankUI runs in the lobby afterwards.
local lobby=game.PlaceId==85006610134536
assert((lobby or game.PlaceId==101836088541822) and not game.RunService:IsRunning())
local server=game.ServerScriptService
local pending={}
local function patch(obj,old,new)
 local s=pending[obj] or obj.Source
 if s:find(new,1,true) then return end
 local i,j=s:find(old,1,true)
 assert(i and not s:find(old,j+1,true),obj.Name.." missing or duplicate "..old)
 pending[obj]=s:sub(1,i-1)..new..s:sub(j+1)
end
local function stage(class,name,source)
 local obj=server:FindFirstChild(name) or Instance.new(class)
 assert(obj:IsA(class))
 obj.Name=name
 pending[obj]=source
end
if lobby then
 local wallet=server.DTCWalletRead
 patch(wallet,[===[   if valid(d.Clears) then p:SetAttribute("Clears",d.Clears) end]===],[===[   p:SetAttribute("Clears",math.max(valid(d.Clears) and d.Clears or 0,valid(d.BestDepth) and d.BestDepth>=20000 and 1 or 0))
   if valid(d.MinePlaySeconds) then p:SetAttribute("MinePlaySeconds",d.MinePlaySeconds) end]===])
else
 local data,service=server.HUDData,server.HUDService
 patch(data,[===[ data.BestDepth=data.BestDepth or 0]===],[===[ data.BestDepth=data.BestDepth or 0
 data.Clears=math.max(integer(data.Clears) and data.Clears or 0,data.BestDepth>=20000 and 1 or 0)
 data.MinePlaySeconds=integer(data.MinePlaySeconds) and data.MinePlaySeconds or 0]===])
 patch(data,[===[mine=mine,last=os.time(),session=session]===],[===[mine=mine,last=os.time(),session=session,joined=time()]===])
 patch(data,[===[    local snapshot=H:JSONDecode(H:JSONEncode(s.home))]===],[===[    local snapshot=H:JSONDecode(H:JSONEncode(s.home))
    snapshot.MinePlaySeconds=(s.home.MinePlaySeconds or 0)+math.floor(time()-s.joined)
    snapshot.Clears=math.max(snapshot.Clears or 0,snapshot.BestDepth>=20000 and 1 or 0)]===])
 patch(data,[===[   if ok and res then success=true s.last=os.time() pl:SetAttribute("LastSaveTime",s.last) break end]===],[===[   if ok and res then
    success=true
    s.last=os.time()
    pl:SetAttribute("LastSaveTime",s.last)
    local saved=res.data
    s.stats={uid=pl.UserId,Wealth=saved.LifetimeCoins or saved.Coins,Rebirth=saved.Rebirth or saved.Rebirths or 0,
     Clears=saved.Clears,Playtime=saved.MinePlaySeconds}
    if typeof(pl)=="Instance" then
     local ranks=game.ServerScriptService:FindFirstChild("GlobalRankIndex")
     if ranks then pcall(function()
      local record=require(ranks).record
      if record then record(pl.UserId,pl.DisplayName,s.stats) end
     end) end
    end
    break
   end]===])
 patch(data,[===[function api.Close()]===],[===[function api.SavedRanks(pl)
 local s=profiles[pl]
 return s and s.stats
end
function api.Close()]===])
 patch(data,[===[ while n>0 or next(loading) or next(profiles) do task.wait(.1) end]===],[===[ while n>0 or next(loading) or next(profiles) do task.wait(.1) end
 if not studio and game.ServerScriptService:FindFirstChild("GlobalRankIndex") then
  local ranks=require(game.ServerScriptService.GlobalRankIndex)
  if ranks.finish then ranks.finish() end
 end]===])
 patch(service,[===[pcall(function() Teleport:TeleportAsync(config.LobbyPlaceId,{pl}) end)]===],[===[pcall(function()
   local options=Instance.new("TeleportOptions")
   options:SetTeleportData({DTCStats1=api.SavedRanks(pl)})
   Teleport:TeleportAsync(config.LobbyPlaceId,{pl},options)
  end)]===])
end
stage("ModuleScript","GlobalRankIndex",[====[-- One bounded index per universe. Exact decimal strings avoid floating-point ties.
local Rank={keys={"Clears","Rebirth","Wealth","Support","Playtime"}}
local function digits(v)
 if type(v)=="number" and v>=0 and v%1==0 and v<=9007199254740991 then v=string.format("%.0f",v) end
 if type(v)~="string" or #v>61 or not v:match("^%d+$") then return end
 v=v:gsub("^0+","")
 if v~="" then return v end
end
local function greater(a,b)
 if #a~=#b then return #a>#b end
 return a>b
end
function Rank.add(board,key,id,name,score)
 local value=digits(score)
 if not value or type(id)~="number" or id<=0 or id%1~=0 or type(name)~="string" or name=="" then return false end
 local list=board[key] or {}
 board[key]=list
 for i,row in ipairs(list) do
  if row.id==id then
   if not greater(value,row.value) then return false end
   table.remove(list,i)
   break
  end
 end
 local entry={id=id,name=name,value=value}
 local pos=#list+1
 for i,row in ipairs(list) do
  if greater(value,row.value) or (value==row.value and id<row.id) then pos=i break end
 end
 if pos>30 then return false end
 table.insert(list,pos,entry)
 if #list>30 then table.remove(list) end
 return true
end
function Rank.merge(base,delta)
 local out={}
 local dirty=false
 for _,key in ipairs(Rank.keys) do
  out[key]={}
  for _,r in ipairs(base and base[key] or {}) do Rank.add(out,key,r.id,r.name,r.value) end
  for _,r in ipairs(delta and delta[key] or {}) do
   if Rank.add(out,key,r.id,r.name,r.value) then dirty=true end
  end
 end
 return out,dirty
end
function Rank.clock(old,token,elapsed,mine,now)
 old=old or {lobby=0,mine=0,sessions={}}
 local prior=old.sessions[token]
 old.lobby+=math.max(0,elapsed-(prior and prior.seconds or 0))
 old.mine=math.max(old.mine,mine)
 old.sessions[token]={seconds=math.max(elapsed,prior and prior.seconds or 0),at=now}
 for k,v in old.sessions do if v.at<now-86400 then old.sessions[k]=nil end end
 return old
end
function Rank.fromJoin(join,id)
 if join.SourceGameId~=10785962084 or join.SourcePlaceId~=101836088541822 then return end
 local stats=type(join.TeleportData)=="table" and join.TeleportData.DTCStats1
 if type(stats)~="table" or stats.uid~=id then return end
 -- Only cumulative, display-only data. Never grant currency or restore a save here.
 local result={}
 for _,key in {"Wealth","Rebirth","Clears","Playtime"} do
  local value=digits(stats[key])
  if value and (key=="Wealth" or #value<=10) then result[key]=value end
 end
 return result
end
return Rank]====])
stage("Script","GlobalRankPublisher",[====[-- Shared server publisher for the lobby and mine. Studio uses memory only.
local players=game:GetService("Players")
local http=game:GetService("HttpService")
local studio=game:GetService("RunService"):IsStudio()
local lobby=game.PlaceId==85006610134536
local Rank=require(script.Parent.GlobalRankIndex)
local mineStore="DTC_Mine_HUD16_v1"
local db=not studio and game:GetService("DataStoreService"):GetDataStore(lobby and "DTC_LobbyRank_v1" or mineStore)
local summaryKey="GlobalTop_v1"
local folder=game.ReplicatedStorage:FindFirstChild("GlobalRankings") or Instance.new("Folder")
folder.Name="GlobalRankings"
folder.Parent=game.ReplicatedStorage
local snapshot,pending={},{}
local busy,closing,loaded=false,false,false
local function show(board)
 if not lobby then return end
 for _,key in ipairs(Rank.keys) do
  local list=board[key]
  local raw=list and #list>0 and http:JSONEncode(list) or "[]"
  if folder:GetAttribute(key)~=raw then folder:SetAttribute(key,raw) end
 end
end
local function submit(k,id,name,value)
 if Rank.add(pending,k,id,name,value) and lobby and loaded then show((Rank.merge(snapshot,pending))) end
end
local function flush()
 if busy then return end
 busy=true
 local batch=pending
 pending={}
 local ok,result=pcall(function()
  local merged,changed=Rank.merge(snapshot,batch)
  if not db then return merged end
  if not changed then return db:GetAsync(summaryKey) or {} end
  local latest
  local saved=db:UpdateAsync(summaryKey,function(old)
   local dirty
   latest,dirty=Rank.merge(old,batch)
   if dirty then return latest end
   return nil
  end)
  return saved or latest
 end)
 if ok and result then
  snapshot=Rank.merge(snapshot,result)
  loaded=true
 else
  pending=Rank.merge(pending,batch)
  warn("Global ranking refresh deferred")
 end
 if loaded then show((Rank.merge(snapshot,pending))) end
 busy=false
end
-- The mine only publishes successfully committed profile snapshots.
if not lobby then
 Rank.record=function(id,name,stats)
  for _,k in {"Wealth","Rebirth","Clears","Playtime"} do submit(k,id,name,stats[k]) end
 end
 Rank.finish=function()
  closing=true
  while busy do task.wait(.1) end
  flush()
  if next(pending) then task.wait(1) flush() end
 end
 task.spawn(function()
  while not closing do
   if next(pending) then flush() end
   task.wait(40+math.random(0,10))
  end
 end)
 return
end
local sessions={}
local function sample(p,s)
  submit("Support",p.UserId,p.DisplayName,p:GetAttribute("Support"))
  submit("Wealth",p.UserId,p.DisplayName,p:GetAttribute("LifetimeCoins"))
  submit("Clears",p.UserId,p.DisplayName,p:GetAttribute("Clears"))
  submit("Rebirth",p.UserId,p.DisplayName,p:GetAttribute("Rebirth"))
  s.mine=math.max(s.mine,p:GetAttribute("MinePlaySeconds") or 0)
end
local function clock(p,s)
 while s.busy do task.wait(.1) end
 s.busy=true
 local elapsed=math.floor((s.stop or time())-s.start)
 local now=os.time()
 local function update(old) return Rank.clock(old,s.token,elapsed,s.mine,now) end
 local ok,v
 for i=1,3 do
  ok,v=pcall(function()
   if db then return db:UpdateAsync("time_"..p.UserId,update) end
   return update(s.memory)
  end)
  if ok and v then break end
  task.wait(i)
 end
 if ok and v then
  s.memory=v
  submit("Playtime",p.UserId,p.DisplayName,v.lobby+v.mine)
 else warn("Playtime save deferred",p.UserId) end
 s.busy=false
end
local function join(p)
 if sessions[p] then return end
 local s={start=time(),token=http:GenerateGUID(false),mine=0}
 sessions[p]=s
 do
  local info=Rank.fromJoin(p:GetJoinData(),p.UserId)
  if info then
   for _,k in {"Wealth","Rebirth","Clears"} do submit(k,p.UserId,p.DisplayName,info[k]) end
   s.mine=tonumber(info.Playtime) or 0
  end
 end
 local function changed() if not s.stop then sample(p,s) end end
 for _,k in {"Support","LifetimeCoins","Rebirth","Clears","MinePlaySeconds"} do
  p:GetAttributeChangedSignal(k):Connect(changed)
 end
 changed()
 task.spawn(clock,p,s)
end
local function leave(p)
 local s=sessions[p]
 if not s or s.stop then return end
 s.stop=time()
 sample(p,s)
 clock(p,s)
 sessions[p]=nil
end
-- Advance the current server's display between durable clock updates.
task.spawn(function()
 while not closing do
  task.wait(5)
  for p,s in sessions do
   if not s.stop and s.memory then
    local v=s.memory
    local prior=v.sessions[s.token]
    local delta=math.max(0,math.floor(time()-s.start)-(prior and prior.seconds or 0))
    submit("Playtime",p.UserId,p.DisplayName,v.lobby+math.max(v.mine,s.mine)+delta)
   end
  end
 end
end)
players.PlayerAdded:Connect(join)
players.PlayerRemoving:Connect(leave)
for _,p in players:GetPlayers() do task.spawn(join,p) end
local function importMine()
 if studio or not http.HttpEnabled then return end
 local ok,key=pcall(http.GetSecret,http,"DTC_MINE_READ")
 if not ok then folder:SetAttribute("MineMirror","unavailable") return end
 local success=pcall(function()
  local url="https://apis.roblox.com/cloud/v2/universes/10785962084/data-stores/"..mineStore.."/entries/"..summaryKey
  local res=http:RequestAsync({Method="GET",Url=url,Headers={["x-api-key"]=key}})
  assert(res.Success)
  local board=http:JSONDecode(res.Body).value
  if type(board)=="string" then board=http:JSONDecode(board) end
  assert(type(board)=="table")
  for _,k in {"Wealth","Rebirth","Clears","Playtime"} do
   for _,row in ipairs(board[k] or {}) do submit(k,row.id,row.name,row.value) end
  end
 end)
 folder:SetAttribute("MineMirror",success and "ok" or "unavailable")
end
task.spawn(function()
 flush()
 task.wait(5)
 while not closing do
  importMine()
  flush()
  task.wait(60+math.random(0,10))
  if closing then break end
  for p,s in sessions do if not s.stop then task.spawn(clock,p,s) end end
 end
end)
game:BindToClose(function()
 closing=true
 local deadline=time()+24
 do
  for p in sessions do task.spawn(leave,p) end
  while next(sessions) and time()<deadline do task.wait(.1) end
 end
 while busy and time()<deadline do task.wait(.1) end
 flush()
 if next(pending) and time()<deadline then task.wait(1) flush() end
end)]====])
for obj,s in pending do
 if loadstring then local fn,err=loadstring(s) assert(fn,obj.Name.." "..tostring(err)) end
end
for obj,s in pending do
 if obj.Source~=s then obj.Source=s end
 obj.Parent=server
end
