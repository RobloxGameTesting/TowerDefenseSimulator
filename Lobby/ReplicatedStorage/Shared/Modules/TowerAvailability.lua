local Enum2 = require(script.Parent.Enum)

local set = { [Enum2.TowerCategory.Exclusive] = true, [Enum2.TowerCategory.Event] = true }

local TowerAvailability = { FLAG_KEY = "towers.whitelist" }

function TowerAvailability.isWhitelisted(value: string?, list): boolean
	return type(value) == "string" and type(list) == "table" and table.find(list, value) ~= nil
end

function TowerAvailability.isVisibleInInventory(p: string?, p2: number?, p3)
	return not set[p2] and TowerAvailability.isWhitelisted(p, p3)
end

function TowerAvailability.isItemAllowed(data, p)
	if data.type == "tower" then
		return TowerAvailability.isWhitelisted(data.tower or data.name, p)
	end

	if data.type ~= "bundle" then
		return true
	end

	if type(data.items) ~= "table" then
		return false
	end

	for _, item in data.items do
		if not TowerAvailability.isItemAllowed(item, p) then
			return false
		end
	end

	return true
end

return TowerAvailability