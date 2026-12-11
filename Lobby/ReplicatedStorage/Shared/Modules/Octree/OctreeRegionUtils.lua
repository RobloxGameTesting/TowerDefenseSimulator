--!native
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Draw = require(ReplicatedStorage.Shared.Modules.Draw)

local v = {
	{ 0.25, 0.25, -0.25 },
	{ -0.25, 0.25, -0.25 },
	{ 0.25, 0.25, 0.25 },
	{ -0.25, 0.25, 0.25 },
	{ 0.25, -0.25, -0.25 },
	{ -0.25, -0.25, -0.25 },
	{ 0.25, -0.25, 0.25 },
	{ -0.25, -0.25, 0.25 }
}

local OctreeRegionUtils = {}

function OctreeRegionUtils.visualize(data)
	local size = data.size
	local position = data.position
	local v2 = size[1]
	local v3 = size[2]
	local v4 = size[3]
	local v5 = position[1]
	local v6 = position[2]
	local v7 = position[3]

	local box = Draw.box(Vector3.new(v5, v6, v7), (Vector3.new(v2, v3, v4)))
	box.Transparency = 0.9
	box.Name = "OctreeRegion_" .. tostring(data.depth)

	return box
end

function OctreeRegionUtils.create(p, p2, p3, p4, p5, p6, parent, parentIndex)
	local v2 = p4 / 2
	local v3 = p5 / 2
	local v4 = p6 / 2

	return {
		subRegions = {},
		lowerBounds = { p - v2, p2 - v3, p3 - v4 },
		upperBounds = { p + v2, p2 + v3, p3 + v4 },
		position = { p, p2, p3 },
		size = { p4, p5, p6 },
		parent = parent,
		depth = parent and parent.depth + 1 or 1,
		parentIndex = parentIndex,
		nodes = {},
		node_count = 0
	}
end

function OctreeRegionUtils.addNode(state, p)
	assert(p, "no node added")

	while state do
		if not state.nodes[p] then
			state.nodes[p] = p
			state.node_count += 1
		end

		state = state.parent
	end
end

function OctreeRegionUtils.moveNode(state, state2, p)
	assert(state.depth == state2.depth, "fromLowest.depth ~= toLowest.depth")
	assert(state ~= state2, "fromLowest == toLowest")

	while state ~= state2 do
		assert(state.nodes[p], "no node")
		assert(state.node_count > 0, "node count > 0")

		state.nodes[p] = nil
		state.node_count -= 1

		if state.node_count <= 0 and state.parentIndex then
			assert(state.parent, "no parent")
			assert(state.parent.subRegions[state.parentIndex] == state, "no form")

			state.parent.subRegions[state.parentIndex] = nil
		end

		assert(not state2.nodes[p], "no node")
		state2.nodes[p] = p
		state2.node_count += 1

		state = state.parent
		state2 = state2.parent
	end
end

function OctreeRegionUtils.removeNode(state, p)
	if not p then
		return
	end

	while state do
		if not (state.nodes[p] and state.node_count > 0) then
			break
		end

		state.nodes[p] = nil
		state.node_count -= 1

		if state.node_count <= 0 and state.parentIndex then
			if not state.parent or state.parent.subRegions[state.parentIndex] ~= state then
				break
			end

			state.parent.subRegions[state.parentIndex] = nil
		end

		state = state.parent
	end
end

function OctreeRegionUtils.getSearchRadiusSquared(p, p2, p3)
	local v2 = p + 0.8660254037844386 * p2
	return v2 * v2 + p3
end

function OctreeRegionUtils.getNeighborsWithinRadius(p, p2, p3, p4, p5, list, list2, p6, p7)
	assert(p6, "no maxDepth")

	local v2 = p.size[1] / 2

	local searchRadiusSquared = OctreeRegionUtils.getSearchRadiusSquared(p2, v2, 1e-6)

	local v3 = p2 * p2

	for _, subRegion in pairs(p.subRegions) do
		local position = subRegion.position
		local v4 = position[1]
		local v5 = position[2]
		local v6 = position[3]

		local v7 = p3 - v4
		local v8 = p4 - v5
		local v9 = p5 - v6

		if not (v7 * v7 + v8 * v8 + v9 * v9 <= searchRadiusSquared) then
			continue
		end

		if subRegion.depth == p6 then
			for k, _ in pairs(subRegion.nodes) do
				local rawPosition, v10, v11 = k:GetRawPosition()
				local v12 = p3 - rawPosition
				local v13 = p4 - v10
				local v14 = p5 - v11
				local v15 = v12 * v12 + v13 * v13 + v14 * v14

				if not (v15 <= v3) then
					continue
				end

				list[#list + 1] = k:GetObject()
				list2[#list2 + 1] = v15

				if p7 and p7 <= #list then
					return
				end
			end
		else
			OctreeRegionUtils.getNeighborsWithinRadius(subRegion, p2, p3, p4, p5, list, list2, p6, p7)
		end
	end
end

function OctreeRegionUtils.getOrCreateSubRegionAtDepth(p, p2, p3, p4, p5)
	for _ = p.depth, p5 do
		local subRegionIndex = OctreeRegionUtils.getSubRegionIndex(p, p2, p3, p4)
		local v2 = p.subRegions[subRegionIndex]

		if not v2 then
			v2 = OctreeRegionUtils.createSubRegion(p, subRegionIndex)
			p.subRegions[subRegionIndex] = v2
		end

		p = v2
	end

	return p
end

function OctreeRegionUtils.createSubRegion(p, p2)
	local size = p.size
	local position = p.position
	local v2 = v[p2]

	local v3 = position[1] + v2[1] * size[1]
	local v4 = position[2] + v2[2] * size[2]
	local v5 = position[3] + v2[3] * size[3]
	local v6 = size[1] / 2
	local v7 = size[2] / 2
	local v8 = size[3] / 2

	return OctreeRegionUtils.create(v3, v4, v5, v6, v7, v8, p, p2)
end

function OctreeRegionUtils.inRegionBounds(p, p2, p3, p4): boolean
	local lowerBounds = p.lowerBounds
	local upperBounds = p.upperBounds

	return lowerBounds[1] <= p2
		and p2 <= upperBounds[1]
		and lowerBounds[2] <= p3
		and p3 <= upperBounds[2]
		and lowerBounds[3] <= p4
		and p4 <= upperBounds[3]
end

function OctreeRegionUtils.getSubRegionIndex(p, p2, p3, p4)
	local subRegionIndex = p.position[1] < p2 and 1 or 2

	if p3 <= p.position[2] then
		subRegionIndex += 4
	end

	if p.position[3] <= p4 then
		subRegionIndex += 2
	end

	return subRegionIndex
end

function OctreeRegionUtils.getTopLevelRegionHash(p, p2, p3)
	return p * 73856093 + p2 * 19351301 + p3 * 83492791
end

function OctreeRegionUtils.getTopLevelRegionCellIndex(list, p, p2, p3)
	local v2 = math.floor(p / list[1] + 0.5)
	local v3 = math.floor(p2 / list[2] + 0.5)
	local v4 = math.floor(p3 / list[3] + 0.5)

	return v2 ~= v2 and 0 or v2, v3 ~= v3 and 0 or v3, v4 ~= v4 and 0 or v4
end

function OctreeRegionUtils.getTopLevelRegionPosition(list, p, p2, p3)
	return list[1] * p, list[2] * p2, list[3] * p3
end

function OctreeRegionUtils.areEqualTopRegions(p, p2, p3, p4): boolean
	local position = p.position
	return position[1] == p2 and position[2] == p3 and position[3] == p4
end

function OctreeRegionUtils.findRegion(p, p2, p3, p4, p5)
	local topLevelRegionCellIndex, v2, v3 = OctreeRegionUtils.getTopLevelRegionCellIndex(p2, p3, p4, p5)
	local v4 = p[OctreeRegionUtils.getTopLevelRegionHash(topLevelRegionCellIndex, v2, v3)]

	if not v4 then
		return nil
	end

	local topLevelRegionPosition, v5, v6 = OctreeRegionUtils.getTopLevelRegionPosition(
		p2,
		topLevelRegionCellIndex,
		v2,
		v3
	)

	for _, v7 in pairs(v4) do
		if OctreeRegionUtils.areEqualTopRegions(v7, topLevelRegionPosition, v5, v6) then
			return v7
		end
	end

	return nil
end

function OctreeRegionUtils:getOrCreateRegion(list, p, p2, p3)
	local topLevelRegionCellIndex, v2, v3 = OctreeRegionUtils.getTopLevelRegionCellIndex(list, p, p2, p3)
	local topLevelRegionHash = OctreeRegionUtils.getTopLevelRegionHash(topLevelRegionCellIndex, v2, v3)

	local v4 = self[topLevelRegionHash]

	if not v4 then
		v4 = {}
		self[topLevelRegionHash] = v4
	end

	local topLevelRegionPosition, v5, v6 = OctreeRegionUtils.getTopLevelRegionPosition(
		list,
		topLevelRegionCellIndex,
		v2,
		v3
	)

	for _, v7 in pairs(v4) do
		if OctreeRegionUtils.areEqualTopRegions(v7, topLevelRegionPosition, v5, v6) then
			return v7
		end
	end

	local v7 = OctreeRegionUtils.create(topLevelRegionPosition, v5, v6, list[1], list[2], list[3])

	table.insert(v4, v7)

	return v7
end

return OctreeRegionUtils