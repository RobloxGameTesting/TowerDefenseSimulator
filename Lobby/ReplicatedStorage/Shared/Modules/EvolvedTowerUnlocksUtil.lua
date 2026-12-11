local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local TowerExpUtil = require(ReplicatedStorage.Shared.Modules.TowerExpUtil)

local content = Content("Tower")

local EvolvedTowerUnlocksUtil = {}

local function getTowerProperties(childName: string) -- 2 equivalent calls inferred from this helper
	local child = content:FindFirstChild(childName)
	local stats = child and child:FindFirstChild("Stats")

	if not stats then
		return nil
	end

	local module = require(stats)
	return module.Properties
end

local function getTowerStats(childName: string) -- 1 equivalent call inferred from this helper
	local child = content:FindFirstChild(childName)
	local stats = child and child:FindFirstChild("Stats")

	if stats then
		return require(stats)
	end

	return nil
end

function EvolvedTowerUnlocksUtil.getTowerStats(p: string)
	return getTowerStats(p)
end

function EvolvedTowerUnlocksUtil.getUnlockTree(childName: string)
	local towerProperties = getTowerProperties(childName) -- inferred equivalent call
	return towerProperties and towerProperties.UpgradeUnlockTree
end

function EvolvedTowerUnlocksUtil.getUpgradeId(p: number, p2: number?)
	if p2 and p2 > 0 then
		return `{p}{string.char(64 + p2)}`
	end

	return (tostring(p))
end

local function normalizeUpgradePath(p: string, p2: number, p3: number?) -- 1 equivalent call inferred from this helper
	if not (p3 and p3 > 0) then
		return nil
	end

	local upgradeStats = EvolvedTowerUnlocksUtil.getUpgradeStats(p, p2, nil)
	return if upgradeStats and upgradeStats[1] then p3 else nil
end

function EvolvedTowerUnlocksUtil.getUpgradeStats(childName: string, p: number, p2: number?)
	local towerStats = getTowerStats(childName) -- inferred equivalent call
	local upgrades = towerStats and towerStats.Stats and towerStats.Stats.Default.Upgrades
	local selected = upgrades and upgrades[p]

	if typeof(selected) ~= "table" then
		return nil
	end

	if p2 and p2 > 0 then
		return selected[p2]
	end

	return selected
end

function EvolvedTowerUnlocksUtil.getTowerDisplayName(childName: string)
	local towerProperties = getTowerProperties(childName) -- inferred equivalent call
	return towerProperties and towerProperties.DisplayName or childName
end

function EvolvedTowerUnlocksUtil.getNodeForUpgrade(p: string, p2: number, p3: number?)
	local unlockTree = EvolvedTowerUnlocksUtil.getUnlockTree(p)

	if not unlockTree then
		return nil, nil
	end

	p3 = normalizeUpgradePath(p, p2, p3) -- inferred equivalent call
	local upgradeId = EvolvedTowerUnlocksUtil.getUpgradeId(p2, p3)

	for k, node in unlockTree.Nodes do
		if EvolvedTowerUnlocksUtil.getUpgradeId(node.Level, node.Path) == upgradeId then
			return k, node
		end
	end

	return nil, nil
end

function EvolvedTowerUnlocksUtil.getTowerLevel(p, p2: string)
	if p and p.TowerExp then
		return TowerExpUtil.getLevel(p, p2)
	end

	return 0
end

function EvolvedTowerUnlocksUtil.canAccessUpgrade(p, p2: string, p3: number, p4: number?): boolean
	local unlockTree = EvolvedTowerUnlocksUtil.getUnlockTree(p2)

	if not unlockTree or p3 <= (unlockTree.DefaultUnlockedThrough or 0) then
		return true
	end

	local _, v = EvolvedTowerUnlocksUtil.getNodeForUpgrade(p2, p3, p4)

	if v then
		return EvolvedTowerUnlocksUtil.getTowerLevel(p, p2) >= (v.RequiredTowerLevel or v.Level)
	end

	return false
end

function EvolvedTowerUnlocksUtil.getNodeLevel(p, p2: string, p3): number
	if EvolvedTowerUnlocksUtil.getTowerLevel(p, p2) >= (p3.RequiredTowerLevel or p3.Level) then
		return 1
	end

	return 0
end

function EvolvedTowerUnlocksUtil.getNodeLevels(p, p2: string)
	local unlockTree = EvolvedTowerUnlocksUtil.getUnlockTree(p2)
	local nodeLevels = {}

	if not unlockTree then
		return nodeLevels
	end

	for k, node in unlockTree.Nodes do
		nodeLevels[k] = EvolvedTowerUnlocksUtil.getNodeLevel(p, p2, node)
	end

	return nodeLevels
end

function EvolvedTowerUnlocksUtil.getUpgradeLockMessage(p, p2: string, p3: number, p4: number?)
	local _, v = EvolvedTowerUnlocksUtil.getNodeForUpgrade(p2, p3, p4)

	if not v then
		return "This upgrade is locked!"
	end

	local towerLevel = EvolvedTowerUnlocksUtil.getTowerLevel(p, p2)
	local requiredTowerLevel = v.RequiredTowerLevel or v.Level
	return `Requires {EvolvedTowerUnlocksUtil.getTowerDisplayName(p2)} Level {requiredTowerLevel} (currently {towerLevel})`
end

return EvolvedTowerUnlocksUtil