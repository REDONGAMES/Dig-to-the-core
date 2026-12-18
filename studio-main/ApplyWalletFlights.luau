-- Apply to the mine in Edit after installing FirstHUD, ShopFront and DepositLayout.
assert(game.PlaceId==101836088541822 and not game.RunService:IsRunning())
local hud=game.StarterPlayer.StarterPlayerScripts.FirstHUD
local shop=hud.ShopFront
local deposits=game.ServerScriptService.DigServer.DepositLayout
local updates={}
local function edit(target,before,after,untilMarker)
 local src=updates[target] or target.Source
 if src:find(after,1,true) then return end
 local i,j=src:find(before,1,true)
 assert(i,target.Name.." missing "..before)
 if untilMarker then j=assert(src:find(untilMarker,j+1,true))-1 end
 updates[target]=src:sub(1,i-1)..after..src:sub(j+1)
end
edit(shop,"function api.payout(wallet,coin,amount,start,finish,origin)",[====[-- WalletFlightsV1
local function flight(wallet,gem,amount,origin)
 if not wallet.Visible or not wallet.Parent.Enabled then return end
 local pane=gem and wallet.Shared or wallet.Personal
 local icon=gem and pane.SharedGem or pane.Coin
 local screen=wallet.Parent.AbsoluteSize
 local size=math.clamp(icon.AbsoluteSize.X*.78,22,44)
 local tint=C(gem and "D7A4FF" or "FFD34D")
 local function center() return icon.AbsolutePosition+icon.AbsoluteSize*.5 end
 if typeof(origin)=="Vector3" then
  local view=workspace.CurrentCamera
  local point,visible=view:WorldToViewportPoint(origin)
  origin=visible and Vector2.new(point.X,point.Y) or nil
 end
 origin=origin or screen*Vector2.new(.5,.62)
 local playerGui=wallet.Parent.Parent
 local layer=new("ScreenGui",playerGui,{Name=gem and "GemFlight" or "CoinFlight",
  ResetOnSpawn=true,DisplayOrder=wallet.Parent.DisplayOrder+10,ScreenInsets=Enum.ScreenInsets.None,
  ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
 game.Debris:AddItem(layer,2.3)
 local function sprite(z)
  return new("ImageLabel",layer,{Name=icon.Name,AnchorPoint=Vector2.one*.5,BackgroundTransparency=1,
   Image=icon.Image,ScaleType=Enum.ScaleType.Fit,ZIndex=z})
 end
 local count=gem and math.min(amount,5) or 7
 local chips={}
 for i=1,count do
  local a=sprite(2)
  a.Visible=false
  local f=i-(count+1)*.5
  local spread=Vector2.new(f*size*.75,-size*(1.2+(.65*(i%3))))
  local mid=origin:Lerp(center(),.5)+Vector2.new(f*size*1.45,-math.min(112,screen.Y*.18))
  chips[i]={a=a,spread=spread,mid=mid,delay=(i-1)*.044}
 end
 local pulse=sprite(3)
 pulse.Visible=false
 local label=new("TextLabel",layer,{Name="Gain",Text="+"..cash.format(amount),TextColor3=tint,
  Font=Enum.Font.BuilderSansExtraBold,TextSize=math.floor(size*.43+9),TextStrokeColor3=C("211831"),
  TextStrokeTransparency=.12,BackgroundTransparency=1,AnchorPoint=Vector2.one*.5,
  Size=U(150,36),Visible=false,ZIndex=4})
 local sparkle={}
 for i=1,6 do
  local a=new("Frame",layer,{BackgroundColor3=tint,BorderSizePixel=0,AnchorPoint=Vector2.one*.5,
   Rotation=i*60,Size=U(3,9),Visible=false})
  new("UICorner",a,{CornerRadius=UDim.new(1,0)})
  sparkle[i]=a
 end
 local elapsed=0
 local conn
 local function stop()
  if conn then conn:Disconnect() conn=nil end
 end
 layer.Destroying:Once(stop)
 conn=RS.RenderStepped:Connect(function(dt)
  if not icon:IsDescendantOf(playerGui) or not wallet.Visible or not wallet.Parent.Enabled then
   stop() layer:Destroy() return
  end
  elapsed+=dt
  local dest=center()
  for i,chip in chips do
   local a=chip.a
   local t=elapsed-chip.delay
   a.Visible=t>=0 and t<.65
   if a.Visible then
    local burst=1-(1-math.clamp(t/.17,0,1))^3
    local u=math.clamp((t-.17)/.48,0,1)^1.5
    local first=origin+chip.spread*burst
    local pt=first:Lerp(chip.mid,u):Lerp(chip.mid:Lerp(dest,u),u)
    local d=size*(.4+.6*burst)*(1-.4*u)
    a.Size=U(d,d) a.Position=U(pt.X,pt.Y)
    a.Rotation=math.sin(t*9+i)*16
   end
  end
  local age=elapsed-.65
  if age<0 then return end
  local last=age-(count-1)*.044
  if last>=.94 then stop() layer:Destroy() return end
  local r=math.clamp(age/.39,0,1)
  local d=icon.AbsoluteSize.X*(1+.32*math.sin(math.pi*r))
  pulse.Visible=r<1 pulse.Position=U(dest.X,dest.Y) pulse.Size=U(d,d)
  for i,a in sparkle do
   local theta=math.rad(i*60)
   local pt=dest+Vector2.new(math.sin(theta),-math.cos(theta))*size*(.4+.65*r)
   a.Visible=r<1 a.Position=U(pt.X,pt.Y) a.BackgroundTransparency=r*r
  end
  label.Visible=true
  local fade=math.clamp((last-.48)/.46,0,1)
  label.Position=U(math.clamp(dest.X+size,75,math.max(75,layer.AbsoluteSize.X-75)),dest.Y+size+22-16*r-10*fade)
  label.TextTransparency=fade label.TextStrokeTransparency=.12+.88*fade
 end)
end

local pendingGems
function api.gemFlight(wallet,amount,position)
 if pendingGems then pendingGems.amount+=amount return end
 pendingGems={amount=amount}
 task.delay(.12,function()
  local total=pendingGems.amount
  pendingGems=nil
  if wallet.Parent then flight(wallet,true,total,position) end
 end)
end
function api.payout(wallet,coin,amount,start,finish,origin)
 if not wallet or not wallet.Visible then return end
 flight(wallet,false,amount,origin)
 local balance=wallet.Personal.Balance
 ]====],"if not start or not cash.less(start,finish)")
edit(deposits,'if e.name=="SharedGem" then game.ReplicatedStorage.HUD16Action:FireClient(player,"공동 보석 +1") end',
 'if e.name=="SharedGem" and not e.previouslyGranted then game.ReplicatedStorage.HUD16Action:FireClient(player,"gemMined",1,e.pos) end')
edit(deposits,'if gems>0 then game.ReplicatedStorage.HUD16Action:FireClient(player,"공동 보석 +"..gems) end',
 'if gems>0 then game.ReplicatedStorage.HUD16Action:FireClient(player,"gemMined",gems) end')
edit(hud,"remote.OnClientEvent:Connect(function(msg,value)",[==[remote.OnClientEvent:Connect(function(msg,value,position)
 if msg=="gemMined" then
  if walletRow.Visible and upper.Enabled then
   front.module.gemFlight(walletRow,value,position)
   return
  end
  msg="공동 보석 +"..value
 end]==])
edit(hud,'req.origin=button and button.AbsolutePosition+button.AbsoluteSize*.5 or ui.AbsoluteSize*.5',
 'req.origin=button and button.AbsolutePosition+button.AbsoluteSize*.5+gs:GetGuiInset() or upper.AbsoluteSize*.5')
edit(hud,'if req and req.op=="sellAll" then',[==[if not req or req.op~="sellAll" then
   front.module.payout(walletRow,imageIds.Coin,value)
  else]==])
for _,src in updates do assert(loadstring(src)) end
local changed=0
for target,src in updates do target.Source=src changed+=1 end
return changed
