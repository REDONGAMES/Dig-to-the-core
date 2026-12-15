-- Run with the HUDService tickHeat function and no equipped pets.
return function(tickHeat)
 local function sample(depth,seconds,start)
  local s={heat=start or 0,equipped={}}
  tickHeat(s,depth,seconds)
  return s.heat
 end
 local shallow=sample(1000,10)
 assert(shallow>0 and sample(1000,20)>shallow)
 assert(sample(10000,10)>shallow and sample(20000,10)>sample(10000,10))
 assert(sample(0,1,80)<80 and sample(1,1,80)>80)
 assert(sample(20000,1000)==100 and sample(0,1000,100)==0)
 local s={heat=0,equipped={}}
 for _=1,100 do tickHeat(s,1000,.1) end
 assert(math.abs(s.heat-shallow)<.0001)
 local dry={heat=0,equipped={}}
 local lava={heat=0,equipped={}}
 local outer={heat=0,equipped={}}
 assert(tickHeat(dry,350,1)==0 and tickHeat(lava,350,1,"Lava")==0)
 assert(math.abs(lava.heat-dry.heat-22)<.001)
 assert(tickHeat(outer,12500,1,"Liquid")==0 and outer.heat>30)
 local partial=tickHeat({heat=99,equipped={}},350,1,"Lava")
 assert(partial>0 and partial<5)
 local cap={heat=100,equipped={}}
 assert(tickHeat(cap,350,1)==5)
 assert(tickHeat(cap,0,1)==0 and cap.heat<100)
 local hot=sample(20000,20)
 assert(sample(1000,1,hot)>hot)
 return {shallow=shallow,mid=sample(10000,10),bottom=sample(20000,10),surface=sample(0,1,80)}
end
