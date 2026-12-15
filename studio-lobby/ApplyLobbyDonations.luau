-- Apply after ApplySupportPreview.luau. Lobby only. Re-run to configure approved IDs.
assert(game.PlaceId==85006610134536 and game.GameId==10786765218)
assert(not game:GetService("RunService"):IsRunning())
local products={[10000]=3746164781,[5000]=3746164779,[1000]=3746164774,[500]=3746164773,[100]=3746164771,[50]=3746164769,[10]=3746164766,[5]=3746164748}
local client=game.StarterPlayer.StarterPlayerScripts.Aurum_client
local server=game.ServerScriptService.LobbySupportBroadcast
local remote=game.ReplicatedStorage.LobbySupportNotice
local editor=game:GetService("ScriptEditorService")
local function splice(src,first,last,insert)
 local a=assert(src:find(first,1,true),first)
 local b=assert(src:find(last,a,true),last)
 return src:sub(1,a-1)..insert..src:sub(b)
end
local ledger=server:FindFirstChild("SupportLedger") or Instance.new("ModuleScript")
ledger.Name="SupportLedger"
ledger.Source=[==[-- Receipt and total share a single atomic data store entry per donor.
return function(store, ids, receipt, studio)
 local id, amount = receipt.PurchaseId, receipt.CurrencySpent
 -- Studio mock purchases report zero Robux spent. Only accept known product IDs.
 if studio and amount==0 then amount=ids[receipt.ProductId] end
 if not ids[receipt.ProductId] or type(id)~="string" or id==""
  or typeof(amount)~="number" or amount<=0 or amount%1~=0
  or receipt.CurrencyType~=Enum.CurrencyType.Robux then return nil end
 local added=false
 local data=store:UpdateAsync("u"..receipt.PlayerId,function(old)
  local record=old or {total=0,receipts={}}
  added=record.receipts[id]==nil
  if added then
   record.receipts[id]=amount
   record.total+=amount
  end
  return record
 end)
 return data.total,added,amount
end]==]
ledger.Parent=server
editor:UpdateSourceAsync(server,function(s)
 if s:find("market.ProcessReceipt",1,true) then
  s=s:gsub("ok,total,added=pcall%(apply,store,ids,receipt%)","ok,total,added,amount=pcall(apply,store,ids,receipt,studio)")
  return (s:gsub("amount=receipt%.CurrencySpent,total","amount=amount,total"))
 end
 s=splice(s,"local nextPreview","local function validAmount","")
 s=splice(s,"-- Preview requests","local delaySeconds=2",[==[local market=game:GetService("MarketplaceService")
local apply=require(script.SupportLedger)
local ids={}
for _,price in {5,10,50,100,500,1000,5000,10000} do
 local id=remote:GetAttribute("Product"..price)
 if id then ids[id]=price end
end
local store
if studio then
 local memory={}
 store={
  GetAsync=function(_,key) return memory[key] end,
  UpdateAsync=function(_,key,fn) memory[key]=fn(memory[key]) return memory[key] end,
 }
else
 store=game:GetService("DataStoreService"):GetDataStore("LobbySupport_v1")
end
local function sync(player,total)
 if player.Parent==players then
  player:SetAttribute("Support",math.max(player:GetAttribute("Support") or 0,total))
 end
end
local function loadTotal(player)
 local delayTime=2
 while player.Parent==players do
  local ok,result=pcall(function() return store:GetAsync("u"..player.UserId) end)
  if ok then sync(player,result and result.total or 0) return end
  warn("Support load failed",result)
  task.wait(delayTime)
  delayTime=math.min(60,delayTime*2)
 end
end
market.ProcessReceipt=function(receipt)
 local retry=Enum.ProductPurchaseDecision.NotProcessedYet
 local player=players:GetPlayerByUserId(receipt.PlayerId)
 if not player then return retry end
 local name=player.DisplayName
 local ok,total,added,amount=pcall(apply,store,ids,receipt,studio)
 if not ok or not total then warn("Support receipt deferred",receipt.ProductId,total) return retry end
 sync(player,total)
 if added then
  task.defer(send,{id="paid:"..receipt.PurchaseId,userId=receipt.PlayerId,name=name,
   amount=amount,total=total,preview=studio})
 end
 return Enum.ProductPurchaseDecision.PurchaseGranted
end
players.PlayerAdded:Connect(loadTotal)
for _,player in players:GetPlayers() do task.spawn(loadTotal,player) end
if studio then return end
]==])
 s=s:gsub("data.amount,data.preview%)","data.amount,data.preview,data.total)")
 s=s:gsub("receive%(data%)%s+task.spawn","receive(data) if studio then return end\n task.spawn")
 s=s:gsub('type%(data.preview%)~="boolean"','data.preview~=studio')
 return s
end)
editor:UpdateSourceAsync(client,function(s)
 if s:find("local function promptSupport",1,true) then return s end
 s=splice(s,"supportRemote.OnClientEvent:Connect","open=function(key,refresh)",[==[local market=game:GetService("MarketplaceService")
local pending
local totalLabel
local function syncSupport()
 local value=pl:GetAttribute("Support")
 if not value then return end
 if totalLabel and totalLabel.Parent then totalLabel.Text="내 누적 후원    "..value.." R$" end
 if value<=award then return end
 award=value
 local tier=supportTier(value)
 if tier.title then grant(tier.title) end
 showSupport(tier)
end
pl:GetAttributeChangedSignal("Support"):Connect(syncSupport)
task.defer(syncSupport)
supportRemote.OnClientEvent:Connect(function(userId,name,amount,preview,total)
 if userId~=pl.UserId and type(total)=="number" then showSupport(supportTier(total)) end
 announceSupport(userId,name,amount,preview)
end)
market.PromptProductPurchaseFinished:Connect(function(uid,id)
 if uid==pl.UserId and pending==id then pending=nil end
end)
local function promptSupport(price)
 if pending then return end
 local id=supportRemote:GetAttribute("Product"..price)
 if not id then toast("후원 상품을 준비 중입니다") return end
 pending=id
 local ok=pcall(function()
  local info=market:GetProductInfoAsync(id,Enum.InfoType.Product)
  assert(info.IsForSale and info.PriceInRobux==price)
  market:PromptProductPurchase(pl,id)
 end)
 if ok then close() else pending=nil toast("상품 가격 또는 판매 상태를 확인할 수 없어요") end
end
]==])
 s=splice(s,"  row('후원 연출 미리보기"," elseif key=='Shop' or key=='Inventory'",[==[  local ready=supportRemote:GetAttribute("Product5")~=nil
  local studio=game:GetService("RunService"):IsStudio()
  row(not ready and "후원 상품 준비 중" or studio and "Studio 테스트  ·  실제 결제 없음" or "후원 금액을 선택해 주세요",76,gold)
  for i,q in {5,10,50,100,500,1000,5000,10000} do
   local enabled=supportRemote:GetAttribute("Product"..q)~=nil
   local b=button(frame,q..' R$',24+(i-1)%2*199,119+math.floor((i-1)/2)*48,189,40,function()
    if enabled then promptSupport(q) end
   end,enabled and teal or ink)
   b.Interactable=enabled
   if not enabled then b.TextColor3=light end
  end
  totalLabel=row("내 누적 후원 불러오는 중",313,gold,15)
  syncSupport()
  row(studio and "테스트 기록은 저장되지 않아요" or "일회성 후원  ·  게임 재화 지급 없음",347,light,13)
]==])
 return s
end)
local count=0
for price,id in products do
 assert(id>0 and (remote:GetAttribute("Product"..price) or id)==id)
 remote:SetAttribute("Product"..price,id)
 count+=1
end
game:GetService("ChangeHistoryService"):SetWaypoint("Connect lobby donation receipts")
return {products=count,server=#server.Source,client=#client.Source}
