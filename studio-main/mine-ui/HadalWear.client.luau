local Players=game:GetService("Players")
local build=require(game.ReplicatedStorage:WaitForChild("HadalArmor"))
local function attach(ch)
 local suit,refreshing,dead
 local hidden,links={},{}
 local function restore()
  if suit then suit:Destroy() suit=nil end
  for p,transparency in hidden do
   if p.Parent then p.Transparency=transparency end
  end
  table.clear(hidden)
 end
 local function hide(p)
  if not suit or p:IsDescendantOf(suit) then return end
  if p:IsA("BasePart") or p:IsA("Decal") then
   local acc=p:FindFirstAncestorOfClass("Accessory")
   if not (p.Parent==ch or (acc and acc.Parent==ch) or p.Parent==ch:FindFirstChild("Head")) then return end
   if hidden[p]==nil then hidden[p]=p.Transparency end
   p.Transparency=1
  end
 end
 local function refresh()
  refreshing=false
  restore()
  if dead or not ch.Parent or not ch:GetAttribute("DiveSuit") then return end
  local hum=ch:FindFirstChildOfClass("Humanoid")
  if not hum or hum.Health<=0 then return end
  suit=build(ch)
  if not suit then return end
  suit.Parent=ch
  for _,v in ch:GetDescendants() do hide(v) end
 end
 local function queue()
  if refreshing then return end
  refreshing=true
  task.defer(refresh)
 end
 local function on(signal,fn) table.insert(links,signal:Connect(fn)) end
 on(ch:GetAttributeChangedSignal("DiveSuit"),queue)
 on(ch.DescendantAdded,function(p)
  if suit and p:IsDescendantOf(suit) then return end
  if p.Parent==ch and (p:IsA("BasePart") or p:IsA("Humanoid")) then
   if p:IsA("BasePart") then on(p:GetPropertyChangedSignal("Size"),function() if ch:GetAttribute("DiveSuit") then queue() end end) end
   if ch:GetAttribute("DiveSuit") then queue() end
  else hide(p) end
 end)
 on(ch.DescendantRemoving,function(p)
  if hidden[p]~=nil then p.Transparency=hidden[p] hidden[p]=nil end
 end)
 local function sizeChanged()
  if ch:GetAttribute("DiveSuit") then queue() end
 end
 for _,p in ch:GetChildren() do
  if p:IsA("BasePart") then on(p:GetPropertyChangedSignal("Size"),sizeChanged) end
 end
 local function clear()
  if dead then return end
  dead=true
  for _,c in links do c:Disconnect() end
  restore()
 end
 on(ch.Destroying,clear)
 on(ch.AncestryChanged,function() if ch.Parent then queue() else restore() end end)
 queue()
 return clear
end
local function watch(player)
 local cleanup
 local function added(ch)
  if cleanup then cleanup() end
  cleanup=attach(ch)
 end
 player.CharacterAdded:Connect(added)
 player.CharacterRemoving:Connect(function()
  if cleanup then cleanup() cleanup=nil end
 end)
 player.CharacterAppearanceLoaded:Connect(function(ch)
  if player.Character==ch then added(ch) end
 end)
 if player.Character then added(player.Character) end
end
Players.PlayerAdded:Connect(watch)
for _,player in Players:GetPlayers() do watch(player) end
