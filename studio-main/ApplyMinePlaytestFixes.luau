-- Run in main Studio Edit after installing Prospector14, the HUD and DigServer.
assert(game.PlaceId==101836088541822 and not game.RunService:IsRunning())
local server=game.ServerScriptService
local template=game.ServerStorage.DTC_MinerHelmet
local lens=template.Lens
local headlamp=lens.Emitter.Headlamp
assert(template:IsA("Accessory") and headlamp:IsA("SpotLight") and server.DTC_MinerHelmetEquip.Enabled)
local hud=server.HUDService
local geo=server.DigServer.Geology
local light=game.StarterPlayer.StarterPlayerScripts.MineHelmetLight
local changes={}
local function edit(obj,from,to,replacement)
 local s=changes[obj] or obj.Source
 if replacement~="" and s:find(replacement,1,true) then return end
 local i=s:find(from,1,true)
 if not i and replacement=="" then return end
 assert(i,obj.Name.." missing "..from)
 local j=if to then assert(s:find(to,i+#from,true)) else i+#from
 changes[obj]=s:sub(1,i-1)..replacement..s:sub(j)
end
-- DTC_MinerHelmetEquip already handles appearance loading and respawns.
edit(hud,"local function fitHelmet(ch)","local function measure(pl)","")
edit(hud,"     fitHelmet(s.char)\n",nil,"")
if hud.Source:find("local contactSeconds={Lava=3,Liquid=2}",1,true) then
 edit(hud,"local contactSeconds={Lava=3,Liquid=2}",nil,"local contactSeconds={Liquid=2}")
 edit(hud,"local before=s.heat",nil,'local before=if contact=="Lava" then 100 else s.heat')
end
edit(hud,"local function tickHeat(s,d,dt,contact)",nil,[==[local contactSeconds={Liquid=2}
local function tickHeat(s,d,dt,contact)]==])
edit(hud," local rate=if d<=0 then -18"," s.heat=math.clamp(before+rate*dt,0,100)",[==[ local seconds=contactSeconds[contact]
 if seconds then ambient=math.max(ambient,100/seconds) end
 local rate=if d<=0 then -18*(1+cool/100)
  else ambient*math.max(0,1-slow/100)
 local factor=1-(s.cooling or 0)/100
 if d>0 then rate*=factor*(s.ark or 1) end
 local before=if contact=="Lava" then 100 else s.heat
]==])
-- Material blending stays noisy near the surface. Ore and lava RNG are unchanged.
edit(geo,"local band=scale.BlendWidth",nil,[==[local band=scale.BlendWidth
local soilBottom=300]==])
edit(geo,"local base=if d<crust then p.Soil",nil,"local base=if d<soilBottom then p.Soil elseif d<crust then p.Stone")
edit(geo,"(d<16 or d>=crust)",nil,"(d<16 or d>=soilBottom)")
edit(geo,"if d>=crust then return p.Stone end",nil,"if d>=soilBottom then return p.Stone end")
edit(geo,"(d-16)/(crust-16)",nil,"(d-16)/(soilBottom-16)")
edit(light,'ch:FindFirstChild("MineHelmet")',nil,'ch:FindFirstChild("DTC_MinerHelmet")')
edit(light," if p~=me then return end","local elapsed=0",[==[ local aim=lens:FindFirstChild("Emitter")
 local beam=aim and aim:FindFirstChild("Headlamp")
 if not beam then return end
 local enabled=on==true and p==me
 if beam.Enabled~=enabled then beam.Enabled=enabled end
 if enabled and workspace.CurrentCamera then
  -- Keep the fitted emitter's position, including the offset past the lens.
  aim.CFrame=CFrame.new(aim.Position)*lens.CFrame.Rotation:Inverse()*workspace.CurrentCamera.CFrame.Rotation
 end
end
]==])
for obj,s in changes do
 if loadstring then local f,err=loadstring(s) assert(f,obj.Name.." "..tostring(err)) end
end
assert(not (changes[hud] or hud.Source):find("fitHelmet",1,true))
for obj,s in changes do obj.Source=s end
headlamp.Enabled=false
headlamp.Shadows=true
headlamp.Range=38
headlamp.Angle=104
headlamp.Brightness=3.4
lens.Material=Enum.Material.SmoothPlastic
