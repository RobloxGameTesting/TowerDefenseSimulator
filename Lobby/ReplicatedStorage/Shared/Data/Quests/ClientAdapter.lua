local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.QuestTypes)
require(ReplicatedStorage.Shared.Tome)

local ClientAdapter = {}

local function getObjectiveSortOrder(objective, index: number) -- 2 equivalent calls inferred from this helper
	return objective.order or index
end

function ClientAdapter.getObjectives(p)
	local v = {}

	for k, objective in p.quest.objectives do
		v[k] = { index = k, objective = objective }
	end

	table.sort(v, function(a, b): boolean
		local objectiveSortOrder = getObjectiveSortOrder(a.objective, a.index) -- inferred equivalent call
		local objectiveSortOrder2 = getObjectiveSortOrder(b.objective, b.index) -- inferred equivalent call

		if objectiveSortOrder == objectiveSortOrder2 then
			return a.index < b.index
		end

		return objectiveSortOrder < objectiveSortOrder2
	end)

	local objectives = {}

	for k, v2 in v do
		objectives[k] = v2.objective
	end

	return objectives
end

function ClientAdapter.getTrackedQuestIdSet(p)
	local trackedQuestIdSet = {}
	local trackedQuestIds = p and p.trackedQuestIds

	if trackedQuestIds then
		for k, trackedQuestId in trackedQuestIds do
			if type(trackedQuestId) == "string" then
				trackedQuestIdSet[trackedQuestId] = true
			elseif type(k) == "string" and trackedQuestId == true then
				trackedQuestIdSet[k] = true
			end
		end
	end

	local trackedQuestId = p and p.trackedQuestId

	if trackedQuestId then
		trackedQuestIdSet[trackedQuestId] = true
	end

	return trackedQuestIdSet
end

function ClientAdapter.isTracked(p, p2): boolean
	local trackedQuestIdSet = ClientAdapter.getTrackedQuestIdSet(p2)

	return trackedQuestIdSet[p.id] == true or trackedQuestIdSet[p.quest.id] == true
end

function ClientAdapter.getGroup(p, p2: string)
	if p and p.groups then
		return p.groups[p2] or {}
	end

	return {}
end

function ClientAdapter.getAvailableMissions(p)
	if p and p.availableMissions then
		return p.availableMissions
	end

	return {}
end

function ClientAdapter.getMissionRecords(p)
	return ClientAdapter.getGroup(p, "missions")
end

function ClientAdapter.isComplete(p): boolean
	if p.quest.state == "COMPLETED" then
		return true
	end

	for _, objective in p.quest.objectives do
		if objective.requirement ~= "OPTIONAL" and objective.current < objective.amount then
			return false
		end
	end

	return true
end

function ClientAdapter.areRewardsClaimed(p): boolean
	for _, reward in p.quest.rewards do
		if reward.claimed ~= true then
			return false
		end
	end

	return true
end

function ClientAdapter.isClaimable(p)
	local v = p.started and ClientAdapter.isComplete(p)

	if v then
		if #p.quest.rewards > 0 then
			return not ClientAdapter.areRewardsClaimed(p)
		end

		return false
	end

	return v
end

function ClientAdapter.getProgress(p)
	local objectives = ClientAdapter.getObjectives(p)

	local v = objectives[1]
	local total = 0
	local total2 = 0
	local v2 = 0
	local v3 = false
	local currentObjectiveIndex = 1

	for k, objective in objectives do
		local v4 = math.min(objective.current, objective.amount)
		total += v4
		total2 += objective.amount

		if objective.amount <= v4 then
			v2 += 1
		end

		if not (objective.current < objective.amount) or v3 then
			continue
		end

		currentObjectiveIndex = k
		v = objective
		v3 = true
	end

	local v4 = #objectives == 0 and 1 or total2

	if not (#objectives > 1) then
		v2 = total
	end

	local totalAmount = #objectives > 1 and #objectives or v4
	local v5

	if v then
		v5 = v.current or total
	else
		v5 = total
	end

	local amount

	if v then
		amount = v.amount or v4
	else
		amount = v4
	end

	local v6 = not (v4 > 0) and 0 or total / v4
	local v7 = not (totalAmount > 0) and 0 or v2 / totalAmount
	local summaryDescription

	if #objectives > 1 then
		summaryDescription = `{v2} / {totalAmount} objectives complete`
	elseif v and v.description then
		summaryDescription = v.description
	else
		summaryDescription = p.quest.description
	end

	local progress = {
		current = math.floor(v5),
		amount = amount,
		totalCurrent = math.floor(v2),
		totalAmount = totalAmount,
		progress = math.clamp(v6, 0, 1),
		description = 0,
		summaryDescription = 0,
		summaryProgress = 0,
		currentObjectiveIndex = 0,
		totalObjectives = 0
	}
	local description

	if v and v.description then
		description = v.description
	else
		description = p.quest.description
	end

	progress.description = description

	progress.summaryDescription = summaryDescription
	progress.summaryProgress = math.clamp(v7, 0, 1)
	progress.currentObjectiveIndex = currentObjectiveIndex
	progress.totalObjectives = math.max(#objectives, 1)
	return progress
end

function ClientAdapter.getQuestAction(data, p)
	if ClientAdapter.isClaimable(data) then
		return { kind = "claim", label = "CLAIM" }
	end

	if ClientAdapter.isComplete(data) then
		return nil
	end

	if p.isAvailableMission then
		if (data.price or 0) > 0 then
			return { kind = "purchaseMission", label = "PURCHASE", questId = data.id }
		end

		return { kind = "startMission", label = "START" }
	elseif p.groupName == "missions" then
		if data.started and not ClientAdapter.isComplete(data) then
			return { kind = "cancelMission", label = "CANCEL" }
		end

		if data.started then
			return nil
		end

		return { kind = "startMission", label = "START" }
	elseif ClientAdapter.isTracked(data, p) then
		return { kind = "untrack", label = "UNTRACK" }
	else
		return { kind = "track", label = "TRACK" }
	end
end

function ClientAdapter.getMissionLockText(data)
	if data.locked ~= true then
		return nil
	end

	if data.lockReason == "MISSING_TOWER" then
		for _, reward in data.quest.rewards do
			if reward.type == "tower" and reward.skin and reward.tower then
				return `Own {reward.tower} to unlock`
			end
		end
	end

	return "Mission requirements not met"
end

function ClientAdapter.findRecordById(p, p2: string?)
	if not (p and p2) then
		return nil
	end

	for _, group in p.groups do
		for _, v in group do
			if v.id == p2 or v.quest.id == p2 then
				return v
			end
		end
	end

	if p.availableMissions then
		for _, availableMission in p.availableMissions do
			if availableMission.id == p2 or availableMission.quest.id == p2 then
				return availableMission
			end
		end
	end

	return nil
end

return ClientAdapter