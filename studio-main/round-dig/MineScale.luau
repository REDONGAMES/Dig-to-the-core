local scale={Studs=20000, Kilometers=6400}
-- Visual palette from the six ground samples. Keep four progression zones.
local palette={
    Soil={material=Enum.Material.Ground,hex="BB7243",variant="DTC_Strata_Soil"},
    Stone={material=Enum.Material.Rock,hex="A1A3AC",variant="DTC_Strata_Stone"},
    Upper={material=Enum.Material.Slate,hex="78635D",variant="DTC_Strata_Upper"},
    Lower={material=Enum.Material.Basalt,hex="44383E",variant="DTC_Strata_Lower"},
    Liquid={material=Enum.Material.Water,hex="E5562A",liquid=true},
    Lava={material=Enum.Material.Water,hex="FF650B",liquid=true},
    Iron={material=Enum.Material.Glacier,hex="626771",variant="DTC_Strata_Iron"},
}
scale.Palette=palette
scale.MantleSplit=7250
scale.BlendWidth=150
scale.LavaStart,scale.LavaEnd=320,11520
scale.Layers={
    {name="지각",bottom=2500,hex=palette.Soil.hex},
    {name="맨틀",bottom=12000,hex=palette.Upper.hex},
    {name="외핵",bottom=16000,hex=palette.Liquid.hex,liquid=true},
    {name="내핵",bottom=scale.Studs,hex=palette.Iron.hex},
}
function scale.layerAt(depth)
    for _,layer in ipairs(scale.Layers) do
        if depth<layer.bottom then return layer end
    end
    return scale.Layers[#scale.Layers]
end
function scale.format(studs)
    local km=math.clamp(studs,0,scale.Studs)*scale.Kilometers/scale.Studs
    local formatted=string.format("%.2f",km):gsub("0+$",""):gsub("%.$","")
    return (formatted:gsub("^(%d)(%d%d%d)","%1,%2"))
end
return table.freeze(scale)
