local deepCyclicCopyReplaceable

local function deepCyclicCopyTable(items, p)
	local result = {}

	p[items] = result

	for k, item in pairs(items) do
		result[k] = deepCyclicCopyReplaceable(item, p)
	end

	return result
end

deepCyclicCopyReplaceable = function(p, p2)
	if typeof(p) ~= "table" then
		return p
	end

	if p2[p] then
		return p2[p]
	end

	local v = deepCyclicCopyTable(p, p2)
	local metatable = getmetatable(p)

	if metatable and typeof(metatable) == "table" then
		setmetatable(v, metatable)
	end

	return v
end

return function(p, options)
	local v = options or {}
	setmetatable(v, { _mode = "kv" })

	return deepCyclicCopyReplaceable(p, v)
end