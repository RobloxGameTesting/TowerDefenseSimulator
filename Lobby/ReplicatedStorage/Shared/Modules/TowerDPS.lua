local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ExecutionerTiming = require(ReplicatedStorage.Shared.Modules.ExecutionerTiming)

local TowerDPS = {}
local v = nil
local v2 = nil
local v3 = nil
local v4 = {}
local v5 = {}
local v6 = {}

local v7 = { "Abilities", "AbilityUpgrades" }
local v8 = { "Ammo", "MaxAmmo" }
local v9 = { "Burst", "BurstSize", "Ammo", "MaxAmmo" }
local v10 = { "BurstCool", "BurstCooldown" }
local v11 = { "BurnDamage", "FireDamage" }
local v12 = { "Burn", "BurnStats", "FireStats", "BurnDebuff", "HeatWave" }
local v13 = { "BurnDamage", "Damage", "FireDamage" }
local v14 = { "BurnTick", "BurnTickRate", "Tick", "TickRate" }
local v15 = { "BurnTick", "BurnTickRate", "TickRate" }
local v16 = { "PoisonDamage", "PoisonDmg" }
local v17 = { "Poison", "PoisonStats" }
local v18 = { "PoisonDamage", "PoisonDmg", "Damage" }
local v19 = { "PoisonTick", "Tick", "TickRate" }
local v20 = { "PoisonTick", "PoisonTickRate" }
local v21 = { "BeeDamage", "StingDamage" }
local v22 = { "BeeTickRate", "BeeTick", "TickRate" }
local v23 = { "DebuffDamage", "FrostDamage", "ThornsDamage" }
local v24 = { "DebuffTick", "FrostTick", "ThornsTick", "TickRate" }
local v25 = { "Damage", "ExplosionDamage" }
local v26 = { "BurnTick", "BurnTickRate" }
local v27 = { "SpinTime", "SpinDuration" }
local v28 = { "HitCount", "MaxCombo" }
local v29 = { "FinalHitDamage", "FinalHitDmg" }
local v30 = { "FinalHitCooldown", "FinalHitCD" }
local v31 = { "CriticalDamage", "CritDamage" }
local v32 = { "Tick", "TickRate", "Cooldown" }
local v33 = { "WhirlwindHit", "MaxSwings" }
local v34 = { "WhirlwindDamage" }
local v35 = { "BulletCount", "ShotSize" }
local v36 = { "MissileCount", "BoomerangCount", "Count" }
local v37 = { "ClusterDamage" }
local v38 = { "ClusterCount" }
local v39 = { "BombDamage", "ExplosionDamage", "SplashDamage" }
local v40 = { "BombCooldown", "BombTime" }
local v41 = { "SplashDamage", "ExplosionDamage", "ExplosiveDamage", "MissileDamage" }

local v42 = { "MissileDamage", "ExplosionDamage", "ExplosiveDamage", "SplashDamage" }

local v43 = { "MissileCooldown", "MissileReload", "MissileTime", "AbilityCooldown" }
local v44 = { "MissileCooldown", "AbilityCooldown" }
local v45 = { "Damage" }
local v46 = { "MaxAmmo", "Ammo" }
local v47 = { "Cooldown", "Interval" }
local v48 = { "TimeBetweenMissiles", "BurstTime" }
local v49 = { "Cooldown", "Debounce" }
local v50 = { "FireStats" }
local v51 = { "PoisonStats" }
local v52 = { "FrozenDamageMultiplier", "FreezeDamageMultiplier" }

local function attributes(p) -- 15 equivalent calls inferred from this helper
	if p and typeof(p.Attributes) == "table" then
		return p.Attributes
	end

	return v6
end

local function statNumber(p, p2: string, value: number?) -- 77 equivalent calls inferred from this helper
	if not p then
		return value or 0
	end

	local v53 = p[p2]

	if typeof(v53) == "number" then
		return v53
	end

	local v54 = attributes(p)[p2] -- inferred equivalent call

	if typeof(v54) == "number" then
		return v54
	end

	return value or 0
end

local function firstNumber(p, items, value: number?)
	local v53 = attributes(p) -- inferred equivalent call

	for _, item in items do
		local selected

		if p then
			selected = p[item]
		end

		if typeof(selected) ~= "number" then
			selected = v53[item]
		end

		if typeof(selected) == "number" and selected ~= 0 then
			return selected
		end
	end

	return value or 0
end

local function nestedTable(p, p2: string) -- 1 equivalent call inferred from this helper
	if not p then
		return nil
	end

	local v53 = p[p2]

	if typeof(v53) == "table" then
		return v53
	end

	local v54 = attributes(p)[p2] -- inferred equivalent call

	return if typeof(v54) == "table" then v54 else nil
end

local function nestedNumber(p, items, items2, value: number?)
	local v53 = attributes(p) -- inferred equivalent call

	for _, item in items do
		local v54

		if p then
			v54 = p[item]
		end

		if typeof(v54) ~= "table" then
			v54 = v53[item]
		end

		if typeof(v54) ~= "table" then
			continue
		end

		for _, item2 in items2 do
			local v55 = v54[item2]

			if typeof(v55) == "number" then
				return v55
			end
		end
	end

	return value or 0
end

local function abilityNumber(p, p2: string, items, value: number?)
	if not p then
		return value or 0
	end

	for _, v53 in v7 do
		local v54 = p[v53]

		if typeof(v54) ~= "table" then
			continue
		end

		for _, v55 in v54 do
			if not (typeof(v55) == "table" and v55.Name == p2) then
				continue
			end

			for _, item in items do
				local v56 = v55[item]

				if typeof(v56) == "number" then
					return v56
				end
			end

			local stats = v55.Stats

			if typeof(stats) ~= "table" then
				continue
			end

			for _, item in items do
				local stat = stats[item]

				if typeof(stat) == "number" then
					return stat
				end
			end
		end
	end

	return value or 0
end

local function safeDivide(p: number, p2: number) -- 36 equivalent calls inferred from this helper
	if p2 <= 0 then
		return 0
	end

	return p / p2
end

local function positive(p: number, p2: number) -- 4 equivalent calls inferred from this helper
	return if p > 0 then p else p2
end

local function ammo(p) -- 2 equivalent calls inferred from this helper
	return firstNumber(p, v8, 0)
end

local function reloadTime(p, p2: number) -- 3 equivalent calls inferred from this helper
	local v53 = statNumber(p, "ReloadTime") -- inferred equivalent call

	if v53 > 0 then
		return v53
	end

	local v54 = statNumber(p, "ReloadSpeed") -- inferred equivalent call

	if v54 > 0 then
		return p2 * v54
	end

	return 0
end

local function burstCount(p) -- 4 equivalent calls inferred from this helper
	return firstNumber(p, v9, 1)
end

local function postBurstCooldown(p, p2: number)
	local v53 = firstNumber(p, v10, 0)

	if v53 > 0 then
		return v53
	end

	return reloadTime(p, p2) -- inferred equivalent call
end

local function burnDps(p)
	return safeDivide( -- inferred equivalent call
		positive(firstNumber(p, v11, 0), nestedNumber(p, v12, v13, 0)), -- inferred equivalent call
		positive(firstNumber(p, v15, 0), nestedNumber(p, v12, v14, 1)) -- inferred equivalent call
	)
end

local function poisonDps(p)
	return safeDivide( -- inferred equivalent call
		positive(firstNumber(p, v16, 0), nestedNumber(p, v17, v18, 0)), -- inferred equivalent call
		positive(firstNumber(p, v20, 0), nestedNumber(p, v17, v19, 1)) -- inferred equivalent call
	)
end

local function beeDps(p) -- 2 equivalent calls inferred from this helper
	return safeDivide(firstNumber(p, v21, 0), firstNumber(p, v22, 1)) -- inferred equivalent call
end

local function debuffDps(p) -- 2 equivalent calls inferred from this helper
	return safeDivide(firstNumber(p, v23, 0), firstNumber(p, v24, 1)) -- inferred equivalent call
end

local function dotDps(p) -- 7 equivalent calls inferred from this helper
	return burnDps(p) + poisonDps(p) + beeDps(p) + debuffDps(p) -- inferred equivalent call
end

local function namedTrapStats(p, p2: string) -- 2 equivalent calls inferred from this helper
	local v53 = nestedTable(p, "Traps") -- inferred equivalent call

	if not v53 then
		return nil
	end

	local v54 = v53[p2]
	return if typeof(v54) == "table" then v54 else nil
end

local function trapDps(p, p2: string) -- 3 equivalent calls inferred from this helper
	local v53 = namedTrapStats(p, p2) -- inferred equivalent call

	if not v53 then
		return 0
	end

	return safeDivide(firstNumber(v53, v25, 0), statNumber(v53, "Cooldown")) -- inferred equivalent call
end

local function trapBurnDps(p, p2: string) -- 2 equivalent calls inferred from this helper
	local v53 = namedTrapStats(p, p2) -- inferred equivalent call

	if not v53 then
		return 0
	end

	return safeDivide(firstNumber(v53, v11, 0), firstNumber(v53, v26, 1)) -- inferred equivalent call
end

local function selectedOption(p, p2: string, p3) -- 1 equivalent call inferred from this helper
	if typeof(p) == "table" and typeof(p.Options) == "table" then
		local option = p.Options[p2]

		if option ~= nil then
			return option
		end
	end

	return p3
end

local function contextSourceStats(p) -- 6 equivalent calls inferred from this helper
	if typeof(p) == "table" and typeof(p.SourceStats) == "table" then
		return p.SourceStats
	end

	return nil
end

local function activeUnitName(p) -- 1 equivalent call inferred from this helper
	local unitToSend = attributes(p).UnitToSend -- inferred equivalent call

	if typeof(unitToSend) == "string" and unitToSend ~= "" then
		return unitToSend
	end

	return nil
end

local function unitData() -- 1 equivalent call inferred from this helper
	if not v3 then
		v = v or require(ReplicatedStorage.Shared.Modules.Content)
		v3 = v("Unit")
	end

	return v3
end

local function gameMode() -- 1 equivalent call inferred from this helper
	if not v2 then
		local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
		v2 = GameState
	end

	return if typeof(v2.GameMode) == "string" then v2.GameMode else ""
end

local function unitStats(childName: string?)
	if not childName then
		return nil
	end

	local v53 = gameMode() -- inferred equivalent call
	local formatted = `{childName}:{v53}`
	local v54 = v4[formatted]

	if v54 == nil then
		local child = unitData():FindFirstChild(childName) -- inferred equivalent call
		local v55 = child and child:FindFirstChild("Stats")

		v55 = v53 == "PVP" and child and child:FindFirstChild("Stats-PVP") or v55

		if not v55 then
			v4[formatted] = v5
			return nil
		end

		local success, result = pcall(require, v55)

		if not success or typeof(result) ~= "table" or typeof(result.Default) ~= "table" then
			v4[formatted] = v5
			return nil
		end

		local selected = result.Default.Defaults

		if typeof(selected) ~= "table" then
			selected = result.Default
		end

		v4[formatted] = selected
		return selected
	else
		return if v54 ~= v5 then v54 else nil
	end
end

local function activeUnitStats(p) -- 4 equivalent calls inferred from this helper
	return unitStats(activeUnitName(p)) -- inferred equivalent call
end

function TowerDPS.Default(p)
	return safeDivide(statNumber(p, "Damage"), statNumber(p, "Cooldown")) -- inferred equivalent call
end

function TowerDPS.ExecutionerThrowDamage(p)
	local v53 = math.max(statNumber(p, "MaxBounces"), 0) -- inferred equivalent call
	local v54 = statNumber(p, "Damage") -- inferred equivalent call
	local v55 = statNumber(p, "BounceDamage") -- inferred equivalent call
	return v53 * v54 + v55 * v53 * (v53 - 1) / 2
end

function TowerDPS.Executioner(p)
	local v53 = math.max(statNumber(p, "MaxBounces"), 0) -- inferred equivalent call

	local v55 = ExecutionerTiming.Windup + v53 * ExecutionerTiming.MaxFlightTime + ExecutionerTiming.MaxReturnTime + ExecutionerTiming.Catch + math.max(statNumber(p, "Cooldown"), 0) -- inferred equivalent call

	return safeDivide(TowerDPS.ExecutionerThrowDamage(p), v55) -- inferred equivalent call
end

function TowerDPS.Splash(p)
	return safeDivide(firstNumber(p, v41, 0), statNumber(p, "Cooldown")) -- inferred equivalent call
end

function TowerDPS.Ammo(p)
	local v53 = statNumber(p, "Damage") -- inferred equivalent call
	local v54 = statNumber(p, "Cooldown") -- inferred equivalent call
	local v55 = ammo(p) -- inferred equivalent call
	local v56 = reloadTime(p, v54) + statNumber(p, "RevTime") -- inferred equivalent call

	if v55 <= 0 or v56 <= 0 then
		return TowerDPS.Default(p)
	end

	return safeDivide(v53 * v55, v54 * v55 + v56) -- inferred equivalent call
end

function TowerDPS.SpinAmmo(p)
	local v53 = statNumber(p, "Damage") -- inferred equivalent call
	local v54 = statNumber(p, "Cooldown") -- inferred equivalent call
	local v55 = ammo(p) -- inferred equivalent call
	local v56 = firstNumber(p, v27, 0)

	if v55 <= 0 or v56 <= 0 then
		return TowerDPS.Ammo(p)
	end

	return safeDivide(v53 * v55, v56 + v54 * math.max(v55 - 1, 0)) -- inferred equivalent call
end

function TowerDPS.Burst(p)
	local v53 = statNumber(p, "Damage") -- inferred equivalent call
	local v54 = statNumber(p, "Cooldown") -- inferred equivalent call
	local v55 = burstCount(p) -- inferred equivalent call

	if v55 <= 1 then
		return TowerDPS.Default(p)
	end

	local v56 = v53 * v55
	local v57 = v54 * v55
	local v58 = firstNumber(p, v10, 0)

	if not (v58 > 0) then
		if p then
			v58 = p.ReloadTime

			if typeof(v58) ~= "number" then
				local reloadTime2 = attributes(p).ReloadTime -- inferred equivalent call
				v58 = typeof(reloadTime2) ~= "number" and 0 or reloadTime2
			end
		else
			v58 = 0
		end

		if not (v58 > 0) then
			local v59 = statNumber(p, "ReloadSpeed") -- inferred equivalent call
			v58 = not (v59 > 0) and 0 or v54 * v59
		end
	end

	return safeDivide(v56, v57 + v58) -- inferred equivalent call
end

function TowerDPS.ApplyCoordinationBonus(p: number, p2: number)
	return p + math.floor(p * p2 / 100)
end

function TowerDPS.CoordinationBurst(p)
	local v53 = TowerDPS.ApplyCoordinationBonus(statNumber(p, "Damage"), statNumber(p, "CoordinationDamageBonus")) -- inferred equivalent call
	local v54 = statNumber(p, "Cooldown") -- inferred equivalent call
	local v55 = burstCount(p) -- inferred equivalent call

	if v55 <= 1 then
		return safeDivide(v53, v54) -- inferred equivalent call
	else
		local v56 = v53 * v55
		local v57 = v54 * v55
		local v58 = firstNumber(p, v10, 0)

		if not (v58 > 0) then
			if p then
				v58 = p.ReloadTime

				if typeof(v58) ~= "number" then
					local reloadTime2 = attributes(p).ReloadTime -- inferred equivalent call
					v58 = typeof(reloadTime2) ~= "number" and 0 or reloadTime2
				end
			else
				v58 = 0
			end

			if not (v58 > 0) then
				local v59 = statNumber(p, "ReloadSpeed") -- inferred equivalent call
				v58 = not (v59 > 0) and 0 or v54 * v59
			end
		end

		return safeDivide(v56, v57 + v58) -- inferred equivalent call
	end
end

function TowerDPS.BurstWindow(p)
	local v53 = statNumber(p, "Damage") -- inferred equivalent call
	local v54 = statNumber(p, "Cooldown") -- inferred equivalent call
	local v55 = burstCount(p) -- inferred equivalent call

	if v55 <= 1 then
		return TowerDPS.Default(p)
	end

	local v56 = v53 * v55
	local v57 = v54 * math.max(v55 - 1, 0)
	local v58 = firstNumber(p, v10, 0)

	if not (v58 > 0) then
		if p then
			v58 = p.ReloadTime

			if typeof(v58) ~= "number" then
				local reloadTime2 = attributes(p).ReloadTime -- inferred equivalent call
				v58 = typeof(reloadTime2) ~= "number" and 0 or reloadTime2
			end
		else
			v58 = 0
		end

		if not (v58 > 0) then
			local v59 = statNumber(p, "ReloadSpeed") -- inferred equivalent call
			v58 = not (v59 > 0) and 0 or v54 * v59
		end
	end

	return safeDivide(v56, v57 + v58) -- inferred equivalent call
end

function TowerDPS.BurstWithReload(p)
	return TowerDPS.Ammo(p)
end

function TowerDPS.InclusiveBurstWithReload(p)
	local v53 = statNumber(p, "Damage") -- inferred equivalent call
	local v54 = statNumber(p, "Cooldown") -- inferred equivalent call
	local v55 = burstCount(p) + 1 -- inferred equivalent call
	local v56 = reloadTime(p, v54) -- inferred equivalent call

	if v55 <= 1 or v56 <= 0 then
		return TowerDPS.Burst(p)
	end

	return safeDivide(v53 * v55, v54 * v55 + v56) -- inferred equivalent call
end

function TowerDPS.Combo(p)
	local v53 = statNumber(p, "Damage") -- inferred equivalent call
	local v54 = statNumber(p, "Cooldown") -- inferred equivalent call
	local v55 = firstNumber(p, v28, 3)
	local v56 = firstNumber(p, v29, v53)
	local v57 = firstNumber(p, v30, v54)

	if v55 <= 1 then
		return TowerDPS.Default(p)
	end

	return safeDivide(v53 * math.max(v55 - 1, 0) + v56, v57 + v54 * math.max(v55 - 1, 0)) -- inferred equivalent call
end

function TowerDPS.CriticalEveryThird(p)
	local v53 = statNumber(p, "Damage") -- inferred equivalent call
	local v54 = firstNumber(p, v31, v53)
	return safeDivide(v53 * 2 + v54, statNumber(p, "Cooldown") * 3) -- inferred equivalent call
end

function TowerDPS.CriticalChance(p)
	local v53 = statNumber(p, "Damage") -- inferred equivalent call
	local v54 = statNumber(p, "Cooldown") -- inferred equivalent call
	local v55 = statNumber(p, "CritChance") / 100 -- inferred equivalent call
	local v56 = statNumber(p, "CritMult", 1) -- inferred equivalent call

	if v55 <= 0 or v56 <= 1 then
		return TowerDPS.Default(p)
	end

	return safeDivide(v53 * (1 - v55) + v53 * v56 * v55, v54) -- inferred equivalent call
end

function TowerDPS.Burn(p)
	return (burnDps(p))
end

function TowerDPS.Poison(p)
	return (poisonDps(p))
end

function TowerDPS.Bees(p)
	return beeDps(p) -- inferred equivalent call
end

function TowerDPS.Debuff(p)
	return debuffDps(p) -- inferred equivalent call
end

function TowerDPS.Trap(p: string)
	return function(p2)
		return trapDps(p2, p) -- inferred equivalent call
	end
end

function TowerDPS.TrapBurn(p: string)
	return function(p2)
		return trapBurnDps(p2, p) -- inferred equivalent call
	end
end

function TowerDPS.TrapDamageOverTime(p: string)
	return function(p2)
		return trapDps(p2, p) + trapBurnDps(p2, p) -- inferred equivalent call
	end
end

function TowerDPS.SelectedTrap(p, p2)
	return trapDps(p, selectedOption(p2, "Trap", "Spike")) -- inferred equivalent call
end

function TowerDPS.DamageOverTime(p)
	return TowerDPS.Default(p) + dotDps(p) -- inferred equivalent call
end

function TowerDPS.AmmoDamageOverTime(p)
	return TowerDPS.Ammo(p) + dotDps(p) -- inferred equivalent call
end

function TowerDPS.BurstDamageOverTime(p)
	return TowerDPS.Burst(p) + dotDps(p) -- inferred equivalent call
end

function TowerDPS.BurstWindowDamageOverTime(p)
	return TowerDPS.BurstWindow(p) + dotDps(p) -- inferred equivalent call
end

function TowerDPS.InclusiveBurstDamageOverTime(p)
	return TowerDPS.InclusiveBurstWithReload(p) + dotDps(p) -- inferred equivalent call
end

function TowerDPS.Accelerator(p)
	local v53 = statNumber(p, "Overcharge", statNumber(p, "MaxAmmo")) -- inferred equivalent call
	local v54 = statNumber(p, "Damage") -- inferred equivalent call
	local v55 = firstNumber(p, v32, 0)
	local v56 = statNumber(p, "ChargeTime") -- inferred equivalent call
	local v57 = statNumber(p, "LaserCooldown") -- inferred equivalent call

	if v53 <= 0 or v54 <= 0 or v55 <= 0 then
		return TowerDPS.Default(p)
	end

	return safeDivide(v53, v56 + v57 + v53 / v54 * v55) -- inferred equivalent call
end

function TowerDPS.Melee(p)
	return safeDivide(statNumber(p, "MeleeDamage"), statNumber(p, "MeleeCooldown")) -- inferred equivalent call
end

function TowerDPS.MultiHit(p)
	return TowerDPS.Default(p) * math.max(statNumber(p, "MaxHits", 1), 1) -- inferred equivalent call
end

function TowerDPS.MultiSwing(p)
	return TowerDPS.Default(p) * math.max(statNumber(p, "MaxSwings", 1), 1) -- inferred equivalent call
end

function TowerDPS.Whirlwind(p)
	local v53 = statNumber(p, "Damage") -- inferred equivalent call
	local v54 = statNumber(p, "Cooldown") -- inferred equivalent call
	local v55 = math.max(firstNumber(p, v33, 1), 1)
	local v56 = firstNumber(p, v34, v53 * statNumber(p, "WhirlwindDamageMultiplier", 1)) -- inferred equivalent call

	if v55 <= 1 then
		return TowerDPS.Default(p)
	end

	return safeDivide(v53 * math.max(v55 - 1, 0) + v56, v54 * v55) -- inferred equivalent call
end

function TowerDPS.Shotgun(p)
	return TowerDPS.Default(p) * math.max(firstNumber(p, v35, 1), 1)
end

function TowerDPS.ShotgunDamageOverTime(p)
	return TowerDPS.Shotgun(p) + dotDps(p) -- inferred equivalent call
end

function TowerDPS.Enforcer(p)
	local v53 = statNumber(p, "Damage") -- inferred equivalent call
	local v54 = statNumber(p, "Cooldown") -- inferred equivalent call
	local v55 = math.max(statNumber(p, "ProjectileCount", 1), 1) -- inferred equivalent call
	local v56 = math.max(firstNumber(p, v8, 0), 0)

	if v56 > 0 then
		local v57 = statNumber(p, "ReloadTime") -- inferred equivalent call
		return safeDivide(v53 * v55 * v56, v57 + v54 * v56) -- inferred equivalent call
	else
		local v57 = statNumber(p, "PumpTime") -- inferred equivalent call
		return safeDivide(v53 * v55, v57 + v54) -- inferred equivalent call
	end
end

function TowerDPS.Counted(p)
	local v53 = math.max(firstNumber(p, v36, 1), 1)
	return safeDivide(statNumber(p, "Damage") * v53, statNumber(p, "Cooldown")) -- inferred equivalent call
end

function TowerDPS.Cluster(p)
	if attributes(p).CanCluster == false then -- inferred equivalent call
		return 0
	end

	return safeDivide(firstNumber(p, v37, 0) * math.max(firstNumber(p, v38, 0), 0), statNumber(p, "Cooldown")) -- inferred equivalent call
end

function TowerDPS.SplashMaxHits(p)
	return TowerDPS.Splash(p) * math.max(statNumber(p, "MaxHits", 1), 1) -- inferred equivalent call
end

function TowerDPS.Bomb(p)
	return safeDivide(firstNumber(p, v39, 0), firstNumber(p, v40, statNumber(p, "Cooldown"))) -- inferred equivalent call
end

function TowerDPS.HasBombDropping(p): boolean
	return attributes(contextSourceStats(p)).BombDropping == true -- inferred equivalent call
end

function TowerDPS.GunAndBomb(p)
	return TowerDPS.Default(p) + TowerDPS.Bomb(p)
end

function TowerDPS.NormalAndSplash(p)
	return TowerDPS.Default(p) + TowerDPS.Splash(p)
end

function TowerDPS.Missile(p)
	local v53 = firstNumber(p, v42, 0)
	local v54 = math.max(firstNumber(p, v36, 1), 1)
	local v55 = firstNumber(p, v48, 0)
	local v56 = firstNumber(p, v43, 0)

	if v56 <= 0 then
		v56 = abilityNumber(p, "Missile", v47, statNumber(p, "Cooldown")) -- inferred equivalent call
	end

	return safeDivide(v53 * v54, v56 + v55 * v54) -- inferred equivalent call
end

function TowerDPS.MissileAbility(p)
	local v54 = firstNumber(p, v42, abilityNumber(p, "Missile", v45, 0))
	local v55 = math.max(abilityNumber(p, "Missile", v46, firstNumber(p, v36, 1)), 1)

	local v56 = abilityNumber(p, "Missile", v47, firstNumber(p, v44, 0))

	return safeDivide(v54 * v55, v56) -- inferred equivalent call
end

function TowerDPS.HasMissile(p): boolean
	if typeof(p) == "table" and p.SourceStats ~= nil then
		p = contextSourceStats(p) -- inferred equivalent call
	end

	return TowerDPS.Missile(p) > 0
end

function TowerDPS.ActiveUnitGun(p)
	return TowerDPS.Default(activeUnitStats(p)) -- inferred equivalent call
end

function TowerDPS.ActiveUnitMissile(p)
	return TowerDPS.Missile(activeUnitStats(p)) -- inferred equivalent call
end

function TowerDPS.ActiveUnitTotal(p)
	local v53 = activeUnitStats(p) -- inferred equivalent call
	return TowerDPS.Default(v53) + TowerDPS.Missile(v53)
end

function TowerDPS.HasActiveUnitGun(p): boolean
	return TowerDPS.ActiveUnitGun(contextSourceStats(p)) > 0 -- inferred equivalent call
end

function TowerDPS.HasActiveUnitMissile(p): boolean
	return TowerDPS.ActiveUnitMissile(contextSourceStats(p)) > 0 -- inferred equivalent call
end

function TowerDPS.HasActiveUnitTotal(p): boolean
	local v53 = activeUnitStats(contextSourceStats(p)) -- inferred equivalent call
	return TowerDPS.Default(v53) > 0 and TowerDPS.Missile(v53) > 0
end

function TowerDPS.GunAndMissile(p)
	return TowerDPS.Default(p) + TowerDPS.Missile(p)
end

function TowerDPS.AmmoAndMissile(p)
	return TowerDPS.Ammo(p) + TowerDPS.Missile(p)
end

function TowerDPS.BurstAndMissileAbility(p)
	return TowerDPS.BurstWithReload(p) + TowerDPS.MissileAbility(p)
end

function TowerDPS.Smite(p)
	local v53 = statNumber(p, "SmiteMeter", statNumber(p, "MaxAmmo")) -- inferred equivalent call
	local v54 = statNumber(p, "Damage") -- inferred equivalent call
	local v55 = statNumber(p, "SmiteDamage") -- inferred equivalent call
	local v56 = statNumber(p, "Cooldown") -- inferred equivalent call

	if v53 <= 0 or v55 <= 0 then
		return TowerDPS.Default(p)
	end

	return safeDivide(v53 * v54 + v55, v56 * v53) -- inferred equivalent call
end

function TowerDPS.SplashDamageOverTime(p)
	return TowerDPS.Default(p) + TowerDPS.Splash(p) + dotDps(p) -- inferred equivalent call
end

function TowerDPS.Impact(p, p2)
	if attributes(p).CanExplode ~= true then -- inferred equivalent call
		return 0
	end

	local v53 = firstNumber(p, v42, 0)

	return safeDivide( -- inferred equivalent call
		(v53 + math.floor(v53 * (p2 and p2.DamageBuff or 0) / 100)) * math.max(statNumber(p, "MaxHits", 1), 1), -- inferred equivalent call
		statNumber(p, "Cooldown") -- inferred equivalent call
	)
end

function TowerDPS.HasImpact(p): boolean
	return attributes(contextSourceStats(p)).CanExplode == true -- inferred equivalent call
end

function TowerDPS.DefaultAndImpact(p, p2)
	return TowerDPS.Default(p) + TowerDPS.Impact(p, p2)
end

function TowerDPS.Sweeper(p)
	if attributes(p).SweeperUnlocked ~= true then -- inferred equivalent call
		return 0
	end

	local v53 = statNumber(p, "SweeperDamage") -- inferred equivalent call
	local v54 = abilityNumber(p, "Sweeper", v49, 0)

	return safeDivide(v53 * 2, v54) -- inferred equivalent call
end

function TowerDPS.JesterBurn(p)
	return safeDivide(math.max(1, statNumber(p, "Damage") * 0.3), nestedNumber(p, v50, v15, 1)) -- inferred equivalent call
end

function TowerDPS.JesterPoison(p)
	if statNumber(p, "Damage") < 30 then -- inferred equivalent call
		return 0
	end

	return safeDivide(math.max(1, statNumber(p, "Damage") * 0.1), nestedNumber(p, v51, v19, 1)) -- inferred equivalent call
end

function TowerDPS.JesterCombined(p)
	return TowerDPS.Default(p) + TowerDPS.JesterBurn(p) + TowerDPS.JesterPoison(p)
end

function TowerDPS.Aftershock(p)
	if attributes(p).Aftershock ~= true then -- inferred equivalent call
		return 0
	end

	return safeDivide(statNumber(p, "Damage") * statNumber(p, "AftershockDamageMult"), statNumber(p, "Cooldown")) -- inferred equivalent call
end

function TowerDPS.Frozen(p)
	if attributes(p).FreezeBonus == true then -- inferred equivalent call
		return TowerDPS.Default(p) * firstNumber(p, v52, 2)
	end

	return TowerDPS.Default(p)
end

function TowerDPS.SledgerTotal(p)
	return TowerDPS.Default(p) + TowerDPS.Aftershock(p)
end

function TowerDPS.SledgerFrozenTotal(p)
	return TowerDPS.Frozen(p) + TowerDPS.Aftershock(p)
end

function TowerDPS.StarCannonFullChargeDamage(p, p2)
	local v53 = statNumber(p, "MaxDamage") -- inferred equivalent call
	return v53 + math.floor(v53 * (p2 and p2.DamageBuff or 0) / 100)
end

function TowerDPS.StarCannon(p, p2)
	return safeDivide( -- inferred equivalent call
		TowerDPS.StarCannonFullChargeDamage(p, p2),
		statNumber(p, "MaxCharge") + statNumber(p, "WindupTime") + statNumber(p, "RebootTime") -- inferred equivalent call
	)
end

return TowerDPS