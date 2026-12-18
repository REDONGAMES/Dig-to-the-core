-- Ending state is independent of the mine, currency and reset logic.
local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local Rep=game:GetService("ReplicatedStorage")
local event=Instance.new("RemoteEvent")
event.Name="TrueEnding30"
event.Parent=Rep
local pending={}
local function record(pl)
 local entry=pending[pl]
 if not entry or not entry.offered or entry.finished or pl:GetAttribute("RebirthCount")~=30 then return end
 entry.finished=true
 pl:SetAttribute("Ending30Ready",false)
 if not entry.store then return end
 for i=1,3 do
  local ok=pcall(function() entry.store:SetAsync("u"..pl.UserId,true,{pl.UserId}) end)
  if ok then return end
  task.wait(i)
 end
 warn("Could not save true ending receipt",pl.UserId)
end
event.OnServerEvent:Connect(record)
local function watch(pl)
 if pending[pl] then return end
 local entry={}
 pending[pl]=entry
 local function check()
  local count=pl:GetAttribute("RebirthCount")
  if count==nil then return end
  if count<30 then entry.previous=true return end
  if count~=30 or not pl:GetAttribute("MineReady") or entry.checking then return end
  entry.checking=true
  local temporary=pl:GetAttribute("SaveMode")=="Temporary"
  if entry.previous and not temporary then
   local hud=require(game.ServerScriptService.HUDData)
   repeat
    if pending[pl]~=entry then return end
    local saved=hud.SavedRanks(pl)
    if saved and saved.Rebirth==30 then break end
    task.wait(.5)
   until false
  end
  if not temporary then
   local ok,seen=pcall(function()
    entry.store=game:GetService("DataStoreService"):GetDataStore("DTC_TrueEnding30_v1"..(Run:IsStudio() and "_Studio" or ""))
    return entry.store:GetAsync("u"..pl.UserId)
   end)
   if ok and seen==true then return end
   if not ok then warn("True ending receipt unavailable",pl.UserId) end
  end
  if pending[pl]~=entry then return end
  entry.offered=true
  pl:SetAttribute("Ending30Ready",true)
 end
 pl:GetAttributeChangedSignal("RebirthCount"):Connect(check)
 pl:GetAttributeChangedSignal("MineReady"):Connect(check)
 check()
end
Players.PlayerRemoving:Connect(function(pl) pending[pl]=nil end)
Players.PlayerAdded:Connect(watch)
for _,pl in Players:GetPlayers() do task.spawn(watch,pl) end