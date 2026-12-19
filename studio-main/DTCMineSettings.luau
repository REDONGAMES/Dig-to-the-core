-- Mine settings • local preferences live across HUD redraws and character resets.
local input=game:GetService("UserInputService")
local player=game.Players.LocalPlayer
local sound=game:GetService("SoundService")

local M={tab=1}
local state={Music=100,Effects=100,Ambient=100,Wallet=true,Slots=true,OwnPet=true,OtherPet=true,Aura=true,LayerShake=true,LayerLight=true,Muted=false}
local music=Instance.new("SoundGroup")
music.Name="DTCMineMusic"
music.Parent=sound
local function route(a)
 if a:IsA("Sound") and (a.Name=="DTCFlow" or a.Name=="Sunrail") then a.SoundGroup=music end
end
sound.ChildAdded:Connect(route)
for _,a in sound:GetChildren() do route(a) end
local function mix()
 for _,k in {"Music","Effects","Ambient"} do
  local gain=state.Muted and 0 or state[k]/100
  if k=="Music" then music.Volume=gain end
  sound:SetAttribute("MineGain"..k,gain)
 end
end
mix()
-- Only character companions and explicitly marked world effects. Never inventory previews.
local old=setmetatable({},{__mode="k"})
local function visible(root,on)
 local function update(a)
  local prop
  if a:IsA("BasePart") then prop="LocalTransparencyModifier"
  elseif a:IsA("Trail") or a:IsA("Beam") or a:IsA("ParticleEmitter") or a:IsA("Light") or a:IsA("BillboardGui") or a:IsA("Highlight") then prop="Enabled" end
  if not prop then return end
  if not on then
   if old[a]==nil then old[a]=a[prop] end
   a[prop]=if prop=="Enabled" then false else 1
  elseif old[a]~=nil then a[prop]=old[a];old[a]=nil end
 end
 update(root)
 for _,v in root:GetDescendants() do update(v) end
end
local function world()
 for _,p in game.Players:GetPlayers() do
  local ch=p.Character
  if ch then
   for _,a in ch:GetChildren() do
    if a.Name=="Aura" or a.Name=="MineAura" then
     if p==player then visible(a,state.Aura) end
    elseif a.Name=="Pet" or a.Name=="Pets" or a.Name=="PetFollowers" then
     visible(a,if p==player then state.OwnPet else state.OtherPet)
    end
   end
  end
 end
 for _,tag in {"DTCPet","DTCAura"} do
  for _,a in game:GetService("CollectionService"):GetTagged(tag) do
   local id=tonumber(a:GetAttribute("OwnerUserId"))
   if id and a:IsDescendantOf(workspace) then
    if tag=="DTCPet" then visible(a,if id==player.UserId then state.OwnPet else state.OtherPet)
    elseif id==player.UserId then visible(a,state.Aura) end
   end
  end
 end
end
task.spawn(function()
 while task.wait(1) do if not (state.OwnPet and state.OtherPet and state.Aura) then world() end end
end)
function M.enabled(key) return state[key] end
local drag
local function move(v)
 if not drag or not drag.track.Parent then drag=nil return end
 local bar=drag.track
 drag.set(math.clamp(math.round(100*(v.Position.X-bar.AbsolutePosition.X)/math.max(1,bar.AbsoluteSize.X)),0,100))
end
input.InputChanged:Connect(function(v)
 if drag and (v==drag.key or (drag.mouse and v.UserInputType==Enum.UserInputType.MouseMovement)) then move(v) end
end)
input.InputEnded:Connect(function(v)
 if drag and (v==drag.key or (drag.mouse and v.UserInputType==Enum.UserInputType.MouseButton1)) then drag=nil end
end)
input.WindowFocusReleased:Connect(function() drag=nil end)
function M.draw(canvas,w,h,show,btn,rect,text,dot,obj,group,emblem)
 drag=nil
 local ink,sea,blue,white="163259","008C91","207EE8","FFFFFF"
 local z=math.min(1.22,(w-16)/480,(h-16)/360)
 local a=btn(canvas,"Dialog",math.floor((w-480*z)/2),math.floor((h-360*z)/2),480,360,function()end)
 a.ZIndex=6
 obj("UIScale",a,{Scale=z})
 local function raised(p,x,y,W,H,bg,edge,r)
  rect(p,x,y+3,W,H,edge,r);local face=rect(p,x,y,W,H,bg,r)
  if W>40 then require(game.ReplicatedStorage.MineUITheme).fade(face,"FFFFFF","C6DAEB") end
 end
 local function label(p,s,x,y,W,H,size,c)
  local l=text(p,s,x,y,W,H,size,c);l.TextXAlignment=Enum.TextXAlignment.Left;return l
 end
 local skin=require(game.ReplicatedStorage:WaitForChild("MineUITheme"))
 skin.sheet(a,480,356,59,"EBB562")
 emblem(group(a,15,7,.72),"설정")
 label(a,"설정",71,5,175,49,26,white)
 require(game.ReplicatedStorage.DTCLanguageMenu).button(a)
 local close=btn(a,"CloseSettings",426,10,40,38,function()show(nil)end)
 raised(close,1,0,37,34,"FF6868","A5384D",11)
 for _,r in {-45,45} do rect(close,9,15,21,5,white,3,r) end
 for n,s in {"소리","화면 표시","지층 연출","부지 권한 관리"} do
  local b=btn(a,"Tab"..n,18+(n-1)*112,68,108,36,function()
   if n==4 then require(game.ReplicatedStorage:WaitForChild("PlotAccessMenu")).open() return end
   M.tab=n show("설정")
  end)
  local active=n==M.tab
  skin.tab(b,108,36,active)
  local caption=text(b,s,3,0,102,32,n==4 and 14 or 16,n==4 and "006C67" or active and "125E56" or "365373")
  caption.TextScaled=true
  obj("UITextSizeConstraint",caption,{MaxTextSize=n==4 and 14 or 16})
 end
 local refresh={}
 local function toggle(parent,k,x,y)
  local b=btn(parent,k,x,y,68,32,function()
   state[k]=not state[k]
   if k=="Muted" then mix() else world();show("설정");return end
   for _,f in refresh do f() end
  end)
  local bg=rect(b,0,1,68,30,sea,15)
  local knob=dot(bg,4,4,22,white)
  local t=text(bg,"",4,0,36,30,13,white)
  table.insert(refresh,function()
   local on=state[k]
   bg.BackgroundColor3=Color3.fromHex(on and "008F84" or "647990")
   knob.Position=UDim2.fromOffset(on and 42 or 4,4)
   t.Position=UDim2.fromOffset(on and 5 or 27,0);t.Text=on and "켬" or "끔"
  end)
 end
 if M.tab==1 then
  for n,item in {{"Music","배경음악","197CE6"},{"Effects","효과음","8050D7"},{"Ambient","환경음","009C91"}} do
   local k,title,c=table.unpack(item)
   local row=rect(a,18,115+(n-1)*46,444,42,white,10)
   skin.edge(row,"CAD5DE",1)
   rect(row,10,10,5,22,c,3)
   label(row,title,24,0,102,42,17,ink)
   local number=text(row,"",373,0,67,42,16,ink)
   local track=rect(row,133,16,226,10,"CCDEEF",5)
   local fill=rect(track,0,0,226,10,c,5)
   local knob=dot(track,0,-6,22,ink);dot(knob,3,3,16,white);dot(knob,7,7,8,c)
   local hit=rect(row,119,0,252,42,nil,0,0,1,"TextButton")
   hit.Name=k.."Slider";hit.Text="";hit.AutoButtonColor=false
   local function update()
    local f=state[k]/100
    fill.Size=UDim2.fromScale(f,1);fill.Visible=f>0
    fill.BackgroundColor3=Color3.fromHex(state.Muted and "8EA6BC" or c)
    knob.Position=UDim2.new(f,-11,0,-6);number.Text=state[k].."%"
   end
   table.insert(refresh,update)
   local function set(v) state[k]=v;mix();update() end
   hit.InputBegan:Connect(function(v)
    local mouse=v.UserInputType==Enum.UserInputType.MouseButton1
    if mouse or v.UserInputType==Enum.UserInputType.Touch then
     drag={key=v,mouse=mouse,track=track,set=set};move(v)
    end
   end)
   hit.Activated:Connect(function(v)
    if v and v.KeyCode==Enum.KeyCode.ButtonA then set((state[k]+10)%110) end
   end)
  end
  label(a,"전체 음소거",32,254,220,38,16,ink);toggle(a,"Muted",382,257)
 elseif M.tab==3 then
  for i,row in {{"LayerShake","진입 연출 흔들림","지층 이름과 장식에 짧은 진동을 더해요."},{"LayerLight","화면 가장자리 빛","지층 색이 화면 양쪽으로 번져요."}} do
   local y=115+(i-1)*87
   local card=rect(a,18,y,444,79,white,12)
   skin.edge(card,"CAD5DE",1)
   rect(card,12,14,5,51,i==1 and "D67B29" or "009C91",3)
   label(card,row[2],29,7,309,32,18,ink)
   label(card,row[3],29,39,326,26,14,"466381")
   toggle(card,row[1],364,23)
  end
 else
  for i,row in {{"Wallet","금화와 보석 잔액"},{"Slots","펫 장착 현황"},{"OwnPet","내 펫"},{"OtherPet","다른 플레이어의 펫"},{"Aura","내 오라"}} do
   local y=112+36*(i-1)
   rect(a,18,y,444,34,white,9)
   label(a,row[2],32,y,315,34,16,ink);toggle(a,row[1],382,y+1)
  end
 end
 for _,f in refresh do f() end
 local reset=btn(a,"ResetSettings",18,304,142,38,function()
  for k,v in state do if typeof(v)=="number" then state[k]=100 else state[k]=k~="Muted" end end
  world();mix();show("설정")
 end)
 raised(reset,0,0,142,35,"CCE2F4","9AB8D5",10);text(reset,"기본값 복원",0,0,142,35,16,ink)
 local done=btn(a,"Done",278,304,184,38,function() show(nil) end)
 raised(done,0,0,184,35,"FFD15C","C5802A",10);text(done,"완료",0,0,184,35,18,ink)
end
return M
