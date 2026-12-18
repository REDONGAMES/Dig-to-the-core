local players=game:GetService("Players")
local R=require(game.ReplicatedStorage:WaitForChild("CoreRebirth"))
local rainbow=ColorSequence.new({
 ColorSequenceKeypoint.new(0,Color3.fromHex("FF6389")),
 ColorSequenceKeypoint.new(.25,Color3.fromHex("FFDE70")),
 ColorSequenceKeypoint.new(.5,Color3.fromHex("61FFCE")),
 ColorSequenceKeypoint.new(.75,Color3.fromHex("70B8FF")),
 ColorSequenceKeypoint.new(1,Color3.fromHex("ED83FF"))
})
local function attach(player)
 local function refresh()
  local char=player.Character
  if not char then return end
  local head=char:WaitForChild("Head",8)
  if not head or char~=player.Character then return end
  local old=head:FindFirstChild("CoreTitle")
  if old then old:Destroy() end
  local n=R.count(player:GetAttribute("RebirthCount") or player:GetAttribute("Rebirth"))
  if n==0 then return end
  local row=R.rank(n)
  local color=Color3.fromHex(row[3])
  local anchor=Instance.new("Attachment")
  anchor.Name="CoreTitle"
  anchor.Parent=head
  local board=Instance.new("BillboardGui",anchor)
  board.Size=UDim2.fromOffset(196,32)
  board.StudsOffsetWorldSpace=Vector3.new(0,3,0)
  board.MaxDistance=75
  board.LightInfluence=0
  local t=Instance.new("TextLabel",board)
  t.Size=UDim2.fromScale(1,1)
  t.BackgroundTransparency=1
  t.Text=row[2].."  ·  "..n
  t.TextColor3=color
  t.Font=Enum.Font.GothamBlack
  t.TextSize=17
  t.TextStrokeTransparency=.15
  if n>=20 then
   local light=Instance.new("PointLight",anchor)
   light.Color=color
   light.Brightness=.75
   light.Range=6
  end
  if n>=25 then
   t.TextColor3=Color3.new(1,1,1)
   local grad=Instance.new("UIGradient",t)
   grad.Color=if n==30 then rainbow else ColorSequence.new(Color3.fromHex("FFF3A4"),Color3.fromHex("FF9A25"))
   local sparks=Instance.new("ParticleEmitter",anchor)
   sparks.Texture="rbxasset://textures/particles/sparkles_main.dds"
   sparks.Color=grad.Color
   sparks.Rate=if n==30 then 15 else 6
   sparks.Lifetime=NumberRange.new(.65,1.35)
   sparks.Speed=NumberRange.new(1,3)
   sparks.SpreadAngle=Vector2.new(75,75)
   sparks.LightEmission=.85
   sparks.Size=NumberSequence.new(.32,0)
   if n==30 then
    local glow=Instance.new("Highlight",anchor)
    glow.Adornee=char
    glow.DepthMode=Enum.HighlightDepthMode.Occluded
    glow.FillTransparency=.88
    glow.OutlineTransparency=.35
    glow.FillColor=color
    glow.OutlineColor=Color3.fromHex("71FFF7")
   end
  end
 end
 player.CharacterAdded:Connect(refresh)
 for _,k in {"RebirthCount","Rebirth"} do player:GetAttributeChangedSignal(k):Connect(refresh) end
 task.spawn(refresh)
end
players.PlayerAdded:Connect(attach)
for _,p in players:GetPlayers() do attach(p) end