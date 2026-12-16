local tools=require(game.ReplicatedStorage.ToolCatalog)
local rows={
 {"Soil",0,2,5,20,40},{"Soil",150,3,7,25,50},
 {"Stone",300,10,4,8,60},{"Stone",950,18,6,10,80},{"Stone",2250,30,10,16,100},
 {"Upper",2500,45,14,22,130},{"Upper",5000,65,22,32,160},
 {"Lower",7250,90,32,48,200},{"Lower",9700,130,48,72,260},{"Lower",11700,180,65,100,150},
 {"Lava",320,60,45,80,5},{"Liquid",12000,150,120,200,25},{"Liquid",14900,220,180,300,50},
 {"Iron",16000,300,120,180,400},{"Iron",18200,500,200,320,600},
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
    if stage==1 and level==1 then assert(hits==row[family+2]) end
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
assert(tools.hits(tools.tools.Gravity,"Terrain_Iron",19000,1)==13)
assert(tools.interval("Gravity",1)==1/16)
assert(tools.hits(tools.tools.Drill,"Terrain_Iron",19000,1)==320)
return {passed=count,gravity=13*tools.interval("Gravity",1),crank=320*tools.interval("Drill",1)}
