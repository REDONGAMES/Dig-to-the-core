-- Supply the DepositLayout module with a fake HUDData, discovery event and terrain.
return function(layout,world)
 local v=Vector3.new
 local pl={}
 for _,kind in {"Relic","Halite"} do
  local index=if kind=="Relic" then 0 else 5
  local pos=v(2,-index*64-10,2)
  local e={pos=pos,cell=1,name=kind,angle=0,scale=1}
  local m={layouts={[index]={e}},deposits=Instance.new("Folder")}
  local before=#world.events
  world.buried=true
  layout.reveal(m,pos,pl)
  assert(e.spawned and not e.collected and e.model)
  local reads=world.reads
  layout.pickupNearby(m,pl,pos)
  assert(world.reads==reads and #world.events==before)
  world.buried=false
  world.blocked=true
  layout.reveal(m,pos+v(1,0,0),pl)
  assert(not e.collected and #world.events==before)
  world.blocked=false
  world.full=true
  layout.reveal(m,pos,pl)
  assert(e.model and not e.collected and #world.events==before)
  world.full=false
  layout.pickupNearby(m,pl,pos+v(7,0,0))
  assert(not e.collected)
  layout.pickupNearby(m,pl,pos)
  layout.pickupNearby(m,pl,pos)
  layout.reveal(m,pos,pl)
  local event=world.events[before+1]
  assert(e.collected and not e.model and #world.events==before+1)
  assert(event[1]==pl and event[2]==kind and event[3]==pos)
  m.deposits:Destroy()
 end
 return "PASS contact, visibility, cache invalidation, retry and single notification"
end
