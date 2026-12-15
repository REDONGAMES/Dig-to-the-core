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
 {min=10000, title="LEGEND", count=12, height=5.5, kinds=3, tint="D9A5FF"},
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
 local token=mk("Frame",gui,{Name="Token",BackgroundTransparency=1,Size=scale(1,1)})
 for _,item in {{.74,"10432F"},{.65,"50F99B"},{.5,"00BA6C"},{.22,"10432F"}} do
  local size=item[1]
  mk("Frame",token,{AnchorPoint=half,Position=scale(.5,.5),Size=scale(size,size),BorderSizePixel=0,BackgroundColor3=hex(item[2])})
 end
 return token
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
 local glow=mk("BillboardGui",source,{Name="Halo",Size=scale(10,9),LightInfluence=0,MaxDistance=160})
 local halo=mk("ImageLabel",glow,{BackgroundTransparency=1,Size=scale(1,1),
  Image="rbxasset://textures/glow.png",ImageColor3=hue,ImageTransparency=.64})
 local key=NumberSequenceKeypoint.new
 local stars=mk("ParticleEmitter",source,{Name="CrownSparkles",Texture="rbxasset://textures/particles/sparkles_main.dds",
  Color=ColorSequence.new(hue,hex("FFFCE7")),Rate=4+tier.count*.65,
  Lifetime=NumberRange.new(1.15,1.85),Speed=NumberRange.new(1.1,2.3),
  SpreadAngle=Vector2.new(24,24),LightInfluence=0,LightEmission=.76,Brightness=2,
  RotSpeed=NumberRange.new(-35,35),Rotation=NumberRange.new(-30,30),
  Size=NumberSequence.new({key(0,0),key(.25,.85),key(.52,.2),key(.71,.55),key(1,0)}),
  Transparency=NumberSequence.new({key(0,1),key(.25,.06),key(.7,.18),key(1,1)})})
 stars:Emit(5)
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
  if stars.Enabled~=visible then stars.Enabled=visible end
  if not visible then return end
  clock+=dt
  halo.ImageTransparency=.62+.085*math.cos(clock*2.6)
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
local function demoGive(q)
 if not q or q<1 or q>1000000 or q%1~=0 then toast('1~1,000,000 사이의 정수를 입력해 주세요');return end
 award+=q
 local tier=supportTier(award)
 if tier.title then grant(tier.title) end
 close()
 showSupport(tier)
 toast('미리보기  ·  +'..q..' R$  ·  누적 '..award..' R$  ·  '..(tier.title or '기본'))
end
]==]
editor:UpdateSourceAsync(client,function(s)
 local a=assert(s:find("local supportTiers =",1,true) or s:find("local function burst()",1,true))
 local b=assert(s:find("open=function(key,refresh)",a,true))
 assert(s:find("local function demoGive(q)",a,true)<b)
 return s:sub(1,a-1)..replacement..s:sub(b)
end)
game:GetService("ChangeHistoryService"):SetWaypoint("Loop subtle fountain rewards by personal support tier")