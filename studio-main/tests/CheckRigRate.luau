-- Isolate the actual display formula without loading profiles or contacting DataStores.
local source=game.ServerScriptService.HUDData.Source
local tools=require(game.ReplicatedStorage.ToolCatalog:Clone())
local function section(a,b)
 local start=assert(source:find(a,1,true))
 return source:sub(start,assert(source:find(b,start+1,true))-1)
end
local rate=assert(loadstring("local cash=... local api={}\n"
 ..section("local function splitCoins(","-- Both manual and rig ore sales")
 ..section("function api.RigRate(","function api.BeginDig(")
 .."return api.RigRate"))(tools.cash)
local expected={"18.7","21.4","25","30","60","120","240","480"}
for i,spec in ipairs(tools.rigs) do
 assert(rate(60,spec.stepTime)==expected[i],"tier "..i)
 assert(rate(0,spec.stepTime)=="0")
end
assert(rate("1000000000000000000",.125)=="8Qi")
assert(rate(125,.125)=="1K")
assert(rate(1,.25)=="4")
assert(rate(1,nil)=="0.5")
return "PASS: all eight rig rates, zero, large decimal balances and display boundaries"
