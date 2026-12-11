local RbxLinearSpring = require(script.Parent.RbxLinearSpring)
local RotationSpring = require(script.Parent.Primitives.RotationSpring)

local CFrameSpring = {}
CFrameSpring.__index = CFrameSpring
CFrameSpring.ClassName = "CFrameSpring"

function CFrameSpring.new(p: number, p2: number, cframe: CFrame, cframe2: CFrame)
	local self = setmetatable({}, CFrameSpring)

	self.posInternal = RbxLinearSpring.new(p, p2, cframe.Position, cframe2.Position)
	self.rotInternal = RotationSpring.new(p, p2, cframe.Rotation, cframe2.Rotation)

	return self
end

function CFrameSpring:getDampingRatio()
	return self.posInternal:getDampingRatio()
end

function CFrameSpring:getFrequency()
	return self.posInternal:getFrequency()
end

function CFrameSpring:getPosition()
	local position = self.posInternal:getPosition()
	local position2 = self.rotInternal:getPosition()

	return CFrame.new(position) * position2
end

function CFrameSpring:getVelocity()
	local velocity = self.posInternal:getVelocity()
	local velocity2 = self.rotInternal:getVelocity()

	return { velocity[1], velocity[2], velocity[3], velocity2.X, velocity2.Y, velocity2.Z }
end

function CFrameSpring:getGoal()
	local goal = self.posInternal:getGoal()
	local goal2 = self.rotInternal:getGoal()

	return CFrame.new(goal) * goal2
end

function CFrameSpring:setDampingRatio(p: number)
	self.posInternal:setDampingRatio(p)
	self.rotInternal:setDampingRatio(p)
end

function CFrameSpring:setFrequency(p: number)
	self.posInternal:setFrequency(p)
	self.rotInternal:setFrequency(p)
end

function CFrameSpring:setPosition(cframe: CFrame)
	self.posInternal:setPosition(cframe.Position)
	self.rotInternal:setPosition(cframe.Rotation)
end

function CFrameSpring:setVelocity(list)
	self.posInternal:setVelocity({ list[1], list[2], list[3] })
	self.rotInternal:setVelocity((Vector3.new(list[4], list[5], list[6])))
end

function CFrameSpring:setGoal(cframe: CFrame)
	self.posInternal:setGoal(cframe.Position)
	self.rotInternal:setGoal(cframe.Rotation)
end

function CFrameSpring:canSleep()
	return self.posInternal:canSleep() and self.rotInternal:canSleep()
end

function CFrameSpring:step(p: number)
	local v = self.posInternal:step(p)
	local v2 = self.rotInternal:step(p)

	return CFrame.new(v) * v2
end

return CFrameSpring