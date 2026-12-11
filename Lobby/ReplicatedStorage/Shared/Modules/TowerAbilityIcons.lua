local TowerAbilityIcons = {}

function TowerAbilityIcons.getStateKey(p)
	local iconByState = p and p.IconByState
	return iconByState and iconByState.State or nil
end

function TowerAbilityIcons.resolveStateIcon(p, p2, p3)
	if p and p2 ~= nil then
		local icon = p.Icons[p2]

		if icon ~= nil then
			return icon
		end
	end

	return p3
end

local function getBaseIcon(p, value: string?, p2) -- 1 equivalent call inferred from this helper
	local icon

	if p2 then
		icon = p2.Icon or nil
	end

	local name = p2 and p2.Name

	if not (p and name) then
		return icon
	end

	local properties = p.Properties
	local skinData = properties and properties.SkinData
	local v = skinData and skinData[value or "Default"]
	local abilityIcons = v and v.AbilityIcons

	if not abilityIcons then
		return icon
	end

	local abilityIcon = abilityIcons[name]
	return if abilityIcon == nil then icon else abilityIcon
end

function TowerAbilityIcons.getIcon(p, value: string?, p2, p3)
	local resolveStateIcon = TowerAbilityIcons.resolveStateIcon
	local iconByState = p2 and p2.IconByState
	return resolveStateIcon(iconByState, p3, getBaseIcon(p, value, p2)) -- inferred equivalent call
end

return TowerAbilityIcons