-- Run in lobby Edit after installing RoyalFountain. No purchase or currency grant.
assert(game.PlaceId==85006610134536 and game.GameId==10786765218)
assert(not game:GetService("RunService"):IsRunning())
local client=game.StarterPlayer.StarterPlayerScripts.Aurum_client
local editor=game:GetService("ScriptEditorService")
local replacement=[==[local supportTiers = {
 {min=1, count=4, height=3, kinds=1},
 {min=10, title="SUPPORTER", count=7, height=4, kinds=1},
 {min=100, title="BRONZE", count=10, height=5, kinds=2},
 {min=500, title="SILVER", count=14, height=6, kinds=2},
 {min=1000, title="GOLD", count=18, height=7, kinds=3},
 {min=5000, title="DIAMOND", count=24, height=8, kinds=3},
 {min=10000, title="LEGEND", count=30, height=9, kinds=3},
}
local function supportTier(total)
 for i=#supportTiers,1,-1 do
  if total>=supportTiers[i].min then return supportTiers[i] end
 end
end
local function supportGlyph(parent,kind)
 local gui=mk("BillboardGui",parent,{Name="Reward",Size=scale(2,2),AlwaysOnTop=false,LightInfluence=0,MaxDistance=160})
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
local pendingBursts = {}
local function burst(tier)
 local fountain=world:FindFirstChild("RoyalFountain")
 if not fountain then return end
 local crown=fountain:FindFirstChild("Crown")
 if not crown then return end
 local start=crown:GetPivot().Position+V(0,1.15,0)
 local poolY=fountain.Pool.Position.Y+1.21
 if fountain:FindFirstChild("SupportPreview") then
  table.insert(pendingBursts,tier)
  return
 end
 local batch=mk("Folder",fountain,{Name="SupportPreview"})
 local items={}
 local seed=math.random()*math.pi*2
 for k=1,tier.count do
  local kind=1+(k-1)%tier.kinds
  local p=marker(start)
  p.Parent=batch
  local glyph=supportGlyph(p,kind)
  glyph.Parent.Enabled=false
  local angle=seed+k*2.39996
  local radius=7.2+math.random()*2.6
  local target=V(start.X+math.cos(angle)*radius,poolY,start.Z+math.sin(angle)*radius)
  local height=tier.height*(.74+math.random()*.26)
  local up=math.sqrt(height/15)
  local life=up+math.sqrt((height+start.Y-poolY)/15)
  items[k]={p=p,g=glyph,kind=kind,delay=(k-1)*.067,life=life,up=up,delta=target-start}
 end
 local elapsed=0
 local conn
 conn=run.Heartbeat:Connect(function(dt)
  elapsed+=dt
  if not batch.Parent then conn:Disconnect() return end
  local alive=false
  for _,item in items do
   local t=elapsed-item.delay
   if t<item.life then alive=true end
   if t>=0 and t<item.life then
    local u=t/item.life
    local s=math.min(1,u*9,(1-u)*6)*2.1
    item.g.Parent.Enabled=true
    item.g.Parent.Size=scale(s,s)
    item.g.Rotation=(item.kind==3 and 14 or 0)+math.sin(u*6.28)*17
    item.p.Position=start+V(item.delta.X*u,15*t*(2*item.up-t),item.delta.Z*u)
   else item.g.Parent.Enabled=false end
  end
  if not alive then
   conn:Disconnect()
   batch:Destroy()
   if #pendingBursts>0 then burst(table.remove(pendingBursts,1)) end
  end
 end)
end
local function demoGive(q)
 if not q or q<1 or q>1000000 or q%1~=0 then toast('1~1,000,000 사이의 정수를 입력해 주세요');return end
 award+=q
 local tier=supportTier(award)
 if tier.title then grant(tier.title) end
 close()
 burst(tier)
 toast('미리보기  ·  +'..q..' R$  ·  누적 '..award..' R$  ·  '..(tier.title or '기본'))
end
]==]
editor:UpdateSourceAsync(client,function(s)
 local a=assert(s:find("local supportTiers =",1,true) or s:find("local function burst()",1,true))
 local b=assert(s:find("open=function(key,refresh)",a,true))
 assert(s:find("local function demoGive(q)",a,true)<b)
 return s:sub(1,a-1)..replacement..s:sub(b)
end)
game:GetService("ChangeHistoryService"):SetWaypoint("Scale donation preview by cumulative support")
