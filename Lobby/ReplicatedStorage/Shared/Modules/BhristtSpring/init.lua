local Eq = require(script:WaitForChild("Eq"))

local sqrt = math.sqrt

local _ = {
	OFFSET = "Offset",
	VELOCITY = "Velocity",
	ACCELERATION = "Acceleration",
	GOAL = "Goal",
	FREQUENCY = "Frequency"
}

local BhristtSpring = {}
local class = {}

function class.__index(data, p)
	local v = rawget(data, p)

	if v ~= nil then
		return v
	end

	local v2 = ({
		Offset = function()
			local v2 = tick() - data.StartTick
			return (data.F.Offset(v2))
		end,
		Velocity = function()
			local v2 = tick() - data.StartTick
			return (data.F.Velocity(v2))
		end,
		Acceleration = function()
			local v2 = tick() - data.StartTick
			return (data.F.Acceleration(v2))
		end,
		Goal = function()
			return data.ExternalForce / data.Constant
		end,
		Frequency = function()
			local damping = data.Damping
			local constant = data.Constant
			local mass = data.Mass
			return sqrt(-damping * damping + 4 * constant / mass) / 6.283185307179586
		end
	})[p]

	if v2 == nil then
		return class[p]
	end

	return v2()
end

function class.__tostring(data)
	local v = tick() - data.StartTick
	local f = data.F
	local advancedObjectStringEnabled = data.AdvancedObjectStringEnabled
	local v2 = nil

	if advancedObjectStringEnabled == false then
		return (string.format(
			".\n------------------------\nSPRING PROPERTIES BASIC:\n------------------------\n[DELTA PROPERTIES]:\n\t--> [OFFSET]: %.3f\n\t--> [VELOCITY]: %.3f\n\t--> [ACCELERATION]: %.3f\n",
			f.Offset(v),
			f.Velocity(v),
			f.Acceleration(v)
		))
	elseif advancedObjectStringEnabled == true then
		return (string.format(
			".\n---------------------------\nSPRING PROPERTIES ADVANCED:\n---------------------------\n[BASE PROPERTIES]:\n\t--> MASS: %.3f\n\t--> DAMPING: %.3f\n\t--> STIFFNESS: %.3f\n\t--> GOAL: %.3f\n\t--> FREQUENCY: %.3f\n\t--> INITIAL OFFSET: %.3f\n\t--> INITIAL VELOCITY: %.3f\n\t--> EXTERNAL FORCE: %.3f\n\t--> START TICK: %f\n[DELTA PROPERTIES]:\n\t--> [OFFSET]: %.3f\n\t--> [VELOCITY]: %.3f\n\t--> [ACCELERATION]: %.3f\n",
			data.Mass,
			data.Damping,
			data.Constant,
			data.Goal,
			data.Frequency,
			data.InitialOffset,
			data.InitialVelocity,
			data.ExternalForce,
			data.StartTick,
			f.Offset(v),
			f.Velocity(v),
			f.Acceleration(v)
		))
	end

	return v2
end

function BhristtSpring.new(mass: number, damping: number, constant: number, value: number?, value2: number?, value3: number?)
	assert(mass > 0, "Mass for spring system cannot be less than or equal to 0")
	assert(constant > 0, "Spring constant for spring system cannot be less than or equal to 0")

	value3 = value3 or 0

	local externalForce = value3 * constant

	local v = {
		Mass = mass,
		Damping = damping,
		Constant = constant,
		InitialOffset = (value or 0) - value3,
		InitialVelocity = value2 or 0,
		ExternalForce = externalForce,
		AdvancedObjectStringEnabled = false,
		StartTick = 0
	}

	setmetatable(v, class)

	v:Reset()
	return v
end

function BhristtSpring.fromFrequency(mass: number, damping: number, p: number, value: number?, value2: number?, value3: number?)
	assert(mass > 0, "Mass for spring system cannot be less than or equal to 0")
	assert(p > 0, "Spring frequency for spring system cannot be less than or equal to 0")

	local constant = mass * 0.25 * (39.47841760435743 * p * p + damping * damping)

	value3 = value3 or 0

	local externalForce = value3 * constant

	local v = {
		Mass = mass,
		Damping = damping,
		Constant = constant,
		InitialOffset = (value or 0) - value3,
		InitialVelocity = value2 or 0,
		ExternalForce = externalForce,
		AdvancedObjectStringEnabled = false,
		StartTick = 0
	}

	setmetatable(v, class)

	v:Reset()
	return v
end

function class:Reset()
	self.F = Eq.F(self)

	self.StartTick = tick()
end

function class:SetExternalForce(externalForce: number)
	self.ExternalForce = externalForce
	self.InitialOffset = self.Offset - externalForce / self.Constant
	self.InitialVelocity = self.Velocity

	self:Reset()
end

function class:SetGoal(p: number)
	self.ExternalForce = p * self.Constant
	self.InitialOffset = self.Offset - p
	self.InitialVelocity = self.Velocity

	self:Reset()
end

function class:SetFrequency(p: number)
	self.Constant = 0.25 * self.Mass * (39.47841760435743 * p * p + self.Damping * self.Damping)
	self.InitialOffset = self.Offset
	self.InitialVelocity = self.Velocity

	self:Reset()
end

function class:SnapToCriticalDamping()
	self.Damping = sqrt(self.Constant / self.Mass) * 2
	self.InitialOffset = self.Offset
	self.InitialVelocity = self.Velocity

	self:Reset()
end

function class:SetOffset(p: number, flag: boolean?)
	self.InitialOffset = p - self.Goal
	self.InitialVelocity = flag and 0 or self.Velocity

	self:Reset()
end

function class:AddOffset(p: number)
	self.InitialOffset = self.Offset + p
	self.InitialVelocity = self.Velocity

	self:Reset()
end

function class:SetVelocity(initialVelocity: number)
	self.InitialOffset = self.Offset
	self.InitialVelocity = initialVelocity

	self:Reset()
end

function class:AddVelocity(p: number)
	self.InitialOffset = self.Offset
	self.InitialVelocity = self.Velocity + p
	self:Reset()
end

function class.Print(p)
	local v = tostring(p)
	print(v)
end

return BhristtSpring