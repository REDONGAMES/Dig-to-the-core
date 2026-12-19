-- One-time Edit migration for older mine places after installing DigServer.
assert(game.PlaceId==101836088541822 and not game:GetService("RunService"):IsRunning())
local pack=game.StarterPack
local tool=pack:FindFirstChild("마스터 곡괭이")
if not tool then
    assert(pack:FindFirstChild("일반 삽"),"Missing shared mining tool")
    return
end
assert(tool:IsA("Tool") and tool:GetAttribute("MasterDig") and not pack:FindFirstChild("일반 삽"))
local body=game.ServerStorage.ShovelV2.Spade:Clone()
body.Name="Fittings"
body:PivotTo(tool.Handle.CFrame*CFrame.Angles(math.rad(-14),0,0))
assert(#body:GetChildren()>0)
for _,p in body:GetChildren() do
    p.Anchored=false
    local w=Instance.new("WeldConstraint")
    w.Part0=tool.Handle
    w.Part1=p
    w.Parent=p
end
tool.Fittings:Destroy()
body.Parent=tool
tool.Name="일반 삽"
tool.ToolTip="일반 삽 Lv.1 · 누르는 동안 채굴"
