local LinearPath = {}
LinearPath.__index = LinearPath

LinearPath.LOW_QUALITY_MODE = false

local function round(p: number, value: number) -- 2 equivalent calls inferred from this helper
	local v = 10 ^ (value or 0)
	return math.floor(p * v + 0.5) / v
end

function LinearPath.new(p, flag: boolean?)
	local self = setmetatable({}, LinearPath)
	self.ShouldCache = flag or false

	self.PathCache = {}
	self.NormalCache = {}
	self.StartPointCache = {}
	self.EndPointCache = {}
	self:SetPoints(p)
	return self
end

function LinearPath:SetPoints(points)
	assert(#points > 0, "LinearPath:SetPoints: No waypoints provided.")

	self.Points = points
	self.Distances = table.create(#points)
	self.FullDistances = table.create(#points)
	self.Normals = table.create(#points)
	self.PathDistance = 0

	self.PathCache = {}
	self.NormalCache = {}
	self.StartPointCache = {}
	self.EndPointCache = {}

	for i = 2, #points do
		local magnitude = (points[i] - points[i - 1]).Magnitude

		self.Distances[i] = magnitude
		self.PathDistance += magnitude
		self.FullDistances[i] = self.PathDistance
	end

	for i = 1, #points do
		local cross = (points[i] - points[i == #points and i - 1 or i + 1]).Unit:Cross(Vector3.new(0, 1, 0))
		self.Normals[i] = cross
	end
end

function LinearPath:_FindSegment(p: number)
	if p <= 0 then
		return 2, 0
	end

	if self.PathDistance <= p then
		return #self.Points, 1
	end

	local v = #self.Points
	local v2 = 2

	while v2 <= v do
		local v3 = math.floor((v2 + v) / 2)
		local fullDistance = self.FullDistances[v3]

		if (fullDistance == nil and 0 or fullDistance) < p then
			v2 = v3 + 1
		else
			v = v3 - 1
		end
	end

	local v3 = math.clamp(v2, 2, #self.Points)
	local v4 = self.FullDistances[v3 - 1] or 0
	local distance = self.Distances[v3]

	return v3, (math.clamp(not (distance > 0) and 0 or (p - v4) / distance, 0, 1))
end

LinearPath._FindSegment = LinearPath._FindSegment

function LinearPath.Get(data, value: number)
	local v = math.clamp(value, 0, 1)

	if data.ShouldCache then
		v = round(v, 3) -- inferred equivalent call

		if data.PathCache[v] then
			return data.PathCache[v]
		end
	end

	local v2 = v * #data.Points
	local v3 = math.floor(v2 - 1)

	if v2 <= 0 then
		return data.Points[1]
	end

	if #data.Points <= v2 then
		return data.Points[#data.Points]
	end

	local lerped = data.Points[v3 + 1]:Lerp(data.Points[math.clamp(v3 + 2, 1, #data.Points)], v2 - v3)

	if data.ShouldCache then
		data.PathCache[v] = lerped
	end

	return lerped
end

function LinearPath:GetDistanceToEnd(p: number)
	return self.PathDistance - p
end

function LinearPath:GetScalar(value: number, value2: number?)
	local v = value2 or 0

	local v2 = math.clamp(value, 0, self.PathDistance)

	if v2 <= 0 then
		return self.Points[1] + self.Normals[1] * v, false
	end

	if self.PathDistance <= v2 then
		return self.Points[#self.Points] + self.Normals[#self.Points] * v, true
	end

	local v3

	if self.ShouldCache then
		v3 = round(v2, LinearPath.LOW_QUALITY_MODE and 1 or 3) -- inferred equivalent call
		local v4 = self.PathCache[v3]

		if v4 then
			local v5 = self.NormalCache[v3]
			local v6 = self.StartPointCache[v3]
			local v7 = self.EndPointCache[v3]
			return v4 + v5 * v, self.PathDistance <= v3, v6, v7
		end
	end

	local segment, v4 = self:_FindSegment(v2)
	local v5 = segment - 1

	local point = self.Points[v5]
	local point2 = self.Points[segment]

	local lerped = self.Normals[v5]:Lerp(self.Normals[segment], v4)
	local lerped2 = point:Lerp(point2, v4)

	if not self.ShouldCache or v3 == nil then
		return lerped2 + lerped * v, false, point, point2
	end

	self.PathCache[v3] = lerped2
	self.NormalCache[v3] = lerped
	self.StartPointCache[v3] = point
	self.EndPointCache[v3] = point2

	return lerped2 + lerped * v, false, point, point2
end

function LinearPath:GetClosestPoint(vector3: Vector3)
	local v = 1e999
	local v2 = 1
	local total = 0
	local v3 = nil

	for i = 1, #self.Points - 1 do
		local point = self.Points[i]
		local point2 = self.Points[i + 1]

		local unit = (point2 - point).Unit

		local v4 = math.clamp(
			(point + unit * (vector3 - point):Dot(unit) - point).Magnitude / (point2 - point).Magnitude,
			0,
			1
		)
		local v5 = point + (point2 - point) * v4

		local magnitude = (vector3 - v5).Magnitude

		if not (magnitude < v) then
			continue
		end

		v3 = v5
		v2 = i
		v = magnitude
	end

	for i = 2, v2 + 1 do
		total += self.Distances[i]
	end

	return v3, self:GetDistanceToEnd(total)
end

return LinearPath