local Eq = {}

function OverDamping(p: number, p2: number, p3: number, p4: number, p5: number, p6: number)
	local v = p2 * p2 - p3 * 4 / p

	local v2 = p2 + math.sqrt(v)
	local v3 = p2 - math.sqrt(v)
	local v4 = v2 * -0.5
	local v5 = v3 * -0.5
	local v6 = (v5 * p4 - p5) / (v5 - v4)
	local v7 = (v4 * p4 - p5) / (v4 - v5)
	local v8 = p6 / p3

	return {
		Offset = function(p7)
			return v6 * math.exp(v4 * p7) + v7 * math.exp(v5 * p7) + v8
		end,
		Velocity = function(p7)
			return v6 * v4 * math.exp(v4 * p7) + v7 * v5 * math.exp(v5 * p7)
		end,
		Acceleration = function(p7)
			return v6 * v4 * v4 * math.exp(v4 * p7) + v7 * v5 * v5 * math.exp(v5 * p7)
		end
	}
end

function CriticalDamping(_: number, p: number, p2: number, p3: number, p4: number, p5: number)
	local v = -p / 2
	local v2 = p4 - v * p3
	local v3 = p5 / p2

	return {
		Offset = function(p6)
			return math.exp(v * p6) * (p3 + v2 * p6) + v3
		end,
		Velocity = function(p6)
			return math.exp(v * p6) * (v2 * v * p6 + p3 * v + v2)
		end,
		Acceleration = function(p6)
			return v * math.exp(v * p6) * (v2 * v * p6 + p3 * v + v2 * 2)
		end
	}
end

function UnderDamping(p: number, p2: number, p3: number, p4: number, p5: number, p6: number)
	local v = p2 * p2 - p3 * 4 / p
	local v2 = -p2 / 2
	local v3 = math.sqrt(-v)
	local v4 = (p5 - v2 * p4) / v3
	local v5 = p6 / p3

	return {
		Offset = function(p7)
			return math.exp(v2 * p7) * (p4 * math.cos(v3 * p7) + v4 * math.sin(v3 * p7)) + v5
		end,
		Velocity = function(p7)
			return -math.exp(v2 * p7) * ((p4 * v3 - v4 * v2) * math.sin(v3 * p7) + (-v4 * v3 - p4 * v2) * math.cos(v3 * p7))
		end,
		Acceleration = function(p7)
			return -math.exp(v2 * p7) * ((v4 * v3 * v3 + p4 * 2 * v2 * v3 - v4 * v2 * v2) * math.sin(v3 * p7) + (p4 * v3 * v3 - v4 * 2 * v2 * v3 - p4 * v2 * v2) * math.cos(v3 * p7))
		end
	}
end

function Eq.F(data)
	local initialOffset = data.InitialOffset
	local initialVelocity = data.InitialVelocity
	local externalForce = data.ExternalForce
	local mass = data.Mass
	local damping = data.Damping
	local constant = data.Constant
	local v = damping * damping - constant * 4 / mass

	if v > 0 then
		return OverDamping(mass, damping, constant, initialOffset, initialVelocity, externalForce)
	end

	if v == 0 then
		return CriticalDamping(mass, damping, constant, initialOffset, initialVelocity, externalForce)
	end

	return UnderDamping(mass, damping, constant, initialOffset, initialVelocity, externalForce)
end

return Eq