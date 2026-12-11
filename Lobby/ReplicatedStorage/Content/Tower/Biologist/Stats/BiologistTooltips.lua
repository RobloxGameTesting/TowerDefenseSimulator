local BiologistTooltips = {}

function BiologistTooltips.newSlotTooltip()
	return {
		ButtonText = "New Flower Slot <font color=\"rgb(255,185,0)\"><b>Unlocked</b></font>",
		Content = {
			{ Text = "Unlock a new unit queue." }
		}
	}
end

function BiologistTooltips.plantTooltip(data)
	local content = {}

	if data.leadDet then
		table.insert(content, { Text = "Lead Detection" })
	end

	if data.hiddenDet then
		table.insert(content, { Text = "Hidden Detection" })
	end

	if data.flyingDet then
		table.insert(content, { Text = "Flying Detection" })
	end

	if data.damage then
		table.insert(content, {
			Text = `Damage: {data.prevDmg and `{data.prevDmg} → ` or ""}{data.damage}`
		})
	end

	if data.range then
		table.insert(content, {
			Text = `Range: {data.prevRange and `{data.prevRange} → ` or ""}{data.range}`
		})
	end

	if data.cooldown then
		table.insert(content, {
			Text = `Cooldown: {data.prevCooldown and `{data.prevCooldown}s → ` or ""}{data.cooldown}s`
		})
	end

	if data.health then
		table.insert(content, {
			Text = `Health: {data.prevHealth and `{data.prevHealth} → ` or ""}{data.health}`
		})
	end

	if data.radius then
		table.insert(content, {
			Text = `Explosion Radius: {data.prevRadius and `{data.prevRadius} → ` or ""}{data.radius}`
		})
	end

	if data.psnDamage then
		table.insert(content, {
			Text = `Poison Damage: {data.prevPsnDmg and `{data.prevPsnDmg} → ` or ""}{data.psnDamage}`
		})
	end

	if data.psnTick then
		table.insert(content, {
			Text = `Tick Rate: {data.prevPsnTick and `{data.prevPsnTick}s → ` or ""}{data.psnTick}s`
		})
	end

	if data.psnLen then
		table.insert(content, {
			Text = `Poison Length: {data.prevPsnLen and `{data.prevPsnLen}s → ` or ""}{data.psnLen}s`
		})
	end

	if data.slowPerc then
		table.insert(content, {
			Text = `Slow: {data.prevSlowPerc and `{data.prevSlowPerc}% → ` or ""}{data.slowPerc}%`
		})
	end

	if data.confDur then
		table.insert(content, {
			Text = `Confusion Duration: {data.prevConfDur and `{data.prevConfDur}s → ` or ""}{data.confDur}s`
		})
	end

	return {
		ButtonText = `{data.name} {data.isUpgrade and "<font color=\"rgb(255,185,0)\"><b>Upgrade</b></font>" or "<b>Unlocked</b></font>"}`,
		Header = data.name,
		Content = content
	}
end

return BiologistTooltips