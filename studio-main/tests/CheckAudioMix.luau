-- Isolated Studio Edit check. No real player settings or audio outputs are changed.
local scripts=game.StarterPlayer.StarterPlayerScripts
local src=scripts.DTCGameplayEffects.Source
local function section(first,last)
 local i=assert(src:find(first,1,true))
 local j=assert(src:find(last,i,true))
 return src:sub(i,j-1)
end
local module=Instance.new("ModuleScript")
local engineCode=scripts.DTCAudioEngine.Source:gsub("local ids=require[^\n]+","local ids=..."):gsub("if game.PlaceId==101836088541822 then","if false then")
module.Source=[[local function makeEngine(...)
]]..engineCode.."\n"..[[
end
return function()
local engine=makeEngine(require(game.StarterPlayer.StarterPlayerScripts.DTCAudioBanks:Clone()))
local ss=Instance.new("Folder") ss.Parent=game.SoundService
game.Debris:AddItem(ss,6)
local gui=Instance.new("Folder")
-- Edit mode has no running tween clock. Check the requested fade targets.
local tween={}
function tween:Create(player,_,goal)
 return {Play=function() player.Volume=goal.Volume end}
end
local root=nil
local studioPack=false
local customPath
local function asset() return customPath end
local output=Instance.new("Folder") output.Parent=ss
local clarity=Instance.new("AudioFader") clarity.Volume=0 clarity.Parent=output
local loops,last,previous={},{},{}
]]..section("local function wire","local listener=")..section("local function stem","local function zone")..[[
ss:SetAttribute("MineGainAmbient",0)
ss:SetAttribute("MineGainEffects",0)
loop("bed",746,.2,nil,nil,true)
loop("bed",746,.2,nil,nil,true)
cue(367,.17,nil,nil,nil,2)
cue(367,.17,nil,nil,nil,2)
task.wait(.03)
local count=0
for _,v in output:GetChildren() do if v:IsA("AudioPlayer") then
 count+=1
 local f=v:FindFirstChildWhichIsA("AudioFader")
 assert(f and f.Volume==0,"Mute ignored")
end end
assert(count==2,"duplicate sounds: "..count)
ss:SetAttribute("MineGainAmbient",.4)
task.wait(.04)
local old=loops.bed.a
assert(math.abs(old:FindFirstChildWhichIsA("AudioFader").Volume-.4)<.001)
loop("bed")
task.wait(.4)
assert(not loops.bed and not old.Parent,"Loop leak")
if game.PlaceId==101836088541822 then
 local function checkVolume(name,vol,expected)
  local a=assert(create(name,vol,nil,nil,false,false))
  assert(math.abs(a.Volume-expected)<.001,name.." volume "..a.Volume)
  a:Destroy()
 end
 checkVolume("DTC_Soil_Hit_02",.4,1.04)
 checkVolume("DTC_Stone_Break_01",.4,1.248)
 checkVolume("DTC_Stone_Rig_01",.4,.936)
 checkVolume("DTC_A501_Cue",.4,.208)
 checkVolume("DTC_A322_Cue",.4,.208)
 for tier=1,8 do loop("rig"..tier,745+tier,.128,nil,nil,true) end
 loop("air",13,.128,nil,nil,true)
 -- Custom recordings bypass the compensation, even for the same cue.
 customPath="rbxasset://sounds/action_jump_land.mp3"
 checkVolume("DTC_Stone_Break_01",.4,.4)
 loop("original",746,.128,nil,nil,true)

 for tier=1,8 do
  assert(math.abs(loops["rig"..tier].a.Volume-.128*5.12)<.001,"Rig volume")
 end
 assert(math.abs(loops.air.a.Volume-.128*.32)<.001,"Ambience changed")
 assert(math.abs(loops.original.a.Volume-.128)<.001,"Custom loop changed")
end
ss:Destroy() gui:Destroy()
return "silent mix test passed"
end]]
local ok,fn=pcall(require,module)
if ok then ok,fn=pcall(fn) end
module:Destroy()
assert(ok,tostring(fn))
return fn
