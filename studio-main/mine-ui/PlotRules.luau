
--!strict

local PlotRules = {}

type Area = "DigArea" | "RestrictedArea"

-- The plot itself is marked by DigSite. Design v0.52 짠1.23 adds a 50-stud margin for entry.
local RESTRICTED_MARGIN = 50

local slotByUserId: { [number]: Folder } = {}
local userIdBySlot: { [Folder]: number } = {}

function PlotRules.getOwnedSlot(userId: number): Folder?
	return slotByUserId[userId]
end

function PlotRules.claim(userId: number, slot: Folder): boolean
	if slotByUserId[userId] ~= nil or userIdBySlot[slot] ~= nil then
		return false
	end

	slotByUserId[userId] = slot
	userIdBySlot[slot] = userId
	return true
end

function PlotRules.release(userId: number): Folder?
	local slot = slotByUserId[userId]
	if slot == nil then
		return nil
	end

	slotByUserId[userId] = nil
	userIdBySlot[slot] = nil
	return slot
end

function PlotRules.areaAt(digSite: BasePart, worldPosition: Vector3): Area?
	local position = digSite.CFrame:PointToObjectSpace(worldPosition)
	local halfSize = digSite.Size / 2
	local x, z = math.abs(position.X), math.abs(position.Z)

	if x <= halfSize.X and z <= halfSize.Z then
		return "DigArea"
	end
	if x <= halfSize.X + RESTRICTED_MARGIN and z <= halfSize.Z + RESTRICTED_MARGIN then
		return "RestrictedArea"
	end
	return nil
end

function PlotRules.entranceCFrame(p: Model, ch: Model): CFrame
  local root=ch:FindFirstChild("HumanoidRootPart") :: BasePart
  -- Drive surface is 0.6 on all four plots. Face inward from the plaza side.
  local hum=ch:FindFirstChildOfClass("Humanoid")
  local height=root.Size.Y*.5+(hum and hum.HipHeight or 2)
  if hum and hum.RigType==Enum.HumanoidRigType.R6 then
   local leg=ch:FindFirstChild("Left Leg")
   height+=leg and leg.Size.Y or 2
  end
  local gate=p.Owner.CFrame
  local target=gate*CFrame.new(0,.6+height+.15-gate.Position.Y,10)
  return target*root.CFrame:ToObjectSpace(ch:GetPivot())
end

function PlotRules.surfaceCFrame(plot: Model): CFrame
 local landing=plot:FindFirstChild("CoreReturn") if landing and landing:IsA("CFrameValue") then return landing.Value end
 local owner=plot:FindFirstChild("Owner") :: BasePart
 return owner.CFrame*CFrame.new(0,-15,-21)*CFrame.Angles(0,math.pi,0)
end
return table.freeze(PlotRules)
