local rs=game:GetService("ReplicatedStorage")
local api=require(script.Parent.HUDData)
local lab=require(rs:WaitForChild("PetProgression"))
local remote=rs:WaitForChild("PetStationAction")
local core=workspace:WaitForChild("Core52")
local plaza=core:WaitForChild("Plaza"):WaitForChild("Open Pet Gacha")
local stations,session,limits={},{},{}
local function ready(pl)
 local host=api.Host(pl)
 local key=pl:GetAttribute("Site")
 local plot=key and core:FindFirstChild(key)
 local ch=pl.Character
 local hum=ch and ch:FindFirstChildOfClass("Humanoid")
 local root=ch and ch:FindFirstChild("HumanoidRootPart")
 if plot and plot:GetAttribute("Occupant")==host.Name and host:GetAttribute("MineReady")
    and host:GetAttribute("Site")==key and api.Host(host)==host and api.Mine(host)
    and hum and hum.Health>0 and root then return root,host end
end
for _,cabinet in plaza:GetChildren() do
 local i=tonumber(cabinet.Name:sub(1,2))
 local spec=lab.machines[i]
 local part=cabinet:FindFirstChild("Cabinet collider")
 if not part or not spec then continue end
 local point=Instance.new("Attachment")
 point.Name="PetKiosk"
 point.Parent=part
 point.Position=Vector3.new(0,-part.Size.Y*.23,part.Size.Z/2+.25)
 stations[i]=point
 local prompt=Instance.new("ProximityPrompt")
 prompt.Name="OpenPets"
 prompt:SetAttribute("MachineIndex",i)
 prompt.Style=Enum.ProximityPromptStyle.Custom
 prompt.ActionText="가격과 확률 보기"
 prompt.ObjectText=spec.name.." 펫 뽑기"
 prompt.MaxActivationDistance=12
 prompt.RequiresLineOfSight=false
 prompt.Parent=point
 prompt.Triggered:Connect(function(pl)
  local root,host=ready(pl)
  if not root or (root.Position-point.WorldPosition).Magnitude>14 then return end
  session[pl]={id=i,host=host}
  remote:FireClient(pl,"open",i,point.WorldPosition)
 end)
end
remote.OnServerEvent:Connect(function(pl,op,slot,rank,rev,ownerId)
 local now=os.clock()
 if now<(limits[pl] or 0) then return end
 limits[pl]=now+.3
 local root,host=ready(pl)
 if not root or ownerId~=host.UserId then remote:FireClient(pl,"close") return end
 if op=="draw" then
  local s=session[pl]
  if not s or s.id~=slot or s.host~=host or (root.Position-stations[s.id].WorldPosition).Magnitude>14 then
   remote:FireClient(pl,"close") return
  end
 elseif op~="fuse" or type(slot)~="string" or #slot>5 then return end
 local id,grade,reason=api.PetAction(pl,op,slot,rank,rev)
 remote:FireClient(pl,"result",id,grade,reason,op)
end)
game.Players.PlayerRemoving:Connect(function(pl) limits[pl]=nil session[pl]=nil end)
