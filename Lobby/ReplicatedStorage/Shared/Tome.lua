local function cloneQuest(quest)
	local clone = table.clone(quest)

	clone.objectives = {}

	for k, objective in quest.objectives do
		local clone2 = table.clone(objective)

		if objective.filter then
			clone2.filter = table.clone(objective.filter)
		end

		clone.objectives[k] = clone2
	end

	clone.rewards = {}

	for k, reward in quest.rewards do
		clone.rewards[k] = table.clone(reward)
	end

	if quest.cost then
		clone.cost = table.clone(quest.cost)
	end

	if quest.tags then
		clone.tags = table.clone(quest.tags)
	end

	if quest.templateVariables then
		clone.templateVariables = table.clone(quest.templateVariables)
	end

	if quest.metadata then
		clone.metadata = table.clone(quest.metadata)
	end

	return clone
end

local function generateId()
	local v = {}

	for i = 1, 16 do
		v[i] = math.random(0, 255)
	end

	v[7] = bit32.bor(bit32.band(v[7], 15), 64)
	v[9] = bit32.bor(bit32.band(v[9], 63), 128)

	return string.gsub(
		string.format(
			"%02x%02x%02x%02x-%02x%02x-%02x%02x-%02x%02x-%02x%02x%02x%02x%02x%02x",
			v[1],
			v[2],
			v[3],
			v[4],
			v[5],
			v[6],
			v[7],
			v[8],
			v[9],
			v[10],
			v[11],
			v[12],
			v[13],
			v[14],
			v[15],
			v[16]
		),
		"-",
		""
	)
end

local function processTemplate(value: string, templateVariables)
	local v = string.gsub(value, "%$(%d+)", function(p: string)
		local v = tonumber(p)

		if v then
			return (tostring(templateVariables[v] or ""))
		end

		return ""
	end)

	return (string.gsub(v, "%${([%w_]+)}", function(p: string)
		return (tostring(templateVariables[p] or ""))
	end))
end

local function parseComparison(value)
	if type(value) ~= "string" then
		return "=", value
	end

	local v, v2 = string.match(value, "^([<>=!]+)(.+)$")

	if not v then
		return "=", value
	end

	local v3 = tonumber(v2)

	if v3 == nil then
		return v, v2
	end

	return v, v3
end

local function isArray(value): boolean
	if type(value) ~= "table" then
		return false
	end

	local count = 0

	for k in value do
		if type(k) ~= "number" or k < 1 or k % 1 ~= 0 then
			return false
		end

		count += 1
	end

	return count == #value and count > 0
end

local function evaluateComparison(value, value2): boolean
	if isArray(value2) then
		for _, v in value2 do
			if evaluateComparison(value, v) then
				return true
			end
		end

		return false
	else
		local v, v2

		if type(value2) == "string" then
			v, v2 = string.match(value2, "^([<>=!]+)(.+)$")

			if v then
				local v3 = tonumber(v2)

				if v3 ~= nil then
					v2 = v3
				end
			else
				v2 = value2
				v = "="
			end
		else
			v2 = value2
			v = "="
		end

		if (v == ">" or v == ">=" or v == "<" or v == "<=") and (type(value) ~= "number" or type(v2) ~= "number") then
			return false
		end

		if v == "=" then
			return value == v2
		elseif v == "!=" then
			return value ~= v2
		elseif v == ">" then
			return v2 < value
		elseif v == ">=" then
			return v2 <= value
		elseif v == "<" then
			return value < v2
		elseif v == "<=" then
			return value <= v2
		end

		return value == value2
	end
end

local function getMetadataValue(p, value: string) -- 1 equivalent call inferred from this helper
	local v = p[value]

	if v ~= nil then
		return v
	end

	local v2 = string.match(value, "^([%a_]+)%d*$")

	if v2 and v2 ~= value then
		return p[v2]
	end

	return nil
end

local function filterMatchesPositionalArg(args, p): boolean -- 1 equivalent call inferred from this helper
	if not args then
		return false
	end

	for _, item in args do
		if evaluateComparison(item, p) then
			return true
		end
	end

	return false
end

local function matchesFilter(objective, p)
	if not objective.filter then
		return true
	end

	if not p then
		return false
	end

	local filterMatchType = objective.filterMatchType or "ALL"

	local args = p.args
	local v = false

	for k, v2 in objective.filter do
		local metadataValue = getMetadataValue(p, k) -- inferred equivalent call
		local v3

		if metadataValue == nil then
			v3 = filterMatchesPositionalArg(args, v2) -- inferred equivalent call
		else
			v3 = evaluateComparison(metadataValue, v2)
		end

		if filterMatchType == "ALL" and not v3 then
			return false
		end

		if filterMatchType == "ANY" and v3 then
			v = true
		end
	end

	return filterMatchType == "ALL" or v
end

local function getRewardKey(p, k: number) -- 4 equivalent calls inferred from this helper
	return p.id or `{p.type}:{k}`
end

local function getObjectiveProgress(p, p2) -- 4 equivalent calls inferred from this helper
	local objective = p.objectives[p2.id]

	if objective == nil then
		return p2.current or 0
	end

	return objective
end

local function isObjectiveCompleted(p, objective): boolean -- 5 equivalent calls inferred from this helper
	return getObjectiveProgress(p, objective) >= objective.amount -- inferred equivalent call
end

local function isCompleted(p, p2): boolean
	for _, objective in p.objectives do
		if objective.requirement == "REQUIRED" and not isObjectiveCompleted(p2, objective) then -- inferred equivalent call
			return false
		end
	end

	return true
end

local function getCurrentObjectives(p, data, kind: string?, metadata)
	local objectives = {}

	if p.objectiveMode == "PARALLEL" then
		for _, objective in p.objectives do
			if
				isObjectiveCompleted(data, objective) -- inferred equivalent call
				or not (not kind or objective.type == kind)
				or not matchesFilter(objective, metadata)
			then
				continue
			end

			table.insert(objectives, objective)
		end
	else
		for _, objective in p.objectives do
			if objective.requirement == "OPTIONAL" and isObjectiveCompleted(data, objective) then -- inferred equivalent call
				continue
			end

			if not isObjectiveCompleted(data, objective) then -- inferred equivalent call
				if kind and objective.type ~= kind then
					return objectives
				end

				if matchesFilter(objective, metadata) then
					table.insert(objectives, objective)
				end

				return objectives
			end
		end
	end

	return objectives
end

local function coerceProgressValue(value, p) -- 1 equivalent call inferred from this helper
	if type(value) ~= "boolean" then
		return value
	end

	return if value then p.amount else 0
end

local function createBuilder()
	local builder = {
		_quest = {
			id = generateId(),
			name = "",
			description = "",
			state = "AVAILABLE",
			objectiveMode = "SEQUENTIAL",
			objectives = {},
			rewards = {},
			tags = {}
		}
	}

	function builder.id(id: string)
		builder._quest.id = id
		return builder
	end

	function builder.name(name: string)
		builder._quest.name = name
		return builder
	end

	function builder.description(description: string)
		builder._quest.description = description
		return builder
	end

	function builder.state(state: string)
		builder._quest.state = state
		return builder
	end

	function builder.objectiveMode(objectiveMode: string)
		builder._quest.objectiveMode = objectiveMode
		return builder
	end

	function builder.objective(data)
		local v = {
			id = data.id or generateId(),
			type = data.type,
			amount = data.amount or 1,
			current = 0,
			description = data.description,
			requirement = data.requirement or "REQUIRED",
			progressType = data.progressType or "INCREMENT",
			itemId = data.itemId,
			filter = data.filter,
			filterMatchType = data.filterMatchType or "ALL",
			order = data.order,
			resetOnFail = data.resetOnFail
		}

		table.insert(builder._quest.objectives, v)
		return builder
	end

	function builder.reward(p)
		local clone = table.clone(p)
		clone.deliveryType = p.deliveryType or "CLAIM_REQUIRED"
		clone.claimed = p.claimed == true

		table.insert(builder._quest.rewards, clone)
		return builder
	end

	function builder.cost(p)
		builder._quest.cost = { currency = p.currency, amount = p.amount }

		return builder
	end

	function builder.withCategory(category: string)
		builder._quest.category = category
		return builder
	end

	function builder.withTags(...)
		builder._quest.tags = { ... }
		return builder
	end

	function builder.withMetadata(metadata)
		builder._quest.metadata = metadata
		return builder
	end

	function builder.withTemplate(templateVariables)
		builder._quest.templateVariables = templateVariables

		builder._quest.name = processTemplate(builder._quest.name, templateVariables)
		builder._quest.description = processTemplate(builder._quest.description, templateVariables)

		for _, objective in builder._quest.objectives do
			if objective.description then
				objective.description = processTemplate(objective.description, templateVariables)
			end
		end

		return builder
	end

	function builder.build()
		assert(builder._quest.name ~= "", "Quest name is required")
		local v = false

		for _, objective in builder._quest.objectives do
			if objective.requirement == "REQUIRED" then
				v = true
				break
			end
		end

		assert(v, "Quest must have at least one required objective")

		if builder._quest.description == "" then
			builder._quest.description = builder._quest.objectives[1].description or builder._quest.name
		end

		return cloneQuest(builder._quest)
	end

	return builder
end

local Tome = {}
Tome.create = createBuilder
Tome.clone = cloneQuest

function Tome.createProgress(data, p: string?)
	local progress = {
		state = p or data.state,
		objectives = {},
		rewards = {}
	}

	for _, objective in data.objectives do
		progress.objectives[objective.id] = objective.current or 0
	end

	for k, reward in data.rewards do
		progress.rewards[getRewardKey(reward, k)] = reward.claimed == true -- inferred equivalent call
	end

	return progress
end

function Tome.fromProgress(p, p2)
	local clone = table.clone(p)
	clone.state = p2.state

	local clone2 = table.clone(p.objectives)

	for k, v in clone2 do
		local clone3 = table.clone(v)
		clone3.current = getObjectiveProgress(p2, v) -- inferred equivalent call
		clone2[k] = clone3
	end

	clone.objectives = clone2

	local clone3 = table.clone(p.rewards)

	for k, v in clone3 do
		local clone4 = table.clone(v)
		clone4.claimed = p2.rewards[getRewardKey(v, k)] == true -- inferred equivalent call
		clone3[k] = clone4
	end

	clone.rewards = clone3

	return clone
end

function Tome.applyProgress(p, data, data2)
	if data.state == "COMPLETED" or data.state == "FAILED" then
		return data, false, false
	end

	local objectives = data2.objectiveId and {} or getCurrentObjectives(p, data, data2.type, data2.metadata)

	if data2.objectiveId then
		for _, objective in p.objectives do
			if objective.id == data2.objectiveId then
				if matchesFilter(objective, data2.metadata) then
					table.insert(objectives, objective)
				end

				break
			end
		end
	end

	if #objectives == 0 then
		return data, false, false
	end

	local v = {
		state = data.state,
		objectives = table.clone(data.objectives),
		rewards = table.clone(data.rewards)
	}
	local v2 = false

	for _, v3 in objectives do
		local objectiveProgress = getObjectiveProgress(v, v3) -- inferred equivalent call
		local v4 = coerceProgressValue(data2.value, v3) -- inferred equivalent call

		if v3.progressType ~= "SET_VALUE" then
			v4 = objectiveProgress + v4
		end

		local v5 = math.clamp(v4, 0, v3.amount)

		if v5 == objectiveProgress then
			continue
		end

		v.objectives[v3.id] = v5
		v2 = true
	end

	local v3 = false

	if v2 and isCompleted(p, v) then
		v.state = "COMPLETED"
		v3 = true
	elseif v2 and v.state == "AVAILABLE" then
		v.state = "IN_PROGRESS"
	end

	return v, v2, v3
end

function Tome.markRewardsClaimed(p, data)
	local v = {
		state = data.state,
		objectives = table.clone(data.objectives),
		rewards = table.clone(data.rewards)
	}

	for k, reward in p.rewards do
		v.rewards[getRewardKey(reward, k)] = true -- inferred equivalent call
	end

	return v
end

function Tome.areRewardsClaimed(p, p2): boolean
	for k, reward in p.rewards do
		if not p2.rewards[getRewardKey(reward, k)] then -- inferred equivalent call
			return false
		end
	end

	return true
end

function Tome.resetProgress(p, p2)
	local v = {
		state = "IN_PROGRESS",
		objectives = table.clone(p2.objectives),
		rewards = table.clone(p2.rewards)
	}

	for _, objective in p.objectives do
		v.objectives[objective.id] = 0
	end

	return v
end

function Tome.resetFailedObjectives(p, data)
	if data.state == "COMPLETED" then
		return data, false
	end

	local v = nil

	for _, objective in p.objectives do
		if
			not objective.resetOnFail
			or (isObjectiveCompleted(data, objective) or getObjectiveProgress(data, objective) <= 0) -- inferred equivalent call
		then
			continue
		end

		v = v or {
			state = data.state,
			objectives = table.clone(data.objectives),
			rewards = table.clone(data.rewards)
		}

		v.objectives[objective.id] = 0
	end

	if v then
		return v, true
	end

	return data, false
end

Tome.isCompleted = isCompleted
Tome.isObjectiveCompleted = isObjectiveCompleted
Tome.getCurrentObjectives = getCurrentObjectives
Tome.matchesFilter = matchesFilter
Tome.getRewardKey = getRewardKey
Tome.formatString = processTemplate
Tome.generateId = generateId
return Tome