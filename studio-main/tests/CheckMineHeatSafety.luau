-- Run in the mine's Studio Edit command bar or the Play server command bar.
assert(game.PlaceId == 101836088541822, "Open the mine place")
local hud = assert(game:GetService("ServerScriptService"):FindFirstChild("HUDService"), "Missing HUDService")
local source = hud.Source

assert(source:find("if damage>0 then%s+local struck=s%.char%s+hum:TakeDamage%(damage%)"),"Guard damage by time at max heat")
local heatGuard=source:match("elseif d==0 and s%.heat([^ ]+) and hum%.Health<hum%.MaxHealth then%s+hum%.Health=math%.min")
assert(heatGuard=="<100" or heatGuard=="==0","Only heal at the surface while not overheated")
assert(source:find("moltenContact(s.char,d)",1,true),"Check actual liquid contact")
assert(source:find("setBurning(s,s.heat>=100 and hum.Health>0)",1,true),"Show flames only while alive and overheated")
assert(source:find('SetAttribute%s*%(%s*"Heat"%s*,'), "HUDService must publish heat for FirstHUD")
assert(source:find('SetAttribute%s*%(%s*"DTCDepth"%s*,'), "HUDService must publish mine depth")

return { heat = true, depth = true, overheat = true }
