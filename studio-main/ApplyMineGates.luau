-- Run in Edit mode on the Team Create mine. Preserve unrelated SiteController changes.
assert(game.PlaceId == 101836088541822 and game.GameId == 10785962084)
assert(not game:GetService("RunService"):IsRunning())
local scriptObject = game.ServerScriptService.SiteController
local source = scriptObject.Source:gsub("\r\n", "\n")
local function patch(before, after)
    if source:find(after, 1, true) then return end
    local first, last = source:find(before, 1, true)
    assert(first, "SiteController gate code changed; review before updating")
    source = source:sub(1, first-1) .. after .. source:sub(last+1)
end
patch([==[  local a=p.Arm
  for _,b in ipairs(a:GetChildren()) do
   b.Anchored=false
   local w=Instance.new("WeldConstraint",b)
   w.Part0=a w.Part1=b
  end
  local rest=a.CFrame
  p:GetAttributeChangedSignal("Open"):Connect(function()
   local angle=p:GetAttribute("Open") and math.rad(88) or 0
   game.TweenService:Create(a,TweenInfo.new(.48),{CFrame=rest*CFrame.new(-9.62,0,0)*CFrame.Angles(0,0,angle)*CFrame.new(9.62,0,0)}):Play()
  end)]==], [==[  -- Tween only the angle so the hinge never leaves the left post.
  local arm=p.Arm
  local rest=arm.CFrame
  local half=arm.Size.X/2
  local hinge=rest*CFrame.new(-half,0,0)
  local offset=CFrame.new(half,0,0)
  local angle=Instance.new("NumberValue")
  local motion
  for _,part in arm:GetChildren() do
   if part:IsA("BasePart") then
    local weld=Instance.new("WeldConstraint")
    weld.Part0=arm
    weld.Part1=part
    weld.Parent=part
    part.Anchored=false
   end
  end
  angle.Changed:Connect(function(value)
   arm.CFrame=if value==0 then rest else hinge*CFrame.Angles(0,0,math.rad(value))*offset
  end)
  p:SetAttribute("Open",false)
  p:GetAttributeChangedSignal("Open"):Connect(function()
   if motion then motion:Cancel() end
   local opening=p:GetAttribute("Open")
   local target=if opening then 88 else 0
   local remaining=math.abs(target-angle.Value)/88
   if remaining==0 then return end
   local duration=math.max(.16,(if opening then .8 else 1.05)*remaining)
   motion=game.TweenService:Create(angle,TweenInfo.new(duration,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{Value=target})
   motion:Play()
  end)]==])
patch([==[while task.wait(.05) do]==], [==[local lastNear={}
while task.wait(.05) do]==])
patch([==[     if (pos-p.Owner.Position).Magnitude<28 then open[p]=true end]==], [==[     -- Use the fixed entrance, not the moving arm or elevated nameplate.
     local delta=pos-p.Owner.Position
     local radius=if p:GetAttribute("Open") then 43 else 38
     if math.abs(pos.Y-p.DigSite.Position.Y)<16 and delta.X^2+delta.Z^2<radius^2 then
      lastNear[p]=os.clock()
      open[p]=true
     end]==])
patch([==[ for _,p in pairs(plots) do p:SetAttribute("Open",open[p] or false) end]==], [==[ for _,p in pairs(plots) do
  local keepOpen=open[p] or os.clock()-(lastNear[p] or -math.huge)<.55
  if p:GetAttribute("Open")~=keepOpen then p:SetAttribute("Open",keepOpen) end
 end]==])
if source ~= scriptObject.Source:gsub("\r\n", "\n") then scriptObject.Source = source end
