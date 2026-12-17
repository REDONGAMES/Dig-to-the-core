-- Edit mode. Run the production contact, toggle and tick code with isolated inputs.
assert(not game.RunService:IsRunning())
local src=game.ServerScriptService.DigServer.Source
local data=game.ServerScriptService.HUDData.Source
local rate=Instance.new("ModuleScript")
rate.Source="local api={} local cash=require(game.ReplicatedStorage.ToolCatalog:Clone()).cash\n"..assert(data:match("local function splitCoins.-\nend")).."\n"..assert(data:match("function api.RigRate.-\nend")).."\nreturn api.RigRate"
local calc=require(rate)
for _,spec in require(game.ReplicatedStorage.ToolCatalog:Clone()).rigs do
    assert(calc(math.round(spec.stepTime*100),spec.stepTime)=="100")
end
assert(calc(5,2)=="2.5" and calc("1200000000000000000",.6))
rate:Destroy()
local contact=assert(src:match("local function rigContact.-\nend"))
local toggle=assert(src:match("prompt.Triggered:Connect%((function%(player%).-\n    end)%)%s+local function tickRig"))
local tickBody=assert(src:match("local function tickRig.-\n    end\n    show%(0%)")):gsub("    show%(0%)$","")
local test=Instance.new("ModuleScript")
test.Source=[===[
local V=Vector3.new
local STEP,DEPTH=64,20000
local maxDepth=DEPTH
local rigs=require(game.ReplicatedStorage.ToolCatalog:Clone()).rigs
]===]..contact.."\n"..[===[
local function member(site)
    return {GetAttribute=function() return site end}
end
local owner,guest,other,away=member("PlotD"),member("PlotD"),member("PlotD"),member("PlotB")
local Players={GetPlayers=function() return {owner,guest,other,away} end}
local hud={Host=function(p) return p==other and other or owner end,RigLevel=function() return 8 end}
local notices={}
local game={ReplicatedStorage={HUD16Action={FireClient=function(_,p,message)
    table.insert(notices,{p,message})
end}}}
local active={rigDepth=1992}
local m={owner=owner,archive=active,plot={Name="PlotD"},relics={}}
local x,z,half=225,225,36
local running,blocked,level,nextStep,stepTime=true,nil,8,0,2
local shown,cuts=0,0
local function allowed(p) return p==owner end
local function show(d) shown=d end
local function configure(tier) level=tier end
local function excavate() cuts+=1 return 0,true end
local prompt={MaxActivationDistance=15}
local mount={WorldPosition=V(0,0,0)}
owner.Character={FindFirstChild=function() return {Position=mount.WorldPosition} end}
local e={pos=V(x+41,-2000,z),half=V(2,4,5),label="Test",artifact="Test",previouslyGranted=true}
e.box=CFrame.new(e.pos)
m.relics[31]=e
assert(not rigContact(m,x,z,half,1992)) -- misses on X
e.box=CFrame.new(e.pos)*CFrame.Angles(0,math.pi/2,0)
assert(not rigContact(m,x,z,half,1988)) -- not deep enough
assert(rigContact(m,x,z,half,1992)==e) -- touches both X and Y edges
assert(not rigContact(m,x,z,half,2008)) -- already below
m.relics={}
local function extend(_,depth)
    assert(depth+STEP>active.rigDepth+73)
    m.relics[31]=e
end
local toggle=]===]..toggle.."\n"..tickBody.."\n"..[===[
tickRig()
assert(blocked==e and not running and shown==1992 and active.rigDepth==1992 and cuts==0)
assert(#notices==2 and notices[1][1]==owner and notices[2][1]==guest)
assert(notices[1][2]:find("Test") and notices[1][2]:find("2000"))
tickRig()
assert(#notices==2)
toggle(owner)
assert(not running and #notices==3 and notices[3][1]==owner)
e.collected=true
tickRig()
assert(not running and not blocked and cuts==0)
toggle(owner)
tickRig()
assert(running and nextStep>os.clock() and cuts==0)
nextStep=0
tickRig()
assert(running and cuts==1 and active.rigDepth==1996)
-- Release the plot, then restore the same saved depth without any offline tick.
m.owner=nil
tickRig()
assert(not running and not active and cuts==1)
m.owner=owner
nextStep=-99999
tickRig()
assert(not running and active.rigDepth==1996 and cuts==1)
toggle(owner)
tickRig()
assert(running and cuts==1 and nextStep>os.clock())
local prevTime,prevDepth=math.huge,0
for i,spec in ipairs(rigs) do
    level=i
    hud.RigLevel=function()return i end
    stepTime,maxDepth=spec.stepTime,spec.maxDepth
    assert(stepTime<prevTime and maxDepth>prevDepth and maxDepth%4==0)
    prevTime,prevDepth=stepTime,maxDepth
    active.rigDepth=maxDepth-4
    running=true
    nextStep=0
    local count=cuts
    tickRig()
    assert(not running and active.rigDepth==maxDepth and cuts==count+1)
    toggle(owner)
    assert(not running)
    active.rigDepth=maxDepth+4
    toggle(owner)
    assert(not running and active.rigDepth==maxDepth+4)
end
assert(prevDepth==DEPTH)
return "OK: 8 tier limits, relic contact, restart and offline stop"
]===]
local result=require(test)
test:Destroy()
return result
