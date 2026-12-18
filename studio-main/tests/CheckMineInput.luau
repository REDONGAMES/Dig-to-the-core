-- Edit mode: run live input handlers with a deterministic 60 Hz clock.
assert(not game.RunService:IsRunning())
local client=game.StarterPlayer.StarterPlayerScripts.DigClient.Source
local function slice(s,a,b)
 local i=assert(s:find(a,1,true),a)
 return s:sub(i,b and assert(s:find(b,i+1,true),b)-1 or -1)
end
local server=game.ServerScriptService.DigServer.Source
local guard=slice(server,"    local due=timers[player]","    local m = mines[player")
local deadline=assert(server:match("    timers%[player%]=[^\n]+"))
local m=Instance.new("ModuleScript")
m.Source=[====[return function()
local script={SetAttribute=function() end}
local catalog=require(game.ReplicatedStorage.ToolCatalog:Clone())
local signal=function() return {Connect=function(s,f) s.fire=f end} end
local input={InputBegan=signal(),InputEnded=signal()}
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
local function updateReturn() end
local nextStrike=0
local function aimAt()return Vector3.zero end
local valid=false
local function targetAt() if valid then return tool.GearId=="Master" end end
]====]..slice(client,"local autoTool,autoId","input.WindowFocusReleased")..slice(client,"local function strike(ch","local function aimAt")..slice(client,"local function activate(mode")..[====[

local mouse={UserInputType=Enum.UserInputType.MouseButton1}
local function advance(frames)
 for i=1,frames do
  now+=1/60
  heartbeat.fire()
  for j=#timers,1,-1 do if timers[j][1]<=now then table.remove(timers,j)[2]() end end
 end
end
local timers,tools={},catalog
local hud={ActiveTool=function()return tool.GearId,1 end}
local function attempt(player,now,whole)
]====]..guard..deadline..[====[
    return true
end
local tested=0
local function equip(id)
 reset()
 valid=true
 tool.GearId=id
 tool.SwingInterval=catalog.interval(id,1)
 advance(60)
 count,sent=0,0
end
for _,key in {mouse,{UserInputType=Enum.UserInputType.Touch,Position=Vector3.zero}} do
 for _,id in catalog.order do
  equip(id)
  local toggle=catalog.tools[id].row==3
  local period=if id=="Master" then .75 else tool.SwingInterval
  timers[player]=nil
  local accepted=0
  for i=0,9999 do if attempt(player,i/1000,id=="Master") then accepted+=1 end end
  assert(accepted<=math.ceil(10/period)+1 and accepted>=math.floor(10/period),id)
  valid=false
  input.InputBegan.fire(key,false)
  advance(30)
  assert(sent==0)
  valid=true
  advance(120)
  local before=sent
  assert(before>=2 and before<=math.ceil(2/period),id)
  input.InputEnded.fire(key)
  advance(60)
  if toggle then
   assert(sent>before and autoTool==tool,id)
   input.InputBegan.fire(key,false)
   input.InputEnded.fire(key)
  else
   assert(sent==before,id)
  end
  local stopped=sent
  advance(60)
  assert(not autoTool and sent==stopped,id)
  count,sent=0,0
  for frame=1,120 do
   input.InputBegan.fire(key,false)
   input.InputEnded.fire(key)
   advance(1)
  end
  assert(count<=math.ceil(2/period)+1,id)
  reset()
  tested+=1
 end
end
equip("Drill")
input.InputBegan.fire(mouse,false)
input.InputEnded.fire(mouse)
advance(30)
tool.GearId="Pick"
advance(1)
assert(not autoTool)
equip("Spade")
input.InputBegan.fire(mouse,false)
input.InputEnded.fire(mouse)
advance(60)
assert(sent==1)
return tested
end]====]
local ok,result=pcall(require(m))
m:Destroy()
assert(ok,result)
return result
