local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MechaBaseUtils = {}

function MechaBaseUtils.getMechaBaseAsset(childName: string, _: string)
	return ReplicatedStorage.Assets.Effects.Misc.EvolvedMechaBase:FindFirstChild(childName)
end

function MechaBaseUtils.checkValidPlacement(p: number, p2: number, p3, items): boolean
	if p ~= p or math.abs(p) == 1e999 or p2 ~= p2 or p2 < 0 or p < p2 or p3.PathDistance - p2 < p then
		return false
	end

	for _, item in items do
		local v = p2 + item.boundary
		local v2 = item.pathDist - v
		local v3 = item.pathDist + v

		if item.path == p3 and v2 <= p and p <= v3 then
			return false
		end
	end

	return true
end

function MechaBaseUtils.getPathDistance(p, vector3: Vector3)
	local v = 1e999
	local total = 0
	local pathDistance = 0

	for i = 2, #p.Points do
		local point = p.Points[i - 1]
		local v2 = p.Points[i] - point
		local magnitude = v2.Magnitude

		local v3 = not (magnitude > 0) and 0 or math.clamp((vector3 - point):Dot(v2) / (magnitude * magnitude), 0, 1)

		local magnitude2 = (vector3 - (point + v2 * v3)).Magnitude

		if magnitude2 < v then
			pathDistance = total + magnitude * v3
			v = magnitude2
		end

		total += magnitude
	end

	return pathDistance
end

function MechaBaseUtils.getPlacementCFrame(object, p: number)
	local scalar = object:GetScalar(p)
	local v = (object:GetScalar(p + 0.1) - scalar) * Vector3.new(1, 0, 1)

	if v.Magnitude < 0.0001 then
		v = (scalar - object:GetScalar(p - 0.1)) * Vector3.new(1, 0, 1)
	end

	local v2 = v.Magnitude < 0.0001 and Vector3.new(0, 0, -1) or v

	return CFrame.lookAt(scalar, scalar + v2)
end

return MechaBaseUtils