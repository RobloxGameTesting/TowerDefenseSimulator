local function copyDeep(items)
	if typeof(items) ~= "table" then
		return items
	end

	local clone = table.clone(items)

	for k, item in items do
		if typeof(item) == "table" then
			clone[k] = copyDeep(item)
		elseif typeof(item) == "buffer" then
			local buf = buffer.create(buffer.len(item))
			clone[k] = buffer.copy(item, 0, buf)
		end
	end

	return clone
end

local function mergeDeep(...)
	local result = {}

	for i = 1, select("#", ...) do
		local v = select(i, ...)

		if typeof(v) ~= "table" then
			continue
		end

		for k, v2 in v do
			if typeof(v2) == "table" then
				if result[k] == nil or typeof(result[k]) ~= "table" then
					result[k] = copyDeep(v2)
				else
					result[k] = mergeDeep(result[k], v2)
				end
			elseif typeof(v2) == "buffer" then
				local buf = buffer.create(buffer.len(v2))
				result[k] = buffer.copy(v2, 0, buf)
			else
				result[k] = v2
			end
		end
	end

	return result
end

local function equalsDeep(item, items): boolean
	if typeof(item) ~= "table" or typeof(items) ~= "table" then
		return item == items
	end

	for k, item2 in item do
		if not equalsDeep(item2, items[k]) then
			return false
		end
	end

	for k, item2 in items do
		if not equalsDeep(item2, item[k]) then
			return false
		end
	end

	return true
end

local function freezeDeep(list)
	if typeof(list) ~= "table" then
		return
	end

	if table.isfrozen(list) == false then
		table.freeze(list)
	end

	for _, item in list do
		if typeof(item) == "table" then
			freezeDeep(item)
		end
	end
end

local function reconcileDeep(item, item2)
	if next(item2) == nil then
		return if next(item) == nil then item else item2
	else
		local result = item
		local v = false

		for k, item3 in item2 do
			local item4 = item[k]

			if typeof(item3) == "table" then
				if typeof(item4) == "table" then
					local v2 = reconcileDeep(item4, item3)

					if v2 ~= item4 then
						if not v then
							result = table.clone(item)
							v = true
						end

						result[k] = v2
					end
				else
					if not v then
						result = table.clone(item)
						v = true
					end

					result[k] = item3
				end
			elseif item4 ~= item3 then
				if not v then
					result = table.clone(item)
					v = true
				end

				result[k] = item3
			end
		end

		for k in item do
			if item2[k] ~= nil then
				continue
			end

			if not v then
				result = table.clone(item)
				v = true
			end

			result[k] = nil
		end

		return result
	end
end

local Tables = {}
Tables.copyDeep = copyDeep
Tables.mergeDeep = mergeDeep

function Tables.mergeShallow(...)
	local result = {}

	for i = 1, select("#", ...) do
		local v = select(i, ...)

		if typeof(v) ~= "table" then
			continue
		end

		for k, v2 in v do
			result[k] = v2
		end
	end

	return result
end

Tables.equalsDeep = equalsDeep
Tables.freezeDeep = freezeDeep

function Tables.map(items, callback)
	local result = {}

	for k, item in items do
		local v = callback(item, k, items)

		if v ~= nil then
			table.insert(result, v)
		end
	end

	return result
end

Tables.reconcileDeep = reconcileDeep
return Tables