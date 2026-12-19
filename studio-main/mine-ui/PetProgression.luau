-- DTC double shop prices v1
-- Tier numbers are gameplay grades. Skins never change the grade or the count.
local M={}
M.names={"일반","희귀","초희귀","영웅","신화","전설"}
M.values={5,8,10,12,15,20}
M.first={0,8,13,18,23,27,30}
M.machines={
 {name="새싹",price=500,weights={7000,2200,600,160,35,5},color="1B966A"},
 {name="수정",price=75000,weights={1500,3500,3000,1500,450,50},color="1672C1"},
 {name="왕관",price=5000000,weights={0,0,3500,4000,2000,500},color="8349D2"},
}
local native={}
for rank=1,6 do
 for i=M.first[rank],M.first[rank+1]-1 do native["pet"..i]=rank end
end
M.native=native
local roles={"Speed","Move","Bag","Focus","Sale","Resist","Luck","Cool",
 "Cool","Resist","Speed","Bag","Sale","Heat","Focus","Luck","Move","Rig",
 "Heat","Bag","Rig","Range","Sale","Rig","Speed","Range","Luck","Resist","Speed","Sale"}
local secondary={pet27="Heat",pet28="Range",pet29="Luck"}
local labels={Speed="채굴 속도 +",Move="이동 속도 +",Bag="가방 용량 +",Focus="복귀 시간 −",Sale="직접 판매 +",Resist="과열 피해 −",Luck="광석 코인 2배 확률 +",Cool="냉각 속도 +",Heat="온도 상승 −",Rig="시추 수익 +",Range="채굴 반경 +"}
local weights={Speed=.6,Range=.25,Move=.8,Luck=.5,Sale=.75}
local caps={Speed=24,Range=10,Move=32,Luck=20,Sale=30,Rig=40,Heat=40,Cool=40,Resist=40,Bag=40,Focus=40}
function M.effect(id,rank)
 local key=roles[tonumber(id:sub(4))+1]
 local power=M.values[rank]
 local v=math.max(1,math.round(power*(weights[key] or 1))-(rank>native[id] and 1 or 0))
 if key=="Range" then v=power/4-(rank>native[id] and .25 or 0) end
 if key=="Luck" then v=power/2-(rank>native[id] and .5 or 0) end
 if key=="Speed" then v=math.round(power*6)/10-(rank>native[id] and .6 or 0) end
 local sub=secondary[id]
 return key,v,sub,({pet27=8,pet28=4,pet29=8})[id]
end
function M.describe(id,rank,sep,d)
 local k,n,b,v=M.effect(id,rank)
 local function line(key,num)
  local info=labels[key]..num.."%"
  if d and M.bonuses(d)[key]>=caps[key] then info..=" (합산 한도 "..caps[key].."%)" end
  return info
 end
 return line(k,n)..(b and ((sep or " · ")..line(b,v)) or "")
end
function M.bonuses(d)
 local totals={}
 for k in caps do totals[k]=0 end
 for _,id in ipairs(d.Equipped or {}) do
  local rank=M.best(d,id)
  if rank>0 then
   local k,n,b,v=M.effect(id,rank)
   totals[k]+=n
   if b then totals[b]+=v end
  end
 end
 for k,n in totals do totals[k]=math.min(n,caps[k]) end
 return totals
end
function M.valid(d)
 if d.PetRevision~=nil and (type(d.PetRevision)~="number" or d.PetRevision%1~=0 or d.PetRevision<0) then return false end
 if d.PetStacks==nil then return true end
 if type(d.PetStacks)~="table" then return false end
 for id,row in d.PetStacks do
  if not native[id] or not d.Pets[id] or type(row)~="table" then return false end
  local total=0
  for k,count in row do
   local r=type(k)=="string" and tonumber(k)
   if not r or r%1~=0 or tostring(r)~=k or r<native[id] or r>6 then return false end
   if type(count)~="number" or count<1 or count%1~=0 or count>9007199254740991 then return false end
   total+=count
  end
  if total==0 then return false end
 end
 return true
end
function M.count(d,id,rank)
 local row=d.PetStacks and d.PetStacks[id]
 if row then return row[tostring(rank)] or 0 end
 return if d.Pets[id] and native[id]==rank then 1 else 0
end
function M.best(d,id)
 for rank=6,1,-1 do
  if M.count(d,id,rank)>0 then
   local _,value=M.effect(id,rank) return rank,value
  end
 end
 return 0,0
end
function M.add(d,id)
 local rank=native[id]
 if not rank then return false end
 local n=M.count(d,id,rank)
 d.PetStacks=d.PetStacks or {}
 local row=d.PetStacks[id] or {}
 row[tostring(rank)]=n+1
 d.PetStacks[id]=row
 d.Pets[id]=true
 d.PetRevision=(d.PetRevision or 0)+1
 return true
end
function M.fuse(d,id,rank)
 if not native[id] or type(rank)~="number" or rank%1~=0 or rank<native[id] or rank>=6 then return false end
 local n=M.count(d,id,rank)
 if n<5 then return false end
 local row=d.PetStacks[id]
 row[tostring(rank)]=if n==5 then nil else n-5
 row[tostring(rank+1)]=(row[tostring(rank+1)] or 0)+1
 d.PetRevision=(d.PetRevision or 0)+1
 return true
end
function M.draw(d,station,rng,cash)
 local machine=M.machines[station]
 if not machine or cash.less(d.Coins,machine.price) then return end
 local roll=rng:NextInteger(1,10000)
 for rank,weight in ipairs(machine.weights) do
  roll-=weight
  if roll<=0 then
   local id="pet"..rng:NextInteger(M.first[rank],M.first[rank+1]-1)
   d.Coins=cash.sub(d.Coins,machine.price)
   M.add(d,id)
   return id,rank
  end
 end
end
local economy=require(game.ReplicatedStorage.ToolCatalog).cash
for _,machine in M.machines do machine.price=economy.purchasePrice(machine.price) end


return M
