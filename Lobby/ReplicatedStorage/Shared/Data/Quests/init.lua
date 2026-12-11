local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.QuestTypes)
local Tome = require(ReplicatedStorage.Shared.Tome)

local Groups = require(script.Groups)

local Quests = {}
Quests.Groups = Groups

local function hasListValue(list, p): boolean -- 4 equivalent calls inferred from this helper
	return p ~= nil and typeof(list) == "table" and (list[p] ~= nil or table.find(list, p) ~= nil)
end

local function ownsSkin(data, tower: string?, skin: string?): boolean
	if not (data and tower and skin) then
		return false
	end

	local skins = data.Skins

	if typeof(skins) ~= "table" then
		return false
	end

	for _, name in skins[tower] or {} do
		if typeof(name) == "table" then
			name = name.Name
		end

		if name == skin then
			return true
		end
	end

	return false
end

function Quests.isOwnedReward(data, data2)
	if not data2 then
		return false
	end

	local kind = data.type

	if kind == "tower" then
		if data.skin then
			return ownsSkin(data2, data.tower, data.skin)
		end

		local troops = data2.Troops
		return typeof(troops) == "table" and troops[data.tower] ~= nil
	elseif kind == "nametag" then
		return hasListValue(data2.Nametags, data.tag or data.name) -- inferred equivalent call
	elseif kind == "emote" then
		return hasListValue(data2.Emotes, data.emote or data.name) -- inferred equivalent call
	elseif kind == "sticker" then
		return hasListValue(data2.Stickers, data.sticker or data.name) -- inferred equivalent call
	else
		if kind ~= "flair" then
			return false
		end

		return hasListValue(data2.Flairs, data.flair or data.name) -- inferred equivalent call
	end
end

function Quests.hasOwnedMissionReward(p, p2): boolean
	local flag = false

	for _, reward in p.tome.rewards do
		if reward.type ~= "tower" then
			continue
		end

		if Quests.isOwnedReward(reward, p2) then
			return true
		end

		flag = true
	end

	if flag then
		return false
	end

	for _, reward in p.tome.rewards do
		if Quests.isOwnedReward(reward, p2) then
			return true
		end
	end

	return false
end

function Quests.createData()
	return {
		groups = {},
		completed = {},
		migrations = {},
		trackedQuestIds = {},
		trackedQuestId = nil
	}
end

function Quests:getTrackedQuestIdSet()
	local trackedQuestIdSet = self.trackedQuestIds

	if not trackedQuestIdSet then
		trackedQuestIdSet = {}
		self.trackedQuestIds = trackedQuestIdSet
	end

	if self.trackedQuestId then
		trackedQuestIdSet[self.trackedQuestId] = true
	end

	return trackedQuestIdSet
end

function Quests:syncPrimaryTrackedQuestId()
	local trackedQuestIds = self.trackedQuestIds

	if not trackedQuestIds then
		trackedQuestIds = {}
		self.trackedQuestIds = trackedQuestIds

		if self.trackedQuestId then
			trackedQuestIds[self.trackedQuestId] = true
		end
	end

	self.trackedQuestId = nil

	for k, v in trackedQuestIds do
		if v then
			self.trackedQuestId = k
			break
		end
	end

	return self.trackedQuestId
end

function Quests.untrackQuest(p, p2: string): boolean
	local trackedQuestIdSet = Quests.getTrackedQuestIdSet(p)

	if not trackedQuestIdSet[p2] then
		return false
	end

	trackedQuestIdSet[p2] = nil
	Quests.syncPrimaryTrackedQuestId(p)

	return true
end

function Quests.createGroup(p: string)
	local v = Groups[p] or {}

	return {
		quests = {},
		claimToStart = v.claimToStart,
		maxClaimableQuests = v.maxClaimableQuests,
		currentOrder = v.groupOnly and 1 or nil,
		groupOnly = v.groupOnly
	}
end

function Quests.buildTome(p, p2)
	local tome

	if typeof(p) == "table" and typeof(p.build) == "function" then
		tome = p.build()
	else
		tome = Tome.clone(p)
	end

	if p2 then
		tome.id = p2.id or tome.id
		tome.category = p2.category or tome.category
	end

	return tome
end

function Quests.createRecord(p, options)
	local v = options or {}
	local tome = Quests.buildTome(p, { id = v.id, category = v.category })

	local metadata = tome.metadata or {}
	local started = v.started == true
	local state = v.state or started and "IN_PROGRESS" or "AVAILABLE"

	return {
		id = v.id or tome.id,
		tome = tome,
		progress = Tome.createProgress(tome, state),
		started = started,
		expires = v.expires,
		order = v.order,
		source = v.source,
		price = v.price or tome.cost and tome.cost.amount,
		currency = v.currency or tome.cost and tome.cost.currency,
		productId = v.productId or metadata.productId,
		expirationPolicy = v.expirationPolicy or metadata.expirationPolicy or v.expires and "REMOVE" or nil,
		metadata = v.metadata
	}
end

function Quests.isTimestampExpired(p: number?): boolean
	if p then
		return p < workspace:GetServerTimeNow()
	end

	return false
end

function Quests.isGroupExpired(p, p2: string)
	local group = Groups[p2]

	if group and group.disabled then
		return true
	end

	return Quests.isTimestampExpired(p.expires)
end

function Quests.countStarted(p)
	local count = 0

	for _, quest in p.quests do
		if quest.started and quest.progress.state ~= "COMPLETED" then
			count += 1
		end
	end

	return count
end

function Quests.canStartQuest(data): boolean
	if not data.claimToStart then
		return true
	end

	local count = 0

	for _ in data.quests do
		count += 1
	end

	return Quests.countStarted(data) < (data.maxClaimableQuests or count + 1)
end

function Quests.hydrateRecord(data)
	return {
		id = data.id,
		group = data.tome.category or data.source or "quests",
		quest = Tome.fromProgress(data.tome, data.progress),
		started = data.started,
		expires = data.expires,
		order = data.order,
		source = data.source,
		price = data.price,
		currency = data.currency,
		productId = data.productId,
		expirationPolicy = data.expirationPolicy
	}
end

function Quests:toClientState(items)
	local trackedQuestIdSet = Quests.getTrackedQuestIdSet(self)
	local groups = {}

	local ids = {}

	for k, group in self.groups do
		groups[k] = {}

		for _, quest in group.quests do
			table.insert(groups[k], Quests.hydrateRecord(quest))

			if trackedQuestIdSet[quest.id] then
				table.insert(ids, quest.id)
			end
		end

		table.sort(groups[k], function(a, b): boolean
			return (a.order or 0) < (b.order or 0)
		end)
	end

	table.sort(ids)
	self.trackedQuestId = ids[1]
	local availableMissions

	if items then
		availableMissions = {}

		for _, item in items do
			table.insert(availableMissions, Quests.hydrateRecord(item))
		end
	end

	return {
		groups = groups,
		availableMissions = availableMissions,
		trackedQuestIds = ids,
		trackedQuestId = self.trackedQuestId
	}
end

function Quests.getGroupByQuestId(items, p: string)
	for k, item in items do
		if item.quests[p] then
			return item, k
		end
	end

	return nil
end

function Quests.getRecordById(p, p2: string)
	local groupByQuestId, v = Quests.getGroupByQuestId(p.groups, p2)

	if groupByQuestId then
		return groupByQuestId.quests[p2], groupByQuestId, v
	end

	return nil
end

function Quests.isRecordComplete(p)
	return p.progress.state == "COMPLETED" or Tome.isCompleted(p.tome, p.progress)
end

function Quests.getRelevantEvents(items)
	local typeSet = {}

	for _, item in items do
		if not item.started or Quests.isRecordComplete(item) then
			continue
		end

		for _, objective in item.tome.objectives do
			if not Tome.isObjectiveCompleted(item.progress, objective) then
				typeSet[objective.type] = true
			end
		end
	end

	return typeSet
end

function Quests.getRecordsByRewardType(items, p: string)
	local quests = {}

	for _, item in items do
		for k, quest in item.quests do
			for _, reward in quest.tome.rewards do
				if reward.type == p then
					quests[k] = quest
					break
				end
			end
		end
	end

	return quests
end

function Quests.retireGeneratedRecords(p: string, p2, callback)
	if p ~= "daily" and p ~= "weekly" then
		return false
	end

	local flag = false

	for k, quest in p2.quests do
		if
			not quest.source
			or not string.match(quest.source, "^generated:")
			or (callback(quest) or Quests.isRecordComplete(quest))
		then
			continue
		end

		p2.quests[k] = nil
		flag = true
	end

	if flag then
		p2.generated = false
	end

	return flag
end

function Quests.markRecordCompleted(p)
	local clone = table.clone(p)
	local progress = Tome.createProgress(p.tome, "COMPLETED")

	for _, objective in p.tome.objectives do
		progress.objectives[objective.id] = objective.amount
	end

	clone.progress = progress
	clone.started = true

	return clone
end

return Quests