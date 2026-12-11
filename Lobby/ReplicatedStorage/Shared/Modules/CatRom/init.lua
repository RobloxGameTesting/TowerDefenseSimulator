local Spline = require(script.Spline)

local CatRom = {}
CatRom.__index = CatRom

local function FuzzyEq(vector, data)
	local typeName = typeof(vector)

	if typeName == "number" then
		return vector == data or math.abs(vector - data) <= (math.abs(vector) + 1) * 0.0001
	elseif typeName == "Vector3" then
		return vector:FuzzyEq(data, 0.0001)
	end

	if typeName == "Vector2" then
		local x = vector.X
		local x2 = data.X
		local y = vector.Y
		local y2 = data.Y
		return x == x2
			or math.abs(x - x2) <= (math.abs(x) + 1) * 0.0001 and y == y2
			or math.abs(y - y2) <= (math.abs(y) + 1) * 0.0001
	elseif typeName == "CFrame" then
		return vector.Position:FuzzyEq(data.Position, 0.0001)
			and vector.RightVector:FuzzyEq(data.RightVector, 0.0001)
			and vector.UpVector:FuzzyEq(data.UpVector, 0.0001)
			and vector.LookVector:FuzzyEq(data.LookVector, 0.0001)
	else
		return false
	end
end

local function CFrameToQuaternion(cframe)
	local axisAngle, v = cframe:ToAxisAngle()
	local v2 = v / 2
	local v3 = math.sin(v2) * axisAngle
	return { math.cos(v2), v3.X, v3.Y, v3.Z }
end

local function ToTransform(cframe, typeName)
	if typeName == "Vector2" or typeName == "Vector3" then
		return { cframe }
	end

	if typeName ~= "CFrame" then
		return nil
	end

	local position = cframe.Position
	local axisAngle, v = cframe:ToAxisAngle()
	local v2 = v / 2
	local v3 = math.sin(v2) * axisAngle
	return {
		position,
		{ math.cos(v2), v3.X, v3.Y, v3.Z }
	}
end

function CatRom:Destroy()
	self.splines = nil
	self.domains = nil
	setmetatable(self, nil)
end

function CatRom.new(list, value: number?, value2: number?)
	local alpha = value or 0.5
	local tension = value2 or 0

	assert(type(list) == "table", "Points must be a table")
	assert(type(alpha) == "number", "Alpha must be a number")
	assert(type(tension) == "number", "Tension must be a number")
	assert(#list > 0, "Points table cannot be empty")
	local typeName = typeof(list[1])
	assert(
		typeName == "Vector2" or typeName == "Vector3" or typeName == "CFrame",
		"Points must be a table of Vector2s, Vector3s, or CFrames"
	)

	for _, item in ipairs(list) do
		assert(typeof(item) == typeName, "All points must have the same type")
	end

	local v = list[1]
	local v2 = { v }
	local v3 = 2

	for i = 2, #list do
		local item = list[i]

		if FuzzyEq(item, v) then
			continue
		end

		v2[v3] = item
		v3 += 1
		v = item
	end

	local count = #v2

	if count == 1 then
		return (setmetatable({
			alpha = alpha,
			tension = tension,
			splines = { Spline.fromPoint(ToTransform(v2[1], typeName)) },
			domains = { 0 },
			length = 0
		}, CatRom))
	end

	local v4 = v2[1]
	local v5 = v2[count]
	local v6, v7

	if FuzzyEq(v4, v5) then
		v6 = v2[count - 1]
		v7 = v2[2]
	else
		v6 = v2[2]:Lerp(v4, 2)
		v7 = v2[count - 1]:Lerp(v5, 2)
	end

	if count == 2 then
		local v8 = Spline.fromLine(
			ToTransform(v6, typeName),
			ToTransform(v4, typeName),
			ToTransform(v5, typeName),
			ToTransform(v7, typeName)
		)

		return (setmetatable({
			alpha = alpha,
			tension = tension,
			splines = { v8 },
			domains = { 0 },
			length = v8.length
		}, CatRom))
	end

	local v8 = count - 1
	local splines = table.create(v8)

	local toTransform = ToTransform(v6, typeName)
	local toTransform2 = ToTransform(v4, typeName)
	local toTransform3 = ToTransform(v2[2], typeName)
	local toTransform4 = ToTransform(v2[3] or v7, typeName)

	splines[1] = Spline.new(toTransform, toTransform2, toTransform3, toTransform4, alpha, tension)
	local v9 = 0 + splines[1].length

	for i = 1, count - 3 do
		local toTransform5 = ToTransform(v2[i + 3], typeName)

		local v10 = Spline.new(toTransform2, toTransform3, toTransform4, toTransform5, alpha, tension)
		v9 += v10.length
		splines[i + 1] = v10
		toTransform2 = toTransform3
		toTransform3 = toTransform4
		toTransform4 = toTransform5
	end

	splines[v8] = Spline.new(toTransform2, toTransform3, toTransform4, ToTransform(v7, typeName), alpha, tension)
	local length = v9 + splines[v8].length

	local domains = table.create(v8 - 1)
	local total = 0

	for i, v10 in ipairs(splines) do
		domains[i] = total / length
		total += v10.length
	end

	return (setmetatable({
		alpha = alpha,
		tension = tension,
		splines = splines,
		domains = domains,
		length = length
	}, CatRom))
end

function CatRom:GetSplineFromT(p: number)
	local splines = self.splines
	local domains = self.domains
	local count = #splines

	if count == 1 then
		return splines[1], p
	end

	if p < 0 then
		return splines[1], p / domains[1], 1
	end

	if p == 0 then
		return splines[1], 0, 1
	elseif p == 1 then
		return splines[count], 1, count
	end

	if p > 1 then
		return splines[count], (p - domains[count]) / (1 - domains[count]), count
	end

	local v = count + 1
	local v2 = 1

	while v2 <= v do
		local v3 = math.floor((v2 + v) / 2)
		local domain = domains[v3]

		if domain <= p then
			local v4 = v3 == count and 1 or domains[v3 + 1]

			if p <= v4 then
				return splines[v3], (p - domain) / (v4 - domain), v3
			end

			v2 = v3 + 1
		else
			v = v3 - 1
		end
	end

	error("Failed to get spline from t")
end

function CatRom.PrecomputeArcLengthParams(p, p2: number?)
	local v = p2 and math.max(1, (math.round(p2))) or 16

	for _, spline in ipairs(p.splines) do
		spline:_PrecomputeArcLengthParams(v)
	end
end

function CatRom:SolveLength(value: number?, value2: number?)
	value = value or 0
	value2 = value2 or 1

	if value == 0 and value2 == 1 then
		return self.length
	end

	local splineFromT, v, v2 = self:GetSplineFromT(value)
	local splineFromT2, v3, v4 = self:GetSplineFromT(value2)

	local solveLength = splineFromT:SolveLength(v, 1)
	local solveLength2 = splineFromT2:SolveLength(0, v3)
	local total = 0

	for i = v2 + 1, v4 - 1 do
		total += self.splines[i].length
	end

	return solveLength + total + solveLength2
end

function CatRom:SolveUniformLength(value: number?, value2: number?)
	value = value or 0
	value2 = value2 or 1

	if value == 0 and value2 == 1 then
		return self.length
	end

	local splineFromT, v, v2 = self:GetSplineFromT(value)
	local splineFromT2, v3, v4 = self:GetSplineFromT(value2)

	local solveUniformLength = splineFromT:SolveUniformLength(v, 1)
	local solveUniformLength2 = splineFromT2:SolveUniformLength(0, v3)
	local total = 0

	for i = v2 + 1, v4 - 1 do
		total += self.splines[i].length
	end

	return solveUniformLength + total + solveUniformLength2
end

function CatRom:SolvePosition(p: number)
	local splineFromT, v = self:GetSplineFromT(p)
	return splineFromT:SolvePosition(v)
end

function CatRom:SolveVelocity(p: number)
	local splineFromT, v = self:GetSplineFromT(p)
	return splineFromT:SolveVelocity(v)
end

function CatRom:SolveAcceleration(p: number)
	local splineFromT, v = self:GetSplineFromT(p)
	return splineFromT:SolveAcceleration(v)
end

function CatRom:SolveTangent(p: number)
	local splineFromT, v = self:GetSplineFromT(p)
	return splineFromT:SolveTangent(v)
end

function CatRom:SolveNormal(p: number)
	local splineFromT, v = self:GetSplineFromT(p)
	return splineFromT:SolveNormal(v)
end

function CatRom:SolveBinormal(p: number)
	local splineFromT, v = self:GetSplineFromT(p)
	return splineFromT:SolveBinormal(v)
end

function CatRom:SolveCurvature(p: number)
	local splineFromT, v = self:GetSplineFromT(p)
	return splineFromT:SolveCurvature(v)
end

function CatRom:SolveCFrame(p: number)
	local splineFromT, v = self:GetSplineFromT(p)
	return splineFromT:SolveCFrame(v)
end

function CatRom:SolveRotCFrame(p: number)
	local splineFromT, v = self:GetSplineFromT(p)
	return splineFromT:SolveRotCFrame(v)
end

function CatRom:SolveUniformPosition(p: number)
	local splineFromT, v = self:GetSplineFromT(p)
	return splineFromT:SolveUniformPosition(v)
end

function CatRom:SolveUniformVelocity(p: number)
	local splineFromT, v = self:GetSplineFromT(p)
	return splineFromT:SolveUniformVelocity(v)
end

function CatRom:SolveUniformAcceleration(p: number)
	local splineFromT, v = self:GetSplineFromT(p)
	return splineFromT:SolveUniformAcceleration(v)
end

function CatRom:SolveUniformTangent(p: number)
	local splineFromT, v = self:GetSplineFromT(p)
	return splineFromT:SolveUniformTangent(v)
end

function CatRom:SolveUniformNormal(p: number)
	local splineFromT, v = self:GetSplineFromT(p)
	return splineFromT:SolveUniformNormal(v)
end

function CatRom:SolveUniformBinormal(p: number)
	local splineFromT, v = self:GetSplineFromT(p)
	return splineFromT:SolveUniformBinormal(v)
end

function CatRom:SolveUniformCurvature(p: number)
	local splineFromT, v = self:GetSplineFromT(p)
	return splineFromT:SolveUniformCurvature(v)
end

function CatRom:SolveUniformCFrame(p: number)
	local splineFromT, v = self:GetSplineFromT(p)
	return splineFromT:SolveUniformCFrame(v)
end

function CatRom:SolveUniformRotCFrame(p: number)
	local splineFromT, v = self:GetSplineFromT(p)
	return splineFromT:SolveUniformRotCFrame(v)
end

return CatRom