local LinearSpring = require(script.Parent.Primitives.LinearSpring)
local Conversion = require(script.Conversion)

local RbxLinearSpring = {}
RbxLinearSpring.__index = RbxLinearSpring
RbxLinearSpring.ClassName = "RbxLinearSpring"

function RbxLinearSpring.new(p: number, p2: number, p3, p4)
	local self = setmetatable({}, RbxLinearSpring)

	self.metaType = typeof(p3)
	self.converter = Conversion[self.metaType]

	local serialized = self.converter.serialize(p3)
	local serialized2 = self.converter.serialize(p4)

	self.internal = LinearSpring.new(p, p2, serialized, serialized2)

	return self
end

function RbxLinearSpring:getDampingRatio()
	return self.internal:getDampingRatio()
end

function RbxLinearSpring:getFrequency()
	return self.internal:getFrequency()
end

function RbxLinearSpring.getPosition(p)
	return p.converter.deserialize(p.internal.position)
end

function RbxLinearSpring:getVelocity()
	return self.internal:getVelocity()
end

function RbxLinearSpring:getGoal()
	return self.converter.deserialize(self.internal:getGoal())
end

function RbxLinearSpring:setDampingRatio(p: number)
	self.internal:setDampingRatio(p)
end

function RbxLinearSpring:setFrequency(p: number)
	self.internal:setFrequency(p)
end

function RbxLinearSpring:setPosition(p)
	self.internal:setPosition(self.converter.serialize(p))
end

function RbxLinearSpring:setVelocity(p)
	self.internal:setVelocity(p)
end

function RbxLinearSpring:setGoal(p)
	self.internal:setGoal(self.converter.serialize(p))
end

function RbxLinearSpring:canSleep()
	return self.internal:canSleep()
end

function RbxLinearSpring:step(p: number)
	return self.converter.deserialize(self.internal:step(p))
end

return RbxLinearSpring