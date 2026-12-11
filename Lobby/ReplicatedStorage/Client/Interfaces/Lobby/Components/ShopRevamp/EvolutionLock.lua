local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerExpUtil = require(ReplicatedStorage.Shared.Modules.TowerExpUtil)
local EvolutionLock = {}

function EvolutionLock.getLockedMessage(data, p: string)
	if data and type(data.unlockRequirement) == "string" then
		return `Beat "{data.unlockRequirement}" to buy this tower.`
	end

	if data and type(data.evolvesFrom) == "string" and type(data.evolutionLevel) == "number" then
		return `Reach {data.evolvesFrom} Level {data.evolutionLevel} to unlock {p}.`
	end

	if data and type(data.lockedMessage) == "string" and data.lockedMessage ~= "" then
		return data.lockedMessage
	end

	if data and type(data.description) == "string" and data.description ~= "" then
		return data.description
	end

	return `{p} is currently locked.`
end

function EvolutionLock.canPurchaseWithGamepass(p, value: number?): boolean
	return p ~= nil and p.type == "tower" and p.evolutionLevel == nil and type(value) == "number"
end

function EvolutionLock.isLocked(data, p, towerExp): boolean
	if not data or data.locked ~= true then
		return false
	end

	if data.type ~= "tower" or type(data.evolvesFrom) ~= "string" or type(data.evolutionLevel) ~= "number" then
		return true
	end

	local towers = p and p.towers

	if towers and towers[data.evolvesFrom] then
		return TowerExpUtil.getLevel({ TowerExp = towerExp }, data.evolvesFrom) < data.evolutionLevel
	end

	return true
end

return EvolutionLock