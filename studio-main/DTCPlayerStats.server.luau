local players=game:GetService("Players")
local scale=game.ReplicatedStorage:FindFirstChild("MineScale")
local depthScale=scale and require(scale)
local units={"","K","M","B","T","Qa","Qi","Sx","Sp","Oc","No","Dc"}
local function money(value)
 if value==nil then return "—" end
 local s=type(value)=="number" and string.format("%.0f",value) or tostring(value)
 if not s:match("^%d+$") then return "—" end
 local u=math.floor((#s-1)/3)
 if u==0 then return s end
 local k=#s-u*3
 local tail=s:sub(k+1,k+2):gsub("0+$","")
 return s:sub(1,k)..(tail=="" and "" or "."..tail)..(units[u+1] or "e"..u*3)
end
local function attach(p)
 local folder=p:FindFirstChild("leaderstats") or Instance.new("Folder")
 folder.Name="leaderstats"
 local function column(name,priority)
  local field=folder:FindFirstChild(name) or Instance.new("StringValue")
  field.Name=name
  local order=field:FindFirstChild("Priority") or Instance.new("IntValue")
  order.Name="Priority" order.Value=priority order.Parent=field
  field.Parent=folder
  return field
 end
 local depth=column("현재 채굴깊이",3)
 local rebirth=column("환생 횟수",2)
 local total=column("누적 금액",1)
 local function update()
  local d=p:GetAttribute("DTCDepth") or 0
  depth.Value=(depthScale and depthScale.format(d) or "0").." km"
  local r=p:GetAttribute("Rebirth") or p:GetAttribute("Rebirths") or p:GetAttribute("RebirthCount")
  rebirth.Value=r and tostring(r).."회" or "—"
  total.Value=money(p:GetAttribute("LifetimeCoins"))
 end
 for _,key in {"DTCDepth","Rebirth","Rebirths","RebirthCount","LifetimeCoins"} do
  p:GetAttributeChangedSignal(key):Connect(update)
 end
 update()
 folder.Parent=p
end
players.PlayerAdded:Connect(attach)
for _,p in players:GetPlayers() do attach(p) end
