local Bezier = {}
Bezier.__index = Bezier

function Bezier.new(...)
	local points = { ... }
	assert(#points >= 3, "Must have at least 3 points")

	local v = #points == 3
	local v2 = #points == 4

	local v3 = {}

	local newVector3 = Vector3.new
	local lerp = newVector3().lerp

	local length = nil

	local v4 = {}

	local function CreatePoint(data)
		local point = { data.X, data.Y, data.Z }
		function point:ToVector3()
			return (newVector3(self[1], self[2], self[3]))
		end

		function point:lerp(object, p)
			return lerp(self:ToVector3(), object:ToVector3(), p)
		end

		return point
	end

	local v5, v6

	if v or v2 then
		v5 = 0
		v6 = nil
	else
		for i = 1, #points - 1 do
			local point = CreatePoint(points[i])
			local v7 = { point, CreatePoint(points[i + 1]), CreatePoint(point) }
			v4[#v4 + 1] = v7
		end

		local v7 = v4

		for i = #v4, 2, -1 do
			local v8 = {}

			for j = 1, i - 1 do
				local v9 = v7[j]
				local v10 = v7[j + 1]
				local v11 = { v9[3], v10[3], CreatePoint(v9[3]) }
				v8[j] = v11
				v4[#v4 + 1] = v11
			end

			v7 = v8
		end

		v6 = v7[1]

		v5 = #v4
	end

	if v then
		local v7 = points[1]
		local v8 = points[2]
		local v9 = points[3]

		function v3:Get(p, p2)
			if p2 then
				p = p < 0 and 0 or p > 1 and 1 or p
			end

			return (1 - p) * (1 - p) * v7 + 2 * (1 - p) * p * v8 + p * p * v9
		end
	elseif v2 then
		local v7 = points[1]
		local v8 = points[2]
		local v9 = points[3]
		local v10 = points[4]

		function v3:Get(p, p2)
			if p2 then
				p = p < 0 and 0 or p > 1 and 1 or p
			end

			return (1 - p) * (1 - p) * (1 - p) * v7 + 3 * (1 - p) * (1 - p) * p * v8 + 3 * (1 - p) * p * p * v9 + p * p * p * v10
		end
	else
		function v3:Get(p, p2)
			if p2 then
				p = p < 0 and 0 or p > 1 and 1 or p
			end

			for i = 1, v5 do
				local v7 = v4[i]
				local lerped = v7[1]:lerp(v7[2], p)
				local v8 = v7[3]
				local x = lerped.X
				local y = lerped.Y
				local z = lerped.Z
				v8[1] = x
				v8[2] = y
				v8[3] = z
			end

			return v6[3]:ToVector3()
		end
	end

	function v3:GetLength(value)
		if length then
			return length
		end

		local path = self:GetPath(value or 0.1)
		local total = 0

		for i = 2, #path do
			total += (path[i - 1] - path[i]).Magnitude
		end

		length = total

		return length
	end

	function v3:GetPath(value)
		assert(type(value) == "number", "Must provide a step increment")

		local v7 = value > 0 and value < 1
		assert(v7, "Step out of domain; should be between 0 and 1 (exclusive)")
		local path = {}
		local v8 = 0

		for i = 0, 1, value do
			path[#path + 1] = self:Get(i)
			v8 = i
		end

		if v8 < 1 then
			local v9 = 1 - v8 < value * 0.5
			path[#path + (v9 and 0 or 1)] = self:Get(1)
		end

		return path
	end

	function v3:GetPathByNumberSegments(value)
		assert(type(value) == "number", "Must provide number of segments")
		assert(value > 0, "Number of segments must be greater than 0")
		return self:GetPath(1 / value)
	end

	function v3:GetPathBySegmentLength(value)
		assert(type(value) == "number", "Must provide a segment length")
		assert(value > 0, "Segment length must be greater than 0")
		return self:GetPathByNumberSegments((math.floor(self:GetLength() / value + 0.5)))
	end

	function v3.GetPoints(_)
		return points
	end

	return (setmetatable(v3, Bezier))
end

return Bezier