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
local tween=game:GetService("TweenService")
local root=nil
local studioPack=false
local function asset() return nil end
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
ss:Destroy() gui:Destroy()
return "silent mix test passed"
end]]
local ok,fn=pcall(require,module)
if ok then ok,fn=pcall(fn) end
module:Destroy()
assert(ok,tostring(fn))
return fn
