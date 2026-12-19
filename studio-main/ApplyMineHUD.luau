-- Run in the Studio command bar on the Team Create mine in Edit mode.
assert(not game:GetService("RunService"):IsRunning(), "Stop play first")
assert(game.PlaceId == 101836088541822 and game.GameId == 10785962084, "Wrong place")
local core = assert(workspace:FindFirstChild("Core52"), "Missing Core52")
local server = game:GetService("ServerScriptService")
local shared = game:GetService("ReplicatedStorage")
local pending = {}
local function normalized(source)
    return (source:gsub("\r\n", "\n"):gsub("^\n", ""):gsub("[ \t]+\n", "\n"))
end
local function stage(parent, class, name, source)
    local current = parent:FindFirstChild(name)
    assert(not current or current.ClassName == class, "Unexpected class for " .. name)
    local item = current or Instance.new(class)
    if not current then item.Name = name end
    table.insert(pending, function()
        if source and normalized(item.Source) ~= normalized(source) then
            -- FirstHUD exceeds the direct Source assignment limit.
            if #source >= 200000 then
                if not current then item.Enabled = false item.Parent = parent end
                game:GetService("ScriptEditorService"):UpdateSourceAsync(item, function() return source end)
            else
                item.Source = source
            end
        end
        if item:IsA("BaseScript") then item.Enabled = true end
        if not current then item.Parent = parent end
    end)
    return item
end
stage(shared, "ModuleScript", "ToolCatalog", [===[-- All purchase rows and server-side prerequisites use the same ordered tracks.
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
  {variant="V1_Iron",width=16,offset=56,stepTime=2.0,maxDepth=1000,gemCost=0},
  {variant="V2_Iron",width=24,offset=48,stepTime=1.8,maxDepth=2500,gemCost=5},
  {variant="V3_Iron",width=32,offset=40,stepTime=1.6,maxDepth=4800,gemCost=10},
  {variant="V3_Gold",width=40,offset=32,stepTime=1.4,maxDepth=7248,gemCost=20},
  {variant="V4_Gold",width=48,offset=24,stepTime=1.2,maxDepth=9600,gemCost=35},
  {variant="V4_Diamond",width=56,offset=16,stepTime=1.0,maxDepth=12000,gemCost=55},
  {variant="V5_Gold",width=64,offset=8,stepTime=0.8,maxDepth=16000,gemCost=80},
  {variant="V5_Diamond",width=72,offset=0,stepTime=0.6,maxDepth=20000,gemCost=120},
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
-- Keep the first slot of each family, its highest model and its best upgrade.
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
 local slots={"Master"}
 local function add(id)
  local item=shop.tools[id]
  local owned=item and best[item.row]
  if owned and not table.find(slots,owned) then table.insert(slots,owned) end
 end
 if type(gear.slots)=="table" then
  for _,id in ipairs(gear.slots) do add(id) end
 end
 for _,track in ipairs(shop.tracks) do add(track[1]) end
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
function shop.radius(spec,pl)
 if not spec.row then return spec end
 local range=shop.effects(pl).range
 if range==1 then return spec end
 local out=table.clone(spec)
 out.soil*=range
 out.rock*=range
 if out.liquid then out.liquid*=range end
 out.rangeBonus=range
 return out
end
shop.speedPrices={50000,5000000,500000000,50000000000,5000000000000}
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

return shop]===])
stage(shared, "ModuleScript", "OreCatalog", [===[-- Stable save keys, source GLB mesh names, depth in studs, sampled atlas colors.
local catalog={list={},byKey={}}
local function add(mesh,label,depth,hex)
    local key=if mesh=="LapisLazuli" then "Lapis" else mesh
    assert(not catalog.byKey[key] and (#catalog.list==0 or catalog.list[#catalog.list].depth<depth))
    local ore={key=key,mesh=mesh,label=label,depth=depth,hex=hex}
    catalog.list[#catalog.list+1]=ore
    catalog.byKey[key]=ore
end

-- 지각
add("Quartz","석영",0,"d2c7b7")
add("Calcite","방해석",40,"c9ae7d")
add("Gypsum","석고",80,"d8cfc2")
add("Halite","암염",120,"c9b1d8")
add("Sulfur","황",160,"b8b14c")
add("Agate","마노",200,"b47b66")
add("Jasper","벽옥",260,"ba5f4b")
add("Copper","구리",320,"ba663a")
add("Malachite","공작석",380,"448a61")
add("Turquoise","터키석",440,"6fb8b0")
add("Muscovite","백운모",500,"c5b6a0")
add("Biotite","흑운모",600,"776656")
add("Pyrite","황철석",700,"bea953")
add("Magnetite","자철석",800,"71554c")
add("Iron","철",900,"675f61")
add("Chalcopyrite","황동석",1000,"b9964c")
add("Galena","방연석",1140,"727b87")
add("Sphalerite","섬아연석",1280,"95563c")
add("Fluorite","형석",1420,"737fb9")
add("Silver","은",1560,"a4b4bf")
add("Obsidian","흑요석",1700,"69594f")
add("Azurite","남동석",1860,"685999")
add("Amethyst","자수정",2020,"9059b4")
add("LapisLazuli","청금석",2180,"6b6793")
add("Gold","금",2340,"eba938")

-- 상부 맨틀
add("Serpentine","사문석",2500,"75976a")
add("Tremolite","투각섬석",2660,"bfcdbd")
add("Chromite","크롬철석",2820,"595648")
add("Spinel","스피넬",2980,"bd4e6a")
add("Peridot","페리도트",3140,"90ab45")
add("Apatite","인회석",3300,"5f9192")
add("Prehnite","포도석",3460,"a2bd8c")
add("Epidote","녹렴석",3620,"6b8244")
add("TigersEye","호안석",3780,"986537")
add("Garnet","가넷",3940,"8a5752")
add("Barite","중정석",4100,"bdae86")
add("Aragonite","아라고나이트",4260,"b88b63")
add("Celestite","천청석",4420,"91afcb")
add("Sodalite","소달라이트",4580,"77737f")
add("Opal","오팔",4740,"a0c6ba")
add("Chrysocolla","크리소콜라",4900,"4ca099")
add("Rhodonite","로드나이트",5060,"b87383")
add("Rhodochrosite","능망간석",5220,"b87479")
add("Labradorite","래브라도라이트",5380,"616c75")
add("Moonstone","문스톤",5540,"a9a4bc")
add("Bornite","반동석",5700,"695589")
add("Cassiterite","주석석",5860,"826d5f")
add("Amazonite","아마조나이트",6020,"6fac9a")
add("Aquamarine","아쿠아마린",6180,"77b9c5")
add("Emerald","에메랄드",6340,"3f8e62")
add("Andalusite","홍주석",6500,"ae7771")
add("Kyanite","남정석",6652,"648bae")
add("Iolite","아이올라이트",6800,"626099")
add("Jadeite","비취",6952,"6f896e")
add("Diamond","다이아몬드",7100,"85dce7")

-- 하부 맨틀
add("Lepidolite","리튬운모",7252,"b192bc")
add("Spodumene","리튬휘석",7440,"b897b1")
add("BlackTourmaline","블랙 토르말린",7632,"8b7666")
add("Topaz","토파즈",7820,"d79355")
add("Tanzanite","탄자나이트",8012,"6663be")
add("Hemimorphite","이극석",8200,"80c2cb")
add("Pyromorphite","녹연석",8392,"97b34d")
add("Vanadinite","바나디나이트",8580,"cf624c")
add("Dioptase","다이옵테이스",8772,"4d8e7b")
add("Ruby","루비",8960,"b6545d")
add("Cinnabar","진사",9152,"c14539")
add("Realgar","계관석",9340,"cb5442")
add("Orpiment","석황",9532,"e1b845")
add("Shattuckite","샤턱카이트",9720,"4f7e99")
add("Sapphire","사파이어",9912,"4165b3")
add("Crocoite","홍연석",10100,"dd5d3d")
add("Wulfenite","울페나이트",10292,"da8f48")
add("Morganite","모거나이트",10480,"e2a4ab")
add("Heliodor","헬리오도르",10672,"ceab4d")
add("Chrysoberyl","금록석",10860,"aea64f")
add("Zircon","지르콘",11052,"98624f")
add("Rutile","금홍석",11240,"af5e42")
add("Mithril","미스릴",11432,"cbdfe6")
add("Orichalcum","오리하르콘",11620,"e19247")
add("LevitationStone","비행석",11812,"40aabf")

-- 외핵
add("Stibnite","휘안석",12000,"8996a8")
add("Bismuth","비스무트",12400,"99765e")
add("Cobaltite","코발트광",12800,"aea0b0")
add("Ilmenite","티탄철석",13200,"5f565d")
add("Dilithium","딜리튬",13600,"e6a2b8")
add("Molybdenite","휘수연석",14000,"7e8f9b")
add("Energon","에너존",14400,"c373f0")
add("KyberCrystal","카이버 크리스탈",14800,"50c7ec")
add("Kryptonite","크립토나이트",15200,"7ce043")
add("Vibranium","비브라늄",15600,"5063bc")

-- 내핵
add("Wolframite","철망간중석",16000,"796451")
add("Scheelite","회중석",16400,"c79e59")
add("Platinum","백금",16800,"abb8b9")
add("Beskar","베스카",17200,"9facb3")
add("Uru","우루",17600,"be8755")
add("Unobtanium","언옵테이늄",18000,"8a91b0")
add("Adamantium","아다만티움",18400,"adbebf")
add("Arkenstone","아르켄스톤",18800,"cdd9d5")
add("Silmaril","실마릴",19200,"eae4d7")
add("RedStoneOfAja","에이자의 적석",19600,"bb394b")
assert(#catalog.list==100)

-- Cumulative thresholds. All weights below are per ore, excluding relics.
local bands={
    {{1,1,25}},
    {{.15,1,25},{1,26,55}},
    {{.15,1,25},{.30,26,55},{1,56,80}},
    {{.02,1,25},{.08,26,55},{.20,56,80},{1,81,90}},
    {{.01,1,25},{.20,81,90},{1,91,100}},
}
function catalog.pick(depth,rng)
    local zone=if depth>=16000 then 5 elseif depth>=12000 then 4
        elseif depth>=catalog.list[56].depth then 3 elseif depth>=2500 then 2 else 1
    local roll=rng:NextNumber()
    local start=0
    for _,group in ipairs(bands[zone]) do
        local limit,first,last=table.unpack(group)
        if roll<limit or limit==1 then
            while last>first and catalog.list[last].depth>depth do last-=1 end
            local u=(roll-start)/(limit-start)
            -- Favor recent discoveries without removing early ores.
            local index=first+math.min(last-first,math.floor((last-first+1)*math.sqrt(u)))
            return catalog.list[index].key
        end
        start=limit
    end
end
-- Bag resources are distinct from the 100 collectible ore definitions.
catalog.volumePerUnit=1024
catalog.capacity=require(game.ReplicatedStorage:WaitForChild("ToolCatalog")).bags
local cash=require(game.ReplicatedStorage.ToolCatalog).cash
catalog.goods={}
catalog.goodsByKey={}
local function register(item,price)
    item.price=price
    table.insert(catalog.goods,item)
    catalog.goodsByKey[item.key]=item
end
local palette=require(game.ReplicatedStorage:WaitForChild("MineScale")).Palette
-- Lower bound (studs), gameplay layer, per 1,024 studs³.
local grades={
    {0,"표토",75},
    {40,"표토",180},
    {150,"다짐흙",550},
    {260,"다짐흙",2500},
    {300,"균열암",2500},
    {320,"균열암",3000},
    {550,"균열암",7000},
    {950,"화강암",20000},
    {1500,"화강암",70000},
    {2250,"심부화강암",280000},
    {2500,"감람암",400000},
    {3000,"감람암",900000},
    {3900,"감람암",3000000},
    {5000,"전이대",14000000},
    {6250,"전이대",70000000},
    {7250,"고압맨틀암",260000000},
    {8500,"고압맨틀암",1400000000},
    {9700,"심부맨틀암",8000000000},
    {10800,"심부맨틀암",36000000000},
    {11700,"핵경계층",180000000000},
    {12000,"액체철",200000000000},
    {12800,"액체철",900000000000},
    {13900,"액체철",5000000000000},
    {14900,"고밀도액체철",22000000000000},
    {15500,"고밀도액체철",50000000000000},
    {15900,"고밀도액체철","150000000000000"},
    {16000,"결정철","180000000000000"},
    {16600,"결정철","550000000000000"},
    {17400,"결정철","2400000000000000"},
    {18200,"압축철","10000000000000000"},
    {19000,"압축철","25000000000000000"},
}
local function gradeAt(depth)
    local lo,hi=1,#grades
    while lo<hi do
        local mid=math.ceil((lo+hi)/2)
        if grades[mid][1]<=depth then lo=mid else hi=mid-1 end
    end
    return lo
end
-- Fixed coin value per 1,024 studs³. Keep depth keys for saved bags and partial units.
local materialPrices={Soil=75,Stone=2500,Upper=400000,Lower=260000000,
    Liquid=200000000000,Iron="180000000000000",Lava=9000}
local function addGround(key,kind,label)
    register({key=key,label=label,hex=palette[kind].hex,terrain=true},materialPrices[kind])
end
local names={Soil="흙",Stone="화강암",Upper="상부 맨틀암",Lower="하부 맨틀암",Liquid="액체 철",Iron="내핵 철",Lava="용암"}
for _,kind in {"Soil","Stone","Upper","Lower","Liquid","Iron","Lava"} do
    addGround("Terrain_"..kind,kind,names[kind])
end
for i,g in grades do
    local depth=g[1]
    local kind=if depth<300 then "Soil" elseif depth<2500 then "Stone" elseif depth<7250 then "Upper"
        elseif depth<12000 then "Lower" elseif depth<16000 then "Liquid" else "Iron"
    local id="Grade"..depth
    addGround(id,kind,g[2].." · "..depth)
    g.key=id
    g.kind="Terrain_"..kind
    g.other={}
    local upper=if grades[i+1] then grades[i+1][1] else 20000
    for _,mix in {{"Soil",0,2650},{"Stone",0,2650},{"Upper",2350,7400},{"Lower",7100,12150},{"Liquid",11850,16150},{"Iron",15850,20000}} do
        if kind~=mix[1] and depth<mix[3] and upper>mix[2] then
            local extra=id..mix[1]
            addGround(extra,mix[1],names[mix[1]].." · "..depth)
            g.other["Terrain_"..mix[1]]=extra
        end
    end
    if depth>=320 and depth<11520 then addGround("Melt"..depth,"Lava","용암 · "..depth) end
end
local primary={Terrain_Soil="Grade0",Terrain_Stone="Grade300",Terrain_Upper="Grade2500",
    Terrain_Lower="Grade7250",Terrain_Liquid="Grade12000",Terrain_Iron="Grade16000"}
function catalog.harvestKey(key,depth)
    if key=="Terrain_Lava" then return "Melt"..math.clamp(grades[gradeAt(depth)][1],320,10800) end
    local g=grades[gradeAt(depth)]
    if key==g.kind then return g.key end
    return g.other[key] or primary[key] or key
end
for _,ore in ipairs(catalog.list) do
    local index=gradeAt(math.max(300,ore.depth))
    -- 240 instead of 160 deposits per section. Price at 3.5 times the
    -- reference grade; shift one decimal place without rounding large balances.
    local scaled=cash.times(grades[index][3],35)
    local price=if type(scaled)=="number" then scaled/10 else cash.add(scaled:sub(1,-2),0)
    register(ore,price)
end
function catalog.quote(bag)
    local total=0
    for key,n in bag do
        local item=catalog.goodsByKey[key]
        if item and n>0 then total=cash.add(total,cash.times(item.price,n)) end
    end
    return total
end
return catalog]===])
stage(shared, "ModuleScript", "RelicRecipes", [===[return {
 open_jar={"blue_sherd","clay_foot"},
 coin_jar={"open_jar","rusted_coin","jug_handle","slotted_lid"},
 wick_lamp={"brass_tank","braided_wick"},
 patrol_lantern={"wick_lamp","smoke_glass","enamel_shade","hanging_bail"},
 open_compass={"bearing_dial","magnet_needle"},
 return_compass={"open_compass","brass_key","swirl_marble"},
 drive_spindle={"antique_gear","crankshaft"},
 prototype_head={"drive_spindle","power_coil","spiral_bit"},
 founder_sealplate={"founder_badge","laurel_frame"},
 grand_seal={"founder_sealplate","amber_grip"},
}
]===])
stage(shared, "RemoteEvent", "HUD16Action")
stage(shared, "RemoteEvent", "PetStationAction")
stage(shared, "ModuleScript", "PetProgression", [===[-- Tier numbers are gameplay grades. Skins never change the grade or the count.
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
return M]===])
stage(shared, "ModuleScript", "PetPanel", [===[local rs=game:GetService("ReplicatedStorage")
local lab=require(rs:WaitForChild("PetProgression"))
local remote=rs:WaitForChild("PetStationAction")
local cash=require(rs.ToolCatalog).cash
local me=game.Players.LocalPlayer
local panel={data={Pets={}},names=lab.names}
local station,point,selected,grade,award,message,untilTime
local last=0
local white,ink="FFFFFF","142F55"
local shades={"71CCF5","80E7AB","40D7DB","93A7FF","DA98FF","FFC642"}
local function firstGrade(id)
 local fallback=0
 for i=1,6 do
  local n=lab.count(panel.data,id,i)
  if n>=5 and i<6 then return i end
  if n>0 then fallback=i end
 end
 return fallback
end
function panel.pick(id,show)
 selected=id
 grade=firstGrade(id)
 if grade==0 then return end
 award=nil message=nil
 show("펫 합성")
end
function panel.summary(id)
 local best,value=lab.best(panel.data,id)
 local total=0
 for i=1,6 do total+=lab.count(panel.data,id,i) end
 return total,best,value
end
function panel.bind(show,draw,current)
 remote.OnClientEvent:Connect(function(op,id,rank,reason,kind)
  if op=="open" then
   if current() and current()~="펫 뽑기" then return end
   station,point=id,rank
   selected,award,message=nil,nil,nil
   show("펫 뽑기")
  elseif op=="close" then
   if current()=="펫 뽑기" or current()=="펫 합성" then show(nil) end
  elseif op=="result" and current()==(kind=="draw" and "펫 뽑기" or "펫 합성") then
   if kind=="fuse" and id and id~=selected then return end
   if id then
    award={id,rank}
    untilTime=os.clock()+.48
    if kind=="fuse" then grade=rank end
   end
   message=reason
   draw()
  end
 end)
 game:GetService("RunService").Heartbeat:Connect(function()
  if current()~="펫 뽑기" then return end
  local root=me.Character and me.Character:FindFirstChild("HumanoidRootPart")
  if not root or not point or (root.Position-point).Magnitude>14 then show(nil) end
 end)
end
function panel.draw(mode,canvas,w,h,show,draw,btn,rect,text,obj,picture,items,styles)
 local data=panel.data
 local drawing=mode=="펫 뽑기"
 local spec=drawing and lab.machines[station]
 local tone=spec and spec.color or "7144CA"
 local id=drawing and (award and award[1]) or selected
 local item
 for _,tab in ipairs(items) do for _,entry in ipairs(tab) do if entry[1]==id then item=entry end end end
 local width,height=494,394
 local z=math.min(1.15,(w-14)/width,(h-14)/height)
 local a=btn(canvas,"Dialog",(w-width*z)/2,(h-height*z)/2,width,height,function() end)
 a.ZIndex=6
 obj("UIScale",a,{Scale=z})
 rect(a,0,0,width,height,ink,20)
 rect(a,4,4,width-8,height-9,tone,18)
 rect(a,12,58,470,319,"EAF4FF",14)
 local function label(s,x,y,bw,bh,sz,c)
  local l=text(a,s,x,y,bw,bh,sz,c or ink)
  l.TextScaled=true
  obj("UITextSizeConstraint",l,{MaxTextSize=sz})
 end
 local function button(name,s,x,y,bw,bh,fill,fn)
  local b=btn(a,name,x,y,bw,bh,fn)
  rect(b,0,3,bw,bh,ink,10)
  rect(b,1,0,bw-2,bh-1,fill,9)
  local title=text(b,s,4,0,bw-8,bh,17,white)
  title.TextScaled=true
  obj("UITextSizeConstraint",title,{MaxTextSize=17})
 end
 local function send(op,key,r)
  if os.clock()-last<.45 then return end
  last=os.clock()
  remote:FireServer(op,key,r,data.PetRevision or 0,data.PetOwner)
 end
 label(spec and spec.name.." 펫 뽑기" or "펫 합성",16,8,168,44,24,white)
 label(cash.format(data.Coins).." 코인",210,10,206,39,18,white)
 button("Close","×",437,10,40,35,"DE415C",function()show(if drawing then nil else "펫 장착")end)
 rect(a,23,71,190,194,white,14)
 local face=rect(a,53,83,130,130)
 if item then
  picture(face,item,true,0,0,130,nil,styles[id] or "Original")
  local shown=drawing and award[2] or grade
  label(item[2].."  ·  "..lab.names[shown],26,209,184,26,17)
  label((drawing and "획득  " or "").."보유 "..lab.count(data,id,shown).."마리",27,235,182,22,14,tone)
  if untilTime and untilTime>os.clock() then
   local scale=obj("UIScale",face,{Scale=.65})
   game:GetService("TweenService"):Create(scale,TweenInfo.new(.36,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
   untilTime=nil
  end
 else
  rect(face,12,13,106,106,tone,53)
  rect(face,19,20,92,92,"BAEAFF",46)
  rect(face,12,63,106,11,ink,5)
  rect(face,47,48,36,36,ink,18)
  rect(face,53,54,24,24,"FFCA48",12)
  label("어떤 펫이 나올까?",24,213,188,31,17)
 end
 if drawing then
  label("등급",221,70,78,26,14)
  label("등급 확률",302,70,83,26,14)
  label("종류별 확률",383,70,91,26,14)
  for i,weight in ipairs(spec.weights) do
   local y=98+(i-1)*28
   rect(a,224,y,245,25,white,7)
   rect(a,225,y,73,25,shades[i],7)
   label(lab.names[i],225,y,73,25,14)
   label(string.format("%g%%",weight/100),300,y,85,25,14)
   label(string.format("%.4g%%",weight/100/(lab.first[i+1]-lab.first[i])),385,y,83,25,14)
  end
  label(message or "같은 등급의 각 동물은 같은 확률로 등장해요.",22,270,450,37,16,message and "BF2546" or ink)
  button("Inventory","펫 관리",24,316,146,44,"426597",function()show("펫 장착")end)
  button("DrawPet","1회 뽑기   ·   "..cash.format(spec.price).." 코인",179,316,290,44,tone,function()send("draw",station,0)end)
 else
  label("재료 등급 선택",224,70,242,26,16)
  for i=1,6 do
   local n=lab.count(data,id,i)
   local x,y=224+((i-1)%2)*125,101+math.floor((i-1)/2)*48
   button("Grade"..i,lab.names[i].."  ×"..n,x,y,119,39,grade==i and tone or n>0 and "377AA8" or "889CB5",function()
    if n>0 then grade=i message=nil award=nil draw() end
   end)
  end
  local count=lab.count(data,id,grade)
  local textInfo=grade==6 and "전설은 최고 등급이에요." or ("5마리 → "..lab.names[grade+1].." 1마리  ·  효과 "..(lab.values[grade+1]-1).."%")
  label(message or (award and "합성 성공!  "..item[2].."  ·  "..lab.names[grade] or textInfo),20,245+20,454,30,16,message and "BF2546" or ink)
  label("합성 펫은 기본 효과보다 1%p 낮아요. 가장 높은 등급이 장착돼요.",22,292,450,20,13)
  button("Back","장착 관리",24,318,146,42,"426597",function()show("펫 장착")end)
  local ok=grade<6 and count>=5
  button("FusePet",grade==6 and "최고 등급" or ("5마리 합성   ·   "..count.." / 5"),179,318,290,42,ok and tone or "8194B1",function()
   if ok then send("fuse",id,grade) end
  end)
 end
end
return panel]===])
if not shared:FindFirstChild("MineUITheme") then
 stage(shared, "ModuleScript", "MineUITheme", [===[local S={}
local C=Color3.fromHex
local TS=game:GetService("TweenService")
function S.edge(a,c,k,t)
 local o=Instance.new("UIStroke")
 o.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
 o.Color=C(c) o.Thickness=k or 1 o.Transparency=t or 0
 o.Parent=a
 return o
end
function S.fade(a,c,d,angle)
 local g=Instance.new("UIGradient")
 g.Color=ColorSequence.new(C(c),C(d))
 g.Rotation=angle or 90
 g.Parent=a
 return g
end
local function mark(p,x,w,h,c,r,rot,alpha)
 local q=Instance.new("Frame")
 q.Name="Inlay" q.BorderSizePixel=0 q.BackgroundColor3=C(c)
 q.BackgroundTransparency=alpha or 0 q.Rotation=rot or 0
 q.Position=x q.Size=UDim2.fromOffset(w,h)
 if r then Instance.new("UICorner",q).CornerRadius=UDim.new(0,r) end
 q.Parent=p
 return q
end
function S.plate(a,c,lit)
 a.BackgroundColor3=Color3.new(1,1,1)
 local g=S.fade(a,lit and "206459" or "223957",lit and "0C343C" or "091324",66)
 local edge=S.edge(a,c,lit and 2 or 1.2,lit and 0 or .44)
 local glint=mark(a,UDim2.fromOffset(11,1),1,1,c,1,0,.42)
 glint.Size=UDim2.new(1,-22,0,1)
 local shadow=mark(a,UDim2.new(0,9,1,-3),1,2,"03091A",1,0,.57)
 shadow.Size=UDim2.new(1,-18,0,2)
 return edge,g
end
function S.hover(b,a,c)
 local e=a:FindFirstChildOfClass("UIStroke")
 local t=e and e.Transparency
 local function change(on)
  if e then TS:Create(e,TweenInfo.new(.14),{Transparency=on and 0 or t}):Play() end
  TS:Create(a,TweenInfo.new(.14),{BackgroundColor3=on and C(c):Lerp(Color3.new(1,1,1),.55) or Color3.new(1,1,1)}):Play()
 end
 b.MouseEnter:Connect(function()change(true)end)
 b.MouseLeave:Connect(function()change(false)end)
end
function S.header(a,c)
 a.BackgroundColor3=C("FFFFFF")
 S.fade(a,"0C182D","224565",12)
 local band=mark(a,UDim2.new(0,0,1,-3),1,3,c,1)
 band.Size=UDim2.new(1,0,0,3)
 S.fade(band,"FFFFFF","6C87A3",0)
 for i=0,3 do
  mark(a,UDim2.new(1,-88-i*13,1,-21),7,14,c,2,29,.48+.11*i)
 end
end
function S.key(b,c)
 S.edge(b,c,1.2,.28)
 local g=S.fade(b,"FFFFFF","C8D9F3",85)
 b.MouseEnter:Connect(function()TS:Create(g,TweenInfo.new(.12),{Offset=Vector2.new(0,.7)}):Play()end)
 b.MouseLeave:Connect(function()TS:Create(g,TweenInfo.new(.12),{Offset=Vector2.zero}):Play()end)
end
-- Shared geometry for workshop panels and the upgrade map.
function S.hex(p,x,y,d,edge,fill)
 local group=mark(p,UDim2.fromOffset(x-d/2,y-d/2),d,d,edge)
 group.BackgroundTransparency=1
 group.Name="HexCell"
 for _,layer in {{d,edge},{d-5,fill}} do
  local w=layer[1]
  for _,angle in {0,60,120} do
   mark(group,UDim2.fromOffset(d/2,d/2),w,w*.578,layer[2],math.min(5,w*.09),angle).AnchorPoint=Vector2.one*.5
  end
 end
 return group
end
function S.link(p,x,y,xx,yy,c)
 local w=math.sqrt((xx-x)^2+(yy-y)^2)
 local ang=math.deg(math.atan2(yy-y,xx-x))
 for _,v in {{8,"0B192B"},{3,c}} do
  mark(p,UDim2.fromOffset((x+xx)/2,(y+yy)/2),w,v[1],v[2],2,ang).AnchorPoint=Vector2.one*.5
 end
 mark(p,UDim2.fromOffset((x+xx)/2,(y+yy)/2),9,9,c,2,45).AnchorPoint=Vector2.one*.5
end
function S.tab(b,w,h,active)
 local face=mark(b,UDim2.fromOffset(1,1),w-2,h-4,active and "D5F3EC" or "E8EEF4",7)
 S.fade(face,"FFFFFF","CAD9EB",82)
 S.edge(face,active and "5BCAB4" or "BECDDD",1,.18)
 if active then mark(b,UDim2.fromOffset(2,h-5),w-4,3,"149E8D",1) end
 local function shade(on)
  TS:Create(face,TweenInfo.new(.12),{BackgroundColor3=C(on and "B9F6EB" or active and "D5F3EC" or "E8EEF4")}):Play()
 end
 b.MouseEnter:Connect(function() shade(true) end)
 b.MouseLeave:Connect(function() shade(false) end)
end
function S.sheet(p,w,h,titleHeight,c)
 local bg=mark(p,UDim2.fromOffset(0,0),w,h,"F5F8FB",14)
 S.edge(bg,c,1.5,.2)
 S.header(mark(p,UDim2.fromOffset(0,0),w,titleHeight,"FFFFFF",14),c)
end
return S]===])
end
stage(game.StarterPlayer.StarterPlayerScripts, "LocalScript", "CounterPrompts", [===[-- DTC automatic terrain sales only v1
-- Counter prompts share the server's native keyboard, gamepad and range checks.
local service=game:GetService("ProximityPromptService")
local player=game.Players.LocalPlayer
local gui=player:WaitForChild("PlayerGui")
local tween=game:GetService("TweenService")
local themes={
 ToolWorkshop={"도구 상점","장비 구매 · 강화","FFBD54","CE6722"},
 UpgradeTree={"업그레이드","능력 강화","C8A2FF","8054DE"},
}
local active={}
local rgb=Color3.fromHex
local off=UDim2.fromOffset
local function box(parent,x,y,w,h,color,r,angle,kind)
 local a=Instance.new(kind or "Frame")
 a.Size=off(w,h)
 a.Position=off(x,y)
 a.BackgroundColor3=rgb(color)
 a.BorderSizePixel=0
 a.Rotation=angle or 0
 if r then
  local c=Instance.new("UICorner")
  c.CornerRadius=UDim.new(0,r)
  c.Parent=a
 end
 a.Parent=parent
 return a
end
local function label(p,x,y,w,h,str,size,color,left)
 local a=box(p,x,y,w,h,color,nil,nil,"TextLabel")
 a.BackgroundTransparency=1
 a.Text=str
 a.TextSize=size
 a.TextColor3=rgb(color)
 a.Font=Enum.Font.BuilderSansBold
 if left then a.TextXAlignment=Enum.TextXAlignment.Left end
 return a
end
local skin=require(game.ReplicatedStorage:WaitForChild("MineUITheme"))
local navy="0D1C32"
local C,V,F,U=rgb,Vector3.new,CFrame.new,off
local gold="FFD15C"
local function new(class,p,props)
 local o=Instance.new(class)
 for k,v in props do o[k]=v end
 o.Parent=p return o
end
local function viewport(parent,x,y,w,h)
 local v=new("ViewportFrame",parent,{Position=U(x,y),Size=U(w,h),Ambient=C("C5CDDF"),LightColor=C("FFF3DD"),LightDirection=V(-.55,-.85,-1),BackgroundTransparency=1,BorderSizePixel=0})
 v.CurrentCamera=new("Camera",v,{FieldOfView=20}) return v
end
local function emblem(p,kind,x,y,d)
 local v=viewport(p,x,y,d,d)
 local function part(pos,sz,color,rz,disc)
  local o=new("Part",v,{Anchored=true,Color=C(color),Size=sz,CFrame=pos*CFrame.Angles(0,0,math.rad(rz or 0))})
  if disc then o.Shape=Enum.PartType.Cylinder end
 end
 local rot=CFrame.Angles(0,math.pi/2,0)
 if kind=="pick" then
  for _,s in {-1,1} do
   local a=F(0,0,s*.15)*CFrame.Angles(0,0,-s*.73)
   part(a,V(.23,2.88,.24),"AF5525")
   part(a*F(0,-1,0),V(.27,.78,.27),"49304A")
   part(a*F(0,-1.36,0),V(.3,.12,.3),gold)
   for _,j in {-1,1} do
    part(a*F(j*.42,.98,0),V(.91,.31,.38),"E0F3FF",-j*12)
    part(a*F(j*.99,.73,0),V(.47,.17,.26),"AAC9E8",-j*36)
   end
   part(a*F(0,1,0),V(.49,.55,.51),"FFB624")
  end
 elseif kind=="cart" then
  for i=-2,2 do part(F(i*.43,.48+(.7-math.abs(i)*.25),0)*CFrame.Angles(.3,.6,0),V(.62,1,.6),({"844BDD","51D9FF","FFD447","44F4BD","44BBFF"})[i+3],-i*18) end
  part(F(0,-.13,0),V(2.55,1.29,1.55),"354F68")
  for _,h in {-.68,.41} do part(F(0,h,0),V(2.82,.2,1.72),"A9D6E1") end
  for _,s in {-1,1} do
   part(F(s*.8,-1,.7)*rot,V(.38,.83,.83),navy,0,true)
   part(F(s*.8,-1,.96)*rot,V(.16,.45,.45),"FFBC43",0,true)
   part(F(s*.83,-.09,.82),V(.17,1.05,.14),"FFC14D")
  end
 else
  for i=-1,1 do for j=1,(i==0 and 7 or i==-1 and 4 or 3) do
   part(F(i*.93,j*.32-1.4,i*.25)*CFrame.Angles(0,0,math.pi/2),V(.31,1.33,1.33),j%2==0 and "FFAB17" or "FFDE46",0,true)
  end end
 end
 v.CurrentCamera.CFrame=CFrame.lookAt(V(3,3,11.5),Vector3.zero)
end
local function icon(tile,id,c)
 if id=="UpgradeTree" then
  for _,y in {13,25} do
   box(tile,8,y,19,6,navy,3,-37)
   box(tile,21,y,19,6,navy,3,37)
  end
 else
  emblem(tile,id=="ToolWorkshop" and "pick" or "cart",-6,-6,60)
 end
end
local function hide(p)
 local b=active[p]
 if b then active[p]=nil;b:Destroy() end
end
local function petPrompt(p,input)
 local index=p:GetAttribute("MachineIndex")
 local spec=require(game.ReplicatedStorage.PetProgression).machines[index]
 if not spec or not p.Parent then return end
 hide(p)
 local accent=({"65FBD0","79DBFF","E4ACFF"})[index]
 local shade=({"168972","216DB7","923DD0"})[index]
 local screen=new("ScreenGui",gui,{Name="PetStationPrompt",DisplayOrder=9,ResetOnSpawn=false,IgnoreGuiInset=true})
 active[p]=screen
 local root=box(screen,0,0,334,98,navy)
 root.BackgroundTransparency=1 root.AnchorPoint=Vector2.new(.5,.5)
 local scale=Instance.new("UIScale",root)
 local function place()
  local sz=screen.AbsoluteSize
  root.Position=UDim2.fromScale(.5,sz.Y<500 and .39 or .63)
  scale.Scale=math.min(1.13,(sz.X-32)/334,math.max(.79,sz.Y/620))
 end
 place()
 screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
 local btn=box(root,4,16,326,86,"081327",17,nil,"TextButton")
 btn.Name="OpenPetRates" btn.Text="" btn.AutoButtonColor=false
 box(btn,156,77,14,14,accent,3,45)
 local body=box(btn,2,2,322,81,"FFFFFF",15)
 skin.fade(body,"233A58","081225",65)
 skin.edge(body,accent,1.8,.08)
 local tile=box(body,11,10,60,60,"FFFFFF",17)
 skin.fade(tile,accent,shade,58)
 skin.edge(tile,accent,1.5,.3)
 local egg=box(tile,9,9,42,42,"FFFFFF",21,-14)
 local shell=skin.fade(egg,"FFFFFF",shade,90)
 shell.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,rgb("FFFFFF")),ColorSequenceKeypoint.new(.46,rgb("D3E6FF")),ColorSequenceKeypoint.new(.51,rgb(accent)),ColorSequenceKeypoint.new(1,rgb(shade))})
 skin.edge(egg,navy,2)
 box(egg,-1,18,44,5,navy,2)
 box(egg,7,5,11,4,"FFFFFF",2,-24)
 local lock=box(egg,12,12,18,18,navy,9)
 box(lock,4,7,10,7,accent,4)
 for j=0,2 do box(lock,3+4*j,4-math.abs(j%2),3,3,accent,2) end
 for _,k in {0,90} do box(tile,48,2,3,12,"FFF8CB",2,k) end
 local title=label(body,84,7,170,27,spec.name.." 펫 뽑기",21,"FFFFFF",true)
 title.Font=Enum.Font.BuilderSansExtraBold
 local coin=box(body,85,39,15,15,"F9A51D",9)
 skin.edge(coin,"FFDD73",1)
 box(coin,5,3,5,9,"FFEF9B",2)
 local digits=tostring(spec.price):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")
 local price=label(body,106,34,145,23,"1회  "..digits.." 코인",15,"FFD477",true)
 local function fit(o,size)
  o.TextScaled=true o.TextWrapped=false
  new("UITextSizeConstraint",o,{MaxTextSize=size})
 end
 fit(title,21)
 fit(price,15)
 local function balance()
  local http=game:GetService("HttpService")
  local ok,data=pcall(http.JSONDecode,http,player:GetAttribute("HUD16State") or "{}")
  local low=ok and data.Coins and require(game.ReplicatedStorage.ToolCatalog).cash.less(data.Coins,spec.price)
  price.TextColor3=rgb(low and "FF788B" or "FFD477")
 end
 balance()
 local changed=player:GetAttributeChangedSignal("HUD16State"):Connect(balance)
 fit(label(body,84,55,151,21,"확률표 열기  ›",15,accent,true),15)
 box(body,242,14,1,52,"445371")
 local base=box(body,258,16,48,50,shade,12)
 local key=box(base,0,0,48,45,"FFFFFF",11)
 skin.fade(key,"FFFFFF","CBDEEF",82)
 local str=if input==Enum.ProximityPromptInputType.Touch then "탭" elseif input==Enum.ProximityPromptInputType.Gamepad then p.GamepadKeyCode.Name:gsub("Button","") else p.KeyboardKeyCode.Name
 local letter=label(key,0,0,48,45,str,23,navy)
 letter.Font=Enum.Font.BuilderSansExtraBold
 local function press(down)
  key.Position=off(0,down and 4 or 0)
  key.BackgroundColor3=rgb(down and accent or "FFFFFF")
 end
 btn.MouseEnter:Connect(function() key.BackgroundColor3=rgb(accent) end)
 btn.MouseLeave:Connect(function() press(false) end)
 btn.MouseButton1Down:Connect(function() press(true) end)
 btn.Activated:Connect(function()
  press(false)
  if active[p]==screen and p.Enabled and screen.Enabled then p:InputHoldBegin() p:InputHoldEnd() end
 end)
 local hud=gui:FindFirstChild("FirstPlay16")
 local modal
 if hud then
  local function refresh() screen.Enabled=not hud:GetAttribute("Modal") end
  modal=hud:GetAttributeChangedSignal("Modal"):Connect(refresh)
  refresh()
 end
 local cleanup=p.Destroying:Once(function() hide(p) end)
 screen.Destroying:Once(function()
  changed:Disconnect() cleanup:Disconnect()
  if modal then modal:Disconnect() end
 end)
 tween:Create(btn,TweenInfo.new(.21,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Position=off(4,4)}):Play()
end
local function show(p,input)
 if p.Name=="OpenPets" and p.Style==Enum.ProximityPromptStyle.Custom then
  petPrompt(p,input)
  return
 end
 local t=themes[p.Name]
 if not t or not p.Parent or p.Style~=Enum.ProximityPromptStyle.Custom then return end
 hide(p)
 local screen=Instance.new("ScreenGui")
 screen.Name="Counter_"..p.Name
 screen.ResetOnSpawn=false
 screen.DisplayOrder=9
 local b=box(screen,0,0,262,94,navy)
 b.Name="Prompt"
 b.BackgroundTransparency=1
 b.AnchorPoint=Vector2.new(.5,.5)
 local function position()
  local s=screen.AbsoluteSize
  b.Position=UDim2.fromScale(.5,s.Y<505 and .41 or s.X<970 and .48 or .62)
 end
 screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(position)
 position()
 local btn=box(b,8,6,246,70,"091828",11,nil,"TextButton")
 btn.Name="Interact";btn.Text="";btn.AutoButtonColor=false
 box(btn,116,59,14,14,t[3],3,45)
 box(btn,1,1,244,65,t[3],10)
 local body=box(btn,3,3,240,61,navy,9)
 skin.plate(body,t[3])
 skin.hover(btn,body,t[3])
 for i=1,3 do box(btn,146+8*i,14,4,10,t[3],1,26).BackgroundTransparency=.18*i end
 local tile=box(btn,10,9,48,48,p.Name=="UpgradeTree" and t[3] or t[4],14)
 skin.edge(tile,t[3],1.5,.2)
 icon(tile,p.Name,t[3])
 label(btn,69,9,117,20,t[2],13,t[3],true)
 label(btn,68,26,119,32,t[1],20,"FFFFFF",true)
 local base=box(btn,190,11,45,46,t[4],11)
 local key=box(base,0,0,45,42,"F6FBFF",11)
 skin.edge(key,t[3],1,.25)
 skin.fade(key,"FFFFFF","C6E2F9")
 local touch=input==Enum.ProximityPromptInputType.Touch
 local gamepad=input==Enum.ProximityPromptInputType.Gamepad
 label(key,0,0,45,42,touch and "탭" or gamepad and "X" or p.KeyboardKeyCode.Name,touch and 17 or 23,navy)
 btn.MouseEnter:Connect(function() key.BackgroundColor3=rgb(t[3]) end)
 btn.MouseLeave:Connect(function() key.BackgroundColor3=rgb("F6FBFF");key.Position=off(0,0) end)
 btn.MouseButton1Down:Connect(function() key.Position=off(0,4) end)
 btn.Activated:Connect(function()
  key.Position=off(0,0)
  if active[p]==screen and p.Enabled then p:InputHoldBegin();p:InputHoldEnd() end
 end)
 local cleanup=p.Destroying:Once(function() hide(p) end)
 screen.Destroying:Once(function() cleanup:Disconnect() end)
 active[p]=screen
 btn.Position=off(8,13)
 screen.Parent=gui
 tween:Create(btn,TweenInfo.new(.16,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=off(8,6)}):Play()
end
service.PromptShown:Connect(show)
service.PromptHidden:Connect(hide)]===])
stage(game.ServerScriptService, "Script", "PetStations", [===[local rs=game:GetService("ReplicatedStorage")
local api=require(script.Parent.HUDData)
local lab=require(rs:WaitForChild("PetProgression"))
local remote=rs:WaitForChild("PetStationAction")
local core=workspace:WaitForChild("Core52")
local plaza=core:WaitForChild("Plaza"):WaitForChild("Open Pet Gacha")
local stations,session,limits={},{},{}
local function ready(pl)
 local host=api.Host(pl)
 local key=pl:GetAttribute("Site")
 local plot=key and core:FindFirstChild(key)
 local ch=pl.Character
 local hum=ch and ch:FindFirstChildOfClass("Humanoid")
 local root=ch and ch:FindFirstChild("HumanoidRootPart")
 if plot and plot:GetAttribute("Occupant")==host.Name and host:GetAttribute("MineReady")
    and host:GetAttribute("Site")==key and api.Host(host)==host and api.Mine(host)
    and hum and hum.Health>0 and root then return root,host end
end
for _,cabinet in plaza:GetChildren() do
 local i=tonumber(cabinet.Name:sub(1,2))
 local spec=lab.machines[i]
 local part=cabinet:FindFirstChild("Cabinet collider")
 if not part or not spec then continue end
 local point=Instance.new("Attachment")
 point.Name="PetKiosk"
 point.Parent=part
 point.Position=Vector3.new(0,-part.Size.Y*.23,part.Size.Z/2+.25)
 stations[i]=point
 local prompt=Instance.new("ProximityPrompt")
 prompt.Name="OpenPets"
 prompt:SetAttribute("MachineIndex",i)
 prompt.Style=Enum.ProximityPromptStyle.Custom
 prompt.ActionText="가격과 확률 보기"
 prompt.ObjectText=spec.name.." 펫 뽑기"
 prompt.MaxActivationDistance=12
 prompt.RequiresLineOfSight=false
 prompt.Parent=point
 prompt.Triggered:Connect(function(pl)
  local root,host=ready(pl)
  if not root or (root.Position-point.WorldPosition).Magnitude>14 then return end
  session[pl]={id=i,host=host}
  remote:FireClient(pl,"open",i,point.WorldPosition)
 end)
end
remote.OnServerEvent:Connect(function(pl,op,slot,rank,rev,ownerId)
 local now=os.clock()
 if now<(limits[pl] or 0) then return end
 limits[pl]=now+.3
 local root,host=ready(pl)
 if not root or ownerId~=host.UserId then remote:FireClient(pl,"close") return end
 if op=="draw" then
  local s=session[pl]
  if not s or s.id~=slot or s.host~=host or (root.Position-stations[s.id].WorldPosition).Magnitude>14 then
   remote:FireClient(pl,"close") return
  end
 elseif op~="fuse" or type(slot)~="string" or #slot>5 then return end
 local id,grade,reason=api.PetAction(pl,op,slot,rank,rev)
 remote:FireClient(pl,"result",id,grade,reason,op)
end)
game.Players.PlayerRemoving:Connect(function(pl) limits[pl]=nil session[pl]=nil end)]===])

stage(game.ServerScriptService, "ModuleScript", "HUDConfig", [===[return {LobbyPlaceId=85006610134536,Store="DTC_Mine_HUD16_v1",StudioPersistence=true,MasterUserId=4652385659,MineAdmins={[4652385659]=true,[12177246024]=true,[12103154648]=true}}
]===])

stage(game.ServerScriptService, "ModuleScript", "MineArchive", [===[-- Each 64-stud section stores remaining occupancy and two bits per deposit.
-- 255 means unchanged, including the half-full surface. Coordinates are plot-local.
local codec=game:GetService("EncodingService")
local algo=Enum.CompressionAlgorithm.Zstd
local http=game:GetService("HttpService")
local A={}
local cells=38*38*16
local bytes=cells+100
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
function A.write(a,x,y,z,left)
 local i=math.floor(y/16)
 buffer.writeu8(section(a,i),((y%16)*38+x)*38+z,left)
 a.last=math.max(a.last,i)
end
function A.empty(a,x,y,z)
 local b=a.blocks[math.floor(y/16)]
 return b~=nil and buffer.readu8(b,((y%16)*38+x)*38+z)==0
end
function A.flow(a,x,y,z,left)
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
 local offset=((depth/4%16)*38+x)*38
 local pad=(#row-38)/2
 for z=1+pad,38+pad do
  local left=buffer.readu8(b,offset+z-1-pad)
  if buffer.len(b)==wetBytes and buffer.readbits(b,bytes*8+offset+z-1-pad,1)==1 then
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
 return {version=1,seed=a.seed,volume=a.volume,rigDepth=a.rigDepth,pages=pages}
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
   assert(size==bytes or size==wetBytes)
   local b=codec:DecompressBuffer(compressed,algo)
   assert(buffer.len(b)==size)
   a.blocks[i]=b
   a.packed[k]=v
   a.last=math.max(a.last,i)
  end
 end
 return a
end
return A
]===])

stage(game.ServerScriptService, "ModuleScript", "HUDData", [===[local P=game:GetService("Players")
local DSS=game:GetService("DataStoreService")
local H=game:GetService("HttpService")
local Config=require(script.Parent.HUDConfig)
local Archive=require(script.Parent.MineArchive)
local studio=game:GetService("RunService"):IsStudio()
local store
local persistent=game.GameId>0 and (not game:GetService("RunService"):IsStudio() or Config.StudioPersistence)
if persistent then store=DSS:GetDataStore(Config.Store..(studio and "_Studio" or "")) end
local profiles,loading={},{}
local closing=false
local api={}
local pets={["pet0"]={1,5},
["pet1"]={2,5},
["pet2"]={3,5},
["pet3"]={1,5},
["pet4"]={2,5},
["pet5"]={3,5},
["pet6"]={1,5},
["pet7"]={2,5},
["pet8"]={2,8},
["pet9"]={3,8},
["pet10"]={1,8},
["pet11"]={2,8},
["pet12"]={3,8},
["pet13"]={3,10},
["pet14"]={1,10},
["pet15"]={2,10},
["pet16"]={3,10},
["pet17"]={1,10},
["pet18"]={1,12},
["pet19"]={2,12},
["pet20"]={3,12},
["pet21"]={1,12},
["pet22"]={2,12},
["pet23"]={2,15},
["pet24"]={3,15},
["pet25"]={1,15},
["pet26"]={2,15},
["pet27"]={3,20},
["pet28"]={1,20},
["pet29"]={2,20}}

local catalog={"rusted_coin","blue_sherd","clay_foot","jug_handle","slotted_lid","open_jar","coin_jar","brass_tank","braided_wick","smoke_glass","enamel_shade","hanging_bail","wick_lamp","patrol_lantern","brass_key","swirl_marble","bearing_dial","magnet_needle","open_compass","return_compass","antique_gear","crankshaft","power_coil","spiral_bit","drive_spindle","prototype_head","founder_badge","laurel_frame","amber_grip","founder_sealplate","grand_seal"}
local recipes=require(game.ReplicatedStorage:WaitForChild("RelicRecipes"))
local relics={}
for _,id in catalog do if not recipes[id] then table.insert(relics,id) end end
assert(#relics==21)
local buriedRelics={DieselCar=true,PharaohTomb=true,DavyJonesShip=true,PoseidonTrident=true,TrojanHorse=true,NoahsArk=true,Tyrannosaurus=true,Megalodon=true,UFO=true,TimeMachine=true}

local oreCatalog=require(game.ReplicatedStorage:WaitForChild("OreCatalog"))
local petLab=require(game.ReplicatedStorage:WaitForChild("PetProgression"))
local function empty()
 return {BestDepth=0,Coins=0,Gems=0,Pets={},Equipped={},Relics={},Ores={Iron=0,Lapis=0,Emerald=0,Diamond=0},Bag=1,Surface=false}
end
local function integer(n)
 return type(n)=="number" and n>=0 and n<=9007199254740991 and n==math.floor(n)
end
local shop=require(game.ReplicatedStorage:WaitForChild("ToolCatalog"))
local function startingTools()
 return {active="Spade",levels={Master=1,Spade=1}}
end
local cash=shop.cash
local function restoreSlots(gear,pl)
 shop.normalize(gear)
 if not api.IsMineAdmin(pl) then
  if gear.active=="Master" then gear.active=gear.slots[2] end
  table.remove(gear.slots,1)
 end
end
local function validTools(tools)
 if type(tools)~="table" or type(tools.levels)~="table" or not shop.tools[tools.active]
  or not tools.levels[tools.active] or not tools.levels.Master then return false end
 for id,lv in tools.levels do
  if not shop.tools[id] or not integer(lv) or lv<1 or lv>#shop.upgrades+1 then return false end
 end
 return true
end
local function valid(d)
 if type(d)=="table" and d.SpeedTier~=nil and (not integer(d.SpeedTier) or d.SpeedTier>#shop.speedPrices) then return false end
 if type(d)=="table" then
  if d.CoolerTier~=nil and (not integer(d.CoolerTier) or d.CoolerTier<1 or d.CoolerTier>5) then return false end
  if d.RigRotation~=nil and not integer(d.RigRotation) then return false end
  if d.RigRemainder~=nil then
   if type(d.RigRemainder)~="table" then return false end
   for _,v in d.RigRemainder do if not integer(v) or v>=oreCatalog.volumePerUnit*255 then return false end end
  end
 end
 if type(d)=="table" and d.RigLevel~=nil and (not integer(d.RigLevel) or not shop.rigs[d.RigLevel]) then return false end
 if type(d)=="table" and d.BestDepth~=nil and not integer(d.BestDepth) then return false end
 if type(d)=="table" and d.Tools~=nil and not validTools(d.Tools) then return false end
 if type(d)~="table" or not cash.valid(d.Coins) or not integer(d.Gems) or not integer(d.Bag) or not shop.bags[d.Bag] or type(d.Surface)~="boolean" then return false end
 for _,k in {"Pets","Equipped","Relics","Ores"} do if type(d[k])~="table" then return false end end
 if (d.PetStacks~=nil or d.PetRevision~=nil) and not petLab.valid(d) then return false end
 local check={}
 for _,id in ipairs(d.Equipped) do
  if not pets[id] or not d.Pets[id] or check[id] then return false end
  check[id]=true
 end
 for _,n in d.Ores do if not integer(n) then return false end end
 if d.TerrainRemainder~=nil then
  if type(d.TerrainRemainder)~="table" then return false end
  for _,n in d.TerrainRemainder do
   if not integer(n) or n>=oreCatalog.volumePerUnit*255 then return false end
  end
 end
 return #d.Equipped<=3
end
function api.IsMineAdmin(pl)
 return Config.MineAdmins~=nil and Config.MineAdmins[pl.UserId]==true
end
local function sync(pl)
 pl:SetAttribute("MineAdmin",api.IsMineAdmin(pl))
 local s=profiles[pl]
 local d=s.d
 if s.host and profiles[s.host] then
  d=table.clone(d)
  d.Gems=profiles[s.host].home.Gems
 end
 local active=profiles[s.host or pl]
 local mask=shop.relicMask(Archive,active and active.mine)
 pl:SetAttribute("PlotRelicMask",mask)
 pl:SetAttribute("MiningSpeedTier",d.SpeedTier or 0)
 d=table.clone(d)
 d.ReturnSpot=nil
 d.PlotRelicMask=mask
 d.PetOwner=(s.host or pl).UserId
 d.RigOwner=active and (s.host or pl).UserId
 d.RigLevel=active and active.home.RigLevel or 1
 pl:SetAttribute("BagVisualTier",if api.IsMineAdmin(pl) then #shop.bags else d.Bag)
 pl:SetAttribute("HUD16State",H:JSONEncode(d))
end
function api.RefreshRelics(owner,id)
 local message
 for _,r in ipairs(shop.relics) do
  if r[1]==id then message=r[3].." 회수  ·  "..r[4] break end
 end
 for member,s in profiles do
  if (member==owner or s.host==owner) and not s.closing then
   sync(member)
   if message and member.Parent==P then game.ReplicatedStorage.HUD16Action:FireClient(member,message) end
  end
 end
end
-- The save is private to the owner. Guest wallets live on the host's profile.
local function loseBag(pl,s,ch)
 if s.dead==ch or s.closing or not pl:GetAttribute("Site") then return end
 s.dead=ch
 local d=s.d
 local lost=0
 for key,n in d.Ores do lost+=n d.Ores[key]=0 end
 d.TerrainRemainder={}
 if not s.host then s.home.ReturnSpot=nil end
 sync(pl)
 if lost>0 and typeof(pl)=="Instance" and pl.Parent==P then
  game.ReplicatedStorage.HUD16Action:FireClient(pl,"사망으로 가방 속 자원 "..lost.."개를 잃었어요.")
 end
end

function api.TrackPosition(pl,ch)
 local s=profiles[pl]
 if not s or s.closing or not ch or ch~=pl.Character or s.dead==ch then return end
 local hum=ch:FindFirstChildOfClass("Humanoid")
 if not hum then return end
 if hum.Health<=0 then loseBag(pl,s,ch) return end
 if not s.placed or s.host or not pl:GetAttribute("MineReady") then return end
 local root=ch:FindFirstChild("HumanoidRootPart")
 local plot=workspace.Core52:FindFirstChild(pl:GetAttribute("Site") or "")
 if not root or not plot or not root:IsDescendantOf(workspace) then return end
 local pos=root.Position
 local pad=plot.DigSite.Position
 local delta=pos-Vector3.new(math.round(pad.X/4)*4,0,math.round(pad.Z/4)*4)
 local mode="world"
 local cf=root.CFrame
 if math.abs(delta.X)<=76 and math.abs(delta.Z)<=76 then
  -- Terrain coordinates do not rotate when moving between plots.
  cf=cf+(delta-pos)
  mode="mine"
 elseif math.abs(pos.X-pad.X)<=126 and math.abs(pos.Z-pad.Z)<=126 then
  cf=plot.Owner.CFrame:ToObjectSpace(cf)
  mode="yard"
 elseif pos.Y< -12 then return end
 local _,yaw=cf:ToOrientation()
 local p=cf.Position
 if p.X==p.X and p.Y==p.Y and p.Z==p.Z and yaw==yaw and p.Magnitude<21000 then
  s.home.ReturnSpot={mode,p.X,p.Y,p.Z,yaw}
 end
end

local function openSpot(ch,pos)
 local params=RaycastParams.new()
 params.FilterType=Enum.RaycastFilterType.Exclude
 params.FilterDescendantsInstances={ch}
 params.RespectCanCollide=true
 params.IgnoreWater=true
 local up=Vector3.yAxis
 local half=Vector3.one*2
 local region=Region3.new(pos-half,pos+half):ExpandToGrid(4)
 local solid=workspace.Terrain:ReadVoxelChannels(region,4,{"SolidOccupancy"}).SolidOccupancy
 local d=((pos-region.CFrame.Position+region.Size/2)/4):Floor()+Vector3.one
 if solid[d.X][d.Y][d.Z]>.7 then return false end
 if workspace:Raycast(pos-up*1.35,up*3.4,params) then return false end
 local box=OverlapParams.new()
 box.FilterType=Enum.RaycastFilterType.Exclude
 box.FilterDescendantsInstances={ch}
 box.RespectCanCollide=true
 for _,part in workspace:GetPartBoundsInBox(CFrame.new(pos),Vector3.new(1.45,3.2,1.45),box) do
  if part.CanCollide and not part.Parent:FindFirstChildOfClass("Humanoid") then return false end
 end
 return true
end

function api.ResumePosition(pl,plot,loaded)
 local s=profiles[pl]
 if not s or s.closing or s.host or s.placed or pl:GetAttribute("Site")~=plot.Name then return false end
 s.placed=true
 local spot=s.home.ReturnSpot
 s.home.ReturnSpot=nil
 if type(spot)~="table" then return false end
 local ch=pl.Character
 local root=ch and ch:FindFirstChild("HumanoidRootPart")
 local hum=ch and ch:FindFirstChildOfClass("Humanoid")
 if not root or not hum or hum.Health<=0 or s.dead==ch then return false end
 for i=2,5 do if type(spot[i])~="number" or not (math.abs(spot[i])<21000) then return false end end
 local target=CFrame.new(spot[2],spot[3],spot[4])*CFrame.Angles(0,spot[5],0)
 local pad=plot.DigSite.Position
 if spot[1]=="mine" then
  if math.abs(spot[2])>76 or math.abs(spot[4])>76 or spot[3]< -loaded then return false end
  target+=Vector3.new(math.round(pad.X/4)*4,0,math.round(pad.Z/4)*4)
 elseif spot[1]=="yard" then
  target=plot.Owner.CFrame*target
  if target.Y< -12 then return false end
 elseif spot[1]~="world" or target.Y< -12 then return false end
 if math.abs(target.X)>750 or math.abs(target.Z)>750 or target.Y>250 then return false end
 for _,other in workspace.Core52:GetChildren() do
  local site=other:FindFirstChild("DigSite")
  if site and other~=plot and math.abs(site.Position.X-target.X)<=125 and math.abs(site.Position.Z-target.Z)<=125 then return false end
 end
 for _,rise in {0,1,2,4} do
  local candidate=target+Vector3.yAxis*rise
  if openSpot(ch,candidate.Position) then
   ch:PivotTo(candidate*root.CFrame:ToObjectSpace(ch:GetPivot()))
   root.AssemblyLinearVelocity=Vector3.zero
   root.AssemblyAngularVelocity=Vector3.zero
   return true
  end
 end
 return false
end

function api.load(pl)
 if closing or profiles[pl] or loading[pl] then return end
 loading[pl]=true
 local session=H:GenerateGUID(false)
 local data,mine,guests
 if not store then data=empty() mine=Archive.open(nil) else
  for i=1,5 do
   local ok,res=pcall(function()
    return store:UpdateAsync("u"..pl.UserId,function(old)
     old=old or {data=empty()}
     if old.lock and old.lock~=session and os.time()<(old.expiry or 0) then return nil end
     if not valid(old.data) then return nil end
     if old.guests~=nil and type(old.guests)~="table" then return nil end
     return {data=old.data,mine=old.mine,guests=old.guests,lock=session,expiry=os.time()+150},{pl.UserId}
    end)
   end)
   if ok and res then
    local decoded,result=pcall(Archive.open,res.mine,store,pl.UserId)
    if decoded then data=res.data guests=res.guests mine=result break end
    warn("Mine archive load failed",pl.UserId,result)
   elseif not ok then
    warn("Profile load failed",pl.UserId,res)
    if studio and (tostring(res):find("Studio access to APIs is not allowed",1,true) or tostring(res):find("API access is not enabled",1,true)) then
     data=empty() mine=Archive.open(nil) session=nil
     break
    end
   end
   if pl.Parent~=P then break end
   task.wait(i*1.5)
  end
 end
 loading[pl]=nil
 if not data then
  if pl.Parent==P then pl:Kick("데이터를 안전하게 열지 못했습니다. 잠시 뒤 다시 접속해 주세요.") end
  return
 end
 if not data.Tools and api.IsMineAdmin(pl) then data.Tools={active="Master",levels={Master=1}} end
 data.Tools=data.Tools or startingTools()
 -- Steel predates the entry-level pickaxe.
 if data.Tools.levels.Steel and not data.Tools.levels.Pick then data.Tools.levels.Pick=1 end
 restoreSlots(data.Tools,pl)
 data.TerrainRemainder=data.TerrainRemainder or {}
 data.BestDepth=data.BestDepth or 0
 if game:GetService("RunService"):IsStudio() and (not persistent or not session) and (Config.MasterUserId==pl.UserId or (game.GameId==0 and Config.LocalMaster==true)) then
  for id in pets do data.Pets[id]=true end
  for _,id in relics do data.Relics[id]=true end
  data.Equipped={"pet0","pet1","pet2"}
  data.Surface=true data.Bag=3
 end
 profiles[pl]={d=data,home=data,guests=guests or {},mine=mine,last=os.time(),session=session}
 pl:SetAttribute("SaveMode",if not store or not session then "Temporary" elseif studio then "Studio" else "Live")
 pl:SetAttribute("DugVolume",mine.volume)
 pl:SetAttribute("BestDigDepth",data.BestDepth)
 if closing or pl.Parent~=P then api.save(pl,true) return end
 sync(pl)
end
function api.save(pl,release)
 local s=profiles[pl]
 if s and s.placed then api.TrackPosition(pl,pl.Character) end
 if not s then return false end
 if release then
  if s.host and not closing and not s.closing then task.spawn(api.save,s.host,false) end
  s.closing=true
 end
 while s.busy do task.wait(.1) end
 if profiles[pl]~=s then return false end
 s.busy=true
 local success=not store or not s.session
 local session=s.session
 if not success then
  for i=1,3 do
   local ok,res=pcall(function()
    local snapshot=H:JSONDecode(H:JSONEncode(s.home))
    local guests=H:JSONDecode(H:JSONEncode(s.guests))
    local mine=Archive.pack(s.mine)
    Archive.stage(s.mine,mine,store,pl.UserId)
    return store:UpdateAsync("u"..pl.UserId,function(old)
     if not old or old.lock~=session or os.time()>=old.expiry then return nil end
     snapshot.BestDepth=math.max(snapshot.BestDepth,old.data.BestDepth or 0)
     if release then return {data=snapshot,guests=guests,mine=mine},{pl.UserId} end
     return {data=snapshot,guests=guests,mine=mine,lock=session,expiry=os.time()+150},{pl.UserId}
    end)
   end)
   if ok and res then success=true s.last=os.time() pl:SetAttribute("LastSaveTime",s.last) break end
   warn("Profile write failed",pl.UserId,res)
   task.wait(i)
  end
 end
 s.busy=false
 if not success then
  warn("HUD16 save failed",pl.UserId)
  if not release and os.time()-s.last>95 and pl.Parent==P then pl:Kick("저장 연결을 확인하고 다시 접속해 주세요.") end
 end
 if release then profiles[pl]=nil end
 return success
end
local function get(pl)
 local s=profiles[pl]
 if not s or s.closing then return nil end
 if s.host then
  local owner=profiles[s.host]
  if not owner or owner.closing or owner.host then return nil end
 end
 return s.d
end
local depthLimit=require(game:GetService("ReplicatedStorage"):WaitForChild("MineScale")).Studs
-- A guest account is part of the owner's snapshot, alongside the changed terrain.
-- Only the active wallet is replicated. No invitation survives a server change.
function api.Host(pl)
 local s=profiles[pl]
 return s and s.host or pl
end
local function show(pl,owner)
 pl:SetAttribute("BestDigDepth",owner.home.BestDepth)
 pl:SetAttribute("DugVolume",owner.mine.volume)
 sync(pl)
end
function api.Visit(pl,host)
 local s,owner=profiles[pl],profiles[host]
 if pl==host or closing or not get(pl) or not get(host) or s.host or owner.host then return false end
 for _,other in profiles do if other.host==pl then return false end end
 local key="u"..pl.UserId
 local d=owner.guests[key]
 if not d then
  d=empty()
  d.Tools=startingTools()
  d.TerrainRemainder={}
  owner.guests[key]=d
 elseif not valid(d) then return false end
 d.Tools=d.Tools or startingTools()
 restoreSlots(d.Tools,pl)
 d.TerrainRemainder=d.TerrainRemainder or {}
 api.TrackPosition(pl,pl.Character)
 s.host,s.d=host,d
 show(pl,owner)
 return true
end
function api.ReturnHome(pl)
 local s=profiles[pl]
 if not s or not s.host then return end
 local host=s.host
 s.host,s.d=nil,s.home
 show(pl,s)
 return host
end
function api.Mine(pl)
 local s=profiles[pl]
 return s and not s.closing and s.mine or nil
end
function api.Close()
 closing=true
 local n=0
 for p in profiles do
  n+=1
  task.spawn(function() api.save(p,true) n-=1 end)
 end
 while n>0 or next(loading) or next(profiles) do task.wait(.1) end
end
function api.RecordDig(pl,depth)
 pl=api.Host(pl)
 local d=get(pl)
 if not d or not integer(depth) or depth>depthLimit then return false end
 for member,profile in profiles do
  if member==pl or profile.host==pl then
   member:SetAttribute("DugVolume",profiles[pl].mine.volume)
   if depth>d.BestDepth then member:SetAttribute("BestDigDepth",depth) end
  end
 end
 if depth<=d.BestDepth then return false end
 d.BestDepth=depth
 sync(pl)
 local s=profiles[pl]
 if store and s.session and not s.flushing then
  s.flushing=true
  task.spawn(function()
   task.wait(8)
   while profiles[pl]==s and not s.closing do
    local goal=d.BestDepth
    local ok=api.save(pl,false)
    if ok and goal==d.BestDepth then break end
    task.wait(8)
   end
   s.flushing=false
  end)
 end
 return true
end
function api.Equipped(pl)
 local d=get(pl)
 return d and table.clone(d.Equipped) or {}
end
function api.CanReturn(pl)
 local d=get(pl)
 return d and d.Surface==true
end
local function syncSharedBalance(pl)
 sync(pl)
 for member,s in profiles do if s.host==pl then sync(member) end end
end
function api.ChangeCurrency(pl,key,amount)
 if key=="Gems" then pl=api.Host(pl) end
 local d=get(pl)
 if not d or (key~="Coins" and key~="Gems") or type(amount)~="number" or not integer(math.abs(amount)) then return false end
 if key=="Coins" then
  if amount<0 and cash.less(d.Coins,-amount) then return false end
  local nextValue=if amount<0 then cash.sub(d.Coins,-amount) else cash.add(d.Coins,amount)
  if not cash.valid(nextValue) then return false end
  d.Coins=nextValue
 else
  if not integer(d.Gems+amount) then return false end
  d.Gems+=amount
 end
 if key=="Gems" then syncSharedBalance(pl) else sync(pl) end
 return true
end
local randomPet=Random.new()
function api.PetAction(pl,op,slot,rank,rev)
 local d=get(pl)
 if not d or rev~=(d.PetRevision or 0) then return nil,nil,"보유 수량을 다시 확인해 주세요." end
 local id,grade
 if op=="draw" then
  id,grade=petLab.draw(d,slot,randomPet,cash)
  if not id then return nil,nil,"코인이 부족해요." end
 elseif op=="fuse" then
  if not petLab.fuse(d,slot,rank) then return nil,nil,"같은 등급의 같은 펫 5마리가 필요해요." end
  id,grade=slot,rank+1
 else return end
 sync(pl)
 return id,grade
end
function api.PetPower(pl)
 local d=get(pl)
 local values={}
 if d then
  for _,id in ipairs(d.Equipped) do
   local _,power=petLab.best(d,id)
   values[id]=power
  end
 end
 return values
end
function api.GrantPet(pl,id)
 local d=get(pl)
 if not d or not pets[id] then return false end
 petLab.add(d,id) sync(pl) return true
end
function api.Equip(pl,id,style)
 local d=get(pl)
 if not d or not pets[id] or d.Pets[id]~=true then return false end
 if style~=nil and style~="Original" and style~="Shiny" and style~="Golden" and style~="Core" then return false end
 local i=table.find(d.Equipped,id)
 local styles=d.PetStyles or {}
 if i then
  if not style or style==(styles[id] or "Original") then table.remove(d.Equipped,i) end
 elseif #d.Equipped<3 then table.insert(d.Equipped,id)
 else return false end
 if style then
  styles[id]=style
  d.PetStyles=styles
 end
 sync(pl) return true
end
function api.GrantReturn(pl)
 local d=get(pl)
 if not d then return false end
 d.Surface=true sync(pl) return true
end
function api.RigLevel(pl)
 local d=get(api.Host(pl))
 return d and d.RigLevel or 1
end
function api.UpgradeRig(pl,expected)
 local host=api.Host(pl)
 local d=get(host)
 local mine=api.Mine(host)
 if closing or not get(pl) or not d or not mine or api.Host(host)~=host then return end
 local level=api.RigLevel(host)
 local nextRig=shop.rigs[level+1]
 if expected~=level or not nextRig then return end
 local cost=nextRig.gemCost
 if d.Gems<cost then return "공동 보석이 "..(cost-d.Gems).."개 더 필요해요." end
 d.Gems-=cost
 d.RigLevel=level+1
 mine.rigDepth=0
 syncSharedBalance(host)
 return "시추기 "..d.RigLevel.."단계 업그레이드 완료 · 시추기 옆에서 다시 시작하세요."
end
function api.ToolAction(pl,op,id,expected)
 local d=get(pl)
 if op=="speedUpgrade" then
  if not d or api.Host(pl).UserId~=id then return "현재 부지에서 다시 시도해 주세요." end
  local tier=d.SpeedTier or 0
  local price=shop.speedPrices[tier+1]
  if not price or tier~=expected then return "현재 강화 단계를 확인해 주세요." end
  if cash.less(d.Coins,price) then return cash.format(cash.sub(price,d.Coins)).." 코인이 더 필요해요." end
  d.Coins=cash.sub(d.Coins,price)
  d.SpeedTier=tier+1
  sync(pl)
  return "전체 장비 타격 속도 +"..shop.speedPercent(d.SpeedTier).."% 강화 완료"
 end
 if not d or type(id)~="string" or not shop.tools[id] then return end
 if id=="Master" and (not api.IsMineAdmin(pl) or op=="toolUpgrade") then return end
 local gear=d.Tools
 local lv=gear.levels[id] or 0
 local cost,message
 if op=="bagUpgrade" then
  if api.IsMineAdmin(pl) then return end
  cost=shop.bagPrices[d.Bag]
  if not cost or expected~=d.Bag then return end
  message="가방 Lv."..(d.Bag+1).."  ·  "..shop.capacity(d.Bag+1,pl).."칸으로 늘어났어요."
 elseif op=="toolUpgrade" then
  cost=shop.upgrades[lv]
  if not cost or id~=gear.active or expected~=lv then return end
  message=shop.tools[id].name.." 강화 완료  ·  Lv."..(lv+1)
 elseif op=="toolBuy" and lv==0 then
  local row=shop.tools[id].row
  if not row or shop.offer(gear.levels,row)~=id then return end
  cost=shop.tools[id].cost
  message=shop.tools[id].name.." 구매 및 장착 완료"
 elseif op=="toolEquip" and lv>0 and gear.active~=id then
  cost=0
  message=shop.tools[id].name.." 장착 완료"
 else return end
 if cash.less(d.Coins,cost) then return cash.format(cash.sub(cost,d.Coins)).." 코인이 더 필요해요." end
 d.Coins=cash.sub(d.Coins,cost)
 if op=="bagUpgrade" then d.Bag+=1
 else
  if op~="toolEquip" then gear.levels[id]=lv+1 end
  gear.active=id
  if op=="toolBuy" then
   table.insert(gear.slots,id)
   restoreSlots(gear,pl)
  end
 end
 sync(pl)
 return message
end
function api.SelectSlot(pl,slot)
 local d=get(pl)
 if not d then return false end
 local id=d.Tools.slots[slot]
 if not id or not d.Tools.levels[id] then return false end
 if id~=d.Tools.active then
  d.Tools.active=id
  sync(pl)
 end
 return true
end
function api.ActiveTool(pl)
 local d=get(pl)
 if not d then return end
 local id=d.Tools.active
 return id,d.Tools.levels[id]
end
function api.UpgradeBag(pl,tier)
 local d=get(pl)
 if not d or tier~=d.Bag+1 or not shop.bags[tier] then return false end
 api.ToolAction(pl,"bagUpgrade",d.Tools.active,d.Bag)
 return d.Bag==tier
end
function api.RemoveOre(pl,key,n)
 local d=get(pl)
 if not d or not d.Ores[key] or not integer(n) or d.Ores[key]<n then return false end
 d.Ores[key]-=n sync(pl) return true
end
function api.Restore(pl,id)
 local d=get(pl)
 local needs=recipes[id]
 if not d or not needs or d.Relics[id] then return false end
 for _,v in needs do if d.Relics[v]~=true then return false end end
 d.Relics[id]=true
 sync(pl)
 return true
end
local function available(d,pl)
 if api.IsMineAdmin(pl) then return math.huge end
 local free=shop.capacity(d.Bag,pl)
 for _,n in d.Ores do free-=n end
 return math.max(0,free)
end
-- Work on a copy until the server has successfully written the terrain.
-- Store volumes as integer 1/255 stud³ units, matching quantized occupancy.
-- Facilities are stored on the plot owner's home profile.
local coolerCosts={25000,8000000,3000000000,8000000000000}
local cooling={10,25,40,55,70}
function api.Cooler(pl)
 local owner=api.Host(pl)
 local d=get(owner)
 if not d or api.Host(owner)~=owner then return 0,0 end
 local tier=d.CoolerTier or 1
 return tier,cooling[tier],coolerCosts[tier],cooling[tier+1]
end
function api.BuyCooler(pl,expected)
 local tier,_,price=api.Cooler(pl)
 if not price or expected~=tier or api.Host(pl)~=pl then return end
 local d=get(pl)
 if cash.less(d.Coins,price) then return cash.format(cash.sub(price,d.Coins)).." 코인이 더 필요해요." end
 d.Coins=cash.sub(d.Coins,price)
 d.CoolerTier=tier+1
 sync(pl)
 return "냉각기 "..(tier+1).."단계 · 열기 및 용암 피해 "..cooling[tier+1].."% 감소"
end

-- Long division avoids rounding deep-layer prices through a double.
local function splitCoins(amount,n)
 local digits=if type(amount)=="string" then amount else string.format("%.0f",amount)
 local share,extra="",0
 for i=1,#digits do
  local v=extra*10+string.byte(digits,i)-48
  share..=tostring(math.floor(v/n))
  extra=v%n
 end
 share=share:gsub("^0+","")
 return if #share<15 then tonumber(share) or 0 else share,extra
end
function api.BeginRig(owner,site)
 local d=get(owner)
 if not d or api.Host(owner)~=owner or owner:GetAttribute("Site")~=site then return end
 local party={}
 for pl,s in profiles do
  if pl.Parent==P and not s.closing and (pl==owner or s.host==owner) and pl:GetAttribute("Site")==site then
   table.insert(party,pl)
  end
 end
 if #party==0 then return end
 table.sort(party,function(a,b) return a.UserId<b.UserId end)
 local remainder=table.clone(d.RigRemainder or {})
 local gains={}
 local unit=oreCatalog.volumePerUnit*255
 local function take(key,ticks,depth)
  key=oreCatalog.harvestKey(key,depth)
  local value=(remainder[key] or 0)+ticks*64
  remainder[key]=value%unit
  local n=math.floor(value/unit)
  if n>0 then gains[key]=(gains[key] or 0)+n end
  return ticks
 end
 local done=false
 local function sell(entry)
  if done or entry.collected or entry.template or not oreCatalog.byKey[entry.name] then return false end
  gains[entry.name]=(gains[entry.name] or 0)+(entry.units or 1)
  entry.collected=true
  return true
 end
 local function commit()
  if done then return end
  done=true
  d.RigRemainder=remainder
  -- Divide the base sale first. Bonuses are independent of the other wallets.
  local share,extra=splitCoins(oreCatalog.quote(gains),#party)
  local total=0
  local first=d.RigRotation or 0
  d.RigRotation=(first+extra)%#party
  for i,pl in party do
   local base=if (i-1-first)%#party<extra then cash.add(share,1) else share
   local value=shop.saleValue(base,pl,true)
   total=cash.add(total,value)
   if value~=0 then
    local wallet=profiles[pl].d
    wallet.Coins=cash.add(wallet.Coins,value)
    sync(pl)
   end
  end
  return total,#party
 end
 return take,commit,sell
end
function api.RigRate(total,seconds)
 local tenths=math.round((seconds or 2)*10)
 local per,rem=splitCoins(cash.times(total,10),tenths)
 local digit=math.floor(rem*10/tenths)
 return cash.format(per)..(digit>0 and cash.less(per,1000) and "."..digit or "")
end

function api.BeginDig(pl)
 local d=get(pl)
 if pl.Character and profiles[pl] and profiles[pl].dead==pl.Character then return end
 if not d or available(d,pl)==0 then return nil end
 local free=available(d,pl)
 local original=d.TerrainRemainder
 local remainder=table.clone(original)
 local gains={}
 local unit=oreCatalog.volumePerUnit*255
 local function take(key,ticks,depth,wholeCell)
  if free==0 then return 0 end
  local material=key
  if depth then key=oreCatalog.harvestKey(key,depth) end
  local carry=remainder[key] or 0
  if depth and remainder[material] then
   carry+=remainder[material]
   remainder[material]=nil
  end
  local removed=if wholeCell or free==math.huge then ticks else math.min(ticks,math.floor((free*unit-carry)/64))
  carry+=removed*64
  local n=math.floor(carry/unit)
  remainder[key]=carry%unit
  if n>0 then
   gains[key]=(gains[key] or 0)+n
   free-=n
  end
  return removed
 end
 local function commit()
  if d.TerrainRemainder~=original then return end
  d.TerrainRemainder=remainder
  for key,n in gains do d.Ores[key]=(d.Ores[key] or 0)+n end
  if next(gains) then sync(pl) end
 end
 return take,commit
end
function api.SellAll(pl,expected)
 local d=get(pl)
 if not d then return 0 end
 local payout=shop.saleValue(oreCatalog.quote(d.Ores),pl)
 if expected~=nil and expected~=payout then return 0 end
 local balance=cash.add(d.Coins,payout)
 if payout==0 or not cash.valid(balance) then return 0 end
 for key in d.Ores do
  if oreCatalog.goodsByKey[key] then d.Ores[key]=0 end
 end
 d.Coins=balance
 sync(pl)
 return payout
end
local function collect(pl,entry,batch)
 local d=get(pl)
 if not d or entry.collected then return false end
 if pl.Character and profiles[pl].dead==pl.Character then return false end
 if entry.name=="SharedGem" then
  -- ChangeCurrency routes gems to the host and syncs all current guests.
  entry.collected=true
  if api.ChangeCurrency(pl,"Gems",1) then return true end
  entry.collected=false
  return false
 end
 if entry.name=="Relic" then
  if not buriedRelics[entry.artifact] and not table.find(relics,entry.artifact) then entry.artifact=relics[math.random(#relics)] end
  d.Relics[entry.artifact]=true
 elseif oreCatalog.byKey[entry.name] then
  if available(d,pl)==0 then return false end
  d.Ores[entry.name]=(d.Ores[entry.name] or 0)+1
 else return false end
 entry.collected=true
 if not batch then sync(pl) end
 return true
end
function api.Collect(pl,entry)
 return collect(pl,entry,false)
end
function api.CollectLayer(pl,entries)
 if not api.IsMineAdmin(pl) or api.Host(pl)~=pl then return end
 local changed=false
 for _,entry in entries do
  if collect(pl,entry,true) then changed=true end
 end
 if changed then sync(pl) end
end
api.PetStats=pets
return api
]===])

stage(game.ServerScriptService, "Script", "PlotCooling", [===[-- The prompt lives on the plot, independent of the tier model swapped by PlotCoolerService.
local api=require(script.Parent.HUDData)
local players=game:GetService("Players")
local rs=game:GetService("ReplicatedStorage")
local cash=require(rs.ToolCatalog).cash
local function active(plot)
 local owner=players:FindFirstChild(plot:GetAttribute("Occupant") or "")
 if owner and owner:IsA("Player") and owner:GetAttribute("Site")==plot.Name
    and owner:GetAttribute("MineReady") and api.Host(owner)==owner and api.Mine(owner) then return owner end
end
local function setup(plot)
 local mount=plot:GetAttribute("CoolerMount")
 if not mount then return end
 local point=Instance.new("Part")
 point.Name="CoolerControl"
 point.Size=Vector3.one
 point.Transparency=1
 point.Anchored=true
 point.CanCollide=false point.CanTouch=false point.CanQuery=false
 point.CFrame=mount*CFrame.new(0,4,-3)
 point.Parent=plot
 local prompt=Instance.new("ProximityPrompt")
 prompt.Name="CoolerUpgrade"
 prompt.MaxActivationDistance=13
 prompt.RequiresLineOfSight=false
 prompt.KeyboardKeyCode=Enum.KeyCode.E
 prompt.HoldDuration=1
 prompt.Enabled=false
 prompt.Parent=point
 local function refresh()
  local owner=active(plot)
  local tier,rate,cost,nextRate=1,0
  if owner then tier,rate,cost,nextRate=api.Cooler(owner) end
  plot:SetAttribute("CoolerTier",tier)
  plot:SetAttribute("CoolingPercent",rate)
  prompt.ObjectText="냉각기 Lv."..tier.."  ·  열기·용암 피해 −"..rate.."%"
  prompt.ActionText=if cost then "−"..nextRate.."% 강화  ·  "..cash.format(cost).." 코인" else "최대 단계"
  prompt.Enabled=owner~=nil
 end
 local held={}
 prompt.PromptButtonHoldBegan:Connect(function(pl)
  held[pl]={tier=plot:GetAttribute("CoolerTier"),time=os.clock()}
 end)
 prompt.Triggered:Connect(function(pl)
  local request=held[pl]
  held[pl]=nil
  local ch=pl.Character
  local root=ch and ch:FindFirstChild("HumanoidRootPart")
  local hum=ch and ch:FindFirstChildOfClass("Humanoid")
  if not request or os.clock()-request.time<.8 or os.clock()-request.time>5 or not root or not hum or hum.Health<=0
     or (root.Position-point.Position).Magnitude>14 then return end
  local owner=active(plot)
  if not owner then return end
  local message=if pl==owner then api.BuyCooler(pl,request.tier) else "냉각기는 부지 주인이 강화할 수 있어요."
  if message then rs.HUD16Action:FireClient(pl,message) end
  refresh()
 end)
 players.PlayerRemoving:Connect(function(pl) held[pl]=nil end)
 refresh()
 task.spawn(function() while point.Parent do task.wait(1) refresh() end end)
end
for _,key in {"A","B","C","D"} do setup(workspace:WaitForChild("Core52"):WaitForChild("Plot"..key)) end]===])
stage(game.ServerScriptService, "Script", "HUDService", [===[local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local Teleport=game:GetService("TeleportService")
local api=require(script.Parent.HUDData)
local config=require(script.Parent.HUDConfig)
local pets=api.PetStats
local rules=require(script.Parent.PlotRules)
local remote=game.ReplicatedStorage:WaitForChild("HUD16Action")
local states,limits,travelling={},{},{}
local function get(pl)
 local s=states[pl]
 if not s or s.char~=pl.Character then
  s={char=pl.Character,heat=0}
  states[pl]=s
  pl:SetAttribute("Heat",0)
 end
 s.equipped=api.Equipped(pl)
 s.petPower=api.PetPower(pl)
 local _,percent=api.Cooler(pl)
 s.cooling=percent
 s.ark=require(game.ReplicatedStorage.ToolCatalog).effects(pl).heat
 return s
end
local function measure(pl)
  local site=workspace:FindFirstChild("Core52")
  local plot=site and site:FindFirstChild(pl:GetAttribute("Site") or "")
  local pad=plot and plot:FindFirstChild("DigSite")
  local ch=pl.Character
  local body=ch and ch:FindFirstChild("HumanoidRootPart")
  local hum=ch and ch:FindFirstChildOfClass("Humanoid")
  if not (pad and body and hum) then return 0 end
  local pos=pad.CFrame:PointToObjectSpace(body.Position)
  if math.abs(pos.X)>pad.Size.X/2 or math.abs(pos.Z)>pad.Size.Z/2 then return 0 end
  local feet=pos.Y-body.Size.Y/2-hum.HipHeight-(hum.RigType==Enum.HumanoidRigType.R6 and 2 or 0)
  return math.max(0,math.floor(pad.Size.Y/2-feet+.5))
 end
 local mineScale=require(game.ReplicatedStorage:WaitForChild('MineScale'))
local contactHeat={Liquid=30}
local burnPerSecond=5
local REGEN=4

-- Read once around the avatar, then intersect individual body bounds with
-- the filled portion of each cell. Tools and accessories never count.
local function moltenContact(ch,d)
 if d<=0 then return nil end
 local root=ch:FindFirstChild("HumanoidRootPart")
 if not root then return nil end
 local depth=-root.Position.Y
 local band=mineScale.BlendWidth+10
 if not (depth>=mineScale.LavaStart-10 and depth<=mineScale.LavaEnd+10)
  and not (depth>=mineScale.Layers[2].bottom-band and depth<=mineScale.Layers[3].bottom+band) then return nil end
 local parts={}
 local lo,hi=root.Position,root.Position
 for _,part in ch:GetChildren() do
  if part:IsA("BasePart") and part~=root and (part.Position-root.Position).Magnitude<12 then
   local cf,h=part.CFrame,part.Size*.5
   local ext=cf.RightVector:Abs()*h.X+cf.UpVector:Abs()*h.Y+cf.LookVector:Abs()*h.Z
   local a,b=cf.Position-ext,cf.Position+ext
   lo,hi=lo:Min(a),hi:Max(b)
   table.insert(parts,{a,b})
  end
 end
 if #parts==0 then return nil end
 local region=Region3.new(lo-Vector3.one*.04,hi+Vector3.one*.04):ExpandToGrid(4)
 local origin=region.CFrame.Position-region.Size*.5
 local cells=workspace.Terrain:ReadVoxelChannels(region,4,{"LiquidOccupancy"}).LiquidOccupancy
 for x,plane in cells do
  for y,row in plane do
   for z,fill in row do
    if fill<=0 then continue end
    local v=origin+Vector3.new(x-1,y-1,z-1)*4
    for _,bounds in parts do
     local a,b=bounds[1],bounds[2]
     if b.X>v.X and a.X<v.X+4 and b.Z>v.Z and a.Z<v.Z+4
      and b.Y>v.Y and a.Y<=v.Y+4*fill+.04 then
      return if -v.Y<=mineScale.LavaEnd then "Lava" else "Liquid"
     end
    end
   end
  end
 end
end

local function setBurning(s,on)
 if not on then
  if s.flames then
   for _,fire in s.flames do fire:Destroy() end
   s.flames=nil
  end
  return
 end
 if s.flames then return end
 s.flames={}
 for _,names in {{"UpperTorso","Torso"},{"LeftUpperArm","Left Arm"},{"RightUpperArm","Right Arm"}} do
  local part=s.char:FindFirstChild(names[1]) or s.char:FindFirstChild(names[2])
  if part then
   local fire=Instance.new("Fire")
   fire.Name="MineOverheat"
   fire.Color=Color3.fromRGB(255,171,40)
   fire.SecondaryColor=Color3.fromRGB(255,61,12)
   fire.Size=if names[1]=="UpperTorso" then 5.4 else 2.4
   fire.Heat=6
   fire.Parent=part
   table.insert(s.flames,fire)
  end
 end
end

local function tickHeat(s,d,dt,contact)
 local slow,cool,resist=0,0,0
 for _,id in ipairs(s.equipped) do
  local stat=pets[id]
  local power=(s.petPower and s.petPower[id]) or stat[2]
  if stat[1]==1 then slow+=power
  elseif stat[1]==2 then cool+=power
  elseif stat[1]==3 then resist+=power end
 end
 local fraction=math.clamp(d/mineScale.Studs,0,1)
 local rate=if d<=0 then -18*(1+cool/100)
  else (.35+2.15*fraction+(contactHeat[contact] or 0))*math.max(0,1-slow/100)
 local factor=1-(s.cooling or 0)/100
 if d>0 then rate*=factor*(s.ark or 1) end
 local before=if contact=="Lava" then 100 else s.heat
 s.heat=math.clamp(before+rate*dt,0,100)
 if s.heat<100 then return 0 end
 -- Only charge the fraction of this step spent at the cap.
 local burningTime=if before==100 then dt else math.max(0,dt-(100-before)/rate)
 return burnPerSecond*burningTime*math.max(0,1-resist/100)*(if contact=="Lava" or contact=="Liquid" then factor else 1)
end

local function fail(pl)
 travelling[pl]=nil
 if pl.Parent then remote:FireClient(pl,"이동하지 못했어요. 잠시 후 다시 시도하세요.") end
end
Teleport.TeleportInitFailed:Connect(function(pl,_,_,id)
 if id==config.LobbyPlaceId and travelling[pl] then fail(pl) end
end)
-- Appraiser interaction is separate from the Robux shop.
local counters,workshops,nextSwitch={},{},{}
local function atCounter(pl,root)
 local character=pl.Character
 local body=character and character:FindFirstChild("HumanoidRootPart")
 local hum=character and character:FindFirstChildOfClass("Humanoid")
 return root and root:IsDescendantOf(workspace) and body and hum and hum.Health>0
  and (body.Position-root.Position).Magnitude<=12
end
for _,id in {"PlotA","PlotB","PlotC","PlotD"} do
 local plot=workspace.Core52[id]
 local smith=plot:FindFirstChild("Tool Works")
 local artisan=smith and smith:FindFirstChild("Toolsmith")
 local bench=artisan and artisan:FindFirstChild("HumanoidRootPart")
 if bench then
  local prompt=Instance.new("ProximityPrompt")
  prompt.Name="ToolWorkshop"
  prompt.ObjectText="도구 상인"
  prompt.ActionText="강화 · 도구 구매"
  prompt.KeyboardKeyCode=Enum.KeyCode.E
  prompt.GamepadKeyCode=Enum.KeyCode.ButtonX
  prompt.MaxActivationDistance=12
  prompt.RequiresLineOfSight=false
  prompt.Triggered:Connect(function(pl)
   if not pl:GetAttribute("Site") or not pl:GetAttribute("HUD16State") or travelling[pl] or pl:GetAttribute("Site")~=id or not atCounter(pl,bench) then return end
   counters[pl]=nil
   workshops[pl]=bench
   remote:FireClient(pl,"openWorkshop",prompt)
  end)
  prompt.Parent=bench
 end
 local exchange=plot:FindFirstChild("Ore Exchange")
 local npc=exchange and exchange:FindFirstChild("Appraiser")
 local root=npc and npc:FindFirstChild("HumanoidRootPart")
 if root then
  local prompt=Instance.new("ProximityPrompt")
  prompt.Name="AppraiseResources"
  prompt.ObjectText="광물 감정사"
  prompt.ActionText="자원 판매"
  prompt.KeyboardKeyCode=Enum.KeyCode.E
  prompt.GamepadKeyCode=Enum.KeyCode.ButtonX
  prompt.HoldDuration=0
  prompt.MaxActivationDistance=12
  prompt.RequiresLineOfSight=false
  prompt.Triggered:Connect(function(pl)
   if not pl:GetAttribute("Site") or not pl:GetAttribute("HUD16State") or travelling[pl] or pl:GetAttribute("Site")~=id or not atCounter(pl,root) then return end
   workshops[pl]=nil
   counters[pl]=root
   remote:FireClient(pl,"openExchange",prompt)
  end)
  prompt.Parent=root
 else
  warn("Missing appraiser at "..id)
 end
end
local function currentCounter(pl,part)
 local plot=workspace.Core52:FindFirstChild(pl:GetAttribute("Site") or "")
 return plot and part and part:IsDescendantOf(plot) and atCounter(pl,part)
end
remote.OnServerEvent:Connect(function(pl,op,id,expected)
 if not pl:GetAttribute("Site") or not pl:GetAttribute("HUD16State") or travelling[pl] then return end
 if pl.Character and pl.Character:GetAttribute("FocusUntil") then return end
 if op=="quickSlot" then
  if type(id)~="number" or id%1~=0 or id<1 or id>10 then return end
  local ch=pl.Character
  local hum=ch and ch:FindFirstChildOfClass("Humanoid")
  if not hum or hum.Health<=0 or os.clock()<(nextSwitch[pl] or 0) then return end
  nextSwitch[pl]=os.clock()+.05
  if not api.SelectSlot(pl,id) then return end
  local bag=pl:FindFirstChildOfClass("Backpack")
  if bag then
   for _,tool in bag:GetChildren() do
    if tool:IsA("Tool") and tool:GetAttribute("MasterDig") then hum:EquipTool(tool) break end
   end
  end
  return
 end
 if os.clock()<(limits[pl] or 0) then return end
 limits[pl]=os.clock()+.22
 if op=="equip" and type(id)=="string" and #id<=8 then
  api.Equip(pl,id,expected)
 elseif op=="rigUpgrade" then
  local host=api.Host(pl)
  local site=workspace.Core52:FindFirstChild(pl:GetAttribute("Site") or "")
  if not currentCounter(pl,workshops[pl]) or not site or host.UserId~=id
    or host.Parent~=Players or host:GetAttribute("Site")~=site.Name or not host:GetAttribute("MineReady")
    or site:GetAttribute("Occupant")~=host.Name or not site:FindFirstChild("VerticalExcavator1") then
   remote:FireClient(pl,"workshopResult","현재 부지의 도구 상점을 다시 열어 주세요.")
   return
  end
  local result=api.UpgradeRig(pl,expected)
  remote:FireClient(pl,"workshopResult",result or "시추기 단계가 바뀌었어요. 다시 확인해 주세요.")
 elseif op=="toolBuy" or op=="toolEquip" or op=="toolUpgrade" or op=="bagUpgrade" or op=="speedUpgrade" then
  if not currentCounter(pl,workshops[pl]) then return end
  local message=api.ToolAction(pl,op,id,expected)
  if message then remote:FireClient(pl,"workshopResult",message) end
 elseif op=="sellAll" then
  if not currentCounter(pl,counters[pl]) then return end
  local amount=api.SellAll(pl,id)
  if amount~=0 then remote:FireClient(pl,"exchangePaid",amount) end
 elseif op=="restore" and type(id)=="string" and #id<=32 then
  api.Restore(pl,id)
 elseif op=="focus" then
  local plot=rules.getOwnedSlot(api.Host(pl).UserId)
  local ch=pl.Character
  local root=ch and ch:FindFirstChild("HumanoidRootPart")
  local hum=ch and ch:FindFirstChildOfClass("Humanoid")
  if not plot or not root or not hum or hum.Health<=0 or plot.Name~=pl:GetAttribute("Site") then return end
  if root.Anchored or hum.SeatPart or ch:GetAttribute("FocusUntil") then return end
  local state=hum:GetState()
  if state==Enum.HumanoidStateType.Freefall or
   (hum.FloorMaterial==Enum.Material.Air and root.AssemblyLinearVelocity.Y<0
    and state~=Enum.HumanoidStateType.Swimming and state~=Enum.HumanoidStateType.Climbing) then return end
  local feet=root.Position.Y-root.Size.Y/2-hum.HipHeight-(hum.RigType==Enum.HumanoidRigType.R6 and 2 or 0)
  local seconds=1+8*math.clamp((.25-feet)/require(game.ReplicatedStorage.MineScale).Studs,0,1)
  seconds*=require(game.ReplicatedStorage.ToolCatalog).effects(pl).focus
  limits[pl]=os.clock()+seconds
  root.Anchored=true
  ch:SetAttribute("FocusDuration",seconds)
  ch:SetAttribute("FocusUntil",workspace:GetServerTimeNow()+seconds)
  local ok,err=pcall(function()
   while workspace:GetServerTimeNow()<ch:GetAttribute("FocusUntil") do
    Run.Heartbeat:Wait()
    if pl.Character~=ch or not root.Parent or hum.Health<=0 or pl:GetAttribute("Site")~=plot.Name then return end
   end
   if rules.getOwnedSlot(api.Host(pl).UserId)==plot then
    ch:PivotTo(rules.surfaceCFrame(plot))
   end
  end)
  ch:SetAttribute("FocusUntil",nil)
  ch:SetAttribute("FocusDuration",nil)
  if root.Parent then
   root.AssemblyAngularVelocity=Vector3.zero
   root.AssemblyLinearVelocity=Vector3.zero
   root.Anchored=false
  end
  if not ok then warn(err) end
 elseif op=="lobby" then
  if Run:IsStudio() then remote:FireClient(pl,"로비 이동은 게시된 게임에서만 가능해요.") return end
  if not config.LobbyPlaceId or config.LobbyPlaceId<=0 then fail(pl) return end
  travelling[pl]=true
  local host=api.Host(pl)
  if (host~=pl and not api.save(host,false)) or not api.save(pl,false) or not pcall(function() Teleport:TeleportAsync(config.LobbyPlaceId,{pl}) end) then fail(pl) end
 end
end)
local function startProfile(pl)
 local function watch(ch)
  local hum=ch:WaitForChild("Humanoid",10)
  if not hum or ch~=pl.Character then return end
  hum.Died:Once(function() api.TrackPosition(pl,ch) end)
 end
 pl.CharacterAdded:Connect(watch)
 pl.CharacterRemoving:Connect(function(ch) api.TrackPosition(pl,ch) end)
 if pl.Character then task.spawn(watch,pl.Character) end
 api.load(pl)
end
Players.PlayerAdded:Connect(startProfile)
for _,pl in Players:GetPlayers() do task.spawn(startProfile,pl) end
Players.PlayerRemoving:Connect(function(pl)
 nextSwitch[pl]=nil workshops[pl]=nil counters[pl]=nil states[pl]=nil limits[pl]=nil travelling[pl]=nil api.save(pl,true)
end)
task.spawn(function()
 while task.wait(40) do for _,p in Players:GetPlayers() do task.spawn(api.save,p,false) end end
end)
game:BindToClose(api.Close)
local elapsed=0
 Run.Heartbeat:Connect(function(dt)
  elapsed=elapsed+dt
  if elapsed<.1 then return end
  local step=elapsed;elapsed=0
  for _,pl in ipairs(Players:GetPlayers()) do
   if pl:GetAttribute("Site") then
    api.TrackPosition(pl,pl.Character)
    local s=get(pl)
    local hum=s.char and s.char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health>0 then
     local d=measure(pl)
     local damage=tickHeat(s,d,step,moltenContact(s.char,d))
     pl:SetAttribute("Heat",math.floor(s.heat))
     pl:SetAttribute("DTCDepth",d)
     if damage>0 then
      hum:TakeDamage(damage)
     elseif d==0 and s.heat<100 and hum.Health<hum.MaxHealth then
      hum.Health=math.min(hum.MaxHealth,hum.Health+REGEN*math.min(step,1))
     end
     setBurning(s,s.heat>=100 and hum.Health>0)
    else
     setBurning(s,false)
    end
   elseif states[pl] then
    setBurning(states[pl],false)
    states[pl]=nil
    pl:SetAttribute("Heat",0)
   end
  end
 end)

]===])

stage(game.StarterPlayer.StarterPlayerScripts, "LocalScript", "FirstHUD", [===[-- REDONGAMES | Mine HUD 16
local run=game:GetService("RunService")
local input=game:GetService("UserInputService")
local portrait,refreshCore
local me=game:GetService("Players").LocalPlayer
local root=me:WaitForChild("PlayerGui")
if root:FindFirstChild("FirstPlay13") or root:FindFirstChild("FirstPlay14") or root:FindFirstChild("FirstPlay16") then return end
local ui=Instance.new("ScreenGui")
ui.Name="FirstPlay16"
ui.ResetOnSpawn=false
ui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets
ui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
ui.DisplayOrder=9
ui.Enabled=false
ui.Parent=root
local scaleDepth=require(game:GetService("ReplicatedStorage"):WaitForChild("MineScale"))
local total=scaleDepth.Studs
local zones={}
for i,layer in ipairs(scaleDepth.Layers) do zones[i]={layer.bottom,layer.name,layer.hex} end
local function zone(m)
 return scaleDepth.layerAt(m).name
end
local layerText
local best,currentDepth=0,0
local coins,gems,ores=0,0,{}
local lastClick=-1
local tier,heat=1,0
local hpNumber,heatNumber,heatPlate,lastHealth,regenUntil= nil,nil,nil,nil,0
local remote=game:GetService("ReplicatedStorage"):WaitForChild("HUD16Action")
local DARK,NAVY,EDGE,GOLD,WHITE,CYAN="111D26","233641","536B72","F6BB52","FFF9E9","64E4CE"
local function obj(kind,parent,props)
 local a=Instance.new(kind)
 for k,v in pairs(props) do a[k]=v end
 a.Parent=parent
 return a
end
local off=UDim2.fromOffset
local color=Color3.fromHex
local function rect(p,x,y,w,h,c,r,angle,alpha,kind)
 local a=obj(kind or "Frame",p,{Position=off(x,y),Size=off(w,h),BackgroundColor3=color(c or DARK),BorderSizePixel=0,BackgroundTransparency=c and (alpha or 0) or 1,Rotation=angle or 0})
 if r and r>0 then obj("UICorner",a,{CornerRadius=UDim.new(0,r)}) end
 return a
end
local function dot(p,x,y,d,c) return rect(p,x,y,d,d,c,d/2) end
local function text(p,s,x,y,w,h,sz,c)
 return obj("TextLabel",p,{Size=off(w,h),Position=off(x,y),BackgroundTransparency=1,Text=s,TextColor3=color(c or WHITE),TextSize=sz,Font=Enum.Font.GothamBold})
end
local function btn(p,id,x,y,w,h,fn)
 local b=rect(p,x,y,w,h,nil,0,0,1,"ImageButton")
 b.Image="";b.Name=id;b.AutoButtonColor=false
 if id~="Backdrop" and id~="Dialog" and id~="Marker" then
  b.MouseEnter:Connect(function() b.Position=off(x,y-2) end)
  b.MouseLeave:Connect(function() b.Position=off(x,y) end)
  b.InputBegan:Connect(function(key)
   if key.UserInputType==Enum.UserInputType.MouseButton1 or key.UserInputType==Enum.UserInputType.Touch then b.Position=off(x,y+2) end
  end)
  b.InputEnded:Connect(function() b.Position=off(x,y) end)
 end
 b.Activated:Connect(function() if os.clock()-lastClick<.14 or not b.Parent then return end lastClick=os.clock() fn() end)
 return b
end
local function card(p,x,y,w,h,edge)
 rect(p,x,y+3,w,h,DARK,8,0,.32)
 rect(p,x,y,w,h,DARK,8)
 rect(p,x+2,y+2,w-4,h-5,NAVY,6)

 if edge and edge~=EDGE then rect(p,x+2,y+9,4,h-20,edge,2) end
end
local function group(p,x,y,scale)
 local a=rect(p,x,y,64,64)
 if scale~=1 then obj("UIScale",a,{Scale=scale}) end
 return a
end
local function star(p,x,y,c)
 rect(p,x-2,y-7,4,14,c,2)
 rect(p,x-7,y-2,14,4,c,2)
 rect(p,x-3,y-3,6,6,WHITE,1,45)
end

local packs={
 {"주머니","FFB32C","BD5411","FFF2CB","FFCE55"},
 {"일반 배낭","37CFFF","0869BA","DFF6FF","7FE9FF"},
 {"탐사 배낭","AB77FF","6730BA","F1E5FF","C49CFF"}
}
local workshop=require(game.ReplicatedStorage:WaitForChild("ToolCatalog"))
-- Capacity counts units. Inventory cards group units by resource type.
for i=4,#workshop.bags do
 packs[i]=if i<=8 then {"채굴 배낭","3DD8B2","087D74","E1FBF2","8BF7D5"}
    elseif i<=12 then {"심층 배낭","FF9862","C44920","FFF0E4","FFD58C"}
    elseif i<=16 then {"맨틀 배낭","F26A92","A82755","FFE9F0","FFB4BC"}
    elseif i<=20 then {"외핵 배낭","FFB935","AE5019","FFF4CC","FFE998"}
    else {"내핵 배낭","76D9FF","39488C","EAF4FF","BCF3FF"}
end
local function pouch(p,n)
 local kit=game.ReplicatedStorage:FindFirstChild("FoundryBags")
 local display=kit and kit:FindFirstChild("Display")
 if display and require(display).icon(p,me:GetAttribute("MineAdmin") and #workshop.bags or n) then return end
 if n==1 then
  rect(p,14,5,35,20,DARK,6,-7);rect(p,17,8,29,15,"FF9E22",4,-7)
  rect(p,24,6,9,14,"FFF18B",2,-18)
  rect(p,6,19,52,42,DARK,17);rect(p,9,22,46,36,"CA560E",15)
  rect(p,10,21,41,33,"FF9424",14);rect(p,13,24,32,26,"FFCA32",11)
  rect(p,17,29,5,11,"FFF39E",2,17)
  rect(p,15,15,34,10,"763717",4);rect(p,15,17,34,5,"FFD066",2)
  rect(p,40,20,5,16,"FFDF84",2,-22);rect(p,46,18,5,13,"F6AA34",2,-48)
  rect(p,26,31,15,15,"B85713",3,45);rect(p,29,34,9,9,"FFF7BB",2,45)
 else
  local leather=if n==2 then "1289ED" elseif n==3 then "8144EA" else packs[n][3]
  local trim=if n==2 then "79ECFF" elseif n==3 then "E2A4FF" else packs[n][5]
  rect(p,20,2,24,15,DARK,6);rect(p,25,6,14,9,trim,4)
  rect(p,2,25,60,32,DARK,7);rect(p,5,28,54,25,trim,5)
  rect(p,8,9,48,53,DARK,10);rect(p,11,12,42,46,leather,7)
  rect(p,11,13,42,17,trim,5);rect(p,16,36,32,18,DARK,5)
  rect(p,18,38,28,13,trim,3);rect(p,28,23,8,12,GOLD,2)
  if n>=3 then rect(p,26,38,12,12,DARK,3,45);rect(p,29,41,6,6,CYAN,1,45) end
 end
end
local function heart(p,x,y,s,c)
 dot(p,x,y,s*.59,c);dot(p,x+s*.41,y,s*.59,c)
 rect(p,x+s*.21,y+s*.22,s*.58,s*.58,c,2,45)
end
local progressFill
local canvas,w,h,compact,modal,depthText,percentText,flag,trackLength,hpFill,tempFill,prev
local draw
local feedback
local bagOffset=0
local activeCounter
local function releaseCounter()
 if activeCounter and activeCounter.Parent then activeCounter.Enabled=true end
 activeCounter=nil
end
local function shopMotion(success)
 local panel=canvas and canvas:FindFirstChild("Dialog")
 if not panel then return end
 local size=panel:FindFirstChildOfClass("UIScale")
 if not size then return end
 local tween=game:GetService("TweenService")
 local z=size.Scale
 panel.AnchorPoint=Vector2.new(.5,.5)
 panel.Position=UDim2.fromScale(.5,.5)
 size.Scale=z*(success and .96 or .86)
 tween:Create(size,TweenInfo.new(.28,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=z}):Play()
 if not success then return end
 local sale=modal=="감정사"
 for i=1,16 do
  local side=i%2==0 and 1 or -1
  local x=panel.Size.X.Offset*(side>0 and .84 or .16)
  local y=panel.Size.Y.Offset*.78
  local r=6+i%4*2
  local chip=rect(panel,x,y,r,r,sale and "FFCA36" or "51F5DB",sale and r/2 or 2,45)
  chip.ZIndex=15
  obj("UIStroke",chip,{Color=color(sale and "FFECA0" or "D7FFFF"),Thickness=1.5})
  local info=TweenInfo.new(.44+i%5*.06,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
  tween:Create(chip,info,{Position=off(x+side*(24+i%6*14),y-64-i*10),Rotation=210,BackgroundTransparency=1}):Play()
  tween:Create(chip.UIStroke,info,{Transparency=1}):Play()
  game.Debris:AddItem(chip,.8)
 end
end
local function show(m)
 ui:SetAttribute("EffectsOpen",false)
 if m~="감정사" and m~="도구 상점" then releaseCounter() end
 bagOffset=0;feedback=nil;modal=m;ui:SetAttribute("Modal",m);draw()
 if m=="감정사" or m=="도구 상점" then shopMotion(false) end
end
local usedSlots=0
local cash=require(game.ReplicatedStorage:WaitForChild("ToolCatalog")).cash
local bagCatalog=require(game.ReplicatedStorage:WaitForChild("OreCatalog"))
local function unlimited() return me:GetAttribute("MineAdmin")==true end
local function capacity() return unlimited() and math.huge or workshop.capacity(tier,me) end
local function limitText() return unlimited() and "∞" or tostring(capacity()) end
local function gauge(a,x,y,width,value,c)
 rect(a,x,y,width,14,DARK,6)
 if value>0 then rect(a,x+3,y+3,(width-6)*value,8,c,4) end
 for i=1,4 do rect(a,x+width*i/5,y+3,2,8,DARK,1,0,.46) end
end
local function emblem(p,id)
 if id=="유물" then
  dot(p,3,3,58,DARK);dot(p,6,6,52,GOLD);dot(p,10,10,44,"986336");dot(p,13,13,38,NAVY)
  for i=0,3 do local t=i*math.pi/2;rect(p,30+19*math.cos(t),28+19*math.sin(t),4,8,"FFDB84",1,90*i+90) end
  rect(p,25,15,14,34,CYAN,3,31);rect(p,28,18,8,28,"1989A0",2,31);dot(p,27,27,10,WHITE)
 elseif id=="로비" then
  -- Lobby gate, built like the timber portal at the plot
  rect(p,8,10,48,45,DARK,5)
  rect(p,17,19,30,32,"267D86",3);rect(p,23,25,18,26,CYAN,1)
  for _,x in ipairs({8,44}) do
   rect(p,x,13,12,42,DARK,2);rect(p,x+3,17,6,30,"BC7847",1)
   rect(p,x+1,40,10,6,"95A7A8",1)
  end
  rect(p,3,5,58,16,DARK,3);rect(p,6,8,52,9,"D59555",2)
  for i=0,3 do rect(p,11+i*12,8,5,9,"835031",1,24) end
  rect(p,24,4,16,16,DARK,2,45);rect(p,27,7,10,10,GOLD,1,45)
  rect(p,6,49,52,8,DARK,2);rect(p,13,50,38,3,"D3E8DC",1)
  rect(p,1,55,62,6,DARK,2);rect(p,6,55,52,3,"8DABAC",1)
 elseif id=="상점" then
  for _,v in ipairs({{DARK,1},{GOLD,.84}}) do
   local shape=group(p,32*(1-v[2]),32*(1-v[2]),v[2])
   dot(shape,15,16,34,v[1])
   for i=0,4 do
    local arm=rect(shape,0,0,64,64,nil,0,i*72)
    for j=0,6 do
     local dx=2+j*1.63
     rect(arm,32-dx,1+j*3,dx*2,4,v[1],1)
    end
   end
  end
  dot(p,18,18,28,"FFD96D");rect(p,23,23,18,18,"FFF8CC",2,15);rect(p,28,28,8,8,"B56A19",1,15)
 elseif id=="펫" then
  local c="BE9AFF"
  for _,v in ipairs({{3,20},{16,6},{34,6},{47,20}}) do rect(p,v[1],v[2],13,17,c,7) end
  rect(p,13,31,38,24,c,12);dot(p,20,24,24,c);dot(p,24,31,7,WHITE)
 else
  for i=0,1 do rect(p,10,17+17*i,28,9,CYAN,3,-36);rect(p,26,17+17*i,28,9,CYAN,3,36) end
 end
end
-- The thumbnail request stays outside the HUD redraw and depth update loops.
local portraitURL, currentFace
if me.UserId>0 then portraitURL="rbxthumb://type=AvatarHeadShot&id="..me.UserId.."&w=180&h=180" end
local function portraitMarker(parent)
 dot(parent,86,0,54,DARK)
 dot(parent,89,3,48,CYAN)
 dot(parent,92,6,42,NAVY)
 local base=dot(parent,94,8,38,"A0EBF6")
 local fallback=rect(base,7,7,24,24,"FFD679",8)
 dot(fallback,5,8,3,DARK);dot(fallback,16,8,3,DARK)
 rect(fallback,8,16,8,2,DARK,1)
 local img=obj("ImageLabel",base,{Name="PlayerHeadshot",BackgroundTransparency=1,
  Size=off(38,38),Position=off(0,0),Image=portraitURL or ""})
 obj("UICorner",img,{CornerRadius=UDim.new(.5,0)})
 currentFace=img
 local function loaded()
  if currentFace==img then fallback.Visible=not (img.Image~="" and img.IsLoaded) end
 end
 img:GetPropertyChangedSignal("IsLoaded"):Connect(loaded)
 loaded()
end
if me.UserId>0 then
 task.spawn(function()
  for attempt=1,4 do
   local ok,url,ready=pcall(function()
    return game:GetService("Players"):GetUserThumbnailAsync(me.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size180x180)
   end)
   if ok and ready and type(url)=="string" and url~="" then
    portraitURL=url
    if currentFace and currentFace.Parent then currentFace.Image=url end
    return
   end
   if attempt<4 then task.wait(attempt*1.5) end
  end
 end)
end
local ranks={"일반","드문","희귀","에픽","전설"}
local inks={"CFDEE2","7BE1A2","63CAFF","CEA0FF","FFCB61"}
local page,seen=1,{}
local rows={{{"rusted_coin","녹슨 동전","e9d3a9daae95daa98ed9a588d3a488d2a285d79774d09a7bda8760cf855da8b39d7fb19cc5947587a18bcc8861cb8258ca7f55c2835f94825bcc7c50c97c51c87c51c67c51c67a4eca7749c4774ac2764ac17447c87041c17244c07549bf7244be6e40b9734bba6b3dac7457ae6b48bb6737b5663aaf6640af6339bb5c28af5c2db55520c8390caa6139a9563ca45f39945c3ea44f1ea2450c914826823007000203000000",[[Z99Z99Z6732E/////-.0.Z44889;95B/----/51++00.Z373<9:>??;1+.,,,,((+7:5**0(Z338<:>B<0())(000000.&##$%062*0(Z29E@>DB2()0CJLLLSSSSLSSSI3.((*12**(Z26C:GB0).CLSMLGB?AAB??=?BHLSUQ0((11*,#Z22C;BG8$)LSLD<30.))..03288;?;9?LSQ30+.-,#Z20C>GD0'DSC0))''''''')0210..0;?;5;OUU6,--,,Z18CBH@(8SL)&''''''''''0=;;997(&09:OR;LUF,--,#Z16E>HA(JTB)'))))'''''')3;87776($$&(@J;5QVU/--,#Z14//H=0LS9)'''''''''''')@987791%$%$$$(2;=QVU,--,&Z124//41SL3)).08=>>>>BGGGBG68889*%%$$%$$$(;;JVR..3(#Z104////SMD;GKKKKKKKKKKKMMMKG>:56(#%%$$$$$$0;9OVH***'Z10/-//RMGKKKKKKMSTTTTTTTVTTK>>>G>.$#$%$$$$$199DUB*+(#Z084-/-4SGHGLLSSTTTTTTVVVVVVVB*55KTTK+'#$$$$#'66+JU*0*%Z07E/--/JGHHLSSSSSSSSSSSTTTTVT0++*VVTMMK=)#$$$#(522UB*0(#Z064---4KDJLLLMMMMMMMMMMMMMTTJ.009VVVVTMMM3#$$$#(5+IU*0*&Z06/--/QGJLLLLMMMMKMKKKMMMMTT3..)HVTTVVVTTT<#$$$$122UA*+%Z054---4MJLLLLLLKLLLLLLLLLSSTS).))LTMTTTVVVTTB$#$$02+JJ*0%'Z044-/-RLJLJJLHGGGGGGGGLLLSSTC&)'.SMMMMTTTVVTTG%#$05+AL**(&Z044--/QHJHHHHDGGDDDDDGGHLSSU.&'&1TMKLMMSTTTVTTM'#0517L+*(&!!!E///4LHHDDDDBBBBBBBBDDHLLSO&''&BMLLLLLMSSTTVTTM)(522L6**%!!!EEI30LBDDBBBAAAAAAABBDGJLS3$'&)GGGLLLLLMSSTTTTTM622+J<*0$!!!E:G00LBBBBAAAA????AABBDHLS)&'$0GBBDHJLLLLSSSTTKMM21+D6**$3!!E<G00G?BAA??====???AABDGSI&''&2>:??BDHLLLLSSSSK:>2*+D2*($E!!E?G02LQAA??======????BDGS3$'&':::;<=ADHJLLLLLLG5++*+G+*($E!!EAH01SOAA??========?ABDLL'&'$(>599;;<ABDHJJJLLG5+++1H+0($E!!F@G20G?A??=========?ABGSC$'&&+:59999;<=ADHJJJJD5+++1?0+)&E!!R<D<(B?AA?=========?ABHS.$&&'5:5567799;@ADHJJJD6++*950+$.E!!R8BB(?AA??=========ABDLQ'&'&(:556677999;<=BDJHA2+++=00(#3E!!RECD*5BA?=========?ABGSC$''&+:5566677889;<@ABA9+++:3,-,)EZ04E///.B=??========?ADLS.%'&'::566666678899;<;92+12</--#3FZ04R.--,:B??========ABDLO&&'&(>5566662267788988211+:.--,#EEZ04R3/--.B=?========ABGS3$''&+>56776622222277221+153---".EEZ04RF/--,;B=A======?ADLS.&'&'5:56677762222222111128,--,#FEZ05RRE/-/0?A=======AADLI&''&):5577777722222221111:3--,"EEFZ06RF./E;0BAA====?ABHS3$''&0>597777772222211111768/-".FFZ07RRE3BB80BAAAAAABDLL)&'&'5:567778772222228C266+13"#FEQZ08RU33BB22BBAAAABGSF&''&)>:59777787722221JQ92+10"#FEFZ09RRR38BB91=BBAADHS(#$$$0>599987777722222=?2+1+"#FEFZ11RRR.3AB?234DGDLS>*(%#+>59998888872226621160"#FEFQZ12RUQ.0@E/--/EHLSTTTMG>:999999888668871122'"'FEFIZ14RUQ3./-----/4RLKKMM>5:@@99999:38521160##3FEFIZ16QQUF../------4LGG>:;?QI999:3/-/3581%".FFFFIZ17RQQUQ0',,----/;<@9669D;8825.---/0)#&EIFIFIZ20QIRQI3'&,/-4><;999878899=/-,,#$.CIFFIIOZ22QIQPPO3'###(0888889980()###)3FIIFFIIZ25QQIOQPOC3.$###########&.3CIIFFIDIIZ28QQIIOIJJJIC3333333CIIIIFFIIDIIZ32QQIDIIIIIFFIFFFFFFFFIDBIIZ38OOOOJIIIIIIIIDDIJJIIZ44OOJJOJJOJIJOZ99Z99Z67]]},
{"blue_sherd","파란 토기 조각","efe6d7f2ea74e9ccafe4c0a6e6b69aecb082f2aa98efa66dd9cebbdfbda4dcb398daa788c2c1b2aeae9993aab8e59c6ccf9a80e18b6eb09692a987848296b3838280698fbb5680b75078b03675c02d75c82c72c42972c53d6cae2a70c02871c4296fc02771c42670c2276dbe246fc3226ec2226dc0236cbd216cbf236bba1e6cc21e68ba1d67b71a68bd1367c11864b31463b11063b80f60b1085bafc000000000ff000000",[[Z99Z99Z99Z99Z99Z98$%%+Z55%$$$,Z54+$%%&6Z53%$%%&4<Z52%$%%&4<<;Z50&&%+&4;><=Z49&&&,'29><<CZ47&&&,--49><<<8Z45%&&,,-48C><<F8*Z43%%$%,'28=LA=<==.*Z42%$%+'-6;F>=>=<F6*8Z40%%$+&-4;F>=>>A=F9*0LZ39&$+&-49LF====>>>A.*;FZ37,,&,'28CL=A>===>=L8*8L<Z36,%,--6=LA>CC><>>=G;*.FD<DZ34,%,'2:L>=>AAAA=>=C=.*9GA<BZ33,%,-4;LA=>>>>CA>>>L0$6L=D<LZ22+++&&&&&&&,+--8LFDC>>>>ACC>=L8*0FAAD>:Z18+++%%&'''''(((''4:LDDFD=>>CCCC>L9*.;L=BL;4Z15,,+%&''225444444446=L@CFDF>>>CCFCG;.*9PDDDL6Z13,,,&'-2257:@JDAAABBB@FFAACDDDACCCCAGL0*8PFGBL92Z05------,,&'1257:;JOOKE@=@@@@@@@AACCDDFFCCCGLF6*0LGGHG<4Z05-'''''''125:?SOOKEEEEE@==@@@@@AAACDDFFDAFLA8.*.=LGGHP6Z05313332257:KSSRQKEIIIIEK@===@@@@ACDDFFFDGPA8.***9LDGGP92Z05::???NQQSSQNNQQMEIIIIIIB==@@@BBBDFFDDGP@8.***0;LFGGLG4Z06USTTTTTRNQQQQQQMIKKKKKKE=@@BBBBDFFDGP@8.***09POFGGHP61Z06USUUUTTRQQQQQQQNKKKKKKKE@@@@@@@BDHP@8.***0;PPLHGGGP92Z07008:??QTTTTTTTTSOOOOOOOOLLOOOOOOP=6.***0;OOGHLLGHO;2Z09$$%+./00000000000066666668888896.***0;PLGGHLLLJLL4Z100...+$$$$$$$$$$$$$$$**************0;PPJFGHHLLLJP6)Z10URN?:86000000000.0...........**.0;POJJJHGHJJJIP92Z11TTUUUUUTTTTTTRRNNNMMNKKE@@;;;;:;POHJJLJJHJOPPP;2Z12UTTRTRTRRRRRRRRNNNNNNNNMJIJMMOOOHHJLJJLPPP@:844Z137?UUTTTRRRRRRRRNNNNNNNNKIIIIIIIJHJJJOPJ964221)Z1537?UUTRRRRRRRRQMMMNNNNKIIIIIIIJJJOPI8411Z21137?UUQQRRRRRQMNMNNNNMIIIJIIKKOP@641Z26137?SUTRRRRQMNNNNNNNJIKKMOPP;621Z30135:KTUTRQNNNNNNNNKMPPO?8421Z35125:KUUSSSSSSSSPE:64211Z40125:?::988664221Z47331111111)Z99Z99Z99Z99Z99Z99Z39]]},
{"clay_foot","토기 굽받침","f3e2c6ebcdb8eacab2e8c8b2e7c8b1e8c5ade6c5ade5c3ace6c1a8ebb9a2e2cab4e2bfa6e1bda3e1baa0dfb69bddae91d8b69bd7a486ceb19c7fb6c5d49173d48464d47a5bc3704ebc6545ba6445b96345ba6242b86243b86142b76143b76041b66244b65f40b55f40b65e3fb55e3f6885b588636a3975c21c74c5b55d3eb45d3eb35c3db45b3cb35b3cb35a3ac84228b25a3baf583aa851337a4243004ac100009a000000",[[Z99Z99Z99Z99Z50111100020000Z4331000.*******''''*////Z35111***----*-)*)))))*-*'$$'**Z3011**...--./0133331110*)()***$$**Z261/*-..-.0366777888888887631-&'*)'#*'Z2231*//..036777777788888888888873.&'*)'#$Z1931+./.-16777778999:?AACFORF:9988986/&)))$$Z173+...-03777789:==;;;;=>>?CKRSSSSA98983%''('#'Z143+//./377779:;::;=?AENNNKKNNMKMRTTTD98:6'&')'#'Z121/./.067779;=::=EPPPPRPPPNNNNPPPRSSSTTO997.&'('"'Z101/./.06778:;:;EPPPPPPONNOONLKKKKNPSSSSTTT998-%'(##Z093/./.06779=::APPPPPRROONMMMNNMKKEEEKOSTTTTT:=7#'&'#%Z073+//.0677:>:=NPPPPPPRONOMMMMMLLLFCCCCEMRSTTTTK=1#''%#Z071/./.677:;:CPSPPRPPRROOOOOMLKLLFFCCCCACKOSTTTT=9*&''#$Z053/./-177:=:APPRSRPOORRROOMMLKFFFFFDCCAAACDOSTTTS=3#''#$Z050/...679E;CPPPPRRRROOOOOMLFFFECDDDCCAA???AERTTTTP6#&&$#Z0410./-378A;APPPPORRMMMMMMMLLFFFFCCAAAAA?>>>?AFSTTTT8$&%%"#!!!10./.67:?;NPPPNOROMMMMMLKFFDFDCAAAA@??>><><>ALTTTT9*%'&"#!!!1/../69M<CPPPPOOOOOMLLMLLFCCCAAAAA@@>><<<>;;?CSTTT=.$'&"%!!1/..-079M@NPPPRONOKKKKFFFFFFDCCA?@@>>>><;;;;;<ARTTT;$%&$"'!!1/..-17:LAPPNONNKMKKFFFDDCACAAAA@>>>>>;;;;;;;;?OTTT9#%%$"*!!10..-17@ACPPPNKKKLLFEFFFDCAA?@@@@?>@>><;;;;;;;>LTTT6#&%$".!!0/..-.7RDKPPONNKKKFFFFFFFCAAAA@>>>><><<<<;;::;?OTTT1#'%#"!!!2*.---6OMMPPOOMMKKEFFFFECCAA@?>>>B<;;;<<;;:::;ARTTB#'&%##!!!1//-.*3=OFPOOOMLLKFFFFCACCAA?>@>><<;;;<;;::;;>CSTT2#%%##)G!!!0/-.-09SDPRROMMMLFFCCCAAA@@@@@>>><<;;<;;::;;?LTT9#&%$#'4Z040..-.(6TMPRRPOMMLFFECAAA@@@@@@B><<;;;;;;::;>ERTS)$%%##+5Z041'/---*9TLPPPOMLLFFFDDCAAA@@@@>><;;;;;;<;;<AMTM-$'%$#-#5Z046+..*-)1OSLPOOMLLKDCCCAAAA@@@B><<<<<<<<<<>ALTB)#&%$#&+,IZ053*/---)3DSOOONMMLFFDDDAAAA@>@B><<<<<<<>@@RT9'#&$$#$1#5IZ05G0..**-(0;TMMMLLLFFDDDCAAA@>>>B>><<<<@BCTS6&$&%##$3#5IZ06I40)-**-(.8SSOFKLFLFDCCAA@@@?@@@BB@BBFSS7.#%'%%#$3#"GIZ07G31)-**-)(38RSOFDDDDCCCAAA@@@@@@BDRSO91#$'%%##&3,"5IZ08I511)--***&'17DSSPMCAA@@@@@ACFOPSM960%#&&%###03,"5IZ10I413-()*)**'&0369<OPSSSSSSSFB9960&#$'(%$##*33,"5IIZ10IG,030(()))*)(%$(.1336666631.)&#$&(&&%##&134""5IIZ12II,*330)&)))))))(%####$$##$%'(('&%###)134,""5IIZ14JI4#2330)%%&(())))))))))(('&&%###(0333,""5IIIZ16JI5##.3310-'&%%%%%%%&&%#####%)03334,,",GJIIZ18IIG4""-133331/-**))(((*/0133334,,"",5IJIHZ20IJJG5""#,443333333333333444,,"",55IJIGZ24IJJI5,#""#,,2444444-,,,,,"#,5IJJIGZ28IJJIIG5,#"#########,,455IJJIIHHZ31IIIIJJIGGGG5555GGIIJJJIIGHZ37HGGIIIIIJJJJJIIIGGHHZ44HHHHHHHHHHHZ99Z99Z99Z99Z50]]},
{"jug_handle","굽은 토기 손잡이","f1d4a9e0ae92e0a789daa588d89d7bd59772d19169cd8a6199acc858c2d991a1c77899d09e8f986891cf5a8ad04f88d2ca805a857f6d5283c94c84ce4b7dc44481ce457fcc447cc63e7ec72c7cbeb5744ca46643546895456dac3e76c03e619a3678c83378ca3374c2326cb6315fa0296fc0206dc12369b71e67b71a67ba1865b71565bc1965b61d63b11463b51f5ea70e5fb10857a6694373164e930044a10000ff000000",[[Z916664-Z4966666640440-,Z42E@66411156699::B-*,,-Z37E@@@999::::::::77:/****,,Z32EE@@@DDB::::::777777:/*,****,,Z23(&$##4E@@@DBBBB:77777777777:0**,,****,,Z202''&#"#@DBBBBBBBB:::7:77777775/-**,,,,,*,Z182(('&$##,C:BBBBBB:788888888877551/-,*,,,,*-Z172(('&$###:BBBB:840555777777777511110-,*,,,/Z16<)('&%$###/C:84000045555577777751111110--,-05Z15<)('&%$###.40/000000555555555551111111111//51Z15<)('&%$####-0/0000001555588:BBD:1111111115:515Z14<)((&&$$###,0/////4@GGIJKIIPLPPPIB51155517C8515Z13<))('&$$###.///0:GLPPPPLLLLLLLLLPPKD81117CCB515Z13<2)('&%$##$.09GLPPLLLLLLLLLLLLLLLLLPLG:5BCBC7515Z13<)('&&$$#$%EPPLLLMPLLPPPPNOOOLKLLLLLPPHCCCCC515Z13<))('&%%%%&EPLMLNIEFFFFFFFFFUQOLLLLPLKNGCCCC:515Z12=22(''&&&&'ORNIEAAAAAAAFFFFUQQUUQPPLKKLKCCCCC815Z13<2)('''&''FFAAAZ13UUUUURKKKKLGCCCCB515Z12=22)((((')>AZ18USSSPKKKNKCCCCC819Z13=22)))))Z22QSSSLKLKLHCCCCB8@Z14=<22<)<Z22FRSSRKLLNPGCCGG9@Z15==<<<Z23AFSSSRLPLNIGHHH9@Z43AFRRSRIGGDDHHHH9@Z43AFOOOODDDDDHHHG9@Z43AEOOOODDDDGHHHG@Z44AEOOOJDDDDGHHHG@Z44AEOOOIDDDDGHHHG@Z44AEOOOIDDGDGHHHD@Z44FFOOOIDGGGGHHHD@Z44FQOOOIGGGGHHHKD@Z43FFONOOIGGGGHHHKD@Z43FFONJJ@@DGGHHHK@?Z42FEONJNI64669KMMM@?Z42FEOJJJ@6664@RPRIAZ43FQJJJI96664JRPP??Z42FEOJJJD6964@PPRI?Z21'%$#Z18FFJJJJ@9664IPPPEAZ20)$$#"#Z16FFENJJG9666@PPPI?Z202('&$#"#Z14FFE9EJJ@6666IPPPEAZ202)(&%###.>Z11EEE996@G9999@PPRIAZ20<))'&%$###.7Z09EEE66696/4@96IRPREAZ20<))'&%$###.74Z06@EEE999@6/--09@PPRJAZ21<2)'&%$###%676666666@E@@@@6/--/-/IRPREAZ21<2)('&$$#$%6B75589@BDD@@@6/-----@SRRJAZ2222)('&%%$$%6788BBBCCCC@@6/-----DSSSR?Z23<2)('&%%%%$?H:8:BBBBCCB6/-----ESRSRA>Z23<22)('&%%%&.HGB:BBBBBBB/-----ISRSRAZ25=22)(('&&&'.HGGB::::::B4----ISRSOAZ27<<2)(('''(>HDGB99:::::B/-/JSRSOAZ28=<<2))((()?HDG:99:::::B4/OSRSOAZ29T<<<22)))2FPGG9888:BDGIORSRSQAZ30F3<<<22<2<USRIDEIORSSSSSSSSF>Z32ST=<<<<<ASSSSSSSSSSSSSSSSF>Z35=====TVSSSSSSSSSSSSSQQF>Z37===TUUUSSSSSSQQFFAAAAZ43UUUUQFFAAAAAZ50UUAAZ95]]},
{"slotted_lid","동전 홈 뚜껑","ebe3d4e3dccce0d9caede1aae4d7c3e1d5c2ded2c1dfc4b0d1cbbfc1b7b1eaa486dd967adb8b6bcb9779cc866988a0be778caf5186c64884ce4584cf4482cde27f67d87b4fca7b59847d8a457fc74180cc3f7fcb3f7fc93e7eca3d7cc7397dcc3a7cc9387bc8387ac73679c73479c73678c53478c53377c53177c7cf7046c66e47be7050bd6540be5c37ab5741bf371e3576c23176c42f75c53273c04f5377000018000000",[[Z99Z99Z99Z28/,)))))))),,Z44/)))&##########&())-Z37/+)###&&&&&&&'&&&####""))-Z32/)&#'&&(*+112222211++*&###"&)-Z280+&('&(+13;RUTTTTTTTUUU;2+*&&$#&,.Z24M,&$(&*12@TTIDDD@@@@@>??DTTUR2+&$$"&-Z229)$(&(13UTIGGDEEEDCCCB@@@>>>?FTU2*&$#&,Z200(((&+3SSGGGHGEDDDCCBBBBB???><<<ETU1&#$#,Z18/&('$1RTGRRHHHGGTFDCBBBBBB??>=><<66JU2(#$#,.Z150$(&*2TIRIIHHGETG3;DBBBBB???===<<<6<6?U3*#$$,Z149(('*3TRRSIHIHHHG+&(1FBBB?????==<<<<6666TU*##&-Z12N)('*3TRSSIIHHHGT1(&+3EBBB???===<<<<666644U2'##)-Z10O)$($3TRSSSIIHHHHHR;3;JBBBBB????==<<<6666646U2&$#,.Z08Q0$*&1TRSSSIIIHHHGGFJTEBCBBBB???===<<<<666644?U+"#)-Z08P)(&+SISSSSSIIIIGGFFDDDCCCBBB????==<<<66666644TU&##,-Z06Q0$((3TSSSISIIIIHHHGFEEECBBB@@??>>>>>==AA5454446U+"#)-Z06P)(&1TRSSSSISIIIHHGGFEEDDDCCAAAAAAAA=;32:0M44444U3&#',-Z04Q9((*3TSSSSSSIIIIHHHGGGDJJF>;333222::/098KOO25444?U+##,-Z04Q/$'+TSSSSSSSIIIIHHHGGJJ32:/0......788LNOQQO:54444U+"#)-Z04P+(&1TSSSSSSSIIIHHGGJJ3:........09MLLNOPQQPOM46444U2"#)-Z04N*((3TSSSSSSISIIGRJJ;:.......09LLNNOOOZ05PK25444T3##(,!!!QM((*@SISSSSSSRRITT;:.....09LLLNOOOZ09QO:5444S3&#(,-!!Q9('+USSSSSRRSTTJ3:/..09MLLNOOOZ13;366444S2##(,-!!Q9('+SISSSSTTT;:0089MLNNOOOOZ133<<5554444S2##(,-!!Q0('+TISSSS@2:98KLNNOOOOZ14:34556<654444T2##),-!!Q0('+TSTST;0KKNNOOOOZ1488:255==<66665444U1"#),-!!QM*(+RTSSTT/LPPOOZ13998802AA?==<<66555446U+##,,.!!ON*((;TSSST:.PZ1288887702AA?===<<<6665544A;(#$,,0!!PO+('2TSSST;-Z10899..00:3BA???===<<66655544T2##(--9!!PO/('1TSTUTT/7Z0522222333;@FJAB@????=<<<<666656<R*##)-.Z04O0((*;TSSRT2/RTSIDAAJTJJJJFFDD@B????==<<66666554S1##$-,0Z04ON+(&1TGSSSSIAAAFSIHRGGGEEDDDDBB????==<<<666656=R*##)--MZ04PO/((*@TSSSSSIIIIHHHGEEEEDDDDBB???===<<<<666666U1#$$--0Z05PON+('1TIIIIIIHHHHGGGEEEEDDDCBBJJFA===<<<<<666T2#$#)--MZ06PO/((&1TDIIIHHHGGFEEEDDDCCCBFG1134=<<<<<<<<6J3$$#)--0Z07PNN+'((3TGIHHHFFFFEEEDDCCCBC>+""*3?<<=<<<<6J3*##(--.MZ08NNL)((*3TEGIHFFEEEEDCDCCBBC31++3A=<=<<<<<T2(##$--.9Z09PLN9*(((2TIGFFFFEDDDCCCBBBBCTD>A=?===<<BT1&##$---9MZ10PLN0*((&1UTEEHFEDEDCCCBBBB???B=???=<?J31#$#(---9MZ12NLN9)((&+2TTGDCEEDCCCCBBBBBBB????BJ@1(#$#)---9MZ13PNLL9+$(&&+3STTFDCCDDCBCBBBB?BBJJ;1*#$#$).-.9MZ15NLLLL/*$(&(+13STTTJFEFFEEFTTI>2+*&#$#)-.-099Z17NNLKK9,($'&&(+1133@@@@@>311+*&&$$#(,...099Z20NL9KK0)($$$&&&'(******(&&&#$$(),...0999Z22NKL9KK9/)*$$$$$&&$##$##$$(),-...0999Z25NLKL99889/,)))(((((()),--....09999Z28LL8999999890............099999Z32LLL89999000...00.009999999Z37LLL88889998888789999Z44MLLLM99MM99Z99Z99Z99Z29]]},
{"open_jar","이어 붙인 단지","e6dbcbe8dba7d9cebde7c6aec9c8c5e5bda2c6bbade2aa8cc8a28dabc4e6a5b5c784bee386aeda7dabd593a2ba7da3d179a4d870a1d56799cfcc876abb734c81839ba273576b91c95d91cb5d89c75e7eb54984cf4a82c4417dc94774b4387aca3572be3073c42372c0aa6542a5523590523b635b7ca139196428155421124f1b093664a52262ae1362b40c5caf27457546190c4516073e1105350b0101478f000056000000",[[Z84''''''''''%%Z43''''')))))555)))))'%%%Z36'''))55555555555655555)'%%Z32'%')55555566EEEEEEE66666665'%%Z28'%'555556EFFFFFFGGGGFIFFFE66665%%'Z25'%)5556EFFFFFFFFFGFFFFFFFIIIFE666'"'Z24%'555EFFFFFFFFGGGGGGGIFFFFIIIIIE65'%Z23'%)56FFFEFFFIJJJJJKLKKKJJJIIIIIIIF6)"%Z22'%)5EEEEFIJJKKKLLLLSSSSTTTSLJIIIIIF5"%Z22'%)6FEFJJKKKKKKLLRRSSTTTUUUUUTKJIII5"%Z21<*''6FGJKKKKKKKLLLRRSTTTTUUUUUUUTJII*%%9Z19@@*)%)GLKKKKKKKLLRRRSTTTTUUUUUUUUUUJI)%%9;Z17@@M7))%)GLLKKLLLRRRRRRTTTUUUUUUUUUUTTI)%(;;:Z15@@MMM7))'%5GKKKKJJJJJKKKLRRRTTTUUUUUUUI)%(;;;;Z13@@MMMMQ7)))%%*JJJJJJJJKKKKRRRRSSSSSSTTUG%%(99;:;Z11<@MBBBMQVH5)))"*JJJJJJKKKKLRRRSSSSSLLLLLE%%(423941Z10<BBBBBBNQVQH5)'"5JJJJKKKKKRRRRSSSSSLLLLL6%%0:444:1Z099:BBBBBBBNNNMQH)'"8KJKKKKKRRRRRSSSSSLLLLJ)%'1=====21Z07<9;BBBBBBCCNMMMM7)'"8LKKKKKRRRRSSSSSSLLLLG%%':=::;:2.1Z069:;>BBBBABBABBMMM7)'"8LKKKRRRRSSSSSSSLLLL*%',=;===://.Z064;::>BAAAAA????B@M7)'"8SRKRRRSSTTSSSSLLTG%%*>??===2./-,Z04;4::::>AAAA???????@MH)'%5JTRRRTSTTTTSSLTG%%'7C?===4.././Z04;4::::4:?A?????=???@NH*)%'GSUTTTTTSTTUUG%%)*?===?4.....1Z04<::::444:;=???==???ACPQ5)'%*GKUUUUUUTJ5%%)*<>;;=3++....3Z04<:::4444434:=????????AOQH*)'%'*8GGG8*%%')*;;;=;/+++....3Z04@;::4444433334=?A?==??ADPQ7*))''%%%%')**099;;1++++++..24;!!<@B:4444433332..24===??>==ADM7********00;;991++++++++-/;:9!!@>@@444443333/..../34:;==;;;=>;;9799;;;;91..++++++++++:=:1!!@<(<C:4433333.....///2234449:99999911..+.--..+++++++.:09=0!!<B0<DC>423332...../2222/22222+++++++++++-....++++++2?9&;:,!!0BBBCCDA=433/...../////222222++++++++++++.....+++.=??=;?,$!!(<BBCCCC>9=4....../////222222++++++++++++..--..2=AA?=??;"!!!($<DCBCC0#9A432..././//222222+++++++++++++.24=AAA?A?=??,$Z04$(9BDCCC9>A;;;:422222//22/20&+++++++++.2:?CDCA?AAA???,"(Z04($$(9BDCDC?;;;;;2.&,13:::::,,3344::=?ACCCA11AAAAA?A=,"&<Z04<($$$(0>CD?;;;;:1.&&19AAAAA(?C;9ADCCCAAAC9",AAA?AC=,$$0Z06<,$$$$$,09;==;:123444?AAAC09>$$9CAAAAAAA?;AAAAAA1&$$0@Z06@@<,$$$$$$&,19:344444?AAAAB(>>;CCAAAAAAAACAACA9&$$$9@<Z07@MM<0($$$$$$&&,0194;AAAAAC<(CCAAAAAAAAACCC?9,$$$$9M<Z08@@MNNN<0&$$$$$$$$&,09>?ACCC0CDCCCCCDDCC>9,&$$$$0@M>@Z09@BMNNONN@0,&$$$$$$$$$&,,100;;;>>;9100,&$$$$$,<NM@@Z11@BNNNNNPPOB<0,&$$$$$$$$$%($$$$$$$$$$$$$$&,9NNMB@Z13<NNNNNNNOOPPON@90,&$$$$'$$$$$$$$$$$$&,<MONNNB<Z157NONNNOOOOOOPPPPONB<90*(,,(((,,00<<MPPPNNNNH8Z1568HMOOOOOOOOOOOOOPPPPPP7@POONOPPPPPPPPPNMH8EZ17668HMOOOOOOOOOOOOOOPOPM7PPPPPPPPPPPPPMH8EEZ1986668HMNOPPPPPPPPPPPPM7PPPPPPPPPNMH8EE88Z21*6666688HHMMNOPPPPPPN7PPPNMMHH88EEEE8(Z22<(586666666688888HHHH88888EEEEEEEE8*$9Z22M<(*8EE6666666666666EEEEEEEEEEEGG8($1BZ23N@('*8EEEE666666888E8E88EEEGGG8*%(>CZ25MO<('*56EFFFFEEEEEEFFFFGGGE8*((9CMZ27HNO<0((**566EEEEEFEE885*(((0>DDHZ29GHNOD@70(((((((''(((((09>DONHHZ32GHHMOOODB>>>><<>BDDOOONHHGZ37GGHHHMMNNNNNNMMHHHGGIZ43IIGGGGGGGGIIZ99Z45]]},
{"coin_jar","광부의 푼돈 항아리","efe8dbebe19edecfb8d6cdbdcec1b2adc0d8e1ae98e3a578d69371bbaea19dacbfb5938585b6df79abd481a7d47da0d28b9fb56b9ed48092b87193c56691c95c91cb508cd1d47f60c97c59c07751937b83ac6f486384b95186cc4c84ce6275a64d77b54584d04380c93f7bc53f76bc3775c33e6eb03076c72e72c32f6db82071bf1d6abf9f5d41ae39293d619b46558c1c62b00d61b7125baa10427f004b9b0000a6000000",[[Z99Z99Z99Z25:::;=Z51$$+*****-:(%$$$Z42$$%&+2;;=:9--9-0'%$$$Z37$$&4B><;**:==:9**AGB>,%$Z35$%4BKH-;:*)((;O:9)*BGGFB,"%Z32$&>FGA;;;::;:**;O:-(<JFEGK2"&Z30(%>KKB=N==;;:;:*(=O-+-KKFFGH&$Z29=$&HKKKHP<NNN=;(=((O=+*HLJFEK,"*Z28;(%>KFKKF>AA<N:;O=(NO9:NNAEEH&$*Z28;*$&BJGFFBBBBBA<QQ-<N:=ONAEF,"(*Z28;:*$%5FGEEF4,5B6>?2>?4>PFE>&"&)*Z28-:;9($'2?FG>,4>>>44>>>??5'$$(***Z27H<9;::*($%',1554444442,'%$$(**9*+?Z25BHA*9;:::**($$$%%%%%%$$$(()*999*(4?7BZ22HHHP<)*;;:::::9**********9999:*)(-H@>6Z21HFHKPUQ*)*:;;::::::::::::::::*)((<PH2((>Z19>BKKKKPUQ<*))*9:;;;;;;;;;::**)((-4BP<)(2@@@@@@DZ13>FKKKKKTUUQQ<-))))))***)))))(-<44HUU*(+???8@88883Z10>6FKJJJJJRPPTPQQA<<--------24AH>4>PVU*(+363378@@303Z0967?GJGGGGGGKHBBHHPPTUUHBB>115BB>5?GSQ)(2310.013300133Z06>677?GGGGEEEEDEBBBBBKKRB5>5015?@@??EMP*)<SML@1007300113Z05>67777EGEDDED@DDDDDEGGGD???8@C@88?8?DJA-<TSSSSJ@?@30003Z05>777777?DEED@@@@CCCCCCCCCCC@8@@88888?DIEFKB7?FSSI?@70888Z04B777777337@@@@@@@@@@CCC@8@@888@88887378CDD7776>!SJ@DDC8?Z04B?777763333137?@@CCCCCCCCCCC@@8733/0/38CC@767FB!!SLIICC8!!!BBK76773333/00/00133888877333..''...0/388CC63FH>!!!MJIDC8?!!H>2K8663333////0...0///3....'''''.000/388CC8?>F>!!!KJIIC8@!!AB4KKE633330//0....03/33.....'''''000/378CIM>,K2!!!KLJJIIF!!2FKKKKGD73/0//0....0///3.....'''''000038EMSMGJ5&!!!FMMMMJB!!&2KKKKJ,2D3/000..../3/33.....'''''..03@LSSSMJG&&!!BELLMMIZ04$2KMKL52JED?70....0///0'.'''''''.3CJLMMMSSSL,&!!!FJJMMMKZ04&$+4GLMMGDDDE6,',178782,337738DGILD4ELMMMSM,$2!!>DJLMMMFZ04A&$$&2>GJEDDD60&,6DIGJ2>E25LJJJJIJ2&EMMSSJ,%5FBB@GJSSSRZ06A2&$$%&,5?EE63666DEEI>2?&2IIIIIIIIJLMSL5&$2JMDDGJMSTRZ07HHH2&$$$$&,215677EIIGI44JJIIIIIIILMMJ>+&%4K6?GEEMSSRPZ08BKRKB2&%$$$%&&,07DGIJG2MLLLLLLJJE5,&&&+>VR51JKSSRRTZ09HHHRTTKB4,&$$$$$%&&,2,,6667652,,&%$$&4PTVVTKSSSTPZ12PHRRRRTTTKB4,&%$$$$$$&$%%%%$$$$$&,4HTTHQ!!TTTPZ15<BRRRRRRTSSTRH>42,&(&&%%%%&&,,4HTTTTKQZ23=APRSRRRRRSSTSSSTRP-BHBBHKRTTTTTTRQNZ25;;<PRSSSSTTTRSSTTVAPVTTTTTTTTTPQN=Z27;;==<QPTSSSSSSSSSPASSSSTTTPQNNN;Z28A-==;;==<<QQPPPPTA<PQQQ<N===N=-2Z28H4(-====;=================NN-&'FZ29R>+);NN==============NNNN=-&2GZ31PK4+)*;=NNNNNNNNNNNNN=-+&,?HZ33QPK>2++--*:::;::*-+++,6JRQZ36QQRKG?6422,,,2257GMRPQNZ39NNQQPKRRRRRRRPPQQNZ46ONNNNNNNNOZ99Z99Z99Z33]]}},
{{"brass_tank","놋쇠 기름통","f2e7a9e6c9a6d9c5a3d6ba95ceb997cbb795d3b38acbb390c9b491c8b290c7b18ec1b190ccad82c5ae8ac2ad8bc2ab88c4a981c3a175bba888baa37fb89e79aea2818d9f83cb8c55bb8e53b78b50b28e59b2884caa9069a98859a77f4a8a856771907c93794e57918554897c408b7f4b81773b807335877d33847b30847c2f81782f7a719e713d90703d956934ab4b296a6b4c2d6e66565a4b604332003b57000037000000",[[Z99Z99Z99Z99Z99Z13??PZ52UPOC?>>6>?COPUZ424>OO6,).3><<332$$5CO>-Z347777?O>#(=NPPPPPQPPP:%)@O>0-4454Z267744>CP>#9NN======@NNPQQP>?PC5+%$$0Z237747>CCPC2==;;;;========@NPQ<NO>>1%)*0Z20774766@N>PC;N:;====;;======@NPPCP6<<100'-Z18646667>NO?CP@@===;===;;;;;===@PPP?2=;3+,0+*-Z156166666@@NN6CPN=;;=;====;==;==@PP>$==<<,,+,,%/Z13>4566666?@@PP6>OPN@;;;;<;<<;;@NPC$"3=<;<,+,,+,%5Z1265656665>@@@PP2#$6CNNNN@NNNNNC>5##==;<<2')*+,,+/Z11>255566556?@@@PPN3$$126>>>664+)2<@=9:;:3)'')/,'+)6Z10?6551//5555<@@@=@PP@=?<66>>?@@NPN=99::3)''*%(%&,*5Z09?=>563()525216<===;;=@NNNPPPNN@;9::::3/&&'''&#%)*/.6Z08?@?5532111122013><==;===;:::::::::332'&&&&&''&$&'333Z08A@@511111111////,/5333<::::::<332/*'''&&&&&&&&''/333Z08A@@<3021111///////+*+,,,//,,+++*&&'''*'&&&&&&&'&3337Z08B?===31121/,,,/,/11,,,,,,****+++''))*')'&&&&&&%#(33BZ08E?;;;=<21/,,,,/2//&)+++,,*****++*)%,%*'''&&&%###$38DZ08EEC:;;=<(,,,,,/2.3()+*+++*******,)(.%+''''&$#####)DDZ08DGHA;;=3((((,/0/).(*+++++********'%%&''&&%$#####-DDDGZ06SDGHJE?:.(((((((,,***+++++++++++++*'&&%%$$%$###&BFFDDGZ06SEGHHHG>(((((((((......//,'&&&$$$$$$$$$$$$$$#$8FFFDDDGZ05SSHGHHHHHE87(((((......333.##########$$$$##%-7DFFFFDDDGHZ04SSSHHHHHHJLJE87(((.......3.#############&-8DIJFFFFFDDEGH!!!7GSSHHHHHHIIGBGGEB87752....(#########$-8DFKLKKFFFFFFFEGGG!!!5ASSHHHHHHIH?:??AGIIFFEDBBB88888BDDDFFIKKKIIIJIFFFFFFFGH8/!!57SSSHHHHHJH?:<::<??AABGKKKKLLLLLLLLLLIIIIIIIIIFFFFFFGGG-/!!!4SSSSMHHHHH?;;;<<:::::RMFIIIIJJJJJJKJIIIIIIIJIFFFFFFEG8%4!!!5>SSSSMHHHH?;<;;;===<:RSIIIKKKKKKKKKKIIIIIJIJIFFFFDBDE4*Z047.6GSSSSHHMA==;;;;=;=;RSJIIKKKKKKKKKKIIIJJJJLIFIFDBBB7)5Z05255ASSSSHMHHTRCC@===;RSJIIKKKKKKLKKKIJJJJJKLJFDBBB8410Z06>553>HSSHHHMMMMMHRRC@TMLJJKKKKKKLLLLJJKKKLJJGBBB8411)6Z06C>6556BEHMHHHHHJLMMSMMMLJJKLLLLLLLLLLKKJFFGGED871102>Z08CC>55)/78EHMMHHHHHLLLMLLJLLLLLLLLLLIFGGEEEBB84100>?OZ10C>5+,,)/78EGMSSSSSSSSMMMMMMMMMMMMGEEDB87411105?OOZ12C?>50++)),4788BEGHHMSSMMMMHHHGEEB8741110004>COZ15CON@>5/*+&##$$$&'-788888877744411100046>CCOCZ18OONN@>5'$$$$$$$$%$&///10000000005>?COOPOZ23OOON@?>6510*&&&'4004455666>?COOOOOOZ28OPPPPPPPONC???CCOOOOOPPPOOORRZ34RRROOOPPPPPPPPOOOOORORZ44TTRRRTTTTTZ99Z99Z99Z99Z99Z70]]},
{"braided_wick","꼬인 심지","ffffffe7e0d2e1daccded7caf3e893e0d6c6ded5c5ddd4c4dfd2bddad2c3d8d1c2dacebad7cdbcdcc5a8e2b494d5cebed3cab9d1c7b5d0c1abd2b795d1ae8cd0ac81ccc4b0cbbfaccbb69bccab85c2bca8c3b099a9ae78cda880cba47ac4a57fbaa47fc79e73bb9d75b4a181b49f78b39e79b39c75b09d7aad9974c19667b99469b89064b48955ab9473a28973a28466c17b55aa7542967b6384756a5c4a3dbc0003000000",[[Z88MKC7!!UUUZ50KKC7LTUUTTTTPZ46K@CMTUUUUTTTPPPZ45@CCUUUUUTTPPPPPO=Z43@@KUUTPUTPPPPPPP=#$Z417@LUP.8TTPPPPPPPE#$Z417CKE-''PUPPPPPPP=#$Z41K64-)%#<UUUUUPTU=#'Z414-.+$$$#EUUUUUUE1#'Z408*.+($$$##PUVVP8$$#'Z393--++)$$$##$9E=+%%%$Z399-.-+))%%)%%%$'+,%%$)Z39-2..,+,,1111,,++(%%#)Z388*2...11233883-))%%)$Z398-32223338894.,+)(+#.Z39933388888993.,+++)+'Z40999998444421,++++,%4Z40<4994::4-))))+++,126Z4199::4-))('(),,11356Z41=/4-*)(())+,1223506Z4143-*++()++,12385656Z404*--+++++,12339;650;Z399*--.++,,11288<A?660?Z394-......22388=D?6660AZ388*32...22389<EM@66667Z394-33223889<=LM@;;666CZ39-8338889<<ENMAA;;6;6LZ38<-9999<<<=LNKAA;;;;;DZ404<<<===BMMC?;;;;;A@:Z40=9===BLKC?;;6;;AADA)Z41==BLMC7666;;;AADL2$Z41B;MK?7;66;;AADDM4$'Z42LC?7;;;;;ACDDM=$'$Z41M@???;;?AADDLNA#%('Z40K?@@????ACDLMNB$$('.Z40C@C@@@@@DLMMNB,$$('2Z39KCCCCCCDLLMNNB1%$%+$3Z38MCKCCCDKLMNNN=1,%$),'8Z38MKKKKLMNNNSN=21)$%,)3Z39NKMMMNNNNSL:31,%%+11:Z38TSNNNNNNSSB92,+)%+1235NZ36TNSSNSSNSSB8.%%)+,113:MNMZ35QSSSSSSSS:-)%$(+,123:KNNCMZ33SNSSSSSSN3*)%%(+11239KNKKMKZ33NNSNKNSS@*)($%,1223:CK0*/MDZ33IMSK007KSK/*)-.3846@0*#*#0GZ33JIM000006CC7776/////*''#*5EZ33JIIA7000677@@@6******#*5FJEZ33JGJHJDA67@??7@6**-//55BJHGEZ33JEJHHHJHFDDDDDA:;BFHJJGFFGEZ33JIJHHHHHFFGHHHHJJJJJJFFFFFEZ33OEJHHHHHFFFFFFHGHHHHHGFFFBEZ34JFHHHHHFFFFFFFGGHHHJFFHHAZ36GDHHHHFFFFFFFGGHHJJHFBBOZ37QHFHHHFHHHHHHHJJJHFBOUZ39VTOHBBBBFFFFFFFHJOUVZ42VVTTTQQOJOQTUVVVZ47VVVVVVVVVZ87]]},
{"smoke_glass","그을린 등유리","fdfdfdd1dad4cdd7d3ccd7cbc7d3cdc4d0c8beccc5becac3bccbc3bccac5bccac3bccac1bacac3bdc8c1bbc8c1bac8c2bac8bfbac7c0b8c8c1bac6beb8c6bfb9c4bcc3b094b6c7c0b7c5bcb6c4bcb6c3bbb7c3b9b6c1b9b5c4bbb4c2b9b4c0b8b2c1b9aac1bab2bdb7aebdb5acbcb4acb9b2acad9fa7b6afa4aea59fada98da4a5a4987e92958c87989e839297808d9088816d73828d716a61614b39bf002b000060000000",[[Z83TSSSSSSSSSSSTZ44SQPOLLOPOPPOLLLLLPSZ38TQLKLOPPOOLLLLLOPPQPLGKSTZ33TSKKPOLIE7/)))-)-)-2EKPQQQOSTZ30TPIOOG)-3AABAB@@B@>@A75(-IQSPSSZ28TSOPG'2?@@@AB>@><<:<=====>5(JSSSSZ27SPO!5@<??>A?<A?<>><<<=<>:=<@72SSSOZ25SSQB7=?<<?<><>@>??@<:777==<==>>ISSOZ25QSP'D=7><?<?A<?><>>==::7:57:=:D@SSKZ25SQSI-B=?=??>==>>?>==<7:;::<:=@-KTLKZ26QSSI'<@<??==><>7>>7<<:::5:<:'KSLKZ27SQOSQD'):@@>>:<<???<<>>;7''>QS<6OZ27=SSOPQPLB'()-5<<;:65/(')=LQQL&LQ;Z27G-OSP<FKPPOLKI@=DEDGKLOPPOKKLPL%5Z27GE-=PSPKDKLOOOPPPPPOLLLLLLSSP6&5:Z27E@D?(-KPSPOOLLOOOOPOOSSSSPI&%,-)/Z27E@AAD:2''BIKLOQSQSSQOLI;'&*491)05Z26IEAAA?<<B;(&''''''''&((,99;64.-)//AZ25GDA@::=7:1'&+66;B???B??99993.3,()5AZ24KGEA=:?:=:-&&'3499999999461661,,/2/7DZ23IED@=::=75(&$&(969446994996330,,,-/2=Z22JGDAA<;:::5($$&19649699699611110,)--25DZ21IEDA>7:5:55&$$$(63349;66961311,,.,//-5AZ21GDAA==7:552&#$$(33949636961../,,,(-(-07Z20IED=>:<7:2/-%$$$(1366166449.41,),),,/-55AZ19GD@==::5552($##$(011143649,,11+1,,),--)5=Z19GAA>:::255/'$##$)-11113111++.+.,,,,,0-//7Z19EA=<::55251'###&,,3..1.44...+1.1,,,,)))/7Z18IA@=<775525/&###&(,10.-011111.1,,0,,*)--/7DZ17IDA><7:5/2-)$#$$&)1,...0.411.+,1,1,)0(//25AZ17GD36=55352-($###&+,,.1+4.4,+(*,1.+-)))(/25>Z17G@.1=:5--//'####&,1(1,11(1''&(*,.1,,))//55AZ17G<&977722-(%###$&(*,-,(,,('$&&(1+(11,-)32:AZ17G6(;=:55/--&#$##&((,(,.,+(&&&&(0/1.,1..26<AZ17G41A::555--'$##$'(((+,+..(&&&'*11-,16-355<AZ17E+9@7:552/-(%##$&&',,0.1.)'&&'+.4-3,643:::AZ17F.4A<;5255-('&&$&&&((,,0.,(&&(449466666:<?DZ17I9.>::556220,(&$$$$&,,11111(+4991464:6;;:;FZ18?+;=;:5523//)&$&$&&(11.93664999;996:<6<<AGZ18E&6=;755232/,'$&&&&*1;99666949666:?<?<BADIZ18F41=7=;:/2/20($&$#$'(+(*4660)1;:<?<@@BBEGJZ18I?4@>=;5()/)'&&'9GGJJJJJGB+##'??;@?@BBAEGZ19ID&<D@</%##DJHHHHHMMMMHHHHHHI6+4BDBEEEEFIZ19KF9AA@A'#GHH888HMMMMMNMMMH888MNJ??EEEFFGKZ20IGEEA.INM888MNRRNNNNNNRRRRNM8MMNJ?FEFIIZ21KGEE@NM88MRRNJJGB@?;:?FIJNNRRRMMNNBGGIZ23IG?NRMMRNJD466@ADDBBBE@B?BILQRMMMNFIKZ24IHRMMRJ!ADEDDAEBBBBDDEEEGGFGLRRRRHKZ26MRMNKFGEEEEBEEBEEDDEEEEEEGIIKRRRMZ27MRRHIIGEEFEFEEEEEEEEFFEEFFFIKNRRMZ27RMRNFIGGFGGGEGEEGFGEFGFFFGGI!RRMRZ28RRRNCFIIGGGGGGFGFFGGGGGIGCCNRMRZ29URMRRNFCEIIIIGIGIIGIIGCBGNRM8MTZ30UTRMMMNNKICCCCCCCCCIKNRRM88RUZ32UURM88MMMMNNNNNNNMMMM88MRUUZ35UUURMMMMMMMMMMM8MMRRUUUZ39UUUUUUTTTTTTTUUUUUUZ46UUUUUUUUUZ86]]},
{"enamel_shade","초록 법랑 등갓","c5d9a3adc9b8a7c5b5a3c4b4a8c2af9fbfafd0af83c6a06c98bbaba7ab6d91b8a98cb4a385b09f86a79371b1a46caa9b6fa79966a6996aa49665a39560a396699f90619e905ca093599f92549f94569c8fc2955bb79159b38e57b28b52a98f61909071b88847b0894ea6885692876eb7824782806fa26f3a6c998c6b92855696884e9485499284458b7d62827c51817a428278417168296d6a2f535ec30019000011000000",[[Z99Z99Z99Z99Z99Z99Z99Z53D??>>>>DIZ47G?)((())))((((>DZ42D@((()))CCCCCC=(()>@Z39?>((====>@@@@CCCGIG==?Z38>>)==@@@@@@D@@@@DGII>=)Z36A?>C@D@@@@@@@@@@@@@DID>)Z35I>?DD@@@@@@@@@@@@@@@DID>(EZ34HDA>DD@@@@@@@@@@??@DDD)(=AZ33JHGI>))@DDDD@@@@@DDDD=(")=HPZ29PK/KUHCID((()=>????>=)((()==AS/'.JZ23PPP///PUUSDGGC)))(()))())==C=)HSUJ%'*JKJZ18QQPQJ///KUUUUHACCCCCCGGGCCCC=AHSTUUJ%*'-74JJZ15PPQQK/////SUTUTSSHBAA?DEEAAHHQTTTUUS'%'*'.JJ4JZ12QQQQQRJ./..-/SUUSUUTRRRSTTTTTTTTTTTTS*$'%''-88J878Z09QQRQQRRJ..---,,KTTUUUUURSTTTTUUUUTTS7###%%%&,8888848Z07QQQQQRRRJ,---,,**,2QSUUURTTTTUUUUTM/'#####$%$-88888858Z05QQQRRRRRRO.,-,****%$$*.JJJMOQNQPJ.*#########$'2578888858Z04RRRRRRROOON.*****%%%'%%$$%%%%%$###$##########.8445888885!!!QORRRROOOOOOL.***'$%$$%%'''%%%%'%%$%$########%*2544588883J!!PORRROOOOOONNN8.'$$$$$%%%%%%%%%%%$$$%#######''%'254458883J!!POROOOOOOOMMMMNL-*'$$$$$%%%%%%%%%$$#####%*,*%%%%'25455583J!!PNOOOOOOOMMMMMM2.2..,,*'%%$$$$$$$$%*,-,,--,,%$$$$$.555583J!!FLOOOOOOMLMMLM4.....2554420001111113691,,,,,*$$$#'.455562A!!IEOOOOONNNMLM<......2555589::;<<:333333.,,,,,'#$-2222556+@!!!GFOONNNNNNML.-.....44455569999993333360,,,****.2222223/?Z05DHNNMMMMMNL42....244445569999996333333-,,-.242222221/AZ07DFLNMMMML<LL<52.2444445999999963333360.1144422220/A@DZ08GDHMNML<<<<<LL<::996669999999636669993312222200B>DZ11ECDHL;;<<<<<<::<<<<<<::::<<<:666999961221112/A@@Z14ECEBK8<;<<<:::::<<<::::::<:966666993112/BEDDZ17A?==?BBJ<;;;;;:<::::::::::996666667JBED@EAZ20BAA==>ABBKJJ8:;;;;;;;;;;;68JKBFEED@EFBZ25BAA=))===AABBBBBFFFFFFEEDDD@?EAFZ31BFFAAAA==>DDDDDDDD@EEEFFFFZ40FFFFFFFFFFFFFFZ99Z99Z99Z99Z99Z99Z99Z99Z11]]},
{"hanging_bail","황동 걸이","fffffff1ddc5ffff25f0d9baebcfb2d8c5a5d0b791cca779c1a06bbba074bb9963aaaa9caaaa55b29c76b49568b99355b28a4ba89068a88a59aa874e9f8765aa8446a98343aa82419a846ba4834dbe5f64a47b49b17d33a37c3c9f7b429e79439d753f947e6e967b6597743c967035976d3f946d3094693a7f7f7f847f4c8c765f8577188f6b338e68398f663a89653d855d327f582e5e554d63412ce5000000002b000000",[[Z99Z99Z99Z35CCCCCZ50CCCCC::CC33Z43CCCCC:::CCCDDDA;4(#%##Z34CCCCCCCCCDDDD==ABGGGP(&&%%#%Z31L:CCCDDDD==AAGGIPPPPPP0+)((('&%Z28UQGG;===ABGGIPPPPPPPPPRRFE?85)(&&Z27NRRG=BGGIIPPPPIIPPPPPPSZ04QE?,('&&Z23871BSRGIIIIIIIIPPPPPPRSSZ07E?5)(&&Z2082,)(,SRGGGGIPPPPPRSSSSZ11G??,(&)Z18?1)()1NSSIIIPPRSSSZ18KEF4*,Z17?2((1BH!UURRSSZ25G?7,0Z15?2)(1HZ35@92,Z14?2)',FZ36O97,0Z12@2)',FZ38@92,Z11=9)'*EZ39I9710Z109)'*EZ41@?5,Z09H2(*EZ42O9810Z08F1,?Z44@?5,Z08?,1BZ44O?814Z06H2*1@Z44N9724Z06F1,7Z46B77;Z06?,,@Z46F78;Z067*1@Z46F782Z05F1,2Z47N7724Z04F11@Z489775Z04?,1@Z48E88;!!!H2,2@Z48F885!!!H228Z49N9824!!N987Z49N997;!!H988Z50??8;!!H988Z50?17E!!H987Z49H2*7E!!H987Z49H1,8!!!H987Z48/511E!!!H987Z47/(((,4!!!H987Z47/&%''(+!!H987Z47+(%(+)/!!N998Z47++)+/+3!!N?98Z4760303/!!!H?98Z486336:!!!N??74Z56NF95Z56Q??20Z55REE?)#&Z54E?5(#%+Z530+&%((+Z526++('++/Z5300///+3Z536033/3Z55:666Z99Z99Z99Z55]]},
{"wick_lamp","심지를 끼운 등잔","f1ece3ede481e0cbadd6cab5ddbc96d4bb98cebb9ed0b797d5b48accb593c9b491c6b392d5ae84ccac81c8b08cc8a980c4ae8cc3a983bfaa87bea680b9a481a7a78dc59d6dcf9062bd996abc8c52b59c79b48b51ac997c949a7da78c5faa83489c80536d9484658c7c45897e7180674280753483783380752e8077327d722a7c75aa74359973448e7147906833a54d2a44746529756d50634d5a4a3e002747000080000000",[[Z99Z518BFBZ558BB@>?(Z538-(F?B%Z53%""7F7%Z52%%%%%%"%Z51%%%%%%%"%Z51(%(%%%%%Z53(%%%%%)Z52%%%%%%)*Z52%%%%-1&.Z51(%%(580&1Z52(21/*/&Z538..011"Z51UB1/188%"@Z457OPO@<888::%"%'<NPB6Z37>7>NN)':=;;=8%%%(;/$1PN624Z30>>>46@PB$.QQNMM0%%%%8=QQP@PP@--3')Z256466@BPP<MQMM=.8'%%%&"&MQUUBPO:<0&'44Z21>66>>@NBPONQMMM=/&18'&&&:MPPUPNP@=:242,4Z18<64<<<@NN@PPPPMPP;;;888::88AMPPPPN5==<244+2Z16>26<<<<BNNN@PPPAAPM8888881&9AANPPN3=A=:22220-4Z1466<<<<<AANPB<NPPNAPPMAA;;=;A=APP:"'M==;222222)<Z12>5<<66<6@AAMQP,$<NPMMPQPPPM99NB@$"8M===8+,,022,5Z11>3666<<66<AAAMQP:'$(:::=;:88:<+)3:MM;==:0++,22-2+<Z10@566665655<=AAAMMQM=::55345<<:APPM;9;;:/+++**''0,<Z09BA<6<5**53545:AAA;;MMMMPPPPPPPPMA;99;:1+)++,'&*0,08<Z08BA@568/43433445:==A;;=;=A;;;;;;;;;;:8,()))))+'&++58:Z08BAB544433444222023:::;;;;;;;::::810++))))))))+++0:::Z08FAA;32344442022220,,,023111/000,)))++++)))))))))8:8>Z08DA=A=523342000000220,,,,-++++,,,++,,,+++)))))))&8:8CZ08DB====:44200000202+,,,,00+++,,,,+,),'+++)))(''&&*8?DZ08DFA;==A:0000000311&+,,,,,,+++,,,-+.8*,+)+))'&&&*&1DDZ08DGGB;==:../00222//.,,,,,,+++++++,+'*+++)))'&&*&&4CDDZ07RDGKIF==1...../00,++,,,,,,,,,,,,,,,)())'''''&&&*?EEDDGZ06RDGKGKR@........./0000000,+++))(((('''''''''&*7DHEEDDGZ05TRRGIGGKGD?3.**......////1/$$$$$$$$$$''''&&&+4CHHEEEDDGRZ04TSSGGGGGIJJGD?3.****..///1*$$$$$$$$$$&&&'27CEHHEEEEEDEGR!!!>RSSKGGGGIHHGRGGD?64//.....*$$$$$$$$$$+7CEHLLLHEEEEEEEGGG!!!6FSSKGKIGIIKB=BFFIHHEEDCC??7-777?CCCDEHLLLJIHJHEEEEHEEGGC5!!<?SSSKKKKIIKA====BBFFFFKLJJJJLLLLSLLLLJHHJJJJJHEEEEHGGGG73!!>6RSSSKKKKKKBAAAAA=====TSHHHJJJJJJJJJJHHJJJJJJHEEEHHGGGC+6!!!<?RSSSSKKKKAAAAAAAAAA=OSHHHJJJJJJJLJJJHJJJJJJHEHHHECDG6,Z04>1>RSSSSKKSOAAAAAAAAAAPSIHHJJJJJJJJJLJJJJJJJJIHHGDCCC?0<Z053<<FSSSSKSKRTOONAAAAAPSKIIJJJJJJLLLLJJJJJJJLJHECCC?632Z06@6<5?RSRRRKSSSSRRTOOATSKJJJJJLLLLLLLJJJLLLLKGCCCC7550>Z06O@<<5>FGRRRRRSKKLSSSSSSSKJLLLLLLLLLLLLLKIGEEECC?5545@Z08OB<<515?CGGKRRKKKKSSSSLLJLLLLLLLLLLIGEEEEDDC?6344<BOZ09OO@622335>CDRKSSSSSSSSSSSSSSSSSKKKEEEDC??65534<@OOZ12O@@64222/3>??CDGGRSSSSSSSKKIGGGGD??65555446@BOZ15OPNB@64240'''+-247??CC????>>>666534446<@BBOOZ18PPPNB@<2((())+++++033333444444446>@OPPPOZ22OPPPNB@@:<6422---444666<<<>>@NOPPPPPZ27OPPPPPPPPPNBB@BBNNNOPPPPPPPPPOZ34UPPPPPPPPPPPPPPPPPPPPOZ44UUUUUUUUUUZ99Z99Z07]]},
{"patrol_lantern","갱도 순찰등","e1e1a9bec0aecfba9bb2bbafd5b386cdb087bfb192d7a576c6a373c09f6fb7a381b69768acc4bdabb8ad9fc2b385c1b4a3afa3a7a9767aa99aa59e80a39574859b835fa092619a8c509a8dcc895ab48b4db08a4caa8d5caa8750a88247988c6b838079a181488880396a89744e847a3f867aa77d3ca27939967749677963367a6f2c7b7226766e996b338d6a3d61684e296b648e5a2c5e593f623f1bbd0000000061000000",[[Z85JBBBZ54<<JJJABBBZ49?<HISOPPJAABAZ47<O!!SPPOPPJ>+Z46@HZ06SSPOP*+Z45<OZ09SS@)&Z43@@Z14$$Z42@IZ14-"'Z41@HZ15)"'Z40=CZ16&'Z40<CZ05++-<-**Z04-&Z40<I!!!?));;<<;;<>!!<&*Z39<C!!!>;<====@HO<!!!&'Z39-H!!J-??=====@C*>!!+'Z39*&,9QH+*->>>>+)+K4!?+Z39,(54RRJ>+;<<--AQR00A<Z38FFE449RRRKKKKKRNRE003<7:Z35FFG924049FRGNRRL92.005<789Z33FGGGG402000024200...027<789Z33FGGGG:820000000000.0047=788Z33GGGG:::444100001148884>I9887Z32EGGG::44488888::::::G7$'4:7Z33CEGGG:884888::::8888997(87>Z34@AF:::::::8:::8888848846>Z36HC679:::::::::8888876>I@Z35@HS!--3577999999766>>?!S=Z35@I!!775++*+>>>?=>+,5/!!S<Z35@O!!22!BA/%5->@HA!2/%!!S@?Z34<O!!22255#!5,-?=>./%%/!S@Z35=O!2///52#.5((<=-.%%%/!S=Z35=O!2%/%52#.,#(<=-.%%%/!S=Z35=I!/%%.2%#!2,+<=-.%%%%!S=Z35=I!/%%.2(#!%#(,<>%%%%/!S=Z35=I!/%%.2(%!%##(@?%%%%/!S=Z35=I!/.%%2(#!##(-H?///%2!SHZ35=I!2%/!%(//#(,6H?.///2!SIZ35HO!!2%%((5A5,,,I?52/2!!SIZ35II!!!266A6555#(HCBB2!!!OHZ35IH!!,6BB(566##-HCKK6(!!O@Z35IH?5,JJA6A6,,(*HCAA>,,OHHZ35IH>,?SPA666665-IC,-O>5IHZ36J@@A?PSS>-66AA>IC@OH++;+-Z35><<>,>OSSSOSSUSHIOH-'''',Z35>-)*,,-=IOSSSUSHH<*$$$&'*>Z33K?-'&*'''*+-<<<<I>$$$$$$*-AZ33F>=>''''**''''*)@='$'$$')-FZ33FFJ@-'''*)''''**H<''''')*7FZ33LGLK*)))'''''''&&$'&&&&6GFFZ32RRLLLFE6*&&&&&"""""&',7FMLFFZ32BRRLLNKKKE7755(2277EGMNMGGGLEZ315LRLLLCHCJDQNMMNNNNNMMMGGLLF,Z326RRRNDHHHHIRMMMMMMMMMMLLGF5,Z32-,KRRRRQQDPRMMMMMMMMMMLF7,,Z34>,6ELRRNRRNNNNNNNMLGFE5,+JZ35>*',6EEFLLRNLLLFE75,,*>PZ37PJ>+'$(((55,,,,,,+>JJZ42PPC>>-+-->>>CPPTZ47TTTSSTTTTZ86]]}},
{{"brass_key","낡은 놋쇠 열쇠","f7f0e5ffff06e9d8c0e0d0b5dcc7a7d9c19cd4bf9fb8bda1d6b587cdb28bcaad82bfab89b0a95c8eafa8c9a26ac5a271c8a067c59f69c49d69c49d63c49b5fbf9e6fc09960bf965ab99c6ea99a7cd08b62bb9356b99154b88e50b78e52b48e52b48c4eb2874aa9906aa486589e8760817f7aac8648a98144a48049877f32a57d459f7c4c9f79439e733b9672418d714d886139785b3f965040634b37ff0000000001000000",[[Z99Z99Z99Z44:77777;/Z49:78225552:////Z45:26698988868:;/-+Z41;3699=831,**125652*+Z39:2=8=4+(&($$""'12235*+Z37D298=,$"&+:71+&'+10202*+Z35;7=9>+""(EOOOOOOJ:-73220'Z35;;9=1$"-ONNOOOPOOPD74002*(Z33D/;9=($:ONOZ06PPPD73021(Z33D;9=8(+MPZ10PE84000'Z33D===1&:MZ12Q85020'(Z32D==>1'DZ14A5000'+Z32:=9=1'DZ14?2021&-Z32D===6'-Z14=232,&;Z32D99=O1*Z13A2202+&DZ32D:BORR7Z134235,%+FZ32FMRRRNC7Z10:43551%$7EZ32F:PRJCJ81,Z07705577%$-EZ33E:-1IH:7823777740253;/)"%EEZ32JIH(%7:1999962225556;/%"%EEZ31MHH>54&$++159=99988831)$"(MHEZ30MCH943*%$(+&$%',,11,+((%%:NEMZ29MJCC851'%&+-N1%$"$$$&&((-DJIJMZ29MCH@55,&%(A9+JOLA1,,,7:AJLIHJZ30JCH953*%%,BJF;MNIIONOOLIICJJJZ29MJCB851'%'8BEZ06NNLLLLJLJZ31MCH>55,&%+ABEZ46MCC853*%&1BEFZ45MJHB851'%(8BEZ46MCH>55,&%+AHEZ46JCC853*%&7CJFZ45MIIB851'%(AHEZ46MCI>83,811INMZ45QJHH9811>CBIPZ46MIIB8811BB??9AZ44M:,8@8418C?????9>Z41QMII+"'41>B???@>@?6=Z39MHIH=9$"3B????>??>@=CRZ37MHIC889++B?@??=?RU?@PSSZ36DAI>893*+>?@???LSUUSRSRSZ35D::,991',?????@?SUUUUSRSZ36;:&$+,'&CO=?????BSU!URSZ37;;($$''1ORO>????=C!!!SZ39;;($&8OOSSO=?@>LRZ44;-(-AN!SSUO=APRRSZ43D;--D!!!SSSPPSSRSZ52SSSSRSSZ54SSRSZ57SSZ99Z99Z99Z99Z08]]},
{"swirl_marble","소용돌이 유리구슬","ffffffe1ece9cfdfdec1dcdcc0d6d5b4d4d7b6cecdaccecfa4ccce9dc9cca9c4c29cc4c595c3c58ec1c694bcbd86bbbf8eb6b88badae6cc3c87bb7bc79b6bc79b5ba75b4ba7bb0b374b1b670b0b56caeb27aa8aa70a8ac67abb069a6ab62a9ae60a7ac5ea5ab5ca3a87d9ea4709da375929c669fa367969d5ba0a557a0a55b999e5a9298539fa54f9ba24f979c47969e4992994b8b933d8e973887914a7e8aff0000000000",[[Z99Z4422220000.----Z443221100/....----+---Z389322!2!!..0..--+!++***+-Z34999211/299999995110.+)!&')*-Z30=99995999>:::8775551111.)#!#$'*-Z27=9999:@H@@@><<;;::850/11/+&$#!#$)*Z259999>@HC@@@@?<<;;:8852-(()**'%$##$)*Z22==99>HLHCDDBA??<<;;:8:85510&##&&%$$!#(*-Z19=999@HLJJJDCBA??<<;;:888851181&##$&%$!$)*-Z17==99LLLJJJDDCAA??<;;;:8876771./:.#"#%%$#&**-Z16==9SPLLJJJDCBA??<<<;;:88765555/*19$##%'(&***Z15==!PPHLKJJDCBA???<<;;:88876555565)/9$##&+.)**+Z13==9JSHLLKJDDBAA??<<;;;:888666555155)/1$##&..!++-Z11===!LHLLKJJDDBA??<<<;;;:8886665511//.'/)$$$)1-!++Z11=>==HLLJJJDDBBA??<<<;;::888666551/+*+*'-$$%&.1+++-Z10=>9HJLKKJDDCBAB?<<;;::8888766651/+)))+%+&$%%)//!++Z09=>>>LLLKKJDDBDB0:<;:8888888776551/*'''+')'$%%&11.+++Z08=>!HJLKKKJJDK>((;:711157777876551+)''%*'%)$%&&.11!--Z07E===LLLKKKDDJ2$(<<5.**+.156676655/+)''%))%)$$%&-51.+-.Z06==!HJPOKKJDK9$(<?90)''').556666551+*''%')%'#$&&+611!.-Z06===ILPOKKJDD((<C@1)'&%%'+155666651/*)'')'%'#$&&*855...Z05=>=>LLPNNKJK>(:DC;.)&%%%&*/56666655/+*''*%'%#%&&-867/..0Z04=>!FLPONKKJDCADDA:.)&%%%'*1566776651/+*'+%'$$%&&/8851!.0Z04=>=HLPONKKDDCCDC?;1*'%%&).15666766551/+/*%'#%&&(1;:51!/0Z04=>!ILPPOKKKDCBBA?<70*)')-/556666666651/5**$$&&&)8;;67//0Z04F>=LLPPONKKDDBAA?<;71/./155556667666658/+($&&&(0<;;89///Z04F>9MPPPONNKDDCBA??<;:755555111557888881+*%&&&'(7?<<;:111Z04F>=LPPPONKKDDDBAA??<;;::71/+++/57888:8.+&&&&&(.<?<?;;111Z04F>>MPPPONKKDDCBBAA??<<;;5.*)))*/5888:/.(&&&&(,:????<>111Z04F>>MPRPOONKJDCBBAA???<<:1+))'))+17:8/.(&&&(((1A??AA?>111Z04F>>MPRPPONKKDDCBBAA???<:1*)))))+188./)&&((((-???AAB?>511Z04F@>MPRPPOONKKDDCBBAA??<;1+)))))+15..(&(((((,;AAABBB?>559Z04F@!IPRRPPONNKKDCCCBBA??<7.**))*//+.&&(((((,:BABBCCC?>!59Z04FH!HMRRPPONNKKDDCCCBBA??;1.+++.++.&&(((((,9CABCCCDDB>!99Z04FH>FMRRRPPOONKKDDCCCBAA??;5111+.)$&(((((,9CBBCCCDKDH;799Z05HH>MRRRQPOOONKKDDDCCBBAA???5//)$&(((((,9CCCCCDKNNDH:99Z06FH!MPRRRQPOOONNKKDDDCCBBBA81/($((((((,>DCCDDKNNNNC@!>=Z06FH@FMSRRRQPOOONNKKKDDDDD?51-&&(((((,0@NCDKNNNNOONL;:>=Z07HH!MRSRRRQQOOONNKKKDKK;51,((,(((,,2DNKNNNNOOOOOKH!>>Z08IHHHMSTTRRQQOOONNNNNB81.,(,,,,,,,9NONNNNOOOOOOPL@;>>Z09IH!MRSTTRRQQQOOOOK<61,(,,,,,,,0>OOOOOOOOOOQQQNL!>>=Z09IHHHMSSTTRRQQQQQB850,,,,,,,,,3KQOOOOQQQQQQQRPL@>>>Z11HH!ISSTTTTRQRN<;1,,,,,,,,,0>QQQQQQQQQQQQQRRPH!@@Z12IHH!MSUUTTTTD<;0,,,,,,,,03LQQQQQQQTTTTTTTRPL!@HFZ13IHHHMSUUUTC?>0,,,,,,,00>RTQQQTTTTTTTTTTTPM@@@FZ15IHHHMSUUJCH0,00000003LTTTTTTTTTTTTTTUTRM@@@FZ16IIHHHMSRDR302000002=RUTTTTTTUUUUUUUUUSM@@@FFZ17IIILHMLRS33222223HUUTTUUUUUUUUUUUUSSL!@@FFZ19IHHL!LRV3333333LUUUUUUUUUUUUUUUUSMI!@@FFZ21GIHL!MSI33333IUUUUUUUUUUUUUUUSSMH!@@FFZ24FIL!MSI==33UUUUUUUUUUUUUUSSMH!@HHFZ27IFILLSMF=3VUUUUUUUUUSSVSMH!HHHHFZ30III!RPIFESVVVVVVSSSMLH!HHHHFZ34IMM!!RMFFMSMMML!!!LLLHHFZ38IIMMM!R!!!MPMMMLLIIIZ43IIIMMMMMMMMIIIZ99Z44]]},
{"bearing_dial","청동 방위판","ebdca7dac09cd3b78fd1aa79c7b08ac7a36fbeaa8782a890c49d66c3985bba9865bd9151b59159b68b4baa8f648a917c538f8c388f97ad834a997c547280778676553c82843d7675257f8a2277821f737e1b748319728118717f18707e146f7f166d7a136d7b126d7c116d7c0e6c7c8263449847371e687049514d106a790e6a790d6a780e65720c69780b68750b6774086776056777066473065a67005c6d000001000000",[[Z99Z99Z68.....,,,,*Z45.../---------++++**Z39..---++*%$$$$##$%'++**%&Z330.--/+'''016616661($$$$%-#"*%Z30.-/-'%(619UNTU1QTTV96U96(&%%+''%Z26.-//%#19IU&)TCKI6@B@O62SOVU67,%*+'%Z24.-4'#(6VTFV6#TKKKOCCBCBBB@D91NI7''+'%&Z21./4##2U19QKTI"8RCKCCCCBBBB@F98AFUJ5'**%&Z180-//"(ITT99TPMN)8TOKKCCKOOC@@@EA<<>I77'*+%$Z165-4.")UTPQSRMMQTQ;882222228;BK@<???<12U7***$#Z145.4/"276NQQQMRT<828;;@BBB<;8228<E??><;?>U7'**$#Z13//4"6VU9<TPPTB22;NTROKKCCKKLK<828?@<=><;AU5'**#Z125#'$)UPQTTPQT82;RRQU=OEKCCCBB@@E@82;A===>8160'*%"Z105/($#ITQQPPQT28RRKKLU:EKCCCCCBA@??E;2:A<=A62QJ***##Z094/4(916RQQPQ28TOLLKFU3:QDDCCCB@@@@?A<2:?==?>=U5'*%"Z085-4')VI9PQPT28TKMMLKEU;3MCCCCK?B@@@@>A;2===;;=VJ'**"#Z0674//&9TRTQPT82TMOOMLLEUB3:PACN:>B@@@@?=A82A=E>8)65'*$"Z06744+1VTNQQRK2PPPOOOLKKNN33KKN33L@@@?>>??@2;;)###27'*&"$Z055/4*69IQQPT88TOOOOFPTOQU33:N33=C@BBCCB=;A82B))8<S6'*%"$Z0474//(966TPRK2OPPOMTU::AMU3:::33NKC?=:33:BK;2>EE=;>I**'##Z04G4/-1TVTPPT<8TMPOMMUU:33::UUNU:333333:BNC>>2;=;;=AI.**#"Z04544+1TKPRPT8:TMOOMKFTUI3IUNTUUU3333@NNA===A2:>==2160''#"(!!0544+6VTRPPT8<SOOMLLLLRUB;TFDEUN:;NTK>=>>>=A2:>==999,''$#(!!0544+196BSOT8<SOMMOQTF:33UNEEENU3DP>>@??>>=A2:>===AI,*'$#(!!5544+699BROT8<ROQTM=33333:NNPNN<333DC@??>>=>2;===;=I,*'$#(!!5544-6VSQMMS8;TM>:333;BKUI:<:N3@I;33=A?>>>A;2A==;;F9**%$#(!!5G44/1QPTVVT<8VNKNNUUTTOU:3:I33=VTUNKC>>>=A88A=>9167'*&$#(!!0G4//,BN8)&2T2QTTQOFEEDLN3:TU33:K>AEO@>>>>>2;>==<<90*'&$#(!!044/4,2##();T88SELLLFFET::Q?TN33K@@?>??>=F82A====F9+*%$$$(!!045.4-18<TVSOB2FMMLKFKFN?PDCEU33KA@@???>A;2===>F>B0**$$$&0!!!5G.//,KTKKOLS92SKKFFEKQQDDDAUI3DAAA??>A>2:A=A96?9*+&$$$(Z040G4.4+6TSRMOLT88SLEFEEEEEDDCDU3=CAA@>D<28A==><660"%$##&0Z0404G.//0I91BRMMR88OREEEEEEDDDATB:K@?AF:2:E===>>V7*###"#&5Z040,44.4/069POLKMS82;ROEDDDDCDDDU@ADF=22;D=>>A<O6*+%##"&(Z0604G..4+6TMKRSLFR<28;EOOLEEEEETVD;828DA>>F62S9*+'"#"$(7Z065044.//-9SSI9RLKOR;828:;>><=;:8228?E@?@?AI66.+*"$"#(0GZ067,444,//-6I19SKMKKORB;822222288<FE@??EA?AS6*+*"#""&(GZ085,444,//-09TKKOSLKKLORRECDDFFQ)2F?AB6<FI6*.'"$#"&(5Z09G0,444,.//59SSI6KLKKOECEDCDA?T)(R>>R6690+-&"$""&(0GZ10G0,444,.//-7I62SKKL<BECCEEC@R9";FFE9.++,&#&""&(0GZ12G,,./4,*./+(09BSSI1BKCS98OCFT#2I60+++%$'%#"&(0GZ147',.-//,,,"+-07966ROFS96SB<960.+++'$('$#$(&0G7Z14J7,',--+,'&*./---.07775070.---+,'(''&##&((5G7Z16GG0(,'$%**%%%'*+-/-------+,''(',++%#$(&,GG7Z18GG5'('&$$'%%&$$$$&&&&&&&&&%',+'%%((&(5GG7Z21G70'((%$""#$$%%%%%%%%'***''%(((&&0GG75Z23GGG0'((&##"""######%%%%%&&(&&(07GG7Z27GGG5,((((&$######$&$$$#$&,5GGG7Z307GGGG50,(($$$$$$##$&(00GGGG75Z335GGGGGG755500005GGGGGG75Z3957GGGGGGGGGGGGG7775Z455555555555Z99Z99Z68]]},
{"magnet_needle","자석 바늘","ffffffffff7fd4e0eacddae5c7d3dddcc7bbc5d1dce2b7a0e4b19ee4ad9ae0af9cdfad9bd8ad95d0a781c3d0dac2ced8c2cdd7bfccd5bfc9d3bac8d3bbb5a7b2ced6aeb7bcb0a8af8dbec89aa6ad97a3a8d39c7cc29859bc9866bd9454be9157b99052b78d4ca59f9095a0a694a0a7929da4919ca3ac906290989aca7a62bf6250b46c4ea07b457e705ab75a49ad564bb24b40544f571c4b7d363f5fff00000000ff000000",[[Z99Z58=Z58K.Z58K,Z58=)Z57P*)Z56RK),Z56RK)-Z55PP/)-Z55QL,)Z56PK))Z55PP=))Z55PL-,)Z54PPK)-)Z54LP=),*Z53PPL-**,Z52PLRK)-*,Z52PPQ=)-*-Z51PLQP.*-*-Z51QQRL+,-*-Z50MMMMC=--*-Z49C@@@@BB?.*-Z47N@@CNOOC@B>+-Z47BBCOTTTSCAB/-Z46N@CNTTTTTO@A?/Z46N@COTTTTTO@A>/Z46N@NOTTTTTI@B?/Z46N@CNSSTUO@AB//Z46NCBNNNNNB@B?.DZ46IBCCCCC@BB/)./Z46D?B?>AAA>?.D/DZ46JD??//.///?D8Z47H<DII???/?D43Z47J;GJOID66855Z48H;HHG855550Z49H;GJ8155514Z49H;HG53455(Z50H;H<4335&2Z50G;H;1334(Z51G;H8033&2Z51G;G5033(Z52E<<301%2Z52FE;0010Z53EE8&1%(Z53EF5&0&Z54E<3(%&Z54E;(((Z55E8&%0Z55<5%&Z55E;4$&Z55G8&&Z56H8$&Z56H3%Z57E$%Z57;1Z588&Z585Z99Z58]]},
{"open_compass","바늘 달린 방위판","e8deaadcc3a2d7b891c9b48fd4a97bcca672c8a471c4a577c3995cbcaf92bb9a68bb9357b98e4fa6a585a99168729691429397b7874ba5835296826291734b6d83816a7c694085853b7879247b861e75821d74811973821c727f1971801771801c6f7a166f7d136e7d106d7d8463459945343265664e4e4c116a780e6a770d6a770d67740f606b0a68760a667406677607657308626f036272075461005969000001000000",[[Z99Z99Z68------*,,,Z45---..--.-.-.-**-*,(Z39-.-.--**'$$$$$$&'(****)%Z330.-..-(),058858887/%%$$'-#"*)Z30--3.()/87HNSTN5MTSVH8NH7/%&'*'()Z26--33&#5:NU+1TJJN8BJBO77QLTU85,'**''Z24..3(#+8VREV1+SKKMOJJJBBBCBD:/NH5((*('%Z21.33$%9U5:PJRH"9RJJJKJJ7JJCCE::AESH5'**&&Z180-33#+NTTH:RMKN1:TOKKMQH0TJCC@DC?=>B85'**&$Z164.3-"/VQMMQRKKPRP?9999995/;;CEC???@B/9U8(,*$$Z146.3."787MPMMKPR?999;BJMSH*/B929<J@?@B;A>U8'(*$$Z13.33#1VN8BRMMTB99;MSRSSNVF&1VJ?929@A=>>=<AU5'*($Z124#)$/VLOTRMPT92<RRPN=SNVI3#7TCCEC92;C===>:180(*&#Z1063)$+NTMPMMOP99QRKKLU;MNUF*#7TCC@@E;1;A<<A77OI(((##Z09433+858RPOOP29TLKMMLU;;UIG&#7VCCC@?C?1;A<<A><N5',&#Z086.3(1VN:OPOT99TKMMMMLU=2UG3$#7TCCC@@?A;1<=<<<<TI(((##Z066433%:RRTPMT:9TLMPMMMMUJ2HG-##1QJCCC@@=D92A<E@9175',$#Z06633*1VRMPPRJ9PPPPPPMMSNV943-&#7TJCC@@@@@A1;<1###78',&"%Z05633,7:BPPPT9;TMPPPMNNNVI.584.&:VJJCCJC=<D92C119?Q8'()"$Z046433):88RPPM9OPPPPSU>>NH34NVH.*HVMD<;22;CJ;2>EE>;>H(((##Z04643./TTROORB9TMPSSSUU=;9.FNN8.,9;2222;CMD>?2;<<<>EN,((#"Z04643*7TJOOOT:;TMPSSNNUUN:43FF4*)9222?MMC>>=A2;><>9180(($"+!!5643*7VTQOLT9?ROPPSSNNUUU5-***%/;CMSJ>=@@>=D2;><>:9H,(($#+!!5633*787BQLT9?ROPPSSNNJAK70,)/+1<CM@>@@@@>=D2;><<>EH,(($#+!!5633*7::JQLT9?QORSM>;2;>J1//+##B222DC@@@@@>=2<><<<>H**($#+!!5643-7TQOKKQ:;QLA;;2;JUUU1/##"1VB;22<C@@@>A;2A<=<;E8(,)$#+!!5643./PLTTTT<9TMJMNUUUUUU1/###2<NNUNJD@@>=D99D<>:/75'(%$#+!!064.3,CM91+2R9PSSRRRSUUUH1+#"122B=ADJA@@>@?1;>=<?BH0((%$$+!!064.3,7+#+1;T9;QKOPSVUUUH1+"+N22BAA@>@@>>E92D<<<<EH**)$$$/!!046.3.7:BTTQLJ9KOORSSUUUH/#"9U22JAAAA@@=D;1>>=>E@J5(,$$$%5!!!4F433,JTJKLKQ:9TORSSVUUH/"+UVB2DCAAAA?D?1;A<A:7?:**%%$%)Z04064-3*7TQPKLKQ99TORSSUUH+"9VEU2;D@AA@D<19D=>>B880#&$$#%0Z040464330B:7BOLLQ99QTRSNU:#+UODSB;J@@AE;1;D=>==>T8*$#$"#%5Z040,64-3308:OLKKLQ:9BTTNU:"9VDDDUCCDE=22;D>>>E<L8*-&##"%/Z060464.3*8TKKQQKKQB99BNU7+UOEEDSVD;929DC@?E77Q:**'"$"%+6Z065066-.3-:TQB:OKJOR<99H19S@??<;9229@E@@@@AH88-*,"$"#+0FZ06F0464,33.8B/:QKKJKQTSB29999999;?EEC@AEC?AQ8**,##""%/FZ085,464,.3.0:TKKOQKKOTTTTJDDDEEM/2E@AB7<EB8*-("%#"%+5Z09F0,464,.3.5:QQB7JLORQLEEDDDC@T/+O??L87:0*-&#%#"%+0FZ10F0,433,-3..5H87QJKPBCEDDDDDCQ9#;EEDH0**,%#%""%+0FZ12F,,.33,,-3*+0:JQQJ5DJDQ:9ODES+2B85***)%))#"%+5FZ14F,,-.3.,,,"*.08:87QLLT87QB::50-***(%))$#$++5FFZ14I60),-.*-(&,-....-55885050----*,))),%##%++5F6Z16IF0),($&*,)&),,-........-*,())),-*&#%++/FF6Z18FF5)))&$&'''&$$$%&&&%%%%%%&(**()))+++5FF6Z21F60)))&$""#$&&&&&&&&'((*((')))+%%0FFF5Z23FFF5)))%$#"""######&'&&&&)%%%)06FF6Z27FFF5,))))%%$$$$$$%%%%%$%%,5FFF6Z306FFF650,))%%%%%%$#%%)05FFFF65Z335FFFFFF655555556FFFFFF65Z3956FFFFFFFFFFFF66665Z455566666655Z99Z99Z68]]},
{"return_compass","귀로의 태엽 나침반","e9ef9bdbcdb4dbbe99cabd9cd4b58ad2af7ec7b38fc5ae86d0a674c5a26ec19d68bb9f73bb92569ac5c69db4ab76bbbf70afb3a9a3786ba2a1b19360b08d56b0894dad8446a4895a898c74508b8bc17259a8803fa17f4ca0773a957b549475448f6c3e7c7f777f793c56786d84623d6e603e694e343a7a7b2b787e2e6e70216d7417707c0d6d7d1566700766761f60640a5f6c035d6d065663064955a00000000001000000",[[Z99Z99Z99Z99Z99Z99Z99Z99Z07?88=8===?Z47?=7.+,,,++,*',78=Z41)8*&-3:44:;EE3:((&*77Z37?.$(:IK;;4422404TRE:3-.76Z33==+)CETO;442221204ORERTQ9..6Z31=7':QTQL;4422211112;STIOEEK6.)Z29=.&:ERRTJ444221///#14I0;TOPSK5&,Z2787$ETQQTQ;422/111/#/10#0QRSSKEE7.5Z2578$3QRRTQI;221#/1//#12/0UQKRSOOSE.,-Z23>8,:QERTLIO;422/11/##/20;UTOKSPPIE67+Z21??78(OTTTQITTC4221/11#/120CTRSKLPPIK@.+-Z19?FH77:44;RKQUUC442//1/#/22%:TRSOIPNNSE.,*Z19?HB7.KK;;QKUUTE:422//#/240%DTRRRINNJEC.,')Z18>?>=9OSTTOQUUUQ90////2420(6KSRRPINPMME.+&)Z18>7>=@EERSLQTTUUH>%#0400%38GPOORMIJ;JN@.'$)Z19>7=>QSSSOLTTTUU9755959>DQUURRPIJ;004>.&$)Z19568=QQOSRITTTU0#CHGDGHQTUTLLNM;MNPNE.'#$9Z07.-%&&+.Z05577=DEQSSLKTT0/EUUPTUUUTSOILM;JNJIL>.$#,?,77!!!>*#$,'$+-Z04376=?QSSSSKK44UUUTMTSSPPLKIJ;JNMLE9.&##85&''*+.?$5BBB?,-(!!!35=66CKERRTI;UURQKLROOOKII;;MNJMNE7&$#&6-55+*',.'Z056*%Z04-=8)+@OSSRSOIIJJIILLJI;;;JNMNIE@.+&#$-F99!!?>,,.Z05.$)Z049,8568DOELPPPMII;;;I;;IJMMJMPK>.)'#$)@HB@Z049&&,5.,&#&>Z04@-586,78CPPLLPP;;MJMMMMMMNICC.'%+&$(9GZ08>$#%$##+?Z06@-5.,-.7@E:JPN0INMJNNJ;LED*#$(*&((9FZ10?876>??Z07H@)+,.+&'.7@EE3KKICIEC96+&$(+*&()9FAZ25G@--*&*'&&'*,6.66..,'))(),+)((-BH@Z27GF5)(&&'''&'++++-,,-,5,+)(()9FF@Z29FF@-)($$$&'+,,,...,+))(()9FHF@Z31@FHA5($##$$$$&))(((()3@GHGA@Z33@BFHF@9-%%%%%)--59BHHHFAAZ37@BFFHHHFFFFFHHHHHFBAAZ41@ABABBFFFFBBBAAAAZ47AAAAAAAAAZ99Z99Z99Z99Z99Z99Z99Z99Z82]]}},
{{"antique_gear","옛 굴착기의 톱니바퀴","979fa87f88917c858f7f828678838e77828d6e8b9b74818d73808c737f8a417f837c7b80707c886f7b876d7a866b78856b768368778567758367748166737f63728169707b64717e63717e63707d63707c636f7c62707e626f7c626e7b616e7b5f6f80616c7a5c6a7a5c65715558605e4b3f5060714b5766445060404754364959364253343f4d313e4f3539482e38482b37472a324127344127313e222936000189000000",[[Z99Z99Z71KJJKKKKJZ50JHC99<@CCEIZ49C.2220//.05IZ48@15222110//IZ35TG-EHZ08<252200/0/2IZ34QLE%%-AZ07222110//0.6IZ32QPICE8--49Z05D/210000/.+@JZ07+CHHZ20QKH?CCDC@<19!!9<6221000/..+AJZ05'$#$$2EZ18UPE=CCA==;99296015211000//../9@!!!&#'&&$&6EZ17UJ?CAA??<;99959955221100//../+&20'$'&&&$#&7DZ16SJ9DA>?;;;96966542222100//.....)$''&&&$#$#%-CZ15QSI9C?;;9;996665552220000/..+++*)''&$$$$#""%1Z15PRSH6@;;;9999966521221100/..+++*)'&&$$$$%"%%15Z14QNSRE9=;99;996966DD./++/0...+++*)''&&$$$%%$EJJZ15QNVK6?;;;999<30HJJ3&''+HD0/0+)+)''&&&$$#+JOOQZ16QNDA?;;=;;<.((DLNI/'&$IIIHEE6'*''&&&$#AMOOOOZ16QE9A;;;;;9)(((HUUURMJIJJJICMK&*'''&&$HRQOQOOZ09QECDDDEI;A?;9::=4(((DQRSRSSUUUSRNKUS5&*''&'$HORROOZ09SI9>7765:A?;;;;;9D3(HRORUUUUSSSSUUVUVH$*''''$2JROMZ09UNDDDCACAAAAA@?A=DBBIQOQZ07UUUUSUUC&+))''&+IORZ10VMCDDCCCCAAAA@@3DHDJQOQZ13PVE&+)''&&$.1###Z08VKADCCCAAAAA?A?((DMQOQZ14KVK'))''&&$$#####.CZ04UUJ>CCAAAAAAA@??=*IROQZ16QSJ*))&&&&$$$$###1D!!!UUI>CACAAAAAAA??98KQQZ17NSS5&*)&&&$$$####77!!!UUI?DDCCAA?AA@??92HTZ18KQVE&)'&&&$$#####B4D!!SUNC;;9::??A????:DIZ20PVI$)&&&$$$####$BBH!!NRSKJIIHHD????;;;AIZ20SK0)*)&&&$$$###)BBH!!MNQRTUUVVJ5????;;;HJZ18J6)*+)'&&&&&$$$#)DBH!!KNUUUUVVVN6A?>;;??7DZ17K1)+**)'&$#######((3I!!!QRUVVVVVUE9?????;6/Z16VK).+**))&.EC;50+(((7JZ04RSSSSUVSE:?????>C56Z14UN@+.+*))*'DLUROMLH(3LZ08QSVKD:A>>????:EIZ13UK5+..+*)*'3HJVURQOQLJLZ10357?;>???;:9@D6;;HKZ07JI1./..++*).BDOVVURQOQLLZ09>3;????>;:9:;966514EIJJKE19+.//...+**)*BJQUUTROOMMZ09K4AA???::99::996567623554.*.100/..++**)))JOSUSSQQOZ09UQD;?>:::99:99655456565543211/0/..+++**))')JZ16SUI5?;:::99954665455544544200///..+++***)*$$Z16QQPH6?:>:992DE44455554443310000...+++****)*#(Z15MNNNH5?;:65HNMJD65444432210000.0...++****)*(((Z14KMNNNE9>5DJRSNKKI4444332111013BHI*...+****(((3Z15KNNQI9;HMRRVSNMJ3443323110>33DIRJ)..+++)((((HZ15NMPK96EOOQTVRQUJ373331111.HDDIMUVI)++*)((((DJZ16NMKE=JOORRSQQSI/-4323311.JRORRTUUI1BB((((IOLZ17MNQNMOQOQ!!!UH-%-4233110LUOOQSNPSHDH.(BLOLLZ18NMOOONNZ05H-%-7233103MTTQ!!KKPJBHHHOMLMZ20OOOOZ07H-%/101137DJLZ05KKMJMOOLMMZ32DH=#$$$$4HHJZ07KKOMMLMZ34IH.#####1DDIZ08KLOMMZ35NMH@922+7ILJZ48NMQOOONMMMMLZ49NLLLLMMMLLMZ51MNNNNMMZ99Z99Z71]]},
{"crankshaft","강철 편심축","f3f5ebc0c7cbaab6bda5b1b8a9aeb6a2aeb6a0adb584b4b198a6b095a1ac909fa98b99a58996a18494a17e909e7c8a977486967080927f7f7f6c7c8c6c788664798c627586617385616f7d5c72885c6e804873825d6a795a6a7b56697d59667555657655627150667b5162735161724e60704f5d6d4c5c6d495c7047586f45566850545a4152643e4c5e3b47583645583441592f3f54313e4e2c394b212c390000b5000000",[[Z80ONPOZ53OC>96APHZ50QC12731HN2+#Z47OO.**(-6C2,##(Z46IPH65:A?7*"""0Z466::><83*#"""%6Z45'(+(++%#"""#-@55Z44*#"""###"#/;<876Z44:*###$*-2<@;8886Z45A>>93557;;;;8935Z44A?AB53337;;;8956Z44A:?A83337;;;9896.+Z42A:??:3335;;;9896,**-Z41A???53558;;;895,++*Z41C:??83557;;;93,*+*-6Z40:>??:3357;;;2((*(,53/////?Z3312CA??555571,**((.525100/,5Z321.02889520/+(*((+030-21/.-..:Z310-/.,,,++++*((,2<8/-,.0--.1AQZ312-.,+++****,.3<@@8.,*(...1LRPZ31C60..--,/135<@<<@<.*+/376OQPPZ32CAA??<788888<<@;313;DJORQQSTZ32A>AAAB857778<@<7;DKORSSQR>1Z34A<<?A<55789@DDKORSSRSUUA$$Z35AAAHFBIOLJNORSSRQRUN3B-$$'Z37TUUUURRSRRQRSUUN+$$''$'Z37OQSQQQQQRSUUSA1%%'(('%$Z38PUTTTUUUUSSG+*'%%'''%$&Z37HLPPOPPNNLNN/*(%%%'(%$'Z37C>FHBBBBJJJN3(*%%%'''%$Z38>FFB<?@DDDL:**%%%'''%$'Z37CBCB<<<@DDJF+('%%''('$(Z37C?EE?<<<DDDK/((%%''('%%Z37C>EE?<<<@D<J5'(%%''((($1Z37CBEB<<<@@;@<(('%%'(($#:Z37CAEF?<<@;77@,$%%%$$##*6IZ36C?EFB<?@;73@0$$$$$#$/6GNZ37AEFE?@<72000%$%*-02:PTPZ37HBFF@@B82//0/07@JKLTURTZ37:CEF@IQPONL@DKNORTUTSSUZ3615IEFBJUTTTTOQSUTTSSSUUZ36202>EEE@QUTTTUSSSSSUUUZ38000022215ALPTUSTUUVUUZ392-----,+--1<UVVVVVVHZ40Q>533325ENQTUVVVVTQH>Z39TPUUTTTTUTSSUUUPNOQH>Z40PQUUUUSSSSQQNLNOONIAZ41TPOQQPNLLIJLNNNNLL>Z43ALNLLKLLLLLLLLII?>Z42HLNNLJJJJJKKKJIHF>Z42CCIIIGEGGJJJJJGGI>Z42CAIIIGEEEGJJJJIGICZ43CHIIGEEEGJJJJIHEFZ43HCIIIFEEGGJJJKG@Z44HAIIIGEFGGJKJD@Z46CFIIIGGIGG@D<Z48HFFFB@@B@<Z51<9<<<;Z85]]},
{"power_coil","보랏빛 동력 코일","fbf7f3ded6d8d3cbcbc1c7c9bcc0cabfbdb3c2b4d8c4b59aafb6b8b9aad7bbaaa2b29ecaaab3b7a8b0b49fb4b9a5abb096a7aba695caa08ac38a90ab7b909f788d9d76899a9d7ebc917cb78b78b48a72b48475b27f7e85826aad79749c7969a37a65a77862a5765da46e7e906b718e6f5e9c637685626983566a7c6b579d66519758527d5849857437974e3f76473e6b46376e3b365f362c59302751261e430000d1000000",[[Z86////1/////.Z45111/*)))*.*******Z36))!!//***.1)))),///////***Z32))))'1*/11111))))).//////.&%*Z31)))$#/1111111))))$*/111//*&&&Z31,)))#'1122111,))'#'11//..*&%/HZ281/,)))#$2221111,)))#$/..*.*%&%2HZ271.11)))$#11///112)))$#***.&$$$%6EZ26/*112,))'#'../1111,''$#'**%$$$%8EEZ25/*1112,))'#$11111/.*''$#$*%$%#&EJEEZ241.1111/.'''#$/11/...*'''$%&$%#*HIHHZ242/111//.*'''$$'......*'''&&&%$2HHHH@Z2421///////*''$$'*.....*&&&&%&.6IHHIL?:Z22211///////.**'$'*...*&&&&%&18JJHHFMNB::Z211*/////////**'''****&&&%&2EJJIJHFMQNC;4:Z202*///*&&&&***&&&&&&&&&*5HJJHJJHIPQPL?94;Z20J8/./&&&%&&&&&&&&&*/26HJJHJJH@NSQPNK<34;Z21JH5*%%%%%%%&&*156EHHHHHJJF@DPSQPND?4(4?Z21JJJEEE8866558EEHHEEHHHHEAGPSSQMPK?9#(:?Z22JJJJJJJJJJHEEEEHHHEE@AKPTSSQMNK?:(#4?<;Z22FIJJHHHHHHEEE875=CLNRTSQQQQNKB:(#4<A<9Z22AAGMMMMMMMMGAGLNPRSSSQQQQPND?;-+9?BG<9;Z21A?BDKKD:<K;KTTSSSQQQQQQQPLC?9-3:?BKD:4;Z21A?CB?<;3+:3=RTQQQQQQQQPLD?<3(3<?CDL?34<Z22ABDCCB?34CDPUSQQQQQPLD?<3((3=CDKND3(9?Z23GGGDDDDDDDNTQQQRPLD?<4+(+:BDKNRK3#-<AZ23AGPRSSRSSUUTRPNK?<::3++4?KKLSTL4#(<B?;Z22ACLRTVVVVURNK<949::44;BDKKNTSD4((:?G?9=Z21AACCDDDB?9-++--4::<?CKKKNSTPB4+-;?GL<9;Z21A?C??<:4-(((++-4<?CDKLNSVRL?4-4<BDNK99=Z22ACBB?<<:43--4;BDKLNRTUTNC9++4?CKPN<39?Z22GGDDDCBB??BDKKLNPSUURND:+(+:BDKRRD++;AZ23GGLKKKKKLLLNPSUVTPLD<3((3=DKLTTD-#4?AZ23AGPSTTTTUUVVUTPLD?<43+4=DKLPVTD-#-?CA;Z22ACKNRSTTTRPLB;99::::;?DKLNSVRD3(3?BGA9=Z21ABCBBB?<93+((-34:<?CKKLNRVUN?3+4?BKL:9?Z21@?CB?<:4-+++++3:?CKKLNRVVRK<--:?CKPK++?Z22ABDCB??<:944<CKKLNPTUVRL?3(+:BDLST4(:BZ23GGGDDDDDDKKLLNPSVVTRLB4((3=DKNSVP=:BGMZ23GNNLLLNNNPRTVVUSNK?4+(-;DKLNTUVRLLLNMIZ21ACNTVVVVVVVVTRND?<:434<CKLNRUUUULLPPPM8Z21ACGLNPRRPNK?94349::<?DKLLPTVUUP-+:NUPM56Z20ABCBB?<93+(((+-3:?BDKLLNSVUTUI#"#(LQMI56Z20G?DCB?<:43-++-4=CKLLNPTVUUUT@"""#;MMI856Z21GBDDDBBB?<<?DKLLNPRTVUUUSF-#""#;MMI875Z23GGLLKKKKLLLNNNRSUUUUUS@+###"+IMMF7776Z24QLLNPNNPPRSSTUUUTSQ@(####+@PMIF67768Z24Q=9?MTUUVVVUUSPMA=3###(-@PQPME6776EZ24QQ@349;@AAGGA=:43--+#(4GPQPIF87776EZ25QQQ;43((((((++++++3@FPQQMIE888866HZ26QSSQG:--(((((-39;GPSQPMIE8788876IZ27HMSQSQQM@FIIMPQQRQPMIF87788878HJZ2886IQQQQQSSSQQQPMIFE767788778IQUZ3078EFFIIIIIIFE866666778778JSVZ32E687767777666667776667EJSZ36886878888876666668EJQTZ40866666666568HJQSUZ45JJJJJJJJSUZ88]]},
{"spiral_bit","나선 굴착날","fefefedfe3e3c8d0d5c2cdd5c1c9cebdc8d1bbc3c8b9c0c3b6bec3b3bdc3b2babfafbac0afb7bcabb7c0aab5baa7b1b7a3b1bca3adb596b8c29baab89ea9b1a1a7ab96a7b595a2ac8ba1ac8d9ba88a97a28596a58493a1818cb381909c7f8488788a9b75879773828f6c81936a7a8a5d76885d6f815d6c7b576b7e5768795966745465765062744d5e714c5b6a495c70485a6c46576d4754613a46570000aa2a0000000000",[[Z77$Z580#"Z57.$#"Z56.$$"#Z55.$$#"(Z54.$&$$&3Z539(-/%&&6Z52;+(2'%(+Z51@:+(2+$'(1Z50@:-&//$%()6Z49>9/%/-'%'*-3Z48@90%(2/%%),1,)Z46@:2$/5/'%'+.6((Z45@:3-2/2+%'+*69&Z45@995&/2/'%'0@;&(Z44@;='%+22''/<C<*(Z44@@9%$(2588:;@@/*Z43CEFB/+2@BC;::>;+,DZ42CFLI;68BCC=::=6)3DDZ42LIK;36>CCB:::0);DD6,Z40LIL<33;CBB;:5*.BCF@)..Z38LIL>339CBB>8,)9DCDF<)(,Z37LIKB336BBC@0*1>CCDDC0,(,Z36LILD233>CB3)0==@DDD>3,.&,Z35LIKD253=B0,+:>=>CD@93,,,(Z35LIKF53391)+2====B>693,,.&(Z34LIKF631.)22BB==;86696,,.((Z34LIKI80.,5=EGC:5225686/,.&&Z34FKH@6.19BEE>:22222663--.&(Z34>>7013::8;8885222255/,,,(,010Z30631698:8('88888222222+,-*)60.*00Z266139=>C@/%%'5888822222-)+,(1;3.00*.0Z248@BCFGO>$'%%288885222-()+*)6;9..00.*1Z23DCFMNHE9%%%$/8588522/(((*).9;<;,,,0.&.Z25IC>>9%%%$(858882/(*()(11;9>C.,...*,Z25@><>;'%%%'585882(*++(6@9;9DC.*,,,.&*Z24B>=><(%%%%2885/++++)8EB;;FHD7*...,&*Z24@><<>*%%%$/82++--+)9FC:;FIHD1),,,.&)Z24B>=<>-%%%%*2+*--*+=EC;=GIHHF90*)**&)Z24B>==>2%&%&()+--)0BECCFJIHHHNURF@91$,Z24@>==@5$'(()++))9EEGJKJHHIIKNUUQOQMC<Z24F@><<6+,.++*(1BEEQSKHHHHIKMMTUNJNQQHZ23;D@9633331,(.;EEGTTJHHHHHHKKOSEBGQSNMZ219636633111.*.;EEEOURMJGHHHHHIOH($+FUSSZ209636663311,,3;CEEHTTNKJJHHHHHHMD#"#>UUOZ20936666310.19@EEEHJRRMKJJJHHHHJH@#""7TTRLZ20933311369@EEEFHJIFGMJJJJJJHJH@-$$#>TRTQLZ20>;;<>@CEEEEGKMIFEEFJJJJJMMH@-$$&;IRNRTNLZ21D@CCEEEFKTUTFEEEEEHJKKJF@0$$&9ISSNORQRZ23CDDIMTUUUUTFFFFFEGHD=3+&%&9ISSOQQOORZ27TPTPPPPPFB@<9331)&&+9BHSSOQQRONQZ28OID@@@@<($#####)0;DKRSSOOQQQORZ31LHD@<9*##$$(.;GNSSRQOOQQQOQTZ32LLTTPOHFHKORRRRQOOOOQQQOQTZ34LHOPPPTQONNMMMNOOQQQQOQTZ37LLPPPPNMNNNNNOOOONRTUZ40OPPNNNKMMKKKMNRTUZ47PPOPPRTTTZ90]]},
{"drive_spindle","굴착기 구동축","e3e6e7b0bbc3a0acb599a5ae85a7b08b99a385939f9187897f80867885936f80906d7a88567b896b737f6373836171825e71845e6d7b5d6a78596c7f59697959677658657456657554647358626e5461705260704e5f724d5b6c4958684454684452634b535b414e5d3d4d603e47563a4b5e3848593845563642513444553441512f4255323e4f2f3e52303b4a2c3a4c2636472c2f3d222e3e1d2937151c27000086000000",[[Z99Z42@<@FBZ52J=01--BB+Z50F+'(+(/@-%#Z48DD+%%'-70%""$Z478??3375,$"""'Z47(,+-,($""""'-,Z45$##"###"""#,6--Z45+#"""##$$,5200-Z46-(('(,-522200,Z46<:>9-,,-22200--Z458136-,,-222200-''Z4383660,,,022200-%$%Z437363,,,022201-%%$'Z428166-,--2222-(%%%(-Z4143360,--222,%$%$'-,((('-Z35++:675---0,(%$$$',,,((('+444344448Z26((,000,+('$$$$%(,((+((''(-4444314??@Z23('(''''%%%%$$%+20(''((''(/E84444?BBDJZ23,''%%%%$%%%',5552''$%('(4II=478@DBIPJ@Z230+((('(+,-255252'%'+.-<IGI@678@DGD?71/4<Z20<99993020202552,+,5>AKIHHJ<67448431152178Z19<476970000025225>EKMMMK<%/976443333/)))36;Z16;<<<77660-0525>>EKMMKMMOH$#'<44433310))*)(+;Z14;;77;;;8=DBDLIAEKOMKKKQQ+''##$364431016=AA5(/BZ12;;7;;;;;;;=PRQQNOMKKMORRG+$#####-63314AEGGEGMKID?Z1084;;;;;;;;;CJNNLNLMORRRH1(#$#####+311--AOMORRRRNDBZ0943;;;;;;;;=?;DRSTTSTRMGHB,+$$$####(000++/TUTTRRRQGDZ08B==;;;;;=??@FCCFBDDBDBAAEH0+%$$####$,0-0-04@TTRRRRHIZ07JLPPP?<==???FPFSPBBB>?@AEEK8+(''$$$#$+---0-++4QTRRRLZ08RRSTF<==??@NTUUVSFDD@?@AGGQD/-++($$#$(,-0-('(+DTRTRZ09SPJD===??=JUUUXVVPFFDADDKKH@30,+(%$$%(,-+''''8ITTTTZ088=:89<=====LPSVVVVUPPPLNLH@97410,++'''+--('%+BQEQUZ089666::<::::<<::=PVVVUUSPIB?:89873-+,HIB@2,0,(/OQOGBZ0969::9999::99::<::?DD@B??<7899771+('(ATPPG00>GQOLOIDZ08B6:9999:=79999:::9764778888776667+(0ETUUSSIHQQMOOOKHZ07FB=9:=>>AL@7797666444447777766663:?GRTTVUUTSQOOOLOKNZ08FFD>>>>?IL=66433311000134476463302NTRRRVVUTRQOOOOKJZ09FD@:?AHQD/33331109@++,-3364467>5-,BRRRRUVUTRQOOOKJZ10NFEHLNQ;))311101?GG--073/19:>>>9-2ERRRRTVUTRQOOPNZ12NLLLOJ;/7331/3BEHRJIIL-+->>9:>@AMQRRRTUUUTRPRSZ14NKLNNIE?==<-,9EHRURNLL-+,:?AGKOQOORTTUTR!!TSZ16NINNND=88<4,+?QRTUUQNN?=@HOOOOOOOONUVUD?Z21JLNQFFDBB86=NRRTUURPNLKIKMMMMOOOOOTRPJDZ22QTTJLPPPKGHORRTUVTQPNGGHMMOMOOOOQIKQPDZ25LFNNNLEEIRRTUUUTTTIHHMMMOOQQPPNNPQDZ26FLNNNHGHQRTUUU!!!IEIMOQPPNJKKKKNQG?Z25FJJJNIEGORTTZ06JJNPLHEEEHHHIKLH@Z27IIJIILPRTZ07DBHHGDDEEGHHGHKK@Z44@EGGEBBBEGEGGHH@:Z43@BEGEBBBBEEEEGHDZ44@?EEEBBBBEEEEG@?Z45?DDEBABABEEE?6Z46@@EEEABBBA>>5Z48@ABEA@>>95Z51:6:655Z99Z99Z06]]},
{"prototype_head","시제 굴착 헤드","fffffcdbe1e5c3c9cfb7c3cbbbb8c9b2bbc2afb9bfaab5bda7b0b6a3afb87fbec69fa8b5a4a8aa92a2ada89ac88f9aa48698a68594a09188c58083868c78b57a8b99788796738191697b8b4e77847e66a96e5f9461697e63548a5b6c7d576677565b6c5a4c865065774f60714d55694452623b4d5d5445814a3d753b43573d395d3342532f3d4e2c394b3d316a3731522a3147222f4134295d22293f1d1d390900c1000000",[[Z78#Z58'"#Z57)##*Z56/%%$Z561%%$'Z551%($$(Z542()%$'*Z533'')'1)Z53:1-7//(1Z52A7/72+(33'Z50A8+33)+37''Z49A9-1*)/11*$(Z48A:+)+2-)))''Z4891+/2/'%()('*Z46--1+%)+(%%'')'()Z4333::%$(-)%%%%+-(%)Z4472%$%++'%()+3*(%Z4422'$$)(')/-78)'%'Z4333)$%''+227:::3*)Z4331+''(/9:999@E:::Z41/--***/7:@:89:3%:DZ41/(---/777@:::7-#/F:(Z403339@E712::8/%-:DA13)*Z40@@AA1*(-+*/9DD@'*>'*Z41:71%''/9@DDD:%*F1%1Z41AEE:::@DDD:2-8F/$+:Z413:A@@::@922:FA*$/@>Z40-8A/.1/38:@E:-$(3@HE=Z39-1BFFEEDA>8+$)7@DNVMAZ391)*/111-('(-8@DFRVPLGEZ38E8/-+*)-39:@DFLQPC06UD0Z38>AEEEA@@>EJLQTI<00?J0$Z38<=G?==CQLQQLJ?606IPJ<<Z39>F=66CUTPI=600<JC0CVNZ39>FVUTPI=6644<JP=04JQNKZ38EGU=60&04<CPTI40<PJPRMZ38:>J====IPTPI604CT=0CUMZ380#6VTPPI=<646?TP<0<JQOHZ3744IT<40&06=JTT=04=UJTRKHOZ36MORI??IJTTJ=406IVJ<TVHGFEZ35KKUVTPI=<666<CPQ?0=RH>A>5AZ35MRP<4000<CJTT?4&=L:2EGGFAGZ34MOQCIIJPTTJ=406IF72EGSSUOKZ34KNL?JI?=6446=IB:23HG:GSURMZ34GMSQC666<=IJA828AKF873GUSZ34GEERRLGLFA:7229FHRF993BMOZ34GEFFA7377227:EHRD:MSHFMONZ35GGHRNGHHGEHRRMG>FRVVURONGZ35MMRKBHHNRAAA@@A:KSSVUONR:*Z34NOOBBA@OSOK:AGHKOUVVVRRQ.1Z34NONHHAGVVUOHMOOOORQRUVL'#8Z36RNONOSVVSONNNOOLLQRB$#9FZ37NNNNSUVUQKKNQQTL>'"$@GZ40BGRRRRQLQQQL9$"#/AGZ41--BLLQQF>7-'"#3EHGZ433*(***%$%-3:FHGZ45F:89878@EGHHGZ49HHHKHHGZ87]]}},
{{"founder_badge","초대 광부의 금장 배지","ecdd94dbc59ddac091d2bf96d9ba89d2ba8bcfb98cccb78ec9b58adaaf75cbb07ec7af80cda569cc9b59c3a876bf985ab299668e96a8be8141a67836977647936126607bac7a7a688164435a657a3c6bb13968af3867ae3666ae3566ae3464ac3360a52e5fa72c5ca2925739913915495361463d362b5a9e29599f2759a12856972b426925579e235397224f901d4d9020457d17458418366413223d001330000003000000",[[Z99Z99Z300,,&Z31.'---00--0000.!!!.00--*)%###"/Z29.'%#########$$$'''#####$$&00'#+Z280*$-99220-*)$####$&,0226:GG;60#$4Z251,*#2HRQRRMMMMGGG;9:GGMMRPLDK321##/Z241'*#6UPAAAAAACCDKNOPONDC@=<<<?836%#+Z23.')$:TLBDDDDDDDDBBBCCBBBCCBA>===36,#$Z220(%'GTDCDDDDDDDINOOOIINNNKDC?>=<A321##/Z200*$-HTCDIIIJJLLOQLB83--388BCA>>==@836%#+Z181,*$2HRCIIILLLPQP;3-(&&''$,19A>>>===<36,#$Z17.,)$6UPCIILOQSSSR3&''**))0169>@??>==<@321##/Z140,',1:TODLLOPL;;;90&***)*146;BCAA?>===<@836%#.Z122,''1:TRIJLLQP9--,,&(***).//9QQOIBAA>==<<<<36,#&Z102-''1:HRNDLLPS;2'-00-****)+//.-3PPLBBAA>=<<<@321##/Z07.-''.:HRNDILLOQ;-'-00./0*)*/.../+$-8IIBBB?=<<<=835%#.Z051-'*.:HRNCDJLLOP914676.///.,//.../&)''3BNDBA>=<<<<36,#.Z0471*(1HTNCDIIJLLOL::HHH2/////4F7///+$)))$)8JDBA=<<<<8:0#+5!!!F7-(2UPCIDIJIJLLPSTTT9.////.:WH/.//(%())'$8KBA>=<<<8:1#&4!!!:71*,HTDDDDIIJLPSRMMG-0./..&'::.+1F5.(%()'*DDB?=<<<891#$4Z04F5-&:ULCIIIJLPSSRRR2'*-0.&$&&,0.:VUH50%()$3KBA=<<<<;5#$1Z04770)2URCIDJLPQSSSSR-)*),7:.')*),:UUUUF1%)()BDA><<<<;6%#/Z0571*&HTIDJJLPQQSSSG***(1UVH6,))((9GUUUH1%)$3KB><<<<8:'#.Z0575-'6UPCJNOOPPQQS;'**':UTTH/+)))$*9HUUH1%(-BC><<<<8:,#+Z05E70*0HTDJNLOPPQQS9'*)0MTMM9+./+%)($-GUVH0%-BC><<<<<:.#&5Z0574*&:ULDJLOOPQQS9'*'6TMMM--,6H1'))%$2HVH,*BC><<<<BH.#$4Z0575-(2URCJLOPQQSS2'*,GTMT9&*,GTM:0%))$'9UH0BC><<<<I:,#&5Z05:71*,HTDILOPQSSR2()0MRRM0'(0GRRTH2'%))$-;:BC>==<<L7'#+5Z0675-'6UPDNOQQSSQ9,'2RRR;'*'2PPPRTT:.'%)''08DDA><<G5%#.5Z06770).HRDLOPQSQQR2$9SPR2$)';OLOPPRTH6,%))$%38C?<>G4#%/5Z0771*,:UPJOPQSQQQ;+;QR;)('0BJNNOOPRTTG2'%))##>=<<G1#$/Z08750*1UTILPQQQPOP4;PR9$*'9DBDKNNOOPRTM:0%%"3A<<3:.%&4Z08:71-':URKOQQQOJN;;PR-(),8AACCDKNNOPPRTG2")I<=895%#$5Z09770*.HTLNOOOOJDOLS;$*'0B>AAACCDKNNOLPSR9B>=837,%#+4Z09:74-(6URKOONNDDLPR0')'9A>?AAACCCDKNNNIIOB<<394%##16Z1077.*0HUOKNNKDCIQ;'*(-8@>?@@AAACCCKKKKDA<@837'%#.4Z1275-*6UTKKNKDDLS3$*'3A>????@@AAACCCDDC==<3:1%#&16Z12:71*,:UMNKJDDPL-***8A>??????@@@AACCC?<>895%%#/6Z14770*2HUMLCCIQ3"#%0>????@??>???@@AA@=@83:,%#+1:Z14:74-*0HUMICDO;2%"3C>?????>??>>>??>=?88:4%##/6Z16771-*0:UM>CNOPG;8A>?????>?>>>=>==?88G5'%#.4:Z16:774-*,:U;8<DKKB>@???????>?>====>88H5%)#$16Z18:774,*'6HH;88BCAA?>>>>>>?>>====88H4%)#$/6Z20:774,*(,6HHG88<ACAAAA@?>===?=88H1%)#&14:Z21:774$%)('2:HG;83888<<=@A@@<8;H1%)#,44EZ23:774/$#%)'06HH;;;833338888;71%(#,44EZ26E555/&#%)%,26::HHHHGG;;G7.%%#.45EZ28E75554+##%(%''',0266::70%%#.45EZ31EE5554.$####%%%%%%$'')%#.45EZ34EE5554.+&$########%##/45EZ38E7544////.+++&&$$145EZ41E7755544411//./457Z47777777755457Z55777Z99Z99Z60]]},
{"laurel_frame","월계 인장틀","fffef9faebd1fbf25eeed5b1e5cca5dbc095d8b783d7b175e2ad6ad4ac6ad2ac6fd1a765d0aa6bd0a45fccae78cda767cba464cba35ecaa260caa059ca9e58c6a161c59d58c49b55c2a15eabaa68dc8f58c4964fc29651be9655bd904fbd843d8f867fb38c54af8449b68036b2782eaa79337f7f09ad722ca27136a46925966a398e694194632c8e6235a059469f59108c5c2d7e582b84471b503218d40002000056000000",[[Z99Z99Z99Z99Z1271AZ33C8999988????Z048:7221.+))/Z32@/53//--+++++++--+**+++....+E11Z28?/884444444444442111....,...,G7&((&Z23D65855=9665344422211--2//6@4,.)DC%(('Z22D/5855AIFFEEAAA@==66=@AAEFIQA).,+K'0'%Z21C/5858EIRRRRRNNKKJIGIINNRRSSTI).,)A!0%#Z20?/885=FIOZ08RSSRRRZ07R-,.,6!0##'Z17D93883@FJOZ22T=).,*F!%'%Z16C55988AIJOZ23TG)..)A!0'%&Z13C>59958AILOZ25N-,.,6!0'%)Z11C@59>88=EIOZ27T=).,*F0'#%Z09C>59998=EKKOZ28TG)..)A!%#Z08C>/9998=EKKNOZ30N-,.)=!%&Z06J>59998=EIKNOZ32T=,1,6!'%%Z05N=>>9=AIKNRZ34TD)1,6F0%%Z05TE9>9=KRRZ37J,.,3?(&(Z04:JN8>>9FZ39N,.,.:'#'Z04;'NA8>9=Z39N+,,.@&#!!!?@:%CK5996FZ38T-,.,A%&!!!;:9'MK5998AZ38T6,.,6%&!!!;0%%(K6999=FZ38@)..(#&Z04'"#&TA8996EZ38C,10'&Z06""'!I6999@Z388+10&'Z06A@)!T=8996FZ36R+,.0%&Z06725)MF5995AZ36L+.1,'Z07;0%#&Q=999=IZ35J),()0Z080""#LA8=>6AZ35C.0%)JZ10"%;K69996GZ33J+00%/JZ11:1NK9995@Z338+1((@MZ111?5@=8895EZ31D+1..ALZ120(%#(=598=Z30L-.1,=GMZ13(#"%E8995AZ29C+1.4EMZ16%%DA8995@Z27J+11.AJZ1800@6.49/@Z268.1.9EMZ1900'#(98/@Z23D:-211ELZ210%#'9895@CZ20D4-42.@GZ230'(3:@/)/?@Z17D-1411AFMZ24OC??(&%15-6?CZ13C+1211AILZ26SNK0''.885//?@CZ09C+1212EILZ29NKIF=44485/--/888???C?+2214EILZ31NNKKIA84487343/--++++2215FJLZ34ONKKKE>744444444444219FJLZ38ONKKA666534444442=IJLZ41ONJGEAAA@=666/=IJLZ45RNNNNNNJGEAELLZ54RRRNZ99Z99Z99Z99Z43]]},
{"amber_grip","호박빛 인장 손잡이","faf3e7e7dfcdf8f357e4d6bbe2d0b0daceb4e4c9a2dcc9a5e9c399e9be91ddc59adcbf93eab98aeab182ddb380d6ccb3d6cab2d4c9b0d6c39fd5bb8cd4b283cebc94cdb785c9b382ccad7cc2b18baaaf88dda56acfa46dd2995dd8935fcc9248cd8e4bcd874fbda677bea071bc975bbc8e4dae996fa8894ecd804f877f65a7774b9b5e355b6881544d553064aa2c5faa2d5289324264253d66182b4ed5000000006b000000",[[Z873333333Z493'31%'''%%'''2Z44;3%'1333333333'%24Z40;;3'33322222222233'%-6Z37E6:53332222222211213'%.0Z36D655411222222222111''%)/0Z34D55556643111111111'%%*(%4/@Z326-555-====04222)'4'%%%+.*&,@Z325-55-0=====/((((,C>#%%*+++(/JZ308-5---0==0...,(((@JJ6#%*+**+/@Z308565-0=0.+...*((=JCJJ-#***/=@@@Z285-5566-+*..../+&0JCJJJJ4(.====@@Z28>=>>?6##%%&*+.+0JJCCC@?00===@@@@Z28>????%#######%(::65---((===@@@@Z29;>??-######%&),,,,,,,*(*==@@@@@Z30;?>%##%%&(,,,,--,,,**(+==@@@@@Z30;:)#&(,,,,,(,,,,-+***(.=@@@@/6Z30;7>0,((,,,,,,,-+.++**(0@@@:4)>Z31;GA?>0-(),,-5...++**(=@6413>Z32HLAAAAA>0--0000..----731336?Z32ILGAAAAAAA:888888888933317??Z33LIAAAAAAA?58888888994333?=?Z34LBAAAAAAA888888899:733>?>Z36GAAAAAAA>58889999:719?EZ38?AAAAAAA88899999:77FDZ40;DEFAAA>5999::::EEDDZ40<7<<;;EFDEEEEEFGG:DZ42;;;DFML>>>>FGGGEDZ43DELMMMF>>>AAAF9:HZ43DFGLMM?AEFAA>4;:DZ42E>DAAAA>?EEGG37?>6Z42D==??AA99:GMG'+.09Z436=+*./6?=BM=%+/0;Z43D:6+*+/===@/+.68Z44HDDD:66566669D9HZ45HFHDDDDDDDDHEHZ47KLLLLIIILLMLZ48SOMMMMMMMMOSZ48STUUSOOSUUTSZ48SSUUUUUUUUTSZ48RSUUUUUUUUTRZ48PRUUUUUUUURPZ48PQQRRRTRRQQPZ47NPQQPPPQQQQQPNZ45ONQQQQPPQQQQQPPNNZ41NSSRQQQPPPQQQQQPPSRNZ39<STTTRQQPPPQQQQQPRSSSH5Z36DHTTTTTRQPPPQQQQQRSSSTK(Z35D9:NUTTTTTRRRRRRRSSSSTO;,;Z34H999KTUTTSSSSSSSSSSTSK%479Z34H98954<NSSSSSTTTSSNN3""")HZ35FE;&"##3<<KKNKK<3%##""#6HZ35IIE&###%&&&&&&&&#####)GGZ36IGGGF5&))&&&'''2&)5EGGGGZ38IGGIGGGFEEEFFFGIIIGGIZ40LIGGGGGGIIIIIGGGILZ44MMLLIIIIIILLMMOZ48OOOOOOOOZ86]]},
{"founder_sealplate","개척자의 인장판","fef7e9f4e295e8cda6dac8a2e0c195d8c094d4be91dab783d2b988d6af73cdb78bc9b080daa76ad2a96ad1aa6cd0a25fcea767cda05bc5a871c8a262b8a278c89f5ac39c5ac19e51c99851c19851c2934bac936ab98f45b9873dbd7939a079409b6520758299857c478d6b43696c744770b13d69ab3866ac3566af8560373b63a03061a92b5da4a34425474c572a5a9f2b4d8124559b204e901b4686172c500000ff000000",[[Z99Z99Z99Z99Z1252>Z33>788888888;8Z04885552/+++3Z32>173112/.....//2/.++++00000.@42Z28;3878;:777735151121133312200+A4&)*&Z23A77;:<858888;;::::788554-*+700+>=$)*&Z22>39;<>5(&&&'(**----**''(*-():00+.B'-%$Z21>3:;<>4'-FC==66,,,*4==DFFF=4%3200+?!-$"Z20;3;;><4&=PTTTTTRRRRPRRTSQNJC=%03+0+3!,"$)Z17A;7;;>;-&DRNMMMMMMMNSSNMMJIHMC=,):00+.@!$'#Z16>77;<>8,(FUMNQQNQSSSLGLQQQMIIMG=4%3200+?!-($&Z13>;3;;>?5(-PUMNQQSTSFC6-(,6FLJIIJGC=%/3+0+:!4($+Z11><39;>?>4'6PTMQSTUUR6**(,-5=FIIIIIJC=():00+.@-%"$Z09>;3:;>?>4*4DRSNSTFC==-*,,-8EPQNMIIIIMG=4%:200+@!$"Z08>;3:;>?>4*4DPUQQTTC*)-*,,,+:1=QTQLMIIIIGC=%/3+0+<!$$Z06A;3:;;>>4*4DPUNNSTL6+6655-,2153),CQQMMIIHJC=():0/+:!%#$Z05B:;<<??-*DPUNMQQSTDEKK5772>@370(,(6GQMIIHJGD-*<0/+:@-$$Z05K?9<<@B-*PUJNNQQQSRVV=3781PX3.3*(,(,GQMIIJGF4'</0+1:*$)Z048AB9;>?B>'EVMNNQQSURUF*45+&6D13KK5(,(6QMIIIGF8%:1+0/5("&Z046)B>9>?BB(=VQNNQSUUUU6*,4A+&(*=VVPE-,(CSIIIHF=%31+00;$$!!!8>8$AB7<?BB4*PUMQQTUUUR-,(DVP=*,,=PVVK*(,LMIHJCA%23+00>$$!!!65:)EB7;>?B?'DVNQSSTTUR,,-PVVD.+(',=VVK(*CNHHJGA'+:+007$$!!!6-$$,B:;<?BB,4VTNQSTTUF*,=VRP--AD*('-FVK)CNIHJLE(+:+00*$%Z04'""$B<8;>?B8'KUMQSTTUF(*FUUF(-PVP=(('6PEFNHIHRE'0:0/0'$Z06""%!@7;<?BA(=VNQSTUUF-,RUR6'6RTUVD-((,=FNMIJRA%/300)$&Z06>>+!B:8<?BB-*PUNSTUTU=-RUF((CSSTUVP=*((,CHJJP8%3100)$%Z06653+E@7;>?B>(EVQSTUTTF=TR6(,CNQSSTUVF4(($CMGF4':202+(Z076-$"%B:;<?BB--PUNTTTSQFTL,(6LMMQSSSTUPD$CNGCE*':0+))6Z08-"""B?8<>?B?(=VSSTSQNSUC(*CMIMMNQSSSTUFLIGF8%&3.)$+AZ10"$=B:;<?BB4*KVNSSQNSR-(-GJIJJMMNQQQQQIGCA'$.20+$1AZ1184BB9;>?BB,=VTNSNNTF**6IIIJJJJMMNQNIICD4%)1/0))>EZ114;:><8;>@B8,KVTNNQR,',CJIIIJJJJMMMJJGC>%%1/200?EZ126-$")<8<?BB--KVTMQL,$(LJIIIJJJJJJJJGCE*%+2020<AEZ13,""$?8;>?B@-,EVLGSRFCIIIIJJJIJJJJGGK4%&10/05@EZ16$$>?9<>?B@-(APPLHNMJJJIJJJJIJJGLK4%%./0/0?AZ18--><:<>?BB4'4EPPLGHJJMMJJJJIGFK-%%.1020:@EZ196-($+<>?B@)%'-AKPFCCGGGGGHGFE-%&112222?EZ21-$");;??@@:+&%*=EKKFFFFFCPE*%&312220<AZ23-%*78?<:>?@<.&%',-4==AEKA*%&312222>@EZ24K=88,%&;<<?@@3&$$$$$%%'(%)312222?BEZ26KBB4%'2;;<<<?:..+))&&&$)322222?BEZ29BB@@<758;;;<::::331..122225@BEZ31KBBBB?85799;;;;;;::322227@AEZ34KKBBB?<755555778755228@AEZ38KBBB?::3335555552;@AEZ41KKB@@@??<<::31:BAEZ45BBBBBBBBA@@@EEZ54BBBBZ99Z99Z99Z99Z43]]},
{"grand_seal","초대 광부의 대인장","f5eadadfd4bdffff08e9d3b1e2c9a1ddc89ee3c499d5c7a9dcbd92dbb385c2b292dfac6fd4ac72c6a976b3a957d59f5ed49953c2a16cc59d58d3964ed08d47c1904ab49e6fb5985eb48f4da09378aa8b4bbf833caf843da98239c47e43b57228a96c2f9d8150a27d359d7635976c329c6814975f19807e697f7f007c6c4c83581e4e6a974d597635507c56463931415e2543731c4684193b6f122c56e700000000ff000000",[[Z99!!!))))Z54#####%))&&*Z47/*&****'&%%%%*Z46556555.&&%%%%%(/Z43C555655+''%%%%%%%*Z41;:555552*'''&%""""%+Z40C@555251''''''&%"(--Z39;C@55555.'''''''&*2--.Z38CC,+..12.''''''')#.21-.Z37:/)))))*''''''''###161-Z369./))))/.#%&'''')###)2611Z35/./)))3A%%%%%''')####)659Z35/./))4G+#%%%#%&&######*18Z35/.,)7G6#%%#%%%&+++++..+,Z37/,@GA&%'(&((+26555555,,Z37//6=1((*+(*-55521212/),Z373162'*%*(+1555552123,),Z368/33..&*2++112556651,,),Z358/3,,,/1@@))***++..2/,,,,Z35<>7((*)*+*)#)***+37><::>Z35C:=1&((*&"#..*,3>AAA>::Z37<:F8(((*+%"*2//9:>>A7:Z39NUQN;*+..*,/,,///9:>Z39QQUUTUI/.4>//9398Z30>7Z11QQUUTOM;:7::899Z27FFFFBA==7Z08MMMOORM,OQ>??8Z19HHHHHHHFFFFFHF1=GA==77::4/MMMMMMM,MUUFD>;Z18HGHHHHHHLHHHGG?.+1=AA==51143;MMMMMMTUQKECZ19GGGGGGGGHGD?>>>?:-+-=AAA=741..,MMMMSQNCZ21>???????>>>>>>>A=21-+-7AAA==43.&MMMMQZ2234D???AAAAAAAGGGA6=621.+-7AGGGA>+&MMMZ2297>D??GGGGGGGGG>:3-1==622.+-6=AGGGA=IIZ237=D??>>777=7439CPK3-16=62121--2=AGGAAZ24????<8KKKKKKPUUUUQK3-16=6=6721--1=BGEZ23>:<D?9PUUUUUTSSSORUQK9-1=A==667411GHFZ23:4:>D:COSSSSSSOONNORUQK91126====?DGHGEZ23:=?D?9NSSSSSRTRONNNORUUPK9.12AG?>G4>HZ24D?<D:CRSSSSRQUUTRORRRRRQQPK8?LA>E43?Z25::DD9NSSOKK7DPQUUTRTTROOSUP4HG>>GD/4Z24:7?E:CRSN:3/.1>LPUUUROOSOSU9ALA>BH::Z25:7DD9NSSONC77947>FPUONOSSUK4HG>>HG7<Z25??D<9OSSQ:18888/+1KUONOSSU9GLA>BH33Z27<D:ISO9>4+39<99/CUTOOSSUK7LG??H:4?Z2697?9NN8<>CICD>:<FPUUROSTP9GLD>GH:DZ27:7>CI88KRTI8?C89DPUTRSSUC>LG>EL9<Z28?D:98CQSN9;9?C89LPUTSSUP9LG>DH/:Z30D:8FRRC8KR;<?8>LUTRSTP9HL??D9>Z31>4CRN99QTO;9:8DPUNOSUCBLD>HE<Z32><9C9ITSSSI98<PURNSUC>LE?<9;Z34?99NTSSSSI8<LUUOSUC<LD?3:CZ35D:IOSSSSSN8:DQSTP9EL??>>FZ36E>9IOSSSSN8COTPC8FH:9DCZ39?:<IOSSSORTPE8EFE<:FZ41E?:9IORQPKC8CFEEDFZ44E?:CKC989CFEE?EKZ46E?99CEFFD??EKZ49FEDD?DDDZ54EEEZ86]]}}}
local pets={{{"pet0","고양이","fffffffbffffeaeef4dce1e7d8dde5d3d9e0cfd4daccd2dacccfd5cacfd5c8cfd7c8cdd4c7ccd2c7cbd1c6cad0c5cad0c5c9cfc5c8cec4c9cfc4c8cfc4c8cec3c8cfc4c7cdc3c7cdd8a2aec0c8d0c1c6ccbfc4ccbcc2cbbabac0afbac5acadb38ab4bf9ea6b299a3b29a9da6919aa6979197898e9a828baa818a9882888f7f7f7f7d859275828f777c877079856d737d735f78595a655151594a4a5128232d0005c5000000",[[Z99Z99Z99Z23JMZ57CDJOZ56;FMOZ17HFOZ35$%DJNZ16@AMMZ34&'&@HMPZ15&@HJNZ33(:/;FNPZ14%#.DMMZ32(::?)CJPQPOPOZ09&3&@FMNZ30)8GGG?AMQQOONNNOOPPPPQC/:8)DJJOZ29*GGGGEEMNNNOPPPQPQPPPP>?::*>FMMZ28(:GC,>>>==>>@@@ACDFFHJJCGGG?)CHMNZ26'(GLA.>>>>>>=;;;;1111;=>AACL:8;DJJOZ25%8EO@->>>>>>>>>>>>>>>>>=1,@KGA(@FMMZ27HH-%'(),,1;;;=>>>>>==;,@DDLG?)CHJNZ17HZ08KE%%%%%%%%%%%&&''())))@CDCHG?%,DHMZ16F@@FZ05KH-%(()*)(((''&&%%%%%$)CCDDDMMFCDHZ17F@@FZ05JC%()*-----+-++*+**)('%@CCDCFQQQQP!!!#""Z11D@CZ05KH('*-/1101////.....-*)&,CCDDCJPPPNQ!)>C'"Z10C@DZ04HH@%*-2697654422212210.+(&@CCDCDOPPQO>FPPQ)"Z08H@@FZ04KF'(+.+++.7766646477996/+',CCCDCHPPQFDNJINM$Z08FCCF!!!HH>&+-9EKKA4966666790-+-1-)&@CCDCDOPPCFNJIIP)Z08FCDJ!!!JD%(--?EEGL?29746676?GKE9/-')CCCDCHPOCJMJJIP>Z08DDDF!!HH,'*.4914/<=<976699<EGGLE-/*%@CCDDDPNCJMJJJO;Z08JCCCJHHA%*-0<=411<=<996679<71.7>70-'(CCDEDJN@FMJJJM,Z08MDDDJKF''+/9<9FQK?6=99799<=<01<<<4.*%>CDDFFO@CJJJNC&Z09HDHMK?%*-49=SVVVUA2<9999=1?KKA7=90-''CCDFFMD>DHJF,Z10MFJME&(+/90RVSQSVU?8<99=.EVVVVH1=4.*%>DDFFHM@>AA>)Z10MJMJ7&*-26>K?019ATK+=9</CVURSVVG0<1-('CDEFFMM@>@EZ12OKC%(*/6<>9>>>>2=?9<<=.EH<99?RU=<6/*&>DDFFFPHHMPMZ11PO'&)+/7=::::?==<.==7<=4.=>><;A>990-(&ADFFFM@DPMNZ12Q?%)+0;?:::::=8>A-+>212><==?:??=92.*&;DEFHM'CQPSZ12SK%)+/5<?:::?<<1QOGRK?G?8<?::::?;8/-('CFFHH%MSUZ14UA%-.26;<=;;<<1?SRASUH5<;?:::::;80-+';DEKD&SUTZ14%A((-/689<9999<1+..=?/999;=?:?=960..(@HHE@@SUZ14%"'A'-.2579899679<<<90<99999;;<9720/*.HK%"#$(Z14=""#?.(-/24697667797999976799989950..(AO?"#"""'Z13=#"#(A&+-0266566666676966667779742.-(<HK3"####%Z13A$#$%E*(+.12664666666666666666764/-*'CHO?##"""0Z14?$%%GE%*-/2656666654465766656640-*&>HHKH($##%AZ15AAC!S''+.046456566566666666661/+('EHHHQQA??GZ21E%*-/14666666666465566450-*%?GGHHTN.QZ23S)'+-0465565565666666442.+'(EFHGQU@)Z25G%)+.15556564656666642/-)%AFFGHUT'AZ26/&+-/2224435566566641.+&/EFGFQUQ$FZ26H$(*-.//001011214220.+(&CFFFKUUJ$NZ27<%***+---.....////.+*%>FEFFSUU,%Z28K$%''()***+--+---+*)''EEFEOUUT@,Z29A**('&%%%%%%&&'''((%@FEEFTTU!@,Z29TSSRQQLKGECA?=.('&$&EEFEQTT!!),Z31TTTTTUUUUTTSSSRQLKECEFTTZ48TTTTTTSKEQZ99Z99Z99Z22]],1,5},
{"pet1","강아지","fffffffffff6f4f5f0e9e3d5e0dcd0e1dcbcdad5c9d6d1c4d2cec2d0cbc0cfcabecec9bdcdc8bdccc7bbc3cbc8cac6bbc9c5bac9c4b8c8c3b8c6c3b7c7c2b7c6c2b6c5c1b6c5c0b4c4bfb4c3beb3bdbfb7c6b9afc0baafbcb8adafb1b0afaa9cd3989ca9a499a6a197a19d949f9a919d978e97979496938c91908c8f8a8284888b87827b7f7f7f867b7e757e88817d757d796e77736d745955565150332d33000101000000",[[Z99Z99Z99Z99Z99Z05QQRRRRRRRZ49SRRSRRRQQQQQRRRRRRRRRRRRZ35?ADGIKKMQRRRSSSSSSRRQQQMKJMZ26FIIJKMI(-//1246;>??ACDFIKKMMQMMMQQZ25I?ACDEMD*9:;;;::97442111//12./IRSSRRZ23MCDFGIKRC+79:;:;;::;;;;;;;:7/*>CRMMQQMQZ21EFIKKMSQ?%(()*+,/245799:::82*?CCKECDDCCFMZ18FFIKKMRRJ(%&&&&&%&%&&&&(())*)>CCDJKECAA?DKMZ16GCIKKMQSQ?&**+++**)))(((&&&%%&ACDEIQMKIGDDIKSZ15EEIKMMSRG&)+,-.....-,-,,,,+*)&;CDEFMQKKKIEFMC$""Z12FEKKMRSM4(+,/2222111//////.,+((ADEFIRMKKKKJA0@@%"Z11FFKMQSQC&*,14463333322222221-+&;DDFGMRMMMQJ0LPPS%"Z10FFKMRSK*(+/,./.34333343346641-)(ADEFIRQMMR@HPLLPH$Z10FGKQSQA&+.1AOOG:444333342-.,//,&6DDFGMSQRM@LLLLLP&Z10FGKSRI(),/9DACOA15333343?IOJ?/.)(ADEFIRRSJ@LLLLLP0Z10FFQSM>&+.36121/765433442AFDKJ2/,(2DDFGMSSH@LLLLLP(Z11KRQE&*-11:;89;:754434473///:72.*(ADEGIRSH@LLLLLH&Z09FIQQK/(,/8?3:AA86:6554468;::;:96/-(.DDFGKTN0@LLLP<%Z08I?EQMA&*..?USUVVUA294446971>?:43/4.*&?DEGISS<0DHL@0Z09KCKMJ)(+/6/SWVVVVVD374672;SUVUGCF32-(+CDFGKTL00@@0Z10KEMM?&+-273IKAAAKUT37563?UVVVVVVJ24/*&?DEGIQUN<0<@Z10MJMF&(+/37<:9<:6/8?97671ASGACJUVA451-(*CDFIISTHLMSZ10MIS>&*+/38BBBBA;>;7:99997-/5625A?673.+&?DFIIIN0HQMZ11KQI%*+/39BBBBB?;>>>>;;;;>;;;?BB?;64/-()CEGIKJ$LSTZ11MKS1(,/35=BBB=>>>>????>>>>;=BBBBB841.+&?FGGM@&UUZ12MKTK&,.1458;<>??ACCDDCA@??>>BBBBB842/-)*CFIR0<UUZ13Q?A:(./269:>>?EA?>33>AED@?>;===:642//*;KKA@0LUZ14/#%A)+.148;;@I>$##""##$,CA?>:8565311.*FQ*""$%IZ14$##3?(./27;;I>###""""""#&A@>;96442/1)?MC#""""%Z14%#$%C)*.16;:K9#$#"""""""#(C>;8642/.*,GMA$#""#%Z14)$%%A?(-/3::GD%%$#####"##-D>;7531.+(AKMG%$###*Z14A%%&DQ&*-27;>AC6&$$$$$#$+EA;:742/,(-IJKQ>%%$%AZ15EAC!!A&,/4:>?AKIA===9=GKA?;9531-*&AIKKRUEA?GZ21R&),16:>>?DFIKIGIF?>>:741.,(6IIKJTU0HZ24A&,.27:>>>>?????>>>;7521,)(DIIIQVP$LZ24S&),137:;;>>>>>>;;:7631.+&>IIIIUVH$SZ25A%+-/24779::::9876442/,()EGIGSUU00Z26S((+,./1223344443232/,*&AIGIKUUU$@Z27E%*+,-.-.././//////,+(-GGIGSUU@"LZ27T(%(())*+++,-----,++)&AGIGMUUUH$JZ28K99-))(&&&&&&&((())&9GGIFTUU!H0Z29UUUTTSSRMKGEA?;3*)&&CGGEQUU!!@0Z32UUUUUUUUUUUUTTTSRICDEUUZ49UUUUUURFMZ99Z99Z99Z99Z99Z05]],2,5},
{"pet2","돼지","fffffff6ffffe1e8f2d3d1dbc7cedac3cad7dac2c6bec4cebbc3d0babfcbb8bfcbb7bdc9b6bcc8b4bdcbb5bbc7b4bac6b3b9c4b2b8c3b1b7c3b1b5c0afb9c7b0b6c1afb5c0aeb4c09cc0ccc9acafacb1bcaaaebca6afbca4acb8a0a8b5dc949bbc969aa19397929cac8e97a88f8e968a96a78791a2848d9b82879982838e807e807782917379856a76866771825d71806468765d54644c4d564243522c28350000c0000000",[[Z99Z99Z99Z99Z38JMNZ56?@MMOZ55%6HMMO!PPPPPPZ19OZ27'+>IPRRPPPOOOOPPPPPPPPPPPZ05GMOZ26&(B5@JMMMOOPPQRRRRRQPPPPOOOPQN/@MOPZ25);BC@*6669>>@@DEGHJMMOOPPQPPM0%9MOPZ250BBL@/99999976666666699>>>DM<;5*HOPZ24&(BCN>6999999><>>>>><9996/*@KBB;*DNOZ24&+?MM/'*//666999999999996/@EILBB+>MOPZ26NH%%&&&&&&&&''***////*>EEGNCB5/IOPZ25MK0&**)*)))'''&&&&&&&%/DDGGINC<&DMPZ25MD&*+,...------,,++*)&'DEGHGMRPJMPZ05"Z19NK*',.1222111110000.-,+&9EEGGGORRRPP!!$%)$"Z16KM@&,.24743333332222210-)'DEGGEIPPPPP!%>NPP$"Z15NI'*-1...374433434447730-'6GEGGDNPPPRH?MMINJ$Z14MM9'-27DKF?4744444443.-130*'DEGGDHPPPR@DMIHHO&Z14MG'+0-@KFLL<44444444?FF@12.'6EEGEDMPQP@IMIIHO,Z13MK/'.3D?-23=<77444449FKLRD21+'@EEGEHPQP?HMIIHN*Z12KMD&-+DVUK?89984444778933<<-20'/EEGGEMRN?HMIIIN'Z09;(BNJ))-1=RVVUJ<49774478<978?KP<0+&@EEGGHPP>@JJIMD%Z09;;KN?&,0473DSVVTH98777872?FSVVU?10'/EEGHGMRD/DIJI'$Z08B;LOH'*-279<17NVVVD48787?PUVVTK?840+&@EGHHIRM*6?D/&Z09BBLM2',.389@NUVVTN=99891EVVVK32<972.'*EEGHHMRI,**'Z10;CND&*,074DVVURE<7<<<<9<<HTVVSD79930+&@GGHIIPREEIZ11;BN*'+-178BRLB<<????=====9<JUVVR=841.)*DGHIIMR9HNPZ10C;L1'+.27;AAAAB????@@@?????9>LUVD4820+&>GHIIJO$DRSZ11CCF&+-249;AAA@?@EFFFFFHD@??BAAAA?731-)*EHIIME$PUZ13CS='.1379<=??DKBB;;;BBCE@?BAAAA;9320,'>GHIO6&TZ15CE',.2489<=DLB(((((((;CE@?=;;<97420.)?KMFI*DUZ14%#0?'01279<<KC;;((((((((CD?>99977311+1KN&##%EZ145#$$@*+0238<9KL;;;((;((((BF?=98773210*DN<#"""#+Z135$$$2?'-02799ELBBB(;BB;(;BF><9774210*9KN)#"""#'Z13@$$$&E)+-149<=DLCB;;BB;;BLE=<97331.+)EKN9$###$1Z145$%&K@&.0379=>DLLLCCCCLLE?=974420-'<KKNF%$$$%@Z14K@?D!P&*-148<==@FKLLLKF@==987421-))HKKKRN?5<FZ21D&,.2499===>????===997432.,&?JJKKTT7IZ23R&*-03789<<======<9974321-)*HIKJRVM$JZ24D&,.1347899999998847421.+&@IJJMUU>%Z25R'),0133477777777443320-'1IIJISUT%9Z26F&+,01122223333333321-*'EIJINUUP#EZ26S)'+,-..000011111110-,&<IIJISUU*$OZ27F%')*+,,-........-,+''HIJIPUU!/&Z28S3&'&&&&&&&''')*+++*&@IIIJTTU!?'Z29TRRRNLKFED?<0*)'&&%'HIIHRUU!O%&Z30TTTUUUUUTTTSSRRPNKJEHHJUU!!!*Z42TTTTUUUTRKERZ99Z99Z99Z99Z44]],3,5},
{"pet3","토끼","ffffffecfbffd7dde6c1c6cfbcc2cdbdc0c7b9bdc5b5bac3b2b6beb0b3bbaeb2b9aeb1b8adb2baacb0b7acafb6abaeb5aaaeb5aaadb5aaadb4aaacb3a9aeb6a9adb4a9adb3a9acb4a9acb3a2b1b8d6949bb89c9fa8abb2aaa7aaa6aab2a6a5ada2a7b09fa3ac999da592939a888f9b848994828490807f817c84907a7c837377816879816d6a7563677060646e5a5d6a5555574f4e5443414f2a27301500950e0000000000",[[Z99Z40KNZ579)FLLZ54E$%(9KZ12KDJNZ37E%%%%(JPZ09FD*&DLNZ36(%*)%'FPZ09.%%%*EMZ36&*=0'%DOZ09%&(%%*GQZ34'%?<=+%6LPZ07/%*?*%&GQZ34&'===1%(GQZ07*%?<?''FQZ34&'===>%.LRZ07()=<=+%DOZ34&(===>%EPZ08')===5%BNQZ33'(===6'FQZ08'(===?%*KQZ33((===@)JRZ08'(===>%@NZ34)(==E@1LSQPPPPP!!>)===A'GQZ35DIIIDEQSQPPOOOOQH.===B)HQQZ33DDGHIHKNNNOOPPQQRNDE==@+LROZ33C/BBBCB@BBBCDDEFHJJIIIGDNSPOZ31L@>CCCCCCCBBBB@@@@BCCC@EOQRPOZ31K@6BBCCCCCBBBBBCCCCCB/CEKQPPOOZ29LK&%'()**./66@@BBBBBB.BFFFNPPPNNZ27LLC%''''&&%%%%%&'(()))9FFGFJPPPOOZ27LH')**++++****))(('&%%@FFGGFNPOPNOZ25LL@'++,-//-----,,,,,+*((FGGGFJOOPPOZ04"#""Z17LG'*+/12211110000/0/-,*'@GGGGFNPPPOO!!$%DB#"Z15LK*(+/34:::47423443322/,*(EGGGFJOPPPO!$)KLMK#Z14LLE'+--0B8/::7477777>:74/,'@GGGGFLPPPPL)GJFFM)"Z13LK)),-CINNE7:779779:/:8.1-*(EGGGFHOPPQGBJGFFJD#Z12LLC'+-0DDCEH@::77799>ENNH@/-(6GGGGFLPPQFCJGGFJE$Z12LH'*,2>78@70>:::77::BEDEID//*'DGGGGHOPQECJGGFJC#Z11LL2(,0/4B:4>B@:>::::>>287/>:0-(.GGGGGLPQE;GGFFK*#Z11LE'+-/EE>EGE>>@>:::>>@@>>B@@4/*'DGGGGHOQH)DJGGG%Z11LK)),1,LTSUUUQC7@:::>@0BEEB4/71-(+GGGHGLQN&.DFF&$Z10LLD&+-34CUUTTUUTC>>:>@8KTUUSHLD00+'DGGHHJOQE%);&%Z11LJ()+09:CHDCCDKTG/@>@/NUUTUUUSA:1-)*FGGHHLQQE()%Z12K>&*,1>@A?ACB>/>B>>@@:HGDCDHSO1@4/+'CGGHJJORHFJQZ12L%)*-1@?<<<<CBA>/B@0@@//>@@;BD@>:0-))FGHJJLRB&MQZ13-'+-17=<<<<=B5DG*>E/,BB@BA=<=D@:2/+'CHHJKKP%&TZ14L%*,09@?=<=B@:@QRNQOHL>>B<<<<<A750,*)FHHJKJ$GUZ15A'-/4:@@@@>>>1CPH@QRD4>@?<<<<A841-,(CGKLNC$QZ14*%E**-04:>5>:::>4*-:--1>:>@B??@@:200-*GNE)-).TZ13C$$*C(,/27::::9:9:@>:>>>:::>:@@>:8100*DNE$##$DZ14,$$$D+*-027:::45:9:::::987:::::::20/+/IL'##"##+Z13A$$$>D(,-02777777:7:77:7877:77:740-,)ELL($###$*Z13D%$%(I**,/0374774747:474777474741/,)0IKN@$$$$$DZ14D%'5OE&,.03447777777777447777730,*(EKKNL+%%%CZ16EE!RP(),/047774477777744794420-,(>IILKSREEGZ22E%+,02777777474774777772/,*(GIKKNUR$EZ23R()+-0377774477749774440-+'CIIKKSUG#JZ24G%*,017777774777777742/,)*HHKIPTT($Z25R*(+,00232344474474420,*'DIIIKTUR$;Z26I%*+,//0000001121110-+(-HHKHRTUD#GZ27+'++,,,,------////,+*'EIIHLTTT$$Z28K$%&'())**+++,,-,++*&@IHIHSTT!;%Z29HEDC>+))'%%%%&'''('(GHIHNTT!M%%Z29TTTSSRRQPNLIHGED>-'CHHHHSTT!J%Z35TTTTTTTTTTTSRRPHFEOTZ52STTSNHZ99Z43]],1,5},
{"pet4","소","fffffffdfffff0f0f4e7e2e7e9e0dbe6d8dcd9d6dbd6d3d7d4d0d6e4cbccd2ced4d1cdd3cfcdd2cfcbd1cdcad0cdc9ceccc8cdcbc7cdcac7cdc9c5cbc7c4cac6c3cab1cecacbc0c5c2bfc4bdbcc1c0b5bcc6a8abb3afb5aaaebdabaaaaa8a5b1a6a2ada09fabb9949b9b959e94929d8f8991848d9c8184988783897f7f7f7a828d7f7b867978857a747d72707d69646c6e4e5a545561514b533b364218121d0002a1000000",[[Z99Z99Z99Z17$$Z58%"Z58)#%Z27%Z292$$)Z25$$Z29;$%$:Z23%"&Z29>(&((>Z21&$$9Z309(1)>ONNNNMMMNZ11(%%%<Z25NIG!G@>GJOPONNMMMMMMMNNNNNNMN>)&)(@Z23FA>ABCIG>ACCEFGIJMMNNPPPPONNMMJ:,)62EZ22G++++9BFF(,--/0047:;;>AACEFFGJMJJ::<@Z23J+++++DOA)667777765430000///0,.FPF@JMLHFGZ19PGD=DDOO>*456777777777777765/);AMQPE=<<?;?FZ19QPPQPJ:$%(((*,-00456777660);A?FQD++&&+<;;FZ22JE%%%%%%%%%%%%%%%(((((:AAABQK=++++D??GZ21GG7%))***))((((''%%%%$%?AABAGSQGDDEECJPZ21JC%(*,-..--,,,,,,,,*)(%7AABCCNSSQQQPQ!!!#"Z17JG.',-/1110/0//////..,*((?ABCBFOPPPP!!!((?;#"Z15E?:3.1334221111111110/-*%7AABBAMONNMM!.8LPPH$Z14C?CCC;,10.23222222223420-((?ABBAENNNNO!;HLHHP7"Z12G?CFFF>BMOE6232212240..,//,%4AABBAINNNPF?IIHHLC#Z12GCEFFFCB@BG>05222242;GMG;/.((?AABACMNNPFCLHHHIH%Z11GFCFFFFC5520654333354@CBGF2/-'0AAAA?GNNPFCLHHHLC%Z11GECFFFFF<<<<;75422451//22772/)%?AABACMNPC?IHHHL?$Z10GF/>GFMUUTUUUUF053347CE>;:2020-'/AAABAGNPF?FIHIL7Z10GG>%*>CCPTVVVVQ>55552<UUUTQOF<2/)%?AABACMOM;?FHH?)Z10GF((-/55*OVVVVM0755457>TVVVVVO.2-'*AABCAGNPC8???0Z10FG:%*-25:4MVQEUQ2:65565>UVVVUE<52.)%;AABBCNOPC780Z11GB%(*/257:@UO(TE6:77776>UUJTU;663/-(*AABCBGNPGFFZ12Q,%)*/25=DDDRQE:;;::::;7QU%JS7:641.*%;ABCCCMP??NZ13B$),/16==DDD;;<;<<;;;;;<PSOD=<742/,((ABCECGP*;TZ13O,(,/149===>>BCEEEEECB><:<DDD==620-*%;CCCCFI$LZ13ING%,.0357;;>FE=99++9=@EB>>=D===630/-()?CFFOA%QZ13J:>5(-/157:@JD+''&&&&&&+=E>;<<96320//(7FG>1E7?Z13M0"$>(*.1476JE+++'&&&&&$$&<B>:76531//,*EJ("""(LZ12HA$#"3:(-/375KG++++'&&&&$$$'=@::6520//(<J>"##"#)Z12GC%"#%@(*.165GO<<9++++''&&&+DB:7531/.).EJ>"#"##$Z12NF)#$$>;'-/47:EGD=99+++++++=G@:752/-*(>FJC$""""*Z13QE%%%BJ%)-15::BKJED======EJC;:631.,(/EFGJ:$$$%>Z15C>@!!<%-/36::>EJJJJJJGKJ>::752/,)%AEFFKSF>@EZ21O%(-056:::;>@BB@>>;::6531-*%6EEFFQUN.PZ23>%*.1567:::::::::::6531/,((BEFEMTT;)Z24O%(,/1456677::77765542/-*%;EEEFSTQ%BZ25@%*,/0234555555543220/,()CEEEOTTF$LZ25P%(*,-//000111111110/,)%>EEEGTTS()Z27B%***,------../////,*'/EEEEQTTF$CZ27Q%$%'((()**,,,,-,,**(%AEEEJTS!H%CZ28G::1)((%%%%%%%''(((%7EEEEQTT!H0Z29TSSQQQOOJGEE@>;5*(%%AEEBMTT!!?4Z32SSSTTTTTTTTSSQQOOFABCSTZ50SSTTSOBJZ99Z99Z99Z24]],2,5},
{"pet5","양","fffffffbfffffffff4fbfcfaf0f1ede2e5e4d7dadad1d7dbd0d4d6ccd1d6cacdcec7cacbc4c9cdc2c7c9c1c6c9c2c5c6c0c4c7bfc4c7bec3c6bec2c5bdc2c4bfc1c1bdc1c4bdc1c3d1a8aebbc2c8bcc1c3bbc1c2bcc0c3bac0c3babfc2b9bbbdb6bdc2b5babeb4b5b5abafb1a0aeb49ea4aa999fa595989d8e949a838d9d858a9184878b7f7f8178797e6e747c69696f66576854545c4f4d4f4241471612180000ff000000",[[Z99Z99Z99Z83,'&'(Z54,"""""'E(&"%&(Z42('IG$"###"(-""""""*!(''*Z34*%""-7$%""#%7'"###"&7&""""&Z32E""#"(7&&$""&A'$""""*-""##""'Z31("%"&IMED71(7I,('&$&D'$""""$&EZ27MMO7&&'DFGIJJLLNOMLJIGJND-(&&'-DGG*1Z22M,&'CJ-(GC.33;??BBCDEFGHIJJLLJIMPI&"""(Z21-""""=LHM3;BCCCCCCCC@@??8<;;;;.FPG$%""&EZ20L(&%&ENQJ.4?BBCCBCCCCCCCCCCB@.BEMM$"%DLLKJLZ18QNLOQQOI'()*+,..03;?@@BBBB?.BGGGP7&,*''3FFLZ22OL?')))((((((((())*+++;GGHGMNE-""""4FHZ22MH(,.../.---,,++**)(('BGGHHHPPN,&&(HLMZ21ML.*-.000000////////..*+GGHHGLQRSPNQPC+%"Z19MG(-/245555444332220/.-)BHHHHHOPQRRQ+;JK'"Z17MJ++/268>>8856556655542/++GHHHGJPPPQHFOOPP'"Z15MLD).003A42>88868988=>980.)BHHHHHNPPPFKMKKPG#Z15MI),/0ENOOE6>998<8>80<4/4/,+FGHHGJPQMFLKKKKK&Z14ML;*/24EEEII@>>88<<<@IOOI<2/);HGHHHNQKFMKKKKK'Z14MH)-/4><<@46@=>989>6DHEHME12,*FHHHHJQJFLKKKKJ'Z13ML.+/28@<>A=@A@><<<>@@6<64@82/*;HHHIIOJCKKKKNF'Z12LME).05@4HRTPE>@>>>>>@@4=>=A>50-)FHHIILMBGKKKL.Z13MJ+,/3@2LVVVVUE8@>>>@>ANRQH<@<3/*0HHIJJNBBGJKB)Z12LLC).083GURLJQVTA@@>=>CSVVVUJ4@50-)EHHJJLL;;C;+Z13MI(,/398EG3592GRG4@>@2QUOMPUUG6=3/*.GHIJJOMCCGNZ12NJ.)./4>BADECCC6>C@@@@@ID144DQO1@50-)EHIJJLOHLPOZ13J',-08?:::::D@A>4A@4@@2@CACB?C@@93/+.GHJJLL+LPMPZ12Q**.05?:::::D?5EH,CG//CA@@A:::D?>50-)EIJJMH'OPSZ14I(./4<?::::B@9DSQPRNLL9@B:::::D682/+.HIIMC+STTZ14Q.+025>?BB?>>@2EQHDSRD8@?:::::C>840/+EILP.FUTZ14+*E+.048>>>>>>>=4,26224@>@?AAAB=>542./JNG9.HSZ14A##=A+025<>><9<<<=@@@@@=<<<>=?=>>8532,EOE""%#1Z14*##'E,.0268<<889<<<<><9<9<<>>>>>>532.5LM'"%#"#Z14-&%&DD+/0468<888<899<9888889<9<9640/,GMM(#"""%1Z13D&&'-I+-/2568<88888888889889888640/+@LMN-&%#%&Z15D((DQE)/046<8888888988<888888652/,+HLMOL-'''DZ16HH!!N(,/248888888898888<8888540.)CLLMMSMGGHZ22E(.0458888<88688888888842/,+IJLLQT;FZ24O(,/246888888898888888530.)EJJLLTR'HZ25G(./2585<88689988888840/+.IJLJQUM&MZ25Q)+.034565866888888852/.)GJJJMTUF'QZ26G(-./0233334444555520.*>JJJJRUT+.Z27Q**..///////0000200/.,*HJJJNTUQ&FZ28H&()*++,,-.///////.-(CJJJJSTTP)BZ28RGEEC5,+*(((((()***(+IJJIPTT!N)Z30TTTSSRQQONMJIGEC8-)DIJIJSTT!K+Z34STTTTTTTTTTSSRROHHGQUZ51SSTTRMJZ99Z99Z99Z84]],3,5},
{"pet6","햄스터","fffffff2fcfee3ecf2d8e0e1dad8d5cdd5d7c2cdd4bac6cdc4c0c3b5c1c8b2bdc4aeb9c1acb7beaab4baa7b3baa7b2b8a6b1b7a5b0b6a5afb5a4afb5a4aeb4a4adb3a3aeb5a3adb3a2acb28ac3c59facb2a5abb1a0aab1a5a7acd4909a9ca9b19ca6ad99a1a6939ea6909aa18c949b82919c848c957f8d988180827a8c947a848c747e856f78806a6f775c697258616a5556574e4c5241444a3a3b481d18250000d4000000",[[Z99Z99Z99Z99Z40+)+>Z55)'%$%BZ53?&&*(%)OQPPPPPPPPZ07-)(+>Z30J*&**?BHPQQQPPPPPPPPPPPQD&%$$'CZ29J@@EEFILLLMNNOPPPPQQQQQO*&&*%%-Z30FJ8A<888888<<ABDEFGIKNJ@*&&*%(Z30OL0AAABBAAAAAA<<8888838DF*&?(,Z30OF.<<AAAAAAAAAAAAAAAA<0EL@@C)2MZ28MND()++,--.0038<<<AA<80DIIMO:6MPZ28NL+)++++)))))))))++++-DGIIIPOPQPPZ26NNB)..////....--,,++)))EGIIGKQQPPPZ26NK+-./01111000//////..)0IIIIGNPPPPP!!##$"Z18NM5+/0234443332222221//-+EIIIGKPPPPP!$)DI,"Z17NG+./344665554444444331/+0IIIIGNPPPQL-IMMP+"Z15NM.,/21>B2386655565695631.+DIIIGIPPPQDDLIGKL$Z14MND+/26HOOOC5665566833>8120,.GIIIGNPQO<GKGGGN'Z14NL,-0/2DCCHF58665695CJOOF52.+DIIIIKPQO8IKIIGM)Z13NMA+//MQD3988:9865686CECHJ:21,.GIIKIMQM8IKIIGL(Z13NH+.10RVUPE:>>998689::9901C>2/+DIIKKKPN-EKGGKF%Z12NM0,/26>MUVUOC5:98899>99CLRUO/2,-GIIKKNP08GKIL,$Z12NF)./49>9BNUVUL5:889::HQUVVRF32/+BIIKLLQD)ADG<(Z12NM,,/18>6>FOUVVO3:89:4QVVTNE:9:30-,GIKLLNP-)-+(Z12MNC).03:7HTVVUOE9:989:5OUVTLB>>:61/+AIIKLLPO7-:HZ12OH)-.14>8RVRKB39>98869:2DQVVSL>>930-,GIKLLNQDKOQZ13C(./14<@@@@@B>>9866689>:5FQVVO3>51/+<IKLMMO(EPOZ13N(-/15<@@@@@B:998666699>><?JRJB:63/-,GKLLNK$LRTZ14C)/149<?@@?<:966656668::?@@@@@A641/+AKKKOB%QUZ15O+./269<AA<:99965556669:>?@@@@<641/.-FLNO++TTZ14'.C,0149::>:>>::96888699::AA?><96322-BNM6,)EUZ14,$%C0-038:>BC>>>>::::99::>>:><:98522/.LO+##$$>Z14($$+D,/28:B>2EDB>>>>>>>>>>>B>>>96311-DOH%$###'Z14+%%'E0-14BC'$'4EEDCCBBBBCDCBCA>:520./LOH%$##$(Z144''(CH+194&$&%%'/BBCDEED=,&#)E>:51/+EMNM)%$$%.Z14H/)+FR.->,$&&''&%%%%&&''%%%$#,D930,1LMNOH,(()FZ16HH!!L)0C-%&&&''''&&&&&''&&$"-B0.+FMMMOTHEHJZ21S.-8C*&'&&%%%%%%&&&&&&%'?>0+:LLMMST(BZ24L)0:CECCC??1/,**(''&%'CC1.,HLMLOUO$FZ252,25:BBCCCDEEEEEEECBCC31+CLLMMSUE$NZ25M)/149:::>:>:>>>ABBBA51-.LLMLQUT)'Z27:+/01345689899:::9841/+ELLLMTUR$4Z27N(-./001111112233220/+2LLLLRUUD#FZ28>'))++,--..///000/.-+FLLLNUTUI%8Z28PFHEC>1--+)))))++++)ALLLLSTT!G(Z30TTTSSSRQQOOMLHFD>/-FHLHOUT!!A(Z35STTTTTTTTTTSSROHFHSUZ52SSTRLNZ99Z99Z99Z99Z45]],1,5},
{"pet7","오리","fffffef1fafde1e8f0cfd6ddc6cdd5c3cad2c0c7ceccbeaeb8bec6b6bcc3b5bbc1b4bac1b3b9bfb2b8bfb1b7bdb0b6bcafb6bcafb5bbaeb6bfaeb4baadb3baacb2b8abb1b883c8cee6a85aafaaa6a8aeb6a7acb2a4acb5a3a9b09fa6aec79586989a9e8f98a38b929c898a8d848e9b818b998288907e88957d838d7f7f7f7c7979747d877076816a6d7761687458657155585e4b4b5340414823222c7f007f0000bf000000",[[Z99Z99Z99Z99Z51&Z58$#%'Z48PPPPQQQO(%$$$/Z44OOPQQQQQQQPPNHDNPPPPPPPPNZ3448@@CDFGJMNOPQQRQQQQQQPONNOZ32D*688666646688>?@CCDFIJNNPPOOZ31C-<<>>>>>>>><<<88644/**GPPPPPZ30NC*68<<>>>><>>>>>>><<44CCNPPPOPZ28MM>%&&'((**+-446888<<44CDCIPPPPPZ28NH&(((((''&&&&&&&''''*CDDFCNPPPOPZ26MM6'**+,,++++*****(('&&CDFFDGPPPPPZ26ND&*+-.//..-----,,-,+*'4FFFFDNPPPPP!!!#$#"Z17NJ*(+-0110000000////.-+*'CFFFDGPPPQP!!&>JI$"Z15ON@'+-0//33113111111110.,(4FFFFCMPPQPQ(@MJNN$Z13MONJ(*+./?@505311213133011-*'CFFFDFPPPQM8JIFCN/"Z128JN='+-1DLOO@0311232307?6-/-(-FFFFDMQPQD@JGGFJ@#Z1181OF'*,/6?88B@15221230@KOOD/.*'@FFFFFPQQC@JGGFIC$Z10B'MN/(+.156652253331333??<BD5/-(*FFFGFMQQCCIGGFM>#Z10(BOC'*,/651?@67753333355653051.+'@FFGGGPRC4IGFFM*Z10.(NJ*(+.32?QTTP?3653335707?75730-(*DFGIGMRG4@IIIC&Z10(BO@'+-12?TUUUUS<5633560ESTRB271.+'@FFGIIPO(4@CD(CTZ09DJH(*+/5,OSEBBOUP/6556/MUUUUUB16/-(*DFGIIMRH(*4*?OSZ09MM6'+-035@6465.BN75350@TODDMTT?33.+'>FFIJJPRH6?<0FPTZ08OB&*+.158;;;?<=5086663=?-250=PB050-*(CFGJJMRFFJ0%-IRZ09=%*+.16AAAAA?<==<888877<<<><8<651/,'<FGJJJQ@'P<%%CSZ09L%*+/16AAAAA@=????=======<;AAA?53/-*(CIJJJO&4R.%'MTZ10@&+.038;;;@BB@@@@@@@???==AAAAA810-+(<IIIMJ$JE&%=RZ11K(*-/37<>@KLLLLLKKEEEDCB@;AAA;631/-**DJMNC%M.&%FTZ10$(@(-.168>;::::::AALLLLLLK@><86530//*@NE(%'@E(%*OZ10'#$?,*-158>B:::::::::::::LL@=86521//+/JM%"""$=($@SZ10%$$'@(,/38<B:::::::::::::LL>=8631/.-*BNB$#"""%E@JTZ10&$$%B.*-17<@A::::::::::::RK==7510.-*5JNB$####%Z143%%%@D',/58?;:::::::::::ALB=<651/-*(CJNJ&$$$$,Z157(*DR*(-17<?@AA:::::::AE@=<8510.+(8JJMOE+'%,Z17E!!!E&+.37<?@@@BBBBBC@??=8630/,*(DJKJPTH@EZ22S*(,/37<==????@?===<86510-+'?JJJMST(4Z24H&*-05788<<<<=<<<876310/+(*FHJHPTQ$CZ251(+-03566777776655311/-*'BHHJMTTF#MZ25K&*+-/011133333322110.+(/HHJHRTT*%Z278'*+,-./..////0000/.,*'CHHHNTTQ$6Z27L%**+,,,--------.--+*'<HHHHSTT@#DZ28<%&&&'(((***++,,,+*((DHHHOTT!I%8Z28RHHEB@=5+*('&&&&&&&%@HHHHSTT!C&Z30STTTSSSRRPPOLJEDB=8DFHDPTT!!>&Z37SSTTTTTTTTSSOECHTZ55TRHNZ99Z99Z99Z99Z46]],2,5}},
{{"pet8","개구리","e6f2aacbd799dff243bedc5dc3d093c1ce85b2cb5babb8c7a9bc61a8c250a5be4da1ba4c9fb74a9db5499cb4499bb2499ab34799b1476ed34d98b04798af4797af4797af4697ae4694ae45a0a99497ac4891a85492a94693ab438da3439c9c5a879a48819640b97f5b7f7e327b884d7386396f803a6e7d406a7d386a793a57813564713f61702e5c66354f5d2d5055264c502c455224404a23363b222220220b0000000000",[[Z99Z99Z99Z79-+((+?Z53/%(%%%(GTZ15-Z34C%%%%+%%/PSSSSSSSSSSTO/+%%%(Z32@(.,+1CGNSTTTTTSSSSSSC%%%%%%(Z31C@CCCCCGGGGHJNNOPPQSQ?%%%%(%%-Z30NJ>@@@@@@@@>>>>@@@BCCCC@+%((%+Z30NG>@@@@@@@@@@@@@@@@@@@>CJ(+-(/Z30NG.>>>@@@@@@@@@@@@@@@>BJKG@.+@PZ28NN>(+++++,--.057>>>@@>@HJJNO@CPSZ28NG+,----,,+++++++++++-GJJKHPSSTSSZ26NN5+../0000////...--,++CJJJJKSSSSQZ26NC+./113311111111000/.+1JJKKHOSSSSSZ24NN-,/15665555553333311/.+CJJKJJQSSSQQZ22NNB+/13223665655566677510,/HJJJHNSSSSSZ22NJ+-13>FF@876667566732362/+CJJKJHPSSSQSZ20NN>+025FIIMC396766698@CB831-.HJJJHNSSSSSZ20NG+./>@588>@89776795BFIMI:30+BKJKJHPSSSQSZ18NN0,1.OVM@9:?:9976799>:8>B321--HJJKHNSSSSSZ17NNC+.12IUVUM@8::97799:?:8:@KC01+@JJJJHPSSSSGBCBZ13NJ,-/393@MUVUH?:9778:88@IRVVM/3-,GJJJJNSSTS==*=Z12NN@+/159>92CRVVO2:9998COUVVRG>930+@JJJKJPTQB1==FZ12NH+-/37<?COUVVRC697993RVVR@3:>951.,GJJKKNT<$$%%BZ11NN6+.03::OVVUMC85999799BOVVRG?::730+>KJKNNK%%""$%Z11QC(-.16:1FMD@89>:99779985CRVVRC9951.+GKKNNJ%%%%%%Z12C(-.16:D#&#D@:99977789:>9:GRVO:<730+<KJKNN+%%%%(Z12Q+,/15:ADDDD?99767666899?>DDDDA?630-+CKKNOG+((+CZ13H+/036??<<?9<7665657789:>D#&#D?651.+0HHHJNNCBGKZ13G1,01569::99975656566779:<ADD<:751.,+CGJJPUIF=CZ111%%B,.13589999776766567679<:???:973/.+@JJJJURDEKZ12(%%.>,0136776677777777787999<<<9851/,-GJJJQVQDDZ13(%%(B-.0155:??::9666556567999997530.+CJJJNUUEDDQZ12,%%%@>,01391*1<<>>@@@@?????:998531/+6JHJHTUPEDEPPZ11>%%(>N+.02>'####&''''****.=<<97510-+GJJHNUOPEDEONPZ11C<>NV@+/8*#&''''&##########'>831/+@JJJJTPMODDEONPZ16N+-6'#'''''''''''''''##*?10,-GJJGPUPPQDDEPPSZ17B+/1*#&''''''''''''''#&<0.+CJJJJUTPSMDDMSTZ18O+-2>='#''''''''''''##'.2,0HHJGQVUTUF);;UZ20C+//:@*&#&&&'''''#&*=>2.+CJJHNUUV!!FF);Z21P+,/02?=***''''''*=@80/+>JHJGTVU!!!F;)FZ22C(..005???>>>>=>?811/-,GJJGNUUM));F;);;;OZ19Q++-.///00/00222010/.+@JHJJUUU!)))F;;)))RZ20G(++++++++,,--.....,-GHJGPVU!!)));;;));RZ20TPPONKGGC@>1--++++((CJHHJUUU!!)));;;));Z22TUUUUUUUTTTRQPONKGGGGHGQUU!!!)));))));Z32TTTUUUUUUSNGNUZ05))))))));Z52)))))))MZ52))))));Z55))))Z99Z99Z99Z71]],2,8},
{"pet9","거북이","f1ffe9c7fda3afe9a4acceb285d48283cb8080c77d9cbf9e7cc0797abe7879bc7679bb7678ba7556cd6076b97476b87476b77476b77374b77376b67375b67375b67275b57272b571a0abb379b16f73b1706fb2706dad6e6ba96bb88a797b8977679f6762986562825e55935a528959518757528253337e4649734b3f704a3b65443461403a5c41305b3c59545142454235483a2d4935263f2c1e2224003a15000017000000",[[Z99Z99Z99Z31$$$$Z54$######$Z51)##""""##)Z44MMMMOB$########$;Z41OOOOOOO*$########$*OMMMMZ35BEFHJKKLJD;))))));DLMMMLKKLZ32E(49===>?BCEEEGHJJLLLLMLKLMLZ32E4>>?????>>>>======9==>JMMMMMZ30JC4>>???????????????>=0BFLMMMMMZ29JC'*+,049==>>>?????>=4CFEJMMMMMSZ27JH(&''''''''''((*++000BFFFFLMMMMOSRZ24JJB&**++++***(((''''&&(EFFGEJMMMMONRSZ23JH((*+-.----,,,,,,++**'?FFGFFLMMMMNJNRZ21JJ='+,.132101000.....,+(*FFGGFHMMMMOKJRSZ20JE'*,05686333333333310-+'?GFGFFLMMMMOLNTZ19JJ.(,..04037653543368851-**EFGGFHMMMMONNSZ18HJC'+.1BDDD<76576768400000,'>GFGGFKMMMMONRSZ17JH((-0<BBCDB38666687<DDD>1.*(EFGGFHMMMMONNTZ15OKJ?',.8<9944<<8877688BCCDD71-(>GFGGEKMMMMONSTZ13OKJG'*-00<>????<88778810494<<6.*(EGFGFGMMMMORRRZ13SKJ9',-?QRRRRRTH0<778<CCB><7371-(=FFGGFKOMMOJAD;Z13JE'+-.?LQUUUUQB8<888>RUTRNJF?70*(CGGGFGMMOSD;;*;Z11JH+(+08<,HUUUUJ3<8888<BRUUUUUJ03-(4FFGGFKOM-&'*BJZ10HJB'+,18<8HUP:QN7<888<<?TUUURHB860+(CGGHHHOB$##$&HZ10JF'(+.38=>BUA"PH7<888<8BUUAPUB8<81-(0FGHHHK'$###$-Z10S<&*+.59@@@@PNF<88<78<<7LU":S>><83-+'CGGHHJ+$$$$$(Z11D&*+.39@@@@@>7<B<+><07<>JNPA@;>850,(+FGGHKB&$$$&BZ12+',.39;@@@;=<0DNHJLCDC84;@@@@@=51-+'BGGGHJB('*CJZ12H&+-159====8881HN?HRJ<<<<@@@@@=51.+((CEEFJTJDCBHZ10G&><(-01588887887,,10<37889=;;;=871-+'+EFHHOTDDDBZ11-$$B*+-1277676778888868888889=98630,*'CHHHJTR@@PZ12&$$(>(-.13676755667778676767888731-+'>HGHHSUQ@@Z13&$$&B**-.136533666667753366667563.,*(EGHGKTTP@@Z13($$&??',.033343355566356336763630-+'?HGGHTSLD@@LZ12B&&&BJ'*,.1335333336633666735531.,(,FGHFNTJJD@DJLZ12CBB!!B',-0334363363333535336610,+'CHGGHTOKL@@POOZ17L'*,.13333333334333333630.,'8GGHFOTTSS@@PZ20C&+-03335533666353333310,*(EHHFJTTT!::AAZ20N((,.023363336335333331-+'?HGHGSTT!!A::AZ21C&+,.0133333333335441.,(*FGHFLTT!!!AA%AZ21N((+,...0001111113310,+'BHGGHTTR:AAAA:DZ22F&*++,,------......,+(.GGHFNTT!%%:DA:::AQZ19R(&'((**++++-,-,-,++*'CHGGJTTU!:::AA::%:Z21H<<.*(''&''&''((((('<GGHFSTT!!::::A::%AZ22SSRNNLKJHFECB>5*('&CGGEJTT!!!:::::::%AZ24SSSTTTTTTTSSRONLKHEEESTZ04::::::::AZ36SSSTTSLFJZ06%%:::::%AZ52%%:::%:Z54"%%"%DZ55%%%Z99Z99Z99Z12]],3,8},
{"pet10","여우","f7fffbcef7d2b1f4cca6dfbba8c8ba83dcac81d2a37ecda07bc79b79c59979c29777c29732e57e76c19675c09575bf9475be9373be9375bc9374bd9374bc9273bc9273bb9170bb91a6aaacd78a768fa39873b78f7b927b6eb78e6bb38c69b08a6a9e7b5ea6825994764e9179518c70488e774f8a6f50806640816e177e685874623674635f59543b62544a463e316a5b2f65562d62532a4c3f1d2c2c0038370000ff000000",[[Z99Z99!!MQZ57JMQZ56JGMMRZ20MQZ33GGJMQZ19JJQZ32JGGJMQRZ17JGMQQZ31J4GJJQQZ17GGJMQZ30MD#=MJMQRZ15JGGJMQRZ29M)#%JJJQRSSRZ12M,DJJMQZ28MD%%%BMJMSSRQRRRSRRRRRRSME#)MJMQRZ27M*%&=BQMRSSSSSSSSSSRRRRMM*$%HJJMQRZ25MD%&ACCCCCCCCDEEHJJMMQRSSI&&$4MJMQRZ24JJ&%<F9AAAA@@??9999?@@ACCEBB<%%JJJMQRZ23JE&<ID9AAAAAAAAAAAAAAA@@@93CI<%AMJMQRZ22JJMQSMC)399?@@@AAAAAAAAA@@9CGJB&&JJJMQRZ25MI*'''(((())*+-0399??3AGGGI<%=JJMQQZ25JC'*****)))((((((((('/EEGGHRIFJGJMMZ13%#Z09MH))*+,----,--++++**)((CEGGGJTSQMJJMZ12$""#Z07IJ@(+,011111000/////,++(9GGGHGQSSSSRZ13$"""$Z06MF(*,0567555222322211/,*(CGGGGGRSSSRZ13$#"#$Z05IJ3),////285755555566650-)9GEGGEMSSSQRZ12#####%Z04JD(+-1ABBA36555566660/02/+(CGGGEGQRRRQZ11&$####%!!!IH*)-/=DDLLA365556678BBA32-)3GEGGEJRRRQRZ10(%#$%#%?!IJA(+/38700==76566665BLLLB00+(CGGGEGQRRRQZ10''#$%%,+CMF)*,18=====888775778=30=A71/)-EEGGEJRRRRRZ08&%%#%(()@HM?(,03337?83=88767688====7860,(CGEGEEQRRSRQ>>>>Z04,'%'))(DMD(*//BODLOOF?8877788=3333=832/)+EEGGEJSRRSO>>>>Z04A@*')*=IJ+),06?OUUUUUO?8877873DOOIA@A51,(CGGGGGQRSM@=B>LZ0481=')+DMC(+-281LOIFIOUL/8788?OUUUUTOH15/**EEGGGJSQ'$$$(LZ059A)'@IH))+058?@99337BD78880BTOILOUUA870,(AGGGHGSC$$$$$*Z05=??'=I@(*+069<:;<A??75====8?81118CHA882/*)EGGHGMC$$$$$(Z0587A)(HA'*,07=;;;;;A=@@@@???????@@==@?850,(@GGGHJD'%$$%,Z06?A=(AI(*+159<;;;<A@@AAAAA@@@@?=;;;;=941-*)EGGGJM@'''*IZ06=AC)*OD(-/27??=@A@ACDDDBBCCA@@=;;;;<?42-+(9EEEEJTIBBILZ07CCCHHD**/158=?@CDDBBBBBBDBDCA@=<:<=862-+(*DDFFOUNL>>LZ07HJSC$(A),037=?AB<%##$$%%%&<BBA@??98851,*(CFHHITT;;NLZ09SM%$%=/*-168@=###########$%<B@==8862/,(9FFHFTUT;;NZ11I%$$(A),/48=A*##$$$$$$###&BA?=88651-*)DFHFMUUN;;Z12I'%%'B0*-17=?C,#########<IC@?=8652/+(AFFFHTTV;;;Z13='''BF(,/38=?C,%%%$$#$>IA@?=87520-)*FFHDOUT!;;;Z14A=A!T*),17=??ACCCAA=BDA@@=88621/+(CHFFITTT!;;;Z19F'+-17=??@@AAAAA@@?=88752/,)3FFHDSUT!!;;NZ20,(,0278=????????==887521-*(DFFFIUTT!<;;>Z20H'+-057888=====88876552/+(@FFHFTUT!!<::<Z218(,/136677788777666520,*)DFHFMUT!!!L>&LZ21I'*+-0122225353523521-+(AHFFHTUT!!>L<&LZ22?(++,-///0000111110-,)+FFHFOUU<&:<L<:><LZ20I'(**++,-/-/--//,,-+*(CFFFITTU!&&:L<:&&<Z21A'(((((((()))**+++*(3FFHDSUT!!&::<><:&>Z21TOOOIIFDBA?4**)(('''DFFDITT!!!&::::::&>Z22TTTTTTTTTTTOOOOIIFDDDFDTUZ04&::::::&LZ32TTTTTTTTTOIDMUZ05&::::::&LZ52&::::&:Z53##&&&#LZ55#&#:Z99Z86]],1,8},
{"pet11","다람쥐","e6f0c2cae077b4c591a1bc7c9eaab193b06a90af6890ac638ba76274b45b86a45f85a35f85a25f84a15e83a05d81a05c839f5c829f5c829e5d829e5b819f5c819e5d819e5c819e5b7d9e59b6896a82995e809d5b809a5a7f9b5b7f80587d99587b9558799257798962748d526f86546c7e57637a4d62774a5378405f73525d72445567464d5d3f5a554846553a4152373e4f3541453238412e2e3625202122001d00000000",[[Z99Z99Z99Z75MZ09MMZ45NMKGMZ07MHGHNZ40#$KKGGGKNZ05'"$FKMRZ13RMKMPZ20<%DKKGKKMPZ05#""%MMRRRQQQQQQQ!!!N**GGMZ20$GKKKKMMRZ06$$#%PTTRRRRRQQQQQQT'""'KKPZ18)#*M<GNMRZ07CEEFHIILMMNNPPQRRTR$""#HLNZ18$$$D%<NPRZ07CBCCBA>????BBCEFFHIB'$#KMPRZ16'#$##$#%)Z07M?ACCCCCCCCCCBBBBAAACCHCMNRQZ16%$$##$#$%Z06ML74?ABBCCCCCCCCCCCCB7FHMRTTPQZ15$$$####%%Z06NH''''(((**,..47???A7FIIHPRQRPZ14'#%##$##%%Z05MM.'***)))(((''''''''BHHIHLQQQQQZ13%$%##$##%%Z05NF'**,-.---,,,,,***)'*HHIIHNQQQPPZ11B$$$##$##%%Z04ML*),./00////////..-,*'EIIIHKQQQQQZ11'%%$#$%$#%%'!!LME(,-244833333000000/-)*HIIIHNQQQPPZ10$%%$#$%%%./A!!ML(*-//0/3433334446883/,(CIIIHKQQQQQZ10L'$##%'(':==!ML?(-.?GKGA683333381//-0.**HIIIHMQQQPQZ09P/,'%((*'*A>FNH'*./CGFKG58848886BGKF=/-(CIIIHIPQQQQZ10BBC''(*((AELM,),089111==8873888EGGKF//*(HIIIHMQQQPPZ09CAE*'(**)5INE',.08?==??==88888=6111?80-(BKIIIIPQQQQZ10ACC'(*.-BNL)*-/CC5CFC2?=8888=??==???3/*(GIIIHMRQRPR:*>1Z05A>E,'*/?LNA(,0,KTQUVTL5=8888?55EEA2/30-(<IIIIHPRQRRE))':Z05BCC'*.FNH(*-03BTVTTVVN9?88=1ESUUSILE0/*(GIIIHMRRN'%')AIZ05A>E/'?LM.(,/65BHEAAEMPB8==0EUVTTVVSB=0-(<KIIIIPR*####*JZ06BCE(ANF'*,04:<<<CA50=?8880CHCABFNN5?3/*(FIILIMP%####$CZ06>>E>(L7'*,/:*;;;;<:?=988896-=>A::CA=80-).HIILLN)$###%EZ07BCE<ML'*,/:<;;;;<:8=88888=?=?<;;;<A83.,'FIILLNF%%%%/LZ08IMQPTA(-/2:>*;<:8====?=?=84:;;;$;<:2/,)*GHHHITL>>CHJZ08TPRTQI(,.04=:::===???>>>?===?;;;;<=4/,*'EHHINVSIE1*FZ09QRH%*A)./38444==?>ACECA>>?==::A:=83.,(.IILLTVO;EECZ11P%$%B**.03888=?>CE<.<EE>?==4484430-*(HLLIPUV@;@Z14%$$*C)-/0388==BC$""""*E>?=888840.,(BLLLLUUU;;@Z14'%%'F**-/238=3F'""""""<B==88873/-)*ILLIRUU!;;@Z14>%%%IF'-.038=8E<$"""""<C=884330-,(ELLIMUU!!;;Z16C>C!P'*-/08=?>ED%$$$<E>?83830/-).IILITUU!;;;Z21F',-038=??EFFFFE>>=88330-*(FLLINUU!!;;@Z21P(*,/38==?>>AA>>>?88330/,(>LLLLUUU!&&;@Z22F',-0388=?>????==83830-*)HLLIQUU!!D&&DZ22Q)),.03348===88874830/,(CLLLLUUV!!DD&DZ23H'*,.///02033003020/,)*ILLISUU&DDDD&KZ23S*),,,--.......///.,*(FLLINUUO&&&GD&&&DZ22I%''()***,,,---.-,,(/ILLITUU!&&&DD&&&DZ23FEC>/**(''''''(((('FLLIPUU!!&&&&&&&&DZ23UUTTTSQPNMLLHFEB4*AIIILUU!!!&&&&&&&&DZ28TTUUUUUUUTTTSPLHFQUZ04&&&&&&&&KZ41TTNIZ07&&&&&&&OZ52""&&&"DZ54""""&Z99Z99Z99Z99Z29]],2,8},
{"pet12","라쿤","eeffccc4e7b79ae58e93c9889fb7a36eb46c67af689ba8af75a56564a96562a56260a3615fa16054aa645d9f5f5d9e5e5d9d5d5c9d5d5a9d5d5d9c5d5c9c5d5c9c5c5c9b5d5b9b5c5b9a5c579b5bc18f80b377547c86777b6e525b985b59985a60835955965b539058508652506555447d5040764c4075484072453d744d137b3b3a6942336643355b3f28553a2651370f543935453823493321382918211f00007f000000",[[Z99Z99Z99Z81PNNOZ55B*GKKPZ53%""#EKNTQQQQQQQQQQPZ06TPNNOZ30$###*QTTTTTTTQQQQQPQQQQTP**GGKPZ29%#*EDEGGGHKNNNPPPQTTTTTT%""#GKNZ29B*GCCCCCCC;;CCCDDEEGGHKJ%#""*KNZ30PG4DDDDDDDDDDDDCCCCC;40K%##*NNZ30OE0CCCCDDDDDDDDDDDDDC;EKG%%MNQZ29MM6'(((+++,.044;CCCCC4DKKKOTTTTPZ28NG(++++((((((((((((((CHHKKNTUTQQZ27MM-(,-......----,,++('0KHKKHNQQQPQZ26NE(,-0010000000.0...-,(EKKKKKQQQQQZ25NJ++-0253222211111110.-+-KKKKGNQQQPPZ23MMD(-.00016332232232630.-(DKKKHKPQQQPZ13OZ09NI(,.0@BBA36333323661011.+,HKKKGNQQQPPZ11FF%$Z06MM4(-08BFFFD16332363:BBA00-(DKKKKKPQQQPZ10SFF%$$Z05NG(-.18:44@@37366689BFFFD0.+,GKKKGNQQQPPZ10B%#$$**!!NM,+.03:9339996663669@94@D30.(DKKKKHPQQQPZ10*$$$$*FSMMD(-.2:3DGGC9:966367::3799610,+GKKKGNQQQQQ!!=?*Z05'%$$BSSOJ(,-080GUVVSE3:6667:3AEEC9:30.(CKKKKHPQQQQ!*%*%*Z05*%BSOONC(-031GUSSSVSD6976:3DSVVSE3:2.,+GKKKHMQQTQE****BZ05BOSFONG(,.061HH@9AESO0:693DUUSSVUE380.(CKKKKKPQTD$$%'@EZ06TTSNM.(-.28;;;CA@1AE9768.GMDAAESS9920,(GKKKKMTO'$$$$'EZ07TUUE',-02;><<>@;@9186666409A@4CG@860.(4KKKKKPM'%$$$%@Z08OMG',-03:<<<<<C89:666676:::;@*5C;510,(EKKKKNO'%%%%'EZ09*E8(-02;*<<<>;89999998868;><<<<@450.(0KHKKKPJ(''+EEZ10BJ(-.12;;@;;89:@@@@@@::8;*<<<<*;50.,(DGGGGQVMEEB*BZ10'D:+.0255988:@A@AAAA@@A::;5>>5;630-,'DGIIMUV??@**BZ09,%%D,-.126699@AAEEEEEEDA@@8;;;;861.-(0IIJITVU==?Z12'%%*@+.01369::DE*%%%%*5EC@:8885620.,(GJJIOUVS==?Z12'%%'E,,.02679AE%##""""#%DA:976631..(CJIJJUUV!==Z13,%''DD(..127:AI%####"""#*D8963210.++HIJIPVU!===Z13D'''DM(,.026:9E5%$#####$*D896211.-(EJIIJUUU!===Z14EDE!!E(..169@AEEB*****BEA:63310.+-IIJITVU!!===Z19O(,-0169@@CEEEEEED@@96310.,(EJJIMUUU!!==?Z20E(..0279@A@AAAA@@@966210.(AJIJIUUU!!)<?Z21S(+-016799@@AAA@:876310.,+GJJIOVU!!>)))Z22G'-.01263989998663211.-(DJJJJUUV!!>>))Z22S++-.000011121221210.-+-IIJIQVU>>>>>)>SZ22G',--......00000.0.-,(EJJIMUUV##)>>))))FZ20T+'((+++,,---.....--(0IIJITVU!)))>>))))FZ21MDEA@.,+((('((((((((GJJIOVU!!)))))))))FZ22UUUUTSSOOMJHEED@0+AIIIIUUU!!)))))))))FZ26UUUUUUUUUUUUTTPJGGOVZ04)))))))))SZ39UUTOIZ07))))))#>Z53#)))#)FZ53#####>Z56#Z99Z99Z99Z71]],3,8}},
{{"pet13","펭귄","d5e8e9c2bcaebeb1a294aedbbea98990a9d58da7d28da6d28da6d1e1945ace855391a4c5a096995ddcfe79a9df8ba3cf85a1cf869dc77f91b16a95df6186cbc3783fa56c4782745c567ed6617cb45c6290527ad25178cb4f75cb4f74c44e73c34e6eb64c71c24b6fbf4a6dba486ebe476aba2a73ae4261ab3e599f3b579e2755855a405d364f8d3048872d3d6e29407e293e7b263a73232d50191b33000f0f00009d000000",[[Z99Z11+++++Z54+++++++,Z51++7,++++++Z50++,Z047++Z23QRRRRRRRQQZ18++Z04++7Z21RRRSSRRRRQQQQQRRRRRRRRQOZ06++7!!7++7Z20FIJKKNNOOQQRRSSSSSSRRQQONOZ05+++++++,Z20I=CCCCCDDFGGGIIIKKNNOOOOOQQQZ05,7++++7Z19OGCGGGGGGGGGFFFFDDCCCC=GOQQQQZ068787Z21OIAFFGGGGGGGGGGGGGGGF?DIKRQQQQZ058777Z20ON@:===>???CCDDFFGGGF?DIIIOQQROZ058777Z20OJ:=:::==============CIJJIKRQRQQZ04777,Z19ON?=5%%%%%%%005566::::CJJJJIORRRQQ!!!7,,7Z07%Z11OI:@>>666522%%%%%%'6@>:IJJKIKRQRQQ!!!,+78Z07"Z10ON=>@CFFGGGGGGGGDA@CC@@=CJJKJIORQRQQ!!,,78Z120Z04NOG=ACDDDDFFFFDDDDDDDDCA?=IJJKIKQQRRQ!!7,78Z11/Z05OK=@CDEEEGB;;;BBBBEFDDDCA=CJJKJIORRRQQ!7,78Z10/0Z04OOC=@@DDCF;1%%'(*223BGEEDC@=IJJKJKQQRRR!,,7Z11/Z05OJ:?INGJN<3%%%%%%%%%3@FDEDC>?JJJKIORRRRP,,89Z09/0Z04ON?>@ITTUUUT4'1**)))%*;NIDDD@=IJJKJJQRRRP7,84Z09/5!!!NOI:ADCPTMMMUU4)11111<TUUTOPJ@>?JJJKINRRSP7,8Z09//Z04ON=>ADGB2%'14<;*313(<UTMMTUTEDA=GJJKJKQRSM,,8Z09//!!!ONE=@CFB4-3331*3333334411*3<NEDC>>JJJKJNRSM,,8Z09//!!!OK:?AF;&&&&.23333444323332(%3GDCA=GJJKKKQSM,,8Z09//!!ON@=@ADB.&&&.244<9999<4322-.&&4GDA>>IJKKKOSM,,8Z09//!!OI:?@CDG;---249,+++++89942.++++;FCA=GJJKKKRM,,8Z09//6!T@:?ACDG4%(12-+++++++++8421-$$.BFDA>=IJKNNOM,,8PZ09/5!!N:?@CDB3%*1123&++++++9421121%2EDDC@:FKKNNOM888TZ09/5!!!D=AAF;%%111333&+++,<43311*1%';FDC@>=IJKOI:5;<TTZ08//!!!J:@ADB1%**11333&+9<333111*1'%6GDC@?:GJNJ50005NTZ09/5@5@B=ACE3%)**1133344333111*)*'%3EDC@>?KNQA50000@TZ09/6:55B?@AF6%'**111132132111*))*'%6FCA@=INNQB55005BTZ106555>B=AD;('*)*1111111111*))))%';FCA=@NNNQK55555JUZ10B555:J>@CB3%))))*111111**))))(%2BCA?:JNNNQTJ?=?JPTZ11@55:JI=AD4%())))*****))))))*'%4EAA=FNNNNTTT999MTZ10%!NB@BNP:>D;%%*))))**))))))))*%%;FA?=KNNNRTT!777MTZ10"0!!BB!!I:C@1%'*)))))))))))))(%1BC@:GNNNNTTT!7,8MZ19P=>C;3%'*))))))))))))%%3E@>>KNNKPTT!!7,8Z21J:@D;3'')))))))))*'%'3;C@:INNNNTTT!!,,8Z21P=>@DB3'%)))****)'%'3BDA=CNNNKPTT!!!,,8Z22J:@@CB4'%%%%%''%%1;EDA?=JNNKOTTZ04,,8Z22T>=@@CD3'*'''%%%3;FCA@:GNNNNTTTZ047,8Z23K:>?@CA;;;;6633AD@A@>=KNNKRTTZ049.&9Z24@:::::===???AC@@@@?:INNNNTTTZ044--4Z24PQOONJJIBE@>=::::::>KKNKPTTZ054<-4Z25TTTTTTTTTTPPPOONKIJKKKNTT!!4<<<<<-4Z34TTTTTTTTTTQKJP!!!#"%%-4<-4444<Z48%---4<4---"4Z48%---444---%4Z48-----4----%<Z48----444---%<Z48-----4----%<Z48-----------<Z48##---------MZ49##------#4Z51""---#"-Z53"""""#<Z55#%Z68]],3,10},
{"pet14","물범","f1ffe0c5e7f4a3dbf4a0d1ee9eceebc5bfb2a0c2da96c6e395c2dc93c2de92c0db91bfda8fbfdc90bdd88fbcd78ebbd58dbad58db9d386c7de8bb9d43de1fc8bb8d287b7d4e3a86ca3acbd97a5b3e08b5bbd835189b3cd83b2cf85a1c883877b77a4c06d98b56d90a86d889b609fc2618ead5e829a3e80968d746150758e47738e45708a9469475165748c42444a5564436d883a576b314453221f2c0028280000dc000000",[[Z99Z1199999Z54<999999<NZ519<<<<<<<<Z519<N!!!=99Z22LMMRRMRRMMMZ1899=!!!<9<Z21RMRRRRRRMMLLMMRMRRMMMRMHZ06<<<=!!<9<Z198?BCGGHHHKLMRRRRRRRRRRLLHHLZ06<9<<<<<Z208+.5555888??BBBCCGGHHKKKLLLLZ06=<<<<=Z19H28?????????888885....)FLLMLLZ07===Z21H888???????????????88.?BHMMMLLZ06===Z20HG%%&&)))...88888??88+?CBCLMMMLZ06===Z19HH?$&%&&&%%%%%%%&&&&))?CCCCHRMMLLZ04N===Z19HD%)%$%%%%%%&&&&&&&%%$BCCCCCLMMMLZ04====Z07%Z10HH2&+*/,,**)(&&&&%%)*+&)CCCCCHRMMLL!!!=<=NZ06#$Z04?Z05HC%+,/0212255555201/-++%?CCCCCLMMRL!!!=<=NZ114FZ04HH))+/1023111110111110/,))CCCCCHMMMLL!!=<=NZ1044Z04HHB%+--3>7/3212112123121-+%?CCCCCLMMRL!!=<=NZ104Z05HG&),-@EOOC1322122310>7.0-))CCCCCGRMRLM!=<=NZ0944Z04HH?&,/2@@>BD73222222>EOOD3/,&?CCCCCLMRRM!=<=JZ094FZ04HD%+-001150.27322233>B>BE>//))CCCCCGRMRRO=<=AZ0844Z04HH,&,/>CCDDDDC7722270-/22277/-&8CCCCCKRRRO=<=Z0944Z04HB%+/,OUUUUUUQ>33371EOHDB>702-)&BCCCCGRRRO==NZ0944!!!HH)),01CETUUUTB773370KUUUTTQH70,&8CCCCCKRRO==NZ0944!!HH?%+-071>TUUUTB77333>/KUUUUUQ72/)&BCCCCGRRO==NZ094F!!HD%)+/27>?TU'AU@77337>7QUUUUE7>3/,&8CCCGGKRO==NZ094F!!H/%+,/38@:ET;AK7>7777>1OU;'UD3>31-)&BCCGGHRO==NZ0944I!K$&),05:999<OD>>>>>7>>7BTA;QB?871/,&.CCGGGLJ==NZ09F4FGRB$+,/2:'999:8>>>>>>>>>>BKA;':;720-)%BGGGHLO==NZ08LF4FHHO)),/25>::>?>?BBBBBBB?>>5'9999>11/+&+CCGH@$$(;Z08MG4FKKRB&,-02588?>BD;;;:;;CCB??@:'':821-+)%BCHC#####Z08RHF4L@#@/)-/137>>BE(##"""###;C???>88320,*&5EEK-#####&Z08SIFB##%@&,-0277>E("""""""""#:B>>73321/,)&CEHK>#####/Z10F.###>1),/137>E(##""""""""#;B773210-+%?EEHKD$####ETZ10>###(B&,-0277D;####""""""#;B77320/,))DDHEOTD*&)DOSTZ10%$$%E7),/17>>BD;(######(;D>73210-+%BDDEHTTSJAJOIRSZ08$!D*/@SH$+,027>>BEEED;;;EEB?>7220-,&.DDEDSTSO==NOHHMSZ06$$!!!C!!T0&,/137>>>@BCCCBB?>>7321/,)&CDDDHTT!!==NOHGLSZ15E$+,/177>>>>>>>>>>>77310-,&7DDDDSTT!!==NKHRTZ171&,-0237777>>>>7773220/,))CDDDKTT!!!==NKRTZ18H$)+-0122337777333210/-+%?DDDETTT!!!==NZ22>%+,-/00011111111100-,&+DDEDOTT!!!=<=NZ22K$)++,--//-//////0/-,+%BDDDHTTT!!!N=<NZ23>$))+,,,-,,,,,,-,,++&0DDEDSTTZ04A'JJZ23K$$%$%%%%&&)))+++*+)%CDDDKTTZ05E;:EZ24OKKHEDCB>7,)&&%%$$$7DDDDSTTZ05EE(EZ24TTTTTTTTQQQQOOKHEDCDCDCKTT!!EEEKKE:OZ34TQTTTTTTTQHCDS!!!((:::OE;;;;;OZ47((:;;EE;:::(KZ47((;;;;E;;;::OZ47::;;;;;;;;::OZ47::;;;;;;;;::QZ47::;;;;;;;;::QZ48:;;;;;;;;::QZ48(:;;;;;;;(;Z50(:;;;;;:(OZ51#(:;:(#EZ53#####:Z56(:Z68]],1,10},
{"pet15","수달","e3fdffd9f7a3b8d7e3aecad68cf5fb88d5f788c9ebdebd89a5b6c47ec2e58ab2c76ec0ec6bb8e14dcaef66b4de66b3dc66b2d965b0d761b1dc65afd664aed564add463add45dadd9f7a156ca956d97a3b0d5844faf794672a7c262a9cf60a8ce6f98b1767d8956a8d34e98c54c8fb74290c1408ebf4986a84286ad447c9c3479a31c76968e64413865837a4d62354659296b93246791234861151f2e0045720000bc000000",[[Z99Z72:::::Z54:::::::=Z51::===:::::Z51:=Z04=:=Z22RRRRRRRRRRRRRRZ15::Z04::>Z21LLRSSSSSSRRRRRRRRRRRRRLLZ06=:==!=::Z19HH09DDEEGHJJLLLRRRSSSSSRLLLLZ06::::::=Z18$$F0999999944999DDDEEEGHLRSSSZ07=====Z18,"BF0DDDDDDDDDDDD999944-4JRJHGLZ06>>>>Z20?RE-0449999DDDDDDDD990DGH%".GGRZ05>>>Z21OK.----------..0444909GGH?"$GGRZ05>>>Z21LE-+((((+++----------EGGHJ%(HLSZ05>>=Z20KJ-.+(((((%%%$((((+.--DGGHHIOSORRZ04>=>Z08$'Z09KLA-01988886522.+++.10-0GGHHHRTSRRZ04==>Z13-9Z04LJ-.135665556668888621.-DHHHGHRRRRR!!!==>Z13-Z04KK4-12133286666666677631..GGHHGLRRRR!!!==>Z12-Z05LF-.15BCKF866656665421220-DHGHGHRRRRR!!==NZ11--Z04KJ.-12@BBBKA5655666@ICKA32.-GGGGELRRRR!!==NZ11-DZ04LE-0258663688666666ABBII821-DHGHGHRRRRS>==NZ10'-Z04KJ-.13883A@8@876667886338732.-GGHHELRRRSP==NZ10--!!!KL8-1265AOQQI6@87867@85@88@621-9HGHGHRRRSN==NZ10-0!!!LF-.136AQUUUUK3@76683EOQOE6852.-EGHHGLRRSN=>NZ06G/G!-4!!KJ0-0272OQIFIQUF38683FUUUUQF5821-9GGHGHRRS>=>NZ07HDE-4!!LE-.1378E94733KI28778QOIFKQQA852.-EGGHGLSS>=>Z08LGE-4!KJ--.258@<<BD@@288888@A2362AOE5631-4GGHHHRO>=>Z09LG-4LRK-..258;)))<D@@@@@@@88@@@DA8D8752.-EGHJJLO>=>Z10L4-JLO7-0258<)))<D@A@AAAAAA@@@<;;<?8620-4HHJJLO>>NZ10SG-HLSO-01369@??A@AAEFFFEAAA@@))))<9631.-DGGJF''(?Z12-DRKKA-2257898@AAF?,%%,BEA@A@<<<@8631.-DFIK'&&&&-Z11--K('?..235678@AF?"""""$?FA@@99986520-.IKKI'&&&&'Z129.&&+A-223687A?<%""""""$,?A87777631.-EKKKK'&&&&+Z12E.'&'B..12578A%<,$"""""$,$,A7886521-4IIKKT@''''?Z13@'''@E-1235@?$%<,%$$$$,<$%A666531.-FIKIOTTB@?IZ15.'+AO..123A,$%%<BBB<B<%%$?856321-AIIIKTTT>>NNZ12''!KBFI!F-1138?%%%%*,<**%%%$,A5521.-FIIIOTT!>=>NZ13(!!!E!!O-.123A*$%%%%%%%%%%$?85310-EIIIKTT!!>=>Z22F-0238?%$%%%%%%%%$*A5521-0IIIITTT!!==>Z22O-.1238?*$$%%%%$$%?8532.-EIIIRTT!!!==>Z23I-01238A?%%%%$%?A85521-8IIIITTT!!!==>Z24.-012228AA???AA35521.-FIIIOTTZ04>=>Z24I-..122211244122220.-AIIIKTTTZ04;>>Z251'------...0011100-.IIIIOTTZ04C*<CZ25OIIIFEA71.---------EIIIKTTZ05CC%CZ26TTTTTTTTOOOOKKIFEEFIIITT!!CCCOCC*CZ33TTTTTTTTTTTOIERT!!!$***CC<<CBBCZ42IZ05***<CC<***%CZ48*<<<<C<<<**PZ48*<<<<<<<<**OZ48*<<<<<<<<**QZ48*<<<<<<<<*<QZ48**<<<<<<<*<QZ49%<<<<<<<%CZ50%$<<<<<%*PZ51$$%**$$CZ53%$$%%*Z99Z87]],2,10},
{"pet16","돌고래","e2ebd1cabda490d2f3c3ac938ca9d6e39452e28558ae8e737390dc7788a149c1ec6889ca6586c56083c06281be6280bd6280bb5f81bb617fba607fba5f7fb95f7fb85f7fb72f7f9bb57a48a4623f667cae75655f5e7eb75d7db55d79ad5b7cb55a7ab35a79b15978af596e9d5271a54c6799496394466192475c914c566e3d54813151775a3a4b35466b314772313f612d426b2a3653242d451c1b2a0001a3000100000000",[[Z99Z57LZ58JIMZ13''''''Z37LGILPZ11''''''':Z36LJIJMZ10''''''''''Z24PZ09LJLLILPZ10''Z04'':Z22PPPPPPPPPPPRMMMMLJLPZ09'':!!!''Z21HLLPPPRRRRRRRRQQQQRPPRPLLZ06'''(''''Z20D-AADDFFGGIJJLLMPPRRRRMLMMZ07'''''':Z20F/BBBBAAA>>6>>>BBDDFDGMPPPPZ07:::::Z20LD3CCCDDCDCDDDCCBBA>/.FLPPPPPZ06::::Z21LB-.//36>AABBCCCCBB65FGHPPRLJLZ05:::Z21LI-----------....////FGGGLPPRMLZ05:::Z20LL?-&$$&&&&&&**-----*6GGHGHPPPPPZ05:::Z20LG-.--*&&&&&&$$$$&-0--FGHHGLPPPMMZ04:(:Z08$$Z09LL/-06ABBBBBB?>20-.500->HHHGHPPPPPZ04:(;Z13$Z05LF-025377755556>>A>551.-FHHHGLPPPMP!!!((;Z12$,Z04LJ-.13>@B377777777873750->HHHGGPPPPP!!!'(;Z12,Z04LLD-13@HKKE>>7777783?@>34/-FHHHGLPPPMP!:':;Z11$,Z04LI-/03?@C@EA78777>6EKKKF62-1HHHHGMPPPP!:':;Z10D$Z04LL6-0>QOF>>>?>>778>>@@CEE/50-FHHHGJPPPPR'':;Z10*,L!!!LG-02?OUUOF>??>878>??>33FH>2-0GHHHGMPPPR:':;Z10,,MP!LJ.-05>6GSUTKF?>>>>>6>FLSUTD20-FHHHGJPPPR;':;Z10,*LMMLF-027?B3?LUUSC??>?>GOTUTKE?72..GHHHGMPPQ:':Z11$-MLMI-.05>?@JSTUSJCBBAB?SUULC3A?850-DHHHGJPPQ:(:Z11,-RMLA-/17>DSUTOGDBDDDDDCFOTUQG???62..GHHHHMRQ:(;Z10I,,PQH*.027?+=)+DDDDDFFFDDDAEQUUOC>750-DHHIILRK::;SZ07III,,LSM*./2><%%%(+FFGIJJIHGFDCAENNFA851..GHIJJPN::;QSZ09,$D!!F-027?+)%)<GHFC65ADGIFD<%%%%<>720-BHHILLE+)=OQSZ09$,!!O-.257ABDDFG-*******DGD<%%%%<>740--FGHL*$$$.LLQZ09,,!*-@-1468???F>*$$$$$$*CGCCB<<BA862/-0IJLE$$$$$GROZ10,/&$<2.257>?BDHD*&&&*-EIFCB?AA>8751.-GJJL@&$$$$2Z12,*&$*@-0257>?CDGIHIJIJGDCB??8887640-?JJJMJ&&&&&<Z13-&&&@5.146>?BCCDFFFFDCCB?>>777650.-HJJJQTE***<Z14<&&*<G-0157>??BCCCDDDCA?>77777520-DJJJLTTS===Z13$$!@-2EQ0.04578>??ABB???>>77777550..IJJJSTT!::;Z13$$!!EA!!I*015678>>>>>>>>8777776520-FJJIMTT!!::;Z222-0256777777777776777551-5JJJJSTT!!::;Z22J*/05677777777576777651.-GJJHOTT!!!':;Z23?-02557756776777776620-CJJILTTT!!:':;Z23L*.014555555556655540..HJJIQTT!!!:':;Z24@-000112222445455200-FJJILTTZ04;(:;Z24L*--../000112212000-/IJJJSTTZ04+%))Z25G24.-----------..--GJJIPTTZ05++&KZ25TSSQQOOLLJHEF@>0.*0IJIJSTZ06E+&QZ28SSTTTTTTTTSSQQOOIGGOT!!&&+++K++=EEKZ38TTTSLJZ04&&&&&K+&&&&&QZ47&&&&++++&&&+Z48&&&&&++&&&&+Z48&&&&++++&&&+Z48&&&&++++&&&+Z48&&&&&++&&&&EZ49&&&&&&&&&&KZ50"&&&&&&#+Z51#"&&&&"&KZ52#"""""+Z55##Z99Z30]],3,10},
{"pet17","고래","d4eef1d5eb8eb5d6ddadd3d896e5f7a2d1deedb974acb6c997bcce77c2e174b7d35dc6e76cb3d16bb0cd67b0d16aaeca69aeca69adca69adc969adc865adcb69acc862abcf64abc1d7976994a1afcf8249a7723f6aa5bf63a6c35ea3c56090a87076874e8eb24b86a64b80984783a5257e8c41728938708f36678430658331617e2e607d2d5f7c73565aa22d27395567373e512a57722741511b26350031430000cf000000",[[Z99Z99Z33((((Z55:((((((<Z52(<<<<<<(<Z24KZ26((=!!!<(<Z22NNKLMMNNMMMNMMLLZ13:(<!!!<(<Z21IIJLNNNSSSNNNNMLLLMMNKIIZ07:<<<<<:Z21006@@@CCCDFEIIIJKMNNNJJJKZ07::((((<Z20E0?@@???66666666@@@@@DKLMKKZ07=<<<<Z21D0@@@@@@@@@@@@@@??600CIMLMKZ08===Z21HD+,..00666??@@@@@@68CCFLLMKKZ06=<<<Z20HH2++++++++++++,....0CDDCINMMKZ06=<<<Z14IZ05HC+,''''''''++++++++0DDFDFLMMKLZ05=<<Z15CI!!!HE.+,,,,,,***''''',.,+CFFFCINMMKZ05<<=Z09&'!!!8CFI!!HC+..277766666741//..+8FDFDFKMMKLZ04<<=Z14@IFFKHE+,.///4711111122441/.+CFFFCINMNKZ04<<=Z13-IJIIJH?+./7AA?274434444///1/+0FFFDDKMMKL!!!<<=Z10IK-@NJKLHD+..1ABBB>25424474>A>//.+CFFFCINMNKJ!!<<=Z09IFC-ILKNLH/+.27?77>>7744474ABBBA//,.DFFDDKMMML!=<<=Z08IFJ80NKNNHC+././79?927744477776>>71.+@FFFCINMNKN<<<=Z08FII-@SLSJE,,//HQQQQQRA27777>A??5/34/,.DFFFDKNNMN=<<=Z07FFIF-CLLNH@+./2JRUUUUQ>77774QURQJEA?1.+@FFFDENNNS=<=Z08IILC-FSSJF+,.17.AUUUUE297777ARUUUUUA//,,DFFFDJNNS=<=Z12+8!EH4+./477DUO;UH277777?RUUURA?7/.+@FDFDENNQ=<=Z12-8!HC+,./79>>RO)QA777477?RU;OR1>71/,,CDFFFJNQ<<=Z12-8!!/+../6;:::OJA77744471ER)BH??74/.+@FDFFINQ<<=Z12--!TH+../6;:::;67774344774ALB;;;?41/,+CFFEENQ===Z12--JMT>+./16>;;??774411447761::(:>61/.+8DDDHA++;BZ13-8TJE+./147667774433324777?;;;;741/.+,CDED&&&&+QZ12-8/&,>+//147774744213424477666674/..+@EEH>&&&&&ETZ120+&&>../124444444443243447777741/.+.EEEHA&&&&&DJSZ11@+&&,>+.//367743211111114457473//.+CEEESQ+&&&,HJQZ12+&&+A,,.?>,157>????????7744141/.+6EEEHTUHA>AHSTZ13A+++EA+7*$$$$$$%''***,,,17>?3//,+DEEEQTT!===RTZ12&'!A>A!E'$"$%%%%$$$$$$$$$$$$$*>6.+@EEEHTT!!<<=Z14&Z07*"$%%%%%%%%%%%%%%%%%$"$,0.DEEETTT!!<<=Z22Q'"$%%%%%%%%%%%%%%%%%%""'>EEDJTT!!=<<=Z23E%$$%%%%%%%%%%%%%%%%%$"$AEEETTT!!<<<=Z23Q,$$$%%%%%%%%%%%%%%%$"*DEEDSTT!!!<<<=Z24D+$$$$$$$$$$$$%%%%$$'@EEEHTTZ04=<<Z26.,,,****'%%%$$$$$"'.DEEEQTTZ04;:=Z26E++++++,,,,,,,,,**+@EEEJTTZ05;;;Z27QQJHHEAA>?7/.,++++DEEETTTZ04BB);Z27TTTTTTTTTTTQQQJHHEDDDJT!!;;;BBB;BQZ38TTTTTTQEET!!!)%));B;;);)BZ48));;;BB;))%BZ48));;;;;;;;)BZ48));;;;;;;))OZ48));;;;;;;))QZ48));;;;;;;))QZ49);;;;;;;);RZ49)$;;;;;)%BZ51$");;)$;Z53$$$$$)BZ55$)Z99Z90]],1,10}},
{{"pet18","코알라","edffffb5fdf285fdf097ece1a0c8c771e9de66d0c859c4be54c0bb5bb8b42bdbd950b9b34eb4af4cb4af4db2ac4db0ab4bb0ab4cafa94baea84cada84bada848aea8a79aa8828b9d798d9c7781914faba94aaba649aaa54ba6a250949345a8a444a09c3f9492388b8a36878637817f1e81812f7e7966727e62657236757537676829737325686a21636357545e365357195354334143153f402120292c00000000ff000000",[[Z99Z09((((Z21HHZ32+'''''(CZ15MGDCBDEZ30(B?..+<+<Z13OE@<CCBCHZ29(<Z04?'CZ13K%#"#+DCEM!OOOOOOOOOOOOZ11HHFH++M!!!+'FZ12R+###"":EHOONOOOOOOOOONNNOOOOOOOOOGEEDEF+BK!D<*Z13Q%#####%KEABCCDDEHHMMNNOOOOOOOONRM+&&@FF.+))*)CZ13S&#####&LB/A>>77777>AAABBCCDEEMOR+""""&KKK@?BBZ14S&#%#%%&LB7AAAAAAAAAAAAA>>72//DRL%#####@MLJJIZ16K&%%&&@M2/27>AAAAAAAAAAAAA72DDNL%%####&MLJJIZ16T@&&&:NE)))))***---//27777/CEDHL&&%###&NLJJIZ08##Z06+OOLLOM4)-----*****)))))))BDDEEL:&%###:OLJJIZ08##Z05'(KTRRND)-..0000000....---)2DDEEML&&%#&KMQI;PZ14'$+!!!NH-*.022312121110000.-*CEEFENL:::KNNS;;SZ13'$(Z04MC*.035664444433333300*0DEEFERTRROORS;ISZ13$'Z04MF*-0202236644444666650.*BEEEEMRRRRR!P;ISZ12'$+!!!HHA*00?FJFB46644666222220-/DEEEENRRRO!P;IIZ11'$(Z04MD*.03B@@F@=6666666@IJ@=1.*BEEEDHOOOOOP;J+'Z10'$)!!!KH2*03677774==6666=>@@@IB21--DDEEDMOOORP;JI'(Z09''Z04MC*.1=BCCCCCB==66==22777?>30*BEEEDFOOORP;J!'$Z08'$(!!!MF--1/KUUUUUUL7=6=6BLKDCB>262--DEEEDMOORP;J!!''Z07'$(!!!HB*.24CKSUUUQB>>==4CSUUSSQK>20*BEEEDFOORP;P!!'$'Z06'$(!!ME*-03==>SUUUSB>>>>>=CUUUUUQB32--DDEEEMORP9P!!!$'Z06'$(!HH6*.04=AARU";T??????=FUUUUL>>620*AEEEEHORP9P!!!'$Z06'$(!OC)-.16>@9;S;JF?B???B?CUJ"SM4?=40-*CEEFFMRP;PO!!$$(Z05''(!!C)-.17<8888KC?BBDFECB?LP9L@BA=620*>EEFHHSP;PR!!$$(Z06'')!L*-.14<8888<ABBEHDHMBB>DI8889A530-*CEFHMLIISZ04$'Z06''(!!E)/037A??AA??CMB?CMFBBA98888?431.*2DDH?'''+!!!'$(Z06''(!!@0-025577=>??FE?<BHMB??A<99<>530.*0EHE'$$$$+!!$$(Z07((.'(B-.03666=>??FHB?CHMB?>=AAA75630-*DHMC'$$$$(!!$$Z09()''+=-013666=??FMCCDMNB?>=5<55441.*AHFME(''''+!!$'Z09+)''(C-.03446=>>DOEEHOF??=66666430--EFHHOB((()!!!$(Z10+'((@?*013366>??KONONB?>=6666430.*BHFFMTTF@@L!!''Z11C))+DK).01346=>??DFDB?>=66664310-.EFFFRTTSJJS!!'!!%Z11@<!!=*003466=>>>>>?>>66444310.*CFFENTT!P;IS!'(!#"%Z09#!((!L).023466==>>>>==66666300*4FFFFTTT!P;I!$(!!!#Z09%#!!((EB)00336666===6663464420-*DFFEOTT!!P;JIZ16%Z04(E--0134446666664646430.*AFFFHTTT!!P;JZ24C).013433434443464320--EFFERTT!!!P;JZ24L)-.0002021222232310.*BFFEMTTZ04PIJZ25C)--..00000000000..*/FFFFRTT!!!;8JI8Z24L*))))))***----...-*CFFENTTZ04;888;Z25QLLKFFDCB?3.-*)))(2FFFHTTTZ04;J8&JZ26TTTTTTTTSRQQOLKKFFDFEOTL9;;IIII88PZ37TTTTTTRNFHT!!&9999IJ99;:::;PZ45999:;II9;99989PZ45999::IJJ;::99:QZ4599::;IJJ;::99;Z4699:;;IJJ;;:99;Z4699::;IJJ;;:99IZ46999:;IJJ;:999IZ4689:9:;JJ;:999IZ47&9:9;J;:9:98PZ478&9;;;::;9&;Z49&#8:;:98&9QZ50&&&&&&&&JZ53&&&899Z99Z28]],1,12},
{"pet19","판다","caf8f09cdecaaec9c895d4c195d4c095d3c083fcf27bf0d58ed6c772dcd280c6b662d1c025f0ca57c7b058c2b151bfa958b9ab50b9a24fb7a14db7a04db59f4cb49ebd9dab8f9cad828a9c7b8a9c767e8d57b1a44db29c4cb19b52aa9f588d8948b19b46ad9944a795409889388c7f34877b3680762f80731a7b73676d795b5c65396d68375e5e21675e1e61581859533b4a4e1e4743263c3c211d262b002a0000ff000000",[[Z99Z092--+Z56-+++++0HZ20RNNNPZ2602D==22@=Z19PIIMMMQZ250+F!!!F--Z16#!SFEDEMNNSQPPPPPPPPZ06QNNNNQ!!!2+E!!!E+@Z16(=QGGHFMSSSQQQPPPPPPPPPPSQIHHMMNS!!!=0FH!E-@Z18SIJGEFFFFGGIIOOOOPPQQQSIFEDHMMP!!!2-0-2-2EZ18TPPEBDCCCCCBCCCDDDEEFFIIIFEENNNZ04FA@D@EZ20TODCDDDDDDDDDDDDCCCCC7CIIGGPNQZ05KKLZ200!OIB5BCCCDDDDDDDDDDDDCCFIOOPQPSZ05KKKZ18)+!!IG///////1113557BBCBBFGGISTSTSZ05KLKZ08""Z06((+!!II7/111111///////////EGGIGOSTSOPZ04KLKZ08""Z05((Z04IF/13344444333333111/7GGGGGPQPPPZ04L<LZ14((+!!!II31346676666555544431/EGGGGIPPPOO!!AL:LZ13)(+Z04IE/346>>>>>77767777644/7GGGGGOPPPP!!AL:LZ12)(+Z04II11455757>>>>>>>>>>>743/EGGGFIPPPOP!!K:LZ12)(0!!!IID/35?ALHD7>>>>>>>66756415GGGGFOPPPP!!K<LZ11)(+Z04IF/347DAEAA??>>>>>>EKKA?63/EGGGFIPPPOPRK<K-Z10)(-!!!II6147>>7757??>>>>??AAAAD6613GGGGFOPPPPRK<L+-Z09))Z04IE/36?EEEEEFE??>>??5577B??64/DGGGFIPPPQRK<R)(-Z07)(+!!!II1143HUTTTUUN????>DMMFEDB6>611FGGGFOPPQR<<R!))Z07)(-!!IID/367EHTUUURD??>?>ETUUTTRMC64/DGGGGIPPQR<KR!+(+Z06)(-!!IG/136???TUUUTD?????>ETUUUTRD>611FGGGGOPQR<K!!!()Z06)(-!II?/34>?CCSU":TCDCBBB7HUUUUM7C?64/DGGGGIPQR<K!!!)(Z06))-!OE/135>B@:<R<LH====@@?EUK"RM7??>411FGGIIOQR<KR!!)(+Z05))+!!E-336B=8888K@,######%,MR:NADC?>63/CGGIIIQR<L!!!((+Z06+)-!N/1367@9888'##%&%%#####@K888:C>741/FGIIIOMALZ04(+Z06))-!!F/357?CD9##%'''&'''''##$8888?7>43/BFFIE+)+/!!!)(+Z06))-!-E4146>?@'#''&&&&&&&&'''#$9:@B>743/5FHI-((((-!!((-Z07+-=)+D1366C,#%''&&%'&&&&''''#*CB>>641/FIIH+)(()-!!)(Z09-/))=?147=%#'%&&&&'&&&&&&&'%#2C>743/CIIII-+)))0!!)+Z092-))-E135>'#'%&&'&'&'&&&'&%'#'?76411FHIIQF----D!!(-Z103++-EC13B2#%&&'&&&&'&'&%%%'##=B43/DHHHMTTHEAM!!))Z11E0/2FM/35='#'%&&'&&&&&&&%%%#'>6413GHHGSTSRLKR!!)!!#Z11E=!!C/3B,#%'&&&&&'&&&&&'##2B33/EHHGOTT!RK<R!++!("#Z09(!--!M/35=,##%'%%%%%%%&'%#'@53/>HGGHSTT!R<<R(+!!!"Z09("!!++FE/36C='##%&'''''%##%2B31/FHHFPTT!!R<KKZ16#Z04-F1134B@,%########'2@?44/DHHGITT!!!R<KRZ23E/3446C=22,,,,,=?B75411GGHGQTT!!!R<KZ24N/133446BBBC???B66643/EHHGMTTZ04R<LZ25E-11333333344434433/5GHHHSST!!!<9KK9Z24P1/////////11113331/EHHGOSSZ04;999<Z25QNNMHHFEED>31////-7HGGISSTZ04<L9$LZ26STTTTTTSSSSPPNMHHHFGFPUN:;<<KKK99LZ37SSSTTTSOGIS!!9999:KK9:;;;;<LZ459:;;;KK;<;:999RZ459:;;;KKL<;;;9;RZ459:;;;KLK<;;:9;Z469:;;;KLK<;;;9<Z469:;;;<LK<;;;9KZ469:;;;<LK<;;;9KZ4699;;;<LK;;;;9KZ47$9;;<K<;;;99LZ479$:<;;;;;9$<Z49$"9;;;:9$9Z51$$$$$$$$KZ539$$999Z99Z28]],2,12},
{"pet20","코끼리","eafbf8a6fbef83f5e8aed0cc89cbc274e4d56fdbd069d3c668cdbf64c6b92aeade60c2b660c0b35bc0b55ebdb05bbdaf5dbbb05dbaad5cb9ac5bb8ac57b9aeaea1ad879ea87c8d9d7c818f5fb4a859b2a856b1a95ea6a2658a8d52ada34fa29a489692438e8c418b8a4385813b81831c7e806c717d566e74367679376d6e2f72772d6c702b676b29656a5a5b612e5e631d5a5e424c52234748283e411b1a22000080000000",[[Z99Z10*(()Z55/'''(((CZ516+A@=6/===Z51)@Z04@'BZ15#Z07NNOOOOOOOOOOZ16-/M!!!6(FZ11FJNJ#>Z04LNNQQQQQOOOONNNOOOOOOONJZ06A-BJ!D=/Z11FBDDFEMMNN=/@AABCDFFJLMMNOOQQQQNLLJMZ06/-///+BZ11FCCCDFFFFL666=6666666==@@AABBCDJMNOMZ07B>AA@Z11LFLLJFFFFLJ66====@=========666-/CNNONOZ06IHPIOZ10MFE&;?ELLLKE-/666=============66BBJOOON!!LLLMKHPILNZ06&!!JJ&#%%%>QOJB()))))***++//266666BCBDNOOORJCFFJIHPILNZ05##!MF8%%%%%&KMF+*+++++****))))))))ACCCBJOOQRJFFJMIPPIJLNZ04##!L>%%%%&&&?L@)+-.......-----+++)=CCDCDNORRLLMKNSHHQJJMZ07L&%%%%&&8JE*++-/-00000.....0..+*BCCDBJOQRMN8&8P:HQFFLMZ06M>%%%&&&?L<*->IIA3320000000----*6DCDCCNORR?%%8P:PQFFFLLZ05LC%%%&&8JB*+0>AA?@03022332<?I?3+*BCDDBJORQ&&&8P:P?JFDFOZ05JF%%&&8EJ.*.01111433323332>??IA-*6DCDCCMRK8&&9P:P8>JFLRZ05FJ&%&&?LA)-.30553543323333411130-*ADCDBFOR?8&?P:P8&LJMRZ05AM>%&8EF++.05JSSE343333334235343.*2CCDCCMRK8&HP:P&>LJMRZ05)FM?&?L@)..5SVVVVJ04333340BQSJ<30-*ADDDBFOR?8HP:P&ELJMRZ04''ALOKJD*+.-ESCABQVC043340EVVVVQ500*/CCDCCMRQ8IP:P&JJJNRZ04''2NJNJ5*-.1@6132.CC04330@SKBBKVK00-*ADCDCFOR?PHHH8MFJMRZ04''-!MJB)-.0;889=5<0245543<<.12.AK40.+-CCDDCMRQPHHP?MJJRZ05''+!FF+*-.67777764555555554555=;5630-*@DCDDFORSHHSNLK+Z06'$+!K=)+-0187777645<<@@@<<545;7778;2.++CCDDDMRS:HSJQA$Z06'$)!!@(+.0365;;645<@A@.@A@<56;7777>10-*@DDFFFRSHPQMT>$*Z06''-!K)+-.03361355<A<)'(*@@546;778530.+*BDFFJKI?PQOU>$)Z06''+!!A)..0333345<@A-('('@B<546666330.+)6CBFB$$$*KRU$$*Z06''*!(A++.003345<<AA+'''(AB<543333330.-)5CDE(####+T!$$Z08(+.$(>*-.0344;<@B<)'('*@B@<54333200.+*CEFE'$###'!!'$Z08'*($$;2+.055<@A@B0('('.AB<<4443320.-)@EEFJ*$$$$*!!$(Z093($$*A*.24<>88AA*(''(3BA@=@544300.*-DEEETE(''';!!$Z11+$'(A3+03@7%%8D'$$'+5CA@>8><430.-*AEEEKUUEAAI!!'(Z11A)*+EE)0@&"%7?A''$$)AC@A7"7A440.*2EEEETTTUPHS!!'!!#Z10E><!!--%"%8?EA)('()CB@A7"%B430+*BEECQUT!SH:S!'!!#"&Z08##!))!J*%8AA@BA)('(*CB@@>"%A33.*=EEDFTTT!SHHS$Z04#Z09##!!()F<0=5<@BB)(((+CA@<@%%@00++CEECQUU!!S:HIZ16$Z04-C*.4<@BB)(((.CA@<=&&=0.*AEECJUT!!!S:HZ23K@*05<AA-+22@DA@<5=600+.DDEDTUT!!!S:HZ24E)-05@EFDFB>CA@<430.-*BEECKUTZ04PHPZ25<)-25EMC8#"&A<40..-*5EEEETTT!!!98IHZ25K***+;L>#""#;1.--++*BEEDQUTZ049877HZ25QKKKKJ%%%"&@0+*))'<EDDJTUUZ04:I77PZ26TTUUT8%8ITTQQKKEEDBDCQUH9::HHHH78PZ32??!!!TTTUUUTKCJ!!778889IH899999:SZ458999:HH9:99889SZ4589999HII:9998:Z468999:HII:9998HZ46899::HII::998HZ468999:HII:9998HZ4689999HII:9998IZ4688999HIH99998IZ477999HH:99988PZ477%9::999:87HZ49%%89:997%9Z51%%%7%%%7PZ537%788Z99Z29]],3,12},
{"pet21","악어","f8ffffa5faf47ff7e37ce0d595bbc05ee7de63cdc151bcb34ab5ab4faba51fdcc943aca142a99f41a89d41a69b3fa79c41a59b40a59a40a49940a3983fa2983da2999d93a48491a27e85977586946b717e439e963d9d943b9c9441938c4a7679368f8833848232817e0f7f79317d7b2d7c762e78762e73732a73722b6d6d2468694d5c61225f60205c5e1f595b0c5757404a4f1c49491f393d1d1a23120068090000000000",[[Z99Z70)'('(((Z53)(%%%%(CZ26NZ07LZ16)(@=++++(=Z24NPPNZ04JJOZ16(=Z04)(Z16#%Z05PPPPOOOOPPLPPOOOONLOPZ08)+I!!C(*Z16#Z04>CFKLLLNOPPPSPPPPOONNPNLLZ06=(+==+)=Z217-177>???BBBCFHJKLLNNLLNLNZ06++()(+Z21I37????>>>7777774777/?LNNNNZ07A<A@Z22H77>>????????????>>12BHONONNZ06<<<Z18$%!!KF)***---./177>>>>>22CCCLOOONZ06<<<Z09#Z07$%!!JJ6)****************-BDDCHOOONNZ05<<<Z09#%Z05$%!!!LD*---...------****)*CDDDCLOOONZ05<<<Z09%Z04$$%!!!KJ.*-.//////./../..--*>FDFCHOOPNNZ04M:MZ13$$%Z04KB*-.2242330000000//.-*CDDFCLOOON!!%@M:MZ13$$Z04KH*-./1/1232233233442/.*6FDFCFOOONN!!;M:MZ12$$(Z04K?*.0=AA@6433333441/10/-*BDDFCKOOPO!!R<:RZ12$%Z04LF*-.-@AAA@15323445@AA>1/*6FDDCFNOONO!R<;MZ11$$(!!!KJ4*.>F?117=6444443=AAAA4/-*BFDFCKOOPN!R<<;(Z06C=!!%$(!!!LC*.-CUTK?4664444456711363/*/DDDDDNOOOPR;<;$Z07=I($%!!!KH-*.06FTUTI?466455664>CNTB.-*BFDFCKPPPPR;<M%%Z06CF)$(!!!KB*-/466>HTUTD6>6666BKTUTP@0/*.DDDDDNPPPR:<!%#%Z05HA)$(!!KG*-.066>CKTUTI>?>>6IUUTI@465/-*BFDFCJPPSR:M!!$%Z05JF+%(KKJ6*-/46BSUUTKB?@??@?DSUTKB6660/*-DDDDFNPSM:M!!%$Z05LK+%(HNC*--/67ARMAGJJHGDCCBBBITUTK>64/.*@FDFDKPSM:M!!%#(Z05P=%%@PD)--27;888MPPPPPPPPPONKGKTUG150.--CDFHHNTM:M!!%#%Z06I%%=NP-*.07=:<LHIJJKKLLLNLLNPA888=72/-*?FFHHLNA<R!!!#%Z07(%)LSK*.06?CJDFFFFFFFFFFCFHLR888;72/.**BCDJ.''(=!!!#%Z08%(IFC0-/5>@DHIIIJJJJIHHDFJSO;:;>43/-**CFJC'$$$(!!$#(Z08%(+((@-.4>?BHHIIJJJJJIIFLSTD???640/-*?HHL@('$$'*!%$Z10()(%+6-06>@FIIIJJJJIIHIOTN??>542/.*-GGHLD((''(=!%%Z10))(()B*.36?BFFHHIIIIIFNSSB?>6630.-*BGHGPS=)()+!!$(Z112(()@>*/5>?@BBBBCCCCDLJB?>>643/.*2GGGJTTSA@A!!%%Z13=*0FK)-/5>>????@@@@@?>?>66401.-*CGGFPTT!R<M!!%!!#Z12@)!!>*./56>>>>>>?>>>>>66430/.*>GGFKTT!!M:M!%(!#"%Z09##!((!N)-.046666666666666433/.--DGGFSTT!!M:M(Z04#Z10##!!!(=B*./02444444554442230/-*BGGFNTT!!!<;MZ17%Z04(D--./023333244333430/.*.GGGGTTT!!R<:RZ24B*-.//0/0030002320/.-*BGGFPTT!!!R<;RZ24P**-..////////////.-*6GGGJTTZ04M<<MZ25B)**-----..../...-**DGGGSTT!!!<&9<9Z25P>=2--************)?GGGLTTZ04:;8&<Z26TSSSPPNKIHDB@>5-**CGGGSTRZ04;<9&MZ30TTTTTTTTTTSSPPICCNT!899:;<M98<<<<<Z38TTTNF!!!99999<<9999989MZ45999::<<<<:9999RZ45999::<MM<::999RZ4599:::<M<;::99;Z4699:::;<M;:::9;Z46999::;<<;::99<Z4689:::;<<;::99<Z47&9::;<<;::98<Z478&9::;:::9&9Z49&&9;::;:&&MZ50&#&88&&&<Z528&#&&&9Z5599Z99Z31]],1,12},
{"pet22","앵무새","eefbfca5f3ed83fefa86e9e276e4d96dd2cdc9b49977bfbd63c1c35ebcbf5cb4b71ef2ef59b3b759b1b558afb358aeb157aeb157adb157adb057adaf54adb157acb054abb155aaabe1a255a5a197a88f8c8191a17c889a7e819055a8ab58a0a36c818d666d784fa5ac4ea2a84b9ca2448d953f838c3c7f893e797f34737d1a727c565c672b5f6b245e6d235b6a1757633d4852204a55273b431b202a400008000080000000",[[Z88KZ58HKOZ57%IOKZ188'''Z33A#)OO!!!)GOZ11F'&&&&'EZ30)##HPN!!%FKZ11+0F96.078Z29)%%)NQA##7IOZ10+'K!!!G'EZ16#Z06PPPPPPBBA)JS))))HPZ10.'H!!!E&GZ15##Z04IKNOPPPQSSSSQPNNNJNQPPOOZ073,IIHE*GZ20E+DEFFFGGHIIKKOOOPQPPOOOKOZ06.*+*+*FZ21F6DDDDDD88888DDDEEFFGKOOOOZ08GAGEZ21KF8EEEEEEEEEEEEEDDD8.EIOOPOOZ07CMCZ18%'!!KD*..688DDDDEEEEEED0FHGOPPOOZ07CCCZ09#Z07%&!!KH***********+++....FHHHIPPPOOZ06CMCZ08##Z05$%!!!KK8*,,,,,,,+++++*****GHHIHOPPPOZ05CCCCZ08#%Z04%$Z04KG*,0A5.0////////.,,*DIHIHIOPPOOZ04RC?RZ13%$'!!!KJ,+@BCCG011100000@@.++GIIIHKPPPO!!'!R?BRZ12&$'!!!NKF*.7@7AA77444477GCCH1*DIHIHIOPPOO!!'M?CZ13%&!!!PKI+,057@9495777779@@@A@,+GIIIHKPPPP!!!M?CZ12&$*!!NNKE*/004@59@@@997799@@631+8IIIHIOPPPSS!M?MZ12%&!!NNNH++FNJRRNG@A@@@@@@29754.,+GIIIHKPPQPNSM?MGZ10&%'!ONNK3+/5RUUUUUJEEEEE@FNRRIFG1+8IHIHIOPPSNRM?M*Z10&%+PKPKG*,01JJGGJRTCJJHGHTUUUUTJ0/*GIIIHKPPSQSM?M''Z09&&HOONJ,+/2D@@EEEB:::<<CMRIGHNTG/1+/HIIHHOPPSTC?RA%'Z08&*KONKF*,07<(<<AG<:::::::CGEEDFF81/*FIIIHKPPSTC?TK%&Z08&*KONI++,05((((BB:::::::::MFA<<=A40+.HIIIIOPQRCCRN)%Z08&'IPK8*,/18@==AB::::::::::CJ<(((<D0.*FIHIHKPQR?CRO@$'Z07&'GPN*+,/175DDEA:::::::::::CA<<<=81/+.HHIIIOSR?MSOF%5Z07&&EOSA*,/1477@@EA:::::::::<HEDDD6730.*EIIIIKSRCMSOG%1Z08&,NSS*,/01777@@EF<::::::MJEA@777740.++GHHKH*')BSOG%9Z08''JSHA+//14777@@EF<::::CJEA@@577730.,*FHIJ'$$$%HPF%AZ08&&,'%A/,/023777@@AF=::CJEA@@574741/.*3IJKH&$$$$7QA%AZ09'+&%'A+//114775@@AF=CJEA@@5744130/,*GJJKK'%%%%AO*&Z11,&%&A/+/0134477@@@EFD@@@57744110.*DJJINTA'&&'JN%FZ11A'&&,F*//11444759@@@@@957414710/++HIJISTSGAAH!'&Z13A'*@N,+/014477777777777444411/.*FJIHNTT!RCM!!&)!#Z12G5G!G*,/01441447777774444410/+.IIIISTT!R?C!%'!!"#Z10#!*'*!,+/0144444444444444441/,*GJIHNTT!!M?MA&!!!#)Z10#%!!'5I*,/034447444747444110/*8IIIJTT!!!M?MAZ16#)!!!'G@+./1444434444344411/,+GIIHSTT!!!M?MZ24J*,./01112211113311/.*EJIHKTTZ04C?RZ257*,.////000000000//++HIIISTT!!!RCCRZ25J'++,,../////////,,*FJIHNTTZ04;>C>Z26F++*********+++,,*/IIIJTTZ04>=;)>Z26TSSNNKJIHGFA@,,+*'FIIHPTTZ04?C>#CZ28TTTTTTTTTTSSSNNKJGHJT!==>?BBC=;CMZ39TTTTSNHN!!=====BM==>====MZ45===>>BCBB>====MZ45===>>BMMC>>===RZ45==>>>BCMB>>>=>RZ45==>>>BCMB>>>=?Z46==>>>BCMB>>>=BZ46==>>>?CMB>>==CZ47;=>>>CC?>>==CZ47=(=>>B?>>>==MZ48;#=>>>>>;;CZ50(#;==;(#>Z52=(###)=CZ54=;=Z70]],2,12}},
{{"pet23","코뿔소","fffffff5d9faefc4fdddc1f1eab3fdd4b1edd0a0f6da8fecafbbce73c0c8bf9cde879ebbc08bf9b981eaa885cf71829dac79d7a379dd9f76d79a73d29670cf9571c9946fcb936ec9916dc673719b9964c38e6ac58c68c38966c18666b2835eb77a5da47656a3734fa86e5096704ba76c4c996b47a0585a7563488a48556260418d5d3b914a3c6a5233844f327c4d307941315d472c7238294d281a39ac00ae0000ac000000",[[Z99Z99Z99Z99Z99Z99Z21MOOZ57DHMMPZ54FFFFMQZ18OOPZ33D0CHOPZ16MHHMQZ33A$,MMQSQPQPPPPZ08HHHOP!!!$Z297',EPSSQQQQQQQQQQQQQQM7,HMOS!!#%Z27H0'0AAAAADDHHLMOOPPQQSE''CMOS!!,1KZ25.D:'B?9>=====9==>??AAAH@,(@OPS!**-1;;;1IKZ08#"Z07(.!!L@J==??????????>>=96AE0,7OJ1***1IIII**-1IIZ05#"Z06(&/!!!PG3334456669==>>>6AFH@,EO*****1IIII-****;KZ05'!!4!!.&/Z04L=333333333333333?FFHGES1*****1IIII-****-IZ07/!!((.Z04LC35566666555544436FFHHS;*--Z04IKKZ04***-KZ05.3!!.(2Z04L846688888866666653AFHHLJJQSZ04KKKZ06**1KZ04.6!.(.Z04LA368::99999988888646FFHFOSQOO!!!KKI,Z13/!!.(/!!!LG4469:::==>=::999:983AHFFHPQQP!!!RKI&(!!!#%Z06.3!!..2!!!L??NNNRN>=?7>>:::?=8645FFHDMQPOP!!KIU&$Z11.3!...!!!LF3@NUUUE?AA'0A>9@TRNEB4AHFFFOPQP!!KK!!$(Z10.3!../!!!L=45BUTUCA:B',B?>=JUUUT:4DFFDMQQOOTKK!!&$Z10.5!../!!LC368AT*;G@#0,'@A?8JUUT@93?HFFFOQQQTIK!!&#'Z09/!!../!!G548<0BIBB0#',':A?8JR*K?854DFFDMQQSTIT!!!$&Z09.5!../ALA3580))<?C0#$,,0B?=>J;B<>63?FFFFOQSRIT!!!&$Z12../BG3468:<<??C0$$',0B?>:=<))<953DFFFMQRKKZ04&$Z13./4E/5589=>??E,%%%,@BA>==700<963=FFHHOTKKZ04&$Z13./3P836689:?AE'%%%'BB@?>:===98653AFFFMTKKZ04&$Z13../@E35689=?AB''%%%7OE@?>:99986536DDDOTIRZ04&$Z14/434:468:=?LE%%$%%0MMJA>=:988653AGGJUUKTZ04$&Z14/3.(:556::BSG,,'',@FDML@=:988646GGJPJBIU!!!$#'Z155((3>4699CQM@00,0BAAFMC=:98653BGGL5&&(7!!!&#,Z15:../B458:@LQGBB@GFDDMSB=:9663=GGJJ((&&.!!!$&Z17:35JA369=?JRSPOOMMPSE?=98653CGGPP.(((/!!&$Z20:4E456:>>CJLOPPOJB>>:9663?GGGTT:...7!!$'Z17$!!!/5@368:>=>?@@@?>>>:98645GGGPTUI;@;!!&'!#Z15$"%!!!/B4468:=>>>>>>==:98653AGGGTT!1++K!&&!#"%Z14$#Z06A366899:::::99986638GGCSTT!1++K&'!!!#Z23N345666668666666653CGGJTT!!1++1Z30B.333445556666653=GGCRT!!!++1Z32@?>9543333333333CGCLTT!!1++1Z32TTTRRNNPJEECB@:ACGGRT!!!I++1Z39TTTTTTTTRJCLZ061++Z99Z99Z99Z99Z99Z99Z81]],2,15},
{"pet24","늑대","fefffff7e5fbf8cafdd4c5e4e5bafce3acf5cab0e1c49de6d18fe6be93ecbb94e4b98ce5b38edab08ad8af88d682c7ce8faac6ad89d37f90a9ab87d3ab86d0a886cfa985d0a884cea882d0a582cb9d82c2d07ee3a777d0a27fc9a078c99b7bbe9576b7916bba8276ac8463a88460b27d609d7f5da77b53a4705f8d6f4e956d4997684592595f733b657353496b63408c5f3f844c3d6947335c2f213d8f00980000ee000000",[[Z99Z99Z99Z99Z99Z63LQZ57IIQZ57FLMZ16LQZ38AFIMRZ14FIQZ37(:CILQZ14FIMRZ37;(ILMRZ12FCIMRZ36L)&FLMRZ12A.ILQZ36H%%<LMSSRRRRRQQQQ!Q,%IIMRZ04#Z30A%7BKMRQRRRRRRRRRRI(&CIMRZ04$Z27++L)7A@@@?@@@CCFFHIKQG.%7ILQZ04<JNNNNNZ11$Z08'+!IEG:?@???;::::::::??F<(ILMR!2222JJJJ24NPZ07$"&Z06'+!!!RH-0::::?@@@@@@@?5>FG(ELQJ2(224NNNN2222JNZ06$Z06'*Z04KA)++++++---.//00>FFHRMLK222224NNNN2222(4PZ07+>!!*'Z04KH,,.....-,,,+++++CFFFKSR2(222!4JNNN2222(2NPZ06-!!+'-Z04K@+/0333033000//.,0FFHFQJ2DDZ04NPTZ05((2NZ05+>!!++Z04KE,.35865555553530/,CFFFIRRRRZ04TTPZ07%4Z05-!!+*-Z04K:,3055386666668663,/FFHFMRRMQ!!!TPJ)Z04&Z07+-!!++>!!!KC+03BJJB58666655;530,CFFFHRRRQ!!!TPJ&,!!!$Z07+>!-++!!!KG/.35<ABB888666;EJG<5./FFFFLRRMQ!!PP!&'Z11+>M>++!!!KA,.BTJ;08;86668;A?B;/3,@FFFFQRRQ!!PP!&$)Z10+FM0--KMKG,.0?PUUJ?598689808BNG/..FFFFKRRQMUNT!!&&Z10+IL>->LMK?,0593APUTE59897AJTUUG03,@FFFFQRRRTNT!!&$Z10+KLFC>KQE,.389?EPUUJ3995BUUTD;895.-FFFFKRLRTNU!!&$'Z09-CRIFIKK0,/55BUUTG<59888?JUUJA8;50,@FFFHQLTTN!!!&$'Z11QLIHRE)./68AJB;59;999990ARUUG595.-CFFFLSTPP!!!&$'Z12QMHKK+./59=*=A?;;;;;;;;95APJ9950,>FFFHQTNT!!!&$'Z13MMHSE+038;;;?????????;;?=*=A:63.,CCFFRUNT!!!&$'Z13QQMGE..368:;??<BDDDCA?;;;66;760.+@EEGTTNU!!!&$(Z14RK'(<-05699;AB(%%%(BA?;;::7850,0GGGSTTTZ04&$)Z15?&&63.0589?B%"""""%B?;986863/,CGGMD()DZ04&&Z167&&,A,0369?A#"""""#<A;986630,;GGKG&$$$)!!&$'Z17)',G0.059;B<%####7B?;86650.-EGGRG&$$$)!!&&Z18E<AHE+038;?BD<<<DD?;986530,AGGGTJ'&&&.!!$)Z20>-H3-059;;ABBBA??;76650..EGERTTB.,<!!&'%Z17#Z04>C,0369;;;;;;;986653/,BGEGTT!O44O!'&!##Z15$"&Z04G6,0368999999866650,5GGEPTT!414O&'!!$$Z16%Z06G)./0355555555550.,CGEKTT!!4144&Z04(Z243+./00033333330/,?GGEST!!O11OZ31G)+++++++,,,...,-EGEKTT!!411OZ32PRJJGECBA;6/,,)?GEGTT!!!411OZ34TTTTTTTTTSPRJJECRUZ04O114Z46TTREZ084Z99Z99Z99Z99Z99Z61]],3,15},
{"pet25","부엉이","ffffffecd4f8ebbcfee2b8d1adc5d5b8b9cfc8b1d79bb1c1e5a7d7c8a3e3c88ffed08fc5b2a2c8b189d8a388c16d99a3cf7edfaa7bcda180c59e7cc19a7cbc9778b89676b69476b59375b49274b39074b0707c989271b58d71af9969c98a6dae8e6da1856ba18964a17a5e96755c8770548d6f5588675c804e58636b4f88664d7b5c437654416b523b6a4143544e37654a35624134563a2b4822192c83007f0000c6000000",[[Z99Z99Z99Z99Z99Z99Z81#0ONZ56$7MMQZ17NZ38KLMOZ16MMQZ36K0KMORRQQZ11KKOQZ36F(EORSRRRRRRRRRQQQRMEKMOZ04##Z29M0.CGGKKLMMNOOQQRRRRF(KMOR!!!$+Z27,/L.CA??????AAACDEEEGLC(CMNQZ04)1=IIIIJZ10#Z07,,,!<6L>ACCCCAAAAAAA??>>K00MMOR!))')IIII))=IJZ06#"$Z05,$/!LLNG45678>>?AAAAAAA>GKF.KMR=&'))1IIII))'))IZ06%!!3!!,$,Z04M:344444444445556EGHLBCOI'''))1IIII))')&1JZ07,!!!,,Z04ME4666777766655444EGKKNRM)&''!!!=JJI!!'''&=JZ06/!!,,3!!!LK75CFFA99998987764>GHKKRL=LZ05IPPZ06&&=JZ04,@!,,,Z04MC4;CCEC:;;:;:?FIE84EHKHLRSRRZ04PPJZ14,!!,,/!!!MH5577988;;;;;:?CCEA5>HHKGNQQOZ04PJF+!!!#$Z07,/!!,,3!!NLA4FQNNNRE:;;;ACA<7774EKHGKQQQQ!!!PPC$/!!!(Z07,3!,,,!!!NG46HSUUUSC;<<8HTTRNLC58GGHGMQQRSSTJPF$+Z11,3!,,/!!OL95;6EUTUO;?<??<NUUUTI65DKHGKQQRNNTJP!$$+Z10,@!,,/!RME47;?EU)=S<A??A;RUSUH:<67GGHGMQRROTJP!!$$Z10,@!,,/MOK559;8-FLICACCCA<LT%PG<;84DKGGKQQSSPJT!!$$Z10,@!,,3MMC4798---BAAEFBFFCALLF8B?966GGHGMRRTPJT!!$$Z11@!,,/LH4579<<88?AB--%-BFC?8---B;74CKGGKQRTJPTT!$$+Z13,/GL/679;;???AB---%BIA??8-8<;965GGHGMRTJPRS!$$+Z13,/>S8479:;;;<?AB--BJC??<???;;974AGGGKRTJSMNT$$+Z13,,@QL478:;;;;<?C--JE??<;;;;;;9754EEGKTPJTMST$$Z15/@06<589::;;<?ABFF??<;::;;;:9748HKKTUPPSMT!$$Z15/3++?678:;;;;;<?A<?<;;;;:;::864ELKNOEFPRNU!$+Z166++6?579:::?AAAAAAA?::;:::974ALKLL+$$0MRU$$+Z16?+/0F578:?A9....0006A>:;:9865GKHRC+$$+ETM$$Z18B6;LC4896.((((((((%(:A;:874CKKLTE++++CU+$+Z20@3G567(%(((((((((((0;:857HKHRUN5//4!!$+Z18#!!!/@C49<.(((((((((((%.;64EKHLTT!===J!++!##Z15#"$Z04E568A0(((((((((.<<84?KHHST!!1)1!$$!!"#Z16#Z06C477?6....((.9A;865FKHMTT!11)=.$!!!#(Z23M4677;????<<?>8774CKHHTT!!1))=Z31C/444445567777756HKGOTT!!1)1JZ31RHHEDCA<7644433/DKHKTT!!!1&1JZ32TTTTTTTSRQNMLHEGGERUZ041)1Z43TTTTTSKHZ0711Z99Z99Z99Z99Z99Z99Z82]],1,15},
{"pet26","박쥐","fffffff0c9f9dcb4f3dc99e0adb5cf6abfc5bd8ee48092a9c67dd0ac75c5a672c2a06eba9e6bb875779f9c69b69b69b29a68b19968b09c68ab9868af9867af9867ae9866ae9766af9763af9666ac9464ab7b6594915ea78a5ca07d57927b508f7a4b90764a89704582595666614a79623e76504a674d3d654243525f39745c347051356545375b4434583f345356306a4c2f5c3c2f4e43264e2f223c8300840000b0000000",[[Z99Z99Z99Z99Z99Z99Z86KLZ58DQZ13GKZ39#$!GGLQZ12DKZ30IFIPZ06$NFGKQZ11FDKLZ27IIIFFHOZ06=4MKQZ11IGKLZ25IIIINIHFFNZ04I(*MLRRQQQQQQL!!P?DKKQZ04##Z16IIIINNLNNHFFO!!!=+<KLQLLQQQQQQQQO(-MGKZ04##Z05IHPZ08NHNOQGDGOOIFC,DH,?>>>>>???@BCCDKI-*FKKLZ04&)=EEEHHIPZ07SNF&CGGDKPON@@S=@?<>>>>><<:::::<<@?;MGKQ!!&&&)//=))=HPPZ06S+"=RKGDKPOPNNOG0.2::<<>>>>>>><:BD,FLKQ&&&&&/EEE)&&&/ENZ05S=&OPOLGDLPPPOMA++++++,,,,--..0@BCAFILC&&&&)/EEE)&&&&)HNZ04PIPPIPMGGDMSSOD.,.00..----,,,+.BBBDTOG&&&)FNHEEEF/)&&&/HS!!!PIONIPNGGGGMSL?,0122221222211.,?BCBDR=)=NSSSUJJNQQQF=)&=J!!!SINNNPOGGKKLMD--11276866666661-0BBCBLQRTSPPSSJJMROPOSPF=Z04SININNPLGKLQG>,16??979867962121,?BBBDQQRSSSMOJJRSPS&=SNSZ05IIINOOMGKLLC,.1?AC@696679<?@<2-.BBBBKQMSSMKSEPRSOS==PIPZ05NCC!0IOGLRG6-2;<9;<;99996?@A@61,>BBBDQQTOKMJEOOSOOSPIISZ05S++!(<SMSM@,0212336<9799;;63<;3--BBBBKQQTRRJHOPPOONNIISZ06(!!((DSOD.-0?FDII@2;;;;;1;;6232,>BBBCQQRUSHJOPONNNNIISZ06(!!((,SK?,13;OUUUUC3;;;<FSPD@?1.-BBBBKQQTUEJOPNSNIIINZ07(!!(((GC,-19<@@>?FG;;<2GUSSUS>62,>BBBCQQRSESOOS5!NHINZ10(((D:+03;444<;11;;7<?>7<AF<;3.-ABBBKQRJESNS<$!!FHPZ11((>?+01<*%%4>8?<<>.;;<<44>;62,:BBBDLTJHSSS$$Z16((+M+.294444<2@MGKFA7<4%%*<62.,?BAAQUEJ!!!$#Z16((,?>,26;<<<;;2@??F>7;44+4<72.+>BCDUUEJ!!!$$Z17(,%11.2677;77;133.69;<<<<961-.CDDTUJJU!!!#$Z18*%*>-12677767;;;;9799777930,@DDQD**=!!!$#%Z18,((>1-13667687769777797731-8DDDM($$$+!!$#Z19<*+@A+1157797767697677862.,ADCMM(%%%+!!#%Z20@?-B8-126777877679667631,>DDDTT,(((3!$$Z20$!!(+@,02676999668879732--CDCMU!=<;=!$$!#Z18##Z04>2-1366776796677631,?DCDTU!/')J!$!!"#Z17##Z05@+013366676666632-0CDCRU!!'')/$!!!#Z262,11222222233310,@DCGUT!!''/,Z31C*+,,--..011111,9DCCTU!!/''EZ33C??>;1.-,++++++ADCLTT!!'''HZ33UTTTTTRRLGDDA@@AACTU!!!/''EZ42UUUUUTLCKZ06''Z99Z99Z99Z99Z99Z99Z82]],2,15}},
{{"pet27","사자","ffffffffffc2ffffabffff7ffff7a7fff23bffd863faf4abf9e991fbd764f9ce5ff3e18fdfdb9af6c556e9c461f4ba47ebb94df1b14ee9b044e6ac41dabb65bfbb8fd2ab58dea941dca741d5a749dba640d9a540dba23dd6a43ed5a23ecda145d69940cd983cbe9542d0884bb4802fa18f68967e47a1742f9d682c92662c81643c8b5a208157257952246e4b245a4e3b773416533b2444382e291b17000041000100000000",[[Z99Z99Z99Z99Z54++Z54,!!!(+Z53++!!!,6!!!++Z48-*)*****--,+Z34)Z11&$$$&&&&&&$$*-Z33)#Z09&$&&))!!!*&--*$$&-Z31))Z08&&-!!!?!!UTZ04***$)Z39-8A;;8DHKLLQSSZ048-$*!!$)Z329/12ADHOONMKLLLQSS!!!;8*-!))Z30/6&#-,9POKMNMLLLLLLQSP>1:A000Z30,26$#)/DNNNMKJJLLLLLLP6*((5!2//2Z27,/DK6-8FOPONMMMMMKLLLPG##)(/!!/,(,Z25,0;KNOKFFFFIJKMMMNONOPPH*$-/9SS!!,(+2Z22(02DPMNK>>>>>>>BBCCCCFFFJK8DCKOQS!!,((2Z20+,02PPMMI>BCCCCCCCCCCB@>9CMPNOLILSS!!+((4Z18+(22!SOMMD11144555>>>>B>>FFFONKJJKSS!!!(((4Z11)Z05,/,2!POMJ414441111111111CFFFMOJKKJPSZ04((+Z10#)Z040,02!PPMMC1599999999554415FFFFOMJKJLSS!!!(((,!!)Z06))!!!FFA08!PPMI1499:::9999999951CFFFJOJKKJSSZ04(,(2!#)Z09IBEF8!PPOK@199<<<<<:<:<<:9945FFFFOMKKJOSZ05(,/!$)Z09JFEFD!PPMF159=<<<<<<<<<<<<991CFFFJOKKKKSSZ04+,(2!-Z09JFFIDPPOJ94959??=<<<<<<<<==945FFIFOOKNLSSZ05(,,Z11MMMIDPPMD199LK9<?=<<<<==?<5991CIIIIKNQPPSSZ04,,(Z12FIIMPOI4499LTQD9<=<<==99DLD959FJD+5CFLPSSZ04+((2Z112IIPPKC199?5@QULC<=<=@FLTQD9<5FJ0/CCCCFLSZ04(((0Z110DKPNF149<=DLTTL@<==9KUTF5=?=?CIC14>CFCCCNZ04((,Z11,;KOK9159=?QTI?5<=<<=@ITTI@?@@DF>1414>CB11D!!!,(,Z11,/ION145:?877;@@=<<<==9@LTF<@CFC1155411/1(,!!!/,,Z12,DMSC199=866;?????==?@@67EB@CFF211455/-0,8QQ!2,0Z12/2ISO199<????@@@@@@@@?@877;@@FD888211++CCLQ782,2Z05)Z06,,DD8@49:<==@@CDDDDCC@@?@@??@CDDDDD8200CHQ7".808Z132;+(;559:<=?DD....6DC@?=<===@@IKDDDDJFCLQG77G78Z136;,(2C499<=CG)#####)8C?=<<::9CKF,,8FMFFTT7G777GZ13-82,/F549:=CD.)#####.D==<:954FKA(((2PU!!!77G77777Z12-D;DPF199=?CD7....7DC=<<991CIKF,((4TUZ04768777".Z126DDSP449:?@CFFDDDFC@=<:944FIIOH;DQQTT!!!/(2Z17)6ANSF199<?@?@@C@?@?=<991CIIKSQQQQQTT!!,(,Z19)0ISN4499<=??????=<<:945FIIPOQQQQQQ!!,(+Z16)Z04&0PSI15999::<::<<::951FIFMPNPPSTZ04(+Z17#)Z04&8SS5145599999999991>IIIPMOPPSU!!!(+Z18)Z06).LK121111111144441FIFMOMPOPT!!!((Z27)&8PPOKIIFFDC=941@FFISPPONP!!(((Z30-78LSUSSPSSPPPOMIFOSPPZ04((Z04)Z29&-6LSSPMMNPSSSPMPZ12$#Z31)-7LSSOPSSSSZ15)-Z34*GQSPLG6*$&**)Z53)*Z99Z99Z99Z89]],3,20},
{"pet28","호랑이","fffffffefedaffffb1fbf7afffff82fcf4a2fffe5bffff00fded85fee371fedc6cfedb63fdd663fcd263fac653eee6a6edd172f0c761eac664e5bf62e8be57e1b859dcb960dbb65ddab45bd8b967d7b35bc4bf89deb153d6b25ad5b15ad3b059ecab4fd4ac52daa251ceac56caa854c99f4abc9c53a59b71df8757bc893bb08a40b08134a58644a27932887c50966c268f65227a654070542f3b2b219f001100006f000000",[[Z99Z99Z99Z99Z99Z56%Z58%#Z59%Z113/-,3Z51//-,.-+Z11-/6!!!$%Z32/6363Z16+-/3>'%Z30//CMKKZ20.-2:Z29./C=1;KORRRRRRRZ13..-3Z26-./6;##1ORRRRRRRRRRRRRRRHDGKZ04-+.6Z23.-/.6!1=GCGGGGGKKMOOQQQRI##;GMZ04-++6Z21-+/-3!!SN>CCCC>>>>>>>>>CCF1#1KMZ05--,6Z20./-3Z04L6>>CCCCCCCCCCC>>KH1HMRZ06--,6Z18/-//Z04OF,3333336667777>KKMRTTRZ07---6Z10$1Z05.F36!!!OL44555554443333/DKKKORRQRZ07-.,6Z09#%Z04/GSSZ04OC4889999999888846KKKKQRRQZ08.//!!$%Z05'Z05GTST!!!OK389::::::::999884DKKKMRRQQZ07..-6!$%Z11EPNS!!!OG48:<<<<<:::::::956KKKKQRRQZ08.3/!%1Z10C72+5!!OHSSH:<<<<<::<<<<<983>KKKMRRQRZ07//.6Z11-C?2+8!OL5LNF<@<@<<<<<<@?<<FNNKKMKQRRRZ08.33Z10+.GF2HSTOF358::9E:?<<<<@99@?HSPCMMMHKOQRZ07//.Z09-&6CNSPSSL48<9:HTUS:@<<<9HH:?99A7KOA,DKKMZ07..-6Z07-+.!CLSCTO:4@SNFSTSUP7@?<SUUS:@998GO6BKKKKGGZ05/--6Z07.+3!FC-LTG38:SSLF77FN<?9HSHNTH<HHEFMK0BBGKKGBKZ04..3Z07+/!!C./OO548:?;;;EA<9?<<?797EFNTSEHKBBBBBBGBB/C!!!3/3Z06,-!!!.-3LO/589?;JJ@A@A??<<@AA@;EHHELK0BBBBB0.0+/S!!3/3Z063Z04..FG!G39:<@<@AAAAAAAAA@AJJJ@?EMK:>BBBB0+76PUP!6/6Z05%2Z04+>GGGN559<??AAAEFGGFEAAA@;;AAAHKFHF>B0+,KMPI==60>Z10-/!7G22F5989<@AFHFE;HHHEAA??@AAEHHLLHHCC>KPSI#1I;EZ104!!>:**;99NHA?FI1#####=HEA<<<:<AANQFHLLRKKTUIIII=IZ13;E+*2F5SSH<FI#####"#=H@?9<F<8GQH**2HQMOUU=II==IIZ12*:;+2N:9<<@AHI=11%%1IF@@NSS57LQE***+Z06=I===11Z12;HFF!H/89<AAFHHHHHLFA@<ENN4GOON2++FUUZ04;3>=I=#1Z122G>>!859:<AAAEFFEAA@<<9547LNNTPHNSSUU!!!0.7Z17$2C3KN/89:<@AAAAAA@<<:984GNNQTSSSSPUU!!/,3Z19$*C7M@489:<<<<<<<<<<994:NNLTU!!SSP!!!.+-Z16%Z04$*CCL4889999999:::9954LNLQUUZ07/+-Z17$1Z04$'5LA/45588899999883CNLNTTZ08+-Z26'2NE?5544333333434LNLRUI'Z05,+,Z28%=TTTTSQONNLHFE9GLLOTUZ06++Z3212;!!!UTTTTTTTTOLRZ07+Z05%Z29''''Z25$$Z32'''''Z58$$$%%'''''%%Z99Z99Z99Z99Z99Z67]],1,20},
{"pet29","독수리","ffffffffffb7fbf6aeffff7ffbf19cfff866ffff00f8e78afee469fada69fad265f6cb5ef8b756e7d897e4cd8ddec691e7c568e1bf68deb65bdcae59e0a644cdbb80d1ab62cba65dc3aa6ac3a05caaaf93ca9e52d88c58c09c59bd9b5bbd9b56bb9652b69759b49253a6905ea4864ca07e418c7e5595733f89734782734c7f6a3f77684275623c6b62496f5a376658375d56415a4b31433f3b2a2525da000000000f000000",[[Z99Z99Z99Z99Z99Z51+%Z59*'+Z57-'*2#$Z49'*Z04-,*#$Z49+%+Z0540Z09+-++**Z09-Z05$Z08**2Z09+'Z13,+*+,+Z12**+-!!#$Z06*%+Z118;ORORZ06++*,-Z18**-/Z06*'+Z13OKKHHRT!!!,*,,!!!PPZ17+,-Z05+Z07*Z07HHMNKHKRD---!!!QQQQQQQQQQQQQQPQZ06+',-Z09+'*Z07H/7:KNHHKF5!!!CDFJJJLMNNPQQQQQNNNZ05+**-Z08**Z09@/01ENMKKOT!F8@@@@@@CCCDDFFFFNPPPZ06-+.!!RKHODFZ10N70107KPKKOSI;CCDDDDDDCCCC@9CJQQPZ074BMOKKKKKRZ10NH70701ENNOPF3888899;;?@@@@EHHNQPQZ05ROOMMKKHHMTZ07$!!!LL:0710:QPJ88998888888883;HHHJQQPQ!!ROKMNKC1107RTZ07#$!!!LN:007MQND8;;;;;;;;;;;988FJJHNQQQ!!MLNK@1010:/7Z08$Z04JLN@:PQPJ8;?@@@???;;??;;8@JJHJQQQSQMK:101707K$#Z135JMNPQQN@89;?;;@?????@@@;8FJJHNQQSPPK00710:NN:&Z13-=LMNQPF8FMMMNMC?@?CDB?;;8@JJHJQQSSPQM701HQLQUZ14-4BMNQL;8HTUUUQDCC?FTTRMJ@8FJJJQQSSQNQK:KPJONZ14+,-4!PNF8?9HUTULDDDDBOUUUTF9@JLI9=GNSQNPQNLMS4.Z13,,-4!NI89?AFU<OPIIIGDRUOTD??9FL3-666GLQQNLMQ=-.Z14--4!LC8;?>>ERI66=BGILT<RDB@?EI6.6=B66BIQMT!---Z14--.LF89;@>>>F6666.6GIJJ>>>CCDG6..666B6.GT!!-,-Z14,-.L;8;;?BCF66666666GG@71>DCFB..66....-*6!!2,,Z14,--!D3;;??ACB666666.=IDC@AACGB...666,+-2KT!4,-Z14,,-4!89;??@ADFB6666BNFCAA@ACGG995...*2BFR<<.--Z08$Z06-498C8;;??@ADFD66=PFCC@@??ADFBABA5426GOO""738Z15-48):?9;??@@ACDB6NGCC@?????ACJLDFDGI6GTO<<<<:Z1658)3D8;;???BDDDGGDDA@?????;CNF23;GIGNUO<H<<<Z163?22F@8;??B71777:::@A???;;9GN;)))8Z05<<<<<<<Z14&8D9II3;;@7/11111///@A?;;8CJLF2,2FTTZ042.<<<"/Z14)955!?8;;/11111111/1@?;98IJJSHDHRTT!!!-+2Z20&4-6L39A:111111111/:?;8DJINTRROOOTT!!+*Z22&44DD8;A:/11111//:A;99IJISU!!OOO!!!+*-Z18$Z04&46F89;@;:::777:A;;8FJIPUUZ07+*,Z18$#Z05&2FD38899;??AA?;;8?JIJTQZ07+*Z28$)FGF@;;988888843GJGQU:&Z05**Z30$0KQUTSSPPNLIGFFGGJTZ06***Z33$&)Z06SSSSSNGPZ06**Z04#Z32&&&&Z23#Z34$$$&&&&/Z56$$$$$$$$$Z99Z99Z99Z99Z99Z69]],2,20}}}
local imageIds={pet0="rbxassetid://106714702386095",
open_jar="rbxassetid://139215578120380",
blue_sherd="rbxassetid://104324217246249",
swirl_marble="rbxassetid://132293544605940",
pet26="rbxassetid://106407888796157",
pet16="rbxassetid://87645546070210",
pet19="rbxassetid://82656792875746",
pet12="rbxassetid://78857283415742",
jug_handle="rbxassetid://125442679744791",
pet1="rbxassetid://134299475626472",
return_compass="rbxassetid://102194102505822",
pet24="rbxassetid://108446899591638",
pet17="rbxassetid://88787918474847",
SharedGem="rbxassetid://115528636421783",
smoke_glass="rbxassetid://84522681032702",
pet6="rbxassetid://94576508452960",
pet2="rbxassetid://75344133287786",
pet29="rbxassetid://111236333781658",
pet8="rbxassetid://84799098670035",
pet28="rbxassetid://88485559953456",
grand_seal="rbxassetid://98150764423279",
pet9="rbxassetid://110981561713981",
Coin="rbxassetid://120343933172177",
pet25="rbxassetid://120466810259422",
pet5="rbxassetid://95509958400977",
pet27="rbxassetid://110630285597393",
founder_badge="rbxassetid://81567887010446",
pet3="rbxassetid://83301316227260",
pet4="rbxassetid://138376911032361",
pet18="rbxassetid://103159900672251",
pet13="rbxassetid://108139740336614",
pet21="rbxassetid://120882046741551",
spiral_bit="rbxassetid://78873728025769",
pet22="rbxassetid://103112281499640",
hanging_bail="rbxassetid://115793616350788",
pet15="rbxassetid://108168181479821",
pet14="rbxassetid://117252163141884",
prototype_head="rbxassetid://137195140478395",
pet20="rbxassetid://135681349815336",
pet11="rbxassetid://118199462112609",
coin_jar="rbxassetid://83995295930501",
rusted_coin="rbxassetid://133126744069887",
patrol_lantern="rbxassetid://72191199258328",
open_compass="rbxassetid://130055409117850",
magnet_needle="rbxassetid://133514956415371",
pet10="rbxassetid://89579394806557",
power_coil="rbxassetid://80752880484684",
bearing_dial="rbxassetid://136579924820958",
clay_foot="rbxassetid://124999343898157",
crankshaft="rbxassetid://121235044499405",
brass_key="rbxassetid://82697355735654",
brass_tank="rbxassetid://93021334993682",
amber_grip="rbxassetid://125156502696324",
pet23="rbxassetid://136124355510338",
pet7="rbxassetid://82648358338674",
antique_gear="rbxassetid://87756580083185",
founder_sealplate="rbxassetid://122300978593637",
slotted_lid="rbxassetid://95591321217225",
drive_spindle="rbxassetid://121371742065065",
laurel_frame="rbxassetid://95435581621021",
braided_wick="rbxassetid://118165151457089",
enamel_shade="rbxassetid://114032196324437",
wick_lamp="rbxassetid://82384387741837"}
local cache={}
local alphabet="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local decode={}
for i=1,64 do decode[string.byte(alphabet,i)]=i-1 end
local function decodeRGBA(s)
 local ok,data=pcall(function()
  return game:GetService("EncodingService"):Base64Decode(buffer.fromstring(s))
 end)
 if ok then return data end
 local target=buffer.create(180*180*4)
 local off=0
 for i=1,#s,4 do
  local a,b,c,d=string.byte(s,i,i+3)
  local v=decode[a]*262144+decode[b]*4096+decode[c]*64+decode[d]
  buffer.writeu8(target,off,bit32.rshift(v,16))
  buffer.writeu8(target,off+1,bit32.band(bit32.rshift(v,8),255))
  buffer.writeu8(target,off+2,bit32.band(v,255))
  off=off+3
 end
 return target
end
local function fullImage(id,known)
 local asset=script:FindFirstChild("Art_"..id)
 if not asset then return nil end
 local data=decodeRGBA(asset.Value)
 assert(buffer.len(data)==180*180*4)
 if not known then
  for pos=0,180*180*4-4,4 do
   buffer.writeu8(data,pos,0)
   buffer.writeu8(data,pos+1,0)
   buffer.writeu8(data,pos+2,0)
  end
 end
 return data
end
local petStyle,petStyles="Original",{}
local function previewPet(...)
 local module=game.ReplicatedStorage:FindFirstChild("PetPreview")
 if not module or not game.ReplicatedStorage:FindFirstChild("PetModels") then return false end
 return require(module)(...)
end
local function picture(p,item,known,x,y,d,fallback,style)
 if item[1]:match("^pet%d+$") and previewPet(p,item[1],x,y,d,style or petStyles[item[1]],known) then return end
 local key=item[1]..(known and "+" or "-")
 local pixels=item[4]:gsub("Z(%d%d)",function(n)return string.rep("!",tonumber(n))end)
 local function at(i)
  local index=string.byte(pixels,i)-33
  if index==0 then return nil end
  if not known then return "000000" end
  return item[3]:sub(index*6-5,index*6)
 end
 local label=rect(p,x,y,d,d,nil,0,0,1,"ImageLabel")
 label.Name=key
 local url=imageIds[item[1]]
 if url and not fallback then
  label.ScaleType=Enum.ScaleType.Fit
  label.ResampleMode=Enum.ResamplerMode.Default
  label.ImageColor3=known and Color3.new(1,1,1) or Color3.new()
  label.Image=url
  task.delay(8,function()
   if label.Parent and not label.IsLoaded then
    label:Destroy()
    picture(p,item,known,x,y,d,true)
   end
  end)
  return
 end
 local ok=pcall(function()
  if not cache[key] then
   local okHD,data=pcall(fullImage,item[1],known)
   local resolution=180
   if not okHD or not data then
    resolution=60
    data=buffer.create(60*60*4)
   for i=1,60*60 do
    local hex=at(i)
    if hex then
     local off4=(i-1)*4
     for j=0,2 do buffer.writeu8(data,off4+j,tonumber(hex:sub(j*2+1,j*2+2),16)) end
     buffer.writeu8(data,off4+3,255)
    end
   end
   end
   local img=game:GetService("AssetService"):CreateEditableImage({Size=Vector2.new(resolution,resolution)})
   img:WritePixelsBuffer(Vector2.zero,Vector2.new(resolution,resolution),data)
   cache[key]=img
  end
  label.ImageContent=Content.fromObject(cache[key])
 end)
 if ok then return end
 -- Studio configurations without editable images use the same palette and mask.
 label:Destroy()
 for row=0,59 do
  local start,prevColor=0,nil
  for col=0,60 do
   local c=nil
   if col<60 then c=at(row*60+col+1) end
   if c~=prevColor then
    if prevColor then rect(p,x+start*d/60,y+row*d/60,(col-start)*d/60+.25,d/60+.25,prevColor) end
    start,prevColor=col,c
   end
  end
 end
end
local currency={{"Coin","Coin","fefbc7f9f0abfdf190fbeb8bf8e68ffae57ff4dc84feef52fde066fada5efad45dfad240f4d361f7cb53faca3bf7be3ae8c661e4b74ef0b037eea934eca130e0a53acaa659e59632e38f23cb9142d9911ddc8127c87e26c77222c56b28c3632ec15c34be5d2abd5633a47a3ba26327b154267d551ab24e31aa4c29a8462b9a46176a44159c37177b360e612d11580c06412517261316110207010100000132000100000000",[[!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!SRHEEEEEHMR!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!TME(#"###$$$&(8HR!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!TM8"""$%*.((('.-*'2ER!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!P8""(''''*.%%%%.111-*2H!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!RF#"(,/'%%'*.222.--0114+*ES!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!P;"#,+*+'2;FLLLLLLF>5001..*;R!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!H3"#.,**3FLNNNKKKKLNONF<0**.*7H!!!!!!!!!!!!!!!!!!!!!!!!!!!RF4"$%&'2ENNKIIIIIIIIDIJNOF3**/*#R!!!!!!!!!!!!!!!!!!!!!!!!!RF6"$%&$2LNJIIIIIIIIIIDDDDGNL;,,#"(R!!!!!!!!!!!!!!!!!!!!!!!!F:##'%$2NLIIDDIIIIDDDIIDBBBBLO;*'"%F!!!!!!!!!!!!!!!!!!!!!!!F4(#.%$2NKDDIKNKJFFJJGABDIDBBAJO;$&$,M!!!!!!!!!!!!!!!!!!!!!M11#(('(LLDIKFE8((&##(ELDABDIAAAJO8$('7R!!!!!!!!!!!!!!!!!!!!>:(&'%'FNDKF8/+)**'%#""&FJGJBIAAALL(((,H!!!!!!!!!!!!!!!!!!!H0/#(&%8NDKM2*0464/'%$$#""E88KBIA@AOF'''7R!!!!!!!!!!!!!!!!!!3)$&'&(GJBKPPHE8/4<<3'$$#"#828LBD@>CO8'&,H!!!!!!!!!!!!!!!!!H'.#..'8NBBDIJOPQME24<<2$$#81488LDA==LF.('9R!!!!!!!!!!!!!!!!E42$+**FJBDIAAA7>OQPE2<<3$83+/488JD>=@O7,/0M!!!!!!!!!!!!!!!R7-'',*2LBADDAD9566;HQM86<>3/;/,38EDA==L@,0-?!!!!!!!!!!!!!!!H00'+,*7LAADAB>5993*-;PP8>;*EQ;*38IBD=9CL1007R!!!!!!!!!!!!!!F04'//+>G@BDAB9797+---7PH8**;P8.8#FCB@9=N9011M!!!!!!!!!!!!!!?<7'0-/FC=BBBA5992---0'EF38'*''8&"&JBB99L?041F!!!!!!!!!!!!!S>50*//0G@=DBB=597,--0*#HP872%%;2$#"8JB=9GL150>S!!!!!!!!!!!!R<51*.*3G@=DBB=593,---#E8HQ8728?7%$##JD>9@L4.*<R!!!!!!!!!!!!R<64+.'/L>=DBD=593--0'8;$&MQ8385?7$&"8K@9@N7'*7R!!!!!!!!!!!!R<<7+.'/G>=BBB=593-0-8E$#'/OPHPE4?.%#2KA=>N7**5P!!!!!!!!!!!!R>:1+,'.G>9BBB=593,-4E'#%/07H8FQ86<'%&JA=>N9'*4P!!!!!!!!!!!!R<66+/./@@9ADB@599+0L(#&+10E('-HP2<3'%FB=@L9/*4M!!!!!!!!!!!!S?6:,040>C9>DBB6993E;;(*10;8$0-1PF3<+'EC=AL6654M!!!!!!!!!!!!!?<?2-107G99BBB=75EE3(;<18;%----;Q861*EC=AL6664P!!!!!!!!!!!!!H<<1+10/F=9ADBA4@L.2;3:@E-0--0+3OH/6+EA@GF5:65P!!!!!!!!!!!!!M:<6*0/+;C9=DBDF82;8/?;F1----+36@Q84/EA@J@5:59R!!!!!!!!!!!!!P<<:/,/,2G=;ABL8*##7?4F7-0--+3997OF03FAAL;::4>S!!!!!!!!!!!!!!F<?7*/.';C;=KF*&#*-4F;,.,.279994JP33JAGL34:1F!!!!!!!!!!!!!!!M?<6+.&%(G@;LH$#'/18F6977999975=DQ;8KBL@.%(1H!!!!!!!!!!!!!!!R?<<1''$$8J=GQH&,44E9799977757@BAOFEIDL3'''6P!!!!!!!!!!!!!!!!O<<<.'&"$;G;GQH.13F95555557=BBBBLPKBN;.%'.?S!!!!!!!!!!!!!!!!R??>4$'"&$EGAJQH;HIBA@===@BDBABIKKDKF34%(4O!!!!!!!!!!!!!!!!!!O<<</$(&#&FGAJPOIAABBBDBBBABDKIIIKL3:<3*?S!!!!!!!!!!!!!!!!!!RF?<</'#$$'FJBDBIIDBBBABBDIIKIIIKL86<<94O!!!!!!!!!!!!!!!!!!!!P???<-%$'''EKDDIIIIKIIIKKKKIKIKL84<<<1?S!!!!!!!!!!!!!!!!!!!!!O?<<<-'''**8JKIIIIIIKKKKKKKKNF25<:<3:R!!!!!!!!!!!!!!!!!!!!!!SL???<-'.,,*2EKKKIIIKKKKKKNJ;2..9<36O!!!!!!!!!!!!!!!!!!!!!!!!RL?G?<-,.++,,2;FKNKNNNNKD82..*'*36H!!!!!!!!!!!!!!!!!!!!!!!!!!RL???<1/.++41/.28;;;;8221:.'*(/6L!!!!!!!!!!!!!!!!!!!!!!!!!!!!RL???G6-..44555/'''.56::<3'.1<O!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!RL?F??<1-0456:2%'%(:::::7/6?P!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!SO????G>4--15(&&(&3:6416?LR!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!PL?GLGG?<511////146<?LPR!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!ROL?GGLLLG??????LLLOR!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!RPOLLLLLLLOLLOOPP!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!RPOOOOOOPPR!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!]]},
{"SharedGem","SharedGem","ffffffe3e9e9eae1edd1e1dee6dde7e4dbe6dedbe3e2d9e5e1d9e4e1d8e6e1d8e4e1d7e4e0d7e3dacfe8d2c1e8c9e1dec9dfddccc6e2ccbce5c6b6e5c4b3e5c2b2e0addfd3b0c8d48bc2bf71b9b6c4b0e3c0b0e0bcaae7b2a6e9af9eeaa09cdbb293e4a696e3a595e39f92dd8c7bd77491b23695997366ce526a98695aca5a54a14e559235507b5643b542427d3949743a417a3341702c3e6b2a32670000d7000100000000",[[Z73+Z59+&Z58+$$Z564+*$&Z29$6Z244/*.$$Z26$$/<Z2400),.&&Z24$$/57Z230/0*,,.&$Z21&$$'4=6Z230/0,,,,.'$&Z18&$&'.774Z23400-,,,,.)$)Z16$$))&3=706Z22040.,,,,,.)$&Z13$$$)'&.77706Z210/44.*,,,,,.,$&Z11$$')''&3=7757Z210044.),,,,,,,.$'Z09$$''''&.777776Z214044.),,,,,,,+.$&Z06$$$)''''&3=77774Z210444/*,,,,,,,,.'$>Z04+"')''''&-77777705Z190/444/*,,,,,,,.'/>CZ04/$''''''&0=7777706Z1940444/*,,,,,,.'/@@@Z045$'''''&-777777757Z1944444/*,,,,,.'/@C@@Z04>''''''&3=77777777Z19/4444/*,,,,.'/@CC@CZ04>/&''''+57777777=5Z184/44440*,,,.'/@CCC@CZ04?0&'''&3=7777777706Z16J0044440*,,.'/CCCCC@CZ04>6'''')577777777746Z13MMMJ0444440,,.'/CCCCCC@CZ04>>.&'&3=77777777757Z11LMMMPG0444440,.'3CCCCCCC@CZ04>>/&')5777777777=7=Z10LLLMMPA0544444.&3CCCCCCCC@CZ04>>4&&/=77777777===5Z10MLMLMM70000000)3CCCCCCCCC@DZ046>6''577777777====4<Z05TT!!MJLLMMFEEB>=754CCCCCCCCCC@CZ046>>-/=77777=======5=!!!TTST!!J;MMMPMKKIIFFFECCCCCCCCCD@C!!!>6>?005555557777===6<!TTSTTT!!J8GMMPRLIIIFFFFCCCCCCCCCC@D!!!>5?>@FEEEAAC??>=====?MTTTTTT!!M9:MMRRPKKIIFFFECCCCCCCCD@C!!!>6?>FKKKKKKKKKKKKKKKLPTTTTST!!J98GMPRRMKIIIFFFCCCCCCCDD@C!!!>6>>FIIIIIIKKKKOOOOLJPTTTTST!!J988GMPRRLKIIFFFDCDDDCDDD@C!!!?>>?IIIIIIKKKKKOOOL:JRTTTTST!!MG888JMRRROKIIFFECDDDDDDD@C!!!>>>CIIIIIKKKKOOOOOG8JRTTTTST!!!MG888JMMPROKIIFFDDDDDDDD@D!!!>>>EKIIIKKKKOOOOOM98JSTTTTSZ05MG8882%%9POKIIFECDDDDDD@D!!!?>>FKIIIKKKOOOOOM:88JSTTTQZ07M;1%%%%%:POKIIFDDEDEEE@D!!!?>>FKIKKKKOOOOMJ:88:NRTSQZ09M9%%%%%%JPKKIFEDEEEEE@D!!!?>?IKKKKKOE399G:88:TPQQQZ119#%%%%2MUMKIIFEEEEEEA:!!!?>CKKKKKOA%%%%188;TPQQQZ12%#%%%%2MUSLKIFEEEE;;;;;!!@>EKKKKOI%%%%%%8;TPQQQZ14%#%%%9NPRSOIIFEG;;;;;;;;C>FKKKKOI%%%%%%:UPQQQZ16%2%9::JMRROIG;;;::;;;;;GAIKKOOOI%%%%%%:TQQQZ18JM;88:JMRM;;;:8119:;;;;;JOOOOMJ2%22%#GTQQZ20UJ888:JPJ;:8112112:;;;HNOOOMM:82###GTQQZ22PJ888:MJ:2112111119;;HTROMJ:888GJJSQQZ24PG888:G:12111112%:;;HTUPJ:888JUTTQQZ26PG888::11111112%:H;HTUJ8888JUPQNQZ28MG88::11111112%:H;HTN8888JTPQQQZ30MG8::111111121:H;HH:888JTPSQQZ32M::;%1211112%:H;HH:88NSPQQQZ34MG;:1%2122%2;H;HH::NSPSQQZ36MG;;9%1%1:HHH;H;:NSQSQQZ38M;;H:2:HHHHHHH;NTQQQQZ40M;;HHHHHHHH;;SUQQQZ43M;;HHHTHH;;TTQQQZ45M::NUUH:;TTQQQZ46SJ:NUU;;TSQQQZ48RJNUTHTSQQQZ50PMUTRRNQQZ52MSSPQQZ55SRZ92]]}}
local equipped,owned,petPage={}, {},1
feedback=nil
local petLab=require(game.ReplicatedStorage:WaitForChild("PetPanel"))
local function effects(item)
 local _,_,value=petLab.summary(item[1])
 return ({"온도 상승 속도 −","지상 냉각 속도 +","과열 피해 −"})[item[5]]..(value>0 and value or item[6]).."%"
end
local function equip(item,style)
 local id=item[1]
 if not owned[id] then return end

 if not table.find(equipped,item) and #equipped>=3 then feedback="먼저 한 마리를 해제하세요";draw();return end
 feedback=nil
 remote:FireServer("equip",id,style)
end
local barTop,barCenter,barLength,bulb
local function sides()
 local wide=compact and not portrait
 local step=wide and 46 or compact and 58 or 81
 local x=wide and 113 or compact and 14 or 23
 local originalTop=wide and 65 or compact and 68 or 82
 local y=1 -- canvas is already inside CoreUISafeInsets
 local zoom=wide and .60 or compact and .71 or 1
 local mid=x+37*zoom
 barCenter=wide and mid+26 or mid
 barTop=originalTop+(wide and 1 or 3)*step+78*zoom+(compact and 6 or 13)
 if not wide then
  rect(canvas,mid-6,y+21,12,step*3,DARK,3)
  rect(canvas,mid-3,y+21,6,step*3,"A97A49",2)
 end
 for i,name in ipairs({"펫","유물","로비","상점"}) do
  local bx=x+(wide and (i-1)%2*52 or 0)
  local by=y+(wide and math.floor((i-1)/2) or i-1)*step
  local b=btn(canvas,name,bx,by,74,78,function()show(name)end)
  if compact then obj("UIScale",b,{Scale=zoom}) end
  if i<=2 then dot(b,5,1,64,DARK);dot(b,9,5,56,NAVY) end
  emblem(group(b,i==4 and 5 or 9,i==4 and -2 or 3,i==4 and 1 or .875),name)
  rect(b,2,49,70,28,DARK,6);rect(b,4,51,66,23,i==4 and GOLD or NAVY,4)
  text(b,name,6,50,62,24,17,i==4 and DARK or WHITE)
 end
 local right=rect(canvas,w-(compact and 135 or 181),portrait and 70 or compact and 9 or 16,154,190)
 if compact then obj("UIScale",right,{Scale=.8}) end
 local buff=btn(right,"Pet",0,0,154,61,function()
  for rank,items in ipairs(pets) do
   for _,v in ipairs(items) do
    if owned[v[1]] then petStyle=petStyles[v[1]] or "Original";petPage=rank;show("펫 장착");return end
   end
  end
  petPage=1;show("펫 장착")
 end)
 rect(buff,0,0,154,60,"24305F",13);rect(buff,3,3,148,54,"E4CBFF",10)
 text(buff,"펫  "..#equipped.." / 3",0,1,154,21,14,"522A98")
 for i=1,3 do
  local x=16+43*(i-1)
  dot(buff,x,20,35,"6C43AA")
  if equipped[i] then picture(buff,equipped[i],true,x-1,19,38)
  else emblem(group(buff,x+8,27,.31),"펫") end
 end
 local bag=btn(canvas,"Bag",portrait and 111 or compact and 230 or 176,h-(portrait and 207 or compact and 70 or 104),257,78,function()show(tier==1 and "주머니" or "가방")end)
 if compact then obj("UIScale",bag,{Scale=.76}) end
 local palette=packs[tier]
 local full=usedSlots>=capacity()
 rect(bag,40,12,214,61,"18294D",15)
 rect(bag,43,15,208,55,palette[2],12)
 rect(bag,46,18,202,49,palette[4],9)
 pouch(group(bag,0,1,1.2),tier)
 text(bag,full and "가득 참" or (unlimited() and "무제한 가방" or palette[1]),77,19,91,25,16,full and "B01B40" or "18335C")
 text(bag,usedSlots.." / "..limitText(),165,19,77,25,16,"18335C").TextScaled=unlimited() or capacity()>=100
 gauge(bag,86,46,151,usedSlots/capacity(),full and "FF525A" or palette[2])
end

local gs=game:GetService("GuiService")
local upper=obj("ScreenGui",root,{Name="DTCWalletBar",ResetOnSpawn=false,DisplayOrder=ui.DisplayOrder-1,ScreenInsets=Enum.ScreenInsets.None,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local walletRow=rect(upper,0,0,356,50)
walletRow.Name="Balances"
local walletScale=obj("UIScale",walletRow,{Scale=1})
local function wallet(x,i)
 local a=rect(walletRow,x,0,173,50)
 a.Name=i==1 and "Personal" or "Shared"
 card(a,14,2,159,46,EDGE)
 obj("ImageLabel",a,{Name=i==1 and "Coin" or "SharedGem",Position=off(-2,-2),Size=off(54,54),BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit,Image=imageIds[currency[i][1]]})
 local title=text(a,i==1 and "기본 재화" or "공동 보석",47,10,75,27,14,i==1 and "FFE1A2" or "E0CAFF")
 title.Name="Label"
 rect(a,124,14,1,22,EDGE).Name="Divider"
 local n=text(a,"0",126,7,41,34,21)
 obj("UITextSizeConstraint",n,{MaxTextSize=21,MinTextSize=7})
 n.Name="Balance" n.TextScaled=true
end
wallet(0,1)
wallet(183,2)
local function positionBalances()
 local inset=gs.TopbarInset
 local screen=upper.AbsoluteSize
 local gap=8
 local x=inset.Min.X+gap
 local free=math.min(screen.X,inset.Max.X)-x-gap
 local height=inset.Height
 if height<24 or free<120 then
  local margin=gs:GetGuiInset()
  x=margin.X+8
  free=screen.X-x-8
  height=48
  walletRow.Position=off(x,margin.Y+4)
 else
  walletRow.Position=off(x,math.floor(inset.Min.Y+height/2))
 end
 local small=free<258
 local wide=small and 97 or 173
 local width=2*wide+10
 walletRow.Size=off(width,50)
 walletRow.Shared.Position=off(wide+10,0)
 for _,pane in {walletRow.Personal,walletRow.Shared} do
  pane.Label.Visible=not small
  pane.Divider.Visible=not small
  pane.Balance.Position=off(small and 50 or 126,7)
  pane.Balance.Size=off(41,34)
  for _,child in pane:GetChildren() do
   if child:IsA("Frame") and child.Size.X.Offset>110 then
    if not child:GetAttribute("NormalWidth") then child:SetAttribute("NormalWidth",child.Size.X.Offset) end
   end
   if child:GetAttribute("NormalWidth") then
    child.Size=off(child:GetAttribute("NormalWidth")-(small and 76 or 0),child.Size.Y.Offset)
   end
  end
 end
 local scale=math.min(1,(height-8)/54,math.max(1,free)/width)
 walletScale.Scale=scale
 if inset.Height>=24 and math.min(screen.X,inset.Max.X)-inset.Min.X-gap*2>=120 then
  walletRow.Position=off(x,math.round(inset.Min.Y+(height-50*scale)/2))
 end
end
local function refreshBalances()
 upper.Enabled=ui.Enabled and modal~="로비"
 walletRow.Personal.Balance.Text=cash.format(coins)
 walletRow.Shared.Balance.Text=tostring(gems)
end
gs:GetPropertyChangedSignal("TopbarInset"):Connect(positionBalances)
upper:GetPropertyChangedSignal("AbsoluteSize"):Connect(positionBalances)
ui:GetPropertyChangedSignal("Enabled"):Connect(refreshBalances)
ui.Destroying:Connect(function() upper:Destroy() end)
positionBalances()
refreshBalances()


local function snow(p,x,y)
 for i=0,5 do
  local branch=rect(p,x-16,y-16,32,32,nil,0,i*60)
  rect(branch,14.8,1,2.4,16,"F6FFFF",1)
  rect(branch,10.5,5,7,2.3,"F6FFFF",1,42)
  rect(branch,14.5,5,7,2.3,"F6FFFF",1,-42)
 end
 dot(p,x-2.5,y-2.5,5,"FFFFFF")
end
local function vitals()
 local size=portrait and .87 or compact and .81 or 1.18
 local bottom=portrait and 149 or compact and 6 or 23
 local height=math.floor((h-bottom-barTop)/size)
 barLength=height-62
 local p=rect(canvas,barCenter-46*size,barTop,92,height)
 obj("UIScale",p,{Scale=size});p.Name="Vitals"
 rect(p,0,0,43,24,DARK,7)
 hpNumber=text(p,"100",0,0,43,24,16,"FF929C")
 heatPlate=rect(p,49,0,43,24,DARK,7)
 heatNumber=text(p,"0",49,0,43,24,16,"8AEFFF")
 local base=34+barLength
 rect(p,8,26,27,barLength+15,DARK,12)
 rect(p,11,29,21,barLength+9,"9D354E",9)
 rect(p,13,31,17,barLength+5,"491C3C",8)
 hpFill=rect(p,14,34,15,barLength,"FF4059",6)
 hpFill.ClipsDescendants=true
 rect(hpFill,2,0,4,barLength,"FF9DA6",2,0,.16)
 for i=1,4 do rect(p,12,33+barLength*i/5,19,2,DARK,0,0,.36) end
 heart(p,4,base-4,35,DARK);heart(p,7,base-1,29,"FF3459");dot(p,11,base+2,5,"FFDAD6")
 rect(p,58,26,25,barLength+21,DARK,12)
 rect(p,61,29,19,barLength+18,"E6FBFF",10)
 rect(p,65,32,11,barLength+15,"215379",6)
 tempFill=rect(p,66,base,9,12,"28C7FA",5)
 for i=0,10 do
  local y=33+barLength*i/10
  local width=i%5==0 and 12 or 7
  rect(p,78,y-1,width+2,4,DARK,1)
  rect(p,79,y,width,2,"EEFAFF",1)
 end
 dot(p,49,base-14,43,DARK);dot(p,52,base-11,37,"DEFAFF")
 bulb=dot(p,55,base-8,31,"098CD6")
 snow(p,70.5,base+7.5)
end
local function requestFocus()
 if not ui.Enabled or modal or input:GetFocusedTextBox() or not me:GetAttribute("MineReady") then return end
 local ch=me.Character
 local root=ch and ch:FindFirstChild("HumanoidRootPart")
 local hum=ch and ch:FindFirstChildOfClass("Humanoid")
 if not root or not hum or hum.Health<=0 or root.Anchored or hum.SeatPart or ch:GetAttribute("FocusUntil") then return end
 local state=hum:GetState()
 if state==Enum.HumanoidStateType.Freefall or
  (hum.FloorMaterial==Enum.Material.Air and root.AssemblyLinearVelocity.Y<0
   and state~=Enum.HumanoidStateType.Swimming and state~=Enum.HumanoidStateType.Climbing) then return end
 remote:FireServer("focus")
end
local function depthGauge()
 local size=compact and .84 or 1.16
 local inset=portrait and 18 or compact and 113 or 42
 local short=compact and not portrait
 local scale=short and .76 or portrait and .86 or 1
 local bottom=portrait and 220 or compact and 10 or 28
 local gap=compact and 29 or 35
 local head=108*scale
 local available=h-bottom-head-gap-(portrait and 136 or short and 62 or 96)
 trackLength=math.floor(math.min(h*(compact and .32 or .38),portrait and 146 or 346,available-40*size)/size)
 local top=h-(trackLength+40)*size-bottom
 local cx=w-inset-59*size
 local stack=rect(canvas,cx-77*scale,top-head-gap,154,head/scale)
 obj("UIScale",stack,{Scale=scale})
 do
  local up=btn(stack,"Up",0,0,154,49,requestFocus)
  card(up,0,0,154,47,CYAN);emblem(group(up,10,5,.58),"Up");text(up,"올라가기",42,4,72,39,16)
  local keycap=rect(up,117,11,26,25,"163744",5)
  text(keycap,"B",0,0,26,25,16,CYAN).Name="FocusKey"
 end
 local prog=btn(stack,"Progress",0,54,154,49,function()show("진행도")end)
 rect(prog,0,0,154,47,"101D27",8)
 rect(prog,3,3,148,41,"243541",6)
 text(prog,"최대 굴착",8,4,62,24,13,"D9E4EA")
 percentText=text(prog,"0%",70,3,76,26,17,"FFCF62")
 rect(prog,12,31,130,7,"0C1822",2)
 progressFill=rect(prog,12,31,1,7,"FFC34C",2)
 for i=1,9 do rect(prog,12+13*i,31,2,7,"243541") end
 local p=btn(canvas,"Depth",w-inset-52*size,top,60,trackLength+40,function() show("깊이") end)
 obj("UIScale",p,{Scale=size})
 rect(p,14,10,38,trackLength+19,DARK,11)
 local start=0
 for i,v in ipairs(zones) do
  local stop=math.round(trackLength*v[1]/total)
  local y=18+start
  local dh=stop-start
  local band=rect(p,18,y,30,dh,v[3])
  band.Name=v[2]
  if i>1 then rect(p,18,y,30,2,GOLD,0,0,.15) end
  for j=5,dh-6,20 do
   rect(p,20+(i+math.floor(j/20))%3*5,y+j,7,4,(i>2 and "FFAE36" or "D8BB95"),1,13,.34)
   if j+12<dh then rect(p,35-i%2*9,y+j+8,8,4,DARK,1,-16,.55) end
  end
  start=stop
 end
 for i=1,9 do
  local width=i==5 and 12 or 6
  rect(p,47-width,18+trackLength*i/10,width,2,WHITE,1,0,.28)
 end
 if not compact then
  for _,v in ipairs({{.26,"7CE0ED"},{.39,"D9C0FF"},{.63,"FF9861"}}) do
   local y=18+trackLength*v[1]
   rect(p,23,y,8,8,v[2],2,45);rect(p,32,y-3,5,5,v[2],1,45)
  end
 end
 rect(p,12,12,42,10,DARK,3);rect(p,15,13,36,6,"8ED865",2)
 local y=trackLength+2
 for i,c in ipairs({DARK,GOLD,NAVY,"F25525","FFAA28","FFF5A6"}) do
  local n=(i-1)*3
  dot(p,14+n,y+n,38-2*n,c)
 end
 flag=btn(p,"Marker",-80,0,140,54,function()show("진행도")end)
 rect(flag,53,25,71,4,CYAN,2)
 rect(flag,-17,3,93,48,"101D27",8)
 rect(flag,-14,6,87,42,"243541",6)
 rect(flag,-11,13,3,28,CYAN,2)
 depthText=text(flag,"0",-6,21,78,25,17,WHITE)
 layerText=text(flag,"지각 · km",-6,8,78,15,11,CYAN)
 layerText.Name="CurrentLayer"
 portraitMarker(flag)
end
local recipes=require(game.ReplicatedStorage:WaitForChild("RelicRecipes"))
local chosen={}
local function relicWorkshop(a,bw,tab,list,ink,accent,paper,shade,white,raised)
 local count=#list-2
 local first,final=list[count+1],list[count+2]
 local done=seen[final[1]]==true
 local phase=(done or seen[first[1]]) and 2 or 1
 local result=phase==1 and first or final
 local needs=recipes[result[1]]
 local index,found={},0
 for j,v in list do
  index[v[1]]=v
  if seen[v[1]] then found+=1 end
 end
 local function fit(p,s,x,y,W,H,size,c)
  local l=text(p,s,x,y,W,H,size,c)
  l.TextScaled=true
  obj("UITextSizeConstraint",l,{MinTextSize=8,MaxTextSize=size})
 end
 local function toggle(id)
  if not done and seen[id] and table.find(needs,id) then
   chosen[id]=not chosen[id]
   draw()
  end
 end
 local small=portrait
 local cols=small and 3 or count
 local cw=(bw-44)/cols
 local rowH=small and 103 or 135
 local d=small and 65 or 97
 text(a,found.." / "..#list.." 발견",small and 166 or 222,16,small and 119 or 145,40,small and 14 or 19,ink)
 for j=1,count do
  local v=list[j]
  local id=v[1]
  local known=seen[id]==true
  local needed=not done and table.find(needs,id)
  local selected=needed and chosen[id]
  local row=math.floor((j-1)/cols)
  local x=(bw-math.min(cols,count-row*cols)*cw)/2+cw*((j-1)%cols)+4
  local W,H=cw-8,rowH-9
  local tile=rect(a,x,134+rowH*row,W,H)
  rect(tile,0,4,W,H,shade,14)
  rect(tile,0,0,W,H,selected and "13865F" or known and ink or shade,14)
  rect(tile,3,3,W-6,H-6,white,11)
  rect(tile,6,6,W-12,H-12,selected and "87E8AB" or known and accent or paper,9)
  if known then dot(tile,(W-d*.87)/2,8,d*.87,white).BackgroundTransparency=.45 end
  picture(tile,v,known,(W-d)/2,3,d)
  rect(tile,5,H-29,W-10,24,white,8)
  fit(tile,known and v[2] or "???",7,H-29,W-14,24,small and 13 or 15,ink)
  if needed then
   dot(tile,W-26,3,23,ink)
   text(tile,selected and "✓" or known and "+" or "?",W-26,2,23,23,16,white)
   if known then btn(tile,"Add_"..id,0,0,W,H,function() toggle(id) end) end
  end
 end
 local y=small and 344 or 274
 local shelf=rect(a,22,y,bw-44,small and 94 or 99,"F4D291",14)
 for j,v in {first,final} do
  local W=(bw-58)/2
  local box=rect(shelf,5+(j-1)*(W+4),5,W,small and 84 or 89,white,11)
  local known=seen[v[1]]==true
  local size=small and 57 or 83
  picture(box,v,known,2,(small and 1 or 3),size)
  text(box,j==1 and "1차 복원" or "최종 복원",size,small and 4 or 10,W-size-2,24,small and 13 or 16,"9A5127")
  fit(box,known and v[2] or "???",small and 3 or size,small and 54 or 37,small and W-6 or W-size-3,26,small and 14 or 18,ink)
  if small then text(box,known and "완료" or "미복원",size,27,W-size,20,12,known and "15845A" or "947663") end
  if known and not small then star(box,W-23,20,"FFA31E") end
  if not done and v==first and known then btn(box,"Add_"..v[1],0,0,W,83,function() toggle(v[1]) end) end
 end
 local Y=y+108
 local W=bw-44
 local H=small and 192 or 142
 local panel=rect(a,22,Y,W,H,ink,15)
 rect(panel,3,3,W-6,H-6,"633739",13)
 local have,filled=0,0
 for _,id in needs do
  if seen[id] then have+=1 end
  if seen[id] and chosen[id] then filled+=1 end
 end
 local ready=filled==#needs
 local all=have==#needs
 local state=done and "복원 완료" or phase==1 and "1차 조합" or "최종 조합"
 text(panel,state,8,6,100,28,17,"FFD474")
 local note=done and final[2] or not all and ("미발견 재료 "..(#needs-have).."개") or ready and "조합 준비 완료" or "재료를 눌러 넣어 주세요"
 fit(panel,note,106,6,W-120,28,15,white)
 local D=small and 54 or 72
 local start=small and (W-(#needs+1)*(D+5)-22)/2 or 17
 for k,id in needs do
  local picked=seen[id] and (done or chosen[id])
  local slot=rect(panel,start+(k-1)*(D+5),43,D,D,picked and "FFE2A5" or (seen[id] and "9B6E54" or "D9AC82"),10)
  picture(slot,index[id],seen[id]==true,3,3,D-6)
  if not picked and seen[id] then
   local image=slot:FindFirstChildOfClass("ImageLabel")
   if image then image.ImageTransparency=.38 end
  end
  if not picked and seen[id] then dot(slot,D-21,0,21,ink) text(slot,"+",D-22,0,22,22,19,"FFF6C0") end
  if not done then btn(slot,"Slot_"..id,0,0,D,D,function()toggle(id)end) end
 end
 local endX=start+#needs*(D+5)
 text(panel,"→",endX-2,43,25,D,20,"FFE5A5")
 local out=rect(panel,endX+23,43,D,D,"FFF5CD",10)
 picture(out,result,seen[result[1]]==true,2,2,D-4)
 local B=small and 128 or 161
 local button=btn(panel,"Combine",W-B-(small and (W-B)/2 or 17),small and 119 or 51,B,52,function()
  if done or not all then return end
  if ready then remote:FireServer("restore",result[1])
  else for _,id in needs do chosen[id]=true end draw() end
 end)
 raised(button,0,0,B,51,(done or not all) and "C4B2A1" or ready and "72E8A0" or "FFBF46",ink,13)
 text(button,done and "완료" or not all and "재료 부족" or ready and "조합하기" or "자동 배치",0,0,B,50,18,ink)
end

local function book()
 local isPet=modal=="펫" or modal=="펫 장착"
 local names=isPet and petLab.names or ranks
 local colors=isPet and {"66C9FF","83EE77","52E9CF","7E9CFF","D494FF","FFCE47"} or {"FFCD67","80E695","51D0FF","CF92FF","FF913E"}
 local tab=isPet and petPage or page
 local list=isPet and pets[tab] or rows[tab]
 local cols=portrait and 2 or (#list<=6 and 3 or 4)
 local count=math.ceil(#list/cols)
 local bw,bh=portrait and 370 or 728,portrait and (160+count*121) or 472
 if not isPet then bh=portrait and 680 or 560 else bh+=44 end
 local z=math.min(1.15,(w-16)/bw,(h-16)/bh)
 local a=btn(canvas,"Dialog",(w-bw*z)/2,(h-bh*z)/2,bw,bh,function()end)
 obj("UIScale",a,{Scale=z});a.ZIndex=6
 local ink=isPet and "163663" or "512E32"
 local rim=isPet and "1078D2" or "C75725"
 local face=isPet and "24C5FF" or "FFAA29"
 local paper=isPet and "D5F5FF" or "FFF1CC"
 local shade=isPet and "9BD6F1" or "F1CE8A"
 local white="FFFFFF"
 local accent=colors[tab]
 local function raised(p,x,y,W,H,bg,edge,r)
  rect(p,x,y+3,W,H,edge,r)
  rect(p,x,y,W,H,ink,r)
  rect(p,x+3,y+3,W-6,H-7,bg,r-3)
  rect(p,x+7,y+4,W-14,3,white,2,0,.59)
 end
 rect(a,0,6,bw,bh-6,ink,24)
 rect(a,0,0,bw,bh-6,ink,24)
 rect(a,4,4,bw-8,bh-15,rim,20)
 rect(a,5,5,bw-10,bh-22,face,19)
 rect(a,17,7,bw-34,5,white,3,0,.44)
 rect(a,10,68,bw-20,bh-91,ink,15)
 rect(a,13,71,bw-26,bh-97,paper,12)
 local function title(t,x,y,W,sz)
  for _,v in ipairs({{-2,1},{2,1},{0,-2},{0,3}}) do text(a,t,x+v[1],y+v[2],W,44,sz,ink) end
  text(a,t,x,y,W,44,sz,white)
 end
 dot(a,14,11,53,ink);dot(a,17,14,47,isPet and "7954DF" or "284466")
 emblem(group(a,18,14,.72),modal)
 title(isPet and (modal=="펫 장착" and "펫 장착" or "펫 도감") or "유물 도감",65,14,portrait and 101 or 145,portrait and 21 or 29)
 if isPet then
  local effectsBtn=btn(a,"PetEffects",portrait and 222 or 575,18,portrait and 76 or 82,36,function()show("펫 효과")end)
  raised(effectsBtn,0,0,portrait and 76 or 82,34,"8659DF","49338A",10)
  text(effectsBtn,"펫 효과",0,0,portrait and 76 or 82,34,15,white)
  if not portrait then
   rect(a,225,16,151,42,rim,17)
   for i=1,3 do
    local x=232+(i-1)*48
    dot(a,x,19,36,ink)
    if equipped[i] then
     local current=equipped[i]
     picture(a,current,true,x-2,17,40)
     btn(a,"Remove_"..current[1],x-2,17,40,40,function()equip(current)end)
    else emblem(group(a,x+7,25,.35),"펫") end
   end
   text(a,feedback or "장착  "..#equipped.." / 3",379,13,193,46,feedback and 14 or 18,ink)
  else
   rect(a,163,20,54,32,ink,10)
   text(a,#equipped.." / 3",163,20,54,32,15,white)
  end
 else
  if not portrait then
   for j=0,2 do star(a,bw-126+j*20,37+(j%2)*-7,white) end
  end
 end
 local close=btn(a,"Close",bw-59,13,45,45,function()show(nil)end)
 raised(close,0,0,45,44,"FF5264","B13056",13)
 for _,r in ipairs({45,-45}) do rect(close,10,19,25,6,white,3,r) end
 local tw=(bw-38)/#names
 for i,name in ipairs(names) do
  local selected=tab==i
  local W=tw-4
  local b=btn(a,"Rank"..i,21+tw*(i-1),selected and 78 or 81,W,40,function()feedback=nil;if isPet then petPage=i else page=i end;draw()end)
  if selected then
   raised(b,0,0,W,40,accent,ink,11)
   rect(b,W/2-5,36,10,10,ink,2,45)
  else
   rect(b,0,2,W,37,shade,10)
   rect(b,0,0,W,35,white,10)
   rect(b,W*.23,29,W*.54,4,colors[i],2)
  end
  text(b,name,0,0,W,selected and 39 or 31,portrait and 14 or 17,ink)
 end
 if not isPet then relicWorkshop(a,bw,tab,list,ink,accent,paper,shade,white,raised) return end
 local styles={"Original","Shiny","Golden","Core"}
 local sw=(bw-38)/4
 for i,style in ipairs(styles) do
  local width=sw-5
  local tabButton=btn(a,"Style_"..style,21+sw*(i-1),133,width,34,function()
   petStyle=style
   feedback=nil
   draw()
  end)
  local selected=petStyle==style
  local fill=({"B5D7FD","88FAF8","FFD35D","FF8753"})[i]
  rect(tabButton,0,0,width,34,selected and ink or shade,10)
  rect(tabButton,3,3,width-6,28,selected and fill or white,8)
  text(tabButton,style,0,0,width,34,portrait and 13 or 17,ink)
 end
 local cw=(bw-38)/cols
 local ch=portrait and 121 or count==1 and 210 or 155
 local d=math.min(ch-49,cw-22)
 for j,item in ipairs(list) do
  local row=math.floor((j-1)/cols)
  local n=math.min(cols,#list-row*cols)
  local x=(bw-cw*n)/2+((j-1)%cols)*cw+4
  local known=(isPet and owned or seen)[item[1]]==true
  local worn=table.find(equipped,item)
  local active=worn and (petStyles[item[1]] or "Original")==petStyle
  local W,H=cw-8,ch-11
  local tile=rect(a,x,178+row*ch+((not portrait and count==1) and 48 or 0),W,H)
  local tint=active and "75EF98" or accent
  rect(tile,0,4,W,H,active and "159B6B" or shade,16)
  rect(tile,0,0,W,H,known and ink or shade,16)
  rect(tile,3,3,W-6,H-6,white,13)
  rect(tile,6,6,W-12,H-12,known and tint or paper,10)
  local cx=W/2
  if known then
   dot(tile,cx-d*.46,8,d*.92,white).BackgroundTransparency=.49
   star(tile,19,22,white)
   star(tile,W-20,H-53,white)
  end
  rect(tile,cx-d*.32,d-4,d*.64,7,ink,4,0,.8)
  picture(tile,item,known,cx-d/2,4,d,nil,petStyle)
  if active then
   dot(tile,W-35,4,32,ink);dot(tile,W-32,7,26,"14CA72")
   rect(tile,W-29,20,10,4,white,2,44);rect(tile,W-24,17,16,4,white,2,-49)
  end
  rect(tile,5,H-35,W-10,30,white,9)
  local labelWidth=W-75
  local name=text(tile,known and item[2] or "???",9,H-35,labelWidth,30,15,known and ink or "627697")
  name.TextScaled=true
  obj("UITextSizeConstraint",name,{MinTextSize=9,MaxTextSize=16})
  if not known then
   rect(tile,W-67,H-33,58,26,"637998",8)
   text(tile,"미보유",W-67,H-33,58,26,13,white)
  end
  if known then
   if isPet then
    local badge=active and "해제" or worn and "변경" or #equipped==3 and "가득 참" or "장착"
    rect(tile,W-67,H-33,58,26,active and "10AD67" or worn and "8659DF" or #equipped==3 and "6583AD" or "097BD4",8)
    text(tile,badge,W-67,H-33,58,26,13,white)
    local total,best=petLab.summary(item[1])
    local chip=math.min(W-46,104)
    rect(tile,6,6,chip,24,"653DBC",8)
    local caption=text(tile,petLab.names[best].." · 합성 ×"..total,9,6,chip-6,24,13,white)
    caption.TextScaled=true
    obj("UITextSizeConstraint",caption,{MaxTextSize=13})
    btn(tile,"Fuse_"..item[1],0,0,W,H-36,function()petLab.pick(item[1],show)end)
    btn(tile,"Equip_"..item[1],0,H-36,W,36,function()equip(item,petStyle)end)
   end
  end
 end
end
local catalog=bagCatalog
local indices={["Chromite"]=59,["Sapphire"]=13,["Bornite"]=8,["Obsidian"]=20,["Tanzanite"]=63,["Ruby"]=12,["Chalcopyrite"]=7,["Fluorite"]=31,["Unobtanium"]=96,["Spodumene"]=38,["Rutile"]=57,["Cassiterite"]=9,["LapisLazuli"]=21,["Moonstone"]=41,["Rhodonite"]=43,["Apatite"]=45,["Aquamarine"]=16,["Magnetite"]=6,["Wolframite"]=55,["Aragonite"]=49,["Dioptase"]=70,["Vanadinite"]=71,["Serpentine"]=77,["Amethyst"]=14,["Malachite"]=22,["Quartz"]=15,["Diamond"]=10,["Opal"]=40,["Bismuth"]=48,["Turquoise"]=24,["Halite"]=33,["Stibnite"]=51,["Wulfenite"]=72,["Muscovite"]=78,["TigersEye"]=28,["Jadeite"]=25,["Labradorite"]=39,["RedStoneOfAja"]=99,["Silver"]=2,["Zircon"]=64,["Sodalite"]=29,["Silmaril"]=98,["Arkenstone"]=97,["Mithril"]=89,["Orpiment"]=75,["Energon"]=94,["Dilithium"]=93,["Calcite"]=32,["Rhodochrosite"]=42,["Beskar"]=92,["Andalusite"]=68,["Ilmenite"]=58,["Uru"]=86,["LevitationStone"]=95,["Gypsum"]=34,["Spinel"]=65,["Molybdenite"]=52,["Cinnabar"]=50,["KyberCrystal"]=91,["Garnet"]=18,["Kryptonite"]=88,["Adamantium"]=87,["Platinum"]=60,["BlackTourmaline"]=37,["Azurite"]=23,["Chrysoberyl"]=67,["Sulfur"]=30,["Shattuckite"]=84,["Hemimorphite"]=83,["Pyromorphite"]=82,["Tremolite"]=81,["Iron"]=3,["Pyrite"]=4,["Heliodor"]=62,["Lepidolite"]=80,["Scheelite"]=56,["Peridot"]=19,["Crocoite"]=73,["Prehnite"]=76,["Sphalerite"]=53,["Realgar"]=74,["Iolite"]=66,["Epidote"]=69,["Galena"]=5,["Vibranium"]=85,["Orichalcum"]=90,["Kyanite"]=36,["Morganite"]=61,["Agate"]=26,["Gold"]=0,["Biotite"]=79,["Topaz"]=17,["Jasper"]=27,["Amazonite"]=44,["Cobaltite"]=54,["Emerald"]=11,["Celestite"]=47,["Chrysocolla"]=46,["Copper"]=1,["Barite"]=35}
local single={Iron="rbxassetid://87043874399409",Lapis="rbxassetid://134222295965989",Emerald="rbxassetid://79337180482562",Diamond="rbxassetid://100448513074265"}
local atlasImage="rbxassetid://94274475553839"
task.spawn(function()
 local assets={atlasImage}
 for _,id in pairs(single) do table.insert(assets,id) end
 local provider=game:GetService("ContentProvider")
 pcall(function() provider:PreloadAsync(assets) end)
end)
local function mineralIcon(cell,ore)
    if ore.terrain then
     local icon=rect(cell,7,3,46,46,nil)
     local base=color(ore.hex)
     local function face(points,shade)
      local c=base:Lerp(shade>0 and Color3.new(1,1,1) or Color3.new(),math.abs(shade))
      for _,q in points do rect(icon,q[1],q[2],q[3],q[4],c:ToHex(),q[5] or 3,q[6] or 0) end
     end
     face({{4,9,37,31,7}},-.45)
     face({{6,9,32,27,6}},0)
     face({{6,6,33,13,5},{10,23,9,4,2},{23,28,5,4,2}},.25)
     face({{10,8,17,3,2}},.55)
     return icon
    end
    local ix=indices[ore.mesh]
    local img=obj("ImageLabel",cell,{Name="Mineral",BackgroundTransparency=1,
     Position=off(7,3),Size=off(48,46),ScaleType=Enum.ScaleType.Fit,
     Image=single[ore.key] or atlasImage})
    if not single[ore.key] then
     img.ImageRectSize=Vector2.new(100,100)
     img.ImageRectOffset=Vector2.new(math.round(ix%10*102.4)+1,math.round(math.floor(ix/10)*102.4)+1)
    end
 return img
end

local hydrated=false
local function showPickup(ore,amount)
 local previous=ui:FindFirstChild("OrePickup")
 if previous then previous:Destroy() end
 local bar=rect(ui,0,0,240,54,"142746",14)
 bar.Name="OrePickup"
 bar.ZIndex=80
 bar.AnchorPoint=Vector2.new(.5,.5)
 bar.Position=UDim2.fromScale(.5,.72)
 obj("UIScale",bar,{Scale=math.clamp(ui.AbsoluteSize.X/950,.78,1.18)})
 obj("UIStroke",bar,{Color=color("FFD066"),Thickness=2})
 rect(bar,5,5,44,44,"FFF4D6",10)
 local img=mineralIcon(bar,ore)
 img.Position=off(6,6) img.Size=off(42,42)
 local label=text(bar,ore.label,57,5,120,24,17,WHITE)
 label.TextXAlignment=Enum.TextXAlignment.Left
 label.TextScaled=true
 obj("UITextSizeConstraint",label,{MaxTextSize=17,MinTextSize=9})
 text(bar,usedSlots>=capacity() and "감정사를 찾아가세요" or "가방  "..usedSlots.." / "..limitText(),57,28,142,19,13,"BAD9FD").TextXAlignment=Enum.TextXAlignment.Left
 text(bar,"+"..amount,177,6,56,42,24,"FFD066")
 local tween=game:GetService("TweenService")
 tween:Create(bar,TweenInfo.new(.16),{Position=UDim2.fromScale(.5,.68)}):Play()
 game.Debris:AddItem(bar,2)
end

local equipment
-- A tool can appear twice when the selected family is fully purchased.
-- Reuse its two viewports across inventory refreshes instead of reloading meshes.
local previewCache={}
local prefetched={}
local function previewSource(id)
 local folder=game.ReplicatedStorage:WaitForChild("MiningToolPreviews",20)
 local source=folder and folder:WaitForChild(id,10)
 if not source then return end
 local untilTime=os.clock()+8
 while #source:GetChildren()<(source:GetAttribute("PieceCount") or 1) and os.clock()<untilTime do
  task.wait(.08)
 end
 return source
end
local function prepareOffers(gear)
 for row in workshop.tracks do
  local id=workshop.offer(gear.levels,row)
  if id and not prefetched[id] then
   prefetched[id]=true
   task.defer(function()
    local source=previewSource(id)
    if not source or not pcall(function()
     game:GetService("ContentProvider"):PreloadAsync(source:GetChildren())
    end) then prefetched[id]=nil end
   end)
  end
 end
end
local function toolIcon(a,kind,x,y,side)
 local item=workshop.tools[kind]
 local row=item.row or 0
 local bg=({[0]="FFF0C4","D9F4E4","D7ECFF","FFE7C5","EAE1FF"})[row]
 side=side or 44
 local frame=rect(a,x,y,side,side,bg,11)
 local key=if side==44 then "slot"..row elseif side>54 then "active" else "offer"..row
 local view=previewCache[key]
 if view and view.Name~="Preview_"..kind then
  view:Destroy()
  view=nil
 end
 if not view then
  view=obj("ViewportFrame",frame,{Name="Preview_"..kind,Size=UDim2.fromScale(1,1),
   BackgroundTransparency=1,BorderSizePixel=0,Ambient=color("C9CBD8"),
   LightColor=color("FFF4DD"),LightDirection=Vector3.new(-.45,-.8,-1)})
  previewCache[key]=view
  task.spawn(function()
   local source=previewSource(kind)
   if previewCache[key]~=view then return end
   if not source then previewCache[key]=nil view:Destroy() return end
   local model=source:Clone()
   local roll=if row==4 then 32 elseif row==3 then -32 elseif row==1 then -32 else -23
   local angle=CFrame.Angles(0,0,math.rad(roll))*CFrame.Angles(math.rad(10),math.rad(-14),0)
   for _,mesh in model:GetChildren() do
    mesh.CFrame=angle*mesh.CFrame
   end
   model.WorldPivot=CFrame.identity
   local box,size=model:GetBoundingBox()
   local cam=obj("Camera",view,{FieldOfView=18})
   local distance=.5*size.Z+.505*math.max(size.X,size.Y)/math.tan(math.rad(cam.FieldOfView/2))
   cam.CFrame=CFrame.new(box.Position+Vector3.zAxis*distance)
   model.Parent=view
   view.CurrentCamera=cam
  end)
 else
  view.Parent=frame
 end
end
local function selectSlot(slot)
 if not equipment or not ui.Enabled or modal or input:GetFocusedTextBox() then return end
 local id=equipment.slots[slot]
 if id then remote:FireServer("quickSlot",slot) end
end
local numericKeys={Enum.KeyCode.One,Enum.KeyCode.Two,Enum.KeyCode.Three,Enum.KeyCode.Four,
 Enum.KeyCode.Five,Enum.KeyCode.Six,Enum.KeyCode.Seven,Enum.KeyCode.Eight,Enum.KeyCode.Nine,Enum.KeyCode.Zero}
input.InputBegan:Connect(function(key,processed)
 if processed or key.UserInputType~=Enum.UserInputType.Keyboard then return end
 if key.KeyCode==Enum.KeyCode.B then requestFocus() return end
 local slot=table.find(numericKeys,key.KeyCode)
 if slot then selectSlot(slot) end
end)
local function hotbar()
 if not equipment or not equipment.slots or modal then return end
 local count=#equipment.slots
 local span=compact and (portrait and w-20 or w-264) or w-900
 local zoom=math.min(compact and .82 or 1,math.max(250,span)/(count*70))
 local y=h-(portrait and 140 or compact and 132 or 85)
 local bar=group(canvas,math.floor((w-count*70*zoom)/2),y,zoom)
 bar.Name="ToolSlots"
 for slot,id in ipairs(equipment.slots) do
  local active=equipment.active==id
  local b=btn(bar,"Slot"..slot,(slot-1)*70,0,65,68,function() selectSlot(slot) end)
  local edge=active and "FFCE4B" or "526C89"
  rect(b,0,2,65,67,"0B1A31",11)
  rect(b,0,0,65,66,edge,11)
  rect(b,3,3,59,60,active and "493A29" or "192F4A",9)
  toolIcon(b,id,11,4)
  rect(b,1,1,20,20,edge,6)
  text(b,tostring(slot%10),1,1,20,20,15,active and "182A44" or "FFFFFF")
  local caption=text(b,id=="Master" and unlimited() and "전체 채굴" or workshop.tools[id].name,3,47,59,16,12,active and "FFE28B" or "FFFFFF")
  caption.TextScaled=true
  obj("UITextSizeConstraint",caption,{MaxTextSize=12,MinTextSize=7})
  b:SetAttribute("Equipped",active)
 end
end
local workshopTab,myRigLevel,confirmRig=1,1,nil
local function workshopPanel()
 local shop=workshop
 local gear=equipment
 if not gear then return end
 local id=gear.active
 local lv=gear.levels[id]
 local spec=shop.tools[id]
 local ink,white,teal,gold="172E4F","FFFFFF","107D76","FFCC46"
 local W,H=578,if workshopTab==1 then 515 else 449
 local z=math.min(1.39,(w-18)/W,(h-18)/H)
 local a=btn(canvas,"Dialog",math.floor((w-W*z)/2),math.floor((h-H*z)/2),W,H,function()end)
 a.ZIndex=6
 obj("UIScale",a,{Scale=z})
 rect(a,0,4,W,H-4,"0B1D36",23)
 rect(a,0,0,W,H-5,ink,23)
 rect(a,4,4,W-8,H-13,"3468A2",19)
 rect(a,10,62,W-20,H-78,"E7F2FC",13)
 local function label(s,x,y,bw,bh,size,c)
  local l=text(a,s,x,y,bw,bh,size,c or ink)
  l.TextXAlignment=Enum.TextXAlignment.Left
  l.TextScaled=true
  obj("UITextSizeConstraint",l,{MaxTextSize=size,MinTextSize=8})
  return l
 end

 local function action(key,title,x,y,bw,op,item,version,cost)
  local b=btn(a,key,x,y,bw,37,function()
   if op then remote:FireServer(op,item,version) end
  end)
  local fill=not op and "D9E6F1" or cost==0 and "85E5C7" or gold
  rect(b,0,2,bw,36,op and ink or "C0D1E1",10)
  rect(b,2,1,bw-4,32,fill,9)
  text(b,title,2,0,bw-4,34,14,op and ink or "476889")
 end
 label("도구 상점",24,10,165,44,26,white)
 rect(a,354,15,153,33,ink,13)
 if workshopTab==3 then
  obj("ImageLabel",a,{Name="SharedGem",Position=off(356,14),Size=off(35,35),BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit,Image=imageIds[currency[2][1]]})
  label("공동 보석 "..gems,390,14,116,34,15,"E0CAFF").Name="Balance"
 else
  dot(a,363,21,21,"CE810C");dot(a,365,21,17,gold)
  label(cash.format(coins).." 코인",392,14,110,34,16,white).Name="Balance"
 end
 local close=btn(a,"Close",521,11,42,40,function()show(nil)end)
 rect(close,0,2,42,40,ink,12);rect(close,2,1,38,36,"FA5366",10)
 for _,r in {-45,45} do rect(close,10,16,22,5,white,2,r) end
 local hint
 for i,title in {"장비 업그레이드","장비 구매","시추기 업그레이드"} do
  local x=20+(i-1)*181
  local selected=workshopTab==i
  local tab=btn(a,"WorkshopTab"..i,x,71,175,39,function()
   if workshopTab==i then return end
   workshopTab=i
   confirmRig=nil
   feedback=nil
   draw()
  end)
  rect(tab,0,0,175,39,selected and ink or "CDDFF1",10)
  text(tab,title,0,0,175,38,16,selected and white or "365678")
  if selected then rect(tab,32,35,111,4,gold,2) end
 end
 if workshopTab==1 then
  local owned=gear.slots
  local pos=table.find(owned,id) or 1
  rect(a,20,120,538,182,white,14)
  toolIcon(a,id,72,139,126)
  if #owned>1 then
   local function cycle(dir,x)
    local b=btn(a,dir<0 and "PrevOwned" or "NextOwned",x,182,34,42,function()
     remote:FireServer("toolEquip",owned[(pos-1+dir)%#owned+1])
    end)
    rect(b,0,0,34,42,"25588A",10)
    text(b,dir<0 and "‹" or "›",0,-2,34,42,28,white)
   end
   cycle(-1,30)
   cycle(1,206)
  end
  text(a,"보유 장비   "..pos.." / "..#owned,40,267,190,25,13,"46617F")
  label(spec.name,258,132,277,35,22)
  local master=id=="Master" and unlimited()
  local cost=not master and shop.upgrades[lv]
  label(master and "관리자 전용  ·  전체 굴착" or "장착 중   Lv."..lv..(cost and "  →  Lv."..(lv+1) or ""),258,172,269,24,15,teal)
  local speed=math.round(10/shop.interval(id,lv,me))/10
  local nextSpeed=cost and " → "..math.round(10/shop.interval(id,lv+1,me))/10 or ""
  label(master and "0.75초마다 64스터드" or "초당 타격   "..speed..nextSpeed.."회",258,196,276,22,15,"46617F")
  if not master then
   local power=math.round(shop.power(spec,lv)*shop.effects(me).power*100)/100
   local after=cost and " → "..math.round(shop.power(spec,lv+1)*shop.effects(me).power*100)/100 or ""
   label("타격 위력   ×"..power..after,258,218,276,21,14,teal)
  end
  action("UpgradeTool",master and "고정 성능" or cost and "강화   "..cash.format(cost).." 코인" or "최대 강화",258,245,278,cost and "toolUpgrade",id,lv,cost)
  rect(a,20,312,538,82,white,12)
  local price=not unlimited() and shop.bagPrices[tier]
  label(unlimited() and "관리자 무제한 가방" or "가방 용량",40,322,249,26,17)
  label(unlimited() and "용량 제한 없음" or capacity().."칸"..(price and "  →  "..shop.capacity(tier+1,me).."칸" or ""),40,350,228,26,15,teal)
  action("UpgradeBag",price and "확장   "..cash.format(price).." 코인" or "최대 용량",309,334,227,price and "bagUpgrade",id,tier,price)
  local rank=petLab.data.SpeedTier or 0
  local fee=shop.speedPrices[rank+1]
  rect(a,20,401,538,58,"DDF6F0",12)
  label("전체 장비 타격 속도  +"..shop.speedPercent(rank).."%"..(fee and " → +"..shop.speedPercent(rank+1).."%" or ""),40,415,259,28,16,teal)
  action("UpgradeSpeed",fee and "강화   "..cash.format(fee).." 코인" or "최대 강화",309,410,227,fee and "speedUpgrade",petLab.data.RigOwner,rank,fee)
  hint="전체 장비 강화는 이 부지에서 내 일반 장비에 적용돼요."
 elseif workshopTab==2 then
  for row,track in ipairs(shop.tracks) do
   local offer=shop.offer(gear.levels,row)
   local key=offer or track[#track]
   local item=shop.tools[key]
   local y=119+70*(row-1)
   rect(a,20,y,538,65,white,12)
   toolIcon(a,key,29,y+5,54)
   label(item.name,96,y+6,216,26,17).Name="Offer"..row
   label(item.stage.."단계",321,y+6,68,26,14,teal)
   local stat=if row==1 then "흙 반경 "..item.soil elseif row==4 then "액체 반경 "..item.liquid else "암석 반경 "..item.rock
   local current=gear.levels[track[item.stage-1]] or gear.levels[key] or 1
   label(stat.."스터드   ·   초당 "..math.round(10/shop.interval(key,current,me))/10 .."회   ·   ×"..math.round(shop.power(item,current)*shop.effects(me).power*100)/100,96,y+33,292,23,13,"486480")
   action("Select"..key,offer and cash.format(item.cost).." 코인" or "구매 완료",397,y+13,148,offer and "toolBuy",key,0,item.cost)
  end
  hint="상위 장비를 구매하면 기존 슬롯과 강화 단계가 유지돼요."
 else
  local plot=workspace.Core52:FindFirstChild(me:GetAttribute("Site") or "")
  local rig=plot and plot:FindFirstChild("VerticalExcavator1")
  local owner=rig and petLab.data.RigOwner~=nil
  local level=owner and myRigLevel or (rig and rig:GetAttribute("RigLevel") or 1)
  local current,nextRig=shop.rigs[level],shop.rigs[level+1]
  local nextLevel=nextRig and level+1 or level
  rect(a,20,120,538,274,white,14)
  local function variant(spec)
   local family,finish=spec.variant:match("^(V%d+)_(.+)$")
   return family.." "..({Iron="철",Gold="금",Diamond="다이아"})[finish]
  end
  label(variant(current)..(nextRig and " → "..variant(nextRig) or " 시추기"),40,132,177,31,17)
  local target=nextRig or current
  local start=rig and rig:GetAttribute("BitOrigin")
  local plotCenter=plot and plot.DigSite.Position
  local sx=if start and start.X<plotCenter.X then -1 else 1
  local sz=if start and start.Z<plotCenter.Z then -1 else 1
  local map=rect(a,41,173,176,176,"193954",12)
  for i=1,7 do
   rect(map,i*22,5,1,166,"2D506F")
   rect(map,5,i*22,166,1,"2D506F")
  end
  local function area(spec,c)
   local side=spec.width*1.1
   rect(map,88+sx*spec.offset*1.1-side/2,88+sz*spec.offset*1.1-side/2,side,side,c,3)
  end
  if nextRig then area(nextRig,gold) end
  area(current,"56D6D2")
  dot(map,85,85,6,white)
  dot(a,42,365,10,"1DB7B4")
  label("현재 범위",58,357,70,24,12)
  if nextRig then dot(a,132,365,10,gold) label("다음 범위",148,357,71,24,12) end
  label(level.."단계"..(nextRig and "   →   "..nextLevel.."단계" or "   ·   최대 단계"),241,132,294,32,21)
  for i=1,#shop.rigs do
   rect(a,241+(i-1)*37,173,32,9,i<=level and "159C99" or i==level+1 and gold or "D4E2EF",4)
  end
  label("굴착 폭",241,193,86,25,15,"46617F")
  label(current.width..(nextRig and " → "..target.width or "").."스터드",330,193,215,25,16)
  label("4스터드당",241,218,86,24,15,"46617F")
  label(current.stepTime.."초"..(nextRig and " → "..target.stepTime.."초" or ""),330,218,210,24,16)
  label("최대 깊이",241,242,86,24,15,"46617F")
  label(current.maxDepth..(nextRig and " → "..target.maxDepth or "").."스터드",330,242,210,24,16)
  label("시추 깊이",241,266,86,24,15,"46617F")
  label((rig and rig:GetAttribute("RigDepth") or 0).."스터드",330,266,210,24,16,teal).Name="RigDepthLabel"
  local pending=confirmRig==level
  label(not owner and "현재 부지를 다시 확인해 주세요." or nextRig and "업그레이드하면 지표면부터 다시 시추해요." or "부지 중앙에 도달했어요.",241,292,295,28,14,"AD5523")
  if owner and nextRig then
   local b=btn(a,"UpgradeRig",241,332,294,42,function()
    if pending then
     confirmRig=nil
     remote:FireServer("rigUpgrade",petLab.data.RigOwner,level)
    else
     feedback=nil
     confirmRig=level
     draw()
    end
   end)
   rect(b,0,3,294,39,ink,10)
   rect(b,1,0,292,38,pending and "FFAA55" or gold,10)
   text(b,(pending and "업그레이드 확정" or "업그레이드").."   ".."공동 보석 "..nextRig.gemCost.."개",0,0,294,38,16,ink)
  else
   action("UpgradeRig",owner and "최대 단계" or "조회 전용",241,332,294)
  end
  hint="이미 파낸 땅과 최대 굴착 기록은 유지돼요."
 end
 local note=text(a,feedback or hint,18,H-51,542,29,14,feedback and "12588A" or "536E85")
 note.Name="WorkshopNotice"
end

local function brightPanel()
 local bag=modal=="가방" or modal=="주머니"
 local petsOpen=modal=="펫 효과"
 local shop=modal=="상점"
 local exchange=modal=="감정사"
 local colors=bag and packs[tier] or petsOpen and {"펫 효과","9659F2","6A37BC","F1E9FF","CEB2FF"}
  or exchange and {"자원 판매","15BAA2","086759","DBF7F2","FFE285"}
  or shop and {"Robux 상점","A650FF","51279C","FFF1CA","FFD248"}
  or {"로비 이동","1CD8BE","008E99","D8FFF9","78F6DB"}
 local title,top,deep,paper,trim=table.unpack(colors)
 local ink,white="18335C","FFFFFF"
 local W,H=486,330
 local z=math.min(exchange and 1.46 or 1.17,(w-22)/W,(h-22)/H)
 local a=btn(canvas,"Dialog",math.floor((w-W*z)/2),math.floor((h-H*z)/2),W,H,function()end)
 a.ZIndex=6;obj("UIScale",a,{Scale=z})
 local function raised(p,x,y,bw,bh,fill,bottom)
  rect(p,x,y+3,bw,bh,ink,13)
  rect(p,x,y,bw,bh,ink,13)
  rect(p,x+3,y+3,bw-6,bh-5,bottom,10)
  rect(p,x+3,y+3,bw-6,bh-10,fill,10)
  rect(p,x+10,y+5,bw-20,3,white,2,0,.49)
 end
 local function action(id,x,y,bw,fn,primary)
  local b=btn(a,id,x,y,bw,46,fn)
  raised(b,0,0,bw,45,primary and "FFDA49" or white,primary and "F1941A" or "ADCDE2")
  text(b,id,0,0,bw,42,18,ink)
 end
 local function lettering(s,x,y,bw,bh,size,fg,bg)
  for _,v in ipairs({{2,1},{-2,1},{0,-2},{0,3}}) do text(a,s,x+v[1],y+v[2],bw,bh,size,bg) end
  text(a,s,x,y,bw,bh,size,fg)
 end
 rect(a,0,4,W,H-4,ink,26)
 rect(a,0,0,W,H-5,ink,26)
 rect(a,4,4,W-8,H-14,deep,22)
 rect(a,5,5,W-10,H-21,top,21)
 rect(a,18,7,W-36,5,white,3,0,.53)
 rect(a,11,68,W-22,241,ink,17)
 rect(a,14,71,W-28,235,paper,14)
 dot(a,16,13,50,ink);dot(a,19,16,44,deep)
 if bag then pouch(group(a,20,16,.67),tier)
 else emblem(group(a,20,16,.67),petsOpen and "펫" or (shop or exchange) and "상점" or "로비") end
 if bag then
  local heading=text(a,unlimited() and "무제한 가방" or (title.."  Lv."..tier),80,11,full and 245 or 315,48,24,white)
  heading.Name="BagHeading"
  obj("UIStroke",heading,{ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,Color=color(ink),Thickness=1.65,LineJoinMode=Enum.LineJoinMode.Round})
 else
  lettering(title,100,13,286,46,26,white,ink)
 end
 local close=btn(a,"Close",426,14,45,45,function()show(nil)end)
 raised(close,0,0,45,43,"FF5968","C12651")
 for _,r in ipairs({45,-45}) do rect(close,10,18,25,6,white,3,r) end
 if exchange then
  local total=workshop.saleValue(catalog.quote(ores),me)
  local function field(parent,str,x,y,bw,bh,size,fg,align)
   local label=text(parent,str,x,y,bw,bh,size,fg)
   label.TextXAlignment=align or Enum.TextXAlignment.Center
   label.TextScaled=true
   obj("UITextSizeConstraint",label,{MinTextSize=8,MaxTextSize=size})
   return label
  end
  local left,right=Enum.TextXAlignment.Left,Enum.TextXAlignment.Right
  if total~=0 then
   rect(a,22,78,442,30,deep,9)
   field(a,"가방 자원",38,78,132,30,14,white,left)
   field(a,"수량",193,78,50,30,14,white)
   field(a,"개당",253,78,74,30,14,white,right)
   field(a,"금액",340,78,97,30,14,white,right)
   local list=obj("ScrollingFrame",a,{Name="SaleItems",Position=off(22,111),Size=off(442,126),
    BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=6,ScrollBarImageColor3=color(deep),
    ScrollingDirection=Enum.ScrollingDirection.Y,ClipsDescendants=true})
   local count=0
   for _,item in catalog.goods do
    local qty=ores[item.key] or 0
    if qty>0 then
     local row=rect(list,0,count*42,432,40,white,8)
     row.Name=item.key
     mineralIcon(group(row,3,0,.74),item)
     field(row,item.label,46,0,120,40,15,ink,left)
     field(row,tostring(qty),171,0,50,40,16,ink)
     field(row,cash.format(item.price),231,0,74,40,15,"51728A",right)
     field(row,cash.format(cash.times(item.price,qty)).." 코인",315,0,100,40,16,"087760",right)
     count+=1
    end
   end
   list.CanvasSize=off(0,count*42)
   field(a,"총 "..usedSlots.."개",30,243,154,20,14,deep,left)
   field(a,cash.format(total).." 코인",30,263,154,32,23,ink,left).Name="SaleTotal"
   action("일괄 판매",191,247,267,function() remote:FireServer("sellAll",total) end,true)
  else
   dot(a,203,92,80,"B0ECDF")
   pouch(group(a,208,99,.88),tier)
   text(a,feedback or "판매할 자원이 없어요",22,178,442,34,22,ink).Name="SaleStatus"
   text(a,feedback and "가방에 있던 자원을 모두 판매했어요." or "흙이나 광석을 모아 감정사에게 가져오세요.",20,211,446,24,15,deep)
   action("닫기",123,247,240,function() show(nil) end,false)
  end
 elseif bag then
  local cap=capacity()
  local full=usedSlots>=cap
  local items={}
  for _,ore in catalog.goods do
   if (ores[ore.key] or 0)>0 then table.insert(items,ore) end
  end
  local slots=math.min(math.max(cap,#items),math.max(12,math.ceil(#items/6)*6))
  local rows=math.ceil(slots/6)
  local grid=obj("ScrollingFrame",a,{Name="BagOres",Position=off(25,80),Size=off(438,111),
   CanvasSize=off(0,rows*57-3),BackgroundTransparency=1,BorderSizePixel=0,
   Active=true,ScrollingEnabled=true,ClipsDescendants=true,ElasticBehavior=Enum.ElasticBehavior.Never,
   ScrollBarThickness=7,ScrollBarImageColor3=color(deep),ScrollingDirection=Enum.ScrollingDirection.Y})
  local current
  for slot=1,slots do
   local ore=items[slot]
   local x,y=(slot-1)%6*71,math.floor((slot-1)/6)*57
   local cell=rect(grid,x,y,68,54,ore and deep or trim,8)
   cell.Name=ore and ore.key.."Slot" or "EmptySlot"..slot
   rect(cell,2,2,64,49,ore and white or paper,6)
   if ore then
    mineralIcon(cell,ore)
    local wide=ores[ore.key]>=10
    local q=(unlimited() or ores[ore.key]>=100) and 62 or (wide and 33 or 26)
    rect(cell,65-q,3,q,18,ink,6)
    local qty=text(cell,"X"..ores[ore.key],65-q,3,q,18,12,white)
    qty.Name="Quantity"
    qty.TextScaled=unlimited() or ores[ore.key]>=100
    local tag=rect(cell,1,32,66,20,ink,5)
    local l=text(tag,ore.label,2,0,62,20,12,white)
    l.TextScaled=true
    obj("UITextSizeConstraint",l,{MaxTextSize=12,MinTextSize=7})
    tag.Visible=false
    local b=obj("TextButton",cell,{Name="Inspect",Size=off(68,54),BackgroundTransparency=1,Text="",AutoButtonColor=false})
    b.Activated:Connect(function()
     local reveal=not tag.Visible
     if current then current.Visible=false end
     tag.Visible=reveal
     current=tag
    end)
   end
  end
  local offset=bagOffset
  task.defer(function()
   if not grid.Parent then return end
   grid.CanvasPosition=Vector2.new(0,offset)
   grid:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
    if grid.Parent then bagOffset=grid.CanvasPosition.Y end
   end)
  end)
  local price=not unlimited() and workshop.bagPrices[tier]
  local hint=if price then "도구 상점에서 "..workshop.capacity(tier+1,me).."칸으로 확장  ·  "..cash.format(price).." 코인"
      else "부지 옆 광물 감정사에게 자원을 판매하세요."
  local effects=workshop.effects(me)
  text(a,hint,24,241,438,25,14,ink)
  local function drawEffects()
   local panel=a:FindFirstChild("PlotEffects")
   if panel then panel:Destroy() end
   if not ui:GetAttribute("EffectsOpen") then return end
   panel=rect(a,20,76,446,190,paper,10)
   panel.Name="PlotEffects"
   for i,r in ipairs(workshop.relics) do
    local active=bit32.btest(effects.mask,2^(i-1))
    local x,y=5+((i-1)%2)*220,4+math.floor((i-1)/2)*37
    rect(panel,x,y,216,34,active and white or trim,7)
    text(panel,active and r[3] or (r[2].."스터드  ·  미회수"),x+2,y,212,16,12,ink)
    text(panel,r[4],x+2,y+15,212,18,13,active and "06765D" or "536080")
   end
   for _,child in panel:GetDescendants() do if child:IsA("GuiObject") then child.ZIndex+=10 end end
   panel.ZIndex+=10
   panel.Active=true
  end
  local toggle=btn(a,"RelicEffects",94,269,298,31,function()
   ui:SetAttribute("EffectsOpen",not ui:GetAttribute("EffectsOpen"))
   drawEffects()
  end)
  drawEffects()
  rect(toggle,0,0,298,31,deep,9)
  text(toggle,"부지 유물 효과   "..effects.count.." / 10   ·   보기 / 닫기",0,0,298,31,14,white)
  rect(a,28,198,429,42,white,12)
  local amountLabel=text(a,usedSlots.." / "..limitText(),30,198,102,42,20,full and "D53048" or deep)
  amountLabel.Name="Capacity"
  amountLabel.TextScaled=unlimited() or cap>=100
  rect(a,132,209,314,20,ink,9)
  rect(a,135,212,308,14,paper,6)
  local width=math.round(308*math.clamp(usedSlots/cap,0,1))
  if width>0 then
   rect(a,135,212,width,14,full and "FF5265" or top,5).Name="CapacityFill"
   if width>8 then rect(a,139,214,width-8,3,white,2,0,.55) end
  end
  for k=1,9 do rect(a,134+308*k/10,212,1,14,ink,0,0,.68) end
  if full then
      rect(a,333,20,84,32,"AA2845",11)
   text(a,"가득 참",333,20,84,32,15,white)
  end
 elseif petsOpen then
  if #equipped==0 then
   dot(a,199,85,88,"D4ADFF");dot(a,204,90,78,deep)
   emblem(group(a,210,96,1),"펫")
   star(a,180,129,top);star(a,304,110,top)
   text(a,"장착한 펫이 없어요",23,177,440,34,22,ink)
   text(a,"펫 도감에서 최대 3마리까지 장착할 수 있어요",21,210,444,25,15,deep)
  else
   for j=1,3 do
    local item=equipped[j]
    local y=80+(j-1)*55
    local tone=item and ({"FFC771","79E7FF","FFA3BB"})[item[5]] or trim
    rect(a,28,y+3,430,50,"D6BEFF",12)
    rect(a,28,y,430,50,white,12)
    rect(a,32,y+3,49,44,tone,10)
    if item then
     picture(a,item,true,32,y,49)
     text(a,item[2],83,y,109,50,17,ink)
     rect(a,197,y+7,252,36,tone,10,0,.44)
     text(a,effects(item),197,y+7,252,36,17,ink)
    else
     text(a,"+",32,y,49,48,24,deep)
     text(a,"빈 슬롯",83,y,109,50,16,"7959B3")
    end
   end
  end
  action(#equipped>0 and "장착 관리" or "펫 도감 열기",116,248,254,function()show(#equipped>0 and "펫 장착" or "펫")end,true)
 elseif shop then
  rect(a,18,75,450,227,"EF9B2B",13)
  rect(a,21,78,444,220,"6931BB",11)
  rect(a,25,82,436,212,"472397",9)
  for i=1,16 do
   local t=i*math.pi/8
   rect(a,236+math.cos(t)*53,147+math.sin(t)*48,14,58,i%2==0 and "AB5CFF" or "8949E1",6,i*22.5-90,.33)
  end
  for _,side in ipairs({-1,1}) do
   for i=0,2 do
    local length=70-i*13
    rect(a,243+side*(59+length/2)-length/2,120+i*18,length,13,"D47B16",5,-14*side)
    rect(a,243+side*(59+length/2)-length/2,116+i*18,length,12,"FFE372",5,-14*side)
   end
   for _,v in ipairs({{165,123},{144,173},{82,96},{186,208}}) do star(a,243+side*v[1],v[2],"FFE65A") end
  end
  dot(a,189,88,108,"391566");dot(a,192,91,102,"FFCD37");dot(a,197,96,92,"A04CFF")
  emblem(group(a,201,99,1.32),"상점")
  rect(a,127,195,232,46,"FFDA43",20)
  text(a,"판매 준비 중",127,196,232,42,22,ink)
  text(a,"전설 등급 이상의 도구가 들어올 예정이에요",33,252,420,32,16,white)
 else
  rect(a,22,79,442,104,"7BDAFF",13)
  dot(a,363,89,40,"FFF27E")
  for _,x in ipairs({69,311}) do
   dot(a,x,112,30,white);dot(a,x+17,101,40,white);rect(a,x-7,124,84,18,white,9)
  end
  rect(a,22,157,442,26,"6DD796",10)
  rect(a,22,157,442,7,"AEF17C",3)
  rect(a,175,162,136,14,"25AD98",7)
  emblem(group(a,196,81,1.47),"로비")
  star(a,180,127,white);star(a,309,97,white)
  text(a,"로비로 이동할까요?",22,184,442,38,22,ink)
  text(a,"진행상황은 저장됩니다",22,219,442,22,16,"246457").Name="LobbySaveNotice"
  action("취소",42,248,176,function()show(nil)end,false)
  action("이동하기",231,248,213,function()
   remote:FireServer("lobby")
   show(nil)
  end,true)
 end
end

local function popup()
 local p=btn(canvas,"Backdrop",0,0,w,h,function() show(nil) end)
 p.BackgroundTransparency=.4;p.ZIndex=5
 if modal=="도구 상점" then workshopPanel();return end
 if modal=="펫 뽑기" or modal=="펫 합성" then petLab.draw(modal,canvas,w,h,show,draw,btn,rect,text,obj,picture,pets,petStyles) return end
 if modal=="유물" or modal=="펫" or modal=="펫 장착" then book();return end
 if modal~="진행도" and modal~="깊이" then brightPanel();return end
 local zoom=math.min(1.12,(w-18)/426,(h-18)/264)
 local a=btn(canvas,"Dialog",math.floor((w-426*zoom)/2),math.floor((h-264*zoom)/2),426,264,function()end)
 a.ZIndex=6
 obj("UIScale",a,{Scale=zoom})
 card(a,0,0,426,261,EDGE)
 rect(a,3,3,420,51,"304752",6)
 rect(a,3,51,420,4,DARK)
 local accent=modal=="펫 효과" and "C7A2FF" or (modal=="진행도" or modal=="깊이") and CYAN or GOLD
 rect(a,174,51,78,3,accent,2)
 local names={["상점"]="Robux 상점",["유물"]="유물 수첩",["진행도"]="굴착 진행도",["로비"]="로비 이동"}
 local title=text(a,names[modal] or modal,61,7,302,40,20)
 title.TextXAlignment=Enum.TextXAlignment.Center
 local close=btn(a,"Close",371,5,44,44,function()show(nil)end)
 for _,r in ipairs({45,-45}) do rect(close,12,20,20,4,WHITE,2,r) end

 do
  local percent=math.clamp(best/total,0,1)
  local globe=rect(a,23,76,154,154)
  for _,v in ipairs({{154,DARK},{148,"BF8F49"},{140,DARK},{128,"438C92"},{114,"9B573B"},{100,"D0522C"},{79,"FC742A"},{53,"FFB936"},{31,"FFE078"},{14,"FFF4C2"}}) do
   local n=(154-v[1])/2;dot(globe,n,n,v[1],v[2])
  end
  for i=0,11 do
   local r=i*math.pi/6
   rect(globe,76+67*math.sin(r),74-67*math.cos(r),2,6,GOLD,1,30*i)
  end
  rect(globe,75,15,4,62,DARK,1)
  local pin=rect(globe,70,8,14,14)
  rect(pin,0,0,14,14,DARK,2,45);rect(pin,3,3,8,8,CYAN,1,45)
  local locationTitle=text(a,"현재 깊이",184,75,219,26,15,"C2D5D9")
  local depth=text(a,"",184,99,219,44,29)
  rect(a,201,153,185,14,DARK,6)
  local fill=rect(a,204,156,1,8,CYAN,4)
  local ratio=text(a,"",184,172,219,27,15,CYAN)
  local remain=text(a,"",184,201,219,26,15)
  refreshCore=function(f)
   pin.Position=off(70,8+62*currentDepth/total)
   locationTitle.Text="현재 깊이  ·  "..zone(currentDepth)
   depth.Text=scaleDepth.format(currentDepth).." km"
   ratio.Text="최대 진행도  "..percentText.Text
   fill.Visible=f>0;fill.Size=off(179*f,8)
   remain.Text=currentDepth>=total and "지구 중심 도착" or "중심까지 "..scaleDepth.format(total-currentDepth).." km"
  end
  refreshCore(percent)
 end
end

local function distance()
 -- All plots share the same surface. Track feet even when visiting a friend's plot.
 local char=me.Character
 local body=char and char:FindFirstChild("HumanoidRootPart")
 local hum=char and char:FindFirstChildOfClass("Humanoid")
 local sites=workspace:FindFirstChild("Core52")
 local plot=sites and sites:FindFirstChild(me:GetAttribute("Site") or "")
 local pad=plot and plot:FindFirstChild("DigSite")
 if body and hum and pad then
  local feet=body.Position.Y-body.Size.Y/2-hum.HipHeight-(hum.RigType==Enum.HumanoidRigType.R6 and 2 or 0)
  return math.floor(pad.Position.Y+pad.Size.Y/2-feet+.5)
 end
 return me:GetAttribute("DTCDepth") or 0
end
local function update()
 if modal=="도구 상점" and workshopTab==3 and canvas then
  local depthLabel=canvas:FindFirstChild("RigDepthLabel",true)
  local plot=workspace.Core52:FindFirstChild(me:GetAttribute("Site") or "")
  local rig=plot and plot:FindFirstChild("VerticalExcavator1")
  if rig and depthLabel then depthLabel.Text=(rig:GetAttribute("RigDepth") or 0).."스터드" end
 end
 if not flag then return end
 local d=math.clamp(distance(),0,total)
 local record=math.clamp(me:GetAttribute("BestDigDepth") or 0,0,total)
 if prev~=record or currentDepth~=d then
  currentDepth=d
  best=record
  prev=record
  local pct=math.clamp(best/total,0,1)
  flag.Position=off(-80,-9+trackLength*currentDepth/total)
  progressFill.Size=off(130*pct,7);progressFill.Visible=pct>0
  depthText.Name="CurrentKilometers" percentText.Name="BestPercent"
  depthText.Text=scaleDepth.format(currentDepth)
  layerText.Text=zone(currentDepth).." · km"
  depthText.TextSize=#depthText.Text>=7 and 12 or #depthText.Text>=6 and 14 or 17
  if #depthText.Text>=8 then depthText.TextSize=11 end
  percentText.Text=pct==0 and "0%" or pct>=1 and "100%" or pct<.0001 and "<0.01%" or string.format("%.2f%%",math.min(9999,math.round(best*10000/total))/100)
  if refreshCore then refreshCore(pct) end
 end
 local hum=me.Character and me.Character:FindFirstChildOfClass("Humanoid")
 local life=hum and math.clamp(hum.Health/math.max(1,hum.MaxHealth),0,1) or 1
 local a=math.floor(life*barLength+.5)
 hpFill.Size=off(15,a);hpFill.Position=off(14,34+barLength-a);hpFill.Visible=a>0
 local value=me:GetAttribute("Heat") or 0
 heat=value/100
 if hum and lastHealth and hum.Health>lastHealth and d==0 then regenUntil=os.clock()+.36 end
 lastHealth=hum and hum.Health
 local healing=d==0 and hum and hum.Health>0 and hum.Health<hum.MaxHealth and os.clock()<regenUntil
 hpNumber.TextColor3=color(healing and "61FFB4" or "FF929C")
 hpNumber.Text=tostring(hum and math.ceil(hum.Health) or 100)
 heatNumber.Text=tostring(value)
 heatPlate.BackgroundColor3=color(value>=100 and "BD2737" or DARK)
 heatNumber.TextColor3=color(value==100 and WHITE or value>=80 and "FFAC68" or "8AEFFF")
 local v=math.floor(heat*barLength+.5)
 local tone=value>=95 and "FA314E" or value>=75 and "FF861A" or value>=45 and "18C1CB" or "0B97EC"
 tempFill.Size=off(9,v+10);tempFill.Position=off(66,34+barLength-v)
 tempFill.BackgroundColor3=color(tone);bulb.BackgroundColor3=color(tone)
end
draw=function()
 refreshCore=nil
 for _,preview in previewCache do preview.Parent=nil end
 if canvas then canvas:Destroy() end
 local s=ui.AbsoluteSize
 if s.X<1 or s.Y<1 then return end
 portrait=s.X/s.Y<1.35
 compact=portrait or input.TouchEnabled or s.X<970 or s.Y<540
 local baseW=portrait and 380 or compact and 660 or 1330
 local baseH=portrait and 670 or compact and 320 or 736
 local scale=math.min(s.X/baseW,s.Y/baseH,compact and 1.3 or 1.4)
 w,h=math.floor(s.X/scale),math.floor(s.Y/scale)
 canvas=rect(ui,0,0,w,h)
 canvas.Name="FirstPlay"
 obj("UIScale",canvas,{Scale=scale})

 refreshBalances()
 if modal=="로비" then
  flag=nil;popup();return
 end
 sides();vitals();depthGauge();hotbar()
 prev=nil;update()
 if modal then popup() end
end
local starterGui=game:GetService("StarterGui")
local hidBackpack=false
local function sync()
 local site=me:GetAttribute("Site")
 if site and starterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Backpack) then
  starterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack,false)
  hidBackpack=true
 elseif not site and hidBackpack then
  starterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack,true)
  hidBackpack=false
 end
 ui.Enabled=me:GetAttribute("Site")~=nil and me:GetAttribute("HUD16State")~=nil~=nil
 if ui.Enabled and ui.AbsoluteSize.X>0 and ui.AbsoluteSize.Y>0 then draw() end
end

petLab.bind(show,draw,function()return modal end)
local function hydrate()
 local raw=me:GetAttribute("HUD16State")
 if not raw then return end
 local d=game.HttpService:JSONDecode(raw)
 if petLab.data.PetOwner~=d.PetOwner and (modal=="펫 뽑기" or modal=="펫 합성") then modal=nil ui:SetAttribute("Modal",nil) end
 if petLab.data.RigOwner~=d.RigOwner or myRigLevel~=(d.RigLevel or 1) then confirmRig=nil end
 petLab.data=d
 equipment=d.Tools
 myRigLevel=d.RigLevel or 1
 local before=ores
 coins=d.Coins gems=d.Gems tier=d.Bag ores=d.Ores seen=d.Relics owned=d.Pets
 usedSlots=0
 for _,n in ores do usedSlots+=n end
 petStyles=d.PetStyles or {}
 equipped={}
 for _,id in ipairs(d.Equipped) do
  for _,tab in ipairs(pets) do for _,item in ipairs(tab) do
   if item[1]==id then table.insert(equipped,item) end
  end end
 end
 sync()
 if hydrated and ui.Enabled then
  for key,n in ores do
   local gained=n-(before[key] or 0)
   if gained>0 and catalog.goodsByKey[key] then showPickup(catalog.goodsByKey[key],gained) end
  end
 end
 hydrated=true
 if equipment then task.defer(prepareOffers,equipment) end
end
game:GetService("RunService").Heartbeat:Connect(function()
 if not activeCounter then return end
 local root=me.Character and me.Character:FindFirstChild("HumanoidRootPart")
 local npc=activeCounter.Parent
 if not root or not npc or (npc.Position-root.Position).Magnitude>activeCounter.MaxActivationDistance then
  show(nil)
 end
end)
remote.OnClientEvent:Connect(function(msg,value)
 if msg=="workshopResult" then
  if modal=="도구 상점" then feedback=value draw() if value:find("완료") or value:find("늘어") then shopMotion(true) end end
  return
 elseif msg=="openExchange" or msg=="openWorkshop" then
  if not value or not value:IsA("ProximityPrompt") then return end
  releaseCounter()
  activeCounter=value
  value.Enabled=false
  workshopTab,confirmRig=1,nil
  show(msg=="openWorkshop" and "도구 상점" or "감정사")
  return
 elseif msg=="exchangePaid" then
  if modal=="감정사" then feedback="판매 완료  ·  +"..cash.format(value).." 코인" draw() shopMotion(true) end
  return
 end
 local notice=text(ui,msg,0,0,1,1,16,WHITE)
 notice.BackgroundTransparency=.1 notice.BackgroundColor3=color(NAVY)
 notice.Position=UDim2.fromScale(.1,.3) notice.Size=UDim2.fromScale(.8,.09)
 notice.ZIndex=100 notice.TextWrapped=true
 game.Debris:AddItem(notice,3)
end)
me:GetAttributeChangedSignal("BestDigDepth"):Connect(function() if ui.Enabled then update() end end)
me:GetAttributeChangedSignal("HUD16State"):Connect(hydrate)
me.CharacterAdded:Connect(function() releaseCounter() modal=nil ui:SetAttribute("Modal",nil) lastHealth=nil sync() end)
hydrate()
me:GetAttributeChangedSignal("Site"):Connect(sync)
ui:GetPropertyChangedSignal("AbsoluteSize"):Connect(sync)
local time=0
run.Heartbeat:Connect(function(dt)
 time=time+dt
 if time>=.15 and ui.Enabled and canvas then time=0;update() end
end)
sync()
]===])

stage(game.ReplicatedStorage, "ModuleScript", "MineScale", [===[local scale={Studs=20000, Kilometers=6400}
-- Visual palette from the six ground samples. Keep four progression zones.
local palette={
    Soil={material=Enum.Material.Ground,hex="BB7243",variant="DTC_Strata_Soil"},
    Stone={material=Enum.Material.Rock,hex="A1A3AC",variant="DTC_Strata_Stone"},
    Upper={material=Enum.Material.Slate,hex="78635D",variant="DTC_Strata_Upper"},
    Lower={material=Enum.Material.Basalt,hex="44383E",variant="DTC_Strata_Lower"},
    Liquid={material=Enum.Material.Water,hex="E5562A",liquid=true},
    Lava={material=Enum.Material.Water,hex="FF650B",liquid=true},
    Iron={material=Enum.Material.Glacier,hex="626771",variant="DTC_Strata_Iron"},
}
scale.Palette=palette
scale.MantleSplit=7250
scale.BlendWidth=150
scale.LavaStart,scale.LavaEnd=320,11520
scale.Layers={
    {name="지각",bottom=2500,hex=palette.Soil.hex},
    {name="맨틀",bottom=12000,hex=palette.Upper.hex},
    {name="외핵",bottom=16000,hex=palette.Liquid.hex,liquid=true},
    {name="내핵",bottom=scale.Studs,hex=palette.Iron.hex},
}
function scale.layerAt(depth)
    for _,layer in ipairs(scale.Layers) do
        if depth<layer.bottom then return layer end
    end
    return scale.Layers[#scale.Layers]
end
function scale.format(studs)
    local km=math.clamp(studs,0,scale.Studs)*scale.Kilometers/scale.Studs
    local formatted=string.format("%.2f",km):gsub("0+$",""):gsub("%.$","")
    return (formatted:gsub("^(%d)(%d%d%d)","%1,%2"))
end
return table.freeze(scale)]===])

stage(game.StarterPlayer.StarterCharacterScripts, "Script", "Health", [===[-- Health managed by HUDService]===])

stage(game.ServerScriptService, "ModuleScript", "PlotRules", [===[
--!strict

local PlotRules = {}

type Area = "DigArea" | "RestrictedArea"

-- The plot itself is marked by DigSite. Design v0.52 짠1.23 adds a 50-stud margin for entry.
local RESTRICTED_MARGIN = 50

local slotByUserId: { [number]: Folder } = {}
local userIdBySlot: { [Folder]: number } = {}

function PlotRules.getOwnedSlot(userId: number): Folder?
	return slotByUserId[userId]
end

function PlotRules.claim(userId: number, slot: Folder): boolean
	if slotByUserId[userId] ~= nil or userIdBySlot[slot] ~= nil then
		return false
	end

	slotByUserId[userId] = slot
	userIdBySlot[slot] = userId
	return true
end

function PlotRules.release(userId: number): Folder?
	local slot = slotByUserId[userId]
	if slot == nil then
		return nil
	end

	slotByUserId[userId] = nil
	userIdBySlot[slot] = nil
	return slot
end

function PlotRules.areaAt(digSite: BasePart, worldPosition: Vector3): Area?
	local position = digSite.CFrame:PointToObjectSpace(worldPosition)
	local halfSize = digSite.Size / 2
	local x, z = math.abs(position.X), math.abs(position.Z)

	if x <= halfSize.X and z <= halfSize.Z then
		return "DigArea"
	end
	if x <= halfSize.X + RESTRICTED_MARGIN and z <= halfSize.Z + RESTRICTED_MARGIN then
		return "RestrictedArea"
	end
	return nil
end

function PlotRules.surfaceCFrame(plot: Model): CFrame
 local owner=plot:FindFirstChild("Owner") :: BasePart
 return owner.CFrame*CFrame.new(0,-15,-21)*CFrame.Angles(0,math.pi,0)
end
return table.freeze(PlotRules)
]===])

-- Some Team Create maps use a separate shop renderer.
local hud=game.StarterPlayer.StarterPlayerScripts:FindFirstChild("FirstHUD")
local front=hud and hud:FindFirstChild("ShopFront")
if front and front.Source:find("2초마다 4스터드",1,true) then
    local source=front.Source
    local function replace(old,new)
        local i,j=assert(source:find(old,1,true))
        source=source:sub(1,i-1)..new..source:sub(j+1)
    end
    replace([==[local y=iy+47+(i-1)*34]==],[==[local y=iy+(tab==3 and 41+(i-1)*27 or 47+(i-1)*34)]==])
    replace([==[  stat(2,"clock","굴착 속도","2초마다 4스터드")
  stat(3,"rig","시추 깊이",(rig and rig:GetAttribute("RigDepth") or 0).."스터드").Name="RigDepthLabel"]==],[==[  stat(2,"clock","4스터드당",spec.stepTime.."초",nextRig and nextRig.stepTime.."초")
  stat(3,"rig","최대 깊이",spec.maxDepth.."스터드",nextRig and nextRig.maxDepth.."스터드")
  stat(4,"rig","시추 깊이",(rig and rig:GetAttribute("RigDepth") or 0).."스터드").Name="RigDepthLabel"]==])
    stage(hud,"ModuleScript","ShopFront",source)
end
for _,apply in ipairs(pending) do apply() end
