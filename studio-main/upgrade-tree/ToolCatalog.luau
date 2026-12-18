-- All purchase rows and server-side prerequisites use the same ordered tracks.
-- Preserve small numeric saves. Large balances travel as canonical decimal strings
-- so DataStore, JSON and remotes never round a player's last coins.
local cash={}
local function digits(n)
 return if type(n)=="string" then n else string.format("%.0f",n)
end
function cash.valid(n)
 if type(n)=="number" then return n>=0 and n<=9007199254740991 and n==math.floor(n) end
 return type(n)=="string" and #n>=15 and #n<=60 and n:match("^[1-9]%d*$")~=nil
end
local function pack(s)
 local clean=s:gsub("^0+","")
 if #clean<15 then return tonumber(clean) or 0 end
 return clean
end
function cash.less(a,b)
 local x,y=digits(a),digits(b)
 return if #x==#y then x<y else #x<#y
end
local function combine(a,b,sign)
 local x,y=digits(a),digits(b)
 local carry,result=0,""
 for i=0,math.max(#x,#y)-1 do
  local left=if i<#x then string.byte(x,#x-i)-48 else 0
  local right=if i<#y then string.byte(y,#y-i)-48 else 0
  local n=left+right*sign+carry
  result=string.char(48+n%10)..result
  carry=math.floor(n/10)
 end
 assert(carry>=0,"Negative balance")
 return pack(if carry==1 then "1"..result else result)
end
function cash.add(a,b) return combine(a,b,1) end
function cash.sub(a,b) return combine(a,b,-1) end
function cash.times(price,count)
 local sum=0
 while count>0 do
  if count%2==1 then sum=cash.add(sum,price) end
  count=math.floor(count/2)
  if count>0 then price=cash.add(price,price) end
 end
 return sum
end
local units={"","K","M","B","T","Qa","Qi","Sx","Sp","Oc","No","Dc"}
function cash.format(n)
 local s=digits(n)
 local unit=math.floor((#s-1)/3)
 if unit==0 then return s end
 local k=#s-unit*3
 local decimals=s:sub(k+1,k+2):gsub("0+$","")
 return s:sub(1,k)..(decimals=="" and "" or "."..decimals)..(units[unit+1] or "e"..unit*3)
end


local shop={
 cash=cash,
 tracks={
  {"Spade","LargeSpade","PowerSpade"},
  {"Pick","Steel","DiamondPick","Piston","Truss","Griffin","Caldera","Eclipse"},
  {"Drill","TurboDrill","CoreDrill","TriCone","Scarab","Glacier","Inferno","Gravity"},
  {"Pulse","Coil","Prism","Flywheel","Manta","Furnace","Sol","Rift"},
 },
 tools={
  Master={name="마스터 곡괭이",cost=0,soil=4.5,rock=4.5,interval=.4},
  Spade={name="일반 삽",cost=0,soil=2.7,rock=2.25},
  LargeSpade={name="큰 삽",cost=300,soil=3.24,rock=2.52},
  PowerSpade={name="강화 삽",cost=2000,soil=3.87,rock=2.79},
  Pick={name="플린트 곡괭이",model=1,cost=1200,soil=1.84,rock=2.2,liquid=1.6},
  Steel={name="매톡 곡괭이",model=2,cost=45000,soil=2.08,rock=2.52,liquid=1.84},
  DiamondPick={name="크레센트 곡괭이",model=3,cost=350000,soil=2.4,rock=2.96,liquid=2.08},
  Piston={name="피스톤 곡괭이",model=4,cost=1500000,soil=2.72,rock=3.44,liquid=2.32},
  Truss={name="트러스 곡괭이",model=5,cost=30000000,soil=3.04,rock=4,liquid=2.56},
  Griffin={name="그리핀 곡괭이",model=6,cost=3000000000,soil=3.36,rock=4.64,liquid=2.88},
  Caldera={name="칼데라 곡괭이",model=7,cost=2000000000000,soil=3.68,rock=5.36,liquid=3.2},
  Eclipse={name="이클립스 곡괭이",model=8,cost="2500000000000000",soil=4,rock=6.16,liquid=3.52},
  Drill={name="크랭크 드릴",model=9,cost=8000000,soil=1.98,rock=2.25,liquid=1.98},
  TurboDrill={name="보일러 드릴",model=10,cost=600000000,soil=2.25,rock=2.7,liquid=2.25},
  CoreDrill={name="해머 드릴",model=11,cost=12000000000,soil=2.61,rock=3.15,liquid=2.52},
  TriCone={name="트라이콘 드릴",model=12,cost=350000000000,soil=2.97,rock=3.6,liquid=2.79},
  Scarab={name="스카라브 드릴",model=13,cost="600000000000000",soil=3.33,rock=4.23,liquid=3.06},
  Glacier={name="글레이셔 드릴",model=14,cost="1600000000000000",soil=3.69,rock=4.95,liquid=3.42},
  Inferno={name="인페르노 드릴",model=15,cost="3500000000000000",soil=4.05,rock=5.76,liquid=3.78},
  Gravity={name="그래비티 드릴",model=16,cost="11000000000000000",soil=4.41,rock=6.57,liquid=4.14},
  Pulse={name="펄스 레일건",model=17,cost=2800,soil=1.8,rock=1.8,liquid=2.93},
  Coil={name="코일 레일건",model=18,cost=120000000,soil=2.07,rock=2.07,liquid=3.56},
  Prism={name="프리즘 레일건",model=19,cost=60000000000,soil=2.34,rock=2.34,liquid=4.28},
  Flywheel={name="플라이휠 레일건",model=20,cost=8000000000000,soil=2.61,rock=2.61,liquid=5.09},
  Manta={name="만타 레일건",model=21,cost=50000000000000,soil=2.88,rock=2.88,liquid=5.99},
  Furnace={name="퍼니스 레일건",model=22,cost="300000000000000",soil=3.24,rock=3.24,liquid=6.98},
  Sol={name="솔 레일건",model=23,cost="1500000000000000",soil=3.6,rock=3.6,liquid=8.05},
  Rift={name="리프트 레일건",model=24,cost="5000000000000000",soil=3.96,rock=3.96,liquid=9.23},
 },
 upgrades={500,50000,50000000,50000000000},
 -- Price to enter each tier. Offset is measured along each axis from plot centre.
 rigs={
  {variant="V1_Iron",width=10,offset=56,stepTime=2.0,maxDepth=1000,gemCost=0},
  {variant="V2_Iron",width=16,offset=48,stepTime=1.8,maxDepth=2500,gemCost=5},
  {variant="V3_Iron",width=24,offset=40,stepTime=1.6,maxDepth=4800,gemCost=10},
  {variant="V3_Gold",width=32,offset=32,stepTime=1.4,maxDepth=7248,gemCost=20},
  {variant="V4_Gold",width=48,offset=24,stepTime=1.2,maxDepth=9600,gemCost=35},
  {variant="V4_Diamond",width=66,offset=16,stepTime=1.0,maxDepth=12000,gemCost=55},
  {variant="V5_Gold",width=84,offset=8,stepTime=0.8,maxDepth=16000,gemCost=80},
  {variant="V5_Diamond",width=102,offset=0,stepTime=0.6,maxDepth=20000,gemCost=120},
 },
 -- Tier indices 1..3 are save-compatible. Each price buys the NEXT tier.
 -- Coin-only pacing: soil, rock, upper/lower mantle, liquid and iron.
 bags={10,20,40,55,75,100,130,165,210,260,320,400,500,620,760,920,
       1100,1300,1520,1760,2020,2300,2600,3000,3500},
 bagPrices={
  500,2000,5000,
  25000,100000,400000,1500000,
  8000000,30000000,120000000,600000000,
  3000000000,15000000000,75000000000,350000000000,
  2000000000000,10000000000000,50000000000000,"250000000000000",
  "500000000000000","900000000000000","1400000000000000",
  "2250000000000000","4500000000000000",
 },
}
shop.order={"Master"}
for row,track in ipairs(shop.tracks) do
 for stage,id in ipairs(track) do
  local item=shop.tools[id]
  item.row=row
  item.stage=stage
  table.insert(shop.order,id)
 end
end
function shop.offer(levels,row)
 local track=shop.tracks[row]
 for i=#track,1,-1 do
  if levels[track[i]] then return track[i+1] end
 end
 return track[1]
end
-- A family always has the same key, even while earlier families are locked.
function shop.quickKey(id)
 local item=shop.tools[id]
 if id=="Master" then return 5 end
 return item and item.row
end
function shop.quickTool(gear,key)
 if type(key)~="number" or key%1~=0 or key<1 or key>5 then return end
 for _,id in ipairs(gear.slots) do
  if shop.quickKey(id)==key and gear.levels[id] then return id end
 end
end
-- Preserve the strongest upgrade and highest model of each family.
function shop.normalize(gear)
 local levels={Master=gear.levels.Master}
 local best={}
 for row,track in ipairs(shop.tracks) do
  local level=0
  for _,id in ipairs(track) do
   if gear.levels[id] then
    best[row]=id
    level=math.max(level,gear.levels[id])
   end
  end
  if row==1 and not best[row] then best[row]="Spade" level=1 end
  if best[row] then levels[best[row]]=level end
 end
 local slots={}
 for row=1,#shop.tracks do
  if best[row] then table.insert(slots,best[row]) end
 end
 table.insert(slots,"Master")
 local active=shop.tools[gear.active]
 gear.active=(active and best[active.row]) or "Master"
 gear.slots,gear.levels=slots,levels
end
-- Base strikes per second and damage multipliers, indexed by family / stage.
local rates={
 {2,2.05,2.1},
 {1.6,1.75,1.9,2,2.2,2.4,2.6,2.8},
 {8,9,10,11,12,13,14.5,16},
 {5,6,7,8,9,10,11,12},
}
local powers={
 {1,1.5,3},
 {1,1.4,2,2.8,4.5,7,11,18},
 {1,1.5,2.3,3.5,5.5,6.5,22,25},
 {1,1.4,2,3,3.8,4.5,11,15},
}
for row,track in shop.tracks do
 for stage,id in track do
  local item=shop.tools[id]
  item.interval=1/rates[row][stage]
  item.power=powers[row][stage]
 end
end
local function boost(level)
 return 1+.05*((level or 1)-1)
end
-- Effects are plot-scoped. Only a manual recovery (state 3) unlocks a pedestal.
shop.relics={
 {"DieselCar",2000,"디젤 자동차","이동 속도 +10%","move",1.10},
 {"PharaohTomb",4000,"파라오의 무덤","판매 금액 +10%","sale",10},
 {"DavyJonesShip",6000,"데비존스의 함선","가방 용량 +20%","bag",1.20},
 {"PoseidonTrident",8000,"포세이돈의 삼지창","액체 채굴력 +20%","liquid",1.20},
 {"TrojanHorse",10000,"트로이 목마","도구 위력 +15%","power",1.15},
 {"NoahsArk",12000,"노아의 방주","열기 상승 −15%","heat",.85},
 {"Tyrannosaurus",14000,"티라노사우루스","채굴 반경 +10%","range",1.10},
 {"Megalodon",16000,"메갈로돈","시추 수익 +20%","rig",20},
 {"UFO",18000,"UFO","정신집중 시간 −20%","focus",.8},
 {"TimeMachine",19000,"타임머신","타격 속도 +10%","speed",1.10},
}
function shop.relicMask(archive,mine)
 local mask=0
 if mine then
  for i,r in ipairs(shop.relics) do
   if archive.status(mine,math.floor(r[2]/64),399)==3 then mask+=2^(i-1) end
  end
 end
 return mask
end
local cached={}
function shop.effects(pl)
 local mask=pl and pl.GetAttribute and pl:GetAttribute("PlotRelicMask") or 0
 if type(mask)~="number" then mask=0 end
 if cached[mask] then return cached[mask] end
 local b={mask=mask,count=0,move=1,sale=0,bag=1,liquid=1,power=1,heat=1,range=1,rig=0,focus=1,speed=1}
 for i,r in ipairs(shop.relics) do
  if bit32.btest(mask,2^(i-1)) then b[r[5]]=r[6] b.count+=1 end
 end
 cached[mask]=table.freeze(b)
 return cached[mask]
end
function shop.capacity(tier,pl)
 return math.floor(shop.bags[tier]*shop.effects(pl).bag+.5)
end
function shop.saleValue(total,pl,rig)
 local b=shop.effects(pl)
 local percent=b.sale+(if rig then b.rig else 0)
 if percent==0 then return total end
 -- Round down once per sale in the same decimal format as the wallet.
 local scaled=digits(cash.times(total,percent))
 return cash.add(total,pack(scaled:sub(1,-3)))
end
function shop.movePercent(tier)
 return math.clamp(tier or 0,0,5)*5
end
shop.rangePercent=shop.movePercent
function shop.radius(spec,pl)
 if not spec.row then return spec end
 local range=shop.effects(pl).range*(1+shop.rangePercent(pl and pl:GetAttribute("MiningRangeTier"))/100)
 if range==1 then return spec end
 local out=table.clone(spec)
 out.soil*=range
 out.rock*=range
 if out.liquid then out.liquid*=range end
 out.rangeBonus=range
 return out
end
-- MineHelmetV1. Set BatteryPassId on ToolCatalog only after pass approval.
shop.lampSeconds={180,300,480,720,960,1200}
shop.lampPrices={2500,50000,5000000,500000000,50000000000}
shop.lampChargeSeconds=30
shop.batteryPass=tonumber(script:GetAttribute("BatteryPassId")) or 0
shop.speedPrices={50000,5000000,500000000,50000000000,5000000000000}
shop.focusPrices={50000,5000000,500000000,50000000000,5000000000000}
shop.movePrices=shop.speedPrices
shop.rangePrices=shop.speedPrices
function shop.focusPercent(tier)
 return math.clamp(tier or 0,0,#shop.focusPrices)*10
end
function shop.focusSeconds(depthFraction,tier,pl)
 local base=1.5+10.5*math.clamp(depthFraction,0,1)
 return base*(1-shop.focusPercent(tier)/100)*shop.effects(pl).focus
end
function shop.speedPercent(tier)
 return math.clamp(tier or 0,0,#shop.speedPrices)*2
end
function shop.interval(id,level,pl)
 local item=shop.tools[id]
 local seconds=item.interval/boost(level)/(if item.row then shop.effects(pl).speed else 1)
 if not item.row then return seconds end
 if item.row==1 then seconds=math.max(seconds,1/3) end
 if item.row==2 then seconds=math.max(seconds,1/4) end
 local tier=pl and pl.GetAttribute and pl:GetAttribute("MiningSpeedTier")
 return seconds/(1+shop.speedPercent(if type(tier)=="number" then tier else 0)/100)
end
function shop.power(item,level)
 return (item.power or 1)*boost(level)
end
-- Full centre hits. Mixed edges use the actual material of each voxel.
local soil={{3,5,20,40},{6,7,25,50}}
local rock={{10,3,5,60},{18,6,6,80},{30,10,10,100}}
local upper={{45,14,10,130},{65,22,16,160}}
local lower={{90,32,24,200},{130,48,42,260},{180,65,55,300}}
local molten={{150,120,200,36},{220,180,300,150}}
local core={{300,72,78,400},{500,200,320,600}}
-- Lava pockets get denser alongside the surrounding strata.
local lava={{60,45,80,5},{60,45,80,8},{60,45,80,12}}
local function resistance(key,d)
 if key=="Terrain_Soil" then return soil[if d<150 then 1 else 2] end
 if key=="Terrain_Stone" then return rock[if d<950 then 1 elseif d<2250 then 2 else 3] end
 if key=="Terrain_Upper" then return upper[if d<5000 then 1 else 2] end
 if key=="Terrain_Lower" then return lower[if d<9700 then 1 elseif d<11700 then 2 else 3] end
 if key=="Terrain_Liquid" then return molten[if d<14900 then 1 else 2] end
 if key=="Terrain_Lava" then return lava[if d<2500 then 1 elseif d<7250 then 2 else 3] end
 assert(key=="Terrain_Iron")
 return core[if d<18200 then 1 else 2]
end
-- Preferred stages for each material. These tune effort, never access.
-- A tool one band behind takes longer, a newer one clears old ground faster.
local bands={
 [soil[1]]={{1,2}}, [soil[2]]={{3,3}},
 [rock[1]]={[2]={1,2},[3]={1,1}}, [rock[2]]={[2]={3,4},[3]={1,1}},
 [rock[3]]={[2]={5,5},[3]={1,1}},
 [upper[1]]={[2]={5,5},[3]={1,1}}, [upper[2]]={[2]={6,6},[3]={2,2}},
 [lower[1]]={[2]={7,7},[3]={3,3}}, [lower[2]]={[2]={7,7},[3]={4,4}},
 [lower[3]]={[2]={8,8},[3]={5,5}},
 [core[1]]={[2]={8,8},[3]={5,6}}, [core[2]]={[3]={7,8}},
 [lava[1]]={[4]={1,1}}, [lava[2]]={[4]={2,2}}, [lava[3]]={[4]={3,3}},
 [molten[1]]={[4]={4,6}}, [molten[2]]={[4]={7,8}},
}
local nextSeconds={3,4,3.2,3.2}
local priorSeconds={.5,.85,.55,.45}
function shop.hits(item,key,depth,level)
 local material=resistance(key,depth or 0)
 local row=item.row or 2
 local hits=material[row]/(item.power or 1)
 local band=bands[material] and bands[material][item.row]
 if band then
  if item.stage<band[1] then
   hits=math.max(hits,math.ceil(nextSeconds[row]*rates[row][band[1]-1]))
  elseif item.stage>band[2] then
   hits=math.min(hits,math.floor(priorSeconds[row]*rates[row][band[2]+1]))
  end
 end
 local minimum=if row==1 and key~="Terrain_Liquid" and key~="Terrain_Lava" then 2 else 1
 return math.max(minimum,math.ceil(hits/boost(level)-1e-9))
end
-- A shovel swing has one footprint. The material of each affected
-- voxel determines its own resistance, never eligibility for the swing.
function shop.shovelRadius(item,material,soil)
 if item.row~=1 or not material or material==Enum.Material.Water then return nil end
 return if material==soil then item.soil else item.rock
end
-- Trim the long corners of starter triangles. A voxel centre can be
-- sqrt(12) studs from the aim point, even in the nearest cell.
function shop.cutLimit(item)
 if item.row and item.row~=1 and item.stage and item.stage<=2 then
  return (if item.stage==1 then 3.5 else 3.9)*(item.rangeBonus or 1)
 end
end
function shop.damage(item,key,depth,level)
 return 1/shop.hits(item,key,depth,level)
end
-- Roblox occupancy is one byte. Carry sub-byte wear across consecutive strikes.
function shop.wear(before,full,damage,weight,carry)
 local raw=full*damage*weight+(carry or 0)
 local ticks=math.min(before,math.floor(raw+1e-8))
 return ticks,if ticks==before then 0 else math.max(0,raw-ticks)
end

return shop
-- MineHelmetV1 installed
