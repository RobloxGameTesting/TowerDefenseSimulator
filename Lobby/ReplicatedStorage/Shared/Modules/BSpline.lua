local BSpline = {}
BSpline.__index = BSpline

local function createOpenUniformKnots(p: number, p2: number)
	local v = p + p2 + 1
	local openUniformKnots = table.create(v)

	for i = 1, v do
		if i <= p2 + 1 then
			openUniformKnots[i] = 0
		elseif p + 1 <= i then
			openUniformKnots[i] = 1
		else
			openUniformKnots[i] = (i - p2 - 1) / (p - p2)
		end
	end

	return openUniformKnots
end

function BSpline.new(list, p: number?, value: number?)
	assert(#list >= 2, "BSpline requires at least two control points")

	local degree = p or math.min(3, #list - 1)
	assert(degree % 1 == 0, "BSpline degree must be an integer")
	assert(degree >= 1, "BSpline degree must be at least one")
	assert(degree < #list, "BSpline degree must be less than the control point count")

	local arcLengthSamples = value or 80
	assert(arcLengthSamples % 1 == 0, "BSpline arc-length samples must be an integer")
	assert(arcLengthSamples >= 2, "BSpline requires at least two arc-length samples")
	local openUniformKnots = createOpenUniformKnots(#list, degree)

	local self = setmetatable({}, BSpline)
	self.Points = table.clone(list)
	self.Degree = degree
	self.Knots = openUniformKnots
	self.ArcLengths = {}
	self.ArcLengthSamples = arcLengthSamples
	self.Length = 0
	self:BuildArcLengthTable(arcLengthSamples)

	return self
end

function BSpline:_FindSpan(p: number)
	local v = #self.Points - 1

	if p >= 1 then
		return v
	end

	for i = self.Degree, v do
		if self.Knots[i + 1] <= p and p < self.Knots[i + 2] then
			return i
		end
	end

	return self.Degree
end

function BSpline:SolvePosition(value: number)
	value = math.clamp(value, 0, 1)

	if value == 0 then
		return self.Points[1]
	elseif value == 1 then
		return self.Points[#self.Points]
	end

	local degree = self.Degree
	local span = self:_FindSpan(value)
	local v = table.create(degree + 1)

	for i = 0, degree do
		v[i + 1] = self.Points[span - degree + i + 1]
	end

	for i = 1, degree do
		for j = degree, i, -1 do
			local v2 = span - degree + j
			local knot = self.Knots[v2 + 1]
			local v3 = self.Knots[v2 + degree - i + 2] - knot
			local v4 = not (v3 > 1e-6) and 0 or (value - knot) / v3
			v[j + 1] = v[j]:Lerp(v[j + 1], v4)
		end
	end

	return v[degree + 1]
end

function BSpline:SolveTangent(value: number)
	local v = math.clamp(value, 0, 1)
	local v2 = math.max(0, v - 0.0001)
	local v3 = self:SolvePosition((math.min(1, v + 0.0001))) - self:SolvePosition(v2)

	if v3.Magnitude > 1e-6 then
		return v3.Unit
	end

	return Vector3.new(0, 0, 0)
end

function BSpline:BuildArcLengthTable(p: number?)
	local arcLengthSamples = p or self.ArcLengthSamples
	assert(arcLengthSamples % 1 == 0, "BSpline arc-length samples must be an integer")
	assert(arcLengthSamples >= 2, "BSpline requires at least two arc-length samples")

	self.ArcLengthSamples = arcLengthSamples
	self.ArcLengths = table.create(arcLengthSamples + 1)
	self.ArcLengths[1] = 0
	self.Length = 0

	local v = self:SolvePosition(0)

	for i = 1, arcLengthSamples do
		local solvePosition = self:SolvePosition(i / arcLengthSamples)
		self.Length += (solvePosition - v).Magnitude
		self.ArcLengths[i + 1] = self.Length
		v = solvePosition
	end
end

function BSpline:_Reparameterize(value: number)
	local v = math.clamp(value, 0, 1)

	if v == 0 or self.Length <= 1e-6 then
		return 0
	end

	if v == 1 then
		return 1
	end

	local v2 = v * self.Length

	local v3 = #self.ArcLengths
	local v4 = 2

	while v4 <= v3 do
		local v5 = math.floor((v4 + v3) / 2)

		if self.ArcLengths[v5] < v2 then
			v4 = v5 + 1
		else
			v3 = v5 - 1
		end
	end

	local v5 = math.clamp(v4, 2, #self.ArcLengths)
	local v6 = v5 - 1
	local arcLength = self.ArcLengths[v6]
	local v7 = self.ArcLengths[v5] - arcLength

	local v8 = not (v7 > 1e-6) and 0 or (v2 - arcLength) / v7

	return (v6 - 1 + v8) / self.ArcLengthSamples
end

function BSpline:SolveUniformPosition(p: number)
	return self:SolvePosition(self:_Reparameterize(p))
end

function BSpline:SolveUniformTangent(p: number)
	return self:SolveTangent(self:_Reparameterize(p))
end

function BSpline:GetUniformProgress(value: number)
	local v = math.clamp(value, 0, 1)

	if v == 0 or self.Length <= 1e-6 then
		return 0
	end

	if v == 1 then
		return 1
	end

	local v2 = math.floor(v * self.ArcLengthSamples)
	local v3 = v2 / self.ArcLengthSamples
	local arcLength = self.ArcLengths[v2 + 1]

	if v3 < v then
		arcLength += (self:SolvePosition(v) - self:SolvePosition(v3)).Magnitude
	end

	return (math.clamp(arcLength / self.Length, 0, 1))
end

function BSpline.SolveLength(p)
	return p.Length
end

function BSpline:Destroy()
	self.Points = {}
	self.Knots = {}
	self.ArcLengths = {}
	self.Length = 0
end

return BSpline