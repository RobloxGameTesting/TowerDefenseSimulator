local exp = math.exp
local sin = math.sin
local cos = math.cos
local max = math.max
local sqrt = math.sqrt
local atan2 = math.atan2

local RotationSpring = {}
RotationSpring.__index = RotationSpring
RotationSpring.ClassName = "RotationSpring"

function RotationSpring.new(dampingRatio: number, frequency: number, cframe: CFrame, cframe2: CFrame)
	local self = setmetatable({}, RotationSpring)

	self.dampingRatio = dampingRatio
	self.frequency = frequency

	self.goal = cframe2:Orthonormalize()
	self.position = cframe:Orthonormalize()
	self.velocity = Vector3.new(0, 0, 0)

	return self
end

local function dot(vector3: Vector3, vector3_2: Vector3) -- 6 equivalent calls inferred from this helper
	return vector3.X * vector3_2.X + vector3.Y * vector3_2.Y + vector3.Z * vector3_2.Z
end

local function areRotationsClose(position: CFrame, goal: CFrame): boolean -- 1 equivalent call inferred from this helper
	local v = dot(position.XVector, goal.XVector) -- inferred equivalent call
	local v2 = dot(position.YVector, goal.YVector) -- inferred equivalent call
	local v3 = dot(position.ZVector, goal.ZVector) -- inferred equivalent call
	return v + v2 + v3 > 2.9999999695382584
end

local function angleDiff(cframe: CFrame, cframe2: CFrame)
	local v = dot(cframe.XVector, cframe2.XVector) -- inferred equivalent call
	local v2 = dot(cframe.YVector, cframe2.YVector) -- inferred equivalent call
	local v3 = dot(cframe.ZVector, cframe2.ZVector) -- inferred equivalent call
	local v4 = v + v2 + v3 - 1
	return (atan2(sqrt((max(0, 1 - v4 * v4 * 0.25))), v4 * 0.5))
end

local function fromAxisAngle(unit: Vector3, magnitude: number)
	local v = cos(magnitude)
	local v2 = sin(magnitude)
	local x = unit.X
	local y = unit.Y
	local z = unit.Z

	local v3 = x * y * (1 - v)
	local v4 = y * z * (1 - v)
	local v5 = z * x * (1 - v)

	local vector3 = Vector3.new(x * x * (1 - v) + v, v3 + z * v2, v5 - y * v2)
	local vector3_2 = Vector3.new(v3 - z * v2, y * y * (1 - v) + v, v4 + x * v2)
	local vector3_3 = Vector3.new(v5 + y * v2, v4 - x * v2, z * z * (1 - v) + v)

	return CFrame.fromMatrix(Vector3.new(0, 0, 0), vector3, vector3_2, vector3_3):Orthonormalize()
end

local function rotateAxis(vector3: Vector3, goal: CFrame) -- 3 equivalent calls inferred from this helper
	local v = CFrame.identity
	local magnitude = vector3.Magnitude

	if magnitude > 1e-6 then
		v = fromAxisAngle(vector3.Unit, magnitude)
	end

	return v * goal
end

local function axisAngleDiff(position: CFrame, goal: CFrame) -- 1 equivalent call inferred from this helper
	local axisAngle = (position * goal:Inverse()):ToAxisAngle()

	local v = angleDiff(position, goal)
	return axisAngle.Unit * v
end

function RotationSpring.getDampingRatio(p)
	return p.dampingRatio
end

function RotationSpring.getFrequency(p)
	return p.frequency
end

function RotationSpring.getPosition(p)
	return p.position
end

function RotationSpring.getVelocity(p)
	return p.velocity
end

function RotationSpring.getGoal(p)
	return p.goal
end

function RotationSpring:setDampingRatio(dampingRatio: number)
	self.dampingRatio = dampingRatio
end

function RotationSpring:setFrequency(frequency: number)
	self.frequency = frequency
end

function RotationSpring:setPosition(position: CFrame)
	self.position = position
end

function RotationSpring:setVelocity(velocity: Vector3)
	self.velocity = velocity
end

function RotationSpring:setGoal(goal: CFrame)
	self.goal = goal
end

function RotationSpring.canSleep(data)
	local v = areRotationsClose(data.position, data.goal) -- inferred equivalent call
	local v2 = data.velocity.Magnitude < 0.0017453292519943296
	return v and v2
end

function RotationSpring:step(p: number)
	local dampingRatio = self.dampingRatio
	local v = self.frequency * 6.283185307179586
	local goal = self.goal
	local position = self.position
	local velocity = self.velocity
	local v2 = axisAngleDiff(position, goal) -- inferred equivalent call
	local v3 = exp(-dampingRatio * v * p)
	local position2, velocity2

	if dampingRatio == 1 then
		position2 = rotateAxis((v2 * (1 + v * p) + velocity * p) * v3, goal) -- inferred equivalent call
		velocity2 = (velocity * (1 - p * v) - v2 * (p * v * v)) * v3
	elseif dampingRatio < 1 then
		local v4 = sqrt(1 - dampingRatio * dampingRatio)

		local v5 = cos(p * v * v4)
		local v6 = sin(p * v * v4)

		local v7 = v6 / (v * v4)
		local v8 = v6 / v4
		position2 = rotateAxis((v2 * (v5 + v8 * dampingRatio) + velocity * v7) * v3, goal) -- inferred equivalent call
		velocity2 = (velocity * (v5 - v8 * dampingRatio) - v2 * (v8 * v)) * v3
	else
		local v4 = sqrt(dampingRatio * dampingRatio - 1)

		local v5 = -v * (dampingRatio + v4)
		local v6 = -v * (dampingRatio - v4)

		local v7 = (velocity - v2 * v5) / (2 * v * v4)
		local v8 = (v2 - v7) * exp(v5 * p)
		local v9 = v7 * exp(v6 * p)
		position2 = rotateAxis(v8 + v9, goal) -- inferred equivalent call
		velocity2 = v8 * v5 + v9 * v6
	end

	self.position = position2
	self.velocity = velocity2

	return position2
end

return RotationSpring