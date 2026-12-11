local jestgettype = require(script.Parent.Parent:WaitForChild("jest-get-type"))
local getType = jestgettype.getType

local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local toJSBoolean = luaupolyfill.Boolean.toJSBoolean
local array = luaupolyfill.Array
local object = luaupolyfill.Object

local function hasKey(p, p2: string): boolean -- 2 equivalent calls inferred from this helper
	return rawget(p, p2) ~= nil
end

local function hasDefinedKey(p, p2: string)
	return hasKey(p, p2) -- inferred equivalent call
end

local function keys(items, _)
	local result = {}

	for k in pairs(items) do
		if items[k] ~= nil then
			table.insert(result, k)
		end
	end

	return result
end

local function isA(p: string, p2): boolean -- 2 equivalent calls inferred from this helper
	return getType(p2) == p
end

local function isAsymmetric(object2): boolean
	if toJSBoolean(object2) and typeof(object2) == "table" then
		local success, result = pcall(function()
			return object2.asymmetricMatch
		end)

		if success and isA("function", result) then -- inferred equivalent call
			return true
		end
	end

	return false
end

local function asymmetricMatch(list, list2) -- 1 equivalent call inferred from this helper
	local asymmetric = isAsymmetric(list)
	local asymmetric2 = isAsymmetric(list2)

	if asymmetric and asymmetric2 then
		return nil
	end

	if asymmetric then
		return list:asymmetricMatch(list2)
	end

	if asymmetric2 then
		return list2:asymmetricMatch(list)
	end

	return nil
end

local function eq(list, list2, list3, list4, list5, p)
	local v = true
	local v2 = asymmetricMatch(list, list2) -- inferred equivalent call

	if v2 ~= nil then
		return v2
	end

	for _, item in ipairs(list5) do
		local v3 = item(list, list2)

		if v3 ~= nil then
			return v3
		end
	end

	if object.is(list, list2) then
		return true
	end

	local kind = getType(list)

	if not (kind == getType(list2) and array.isArray(list) == array.isArray(list2)) then
		return false
	end

	if kind == "boolean" or kind == "string" or kind == "number" or kind == "userdata" then
		return object.is(list, list2)
	end

	if kind == "DateTime" then
		return list == list2
	elseif kind == "regexp" then
		return tostring(list) == tostring(list2)
	end

	if typeof(list) ~= "table" or typeof(list2) ~= "table" then
		return false
	end

	local count = #list3

	while count > 0 do
		if list3[count] == list then
			return list4[count] == list2
		end

		if list4[count] == list2 then
			return false
		end

		count -= 1
	end

	table.insert(list3, list)
	table.insert(list4, list2)

	if array.isArray(list) and #list ~= #list2 then
		return false
	end

	local v3 = keys(list, p)
	local count2 = #v3

	if #keys(list2, p) ~= count2 then
		return false
	end

	while count2 > 0 do
		local v4 = v3[count2]

		v = hasKey(list2, v4) and eq(list[v4], list2[v4], list3, list4, list5, p) -- inferred equivalent call

		if not v then
			return false
		end

		count2 -= 1
	end

	table.remove(list3)
	table.remove(list4)

	return v
end

local function equals(p, p2, options, flag: boolean?)
	return eq(p, p2, {}, {}, options or {}, (flag or false) and hasKey or hasDefinedKey)
end

local function hasPropertyInObject(p, p2: string): boolean -- 3 equivalent calls inferred from this helper
	return not not toJSBoolean(p) and typeof(p) == "table" and p[p2] ~= nil
end

local function isObject(p): boolean -- 3 equivalent calls inferred from this helper
	return p ~= nil and getType(p) == "table"
end

local function isObjectWithKeys(items) -- 4 equivalent calls inferred from this helper
	return isObject(items) and (next(items) == nil or not array.isArray(items)) -- inferred equivalent call
end

local function iterableEquality(object2, object3, options, options2)
	local v = options or {}
	local v2 = options2 or {}

	if getType(object2) ~= "set" or getType(object3) ~= "set" then
		return nil
	end

	local count = #v

	while count > 0 do
		if v[count] == object2 then
			return v2[count] == object3
		end

		count -= 1
	end

	table.insert(v, object2)
	table.insert(v2, object3)

	local function iterableEqualityWithStack(p, p2)
		return iterableEquality(p, p2, { unpack(v) }, { unpack(v2) })
	end

	if object2.size == nil then
		return nil
	end

	if object2.size ~= object3.size then
		return false
	end

	if not isA("set", object2) then -- inferred equivalent call
		return nil
	end

	local v3 = true

	for _, v4 in object2:ipairs() do
		if object3:has(v4) then
			continue
		end

		local v5 = false

		for _, v6 in object3:ipairs() do
			if equals(v4, v6, { iterableEqualityWithStack }) == true then
				v5 = true
			end
		end

		if v5 == false then
			v3 = false
			break
		end
	end

	table.remove(v)
	table.remove(v2)
	return v3
end

local function subsetEquality(p, p2)
	local function subsetEqualityWithContext(options)
		local v = options or {}

		return function(p3, items)
			if isObjectWithKeys(items) then -- inferred equivalent call
				return array.every(object.keys(items), function(p4)
					if isObjectWithKeys(items[p4]) then -- inferred equivalent call
						if v[items[p4]] then
							return equals(p3[p4], items[p4], { iterableEquality })
						end

						v[items[p4]] = true
					end

					local v2

					if p3 == nil then
						v2 = false
					else
						v2 = hasPropertyInObject(p3, p4) and equals(p3[p4], items[p4], { subsetEqualityWithContext(v) }) -- inferred equivalent call
					end

					v[items[p4]] = nil
					return v2
				end)
			end

			return nil
		end
	end

	local v = {}

	return (function(p3, items)
		if isObjectWithKeys(items) then -- inferred equivalent call
			return array.every(object.keys(items), function(p4)
				if isObjectWithKeys(items[p4]) then -- inferred equivalent call
					if v[items[p4]] then
						return equals(p3[p4], items[p4], { iterableEquality })
					end

					v[items[p4]] = true
				end

				local v2

				if p3 == nil then
					v2 = false
				else
					v2 = hasPropertyInObject(p3, p4) and equals(p3[p4], items[p4], { subsetEqualityWithContext(v) }) -- inferred equivalent call
				end

				v[items[p4]] = nil
				return v2
			end)
		end

		return nil
	end)(p, p2)
end

local function getObjectSubset(list, list2, options)
	local v = options or {}

	if array.isArray(list) then
		if array.isArray(list2) and #list2 == #list then
			local result = {}

			for i, item in ipairs(list2) do
				table.insert(result, getObjectSubset(list[i], item))
			end

			return result
		end
	else
		if getType(list) == "DateTime" then
			return list
		end

		if isObject(list) and isObject(list2) then -- inferred equivalent call
			if equals(list, list2, { iterableEquality, subsetEquality }) then
				return list2
			end

			local result = {}
			v[list] = result

			for _, v2 in ipairs(array.filter(object.keys(list), function(p)
				return hasPropertyInObject(list2, p) -- inferred equivalent call
			end)) do
				if v[list[v2]] == nil then
					result[v2] = getObjectSubset(list[v2], list2[v2], v)
				else
					result[v2] = v[list[v2]]
				end
			end

			if #object.keys(result) > 0 then
				return result
			end
		end
	end

	return list
end

return {
	equals = equals,
	isA = isA,
	isAsymmetric = isAsymmetric,
	getObjectSubset = getObjectSubset,
	iterableEquality = iterableEquality,
	subsetEquality = subsetEquality,
	isObjectWithKeys = isObjectWithKeys,
	hasPropertyInObject = hasPropertyInObject
}