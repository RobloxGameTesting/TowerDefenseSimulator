local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Quests = require(ReplicatedStorage.Shared.Data.Quests)
local Tome = require(ReplicatedStorage.Shared.Tome)

local v = {
	WeeklyCleanCampaign = true,
	WeeklyEconomyAudit = true,
	WeeklyLoadoutGauntlet = true,
	WeeklySupportOps = true
}

local v2 = {
	{
		ids = { "mission:Wednesday30" },
		titles = { "Wednesday the 30th" },
		objectives = {
			{
				index = 3,
				id = "fallen_level_4_slashers",
				type = "quest_tower_match_fully_upgraded",
				amount = 1,
				description = "Complete a Fallen match with 8 Level 4 Slasher Towers",
				filter = {
					difficulty = "Fallen",
					level = 4,
					result = "Triumph",
					tower = "Slasher",
					towerCount = ">=8"
				}
			}
		}
	},
	{
		ids = { "mission:ColdTyrant" },
		titles = { "A Cold Tyrant" },
		objectives = {
			{
				index = 3,
				id = "level_4_commanders",
				type = "quest_tower_match_fully_upgraded",
				amount = 3,
				description = "Triumph 3 matches with 4 Level 4 Commanders",
				filter = { level = 4, result = "Triumph", tower = "Commander", towerCount = ">=4" }
			}
		}
	},
	{
		ids = { "mission:AbyssalBruiser" },
		titles = { "Abyssal Bruiser" },
		objectives = {
			{
				index = 2,
				id = "frost_brawler_triumphs",
				type = "quest_tower_match_used",
				amount = 3,
				description = "Triumph 3 Frost matches with 10 Brawlers placed down",
				filter = {
					difficulty = "Frost",
					result = "Triumph",
					tower = "Brawler",
					towerCount = ">=10"
				}
			},
			{
				index = 4,
				id = "hardcore_brawler",
				type = "quest_tower_match_used",
				amount = 1,
				description = "Triumph Hardcore with Brawler placed down",
				filter = {
					difficulty = "Easy",
					mode = "Hardcore",
					result = "Triumph",
					tower = "Brawler"
				}
			}
		}
	},
	{
		ids = { "mission:ChanceOfDrizzle" },
		titles = { "Chance of Drizzle" },
		objectives = {
			{
				index = 3,
				id = "hardcore_unknown_garden_ranger",
				type = "quest_tower_match_used",
				amount = 1,
				description = "Triumph Hardcore on Unknown Garden with Ranger placed down",
				filter = {
					difficulty = "Easy",
					map = "Unknown Garden",
					mode = "Hardcore",
					result = "Triumph",
					tower = "Ranger"
				}
			}
		}
	},
	{
		ids = { "mission:TechTactician" },
		titles = { "Tech Tactician" },
		objectives = {
			{
				index = 3,
				id = "hardcore_commander",
				type = "quest_tower_match_used",
				amount = 1,
				description = "Triumph Hardcore with Commander placed down",
				filter = {
					difficulty = "Easy",
					mode = "Hardcore",
					result = "Triumph",
					tower = "Commander"
				}
			}
		}
	},
	{
		ids = { "mission:DarkHarvest" },
		titles = { "Dark Harvest" },
		objectives = {
			{
				index = 4,
				id = "hardcore_harvester",
				type = "quest_tower_match_used",
				amount = 1,
				description = "Triumph Hardcore with Harvester placed down",
				filter = {
					difficulty = "Easy",
					mode = "Hardcore",
					result = "Triumph",
					tower = "Harvester"
				}
			}
		}
	},
	{
		ids = { "mission:PlsDefenseSimulator" },
		titles = { "Pls Defense Simulator" },
		objectives = {
			{
				index = 3,
				id = "hardcore_farm",
				type = "quest_tower_match_used",
				amount = 1,
				description = "Triumph Hardcore with Farm placed down.",
				filter = {
					difficulty = "Easy",
					mode = "Hardcore",
					result = "Triumph",
					tower = "Farm"
				}
			}
		}
	},
	{
		ids = { "mission:ForTheCommander" },
		titles = { "For the Commander!" },
		objectives = {
			{
				index = 5,
				id = "hardcore_militant",
				type = "quest_tower_match_used",
				amount = 1,
				description = "Triumph Hardcore with Militant placed down",
				filter = {
					difficulty = "Easy",
					mode = "Hardcore",
					result = "Triumph",
					tower = "Militant"
				}
			}
		}
	},
	{
		ids = { "mission:DarkRadiance" },
		titles = { "Dark Radiance" },
		objectives = {
			{
				index = 4,
				id = "hardcore_accelerator",
				type = "quest_tower_match_used",
				amount = 1,
				description = "Triumph Hardcore with Accelerator placed down",
				filter = {
					difficulty = "Easy",
					mode = "Hardcore",
					result = "Triumph",
					tower = "Accelerator"
				}
			}
		}
	},
	{
		ids = { "mission:HazardousHaste" },
		titles = { "Hazardous Haste" },
		objectives = {
			{
				index = 3,
				id = "hardcore_accelerator",
				type = "quest_tower_match_used",
				amount = 1,
				description = "Triumph Hardcore with Accelerator placed down",
				filter = {
					difficulty = "Easy",
					mode = "Hardcore",
					result = "Triumph",
					tower = "Accelerator"
				}
			}
		}
	},
	{
		ids = { "mission:Corrupted Touch" },
		titles = { "Corrupted Touch" },
		objectives = {
			{
				index = 5,
				id = "hardcore_hacker",
				type = "quest_tower_match_used",
				amount = 1,
				description = "Triumph Hardcore with Hacker placed down",
				filter = {
					difficulty = "Easy",
					mode = "Hardcore",
					result = "Triumph",
					tower = "Hacker"
				}
			}
		}
	},
	{
		ids = { "mission:ShadowforgeTinkerer" },
		titles = { "Shadowforge Tinkerer" },
		objectives = {
			{
				index = 4,
				id = "hardcore_engineer",
				type = "quest_tower_match_used",
				amount = 1,
				description = "Triumph Hardcore with Engineer placed down",
				filter = {
					difficulty = "Easy",
					mode = "Hardcore",
					result = "Triumph",
					tower = "Engineer"
				}
			}
		}
	}
}

local function cloneFilter(filter) -- 1 equivalent call inferred from this helper
	if filter then
		return table.clone(filter)
	end

	return nil
end

local function recordMatchesPatch(quest, p): boolean
	local tome = quest.tome
	local id = quest.id
	local id2 = tome and tome.id
	local name = tome and tome.name

	for _, id3 in p.ids do
		if id == id3 or id2 == id3 then
			return true
		end
	end

	for _, title in p.titles do
		if name == title then
			return true
		end
	end

	return false
end

local function isCompletedMissionRecord(state, quest) -- 1 equivalent call inferred from this helper
	local completed = state.completed or {}
	local tome = quest.tome
	return (completed[quest.id] == true or tome and completed[tome.id] == true) and true
		or Quests.isRecordComplete(quest)
end

local function patchObjective(quest, objective): boolean
	local tome = quest.tome

	if not (tome and tome.objectives) then
		return false
	end

	local objective2 = tome.objectives[objective.index]

	if not objective2 then
		return false
	end

	local id = objective2.id

	local v3 = quest.progress
		and quest.progress.objectives
		and (quest.progress.objectives[id] or objective2.current or 0)
		or 0

	local clone = table.clone(objective2)
	clone.id = objective.id
	clone.type = objective.type
	clone.amount = objective.amount
	clone.current = 0
	clone.description = objective.description
	clone.filter = cloneFilter(objective.filter) -- inferred equivalent call
	clone.filterMatchType = "ALL"
	clone.progressType = objective.progressType or "INCREMENT"
	clone.requirement = objective2.requirement or "REQUIRED"
	clone.resetOnFail = objective.resetOnFail

	tome.objectives[objective.index] = clone

	if quest.progress and quest.progress.objectives then
		quest.progress.objectives[id] = nil
		quest.progress.objectives[objective.id] = math.min(v3, objective.amount)
	end

	return true
end

local function migrateHardcoreMissionRework(quests)
	local missions = quests.groups.missions

	if not (missions and missions.quests) then
		return false
	end

	local v3 = false

	for _, quest in missions.quests do
		local completed = quests.completed or {}
		local tome = quest.tome

		if
			completed[quest.id] == true
			or not (not tome or completed[tome.id] ~= true)
			or Quests.isRecordComplete(quest)
		then
			continue
		end

		for _, v4 in v2 do
			if recordMatchesPatch(quest, v4) then
				for _, objective in v4.objectives do
					if patchObjective(quest, objective) then
						v3 = true
					end
				end

				if quest.started and Tome.isCompleted(quest.tome, quest.progress) then
					quest.progress.state = "COMPLETED"
				end

				break
			end
		end
	end

	return v3
end

local function getGeneratedSource(p) -- 1 equivalent call inferred from this helper
	local source = p.source

	if typeof(source) == "string" then
		return string.match(source, "^generated:(.+)$")
	end

	return nil
end

local function isWeeklyResetOnFailReworkRecord(quest): boolean -- 1 equivalent call inferred from this helper
	local tome = quest.tome
	local metadata = tome and tome.metadata

	if typeof(metadata) == "table" and (v[metadata.generatorId] or v[metadata.family] or v[metadata.challenge]) then
		return true
	end

	local generatedSource = getGeneratedSource(quest) -- inferred equivalent call
	return generatedSource ~= nil and v[generatedSource] == true
end

local function migrateWeeklyResetOnFailRework(quests)
	local weekly = quests.groups.weekly

	if not (weekly and weekly.quests) then
		return false
	end

	local v3 = false

	for _, quest in weekly.quests do
		if not isWeeklyResetOnFailReworkRecord(quest) then -- inferred equivalent call
			continue
		end

		local tome = quest.tome

		if not (tome and tome.objectives) then
			continue
		end

		for _, objective in tome.objectives do
			if objective.resetOnFail == nil then
				continue
			end

			objective.resetOnFail = nil
			v3 = true
		end
	end

	return v3
end

local function buildCanonicalMissionIndexes()
	local ServerStorage = game:GetService("ServerStorage")
	local content = ReplicatedStorage:FindFirstChild("Content") or ServerStorage:FindFirstChild("Content")
	local missions = content and content:FindFirstChild("Missions")

	if not missions then
		return {}, {}, false
	end

	local result = {}
	local result2 = {}

	for _, moduleScript in missions:GetChildren() do
		if not moduleScript:IsA("ModuleScript") then
			continue
		end

		local success, result3 = pcall(require, moduleScript)

		if not success or typeof(result3) ~= "table" then
			return {}, {}, false
		end

		local formatted = `mission:{moduleScript.Name}`
		local success2, result4 = pcall(function()
			return Quests.buildTome(result3, { id = formatted, category = "missions" })
		end)

		if not success2 or typeof(result4) ~= "table" then
			return {}, {}, false
		end

		local expirationPolicy = (result4.metadata or {}).expirationPolicy

		if expirationPolicy ~= "REMOVE" and expirationPolicy ~= "RETAIN" then
			return {}, {}, false
		end

		local undeadSolider = {
			id = formatted,
			tome = result4,
			expirationPolicy = expirationPolicy
		}

		result[formatted] = undeadSolider
		result2[undeadSolider.tome.name] = undeadSolider

		if moduleScript.Name == "UndeadSolider" then
			result2["Undead Solider"] = undeadSolider
		end
	end

	return result, result2, true
end

local function hasClaimedReward(p): boolean -- 2 equivalent calls inferred from this helper
	local progress = p.progress

	if not (progress and progress.rewards) then
		return false
	end

	for _, reward in progress.rewards do
		if reward then
			return true
		end
	end

	return false
end

local function getCanonicalMission(p, p2, p3)
	local tome = p.tome
	return p2[p.id] or tome and p2[tome.id] or tome and p3[tome.name]
end

local function rekeyMissionRecord(p, data)
	local tome = p.tome
	local progress = p.progress
	local clone = Tome.clone(data.tome)
	local objectives = {}
	local rewards = {}

	for k, objective in clone.objectives do
		local objective2 = tome.objectives[k]

		local v3 = objective2 and (progress.objectives[objective2.id] or objective2.current or 0) or 0

		objectives[objective.id] = math.clamp(v3, 0, objective.amount)
	end

	for k, reward in clone.rewards do
		local reward2 = tome.rewards[k]
		local v3

		if reward2 then
			v3 = progress.rewards[Tome.getRewardKey(reward2, k)] == true
		else
			v3 = false
		end

		rewards[Tome.getRewardKey(reward, k)] = v3
	end

	local clone2 = table.clone(p)
	clone2.id = data.id
	clone2.tome = clone
	clone2.expirationPolicy = data.expirationPolicy
	clone2.progress = { state = progress.state, objectives = objectives, rewards = rewards }

	if clone2.started and Tome.isCompleted(clone, clone2.progress) then
		clone2.progress.state = "COMPLETED"
	end

	return clone2
end

local function mergeMissionRecords(quest, p, p2)
	local v3 = rekeyMissionRecord(quest, p2)
	local v4 = rekeyMissionRecord(p, p2)

	for k, objective in v4.progress.objectives do
		v3.progress.objectives[k] = math.max(v3.progress.objectives[k] or 0, objective)
	end

	for k, reward in v4.progress.rewards do
		v3.progress.rewards[k] = v3.progress.rewards[k] or reward
	end

	if v4.started and not v3.started then
		v3.started = true
		v3.progress.state = v4.progress.state
	end

	if v3.expires == nil or v4.expires == nil then
		v3.expires = nil
	else
		v3.expires = math.max(v3.expires, v4.expires)
	end

	if v3.started and Tome.isCompleted(v3.tome, v3.progress) then
		v3.progress.state = "COMPLETED"
	end

	return v3
end

local function migrateMissionIntegrityRework(quests)
	local canonicalMissionIndexes, v3, v4 = buildCanonicalMissionIndexes()

	if not v4 then
		return false, false
	end

	local missions = quests.groups.missions

	if not (missions and missions.quests) then
		return false, true
	end

	local v5 = {}

	for k, quest in missions.quests do
		table.insert(v5, { key = k, record = quest })
	end

	local flag = false
	local v6 = false

	for _, v7 in v5 do
		local key = v7.key
		local record = v7.record

		if missions.quests[key] ~= record then
			continue
		end

		local tome = record.tome
		local v8 = canonicalMissionIndexes[record.id]
			or tome and canonicalMissionIndexes[tome.id]
			or tome and v3[tome.name]

		if not v8 then
			continue
		end

		local completed = quests.completed or {}
		local tome2 = record.tome

		if
			completed[record.id] == true
			or not (not tome2 or completed[tome2.id] ~= true)
			or Quests.isRecordComplete(record)
		then
			continue
		end

		local v9
		v9 = hasClaimedReward(record) -- inferred equivalent call

		if v9 then
			continue
		end

		if record.expires and Quests.isTimestampExpired(record.expires) and v8.expirationPolicy == "REMOVE" then
			missions.quests[key] = nil

			if quests.trackedQuestIds then
				quests.trackedQuestIds[record.id] = nil
				quests.trackedQuestIds[key] = nil
			end

			if quests.trackedQuestId == record.id or quests.trackedQuestId == key then
				quests.trackedQuestId = nil
			end

			flag = true
		else
			local v10 = rekeyMissionRecord(record, v8)
			local quest = missions.quests[v8.id]

			if quest and quest ~= record then
				local v11 = isCompletedMissionRecord(quests, quest) or hasClaimedReward(quest) -- inferred equivalent call
				local v12 = quest.expires and Quests.isTimestampExpired(quest.expires)

				if v11 then
					v10 = quest
				elseif v8.expirationPolicy ~= "REMOVE" or not v12 then
					v10 = mergeMissionRecords(quest, v10, v8)
				end
			end

			missions.quests[key] = nil
			missions.quests[v8.id] = v10

			if quests.trackedQuestIds and (quests.trackedQuestIds[record.id] or quests.trackedQuestIds[key]) then
				quests.trackedQuestIds[record.id] = nil
				quests.trackedQuestIds[key] = nil
				quests.trackedQuestIds[v8.id] = true
				flag = true
			end

			if quests.trackedQuestId == record.id or quests.trackedQuestId == key then
				quests.trackedQuestId = v8.id
				flag = true
			end
		end

		v6 = true
	end

	if flag then
		Quests.syncPrimaryTrackedQuestId(quests)
	end

	return v6, true
end

local function reconcileGroup(k: string, group)
	local group2 = Quests.Groups[k]
	local v3

	if typeof(group.quests) == "table" then
		v3 = false
	else
		group.quests = {}
		v3 = true
	end

	if not group2 then
		return v3
	end

	if group.claimToStart ~= group2.claimToStart then
		group.claimToStart = group2.claimToStart
		v3 = true
	end

	if group.maxClaimableQuests ~= group2.maxClaimableQuests then
		group.maxClaimableQuests = group2.maxClaimableQuests
		v3 = true
	end

	if group.groupOnly ~= group2.groupOnly then
		group.groupOnly = group2.groupOnly
		v3 = true
	end

	if group.currentOrder == nil and group2.groupOnly then
		group.currentOrder = 1
		return true
	end

	return v3
end

return {
	reconcile = function(self)
		local v3

		if typeof(self.Quests) == "table" then
			v3 = false
		else
			self.Quests = Quests.createData()
			v3 = true
		end

		local quests = self.Quests

		if typeof(quests.groups) ~= "table" then
			quests.groups = {}
			v3 = true
		end

		if typeof(quests.completed) ~= "table" then
			quests.completed = {}
			v3 = true
		end

		if typeof(quests.migrations) ~= "table" then
			quests.migrations = {}
			v3 = true
		end

		local migrations = quests.migrations

		if typeof(quests.trackedQuestIds) ~= "table" then
			quests.trackedQuestIds = {}
			v3 = true
		end

		if quests.trackedQuestId and not quests.trackedQuestIds[quests.trackedQuestId] then
			quests.trackedQuestIds[quests.trackedQuestId] = true
			v3 = true
		end

		for k, group in quests.groups do
			if typeof(group) == "table" then
				if reconcileGroup(k, group) then
					v3 = true
				end
			else
				quests.groups[k] = Quests.createGroup(k)
				v3 = true
			end
		end

		if migrations.HardcoreMissionRework ~= 2 then
			migrateHardcoreMissionRework(quests)

			migrations.HardcoreMissionRework = 2
			v3 = true
		end

		if migrations.WeeklyResetOnFailRework ~= 1 then
			migrateWeeklyResetOnFailRework(quests)

			migrations.WeeklyResetOnFailRework = 1
			v3 = true
		end

		if migrations.MissionIntegrityRework ~= 1 then
			local v4, v5 = migrateMissionIntegrityRework(quests)

			if v5 then
				migrations.MissionIntegrityRework = 1
				v3 = true
			else
				v3 = v4 and true or v3
			end
		end

		if self.Contracts ~= nil then
			self.Contracts = nil
			return true
		end

		return v3
	end
}