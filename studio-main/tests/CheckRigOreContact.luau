-- Run on the Studio server. Isolated entries and fake sale, no player or archive writes.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsServer())
local layout=require(game.ServerScriptService.DigServer.DepositLayout)
local ores=require(game.ReplicatedStorage.OreCatalog)
local V=Vector3.new
local center=V(0,-322,0)
local folder=Instance.new("Folder")
local m={x=0,z=0,seed=41,layouts={[4]={},[5]={}},deposits=folder}
local function add(offset,scale,units)
    local p=center+offset
    local list=m.layouts[math.floor(-p.Y/64)]
    local e={name=ores.list[1].key,pos=p,cell=#list+1,scale=scale or 1,angle=.7,units=units}
    table.insert(list,e)
    return e
end
local inside=add(Vector3.zero)
local edge=add(V(8.05,0,0),2.25,5)
local above=add(V(0,2.05,0))
local below=add(V(0,-2.05,0))
local outside=add(V(16,0,0))
local deep=add(V(0,-6,0))
local relic=add(Vector3.zero)
relic.template=true
local sold=0
local function sell(e)
    assert(not e.collected and not e.template)
    sold+=e.units or 1
    e.collected=true
    return true
end
local player=assert(game.Players:GetPlayers()[1],"Start a Studio playtest first")
local function drill()
    layout.reveal(m,center,player,8,true,sell)
end
drill()
assert(inside.collected and edge.collected and above.collected and below.collected,"missed rig contact")
assert(not outside.collected and not deep.collected and not relic.collected,"outside rig")
assert(sold==8 and #folder:GetChildren()==0,"sale or preview leak")
drill()
assert(sold==8,"duplicate payment")
local shown=add(V(1,0,1))
layout.reveal(m,shown.pos,nil)
assert(shown.model and shown.model.Parent==folder)
drill()
assert(shown.collected and not shown.model and sold==9,"existing deposit")
folder:Destroy()
return sold
