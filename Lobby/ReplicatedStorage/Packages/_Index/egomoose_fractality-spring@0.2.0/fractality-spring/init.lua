local RbxLinearSpring = require(script.RbxLinearSpring)
local CFrameSpring = require(script.CFrameSpring)

local FractalitySpring = {}
FractalitySpring.__index = FractalitySpring
FractalitySpring.ClassName = "FractalitySpring"

function FractalitySpring.new(p: number, p2: number, p3, p4)
	local self = setmetatable({}, FractalitySpring)

	if typeof(p3) == "CFrame" then
		self.internal = CFrameSpring.new(p, p2, p3, p4)
		return self
	end

	self.internal = RbxLinearSpring.new(p, p2, p3, p4)

	return self
end

function FractalitySpring:getDampingRatio()
	return self.internal:getDampingRatio()
end

function FractalitySpring:getFrequency()
	return self.internal:getFrequency()
end

function FractalitySpring:getPosition()
	return self.internal:getPosition()
end

function FractalitySpring:getVelocity()
	return self.internal:getVelocity()
end

function FractalitySpring:getGoal()
	return self.internal:getGoal()
end

function FractalitySpring:setDampingRatio(p: number)
	self.internal:setDampingRatio(p)
end

function FractalitySpring:setFrequency(p: number)
	self.internal:setFrequency(p)
end

function FractalitySpring:setPosition(p)
	self.internal:setPosition(p)
end

function FractalitySpring:setVelocity(p)
	self.internal:setVelocity(p)
end

function FractalitySpring:setGoal(p)
	self.internal:setGoal(p)
end

function FractalitySpring:canSleep()
	return self.internal:canSleep()
end

function FractalitySpring:step(p: number)
	return self.internal:step(p)
end

return FractalitySpring