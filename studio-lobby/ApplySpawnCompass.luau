-- Run once in Studio Edit mode on the Team Create lobby.
assert(game.PlaceId==85006610134536 and game.GameId==10786765218 and not game.RunService:IsRunning())
local terrace=workspace.Aurum.Square.Terrace
local source=terrace.Terrace_Metal2
assert(source.MeshId=="rbxassetid://85134420009157","Unexpected compass mesh")
local name="SpawnCompassInlay"
local old=terrace:FindFirstChild(name)
assert(not old or old:GetAttribute("SpawnCompassFix"),"Unexpected model")
local model=Instance.new("Model")
model.Name=name
model:SetAttribute("SpawnCompassFix",true)
-- Match the original Terrace_Metal2 compass facets. Each triangle splits at
-- the perpendicular from its shoulder onto the radial axis.
local center=Vector3.new(0,0,126)
local function halfRay(axis,side,endpoint,top,color)
    local shoulder=axis*6.7876+side*1.7115
    local tip=axis*endpoint
    local back=if endpoint<6.7876 then axis else -axis
    local p=Instance.new("WedgePart")
    p.Name="Facet"
    p.Size=Vector3.new(top-.39,1.7115,math.abs(endpoint-6.7876))
    p.CFrame=CFrame.fromMatrix(center+(shoulder+tip)/2+Vector3.yAxis*((top+.39)/2),
        side:Cross(back),side,back)
    p.Anchored=true
    p.CanCollide=false
    p.CanTouch=false
    p.CanQuery=false
    p.CastShadow=false
    p.Material=Enum.Material.Metal
    p.Color=Color3.fromHex(color)
    p.Parent=model
end
for i=0,15 do
    local a=i*math.pi/8
    local axis=Vector3.new(math.cos(a),0,-math.sin(a))
    local tangent=Vector3.yAxis:Cross(axis)
    local length=if i%4==0 then 22 elseif i%2==0 then 18 else 14
    -- Separate adjacent rays where their shoulders overlap. Both sit
    -- above the rings (0.43) and below the hub (0.61).
    local top=if i%2==0 then .555 else .50
    for _,endpoint in {.1,length} do
        halfRay(axis,tangent,endpoint,top,"F6B73E")
        halfRay(axis,-tangent,endpoint,top,"AA6127")
    end
end
if old then old:Destroy() end
model.Parent=terrace
