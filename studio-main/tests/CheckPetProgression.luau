-- Run in the main place in Edit mode. Uses only in-memory profiles and cloned kiosks.
assert(game.PlaceId==101836088541822 and not game.RunService:IsRunning())
local rs=game.ReplicatedStorage
local server=game.ServerScriptService
local isolated=Instance.new("Folder")
local catalog=rs.ToolCatalog:Clone()
catalog.Parent=isolated
local cash=require(catalog).cash
assert(type(cash.purchasePrice)=="function","Missing ToolCatalog.cash.purchasePrice in latest source")
local function detached(source)
 source=source:gsub('game:GetService%("ReplicatedStorage"%):WaitForChild%("ToolCatalog"%)','script.Parent.ToolCatalog')
 source=source:gsub('game:GetService%("ReplicatedStorage"%)%.ToolCatalog','script.Parent.ToolCatalog')
 source=source:gsub('game%.ReplicatedStorage:WaitForChild%("ToolCatalog"%)','script.Parent.ToolCatalog')
 source=source:gsub("game%.ReplicatedStorage%.ToolCatalog","script.Parent.ToolCatalog")
 source=source:gsub('rs:WaitForChild%("ToolCatalog"%)','script.Parent.ToolCatalog')
 source=source:gsub("rs%.ToolCatalog","script.Parent.ToolCatalog")
 source=source:gsub('rs:WaitForChild%("PetProgression"%)','script.Parent.PetProgression')
 return source
end
local progression=rs.PetProgression:Clone()
progression.Source=detached(progression.Source)
progression.Parent=isolated
local lab=require(progression)
local function module(source)
 local m=Instance.new("ModuleScript")
 m.Source=detached(source)
 m.Parent=isolated
 local result=require(m)
 m:Destroy()
 return result
end
local function section(s,a,b)
 local start=assert(s:find(a,1,true),a)
 return s:sub(start,assert(s:find(b,start+1,true),b)-1)
end
local price=assert(tonumber(lab.machines[1].price))
assert(price>0 and price%1==0)
local d={Pets={pet0=true},Equipped={"pet0"},PetStyles={pet0="Core"},Coins=price-1}
assert(lab.count(d,"pet0",1)==1 and not lab.fuse(d,"pet0",1))
assert(not lab.draw(d,1,Random.new(),cash) and d.Coins==price-1)
for i=1,24 do lab.add(d,"pet0") end
for i=1,5 do assert(lab.fuse(d,"pet0",1)) end
assert(not lab.fuse(d,"pet0",1) and not lab.fuse(d,"pet1",2))
assert(lab.fuse(d,"pet0",2))
local http=game.HttpService
d=http:JSONDecode(http:JSONEncode(d))
local r,v=lab.best(d,"pet0")
assert(lab.valid(d) and r==3 and v==5.4 and d.Equipped[1]=="pet0" and d.PetStyles.pet0=="Core")
for i=1,5 do lab.add(d,"pet29") end
assert(not lab.fuse(d,"pet29",6))
assert(not lab.valid({Pets=d.Pets,PetStacks={pet29={["1"]=5}}}))
for i,spec in ipairs(lab.machines) do
 local sum=0
 for rank,weight in ipairs(spec.weights) do
  if weight>0 then
   for _,roll in {sum+1,sum+weight} do
    local rng={NextInteger=function(_,a,b) return if b==10000 then roll else a end}
    local t={Pets={},Coins=spec.price}
    local id,grade=lab.draw(t,i,rng,cash)
    assert(grade==rank and lab.native[id]==rank and tonumber(t.Coins)==0 and lab.valid(t))
   end
  end
  sum+=weight
 end
 assert(sum==10000)
end
local factory=module("return function(petLab,cash,d) local api={} local function get()return d end local function sync()end\n"..section(server.HUDData.Source,"local randomPet=Random.new()","function api.GrantPet").."return api end")
local api=factory(lab,cash,d)
assert(api.PetPower({}).pet0==5.4)
d.Coins=price*2
local rev=d.PetRevision
assert(api.PetAction({},"draw",1,0,rev))
assert(not api.PetAction({},"draw",1,0,rev) and tonumber(d.Coins)==price)
local init=module("return function(plaza,lab) local stations={}\n"..section(server.PetStations.Source,"for _,cabinet","remote.OnServerEvent").."return stations end")
local plaza=workspace.Core52.Plaza["Open Pet Gacha"]:Clone()
local stations=init(plaza,lab)
for i=1,3 do assert(stations[i].OpenPets.MaxActivationDistance==12) end
local simulate=module("return function(api,remote,ready,stations,session,limits)\n"..section(server.PetStations.Source,"remote.OnServerEvent","game.Players.PlayerRemoving").."end")
local host={UserId=123}
local pl={}
local root={Position=stations[1].WorldPosition}
local callback
local event={OnServerEvent={Connect=function(_,fn)callback=fn end},FireClient=function()end}
local limits={}
local sessions={[pl]={id=1,host=host}}
simulate(api,event,function()return root,host end,stations,sessions,limits)
local function request(slot,owner)
 limits[pl]=nil
 callback(pl,"draw",slot,0,d.PetRevision,owner)
end
request(1,124)
request(2,123)
root.Position+=Vector3.yAxis*15
request(1,123)
assert(tonumber(d.Coins)==price)
root.Position=stations[1].WorldPosition
request(1,123)
assert(tonumber(d.Coins)==0)
plaza:Destroy()
local panel=module((rs.PetPanel.Source:gsub("return panel%s*$","station=1\nreturn panel",1)))
panel.data=d
local canvas=Instance.new("Frame")
local function mock(parent)
 local frame=Instance.new("Frame")
 frame.Parent=if typeof(parent)=="Instance" then parent else canvas
 return frame
end
local names={}
local function button(_,name)names[name]=true return mock(canvas) end
local sample={{}}
for i=0,29 do table.insert(sample[1],{"pet"..i,"Pet "..i}) end
local function render(mode)
 panel.draw(mode,canvas,375,640,mock,mock,button,mock,function(parent)return Instance.new("TextLabel",parent)end,function(kind,parent,props) local o=Instance.new(kind,parent) for k,v in props or {} do o[k]=v end return o end,mock,sample,{})
end
render("펫 뽑기")
panel.pick("pet0",render)
assert(names.FusePet and names.DrawPet and names.Grade6)
canvas:Destroy()
isolated:Destroy()
return "PASS: 3 kiosks, odds, coin debit, stale requests, legacy counts, fusion, save roundtrip, bonuses, both panels"
