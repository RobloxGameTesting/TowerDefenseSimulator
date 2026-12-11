local UnitStatResolver = {}
local function deepMerge(items, p)
	for k, item in pairs(items) do
		if type(item) == "table" then
			p[k] = deepMerge(item, type(p[k]) ~= "table" and {} or p[k])
		else
			p[k] = item
		end
	end

	return p
end

function UnitStatResolver.prepareUpgrades(p, options)
	local v = deepMerge(p, {})
	local v2 = nil
	local result = {}

	for i, list in ipairs(options or {}) do
		if list[1] then
			v2 = v2 or {}
			local v3 = {}

			for j, item in ipairs(list) do
				v2[j] = deepMerge(item, v2[j] or deepMerge(v, {}))
				v3[j] = deepMerge(v2[j], {})
			end

			result[i] = v3
		elseif v2 then
			local v3 = {}

			for j, v4 in ipairs(v2) do
				v2[j] = deepMerge(list, v4)
				v3[j] = deepMerge(v2[j], {})
			end

			result[i] = v3
		else
			v = deepMerge(list, v)
			result[i] = deepMerge(v, {})
		end
	end

	return result
end

function UnitStatResolver.resolve(p, data)
	local upgradePath = data.upgradePath
	local v

	if upgradePath == nil then
		v = true
	elseif type(upgradePath) == "number" and upgradePath >= 0 then
		v = upgradePath % 1 == 0
	else
		v = false
	end

	assert(v, "Unit upgrade path must be a non-negative integer")

	local newStats = p.NewStats or p.Stats
	local selected = newStats[data.golden and "Golden" or "Default"] or newStats.Default
	assert(selected, "Default unit stats are required")

	if not p.NewStats then
		return selected, selected
	end

	local v2 = math.clamp(data.upgrade or 0, 0, #selected.Upgrades)
	local v3 = selected.Upgrades[v2] or selected.Defaults

	if v3[1] then
		local v4 = math.max(upgradePath or 1, 1)
		v3 = v3[v4]
		assert(v3, `Unknown unit upgrade path: {v4}`)
	end

	return v3, selected.Defaults
end

return UnitStatResolver