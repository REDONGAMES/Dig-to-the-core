-- Run in Studio Edit. Two isolated server caches share an in-memory mock store.
assert(not game.RunService:IsRunning())
local server=game.ServerScriptService
local Rank=require(server.GlobalRankIndex:Clone())
local source=server.GlobalRankPublisher.Source
local code=source:sub(assert(source:find("local snapshot,pending",1,true)),assert(source:find("-- The mine only",1,true))-1)
local start=assert(loadstring([==[
local Rank,db=...
local http=game:GetService("HttpService")
local lobby=true
local folder=Instance.new("Folder")
local summaryKey="test"
]==]..code.."\nreturn submit,flush,folder"))
local db={}
function db:GetAsync(k) return self[k] end
function db:UpdateAsync(k,fn)
 if self.fail then error("simulated outage") end
 local x=fn(self[k])
 if x then self[k]=x end
 return x
end
local a,flushA,one=start(Rank,db)
local b,flushB,two=start(Rank,db)
flushA() flushB()
for i=1,41 do
 a("Wealth",i,"Miner"..i,"10000000000000000000000000000"..(100+i))
 b("Support",i,"Miner"..i,100+i)
end
b("Wealth",40,"Miner40","9")
a("Clears",3,"Miner3",1)
a("Rebirth",3,"Miner3",0)
flushB() flushA() flushB()
local function read(f,k) return game.HttpService:JSONDecode(f:GetAttribute(k)) end
for _,f in {one,two} do
 local rich=read(f,"Wealth")
 assert(#rich==30 and rich[1].id==41 and rich[30].id==12)
 assert(read(f,"Support")[1].id==41 and read(f,"Clears")[1].value=="1" and #read(f,"Rebirth")==0)
end
db.fail=true
b("Support",1,"Offline",999)
flushB()
db.fail=false
flushB() flushA()
assert(read(one,"Support")[1].name=="Offline")
local row=Rank.clock(nil,"alpha",120,350,100)
row=Rank.clock(row,"alpha",120,350,101)
row=Rank.clock(row,"beta",40,200,102)
assert(row.lobby+row.mine==510)
local join={SourceGameId=10785962084,SourcePlaceId=101836088541822,TeleportData={DTCStats1={uid=1,Playtime=90,Support=999,Wealth="123456789012345678901"}}}
assert(not Rank.fromJoin(join,2))
local result=Rank.fromJoin(join,1)
assert(result.Playtime=="90" and not result.Support and result.Wealth=="123456789012345678901")
join.SourceGameId=1 assert(not Rank.fromJoin(join,1))
one:Destroy() two:Destroy()
return "PASS: 2 servers, top 30, offline, retry, exact decimal order, clock, join checks"
