-- Run in Studio Edit after the fitted helmet, FirstHUD and HUDData installers.
assert(game.PlaceId==101836088541822 and not game.RunService:IsRunning())
local server=game.ServerScriptService
local scripts=game.StarterPlayer.StarterPlayerScripts
local edits={}
local function patch(target,steps)
 local src=target.Source
 if src:find("-- HeadlampSwitchV1",1,true) then return end
 for _,pair in steps do
  local i,j=src:find(pair[1],1,true)
  assert(i,target.Name.." missing "..pair[1])
  src=src:sub(1,i-1)..pair[2]..src:sub(j+1)
 end
 src=src.."\n-- HeadlampSwitchV1\n"
 assert(loadstring(src))
 edits[target]=src
end
patch(server.DTC_MinerHelmetEquip,{
 {'local function equip(character)',[=[
local toggle=Instance.new("RemoteEvent")
toggle.Name="ToggleHeadlamp"
local last=setmetatable({},{__mode="k"})
toggle.OnServerEvent:Connect(function(player)
 local now=os.clock()
 if now-(last[player] or -1)<0.15 or not player:GetAttribute("Site") then return end
 last[player]=now
 player:SetAttribute("LampOff",player:GetAttribute("LampOff")~=true)
end)
toggle.Parent=game.ReplicatedStorage

-- AddAccessory moves the Handle first. Capture the authored offsets before parenting.
local function fitParts(helmet)
 local handle=helmet.Handle
 for _,joint in helmet:GetDescendants() do
  if joint:IsA("WeldConstraint") and joint.Part0==handle and joint.Part1 then
   local part=joint.Part1
   local weld=Instance.new("Weld")
   weld.Name="HelmetFit"
   weld.C0=handle.CFrame:ToObjectSpace(part.CFrame)
   weld.Part0=handle
   weld.Part1=part
   weld.Parent=handle
   joint:Destroy()
  end
 end
end
local function equip(character)]=]},
 {'humanoid:AddAccessory(helmet)','fitParts(helmet)\n humanoid:AddAccessory(helmet)'}
})
patch(server.HUDData,{
 {'elseif not s.batteryPass then','elseif not s.batteryPass and not pl:GetAttribute("LampOff") then'}
})
patch(scripts.MineHelmetLight,{
 {'local function helmet(p)',[=[local input=game:GetService("UserInputService")
input.InputBegan:Connect(function(key,processed)
 if processed or input:GetFocusedTextBox() or key.KeyCode~=Enum.KeyCode.Q then return end
 local remote=game.ReplicatedStorage:FindFirstChild("ToggleHeadlamp")
 if remote then remote:FireServer() end
end)
local function helmet(p)]=]},
 {'local on=hum and','local on=not p:GetAttribute("LampOff") and hum and'}
})
patch(scripts.FirstHUD,{
 {'local plate=rect(p,0,height-29,92,27,DARK,8)',[=[local plate=rect(p,0,height-29,92,27,DARK,8)
  local touch=game:GetService("UserInputService").TouchEnabled
  local button=obj("TextButton",plate,{Name="ToggleHeadlamp",Text="",BackgroundTransparency=1,
   Size=off(92,35),Position=off(0,-4),ZIndex=3})
  button.Activated:Connect(function()
   local remote=game.ReplicatedStorage:FindFirstChild("ToggleHeadlamp")
   if remote then remote:FireServer() end
  end)
  local hint=text(plate,touch and "" or "Q",28,1,12,25,12,"FFFFFF")]=]},
 {'local count=text(plate,"",29,1,61,25,14,"FFE29A")','local count=text(plate,"",39,1,51,25,13,"FFE29A")'},
 {'local tone=infinite and "84ECFF"', [=[local disabled=me:GetAttribute("LampOff")==true
   hint.Text=touch and (disabled and "×" or "") or "Q"
   shell.BackgroundColor3=color(disabled and "A09CA0" or "FFE29A")
   fill.Visible=not disabled
   hint.TextColor3=color(disabled and "FF9078" or "FFFFFF")
   plate.BackgroundColor3=color(disabled and "422F32" or DARK)
   local tone=infinite and "84ECFF"]=]},
 {'{"LampPercent","InfiniteBattery","DTCDepth"}','{"LampPercent","InfiniteBattery","DTCDepth","LampOff"}'}
})
-- Aim the local cone along the avatar's animated head, independent of camera orbit.
local light=scripts.MineHelmetLight
local src=edits[light] or light.Source
local first=src:find(" if enabled and workspace.CurrentCamera then",1,true)
if first then
 local last=assert(src:find("\n end\nend\nlocal elapsed",first,true))
 src=src:sub(1,first-1)..[=[ local head=enabled and ch:FindFirstChild("Head")
 if head then
  beam.Face=Enum.NormalId.Front
  aim.CFrame=CFrame.new(aim.Position)*lens.CFrame.Rotation:Inverse()*head.CFrame.Rotation]=]..src:sub(last)
 src=src:gsub("follows the player's aim","follows the character's face")
 assert(loadstring(src))
 edits[light]=src
end
assert(src:find("Inverse()*head.CFrame.Rotation",1,true))
-- Local equipment must not block the beam. Preserve world shadows.
if not src:find("EquipmentShadowV1",1,true) then
 local function swap(old,new)
  local a,b=src:find(old,1,true)
  assert(a,old)
  src=src:sub(1,a-1)..new..src:sub(b+1)
 end
 swap("local function helmet(p)",[==[-- EquipmentShadowV1: change only the local miner's equipment while the cone is on.
local tracked
local added,removed
local muted={}
local function restore(part)
 if muted[part] then
  muted[part]=nil
  part.CastShadow=true
 end
end
local function mute(part)
 if part:IsA("BasePart") and part.CastShadow and
    (part:FindFirstAncestorOfClass("Tool") or part:FindFirstAncestor("DTCMiningBag")) then
  muted[part]=true
  part.CastShadow=false
 end
end
local function followEquipment(character)
 if tracked==character then return end
 if tracked then
  added:Disconnect()
  removed:Disconnect()
  for part in muted do restore(part) end
 end
 tracked=character
 if character then
  added=character.DescendantAdded:Connect(mute)
  removed=character.DescendantRemoving:Connect(restore)
  for _,part in character:GetDescendants() do mute(part) end
 end
end
script.Destroying:Connect(function() followEquipment(nil) end)
local function helmet(p)]==])
 swap("if not lens then return end","if not lens then if p==me then followEquipment(nil) end return end")
 swap("if not beam then return end","if not beam then if p==me then followEquipment(nil) end return end")
 swap("if beam.Enabled~=enabled then beam.Enabled=enabled end",[==[if p==me then
  followEquipment(enabled and ch or nil)
  if math.abs(beam.Brightness-5.6)>.001 then beam.Brightness=5.6 end
 end
 if beam.Enabled~=enabled then beam.Enabled=enabled end]==])
 assert(loadstring(src))
 edits[light]=src
end
local count=0
for target,source in edits do
 target.Source=source
 count+=1
end
return count
