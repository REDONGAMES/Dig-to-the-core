-- Run once in the lobby's Studio command bar (edit mode), after ApplyLobby19.
assert(not game:GetService("RunService"):IsRunning(), "Stop play first")
assert(game.PlaceId == 85006610134536 and game.GameId == 10786765218, "Wrong place")
local editor = game:GetService("ScriptEditorService")
local server = game.ServerScriptService.Aurum_server
local client = game.StarterPlayer.StarterPlayerScripts.Aurum_client
assert(client:FindFirstChild("DrillDescent"), "Install the drill sequence first")

local function replace(source, marker, value)
    local a, b = source:find(marker, 1, true)
    assert(a and not source:find(marker, b + 1, true), "Unexpected source near " .. marker)
    return source:sub(1, a - 1) .. value .. source:sub(b + 1)
end

local function between(source, first, last, value)
    local a = assert(source:find(first, 1, true), first)
    local b = assert(source:find(last, a + #first, true), last)
    return source:sub(1, a - 1) .. value .. source:sub(b)
end

local function updateServer(s)
    if s:find("local target=101836088541822", 1, true) and s:find("DTCFlight", 1, true) then return s end
    s = replace(s, "-- General lobby. No production destination or purchase identifiers are preset.", "-- Aurum lobby to the REDONGAMES mine")
    s = replace(s, "local RS=game:GetService('RunService')", "local http=game:GetService('HttpService')")
    s = replace(s, "local target=0", "local target=101836088541822")
    s = between(s, "tp.TeleportInitFailed:Connect", "act.OnServerEvent:Connect", [==[local function fail(p, ticket, detail)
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
  options:SetTeleportData(data)
  -- Roblox restricts group teleports to one experience. Rendezvous in the mine.
  tp:TeleportAsync(target,{p},options)
 end)
 if not ok then fail(p,ticket,err) end
end
]==])
    s = between(s, "  for _,v in party do local root=", " end\nend)\nprint('AURUM", [==[  local data={DTCFlight=http:GenerateGUID(false),size=#party,private=r and r.private or false,sentAt=os.time()}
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
]==])
    return s
end

local function updateClient(s)
    -- Let the waterfall fade to silence at the edge of its audible range.
    s = s:gsub("RollOffMinDistance=23,RollOffMaxDistance=90}",
        "RollOffMinDistance=23,RollOffMaxDistance=120,RollOffMode=Enum.RollOffMode.LinearSquare}", 1)
    -- Apply the new defaults to existing installations as well as fresh ones.
    s = s:gsub("local spray=music%('Spray',%.11,", "local spray=music('Spray',.5,", 1)
    s = s:gsub('(Name="Plaza_Express"[^\n]-Volume=)%.23}', '%1.5}', 1)
    if s:find("rbxassetid://126287597408414", 1, true) and s:find("MineStatus", 1, true) then return s end
    s = replace(s, "local bg=music('Coral',.23)", [==[local bg=mk("Sound",game.SoundService,{Name="Plaza_Express",SoundId="rbxassetid://126287597408414",Looped=true,Volume=.5})
bg:Play()]==])
    s = replace(s, "row(key=='Quick' and '빈 부지가 있는 서버로 출발해요' or '연결된 채굴 서버가 없어요',184,white,19)", "row(key=='Quick' and '드릴을 타고 채굴장으로 출발해요' or '공개 채굴장에 자동으로 연결해요',184,white,19)")
    s = replace(s, "채굴 서버   ·   최대 4명", "채굴장   ·   부지 4곳")
    s = replace(s, "체험이 끝나면 이 자리에서 다시 탑승할 수 있어요", "도착하면 빈 부지를 선택해 주세요")
    s = replace(s, "btn('드릴 탑승 체험'", "btn('채굴장으로 출발'")
    s = replace(s, "local restore,oldfov,clone,connection", [==[local status=text(black,"채굴장에 연결 중…",scale(.1,.51),scale(.8,.07),21,gold)
status.Name="MineStatus"
local restore,oldfov,clone,connection,originalVolume
local function connecting()
 black.BackgroundTransparency=0
 status.Visible=true tip.Visible=true jewel.Visible=true
 if not originalVolume then
  originalVolume=bg.Volume
  ease(bg,.52,{Volume=0})
 end
end]==])
    s = replace(s, "local function home(message)", [==[local function home(message)
 if not busy then return end
 status.Visible=false tip.Visible=false jewel.Visible=false
 if originalVolume then ease(bg,.38,{Volume=originalVolume}) originalVolume=nil end]==])
    s = replace(s, "busy=true gui.Enabled=false", "busy=true status.Visible=false gui.Enabled=false")
    s = replace(s, "if not ok then warn(tickScene) home(\"탑승 준비 오류\") return end", [==[task.delay(36,function()
  if flight==flightId and busy then home("연결 시간이 초과됐어요. 다시 시도해 주세요.") end
 end)
 if not ok then warn(tickScene) connecting() return end]==])
    s = between(s, "  if not success then warn(err)", "end\nnet.OnClientEvent:Connect", [==[  if not success or t>=12.46 then
   connection:Disconnect() connection=nil
   if not success then warn(err) end
   connecting()
  end
 end)
]==])
    return s
end

-- Prepare and validate both edits before writing either script.
local edits = {}
for object, transform in pairs({[server]=updateServer, [client]=updateClient}) do
    local original=editor:GetEditorSource(object)
    local new=transform((original:gsub("\r\n","\n")))
    if new~=original then table.insert(edits,{object=object,original=original,new=new}) end
end
for _,edit in ipairs(edits) do
    editor:UpdateSourceAsync(edit.object,function(current)
        assert(current==edit.original, "Source changed while applying")
        return edit.new
    end)
end
return "Aurum travel | updated "..#edits.." scripts"
