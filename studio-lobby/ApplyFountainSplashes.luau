-- Run once in lobby Edit after ApplyLobbyFountain. Replace the old coin fountain spray.
assert(game.PlaceId==85006610134536 and not game:GetService("RunService"):IsRunning())
assert(workspace.Aurum:FindFirstChild("RoyalFountain"))
local client = game.StarterPlayer.StarterPlayerScripts.Aurum_client
local editor = game:GetService("ScriptEditorService")
local function replaceBlock(s, first, after, replacement)
    local i = assert(s:find(first,1,true),first)
    local j = assert(s:find(after,i+#first,true),after)
    return s:sub(1,i-1)..replacement..s:sub(j)
end
local setup = [==[local function makeBasinSplashes()
 local fountain = world:WaitForChild("RoyalFountain")
 local pool = fountain:WaitForChild("Pool")
 local unit = fountain.BasinHoney0.Size.X/15.94
 -- Raise the surface just past the two static rings baked into the imported mesh.
 local center = pool.Position + Vector3.yAxis*(1.61*unit-pool.Size.X/2)
 local surface = marker(center-Vector3.yAxis*.03)
 surface.Name = "LowerWater"
 surface.Parent = fountain
 surface.Shape = Enum.PartType.Cylinder
 surface.Size = V(.06,13.99*unit,13.99*unit)
 surface.CFrame = CF(surface.Position)*rot(0,0,math.pi/2)
 surface.Color = fountain.BasinAzure0.Color
 surface.Material = Enum.Material.SmoothPlastic
 surface.CastShadow = false
 surface.Transparency = 0

 local sites = {}
 local rng = Random.new()
 for i=1,6 do
  -- Six stream ends from the Blender model, rotated into lobby space.
  local a = (i-.5)*math.pi/3
  local pos = center + V(math.cos(a),0,math.sin(a))*5.81*unit
  local anchor = marker(pos)
  anchor.Name = "Impact"..i
  anchor.Parent = fountain
  anchor.Size = V(3.2,.04,3.2)
  anchor.CastShadow = false
  local gui = mk("SurfaceGui",anchor,{Face=Enum.NormalId.Top,CanvasSize=Vector2.new(192,192),
   SizingMode=Enum.SurfaceGuiSizingMode.FixedSize,LightInfluence=0,AlwaysOnTop=false,MaxDistance=100})
  local ring = mk("Frame",gui,{BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5)})
  mk("UICorner",ring,{CornerRadius=UDim.new(.5,0)})
  local stroke = mk("UIStroke",ring,{Color=hex("baf6ff"),Thickness=2.6,Transparency=1})
  local site = {pos=pos,ring=ring,stroke=stroke,drops={},phase=rng:NextNumber(),duration=rng:NextNumber(.79,1.04)}
  for j=1,4 do
   local p = marker(pos)
   p.Name = "Droplet"
   p.Parent = anchor
   p.Shape = Enum.PartType.Ball
   p.Color = hex("c8faff")
   p.CastShadow = false
   site.drops[j] = {part=p,start=-1}
  end
  sites[i] = site
 end
 return function(t)
  local camera = workspace.CurrentCamera
  if not camera or (camera.CFrame.Position-center).Magnitude>105 then return end
  for _,site in sites do
   local f = (t/site.duration + site.phase)%1
   local size = .2+.68*f*(1.35-.35*f)
   site.ring.Size = UDim2.fromScale(size,size)
   site.stroke.Transparency = 1-.63*math.sin(math.pi*f)^.75
   for j,d in site.drops do
    if not d.life or t>=d.start+d.life then
     d.start = t + rng:NextNumber(.015,.14)
     d.life = rng:NextNumber(.32,.52)
     local a = rng:NextNumber(0,math.pi*2)
     d.travel = V(math.cos(a),0,math.sin(a))*rng:NextNumber(.56,1.12)
     local r = rng:NextNumber(.09,.17)
     d.part.Size = V(r,r*1.24,r)
    end
    local u = math.clamp((t-d.start)/d.life,0,1)
    d.part.Position = site.pos + d.travel*(.15+.85*u) + Vector3.yAxis*(10*d.life*d.life*u*(1-u))
    d.part.Transparency = 1-.83*math.min(1,u*7,(1-u)*5)
   end
  end
 end
end
local updateBasinSplashes
task.spawn(function() updateBasinSplashes = makeBasinSplashes() end)
]==]
editor:UpdateSourceAsync(client,function(source)
    local s = source:gsub("\r\n","\n")
    local installed = s:find("local function makeBasinSplashes()",1,true)
    s = replaceBlock(s,installed and "local function makeBasinSplashes()" or "local jets={}",
        "local wasDark,t0,step,second",setup)
    if not installed then
        s = replaceBlock(s," for j,p in jets do","\nend)\nlocal curtain"," if updateBasinSplashes then updateBasinSplashes(t) end")
    end
    return s
end)
game:GetService("ChangeHistoryService"):SetWaypoint("Move fountain spray to six lower impacts")
