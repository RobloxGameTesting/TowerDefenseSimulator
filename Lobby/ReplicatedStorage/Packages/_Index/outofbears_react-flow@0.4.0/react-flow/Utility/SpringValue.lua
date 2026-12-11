local RunService = game:GetService("RunService")

local LinearValue = require(script.Parent.LinearValue)
local Promise = require(script.Parent.Parent.Promise)

local SpringValue = {}
local v = {}
SpringValue.__index = SpringValue

function SpringValue.new(p, value: number?, value2: number?)
	local v2 = LinearValue.fromValue(p)
	local velocities = {}

	for i = 1, #v2._value do
		velocities[i] = 0
	end

	return (setmetatable({
		_current = v2,
		_goal = v2,
		_velocities = velocities,
		_speed = value or 1,
		_damper = value2 or 1,
		_immediate = false,
		_updater = nil,
		_delay = nil
	}, SpringValue))
end

function SpringValue.Destroy(p)
	v[p] = nil
	setmetatable(p, nil)
end

function SpringValue:Impulse(p)
	local value = LinearValue.fromValue(p)._value

	for i = 1, #value do
		self._velocities[i] = (self._velocities[i] or 0) + value[i]
	end
end

function SpringValue:GetVelocity()
	return LinearValue.new(self._current._ccstr, unpack(self._velocities)):ToValue()
end

function SpringValue:SetGoal(p)
	self._goal = LinearValue.fromValue(p)
end

function SpringValue:SetSpeed(speed: number)
	self._speed = speed
end

function SpringValue:SetDamper(damper: number)
	self._damper = damper
end

function SpringValue:SetImmediate(immediate: boolean)
	self._immediate = immediate
end

function SpringValue:SetDelay(delay: number?)
	if delay then
		assert(delay >= 0, "Delay must be a non-negative number")
	end

	self._delay = delay
end

function SpringValue:SetUpdater(updater)
	self._updater = updater

	if self:Playing() and updater then
		updater(self:GetValue())
	end
end

function SpringValue:GetGoal()
	return self._goal:ToValue()
end

function SpringValue:SetValue(p)
	self._current = LinearValue.fromValue(p)
end

function SpringValue:GetValue()
	return self._current:ToValue()
end

function SpringValue:Update(p: number)
	local value = self._current._value
	local _value = self._goal._value
	local velocities = self._velocities

	local positionVelocities = {}
	local v2 = false

	for i = 1, #value do
		local v3 = _value[i]
		local positionVelocity, v4 = self:getPositionVelocity(p, value[i], velocities[i] or 0, v3)

		positionVelocities[i] = positionVelocity
		velocities[i] = v4

		if not (math.abs(positionVelocity - v3) > 0.01 or math.abs(v4) > 0.01) then
			continue
		end

		v2 = true
	end

	self._current = LinearValue.new(self._current._ccstr, unpack(positionVelocities))

	return v2
end

function SpringValue:Playing(): boolean
	return v[self] ~= nil
end

function SpringValue:Stop()
	local v2 = v[self]

	if v2 then
		v[self] = nil
		v2()
	end
end

function SpringValue:Run(updater)
	if updater then
		self._updater = updater
	end

	if not self._immediate then
		return Promise.new(function(p, _, callback)
			local flag = false
			callback(function()
				flag = true
				self:Stop()
			end)

			if self._delay then
				task.wait(self._delay)

				if flag then
					return
				end
			end

			if updater then
				updater(self:GetValue())
			end

			v[self] = p
		end)
	end

	self._current = self._goal

	if self._updater then
		self._updater(self:GetValue())
	end

	return Promise.resolve()
end

function SpringValue:getPositionVelocity(p: number, p2: number, p3: number, p4: number)
	local damper = self._damper
	local speed = self._speed

	local v2 = speed * p
	local v3 = damper * damper
	local v4, v5, v6

	if v3 < 1 then
		v4 = math.sqrt(1 - v3)
		local v7 = math.exp(-damper * v2) / v4
		v5 = v7 * math.cos(v4 * v2)
		v6 = v7 * math.sin(v4 * v2)
	elseif v3 == 1 then
		v4 = 1
		v5 = math.exp(-damper * v2) / v4
		v6 = v5 * v2
	else
		v4 = math.sqrt(v3 - 1)
		local v7 = math.exp((-damper + v4) * v2) / (2 * v4)
		local v8 = math.exp((-damper - v4) * v2) / (2 * v4)
		v5 = v7 + v8
		v6 = v7 - v8
	end

	local v7 = v4 * v5 + damper * v6
	local v8 = 1 - (v4 * v5 + damper * v6)
	local v9 = v6 / speed

	local v10 = -speed * v6
	local v11 = speed * v6
	local v12 = v4 * v5 - damper * v6

	return v7 * p2 + v8 * p4 + v9 * p3, v10 * p2 + v11 * p4 + v12 * p3
end

RunService:UnbindFromRenderStep("UPDATE_SPRING_VALUES")
RunService:BindToRenderStep("UPDATE_SPRING_VALUES", Enum.RenderPriority.First.Value, function(p: number)
	for k, v2 in pairs(v) do
		local v3 = k:Update(p)
		local value = k:GetValue()

		if k._updater then
			k._updater(value)
		end

		if v3 then
			continue
		end

		v[k] = nil
		v2()
	end
end)

return SpringValue