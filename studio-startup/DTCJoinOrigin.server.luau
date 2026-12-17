local players = game:GetService("Players")
local function mark(player)
    local join = player:GetJoinData()
    player:SetAttribute("DTCFromMine", join.SourcePlaceId == 101836088541822 or join.SourceGameId == 10785962084)
end
players.PlayerAdded:Connect(mark)
for _,player in players:GetPlayers() do task.spawn(mark,player) end
