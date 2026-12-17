-- Edit mode: run live input handlers with a deterministic 60 Hz clock.
assert(not game.RunService:IsRunning())
local client=game.StarterPlayer.StarterPlayerScripts.DigClient.Source
local function slice(s,a,b)
 local i=assert(s:find(a,1,true),a)
 return s:sub(i,b and assert(s:find(b,i+1,true),b)-1 or -1)
end
local m=Instance.new("ModuleScript")
m.Source=[====[return function()
local script={SetAttribute=function() end}
local catalog=require(game.ReplicatedStorage.ToolCatalog:Clone())
local signal=function() return {Connect=function(s,f) s.fire=f end} end
local input={InputBegan=signal(),InputEnded=signal(),TouchTapInWorld=signal()}
local heartbeat=signal()
local gui={Enabled=true}
local now,count,sent=0,0,0
local os={clock=function()return now end}
local timers={}
local task={delay=function(d,fn)table.insert(timers,{now+d,fn}) end}
local function swing() count+=1 end
local remote={FireServer=function()sent+=1 end}
local tool={MasterDig=true,GetAttribute=function(t,k)return t[k] end}
local root={Position=Vector3.zero}
local ch={FindFirstChildOfClass=function()return tool end,FindFirstChild=function()return root end,GetAttribute=function()end}
tool.Parent=ch
local player={Character=ch,PlayerGui={FindFirstChild=function()end},GetAttribute=function()return "PlotA" end}
local function hide() end
local function setLiquidView() end
local scale=require(game.ReplicatedStorage.MineScale:Clone())
local game={GetService=function()return {Heartbeat=heartbeat} end}
local focus={}
local nextStrike=0
local function aimAt()return Vector3.zero end
local valid=false
local function targetAt() if valid then return false end end
]====]..slice(client,"local autoTool,autoId","input.WindowFocusReleased")..slice(client,"local function strike(ch","local function aimAt")..slice(client,"local function activate(mode")..[====[

local mouse={UserInputType=Enum.UserInputType.MouseButton1}
local function advance(frames)
 for i=1,frames do
  now+=1/60
  heartbeat.fire()
  for j=#timers,1,-1 do if timers[j][1]<=now then table.remove(timers,j)[2]() end end
 end
end
local res={}
for _,id in {"Spade","Pick","Drill","Pulse","Master"} do
 valid=false
 reset()
 tool.GearId=id
 tool.SwingInterval=catalog.interval(id,1)
 local prior=sent
 local due=nextStrike
 input.InputBegan.fire(mouse,false)
 assert(nextStrike==due)
 advance(120)
 assert(sent==prior and nextStrike<=now)
 valid=true
 reset()
 advance(120)
 tool.GearId=id
 tool.SwingInterval=catalog.interval(id,1)
 count,sent=0,0
 input.InputBegan.fire(mouse,false)
 advance(120)
 local before=sent
 input.InputEnded.fire(mouse)
 advance(120)
 assert(before>0 and (before==1)==(id~="Drill" and id~="Pulse") and sent==before and not autoTool,id)
 res[id]={first2s=before,next2s=sent-before,active=autoTool~=nil}
end
return res
end]====]
local ok,result=pcall(require(m))
m:Destroy()
assert(ok,result)
return result
