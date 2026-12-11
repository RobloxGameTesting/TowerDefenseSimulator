local LiveEventEntityMath = {}

function LiveEventEntityMath.bouncePosition(vector3: Vector3, vector3_2: Vector3, value: number, p: number)
	local v = math.clamp(value, 0, 1)
	local v2 = math.abs((math.sin(v * 3.141592653589793 * p))) * (1 - v) * 24
	return vector3:Lerp(vector3_2, v) + Vector3.new(0, 1, 0) * v2
end

function LiveEventEntityMath.safePathDistance(p: number, value: number)
	if p == p and p ~= 1e999 and not (p <= 10) then
		return (math.clamp(p * math.clamp(value, 0.05, 0.8), 5, p - 5))
	end

	return nil
end

return LiveEventEntityMath