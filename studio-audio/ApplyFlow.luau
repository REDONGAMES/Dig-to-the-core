-- Run after ApplyMineArrival or ApplyLobbyTravel in Studio edit mode.
assert(not game:GetService("RunService"):IsRunning())
local mine = game.PlaceId==101836088541822 and game.GameId==10785962084
assert(mine or (game.PlaceId==85006610134536 and game.GameId==10786765218))
local target = game.StarterPlayer.StarterPlayerScripts[mine and "MineMusic" or "Aurum_client"]
local editor = game:GetService("ScriptEditorService")
local block = [==[-- DTC Flow begin
local bg = Instance.new("Sound")
do
    local mine = game.PlaceId == 101836088541822
    local fallback = mine and "rbxassetid://133730264955113" or "rbxassetid://126287597408414"
    local tracks = {
        "19_Soft_Ascent_Clear.ogg",
        "20_Riverwalk_Clear.ogg",
        "22_Golden_Hour_Clear.ogg",
        "23_Open_Miles_Clear.ogg",
    }
    local remote = mine and {} or {}
    local studio = game:GetService("RunService"):IsStudio()
    bg.Name = "DTCFlow"
    bg.Volume = mine and .20 or .50
    bg.Parent = game:GetService("SoundService")
    -- Keep the same Sound so the lobby volume and teleport tweens survive transitions.
    task.spawn(function()
        -- Wait for the startup overlay, including its final fade, before any track or fallback.
        local pg = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
        local startup = game:GetService("ReplicatedFirst"):FindFirstChild("DTCStartup")
        local overlay = pg:FindFirstChild("DTCStartup")
        if not overlay and startup and startup.Enabled then
            overlay = pg:WaitForChild("DTCStartup", 2)
        end
        while overlay and overlay.Parent == pg do
            overlay.AncestryChanged:Wait()
        end
        local function play(id, index)
            bg:Stop()
            bg.Looped = false
            bg.SoundId = id
            local untilTime = os.clock()+6
            while bg.Parent and not bg.IsLoaded and os.clock()<untilTime do task.wait(.1) end
            if not bg.Parent or not bg.IsLoaded then return false end
            bg.TimePosition = 0
            bg:SetAttribute("TrackIndex",index)
            local ended = false
            local connection = bg.Ended:Connect(function() ended=true end)
            bg:Play()
            local deadline = os.clock()+math.max(bg.TimeLength,65)+8
            repeat task.wait(.08) until ended or not bg.Parent or os.clock()>deadline
                or (bg.TimeLength>0 and bg.TimePosition>=bg.TimeLength-.12)
            connection:Disconnect()
            return ended or bg.TimePosition>=bg.TimeLength-.12
        end
        while bg.Parent do
            local played = false
            for i,file in ipairs(tracks) do
                if not bg.Parent then return end
                local ok = remote[i] and play("rbxassetid://"..remote[i],i)
                if not ok and studio then ok=play("rbxasset://sounds/DTCFlow/"..file,i) end
                if ok then played=true end
            end
            if not played and bg.Parent then
                bg:Stop()
                bg.SoundId=fallback
                bg.Looped=true
                bg:SetAttribute("TrackIndex",0)
                bg:Play()
                return
            end
        end
    end)
end
-- DTC Flow end]==]
local old=editor:GetEditorSource(target)
local source=old:gsub("\r\n","\n")
local start=source:find("-- DTC Flow begin",1,true)
local _,finish
if start then
    _,finish=source:find("-- DTC Flow end",start,true)
elseif mine then
    start=source:find('local bg=sounds:FindFirstChild("Sunrail")',1,true)
    _,finish=source:find("if not bg.IsPlaying then bg:Play() end",start,true)
else
    start=source:find('local bg=mk("Sound",game.SoundService,{Name="Plaza_Express"',1,true)
    _,finish=source:find("bg:Play()",start,true)
end
assert(start and finish,"Check existing BGM block")
local updated=source:sub(1,start-1)..block..source:sub(finish+1)
if updated~=source then
    editor:UpdateSourceAsync(target,function(current)
        assert(current==old,"Concurrent edit")
        return updated
    end)
end
return target.Name.." Flow installed"
