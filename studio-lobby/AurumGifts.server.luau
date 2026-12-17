local P=game.Players
local rs=game.ReplicatedStorage
local M=require(rs.RewardBook)
local dev=game.RunService:IsStudio()
local store=game:GetService("DataStoreService"):GetDataStore("AurumGifts1"..(dev and "_Studio" or ""))
local remote=rs.RewardAction
local studioData={}
local busy,nextAt,cache={},{},{}
local function publish(p,d)
 cache[p]=d
 p:SetAttribute("GiftDays",d.days)
 p:SetAttribute("GiftLast",d.last)
 p:SetAttribute("GiftClub",d.club)
 p:SetAttribute("GiftWorn",d.worn==true and d.club)
 p:SetAttribute("AurumTitle",d.worn and d.club and '<font color="#ff4439">[RED</font><font color="#ffdb78">ONGAMES]</font>' or "")
 p:SetAttribute("GiftReady",true)
end
local function request(p,op)
 if not table.find({"load","daily","club","wear","remove"},op) or busy[p] or (nextAt[p] or 0)>os.clock() then return end
 if op=="load" and cache[p] then return end
 busy[p]=true
 local ok,msg=pcall(function()
  if op=="club" and not (cache[p] and cache[p].club) then
   local member=false
   for _,group in game.GroupService:GetGroupsAsync(p.UserId) do if group.Id==M.Group then member=true break end end
   if not member then return "join" end
  end
  local prev=cache[p]
  local key="u"..p.UserId
  local today=M.day()
  local d
  if dev then
   d=M.advance(studioData[key],op,today)
   studioData[key]=d
  elseif op=="load" then
   d=store:GetAsync(key) or M.advance(nil,op,today)
  else
   d=store:UpdateAsync(key,function(old)
    if op=="club" and old and old.club then return old end
    return M.advance(old,op,today),{p.UserId}
   end)
  end
  if p.Parent~=P then return end
  publish(p,d)
  if op=="daily" and prev and d.days==prev.days then return "today" end
  return op
 end)
 busy[p]=nil
 if p.Parent~=P then return end
 nextAt[p]=os.clock()+(op=="load" and 0 or .25)
 if not ok then warn("Gift service",msg) msg="error" end
 remote:FireClient(p,msg)
end
remote.OnServerEvent:Connect(request)
P.PlayerRemoving:Connect(function(p) cache[p]=nil busy[p]=nil nextAt[p]=nil end)
local function start(p) request(p,"load") end
P.PlayerAdded:Connect(start)
for _,p in P:GetPlayers() do task.spawn(start,p) end
