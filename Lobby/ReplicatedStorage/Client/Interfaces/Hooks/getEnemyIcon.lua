local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Icons = require(ReplicatedStorage.Shared.Data.Icons)

local v = {}

local function findInsensitive(items, value: string)
	local v2 = v[items]

	if not v2 then
		v2 = {}

		for k, item in items do
			v2[string.lower(k)] = item
		end

		v[items] = v2
	end

	return v2[string.lower(value)]
end

local function getEnemyIcon(p: string, flag: boolean?)
	if flag == true then
		return Icons.LegacyEnemies[p] or findInsensitive(Icons.LegacyEnemies, p)
	elseif flag == false then
		return Icons.Enemies[p] or findInsensitive(Icons.Enemies, p)
	end

	return Icons.Enemies[p]
		or Icons.LegacyEnemies[p]
		or findInsensitive(Icons.Enemies, p)
		or findInsensitive(Icons.LegacyEnemies, p)
end

return getEnemyIcon