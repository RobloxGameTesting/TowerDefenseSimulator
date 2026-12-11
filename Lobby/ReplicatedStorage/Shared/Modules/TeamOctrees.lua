local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Octree = require(ReplicatedStorage.Shared.Modules.Octree)

local v = {
	[Enum2.Team.Player] = Enum2.Team.Enemy,
	[Enum2.Team.Enemy] = Enum2.Team.Player,
	[Enum2.Team.Red] = Enum2.Team.Blue,
	[Enum2.Team.Blue] = Enum2.Team.Red
}
local TeamOctrees = {}

for k, v2 in v do
	v[v2] = k
end

local v2 = {}

for _, v3 in Enum2.Team do
	v2[v3] = Octree.new()
end

function TeamOctrees.registerEntity(data)
	assert(data.Team, "Entity does not have a team")
	assert(data.Position, "Entity does not have a position")
	assert(data.Maid, "Entity does not have a maid")
	assert(v2[data.Team], string.format("Team %s is not a valid team", data.Team))

	local node = v2[data.Team]:CreateNode(data.Position, data)
	data.Maid:Mark(node)

	return node
end

function TeamOctrees.getAggroTeam(p: number)
	return v[p]
end

function TeamOctrees.getTeamOctree(p: number)
	return v2[p]
end

function TeamOctrees.getTargets(p: number, vector3: Vector3, p2: number)
	local vector3_2 = Vector3.new(vector3.X, 0, vector3.Z)
	assert(v[p], "Team " .. tostring(p) .. " does not have aggro data")
	assert(v2[v[p]], "Team " .. tostring(v[p]) .. " does not have an octree")

	return v2[v[p]]:RadiusSearch(vector3_2, p2)
end

function TeamOctrees.getKNearestTargets(p: number, p2: number, vector3: Vector3, p3: number)
	local vector3_2 = Vector3.new(vector3.X, 0, vector3.Z)
	assert(v[p], "Team " .. tostring(p) .. " does not have aggro data")
	assert(v2[v[p]], "Team " .. tostring(v[p]) .. " does not have an octree")

	return v2[v[p]]:KNearestNeighborsSearch(vector3_2, p2, p3)
end

function TeamOctrees.getTeammates(p: number, vector3: Vector3, p2: number)
	local vector3_2 = Vector3.new(vector3.X, 0, vector3.Z)
	assert(v2[p], "Team " .. tostring(p) .. " does not have an octree")
	return v2[p]:RadiusSearch(vector3_2, p2)
end

function TeamOctrees.getNodesFromPart(p: number, p2)
	assert(v2[p], "Team " .. tostring(p) .. " does not have an octree")

	return v2[p]:GetNodesFromPart(p2)
end

return TeamOctrees