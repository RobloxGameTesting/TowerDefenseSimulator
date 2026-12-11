local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local TowerStatResolver = require(ReplicatedStorage.Shared.Modules.TowerStatResolver)

local v = {
	{ key = "Price", icon = "Cash" },
	{ key = "Limit", icon = "Limit" },
	{ key = "Damage", icon = "Damage" },
	{ key = "Cooldown", icon = "Cooldown" },
	{ key = "Range", icon = "Range" },
	{ key = "SpawnTime", icon = "SpawnTime" }
}

local function resolveStats(p, p2: number, value: number?)
	local stats = {}

	if type(p) ~= "table" or type(p.Defaults) ~= "table" then
		return stats
	end

	TowerStatResolver.mergeStats(stats, p.Defaults)

	local upgrades = p.Upgrades

	if type(upgrades) ~= "table" then
		return stats
	end

	for i = 1, math.max(0, (math.floor(p2))) do
		local v2 = upgrades[i]

		if type(v2) ~= "table" then
			break
		end

		if type(v2[1]) == "table" then
			v2 = v2[value or 1]
		end

		if type(v2) ~= "table" then
			break
		end

		if type(v2.Stats) == "table" then
			TowerStatResolver.mergeStats(stats, v2.Stats)
		end
	end

	return stats
end

return {
	createDisplayStats = function(p, p2: number, p3: number?)
		local stats = resolveStats(p, p2, p3)
		local displayStats = {}

		for _, v2 in v do
			local stat = stats[v2.key]
			local icon = Icons[v2.icon]

			if not (type(stat) == "number" and stat ~= 0 and type(icon) == "string") then
				continue
			end

			table.insert(displayStats, { title = tostring(stat), image = icon })
		end

		return displayStats
	end,
	resolveStats = resolveStats
}