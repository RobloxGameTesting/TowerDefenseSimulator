local CommunicationConfig = require(script.Parent.CommunicationConfig)

local Communication = {}

Communication.Type = CommunicationConfig.Type
Communication.TypeOrder = CommunicationConfig.TypeOrder
Communication.TypeLabels = CommunicationConfig.TypeLabels
Communication.TypeIcons = CommunicationConfig.TypeIcons
Communication.TypeSounds = CommunicationConfig.TypeSounds
Communication.MarkerTypes = CommunicationConfig.MarkerTypes
Communication.SuggestionTTL = CommunicationConfig.SuggestionTTL
Communication.TypeCooldown = CommunicationConfig.TypeCooldown
Communication.BurstWindow = CommunicationConfig.BurstWindow
Communication.BurstLimit = CommunicationConfig.BurstLimit
Communication.Palette = CommunicationConfig.Palette

function Communication.isValidType(p: string): boolean
	for _, v in Communication.TypeOrder do
		if v == p then
			return true
		end
	end

	return false
end

function Communication.isMarkerType(p: string): boolean
	return Communication.MarkerTypes[p] == true
end

function Communication.getTypeLabel(p: string)
	return Communication.TypeLabels[p] or "Suggestion"
end

function Communication.getTypeIcon(p: string)
	return Communication.TypeIcons[p]
end

function Communication.getTypeSound(p: string)
	return Communication.TypeSounds[p]
end

function Communication.getSuggestionTowerPingKey(data)
	if not (data and Communication.isMarkerType(data.type)) then
		return nil
	end

	local data2 = data.data or {}
	local towerUID = data.towerUID or data2.towerUID

	if typeof(towerUID) ~= "string" and typeof(towerUID) ~= "number" then
		return nil
	end

	if typeof(data.targetUserId) == "number" then
		return `{data.targetUserId}:{towerUID}`
	end

	return nil
end

function Communication.getColor(value: number?)
	local palette = Communication.Palette
	return palette[math.clamp(value or 1, 1, #palette)]
end

function Communication.getColorIndex(p: number)
	local palette = Communication.Palette
	return (math.max(p, 1) - 1) % #palette + 1
end

function Communication.getLoadoutField(flag: boolean, p: string)
	local v

	if flag then
		v = CommunicationConfig.LoadoutFields.PVP
	else
		v = CommunicationConfig.LoadoutFields.Default
	end

	return v[p]
end

return Communication