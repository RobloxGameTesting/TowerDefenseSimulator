local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage.Shared.Modules
local Content = require(Modules.Content)
local TooltipBuilder = require(script.Parent.TooltipBuilder)
local TowerUpgradeUtils = require(Modules.TowerUpgradeUtils)
local UnitStatResolver = require(Modules.UnitStatResolver)
local Stats = require(script.Parent.Stats)
local Default = Stats.Stats.Default
local content = Content("Unit")

local v = {}

local function getMechStats(childName: string, value: number?, value2: number?)
	local v2 = v[childName]

	if not v2 then
		local child = content:FindFirstChild(childName)

		local module = require(assert(child and child:FindFirstChild("Stats"), `Missing stats for {childName}`))
		local default = module.Default
		v2 = {
			Stats = module,
			NewStats = {
				Default = {
					Defaults = default.Defaults,
					Upgrades = UnitStatResolver.prepareUpgrades(default.Defaults, default.Upgrades)
				}
			}
		}

		v[childName] = v2
	end

	return (UnitStatResolver.resolve(v2, {
		upgrade = value or 0,
		upgradePath = value2 or 0
	}))
end

local function getMechParams(data)
	local attributes = data.Attributes
	local v2

	if data.ExplosionDamage > 0 then
		v2 = attributes.MissileBurstCount > 0
	else
		v2 = false
	end

	local mechParams = {
		Name = data.DisplayName,
		Icon = data.Icon,
		Health = data.Health,
		Range = data.Range,
		BulletDamage = data.Damage,
		BulletCooldown = data.Cooldown,
		MissileDamage = 0,
		MissileCount = 0,
		MissileCooldown = 0,
		MissileRadius = 0
	}
	local missileDamage

	if v2 then
		missileDamage = data.ExplosionDamage
	end

	mechParams.MissileDamage = missileDamage
	local missileCount

	if v2 then
		missileCount = attributes.MissileBurstCount
	end

	mechParams.MissileCount = missileCount
	local missileCooldown

	if v2 then
		missileCooldown = attributes.MissileCooldown
	end

	mechParams.MissileCooldown = missileCooldown
	local missileRadius

	if v2 then
		missileRadius = data.ExplosionRadius
	end

	mechParams.MissileRadius = missileRadius
	return mechParams
end

local function applyUpgrade(p, stats)
	local v2 = {
		Attributes = table.clone(p.Attributes),
		Abilities = TowerUpgradeUtils.mergeAbilities(p.Abilities, stats.Abilities or {})
	}

	for k, v3 in stats.Attributes or {} do
		v2.Attributes[k] = v3
	end

	return v2
end

local function createInformation(p, p2: number, p3: number?)
	local attributes = p.Attributes

	local mechParams = {}
	local mechParams2 = {}
	local towerAbility = {}

	for _, unitQueue in attributes.UnitQueues do
		local formatted = `{unitQueue.UnitName}/{unitQueue.Upgrade or 0}/{unitQueue.UpgradePath or 1}/{unitQueue.SpawnTime}`
		local v2 = mechParams[formatted]

		if v2 then
			v2.Count = (v2.Count or 1) + 1
		else
			local mechParams3 = getMechParams(getMechStats(unitQueue.UnitName, unitQueue.Upgrade, unitQueue.UpgradePath))
			mechParams3.SpawnTime = unitQueue.SpawnTime
			mechParams3.Count = 1
			mechParams[formatted] = mechParams3
			table.insert(mechParams2, mechParams3)
		end
	end

	for _, v2 in mechParams2 do
		table.insert(towerAbility, TooltipBuilder.summonMech(v2))
	end

	for _, ability in p.Abilities do
		if p2 < (ability.Level or 0) or not TowerUpgradeUtils.matchesPath(ability, p3) then
			continue
		end

		local v2 = nil

		if ability.Name == "Shock Barrier" then
			v2 = TooltipBuilder.shockBarrier({
				Damage = attributes.ShockBarrierDamage,
				StunDuration = attributes.ShockBarrierStunTime,
				Lifetime = attributes.ShockBarrierLifetime,
				Radius = attributes.ShockBarrierRange,
				Cooldown = ability.Debounce
			})
		elseif ability.Name == "Emergency Order" then
			local mechStats = getMechStats("EvolvedMech5", 0, 0)
			local attributes2 = mechStats.Attributes
			local mechParams3 = getMechParams(mechStats)
			mechParams3.ShieldBashDamage = attributes2.ShieldBashDamage
			mechParams3.ShieldBashRange = attributes2.ShieldBashRange
			mechParams3.ShieldBashCooldown = attributes2.ShieldBashCooldown
			mechParams3.HealAmount = attributes2.HealGrenadeAmount
			mechParams3.HealRadius = attributes2.HealGrenadeRadius
			mechParams3.HealCooldown = attributes2.HealGrenadeCooldown
			mechParams3.WeaknessPercent = attributes2.WeaknessDamageBonus * 100
			mechParams3.WeaknessDuration = attributes2.WeaknessGrenadeDuration
			mechParams3.WeaknessRadius = attributes2.WeaknessGrenadeRadius
			mechParams3.WeaknessCooldown = attributes2.WeaknessGrenadeCooldown
			mechParams3.DeathExplosionDamage = attributes2.DeathExplosionDamage
			mechParams3.DeathExplosionRadius = attributes2.DeathExplosionRadius
			table.insert(towerAbility, TooltipBuilder.commanderMech(mechParams3))
			v2 = TooltipBuilder.emergencyOrder({
				LandingDamage = attributes2.LandingDamage,
				LandingRadius = attributes2.LandingRadius,
				Cooldown = ability.Debounce
			})
		elseif ability.Name == "Bliss of Finality" then
			v2 = TooltipBuilder.blissOfFinality({
				Duration = attributes.BOF_Duration,
				GatlingCount = attributes.BOF_GatlingCount,
				GatlingDamage = attributes.BOF_GatlingDamage,
				GatlingCooldown = attributes.BOF_GatlingCooldown,
				MissileDamage = attributes.BOF_MissileDamage,
				MissileCount = attributes.BOF_MissileCount,
				MissileCooldown = attributes.BOF_MissileCooldown,
				MissileRadius = attributes.BOF_MissileRadius,
				LaserDamage = attributes.BOF_LaserDamage,
				LaserTickRate = attributes.BOF_LaserTickRate,
				LaserDuration = attributes.BOF_LaserDuration,
				LaserRadius = attributes.BOF_LaserRadius,
				LaserCooldown = attributes.BOF_LaserCooldown,
				Cooldown = ability.Debounce
			})
		end

		if not v2 then
			continue
		end

		if v2.Subject ~= "Unit" then
			v2.Icon = ability.Icon
		end

		v2.Description = ability.Description
		table.insert(towerAbility, v2)
	end

	return { ["Tower Ability"] = towerAbility }
end

local TowerInformation = { ToolTip = {} }

for _, ability in Default.Defaults.Abilities do
	local v2 = not ability.Path and "" or string.upper((string.char(96 + ability.Path)))
	table.insert(TowerInformation.ToolTip, `{ability.Name} unlocks at level {ability.Level or 0}{v2}.`)
end

local Defaults = Default.Defaults

TowerInformation[0] = createInformation(Defaults, 0)
local v2 = {}

for k, upgrade in Default.Upgrades do
	if upgrade[1] then
		for k2, v3 in upgrade do
			v2[k2] = applyUpgrade(v2[k2] or Defaults, v3.Stats)
			TowerInformation[`{k}{string.char(96 + k2)}`] = createInformation(v2[k2], k, k2)
		end
	else
		Defaults = applyUpgrade(Defaults, upgrade.Stats)
		TowerInformation[k] = createInformation(Defaults, k)
	end
end

return TowerInformation