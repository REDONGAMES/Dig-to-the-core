local players=game:GetService("Players")
local http=game:GetService("HttpService")
local studio=game:GetService("RunService"):IsStudio()
local store="DTC_Mine_HUD16_v1"..(studio and "_Studio" or "")
local url="https://apis.roblox.com/cloud/v2/universes/10785962084/data-stores/"..store.."/entries/u"
local event=game.ReplicatedStorage:WaitForChild("DTCWalletMirror")
local function valid(n)
 return type(n)=="number" and n>=0 and n<=9007199254740991 and n%1==0
end
local function coins(n)
 return valid(n) or (type(n)=="string" and #n<=61 and n:match("^%d+$")~=nil)
end
local function read(id)
 if not http.HttpEnabled then return "http_off" end
 local ok,key=pcall(http.GetSecret,http,"DTC_MINE_READ")
 if not ok then return "no_key" end
 local r=http:RequestAsync({Url=url..id,Method="GET",Headers={["x-api-key"]=key}})
 if not r.Success then return "http_"..r.StatusCode end
 local v=http:JSONDecode(r.Body).value
 if type(v)=="string" then v=http:JSONDecode(v) end
 local d=type(v)=="table" and v.data
 if type(d)~="table" or not coins(d.Coins) or not valid(d.Gems) then return "invalid" end
 return "ok",d.Coins,d.Gems,d
end
local active={}
players.PlayerRemoving:Connect(function(p) active[p]=nil end)
local function watch(p)
 if active[p] or p.Parent~=players then return end
 active[p]=true
 local count=0
 while p.Parent==players and active[p] do
  local ok,status,balance,gems,d=pcall(read,p.UserId)
  if p.Parent~=players then break end
  if not ok then status="unavailable" end
  if status=="ok" then
   p:SetAttribute("LifetimeCoins",coins(d.LifetimeCoins) and d.LifetimeCoins or balance)
   p:SetAttribute("Rebirth",valid(d.Rebirth) and d.Rebirth or (valid(d.Rebirths) and d.Rebirths or 0))
   if valid(d.Clears) then p:SetAttribute("Clears",d.Clears) end
   local run=d.RunCoins
   if not coins(run) then
    run=if p:GetAttribute("Rebirth")==0 then p:GetAttribute("LifetimeCoins") else balance
   end
   p:SetAttribute("RunCoins",run)
   p:SetAttribute("BestDigDepth",valid(d.BestDepth) and d.BestDepth or 0)
   p:SetAttribute("MineStatsLoaded",true)
   event:FireClient(p,status,balance,gems)
  else event:FireClient(p,status) end
  count+=1
  task.wait((count==1 and 8 or 65)+math.random()*3)
 end
end
event.OnServerEvent:Connect(watch)
players.PlayerAdded:Connect(function(p) task.delay(1,watch,p) end)
for _,p in players:GetPlayers() do task.delay(1,watch,p) end
