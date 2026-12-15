-- Run in lobby Edit after installing RoyalFountain. No purchase or currency grant.
assert(game.PlaceId==85006610134536 and game.GameId==10786765218)
assert(not game:GetService("RunService"):IsRunning())
local client=game.StarterPlayer.StarterPlayerScripts.Aurum_client
local editor=game:GetService("ScriptEditorService")
local replacement=[==[local supportTiers = {
 {min=1, count=3, height=2.5, kinds=1, tint="FFD983"},
 {min=10, title="SUPPORTER", count=4, height=3, kinds=1, tint="FFC958"},
 {min=100, title="BRONZE", count=5, height=3.5, kinds=2, tint="FFAE73"},
 {min=500, title="SILVER", count=6, height=4, kinds=2, tint="A6E9FF"},
 {min=1000, title="GOLD", count=8, height=4.5, kinds=3, tint="FFD24A"},
 {min=5000, title="DIAMOND", count=10, height=5, kinds=3, tint="66FFF6"},
 {min=10000, title="LEGEND", count=12, height=5.5, kinds=3, tint="BD76FF"},
}
local function supportTier(total)
 for i=#supportTiers,1,-1 do
  if total>=supportTiers[i].min then return supportTiers[i] end
 end
end
local function supportGlyph(parent,kind)
 local gui=mk("BillboardGui",parent,{Name="Reward",Size=scale(1,1),AlwaysOnTop=false,LightInfluence=0,MaxDistance=160})
 if kind<3 then
  local glyph=icon(gui,kind,dim(0,0),48)
  glyph.Size=scale(1,1)
  return glyph
 end
 -- Built-in Robux glyph, kept white against the colored fountain.
 return mk("TextLabel",gui,{Name="Robux",BackgroundTransparency=1,Size=scale(1,1),
  Font=Enum.Font.GothamBold,Text=utf8.char(0xE002),TextScaled=true,
  TextColor3=Color3.new(1,1,1),TextStrokeColor3=hex("263453"),TextStrokeTransparency=.68})
end
-- One local loop per player. Reuse the icons for the entire tier.
local activeSupport
local function showSupport(tier)
 if activeSupport and activeSupport.tier==tier then
  activeSupport.stars:Emit(4)
  return
 end
 local fountain=world:FindFirstChild("RoyalFountain")
 local crown=fountain and fountain:FindFirstChild("Crown")
 if not crown then return end
 if activeSupport then
  activeSupport.connection:Disconnect()
  activeSupport.folder:Destroy()
 end
 local folder=mk("Folder",fountain,{Name="SupportPreview"})
 local center=crown:GetPivot().Position
 local start=center+V(0,1.15,0)
 local function anchor(name,position)
  local p=marker(position)
  p.Name=name
  p.Parent=folder
  p.CastShadow=false
  return p
 end
 local hue=hex(tier.tint)
 local source=anchor("CrownAura",center)
 source.Size=V(6,2.6,6)
 local glow=mk("BillboardGui",source,{Name="Halo",Size=scale(13,12),LightInfluence=0,MaxDistance=160})
 local halo=mk("ImageLabel",glow,{BackgroundTransparency=1,Size=scale(1,1),
  Image="rbxasset://textures/glow.png",ImageColor3=hue,ImageTransparency=.64})
 local key=NumberSequenceKeypoint.new
 local stars=mk("ParticleEmitter",source,{Name="CrownSparkles",Texture="rbxasset://textures/particles/sparkles_main.dds",
  Color=ColorSequence.new(hue,hex("FFFCE7")),Rate=7+tier.count*1.6,
  Lifetime=NumberRange.new(1.15,1.85),Speed=NumberRange.new(1.1,2.3),
  SpreadAngle=Vector2.new(24,24),LightInfluence=0,LightEmission=.76,Brightness=2,
  RotSpeed=NumberRange.new(-35,35),Rotation=NumberRange.new(-30,30),
  Size=NumberSequence.new({key(0,0),key(.25,1.16),key(.52,.2),key(.71,.55),key(1,0)}),
  Transparency=NumberSequence.new({key(0,1),key(.25,.06),key(.7,.18),key(1,1)})})
 stars:Emit(5)
 local power=math.clamp((tier.count-3)/9,0,1)
 local goldLight=hex("FFCE55")
 local ice=hex("5EF6FF")
 local colors={goldLight,hue,if tier.count>=8 then ice else hue}
 local function point(pos)
  return mk("Attachment",source,{Position=pos})
 end
 local function beam(a,b,color,width,tip,fade)
  return mk("Beam",source,{Attachment0=a,Attachment1=b,Width0=width,Width1=tip,
   Color=ColorSequence.new(color,hex("FFFCDF")),Transparency=fade,FaceCamera=true,
   LightEmission=.42,LightInfluence=0,Brightness=1.35,Segments=12})
 end
 local function radial(angle,r,y) return V(math.cos(angle)*r,y,math.sin(angle)*r) end
 local pool=fountain.Pool.Position.Y+1.21-center.Y
 local lights={}
 local shafts={}
 local doubleRing=tier.count>=8
 local function ring(radius,y,color)
  local points={}
  for i=1,8 do
   local a=i*math.pi/4
   points[i]=point(radial(a,radius,y))
   points[i].Axis=radial(a+math.pi/2,1,0)
  end
  for i,a in points do
   local arc=beam(a,points[i%8+1],color,.062,.062,NumberSequence.new(.23))
   arc.CurveSize0=radius*.2652
   arc.CurveSize1=arc.CurveSize0
  end
 end
 ring(10.45,pool+.14,hue)
 if doubleRing then ring(9.85,pool+.17,goldLight) end
 local shaftCount=6+math.floor(power*6)
 for i=1,shaftCount do
  local a=(i-.5)*2*math.pi/shaftCount
  local base=radial(a,10.15,pool+.15)
  local top=point(base+V(0,4,0))
  local fade=NumberSequence.new({key(0,.25),key(.18,.52),key(.62,.86),key(1,1)})
  local ray=beam(point(base),top,colors[i%3+1],.42+power*.5,.12,fade)
  shafts[i]={top=top,base=base,angle=a,ray=ray}
 end
 mk("Highlight",folder,{Name="CrownRim",Adornee=crown,DepthMode=Enum.HighlightDepthMode.Occluded,
  FillColor=goldLight,OutlineColor=hex("FFF4B2"),FillTransparency=.8,OutlineTransparency=.1})
 mk("PointLight",source,{Color=hue,Range=10+power*5,Brightness=.65+power,Shadows=false})
 local sparks=stars:Clone()
 sparks.Name="PoolGlints"
 local bed=anchor("SparklingWater",center+V(0,pool+.15,0))
 bed.Size=V(15,.1,15)
 sparks.Color=ColorSequence.new(goldLight,hue)
 sparks.Speed=NumberRange.new(1.8,4+power*3)
 sparks.Rate=7+power*18
 sparks.Parent=bed
 local count=if power>.7 then 6 elseif power>.25 then 4 else 2
 for i=1,count do
  local color=colors[(i-1)%3+1]
  local p=anchor("Comet",center)
  p.Size=V(.21,.21,.21)
  p.Shape=Enum.PartType.Ball
  p.Material=Enum.Material.Neon
  p.Color=color
  p.Transparency=.06
  local width=.16+.22*power
  local a=mk("Attachment",p,{Position=V(0,width/2,0)})
  local b=mk("Attachment",p,{Position=V(0,-width/2,0)})
  local tail=mk("Trail",p,{Attachment0=a,Attachment1=b,FaceCamera=true,
   Color=ColorSequence.new(hex("FFFEE9"),color),LightEmission=.57,Brightness=1.45,
   Lifetime=.72+.42*power,MinLength=.015,WidthScale=NumberSequence.new(1,0),
   Transparency=NumberSequence.new(.06,1)})
  local flash=mk("BillboardGui",p,{Size=scale(1.65,1.65),LightInfluence=0,MaxDistance=160})
  mk("ImageLabel",flash,{BackgroundTransparency=1,Size=scale(1,1),ImageColor3=color,
   Image="rbxasset://textures/particles/sparkles_main.dds"})
  lights[i]={p=p,tail=tail}
 end
 -- A rotating sunburst behind the crown, with an open center for its silhouette.
 local wheel
 if tier.count>=6 then
  local span=10+power*5
  local sun=mk("BillboardGui",source,{Name="Sunburst",Size=scale(span,span),StudsOffset=V(0,0,-1.8),
   LightInfluence=0,MaxDistance=160,AlwaysOnTop=false})
  wheel=mk("Frame",sun,{Size=scale(1,1),BackgroundTransparency=1})
  local function disk(r,color,thick)
   local circle=mk("Frame",wheel,{Size=scale(r,r),Position=scale(.5,.5),AnchorPoint=half,BackgroundTransparency=1})
   mk("UICorner",circle,{CornerRadius=UDim.new(.5,0)})
   mk("UIStroke",circle,{Color=color,Thickness=thick,Transparency=.22})
  end
  disk(.61,goldLight,1.7)
  if tier.count>=10 then disk(.66,hex("FFF2AD"),1) end
  local spokes=if tier.count>=10 then 24 else 12
  for i=1,spokes do
   local a=2*math.pi*i/spokes
   local big=i%3==0
   local length=if big then .148 else .082
   local color=if big then hex("FFF4B0") else hue
   local function loc(r) return scale(.5+math.sin(a)*r,.5-math.cos(a)*r) end
   local ray=mk("Frame",wheel,{Position=loc(.325+length/2),AnchorPoint=half,BorderSizePixel=0,
    Rotation=math.deg(a),Size=scale(big and .016 or .009,length),BackgroundColor3=color})
   mk("UIGradient",ray,{Rotation=90,Transparency=NumberSequence.new({key(0,1),key(.78,.08),key(1,.32)})})
   if big then
    local star=mk("Frame",wheel,{Position=loc(.39),Size=scale(.043,.043),Rotation=45+math.deg(a),
     BackgroundColor3=color,BorderSizePixel=0,AnchorPoint=half})
    mk("UIStroke",star,{Thickness=1.3,Color=goldLight})
    mk("ImageLabel",wheel,{Position=loc(.39),AnchorPoint=half,BackgroundTransparency=1,Size=scale(.18,.18),
     Image="rbxasset://textures/glow.png",ImageColor3=goldLight,ImageTransparency=.18})
   end
  end
 end
 local function shimmer(t)
  if wheel then wheel.Rotation=(t*11)%360 end
  for i,v in shafts do
   local wave=.5+.5*math.cos(2*t+v.angle*3)
   v.top.Position=v.base+radial(v.angle,1.15,3+(3+7*power)*wave)
   v.ray.Width0=(.42+power*.65)*(.68+.45*wave)
  end
  for i,v in lights do
   local upper=i%2==0
   local a=(if upper then t*1.6 else -t*1.22)+2*math.pi*i/count
   local y=if upper then .2+1.6*math.sin(2*a+t*.5) else -5+1.85*math.cos(2*a)
   local radius=if upper then 4.1+.5*math.sin(t+a) else 7.35+.5*math.cos(t+a)
   v.p.Position=center+radial(a,radius,y)
  end
 end
 shimmer(0)
 local items={}
 local radiusHeight=start.Y-(fountain.Pool.Position.Y+1.21)
 local rng=Random.new()
 local angle=rng:NextNumber(0,math.pi*2)
 local function launch(item)
  angle=(angle+2.39996)%(2*math.pi)
  local radius=rng:NextNumber(7.6,9.7)
  item.delta=V(math.cos(angle)*radius,0,math.sin(angle)*radius)
  item.height=tier.height*rng:NextNumber(.75,1)
  item.up=math.sqrt(item.height/12)
  item.life=item.up+math.sqrt((item.height+radiusHeight)/12)
  item.size=rng:NextNumber(.84,1.08)
 end
 for k=1,tier.count do
  local kind=(k-1)%tier.kinds+1
  local p=anchor("Currency",start)
  local glyph=supportGlyph(p,kind)
  glyph.Parent.Enabled=false
  local item={p=p,g=glyph,kind=kind}
  launch(item)
  item.t=-(k-1)*item.life/tier.count
  items[k]=item
 end
 local state={folder=folder,tier=tier,stars=stars}
 activeSupport=state
 local clock=0
 state.connection=run.Heartbeat:Connect(function(dt)
  if not folder.Parent then state.connection:Disconnect() activeSupport=nil return end
  local camera=workspace.CurrentCamera
  local visible=camera~=nil and (camera.CFrame.Position-center).Magnitude<160
  if stars.Enabled~=visible then
   stars.Enabled=visible
   sparks.Enabled=visible
   for _,v in lights do v.tail.Enabled=visible end
  end
  if not visible then return end
  clock+=dt
  shimmer(clock)
  halo.ImageTransparency=.44+.12*math.cos(clock*2.6)
  for _,item in items do
   item.t+=dt
   if item.t>=item.life then
    item.t=math.min(item.t-item.life,.05)
    launch(item)
   end
   local t=item.t
   if t<0 then continue end
   local u=t/item.life
   local s=math.min(1,u*8,(1-u)*5)*item.size
   local gui=item.g.Parent
   gui.Enabled=true
   gui.Size=scale(s,s)
   item.g.Rotation=(item.kind==3 and 14 or 0)+math.sin(u*math.pi*2)*17
   item.p.Position=start+item.delta*u+V(0,12*t*(2*item.up-t),0)
  end
 end)
end
local supportRemote=game.ReplicatedStorage:WaitForChild("LobbySupportNotice")
local announceSupport = (function()
 local card=round(panel(view,UDim2.new(.5,0,0,-80),dim(490,46),ink,.03),18,gold,1.8)
 card.Name="SupportAnnouncement"
 card.AnchorPoint=Vector2.new(.5,0)
 card.Visible=false
 card.ZIndex=20
 local portrait=round(mk("ImageLabel",card,{Name="Headshot",Size=dim(36,36),Position=dim(7,5),
  BackgroundColor3=hex("294767"),BorderSizePixel=0,
  Image="rbxthumb://type=AvatarHeadShot&id="..pl.UserId.."&w=150&h=150"}),21,gold,1.4)
 local label=text(card,"",dim(52,3),UDim2.new(1,-65,1,-6),17,white)
 label.Name="Message"
 label.TextScaled=true
 label.RichText=true
 mk("UITextSizeConstraint",label,{MaxTextSize=17,MinTextSize=10})
 local function target()
  -- Keep clear of the wallet on narrower screens.
  local width=view.AbsoluteSize.X/scaler.Scale
  return UDim2.new(.5,math.max(0,590-width/2),0,6)
 end
 view:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
  if card.Visible then card.Position=target() end
 end)
 local queue={}
 local showing=false
 local function display(userId,displayName,amount,preview)
  portrait.Image="rbxthumb://type=AvatarHeadShot&id="..userId.."&w=150&h=150"
  local name=displayName:gsub("&","&amp;"):gsub("<","&lt;"):gsub(">","&gt;")
  local prefix=preview and '<font color="#BDD9E9">[미리보기] </font>' or ''
  label.Text=prefix..'<font color="#91EDFF">'..name..'</font>님이 <font color="#FFD36C">'..amount..'로벅스</font>를 후원하였습니다!'
  local pos=target()
  card.Position=pos-UDim2.fromOffset(0,74)
  card.Visible=true
  ease(card,.32,{Position=pos})
  task.wait(5)
  ease(card,.26,{Position=pos-UDim2.fromOffset(0,74)})
  task.wait(.28)
  card.Visible=false
 end
 return function(userId,name,amount,preview)
  if preview and #queue>=3 then return end
  table.insert(queue,{userId,name,amount,preview})
  if showing then return end
  showing=true
  repeat display(table.unpack(table.remove(queue,1))) until #queue==0
  showing=false
 end
end)()
supportRemote.OnClientEvent:Connect(function(userId,name,amount,preview)
 if preview and userId==pl.UserId then return end
 announceSupport(userId,name,amount,preview)
end)
local function demoGive(q)
 if not q or q<1 or q>1000000 or q%1~=0 then toast('1~1,000,000 사이의 정수를 입력해 주세요');return end
 award+=q
 local tier=supportTier(award)
 if tier.title then grant(tier.title) end
 close()
 showSupport(tier)
 supportRemote:FireServer(q)
 task.spawn(announceSupport,pl.UserId,pl.DisplayName,q,true)
end
]==]
editor:UpdateSourceAsync(client,function(s)
 local a=assert(s:find("local supportTiers =",1,true) or s:find("local function burst()",1,true))
 local b=assert(s:find("open=function(key,refresh)",a,true))
 assert(s:find("local function demoGive(q)",a,true)<b)
 return s:sub(1,a-1)..replacement..s:sub(b)
end)
local remote=game.ReplicatedStorage:FindFirstChild("LobbySupportNotice") or Instance.new("RemoteEvent")
assert(remote:IsA("RemoteEvent"))
remote.Name="LobbySupportNotice"
remote.Parent=game.ReplicatedStorage
local server=game.ServerScriptService:FindFirstChild("LobbySupportBroadcast") or Instance.new("Script")
assert(server:IsA("Script"))
server.Name="LobbySupportBroadcast"
local confirmed=server:FindFirstChild("Confirmed") or Instance.new("BindableEvent")
confirmed.Name="Confirmed"
confirmed.Parent=server
server.Source=[==[local messaging=game:GetService("MessagingService")
local players=game:GetService("Players")
local http=game:GetService("HttpService")
local remote=game.ReplicatedStorage:WaitForChild("LobbySupportNotice")
local studio=game:GetService("RunService"):IsStudio()
local topic="AurumSupport_v1_"..game.PlaceId..(studio and "_studio" or "_live")
local seen={}
local nextPreview={}
local nextServerPreview=0
local function validAmount(q)
 return type(q)=="number" and q>=1 and q<=1000000 and q%1==0
end
local function receive(data)
 if type(data)~="table" or type(data.id)~="string" or seen[data.id]
  or type(data.userId)~="number" or type(data.name)~="string"
  or type(data.preview)~="boolean" or not validAmount(data.amount) then return end
 seen[data.id]=true
 task.delay(120,function() seen[data.id]=nil end)
 remote:FireAllClients(data.userId,data.name,data.amount,data.preview)
end
local function send(data)
 receive(data)
 task.spawn(function()
  for attempt=1,3 do
   local ok,err=pcall(messaging.PublishAsync,messaging,topic,data)
   if ok then return end
   if attempt==3 then warn("Lobby support delivery failed",err) return end
   task.wait(attempt*2)
  end
 end)
end
-- Preview requests cannot supply the sender, claim payment or affect balances.
remote.OnServerEvent:Connect(function(player,amount)
 if not validAmount(amount) then return end
 local now=os.clock()
 if now<(nextPreview[player] or 0) or now<nextServerPreview then return end
 nextPreview[player]=now+5
 nextServerPreview=now+1
 send({id=http:GenerateGUID(false),userId=player.UserId,name=player.DisplayName,amount=amount,preview=true})
end)
players.PlayerRemoving:Connect(function(player) nextPreview[player]=nil end)
-- Server-only integration point for a future validated donation receipt.
script.Confirmed.Event:Connect(function(player,amount,purchaseId)
 if typeof(player)~="Instance" or not player:IsA("Player") or not validAmount(amount)
  or type(purchaseId)~="string" or purchaseId=="" then return end
 send({id="paid:"..purchaseId,userId=player.UserId,name=player.DisplayName,amount=amount,preview=false})
end)
local delaySeconds=2
while true do
 local ok,sub=pcall(messaging.SubscribeAsync,messaging,topic,function(message)
  receive(message.Data)
 end)
 if ok then
  if studio then script:SetAttribute("Subscribed",true) end
  break
 end
 if studio then script:SetAttribute("SubscriptionError",tostring(sub):sub(1,180)) end
 task.wait(delaySeconds)
 delaySeconds=math.min(60,delaySeconds*2)
end
]==]
server.Parent=game.ServerScriptService
game:GetService("ChangeHistoryService"):SetWaypoint("Relay five-second support notices across lobby servers")