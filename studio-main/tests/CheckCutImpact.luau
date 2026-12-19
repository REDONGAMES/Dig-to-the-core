-- Edit mode. Run installed particle logic in a detached folder, with no live rig required.
assert(not game.RunService:IsRunning())
local src=game.StarterPlayer.StarterPlayerScripts.DigClient.Source
local server=game.ServerScriptService.DigServer.Source
assert(server:find("if volume>0 and cutKind then",1,true))
local fx=src:sub(assert(src:find("local function impact(",1,true)),assert(src:find("-- RigVFX",1,true))-1)
local arc=assert(src:match("(local tier=rig:GetAttribute%(\"RigLevel\"%).-)%s+end%s+local moving=rig:GetAttribute"))
local terrain=Instance.new("Folder")
local impact,trail=assert(loadstring([==[
local terrain=... local skin={GetAttribute=function()return false end}
local workspace={CurrentCamera={CFrame=CFrame.identity}}
local scale=require(game.ReplicatedStorage.MineScale:Clone())
]==]..fx.."\nreturn impact,function(rig,bit) "..arc.." end"))(terrain)
local point=Vector3.new(0,0,-14)
local checked=0
for _,kind in {"Soil","Stone","Iron","Upper","Lower","Lava","Liquid"} do
    impact(point,Vector3.yAxis,kind,true,1)
    local found=terrain:FindFirstChild("CutImpact")
    assert(found and #found:GetChildren()==(if kind=="Soil" then 1 else 2),kind)
    for _,p in found:GetChildren() do assert(p:IsA("ParticleEmitter") and not p.Enabled and p.Rate==0) end
    found:Destroy()
    checked+=1
end
impact(Vector3.zAxis*126,Vector3.yAxis,"Soil",true,1)
assert(#terrain:GetChildren()==0)
for tier=1,8 do
    local bit=Instance.new("Part")
    local rig={GetAttribute=function(_,key) if key=="RigLevel" then return tier end end}
    trail(rig,bit)
    trail(rig,bit)
    if tier>=5 then
        assert(bit.CuttingArc.Attachment0 and bit.CuttingArc.Attachment1 and #bit:GetChildren()==3)
    else
        assert(not bit:FindFirstChild("CuttingArc"))
    end
    bit:Destroy()
end
terrain:Destroy()
return {materials=checked,tiers=8}
