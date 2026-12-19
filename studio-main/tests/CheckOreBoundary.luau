-- Isolated layout check with no profile or terrain writes.
assert(game.RunService:IsStudio() and not game.RunService:IsRunning())
local src=game.ServerScriptService.DigServer.DepositLayout.Source
src=src:gsub("local hud=[^\n]+","local hud={}")
local generate=assert(loadstring(src:sub(1,assert(src:find("local function oreReady",1,true))-1).."return M.generate"))()
local checked=0
for seed=1,4 do
 local function plot()
  return {x=225,z=225,seed=53421*seed,layouts={},turn=seed-1}
 end
 local m=plot()
 for _,i in {0,1,2,3,4,5,31,312} do
  local height=i==312 and 32 or 64
  local entries=generate(m,i,height)
  local replay=generate(plot(),i,height)
  assert(#entries==#replay)
  local seen={}
  local n=0
  for j,e in entries do
   assert(not seen[e.cell] and -e.pos.Y>=300)
   seen[e.cell]=true
   assert(e.cell==replay[j].cell and e.pos==replay[j].pos and e.name==replay[j].name)
   if not e.template and e.name~="SharedGem" then n+=1 end
   checked+=1
  end
  if i<4 then assert(n==0) elseif i==4 then assert(n>0) elseif i==5 then assert(n==1400) end
  task.wait()
 end
end
return checked
