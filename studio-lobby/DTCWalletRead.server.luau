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

local rs=game.ReplicatedStorage
local remote=rs:WaitForChild("LobbyCollection")
local profiles={}
local function publish(p,d)
 p:SetAttribute("LobbyCompanions",http:JSONEncode({Equipped=d.Equipped,PetStyles=d.PetStyles}))
 local state=profiles[p]
 local request
 if state.changed then
  local slots={}
  for _,id in ipairs(d.Equipped) do
   table.insert(slots,{id=id,style=d.PetStyles[id] or "Original"})
  end
  request=http:JSONEncode({user=p.UserId,slots=slots})
 end
 p:SetAttribute("LobbyPetRequest",request)
 remote:FireClient(p,d)
end
local function receive(p,save)
 local old=profiles[p]
 local d={Unavailable=save.Unavailable,Pets=save.Pets or {},PetStacks=save.PetStacks or {},Ores=save.Ores or {},Equipped={},PetStyles=save.PetStyles or {}}
 local source=save.Equipped or {}
 local parts={}
 for _,id in ipairs(source) do
  if type(id)=="string" then table.insert(parts,id..":"..tostring(d.PetStyles[id] or "Original")) end
 end
 local sig=table.concat(parts,",")
 if old and old.source==sig and old.changed and not save.Unavailable then
  source=old.data.Equipped
  d.PetStyles=table.clone(old.data.PetStyles)
 end
 for _,id in ipairs(source) do
  if type(id)=="string" and rs.PetModels.Original:FindFirstChild(id) and d.Pets[id]==true and #d.Equipped<3 and not table.find(d.Equipped,id) then table.insert(d.Equipped,id) end
 end
 profiles[p]={data=d,source=sig,changed=old and old.source==sig and old.changed,last=0}
 publish(p,d)
end
players.PlayerRemoving:Connect(function(p) profiles[p]=nil end)
remote.OnServerEvent:Connect(function(p,op,id,style)
 local state=profiles[p]
 if not state or os.clock()-state.last<.12 then return end
 state.last=os.clock()
 local d=state.data
 if op=="sync" then remote:FireClient(p,d) return end
 if op~="equip" or type(id)~="string" or d.Pets[id]~=true then return end
 if style~=nil and style~="Original" and style~="Shiny" and style~="Golden" and style~="Core" then return end
 local i=table.find(d.Equipped,id)
 if i then
  if not style or style==(d.PetStyles[id] or "Original") then table.remove(d.Equipped,i) end
 elseif #d.Equipped<3 then table.insert(d.Equipped,id)
 else return end
 if style then d.PetStyles[id]=style end
 state.changed=true
 publish(p,d)
end)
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
   p:SetAttribute("Clears",math.max(valid(d.Clears) and d.Clears or 0,valid(d.BestDepth) and d.BestDepth>=20000 and 1 or 0))
   if valid(d.MinePlaySeconds) then p:SetAttribute("MinePlaySeconds",d.MinePlaySeconds) end
   local run=d.RunCoins
   if not coins(run) then
    run=if p:GetAttribute("Rebirth")==0 then p:GetAttribute("LifetimeCoins") else balance
   end
   p:SetAttribute("RunCoins",run)
   p:SetAttribute("BestDigDepth",valid(d.BestDepth) and d.BestDepth or 0)
   p:SetAttribute("MineStatsLoaded",true)
   event:FireClient(p,status,balance,gems)
   receive(p,d)
  else
   event:FireClient(p,status)
   if status=="http_404" then
    receive(p,{})
   elseif not profiles[p] or profiles[p].data.Unavailable then
    receive(p,{Unavailable=true})
   end
  end
  count+=1
  task.wait((count==1 and 8 or 65)+math.random()*3)
 end
end
event.OnServerEvent:Connect(watch)
players.PlayerAdded:Connect(function(p) task.delay(1,watch,p) end)
for _,p in players:GetPlayers() do task.delay(1,watch,p) end
