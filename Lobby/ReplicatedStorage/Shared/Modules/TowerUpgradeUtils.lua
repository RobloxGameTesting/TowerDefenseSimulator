local TowerUpgradeUtils = {}

function TowerUpgradeUtils.mergeAbilities(options, items)
	local result = {}
	local v = {}

	for k, v2 in options or {} do
		result[k] = table.clone(v2)
		v[v2.Name] = k
	end

	for _, item in items do
		local v2 = v[item.Name]

		if not v2 then
			v2 = #result + 1
			v[item.Name] = v2
			result[v2] = {}
		end

		for k, v3 in item do
			result[v2][k] = v3
		end
	end

	return result
end

function TowerUpgradeUtils.matchesPath(p, p2: number?): boolean
	if p.Path ~= nil then
		return p.Path == p2
	end

	local paths = p.Paths

	if paths == nil then
		return true
	end

	if typeof(paths) == "table" then
		return table.find(paths, p2) ~= nil
	end

	return paths == p2
end

return TowerUpgradeUtils