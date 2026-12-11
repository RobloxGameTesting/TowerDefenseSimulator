--!native
local GaussLegendre = require(script.Parent.GaussLegendre)
local Squad = require(script.Parent.Squad)

local Spline = {}
Spline.__index = Spline

function Spline.new(list, list2, list3, list4, p, p2)
	local item = list[1]
	local item2 = list2[1]
	local item3 = list3[1]
	local item4 = list4[1]

	local v = item2 - item
	local v2 = item3 - item2
	local v3 = item4 - item3

	local v4 = v.Magnitude ^ p + 0
	local v5 = v2.Magnitude ^ p + v4
	local v6 = v3.Magnitude ^ p + v5

	local v7 = (1 - p2) * (v5 - v4)

	local v8 = v7 * (v / (v4 - 0) - (item3 - item) / (v5 - 0) + v2 / (v5 - v4))
	local v9 = v7 * (v2 / (v5 - v4) - (item4 - item2) / (v6 - v4) + v3 / (v6 - v5))

	local v10 = 2 * -v2 + v8 + v9
	local v11 = 3 * v2 - 2 * v8 - v9

	local self = setmetatable({
		rot0 = list[2],
		rot1 = list2[2],
		rot2 = list3[2],
		rot3 = list4[2],
		length = nil,
		a = v10,
		b = v11,
		c = v8,
		d = item2,
		arcLengthParamsLUT = nil
	}, Spline)

	self.length = self:SolveLength()

	return self
end

function Spline.fromPoint(list)
	local v = list[1] * 0

	return (setmetatable({
		rot0 = list[2],
		length = 0,
		a = v,
		b = v,
		c = v,
		d = list[1],
		arcLengthParamsLUT = nil
	}, Spline))
end

function Spline.fromLine(list, list2, list3, list4)
	local item = list2[1]
	local v = item * 0
	local v2 = list3[1] - item

	return (setmetatable({
		rot0 = list[2],
		rot1 = list2[2],
		rot2 = list3[2],
		rot3 = list4[2],
		length = v2.Magnitude,
		a = v,
		b = v,
		c = v2,
		d = item,
		arcLengthParamsLUT = nil
	}, Spline))
end

function Spline:SolvePosition(p: number)
	return self.d + p * (self.c + p * (self.b + p * self.a))
end

function Spline:SolveVelocity(p: number)
	return self.c + p * (2 * self.b + p * 3 * self.a)
end

function Spline:SolveAcceleration(p: number)
	return 6 * self.a * p + 2 * self.b
end

function Spline:SolveTangent(p: number)
	return self:SolveVelocity(p).Unit
end

function Spline:SolveNormal(p: number)
	local solveVelocity = self:SolveVelocity(p)
	local vector = self:SolveAcceleration(p)
	return (vector * solveVelocity.Magnitude ^ 2 - solveVelocity * vector:Dot(solveVelocity)).Unit
end

function Spline:SolveBinormal(p: number)
	return self:SolveTangent(p):Cross(self:SolveNormal(p))
end

function Spline:SolveCurvature(p: number)
	local vector = self:SolveVelocity(p)
	local solveAcceleration = self:SolveAcceleration(p)
	local magnitude = vector.Magnitude
	local v = solveAcceleration / magnitude - vector * vector:Dot(solveAcceleration) / magnitude ^ 3

	return v.Magnitude / magnitude, v.Unit
end

function Spline:SolveCFrame(p: number)
	local solvePosition = self:SolvePosition(p)
	local solveVelocity = self:SolveVelocity(p)

	if solveVelocity.Magnitude ~= 0 then
		return CFrame.lookAt(solvePosition, solvePosition + solveVelocity)
	end

	local rot0 = self.rot0

	if rot0 then
		return CFrame.new(solvePosition.X, solvePosition.Y, solvePosition.Z, rot0[2], rot0[3], rot0[4], rot0[1])
	end

	return CFrame.new(solvePosition)
end

function Spline:SolveRotCFrame(p: number)
	local rot0 = self.rot0

	if not rot0 then
		return self:SolveCFrame(p)
	end

	local rot1 = self.rot1

	if not rot1 then
		return self:SolveCFrame(p)
	end

	local solvePosition = self:SolvePosition(p)
	local v, v2, v3, v4 = Squad(rot0, rot1, self.rot2, self.rot3, p)
	return CFrame.new(solvePosition.X, solvePosition.Y, solvePosition.Z, v2, v3, v4, v)
end

function Spline:SolveLength(value: number?, value2: number?)
	value = value or 0
	value2 = value2 or 1

	if value == 0 and value2 == 1 and self.length then
		return self.length
	end

	return GaussLegendre.Ten(function(p)
		return self:SolveVelocity(p).Magnitude
	end, value, value2)
end

function Spline:Reparameterize(p: number)
	if p == 0 or p == 1 then
		return p
	end

	if self.length == 0 then
		return 0
	end

	local arcLengthParams = self.arcLengthParams

	if not arcLengthParams then
		return self:_ReparameterizeHybrid(p)
	end

	local v = #self.arcLengthParams - 1
	local v2 = math.floor(p * v) + 1
	local v3 = p * v - v2 + 1
	return arcLengthParams[v2] * (1 - v3) + arcLengthParams[v2 + 1] * v3
end

function Spline:_ReparameterizeHybrid(p: number)
	if p == 0 or p == 1 then
		return p
	end

	if self.length == 0 then
		return 0
	end

	local v = p

	local function fn(p2)
		return self:SolveVelocity(p2).Magnitude
	end

	local v2 = 0
	local v3 = 1

	for _ = 1, 16 do
		local v4 = GaussLegendre.Ten(fn, 0, v) / self.length - p

		if math.abs(v4) < 0.0001 then
			return v
		end

		local v5 = v - v4 / (self:SolveVelocity(v).Magnitude / self.length)

		if v4 > 0 then
			v5 = v5 <= v2 and (v + v2) / 2 or v5
			v3 = v
		else
			v5 = v3 <= v5 and (v3 + v) / 2 or v5
			v2 = v
		end

		v = v5
	end

	warn("Failed to reparameterize; falling back to input")
	return p
end

function Spline:_PrecomputeArcLengthParams(p: number)
	if self.length == 0 then
		return
	end

	local arcLengthParamsLUT = table.create(p + 1)
	arcLengthParamsLUT[1] = 0
	arcLengthParamsLUT[p + 1] = 1

	for i = 2, p do
		arcLengthParamsLUT[i] = self:_ReparameterizeHybrid((i - 1) / p)
	end

	self.arcLengthParamsLUT = arcLengthParamsLUT
end

function Spline:SolveUniformPosition(p: number)
	return self:SolvePosition(self:Reparameterize(p))
end

function Spline:SolveUniformVelocity(p: number)
	return self:SolveVelocity(self:Reparameterize(p))
end

function Spline:SolveUniformAcceleration(p: number)
	return self:SolveAcceleration(self:Reparameterize(p))
end

function Spline:SolveUniformTangent(p: number)
	return self:SolveTangent(self:Reparameterize(p))
end

function Spline:SolveUniformNormal(p: number)
	return self:SolveNormal(self:Reparameterize(p))
end

function Spline:SolveUniformBinormal(p: number)
	return self:SolveBinormal(self:Reparameterize(p))
end

function Spline:SolveUniformCurvature(p: number)
	return self:SolveCurvature(self:Reparameterize(p))
end

function Spline:SolveUniformCFrame(p: number)
	return self:SolveCFrame(self:Reparameterize(p))
end

function Spline:SolveUniformRotCFrame(p: number)
	return self:SolveRotCFrame(self:Reparameterize(p))
end

function Spline:SolveUniformLength(p: number?, p2: number?)
	return self:SolveLength(self:Reparameterize(p), self:Reparameterize(p2))
end

return Spline