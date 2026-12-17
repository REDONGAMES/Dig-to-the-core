-- Run in Edit for a fresh base map before ApplyMineHUD. Reuse the published meshes.
assert(not game.RunService:IsRunning())
local storage=game.ServerStorage
local V,CF=Vector3.new,CFrame.new
local rows={
{1,"Cooler1_Dock","rbxassetid://76536211031417","rbxassetid://81434677209173",V(5.277276039123535, 6.139285564422607, 3.3542561531066895),CF(0.0892911628, 3.58749723, 1.54601502, 0.927183867, 0, 0.37460658, 0, 1, 0, -0.37460658, 0, 0.927183867),CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),nil},
{1,"Cooler1_Intake","rbxassetid://109018446094052","rbxassetid://81434677209173",V(5.095924377441406, 5.310251712799072, 2.631063938140869),CF(0.0403063633, 3.9553566, -1.70589519, 0.927183867, 0, 0.37460658, 0, 1, 0, -0.37460658, 0, 0.927183867),CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),nil},
{1,"Cooler1_Rotor","rbxassetid://94584289612570","rbxassetid://81434677209173",V(4.0689005851745605, 3.9403650760650635, 1.8960884809494019),CF(6.81195934e-06, 3.9553566, -1.83036327, 0.927183867, 0, 0.37460658, 0, 1, 0, -0.37460658, 0, 0.927183867),CF(0.0260898042, 3.40597967e-06, -0.0645688623, 0.927183867, 0, -0.37460658, 0, 1, 0, 0.37460658, 0, 0.927183867),1},
{1,"Cooler1_Shell","rbxassetid://120011588567744","rbxassetid://81434677209173",V(7.068667888641357, 7.289285182952881, 5.156741142272949),CF(0.010040828, 3.64464259, -0.235833436, 0.927183867, 0, 0.37460658, 0, 1, 0, -0.37460658, 0, 0.927183867),CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),nil},
{1,"Housing","","",V(6.714285850524902, 7.142857074737549, 5.3214287757873535),CF(0, 3.57142854, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),nil},
{2,"Cooler2_Dock","rbxassetid://81665210208837","rbxassetid://81434677209173",V(5.277276992797852, 6.139285564422607, 3.3542561531066895),CF(0.0892979726, 3.58749723, 1.54601169, 0.927183867, 0, 0.37460658, 0, 1, 0, -0.37460658, 0, 0.927183867),CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),nil},
{2,"Cooler2_Exchanger","rbxassetid://96697174642362","rbxassetid://81434677209173",V(8.456941604614258, 4.171428680419922, 5.281596660614014),CF(0, 3.61963606, -0.139287531, 0.927183867, 0, 0.37460658, 0, 1, 0, -0.37460658, 0, 0.927183867),CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),nil},
{2,"Cooler2_Intake","rbxassetid://132876898663826","rbxassetid://81434677209173",V(5.095924377441406, 5.310251712799072, 2.63106369972229),CF(0.0403131768, 3.9553566, -1.70590198, 0.927183867, 0, 0.37460658, 0, 1, 0, -0.37460658, 0, 0.927183867),CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),nil},
{2,"Cooler2_Rotor","rbxassetid://139011193478214","rbxassetid://81434677209173",V(3.9754655361175537, 4.150407791137695, 1.8583378791809082),CF(-0.0503812507, 4.01177979, -1.83036327, 0.927183867, 0, 0.37460658, 0, 1, 0, -0.37460658, 0, 0.927183867),CF(0.0728062242, -0.0564200543, -0.0456950478, 0.927183867, 0, -0.37460658, 0, 1, 0, 0.37460658, 0, 0.927183867),1.25},
{2,"Cooler2_Shell","rbxassetid://106480252628635","rbxassetid://81434677209173",V(7.068668842315674, 7.289285182952881, 5.156741142272949),CF(0.0100544523, 3.64464259, -0.235840246, 0.927183867, 0, 0.37460658, 0, 1, 0, -0.37460658, 0, 0.927183867),CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),nil},
{2,"Housing","","",V(8.107142448425293, 7.142857074737549, 5.3214287757873535),CF(0, 3.57142854, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),nil},
{3,"Cooler3_Canisters","rbxassetid://131374337552526","rbxassetid://81434677209173",V(8.952540397644043, 5.664285659790039, 4.62052583694458),CF(6.81195934e-06, 3.75178218, -0.571431398, 0.927183867, 0, 0.37460658, 0, 1, 0, -0.37460658, 0, 0.927183867),CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),nil},
{3,"Cooler3_Dock","rbxassetid://75133570890195","rbxassetid://81434677209173",V(5.277276039123535, 6.139285564422607, 3.3542561531066895),CF(0.0892979726, 3.58749819, 1.54601169, 0.927183867, 0, 0.37460658, 0, 1, 0, -0.37460658, 0, 0.927183867),CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),nil},
{3,"Cooler3_Exchanger","rbxassetid://132897294055034","rbxassetid://81434677209173",V(8.456942558288574, 4.171428680419922, 5.281596660614014),CF(0, 3.61963701, -0.139287531, 0.927183867, 0, 0.37460658, 0, 1, 0, -0.37460658, 0, 0.927183867),CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),nil},
{3,"Cooler3_Intake","rbxassetid://113610934907953","rbxassetid://81434677209173",V(5.095924377441406, 5.310251712799072, 2.631063938140869),CF(0.0403199866, 3.95535755, -1.70589852, 0.927183867, 0, 0.37460658, 0, 1, 0, -0.37460658, 0, 0.927183867),CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),nil},
{3,"Cooler3_Rotor","rbxassetid://117701915947742","rbxassetid://81434677209173",V(4.068901538848877, 4.257142543792725, 1.8960886001586914),CF(6.81195934e-06, 3.95535755, -1.83035982, 0.927183867, 0, 0.37460658, 0, 1, 0, -0.37460658, 0, 0.927183867),CF(0.0260898042, 3.40597967e-06, -0.0645714104, 0.927183867, 0, -0.37460658, 0, 1, 0, 0.37460658, 0, 0.927183867),1.5},
{3,"Cooler3_Shell","rbxassetid://138410262996177","rbxassetid://81434677209173",V(7.068668842315674, 7.289285182952881, 5.156741142272949),CF(0.0100544523, 3.64464355, -0.235836849, 0.927183867, 0, 0.37460658, 0, 1, 0, -0.37460658, 0, 0.927183867),CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),nil},
{3,"Housing","","",V(8.642857551574707, 7.142857074737549, 5.3214287757873535),CF(0, 3.57142854, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),nil},
{4,"Cooler4_Canisters","rbxassetid://118723724176260","rbxassetid://81434677209173",V(8.952539443969727, 5.664285659790039, 4.62052583694458),CF(-6.81195934e-06, 3.75178123, -0.571426332, 0.927183867, 0, 0.37460658, 0, 1, 0, -0.37460658, 0, 0.927183867),CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),nil},
{4,"Cooler4_Dock","rbxassetid://83616455583360","rbxassetid://81434677209173",V(5.277276039123535, 6.139285564422607, 3.3542561531066895),CF(0.089284353, 3.58749723, 1.54601669, 0.927183867, 0, 0.37460658, 0, 1, 0, -0.37460658, 0, 0.927183867),CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),nil},
{4,"Cooler4_Exchanger","rbxassetid://82106714050120","rbxassetid://81434677209173",V(8.45694351196289, 4.171428680419922, 5.281596660614014),CF(-6.81195934e-06, 3.61963606, -0.139282435, 0.927183867, 0, 0.37460658, 0, 1, 0, -0.37460658, 0, 0.927183867),CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),nil},
{4,"Cooler4_Intake","rbxassetid://122654221005541","rbxassetid://81434677209173",V(5.095924377441406, 5.310251712799072, 2.63106369972229),CF(0.0403063633, 3.9553566, -1.70589519, 0.927183867, 0, 0.37460658, 0, 1, 0, -0.37460658, 0, 0.927183867),CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),nil},
{4,"Cooler4_Loop","rbxassetid://94943233783402","rbxassetid://81434677209173",V(8.355923652648926, 7.842857360839844, 5.443053722381592),CF(-1.36239187e-05, 4.17142487, -0.274998784, 0.927183867, 0, 0.37460658, 0, 1, 0, -0.37460658, 0, 0.927183867),CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),nil},
{4,"Cooler4_Rotor","rbxassetid://118149963631551","rbxassetid://81434677209173",V(4.030291557312012, 4.192467212677002, 1.8804891109466553),CF(-0.0208173469, 3.91132402, -1.83035982, 0.927183867, 0, 0.37460658, 0, 1, 0, -0.37460658, 0, 0.927183867),CF(0.0453948975, 0.0440359116, -0.0567725711, 0.927183867, 0, -0.37460658, 0, 1, 0, 0.37460658, 0, 0.927183867),1.75},
{4,"Cooler4_Shell","rbxassetid://96579409155299","rbxassetid://81434677209173",V(7.068668842315674, 7.289285182952881, 5.156741142272949),CF(0.0100544523, 3.64464259, -0.235835135, 0.927183867, 0, 0.37460658, 0, 1, 0, -0.37460658, 0, 0.927183867),CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),nil},
{4,"Housing","","",V(8.642857551574707, 7.142857074737549, 5.3214287757873535),CF(0, 3.57142854, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),nil},
{5,"Cooler5_Canisters","rbxassetid://124728747930156","rbxassetid://81434677209173",V(8.952539443969727, 5.664285659790039, 4.62052583694458),CF(0, 3.75178123, -0.571424603, 0.927183867, 0, 0.37460658, 0, 1, 0, -0.37460658, 0, 0.927183867),CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),nil},
{5,"Cooler5_CryoWings","rbxassetid://120743984506099","rbxassetid://81434677209173",V(10.452610969543457, 6.671926975250244, 6.806824684143066),CF(-0.305918276, 4.6551013, 0.133887351, 0.927183867, 0, 0.37460658, 0, 1, 0, -0.37460658, 0, 0.927183867),CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),nil},
{5,"Cooler5_Dock","rbxassetid://115250280715254","rbxassetid://81434677209173",V(5.277276039123535, 6.139285564422607, 3.3542561531066895),CF(0.0892911628, 3.58749723, 1.54602182, 0.927183867, 0, 0.37460658, 0, 1, 0, -0.37460658, 0, 0.927183867),CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),nil},
{5,"Cooler5_Exchanger","rbxassetid://96431372124923","rbxassetid://81434677209173",V(8.456941604614258, 4.171428680419922, 5.281596660614014),CF(0, 3.61963606, -0.139285833, 0.927183867, 0, 0.37460658, 0, 1, 0, -0.37460658, 0, 0.927183867),CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),nil},
{5,"Cooler5_Intake","rbxassetid://91211636374482","rbxassetid://81434677209173",V(5.095924377441406, 5.310251712799072, 2.631063461303711),CF(0.0403131768, 3.9553566, -1.70589519, 0.927183867, 0, 0.37460658, 0, 1, 0, -0.37460658, 0, 0.927183867),CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),nil},
{5,"Cooler5_Loop","rbxassetid://109945217380501","rbxassetid://81434677209173",V(8.355925559997559, 7.842857360839844, 5.443053722381592),CF(0, 4.17142487, -0.274995387, 0.927183867, 0, 0.37460658, 0, 1, 0, -0.37460658, 0, 0.927183867),CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),nil},
{5,"Cooler5_Rotor","rbxassetid://129767704347680","rbxassetid://81434677209173",V(4.0689005851745605, 4.205499172210693, 1.8960886001586914),CF(0, 3.9553566, -1.83035302, 0.927183867, 0, 0.37460658, 0, 1, 0, -0.37460658, 0, 0.927183867),CF(0.0260898042, 3.40597967e-06, -0.0645735413, 0.927183867, 0, -0.37460658, 0, 1, 0, 0.37460658, 0, 0.927183867),2},
{5,"Cooler5_Shell","rbxassetid://86882003113195","rbxassetid://81434677209173",V(7.06866979598999, 7.289285182952881, 5.156741142272949),CF(0.0100544523, 3.64464259, -0.235830039, 0.927183867, 0, 0.37460658, 0, 1, 0, -0.37460658, 0, 0.927183867),CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),nil},
{5,"Housing","","",V(8.75, 7.142857074737549, 5.3214287757873535),CF(0, 3.57142854, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),nil},
}
local templates=storage:FindFirstChild("PlotCoolers")
if not templates then
 templates=Instance.new("Folder")
 templates.Name="PlotCoolers"
 for i=1,5 do
  local model=Instance.new("Model")
  model.Name="DTC_Cooler"..i
  model:SetAttribute("Tier",i)
  for _,r in rows do
   local tier,name,id,texture,size,cf,pivot,turns=table.unpack(r)
   if tier~=i then continue end
   local p
   if id~="" then
    p=game.AssetService:CreateMeshPartAsync(Content.fromUri(id),{CollisionFidelity=Enum.CollisionFidelity.Box})
    p.TextureID=texture
   else
    p=Instance.new("Part")
    p.Transparency=1
   end
   p.Name=name
   p.Size=size
   p.CFrame=cf
   p.PivotOffset=pivot
   p.Anchored=true
   p.CanTouch=false
   p.CanCollide=id==""
   p.CanQuery=id==""
   if turns then p:SetAttribute("TurnsPerSecond",turns) p:AddTag("DTCPlotFan") end
   p.Parent=model
  end
  model.WorldPivot=CFrame.identity
  model.Parent=templates
 end
 templates.Parent=storage
end
for i,key in {"A","B","C","D"} do
 local plot=workspace.Core52["Plot"..key]
 local mount=plot:GetAttribute("CoolerMount") or CF(if i%2==1 then -293 else 293,.05,if i<3 then -309 else 309)*CFrame.Angles(0,if i<3 then math.pi else 0,0)
 plot:SetAttribute("CoolerMount",mount)
 if not plot:FindFirstChild("PlotCooler") then
  plot:SetAttribute("CoolerTier",1)
  local cooler=templates.DTC_Cooler1:Clone()
  cooler.Name="PlotCooler"
  cooler:PivotTo(mount)
  cooler.Parent=plot
 end
end
local function add(parent,class,name,source)
 if parent:FindFirstChild(name) then return end
 local s=Instance.new(class)
 s.Name=name
 s.Source=source
 s.Parent=parent
end
add(game.ServerScriptService,"Script","PlotCoolerService",[==[local templates=game:GetService("ServerStorage"):WaitForChild("PlotCoolers")
local core=workspace:WaitForChild("Core52")
for _,key in {"A","B","C","D"} do
 local plot=core:WaitForChild("Plot"..key)
 local function refresh()
  local tier=plot:GetAttribute("CoolerTier")
  if typeof(tier)~="number" then tier=1 end
  tier=math.clamp(math.floor(tier),0,5)
  local old=plot:FindFirstChild("PlotCooler")
  if old and old:GetAttribute("Tier")==tier then return end
  local new
  if tier>0 then
   new=templates["DTC_Cooler"..tier]:Clone()
   new.Name="PlotCooler"
   new:PivotTo(plot:GetAttribute("CoolerMount"))
  end
  if old then old:Destroy() end
  if new then new.Parent=plot end
 end
 plot:GetAttributeChangedSignal("CoolerTier"):Connect(refresh)
 refresh()
end
]==])
add(game.StarterPlayer.StarterPlayerScripts,"LocalScript","PlotCoolerFans",[==[local collection=game:GetService("CollectionService")
local fans={}
local function register(p)
 if p:IsA("MeshPart") then fans[p]=p:GetPivot() end
end
collection:GetInstanceAddedSignal("DTCPlotFan"):Connect(register)
collection:GetInstanceRemovedSignal("DTCPlotFan"):Connect(function(p) fans[p]=nil end)
for _,p in collection:GetTagged("DTCPlotFan") do register(p) end
game:GetService("RunService").PreRender:Connect(function()
 local camera=workspace.CurrentCamera
 if not camera then return end
 local time=workspace:GetServerTimeNow()%4
 for p,base in fans do
  if p:IsDescendantOf(workspace) and (camera.CFrame.Position-base.Position).Magnitude<220 then
   p:PivotTo(base*CFrame.Angles(0,0,-time*math.pi*2*p:GetAttribute("TurnsPerSecond")))
  end
 end
end)
]==])
game:GetService("ChangeHistoryService"):SetWaypoint("Install cooling stations")
