-- Run on a Studio Play server with StudioPersistence disabled.
local server=game.ServerScriptService
local run=game:GetService("RunService")
assert(run:IsStudio() and run:IsServer() and not require(server.HUDConfig).StudioPersistence)
local api=require(server.HUDData)
local catalog=require(game.ReplicatedStorage.ToolCatalog)
local p={UserId=-452,Parent=game.Players}
function p:SetAttribute(key,value) self[key]=value end
local function state() return game.HttpService:JSONDecode(p.HUD16State) end
api.load(p)
assert(api.ActiveTool(p)=="Master")
api.ToolAction(p,"toolBuy","Spade")
assert(not state().Tools.levels.Spade and state().Coins==0)
api.ChangeCurrency(p,"Coins",50000)
local balance=50000
assert(state().Tools.slots[1]=="Master" and not api.SelectSlot(p,2))
for row,track in catalog.tracks do
 for i=2,#track do
  api.ToolAction(p,"toolBuy",track[i])
  assert(state().Coins==balance and not state().Tools.levels[track[i]])
 end
 assert(catalog.offer(state().Tools.levels,row)==track[1])
end
api.ToolAction(p,"toolBuy","Drill")
balance-=catalog.tools.Drill.cost
assert(state().Tools.slots[2]=="Drill")
assert(api.SelectSlot(p,1) and api.ActiveTool(p)=="Master")
for _,id in catalog.order do
 if id=="Drill" then
  assert(api.SelectSlot(p,2))
 elseif id~="Master" then
  api.ToolAction(p,"toolBuy",id)
  local item=catalog.tools[id]
  assert(catalog.offer(state().Tools.levels,item.row)==catalog.tracks[item.row][item.stage+1])
  balance-=item.cost
  api.ToolAction(p,"toolBuy",id)
 end
 assert(state().Coins==balance and api.ActiveTool(p)==id)
 for lv,cost in catalog.upgrades do
  if lv<state().Tools.levels[id] then continue end
  api.ToolAction(p,"toolUpgrade",id,lv)
  api.ToolAction(p,"toolUpgrade",id,lv)
  balance-=cost
  assert(state().Tools.levels[id]==lv+1 and state().Coins==balance)
  assert(catalog.interval(id,lv+1)<catalog.interval(id,lv))
 end
 api.ToolAction(p,"toolUpgrade",id,#catalog.upgrades+1)
 assert(state().Coins==balance)
end
for tier,cost in catalog.bagPrices do
 api.ToolAction(p,"bagUpgrade","Steel",tier)
 api.ToolAction(p,"bagUpgrade","Steel",tier)
 balance-=cost
 assert(state().Bag==tier+1 and state().Coins==balance)
end
api.ToolAction(p,"toolEquip","Master")
assert(state().Tools.active=="Master" and state().Coins==balance)
local slots=state().Tools.slots
assert(table.concat(slots,",")=="Master,Gravity,PowerSpade,Eclipse,Rift")
for row,track in catalog.tracks do
 for stage,id in track do
  local spec=catalog.tools[id]
  if spec.model then assert(game.ServerStorage.Foundry24:FindFirstChild(tostring(spec.model))) end
  if stage>1 then
   local prev=catalog.tools[track[stage-1]]
   assert(spec.soil>prev.soil and spec.rock>prev.rock)
   if row==4 then assert(spec.liquid>prev.liquid) end
   for level=1,5 do assert(catalog.interval(id,level)<catalog.interval(track[stage-1],level)) end
  end
  for _,key in {"Soil","Stone","Upper","Lower","Liquid","Lava","Iron"} do
   local fraction=catalog.damage(spec,"Terrain_"..key)
   assert(fraction>0 and fraction<.5)
  end
 end
end
for _,old in {"Drill","TurboDrill","Spade","LargeSpade","Pick","Steel"} do
 assert(not state().Tools.levels[old])
 assert(not api.ToolAction(p,"toolEquip",old))
 assert(not api.ToolAction(p,"toolBuy",old))
end
local legacy={active="Pick",slots={"Master","Pick","Drill","Steel","TurboDrill","Spade"},
 levels={Master=1,Pick=4,Steel=2,Drill=2,TurboDrill=3,Spade=1}}
catalog.normalize(legacy)
assert(table.concat(legacy.slots,",")=="Master,Steel,TurboDrill,Spade")
assert(legacy.active=="Steel" and legacy.levels.Steel==4 and not legacy.levels.Pick)
assert(catalog.offer(legacy.levels,2)=="DiamondPick")
for i,key in ipairs(slots) do
 assert(api.SelectSlot(p,i) and api.ActiveTool(p)==key)
end
assert(not api.SelectSlot(p,6) and state().Coins==balance)
local mine=api.Mine(p)
assert(api.RigLevel(p)==1 and mine.rigDepth==0)
api.ChangeCurrency(p,"Coins",-balance)
api.UpgradeRig(p,1)
assert(api.RigLevel(p)==1 and state().Coins==0)
balance=40000
api.ChangeCurrency(p,"Coins",balance)
for i=2,#catalog.rigs do
 local prev,stage=catalog.rigs[i-1],catalog.rigs[i]
 assert(stage.offset<prev.offset and stage.width>prev.width)
 assert(stage.offset+stage.width/2<75 and stage.width%8==0)
 mine.rigDepth=128
 assert(api.UpgradeRig(p,i-1))
 balance-=stage.cost
 assert(api.RigLevel(p)==i and state().RigLevel==i and mine.rigDepth==0)
 assert(not api.UpgradeRig(p,i-1) and state().Coins==balance)
end
assert(catalog.rigs[#catalog.rigs].offset==0 and not api.UpgradeRig(p,#catalog.rigs))
api.save(p,true)
return "Workshop checks passed"
