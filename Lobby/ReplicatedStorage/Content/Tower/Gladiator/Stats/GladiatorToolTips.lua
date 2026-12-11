local function highlight(p: string)
	return `<font color="rgb(255,185,0)"><b>{p}</b></font>`
end

local function line(text: string) -- 14 equivalent calls inferred from this helper
	return { Text = text }
end

local function seconds(p: number) -- 11 equivalent calls inferred from this helper
	return `{p}s`
end

local function percent(p: number) -- 1 equivalent call inferred from this helper
	return `{p}%`
end

local GladiatorToolTips = {}

function GladiatorToolTips.unlockFireAspect(options)
	local v = options or {}

	local content = { line("The next successful swing burns each enemy hit.") } -- inferred equivalent call

	if v.burnDamage then
		table.insert(content, line(`Burn Damage: {v.burnDamage}`)) -- inferred equivalent call
	end

	if v.burnTick then
		table.insert(content, line(("Burn Tick Rate: %*"):format(seconds(v.burnTick)))) -- inferred equivalent call
	end

	if v.burnTime then
		table.insert(content, line(("Burn Duration: %*"):format(seconds(v.burnTime)))) -- inferred equivalent call
	end

	if v.cooldown then
		table.insert(content, line(("Cooldown: %*"):format(seconds(v.cooldown)))) -- inferred equivalent call
	end

	return {
		ButtonText = `Unlocked {"<font color=\"rgb(255,185,0)\"><b>Fire Aspect</b></font>"}`,
		Header = "Fire Aspect",
		Content = content
	}
end

function GladiatorToolTips.upgradeFireAspect(options)
	local v = options or {}

	local content = {}

	if v.burnDamage then
		table.insert(
			content,
			line(`Burn Damage: {v.previousBurnDamage and `{v.previousBurnDamage} → ` or ""}{v.burnDamage}`) -- inferred equivalent call
		)
	end

	if v.burnTick then
		table.insert(
			content,
			line(("Burn Tick Rate: %*%*"):format( -- inferred equivalent call
				v.previousBurnTick and ("%* → "):format(seconds(v.previousBurnTick)) or "", -- inferred equivalent call
				seconds(v.burnTick) -- inferred equivalent call
			))
		)
	end

	if v.burnTime then
		table.insert(
			content,
			line(("Burn Duration: %*%*"):format( -- inferred equivalent call
				v.previousBurnTime and ("%* → "):format(seconds(v.previousBurnTime)) or "", -- inferred equivalent call
				seconds(v.burnTime) -- inferred equivalent call
			))
		)
	end

	if v.cooldown then
		table.insert(
			content,
			line(("Cooldown: %*%*"):format( -- inferred equivalent call
				v.previousCooldown and ("%* → "):format(seconds(v.previousCooldown)) or "", -- inferred equivalent call
				seconds(v.cooldown) -- inferred equivalent call
			))
		)
	end

	return {
		ButtonText = `Upgraded {"<font color=\"rgb(255,185,0)\"><b>Fire Aspect</b></font>"}`,
		Header = "Fire Aspect",
		Content = content
	}
end

function GladiatorToolTips.unlockWarCry(options)
	local v = options or {}

	local content = { line("Boosts Gladiator's attack rate and cleanses non-stun debuffs from himself.") } -- inferred equivalent call

	if v.attackSpeedBuff then
		table.insert(content, line(("Attack Speed Buff: %*"):format(percent(v.attackSpeedBuff)))) -- inferred equivalent call
	end

	if v.duration then
		table.insert(content, line(("Duration: %*"):format(seconds(v.duration)))) -- inferred equivalent call
	end

	if v.cooldown then
		table.insert(content, line(("Ability Cooldown: %*"):format(seconds(v.cooldown)))) -- inferred equivalent call
	end

	return {
		ButtonText = `Unlocked {"<font color=\"rgb(255,185,0)\"><b>War Cry</b></font>"}`,
		Header = "War Cry",
		Content = content
	}
end

function GladiatorToolTips.upgradeMaxHits(p)
	local v = p.previousMaxHits and `{p.previousMaxHits} → ` or ""
	return {
		ButtonText = `Upgraded {"<font color=\"rgb(255,185,0)\"><b>Max Hits</b></font>"}`,
		Header = "Max Hits",
		Content = { line(`Max Hits: {v}{p.maxHits}`) } -- inferred equivalent call
	}
end

return GladiatorToolTips