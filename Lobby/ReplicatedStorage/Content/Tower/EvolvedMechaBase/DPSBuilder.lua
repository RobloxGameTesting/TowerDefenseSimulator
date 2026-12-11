local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage.Shared.Modules
local Content = require(Modules.Content)
local TowerDPS = require(Modules.TowerDPS)
local TowerUpgradeUtils = require(Modules.TowerUpgradeUtils)
local UnitStatResolver = require(Modules.UnitStatResolver)

local v = {}

local function getMechStats(p: string, value: number?, value2: number?)
	local v2 = v[p]

	if not v2 then
		local Stats = require(Content("Unit")[p].Stats)
		local default = Stats.Default
		v2 = {
			Stats = Stats,
			NewStats = {
				Default = {
					Defaults = default.Defaults,
					Upgrades = UnitStatResolver.prepareUpgrades(default.Defaults, default.Upgrades)
				}
			}
		}

		v[p] = v2
	end

	return (UnitStatResolver.resolve(v2, {
		upgrade = value or 0,
		upgradePath = value2 or 1
	}))
end

local function calculateMechDPS(p) -- 2 equivalent calls inferred from this helper
	local mechDPS = TowerDPS.Default(p)
	local attributes = p.Attributes
	local missileBurstCount = attributes.MissileBurstCount or 0
	local v2 = (attributes.MissileCooldown or 0) + math.max(missileBurstCount - 1, 0) * (attributes.MissileBurstCooldown or 0)

	if missileBurstCount > 0 and v2 > 0 then
		mechDPS += (p.ExplosionDamage or 0) * missileBurstCount / v2
	end

	return mechDPS
end

local DPSBuilder = {}

function DPSBuilder.mech(p: number)
	return {
		Calculate = function(p2)
			local unitQueue = p2.Attributes.UnitQueues[p]

			if not unitQueue then
				return 0
			end

			return calculateMechDPS(getMechStats(unitQueue.UnitName, unitQueue.Upgrade, unitQueue.UpgradePath)) -- inferred equivalent call
		end,
		Tooltip = function(p2)
			local unitQueue = p2.Attributes.UnitQueues[p]

			if unitQueue then
				return getMechStats(unitQueue.UnitName, unitQueue.Upgrade, unitQueue.UpgradePath).DisplayName
			end

			return ""
		end
	}
end

local function abilityDPSVisible(p: string) -- 2 equivalent calls inferred from this helper
	return function(p2, p3)
		for _, v2 in p3.Abilities or {} do
			if v2.Name == p then
				return (p2.Level or 0) >= (v2.Level or 0) and TowerUpgradeUtils.matchesPath(v2, p2.Path)
			end
		end

		return false
	end
end

local function calculateBOFDPS(p)
	local attributes = p.Attributes
	local cooldown = math.max(
		attributes.BOF_MissileCooldown,
		math.max(attributes.BOF_MissileCount - 1, 0) * attributes.BOF_MissileBurstCooldown
	)

	local cooldown2 = math.max(
		attributes.BOF_LaserCooldown,
		attributes.BOF_LaserChargeDuration + attributes.BOF_LaserTravelTime + attributes.BOF_LaserDuration
	)

	local v2 = not (attributes.BOF_LaserTickRate > 0) and 0
		or math.ceil(attributes.BOF_LaserDuration / attributes.BOF_LaserTickRate)

	return TowerDPS.Default({
		Damage = attributes.BOF_GatlingCount * attributes.BOF_GatlingDamage,
		Cooldown = attributes.BOF_GatlingCooldown
	}) + TowerDPS.Default({
		Damage = attributes.BOF_MissileCount * attributes.BOF_MissileDamage,
		Cooldown = cooldown
	}) + TowerDPS.Default({
		Damage = attributes.BOF_LaserDamage * v2,
		Cooldown = cooldown2
	})
end

function DPSBuilder.commanderMech()
	return {
		Calculate = function()
			return calculateMechDPS(getMechStats("EvolvedMech5", 0, 0)) -- inferred equivalent call
		end,
		Visible = abilityDPSVisible("Emergency Order"), -- inferred equivalent call
		Tooltip = function()
			return getMechStats("EvolvedMech5", 0, 0).DisplayName
		end
	}
end

function DPSBuilder.blissOfFinality()
	return {
		Calculate = calculateBOFDPS,
		Visible = abilityDPSVisible("Bliss of Finality"), -- inferred equivalent call
		Tooltip = "Bliss of Finality"
	}
end

return DPSBuilder