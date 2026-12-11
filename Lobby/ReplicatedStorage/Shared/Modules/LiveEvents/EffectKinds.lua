local v = {
	BlackHole = "black-hole",
	Blackout = "blackout",
	Dialogue = "dialogue",
	EventTeleportSequence = "event-teleport-sequence",
	Explosion = "explosion",
	Gubby = "gubby",
	Sticker = "sticker",
	TowerRain = "tower-rain"
}

local set = {}

for _, v2 in v do
	set[v2] = true
end

local clone = table.clone(v)

function clone.isKnown(value): boolean
	return type(value) == "string" and set[value] == true
end

function clone.list()
	local result = {}

	for k in set do
		table.insert(result, k)
	end

	table.sort(result)
	return result
end

return (table.freeze(clone))