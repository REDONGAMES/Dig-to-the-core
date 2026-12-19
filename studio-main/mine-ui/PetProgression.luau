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
   return rank,M.values[rank]-(if rank>native[id] then 1 else 0)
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
