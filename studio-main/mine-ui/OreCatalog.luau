-- DTC terrain 256 v1 migration v1
-- DTC ore auto sale and terrain 512 v1
-- Stable save keys, source GLB mesh names, depth in studs, sampled atlas colors.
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
function catalog.pick(depth,rng,rebirths)
    local zone=if depth>=16000 then 5 elseif depth>=12000 then 4
        elseif depth>=catalog.list[56].depth then 3 elseif depth>=2500 then 2 else 1
    local roll=rng:NextNumber()
    -- Increase the top decile's probability without consuming another RNG draw.
    if rebirths and rebirths>0 then
        local threshold=1-.1*(1+.05*math.clamp(rebirths,0,30))
        roll=if roll<threshold then roll*.9/threshold else .9+.1*(roll-threshold)/(1-threshold)
    end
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
catalog.volumePerUnit=256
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
-- Legacy grade values are used for mineral pricing only.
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
-- Quarter coins are only converted to whole wallet coins at settlement.
local materialPrices={Soil=18.75,Stone=625,Upper=100000,Lower=65000000,
    Liquid=50000000000,Iron=45000000000000,Lava=2250}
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
    -- At 1,400 deposits per full section, pay 1.55 times the reference grade.
    -- Grades are multiples of 100. Keep high-tier values in decimal form.
    local scaled=cash.times(grades[index][3],155)
    local price=if type(scaled)=="number" then scaled/100 else cash.add(scaled:sub(1,-3),0)
    register(ore,price)
end
function catalog.amount(item,n,carry)
    if item.terrain and item.price==18.75 then
        local quarters=3*n+(carry or 0)
        return cash.add(cash.times(18,n),math.floor(quarters/4)),quarters%4
    end
    return cash.times(item.price,n),carry or 0
end
function catalog.quote(bag,carry)
    local total=0
    for key,n in bag do
        local item=catalog.goodsByKey[key]
        if item and n>0 then
            local value
            value,carry=catalog.amount(item,n,carry)
            total=cash.add(total,value)
        end
    end
    return total
end
local shop=require(game.ReplicatedStorage.ToolCatalog)
function catalog.terrainSale(bag,rig,carry,player)
    local combined,count={},0
    local function subtotal(items)
        local total=0
        for key,n in items do
            local item=catalog.goodsByKey[key]
            if item and item.terrain and n>0 then
                local value
                value,carry=catalog.amount(item,n,carry)
                total=cash.add(total,value)
                combined[key]=(combined[key] or 0)+n
                count+=n
            end
        end
        return total
    end
    local manual=subtotal(bag)
    local drilled=subtotal(rig or {})
    return cash.add(shop.saleValue(manual,player),shop.saleValue(drilled,player,true)),carry or 0,combined,count
end
return catalog
