local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
require(ReplicatedStorage.Shared.Modules.Utils.math)
require(ReplicatedStorage.Shared.Modules.Utils.table)

local State = {}

local state = ReplicatedStorage:WaitForChild("State")

local class = {}
class.__index = class

function class.new(instance)
	local object = setmetatable({ Updated = Signal.new() }, class)

	instance:GetPropertyChangedSignal("Value"):Connect(function()
		object:Set(instance.Value)
	end)

	return object:Set(instance.Value) and object
end

function class:Set(p): boolean
	self.Value = p

	self.Updated:Fire(p)

	return true
end

function class.Get(p)
	return p.Value
end

local v = {}

function State.Get(_, value)
	local v2 = v[value]

	if v2 then
		return v2
	end

	local v3 = string.split(value, ".")
	local child = state

	for _, childName in pairs(v3) do
		child = child:WaitForChild(childName)
	end

	local v4 = class.new(child)

	if not v4 then
		return
	end

	v[value] = v4

	return v4
end

return State