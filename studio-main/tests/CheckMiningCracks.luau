-- Edit only. Exercise the shipped client code on a sloped pair of rendered faces.
assert(not game.RunService:IsRunning())
local scripts=game.StarterPlayer.StarterPlayerScripts
local source=scripts.DigClient.Source
local facets=scripts.MineFacets.Source
local function slice(s,a,b)
    local first=assert(s:find(a,1,true))
    return s:sub(first,assert(s:find(b,first,true))-1)
end
local m=Instance.new("ModuleScript")
m.Source=[===[
local terrain=workspace.Terrain
local V=Vector3.new
local container=Instance.new("Folder")
container.Name="TestCrackFaces"
local point=V(0,180,0)
local x,z=V(4,0,0),V(0,1,4)
local a,b,c,d=point-x-z,point+x-z,point+x+z,point-x+z
local chunks={[point-V(16,16,16)]={faces={[point]={a,b,c,a,c,d}}}}
]===]..slice(facets,"local surface=Instance","local function clear()").."\n"..
slice(source,"local function line(","local overlay=")..
slice(source,"local cracks={}","local function fracture("):gsub('workspace:FindFirstChild%("MineFacets"%)','container')..[===[
local n=z:Cross(x).Unit
local key={}
local function check(progress)
    strike(key,point,n,progress,false)
    local count=0
    for _,p in cracks[key].parts do
        if p.Transparency>=1 then continue end
        count+=1
        assert(not p.CanCollide and not p.CanQuery and not p.CanTouch)
        assert(math.abs((p.Position-point):Dot(n)-.034)<.003)
    end
    return count
end
local early=check(.05)
local first=cracks[key].parts[1]
local cf=first.CFrame
local mid=check(.45)
local late=check(.94)
assert(early>0 and early<mid and mid<late and late<=60)
assert(cf==first.CFrame)
strike(key,point,n,1,true)
assert(not cracks[key] and not first.Parent)
for i=1,9 do strike(i,point,n,.35,false) end
local count=0
for k in cracks do count+=1 eraseCrack(k) end
assert(count==6)
container:Destroy()
return {early,mid,late}
]===]
assert(source:find('if not wet and kind~="Liquid" and kind~="Lava" then',1,true))
local result=require(m)
m:Destroy()
return result
