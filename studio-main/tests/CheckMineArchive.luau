-- Run in Studio Play on the server. No external data store writes.
local A=require(game.ServerScriptService.MineArchive)
local a=A.new(1729)
a.volume=783.125
A.write(a,0,0,37,0)
A.write(a,37,15,0,142)
A.write(a,0,16,0,222)
A.write(a,5,3000,8,79)
A.write(a,37,4999,37,0)
A.mark(a,5,399,true)
A.mark(a,5,0,false)
local h=game:GetService("HttpService")
local saved=h:JSONDecode(h:JSONEncode(A.pack(a)))
local b=A.open(saved)
assert(b.seed==1729 and b.last==312 and b.volume==a.volume)
assert(A.status(b,5,399)==2 and A.status(b,5,0)==1 and A.status(b,4,399)==0)
local function check(depth,x,z,expected,liquid)
 local width=depth==0 and 40 or 38
 local row=table.create(width,5)
 local solid=table.create(width,liquid and 0 or 1)
 local water=table.create(width,liquid and 1 or 0)
 A.apply(b,depth,x,row,solid,water)
 local k=z+1+(width-38)/2
 assert((liquid and water or solid)[k]==expected/255)
 assert(row[k]==(expected==0 and 0 or 5))
 if width==40 then assert(row[1]==5 and row[40]==5) end
end
check(0,0,37,0)
check(60,37,0,142)
check(64,0,0,222)
check(12000,5,8,79,true)
check(19996,37,37,0)
A.mark(b,5,0,true)
assert(A.status(A.open(A.pack(b)),5,0)==2)
assert(A.status(A.open(saved),5,0)==1)
saved.pages["0"]["5"]="broken"
assert(not pcall(A.open,saved))
local mock={}
function mock:SetAsync(key,val) self[key]=val end
function mock:GetAsync(key) return self[key] end
local big=A.new(5)
local rng=Random.new(9)
for i=0,21 do
 A.mark(big,i,0,false)
 for j=0,5775 do buffer.writeu32(big.blocks[i],j*4,rng:NextInteger(0,2147483647)) end
end
local large=A.pack(big)
A.stage(big,large,mock,123)
assert(type(large.pages["0"])=="string")
local restored=A.open(large,mock,123)
assert(buffer.tostring(restored.blocks[21])==buffer.tostring(big.blocks[21]))
mock[large.pages["0"]]=nil
assert(not pcall(A.open,large,mock,123))
return "PASS surface, section edges, liquid, 20000-stud floor, deposits, corruption, overflow"
