local TowerRangeRules = {
	isBoostImmune = function(p): boolean
		local properties

		if type(p) == "table" then
			properties = p.Properties
		end

		return type(properties) == "table" and properties.RangeBoostImmune == true
	end,
	allowsBuff = function(flag: boolean, value: number?): boolean
		return not flag or (value or 0) <= 0
	end,
	getBuffPercent = function(p: number, flag: boolean)
		if flag then
			return (math.min(p, 0))
		end

		return p
	end,
	getSkillBonus = function(p: number, flag: boolean)
		return if flag then 0 else p
	end,
	applyGlobalMultipliers = function(p: number, flag: boolean, p2: number, flag2: boolean)
		if flag then
			p = math.round(p * 0.65)
		end

		if p2 ~= 1 and not (flag2 and p2 > 1) then
			p = math.round(p * p2)
		end

		return p
	end
}

function TowerRangeRules.calculate(data)
	local baseRange = data.baseRange
	local boostImmune = data.boostImmune
	local v = baseRange * (TowerRangeRules.getBuffPercent(data.rangeBuffPercent, boostImmune) - data.scaredPercent) / 100 + TowerRangeRules.getSkillBonus(data.skillBonus, boostImmune)

	return TowerRangeRules.applyGlobalMultipliers(
		baseRange + v,
		data.fogEnabled,
		data.towerRangeMultiplier,
		boostImmune
	)
end

return TowerRangeRules