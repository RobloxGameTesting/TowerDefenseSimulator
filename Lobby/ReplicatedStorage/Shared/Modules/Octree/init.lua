local ReplicatedStorage = game:GetService("ReplicatedStorage")

local OctreeNode = require(ReplicatedStorage.Shared.Modules.Octree.OctreeNode)
local OctreeRegionUtils = require(ReplicatedStorage.Shared.Modules.Octree.OctreeRegionUtils)

local Octree = {
	["ClassName"] = nil,
	["ClassName"] = nil,
	["ClassName"] = nil,
	["ClassName"] = nil,
	["ClassName"] = nil,
	["ClassName"] = nil,
	["ClassName"] = nil,
	["ClassName"] = nil,
	ClassName = "Octree"
}

Octree.__index = Octree

function Octree.new()
	local self = setmetatable({}, Octree)

	self._maxRegionSize = { 512, 512, 512 }
	self._maxDepth = 4
	self._regionHashMap = {}

	return self
end

function Octree:GetAllNodes()
	local allNodes = {}

	for _, regionHash in pairs(self._regionHashMap) do
		for _, v in pairs(regionHash) do
			for k, _ in pairs(v.nodes) do
				allNodes[#allNodes + 1] = k
			end
		end
	end

	return allNodes
end

function Octree.CreateNode(p, p2, p3)
	assert(typeof(p2) == "Vector3", "Bad position value")
	assert(p3, "Bad object value")

	local node = OctreeNode.new(p, p3)

	node:SetPosition(p2)

	return node
end

function Octree:RadiusSearch(data, value, value2: number?)
	assert(typeof(data) == "Vector3", "Bad position value")
	assert(type(value) == "number", "Bad radius value")
	assert(value2 == nil or type(value2) == "number", "Bad maxObjects value")

	return self:_radiusSearch(data.X, data.Y, data.Z, value, value2)
end

function Octree:KNearestNeighborsSearch(data, p, value, value2: number?)
	assert(typeof(data) == "Vector3", "Bad position value")
	assert(type(value) == "number", "Bad radius value")
	assert(value2 == nil or type(value2) == "number", "Bad maxObjects value")

	local radiusSearch, v = self:_radiusSearch(data.X, data.Y, data.Z, value, value2)

	local v2 = {}

	for k, dist in pairs(v) do
		table.insert(v2, { dist2 = dist, index = k })
	end

	table.sort(v2, function(a, b): boolean
		return a.dist2 < b.dist2
	end)

	local dist2s = {}
	local result = {}

	for i = 1, math.min(#v2, p) do
		local v3 = v2[i]
		dist2s[#dist2s + 1] = v3.dist2
		result[#result + 1] = radiusSearch[v3.index]
	end

	return result, dist2s
end

function Octree:GetNodesFromPart(part, value: number?)
	local v = typeof(part) == "Instance" and part:IsA("BasePart")
	assert(v, "Expected BasePart")
	assert(value == nil or type(value) == "number", "Bad maxObjects value")

	local size = part.Size
	local v2 = size.X / 2
	local v3 = size.Y / 2
	local v4 = size.Z / 2
	local v5 = {
		Vector3.new(-v2, -v3, -v4),
		Vector3.new(-v2, -v3, v4),
		Vector3.new(-v2, v3, -v4),
		Vector3.new(-v2, v3, v4),
		Vector3.new(v2, -v3, -v4),
		Vector3.new(v2, -v3, v4),
		Vector3.new(v2, v3, -v4),
		(Vector3.new(v2, v3, v4))
	}
	local minX = 1e999
	local minY = 1e999
	local minZ = 1e999
	local maxX = -1e999
	local maxY = -1e999
	local maxZ = -1e999
	local result = {}
	local result2 = {}

	for _, v6 in ipairs(v5) do
		local v7 = part.CFrame * v6
		minX = math.min(minX, v7.X)
		minY = math.min(minY, v7.Y)
		minZ = math.min(minZ, v7.Z)
		maxX = math.max(maxX, v7.X)
		maxY = math.max(maxY, v7.Y)
		maxZ = math.max(maxZ, v7.Z)
	end

	local inverse = part.CFrame:Inverse()

	for _, regionHash in pairs(self._regionHashMap) do
		for _, v6 in pairs(regionHash) do
			local position = v6.position
			local _ = position[1]
			local _ = position[2]
			local _ = position[3]
			local size2 = v6.size
			local _ = size2[1] / 2
			local _ = size2[2] / 2
			local _ = size2[3] / 2

			for k, _ in pairs(v6.nodes) do
				local v7 = inverse * k:GetPosition()

				if not (math.abs(v7.X) <= v2 + 1e-9 and math.abs(v7.Z) <= v4 + 1e-9) then
					continue
				end

				result[#result + 1] = k:GetObject()
				result2[#result2 + 1] = 0

				if value and value <= #result then
					return result, result2
				end
			end
		end
	end

	return result, result2
end

function Octree:GetOrCreateLowestSubRegion(p, p2, p3)
	local region = self:_getOrCreateRegion(p, p2, p3)
	return OctreeRegionUtils.getOrCreateSubRegionAtDepth(region, p, p2, p3, self._maxDepth)
end

function Octree:_radiusSearch(p, p2, p3, p4, p5: number?)
	local v = self._maxRegionSize[1]
	local searchRadiusSquared = OctreeRegionUtils.getSearchRadiusSquared(p4, v, 1e-9)
	local v2 = {}
	local v3 = {}

	for _, regionHash in pairs(self._regionHashMap) do
		for _, v4 in pairs(regionHash) do
			local position = v4.position
			local v5 = position[1]
			local v6 = position[2]
			local v7 = position[3]
			local v8 = p - v5
			local v9 = p2 - v6
			local v10 = p3 - v7

			if v8 * v8 + v9 * v9 + v10 * v10 <= searchRadiusSquared then
				OctreeRegionUtils.getNeighborsWithinRadius(v4, p4, p, p2, p3, v2, v3, self._maxDepth, p5)
			end
		end
	end

	return v2, v3
end

function Octree:_getRegion(p, p2, p3)
	return OctreeRegionUtils.findRegion(self._regionHashMap, self._maxRegionSize, p, p2, p3)
end

function Octree:_getOrCreateRegion(p, p2, p3)
	return OctreeRegionUtils.getOrCreateRegion(self._regionHashMap, self._maxRegionSize, p, p2, p3)
end

return Octree