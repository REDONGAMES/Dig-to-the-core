-- Main Studio Edit after the mine HUD. No profile rewrite or forced reset.
assert(game.PlaceId==101836088541822 and not game.RunService:IsRunning())
local catalog=game.ReplicatedStorage.ToolCatalog
local data=game.ServerScriptService.HUDData
local hud=game.StarterPlayer.StarterPlayerScripts.FirstHUD
local pending={}
local function patch(obj,old,new)
 local s=pending[obj] or obj.Source
 if s:find(new,1,true) and not s:find(old,1,true) then return end
 local a,b=s:find(old,1,true)
 assert(a and not s:find(old,b+1,true),"Unexpected source in "..obj.Name.." "..old)
 pending[obj]=s:sub(1,a-1)..new..s:sub(b+1)
end
patch(catalog,[===[-- Keep the first slot of each family, its highest model and its best upgrade.]===],[===[-- A family always has the same key, even while earlier families are locked.
function shop.quickKey(id)
 local item=shop.tools[id]
 if id=="Master" then return 5 end
 return item and item.row
end
function shop.quickTool(gear,key)
 if type(key)~="number" or key%1~=0 or key<1 or key>5 then return end
 for _,id in ipairs(gear.slots) do
  if shop.quickKey(id)==key and gear.levels[id] then return id end
 end
end
-- Preserve the strongest upgrade and highest model of each family.]===])
patch(catalog,[===[ local slots={"Master"}
 local function add(id)
  local item=shop.tools[id]
  local owned=item and best[item.row]
  if owned and not table.find(slots,owned) then table.insert(slots,owned) end
 end
 if type(gear.slots)=="table" then
  for _,id in ipairs(gear.slots) do add(id) end
 end
 for _,track in ipairs(shop.tracks) do add(track[1]) end]===],[===[ local slots={}
 for row=1,#shop.tracks do
  if best[row] then table.insert(slots,best[row]) end
 end
 table.insert(slots,"Master")]===])
patch(data,[===[  if gear.active=="Master" then gear.active=gear.slots[2] end
  table.remove(gear.slots,1)]===],[===[  if gear.active=="Master" then gear.active=gear.slots[1] end
  table.remove(gear.slots)]===])
patch(data,[===[   table.insert(gear.slots,id)
   restoreSlots(gear,pl)]===],[===[   restoreSlots(gear,pl)]===])
patch(data,[===[ local id=d.Tools.slots[slot]
 if not id or not d.Tools.levels[id] then return false end]===],[===[ local id=shop.quickTool(d.Tools,slot)
 if not id or (id=="Master" and not api.IsMineAdmin(pl)) then return false end]===])
patch(hud,[===[ local id=equipment.slots[slot]]===],[===[ local id=workshop.quickTool(equipment,slot)]===])
patch(hud,[===[ for slot,id in ipairs(equipment.slots) do
  local active=equipment.active==id
  local b=btn(bar,"Slot"..slot,(slot-1)*70,0,65,68,function() selectSlot(slot) end)]===],[===[ for position,id in ipairs(equipment.slots) do
  local slot=workshop.quickKey(id)
  local active=equipment.active==id
  local b=btn(bar,"Slot"..slot,(position-1)*70,0,65,68,function() selectSlot(slot) end)]===])
for obj,s in pending do
 if loadstring then local f,e=loadstring(s) assert(f,e) end
end
for obj,s in pending do obj.Source=s end
