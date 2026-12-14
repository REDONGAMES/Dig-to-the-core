-- Run in the mine's Studio command bar in Edit mode.
assert(game.PlaceId == 101836088541822 and game.GameId == 10785962084)
assert(not game:GetService("RunService"):IsRunning())
local server = game.ServerScriptService.SiteController
local scripts = game.StarterPlayer.StarterPlayerScripts
local client = scripts:FindFirstChild("MineSprint") or Instance.new("LocalScript")
assert(client:IsA("LocalScript"))
local source = server.Source:gsub("\r\n", "\n")
local function patch(before, after)
    if source:find(after, 1, true) then return end
    local first, last = source:find(before, 1, true)
    assert(first, "SiteController changed. Review its movement code before installing sprint.")
    source = source:sub(1, first-1) .. after .. source:sub(last+1)
end
patch([==[local plots,boost,belts={},{},{}]==], [==[local plots,boost,belts={},{},{}
-- Match lobby sprint and compose it with the mine's belt bonus.
local sprint=Instance.new("RemoteEvent")
sprint.Name="MineSprint"
local function applySpeed(player,hum)
 local base=hum:GetAttribute("MineSprinting") and 50 or 16
 hum.WalkSpeed=base+(boost[player] and 8 or 0)
end
sprint.OnServerEvent:Connect(function(player,held)
 if typeof(held)~="boolean" or not player:GetAttribute("Site") then return end
 local ch=player.Character
 local hum=ch and ch:FindFirstChildOfClass("Humanoid")
 if not hum or hum.Health<=0 or (hum:GetAttribute("MineSprinting")==true)==held then return end
 hum:SetAttribute("MineSprinting",held)
 applySpeed(player,hum)
end)
sprint.Parent=game.ReplicatedStorage]==])
patch([==[   if riding and not boost[pl] then boost[pl]=hum.WalkSpeed hum.WalkSpeed+=8
   elseif not riding and boost[pl] then hum.WalkSpeed=boost[pl] boost[pl]=nil end]==], [==[   if riding~=(boost[pl]==true) then
    boost[pl]=riding or nil
    applySpeed(pl,hum)
   end]==])
if server.Source:gsub("\r\n", "\n") ~= source then server.Source = source end
client.Name = "MineSprint"
client.Source = [==[local input=game:GetService("UserInputService")
local player=game.Players.LocalPlayer
local sprint=game.ReplicatedStorage:WaitForChild("MineSprint")
local held={}
local function isShift(key)
 return key==Enum.KeyCode.LeftShift or key==Enum.KeyCode.RightShift
end
local function release()
 if next(held) then
  table.clear(held)
  sprint:FireServer(false)
 end
end
input.InputBegan:Connect(function(event,processed)
 if processed or not isShift(event.KeyCode) or not player:GetAttribute("Site") then return end
 if not next(held) then sprint:FireServer(true) end
 held[event.KeyCode]=true
end)
input.InputEnded:Connect(function(event)
 if not held[event.KeyCode] then return end
 held[event.KeyCode]=nil
 if not next(held) then sprint:FireServer(false) end
end)
input.WindowFocusReleased:Connect(release)
input.TextBoxFocused:Connect(release)
player.CharacterRemoving:Connect(release)
player:GetAttributeChangedSignal("Site"):Connect(release)
]==]
client.Enabled = true
client.Parent = scripts
