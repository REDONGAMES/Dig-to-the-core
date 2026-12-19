-- Exercise the installed contour fill with delayed acknowledgements and rapid releases.
assert(not game.RunService:IsRunning())
local src=game.StarterPlayer.StarterPlayerScripts.DigClient.Source
local body=assert(src:match("(local cutFill={}.-)\nlocal function pose"))
return assert(loadstring([==[
local overlay=Instance.new("ScreenGui")
local player={Character={}}
local gui={Enabled=true}
local now=0
local os={clock=function()return now end}
]==]..body.."\n"..[==[
local camera={ViewportSize=Vector2.new(800,480),CFrame=CFrame.identity}
function camera:WorldToViewportPoint(v) return Vector3.new(v.X,v.Y,-v.Z),true end
local a,b,c=Vector3.new(100,200,-5),Vector3.new(300,200,-5),Vector3.new(200,100,-5)
local edges={a,b,b,c,c,a}
local pos=Vector3.new(200,150,-5)
local function area()
    cutFill.render(camera,.25)
    local count=0
    for _,strip in overlay:GetChildren() do
        if not strip.Visible then continue end
        local x,y=strip.Position.X.Offset,strip.Position.Y.Offset
        local w,h=strip.Size.X.Offset,strip.Size.Y.Offset
        assert(x>=300-y+2 and x+w<=100+y-2 and y>=100 and y+h<=200,"crossed the contour guard")
        count+=w*h
    end
    return count
end
cutFill.preview(pos,edges,true,false)
cutFill.hit(player.Character,pos,.7,false)
assert(area()==0,"preview alone cannot confirm a strike")
cutFill.preview(pos,edges,true,true)
cutFill.hit({},pos,.7,false)
assert(area()==0,"another player's fill")
local previous=0
for i=1,3 do
    now+=.12
    cutFill.preview(pos,edges,true,true)
    cutFill.hit(player.Character,pos,i/4,false)
    local n=area()
    assert(n>previous and n<10000,"fill failed to grow")
    assert(area()==n,"cached render changed")
    previous=n
end
cutFill.hide()
cutFill.hit(player.Character,pos,1,true)
assert(area()==0,"hidden outline must not leave a floating fill")
cutFill.preview(pos,edges,true,false)
local full=area()
assert(full>previous and full<10000 and full>9000,"full interior excluding protected edges")
now+=.2
assert(area()==0)
cutFill.preview(pos,edges,true,true)
cutFill.hit(player.Character,pos,.5,false)
assert(area()>0)
cutFill.preview(pos+Vector3.xAxis,edges,true,false)
assert(area()==0,"stale fill followed cursor")
cutFill.preview(pos,edges,true,false)
assert(area()>0)
now+=3.01
assert(area()==0)
cutFill.hit(player.Character,pos,.8,false)
assert(area()==0,"stale acknowledgment accepted")
overlay:Destroy()
return {fullInterior=full,partial=previous,expiry=true,remoteIgnored=true}
]==]))()
