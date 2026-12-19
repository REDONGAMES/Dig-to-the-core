-- Studio Edit only. Exercise the real save loop with an in-memory lock and clock.
assert(not game.RunService:IsRunning())
local source=game.ServerScriptService.HUDData.Source
local start=assert(source:find("local shutdownDeadline",1,true))
local stop=assert(source:find("local function get(pl)",start,true))
local run=assert(loadstring([==[
local api,profiles,P,store={},{},{},{}
local H={}
function H:JSONEncode(t) return table.clone(t) end
function H:JSONDecode(t) return table.clone(t) end
local Archive={pack=table.clone,stage=function()end}
local rebirth={count=function(n)return n or 0 end}
local now,closing=500,false
local function time() return now end
local os={time=time,clock=time}
local task={wait=function(t) now+=t end}
local function warn()end
local profile,record,calls,failing,steal,shutting
local p={UserId=123,Parent=P}
function p:SetAttribute(k,v) self[k]=v end
function p:Kick(reason)self.reason=reason end
]==]..source:sub(start,stop-1)..[==[
local function reset()
 now,shutdownDeadline=500,nil
 calls,failing,steal,shutting=0,0,false,false
 profile={home={Rebirth=1,BestDepth=420,Coins=25,MinePlaySeconds=14},
  joined=490,mine={volume=123},guests={},session="mine",last=300}
 profiles[p]=profile
 record={data={Rebirth=1,BestDepth=400},lock="mine",expiry=450}
end
function store:UpdateAsync(key,transform)
 assert(key=="u123")
 calls+=1
 if shutting and calls==2 then shutdownDeadline=now+22 end
 if calls<=failing then
  if steal then record.lock="other" end
  error("temporary failure")
 end
 local nextValue=transform(record)
 if nextValue then record=nextValue end
 return nextValue
end
reset()
assert(api.save(p,false) and calls==1 and record.expiry==650)
assert(record.data.BestDepth==420 and record.mine.volume==123)
reset()
record.lock="other"
assert(not api.save(p,true) and calls==1 and record.lock=="other" and record.data.BestDepth==400)
reset()
record.data.Rebirth=2
assert(not api.save(p,true) and calls==1 and record.data.Rebirth==2)
reset()
failing=5
assert(api.save(p,true) and calls==6 and not record.lock and not profiles[p])
assert(record.data.MinePlaySeconds==24 and record.data.Coins==25)
reset()
failing,steal=1,true
assert(not api.save(p,true) and calls==2 and record.lock=="other")
reset()
failing,shutting=math.huge,true
assert(not api.save(p,true) and now<=523 and calls>=4 and not profiles[p])
reset()
failing=math.huge
assert(not api.save(p,true) and now==680 and calls<50)
reset()
failing=3
assert(not api.save(p,false) and calls==3 and profiles[p]==profile)
assert(api.save(p,true) and not record.lock and record.data.Coins==25)
return "PASS: 8 save recovery cases"
]==]))
return run()
