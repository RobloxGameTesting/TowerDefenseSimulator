local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Skills = require(ReplicatedStorage.Shared.Data.Skills)

local gameState = nil

local function getGameState() -- 5 equivalent calls inferred from this helper
	if not gameState then
		local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
		gameState = GameState
	end

	return gameState
end

local function setReplicatedGameState(p: string, p2) -- 2 equivalent calls inferred from this helper
	local gameState2 = getGameState() -- inferred equivalent call
	gameState2[p] = p2

	if gameState2.Replicator then
		gameState2.Replicator:Set(p, p2)
	end
end

local function getPlayerSkill(p, p2)
	local v = (getGameState().Skills or {})[tostring(p.UserId)] or {} -- inferred equivalent call

	local node = Skills.nodes[p2]
	local playerSkill = math.max(0, v[Enum2.SkillTreeNode.ToString(p2)] or 0)

	if node.skillLevelCap then
		playerSkill = math.min(playerSkill, node.skillLevelCap)
	end

	return playerSkill
end

local function getAveragePlayerSkill(p)
	local total = 0
	local count = 0

	local node = Skills.nodes[p]
	getGameState() -- inferred equivalent call

	for _, v in gameState.Skills or {} do
		local v2 = v[Enum2.SkillTreeNode.ToString(p)]

		if not v2 then
			continue
		end

		if node.skillLevelCap then
			v2 = math.min(v2, node.skillLevelCap)
		end

		total += v2
		count += 1
	end

	local averagePlayerSkill = math.max(0, (math.round(count > 0 and total / count or 0)))

	if node.skillLevelCap then
		averagePlayerSkill = math.min(averagePlayerSkill, node.skillLevelCap)
	end

	return averagePlayerSkill
end

local function getTotalCost(p, p2: number)
	local node = Skills.nodes[p]

	local total = 0
	local currency = nil

	if not node then
		return currency, 0
	end

	if node.skillLevelCap then
		p2 = math.min(p2, node.skillLevelCap)
	end

	for i = 1, p2 do
		local costPerLevel = node.costPerLevel(i)
		currency = costPerLevel.currency

		total += math.floor(costPerLevel.amount)
	end

	return currency, total
end

local function getTotalSkillCreditCost(p, item: number) -- 1 equivalent call inferred from this helper
	local totalCost, totalSkillCreditCost = getTotalCost(p, item)

	if totalCost == "coins" then
		return totalSkillCreditCost
	end

	assert(false, `Expected currency to be "coins", got {totalCost}`)
end

local function evaluateSkill(p, p2: number)
	local node = Skills.nodes[p]

	if not node then
		return 0
	end

	if node.skillLevelCap then
		p2 = math.min(p2, node.skillLevelCap)
	end

	return node.valuePerLevel((math.max(0, p2)))
end

local function getAndEvaluatePlayerSkill(p, p2)
	return evaluateSkill(p2, getPlayerSkill(p, p2))
end

local function getAndEvaluateAveragePlayerSkill(p)
	return evaluateSkill(p, getAveragePlayerSkill(p))
end

local function getPlayerSkillState(p, p2)
	local v = (getGameState().SkillStates or {})[tostring(p.UserId)] -- inferred equivalent call

	if v then
		return v[tostring(p2)]
	end

	return nil
end

local SkillsUtil = {}
SkillsUtil.skill = getPlayerSkill
SkillsUtil.avgSkill = getAveragePlayerSkill
SkillsUtil.skillEval = getAndEvaluatePlayerSkill
SkillsUtil.avgSkillEval = getAndEvaluateAveragePlayerSkill
SkillsUtil.evaluate = evaluateSkill
SkillsUtil.getSkillState = getPlayerSkillState

function SkillsUtil.setSkillState(p, p2, p3)
	local userId = tostring(p.UserId)
	local v = tostring(p2)

	local clone = table.clone(getGameState().SkillStates or {}) -- inferred equivalent call
	local clone2 = table.clone(clone[userId] or {})

	clone2[v] = p3
	clone[userId] = clone2
	setReplicatedGameState("SkillStates", clone) -- inferred equivalent call
end

function SkillsUtil.resetSkillStates()
	setReplicatedGameState("SkillStates", {}) -- inferred equivalent call
end

function SkillsUtil.getVersionedTotalCost(p, p2: number, p3: number)
	local previousVersion = Skills.previousVersions[p2]

	local v = previousVersion and previousVersion[p]
	local node = Skills.nodes[p]

	if not (v and node) then
		return nil, 0
	end

	local total = 0

	if node.skillLevelCap then
		p3 = math.min(p3, node.skillLevelCap)
	end

	for i = 1, p3 do
		total += v.calculate(i, p2)
	end

	return v.currency, total
end

function SkillsUtil.getRefundUpfrontCost(p: number)
	return (math.min(5000, p * 200 + 200))
end

function SkillsUtil.getRefund(items)
	local total = 0

	for k, item in items do
		local v = Enum2.SkillTreeNode[k]

		if not v or item < 1 then
			continue
		end

		total += getTotalSkillCreditCost(v, item) -- inferred equivalent call
	end

	return (math.floor(total * 0.95))
end

function SkillsUtil.splitCoinCost(p: number, p2: number)
	local v = math.max(0, (math.min(math.floor(p), p2)))
	return v, p2 - v
end

SkillsUtil.getTotalSkillCreditCost = getTotalSkillCreditCost
SkillsUtil.getTotalCost = getTotalCost
return SkillsUtil