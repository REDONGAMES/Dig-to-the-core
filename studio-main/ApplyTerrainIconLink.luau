-- Install after ShopFront.terrainIcon, without replacing that module.
assert(game.PlaceId==101836088541822 and not game:GetService("RunService"):IsRunning())
local hud=game.StarterPlayer.StarterPlayerScripts.FirstHUD
local src=hud.Source
local start=assert(src:find("local function mineralIcon(cell,ore)",1,true))
local first=assert(src:find("    if ore.terrain then",start,true))
local last=assert(src:find("    local ix=indices[ore.mesh]",first,true))
src=src:sub(1,first-1).."    if ore.terrain then return front.module.terrainIcon(cell,ore) end\n"..src:sub(last)
if loadstring then local f,err=loadstring(src) assert(f,err) end
if hud.Source~=src then hud.Source=src end
