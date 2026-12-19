-- DTC 1000 ore layout v1
-- Each 64-stud section stores remaining occupancy and two bits per deposit.
-- 255 means unchanged, including the half-full surface. Coordinates are plot-local.
local codec=game:GetService("EncodingService")
local algo=Enum.CompressionAlgorithm.Zstd
local http=game:GetService("HttpService")
local A={}
local cells=38*38*16
local legacyBytes=cells+100
local previousBytes=cells+128
local thousandBytes=cells+256
local bytes=cells+384 -- 1536 two-bit deposit flags.
-- Optional one-bit material override per voxel in sections reached by lava.
-- The original occupancy bytes and deposit flags retain their offsets.
local wetBytes=bytes+cells/8
local function section(a,i)
 local b=a.blocks[i]
 if not b then
  b=buffer.create(bytes)
  buffer.fill(b,0,255,cells)
  a.blocks[i]=b
 end
 a.dirty[i]=true
 return b
end
function A.new(seed)
 return {seed=seed,volume=0,rigDepth=0,damage={},blocks={},dirty={},packed={},pages={},last=0}
end
-- Keep all compressed pages in the first plot's frame. Only the live view rotates.
function A.bindPlot(a,plot)
 local axis=plot.DigSite.Position-plot.Owner.Position
 local facing=if axis.X<0 then (if axis.Z<0 then 0 else 3) else (if axis.Z<0 then 1 else 2)
 if a.originFacing==nil then a.originFacing=facing end
 a.turn=(facing-a.originFacing)%4
 return a.turn
end
-- Inverse quarter-turn, for offsets around the grid centre.
function A.offset(turn,x,z)
 if turn==1 then return z,-x end
 if turn==2 then return -x,-z end
 if turn==3 then return -z,x end
 return x,z
end
local function cell(a,x,z)
 local t=a.turn
 if t==1 then return z,37-x end
 if t==2 then return 37-x,37-z end
 if t==3 then return 37-z,x end
 return x,z
end
function A.write(a,x,y,z,left)
 x,z=cell(a,x,z)
 local i=math.floor(y/16)
 buffer.writeu8(section(a,i),((y%16)*38+x)*38+z,left)
 a.last=math.max(a.last,i)
end
function A.empty(a,x,y,z)
 x,z=cell(a,x,z)
 local b=a.blocks[math.floor(y/16)]
 return b~=nil and buffer.readu8(b,((y%16)*38+x)*38+z)==0
end
function A.flow(a,x,y,z,left)
 x,z=cell(a,x,z)
 local i=math.floor(y/16)
 local b=section(a,i)
 if left>0 and buffer.len(b)==bytes then
  local larger=buffer.create(wetBytes)
  buffer.copy(larger,0,b)
  a.blocks[i]=larger
  b=larger
 end
 local k=((y%16)*38+x)*38+z
 if buffer.len(b)==wetBytes then buffer.writebits(b,bytes*8+k,1,if left>0 then 1 else 0) end
 buffer.writeu8(b,k,left)
 a.last=math.max(a.last,i)
end
-- Two-bit status 3 distinguishes manual relic recovery from old auto-pickups.
function A.mark(a,i,cell,collected,manual)
 local b=section(a,i)
 buffer.writebits(b,cells*8+cell*2,2,if manual and collected then 3 elseif collected then 2 else 1)
end
function A.status(a,i,cell)
 local b=a.blocks[i]
 return b and buffer.readbits(b,cells*8+cell*2,2) or 0
end
-- Do not populate newly introduced ore in a previously excavated tunnel.
function A.wasCleared(a,pos,cx,cz)
 local y=math.floor(-pos.Y/4)
 local b=a.blocks[math.floor(y/16)]
 if not b then return false end
 local x=math.floor((pos.X-cx+76)/4)
 local z=math.floor((pos.Z-cz+76)/4)
 return buffer.readu8(b,((y%16)*38+x)*38+z)==0
end
function A.apply(a,depth,x,row,solid,water)
 local b=a.blocks[math.floor(depth/64)]
 if not b then return end
 local u,v=cell(a,x,0)
 local offset=((depth/4%16)*38+u)*38+v
 local t=a.turn
 local stride=if t==1 then 38 elseif t==2 then -1 elseif t==3 then -38 else 1
 local pad=(#row-38)/2
 for z=1+pad,38+pad do
  local k=offset+(z-1-pad)*stride
  local left=buffer.readu8(b,k)
  if buffer.len(b)==wetBytes and buffer.readbits(b,bytes*8+k,1)==1 then
   row[z],solid[z],water[z]=0,0,left/255
  elseif left~=255 then
   if water[z]>0 then water[z]=left/255 else solid[z]=left/255 end
   if left==0 then row[z]=0 end
  end
 end
end
-- Pack synchronously with the inventory snapshot. Never yield between the two.
function A.pack(a)
 for i in a.dirty do
  a.packed[tostring(i)]=buffer.tostring(codec:Base64Encode(codec:CompressBuffer(a.blocks[i],algo,3)))
  a.pages[tostring(math.floor(i/64))]=nil
 end
 table.clear(a.dirty)
 local pages={}
 for k,v in a.packed do
  local page=tostring(math.floor(tonumber(k)/64))
  pages[page]=pages[page] or {}
  pages[page][k]=v
 end
 -- Sparse deferred damage uses plot-local indices, never world coordinates.
 -- Eight sections per page keep even a completely damaged page under 3 MB.
 local groups={}
 for index in a.damage do
  local id="d"..math.floor(index/(cells*8))
  groups[id]=groups[id] or {}
  table.insert(groups[id],index)
 end
 for id,indices in groups do
  table.sort(indices)
  local b=buffer.create(#indices*12)
  for i,index in indices do
   buffer.writeu32(b,(i-1)*12,index)
   buffer.writef64(b,(i-1)*12+4,a.damage[index])
  end
  pages[id]={damage=buffer.tostring(codec:Base64Encode(codec:CompressBuffer(b,algo,3)))}
 end
 return {version=1,seed=a.seed,originFacing=a.originFacing,volume=a.volume,rigDepth=a.rigDepth,pages=pages}
end
-- Keep typical saves atomic in the profile. Each overflow page is under 2.1 MB
-- even for incompressible data. Publish references only after successful writes.
function A.stage(a,snapshot,store,userId)
 local inline=0
 for id,page in snapshot.pages do
  local size=0
  for _,v in page do size+=#v end
  if inline+size>600000 then
   local cached=a.pages[id]
   if cached and cached.data==http:JSONEncode(page) then
    snapshot.pages[id]=cached.key
   else
    local key="m"..userId.."_"..http:GenerateGUID(false):gsub("-","")
    store:SetAsync(key,page,{userId})
    a.pages[id]={key=key,data=http:JSONEncode(page)}
    snapshot.pages[id]=key
   end
  else
   inline+=size
  end
 end
end
function A.open(saved,store,userId)
 if saved==nil then return A.new(Random.new():NextInteger(1,2000000000)) end
 assert(saved.version==1 and type(saved.seed)=="number" and saved.seed%1==0 and saved.seed>=1 and saved.seed<=2000000000)
 assert(type(saved.volume)=="number" and saved.volume>=0)
 local a=A.new(saved.seed)
 local facing=saved.originFacing
 if type(facing)=="number" and facing%1==0 and facing>=0 and facing<4 then a.originFacing=facing end
 a.volume=saved.volume
 local depth=saved.rigDepth
 if type(depth)=="number" and depth>=0 and depth<=20000 and depth%4==0 then a.rigDepth=depth end
 for id,page in saved.pages do
  if type(page)=="string" then
   local key=page
   assert(key:sub(1,#tostring(userId)+2)=="m"..userId.."_")
   page=assert(store:GetAsync(key))
   a.pages[id]={key=key,data=http:JSONEncode(page)}
  end
  if id:sub(1,1)=="d" then
   local compressed=codec:Base64Decode(buffer.fromstring(page.damage))
   local size=codec:GetDecompressedBufferSize(compressed,algo)
   assert(size%12==0 and size<=cells*8*12)
   local b=codec:DecompressBuffer(compressed,algo)
   for offset=0,size-1,12 do
    local index=buffer.readu32(b,offset)
    local amount=buffer.readf64(b,offset+4)
    assert(index<38*38*5000 and id=="d"..math.floor(index/(cells*8)))
    assert(amount>0 and amount<255)
    a.damage[index]=amount
   end
   continue
  end
  for k,v in page do
   local i=tonumber(k)
   assert(i and i%1==0 and i>=0 and i<=312 and tostring(math.floor(i/64))==id)
   local compressed=codec:Base64Decode(buffer.fromstring(v))
   local size=codec:GetDecompressedBufferSize(compressed,algo)
   local oldBytes=if size==legacyBytes or size==legacyBytes+cells/8 then legacyBytes
    elseif size==thousandBytes or size==thousandBytes+cells/8 then thousandBytes else previousBytes
   local legacy=size==oldBytes or size==oldBytes+cells/8
   assert(legacy or size==bytes or size==wetBytes)
   local b=codec:DecompressBuffer(compressed,algo)
   assert(buffer.len(b)==size)
   if legacy then
    -- Preserve the original flags and shift the optional lava mask past the new slots.
    local expanded=buffer.create(size+bytes-oldBytes)
    buffer.copy(expanded,0,b,0,oldBytes)
    if size>oldBytes then buffer.copy(expanded,bytes,b,oldBytes,cells/8) end
    b=expanded
   end
   a.blocks[i]=b
   a.packed[k]=v
   a.last=math.max(a.last,i)
  end
 end
 return a
end
return A
