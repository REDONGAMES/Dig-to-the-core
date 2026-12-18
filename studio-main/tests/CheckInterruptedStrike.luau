-- Edit mode. A tap commits its first impact on release, but a UI, focus,
-- character or equipment interruption must cancel even that delayed impact.
assert(game.PlaceId==101836088541822 and not game:GetService("RunService"):IsRunning())
local client=game.StarterPlayer.StarterPlayerScripts.DigClient
local source=client.Source
local function slice(a,b)
    local i=assert(source:find(a,1,true))
    return source:sub(i,assert(source:find(b,i+1,true))-1)
end
local test=[==[
local pending,sent=nil,0
local script={SetAttribute=function() end}
local nextStrike=0
local ch={GetAttribute=function() end,FindFirstChild=function() return {} end}
local player={Character=ch,PlayerGui={FindFirstChild=function()end}}
local tool={Parent=ch,GearId="Spade",SwingInterval=.5,GetAttribute=function(t,k) return t[k] end}
local catalog={tools={Spade={row=1}},interval=function() return .5 end}
local task={delay=function(_,fn)pending=fn end}
local gui={Enabled=true}
local remote={FireServer=function() sent+=1 end}
local function swing() end
local function targetAt() return false end
local input={InputEnded={Connect=function(t,fn)t.fire=fn end}}
]==]..slice("local autoTool,autoId","input.WindowFocusReleased")..slice("local function strike(ch","local function aimAt")..
    slice("input.InputEnded:Connect(function(key)",'game:GetService("RunService").Heartbeat:Connect(function()')..[==[
for _,mode in {"touch","mouse"} do
    for _,repeatHit in {true,false} do
        for _,interrupt in {true,false} do
            local key={UserInputType=Enum.UserInputType.MouseButton1}
            nextStrike,sent,pending=0,0,nil
            autoTool,autoId,autoMode,autoPoint=tool,"Spade",mode,key
            strike(ch,tool,Vector3.zero,false,repeatHit)
            input.InputEnded.fire(key)
            assert(not autoTool)
            if interrupt then reset() end
            pending()
            assert(sent==(if interrupt or repeatHit then 0 else 1),mode)
        end
    end
end
]==]
assert(loadstring(test))()
return "PASS: eight tap and interruption cases"
