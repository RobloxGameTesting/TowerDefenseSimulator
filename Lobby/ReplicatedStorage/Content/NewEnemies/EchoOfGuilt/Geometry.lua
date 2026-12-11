local Geometry = {}

local function planar(vector3: Vector3) -- 5 equivalent calls inferred from this helper
	return (Vector3.new(vector3.X, 0, vector3.Z))
end

function Geometry.inCircle(vector3: Vector3, vector3_2: Vector3, p: number): boolean
	return (planar(vector3) - planar(vector3_2)).Magnitude <= p -- inferred equivalent call
end

function Geometry.inBeam(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, p: number, flag: boolean?)
	local v = planar(vector3_2) -- inferred equivalent call
	local vector = planar(vector3_3) - v -- inferred equivalent call
	local dot = vector:Dot(vector)

	if dot == 0 then
		return Geometry.inCircle(vector3, v, p / 2)
	end

	local v2 = planar(vector3) -- inferred equivalent call
	local v3 = (v2 - v):Dot(vector) / dot

	if flag or not (v3 < 0 or v3 > 1) then
		return (v2 - (v + vector * math.clamp(v3, 0, 1))).Magnitude <= p / 2
	end

	return false
end

function Geometry.pathSegments(object, value: number, value2: number)
	local v = math.clamp(value, 0, object.PathDistance)
	local v2 = math.clamp(value2, v, object.PathDistance)

	local start = object:GetScalar(v)
	local result = {}

	for i = 2, #object.Points do
		local fullDistance = object.FullDistances[i]

		if not (v < fullDistance and fullDistance < v2) then
			continue
		end

		local point = object.Points[i]
		table.insert(result, { start = start, finish = point })
		start = point
	end

	table.insert(result, { start = start, finish = object:GetScalar(v2) })
	return result
end

function Geometry.fatigueValue(value: number)
	local v = math.clamp(value, 0, 99) / 100
	return v / (1 - v) * 100
end

return Geometry