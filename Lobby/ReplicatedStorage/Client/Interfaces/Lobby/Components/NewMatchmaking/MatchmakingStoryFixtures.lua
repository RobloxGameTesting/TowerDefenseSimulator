local MatchmakingModel = require(script.Parent.MatchmakingModel)
local StoryModeData = require(script.Parent.StoryModeData)

local rewards = {
	{ guaranteed = true, id = "Currency:Coins:Guaranteed", name = "Coins", rewardType = "Currency" },
	{ guaranteed = true, id = "Experience:EXP:Guaranteed", name = "EXP", rewardType = "Experience" },
	{
		guaranteed = false,
		id = "Consumable:Grenade:Common",
		name = "Grenade",
		rarity = "Common",
		rewardType = "Consumable"
	},
	{
		guaranteed = false,
		id = "Currency:Revive:Uncommon",
		name = "Revive",
		rarity = "Uncommon",
		rewardType = "Currency"
	},
	{
		guaranteed = false,
		id = "Crate:Low Grade:Rare",
		name = "Low Grade",
		rarity = "Rare",
		rewardType = "Crate"
	}
}

local v = {
	Survival = {
		intermediate = "Reach level 5 to unlock.",
		molten = "Reach level 15 to unlock.",
		fallen = "Reach level 30 to unlock.",
		frost = "Reach level 60 to unlock.",
		hardcore = "Reach level 50 to unlock.",
		voidcore = "Complete Hardcore to unlock."
	},
	Story = {},
	PVP = {
		["casual-1v1"] = "Reach level 25 to unlock.",
		["casual-2v2"] = "Reach level 25 to unlock.",
		["ranked-1v1"] = "Reach level 25 to unlock.",
		["ranked-2v2"] = "Reach level 25 to unlock."
	},
	Arcade = {
		["pizza-party"] = "Reach level 25 to unlock.",
		["badlands-ii"] = "Reach level 25 to unlock.",
		["polluted-wasteland"] = "Reach level 50 to unlock."
	},
	Sandbox = {
		["sandbox-solo"] = "Reach level 250 or own the Admin Gamepass to unlock.",
		["sandbox-duo"] = "Reach level 250 or own the Admin Gamepass to unlock.",
		["sandbox-trio"] = "Reach level 250 or own the Admin Gamepass to unlock.",
		["sandbox-quad"] = "Reach level 250 or own the Admin Gamepass to unlock.",
		["sandbox-squads"] = "Purchase \"Admin Gamepass\" to unlock.",
		["sandbox-mega"] = "Purchase \"Admin Gamepass\" to unlock."
	},
	Event = {}
}

local function cloneModeGroups(p: string)
	local modeGroups = {}

	for _, v2 in MatchmakingModel.SECTION_ORDER do
		local v3 = MatchmakingModel.MODE_GROUPS[v2]
		local clones = table.create(#v3)

		for k, v4 in v3 do
			local clone = table.clone(v4)

			if p == "everything-unlocked" then
				clone.locked = false
				clone.lockReason = nil
			else
				local lockReason = v[v2][clone.id]
				clone.locked = lockReason ~= nil
				clone.lockReason = lockReason
			end

			clones[k] = clone
		end

		modeGroups[v2] = clones
	end

	return modeGroups
end

local function cloneStorySections(p: string, list)
	local clones = table.create(#list)

	for k, item in list do
		local clone = table.clone(item)
		local clones2 = table.create(#item.missions)
		local clones3 = table.create(#item.cutscenes)
		local clonesById = {}

		if p == "everything-unlocked" then
			clone.locked = false
			clone.lockReason = nil
		else
			clone.completedMissions = 0
			clone.locked = k ~= 1
			local lockReason

			if clone.locked then
				lockReason = item.lockReason or `Complete {list[k - 1].title} to unlock.`
			end

			clone.lockReason = lockReason
		end

		for k2, mission in item.missions do
			local clone2 = table.clone(mission)
			local clones4 = table.create(#mission.rewards)

			for k3, reward in mission.rewards do
				clones4[k3] = table.clone(reward)
			end

			clone2.rewards = clones4
			local starRequirements

			if mission.starRequirements then
				starRequirements = table.clone(mission.starRequirements)
			end

			clone2.starRequirements = starRequirements

			if p == "everything-unlocked" then
				clone2.locked = false
				clone2.lockReason = nil
			else
				clone2.locked = k ~= 1 or k2 ~= 1

				if clone2.locked then
					local mission2 = item.missions[k2 - 1]
					local lockReason = mission.lockReason

					if not lockReason then
						if mission2 then
							lockReason = `Complete {mission2.title} to unlock.`
						else
							lockReason = clone.lockReason
						end
					end

					clone2.lockReason = lockReason
				else
					clone2.lockReason = nil
				end
			end

			clones2[k2] = clone2
			clonesById[clone2.id] = clone2
		end

		for k2, cutscene in item.cutscenes do
			local clone2 = table.clone(cutscene)

			if p == "everything-unlocked" then
				clone2.locked = false
				clone2.lockReason = nil
			else
				clone2.locked = k ~= 1 or clone2.afterMission ~= 0

				if clone2.locked then
					local mission = item.missions[clone2.afterMission]
					local lockReason = cutscene.lockReason

					if not lockReason then
						if mission then
							lockReason = `Complete {mission.title} to unlock.`
						else
							lockReason = clone.lockReason
						end
					end

					clone2.lockReason = lockReason
				else
					clone2.lockReason = nil
				end
			end

			clones3[k2] = clone2
			clonesById[clone2.id] = clone2
		end

		local entries = table.create(#item.entries)

		for k2, entry in item.entries do
			entries[k2] = clonesById[entry.id]
		end

		clone.missions = clones2
		clone.cutscenes = clones3
		clone.entries = entries
		clones[k] = clone
	end

	return clones
end

local MatchmakingStoryFixtures = {}

function MatchmakingStoryFixtures.withMockStoryRewards(list)
	local clones = table.create(#list)

	for k, item in list do
		local clone = table.clone(item)
		local clones2 = table.create(#item.missions)

		for k2, mission in item.missions do
			local clone2 = table.clone(mission)
			clone2.rewards = rewards
			clones2[k2] = clone2
		end

		clone.missions = clones2
		clones[k] = clone
	end

	return clones
end

function MatchmakingStoryFixtures.get(p: string, p2)
	return {
		modeGroups = cloneModeGroups(p),
		storySections = cloneStorySections(p, p2 or StoryModeData.getSections(nil))
	}
end

return MatchmakingStoryFixtures