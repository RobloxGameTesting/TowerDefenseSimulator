return {
	get = function(data, p: number, value: number?)
		local v = not (data.MaxCharge > 0) and 0 or math.clamp(p / data.MaxCharge, 0, 1)
		local v2 = data.BaseDamage + (data.MaxDamage - data.BaseDamage) * v ^ 2
		local v3 = {
			{
				Name = "BaseDamage",
				Value = data.BaseDamage,
				Tooltip = "Base Damage",
				Icon = 5577895610
			},
			{
				Name = "CurrentDamage",
				Value = v2,
				Tooltip = "Current Damage",
				Continuous = true,
				Icon = 106041910691784
			},
			{
				Name = "MaxDamage",
				Value = data.MaxDamage,
				Tooltip = "Max Damage",
				Icon = 111314876607300
			}
		}

		for _, v4 in v3 do
			v4.Value = math.round(v4.Value + math.floor(v4.Value * (value or 0) / 100))
		end

		return v3
	end
}