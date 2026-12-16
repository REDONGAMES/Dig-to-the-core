-- Edit-mode smoke test using the shipped impact and rotating-bit code.
assert(not game.RunService:IsRunning())
local src=game.StarterPlayer.StarterPlayerScripts.DigClient.Source
local server=game.ServerScriptService.DigServer.Source
assert(server:find("if volume>0 and cutKind then",1,true))
local fx=assert(src:match("(local function impact%b()%s*.-)remote:WaitForChild%(\"RigImpact\"%)"))
local arc=assert(src:match("(local tier=rig:GetAttribute%(\"RigLevel\"%).-)%s+end%s+local moving=rig:GetAttribute"))
local module=Instance.new("ModuleScript")
module.Source="local terrain=workspace.Terrain local scale=require(game.ReplicatedStorage.MineScale:Clone())\n"..fx.."\nreturn {impact=impact,trail=function(rig,bit) "..arc.." end}"
local api=require(module)
local camera=workspace.CurrentCamera.CFrame
local point=camera.Position+camera.LookVector*14
local terrain=workspace.Terrain
local checked=0
for _,kind in {"Soil","Stone","Iron","Upper","Lower","Lava","Liquid"} do
    local found
    local connection=terrain.ChildAdded:Connect(function(a) if a.Name=="CutImpact" then found=a end end)
    api.impact(point,Vector3.yAxis,kind,true,1)
    task.wait()
    connection:Disconnect()
    assert(found and #found:GetChildren()==(if kind=="Soil" then 1 else 2),kind)
    for _,p in found:GetChildren() do assert(p:IsA("ParticleEmitter") and not p.Enabled and p.Rate==0) end
    found:Destroy()
    checked+=1
end
local rig=workspace.Core52.PlotA.VerticalExcavator1
local bit=rig.Assembly.Head.Auger:Clone()
api.trail(rig,bit)
api.trail(rig,bit)
assert(bit.CuttingArc.Attachment0 and bit.CuttingArc.Attachment1 and #bit:GetChildren()==3)
bit:Destroy()
module:Destroy()
return checked
