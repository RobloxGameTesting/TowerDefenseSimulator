local function getLevel(p) -- 2 equivalent calls inferred from this helper
	local value = p.value

	if typeof(value) == "table" then
		return value.level or 0
	end

	return 0
end

return table.freeze({
	isBefore = function(p, p2): boolean
		if p.sortKey ~= p2.sortKey then
			return p.sortKey > p2.sortKey
		end

		local level = getLevel(p) -- inferred equivalent call
		local level2 = getLevel(p2) -- inferred equivalent call

		if level == level2 then
			return (tonumber(p.key) or 0) < (tonumber(p2.key) or 0)
		end

		return level2 < level
	end
})