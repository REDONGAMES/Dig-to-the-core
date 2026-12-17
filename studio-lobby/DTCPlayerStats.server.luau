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
-- The native PlayerList sorts its primary stat numerically, highest first.
local rows={}
local function amount(v)
 if v==nil then return nil end
 local s=type(v)=="number" and string.format("%.0f",v) or tostring(v)
 if not s:match("^%d+$") then return nil end
 return (s:gsub("^0+(%d)","%1"))
end
local function rank(list)
 table.sort(list,function(a,b)
  if #a.raw~=#b.raw then return #a.raw>#b.raw end
  if a.raw~=b.raw then return a.raw>b.raw end
  return a.id<b.id
 end)
 local place=0
 for i,row in ipairs(list) do
  if i==1 or row.raw~=list[i-1].raw then place=i end
  row.place=place
  row.score=100-math.floor((place-1)*100/#list)
 end
end
local function refresh()
 local list={}
 for p,row in pairs(rows) do
  row.raw=amount(p:GetAttribute("LifetimeCoins"))
  if row.raw then table.insert(list,row)
  else row.primary.Value=0 row.total.Value="—" end
 end
 rank(list)
 for _,row in ipairs(list) do
  row.primary.Value=row.score
  row.total.Value="#"..row.place.."  "..money(row.raw)
 end
end
players.PlayerRemoving:Connect(function(p) rows[p]=nil refresh() end)
local function attach(p)
 local folder=p:FindFirstChild("leaderstats") or Instance.new("Folder")
 folder.Name="leaderstats"
 local function column(name,priority,primary)
  local field=folder:FindFirstChild(name) or Instance.new(primary and "IntValue" or "StringValue")
  field.Name=name
  local order=field:FindFirstChild("Priority") or Instance.new("IntValue")
  order.Name="Priority" order.Value=priority order.Parent=field
  if primary then
   local first=Instance.new("BoolValue")
   first.Name="IsPrimary" first.Value=true first.Parent=field
  end
  field.Parent=folder
  return field
 end
 local primary=column("백분위",4,true)
 local depth=column("현재 채굴깊이",1)
 local rebirth=column("환생 횟수",2)
 local total=column("누적 금액",3)
 rows[p]={id=p.UserId,primary=primary,total=total}
 p:GetAttributeChangedSignal("LifetimeCoins"):Connect(refresh)
 local function update()
  local d=p:GetAttribute("DTCDepth") or 0
  depth.Value=(depthScale and depthScale.format(d) or "0").." km"
  local r=p:GetAttribute("Rebirth") or p:GetAttribute("Rebirths") or p:GetAttribute("RebirthCount")
  rebirth.Value=r and tostring(r).."회" or "—"

 end
 for _,key in {"DTCDepth","Rebirth","Rebirths","RebirthCount"} do
  p:GetAttributeChangedSignal(key):Connect(update)
 end
 update()
 refresh()
 folder.Parent=p
end
players.PlayerAdded:Connect(attach)
for _,p in players:GetPlayers() do attach(p) end
