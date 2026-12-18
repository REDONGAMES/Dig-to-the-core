local players=game:GetService("Players")
local http=game:GetService("HttpService")
local feed=game:GetService("ReplicatedStorage"):WaitForChild("GlobalRankings")
local records=workspace:WaitForChild("Aurum"):WaitForChild("Records")
local originals=records:WaitForChild("Champions14")
local root=Instance.new("Folder")
root.Name="RankChampions"
root.Parent=records
local function build(key,slot,title)
 local old=originals:WaitForChild("Champion_"..slot)
 local cf=old:GetPivot()
 local base=cf.Rotation+Vector3.new(cf.X,6.96,cf.Z)
 local bin=Instance.new("Model")
 bin.Name=key
 bin.Parent=root
 for _,o in old:GetDescendants() do
  if o:IsA("BasePart") then o.Transparency=1 o.CanCollide=false o.CanQuery=false end
 end
 for _,o in records:GetChildren() do
  if o:IsA("BasePart") and o.Name=="Wall" and (o.Position-cf.Position).Magnitude<1 and o.Size.X>10 then
   o.CanCollide=false o.CanQuery=false o.CanTouch=false
  end
 end
 local function part(pos,size,color)
  local v=Instance.new("Part")
  v.Anchored=true v.CanCollide=false v.CanTouch=false v.CanQuery=false
  v.Size=size v.CFrame=base*pos v.Color=Color3.fromHex(color)
  v.Material=Enum.Material.SmoothPlastic
  v.Parent=bin
  return v
 end
 for _,ring in {{-4.28,.73,11,"13263F"},{-3.8,.24,10.9,"F6C354"},{-2.16,3.06,10.22,"1B3451"},{-.56,.22,10.7,"F6C354"},{-.23,.46,10.4,"12243B"}} do
  part(CFrame.new(0,ring[1],0)*CFrame.Angles(0,0,math.pi/2),Vector3.new(ring[2],ring[3],ring[3]),ring[4]).Shape=Enum.PartType.Cylinder
 end
 local plate=part(CFrame.new(0,-2.17,-5.14),Vector3.new(8.1,2.85,.32),"112139")
 local gui=Instance.new("SurfaceGui",plate)
 gui.Face=Enum.NormalId.Front gui.CanvasSize=Vector2.new(640,224) gui.LightInfluence=0 gui.MaxDistance=0 gui.ZOffset=.08
 local function label(y,str,color)
  local l=Instance.new("TextLabel",gui)
  l.Size=UDim2.fromScale(.93,.39) l.Position=UDim2.fromScale(.035,y)
  l.TextScaled=true l.BackgroundTransparency=1 l.TextColor3=Color3.fromHex(color)
  l.Font=Enum.Font.BuilderSansExtraBold l.Text=str
  return l
 end
 label(.06,title.."  ·  1위","FFD67A")
 local name=label(.54,"기록 확인 중","ECFAFF")
 local id,figure,revision=nil,nil,0
 local function update()
  local ok,rows=pcall(http.JSONDecode,http,feed:GetAttribute(key) or "[]")
  if not ok or type(rows)~="table" then return end
  local row=rows[1]
  local nextId=type(row)=="table" and tonumber(row.id) or 0
  if not nextId or nextId<=0 then nextId=0 end
  if nextId==id then return end
  id=nextId revision+=1
  local token=revision
  if figure then figure:Destroy() figure=nil end
  bin:SetAttribute("UserId",id)
  if id==0 then name.Text="아직 기록 없음" return end
  name.Text=tostring(row.name)
  task.spawn(function()
   local delay=2
   while token==revision and bin.Parent do
    local success,model=pcall(players.CreateHumanoidModelFromUserIdAsync,players,nextId)
    if token~=revision or not bin.Parent then
     if success and model then model:Destroy() end
     return
    end
    if success and model and model:FindFirstChildOfClass("Humanoid") then
     model.Name="Winner_"..nextId
     local hum=model:FindFirstChildOfClass("Humanoid")
     hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
     hum.EvaluateStateMachine=false
     for _,o in model:GetDescendants() do
      if o:IsA("BasePart") then
       o.Anchored=o.Name=="HumanoidRootPart" o.CanCollide=false o.CanTouch=false o.CanQuery=false
      elseif o:IsA("BaseScript") then o:Destroy() end
     end
     -- Let Roblox resolve avatar joints before measuring imported accessories.
     local rootPart=model:FindFirstChild("HumanoidRootPart")
     if not rootPart then model:Destroy() return end
     local hidden={}
     for _,part in model:GetDescendants() do
      if part:IsA("BasePart") then hidden[part]=part.Transparency part.Transparency=1 end
     end
     rootPart.CFrame=base*CFrame.new(0,6,0)
     model.Parent=bin
     task.wait(.3)
     if token~=revision or not bin.Parent then model:Destroy() return end
     for part in hidden do part.Anchored=true end
     local size=model:GetExtentsSize()
     model:ScaleTo(model:GetScale()*math.min(12/math.max(size.Y,.1),10/math.max(size.X,size.Z,.1)))
     model:PivotTo(base)
     local lowest=math.huge
     for _,o in model:GetChildren() do
      if o:IsA("BasePart") and o.Name~="HumanoidRootPart" then
       local m=o.CFrame
       local half=(math.abs(m.XVector.Y)*o.Size.X+math.abs(m.YVector.Y)*o.Size.Y+math.abs(m.ZVector.Y)*o.Size.Z)/2
       lowest=math.min(lowest,o.Position.Y-half)
      end
     end
     if lowest==math.huge then lowest=base.Y-6 end
     model:PivotTo(base+Vector3.new(0,base.Y+.04-lowest,0))
     figure=model
     for part,alpha in hidden do part.Transparency=alpha end
     return
    end
    if success and model then model:Destroy() end
    task.wait(delay) delay=math.min(delay*2,60)
   end
  end)
 end
 feed:GetAttributeChangedSignal(key):Connect(update)
 update()
end
build("Clears","E","클리어")
build("Rebirth","D","환생")
build("Wealth","C","누적 금액")
build("Support","B","후원 금액")
build("Playtime","A","플레이 시간")
