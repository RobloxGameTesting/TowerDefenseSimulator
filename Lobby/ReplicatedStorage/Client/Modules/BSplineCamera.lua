local BSplineCamera = {}
BSplineCamera.__index = BSplineCamera

local function isFiniteNumber(p: number): boolean -- 1 equivalent call inferred from this helper
	return p == p and p > -1e999 and p < 1e999
end

local function isFiniteCFrame(cframe: CFrame): boolean
	for _, v in { cframe:GetComponents() } do
		if not isFiniteNumber(v) then -- inferred equivalent call
			return false
		end
	end

	return true
end

local function copyAndValidatePoints(list)
	assert(type(list) == "table", "Points must be a table")
	assert(#list > 0, "Points table cannot be empty")

	local result = table.create(#list)

	for k, item in list do
		assert(typeof(item) == "CFrame", `Point {k} must be a CFrame`)
		assert(isFiniteCFrame(item), `Point {k} must contain finite values`)
		result[k] = item
	end

	return result
end

local function buildUniformParameters(p: number)
	if p == 1 then
		return { 0 }
	end

	local result = table.create(p)

	for i = 1, p do
		result[i] = (i - 1) / (p - 1)
	end

	return result
end

local function unwrapDegrees(p: number, p2: number) -- 3 equivalent calls inferred from this helper
	return p2 + (p - p2 + 180) % 360 - 180
end

local function unwrapRotations(vector3s)
	local result = table.create(#vector3s)

	for k, item in vector3s do
		if k == 1 then
			result[1] = item
		else
			local v = result[k - 1]
			result[k] = Vector3.new(unwrapDegrees(item.X, v.X), unwrapDegrees(item.Y, v.Y), unwrapDegrees(item.Z, v.Z)) -- inferred equivalent call
		end
	end

	return result
end

local function cframesToValues(list)
	local vector3s = table.create(#list)

	for k, cframe in list do
		local orientation, v, v2 = cframe:ToOrientation()
		vector3s[k] = Vector3.new(math.deg(orientation), math.deg(v), (math.deg(v2)))
	end

	local v = unwrapRotations(vector3s)

	local result = table.create(#list)

	for k, item in list do
		result[k] = { position = item.Position, rotationDegrees = v[k] }
	end

	return result
end

local function valueToCFrame(p) -- 2 equivalent calls inferred from this helper
	return CFrame.new(p.position) * CFrame.fromOrientation(
		math.rad(p.rotationDegrees.X),
		math.rad(p.rotationDegrees.Y),
		(math.rad(p.rotationDegrees.Z))
	)
end

local function scaleValue(p, p2: number) -- 3 equivalent calls inferred from this helper
	return {
		position = p.position * p2,
		rotationDegrees = p.rotationDegrees * p2
	}
end

local function subtractValues(p, p2) -- 2 equivalent calls inferred from this helper
	return {
		position = p.position - p2.position,
		rotationDegrees = p.rotationDegrees - p2.rotationDegrees
	}
end

local function lerpValues(p, p2, p3: number) -- 1 equivalent call inferred from this helper
	return {
		position = p.position:Lerp(p2.position, p3),
		rotationDegrees = p.rotationDegrees:Lerp(p2.rotationDegrees, p3)
	}
end

local function buildKnots(uniformParameters, p: number)
	local count = #uniformParameters
	local v = count + p + 1
	local knots = table.create(v, 0)

	for i = count + 1, v do
		knots[i] = 1
	end

	for i = 1, count - p - 1 do
		local total = 0

		for j = i + 1, i + p do
			total += uniformParameters[j]
		end

		knots[p + 1 + i] = total / p
	end

	return knots
end

local function getBasis(list, p: number, item: number)
	local v = #list - p - 1
	local v2 = math.clamp(item, 0, 1)

	if v2 >= 1 then
		local v3 = table.create(v, 0)
		v3[v] = 1
		return v3
	else
		local result = table.create(#list - 1, 0)

		for i = 1, #result do
			if list[i] <= v2 and v2 < list[i + 1] then
				result[i] = 1
			end
		end

		for i = 1, p do
			local v3 = table.create(#result - 1, 0)

			for j = 1, #v3 do
				local v4 = list[j + i] - list[j]
				local v5 = list[j + i + 1] - list[j + 1]

				v3[j] = (not (v4 > 1e-8) and 0 or (v2 - list[j]) / v4 * result[j]) + (not (v5 > 1e-8) and 0 or (list[j + i + 1] - v2) / v5 * result[j + 1])
			end

			result = v3
		end

		return result
	end
end

local function solveControls(list, clone, p: number)
	local count = #clone

	for i = 1, count - 1 do
		local v = list[i][i]
		assert(math.abs(v) > 1e-8, "Could not solve B-spline controls for these points")

		for j = i + 1, math.min(count, i + p) do
			local v2 = list[j][i]

			if not (math.abs(v2) > 1e-8) then
				continue
			end

			local v3 = v2 / v
			list[j][i] = 0

			for k = i + 1, math.min(count, i + p) do
				list[j][k] -= v3 * list[i][k]
			end

			clone[j] = subtractValues(clone[j], scaleValue(clone[i], v3)) -- inferred equivalent call
		end
	end

	local result = table.create(count)

	for i = count, 1, -1 do
		local v = list[i][i]
		assert(math.abs(v) > 1e-8, "Could not solve B-spline controls for these points")

		local item = clone[i]

		for j = i + 1, math.min(count, i + p) do
			item = subtractValues(item, scaleValue(result[j], list[i][j])) -- inferred equivalent call
		end

		result[i] = scaleValue(item, 1 / v) -- inferred equivalent call
	end

	return result
end

local function buildInterpolatingControls(list, uniformParameters, p: number, knots)
	local v = table.create(#list)

	for k, item in uniformParameters do
		v[k] = getBasis(knots, p, item)
	end

	return solveControls(v, table.clone(list), p)
end

local function findSpan(knots, degree: number, p: number, p2: number)
	if p2 >= 1 then
		return p
	end

	local v = degree + 1
	local v2 = p

	while v <= v2 do
		local v3 = math.floor((v + v2) / 2)

		if p2 < knots[v3] then
			v2 = v3 - 1
		elseif knots[v3 + 1] <= p2 then
			v = v3 + 1
		else
			return v3
		end
	end

	return p
end

local function solveValue(data, value: number)
	local v = math.clamp(value, 0, 1)

	if #data.controls == 1 then
		return data.controls[1]
	end

	local span = findSpan(data.knots, data.degree, #data.controls, v)
	local v2 = table.create(data.degree + 1)

	for i = 0, data.degree do
		v2[i + 1] = data.controls[span - data.degree + i]
	end

	for i = 1, data.degree do
		for j = data.degree, i, -1 do
			local v3 = span - data.degree + j
			local v4 = data.knots[span + j - i + 1] - data.knots[v3]

			local v5 = not (v4 > 1e-8) and 0 or (v - data.knots[v3]) / v4

			local v6 = j + 1
			v2[v6] = lerpValues(v2[j], v2[j + 1], v5) -- inferred equivalent call
		end
	end

	return v2[data.degree + 1]
end

local function getParameterAtDistance(p, value: number)
	local v = math.clamp(value, 0, 1)

	if v <= 0 then
		return 0
	end

	if v >= 1 then
		return 1
	end

	if p.length <= 1e-8 then
		return v
	end

	local v2 = v * p.length
	local arcLengthSamples = p._arcLengthSamples

	local v3 = #arcLengthSamples
	local v4 = 2

	while v4 < v3 do
		local v5 = math.floor((v4 + v3) / 2)

		if arcLengthSamples[v5].length < v2 then
			v4 = v5 + 1
		else
			v3 = v5
		end
	end

	local arcLengthSample = arcLengthSamples[v4]
	local arcLengthSample2 = arcLengthSamples[v4 - 1]
	local v5 = arcLengthSample.length - arcLengthSample2.length

	local v6 = not (v5 > 1e-8) and 0 or (v2 - arcLengthSample2.length) / v5

	return (math.lerp(arcLengthSample2.parameter, arcLengthSample.parameter, v6))
end

function BSplineCamera.new(p, mode: string?, value: number?)
	mode = mode or "Points"
	assert(mode == "Points" or mode == "ControlPoints", "Mode must be \"Points\" or \"ControlPoints\"")

	local points = copyAndValidatePoints(p)
	local controls = cframesToValues(points)

	value = value or 3

	local v = type(value) == "number" and value % 1 == 0 and value >= 1
	assert(v, "Degree must be a positive integer")

	local v2 = math.min(value, #points - 1)

	local degree = #points == 1 and 0 or v2

	local uniformParameters = buildUniformParameters(#points)
	local knots = buildKnots(uniformParameters, degree)

	if mode == "Points" then
		controls = buildInterpolatingControls(controls, uniformParameters, degree, knots)
	end

	local self = setmetatable({
		mode = mode,
		points = points,
		controls = controls,
		degree = degree,
		knots = knots,
		domains = uniformParameters,
		length = 0,
		_arcLengthSamples = {}
	}, BSplineCamera)

	self:PrecomputeArcLengthParams((math.max((#controls - 1) * 32, 32)))
	return self
end

function BSplineCamera:PrecomputeArcLengthParams(p: number?)
	local v = p or math.max((#self.controls - 1) * 32, 32)
	assert(type(v) == "number", "Number of intervals must be a number")
	local v2 = math.max(1, (math.round(v)))

	local arcLengthSamples = table.create(v2 + 1)
	local v3 = nil
	local total = 0

	for i = 0, v2 do
		local parameter = i / v2
		local position = solveValue(self, parameter).position

		if v3 then
			total += (position - v3).Magnitude
		end

		arcLengthSamples[i + 1] = { length = total, parameter = parameter }
		v3 = position
	end

	self._arcLengthSamples = arcLengthSamples
	self.length = total
end

function BSplineCamera:Solve(p: number)
	return self:SolveCFrame(p)
end

function BSplineCamera:SolveUniform(p: number)
	return self:SolveUniformCFrame(p)
end

function BSplineCamera:SolveCFrame(value: number)
	assert(type(value) == "number", "Parameter must be a number")
	return valueToCFrame(solveValue(self, value)) -- inferred equivalent call
end

function BSplineCamera:SolveUniformCFrame(value: number)
	assert(type(value) == "number", "Alpha must be a number")
	return valueToCFrame(solveValue(self, getParameterAtDistance(self, value))) -- inferred equivalent call
end

function BSplineCamera.GetUniformParameter(p, value: number)
	assert(type(value) == "number", "Alpha must be a number")
	return getParameterAtDistance(p, value)
end

function BSplineCamera.SolvePosition(p, value: number)
	assert(type(value) == "number", "Parameter must be a number")
	return solveValue(p, value).position
end

function BSplineCamera.SolveUniformPosition(p, value: number)
	assert(type(value) == "number", "Alpha must be a number")
	return solveValue(p, getParameterAtDistance(p, value)).position
end

function BSplineCamera:SolveVelocity(value: number)
	assert(type(value) == "number", "Parameter must be a number")
	local v = math.clamp(value, 0, 1)

	local v2 = math.max(0, v - 0.0001)
	local v3 = math.min(1, v + 0.0001)
	local v4 = v3 - v2

	if v4 <= 1e-8 then
		return Vector3.new(0, 0, 0)
	end

	return (solveValue(self, v3).position - solveValue(self, v2).position) / v4
end

function BSplineCamera:SolveTangent(p: number)
	local solveVelocity = self:SolveVelocity(p)

	if solveVelocity.Magnitude > 1e-8 then
		return solveVelocity.Unit
	end

	return Vector3.new(0, 0, 0)
end

return BSplineCamera