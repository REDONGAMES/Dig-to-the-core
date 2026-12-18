-- The prompt lives on the plot, independent of the tier model swapped by PlotCoolerService.
local api=require(script.Parent.HUDData)
local players=game:GetService("Players")
local rs=game:GetService("ReplicatedStorage")
local cash=require(rs.ToolCatalog).cash
local function active(plot)
 local owner=players:FindFirstChild(plot:GetAttribute("Occupant") or "")
 if owner and owner:IsA("Player") and owner:GetAttribute("Site")==plot.Name
    and owner:GetAttribute("MineReady") and api.Host(owner)==owner and api.Mine(owner) then return owner end
end
local function setup(plot)
 local mount=plot:GetAttribute("CoolerMount")
 if not mount then return end
 local point=Instance.new("Part")
 point.Name="CoolerControl"
 point.Size=Vector3.one
 point.Transparency=1
 point.Anchored=true
 point.CanCollide=false point.CanTouch=false point.CanQuery=false
 point.CFrame=mount*CFrame.new(0,4,-3)
 point.Parent=plot
 local prompt=Instance.new("ProximityPrompt")
 prompt.Name="CoolerUpgrade"
 prompt.MaxActivationDistance=13
 prompt.RequiresLineOfSight=false
 prompt.KeyboardKeyCode=Enum.KeyCode.E
 prompt.Style=Enum.ProximityPromptStyle.Custom
prompt.HoldDuration=0
local control=Instance.new("RemoteEvent")
control.Name="Control"
control.Parent=prompt

 prompt.Enabled=false
 prompt.Parent=point
 local enabled=true
local previous
local function refresh()
  local owner=active(plot)
  local tier,rate,cost,nextRate=1,0
  if owner then tier,rate,cost,nextRate=api.Cooler(owner) end
  plot:SetAttribute("CoolerTier",tier)
  if previous~=owner then enabled=true previous=owner end
  plot:SetAttribute("CoolingOn",enabled)
  plot:SetAttribute("CoolingPercent",enabled and rate or 0)
  prompt:SetAttribute("Rated",rate)
  prompt:SetAttribute("CanUpgrade",cost~=nil)
  prompt.ObjectText="냉각기 Lv."..tier.."  ·  열기·용암 피해 −"..rate.."%"
  prompt.ActionText=if cost then "−"..nextRate.."% 강화  ·  "..cash.format(cost).." 코인" else "최대 단계"
  prompt.Enabled=owner~=nil
 end
 local last=0
 control.OnServerEvent:Connect(function(pl,desired,tier)
  local root=pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
  local hum=pl.Character and pl.Character:FindFirstChildOfClass("Humanoid")
  if not hum or hum.Health<=0 or not root or not prompt.Enabled or active(plot)~=pl or (root.Position-point.Position).Magnitude>prompt.MaxActivationDistance then return end
  if os.clock()-last<.35 then return end
  last=os.clock()
  refresh()
  if typeof(desired)=="boolean" then
   enabled=desired
  elseif desired=="upgrade" and tier==plot:GetAttribute("CoolerTier") then
   local message=api.BuyCooler(pl,tier)
   if message then rs.HUD16Action:FireClient(pl,message) end
  end
  refresh()
 end)
 refresh()
 task.spawn(function() while point.Parent do task.wait(1) refresh() end end)
end
for _,key in {"A","B","C","D"} do setup(workspace:WaitForChild("Core52"):WaitForChild("Plot"..key)) end