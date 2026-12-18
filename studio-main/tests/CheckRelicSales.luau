-- Run in Studio Edit. Isolated player profiles and an in-memory save adapter.
assert(not game.RunService:IsRunning())
local server=game.ServerScriptService
local function loadModule(source)
 local module=Instance.new("ModuleScript")
 module.Source=source
 local value=require(module)
 module:Destroy()
 return value
end
local data=server.HUDData.Source
data=data:gsub('WaitForChild%("ToolCatalog"%)','WaitForChild("ToolCatalog"):Clone()')
data=data:gsub("script%.Parent%.RewardBook","game.ServerScriptService.RewardBook")
local first=assert(data:find("local Config=",1,true))
local last=assert(data:find("local profiles,loading",first,true))
local fake=[==[
local Config={MineAdmins={}}
local Archive=require(game.ServerScriptService.MineArchive:Clone())
local studio,persistent=true,true
local store={}
function store:UpdateAsync(k,fn)
 local v=fn(self[k])
 if v then self[k]=v end
 return v
end
]==]
local api=loadModule(data:sub(1,first-1)..fake..data:sub(last))
local function player(id)
 local p={UserId=id,Parent=game.Players,Name="Test"..id,Site="PlotA",MineReady=true}
 function p:GetAttribute(k)return self[k]end
 function p:SetAttribute(k,v)self[k]=v end
 function p:GetJoinData()return {} end
 function p:Kick(msg)error(msg)end
 api.load(p)
 return p
end
local function state(p)return game.HttpService:JSONDecode(p.HUD16State)end
local rs=game.ReplicatedStorage
local catalog=require(rs.OreCatalog:Clone())
local shop=require(rs.ToolCatalog:Clone())
local archive=require(server.MineArchive:Clone())
local p=player(-1051)
local visitor=player(-1052)
local mine=api.Mine(p)
local rows=0
local ground=0
local function stock()
 local take,commit=api.BeginDig(p)
 for _,item in ipairs(catalog.goods) do
  if item.terrain then
   take(item.key,catalog.volumePerUnit*255/64)
  else
   assert(api.Collect(p,{name=item.key},true))
  end
 end
 commit()
 return state(p).Ores
end
local bag=stock()
for _,item in ipairs(catalog.goods) do
 assert(bag[item.key]==1,item.key)
 rows+=1
 if item.terrain then ground+=1 end
end
local total=catalog.quote(bag)
assert(ground==72 and rows==172 and #shop.relics==10)
local tomb=math.floor(shop.relics[2][2]/64)
archive.mark(mine,tomb,399,true,false)
api.RefreshRelics(p)
assert(p.PlotRelicMask==0 and shop.saleValue(total,p)==total)
assert(api.Visit(visitor,p))
archive.mark(mine,tomb,399,true,true)
api.RefreshRelics(p)
assert(p.PlotRelicMask==2 and visitor.PlotRelicMask==2)
local boosted=shop.saleValue(total,p)
assert(shop.cash.less(total,boosted))
assert(api.SellAll(p,total)==0 and catalog.quote(state(p).Ores)==total)
assert(api.SellAll(p,boosted)==boosted)
assert(api.SellAll(p,boosted)==0 and state(p).Coins==boosted)
assert(catalog.quote(state(p).Ores)==0)
assert(state(visitor).Coins==0)
for _,spec in ipairs(shop.relics) do
 archive.mark(mine,math.floor(spec[2]/64),399,true,true)
end
api.RefreshRelics(p)
assert(state(visitor).PlotRelicMask==1023 and state(p).PlotRelicMask==1023)
api.ReturnHome(visitor)
assert(state(visitor).PlotRelicMask==0)
assert(api.save(p,true))
p=player(-1051)
assert(state(p).PlotRelicMask==1023 and state(p).Coins==boosted)
-- Render the live HUD callbacks in detached frames for desktop and phone.
local hud=game.StarterPlayer.StarterPlayerScripts.FirstHUD
local src=hud.Source
local function section(a,b)
 local i=assert(src:find(a,1,true),a)
 return src:sub(i,assert(src:find(b,i+1,true),b)-1)
end
local front=loadModule('local mock=Instance.new("Folder") mock:SetAttribute("PlotRelicMask",2)\n'..hud.ShopFront.Source:gsub('game%.Players%.LocalPlayer','mock'))
local factory="local script,front=... local DARK='172B45'\n"..
 section("local function obj(kind,","local function dot(")..
 section("local function group(p,","local function star(")..
 section("local indices={","task.spawn(function()")..
 section("local function mineralIcon(","local hydrated=false")..
 "return mineralIcon,group"
local icon,group=assert(loadstring(factory))(hud,{module=front})
local function signature(frame)
 local items={}
 for _,obj in frame:GetDescendants() do
  if obj:IsA("ImageLabel") and obj.Image~="" then
   table.insert(items,obj.Image..tostring(obj.ImageRectOffset))
  elseif obj:IsA("Texture") then
   table.insert(items,obj.Texture)
  end
 end
 table.sort(items)
 return table.concat(items,"|")
end
local noop=function()end
for _,size in {{1440,900},{390,844}} do
 local canvas=Instance.new("Frame")
 front.render({w=size[1],h=size[2],canvas=canvas,sale=true,used=rows,coin="",close=noop,send=noop,ores=bag,
  ore=function(row,item) icon(group(row,-1,0,1.13),item) end})
 local list=assert(canvas:FindFirstChild("SaleItems",true))
 assert(canvas:FindFirstChild("SaleTotal",true).Text==shop.cash.format(boosted))
 for _,item in ipairs(catalog.goods) do
  local row=assert(list:FindFirstChild(item.key),item.key)
  local cell=Instance.new("Frame")
  local badge=assert(icon(cell,item))
  badge.Size=UDim2.fromOffset(42,42)
  local ref=signature(cell)
  assert(ref~="" and ref==signature(row),"Icon mismatch for "..item.key)
  cell:Destroy()
 end
 canvas:Destroy()
end
return {goods=rows,terrain=ground,base=total,withTomb=boosted,completed=shop.effects(p).count}
