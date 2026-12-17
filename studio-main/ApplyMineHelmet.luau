-- Run after ApplyMineHUD, ShopFront and ApplyMineDayNight in main Studio Edit.
assert(game.PlaceId==101836088541822 and not game.RunService:IsRunning())
local scripts=game.StarterPlayer.StarterPlayerScripts
local hud=scripts.FirstHUD
local catalog=game.ReplicatedStorage.ToolCatalog
local day=scripts.MineDayNight
local front=hud.ShopFront
local data=game.ServerScriptService.HUDData
local service=game.ServerScriptService.HUDService
local marker="-- MineHelmetV1 installed"
local pending={}
local function replace(obj,old,new)
 if obj.Source:find(marker,1,true) then return end
 local s=pending[obj] or obj.Source
 local i,j=s:find(old,1,true)
 assert(i,obj.Name.." missing "..old)
 assert(not s:find(old,j+1,true),obj.Name.." ambiguous "..old)
 pending[obj]=s:sub(1,i-1)..new..s:sub(j+1)
end
replace(catalog,[===[shop.speedPrices=]===],[===[-- MineHelmetV1. Set BatteryPassId on ToolCatalog only after pass approval.
shop.lampSeconds={180,300,480,720,960,1200}
shop.lampPrices={2500,50000,5000000,500000000,50000000000}
shop.lampChargeSeconds=30
shop.batteryPass=tonumber(script:GetAttribute("BatteryPassId")) or 0
shop.speedPrices=]===])
replace(data,[===[local function sync(pl)]===],[===[local function lampState(s)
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
 elseif not s.batteryPass then
  d.LampSeconds=math.max(0,d.LampSeconds-dt)
 end
 local percent=math.ceil(d.LampSeconds*100/cap)
 if pl:GetAttribute("LampPercent")~=percent then pl:SetAttribute("LampPercent",percent) end
 if pl:GetAttribute("LampTier")~=rank then pl:SetAttribute("LampTier",rank) end
end
local function sync(pl)]===])
replace(data,[===[ pl:SetAttribute("MiningFocusTier",d.FocusTier or 0)]===],[===[ api.TickLamp(pl,0,0)
 pl:SetAttribute("MiningFocusTier",d.FocusTier or 0)]===])
replace(data,[===[function api.save(pl,release)]===],[===[-- Entitlement never enters a save or a client request.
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
function api.save(pl,release)]===])
replace(data,[===[function api.ToolAction(pl,op,id,expected)]===],[===[function api.ToolAction(pl,op,id,expected)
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
 end]===])
replace(service,[===[or op=="focusUpgrade" then]===],[===[or op=="focusUpgrade" or op=="lampUpgrade" then]===])
replace(service,[===[     local d=measure(pl)]===],[===[     local d=measure(pl)
     api.TickLamp(pl,d,step)]===])
replace(service,[===[ api.load(pl)
end
Players.PlayerAdded]===],[===[ api.load(pl)
 task.spawn(api.CheckBatteryPass,pl)
end
local batteryPass=require(game.ReplicatedStorage.ToolCatalog).batteryPass
if batteryPass>0 then
 game:GetService("MarketplaceService").PromptGamePassPurchaseFinished:Connect(function(p,id,success)
  if success and id==batteryPass then api.CheckBatteryPass(p) end
 end)
 task.spawn(function()
  while task.wait(120) do
   for _,pl in Players:GetPlayers() do task.spawn(api.CheckBatteryPass,pl) end
  end
 end)
end
Players.PlayerAdded]===])
replace(front,[===[if not sale and d.tab==1 then H+=136 end]===],[===[if not sale and d.tab==1 then H+=204 end]===])
replace(front,[===[  box(a,18,y-136,W-36,62,"EAE6FF",7)]===],[===[  do
   local player=game.Players.LocalPlayer
   local rank=player:GetAttribute("LampTier") or 1
   local fee=shop.lampPrices[rank]
   local width=tall and 191 or 261
   local owned=player:GetAttribute("InfiniteBattery")
   local x=W-26-width
   box(a,18,y-204,W-36,62,"FFF2CC",7)
   label(a,"광산모자  Lv."..rank,32,y-201,x-42,27,17,ink,true)
   local duration=shop.lampSeconds[rank]/60 .."분"..(fee and " → "..shop.lampSeconds[rank+1]/60 .."분" or "")
   label(a,owned and "무제한 배터리" or duration.." · 지상 충전",32,y-175,x-42,25,15,"925312",true)
   if owned then maxed(a,W-166,y-192,135,"무제한")
   else
    local available=shop.batteryPass>0
    local span=available and width-69 or width
    if fee then buy("UpgradeLamp",x,y-199,span,51,"강화",fee,"up",function() d.send("lampUpgrade",player.UserId,rank) end)
    else maxed(a,x,y-192,span,"MAX") end
    if available then
     local b=push(a,"InfiniteBattery",x+span+4,y-199,65,51,"97F0CC","1C9168",function()
      game:GetService("MarketplaceService"):PromptGamePassPurchase(player,shop.batteryPass)
     end)
     label(b,"∞ R$",0,0,65,44,17,ink)
    end
   end
  end
  box(a,18,y-136,W-36,62,"EAE6FF",7)]===])
replace(hud,[===[ barLength=height-62]===],[===[ barLength=height-94]===])
replace(hud,[===[ obj("UIScale",p,{Scale=size});p.Name="Vitals"]===],[===[ obj("UIScale",p,{Scale=size});p.Name="Vitals"
 do
  local plate=rect(p,0,height-29,92,27,DARK,8)
  local shell=rect(plate,6,7,19,13,"FFE29A",3)
  rect(plate,25,11,2,5,"FFE29A",1)
  rect(shell,2,2,15,9,DARK,2)
  local fill=rect(shell,3,3,13,7,"FFCC46",2)
  local count=text(plate,"",29,1,61,25,14,"FFE29A")
  local function refresh()
   local pct=me:GetAttribute("LampPercent") or 100
   local infinite=me:GetAttribute("InfiniteBattery")
   local charging=(me:GetAttribute("DTCDepth") or 0)==0 and pct<100
   local tone=infinite and "84ECFF" or charging and "75F3BC" or pct<=15 and "FF7868" or "FFE29A"
   fill.Size=off(math.ceil(13*(infinite and 100 or pct)/100),7)
   fill.BackgroundColor3=color(tone)
   count.TextColor3=color(tone)
   count.Text=infinite and "∞" or (charging and "+" or "")..pct.."%"
  end
  refresh()
  for _,attr in {"LampPercent","InfiniteBattery","DTCDepth"} do
   local c=me:GetAttributeChangedSignal(attr):Connect(refresh)
   plate.Destroying:Once(function() c:Disconnect() end)
  end
 end]===])
replace(service,[===[local function measure(pl)]===],[===[local function fitHelmet(ch)
 local head=ch:FindFirstChild("Head")
 if not head or ch:FindFirstChild("MineHelmet") then return end
 local model=Instance.new("Model")
 model.Name="MineHelmet"
 local scale=math.clamp(head.Size.Y,.8,1.45)
 local function piece(name,shape,x,y,z,dy,dz,hex,rotate)
  local part=Instance.new("Part")
  part.Name=name
  part.Shape=shape
  part.Size=Vector3.new(x,y,z)*scale
  part.Color=Color3.fromHex(hex)
  part.Material=Enum.Material.SmoothPlastic
  part.CanCollide=false part.CanTouch=false part.CanQuery=false
  part.Massless=true part.CastShadow=false
  part.CFrame=head.CFrame*CFrame.new(0,dy*scale,dz*scale)*(rotate or CFrame.identity)
  local joint=Instance.new("WeldConstraint")
  joint.Part0=head joint.Part1=part joint.Parent=part
  part.Parent=model
  return part
 end
 local cyl=Enum.PartType.Cylinder
 local vertical=CFrame.Angles(0,0,math.pi/2)
 local forward=CFrame.Angles(0,math.pi/2,0)
 piece("Shell",Enum.PartType.Ball,1.42,1.07,1.44,.38,0,"FFAA24")
 piece("Brim",cyl,.1,1.62,1.62,.28,-.08,"FFBC37",vertical)
 piece("Strap",cyl,.16,1.46,1.46,.43,0,"253344",vertical)
 piece("Ridge",Enum.PartType.Ball,.23,1.14,1.44,.4,0,"FFCA48")
 piece("Housing",cyl,.24,.45,.45,.51,-.71,"243347",forward)
 piece("Ring",cyl,.07,.39,.39,.51,-.85,"A7B8C2",forward)
 piece("Lens",cyl,.04,.31,.31,.51,-.9,"FFF0C8",forward)
 model.Parent=ch
end
local function measure(pl)]===])
replace(service,[===[     api.TickLamp(pl,d,step)]===],[===[     api.TickLamp(pl,d,step)
     fitHelmet(s.char)]===])
replace(day,[===[local function update(now)]===],[===[local miner=game.Players.LocalPlayer
local surfaceAmbient=Lighting.Ambient
local cave=0
local function update(now)]===])
replace(day,[===[    Lighting.ColorShift_Top = daySun]===],[===[    local depth=miner:GetAttribute("Site") and miner:GetAttribute("DTCDepth") or 0
    cave+=(smooth(1,24,depth)-cave)*.18
    if cave<.001 then cave=0 end
    Lighting.Ambient=surfaceAmbient:Lerp(Color3.fromRGB(14,16,24),cave)
    Lighting.OutdoorAmbient=Lighting.OutdoorAmbient:Lerp(Color3.fromRGB(20,23,34),cave)
    Lighting.Brightness*=1-.96*cave
    Lighting.ColorShift_Top = daySun]===])
local beam=scripts:FindFirstChild("MineHelmetLight") or Instance.new("LocalScript")
beam.Name="MineHelmetLight"
pending[beam]=[===[-- One local cone follows the player's aim. Other helmets show a lit lens.
local players=game:GetService("Players")
local me=players.LocalPlayer
local function helmet(p)
 local ch=p.Character
 local model=ch and ch:FindFirstChild("MineHelmet")
 local lens=model and model:FindFirstChild("Lens")
 if not lens then return end
 local hum=ch:FindFirstChildOfClass("Humanoid")
 local on=hum and hum.Health>0 and p:GetAttribute("Site")~=nil and (p:GetAttribute("DTCDepth") or 0)>0
  and (p:GetAttribute("InfiniteBattery") or (p:GetAttribute("LampPercent") or 0)>0)
 local material=on and Enum.Material.Neon or Enum.Material.SmoothPlastic
 if lens.Material~=material then lens.Material=material end
 if p~=me then return end
 local aim=lens:FindFirstChild("LampAim")
 if not aim then
  aim=Instance.new("Attachment")
  aim.Name="LampAim"
  local light=Instance.new("SpotLight")
  light.Name="Beam"
  light.Color=Color3.fromRGB(255,233,187)
  light.Angle=104 light.Range=38 light.Brightness=3.4
  light.Shadows=true light.Face=Enum.NormalId.Front
  light.Parent=aim
  aim.Parent=lens
 end
 aim.Beam.Enabled=on==true
 if on and workspace.CurrentCamera then
  local dir=workspace.CurrentCamera.CFrame.LookVector
  aim.CFrame=lens.CFrame.Rotation:Inverse()*CFrame.lookAlong(Vector3.zero,dir)
 end
end
local elapsed=0
game:GetService("RunService").RenderStepped:Connect(function(dt)
 helmet(me)
 elapsed+=dt
 if elapsed<.25 then return end
 elapsed=0
 for _,p in players:GetPlayers() do if p~=me then helmet(p) end end
end)]===]
for obj,s in pending do
 if loadstring then local f,err=loadstring(s) assert(f,obj.Name.." "..tostring(err)) end
end
for obj,s in pending do obj.Source=s.."\n"..marker.."\n" end
beam.Parent=scripts
