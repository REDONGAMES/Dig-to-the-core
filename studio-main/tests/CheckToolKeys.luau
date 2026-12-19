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
local data=server.HUDData.Source:gsub('Instance%.new%("RemoteEvent"%)','{OnServerEvent={Connect=function() end},FireClient=function() end}')
data=data:gsub('WaitForChild%("ToolCatalog"%)','WaitForChild("ToolCatalog"):Clone()')
data=data:gsub("script%.Parent%.RewardBook","game.ServerScriptService.RewardBook")
local first=assert(data:find("local Config=",1,true))
local last=assert(data:find("local profiles,loading",first,true))
local fake=[==[
local Config={MineAdmins={[-7005]=true}}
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
local shop=require(game.ReplicatedStorage.ToolCatalog:Clone())
local p=player(-7001)
assert(api.ActiveTool(p)=="Spade" and not api.SelectSlot(p,5))
assert(not api.SelectSlot(p,2) and not api.SelectSlot(p,3) and not api.SelectSlot(p,4))
assert(not api.ToolAction(p,"toolEquip","Master"))
for _=1,500 do assert(api.ChangeCurrency(p,"Coins",8000000000000000)) end
local count=1
for _,row in {4,3,2,1} do
 local track=shop.tracks[row]
 for stage,id in track do
  if id=="Spade" then continue end
  local before=state(p).Coins
  local spec=shop.tools[id]
  assert(api.ToolAction(p,"toolBuy",id))
  local gear=state(p).Tools
  if stage==1 then count+=1 end
  assert(#gear.slots==count and gear.active==id)
  assert(state(p).Coins==shop.cash.sub(before,spec.cost))
  assert(not api.ToolAction(p,"toolBuy",id))
  if stage>1 then assert(not gear.levels[track[stage-1]]) end
  assert(api.SelectSlot(p,row) and api.ActiveTool(p)==id)
  if stage==1 then assert(api.ToolAction(p,"toolUpgrade",id,1)) end
  if row~=1 then assert(state(p).Tools.levels[id]==2) end
  for k=2,row-1 do assert(not api.SelectSlot(p,k)) end
 end
end
assert(table.concat(state(p).Tools.slots,",")=="PowerSpade,Eclipse,Gravity,Rift")
for key,id in {"PowerSpade","Eclipse","Gravity","Rift"} do
 assert(api.SelectSlot(p,key) and api.ActiveTool(p)==id)
end
for _,key in {0,5,6,-1,1.5,"Master"} do assert(not api.SelectSlot(p,key)) end
assert(api.save(p,true))
p=player(-7001)
assert(api.ActiveTool(p)=="Rift")
local admin=player(-7005)
assert(api.SelectSlot(admin,5) and api.ActiveTool(admin)=="Master")
assert(api.SelectSlot(admin,1) and api.ActiveTool(admin)=="Spade")
assert(api.Visit(p,admin))
assert(not api.SelectSlot(p,5) and not api.SelectSlot(p,4))
api.ReturnHome(p)
assert(api.ActiveTool(p)=="Rift")
local old={levels={Master=1,Pick=4,Steel=2,Spade=2,Drill=1},active="Pick",slots={"Master","Drill","Steel","Spade","Pick"}}
shop.normalize(old)
assert(table.concat(old.slots,",")=="Spade,Steel,Drill,Master")
assert(old.levels.Steel==4 and old.active=="Steel" and not old.levels.Pick)
local src=game.StarterPlayer.StarterPlayerScripts.FirstHUD.Source
local i=assert(src:find("local function selectSlot(slot)",1,true))
local j=assert(src:find("local workshopTab",i,true))
local hotbar=assert(loadstring([==[
local workshop,equipment=...
local function ignore()end
local buttons,keys={},{}
local function btn(parent,name,x,y,width,height,fn)
 local b={MouseEnter={Connect=ignore},MouseLeave={Connect=ignore},SetAttribute=ignore,click=fn,x=x}
 buttons[name]=b
 return b
end
local function text(parent,v,x,y)
 if y==-3 or y==1 then parent.shortcut=v end
 return {}
end
local function group()return {} end
local function unlimited()return true end
local obj,toolIcon,rect=ignore,ignore,group
local trim={slot=ignore,slotText=ignore}
local color=Color3.fromHex
local w,h=1440,900
local ui={Enabled=true}
local remote={FireServer=function(_,op,k) assert(op=="quickSlot") table.insert(keys,k) end}
local input={GetFocusedTextBox=ignore,InputBegan={Connect=function(self,fn)self.press=fn end}}
]==]..src:sub(i,j-1)..[==[
hotbar()
return buttons,keys,function(k)input.InputBegan.press({UserInputType=Enum.UserInputType.Keyboard,KeyCode=k},false)end
]==]))
for _,slots in {{"Spade","Pulse"},{"Spade","Drill","Master"},{"PowerSpade","Eclipse","Gravity","Rift","Master"}} do
 local gear={slots=slots,active=slots[1],levels={}}
 for _,id in slots do gear.levels[id]=1 end
 local buttons,keys,press=hotbar(shop,gear)
 for pos,id in slots do
  local k=shop.quickKey(id)
  local b=buttons["Slot"..k]
  assert(b.x==(pos-1)*70 and b.shortcut==tostring(k))
  b.click()
  assert(table.remove(keys)==k)
 end
 for k,key in {Enum.KeyCode.One,Enum.KeyCode.Two,Enum.KeyCode.Three,Enum.KeyCode.Four,Enum.KeyCode.Five} do
  press(key)
  if shop.quickTool(gear,k) then assert(table.remove(keys)==k) else assert(#keys==0) end
 end
end
return "PASS: 27 tools, all four families, missing keys, admin, guest, persistence, migration"
