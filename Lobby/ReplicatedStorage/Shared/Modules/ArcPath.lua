local ArcPath = {}

local function isFiniteNumber(p: number): boolean -- 8 equivalent calls inferred from this helper
	return p == p and p > -1e999 and p < 1e999
end

local function safeUnit(vector3: Vector3)
	if not isFiniteNumber(vector3.X) then -- inferred equivalent call
		return Vector3.new(0, 0, 0)
	end

	if isFiniteNumber(vector3.Y) and isFiniteNumber(vector3.Z) then -- inferred equivalent call
		local magnitude = vector3.Magnitude

		if isFiniteNumber(magnitude) and not (magnitude <= 1e-6) then -- inferred equivalent call
			return vector3 / magnitude
		end

		return Vector3.new(0, 0, 0)
	end

	return Vector3.new(0, 0, 0)
end

local function makeArc(vector3: Vector3, vector3_2: Vector3, endPoint: Vector3)
	local vector = safeUnit(vector3_2)

	if vector.Magnitude < 1e-6 then
		return {
			isLine = true,
			startPoint = vector3,
			endPoint = endPoint,
			center = vector3,
			radius = 0,
			basisX = Vector3.new(0, 0, 0),
			basisY = Vector3.new(0, 0, 0),
			sweepAngle = 0
		}
	end

	local vector2 = safeUnit(vector:Cross(endPoint - vector3))

	if vector2.Magnitude < 1e-6 then
		return {
			isLine = true,
			startPoint = vector3,
			endPoint = endPoint,
			center = vector3,
			radius = 0,
			basisX = Vector3.new(0, 0, 0),
			basisY = Vector3.new(0, 0, 0),
			sweepAngle = 0
		}
	end

	local v = safeUnit(vector2:Cross(vector))

	if v.Magnitude < 1e-6 then
		return {
			isLine = true,
			startPoint = vector3,
			endPoint = endPoint,
			center = vector3,
			radius = 0,
			basisX = Vector3.new(0, 0, 0),
			basisY = Vector3.new(0, 0, 0),
			sweepAngle = 0
		}
	end

	local vector4 = vector3 - endPoint
	local dot = vector4:Dot(v)

	if math.abs(dot) < 1e-6 then
		return {
			isLine = true,
			startPoint = vector3,
			endPoint = endPoint,
			center = vector3,
			radius = 0,
			basisX = Vector3.new(0, 0, 0),
			basisY = Vector3.new(0, 0, 0),
			sweepAngle = 0
		}
	end

	local v2 = -vector4:Dot(vector4) / (2 * dot)

	if not isFiniteNumber(v2) then -- inferred equivalent call
		return {
			isLine = true,
			startPoint = vector3,
			endPoint = endPoint,
			center = vector3,
			radius = 0,
			basisX = Vector3.new(0, 0, 0),
			basisY = Vector3.new(0, 0, 0),
			sweepAngle = 0
		}
	end

	local center = vector3 + v * v2
	local radius = math.abs(v2)

	local basisX = safeUnit(vector3 - center)
	local vector5 = safeUnit(vector2:Cross(basisX))

	if basisX.Magnitude < 1e-6 or vector5.Magnitude < 1e-6 then
		return {
			isLine = true,
			startPoint = vector3,
			endPoint = endPoint,
			center = vector3,
			radius = 0,
			basisX = Vector3.new(0, 0, 0),
			basisY = Vector3.new(0, 0, 0),
			sweepAngle = 0
		}
	end

	if vector5:Dot(vector) < 0 then
		vector5 = -vector5
	end

	local vector6 = endPoint - center
	return {
		isLine = false,
		startPoint = vector3,
		endPoint = endPoint,
		center = center,
		radius = radius,
		basisX = basisX,
		basisY = vector5,
		sweepAngle = math.atan2(vector6:Dot(vector5), (vector6:Dot(basisX))) % 6.283185307179586
	}
end

local function getArcPoint(data, p: number)
	if data.isLine then
		return data.startPoint:Lerp(data.endPoint, p)
	end

	local v = data.sweepAngle * p

	return data.center + data.basisX * (data.radius * math.cos(v)) + data.basisY * (data.radius * math.sin(v))
end

local function getArcTangent(arc, p: number) -- 1 equivalent call inferred from this helper
	if arc.isLine then
		return (safeUnit(arc.endPoint - arc.startPoint))
	end

	local v = arc.sweepAngle * p

	return (safeUnit(arc.basisX * -math.sin(v) + arc.basisY * math.cos(v)))
end

local function createBiarc(vector3: Vector3, vector3_2: Vector3, endPoint: Vector3, vector3_3: Vector3)
	local vector = endPoint - vector3
	local v = safeUnit(vector)

	local vector2 = safeUnit(vector3_2)
	local v2 = safeUnit(vector3_3)

	if vector2.Magnitude < 1e-6 then
		vector2 = v
	end

	if not (v2.Magnitude < 1e-6) then
		v = v2
	end

	local v3 = vector2 + v
	local v4 = 2 * (1 - vector2:Dot(v))

	local dot = vector:Dot(v3)
	local dot2 = vector:Dot(vector)
	local v5

	if v4 < 1e-6 then
		local dot3 = vector:Dot(v)

		if math.abs(dot3) > 1e-6 then
			v5 = dot2 / (4 * dot3)
		else
			v5 = not (dot2 > 0) and 0 or math.sqrt(dot2) / 2
		end
	else
		v5 = (-dot + math.sqrt((math.max(0, dot * dot + v4 * dot2)))) / v4
	end

	if not isFiniteNumber(v5) or v5 < 0 then -- inferred equivalent call
		v5 = not (dot2 > 0) and 0 or math.sqrt(dot2) / 2
	end

	local v6 = (vector3 + endPoint + (vector2 - v) * v5) * 0.5

	local arc = makeArc(vector3, vector2, v6)

	return arc, makeArc(v6, getArcTangent(arc, 1), endPoint) -- inferred equivalent call
end

local function computeSegmentTangents(list, vector3: Vector3, vector3_2: Vector3)
	local count = #list
	local result = table.create(count)
	local result2 = table.create(count)
	local v = safeUnit(list[2] - list[1])
	local v2 = safeUnit(list[count] - list[count - 1])

	result[1] = safeUnit(vector3)
	result2[count] = safeUnit(vector3_2)

	if result[1].Magnitude < 1e-6 then
		result[1] = v
	end

	if result2[count].Magnitude < 1e-6 then
		result2[count] = v2
	end

	for i = 2, count - 1 do
		local v3 = safeUnit(list[i] - list[i - 1])
		local v4 = safeUnit(list[i + 1] - list[i])
		local v5 = v3 + v4

		if v3.Magnitude < 1e-6 then
			v3 = v4
		end

		if v4.Magnitude < 1e-6 then
			v4 = v3
		end

		if v5.Magnitude < 1e-6 then
			result2[i] = v3
			result[i] = v4
		else
			local v6 = safeUnit(v5)

			result2[i] = v6
			result[i] = v6
		end
	end

	return result, result2
end

local class = {}
class.__index = class

function ArcPath.new(list, vector3: Vector3, vector3_2: Vector3, options)
	local v = options or {}
	local resolution = math.max(2, (math.floor(v.Resolution or 200)))
	local v2 = math.max(1e-6, v.ArcAngleStep or 0.1)

	local count = #list
	assert(count >= 2, "ArcPath.new needs at least 2 points")

	local v3, v4 = computeSegmentTangents(list, vector3, vector3_2)

	local v5 = { list[1] }
	local v6 = table.create(count)

	v6[1] = 1

	local minRadius = options and options.MinRadius or 1e999

	for i = 1, count - 1 do
		local biarc, v7 = createBiarc(list[i], v3[i], list[i + 1], v4[i + 1])

		for _, v8 in { biarc, v7 } do
			if not v8.isLine then
				minRadius = math.min(minRadius, v8.radius)
			end

			local v9 = v8.isLine and 1 or math.max(6, (math.ceil(v8.sweepAngle / v2)))

			for j = 1, v9 do
				table.insert(v5, getArcPoint(v8, j / v9))
			end
		end

		v6[i + 1] = #v5
	end

	local count2 = #v5
	local v7 = table.create(count2)

	v7[1] = 0

	for i = 2, count2 do
		v7[i] = v7[i - 1] + (v5[i] - v5[i - 1]).Magnitude
	end

	local v8 = v7[count2]
	local length = not isFiniteNumber(v8) and 0 or v8 -- inferred equivalent call
	local waypointT = table.create(count)

	for i = 1, count do
		local v9

		if length > 1e-6 then
			v9 = v7[v6[i]] / length
		else
			v9 = (i - 1) / (count - 1)
		end

		waypointT[i] = v9
	end

	local positions = table.create(resolution + 1)

	if length < 1e-6 then
		for i = 0, resolution do
			positions[i + 1] = v5[1]
		end
	else
		local v9 = 1

		for i = 0, resolution do
			local v10 = i / resolution * length

			while v9 < count2 - 1 and v7[v9 + 1] < v10 do
				v9 += 1
			end

			local v11 = v7[v9 + 1] - v7[v9]

			local v12 = not (v11 > 1e-6) and 0 or (v10 - v7[v9]) / v11

			positions[i + 1] = v5[v9]:Lerp(v5[v9 + 1], v12)
		end

		positions[resolution + 1] = v5[count2]
	end

	local directions = table.create(resolution + 1)

	for i = 1, resolution + 1 do
		directions[i] = safeUnit(positions[math.min(resolution + 1, i + 1)] - positions[math.max(1, i - 1)])
	end

	return (setmetatable({
		Length = length,
		MinRadius = minRadius == 1e999 and 0 or minRadius,
		WaypointT = waypointT,
		_resolution = resolution,
		_positions = positions,
		_directions = directions
	}, class))
end

local function getLookupValues(list, resolution: number, value: number)
	local v = (not isFiniteNumber(value) and 0 or math.clamp(value, 0, 1)) * resolution -- inferred equivalent call
	local v2 = math.floor(v)
	local v3 = list[#list] or Vector3.new(0, 0, 0)

	if resolution <= v2 then
		local v4 = list[resolution + 1] or v3

		return v4, v4, 0
	end

	local v4 = math.max(1, v2 + 1)
	local v5 = math.min(v4 + 1, resolution + 1)
	local v6 = list[v4] or v3

	return v6, list[v5] or v6, v - v2
end

function class:get(p: number)
	local lookupValues, v, v2 = getLookupValues(self._positions, self._resolution, p)

	return lookupValues:Lerp(v, v2)
end

function class:getDirection(p: number)
	local lookupValues, v, v2 = getLookupValues(self._directions, self._resolution, p)

	return (safeUnit(lookupValues:Lerp(v, v2)))
end

function class:getCFrame(p: number)
	local v = self:get(p)
	local direction = self:getDirection(p)

	if direction.Magnitude < 1e-6 then
		return CFrame.new(v)
	end

	return CFrame.lookAt(v, v + direction)
end

function class.getWaypointT(p, p2: number)
	return p.WaypointT[p2]
end

function class:destroy()
	self._positions = nil
	self._directions = nil
	self.WaypointT = nil

	setmetatable(self, nil)
end

return ArcPath