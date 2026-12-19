-- Run in Studio Edit. Only check local playback readiness, never play at user volume.
local scripts=game.StarterPlayer.StarterPlayerScripts
local bin=Instance.new("Folder")
local source=scripts.DTCAudioEngine:Clone()
source.Parent=bin
scripts.DTCAudioBanks:Clone().Parent=bin
-- Don't preload the optional custom soundtrack in this isolated test.
source.Source=source.Source:gsub("if game.PlaceId==101836088541822 then","if false then")
local engine=require(source)
local paths={}
local n=0
local function check(key,looped)
 local path,_,rate=engine.bundled(key,looped)
 assert(path and rate and rate>0 and rate<=4,"No builtin sound for "..key)
 local real=engine.resolve(key,looped)
 assert(real,"Missing region for "..key)
 assert(engine.resolve(key,looped,"rbxassetid://1")=="rbxassetid://1","Override ignored")
 paths[path]=true
 n+=1
end
for _,id in {144,145,146,148,153,156,254,255,285,299,311,321,322,329,366,367,368,369,375,386,389,422,423,424,425,426,428,429,430,431,432,433,448,449,483,495,496,500,501,504,505,508,512,520,521,522,523,540,671,737,738,740,742,744,755,768,770} do
 check(string.format("DTC_A%03d_Cue",id),false)
end
for _,id in {13,25,28,29,65,158,161,165,166,168,233,234,235,236,237,241,248,252,729,736,739,746,753} do
 check(string.format("DTC_A%03d_Loop",id),true)
end
for _,id in {"DTC_A068_Take1","DTC_A387_On","DTC_A387_Off","DTC_Soil_Break_01","DTC_Iron_Hit_01","DTC_CoolerStart","DTC_LampLow"} do check(id,false) end
if game.PlaceId==85006610134536 then
 for _,id in {"DTC_PondCast","DTC_PondCatch","DTC_PondRod"} do check(id,false) end
end
bin:Destroy()
local folder=Instance.new("Folder")
folder.Name="DTC_ReleaseProbe" folder.Parent=game.SoundService
game.Debris:AddItem(folder,12)
for path in paths do
 local a=Instance.new("AudioPlayer")
 a.Volume=0 a.Asset=path a.Parent=folder
end
local deadline=os.clock()+6
local players=folder:GetChildren()
for _,a in players do
 while not a.IsReady and os.clock()<deadline do task.wait(.06) end
 assert(a.IsReady and a.TimeLength>0,"Missing local clip "..a.Asset)
end
folder:Destroy()
return ("%d cue mappings, %d clips ready"):format(n,#players)
