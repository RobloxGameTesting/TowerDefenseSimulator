local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.QuestTypes)
local Quests = require(ReplicatedStorage.Shared.Data.Quests)
require(ReplicatedStorage.Shared.Tome)

local function getQuest(p) -- 3 equivalent calls inferred from this helper
	return p._quest or p
end

local function getMetadata(p) -- 2 equivalent calls inferred from this helper
	return getQuest(p).metadata or {} -- inferred equivalent call
end

local MissionAdapter = {}

function MissionAdapter.build(p, p2)
	return Quests.buildTome(p, {
		id = p2 and p2.id,
		category = "missions"
	})
end

function MissionAdapter.toRecord(p, options)
	local v = options or {}

	return Quests.createRecord(p, {
		id = v.id,
		category = "missions",
		expires = v.expires,
		expirationPolicy = v.expirationPolicy,
		started = v.started,
		source = v.source
	})
end

function MissionAdapter.isDisabled(p): boolean
	return getMetadata(p).disabled == true -- inferred equivalent call
end

function MissionAdapter.isPermanent(p): boolean
	return getMetadata(p).permanent == true -- inferred equivalent call
end

function MissionAdapter.getName(p)
	return getQuest(p).name -- inferred equivalent call
end

function MissionAdapter.getRewards(p)
	return getQuest(p).rewards -- inferred equivalent call
end

return MissionAdapter