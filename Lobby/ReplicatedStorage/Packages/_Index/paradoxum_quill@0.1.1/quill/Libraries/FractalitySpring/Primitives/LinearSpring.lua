local exp = math.exp
local sin = math.sin
local cos = math.cos
local sqrt = math.sqrt

local LinearSpring = {}
LinearSpring.__index = LinearSpring
LinearSpring.ClassName = "LinearSpring"

function LinearSpring.new(dampingRatio: number, frequency: number, position, goal)
	local self = setmetatable({}, LinearSpring)

	self.dampingRatio = dampingRatio
	self.frequency = frequency

	self.goal = goal
	self.position = position
	self.velocity = table.create(#position, 0)

	return self
end

local function magnitudeSq(velocity) -- 1 equivalent call inferred from this helper
	local total = 0

	for _, item in velocity do
		total += item ^ 2
	end

	return total
end

local function distanceSq(position, goal) -- 1 equivalent call inferred from this helper
	local total = 0

	for k, item in position do
		total += (goal[k] - item) ^ 2
	end

	return total
end

function LinearSpring.getDampingRatio(p)
	return p.dampingRatio
end

function LinearSpring.getFrequency(p)
	return p.frequency
end

function LinearSpring.getPosition(p)
	return p.position
end

function LinearSpring.getVelocity(p)
	return p.velocity
end

function LinearSpring.getGoal(p)
	return p.goal
end

function LinearSpring:setDampingRatio(dampingRatio: number)
	self.dampingRatio = dampingRatio
end

function LinearSpring:setFrequency(frequency: number)
	self.frequency = frequency
end

function LinearSpring:setPosition(position)
	self.position = position
end

function LinearSpring:setVelocity(velocity)
	self.velocity = velocity
end

function LinearSpring:setGoal(goal)
	self.goal = goal
end

function LinearSpring.canSleep(data): boolean
	if magnitudeSq(data.velocity) > 0.0001 then -- inferred equivalent call
		return false
	end

	return not (distanceSq(data.position, data.goal) > 6.781684027777778e-8) -- inferred equivalent call
end

function LinearSpring.step(data, p: number)
	local dampingRatio = data.dampingRatio
	local v = data.frequency * 6.283185307179586
	local goal = data.goal
	local position = data.position
	local velocity = data.velocity

	if dampingRatio == 1 then
		local v2 = exp(-v * p)
		local v3 = p * v2

		local v4 = v2 + v3 * v
		local v5 = v2 - v3 * v
		local v6 = v3 * v * v

		for i = 1, #position do
			local v7 = position[i] - goal[i]
			position[i] = v7 * v4 + velocity[i] * v3 + goal[i]
			velocity[i] = velocity[i] * v5 - v7 * v6
		end
	elseif dampingRatio < 1 then
		local v2 = exp(-dampingRatio * v * p)
		local v3 = sqrt(1 - dampingRatio * dampingRatio)

		local v4 = cos(p * v * v3)
		local v5 = sin(p * v * v3)
		local v6

		if v3 > 0.00001 then
			v6 = v5 / v3
		else
			local v7 = p * v
			v6 = v7 + (v7 * v7 * (v3 * v3) * (v3 * v3) / 20 - v3 * v3) * (v7 * v7 * v7) / 6
		end

		local v7

		if v * v3 > 0.00001 then
			v7 = v5 / (v * v3)
		else
			local v8 = v * v3
			v7 = p + (p * p * (v8 * v8) * (v8 * v8) / 20 - v8 * v8) * (p * p * p) / 6
		end

		for i = 1, #position do
			local v8 = position[i] - goal[i]
			position[i] = (v8 * (v4 + v6 * dampingRatio) + velocity[i] * v7) * v2 + goal[i]
			velocity[i] = (velocity[i] * (v4 - v6 * dampingRatio) - v8 * (v6 * v)) * v2
		end
	else
		local v2 = sqrt(dampingRatio * dampingRatio - 1)

		local v3 = -v * (dampingRatio + v2)
		local v4 = -v * (dampingRatio - v2)

		local v5 = exp(v3 * p)
		local v6 = exp(v4 * p)

		for i = 1, #position do
			local v7 = position[i] - goal[i]
			local v8 = (velocity[i] - v7 * v3) / (2 * v * v2)
			local v9 = v5 * (v7 - v8)

			position[i] = v9 + v8 * v6 + goal[i]
			velocity[i] = v9 * v3 + v8 * v6 * v4
		end
	end

	return data.position
end

return LinearSpring