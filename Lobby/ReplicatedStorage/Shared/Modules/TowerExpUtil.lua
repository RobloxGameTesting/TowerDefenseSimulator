local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local GlobalBus = require(ReplicatedStorage.Shared.Modules.GlobalBus)
local TowerAvailability = require(ReplicatedStorage.Shared.Modules.TowerAvailability)

local content = Content("Tower")

local TowerExpUtil = {}

local function getProperties(childName: string) -- 2 equivalent calls inferred from this helper
	local child = content:FindFirstChild(childName)
	local stats = child and child:FindFirstChild("Stats")

	if not stats then
		return nil
	end

	local module = require(stats)
	return module.Properties
end

local function getProgression(childName: string) -- 5 equivalent calls inferred from this helper
	local properties = getProperties(childName) -- inferred equivalent call
	return properties and properties.Progression
end

function TowerExpUtil.getMaxLevel(p: string)
	local progression = getProgression(p) -- inferred equivalent call
	return progression and progression.MaxLevel
end

function TowerExpUtil.getBuyAllLevelsProductId(childName: string)
	local properties = getProperties(childName) -- inferred equivalent call
	return properties and properties.BuyAllLevelsProductId
end

function TowerExpUtil.getExpForLevel(p: string, p2: number)
	local progression = getProgression(p) -- inferred equivalent call

	if progression then
		return (math.floor(progression.BaseExp * progression.GrowthRate ^ (p2 - 1)))
	end

	return nil
end

function TowerExpUtil.getTotalExpForLevel(p: string, p2: number)
	local progression = getProgression(p) -- inferred equivalent call

	if not progression then
		return nil
	end

	local total = 0

	for i = 1, p2 do
		total += math.floor(progression.BaseExp * progression.GrowthRate ^ (i - 1))
	end

	return total
end

function TowerExpUtil.getLevel(p, p2: string)
	local progression = getProgression(p2) -- inferred equivalent call

	if not progression then
		return 0
	end

	local v = p.TowerExp[p2] or 0
	local total = 0
	local v2 = 0

	for i = 1, progression.MaxLevel do
		total += math.floor(progression.BaseExp * progression.GrowthRate ^ (i - 1))

		if v < total then
			break
		end

		v2 = i
	end

	return v2
end

function TowerExpUtil.getExp(p, p2: string)
	return p.TowerExp[p2] or 0
end

function TowerExpUtil:addExp(p, p2: string, p3: number)
	if not getProgression(p2) then -- inferred equivalent call
		return 0
	end

	self.TowerExp = self.TowerExp or {}

	local v = (self.TowerExp[p2] or 0) + p3
	self.TowerExp[p2] = v

	GlobalBus.Fire("tower_exp_gained", p, p2, p3, v)

	return v
end

function TowerExpUtil.getEvolvedTo(childName: string)
	local child = content:FindFirstChild(childName)
	local stats = child and child:FindFirstChild("Stats")

	if not stats then
		return nil
	end

	local module = require(stats)
	return module.Properties and module.Properties.EvolvedTo
end

function TowerExpUtil.isProgressionReleased(p: string, p2)
	local evolvedTo = TowerExpUtil.getEvolvedTo(p)
	return evolvedTo == nil or TowerAvailability.isWhitelisted(evolvedTo, p2)
end

function TowerExpUtil.getEvolutionLevel(p: string)
	local evolvedTo = TowerExpUtil.getEvolvedTo(p)

	if not evolvedTo then
		return nil
	end

	local child = content:FindFirstChild(evolvedTo)
	local stats = child and child:FindFirstChild("Stats")

	if not stats then
		return nil
	end

	local module = require(stats)
	return module.Properties and module.Properties.EvolutionLevel
end

function TowerExpUtil.getEvolutionPrice(p: string)
	local evolvedTo = TowerExpUtil.getEvolvedTo(p)

	if not evolvedTo then
		return nil
	end

	local child = content:FindFirstChild(evolvedTo)
	local stats = child and child:FindFirstChild("Stats")

	if not stats then
		return nil
	end

	local module = require(stats)
	return module.Properties and module.Properties.Price
end

function TowerExpUtil.canEvolve(p, p2: string): boolean
	local evolvedTo = TowerExpUtil.getEvolvedTo(p2)

	if not evolvedTo then
		return false
	end

	local child = content:FindFirstChild(evolvedTo)
	local stats = child and child:FindFirstChild("Stats")

	if not stats then
		return false
	end

	local module = require(stats)
	local evolutionLevel = module.Properties and module.Properties.EvolutionLevel

	if evolutionLevel then
		return evolutionLevel <= TowerExpUtil.getLevel(p, p2)
	end

	return false
end

return TowerExpUtil