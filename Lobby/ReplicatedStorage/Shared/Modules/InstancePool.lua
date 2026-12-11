local ReplicatedStorage = game:GetService("ReplicatedStorage")

local InstancePool = {}
InstancePool.__index = InstancePool

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)

local cframe = CFrame.new(0, 1000000, 0)

local count = 0

function InstancePool.new(pvInstance, value: number?, p, p2: number?)
	local object = setmetatable({}, InstancePool)

	count += 1
	object._uid = count

	object._maid = Maid.new()
	object._copyInstance = pvInstance:Clone()
	object._pool = {}
	object._maxInstances = value or 1e999
	object._parent = p or workspace
	object._shouldMoveObject = pvInstance:IsA("PVInstance")

	object._copyInstance:SetAttribute("_PoolUID", object._uid)

	if p2 then
		object:Warm(p2)
	end

	if object._shouldMoveObject then
		object._copyInstance:PivotTo(cframe)
	end

	object._maid:Mark(function()
		object:Clear()
	end)

	return object
end

function InstancePool:Warm(p: number)
	for _ = 1, p do
		self:Return(self:Get())
	end
end

function InstancePool:Get()
	local v = table.remove(self._pool)

	if v then
		return v
	end

	local clone = self._copyInstance:Clone()
	clone.Parent = self._parent

	return clone
end

function InstancePool:Return(instance)
	assert(instance:GetAttribute("_PoolUID") == self._uid, "Instance does not belong to this pool")

	if #self._pool >= self._maxInstances then
		instance:Destroy()
		return
	end

	if self._shouldMoveObject then
		instance:PivotTo(cframe)
	end

	table.insert(self._pool, instance)
end

function InstancePool:Clear()
	for _, v in ipairs(self._pool) do
		v:Destroy()
	end

	self._pool = {}
end

function InstancePool:Destroy()
	if self._maid then
		self._maid:Sweep()
		self._maid = nil
	end
end

return InstancePool