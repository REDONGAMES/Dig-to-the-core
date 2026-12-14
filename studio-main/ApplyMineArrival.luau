-- Run in the mine's Studio command bar in edit mode.
assert(not game:GetService("RunService"):IsRunning(), "Stop play first")
assert(game.PlaceId == 101836088541822 and game.GameId == 10785962084, "Wrong place")
local clientSource = [==[-- DTC arrival v1
local player=game:GetService("Players").LocalPlayer
local sounds=game:GetService("SoundService")
local bg=sounds:FindFirstChild("Sunrail") or Instance.new("Sound")
bg.Name="Sunrail"
bg.SoundId="rbxassetid://133730264955113"
bg.Volume=.20
bg.Looped=true
bg.Parent=sounds
if not bg.IsPlaying then bg:Play() end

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
 label.Font=Enum.Font.GothamBold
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
]==]

local serverSource = [==[-- DTC arrival v1
local players=game:GetService("Players")
local teleport=game:GetService("TeleportService")
local storage=game:GetService("MemoryStoreService")
local pending={}
local function failed(p,ticket,reason)
 if not ticket or pending[p]~=ticket then return end
 pending[p]=nil
 warn("Mine | Could not join party",reason)
 if p.Parent==players then p:SetAttribute("MineArrival","Failed") end
end

local function route(p,ticket,data)
 -- The first server chooses the destination. A full server or a private party
 -- needs a reservation made inside this experience. Codes stay server-side.
 local map=storage:GetHashMap("DTC_Arrivals_v1")
 local key=data.DTCFlight
 local destination=map:GetAsync(key)
 if not destination then
  local others=0
  for _,v in ipairs(players:GetPlayers()) do
   if pending[v]~=ticket then others+=1 end
  end
  local candidate
  if data.private or others+data.size>math.min(4,players.MaxPlayers) then
   candidate={code=teleport:ReserveServerAsync(game.PlaceId)}
  else
   candidate={job=game.JobId}
  end
  destination=map:UpdateAsync(key,function(existing)
   return existing or candidate
  end,180)
 end
 if p.Parent~=players or pending[p]~=ticket then return end
 if destination.job==game.JobId then
  pending[p]=nil
  p:SetAttribute("MineArrival",nil)
  return
 end
 local options=Instance.new("TeleportOptions")
 if destination.code then options.ReservedServerAccessCode=destination.code
 else options.ServerInstanceId=destination.job end
 -- Do not forward the lobby ticket. A second arrival must never bounce again.
 teleport:TeleportAsync(game.PlaceId,{p},options)
end

local function arrived(p)
 if game.PrivateServerId~="" or pending[p] then return end
 local join=p:GetJoinData()
 if join.SourceGameId~=10786765218 or join.SourcePlaceId~=85006610134536 then return end
 local d=join.TeleportData
 if type(d)~="table" or type(d.DTCFlight)~="string" or #d.DTCFlight~=36
  or type(d.sentAt)~="number" or math.abs(os.time()-d.sentAt)>150
  or type(d.size)~="number" or d.size%1~=0 or d.size<1 or d.size>4
  or type(d.private)~="boolean" then return end
 if not d.private and d.size==1 and #players:GetPlayers()<=4 then return end
 local ticket=d.DTCFlight
 pending[p]=ticket
 p:SetAttribute("MineArrival","Moving")
 task.delay(24,failed,p,ticket,"timeout")
 local ok,err=pcall(route,p,ticket,d)
 if not ok then failed(p,ticket,err) end
end

teleport.TeleportInitFailed:Connect(function(p,result,_,place)
 if place==game.PlaceId then failed(p,pending[p],result) end
end)
players.PlayerRemoving:Connect(function(p) pending[p]=nil end)
players.PlayerAdded:Connect(arrived)
for _,p in ipairs(players:GetPlayers()) do task.spawn(arrived,p) end
]==]

local function install(parent,name,class,source)
    local existing=parent:FindFirstChild(name)
    if existing then
        local current=game:GetService("ScriptEditorService"):GetEditorSource(existing)
        assert(existing.ClassName==class and current:gsub("\r\n","\n")==source, "Review existing "..name.." before replacing")
        return 0
    end
    local scriptObject=Instance.new(class)
    scriptObject.Name=name
    scriptObject.Source=source
    scriptObject.Parent=parent
    return 1
end
local count=install(game.ServerScriptService,"MinePartyArrival","Script",serverSource)
count+=install(game.StarterPlayer.StarterPlayerScripts,"MineMusic","LocalScript",clientSource)
return "Sunrail + mine arrival | installed "..count.." scripts"
