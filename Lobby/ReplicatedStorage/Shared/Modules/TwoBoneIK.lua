local function perpendicular(vector: Vector3, vector2: Vector3) -- 2 equivalent calls inferred from this helper
	local v = vector2 - vector * vector2:Dot(vector)

	if v.Magnitude < 0.0001 then
		v = vector:Cross(Vector3.new(1, 0, 0))

		if v.Magnitude < 0.0001 then
			v = vector:Cross(Vector3.new(0, 0, 1))
		end
	end

	return v.Unit
end

local TwoBoneIK = {}

function TwoBoneIK.solve(vector3: Vector3, vector3_2: Vector3, p: number, p2: number, vector: Vector3)
	local v = vector3_2 - vector3
	local magnitude = v.Magnitude
	local v2 = not (magnitude > 0.0001) and -Vector3.new(0, 1, 0) or v / magnitude
	local v3 = math.clamp(magnitude, math.abs(p - p2) + 0.001, p + p2 - 0.001)
	local v4 = (p * p - p2 * p2 + v3 * v3) / (v3 * 2)
	local v5 = math.sqrt((math.max(0, p * p - v4 * v4)))
	local v6 = perpendicular(v2, vector) -- inferred equivalent call
	return vector3 + v2 * v4 + v6 * v5, vector3 + v2 * v3
end

function TwoBoneIK.segment(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, vector: Vector3)
	local v = vector3 - vector3_2
	local vector2 = not (v.Magnitude > 0.0001) and Vector3.new(0, 1, 0) or v.Unit
	local v2 = perpendicular(vector2, vector) -- inferred equivalent call
	local cframe = CFrame.fromMatrix(Vector3.new(0, 0, 0), vector2:Cross(v2), vector2, v2)
	return cframe + (vector3 - cframe:VectorToWorldSpace(vector3_3))
end

return TwoBoneIK