-- Lobby Edit. Test offline records without changing server rankings or live player data.
assert(game.PlaceId==85006610134536 and not game:GetService("RunService"):IsRunning())
local src=game.StarterPlayer.StarterPlayerScripts.Aurum_client.Source
local a=assert(src:find("-- GlobalRankDisplayV1",1,true))
local b=assert(src:find("local accents=",a,true))
local decode,fill=assert(loadstring([==[
local pl={UserId=7002}
local hex=Color3.fromHex
local white,light=Color3.new(1,1,1),Color3.new(.8,.8,.8)
]==]..src:sub(a,b-1).."return rankDecode,fill"))()
local json=game:GetService("HttpService")
local records={}
for j=1,31 do records[j]={id=7000+j,name="Offline"..j,value=tostring(100-j)} end
records[1].value="123456789012345678901234567890"
records[2].value="123400"
local rows=decode("Wealth",json:JSONEncode(records))
assert(#rows==30 and not rows[31])
local list={}
for j=1,30 do list[j]={{},{}} end
fill(list,rows)
assert(list[1][1].Text=="Offline1" and list[1][2].Text=="123.45Oc")
assert(list[2][1].TextColor3==Color3.fromHex("65eed8") and list[2][2].Text=="123.4K")
assert(list[30][1].Text=="Offline30")
local one='[{"id":401,"name":"오프라인","value":"90061"}]'
assert(decode("Playtime",one)[1].display=="25:01:01")
assert(decode("Support",one)[1].display=="90,061 R$")
for _,key in {"Clears","Rebirth"} do assert(decode(key,one)[1].display=="90061") end
fill(list,decode("Wealth",nil))
assert(list[1][1].Text=="불러오는 중…" and list[30][1].Text=="—")
assert(decode("Support","[]").status=="아직 기록 없음")
for _,raw in {"[", "{}", "[null]", '[{"id":1,"name":"bad","value":"NaN"}]'} do
 local invalid=decode("Rebirth",raw)
 assert(invalid.status and not invalid[1])
end
assert(src:find('rankings(surface,key,true)',1,true) and src:find('rankings(frame,categories[i],false)',1,true))
assert(src:find("Wealth='누적 금액'",1,true))
return "PASS: top 30, offline, local highlight, 30-digit money, time, support, counts, empty and malformed"
