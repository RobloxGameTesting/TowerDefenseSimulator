local Tables = require(script.Parent.Tables)
require(script.Parent.Types)

local function isArray(list): boolean
	if typeof(list) ~= "table" then
		return false
	end

	if next(list) == nil then
		return true
	end

	if #list == 0 then
		return false
	end

	local count = 0
	local total = 0

	for k in list do
		if typeof(k) ~= "number" or (k % 1 ~= 0 or k < 1) then
			return false
		end

		count += 1
		total += k
	end

	return total == count * (count + 1) / 2
end

local function unescapeSegment(value: string) -- 1 equivalent call inferred from this helper
	local v = string.gsub(value, "~1", "/")
	return (string.gsub(v, "~0", "~"))
end

local function escapeSegment(value: string) -- 2 equivalent calls inferred from this helper
	local v = string.gsub(value, "~", "~0")
	return (string.gsub(v, "/", "~1"))
end

local function parsePointer(path: string)
	if path == "" then
		return {}
	end

	if string.sub(path, 1, 1) ~= "/" then
		error("Invalid JSON pointer (must start with / or be empty)")
	end

	local v = string.sub(path, 2)
	local result = string.split(v, "/")

	for k, v2 in result do
		result[k] = unescapeSegment(v2) -- inferred equivalent call
	end

	return result
end

local function getArrayIndexOrError(p: string, p2: number, op: string) -- 3 equivalent calls inferred from this helper
	local v = tonumber(p)

	if v == nil then
		error(`'{op}' path must be a valid numeric index; got '{p}'`)
	end

	local arrayIndexOrError = v + 1

	if arrayIndexOrError < 1 or p2 < arrayIndexOrError then
		error(`Array {op} index {arrayIndexOrError - 1} out of bounds for length {p2}`)
	end

	return arrayIndexOrError
end

local function isStringifiedNumberOk(p: string): boolean -- 4 equivalent calls inferred from this helper
	if p == "0" then
		return true
	end

	local v = tonumber(p)

	return v ~= nil and tostring(v) == p
end

local function applyOperation(p, item)
	local op = item.op

	if typeof(op) ~= "string" then
		error("'op' must be a string")
	end

	local path = item.path

	if typeof(path) ~= "string" then
		error("missing valid 'path' string")
	end

	local v = parsePointer(path)
	local v2 = p

	for i = 1, #v - 1 do
		local v3 = v[i]

		if isArray(v2) then
			if not isStringifiedNumberOk(v3) then -- inferred equivalent call
				error(`Path segment '{v3}' is not a valid array index`)
			end

			local count = #v2
			local v4 = tonumber(v3)

			if v4 == nil then
				error(`'{op}' path must be a valid numeric index; got '{v3}'`)
			end

			v3 = v4 + 1

			if v3 < 1 or count < v3 then
				error(`Array {op} index {v3 - 1} out of bounds for length {count}`)
			end
		end

		if v2[v3] == nil then
			error("add to a non-existent target")
		end

		if typeof(v2[v3]) ~= "table" then
			error("cannot 'add' into non-table parent")
		end

		v2 = v2[v3]
	end

	if item.op == "add" then
		local value = item.value

		if value == nil then
			error("missing 'value' parameter")
		end

		if #v == 0 then
			return Tables.copyDeep(value)
		end

		local v3 = v[#v]

		local array = isArray(v2)
		local v4

		if array then
			if #v2 == 0 then
				v4 = v3 == "-"
			else
				v4 = false
			end
		else
			v4 = array
		end

		local v5

		if array then
			if #v2 > 0 then
				v5 = tonumber(v3) ~= nil or v3 == "-"
			else
				v5 = false
			end
		else
			v5 = array
		end

		if v4 or v5 then
			if v3 == "-" then
				table.insert(v2, Tables.copyDeep(value))
				return p
			end

			if not isStringifiedNumberOk(v3) then -- inferred equivalent call
				error("add op shouldn't add to array with bad number")
			end

			table.insert(v2, getArrayIndexOrError(v3, #v2, op), Tables.copyDeep(value)) -- inferred equivalent call
		else
			if array and #v2 > 0 then
				error("Object operation on array target")
			end

			v2[v3] = Tables.copyDeep(value)
		end

		return p
	elseif item.op == "remove" then
		if #v == 0 then
			return nil
		end

		local v3 = v[#v]

		if isArray(v2) and tonumber(v3) ~= nil then
			if not isStringifiedNumberOk(v3) then -- inferred equivalent call
				error("remove op shouldn't remove from array with bad number")
			end

			table.remove(v2, getArrayIndexOrError(v3, #v2, op)) -- inferred equivalent call
		else
			if v2[v3] == nil then
				error(`Cannot remove non-existent key '{v3}'`)
			end

			v2[v3] = nil
		end

		return p
	else
		if item.op ~= "replace" then
			error(`Unrecognized op '{op}'`)

			return
		end

		local value = item.value

		if value == nil then
			error("missing 'value' parameter")
		end

		if #v == 0 then
			return Tables.copyDeep(value)
		end

		local v3 = v[#v]

		if isArray(v2) and tonumber(v3) ~= nil then
			if not isStringifiedNumberOk(v3) then -- inferred equivalent call
				error("replace op shouldn't replace in array with bad number")
			end

			local arrayIndexOrError = getArrayIndexOrError(v3, #v2, op) -- inferred equivalent call
			v2[arrayIndexOrError] = Tables.copyDeep(value)
			return p
		end

		if v2[v3] == nil then
			error(("Cannot replace non-existent path '%s'"):format(v3))
		end

		v2[v3] = Tables.copyDeep(value)

		return p
	end
end

local function keys(items) -- 2 equivalent calls inferred from this helper
	local result = {}

	for k in items do
		table.insert(result, k)
	end

	return result
end

local function getZeroBasedKey(value, array: boolean) -- 4 equivalent calls inferred from this helper
	if not array then
		return escapeSegment(value) -- inferred equivalent call
	end

	local v = tonumber(value)

	if v ~= nil then
		return (tostring(v - 1))
	end

	return escapeSegment(value) -- inferred equivalent call
end

local function generate(list, items, list2, path: string)
	if list == items then
		return
	end

	local result = keys(items) -- inferred equivalent call
	local result2 = keys(list) -- inferred equivalent call
	local array = isArray(list)
	local array2 = isArray(items)

	local v = array and #list or 0
	local v2 = false

	for i = #result2, 1, -1 do
		local v3 = result2[i]
		local item = list[v3]

		local v4 = items[v3] ~= nil
		local v5

		if items[v3] == nil and item ~= nil then
			v5 = not array2
		else
			v5 = false
		end

		if v4 and not v5 then
			local v6 = items[v3]
			local v7

			if typeof(item) == "table" then
				v7 = typeof(v6) == "table"
			else
				v7 = false
			end

			local v8 = isArray(item) == isArray(v6)

			if v7 and v8 then
				generate(item, v6, list2, path .. "/" .. getZeroBasedKey(v3, array)) -- inferred equivalent call
			elseif item ~= v6 then
				local v9 = {
					op = "replace",
					path = path .. "/" .. getZeroBasedKey(v3, array), -- inferred equivalent call
					value = Tables.copyDeep(v6)
				}
				table.insert(list2, v9)
			end
		elseif array == array2 then
			local v6 = {
				op = "remove",
				path = path .. "/" .. getZeroBasedKey(v3, array) -- inferred equivalent call
			}
			table.insert(list2, v6)
			v2 = true
		else
			table.insert(list2, { op = "replace", path = path, value = items })
		end
	end

	if not v2 and #result == #result2 then
		return
	end

	for _, v3 in result do
		if not (list[v3] == nil and items[v3] ~= nil) then
			continue
		end

		if array then
			v += 1

			local v4 = tonumber(v3)

			if v4 ~= nil and v4 == v then
				table.insert(list2, {
					op = "add",
					path = path .. "/-",
					value = Tables.copyDeep(items[v3])
				})
				continue
			end
		end

		local v4 = {
			op = "add",
			path = path .. "/" .. getZeroBasedKey(v3, array2), -- inferred equivalent call
			value = Tables.copyDeep(items[v3])
		}
		table.insert(list2, v4)
	end
end

local JsonPatch = {}

function JsonPatch.applyPatch(p, items)
	for _, item in items do
		p = applyOperation(p, item)
	end

	return p
end

function JsonPatch.createPatch(p, p2)
	local patch = {}
	generate(p, p2, patch, "")
	return patch
end

return JsonPatch