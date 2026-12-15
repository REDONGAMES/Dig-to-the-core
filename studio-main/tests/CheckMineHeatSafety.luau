-- Run in the mine's Studio Edit command bar or the Play server command bar.
assert(game.PlaceId == 101836088541822, "Open the mine place")
local hud = assert(game:GetService("ServerScriptService"):FindFirstChild("HUDService"), "Missing HUDService")
local source = hud.Source

assert(not source:find("%.Health%s*[-+*/%%^]?=[^=]"), "HUDService must not write humanoid health")
assert(not source:find(":TakeDamage%s*%("), "HUDService must not deal damage")
assert(source:find('SetAttribute%s*%(%s*"Heat"%s*,'), "HUDService must publish heat for FirstHUD")
assert(source:find('SetAttribute%s*%(%s*"DTCDepth"%s*,'), "HUDService must publish mine depth")

return { heat = true, depth = true, healthWrites = false }
