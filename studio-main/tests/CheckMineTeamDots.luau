-- Run in Studio Edit. No player connections or changes to the world.
local source=game.StarterPlayer.StarterPlayerScripts.MineTeamDots.Source
local body=source:sub(assert(source:find("local dots=",1,true)),assert(source:find("while gui.Parent do",1,true))-1)
local make=assert(loadstring("local players,viewer,gui=...\n"..body.."\nreturn refresh,dots"))
local sandbox=Instance.new("Folder")
local gui=Instance.new("Folder",sandbox)
local function player(id,host,y)
    local c=Instance.new("Model",sandbox)
    local root=Instance.new("Part",c)
    root.Name="HumanoidRootPart"
    root.Position=Vector3.new(0,y,0)
    Instance.new("Humanoid",c)
    return {Character=c,UserId=id,VisitingUserId=host,Site="PlotA",MineReady=true,
        GetAttribute=function(self,key) return self[key] end}
end
local owner=player(1,nil,4)
local guest=player(2,1,4)
local other=player(3,nil,-70)
local roster={owner,guest,other}
local players={GetPlayers=function() return roster end}
local update,dots=make(players,owner,gui)
local checks=0
local viewer=owner
local function expect(n)
    update()
    assert(#gui:GetChildren()==n and not dots[viewer],"case "..(checks+1))
    checks+=1
end
expect(0)
guest.Character.HumanoidRootPart.Position=Vector3.new(0,-19996,0)
expect(1)
assert(dots[guest].AlwaysOnTop and dots[guest].Adornee==guest.Character.HumanoidRootPart)
local old=dots[guest]
expect(1)
assert(old==dots[guest])
guest.MineReady=false
expect(0)
guest.MineReady=true
guest.Site="PlotB"
expect(0)
guest.Site="PlotA"
guest.Character.Humanoid.Health=0
expect(0)
guest.Character=player(2,1,4).Character
owner.Character.HumanoidRootPart.Position=Vector3.new(0,-12,0)
expect(1)
assert(dots[guest].Adornee==guest.Character.HumanoidRootPart)
guest.VisitingUserId=nil
expect(0)
guest.VisitingUserId=1
other.VisitingUserId=1
expect(2)
roster={owner,guest}
expect(1)
owner.MineReady=false
expect(0)
owner.MineReady=true
roster={owner,guest,other}
viewer=guest
update,dots=make(players,guest,gui)
expect(2)
assert(dots[owner] and dots[other] and not dots[guest])
guest.VisitingUserId=nil
expect(0)
sandbox:Destroy()
return checks
