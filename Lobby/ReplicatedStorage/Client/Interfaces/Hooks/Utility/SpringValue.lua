local ReplicatedStorage = game:GetService("ReplicatedStorage")

local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local LinearValue = require(script.Parent.LinearValue)
local SpringValue = {}

function SpringValue.new(p, value: number?, value2: number?)
	local v = LinearValue.fromValue(p)

	return tbl.merge(SpringValue, {
		_current = v,
		_goal = v,
		_velocities = {},
		_speed = value or 1,
		_damper = value2 or 1
	})
end

function SpringValue.Destroy(p)
	setmetatable(p, nil)
end

function SpringValue:Impulse(p)
	local value = LinearValue.fromValue(p)._value

	for i = 1, #value do
		self._velocities[i] = (self._velocities[i] or 0) + value[i]
	end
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
	local flag = false

	for i = 1, #value do
		local v = _value[i]
		local positionVelocity, v2 = self:getPositionVelocity(p, value[i], velocities[i] or 0, v)

		positionVelocities[i] = positionVelocity
		velocities[i] = v2

		if not (math.abs(positionVelocity - v) > 0.01 or math.abs(v2) > 0.01) then
			continue
		end

		flag = true
	end

	if flag then
		self._current = LinearValue.new(self._current._ccstr, unpack(positionVelocities))
		return flag
	end

	self._current = self._goal

	return flag
end

function SpringValue:getPositionVelocity(p: number, p2: number, p3: number, p4: number)
	local damper = self._damper
	local speed = self._speed

	local v = speed * p
	local v2 = damper * damper
	local v3, v4, v5

	if v2 < 1 then
		v3 = math.sqrt(1 - v2)
		local v6 = math.exp(-damper * v) / v3
		v4 = v6 * math.cos(v3 * v)
		v5 = v6 * math.sin(v3 * v)
	elseif v2 == 1 then
		v3 = 1
		v4 = math.exp(-damper * v) / v3
		v5 = v4 * v
	else
		v3 = math.sqrt(v2 - 1)
		local v6 = math.exp((-damper + v3) * v) / (2 * v3)
		local v7 = math.exp((-damper - v3) * v) / (2 * v3)
		v4 = v6 + v7
		v5 = v6 - v7
	end

	local v6 = v3 * v4 + damper * v5
	local v7 = 1 - (v3 * v4 + damper * v5)
	local v8 = v5 / speed

	local v9 = -speed * v5
	local v10 = speed * v5
	local v11 = v3 * v4 - damper * v5

	return v6 * p2 + v7 * p4 + v8 * p3, v9 * p2 + v10 * p4 + v11 * p3
end

return SpringValue