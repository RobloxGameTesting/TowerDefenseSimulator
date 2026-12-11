local AssassinTooltips = {}

function AssassinTooltips.whirlwind(data)
	local v = math.ceil(data.baseDamage * data.damageMult)
	local v2 = data.prevBaseDamage and math.ceil(data.prevBaseDamage * (data.prevDamageMult or data.damageMult))

	return {
		ButtonText = `{data.unlock and "Unlock" or ""}Whirlwind Slash`,
		Header = "Whirlwind Slash",
		Content = {
			{ Text = "Triggers on every 3rd slash" },
			{
				Text = `Damage: {v2 and `{v2} → ` or ""}{v}`
			},
			{
				Text = `Range: {data.prevRange and `{data.prevRange} → ` or ""}{data.range}`
			}
		}
	}
end

function AssassinTooltips.knives(data)
	return {
		ButtonText = `{data.unlock and "Unlock " or ""}Fan of Knives`,
		Header = "Fan of Knives",
		Content = {
			{
				Text = `Triggers on every {data.damageRequirement} damage dealt.`
			},
			{
				Text = `Knife damage: {data.prevDamage and `{data.prevDamage} → ` or ""}{data.damage}`
			},
			{
				Text = `Range: {data.prevRange and `{data.prevRange} → ` or ""}{data.range}`
			},
			{
				Text = `Pierce: {data.prevPierce and `{data.prevPierce} → ` or ""}{data.pierce}`
			}
		}
	}
end

return AssassinTooltips