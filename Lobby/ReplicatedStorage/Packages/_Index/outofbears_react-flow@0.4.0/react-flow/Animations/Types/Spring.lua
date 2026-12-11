local Base = require(script.Parent.Parent.Base)
local Promise = require(script.Parent.Parent.Parent.Promise)
local SpringValue = require(script.Parent.Parent.Parent.Utility.SpringValue)
local Symbols = require(script.Parent.Parent.Symbols)

local Spring = {}
Spring.__index = Spring

function Spring.definition(p)
	return { Symbols.Spring, p }
end

function Spring.new(props)
	local self = setmetatable(Base.new(), Spring)

	self.props = props
	self.player = nil

	return self
end

function Spring:Play(p, flag: boolean?)
	if self.playing then
		self:Stop()
	end

	local start = self.props.start or p
	local target = self.props.target
	local force = self.props.force

	assert(start, "No start value provided")
	assert(target, "No target value provided")

	if start == target and not force then
		return Promise.resolve()
	end

	local oldSpring = SpringValue.new(start, self.props.speed, self.props.damper)
	oldSpring:SetImmediate(flag)
	oldSpring:SetGoal(target)
	oldSpring:SetDelay(self.props.delay)

	local velocity = self._oldSpring and self._oldSpring:GetVelocity()

	if velocity then
		oldSpring:Impulse(velocity)
	end

	if force then
		oldSpring:Impulse(force)
	end

	if self._oldSpring then
		self._oldSpring:Destroy()
	end

	local player = oldSpring:Run(function()
		if self.listener then
			self.listener(oldSpring:GetValue())
		end
	end)

	self.playing = true
	self.player = player
	self._oldSpring = oldSpring

	return player
end

function Spring:Stop()
	if not self.playing then
		return
	end

	if self.player then
		self.player:cancel()
		self.player = nil
	end

	self.playing = false
end

return Spring