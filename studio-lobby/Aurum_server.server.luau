-- Aurum lobby to the REDONGAMES mine
local P=game:GetService('Players')
local http=game:GetService('HttpService')
local tp=game:GetService('TeleportService')
local act=game.ReplicatedStorage:WaitForChild('AurumAction')
local target=101836088541822
local rooms,roomOf,locked,last={},{},{},{}
local function spawnChar(p,c)
 local hum=c:WaitForChild('Humanoid',10)
 if hum then hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None;hum.WalkSpeed=16 end
 local root=c:WaitForChild('HumanoidRootPart',10)
 if not root then return end
 c:PivotTo(CFrame.new((p.UserId%5-2)*2.4,4.2,126+(math.abs(p.UserId)%3-1)*2))
end
local function init(p)
 p.CharacterAdded:Connect(function(c) spawnChar(p,c) end)
 if p.Character then task.spawn(spawnChar,p,p.Character) end
 p:SetAttribute("JoinedAt",os.time())
end
P.PlayerAdded:Connect(init)
for _,p in P:GetPlayers() do init(p) end
local function toast(p,s) act:FireClient(p,'Notice',s) end
local partyAttempts={}
local function validPin(pin)
 return type(pin)=="string" and (pin=="" or (#pin>=4 and #pin<=8 and pin:match("^%d+$")~=nil))
end
local function boarding(r)
 for _,member in r.members do if locked[member] then return true end end
 return false
end
local function sync(only)
 for _,p in P:GetPlayers() do
  if only and only~=p then continue end
  local list={}
  for _,r in rooms do
   local row={id=r.id,leader=r.leader.UserId,mode=r.mode,private=r.private,owner=r.leader.DisplayName,
    protected=r.pin~="",mine=r==roomOf[p],boarding=boarding(r),users={}}
   for _,v in r.members do table.insert(row.users,v.DisplayName) end
   table.insert(list,row)
  end
  table.sort(list,function(a,b) return a.leader<b.leader end)
  act:FireClient(p,"Rooms",list)
 end
end
local function leave(p)
 local r=roomOf[p]
 if not r then return end
 roomOf[p]=nil
 table.remove(r.members,table.find(r.members,p))
 if #r.members==0 then rooms[r.id]=nil elseif r.leader==p then r.leader=r.members[1] end
end
P.PlayerRemoving:Connect(function(p)
 leave(p)
 locked[p],last[p],partyAttempts[p]=nil,nil,nil
 task.defer(sync)
end)
local function reset(p,msg)
 local saved=locked[p]
 locked[p]=nil
 if p.Parent==P then
  local root=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
  if root and saved and saved.root==root then
   root.CFrame=saved.pose
   root.AssemblyLinearVelocity=Vector3.zero
   root.AssemblyAngularVelocity=Vector3.zero
   root.Anchored=saved.anchored
  end
  act:FireClient(p,'Return',msg)
  if roomOf[p] then sync() end
 end
end
local function fail(p, ticket, detail)
 if not ticket or locked[p]~=ticket then return end
 warn("AURUM | Mine transfer failed",detail)
 local msg="채굴장에 연결하지 못했어요. 다시 시도해 주세요."
 if game:GetService("RunService"):IsStudio() then
  msg="Studio에서 이동할 수 없어요. Roblox 앱에서 시도해 주세요."
 elseif detail==Enum.TeleportResult.Unauthorized then
  msg="채굴장에 입장할 권한이 없어요."
 elseif detail==Enum.TeleportResult.GameFull then
  msg="채굴장이 가득 찼어요. 다시 시도해 주세요."
 end
 reset(p,msg)
end

tp.TeleportInitFailed:Connect(function(p,result,_,place,options)
 local ticket=locked[p]
 if place~=target or not ticket or not ticket.sent then return end
 local data=options and options:GetTeleportData()
 if type(data)=="table" and data.DTCFlight and data.DTCFlight~=ticket.id then return end
 fail(p,ticket,result)
end)

local function depart(p,ticket,data)
 if locked[p]~=ticket or p.Parent~=P then return end
 local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 if ticket.root~=root then reset(p,"캐릭터가 변경됐어요. 다시 탑승해 주세요.") return end
 ticket.sent=true
 local ok,err=pcall(function()
  local options=Instance.new("TeleportOptions")
  local personal=table.clone(data)
  local loadout=p:GetAttribute("LobbyPetRequest")
  if loadout then personal.LobbyPetRequest=loadout end
   if p:GetAttribute("GiftReady") then
    personal.AurumGift1={uid=p.UserId,days=p:GetAttribute("GiftDays"),club=p:GetAttribute("GiftClub")==true}
   end
   personal.DTCLang=p:GetAttribute("DTCTransferLanguage")
   options:SetTeleportData(personal)
  -- Roblox restricts group teleports to one experience. Rendezvous in the mine.
  tp:TeleportAsync(target,{p},options)
 end)
 if not ok then fail(p,ticket,err) end
end
act.OnServerEvent:Connect(function(p,op,a,b,pin)
 if op=='Run' then
  local h=p.Character and p.Character:FindFirstChildOfClass('Humanoid')
  if h then h.WalkSpeed=a==true and 50 or 16 end
  return
 end
 if locked[p] or os.clock()-(last[p] or -1)<.15 then return end
 last[p]=os.clock()
 if op=='Sync' then sync(p) return end
 local r=roomOf[p]
 if op=='New' then
  if r or (a~=1 and a~=2) or type(b)~="boolean" then return end
  if not validPin(pin) then toast(p,"비밀번호는 숫자 4~8자리로 입력해 주세요.") return end
  local id=http:GenerateGUID(false)
  r={id=id,leader=p,members={p},private=b,mode=a,pin=pin}
  rooms[id],roomOf[p]=r,r
  sync()
 elseif op=='Join' then
  if r or type(a)~="string" or #a~=36 or not validPin(b) then return end
  local dest=rooms[a]
  if not dest then toast(p,"종료된 파티예요.") sync(p) return end
  if boarding(dest) or #dest.members>=4 then toast(p,"이미 출발했거나 가득 찬 파티예요.") return end
  if dest.pin~="" then
   local now=os.clock()
   local attempt=partyAttempts[p]
   if attempt and now<attempt.untilTime then toast(p,"잠시 후 다시 시도해 주세요.") return end
   if b~=dest.pin then
    local n=attempt and attempt.count+1 or 1
    partyAttempts[p]={count=n%5,untilTime=now+(n>=5 and 30 or 1)}
    toast(p,n>=5 and "30초 후 다시 시도해 주세요." or "비밀번호가 맞지 않아요.")
    return
   end
  end
  local leader=dest.leader
  if dest.mode==2 then
   local ok,friend=pcall(function() return p:IsFriendsWithAsync(leader.UserId) end)
   if p.Parent~=P then return end
   if not ok or not friend then toast(p,"파티장의 친구만 참가할 수 있어요.") return end
  end
  if roomOf[p] or locked[p] or rooms[a]~=dest or leader~=dest.leader or #dest.members>=4 or boarding(dest) then
   toast(p,"파티 상태가 바뀌었어요. 다시 확인해 주세요.") sync(p) return
  end
  table.insert(dest.members,p)
  roomOf[p]=dest
  partyAttempts[p]=nil
  sync()
 elseif op=='Leave' then
  if r then leave(p) sync() end
 elseif op=='Enter' then
  if a=='Browse' then toast(p,'아직 준비중입니다') return end
  if a~='Quick' and a~='Party' then return end
  if a=='Party' and (not r or r.leader~=p) then toast(p,'파티장만 출발할 수 있어요');return end
  if r and a~='Party' then toast(p,'파티 입장 터널을 이용해 주세요');return end
  local party=r and table.clone(r.members) or {p}
  for _,v in party do if locked[v] or not v.Character or not v.Character:FindFirstChild('HumanoidRootPart') then toast(p,'탑승 준비 중');return end end
  local data={DTCFlight=http:GenerateGUID(false),size=#party,private=r and r.private or false,sentAt=os.time()}
  for _,v in party do
   local root=v.Character.HumanoidRootPart
   local ticket={id=data.DTCFlight,pose=root.CFrame,root=root,anchored=root.Anchored}
   locked[v]=ticket
   root.Anchored=true
   act:FireClient(v,"Launch")
   task.delay(13.22,depart,v,ticket,data)
   task.delay(33,function()
    if locked[v]==ticket then fail(v,ticket,"timeout") end
   end)
  end
  if r then sync() end
 end
end)
print('AURUM | Lobby server ready')
