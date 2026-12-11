local function rayPlane(p, vector, p2, p3)
	local v = -(p - p2):Dot(p3) / vector:Dot(p3)
	return p + v * vector, v
end

local Supports = {}

function Supports.PointCloud(list, p)
	local v = list[1]
	local v2 = list[1]:Dot(p)

	for i = 2, #list do
		local dot = list[i]:Dot(p)

		if not (v2 < dot) then
			continue
		end

		v = list[i]
		v2 = dot
	end

	return v
end

function Supports.Cylinder(list, p)
	local cframe, v = unpack(list)
	local vector = cframe:VectorToObjectSpace(p)
	local v2 = math.min(v.y, v.z)
	local dot = vector:Dot(Vector3.new(1, 0, 0))
	local vector3 = Vector3.new(v.x, 0, 0)
	local v3

	if dot == 0 then
		v3 = vector.Unit * v2
	else
		local v4 = dot > 0 and vector3 or -vector3
		v3 = v4 + (Vector3.new(0, 0, 0) + -(Vector3.new(0, 0, 0) - v4):Dot(Vector3.new(1, 0, 0)) / vector:Dot(Vector3.new(1, 0, 0)) * vector - v4).Unit * v2
	end

	return cframe:PointToWorldSpace(v3)
end

function Supports.Ellipsoid(list, p)
	local cframe, v = unpack(list)
	return cframe:PointToWorldSpace(v * (v * cframe:VectorToObjectSpace(p)).Unit)
end

return Supports