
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

return table.freeze(PlotRules)
