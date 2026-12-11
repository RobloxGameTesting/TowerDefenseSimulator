local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local Math = require(ReplicatedStorage.Shared.Modules.Utils.math)

local function cost(currency: string, amount: number) -- 1 equivalent call inferred from this helper
	return { currency = currency, amount = amount }
end

local function costPerEV(currency: string, p: number, p2: number) -- 17 equivalent calls inferred from this helper
	return function(p3: number)
		local v = math.floor((p * p3) ^ p2)
		return cost(currency, Math.roundToNearest(v, 5)) -- inferred equivalent call
	end
end

local function playerCount() -- 1 equivalent call inferred from this helper
	local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
	return GameState.PlayerCount or 4
end

local function valuePerEV(p: number, p2: number, value: number?) -- 14 equivalent calls inferred from this helper
	return function(p3: number)
		return Math.round((p * p3) ^ p2, value or 3)
	end
end

local function valuePerLinear(p: number, p2: number, value: number?) -- 2 equivalent calls inferred from this helper
	return function(p3: number)
		return Math.round(p + p2 * p3, value or 3)
	end
end

local function formatter(p)
	if p == Enum2.SkillTreeFormat.Percentage then
		return function(p2: number)
			return `{Math.round(p2, 3)}%`
		end
	end

	if p == Enum2.SkillTreeFormat.Number then
		return function(p2: number)
			return `{Math.round(p2, 3)}`
		end
	end

	if p == Enum2.SkillTreeFormat.Integer then
		return function(p2: number)
			return `{math.floor(p2)}`
		end
	end

	if p == Enum2.SkillTreeFormat.Currency then
		return function(p2: number)
			return `${Math.round(p2, 2)}`
		end
	end

	if p == Enum2.SkillTreeFormat.Enemies then
		return function(p2: number)
			return `{math.floor(p2)} Enemies`
		end
	end

	error("Invalid format type: " .. tostring(p))
end

local function makeDescription(value: string) -- 17 equivalent calls inferred from this helper
	return function(p, count: number)
		if count == 0 then
			count += 1
		end

		local valuePerLevel = p.valuePerLevel(count)
		return value:gsub("X", (p.displayText(valuePerLevel):gsub("%%", "%%%%")))
	end
end

local nodes = {
	[Enum2.SkillTreeNode.EnhancedOptics] = {
		icon = Icons.EnhancedOptics,
		displayName = "Enhanced Optics",
		category = Enum2.SkillTreeCategory.Offense,
		description = makeDescription("Tower range is increased by <b><font color=\"#fff344\">X</font></b>."), -- inferred equivalent call
		skillLevelCap = 20,
		playerLevelUnlocked = 1,
		costPerLevel = costPerEV("coins", 6, 1.73), -- inferred equivalent call
		valuePerLevel = valuePerEV(0.5, 1), -- inferred equivalent call
		displayText = formatter(Enum2.SkillTreeFormat.Percentage)
	}
}

local ResellValue = Enum2.SkillTreeNode.ResellValue
nodes[ResellValue] = {
	icon = Icons.ResellValue,
	displayName = "Resourcefulness",
	category = Enum2.SkillTreeCategory.Economy,
	description = makeDescription("Selling towers returns <b><font color=\"#fff344\">X</font></b> more money."), -- inferred equivalent call
	skillLevelCap = 25,
	playerLevelUnlocked = 1,
	costPerLevel = costPerEV("coins", 4, 1.75), -- inferred equivalent call
	valuePerLevel = valuePerEV(1.2, 1), -- inferred equivalent call
	displayText = formatter(Enum2.SkillTreeFormat.Percentage)
}

local Scholar = Enum2.SkillTreeNode.Scholar
nodes[Scholar] = {
	icon = Icons.Scholar,
	displayName = "Scholar",
	category = Enum2.SkillTreeCategory.Strategy,
	description = makeDescription("Logbook drop rate is increased by <b><font color=\"#fff344\">X</font></b>."), -- inferred equivalent call
	skillLevelCap = 20,
	previousNode = Enum2.SkillTreeNode.SkillAccelerator,
	previousNodeLevel = 10,
	costPerLevel = costPerEV("coins", 5, 1.83), -- inferred equivalent call
	valuePerLevel = valuePerEV(1, 1), -- inferred equivalent call
	displayText = formatter(Enum2.SkillTreeFormat.Number)
}

local Fortify = Enum2.SkillTreeNode.Fortify
nodes[Fortify] = {
	icon = Icons.Fortify,
	displayName = "Fortify",
	category = Enum2.SkillTreeCategory.Defense,
	description = makeDescription("Increases the player’s health pool by <b><font color=\"#fff344\">X</font></b>. (In groups, the highest HP is used.)"), -- inferred equivalent call
	skillLevelCap = 40,
	playerLevelUnlocked = 1,
	costPerLevel = costPerEV("coins", 3, 1.4), -- inferred equivalent call
	valuePerLevel = valuePerEV(5, 1), -- inferred equivalent call
	displayText = formatter(Enum2.SkillTreeFormat.Number)
}

local Overhealing = Enum2.SkillTreeNode.Overhealing
nodes[Overhealing] = {
	icon = Icons.Overhealing,
	displayName = "Over-Heal",
	category = Enum2.SkillTreeCategory.Defense,
	description = makeDescription("Increases how much extra HP can be kept from over-healing by <b><font color=\"#fff344\">X</font></b>."), -- inferred equivalent call
	skillLevelCap = 25,
	previousNode = Enum2.SkillTreeNode.Fortify,
	previousNodeLevel = 10,
	costPerLevel = costPerEV("coins", 5, 1.7), -- inferred equivalent call
	valuePerLevel = valuePerEV(8, 1), -- inferred equivalent call
	displayText = formatter(Enum2.SkillTreeFormat.Number)
}

local FightDirty = Enum2.SkillTreeNode.FightDirty
nodes[FightDirty] = {
	icon = Icons.FightDirty,
	displayName = "Fight Dirty",
	category = Enum2.SkillTreeCategory.Offense,
	description = makeDescription("Debuff durations applied to enemies are increased by <b><font color=\"#fff344\">X</font></b>."), -- inferred equivalent call
	skillLevelCap = 25,
	previousNode = Enum2.SkillTreeNode.SplashDamage,
	previousNodeLevel = 10,
	costPerLevel = costPerEV("coins", 5, 1.77), -- inferred equivalent call
	valuePerLevel = valuePerEV(1, 1), -- inferred equivalent call
	displayText = formatter(Enum2.SkillTreeFormat.Percentage)
}

local ExtremeConditioning = Enum2.SkillTreeNode.ExtremeConditioning
nodes[ExtremeConditioning] = {
	icon = Icons.ExtremeConditioning,
	displayName = "Extreme Conditioning",
	category = Enum2.SkillTreeCategory.Defense,
	description = makeDescription("Reduces stun and debuff durations from enemies by <b><font color=\"#fff344\">X</font></b>."), -- inferred equivalent call
	skillLevelCap = 25,
	previousNode = Enum2.SkillTreeNode.Bandages,
	previousNodeLevel = 10,
	costPerLevel = costPerEV("coins", 5, 1.725), -- inferred equivalent call
	valuePerLevel = valuePerEV(0.8, 1), -- inferred equivalent call
	displayText = formatter(Enum2.SkillTreeFormat.Percentage)
}

local Stonks = Enum2.SkillTreeNode.Stonks
nodes[Stonks] = {
	icon = Icons.Stonks,
	displayName = "Stonks",
	category = Enum2.SkillTreeCategory.Economy,
	description = makeDescription("Wave rewards are increased by <b><font color=\"#fff344\">X</font></b>."), -- inferred equivalent call
	skillLevelCap = 20,
	previousNode = Enum2.SkillTreeNode.BiggerBudget,
	previousNodeLevel = 10,
	costPerLevel = costPerEV("coins", 7, 1.78), -- inferred equivalent call
	valuePerLevel = valuePerEV(0.5, 1), -- inferred equivalent call
	displayText = formatter(Enum2.SkillTreeFormat.Percentage)
}

local ExpandedBarracks = Enum2.SkillTreeNode.ExpandedBarracks
nodes[ExpandedBarracks] = {
	icon = Icons.ExpandedBarracks,
	displayName = "Expanded Barracks",
	category = Enum2.SkillTreeCategory.Strategy,
	description = makeDescription("Cooldown for spawning units is reduced by <b><font color=\"#fff344\">X</font></b>."), -- inferred equivalent call
	skillLevelCap = 20,
	previousNode = Enum2.SkillTreeNode.SkillAccelerator,
	previousNodeLevel = 10,
	costPerLevel = costPerEV("coins", 6, 1.86), -- inferred equivalent call
	valuePerLevel = valuePerEV(0.75, 1), -- inferred equivalent call
	displayText = formatter(Enum2.SkillTreeFormat.Percentage)
}

local SplashDamage = Enum2.SkillTreeNode.SplashDamage
nodes[SplashDamage] = {
	icon = Icons.SplashDamage,
	displayName = "Improved Gunpowder",
	category = Enum2.SkillTreeCategory.Offense,
	description = makeDescription("AOE explosion radius is increased by <b><font color=\"#fff344\">X</font></b>."), -- inferred equivalent call
	skillLevelCap = 25,
	previousNode = Enum2.SkillTreeNode.EnhancedOptics,
	previousNodeLevel = 10,
	costPerLevel = costPerEV("coins", 5, 1.725), -- inferred equivalent call
	valuePerLevel = valuePerEV(0.5, 1), -- inferred equivalent call
	displayText = formatter(Enum2.SkillTreeFormat.Percentage)
}

local BeefedUpMinions = Enum2.SkillTreeNode.BeefedUpMinions
nodes[BeefedUpMinions] = {
	icon = Icons.BeefedUpMinions,
	displayName = "Beefed Up Minions",
	category = Enum2.SkillTreeCategory.Defense,
	description = makeDescription("Health of summoned units is increased by <b><font color=\"#fff344\">X</font></b>."), -- inferred equivalent call
	skillLevelCap = 25,
	previousNode = Enum2.SkillTreeNode.ExtremeConditioning,
	previousNodeLevel = 10,
	costPerLevel = costPerEV("coins", 6, 1.68), -- inferred equivalent call
	valuePerLevel = valuePerEV(0.6, 1), -- inferred equivalent call
	displayText = formatter(Enum2.SkillTreeFormat.Percentage)
}

local Precision = Enum2.SkillTreeNode.Precision
nodes[Precision] = {
	icon = Icons.Precision,
	displayName = "Precision",
	category = Enum2.SkillTreeCategory.Offense,
	description = makeDescription("Every <b><font color=\"#fff344\">X</font></b> shots, towers deal a critical hit (1.25x damage). Cannot stack with other critical hit towers."), -- inferred equivalent call
	skillLevelCap = 15,
	previousNode = Enum2.SkillTreeNode.FightDirty,
	previousNodeLevel = 10,
	costPerLevel = costPerEV("coins", 7, 2.035), -- inferred equivalent call
	valuePerLevel = valuePerLinear(30, -1), -- inferred equivalent call
	displayText = formatter(Enum2.SkillTreeFormat.Integer)
}

local Scavenger = Enum2.SkillTreeNode.Scavenger
nodes[Scavenger] = {
	icon = Icons.Scavenger,
	displayName = "Scavenger",
	category = Enum2.SkillTreeCategory.Economy,
	description = makeDescription("Every <b><font color=\"#fff344\">X</font></b> killed grants 1.5x rewards from enemies."), -- inferred equivalent call
	skillLevelCap = 20,
	previousNode = Enum2.SkillTreeNode.Stonks,
	previousNodeLevel = 10,
	costPerLevel = costPerEV("coins", 7, 1.865), -- inferred equivalent call
	valuePerLevel = valuePerLinear(30, -1), -- inferred equivalent call
	displayText = formatter(Enum2.SkillTreeFormat.Enemies)
}

local SkillAccelerator = Enum2.SkillTreeNode.SkillAccelerator
nodes[SkillAccelerator] = {
	icon = Icons.SkillAccelerator,
	displayName = "Accelerator",
	category = Enum2.SkillTreeCategory.Strategy,
	description = makeDescription("Reduces cooldown of active abilities by <b><font color=\"#fff344\">X</font></b>."), -- inferred equivalent call
	skillLevelCap = 25,
	playerLevelUnlocked = 1,
	costPerLevel = costPerEV("coins", 4, 1.77), -- inferred equivalent call
	valuePerLevel = valuePerEV(0.5, 1), -- inferred equivalent call
	displayText = formatter(Enum2.SkillTreeFormat.Percentage)
}

local Reenforcements = Enum2.SkillTreeNode.Reenforcements
nodes[Reenforcements] = {
	icon = Icons.Reenforcements,
	displayName = "Re-enforcements",
	category = Enum2.SkillTreeCategory.Strategy,
	description = makeDescription("Increases the tower placement limit by <b><font color=\"#fff344\">X</font></b>. (Scales with number of players.)"), -- inferred equivalent call
	skillLevelCap = 10,
	previousNode = Enum2.SkillTreeNode.ExpandedBarracks,
	previousNodeLevel = 10,
	costPerLevel = costPerEV("coins", 100, 1.5), -- inferred equivalent call
	valuePerLevel = function(p: number)
		local v = playerCount() -- inferred equivalent call
		local v2 = 1

		if workspace.Type.Value ~= "Lobby" then
			v2 = v >= 3 and 0.5 or v >= 2 and 0.8 or v2
		end

		return (math.floor(p * v2))
	end,
	displayText = formatter(Enum2.SkillTreeFormat.Number)
}

local BiggerBudget = Enum2.SkillTreeNode.BiggerBudget
nodes[BiggerBudget] = {
	icon = Icons.BiggerBudget,
	displayName = "Bigger Budget",
	category = Enum2.SkillTreeCategory.Economy,
	description = makeDescription("Starting cash is increased by <b><font color=\"#fff344\">X</font></b>."), -- inferred equivalent call
	skillLevelCap = 25,
	previousNode = Enum2.SkillTreeNode.ResellValue,
	previousNodeLevel = 10,
	costPerLevel = costPerEV("coins", 4, 1.82), -- inferred equivalent call
	valuePerLevel = valuePerEV(1, 1), -- inferred equivalent call
	displayText = formatter(Enum2.SkillTreeFormat.Percentage)
}

local Bandages = Enum2.SkillTreeNode.Bandages
nodes[Bandages] = {
	icon = Icons.Bandages,
	displayName = "Bandages",
	category = Enum2.SkillTreeCategory.Defense,
	description = makeDescription("Regenerates <b><font color=\"#fff344\">X</font></b> health at the start of every wave."), -- inferred equivalent call
	skillLevelCap = 25,
	previousNode = Enum2.SkillTreeNode.Overhealing,
	previousNodeLevel = 10,
	costPerLevel = costPerEV("coins", 5, 1.7), -- inferred equivalent call
	valuePerLevel = valuePerEV(1, 1), -- inferred equivalent call
	displayText = formatter(Enum2.SkillTreeFormat.Integer)
}
local modules = {}

for _, moduleScript in script.Versions:GetChildren() do
	local match = moduleScript.Name:match("^SkillsV(%d+)$")

	if match then
		local v = tonumber(match)
		local module = require(moduleScript)
		modules[v] = module
	else
		warn("Invalid version name, please ensure it matches \"SkillsV<number>\"")
	end
end

return { nodes = nodes, previousVersions = modules, level = 15, version = 1 }