local HackerTooltips = {}

function HackerTooltips.unlockAbility(data)
	local content = {}

	if data.range then
		table.insert(content, { Text = `Range: {data.range}` })
	end

	if data.damage then
		table.insert(content, { Text = `Damage: {data.damage}` })
	end

	if data.cooldown then
		table.insert(content, { Text = `Cooldown: {data.cooldown}s` })
	end

	return { ButtonText = "Bee <b>Swarm</b> Grenade", Content = content }
end

function HackerTooltips.statUpgrades(data)
	local content = {}

	if data.range then
		table.insert(content, { Text = `Range: {data.range}` })
	end

	if data.damage then
		table.insert(content, { Text = `Damage: {data.damage}` })
	end

	if data.cooldown then
		table.insert(content, { Text = `Cooldown: {data.cooldown}s` })
	end

	return { ButtonText = "<b>Stats</b>", Content = content }
end

function HackerTooltips.beeDebuffTooltip(data)
	local content = {}

	if data.damage then
		table.insert(content, { Text = `Damage: {data.damage}` })
	end

	if data.tickRate then
		table.insert(content, { Text = `Tick Rate: {data.tickRate}` })
	end

	if data.duration then
		table.insert(content, { Text = `Duration: {data.duration}` })
	end

	return { ButtonText = "Bee Debuff <b>Stats</b>", Header = "Bee Debuff", Content = content }
end

return HackerTooltips