-- DTC terrain 256 v1 migration v1
-- DTC ore auto sale and terrain 512 v1
-- DTC double shop prices v1
local P=game:GetService("Players")
local DSS=game:GetService("DataStoreService")
local H=game:GetService("HttpService")
local Config=require(script.Parent.HUDConfig)
local Archive=require(script.Parent.MineArchive)
local studio=game:GetService("RunService"):IsStudio()
local store
local persistent=game.GameId>0 and (not game:GetService("RunService"):IsStudio() or Config.StudioPersistence)
if persistent then store=DSS:GetDataStore(Config.Store..(studio and "_Studio" or "")) end
local profiles,loading={},{}
local closing=false
local api={}
local pets=require(game.ReplicatedStorage:WaitForChild("PetProgression")).native

local catalog={"rusted_coin","blue_sherd","clay_foot","jug_handle","slotted_lid","open_jar","coin_jar","brass_tank","braided_wick","smoke_glass","enamel_shade","hanging_bail","wick_lamp","patrol_lantern","brass_key","swirl_marble","bearing_dial","magnet_needle","open_compass","return_compass","antique_gear","crankshaft","power_coil","spiral_bit","drive_spindle","prototype_head","founder_badge","laurel_frame","amber_grip","founder_sealplate","grand_seal"}
local recipes=require(game.ReplicatedStorage:WaitForChild("RelicRecipes"))
local relics={}
for _,id in catalog do if not recipes[id] then table.insert(relics,id) end end
assert(#relics==21)
local buriedRelics={DieselCar=true,PharaohTomb=true,DavyJonesShip=true,PoseidonTrident=true,TrojanHorse=true,NoahsArk=true,Tyrannosaurus=true,Megalodon=true,UFO=true,TimeMachine=true}

local oreCatalog=require(game.ReplicatedStorage:WaitForChild("OreCatalog"))
local petLab=require(game.ReplicatedStorage:WaitForChild("PetProgression"))
local function empty()
 return {RigLevel=0,EquippedRig=0,BestDepth=0,Coins=0,Gems=0,Pets={},Equipped={},Relics={},Ores={Iron=0,Lapis=0,Emerald=0,Diamond=0},Bag=1,Surface=false}
end
local function integer(n)
 return type(n)=="number" and n>=0 and n<=9007199254740991 and n==math.floor(n)
end
local shop=require(game.ReplicatedStorage:WaitForChild("ToolCatalog"))
local function startingTools()
 return {active="Spade",levels={Spade=1}}
end
local cash=shop.cash
local rebirth=require(game.ReplicatedStorage:WaitForChild("CoreRebirth"))
local function restoreSlots(gear,pl)
 shop.normalize(gear)

end
local function validTools(tools)
 if type(tools)=="table" and type(tools.levels)=="table" then
  local levels=tools.levels
  levels.Master=nil
  if tools.active=="Master" then
   tools.active="Spade"
   for _,key in ipairs(shop.tracks[1]) do
    if levels[key] then tools.active=key end
   end
   levels[tools.active]=levels[tools.active] or 1
  end
  if type(tools.slots)=="table" then
   for i=#tools.slots,1,-1 do
    if tools.slots[i]=="Master" then table.remove(tools.slots,i) end
   end
  end
 end
 if type(tools)~="table" or type(tools.levels)~="table" or not shop.tools[tools.active]
  or not tools.levels[tools.active] then return false end
 for id,lv in tools.levels do
  if not shop.tools[id] or not integer(lv) or lv<1 or lv>#shop.upgrades+1 then return false end
 end
 return true
end
local function valid(d)
 if type(d)~="table" then return false end
 if d.TerrainUnit~=nil and d.TerrainUnit~=256 and d.TerrainUnit~=512 and d.TerrainUnit~=1024 then return false end
 local savedUnit=d.TerrainUnit or 1024
 if d.QuarterCoin~=nil and (not integer(d.QuarterCoin) or d.QuarterCoin>3) then return false end
 if d.HalfCoin~=nil and d.HalfCoin~=0 and d.HalfCoin~=1 then return false end
 if d.RigStock~=nil then
  if type(d.RigStock)~="table" then return false end
  for key,n in d.RigStock do
   local item=oreCatalog.goodsByKey[key]
   if not item or not item.terrain or not integer(n) then return false end
  end
 end
 if type(d)=="table" then
  for _,key in {"MoveTier","RangeTier"} do
   if d[key]~=nil and (not integer(d[key]) or d[key]>#shop.movePrices) then return false end
  end
 end
 if type(d)=="table" and d.SpeedTier~=nil and (not integer(d.SpeedTier) or d.SpeedTier>#shop.speedPrices) then return false end
 if type(d)=="table" and d.FocusTier~=nil and (not integer(d.FocusTier) or d.FocusTier>#shop.focusPrices) then return false end
 if type(d)=="table" then
  if d.CoolerTier~=nil and (not integer(d.CoolerTier) or d.CoolerTier<1 or d.CoolerTier>5) then return false end
  if d.RigRotation~=nil and not integer(d.RigRotation) then return false end
  if d.RigStockRotation~=nil and not integer(d.RigStockRotation) then return false end
  if d.RigRemainder~=nil then
   if type(d.RigRemainder)~="table" then return false end
   for _,v in d.RigRemainder do if not integer(v) or v>=savedUnit*255 then return false end end
  end
 end
 if type(d)=="table" and d.RigLevel~=nil and (not integer(d.RigLevel) or (d.RigLevel~=0 and not shop.rigs[d.RigLevel])) then return false end
 if type(d)=="table" and d.BestDepth~=nil and not integer(d.BestDepth) then return false end
 if type(d)=="table" and d.Tools~=nil and not validTools(d.Tools) then return false end
 if type(d)~="table" or not cash.valid(d.Coins) or not integer(d.Gems) or not integer(d.Bag) or not shop.bags[d.Bag] or type(d.Surface)~="boolean" then return false end
 for _,k in {"Pets","Equipped","Relics","Ores"} do if type(d[k])~="table" then return false end end
 if (d.PetStacks~=nil or d.PetRevision~=nil) and not petLab.valid(d) then return false end
 local check={}
 for _,id in ipairs(d.Equipped) do
  if not pets[id] or not d.Pets[id] or check[id] then return false end
  check[id]=true
 end
 for _,n in d.Ores do if not integer(n) then return false end end
 if d.TerrainRemainder~=nil then
  if type(d.TerrainRemainder)~="table" then return false end
  for _,n in d.TerrainRemainder do
   if not integer(n) or n>=savedUnit*255 then return false end
  end
 end
 return #d.Equipped<=3
end
function api.IsMineAdmin(pl)
 return Config.MineAdmins~=nil and Config.MineAdmins[pl.UserId]==true
end
local function lampState(s)
 local d=s.home
 local rank=d.LampTier
 if not shop.lampSeconds[rank] then rank=1 d.LampTier=1 end
 local cap=shop.lampSeconds[rank]
 d.LampSeconds=math.clamp(tonumber(d.LampSeconds) or cap,0,cap)
 return d,rank,cap
end
function api.TickLamp(pl,depth,dt)
 local s=profiles[pl]
 if not s or s.closing then return end
 local d,rank,cap=lampState(s)
 if depth<=0 then
  d.LampSeconds=math.min(cap,d.LampSeconds+dt*cap/shop.lampChargeSeconds)
 elseif not s.batteryPass and not pl:GetAttribute("LampOff") then
  d.LampSeconds=math.max(0,d.LampSeconds-dt)
 end
 local percent=math.ceil(d.LampSeconds*100/cap)
 if pl:GetAttribute("LampPercent")~=percent then pl:SetAttribute("LampPercent",percent) end
 if pl:GetAttribute("LampTier")~=rank then pl:SetAttribute("LampTier",rank) end
end
local function sync(pl)
 pl:SetAttribute("MineAdmin",api.IsMineAdmin(pl))
 local s=profiles[pl]
 local d=s.d
 if s.host and profiles[s.host] then
  d=table.clone(d)
  d.Gems=profiles[s.host].home.Gems
 end
 local active=profiles[s.host or pl]
 local mask=bit32.bor(shop.relicMask(Archive,active and active.mine),active and active.home.RebirthRelics or 0)
 pl:SetAttribute("PlotRelicMask",mask)
 for key,value in petLab.bonuses(d) do
  if pl:GetAttribute("Pet"..key)~=value then pl:SetAttribute("Pet"..key,value) end
 end
 pl:SetAttribute("MiningMoveTier",d.MoveTier or 0)
 pl:SetAttribute("MiningRangeTier",d.RangeTier or 0)
 pl:SetAttribute("MiningSpeedTier",d.SpeedTier or 0)
 api.TickLamp(pl,0,0)
 pl:SetAttribute("MiningFocusTier",d.FocusTier or 0)
 d=table.clone(d)
 d.ReturnSpot=nil
 d.PlotAccess=nil
 d.ShowerReceipt=s.showerReceipt
 d.PlotRelicMask=mask
 -- Session-only total, sent atomically with the host's gem balance.
 d.RigGemCredits=active and active.rigGemCredits or 0
 d.PetOwner=(s.host or pl).UserId
 d.RigOwner=active and (s.host or pl).UserId
 d.RigLevel=active and active.home.RigLevel or 1
 d.EquippedRig=active and active.home.EquippedRig or d.RigLevel
 d.RigDepths=nil
 pl:SetAttribute("BagVisualTier",d.Bag)
 pl:SetAttribute("HUD16State",H:JSONEncode(d))
end
function api.RefreshRelics(owner,id)
 local message
 for _,r in ipairs(shop.relics) do
  if r[1]==id then message=true break end
 end
 for member,s in profiles do
  if (member==owner or s.host==owner) and not s.closing then
   sync(member)
   if message and member.Parent==P then game.ReplicatedStorage.HUD16Action:FireClient(member,"relicRecovered",id,member:GetAttribute("PlotRelicMask")) end
  end
 end
end
-- The save is private to the owner. Guest wallets live on the host's profile.
local function loseBag(pl,s,ch)
 if s.dead==ch or s.closing or not pl:GetAttribute("Site") then return end
 s.dead=ch
 local d=s.d
 local lost=0
 for key,n in d.Ores do lost+=n d.Ores[key]=0 end
 d.TerrainRemainder={}
 if not s.host then s.home.ReturnSpot=nil end
 sync(pl)
 if lost>0 and typeof(pl)=="Instance" and pl.Parent==P then
  game.ReplicatedStorage.HUD16Action:FireClient(pl,"사망으로 가방 속 자원 "..lost.."개를 잃었어요.")
 end
end

function api.TrackPosition(pl,ch)
 local s=profiles[pl]
 if not s or s.closing or not ch or ch~=pl.Character or s.dead==ch then return end
 local hum=ch:FindFirstChildOfClass("Humanoid")
 if not hum then return end
 if hum.Health<=0 then loseBag(pl,s,ch) return end
 if not s.placed or s.host or not pl:GetAttribute("MineReady") then return end
 local root=ch:FindFirstChild("HumanoidRootPart")
 local plot=workspace.Core52:FindFirstChild(pl:GetAttribute("Site") or "")
 if not root or not plot or not root:IsDescendantOf(workspace) then return end
 local pos=root.Position
 local pad=plot.DigSite.Position
 local delta=pos-Vector3.new(math.round(pad.X/4)*4,0,math.round(pad.Z/4)*4)
 local mode="world"
 local cf=root.CFrame
 if math.abs(delta.X)<=76 and math.abs(delta.Z)<=76 then
  -- Record both position and heading in the saved mine's frame.
  cf=CFrame.Angles(0,(s.mine.turn or 0)*math.pi/2,0)*(cf+(delta-pos))
  mode="mine"
 elseif math.abs(pos.X-pad.X)<=126 and math.abs(pos.Z-pad.Z)<=126 then
  cf=plot.Owner.CFrame:ToObjectSpace(cf)
  mode="yard"
 elseif pos.Y< -12 then return end
 local _,yaw=cf:ToOrientation()
 local p=cf.Position
 if p.X==p.X and p.Y==p.Y and p.Z==p.Z and yaw==yaw and p.Magnitude<21000 then
  s.home.ReturnSpot={mode,p.X,p.Y,p.Z,yaw}
 end
end

local function openSpot(ch,pos)
 local params=RaycastParams.new()
 params.FilterType=Enum.RaycastFilterType.Exclude
 params.FilterDescendantsInstances={ch}
 params.RespectCanCollide=true
 params.IgnoreWater=true
 local up=Vector3.yAxis
 local half=Vector3.one*2
 local region=Region3.new(pos-half,pos+half):ExpandToGrid(4)
 local solid=workspace.Terrain:ReadVoxelChannels(region,4,{"SolidOccupancy"}).SolidOccupancy
 local d=((pos-region.CFrame.Position+region.Size/2)/4):Floor()+Vector3.one
 if solid[d.X][d.Y][d.Z]>.7 then return false end
 if workspace:Raycast(pos-up*1.35,up*3.4,params) then return false end
 local box=OverlapParams.new()
 box.FilterType=Enum.RaycastFilterType.Exclude
 box.FilterDescendantsInstances={ch}
 box.RespectCanCollide=true
 for _,part in workspace:GetPartBoundsInBox(CFrame.new(pos),Vector3.new(1.45,3.2,1.45),box) do
  if part.CanCollide and not part.Parent:FindFirstChildOfClass("Humanoid") then return false end
 end
 return true
end

function api.ResumePosition(pl,plot,loaded)
 local s=profiles[pl]
 if not s or s.closing or s.host or s.placed or pl:GetAttribute("Site")~=plot.Name then return false end
 s.placed=true
 local spot=s.home.ReturnSpot
 s.home.ReturnSpot=nil
 if type(spot)~="table" then return false end
 local ch=pl.Character
 local root=ch and ch:FindFirstChild("HumanoidRootPart")
 local hum=ch and ch:FindFirstChildOfClass("Humanoid")
 if not root or not hum or hum.Health<=0 or s.dead==ch then return false end
 for i=2,5 do if type(spot[i])~="number" or not (math.abs(spot[i])<21000) then return false end end
 local target=CFrame.new(spot[2],spot[3],spot[4])*CFrame.Angles(0,spot[5],0)
 local pad=plot.DigSite.Position
 if spot[1]=="mine" then
  if math.abs(spot[2])>76 or math.abs(spot[4])>76 or spot[3]< -loaded then return false end
  target=CFrame.Angles(0,-(s.mine.turn or 0)*math.pi/2,0)*target
  target+=Vector3.new(math.round(pad.X/4)*4,0,math.round(pad.Z/4)*4)
 elseif spot[1]=="yard" then
  target=plot.Owner.CFrame*target
  if target.Y< -12 then return false end
 elseif spot[1]~="world" or target.Y< -12 then return false end
 if math.abs(target.X)>750 or math.abs(target.Z)>750 or target.Y>250 then return false end
 for _,other in workspace.Core52:GetChildren() do
  local site=other:FindFirstChild("DigSite")
  if site and other~=plot and math.abs(site.Position.X-target.X)<=125 and math.abs(site.Position.Z-target.Z)<=125 then return false end
 end
 for _,rise in {0,1,2,4} do
  local candidate=target+Vector3.yAxis*rise
  if openSpot(ch,candidate.Position) then
   ch:PivotTo(candidate*root.CFrame:ToObjectSpace(ch:GetPivot()))
   root.AssemblyLinearVelocity=Vector3.zero
   root.AssemblyAngularVelocity=Vector3.zero
   return true
  end
 end
 return false
end

local book=require(script.Parent.RewardBook)
local function settleLobby(data,join,uid)
 local direct=join.SourceGameId==10786765218 and join.SourcePlaceId==85006610134536
 local relay=join.SourceGameId==10785962084 and join.SourcePlaceId==101836088541822
 if not direct and not relay then return end
 local transfer=join.TeleportData
 local r=type(transfer)=="table" and transfer.AurumGift1
 if type(r)~="table" or r.uid~=uid or not integer(r.days) or r.days>book.day() or type(r.club)~="boolean" then return end
 local before=data.GiftDays or 0
 local after=math.max(before,r.days)
 local club=data.GiftClub or r.club
 local a,b=book.total(before,data.GiftClub)
 local c,g=book.total(after,club)
 if c==a and g==b then return end
 local balance=cash.add(data.Coins,c-a)
 local lifetime=cash.add(data.LifetimeCoins or data.Coins,c-a)
 if not cash.valid(balance) or not integer(data.Gems+g-b) then return end
 data.Coins=balance data.Gems+=g-b data.LifetimeCoins=lifetime
 data.RunCoins=cash.add(data.RunCoins,c-a)
 data.GiftDays=after data.GiftClub=club
end
local function trackCoins(pl,amount)
 local profile=profiles[pl]
 if not profile or amount==0 then return end
 local home=profile.home
 home.RunCoins=cash.add(home.RunCoins or 0,amount)
 pl:SetAttribute("RunCoins",home.RunCoins)
 home.LifetimeCoins=cash.add(home.LifetimeCoins or home.Coins,amount)
 pl:SetAttribute("LifetimeCoins",home.LifetimeCoins)
end
local function settleInventory(pl,d)
 local previous=d.TerrainUnit or 1024
 local unit=oreCatalog.volumePerUnit*255
 local stock=d.RigStock or {}
 local sale={}
 for key,n in d.Ores do
  local item=oreCatalog.goodsByKey[key]
  if item and item.terrain then
   d.Ores[key]=n*(previous/oreCatalog.volumePerUnit)
  elseif oreCatalog.byKey[key] and n>0 then
   sale[key]=n
  end
 end
 local function convert(rem,items)
  for key,v in rem or {} do
   if v>=unit then
    items[key]=(items[key] or 0)+math.floor(v/unit)
    rem[key]=v%unit
   end
  end
 end
 for key,n in stock do stock[key]=n*(previous/oreCatalog.volumePerUnit) end
 if d.HalfCoin~=nil then
  d.QuarterCoin=d.HalfCoin*2
  d.HalfCoin=nil
 end
 convert(d.TerrainRemainder,d.Ores)
 convert(d.RigRemainder,stock)
 d.TerrainUnit=oreCatalog.volumePerUnit
 d.RigStock=stock
 if next(sale) then
  local payout=shop.saleValue(oreCatalog.quote(sale),pl)
  local balance=cash.add(d.Coins,payout)
  if cash.valid(balance) then
   for key in sale do d.Ores[key]=nil end
   trackCoins(pl,payout)
   d.Coins=balance
  end
 end
end
function api.load(pl)
 if closing or profiles[pl] or loading[pl] then return end
 loading[pl]=true
 local session=H:GenerateGUID(false)
 local data,mine,guests
 if not store then data=empty() mine=Archive.open(nil) else
  for i=1,5 do
   local ok,res=pcall(function()
    return store:UpdateAsync("u"..pl.UserId,function(old)
     old=old or {data=empty()}
     if old.lock and old.lock~=session and os.time()<(old.expiry or 0) then return nil end
     if not valid(old.data) then return nil end
     if old.guests~=nil and type(old.guests)~="table" then return nil end
     return {data=old.data,mine=old.mine,guests=old.guests,lock=session,expiry=os.time()+150},{pl.UserId}
    end)
   end)
   if ok and res then
    local decoded,result=pcall(Archive.open,res.mine,store,pl.UserId)
    if decoded then data=res.data guests=res.guests mine=result break end
    warn("Mine archive load failed",pl.UserId,result)
   elseif not ok then
    warn("Profile load failed",pl.UserId,res)
    if studio and (tostring(res):find("Studio access to APIs is not allowed",1,true) or tostring(res):find("API access is not enabled",1,true)) then
     data=empty() mine=Archive.open(nil) session=nil
     break
    end
   end
   if pl.Parent~=P then break end
   task.wait(i*1.5)
  end
 end
 loading[pl]=nil
 if not data then
  if pl.Parent==P then pl:Kick("데이터를 안전하게 열지 못했습니다. 잠시 뒤 다시 접속해 주세요.") end
  return
 end

 data.Tools=data.Tools or startingTools()
 -- Steel predates the entry-level pickaxe.
 if data.Tools.levels.Steel and not data.Tools.levels.Pick then data.Tools.levels.Pick=1 end
 restoreSlots(data.Tools,pl)
 data.TerrainRemainder=data.TerrainRemainder or {}
 data.BestDepth=data.BestDepth or 0
 data.Clears=math.max(integer(data.Clears) and data.Clears or 0,data.BestDepth>=20000 and 1 or 0)
 data.MinePlaySeconds=integer(data.MinePlaySeconds) and data.MinePlaySeconds or 0
 if not cash.valid(data.RunCoins) then
  data.RunCoins=if rebirth.count(data.Rebirth or data.Rebirths)==0 then data.LifetimeCoins or data.Coins else data.Coins
 end
 settleLobby(data,pl:GetJoinData(),pl.UserId)
 data.LifetimeCoins=data.LifetimeCoins or data.Coins
 pl:SetAttribute("RunCoins",data.RunCoins)
 pl:SetAttribute("LifetimeCoins",data.LifetimeCoins)
 data.Rebirth=rebirth.count(data.Rebirth or data.Rebirths)
 mine.rebirth=data.Rebirth
 data.LayerSeen=if integer(data.LayerSeen) and data.LayerSeen<=15 then data.LayerSeen else 0
 pl:SetAttribute("LayerSeen",data.LayerSeen)
 pl:SetAttribute("RebirthCount",data.Rebirth)
 if game:GetService("RunService"):IsStudio() and (not persistent or not session) and (Config.MasterUserId==pl.UserId or (game.GameId==0 and Config.LocalMaster==true)) then
  for id in pets do data.Pets[id]=true end
  for _,id in relics do data.Relics[id]=true end
  data.Equipped={"pet0","pet1","pet2"}
  data.Surface=true data.Bag=3
 end
 do
-- Teleport carries only a slot selection. The loaded mine profile owns every pet.
local function applyLobbyPets(pl,data)
 local join=pl:GetJoinData()
 if not ((join.SourceGameId==10786765218 and join.SourcePlaceId==85006610134536)
  or (join.SourceGameId==game.GameId and join.SourcePlaceId==game.PlaceId)) then return end
 local packet=join.TeleportData
 if type(packet)~="table" or type(packet.sentAt)~="number" or math.abs(os.time()-packet.sentAt)>180 then return end
 local raw=packet.LobbyPetRequest
 if type(raw)~="string" or #raw>512 then return end
 local ok,request=pcall(H.JSONDecode,H,raw)
 if not ok or type(request)~="table" or request.user~=pl.UserId or type(request.slots)~="table" then return end
 local ids,styles={},table.clone(data.PetStyles or {})
 local count=0
 for k in request.slots do
  count+=1
  if type(k)~="number" or k%1~=0 or k<1 or k>3 then return end
 end
 for _,slot in ipairs(request.slots) do
  if type(slot)~="table" then return end
  local id,style=slot.id,slot.style
  if type(id)~="string" or not pets[id] or data.Pets[id]~=true or table.find(ids,id) then return end
  if style~="Original" and style~="Golden" and style~="Shiny" and style~="Core" then return end
  table.insert(ids,id)
  styles[id]=style
 end
 if #ids~=count then return end
 data.Equipped=ids
 data.PetStyles=styles
end
 applyLobbyPets(pl,data)
 end
 profiles[pl]={d=data,home=data,guests=guests or {},mine=mine,last=os.time(),session=session,joined=time()}
 settleInventory(pl,data)
 pl:SetAttribute("SaveMode",if not store or not session then "Temporary" elseif studio then "Studio" else "Live")
 pl:SetAttribute("DugVolume",mine.volume)
 pl:SetAttribute("BestDigDepth",data.BestDepth)
 if closing or pl.Parent~=P then api.save(pl,true) return end
 sync(pl)
end
-- Entitlement never enters a save or a client request.
function api.CheckBatteryPass(pl)
 local s=profiles[pl]
 if not s or shop.batteryPass<=0 then return end
 local ok,owned=pcall(function()
  return game:GetService("MarketplaceService"):UserOwnsGamePassAsync(pl.UserId,shop.batteryPass)
 end)
 if ok and s==profiles[pl] and not s.closing then
  s.batteryPass=owned==true
  pl:SetAttribute("InfiniteBattery",s.batteryPass)
 end
end
local shutdownDeadline
function api.save(pl,release)
 local s=profiles[pl]
 if s and s.placed then api.TrackPosition(pl,pl.Character) end
 if not s then return false end
 if release then
  if s.host and not closing and not s.closing then task.spawn(api.save,s.host,false) end
  s.closing=true
  s.leftAt=s.leftAt or time()
 end
 while s.busy do task.wait(.1) end
 if profiles[pl]~=s or (s.closing and not release) then return false end
 s.busy=true
 local success=not store or not s.session
 local session=s.session
 if not success then
  -- Keep a departing profile in memory through transient outages. BindToClose
  -- can shorten this window, including a retry already in progress.
  local deadline=os.clock()+180
  local attempt=0
  repeat
   attempt+=1
   local ok,res=pcall(function()
    local snapshot=H:JSONDecode(H:JSONEncode(s.home))
    snapshot.MinePlaySeconds=(s.home.MinePlaySeconds or 0)+math.floor((s.leftAt or time())-s.joined)
    snapshot.Clears=math.max(snapshot.Clears or 0,snapshot.BestDepth>=20000 and 1 or 0)
    local guests=H:JSONDecode(H:JSONEncode(s.guests))
    local mine=Archive.pack(s.mine)
    Archive.stage(s.mine,mine,store,pl.UserId)
    return store:UpdateAsync("u"..pl.UserId,function(old)
     -- Expiry permits takeover in load(). UpdateAsync rechecks ownership
     -- atomically, so the same GUID can renew even after a service outage.
     if not old or old.lock~=session then return nil end
     local previous=rebirth.count(old.data.Rebirth or old.data.Rebirths)
     if previous>snapshot.Rebirth then return nil end
     if previous==snapshot.Rebirth then snapshot.BestDepth=math.max(snapshot.BestDepth,old.data.BestDepth or 0) end
     if release then return {data=snapshot,guests=guests,mine=mine},{pl.UserId} end
     return {data=snapshot,guests=guests,mine=mine,lock=session,expiry=os.time()+150},{pl.UserId}
    end)
   end)
   if ok and res then
    success=true
    s.last=os.time()
    pl:SetAttribute("LastSaveTime",s.last)
    local saved=res.data
    s.stats={uid=pl.UserId,Wealth=saved.LifetimeCoins or saved.Coins,Rebirth=saved.Rebirth or saved.Rebirths or 0,
     Clears=saved.Clears,Playtime=saved.MinePlaySeconds}
    if typeof(pl)=="Instance" then
     local ranks=game.ServerScriptService:FindFirstChild("GlobalRankIndex")
     if ranks then pcall(function()
      local record=require(ranks).record
      if record then record(pl.UserId,pl.DisplayName,s.stats) end
     end) end
    end
    break
   end
   warn("Profile write failed",pl.UserId,res)
   -- A cancelled transform means another session or a newer rebirth won.
   if ok or (not release and (attempt>=3 or s.closing)) then break end
   local remaining=math.min(deadline,shutdownDeadline or deadline)-os.clock()
   if remaining<=0 then break end
   task.wait(math.min(attempt,5,remaining))
  until false
 end
 s.busy=false
 if not success then
  warn("HUD16 save failed",pl.UserId)
  if not release and pl.Parent==P then pl:SetAttribute("SaveAudioAlert",os.clock()) end
  if not release and os.time()-s.last>95 and pl.Parent==P then pl:Kick("저장 연결을 확인하고 다시 접속해 주세요.") end
 end
 if release then profiles[pl]=nil end
 return success
end
local function get(pl)
 local s=profiles[pl]
 if not s or s.closing then return nil end
 if s.host then
  local owner=profiles[s.host]
  if not owner or owner.closing or owner.host then return nil end
 end
 return s.d
end
-- Acknowledgements are cosmetic and belong to the viewer's current rebirth.
local layerScale=require(game.ReplicatedStorage.MineScale)
local arrival=Instance.new("RemoteEvent")
arrival.Name="LayerArrival"
arrival.OnServerEvent:Connect(function(pl,layer,cycle)
 local profile=profiles[pl]
 if not profile or profile.closing or not pl:GetAttribute("MineReady") or not pl:GetAttribute("Site") then return end
 local home=profile.home
 if cycle~=home.Rebirth or not pl.Character or pl.Character:GetAttribute("FocusUntil") then return end
 local depth=pl:GetAttribute("DTCDepth")
 if not depth then return end
 local current=table.find(layerScale.Layers,layerScale.layerAt(depth))
 if current~=layer or not current then return end
 local updated=bit32.bor(home.LayerSeen or 0,bit32.lshift(1,current-1))
 if updated~=home.LayerSeen then
  home.LayerSeen=updated
  pl:SetAttribute("LayerSeen",updated)
 end
end)
arrival.Parent=game.ReplicatedStorage

local depthLimit=require(game:GetService("ReplicatedStorage"):WaitForChild("MineScale")).Studs
-- A guest account is part of the owner's snapshot, alongside the changed terrain.
-- Only the active wallet is replicated. No invitation survives a server change.
-- Owner preferences belong to the home profile, never a visitor wallet.
function api.PlotAccess(pl)
 local s=profiles[pl]
 if not s or s.closing then return end
 local access=s.home.PlotAccess
 if type(access)~="table" or type(access.ids)~="table" then
  access={mode="private",ids={}}
  s.home.PlotAccess=access
 end
 return access,store~=nil and s.session~=nil
end
function api.Host(pl)
 local s=profiles[pl]
 return s and s.host or pl
end
local function show(pl,owner)
 pl:SetAttribute("BestDigDepth",owner.home.BestDepth)
 pl:SetAttribute("DugVolume",owner.mine.volume)
 sync(pl)
end
function api.Visit(pl,host)
 local s,owner=profiles[pl],profiles[host]
 if pl==host or closing or not get(pl) or not get(host) or s.host or owner.host then return false end
 for _,other in profiles do if other.host==pl then return false end end
 local key="u"..pl.UserId
 local d=owner.guests[key]
 if not d then
  d=empty()
  d.Tools=startingTools()
  d.TerrainRemainder={}
  owner.guests[key]=d
 elseif not valid(d) then return false end
 d.Tools=d.Tools or startingTools()
 restoreSlots(d.Tools,pl)
 d.TerrainRemainder=d.TerrainRemainder or {}
 api.TrackPosition(pl,pl.Character)
 s.host,s.d=host,d
 settleInventory(pl,d)
 show(pl,owner)
 return true
end
function api.ReturnHome(pl)
 local s=profiles[pl]
 if not s or not s.host then return end
 local host=s.host
 -- Resolve death against the visiting wallet even if Died runs after this transfer.
 api.TrackPosition(pl,pl.Character)
 s.host,s.d=nil,s.home
 show(pl,s)
 return host
end
function api.Mine(pl)
 local s=profiles[pl]
 return s and not s.closing and s.mine or nil
end
function api.SavedRanks(pl)
 local s=profiles[pl]
 return s and s.stats
end
function api.Close()
 closing=true
 shutdownDeadline=os.clock()+22
 local n=0
 for p in profiles do
  n+=1
  task.spawn(function() api.save(p,true) n-=1 end)
 end
 while n>0 or next(loading) or next(profiles) do task.wait(.1) end
 if not studio and game.ServerScriptService:FindFirstChild("GlobalRankIndex") then
  local ranks=require(game.ServerScriptService.GlobalRankIndex)
  if ranks.finish then ranks.finish() end
 end
end
function api.Rebirth(pl,expected)
 local s=profiles[pl]
 if closing or not s or s.closing or s.host or s.d~=s.home then return nil,"내 부지에서만 환생할 수 있어요." end
 if s.busy then return nil,"저장 중이에요. 잠시 후 다시 시도해 주세요." end
 for _,other in profiles do
  if other.host==pl then return nil,"방문자가 모두 나간 뒤 환생할 수 있어요." end
 end
 local ok,why=rebirth.can(s.home,expected)
 if not ok then return nil,why end
 local fresh=rebirth.reset(s.home,empty())
 fresh.RebirthRelics=bit32.bor(s.home.RebirthRelics or 0,shop.relicMask(Archive,s.mine))
 fresh.Tools=startingTools()
 restoreSlots(fresh.Tools,pl)
 fresh.TerrainUnit=oreCatalog.volumePerUnit
 if not valid(fresh) then return nil,"데이터 확인에 실패했어요. 변경되지 않았어요." end
 local mine=Archive.open(nil)
 mine.rebirth=fresh.Rebirth
 s.mine,s.home,s.d=mine,fresh,fresh
 s.dead=nil
 pl:SetAttribute("MineReady",false)
 pl:SetAttribute("RunCoins",fresh.RunCoins)
 fresh.LayerSeen=0
 pl:SetAttribute("LayerSeen",0)
 pl:SetAttribute("RebirthCount",fresh.Rebirth)
 pl:SetAttribute("DugVolume",0)
 pl:SetAttribute("BestDigDepth",0)
 pl:SetAttribute("Heat",0)
 pl:SetAttribute("WorkshopCooler",nil)
 sync(pl)
 return mine
end
local finale=Instance.new("RemoteEvent")
finale.Name="CoreFinale"
finale.Parent=game.ReplicatedStorage
function api.CheckCore(p,char,hum)
 local s=profiles[p]
 if not s or s.closing or not p:GetAttribute("MineReady") then return end
 local root=char:FindFirstChild("HumanoidRootPart")
 if not root then return end
 if root.Position.Y > -rebirth.depth+14 then
  s.coreCharacter=nil
  return
 end
 if s.coreCharacter==char or hum.FloorMaterial==Enum.Material.Air or hum.Sit then return end
 local owner=api.Host(p)
 local plot=workspace.Core52:FindFirstChild(p:GetAttribute("Site") or "")
 if not plot or plot:GetAttribute("Occupant")~=owner.Name then return end
 local params=RaycastParams.new()
 params.FilterType=Enum.RaycastFilterType.Exclude
 params.FilterDescendantsInstances={char}
 params.RespectCanCollide=true
 local reach=root.Size.Y/2+hum.HipHeight+(hum.RigType==Enum.HumanoidRigType.R6 and 2 or 0)+0.65
 local hit=workspace:Raycast(root.Position,Vector3.new(0,-reach,0),params)
 if not hit or hit.Instance.Parent~=plot or hit.Instance.Name~="MineBoundary"
  or hit.Instance.Material~=Enum.Material.Neon or hit.Normal.Y<0.95 then return end
 local d=get(owner)
 if not d or api.InFinale(p) then return end
 s.coreCharacter=char
 local roster={owner.UserId}
 for member,profile in profiles do
  if profile.host==owner and member.Parent==P then table.insert(roster,member.UserId) end
 end
 local now=time()
 local session=math.max(0,math.floor(now-s.joined))
 s.finaleUntil=now+30
 finale:FireClient(p,{
  depth=rebirth.depth,session=session,total=(s.home.MinePlaySeconds or 0)+session,
  clears=d.Clears,coins=cash.format(s.home.Coins or 0),gems=cash.format(d.Gems or 0),
  party=roster,owner=owner.UserId
 })
end
function api.InFinale(p)
 local profile=profiles[p]
 return profile and time()<(profile.finaleUntil or 0)
end
finale.OnServerEvent:Connect(function(p)
 local profile=profiles[p]
 if profile then profile.finaleUntil=nil end
end)

function api.RecordDig(pl,depth)
 pl=api.Host(pl)
 local d=get(pl)
 if not d or not integer(depth) or depth>depthLimit then return false end
 for member,profile in profiles do
  if member==pl or profile.host==pl then
   member:SetAttribute("DugVolume",profiles[pl].mine.volume)
   if depth>d.BestDepth then member:SetAttribute("BestDigDepth",depth) end
  end
 end
 if depth<=d.BestDepth then return false end
 if depth>=rebirth.depth and d.BestDepth<rebirth.depth then
  d.Clears=(d.Clears or 0)+1
 end
 d.BestDepth=depth
 sync(pl)
 local s=profiles[pl]
 if store and s.session and not s.flushing then
  s.flushing=true
  task.spawn(function()
   task.wait(8)
   while profiles[pl]==s and not s.closing do
    local goal=d.BestDepth
    local ok=api.save(pl,false)
    if ok and goal==d.BestDepth then break end
    task.wait(8)
   end
   s.flushing=false
  end)
 end
 return true
end
function api.Equipped(pl)
 local d=get(pl)
 return d and table.clone(d.Equipped) or {}
end
function api.CanReturn(pl)
 local d=get(pl)
 return d and d.Surface==true
end
local function syncSharedBalance(pl)
 sync(pl)
 for member,s in profiles do if s.host==pl then sync(member) end end
end
function api.ChangeCurrency(pl,key,amount,fromRig)
 if key=="Gems" then pl=api.Host(pl) end
 local d=get(pl)
 if not d or (key~="Coins" and key~="Gems") or type(amount)~="number" or not integer(math.abs(amount)) then return false end
 if key=="Coins" then
  if amount<0 and cash.less(d.Coins,-amount) then return false end
  local nextValue=if amount<0 then cash.sub(d.Coins,-amount) else cash.add(d.Coins,amount)
  if not cash.valid(nextValue) then return false end
  if amount>0 then trackCoins(pl,amount) end
  d.Coins=nextValue
 else
  if not integer(d.Gems+amount) then return false end
  d.Gems+=amount
  if fromRig and amount>0 then
   local owner=profiles[pl]
   owner.rigGemCredits=(owner.rigGemCredits or 0)+amount
  end
 end
 if key=="Gems" then syncSharedBalance(pl) else sync(pl) end
 return true
end
local randomPet=Random.new()
function api.PetAction(pl,op,slot,rank,rev)
 local d=get(pl)
 if not d or rev~=(d.PetRevision or 0) then return nil,nil,"보유 수량을 다시 확인해 주세요." end
 local id,grade
 if op=="draw" then
  id,grade=petLab.draw(d,slot,randomPet,cash)
  if not id then return nil,nil,"코인이 부족해요." end
 elseif op=="fuse" then
  if not petLab.fuse(d,slot,rank) then return nil,nil,"같은 등급의 같은 펫 5마리가 필요해요." end
  id,grade=slot,rank+1
 else return end
 sync(pl)
 return id,grade
end
function api.PetPower(pl)
 local d=get(pl)
 local values={}
 if d then
  for _,id in ipairs(d.Equipped) do
   local _,power=petLab.best(d,id)
   values[id]=power
  end
 end
 return values
end
function api.GrantPet(pl,id)
 local d=get(pl)
 if not d or not pets[id] then return false end
 petLab.add(d,id) sync(pl) return true
end
function api.Equip(pl,id,style)
 local d=get(pl)
 if not d or not pets[id] or d.Pets[id]~=true then return false end
 if style~=nil and style~="Original" and style~="Shiny" and style~="Golden" and style~="Core" then return false end
 local i=table.find(d.Equipped,id)
 local styles=d.PetStyles or {}
 if i then
  if not style or style==(styles[id] or "Original") then table.remove(d.Equipped,i) end
 elseif #d.Equipped<3 then table.insert(d.Equipped,id)
 else return false end
 if style then
  styles[id]=style
  d.PetStyles=styles
 end
 sync(pl) return true
end
function api.GrantReturn(pl)
 local d=get(pl)
 if not d then return false end
 d.Surface=true sync(pl) return true
end
function api.RigLevel(pl)
 local d=get(api.Host(pl))
 return d and (d.EquippedRig or d.RigLevel) or 1
end
local function changeRig(d,mine,target)
 local previous=d.EquippedRig or d.RigLevel or 1
 local depths=d.RigDepths or {}
 if previous>0 then depths[tostring(previous)]=mine.rigDepth or 0 end
 d.RigDepths=depths
 d.EquippedRig=target
 mine.rigDepth=depths[tostring(target)] or 0
end
local lastSwitch=setmetatable({},{__mode="k"})
function api.EquipRig(pl,target)
 local host=api.Host(pl)
 local d=get(host)
 local mine=api.Mine(host)
 if closing or not get(pl) or not d or not mine or api.Host(host)~=host then return end
 if not integer(target) or not shop.rigs[target] or target>(d.RigLevel or 1) then return "아직 획득하지 않은 단계예요." end
 if target==api.RigLevel(host) then return "이미 장착한 단계예요." end
 if os.clock()<(lastSwitch[host] or 0) then return "잠시 후 다시 선택해 주세요." end
 lastSwitch[host]=os.clock()+.55
 changeRig(d,mine,target)
 syncSharedBalance(host)
 return "시추기 "..target.."단계 장착 완료 · 시추기 옆에서 다시 시작하세요."
end
function api.UpgradeRig(pl,expected)
 local host=api.Host(pl)
 local d=get(host)
 local mine=api.Mine(host)
 if closing or not get(pl) or not d or not mine or api.Host(host)~=host then return end
 local level=d.RigLevel or 1
 local nextRig=shop.rigs[level+1]
 if expected~=level or not nextRig then return end
 local cost=nextRig.gemCost
 if d.Gems<cost then return "공동 보석이 "..(cost-d.Gems).."개 더 필요해요." end
 d.Gems-=cost
 changeRig(d,mine,level+1)
 d.RigLevel=level+1
 syncSharedBalance(host)
 if level==0 then return "1단계 시추기 설치 완료 · 시추기 옆에서 시작하세요." end
 return "시추기 "..d.RigLevel.."단계 업그레이드 완료 · 시추기 옆에서 다시 시작하세요."
end
function api.FocusTier(pl)
 local d=get(pl)
 return d and d.FocusTier or 0
end
function api.ToolAction(pl,op,id,expected)
 if op=="lampUpgrade" then
  local s=profiles[pl]
  if not s or s.closing or id~=pl.UserId then return end
  if s.host then return "내 부지에서 광산모자를 강화해 주세요." end
  if s.batteryPass then return "이미 무제한 배터리를 사용 중이에요." end
  local home,rank=lampState(s)
  local fee=shop.lampPrices[rank]
  if not fee or expected~=rank then return "현재 광산모자 단계를 확인해 주세요." end
  if cash.less(home.Coins,fee) then return cash.format(cash.sub(fee,home.Coins)).." 코인이 더 필요해요." end
  home.Coins=cash.sub(home.Coins,fee)
  home.LampTier=rank+1
  sync(pl)
  return "광산모자 Lv."..home.LampTier.." 강화 완료 · 지상에서 자동 충전"
 end
 local d=get(pl)
 if op=="speedUpgrade" or op=="focusUpgrade" or op=="moveUpgrade" or op=="rangeUpgrade" then
  if not d or api.Host(pl).UserId~=id then return "현재 부지에서 다시 시도해 주세요." end
  local focus=op=="focusUpgrade"
  local field=({focusUpgrade="FocusTier",speedUpgrade="SpeedTier",moveUpgrade="MoveTier",rangeUpgrade="RangeTier"})[op]
  local tier=d[field] or 0
  local prices=({focusUpgrade=shop.focusPrices,speedUpgrade=shop.speedPrices,moveUpgrade=shop.movePrices,rangeUpgrade=shop.rangePrices})[op]
  local price=prices[tier+1]
  if not price or tier~=expected then return "현재 강화 단계를 확인해 주세요." end
  if cash.less(d.Coins,price) then return cash.format(cash.sub(price,d.Coins)).." 코인이 더 필요해요." end
  d.Coins=cash.sub(d.Coins,price)
  d[field]=tier+1
  sync(pl)
  if op=="moveUpgrade" then return "이동 속도 +"..shop.movePercent(d.MoveTier).."% 강화 완료" end
  if op=="rangeUpgrade" then return "채굴 반경 +"..shop.rangePercent(d.RangeTier).."% 강화 완료" end
  if focus then return "정신집중 시간 −"..shop.focusPercent(d.FocusTier).."% 강화 완료" end
  return "전체 장비 타격 속도 +"..shop.speedPercent(d.SpeedTier).."% 강화 완료"
 end
 if not d or type(id)~="string" or not shop.tools[id] then return end

 local gear=d.Tools
 local lv=gear.levels[id] or 0
 local cost,message
 if op=="bagUpgrade" then

  cost=shop.bagPrices[d.Bag]
  if not cost or expected~=d.Bag then return end
  message="가방 Lv."..(d.Bag+1).."  ·  "..shop.capacity(d.Bag+1,pl).."칸으로 늘어났어요."
 elseif op=="toolUpgrade" then
  cost=shop.toolFee(id,lv)
  if not cost or id~=gear.active or expected~=lv then return end
  message=shop.tools[id].name.." 강화 완료  ·  Lv."..(lv+1)
 elseif op=="toolBuy" and lv==0 then
  local row=shop.tools[id].row
  if not row or shop.offer(gear.levels,row)~=id then return end
  cost=shop.tools[id].cost
  message=shop.tools[id].name.." 구매 및 장착 완료"
 elseif op=="toolEquip" and lv>0 and gear.active~=id then
  cost=0
  message=shop.tools[id].name.." 장착 완료"
 else return end
 if cash.less(d.Coins,cost) then return cash.format(cash.sub(cost,d.Coins)).." 코인이 더 필요해요." end
 d.Coins=cash.sub(d.Coins,cost)
 if op=="bagUpgrade" then d.Bag+=1
 else
  if op~="toolEquip" then gear.levels[id]=lv+1 end
  gear.active=id
  if op=="toolBuy" then
   restoreSlots(gear,pl)
  end
 end
 sync(pl)
 return message
end
function api.SelectSlot(pl,slot)
 local d=get(pl)
 if not d then return false end
 local id=shop.quickTool(d.Tools,slot)
 if not id then return false end
 if id~=d.Tools.active then
  d.Tools.active=id
  sync(pl)
 end
 return true
end
function api.ActiveTool(pl)
 local d=get(pl)
 if not d then return end
 local id=d.Tools.active
 return id,d.Tools.levels[id]
end
function api.UpgradeBag(pl,tier)
 local d=get(pl)
 if not d or tier~=d.Bag+1 or not shop.bags[tier] then return false end
 api.ToolAction(pl,"bagUpgrade",d.Tools.active,d.Bag)
 return d.Bag==tier
end
function api.RemoveOre(pl,key,n)
 local d=get(pl)
 if not d or not d.Ores[key] or not integer(n) or d.Ores[key]<n then return false end
 d.Ores[key]-=n sync(pl) return true
end
function api.Restore(pl,id)
 local d=get(pl)
 local needs=recipes[id]
 if not d or not needs or d.Relics[id] then return false end
 for _,v in needs do if d.Relics[v]~=true then return false end end
 d.Relics[id]=true
 sync(pl)
 return true
end
local function available(d,pl)

 local free=shop.capacity(d.Bag,pl)
 for _,n in d.Ores do free-=n end
 return math.max(0,free)
end
-- Work on a copy until the server has successfully written the terrain.
-- Store volumes as integer 1/255 stud³ units, matching quantized occupancy.
-- Facilities are stored on the plot owner's home profile.
local coolerCosts={23000,460000,1000000000,820000000000}
for i,v in coolerCosts do coolerCosts[i]=cash.purchasePrice(v) end
local cooling=shop.coolerRates
function api.Cooler(pl)
 local owner=api.Host(pl)
 local d=get(owner)
 if not d or api.Host(owner)~=owner then return 0,0 end
 local tier=d.CoolerTier or 1
 return tier,cooling[tier],coolerCosts[tier],cooling[tier+1]
end
function api.BuyCooler(pl,expected)
 local tier,_,price=api.Cooler(pl)
 if not price or expected~=tier or api.Host(pl)~=pl then return end
 local d=get(pl)
 if cash.less(d.Coins,price) then return cash.format(cash.sub(price,d.Coins)).." 코인이 더 필요해요." end
 d.Coins=cash.sub(d.Coins,price)
 d.CoolerTier=tier+1
 sync(pl)
 return "냉각기 "..(tier+1).."단계 · 열기 및 용암 피해 "..cooling[tier+1].."% 감소"
end

-- Long division avoids rounding deep-layer prices through a double.
local function splitCoins(amount,n)
 local digits=if type(amount)=="string" then amount else string.format("%.0f",amount)
 local share,extra="",0
 for i=1,#digits do
  local v=extra*10+string.byte(digits,i)-48
  share..=tostring(math.floor(v/n))
  extra=v%n
 end
 share=share:gsub("^0+","")
 return if #share<15 then tonumber(share) or 0 else share,extra
end
-- Both manual and rig ore sales use this per-unit shared gem table.
-- Per unit, rounded once before multiplying by the size of the deposit.
local oreGems={
 Quartz=4, Calcite=4, Gypsum=4, Halite=4, Sulfur=4, Agate=4, Jasper=4,
 Copper=7, Malachite=7, Turquoise=7, Muscovite=7,
 Biotite=18, Pyrite=18, Magnetite=18, Iron=18,
 Chalcopyrite=25, Galena=25, Sphalerite=25, Fluorite=25,
 Silver=36, Obsidian=36, Azurite=36, Amethyst=36,
 Lapis=72, Gold=72,
 Serpentine=108, Tremolite=108, Chromite=108, Spinel=108,
 Peridot=144, Apatite=144, Prehnite=144, Epidote=144, TigersEye=144, Garnet=144, Barite=144, Aragonite=144, Celestite=144, Sodalite=144, Opal=144, Chrysocolla=144,
 Rhodonite=288, Rhodochrosite=288, Labradorite=288, Moonstone=288, Bornite=288, Cassiterite=288, Amazonite=288, Aquamarine=288,
 Emerald=540, Andalusite=540, Kyanite=540, Iolite=540, Jadeite=540, Diamond=540,
 Lepidolite=864, Spodumene=864, BlackTourmaline=864, Topaz=864, Tanzanite=864, Hemimorphite=864, Pyromorphite=864,
 Vanadinite=1800, Dioptase=1800, Ruby=1800, Cinnabar=1800, Realgar=1800, Orpiment=1800, Shattuckite=1800, Sapphire=1800, Crocoite=1800, Wulfenite=1800, Morganite=1800, Heliodor=1800,
 Chrysoberyl=3600, Zircon=3600, Rutile=3600, Mithril=3600,
 Orichalcum=7200, LevitationStone=7200, Stibnite=7200, Bismuth=7200,
 Cobaltite=14400, Ilmenite=14400, Dilithium=14400, Molybdenite=14400, Energon=14400, KyberCrystal=14400,
 Kryptonite=28800, Vibranium=28800, Wolframite=28800, Scheelite=28800,
 Platinum=54000, Beskar=54000, Uru=54000, Unobtanium=54000,
 Adamantium=108000, Arkenstone=108000,
 Silmaril=216000,
 RedStoneOfAja=360000,
}

-- Aggregate visuals only. Balances and inventory are committed immediately.
local function rigReceipt(pl,owner,site,gains,stock,coins,gems)
 local state=profiles[pl]
 local packet=state.rigReceipt
 if not packet or packet.host~=owner.UserId or packet.site~=site then
  packet={host=owner.UserId,site=site,total=0,gems=0,ores={},stock={}}
  state.rigReceipt=packet
  task.delay(.65,function()
   if state.rigReceipt~=packet then return end
   state.rigReceipt=nil
   if profiles[pl]~=state or state.closing or pl.Parent~=P or api.Host(pl)~=owner or pl:GetAttribute("Site")~=site then return end
   game.ReplicatedStorage.HUD16Action:FireClient(pl,"rigReceipt",packet)
  end)
 end
 packet.total=cash.add(packet.total,coins)
 packet.gems+=gems
 for key,n in gains do packet.ores[key]=(packet.ores[key] or 0)+n end
 for key,n in stock do packet.stock[key]=(packet.stock[key] or 0)+n end
end
function api.BeginRig(owner,site)
 local d=get(owner)
 if not d or api.Host(owner)~=owner or owner:GetAttribute("Site")~=site then return end
 local party={}
 for pl,s in profiles do
  if pl.Parent==P and not s.closing and (pl==owner or s.host==owner) and pl:GetAttribute("Site")==site then
   table.insert(party,pl)
  end
 end
 if #party==0 then return end
 table.sort(party,function(a,b) return a.UserId<b.UserId end)
 local terrain={}
 local remainder=table.clone(d.RigRemainder or {})
 local gains={}
 local shared=0
 local unit=oreCatalog.volumePerUnit*255
 local function take(key,ticks,depth)
  key=oreCatalog.harvestKey(key,depth)
  local value=(remainder[key] or 0)+ticks*64
  remainder[key]=value%unit
  local n=math.floor(value/unit)
  if n>0 then terrain[key]=(terrain[key] or 0)+n end
  return ticks
 end
 local done=false
 local function sell(entry)
  if done or entry.collected or entry.template or not oreCatalog.byKey[entry.name] then return false end
  local n=entry.units or 1
  local gems=(oreGems[entry.name] or 0)*n
  if not integer(d.Gems+shared+gems) then return false end
  shared+=gems
  gains[entry.name]=(gains[entry.name] or 0)+n
  entry.collected=true
  return true
 end
 local function commit()
  if done then return end
  done=true
  d.RigRemainder=remainder
  -- Rotate indivisible terrain units separately from the automatic ore payout.
  local stored={}
  for _,pl in party do stored[pl]={} end
  local cursor=d.RigStockRotation or 0
  for key,n in terrain do
   local each,extra=math.floor(n/#party),n%#party
   for i,pl in party do
    local qty=each+(if (i-1-cursor)%#party<extra then 1 else 0)
    local stock=profiles[pl].d.RigStock
    if qty>0 then stock[key]=(stock[key] or 0)+qty stored[pl][key]=qty end
   end
   cursor=(cursor+extra)%#party
  end
  d.RigStockRotation=cursor
  local share,extra=splitCoins(oreCatalog.quote(gains),#party)
  local total=0
  -- Credit the host once, before syncing any member's shared balance.
  if shared>0 then
   if integer(d.Gems+shared) then
    d.Gems+=shared
    local state=profiles[owner]
    state.rigGemCredits=(state.rigGemCredits or 0)+shared
   else shared=0 end
  end
  local first=d.RigRotation or 0
  d.RigRotation=(first+extra)%#party
  for i,pl in party do
   local base=if (i-1-first)%#party<extra then cash.add(share,1) else share
   local value=shop.saleValue(base,pl,true)
   total=cash.add(total,value)
   if value~=0 then
    local wallet=profiles[pl].d
    trackCoins(pl,value)
    wallet.Coins=cash.add(wallet.Coins,value)
   end
   if value~=0 or shared>0 or next(stored[pl]) then
    sync(pl)
    rigReceipt(pl,owner,site,gains,stored[pl],value,shared)
   end
  end
  return total,#party
 end
 return take,commit,sell
end
function api.RigRate(total,seconds)
 -- Preserve the 250 ms and 125 ms tiers without converting large balances to floats.
 local millis=math.max(1,math.round((seconds or 2)*1000))
 local per,rem=splitCoins(cash.times(total,1000),millis)
 local digit=math.floor(rem*10/millis)
 return cash.format(per)..(digit>0 and cash.less(per,1000) and "."..digit or "")
end

function api.BeginDig(pl)
 local d=get(pl)
 if pl.Character and profiles[pl] and profiles[pl].dead==pl.Character then return end
 if not d or available(d,pl)==0 then return nil end
 -- Check once so the final strike can exceed terrain capacity.
 local original=d.TerrainRemainder
 local remainder=table.clone(original)
 local gains={}
 local unit=oreCatalog.volumePerUnit*255
 local function take(key,ticks,depth)

  local material=key
  if depth then key=oreCatalog.harvestKey(key,depth) end
  local carry=remainder[key] or 0
  if depth and remainder[material] then
   carry+=remainder[material]
   remainder[material]=nil
  end
  carry+=ticks*64
  local n=math.floor(carry/unit)
  remainder[key]=carry%unit
  if n>0 then
   gains[key]=(gains[key] or 0)+n
  end
  return ticks
 end
 local function commit()
  if d.TerrainRemainder~=original then return end
  d.TerrainRemainder=remainder
  for key,n in gains do d.Ores[key]=(d.Ores[key] or 0)+n end
  if next(gains) then sync(pl) end
 end
 return take,commit
end
function api.SellAll(pl,expected)
 local d=get(pl)
 if not d then return 0 end
 local payout,carry=oreCatalog.terrainSale(d.Ores,d.RigStock,d.QuarterCoin,pl)
 if expected~=nil and expected~=payout then return 0 end
 local balance=cash.add(d.Coins,payout)
 if payout==0 or not cash.valid(balance) then return 0 end
 local samples={}
 for key,count in d.RigStock do
  if type(count)=="number" and count>0 and #samples<12 then table.insert(samples,tostring(key)) end
 end
 for key in d.Ores do
  local item=oreCatalog.goodsByKey[key]
  if item and item.terrain then
   if d.Ores[key]>0 and #samples<24 then table.insert(samples,1,key) end
   d.Ores[key]=0
  end
 end
 d.RigStock={}
 d.QuarterCoin=carry
 trackCoins(pl,payout)
 d.Coins=balance
 profiles[pl].showerReceipt={at=workspace:GetServerTimeNow(),amount=payout}
 sync(pl)
 return payout,samples
end
local function collect(pl,entry,batch,fromDig,fromRig)
 local d=get(pl)
 if not d or entry.collected then return false end
 if pl.Character and profiles[pl].dead==pl.Character then return false end
 if entry.name=="SharedGem" then
  -- ChangeCurrency routes gems to the host and syncs all current guests.
  entry.collected=true
  local payout=1
  if api.ChangeCurrency(pl,"Gems",payout,fromRig) then
   entry.gemPayout=payout
   return true
  end
  entry.collected=false
  return false
 end
 if entry.name=="Relic" then
  if not buriedRelics[entry.artifact] and not table.find(relics,entry.artifact) then entry.artifact=relics[math.random(#relics)] end
  d.Relics[entry.artifact]=true
 elseif oreCatalog.byKey[entry.name] then
  local units=entry.units or 1
  local luck=pl:GetAttribute("PetLuck") or 0
  local paidUnits=if not batch and luck>0 and randomPet:NextInteger(1,1000)<=luck*10 then units*2 else units
  local payout=shop.saleValue(cash.times(oreCatalog.byKey[entry.name].price,paidUnits),pl)
  local balance=cash.add(d.Coins,payout)
  if not cash.valid(balance) then return false end
  entry.collected=true
  local gems=not batch and (oreGems[entry.name] or 0)*units or 0
  if gems>0 and not api.ChangeCurrency(pl,"Gems",gems) then
   entry.collected=false
   return false
  end
  entry.coinPayout=payout
  trackCoins(pl,payout)
  d.Coins=balance
  if gems>0 then
   entry.gemPayout=gems
   local owner=api.Host(pl)
   for member,state in profiles do
    if (member==owner or state.host==owner) and not state.closing and member.Parent==P then
     game.ReplicatedStorage.HUD16Action:FireClient(member,"gemMined",gems,entry.pos,entry.name)
    end
   end
  end
 else return false end
 entry.collected=true
 if not batch then sync(pl) end
 return true
end
function api.Collect(pl,entry,fromDig,fromRig)
 return collect(pl,entry,false,fromDig,fromRig)
end
function api.CollectLayer(pl,entries)
 if not api.IsMineAdmin(pl) or api.Host(pl)~=pl then return end
 local changed=false
 for _,entry in entries do
  if collect(pl,entry,true) then changed=true end
 end
 if changed then sync(pl) end
end
api.PetStats=pets
return api

-- MineHelmetV1 installed

-- HeadlampSwitchV1
