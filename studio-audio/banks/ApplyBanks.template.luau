local dry = @DRY_RUN@
local place = game.PlaceId
assert((place==101836088541822 and game.GameId==10785962084)
    or (place==85006610134536 and game.GameId==10786765218))
local target=game.StarterPlayer.StarterPlayerScripts.DTCGameplayEffects
local editor=game:GetService("ScriptEditorService")
local original=editor:GetEditorSource(target)
local source=original:gsub("\r\n","\n")
local banks=[==[local banks={@BANKS@}
local regions={
@REGIONS@
}
]==]
local function splice(first,after,value)
    local a=assert(source:find(first,1,true),first)
    local b=assert(source:find(after,a+1,true),after)
    source=source:sub(1,a-1)..value..source:sub(b)
end
if source:find("local studio=run:IsStudio()",1,true) then
    splice("local studio=run:IsStudio()","local mine=",banks)
    splice("if studio then\n local probe=", "local function stem(", "")
    splice(" local path=asset(name)", " a.Parent=output", [==[ local clip=regions[name]
 if not clip then return end
 local region=NumberRange.new(clip[2]/48000,clip[3]/48000)
 local a=Instance.new("AudioPlayer")
 a.Name=name
 a.Asset="rbxassetid://"..banks[clip[1]]
 a.Volume=looped and 0 or vol
 a.PlaybackRegion=region
 a.LoopRegion=region
 a.Looping=looped
 a.TimePosition=region.Min
]==])
    splice(" a:Play()\n return a,anchor"," return a,anchor",[==[ local function begin()
  if not a.Parent then return end
  a.TimePosition=region.Min
  a:Play()
 end
 if a.IsReady then begin() else
  local ready
  ready=a:GetPropertyChangedSignal("IsReady"):Connect(function()
   if a.IsReady then ready:Disconnect() begin() end
  end)
 end
]==])
else
    assert(source:find("a.PlaybackRegion=region",1,true))
    splice("local banks={","local mine=",banks)
end
assert(not source:find("rbxasset://",1,true))
assert(source:find("SetDistanceAttenuation",1,true))
if dry then
    local copy=target:Clone()
    copy.Source=source
    assert(copy.Source==source)
    copy:Destroy()
    local check=Instance.new("ModuleScript")
    check.Source="local function compileOnly()\n"..source.."\nend\n"..banks..[==[
local p=Instance.new("AudioPlayer")
local count=0
for _,clip in regions do
    local region=NumberRange.new(clip[2]/48000,clip[3]/48000)
    p.PlaybackRegion=region
    p.LoopRegion=region
    assert(p.PlaybackRegion==region and p.LoopRegion==region)
    count+=1
end
p:Destroy()
assert(count==991)
return count
]==]
    local result=require(check)
    check:Destroy()
    return "compiled and checked regions: "..place.." "..result
end
assert(not game:GetService("RunService"):IsRunning())
if source~=original:gsub("\r\n","\n") then
    editor:UpdateSourceAsync(target,function(current)
        assert(current==original,"Concurrent edit")
        return source
    end)
end
return "Applied bank playback to "..place
