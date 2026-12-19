local Players=game:GetService("Players")
local valid={ko=true,en=true,zh=true}
local function init(p)
 local data=p:GetJoinData().TeleportData
 local v=type(data)=="table" and data.DTCLang
 if valid[v] then p:SetAttribute("DTCTransferLanguage",v) end
end
Players.PlayerAdded:Connect(init)
for _,p in Players:GetPlayers() do init(p) end
game.ReplicatedStorage:WaitForChild("DTCLanguageChoice").OnServerEvent:Connect(function(p,v)
 if type(v)=="string" and valid[v] and p:GetAttribute("DTCTransferLanguage")~=v then
  p:SetAttribute("DTCTransferLanguage",v)
 end
end)
