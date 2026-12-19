local tools=require(game.ReplicatedStorage.ToolCatalog:Clone())
local rows={
 {"Soil",0,2,5,20,40},{"Soil",150,4,7,25,50},
 {"Stone",300,10,3,5,60},{"Stone",950,18,7,6,80},{"Stone",2250,30,10,10,100},
 {"Upper",2500,45,14,10,130},{"Upper",5000,65,22,26,160},
 {"Lower",7250,90,32,29,200},{"Lower",9700,130,48,42,260},{"Lower",11700,180,65,55,300},
 {"Lava",320,60,45,80,5},{"Liquid",12000,150,120,200,36},{"Liquid",14900,220,180,300,150},
 {"Iron",16000,300,72,78,400},{"Iron",18200,500,200,320,600},
 {"Lava",3900,60,45,80,16},{"Lava",8500,60,45,80,20},
}
local count=0
for family,track in tools.tracks do
 for stage,id in track do
  local spec=tools.tools[id]
  for level=1,5 do
   local period=tools.interval(id,level)
   if stage>1 then assert(period<tools.interval(track[stage-1],level)) end
   for _,row in rows do
    local key="Terrain_"..row[1]
    local hits=tools.hits(spec,key,row[2],level)
    if stage==1 and level==1 then assert(hits==row[family+2],id.." "..key.." "..hits) end
    if stage>1 then
     local prev=tools.tools[track[stage-1]]
     assert(hits<=tools.hits(prev,key,row[2],level),id.." loses power on "..key)
    end
    local damage=tools.damage(spec,key,row[2],level)
    if level>1 then assert(hits<=tools.hits(spec,key,row[2],level-1)) end
    for _,full in {128,255} do
     local left,carry=full,0
     for strike=1,hits do
      local ticks,rest=tools.wear(left,full,damage,1,carry)
      carry=rest
      left-=ticks
      assert((left==0)==(strike==hits),id.." "..key.." "..strike.."/"..hits)
     end
     count+=1
    end
   end
  end
 end
end
-- Representative material encountered with each purchase, including pre-purchases.
local targets={{1,1,2},{3,3,4,4,6,7,9,14},{5,7,8,9,14,14,15,15},{11,16,17,12,12,12,13,13}}
local ranges={{.95,1.5},{1.4,2},{.8,1.3},{.8,1.5}}
local cases=0
for family,track in tools.tracks do
 for stage,id in track do
  local row=rows[targets[family][stage]]
  local time=tools.hits(tools.tools[id],"Terrain_"..row[1],row[2],1)*tools.interval(id,1)
  assert(time>=ranges[family][1] and time<=ranges[family][2],id.." "..time)
  cases+=1
 end
end
assert(cases==27)
assert(tools.hits(tools.tools.Gravity,"Terrain_Iron",19000,1)==13)
assert(tools.interval("Gravity",1)==1/16)
assert(tools.hits(tools.tools.Drill,"Terrain_Iron",19000,1)==320)
return {passed=count,gravity=13*tools.interval("Gravity",1),crank=320*tools.interval("Drill",1)}
