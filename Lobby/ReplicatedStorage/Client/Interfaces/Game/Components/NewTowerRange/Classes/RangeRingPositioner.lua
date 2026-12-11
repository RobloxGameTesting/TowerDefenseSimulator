local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)

local RangeRingPositioner = {}
RangeRingPositioner.__index = RangeRingPositioner

local function getBoundaryTarget(instance) -- 1 equivalent call inferred from this helper
	local heightOffset = instance:FindFirstChild("HeightOffset")

	if heightOffset and (heightOffset:IsA("BasePart") or heightOffset:IsA("Attachment")) then
		return heightOffset
	end

	return instance
end

local function getTargetPositionAndRotation(attachment, current)
	local cframe = CFrame.new()

	if attachment:IsA("Attachment") then
		return attachment.WorldPosition, cframe
	end

	local v = attachment.Position + Vector3.new(0, 0.2, 0)

	if current.Shape == Enum.PartType.Cylinder then
		cframe = CFrame.Angles(-1.5707963267948966, 1.5707963267948966, 0)
	end

	return v, cframe
end

function RangeRingPositioner.new()
	local self = setmetatable({
		_boundaries = {},
		_bulkMoveCFs = {},
		_bulkMoveParts = {},
		_currentGround = nil,
		_currentCliff = nil,
		_groundFilter = {},
		_rangeRaycastParams = RaycastParams.new(),
		_rings = {},
		_disconnect = nil
	}, RangeRingPositioner)

	self._rangeRaycastParams.FilterType = Enum.RaycastFilterType.Include
	self._rangeRaycastParams.IgnoreWater = true
	self._rangeRaycastParams.RespectCanCollide = false

	return self
end

function RangeRingPositioner:_start()
	if self._disconnect then
		return
	end

	self._disconnect = Scheduler.add("UpdateRangeRings", RunService.Heartbeat, function(p)
		self:_update(p)
	end)
end

function RangeRingPositioner:_stopIfIdle()
	if not self._disconnect or next(self._rings) ~= nil or next(self._boundaries) ~= nil then
		return
	end

	self._disconnect()
	self._disconnect = nil
end

function RangeRingPositioner:_updateGroundFilter()
	local ground = workspace:FindFirstChild("Ground")

	local cliff = workspace:FindFirstChild("Cliff")

	if ground == self._currentGround and cliff == self._currentCliff then
		return
	end

	self._currentGround = ground
	self._currentCliff = cliff
	table.clear(self._groundFilter)

	if ground then
		table.insert(self._groundFilter, ground)
	end

	if cliff then
		table.insert(self._groundFilter, cliff)
	end

	self._rangeRaycastParams.FilterDescendantsInstances = self._groundFilter
end

function RangeRingPositioner:_updateRangeRing(p, p2, p3: number)
	local current = p.current

	if not current then
		return p3
	end

	local targetPositionAndRotation, v = getTargetPositionAndRotation(p2, current)

	local v2 = current:GetAttribute("TargetY")

	if not v2 then
		local raycastResult = workspace:Raycast(
			targetPositionAndRotation + Vector3.new(0, 1, 0),
			Vector3.new(0, -100, 0),
			self._rangeRaycastParams
		)

		if raycastResult then
			v2 = raycastResult.Position.Y + 0.2
		else
			v2 = targetPositionAndRotation.Y
		end
	end

	self._bulkMoveCFs[p3] = CFrame.new(targetPositionAndRotation.X, v2, targetPositionAndRotation.Z) * v

	self._bulkMoveParts[p3] = current

	return p3 + 1
end

function RangeRingPositioner:_updateBoundary(p, p2, p3: number)
	local current = p.current

	if not current then
		return p3
	end

	local targetPositionAndRotation, v = getTargetPositionAndRotation(p2, current)

	self._bulkMoveCFs[p3] = CFrame.new(targetPositionAndRotation) * v
	self._bulkMoveParts[p3] = current

	return p3 + 1
end

function RangeRingPositioner:_update(_: number)
	if next(self._rings) == nil and next(self._boundaries) == nil then
		return
	end

	table.clear(self._bulkMoveParts)
	table.clear(self._bulkMoveCFs)
	self:_updateGroundFilter()
	local v = 1

	for k, ring in self._rings do
		v = self:_updateRangeRing(k, ring, v)
	end

	for k, boundary in self._boundaries do
		v = self:_updateBoundary(k, boundary, v)
	end

	if v > 1 then
		workspace:BulkMoveTo(self._bulkMoveParts, self._bulkMoveCFs, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

function RangeRingPositioner:Register(p, p2, instance)
	self._rings[p] = instance
	local boundaries = self._boundaries
	boundaries[p2] = getBoundaryTarget(instance) -- inferred equivalent call
	self:_start()
end

function RangeRingPositioner:Unregister(p, p2)
	self._rings[p] = nil
	self._boundaries[p2] = nil
	self:_stopIfIdle()
end

function RangeRingPositioner:Destroy()
	if self._disconnect then
		self._disconnect()
		self._disconnect = nil
	end

	table.clear(self._rings)
	table.clear(self._boundaries)
end

return RangeRingPositioner