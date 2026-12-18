-- Run in the mine in Studio Edit after FirstHUD, DepositLayout and ApplyWalletFlights.
assert(not game.RunService:IsRunning() and game.PlaceId==101836088541822)
local hud=game.StarterPlayer.StarterPlayerScripts.FirstHUD
local layout=game.ServerScriptService.DigServer.DepositLayout
local updates={}
local function edit(target,old,new)
 local s=updates[target] or target.Source
 if s:find(new,1,true) then return end
 local i,j=s:find(old,1,true)
 assert(i,target.Name.." missing "..old)
 updates[target]=s:sub(1,i-1)..new..s:sub(j+1)
end
edit(layout,"local function award(m,e,index,player,fromDig,sell)",[==[
-- Only confirmed inventory awards are eligible. Limit the cosmetic payload per frame.
local pendingOre={}
local function notifyOre(player,e)
 if not catalog.byKey[e.name] then return end
 local batch=pendingOre[player]
 if not batch then
  batch={total=0,items={}}
  pendingOre[player]=batch
  task.defer(function()
   pendingOre[player]=nil
   if player.Parent==game.Players then
    game.ReplicatedStorage.HUD16Action:FireClient(player,"oresMined",batch)
   end
  end)
 end
 batch.total+=e.units or 1
 if #batch.items<6 then table.insert(batch.items,{key=e.name,pos=e.pos}) end
end

local function award(m,e,index,player,fromDig,sell)]==])
edit(layout,[=[elseif not hud.Collect(player,e,fromDig) then
        return
    end]=],[=[elseif not hud.Collect(player,e,fromDig) then
        return
    else
        notifyOre(player,e)
    end]=])
edit(layout,[=[if e.name=="SharedGem" then gems+=1 end]=],[=[if e.name=="SharedGem" then gems+=1 else notifyOre(player,e) end]=])
edit(hud,"pouch(group(bag,0,1,1.2),tier)",[=[local bagIcon=group(bag,0,1,1.2)
 bagIcon.Name="BagIcon"
 bagIcon.AnchorPoint=Vector2.one*.5
 bagIcon.Position=off(38.4,39.4)
 pouch(bagIcon,tier)]=])
edit(hud,"local hydrated=false",[==[
-- Keep flights independent of the canvas, which is rebuilt on each HUD update.
do
 local active,pending
 local function target()
  local bag=canvas and canvas:FindFirstChild("Bag")
  return bag and bag.Visible and bag:FindFirstChild("BagIcon")
 end
 local function play(batch)
  if not ui.Enabled or not target() then return end
  local layer=rect(ui,0,0,1,1)
  layer.Name="OreFlight" layer.ZIndex=86 layer.Size=UDim2.fromScale(1,1)
  local size=math.clamp(ui.AbsoluteSize.Y*.067,30,55)
  local camera=workspace.CurrentCamera
  local items={}
  for i,item in batch.items do
   local ore=catalog.byKey[item.key]
   if not ore then continue end
   local start=ui.AbsoluteSize*Vector2.new(.5,.55)
   if camera and typeof(item.pos)=="Vector3" then
    local p,visible=camera:WorldToScreenPoint(item.pos)
    if visible then start=Vector2.new(p.X,p.Y) end
   end
   local image=mineralIcon(layer,ore)
   image.AnchorPoint=Vector2.one*.5
   image.Visible=false
   local side=i%2==0 and -1 or 1
   table.insert(items,{icon=image,start=start,offset=Vector2.new(side*(18+i*8),-size*(1+i%3*.32))})
  end
  if #items==0 then layer:Destroy() return end
  local gain=text(layer,"+"..batch.total,0,0,100,32,21,"FFE08B")
  gain.Name="OreGain" gain.AnchorPoint=Vector2.one*.5 gain.Visible=false
  gain.Font=Enum.Font.BuilderSansExtraBold
  gain.TextStrokeColor3=color("17243F")
  local elapsed=0
  local conn
  local function stop()
   if conn then conn:Disconnect() conn=nil end
   local bag=target()
   local scale=bag and bag:FindFirstChildOfClass("UIScale")
   if scale then scale.Scale=1.2 end
   active=nil
  end
  active=layer
  layer.Destroying:Once(stop)
  game.Debris:AddItem(layer,2)
  conn=game:GetService("RunService").RenderStepped:Connect(function(dt)
   elapsed+=dt
   local bag=target()
   if not bag or not ui.Enabled then layer:Destroy() return end
   local dest=bag.AbsolutePosition+bag.AbsoluteSize*.5-layer.AbsolutePosition
   for i,item in items do
    local t=elapsed-(i-1)*.042
    local icon=item.icon
    icon.Visible=t>=0 and t<.62
    if icon.Visible then
     local burst=1-(1-math.clamp(t/.16,0,1))^3
     local u=math.clamp((t-.16)/.46,0,1)^1.6
     local a=item.start+item.offset*burst
     local mid=item.start:Lerp(dest,.5)+item.offset*1.6
     local pt=a:Lerp(mid,u):Lerp(mid:Lerp(dest,u),u)
     local d=size*(.38+.62*burst)*(1-.62*u)
     icon.Position=off(pt.X,pt.Y) icon.Size=off(d,d)
     icon.Rotation=22*math.sin(t*8+i)
    end
   end
   local age=elapsed-.62
   if age<0 then return end
   local scale=bag:FindFirstChildOfClass("UIScale")
   if scale then scale.Scale=1.2+.24*math.sin(math.pi*math.min(1,age/.29)) end
   local fade=math.clamp((age-.38)/.32,0,1)
   gain.Visible=true
   gain.Position=off(dest.X,dest.Y-bag.AbsoluteSize.Y*.5-10-20*age)
   gain.TextTransparency=fade gain.TextStrokeTransparency=.1+.9*fade
   if age>=.7 then layer:Destroy() end
  end)
 end
 function front.oreFlight(batch)
  if pending then
   pending.total+=batch.total
   for _,v in batch.items do
    if #pending.items>=6 then break end
    table.insert(pending.items,v)
   end
   return
  end
  pending=batch
  task.spawn(function()
   do
    task.wait(.08)
    while active do task.wait(.05) end
    local nextBatch=pending
    pending=nil
    play(nextBatch)
   end
  end)
 end
end
local hydrated=false]==])
edit(hud,'if msg=="gemMined" then',[=[if msg=="oresMined" then
  front.oreFlight(value)
  return
 end
 if msg=="gemMined" then]=])
for _,src in updates do assert(loadstring(src)) end
local count=0
for target,src in updates do target.Source=src count+=1 end
return count
