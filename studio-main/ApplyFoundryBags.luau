-- Run in Studio Edit before ApplyMineHUD. Reuse the imported GLB or rebuild from published mesh IDs.
local rs=game:GetService("ReplicatedStorage")
local V=Vector3.new
local imported=workspace:FindFirstChild("BagKit0")
local old=rs:FindFirstChild("FoundryBags")
local models=Instance.new("Folder")
models.Name="FoundryBags"
local parts={}
for _,source in {old or false,imported or false} do
 if source then
  for _,p in source:GetDescendants() do
   if p:IsA("MeshPart") then parts[p.Name]=p end
  end
 end
end
-- mesh, asset, tier, centre, bounds, sRGB, Blender material
local data={
 {"Bag01M000","89964866969023",1,V(0,0,-0.077),V(0.745,1.22,0.856),"713723","Hide"},
 {"Bag01M001","76970358314139",1,V(0,0.074,0.0005),V(0.77,0.758,1.096),"E1AB63","Canvas"},
 {"Bag01M002","71093484783904",1,V(0,0.047,0),V(1.35072,1.394,1.1424),"B96732","Oak"},
 {"Bag01M003","134217726766767",1,V(0,-0.169,0.59168),V(0.38388,0.38388,0.18463),"BE6923","Brass"},
 {"Bag01M004","88394570497769",1,V(0,-0.169,0.65438),V(0.2563,0.2563,0.14883),"FFB538","Gold"},
 {"Bag02M005","133815619687943",2,V(0,0.0975,0.042),V(1.458,1.715,1.094),"713723","Hide"},
 {"Bag02M006","139157293147704",2,V(0,0.25818,0.04),V(0.79,1.3343,1.175),"FFB538","Gold"},
 {"Bag02M007","86538689275344",2,V(0,0.05,0.175),V(1.08,1.28,0.78),"B96732","Oak"},
 {"Bag02M008","139042646096978",2,V(0,0.04,0.635),V(0.711,0.102,0.03),"101320","Rubber"},
 {"Bag02M009","81267936427567",2,V(0,0.33,0.508),V(0.26,0.12,0.052),"E1AB63","Canvas"},
 {"Bag03M010","72347358460064",3,V(0,0.0975,-0.007),V(1.458,1.715,0.996),"B96732","Oak"},
 {"Bag03M011","127879199319106",3,V(0,0.25818,0.05125),V(0.79,1.3343,1.1975),"8592A8","Steel"},
 {"Bag03M012","125701734899657",3,V(0,-0.02,0.132),V(1.16,1.47,0.914),"713723","Hide"},
 {"Bag03M013","115457575772553",3,V(0,0.04,0.635),V(0.711,0.102,0.03),"101320","Rubber"},
 {"Bag03M014","115921083695302",3,V(0,0.502,0.53),V(1.29475,0.235,0.065),"E1AB63","Canvas"},
 {"Bag04M015","70411069768597",4,V(0,0.0975,0.042),V(1.638,1.715,1.094),"713723","Hide"},
 {"Bag04M016","108760873660194",4,V(0,0.08517,0.0575),V(1.58576,1.68033,1.21),"E67B44","Copper"},
 {"Bag04M017","98398741781761",4,V(0,0.05,0.175),V(1.08,1.28,0.78),"B96732","Oak"},
 {"Bag04M018","105930865660837",4,V(0,0.02,0.30935),V(1.5026,1.13,0.6813),"101320","Rubber"},
 {"Bag04M019","134570093300815",4,V(0,0.33,0.6),V(0.08583,0.07794,0.034),"E1EBFA","Platinum"},
 {"Bag05M020","131779479750286",5,V(0,0.0975,-0.005),V(1.65175,1.715,1),"202536","Gunmetal"},
 {"Bag05M021","102632144351564",5,V(0,0.08517,-0.05025),V(1.69975,1.68033,0.9945),"8592A8","Steel"},
 {"Bag05M022","81561686993007",5,V(0,0.05,0.1625),V(1.08,1.28,0.755),"F99D13","Amber"},
 {"Bag05M023","126443975498033",5,V(0,-0.02,0.04),V(1.5458,1.1716,0.1798),"101320","Rubber"},
 {"Bag05M024","128624249549511",5,V(0,-0.385,0.43),V(1.01257,0.27039,0.065),"E1EBFA","Platinum"},
 {"Bag06M025","80331872164568",6,V(0,0.0975,0.042),V(1.65175,1.715,1.094),"BE6923","Brass"},
 {"Bag06M026","96077477852248",6,V(0,0.08517,-0.05025),V(1.69975,1.68033,0.9945),"FFB538","Gold"},
 {"Bag06M027","94810817196988",6,V(0,0.05,0.08),V(1.08,1.28,0.59),"713723","Hide"},
 {"Bag06M028","92635825302862",6,V(0,-0.02,0.29955),V(1.5458,1.1716,0.6989),"101320","Rubber"},
 {"Bag06M029","105324974050569",6,V(0,0.23965,0.448),V(1.47155,0.59287,0.118),"E1EBFA","Platinum"},
 {"Bag06M030","75959294170847",6,V(0,0.21,0.594),V(0.3584,0.3584,0.035),"FFF1D9","Pearl"},
 {"Bag06M031","94355368196283",6,V(0.05376,0.25256,0.631),V(0.12403,0.10469,0.018),"BB1D22","Vermilion"},
 {"Bag07M032","74033152099167",7,V(0,0.0975,-0.0485),V(1.65175,1.715,0.913),"101320","Rubber"},
 {"Bag07M033","99583753305770",7,V(0,0.08517,-0.05025),V(1.69975,1.68033,0.9945),"8592A8","Steel"},
 {"Bag07M034","100314276319260",7,V(0,0.05,0.2175),V(1.08,1.28,0.865),"202536","Gunmetal"},
 {"Bag07M035","74071320821253",7,V(0,0,0.482),V(0.708,1.055,0.212),"E1EBFA","Platinum"},
 {"Bag07M036","92155043994800",7,V(0,0.32,0.482),V(0.796,0.29,0.29575),"E67B44","Copper"},
 {"Bag08M037","127179667070592",8,V(0,0.0975,-0.0485),V(1.65175,1.715,0.913),"713723","Hide"},
 {"Bag08M038","119669032507774",8,V(0,0.08517,-0.006),V(1.69975,1.68033,1.083),"BE6923","Brass"},
 {"Bag08M039","132232520254087",8,V(0,0.05,0.306),V(1.08,1.28,1.042),"B96732","Oak"},
 {"Bag08M040","91685675089754",8,V(0,-0.02,0.22105),V(1.5458,1.1716,0.5419),"101320","Rubber"},
 {"Bag08M041","128089699852759",8,V(0,0,0.57325),V(0.866,0.866,0.1925),"8592A8","Steel"},
 {"Bag08M042","126544741446679",8,V(0,0,0.592),V(0.142,0.142,0.03),"FFB538","Gold"},
 {"Bag09M043","126919762343773",9,V(0,0.0975,0.07),V(1.65175,1.715,1.15),"101320","Rubber"},
 {"Bag09M044","79341322870717",9,V(0,0.08517,0.02325),V(1.69975,1.68033,1.1415),"BE6923","Brass"},
 {"Bag09M045","137421744064733",9,V(0,0.05,0.08),V(1.08,1.28,0.59),"202536","Gunmetal"},
 {"Bag09M046","88728890358815",9,V(0,0,0.496),V(0.90003,1.06327,0.065),"8592A8","Steel"},
 {"Bag09M047","85020927296720",9,V(0,0,0.609),V(0.90583,1.05794,0.034),"E1EBFA","Platinum"},
 {"Bag09M048","110735051384832",9,V(0,0,0.575),V(0.338,0.338,0.07),"FFB538","Gold"},
 {"Bag10M049","81908830930472",10,V(0,0.0975,0.04494),V(1.65175,1.715,1.09988),"101320","Rubber"},
 {"Bag10M050","133516897209935",10,V(0,0.08517,0.03675),V(1.69975,1.68033,1.1685),"E67B44","Copper"},
 {"Bag10M051","106270018454684",10,V(0,0.05,0.08),V(1.08,1.28,0.59),"202536","Gunmetal"},
 {"Bag10M052","104408703488809",10,V(0,0,0.47),V(0.109,0.462,0.094),"FF4109","Magma"},
 {"Bag11M053","140366263545877",11,V(0,0.0975,0.2345),V(1.65175,1.715,1.479),"BE6923","Brass"},
 {"Bag11M054","132308553298210",11,V(0,0.08517,0.19),V(1.69975,1.68033,1.475),"FFB538","Gold"},
 {"Bag11M055","134728025981389",11,V(0,0.05,0.2915),V(1.08,1.28,1.013),"E67B44","Copper"},
 {"Bag11M056","83714218907959",11,V(0,-0.02,0.41905),V(1.5458,1.1716,0.9379),"101320","Rubber"},
 {"Bag11M057","109620007495622",11,V(-0.193,0.24,0.833),V(0.2944,0.2944,0.035),"FFF1D9","Pearl"},
 {"Bag11M058","111686065429929",11,V(-0.14884,0.27496,0.87),V(0.10483,0.08949,0.018),"BB1D22","Vermilion"},
 {"Bag11M059","104748350436556",11,V(0.152,-0.173,0.984),V(0.142,0.142,0.03),"E1EBFA","Platinum"},
 {"Bag12M060","124831207356258",12,V(0,0.0975,-0.0485),V(1.15,1.715,0.913),"E1EBFA","Platinum"},
 {"Bag12M061","78375618601331",12,V(0,0.08517,0.05673),V(2.46663,1.68033,1.20846),"FFB538","Gold"},
 {"Bag12M062","132780579659925",12,V(0,0.05,0.085),V(2.38539,1.28,0.6),"FFF1D9","Pearl"},
 {"Bag12M063","77991370347981",12,V(0,0,0.59742),V(0.50975,0.6807,0.2198),"42DFFF","Plasma"},
 {"Bag13M064","101187263112929",13,V(0,0.0975,0.045),V(1.65175,1.715,1.1),"202536","Gunmetal"},
 {"Bag13M065","75290366544612",13,V(0,0.08517,-0.05025),V(1.69975,1.68033,0.9945),"8592A8","Steel"},
 {"Bag13M066","70599471108338",13,V(0,0.05,0.1715),V(1.08,1.28,0.773),"F99D13","Amber"},
 {"Bag13M067","129299905079915",13,V(0,-0.02,0.27555),V(1.5458,1.1716,0.6509),"101320","Rubber"},
 {"Bag13M068","92659388649982",13,V(0,-0.34,0.62),V(0.08583,0.07794,0.034),"E1EBFA","Platinum"},
 {"Bag14M069","92687429883535",14,V(0,0.0975,0.0712),V(2.01506,1.715,1.2374),"FFB538","Gold"},
 {"Bag14M070","85379529644920",14,V(0,0.05,0.08),V(1.08,1.28,0.59),"FFF1D9","Pearl"},
 {"Bag14M071","126645404750435",14,V(0,-0.02,0.04),V(1.5458,1.1716,0.1798),"101320","Rubber"},
 {"Bag14M072","131455066011841",14,V(0,0,0.5924),V(1.738,1.00221,0.2538),"42DFFF","Plasma"},
 {"Bag15M073","137431722130896",15,V(0,0.0975,-0.0485),V(1.65175,1.715,0.913),"202536","Gunmetal"},
 {"Bag15M074","116389810139150",15,V(0,0.08517,-0.0035),V(1.69975,1.68033,1.088),"E1EBFA","Platinum"},
 {"Bag15M075","127713098587152",15,V(0,0.05,0.08),V(1.08,1.28,0.59),"14489B","Cobalt"},
 {"Bag15M076","136576032364683",15,V(0,-0.02,0.22355),V(1.5458,1.1716,0.5469),"101320","Rubber"},
 {"Bag15M077","117133791756456",15,V(0,0.026,0.5345),V(0.878,0.86,0.105),"8592A8","Steel"},
 {"Bag15M078","105766486959062",15,V(0,0.026,0.597),V(0.588,0.57,0.03),"37ABDF","Ice"},
 {"Bag16M079","122151334992351",16,V(0,0.0975,-0.0485),V(1.65175,1.715,0.913),"101320","Rubber"},
 {"Bag16M080","111515354311802",16,V(0,0.08517,-0.05025),V(1.69975,1.68033,0.9945),"BE6923","Brass"},
 {"Bag16M081","80711994418997",16,V(0,0.07362,0.12375),V(1.67395,1.32725,0.6775),"202536","Gunmetal"},
 {"Bag16M082","122071271881636",16,V(0,0.004,0.52314),V(0.90301,1.12435,0.26328),"FF4109","Magma"},
 {"Bag17M083","85714885708195",17,V(0,0.0975,0.00275),V(1.65175,1.715,1.0155),"202536","Gunmetal"},
 {"Bag17M084","111717286904242",17,V(0,0.08517,0.00475),V(1.69975,1.68033,1.1045),"FFB538","Gold"},
 {"Bag17M085","79920964068975",17,V(0,0.05,0.20825),V(1.085,1.28,0.8465),"F99D13","Amber"},
 {"Bag17M086","106300683595753",17,V(0,0.0476,0.30055),V(1.5458,1.3068,0.7009),"101320","Rubber"},
 {"Bag17M087","130931751351250",17,V(0,0.265,0.567),V(0.142,0.142,0.03),"E1EBFA","Platinum"},
 {"Bag18M088","125903540952805",18,V(0,0.0975,-0.0485),V(1.15,1.715,0.913),"202536","Gunmetal"},
 {"Bag18M089","101229252444824",18,V(0,0.08517,0.01892),V(1.16,1.68033,1.13285),"37ABDF","Ice"},
 {"Bag18M090","87842405015222",18,V(0,0.08317,0.08),V(2.36298,1.34633,0.59),"141749","Ultramarine"},
 {"Bag18M091","98236259557379",18,V(0,0.24545,0.42652),V(2.2783,0.96726,0.33805),"42DFFF","Plasma"},
 {"Bag19M092","131965219411381",19,V(0,0.0975,-0.0485),V(1.65175,1.715,0.913),"101320","Rubber"},
 {"Bag19M093","101746412380675",19,V(0,0.08517,-0.05025),V(1.69975,1.68033,0.9945),"E67B44","Copper"},
 {"Bag19M094","80722547783706",19,V(0,0.12517,0.10425),V(1.34638,1.43034,0.6385),"202536","Gunmetal"},
 {"Bag19M095","72619771975670",19,V(0,0.35525,0.156),V(0.958,1.2005,0.63),"FF4109","Magma"},
 {"Bag20M096","136912253319745",20,V(0,0.0975,0.018),V(1.65175,1.715,1.046),"BE6923","Brass"},
 {"Bag20M097","112377099909160",20,V(0.00564,0.05439,0.07075),V(1.71103,1.7419,1.2365),"FFB538","Gold"},
 {"Bag20M098","79675821179187",20,V(0,0.05,0.2993),V(1.08,1.28,1.0286),"FFF1D9","Pearl"},
 {"Bag20M099","109596557339716",20,V(0,-0.02,0.04),V(1.5458,1.1716,0.1798),"101320","Rubber"},
 {"Bag20M100","126146377119768",20,V(0,0,0.597),V(0.764,0.764,0.07),"FFB734","Solar"},
 {"Bag21M101","81829391591441",21,V(0,0.0975,-0.0015),V(1.97227,1.715,1.007),"6728C2","Amethyst"},
 {"Bag21M102","78430756428067",21,V(0,0.08517,0.07375),V(1.91611,1.68033,1.2425),"C080FF","Flux"},
 {"Bag21M103","136326534323357",21,V(0,0.05,0.08),V(1.08,1.28,0.59),"141749","Ultramarine"},
 {"Bag21M104","112629744603860",21,V(0,0,0.613),V(1.014,1.014,0.234),"101320","Rubber"},
 {"Bag22M105","112111493009229",22,V(0,0.0975,-0.0485),V(1.15,1.715,0.913),"101320","Rubber"},
 {"Bag22M106","120970181566606",22,V(0,0.08517,0.08684),V(1.45325,1.68033,1.26867),"FFB538","Gold"},
 {"Bag22M107","111012518222281",22,V(0,0.1495,0.27022),V(1.77968,1.479,0.97044),"BB1D22","Vermilion"},
 {"Bag23M108","72561428768465",23,V(0,0.0975,-0.0485),V(1.65175,1.715,0.913),"14489B","Cobalt"},
 {"Bag23M109","92964398531656",23,V(0,0.04721,-0.0091),V(1.69975,1.75625,1.0768),"37ABDF","Ice"},
 {"Bag23M110","120514987952408",23,V(0,0.05,0.1765),V(1.08,1.28,0.783),"E1EBFA","Platinum"},
 {"Bag23M111","129680410459930",23,V(0,-0.02,0.21405),V(1.5458,1.1716,0.5279),"101320","Rubber"},
 {"Bag23M112","83568090048845",23,V(0,-0.26554,0.28537),V(1.71575,1.35107,0.71474),"42DFFF","Plasma"},
 {"Bag24M113","74098556318894",24,V(0,0.0975,-0.0485),V(1.65175,1.715,0.913),"101320","Rubber"},
 {"Bag24M114","79449912639380",24,V(0,0.08517,-0.05025),V(1.69975,1.68033,0.9945),"BE6923","Brass"},
 {"Bag24M115","118260567834491",24,V(0,0.12517,0.14125),V(1.77811,1.43034,0.7125),"202536","Gunmetal"},
 {"Bag24M116","86653305511357",24,V(0,0.13258,0.20765),V(1.40777,1.64583,0.73329),"FF4109","Magma"},
 {"Bag25M117","82669631411465",25,V(0,0.0975,-0.0485),V(1.15,1.715,0.913),"141749","Ultramarine"},
 {"Bag25M118","100465501602649",25,V(0,0.08517,0.08219),V(2.26925,1.68033,1.25938),"FFB538","Gold"},
 {"Bag25M119","74523611531150",25,V(0,0.05,0.08),V(1.08,1.28,0.59),"14489B","Cobalt"},
 {"Bag25M120","98425998182732",25,V(0,0,0.19671),V(1.6584,1.3164,0.14318),"FFB734","Solar"},
 {"Bag25M121","77638758203100",25,V(0,0,0.48559),V(1.97382,0.81239,0.50818),"37ABDF","Ice"},
 {"Bag25M122","101119055151120",25,V(0,0,0.55181),V(1.69273,0.81721,0.48837),"42DFFF","Plasma"},
}
local neon={Solar=true,Flux=true,Magma=true,Plasma=true}
local metal={Steel=true,Platinum=true,Gold=true,Brass=true,Copper=true}
-- Keep registered mesh IDs. Separate material shells from the same tier by a few thousandths of a stud.
local layer={}
local function finishPart(p,tier,size,center,material)
 local index=layer[tier] or 0
 layer[tier]=index+1
 local delta=index*.0016
 p.Size=size* (1+delta*.55)
 p.CFrame=CFrame.new(center+V(0,0,delta))*CFrame.Angles(0,math.pi,0)
 p.RenderFidelity=Enum.RenderFidelity.Precise
 p.CastShadow=index==0
 if material=="Hide" or material=="Oak" then
  p.Material=Enum.Material.Leather
 elseif material=="Canvas" then
  p.Material=Enum.Material.Fabric
 elseif material=="Gunmetal" then
  p.Material=Enum.Material.Metal
 elseif material=="Rubber" then
  p.Material=Enum.Material.Rubber
 end
end
local count=0
for _,row in data do
 local key,id,tier,center,size,hex,material=table.unpack(row)
 local model=models:FindFirstChild(tostring(tier))
 if not model then
  model=Instance.new("Model")
  model.Name=tostring(tier)
  model.Parent=models
 end
 local p=parts[key]
 if p and p.MeshId=="rbxassetid://"..id then
  p=p:Clone()
 else
  p=game:GetService("AssetService"):CreateMeshPartAsync(Content.fromUri("rbxassetid://"..id),{CollisionFidelity=Enum.CollisionFidelity.Box})
 end
 p:ClearAllChildren()
 p.Name=key
 p.Anchored=true
 p.CanCollide=false
 p.CanTouch=false
 p.CanQuery=false
 p.Massless=true
 p.Size=size
 p.PivotOffset=CFrame.identity
 p.CFrame=CFrame.new(center)*CFrame.Angles(0,math.pi,0)
 p.Color=Color3.fromHex(hex)
 p.Material=if neon[material] then Enum.Material.Neon elseif metal[material] then Enum.Material.Metal else Enum.Material.SmoothPlastic
 finishPart(p,tier,size,center,material)
 p.Parent=model
 count+=1
end
assert(count==123 and #models:GetChildren()==25)
for _,m in models:GetChildren() do m.WorldPivot=CFrame.identity end
local visuals=Instance.new("ModuleScript")
visuals.Name="Display"
visuals.Source=[==[
local models=script.Parent
local display={}
function display.icon(parent,tier)
 local source=models:FindFirstChild(tostring(tier))
 if not source then return false end
 local view=Instance.new("ViewportFrame")
 view.Name="BagPreview"
 view.Size=UDim2.fromScale(1,1)
 view.BackgroundTransparency=1
 view.ZIndex=parent.ZIndex
 view.Ambient=Color3.fromRGB(186,192,209)
 view.LightColor=Color3.fromRGB(255,237,210)
 view.LightDirection=Vector3.new(.45,-.8,-1)
 local camera=Instance.new("Camera")
 camera.FieldOfView=27
 camera.Parent=view
 view.CurrentCamera=camera
 local bag=source:Clone()
 bag.Parent=view
 local center,size=bag:GetBoundingBox()
 local target=center.Position
 local eye=Vector3.new(.34,.24,1).Unit
 local direction=CFrame.lookAt(Vector3.zero,eye)
 local distance=0
 for _,part in bag:GetChildren() do
  for x=-1,1,2 do for y=-1,1,2 do for z=-1,1,2 do
   local point=part.CFrame:PointToWorldSpace(part.Size*Vector3.new(x,y,z)*.5)
   local v=direction:VectorToObjectSpace(point-target)
   distance=math.max(distance,math.max(math.abs(v.X),math.abs(v.Y))*1.04/math.tan(math.rad(13.5))-v.Z)
  end end end
 end
 camera.CFrame=CFrame.lookAt(target+eye*distance,target)
 for _,prior in parent:GetChildren() do
  if prior.Name=="BagPreview" and prior:IsA("ViewportFrame") then prior:Destroy() end
 end
 view.Parent=parent
 return true
end
function display.wear(torso,tier)
 local old=torso:FindFirstChild("DTCMiningBag")
 local scale=math.clamp(torso.Size.X/2,.65,1.35)*(.71+.009*tier)
 if old and old:GetAttribute("Tier")==tier and math.abs(old:GetScale()-scale)<.001 then return old end
 local source=models:FindFirstChild(tostring(tier))
 if not source then return end
 local bag=source:Clone()
 bag.Name="DTCMiningBag"
 bag:SetAttribute("Tier",tier)
 bag:ScaleTo(scale)
 bag:PivotTo(torso.CFrame*CFrame.new(0,-.13*scale,torso.Size.Z/2+.35*scale))
 for _,part in bag:GetChildren() do
  part.Anchored=false
  part.RootPriority=-127
  local joint=Instance.new("WeldConstraint")
  joint.Part0=torso
  joint.Part1=part
  joint.Parent=part
 end
 if old then old:Destroy() end
 bag.Parent=torso
 return bag
end
return display
]==]
visuals.Parent=models
local server=Instance.new("Script")
server.Name="FoundryBagService"
server.Source=[==[
local players=game:GetService("Players")
local display=require(game.ReplicatedStorage:WaitForChild("FoundryBags"):WaitForChild("Display"))
local function bind(player)
 local sizeWatch
 local function update()
  local character=player.Character
  local tier=player:GetAttribute("BagVisualTier")
  if not character or not tier then return end
  local torso=character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
  if torso then display.wear(torso,tier) end
 end
 local function spawnBag(character)
  local humanoid=character:WaitForChild("Humanoid",15)
  if not humanoid then return end
  local torso=character:WaitForChild(if humanoid.RigType==Enum.HumanoidRigType.R15 then "UpperTorso" else "Torso",15)
  if not torso or player.Character~=character then return end
  if sizeWatch then sizeWatch:Disconnect() end
  sizeWatch=torso:GetPropertyChangedSignal("Size"):Connect(update)
  update()
 end
 player:GetAttributeChangedSignal("BagVisualTier"):Connect(update)
 player.CharacterAdded:Connect(spawnBag)
 if player.Character then task.spawn(spawnBag,player.Character) end
end
players.PlayerAdded:Connect(bind)
for _,player in players:GetPlayers() do task.spawn(bind,player) end
]==]
local existing=game.ServerScriptService:FindFirstChild(server.Name)
if existing then existing:Destroy() end
if old then old:Destroy() end
models.Parent=rs
server.Parent=game.ServerScriptService
-- Leave any manual source import in place for its owner to review.
game:GetService("ChangeHistoryService"):SetWaypoint("Install Foundry bag models")
return count
