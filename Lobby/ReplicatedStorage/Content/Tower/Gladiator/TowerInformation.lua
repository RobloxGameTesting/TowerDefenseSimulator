local function fireAspect(data)
	return {
		Header = "Fire Aspect",
		Icon = 136428419311228,
		Description = "Passive: Periodically ignites Gladiator's next swing, applying burn to enemies hit.",
		Content = {
			{
				Text = `Burn Damage: {data.burnDamage}`
			},
			{
				Text = `Burn Tick Rate: {data.burnTick}s`
			},
			{
				Text = `Burn Duration: {data.burnTime}s`
			},
			{ Text = `Cooldown: {data.cooldown}s` }
		}
	}
end

local function meleeAttack(p: number)
	return {
		Header = "Melee Attack",
		Icon = 136428419311228,
		Description = "Slashes enemies in a cone and parries incoming stuns.",
		Content = {
			{ Text = `Max Hits: {p}` }
		}
	}
end

local function warCry(p: number, p2: number)
	return {
		Header = "War Cry",
		Icon = 136428419311228,
		Description = "Active: Let out a battle cry to temporarily boost Gladiator's attack speed and cleanse debuffs.",
		Content = {
			{ Text = `Attack Speed Buff: {p2}%` },
			{ Text = `Duration: {p}s` },
			{ Text = "Cooldown: 30s" }
		}
	}
end

return {
	ToolTip = {
		"A melee tower that slashes groups of enemies in a cone and parries incoming stuns.",
		"Later upgrades unlock Fire Aspect, a passive burn attack, and War Cry, an active attack speed boost."
	},
	[0] = {
		["Tower Ability"] = { meleeAttack(2) }
	},
	[1] = {
		["Tower Ability"] = { meleeAttack(2) }
	},
	[2] = {
		["Tower Ability"] = { meleeAttack(2), warCry(15, 65) }
	},
	[3] = {
		["Tower Ability"] = {
			meleeAttack(5),
			fireAspect({ cooldown = 4, burnDamage = 2, burnTick = 0.3, burnTime = 1.2 }),
			warCry(15, 65)
		}
	},
	[4] = {
		["Tower Ability"] = {
			meleeAttack(7),
			fireAspect({ cooldown = 3, burnDamage = 4, burnTick = 0.3, burnTime = 1.2 }),
			warCry(15, 65)
		}
	},
	[5] = {
		["Tower Ability"] = {
			meleeAttack(10),
			fireAspect({ cooldown = 2, burnDamage = 7, burnTick = 0.15, burnTime = 1.5 }),
			warCry(15, 65)
		}
	}
}