local function addStat(list, p: string, p2, value: string?)
	if p2 == nil then
		return nil
	end

	local v = {
		Text = `{p}: {`{p2}{value or ""}`}`
	}
	table.insert(list, v)
	return v
end

local function addWeapon(list, p: string, p2: number?, p3: number?, p4: number?) -- 3 equivalent calls inferred from this helper
	if p2 == nil then
		return
	end

	local formatted = `{p4 == nil and "" or `{p4} x `}{p2} damage{p3 == nil and "" or ` / {p3}s`}`

	if formatted == nil then
		return
	end

	table.insert(list, { Text = `{p}: {`{formatted}`}` })
end

local function mechTooltip(data, state, flag: boolean?)
	local content = {}
	local health = data.Health

	if health ~= nil then
		table.insert(content, { Text = `Health: {`{health}`}` })
	end

	if flag and data.BulletDamage ~= nil then
		local bulletDamage = data.BulletDamage
		local bulletCooldown = data.BulletCooldown

		if bulletDamage ~= nil then
			local formatted = `{bulletDamage} damage{bulletCooldown == nil and "" or ` / {bulletCooldown}s`}`

			if formatted ~= nil then
				table.insert(content, { Text = `Bullets: {`{formatted}`}` })
			end
		end
	else
		local bulletDamage = data.BulletDamage

		if bulletDamage ~= nil then
			table.insert(content, {
				Text = `Bullet Damage: {`{bulletDamage}`}`
			})
		end

		local bulletCooldown = data.BulletCooldown

		if bulletCooldown ~= nil then
			table.insert(content, {
				Text = `Bullet Cooldown: {`{bulletCooldown}s`}`
			})
		end
	end

	if not flag then
		local range = data.Range

		if range ~= nil then
			table.insert(content, { Text = `Range: {`{range}`}` })
		end
	end

	if flag and data.MissileDamage ~= nil then
		addWeapon(content, "Missiles", data.MissileDamage, data.MissileCooldown, data.MissileCount or 1) -- inferred equivalent call
	else
		local missileDamage = data.MissileDamage

		if missileDamage ~= nil then
			table.insert(content, {
				Text = `Missile Damage: {`{missileDamage}`}`
			})
		end

		local missileCount = data.MissileCount

		if missileCount ~= nil then
			table.insert(content, {
				Text = `Missile Count: {`{missileCount}`}`
			})
		end

		local missileCooldown = data.MissileCooldown

		if missileCooldown ~= nil then
			table.insert(content, {
				Text = `Missile Cooldown: {`{missileCooldown}s`}`
			})
		end
	end

	if not flag then
		local missileRadius = data.MissileRadius

		if missileRadius ~= nil then
			table.insert(content, {
				Text = `Missile Radius: {`{missileRadius}`}`
			})
		end
	end

	for _, v in state.Content do
		table.insert(content, v)
	end

	state.Content = content
	state.Icon = data.Icon or state.Icon
	return state
end

local TooltipBuilder = {}

function TooltipBuilder.shockBarrier(data)
	local content = {}
	local damage = data.Damage

	if damage ~= nil then
		table.insert(content, { Text = `Energy Damage: {`{damage}`}` })
	end

	local stunDuration = data.StunDuration

	if stunDuration ~= nil then
		table.insert(content, { Text = `Stun: {`{stunDuration}s`}` })
	end

	local lifetime = data.Lifetime

	if lifetime ~= nil then
		table.insert(content, { Text = `Lifetime: {`{lifetime}s`}` })
	end

	local radius = data.Radius

	if radius ~= nil then
		table.insert(content, { Text = `Radius: {`{radius} studs`}` })
	end

	local cooldown = data.Cooldown

	if cooldown ~= nil then
		table.insert(content, { Text = `Cooldown: {`{cooldown}s`}` })
	end

	return {
		ButtonText = "Unlocked <b>Shock Barrier</b>",
		Header = "Shock Barrier",
		Icon = 106812032522550,
		Description = "Place a barrier that damages and stuns enemies on the track.",
		Content = content
	}
end

function TooltipBuilder.summonMech(data, flag: boolean?)
	local content = {}

	if data.Count and data.Count > 1 and data.SpawnTime ~= nil then
		local formatted = `{data.Count} mechs / {data.SpawnTime}s`

		if formatted ~= nil then
			table.insert(content, { Text = `Spawn Rate: {`{formatted}`}` })
		end
	else
		local spawnTime = data.SpawnTime

		if spawnTime ~= nil then
			table.insert(content, { Text = `Spawn Time: {`{spawnTime}s`}` })
		end
	end

	return mechTooltip(data, {
		ButtonText = `Summons <b>{data.Name}</b>`,
		Header = data.Name,
		Subject = "Unit",
		Description = `Spawns {data.Name} on the track.`,
		Content = content
	}, flag)
end

function TooltipBuilder.commanderMech(data, flag: boolean?)
	local content = {}
	local shieldBashDamage = data.ShieldBashDamage

	if shieldBashDamage ~= nil then
		table.insert(content, {
			Text = `Shield Bash Damage: {`{shieldBashDamage}`}`
		})
	end

	if not flag then
		local shieldBashCooldown = data.ShieldBashCooldown

		if shieldBashCooldown ~= nil then
			table.insert(content, {
				Text = `Shield Bash Cooldown: {`{shieldBashCooldown}s`}`
			})
		end

		local shieldBashRange = data.ShieldBashRange

		if shieldBashRange ~= nil then
			table.insert(content, {
				Text = `Shield Bash Range: {`{shieldBashRange}`}`
			})
		end
	end

	local v = (not flag or data.HealCooldown == nil) and "" or ` / {data.HealCooldown}s`
	local v2 = flag and "Healing" or "Heal Amount"
	local healAmount = data.HealAmount
	local formatted = ` HP{v}`

	if healAmount ~= nil then
		table.insert(content, {
			Text = `{v2}: {`{healAmount}{formatted or ""}`}`
		})
	end

	if not flag or data.HealAmount == nil then
		local healCooldown = data.HealCooldown

		if healCooldown ~= nil then
			table.insert(content, {
				Text = `Heal Cooldown: {`{healCooldown}s`}`
			})
		end
	end

	if not flag then
		local healRadius = data.HealRadius

		if healRadius ~= nil then
			table.insert(content, {
				Text = `Heal Radius: {`{healRadius}`}`
			})
		end
	end

	local v3 = (not flag or data.WeaknessDuration == nil) and "" or ` for {data.WeaknessDuration}s`
	local v4 = flag and "Mech Weakness" or "Mech Damage Bonus"
	local v5

	if data.WeaknessPercent ~= nil then
		v5 = `+{data.WeaknessPercent}%{v3}`
	end

	if v5 ~= nil then
		table.insert(content, { Text = `{v4}: {`{v5}`}` })
	end

	if not flag or data.WeaknessPercent == nil then
		local weaknessDuration = data.WeaknessDuration

		if weaknessDuration ~= nil then
			table.insert(content, {
				Text = `Weakness Duration: {`{weaknessDuration}s`}`
			})
		end
	end

	if not flag then
		local weaknessCooldown = data.WeaknessCooldown

		if weaknessCooldown ~= nil then
			table.insert(content, {
				Text = `Weakness Cooldown: {`{weaknessCooldown}s`}`
			})
		end

		local weaknessRadius = data.WeaknessRadius

		if weaknessRadius ~= nil then
			table.insert(content, {
				Text = `Weakness Radius: {`{weaknessRadius}`}`
			})
		end
	end

	local deathExplosionDamage = data.DeathExplosionDamage

	if deathExplosionDamage ~= nil then
		table.insert(content, {
			Text = `M.A.D Damage: {`{deathExplosionDamage}`}`
		})
	end

	if not flag then
		local deathExplosionRadius = data.DeathExplosionRadius

		if deathExplosionRadius ~= nil then
			table.insert(content, {
				Text = `M.A.D Radius: {`{deathExplosionRadius}`}`
			})
		end
	end

	return mechTooltip(data, {
		ButtonText = "Summons <b>Commander Mech</b>",
		Header = "Commander Mech",
		Subject = "Unit",
		Icon = 113367158519553,
		Description = "Summon a Commander Mech that heals allies, weakens enemies, and explodes on death.",
		Content = content
	}, flag)
end

function TooltipBuilder.emergencyOrder(data, flag: boolean?)
	local content = {}
	local landingDamage = data.LandingDamage

	if landingDamage ~= nil then
		table.insert(content, {
			Text = `Impact Damage: {`{landingDamage}`}`
		})
	end

	if not flag then
		local landingRadius = data.LandingRadius

		if landingRadius ~= nil then
			table.insert(content, {
				Text = `Impact Radius: {`{landingRadius} studs`}`
			})
		end
	end

	local cooldown = data.Cooldown

	if cooldown ~= nil then
		table.insert(content, {
			Text = `Ability Cooldown: {`{cooldown}s`}`
		})
	end

	return {
		ButtonText = "Unlocked <b>Emergency Order</b>",
		Header = "Emergency Order",
		Subject = "Active Ability",
		Icon = 137509291717115,
		Description = "Place a Commander Mech on the track, dealing impact damage when it lands.",
		Content = content
	}
end

function TooltipBuilder.blissOfFinality(data, flag: boolean?)
	local content = {}
	local duration = data.Duration

	if duration ~= nil then
		table.insert(content, {
			Text = `Ability Duration: {`{duration}s`}`
		})
	end

	local cooldown = data.Cooldown

	if cooldown ~= nil then
		table.insert(content, {
			Text = `Ability Cooldown: {`{cooldown}s`}`
		})
	end

	if flag then
		addWeapon(content, "Gatling Guns", data.GatlingDamage, data.GatlingCooldown, data.GatlingCount) -- inferred equivalent call

		addWeapon(content, "Missiles", data.MissileDamage, data.MissileCooldown, data.MissileCount) -- inferred equivalent call

		local v = data.LaserTickRate == nil and "" or ` / {data.LaserTickRate}s`
		local laserDamage = data.LaserDamage
		local formatted = ` energy damage{v}`
		local v2

		if laserDamage ~= nil then
			v2 = {
				Text = `Laser: {`{laserDamage}{formatted or ""}`}`
			}
			table.insert(content, v2)
		end

		if v2 and data.LaserDuration ~= nil then
			v2.Text ..= ` for {data.LaserDuration}s`
		end
	else
		local gatlingCount = data.GatlingCount

		if gatlingCount ~= nil then
			table.insert(content, {
				Text = `Gatling Guns: {`{gatlingCount}`}`
			})
		end

		local gatlingDamage = data.GatlingDamage

		if gatlingDamage ~= nil then
			table.insert(content, {
				Text = `Gatling Damage: {`{gatlingDamage}`}`
			})
		end

		local gatlingCooldown = data.GatlingCooldown

		if gatlingCooldown ~= nil then
			table.insert(content, {
				Text = `Gatling Cooldown: {`{gatlingCooldown}s`}`
			})
		end

		local missileDamage = data.MissileDamage

		if missileDamage ~= nil then
			table.insert(content, {
				Text = `Missile Damage: {`{missileDamage}`}`
			})
		end

		local missileCount = data.MissileCount

		if missileCount ~= nil then
			table.insert(content, {
				Text = `Missile Count: {`{missileCount}`}`
			})
		end

		local missileCooldown = data.MissileCooldown

		if missileCooldown ~= nil then
			table.insert(content, {
				Text = `Missile Cooldown: {`{missileCooldown}s`}`
			})
		end

		local missileRadius = data.MissileRadius

		if missileRadius ~= nil then
			table.insert(content, {
				Text = `Missile Radius: {`{missileRadius}`}`
			})
		end

		local laserDamage = data.LaserDamage

		if laserDamage ~= nil then
			table.insert(content, {
				Text = `Laser Energy Damage: {`{laserDamage}`}`
			})
		end

		local laserTickRate = data.LaserTickRate

		if laserTickRate ~= nil then
			table.insert(content, {
				Text = `Laser Tick Rate: {`{laserTickRate}s`}`
			})
		end

		local laserCooldown = data.LaserCooldown

		if laserCooldown ~= nil then
			table.insert(content, {
				Text = `Laser Cooldown: {`{laserCooldown}s`}`
			})
		end

		local laserRadius = data.LaserRadius

		if laserRadius ~= nil then
			table.insert(content, {
				Text = `Laser Radius: {`{laserRadius}`}`
			})
		end

		local laserDuration = data.LaserDuration

		if laserDuration ~= nil then
			table.insert(content, {
				Text = `Laser Duration: {`{laserDuration}s`}`
			})
		end
	end

	return {
		ButtonText = "Unlocked <b>Bliss of Finality</b>",
		Header = "Bliss of Finality",
		Subject = "Active Ability",
		Icon = 104653793065010,
		Description = "Summon support from another universe to obliterate the battlefield",
		Content = content
	}
end

return TooltipBuilder