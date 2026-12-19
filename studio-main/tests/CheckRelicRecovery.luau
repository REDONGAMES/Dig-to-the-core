-- Studio server with an admin connected. No inventory writes: only a test
-- artifact is in the layer, and recovery is simulated on a private archive.
assert(game.RunService:IsStudio())
local d=require(game.ServerScriptService.DigServer.DepositLayout)
local a=require(game.ServerScriptService.MineArchive)
local player=game.Players:GetPlayers()[1]
assert(require(game.ServerScriptService.HUDData).IsMineAdmin(player))
local m={x=2048,z=2048,seed=1234,loaded=6200,owner=player,archive=a.new(1234),layouts={},deposits=Instance.new("Folder")}
m.plot=Instance.new("Folder")
local list=d.generate(m,93)
local e=list[#list]
m.layouts[93]={e}
d.restore(m,{e},93)
assert(e.artifact=="DavyJonesShip" and e.model)
d.sweep(m,5952,6016,player)
d.sweep(m,6016,6080,player)
d.pickupNearby(m,player,e.pos)
d.reveal(m,e.pos,player)
assert(not e.collected and e.model and e.model:FindFirstChild("RecoverRelic",true))
assert(e.exposed>=70 and e.exposed<=100)
local pp=e.model:FindFirstChild("RecoverRelic",true)
assert(pp.Parent:IsA("Attachment") and (pp.Parent.WorldPosition-e.pos).Magnitude<.01)
a.mark(m.archive,93,e.cell,true,true)
m.archive=a.open(a.pack(m.archive))
assert(a.status(m.archive,93,e.cell)==3)
m.layouts={}
local restored=d.generate(m,93)
d.restore(m,restored,93)
assert(restored[#restored].collected and not restored[#restored].model)
m.deposits:Destroy()
m.plot:Destroy()
return {e.artifact,pp.Name,"manual only"}
