local rs=game.ReplicatedStorage
local remote=rs:WaitForChild("LobbyCollection")
local http=game:GetService("HttpService")
local input=game:GetService("UserInputService")
local skin=require(rs.MineUITheme)

local lastClick=-1
local trim={}
local DARK,NAVY,EDGE,GOLD,WHITE,CYAN="101D32","233951","506888","FFBE46","FFF9EA","5EE7D2"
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
 return obj("TextLabel",p,{Size=off(w,h),Position=off(x,y),BackgroundTransparency=1,Text=s,TextColor3=color(c or WHITE),TextSize=sz,Font=if (sz or 15)>=20 then Enum.Font.BuilderSansExtraBold else Enum.Font.BuilderSansBold})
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
local function group(p,x,y,scale)
 local a=rect(p,x,y,64,64)
 if scale~=1 then obj("UIScale",a,{Scale=scale}) end
 return a
end
local function emblem(p)
  local c="FF9987"
  for _,v in ipairs({{3,20},{16,6},{34,6},{47,20}}) do rect(p,v[1],v[2],13,17,c,7) end
  rect(p,13,31,38,24,c,12);dot(p,20,24,24,c);dot(p,24,31,7,WHITE)
end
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

local catalog={goods={}}
for _,r in http:JSONDecode([====[[["Terrain_Soil","흙","","BB7243",true],["Terrain_Stone","화강암","","A1A3AC",true],["Terrain_Upper","상부 맨틀암","","78635D",true],["Terrain_Lower","하부 맨틀암","","44383E",true],["Terrain_Liquid","액체 철","","E5562A",true],["Terrain_Iron","내핵 철","","626771",true],["Terrain_Lava","용암","","FF650B",true],["Grade0","표토 · 0","","BB7243",true],["Grade0Stone","화강암 · 0","","A1A3AC",true],["Grade40","표토 · 40","","BB7243",true],["Grade40Stone","화강암 · 40","","A1A3AC",true],["Grade150","다짐흙 · 150","","BB7243",true],["Grade150Stone","화강암 · 150","","A1A3AC",true],["Grade260","다짐흙 · 260","","BB7243",true],["Grade260Stone","화강암 · 260","","A1A3AC",true],["Grade300","균열암 · 300","","A1A3AC",true],["Grade300Soil","흙 · 300","","BB7243",true],["Grade320","균열암 · 320","","A1A3AC",true],["Grade320Soil","흙 · 320","","BB7243",true],["Melt320","용암 · 320","","FF650B",true],["Grade550","균열암 · 550","","A1A3AC",true],["Grade550Soil","흙 · 550","","BB7243",true],["Melt550","용암 · 550","","FF650B",true],["Grade950","화강암 · 950","","A1A3AC",true],["Grade950Soil","흙 · 950","","BB7243",true],["Melt950","용암 · 950","","FF650B",true],["Grade1500","화강암 · 1500","","A1A3AC",true],["Grade1500Soil","흙 · 1500","","BB7243",true],["Melt1500","용암 · 1500","","FF650B",true],["Grade2250","심부화강암 · 2250","","A1A3AC",true],["Grade2250Soil","흙 · 2250","","BB7243",true],["Grade2250Upper","상부 맨틀암 · 2250","","78635D",true],["Melt2250","용암 · 2250","","FF650B",true],["Grade2500","감람암 · 2500","","78635D",true],["Grade2500Soil","흙 · 2500","","BB7243",true],["Grade2500Stone","화강암 · 2500","","A1A3AC",true],["Melt2500","용암 · 2500","","FF650B",true],["Grade3000","감람암 · 3000","","78635D",true],["Melt3000","용암 · 3000","","FF650B",true],["Grade3900","감람암 · 3900","","78635D",true],["Melt3900","용암 · 3900","","FF650B",true],["Grade5000","전이대 · 5000","","78635D",true],["Melt5000","용암 · 5000","","FF650B",true],["Grade6250","전이대 · 6250","","78635D",true],["Grade6250Lower","하부 맨틀암 · 6250","","44383E",true],["Melt6250","용암 · 6250","","FF650B",true],["Grade7250","고압맨틀암 · 7250","","44383E",true],["Grade7250Upper","상부 맨틀암 · 7250","","78635D",true],["Melt7250","용암 · 7250","","FF650B",true],["Grade8500","고압맨틀암 · 8500","","44383E",true],["Melt8500","용암 · 8500","","FF650B",true],["Grade9700","심부맨틀암 · 9700","","44383E",true],["Melt9700","용암 · 9700","","FF650B",true],["Grade10800","심부맨틀암 · 10800","","44383E",true],["Melt10800","용암 · 10800","","FF650B",true],["Grade11700","핵경계층 · 11700","","44383E",true],["Grade11700Liquid","액체 철 · 11700","","E5562A",true],["Grade12000","액체철 · 12000","","E5562A",true],["Grade12000Lower","하부 맨틀암 · 12000","","44383E",true],["Grade12800","액체철 · 12800","","E5562A",true],["Grade13900","액체철 · 13900","","E5562A",true],["Grade14900","고밀도액체철 · 14900","","E5562A",true],["Grade15500","고밀도액체철 · 15500","","E5562A",true],["Grade15500Iron","내핵 철 · 15500","","626771",true],["Grade15900","고밀도액체철 · 15900","","E5562A",true],["Grade15900Iron","내핵 철 · 15900","","626771",true],["Grade16000","결정철 · 16000","","626771",true],["Grade16000Liquid","액체 철 · 16000","","E5562A",true],["Grade16600","결정철 · 16600","","626771",true],["Grade17400","결정철 · 17400","","626771",true],["Grade18200","압축철 · 18200","","626771",true],["Grade19000","압축철 · 19000","","626771",true],["Quartz","석영","Quartz","d2c7b7",false],["Calcite","방해석","Calcite","c9ae7d",false],["Gypsum","석고","Gypsum","d8cfc2",false],["Halite","암염","Halite","c9b1d8",false],["Sulfur","황","Sulfur","b8b14c",false],["Agate","마노","Agate","b47b66",false],["Jasper","벽옥","Jasper","ba5f4b",false],["Copper","구리","Copper","ba663a",false],["Malachite","공작석","Malachite","448a61",false],["Turquoise","터키석","Turquoise","6fb8b0",false],["Muscovite","백운모","Muscovite","c5b6a0",false],["Biotite","흑운모","Biotite","776656",false],["Pyrite","황철석","Pyrite","bea953",false],["Magnetite","자철석","Magnetite","71554c",false],["Iron","철","Iron","675f61",false],["Chalcopyrite","황동석","Chalcopyrite","b9964c",false],["Galena","방연석","Galena","727b87",false],["Sphalerite","섬아연석","Sphalerite","95563c",false],["Fluorite","형석","Fluorite","737fb9",false],["Silver","은","Silver","a4b4bf",false],["Obsidian","흑요석","Obsidian","69594f",false],["Azurite","남동석","Azurite","685999",false],["Amethyst","자수정","Amethyst","9059b4",false],["Lapis","청금석","LapisLazuli","6b6793",false],["Gold","금","Gold","eba938",false],["Serpentine","사문석","Serpentine","75976a",false],["Tremolite","투각섬석","Tremolite","bfcdbd",false],["Chromite","크롬철석","Chromite","595648",false],["Spinel","스피넬","Spinel","bd4e6a",false],["Peridot","페리도트","Peridot","90ab45",false],["Apatite","인회석","Apatite","5f9192",false],["Prehnite","포도석","Prehnite","a2bd8c",false],["Epidote","녹렴석","Epidote","6b8244",false],["TigersEye","호안석","TigersEye","986537",false],["Garnet","가넷","Garnet","8a5752",false],["Barite","중정석","Barite","bdae86",false],["Aragonite","아라고나이트","Aragonite","b88b63",false],["Celestite","천청석","Celestite","91afcb",false],["Sodalite","소달라이트","Sodalite","77737f",false],["Opal","오팔","Opal","a0c6ba",false],["Chrysocolla","크리소콜라","Chrysocolla","4ca099",false],["Rhodonite","로드나이트","Rhodonite","b87383",false],["Rhodochrosite","능망간석","Rhodochrosite","b87479",false],["Labradorite","래브라도라이트","Labradorite","616c75",false],["Moonstone","문스톤","Moonstone","a9a4bc",false],["Bornite","반동석","Bornite","695589",false],["Cassiterite","주석석","Cassiterite","826d5f",false],["Amazonite","아마조나이트","Amazonite","6fac9a",false],["Aquamarine","아쿠아마린","Aquamarine","77b9c5",false],["Emerald","에메랄드","Emerald","3f8e62",false],["Andalusite","홍주석","Andalusite","ae7771",false],["Kyanite","남정석","Kyanite","648bae",false],["Iolite","아이올라이트","Iolite","626099",false],["Jadeite","비취","Jadeite","6f896e",false],["Diamond","다이아몬드","Diamond","85dce7",false],["Lepidolite","리튬운모","Lepidolite","b192bc",false],["Spodumene","리튬휘석","Spodumene","b897b1",false],["BlackTourmaline","블랙 토르말린","BlackTourmaline","8b7666",false],["Topaz","토파즈","Topaz","d79355",false],["Tanzanite","탄자나이트","Tanzanite","6663be",false],["Hemimorphite","이극석","Hemimorphite","80c2cb",false],["Pyromorphite","녹연석","Pyromorphite","97b34d",false],["Vanadinite","바나디나이트","Vanadinite","cf624c",false],["Dioptase","다이옵테이스","Dioptase","4d8e7b",false],["Ruby","루비","Ruby","b6545d",false],["Cinnabar","진사","Cinnabar","c14539",false],["Realgar","계관석","Realgar","cb5442",false],["Orpiment","석황","Orpiment","e1b845",false],["Shattuckite","샤턱카이트","Shattuckite","4f7e99",false],["Sapphire","사파이어","Sapphire","4165b3",false],["Crocoite","홍연석","Crocoite","dd5d3d",false],["Wulfenite","울페나이트","Wulfenite","da8f48",false],["Morganite","모거나이트","Morganite","e2a4ab",false],["Heliodor","헬리오도르","Heliodor","ceab4d",false],["Chrysoberyl","금록석","Chrysoberyl","aea64f",false],["Zircon","지르콘","Zircon","98624f",false],["Rutile","금홍석","Rutile","af5e42",false],["Mithril","미스릴","Mithril","cbdfe6",false],["Orichalcum","오리하르콘","Orichalcum","e19247",false],["LevitationStone","비행석","LevitationStone","40aabf",false],["Stibnite","휘안석","Stibnite","8996a8",false],["Bismuth","비스무트","Bismuth","99765e",false],["Cobaltite","코발트광","Cobaltite","aea0b0",false],["Ilmenite","티탄철석","Ilmenite","5f565d",false],["Dilithium","딜리튬","Dilithium","e6a2b8",false],["Molybdenite","휘수연석","Molybdenite","7e8f9b",false],["Energon","에너존","Energon","c373f0",false],["KyberCrystal","카이버 크리스탈","KyberCrystal","50c7ec",false],["Kryptonite","크립토나이트","Kryptonite","7ce043",false],["Vibranium","비브라늄","Vibranium","5063bc",false],["Wolframite","철망간중석","Wolframite","796451",false],["Scheelite","회중석","Scheelite","c79e59",false],["Platinum","백금","Platinum","abb8b9",false],["Beskar","베스카","Beskar","9facb3",false],["Uru","우루","Uru","be8755",false],["Unobtanium","언옵테이늄","Unobtanium","8a91b0",false],["Adamantium","아다만티움","Adamantium","adbebf",false],["Arkenstone","아르켄스톤","Arkenstone","cdd9d5",false],["Silmaril","실마릴","Silmaril","eae4d7",false],["RedStoneOfAja","에이자의 적석","RedStoneOfAja","bb394b",false]]]====]) do
 table.insert(catalog.goods,{key=r[1],label=r[2],mesh=r[3],hex=r[4],terrain=r[5]})
end
-- REDONGAMES/Dig-to-the-core e753e9c studio-main/mine-ui/FirstHUD + ShopFront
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

local imageIds={pet0="rbxassetid://106714702386095",pet26="rbxassetid://106407888796157",pet16="rbxassetid://87645546070210",pet19="rbxassetid://82656792875746",pet12="rbxassetid://78857283415742",pet1="rbxassetid://134299475626472",pet24="rbxassetid://108446899591638",pet17="rbxassetid://88787918474847",pet6="rbxassetid://94576508452960",pet2="rbxassetid://75344133287786",pet29="rbxassetid://111236333781658",pet8="rbxassetid://84799098670035",pet28="rbxassetid://88485559953456",pet9="rbxassetid://110981561713981",pet25="rbxassetid://120466810259422",pet5="rbxassetid://95509958400977",pet27="rbxassetid://110630285597393",pet3="rbxassetid://83301316227260",pet4="rbxassetid://138376911032361",pet18="rbxassetid://103159900672251",pet13="rbxassetid://108139740336614",pet21="rbxassetid://120882046741551",pet22="rbxassetid://103112281499640",pet15="rbxassetid://108168181479821",pet14="rbxassetid://117252163141884",pet20="rbxassetid://135681349815336",pet11="rbxassetid://118199462112609",pet10="rbxassetid://89579394806557",pet23="rbxassetid://136124355510338",pet7="rbxassetid://82648358338674"}
local cache={}
local function picture(p,item,known,x,y,d,fallback,style)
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
  task.delay(1.5,function()
   if label.Parent and not label.IsLoaded then
    label:Destroy()
    picture(p,item,known,x,y,d,true)
   end
  end)
  return
 end
 local ok=pcall(function()
  if not cache[key] then
   local okHD,data=false,nil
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
local function petImage(p,item,known,x,y,d,_,style)
 local look=style or "Original"
 local holder=rect(p,x,y,d,d)
 holder.Name="Portrait_"..item[1]
 picture(holder,item,known,0,0,d)
 if known and look~="Original" then
  local tag=dot(holder,d-13,d-13,12,({Core="FF887C",Golden="FFCD67",Shiny="78E5BA"})[look] or WHITE)
  obj("UIStroke",tag,{Color=color("111E2E"),Thickness=2})
 end
end
local surfaceBands=http:JSONDecode([============[[{"top":0,"kind":"Soil","image":"rbxassetid://82543392294795"},{"top":150,"kind":"Soil","image":"rbxassetid://88207316884030"},{"top":300,"kind":"Stone","image":"rbxassetid://91244385346025"},{"top":950,"kind":"Stone","image":"rbxassetid://82520080275765"},{"top":2250,"kind":"Stone","image":"rbxassetid://90249467380921"},{"top":2500,"kind":"Upper","image":"rbxassetid://123673867576538"},{"top":5000,"kind":"Upper","image":"rbxassetid://119496244347557"},{"top":7250,"kind":"Lower","image":"rbxassetid://139672792967566"},{"top":9700,"kind":"Lower","image":"rbxassetid://107055241106127"},{"top":11700,"kind":"Lower","image":"rbxassetid://106070329436656"},{"top":12000,"kind":"Liquid","image":"rbxassetid://85459899177815"},{"top":14900,"kind":"Liquid","image":"rbxassetid://115221912871198"},{"top":16000,"kind":"Iron","image":"rbxassetid://133342600839333"},{"top":18200,"kind":"Iron","image":"rbxassetid://99806583533965"}]]============])
local C,new,navy,white=color,obj,"111E2E","FFFFFF"
local function box(p,x,y,w,h) return rect(p,x,y,w,h) end

local function groundImage(key)
 if key=="Terrain_Lava" or key:match("^Melt%d+$") then return "rbxassetid://73926253540505","Lava" end
 local depth,suffix=key:match("^Grade(%d+)(%a*)$")
 depth=tonumber(depth) or 0
 local kind=key:match("^Terrain_(%a+)$") or (suffix~="" and suffix)
 local selected
 for _,band in surfaceBands do
  if not kind or band.kind==kind then
   if not selected or band.top<=depth then selected=band end
  end
 end
 return selected.image,selected.kind
end
local function terrainIcon(cell,item)
 local image,kind=groundImage(item.key)
 local frame=box(cell,7,3,48,46)
 frame.Name="TerrainIcon"
 local liquid=kind=="Liquid" or kind=="Lava"
 local function sample(x,y,w,h,angle,tint)
  local thumb=new("ImageLabel",frame,{Name=kind,BackgroundColor3=C(item.hex),BorderSizePixel=0,
   Image=image,ScaleType=Enum.ScaleType.Crop,ImageColor3=C(tint),Rotation=angle,
   Position=UDim2.fromScale(x/48,y/46),Size=UDim2.fromScale(w/48,h/46)})
  new("UICorner",thumb,{CornerRadius=UDim.new(if liquid then .5 else .24,0)})
  new("UIStroke",thumb,{Color=C(navy),Transparency=.54,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
 end
 sample(7,5,34,34,-13,white)
 sample(3,26,16,15,16,"CECBD2")
 sample(29,24,16,17,21,"EFECEF")
 return frame
end
local indices={["Chromite"]=59,["Sapphire"]=13,["Bornite"]=8,["Obsidian"]=20,["Tanzanite"]=63,["Ruby"]=12,["Chalcopyrite"]=7,["Fluorite"]=31,["Unobtanium"]=96,["Spodumene"]=38,["Rutile"]=57,["Cassiterite"]=9,["LapisLazuli"]=21,["Moonstone"]=41,["Rhodonite"]=43,["Apatite"]=45,["Aquamarine"]=16,["Magnetite"]=6,["Wolframite"]=55,["Aragonite"]=49,["Dioptase"]=70,["Vanadinite"]=71,["Serpentine"]=77,["Amethyst"]=14,["Malachite"]=22,["Quartz"]=15,["Diamond"]=10,["Opal"]=40,["Bismuth"]=48,["Turquoise"]=24,["Halite"]=33,["Stibnite"]=51,["Wulfenite"]=72,["Muscovite"]=78,["TigersEye"]=28,["Jadeite"]=25,["Labradorite"]=39,["RedStoneOfAja"]=99,["Silver"]=2,["Zircon"]=64,["Sodalite"]=29,["Silmaril"]=98,["Arkenstone"]=97,["Mithril"]=89,["Orpiment"]=75,["Energon"]=94,["Dilithium"]=93,["Calcite"]=32,["Rhodochrosite"]=42,["Beskar"]=92,["Andalusite"]=68,["Ilmenite"]=58,["Uru"]=86,["LevitationStone"]=95,["Gypsum"]=34,["Spinel"]=65,["Molybdenite"]=52,["Cinnabar"]=50,["KyberCrystal"]=91,["Garnet"]=18,["Kryptonite"]=88,["Adamantium"]=87,["Platinum"]=60,["BlackTourmaline"]=37,["Azurite"]=23,["Chrysoberyl"]=67,["Sulfur"]=30,["Shattuckite"]=84,["Hemimorphite"]=83,["Pyromorphite"]=82,["Tremolite"]=81,["Iron"]=3,["Pyrite"]=4,["Heliodor"]=62,["Lepidolite"]=80,["Scheelite"]=56,["Peridot"]=19,["Crocoite"]=73,["Prehnite"]=76,["Sphalerite"]=53,["Realgar"]=74,["Iolite"]=66,["Epidote"]=69,["Galena"]=5,["Vibranium"]=85,["Orichalcum"]=90,["Kyanite"]=36,["Morganite"]=61,["Agate"]=26,["Gold"]=0,["Biotite"]=79,["Topaz"]=17,["Jasper"]=27,["Amazonite"]=44,["Cobaltite"]=54,["Emerald"]=11,["Celestite"]=47,["Chrysocolla"]=46,["Copper"]=1,["Barite"]=35}
local single={Iron="rbxassetid://87043874399409",Lapis="rbxassetid://134222295965989",Emerald="rbxassetid://79337180482562",Diamond="rbxassetid://100448513074265"}
local atlasImage="rbxassetid://94274475553839"
function trim.sample(cell,ore)
    if ore.terrain then return terrainIcon(cell,ore) end
    local ix=indices[ore.mesh]
    local img=obj("ImageLabel",cell,{Name="Mineral",BackgroundTransparency=1,
     Position=off(7,3),Size=off(48,46),ScaleType=Enum.ScaleType.Fit,
     Image=single[ore.key] or atlasImage})
    if not single[ore.key] then
     img.ImageRectSize=Vector2.new(100,100)
     img.ImageRectOffset=Vector2.new(math.round(ix%10*102.4)+1,math.round(math.floor(ix/10)*102.4)+1)
    end
 task.delay(2,function()
  if img.Parent and not img.IsLoaded then
   img:Destroy()
   local c=ore.hex or "78E5BA"
   local gem=rect(cell,20,11,27,29,c,6,35)
   obj("UIStroke",gem,{Color=color("B4C6D9"),Thickness=1})
   rect(gem,3,3,9,15,"FFFFFF",3,0,.5)
  end
 end)
 return img
end
local byId={} for _,list in pets do for _,item in list do byId[item[1]]=item end end
local data
local redraw
remote.OnClientEvent:Connect(function(d)
 data=d
 if redraw then redraw() end
end)
remote:FireServer("sync")
return function(gui,key,close)
 local canvas=obj("Frame",gui,{Name="Collection",Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ZIndex=20})
 local w,h,portrait,feedback
 local modal=key=="Pets" and "펫 장착" or "인벤토리"
 local petPage,petStyle=1,"Original"
 local owned,equipped,petStyles,ores
 local draw,selected
 local function show(m)
  if not m then close() return end
  modal=m feedback=nil draw()
 end
 local function picture(p,item,known,x,y,d,_,style)
  petImage(p,item,known,x,y,d,nil,style or petStyles[item[1]])
 end
 local petLab={names=M.names}
 local function summary(id)
  local best,value=M.best(data,id)
  local total=0
  for i=1,6 do total+=M.count(data,id,i) end
  return total,best,value
 end
 petLab.summary=summary
 local trim={sample=trim.sample}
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
-- Visual treatment only. Controls retain their existing size and events.
function trim.sheet(a,W,H,title,small)
 local base=rect(a,0,0,W,H,"111E2E",18)
 skin.edge(base,"50647B",1.5,0)
 rect(a,20,65,W-40,1,"394C63")

 local name=text(a,title,68,8,small and 94 or W-148,46,small and 19 or 23,"FFFAF0")
 name.TextXAlignment=Enum.TextXAlignment.Left
 name.Name="PanelTitle"
 local close=btn(a,"Close",W-56,9,43,43,function()show(nil)end)
 rect(close,2,2,39,39,"203044",10)
 for _,r in {45,-45} do rect(close,11,20,21,3,"F5F0E6",1,r) end
 return name
end
local function book()
 local isPet=true
 local names=petLab.names
 local colors={"919A95","79976D","488D86","5981AC","9471A2","D79B47"}
 local tab=petPage
 local list=pets[tab]
 local cols=portrait and 2 or (#list<=6 and 3 or 4)
 local count=math.ceil(#list/cols)
 local bw,bh=portrait and 370 or 728,portrait and (174+count*121) or 472
 if not isPet then bh=portrait and 680 or 560 else bh+=44 end
 local z=math.min(1.15,(w-16)/bw,(h-16)/bh)
 local a=btn(canvas,"Dialog",(w-bw*z)/2,(h-bh*z)/2,bw,bh,function()end)
 obj("UIScale",a,{Scale=z});a.ZIndex=6
 local ink,shade,white="FFFDF5","50647B","FFFFFF"
 local accent=colors[tab]
 trim.sheet(a,bw,bh,modal=="펫 장착" and "펫 관리" or "펫 도감",portrait)
 emblem(group(a,16,12,.6),"펫")
 local effectsBtn=btn(a,"PetEffects",portrait and 222 or 575,13,portrait and 76 or 82,36,function()show("펫 효과")end)
 rect(effectsBtn,0,0,portrait and 76 or 82,36,"394C63",10)
 text(effectsBtn,"펫 효과",0,0,portrait and 76 or 82,36,15,white)
 if not portrait then
  for i=1,3 do
   local x=228+(i-1)*46
   skin.edge(rect(a,x,12,38,38,"16233F",10),"9EA3E0",1,.4)
   if equipped[i] then
    local current=equipped[i]
    picture(a,current,true,x,12,38)
    btn(a,"Remove_"..current[1],x,12,38,38,function()equip(current)end)
   else
    rect(a,x+13,30,12,2,"87918E",1)
   end
  end
  text(a,feedback or "장착  "..#equipped.." / 3",368,9,198,44,feedback and 14 or 16,"F1DEBD")
 else
  text(a,#equipped.." / 3",163,13,54,36,15,white)
 end
 local tw=(bw-38)/#names
 for i,name in ipairs(names) do
  local selected=tab==i
  local W=tw-4
  local b=btn(a,"Rank"..i,21+tw*(i-1),78,W,40,function()feedback=nil;petPage=i;draw()end)
  rect(b,0,0,W,40,selected and "FF9987" or "203044",10)
  text(b,name,0,0,W,36,portrait and 14 or 17,selected and "111E2E" or "B4C6D9")
 end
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
  rect(tabButton,0,0,width,34,selected and "78E5BA" or "203044",9)
  text(tabButton,style,0,0,width,34,portrait and 13 or 16,selected and "111E2E" or "B4C6D9")
 end
 local cw=(bw-38)/cols
 local ch=portrait and 121 or count==1 and 210 or 155
 local d=math.min(ch-49,cw-22)
 for j,item in ipairs(list) do
  local row=math.floor((j-1)/cols)
  local n=math.min(cols,#list-row*cols)
  local x=(bw-cw*n)/2+((j-1)%cols)*cw+4
  local known=owned[item[1]]==true
  local worn=table.find(equipped,item)
  local active=worn and (petStyles[item[1]] or "Original")==petStyle
  local W,H=cw-8,ch-11
  local tile=rect(a,x,178+row*ch+((not portrait and count==1) and 48 or 0),W,H)
  rect(tile,0,0,W,H,active and "78E5BA" or "394C63",12)
  local face=rect(tile,2,2,W-4,H-4,known and "203044" or "40536B",11)

  rect(tile,12,9,22,3,active and "78E5BA" or "50647B",1)
  rect(tile,10,H-37,W-20,1,shade)
  local cx=W/2
  picture(tile,item,known,cx-d/2,4,d,nil,petStyle)
  if active then
   rect(tile,W-33,6,28,28,"3E6E61",4)
   rect(tile,W-29,20,10,4,white,2,44);rect(tile,W-24,17,16,4,white,2,-49)
  end

  local labelWidth=W-75
  local name=text(tile,known and item[2] or "???",9,H-35,labelWidth,30,15,known and ink or "D2DDE9")
  name.TextScaled=true
  obj("UITextSizeConstraint",name,{MinTextSize=9,MaxTextSize=16})
  if not known then
   rect(tile,W-67,H-33,58,26,"506481",9)
   text(tile,"미보유",W-67,H-33,58,26,13,white)
  end
  if known then
   if isPet then
    local badge=active and "해제" or worn and "변경" or #equipped==3 and "가득 참" or "장착"
    rect(tile,W-67,H-33,58,26,active and "3E6E61" or worn and "78573E" or #equipped==3 and "566568" or "915332",4)
    text(tile,badge,W-67,H-33,58,26,13,white)
    local total,best=petLab.summary(item[1])
    local chip=math.min(W-46,104)
    rect(tile,6,6,chip,24,"374648",4)
    local caption=text(tile,petLab.names[best].." · 합성 ×"..total,9,6,chip-6,24,13,white)
    caption.TextScaled=true
    obj("UITextSizeConstraint",caption,{MaxTextSize=13})
    btn(tile,"Fuse_"..item[1],0,0,W,H-36,function()selected=item show("펫 합성") end)
    btn(tile,"Equip_"..item[1],0,H-36,W,36,function()equip(item,petStyle)end)
   end
  end
 end
end

 draw=function()
  if not canvas.Parent then return end
  w,h=canvas.AbsoluteSize.X,canvas.AbsoluteSize.Y
  if w<1 or h<1 then return end
  portrait=h>w
  local old=canvas:FindFirstChild("BagOres",true)
  local offset=old and old.CanvasPosition or Vector2.zero
  canvas:ClearAllChildren()
  local back=obj("TextButton",canvas,{Name="Backdrop",Size=UDim2.fromScale(1,1),Text="",BackgroundColor3=color("0C1D37"),BackgroundTransparency=.45})
  back.Activated:Connect(close)
  if data and data.Unavailable then
   local msg=text(canvas,"채굴장 저장 기록을 불러오지 못했어요",0,h-24,w,24,14,"FFCD67")
   msg.ZIndex=10
   msg.BackgroundColor3=color(DARK)
   msg.BackgroundTransparency=.15
  end
  owned=data and data.Pets or {}
  petStyles=data and data.PetStyles or {}
  ores=data and data.Ores or {}
  equipped={}
  for _,id in ipairs(data and data.Equipped or {}) do table.insert(equipped,byId[id]) end
  if data and modal=="펫 장착" then book() return end
  local W,H=486,332
  local z=math.min(1.15,(w-16)/W,(h-16)/H)
  local a=btn(canvas,"Dialog",(w-W*z)/2,(h-H*z)/2,W,H,function()end)
  obj("UIScale",a,{Scale=z}) a.ZIndex=6
  local ink,white,deep,trimColor,top="FFFDF5","FFFFFF","B4C6D9","394C63","FFCD67"
  trim.sheet(a,W,H,modal,false)
  if key=="Pets" then emblem(group(a,16,12,.6)) else text(a,"▦",12,6,48,48,32,"FFCD67") end
  if not data then
   text(a,"채굴장 데이터를 불러오는 중…",15,145,456,48,18,ink)
   return
  end
 local function action(id,x,y,bw,fn,primary)
  local b=btn(a,id,x,y,bw,46,fn)
  rect(b,0,0,bw,46,"78E5BA",11)
  text(b,id,0,0,bw,46,17,"111E2E")
 end
 if key=="Inventory" then
  local items={}
  for _,ore in catalog.goods do
   if (ores[ore.key] or 0)>0 then table.insert(items,ore) end
  end
  -- Stack tiles represent ore types. Capacity counts individual pieces.
  local slots=math.max(36,math.ceil(#items/6)*6)
  local rows=math.ceil(slots/6)
  local grid=obj("ScrollingFrame",a,{Name="BagOres",Position=off(25,80),Size=off(438,225),
   CanvasSize=off(0,rows*57-3),BackgroundTransparency=1,BorderSizePixel=0,
   Active=true,ScrollingEnabled=true,ClipsDescendants=true,ElasticBehavior=Enum.ElasticBehavior.Never,
   ScrollBarThickness=9,ScrollBarImageColor3=color(top),ScrollingDirection=Enum.ScrollingDirection.Y})
  local current
  for slot=1,slots do
   local ore=items[slot]
   local x,y=(slot-1)%6*71,math.floor((slot-1)/6)*57
   local cell=rect(grid,x,y,68,54,ore and "50647B" or trimColor,9)
   cell.Name=ore and ore.key.."Slot" or "EmptySlot"..slot
   rect(cell,1,1,66,52,ore and "293E55" or "1A2A3D",8)
   if ore then
    trim.sample(cell,ore)
    local count="X"..ores[ore.key]
    local q=math.clamp(6+#count*7,21,62)
    local badge=rect(cell,66-q,2,q,15,"111E2E",3)
    badge.Name="CountBadge"
    local qty=text(badge,count,1,0,q-2,15,11,white)
    qty.Name="Quantity"
    qty.TextScaled=true
    obj("UITextSizeConstraint",qty,{MaxTextSize=11,MinTextSize=7})
    local tag=rect(cell,1,32,66,20,"111E2E",5)
    local l=text(tag,ore.label,2,0,62,20,12,white)
    l.TextScaled=true
    obj("UITextSizeConstraint",l,{MaxTextSize=12,MinTextSize=7})
    tag.Visible=false
    local b=obj("TextButton",cell,{Name="Inspect",Size=off(68,54),BackgroundTransparency=1,Text="",AutoButtonColor=false})
    local function reveal(on)
     if current and current~=tag then current.Visible=false end
     tag.Visible=on
     current=on and tag or nil
    end
    b.MouseEnter:Connect(function()
     if input.MouseEnabled and input:GetLastInputType()~=Enum.UserInputType.Touch then reveal(true) end
    end)
    b.MouseLeave:Connect(function()
     if current==tag and input:GetLastInputType()~=Enum.UserInputType.Touch then reveal(false) end
    end)
    b.Activated:Connect(function(event)
     if event and event.UserInputType==Enum.UserInputType.MouseButton1 then reveal(true) else reveal(not tag.Visible) end
    end)
   end
  end

   grid.CanvasPosition=offset
 elseif modal=="펫 합성" and selected then
  picture(a,selected,true,38,80,128,nil,petStyle)
  text(a,selected[2],24,206,156,24,17,ink)
  for rank,name in ipairs(M.names) do
   local y=75+26*(rank-1)
   rect(a,199,y,257,24,"203044",6)
   text(a,name,204,y,110,24,15,deep)
   text(a,M.count(data,selected[1],rank).."마리",311,y,140,24,15,ink)
  end
  text(a,"같은 등급 5마리 합성은 채굴장에서 할 수 있어요",10,235,466,22,14,deep)
  action("장착 관리",116,264,254,function()show("펫 장착")end,true)
 else
  if #equipped==0 then
   skin.hex(a,243,131,76,"B5AFE6","1C3147")
   emblem(group(a,211,99,1),"펫")
   text(a,"장착한 펫이 없어요",23,177,440,34,22,ink)
   text(a,"펫 도감에서 최대 3마리까지 장착할 수 있어요",21,210,444,25,15,deep)
  else
   for j=1,3 do
    local item=equipped[j]
    local y=80+(j-1)*55
    local tone=item and "394C63" or trimColor
    rect(a,28,y,430,50,"203044",4)
    rect(a,32,y+3,49,44,tone,4)
    if item then
     picture(a,item,true,32,y,49)
     text(a,item[2],83,y,109,50,17,ink)
     rect(a,197,y+7,252,36,tone,10,0,.44)
     text(a,effects(item),197,y+7,252,36,17,ink)
    else
     text(a,"+",32,y,49,48,24,deep)
     text(a,"빈 슬롯",83,y,109,50,16,deep)
    end
   end
  end
  action(#equipped>0 and "장착 관리" or "펫 도감 열기",116,248,254,function()show("펫 장착")end,true)

 end
 end
 redraw=draw
 canvas.Destroying:Once(function() if redraw==draw then redraw=nil end end)
 canvas:GetPropertyChangedSignal("AbsoluteSize"):Connect(draw)
 draw()
 return canvas
end
