-- DTC arrival v1
local player=game:GetService("Players").LocalPlayer
local sounds=game:GetService("SoundService")
-- DTC Flow begin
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
-- DTC Flow end

-- Only cover plot selection while the server is actually regrouping a party.
local gui=player:WaitForChild("PlayerGui")
local overlay
local function update()
 local state=player:GetAttribute("MineArrival")
 if overlay then overlay:Destroy() overlay=nil end
 if state~="Moving" and state~="Failed" then return end
 local screen=Instance.new("ScreenGui")
 screen.Name="PartyTransfer"
 screen.IgnoreGuiInset=true
 screen.DisplayOrder=110
 screen.ResetOnSpawn=false
 local label=Instance.new("TextLabel")
 label.Active=true
 label.Size=UDim2.fromScale(1,1)
 label.BackgroundColor3=Color3.fromHex("081429")
 label.TextColor3=Color3.fromHex("FFDF96")
 label.Font=Enum.Font.BuilderSansBold
 label.TextSize=20
 label.TextWrapped=true
 label.Text=state=="Moving" and "파티원과 같은 채굴장으로 이동 중…" or "파티 연결에 실패했어요. 현재 채굴장에 남습니다."
 label.Parent=screen
 screen.Parent=gui
 overlay=screen
 if state=="Failed" then
  task.delay(3,function() if overlay==screen then overlay=nil screen:Destroy() end end)
 end
end
player:GetAttributeChangedSignal("MineArrival"):Connect(update)
update()
