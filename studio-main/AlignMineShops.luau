-- Align both stalls with the shifted sale counter. Run after installing the expanded sale zones.
assert(game.PlaceId==101836088541822 and not game:GetService("RunService"):IsRunning())
local moves={}
for _,name in {"PlotA","PlotB","PlotC","PlotD"} do
    local plot=workspace.Core52[name]
    local exchange=plot["Ore Exchange"]
    assert(exchange:GetAttribute("SaleShift4"),"Install the expanded sale zone first")
    local z=exchange["Counter pad"].Position.Z
    local tool=plot["Tool Works"]
    local shop=plot["Upgrade Shop"]
    local function add(object,dz)
        assert(object:IsA("PVInstance") and math.abs(dz)<=4.01)
        if math.abs(dz)>.01 then table.insert(moves,{object,Vector3.new(0,0,dz)}) end
    end
    for _,v in tool:GetChildren() do add(v,z-tool["Counter pad"].Position.Z) end
    add(shop,z-shop:GetPivot().Position.Z)
end
for _,m in moves do m[1]:PivotTo(m[1]:GetPivot()+m[2]) end
return #moves
